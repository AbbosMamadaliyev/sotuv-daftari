#!/usr/bin/env python3
"""Fills Sotuv daftari's App Store listing through the App Store Connect API (#46).

  status        what App Store Connect has now
  fill          app info (name, subtitle, privacy URL), categories (Business / Finance), content rights, age
                rating (every answer "none" → 4+), free price in every territory, the 1.0.0 version (copyright,
                description, keywords, promotional text, support URL), review details and notes; en-US carries the
                Uzbek texts (App Store has no Uzbek), ru the Russian ones. Texts from store/listing.md.
  screenshots   the 6.9" iPhone set per language from store/screenshots/appstore/<lang>/ (replaces what is there)
  attach        puts the newest processed build of the version on it

The API can't create the app, answer App Privacy or submit for review: App Store Connect does those. The build goes
up with `xcrun altool --upload-app --type ios -f "build/ios/ipa/Sotuv daftari.ipa" --apiKey KEY --apiIssuer ISSUER`.

Key: ~/.appstoreconnect/private_keys/AuthKey_<key id>.p8; the key and issuer ids from $ASC_KEY_ID / $ASC_ISSUER_ID or
~/.appstoreconnect/config.json ({"key_id": …, "issuer_id": …}). Nothing secret lives in the repo. Standard library
and openssl only.

Usage: python3 tool/store/asc.py status | fill [--contact-email EMAIL] [--contact-phone +998…] | screenshots | attach
"""

import argparse
import base64
import glob
import hashlib
import http.client
import json
import os
import re
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.parse
import urllib.request

BUNDLE_ID = 'com.altzet.sotuvdaftari'
VERSION = '1.0.0'
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
API = 'https://api.appstoreconnect.apple.com/'
PRIVACY_URL = 'https://sites.google.com/view/sotuv-daftari-privacy/home'
NAME = 'Sotuv daftari'
COPYRIGHT = '2026 Abbosjon Mamadaliyev'
CONTACT = ('Abbosjon', 'Mamadaliyev')
SCREENSHOT_TYPE = 'APP_IPHONE_67'  # the 6.9" slot (1320 × 2868)

# App Store locale -> (listing.md section, screenshot folder)
LOCALES = {'en-US': ('Uzbek', 'uz'), 'ru': ('Russian', 'ru')}

# App Store refuses U+02BB (the ʻ of oʻ / gʻ) in descriptions and promotional text (2026-12-09); Uzbek also
# writes those letters with U+2018 (o‘, g‘), so the App Store texts use that. Play takes ʻ as it is.
APP_STORE_SAFE = str.maketrans({'\u02bb': '\u2018'})

AGE_LEVELS = ['alcoholTobaccoOrDrugUseOrReferences', 'contests', 'gamblingSimulated', 'gunsOrOtherWeapons',
              'horrorOrFearThemes', 'matureOrSuggestiveThemes', 'medicalOrTreatmentInformation',
              'profanityOrCrudeHumor', 'sexualContentGraphicAndNudity', 'sexualContentOrNudity',
              'violenceCartoonOrFantasy', 'violenceRealistic', 'violenceRealisticProlongedGraphicOrSadistic']
AGE_SKIP = {'kidsAgeBand', 'ageRatingOverride', 'ageRatingOverrideV2', 'koreaAgeRatingOverride',
            'gracRatingClassificationNumber', 'developerAgeRatingInfoUrl'}


# --- auth and calls ---------------------------------------------------------------------------------------------

def _ids():
    config = {}
    path = os.path.expanduser('~/.appstoreconnect/config.json')
    if os.path.exists(path):
        with open(path) as f:
            config = json.load(f)
    return (os.environ.get('ASC_KEY_ID') or config['key_id'], os.environ.get('ASC_ISSUER_ID') or config['issuer_id'])


def _b64(data):
    return base64.urlsafe_b64encode(data).rstrip(b'=').decode()


def _der_to_raw(der):
    """openssl's ECDSA signature (DER SEQUENCE of r, s) → JWT's 64-byte r ‖ s."""
    i = 2 if der[1] < 0x80 else 2 + (der[1] & 0x7f)
    raw = b''
    for _ in range(2):
        assert der[i] == 2
        n = der[i + 1]
        raw += der[i + 2:i + 2 + n].lstrip(b'\0').rjust(32, b'\0')
        i += 2 + n
    return raw


_token = None


def token():
    global _token
    if _token and _token[1] > time.time() + 60:
        return _token[0]
    key_id, issuer = _ids()
    key = os.path.expanduser(f'~/.appstoreconnect/private_keys/AuthKey_{key_id}.p8')
    now = int(time.time())
    unsigned = _b64(json.dumps({'alg': 'ES256', 'kid': key_id, 'typ': 'JWT'}).encode()) + '.' + _b64(json.dumps(
        {'iss': issuer, 'iat': now, 'exp': now + 1200, 'aud': 'appstoreconnect-v1'}).encode())
    with tempfile.NamedTemporaryFile(delete=False) as data:
        data.write(unsigned.encode())
    try:
        der = subprocess.run(['openssl', 'dgst', '-sha256', '-sign', key, data.name],
                             capture_output=True, check=True).stdout
    finally:
        os.unlink(data.name)
    _token = (f'{unsigned}.{_b64(_der_to_raw(der))}', now + 1200)
    return _token[0]


class AscError(Exception):
    def __init__(self, status, text):
        super().__init__(f'{status}: {text[:2000]}')
        self.status = status
        self.text = text


def call(method, path, body=None):
    url = path if path.startswith('http') else API + path
    data = json.dumps(body, ensure_ascii=False).encode() if body is not None else None
    request = urllib.request.Request(url, data=data, method=method)
    request.add_header('Authorization', f'Bearer {token()}')
    if data is not None:
        request.add_header('Content-Type', 'application/json')
    for attempt in range(4):
        try:
            with urllib.request.urlopen(request, timeout=120) as response:
                text = response.read().decode()
                return json.loads(text) if text else {}
        except urllib.error.HTTPError as error:
            if error.code in (500, 502, 503, 504) and attempt < 3:
                time.sleep(3 * (attempt + 1))
                continue
            raise AscError(error.code, error.read().decode()) from None
        except (ConnectionError, TimeoutError, urllib.error.URLError, http.client.HTTPException):
            if attempt == 3:
                raise
            time.sleep(3 * (attempt + 1))  # Apple drops a connection now and then; every call here is safe to repeat


def get_all(path):
    items, url = [], API + path + ('&' if '?' in path else '?') + 'limit=200'
    while url:
        answer = call('GET', url)
        items += answer['data']
        url = answer.get('links', {}).get('next')
    return items


def ref(kind, id_):
    return {'data': {'type': kind, 'id': id_}}


def patch(kind, id_, attributes=None, relationships=None):
    data = {'type': kind, 'id': id_}
    if attributes:
        data['attributes'] = attributes
    if relationships:
        data['relationships'] = relationships
    return call('PATCH', f'v1/{kind}/{id_}', {'data': data})


def create(kind, attributes, relationships, version='v1', included=None):
    body = {'data': {'type': kind, 'attributes': attributes, 'relationships': relationships}}
    if included:
        body['included'] = included
    return call('POST', f'{version}/{kind}', body)['data']


# --- the app's records --------------------------------------------------------------------------------------------

def app():
    found = get_all(f'v1/apps?filter[bundleId]={BUNDLE_ID}')
    assert found, f'no App Store Connect app for {BUNDLE_ID}: create it first (Apps → + → New App)'
    return found[0]


def editable_info(app_id):
    infos = get_all(f'v1/apps/{app_id}/appInfos')
    for info in infos:
        if info['attributes'].get('state') in ('PREPARE_FOR_SUBMISSION', 'DEVELOPER_REJECTED', 'REJECTED',
                                               'METADATA_REJECTED', 'WAITING_FOR_REVIEW', None):
            return info
    return infos[0]


def editable_version(app_id):
    versions = get_all(f'v1/apps/{app_id}/appStoreVersions?filter[platform]=IOS')
    for version in versions:
        if version['attributes']['appStoreState'] in ('PREPARE_FOR_SUBMISSION', 'DEVELOPER_REJECTED', 'REJECTED',
                                                      'METADATA_REJECTED', 'INVALID_BINARY'):
            return version
    sys.exit('no editable App Store version')


# --- store/listing.md ---------------------------------------------------------------------------------------------

def texts():
    with open(os.path.join(ROOT, 'store', 'listing.md'), encoding='utf-8') as f:
        md = f.read()
    result = {}
    for section in ('Uzbek', 'Russian'):
        part = re.search(rf'^## {section} .*?$(.*?)(?=^---$|\Z)', md, re.M | re.S).group(1)

        def field(label, multiline=False):
            m = re.search(rf'^\*\*{re.escape(label)}[^\n]*\*\*\n(.*?)(?=^\*\*|\Z)', part, re.M | re.S)
            value = m.group(1).strip()
            return value if multiline else value.splitlines()[0].strip()

        t = {'subtitle': field('Subtitle (App Store'), 'promo': field('Promotional text (App Store'),
             'keywords': field('Keywords (App Store'), 'description': field('Description (both', True)}
        for key, limit in (('subtitle', 30), ('promo', 170), ('keywords', 100), ('description', 4000)):
            assert 0 < len(t[key]) <= limit, f'{section} {key}: {len(t[key])} > {limit}'
        result[section] = {key: value.translate(APP_STORE_SAFE) for key, value in t.items()}
    with open(os.path.join(ROOT, 'store', 'listing.md'), encoding='utf-8') as f:
        notes = re.search(r'^## Review notes.*?\n\n(.*?)(?=\n\n|\Z)', f.read(), re.M | re.S).group(1)
    result['notes'] = ' '.join(notes.split())
    return result


# --- commands -----------------------------------------------------------------------------------------------------

def status():
    a = app()
    print('app', a['id'], a['attributes']['name'], a['attributes']['primaryLocale'],
          a['attributes'].get('contentRightsDeclaration'))
    info = editable_info(a['id'])
    print('appInfo', info['attributes'].get('state'), 'age rating', info['attributes'].get('appStoreAgeRating'))
    for loc in get_all(f'v1/appInfos/{info["id"]}/appInfoLocalizations'):
        at = loc['attributes']
        print('  info', at['locale'], repr(at['name']), repr(at['subtitle']), at['privacyPolicyUrl'])
    for rel in ('primaryCategory', 'secondaryCategory'):
        try:
            print('  ', rel, (call('GET', f'v1/appInfos/{info["id"]}/{rel}').get('data') or {}).get('id'))
        except AscError as error:
            print('  ', rel, error.status)
    v = editable_version(a['id'])
    at = v['attributes']
    print('version', at['versionString'], at['appStoreState'], repr(at.get('copyright')))
    for loc in get_all(f'v1/appStoreVersions/{v["id"]}/appStoreVersionLocalizations'):
        at = loc['attributes']
        sets = get_all(f'v1/appStoreVersionLocalizations/{loc["id"]}/appScreenshotSets')
        shots = {s['attributes']['screenshotDisplayType']: len(get_all(f'v1/appScreenshotSets/{s["id"]}/appScreenshots'))
                 for s in sets}
        print('  version', at['locale'], 'description', len(at.get('description') or ''), 'keywords',
              len(at.get('keywords') or ''), 'promo', len(at.get('promotionalText') or ''), at.get('supportUrl'), shots)
    try:
        build = call('GET', f'v1/appStoreVersions/{v["id"]}/build').get('data')
        print('  build', build and build['attributes']['version'])
    except AscError as error:
        print('  build', error.status)
    try:
        review = call('GET', f'v1/appStoreVersions/{v["id"]}/appStoreReviewDetail').get('data')
        print('  review detail', review and {k: bool(val) for k, val in review['attributes'].items()})
    except AscError as error:
        print('  review detail', error.status)
    builds = get_all(f'v1/builds?filter[app]={a["id"]}&sort=-uploadedDate')
    print('builds', [(b['attributes']['version'], b['attributes']['processingState']) for b in builds])
    for path in (f'v1/appPriceSchedules/{a["id"]}/manualPrices', f'v1/apps/{a["id"]}/appAvailabilityV2'):
        try:
            answer = call('GET', path)
            print(path.split('/')[-1], 'set' if answer.get('data') else 'empty')
        except AscError as error:
            print(path.split('/')[-1], error.status)


def fill_age_rating(info_id):
    declaration = call('GET', f'v1/appInfos/{info_id}/ageRatingDeclaration')['data']
    values = {}
    for key in declaration['attributes']:
        if key not in AGE_SKIP:
            values[key] = 'NONE' if key in AGE_LEVELS else False
    for _ in range(len(values) + 1):
        try:
            patch('ageRatingDeclarations', declaration['id'], values)
            print('age rating: every answer none')
            return
        except AscError as error:
            pointers = re.findall(r'/data/attributes/(\w+)', error.text)
            if error.status != 409 or not pointers:
                raise
            for key in pointers:  # a guessed type was wrong: switch it
                values[key] = False if values.get(key) == 'NONE' else 'NONE'
    raise SystemExit('age rating: Apple keeps refusing the answers')


def fill_price_and_availability(app_id):
    try:
        has_price = bool(call('GET', f'v1/appPriceSchedules/{app_id}/manualPrices').get('data'))
    except AscError:
        has_price = False
    if not has_price:
        points = get_all(f'v1/apps/{app_id}/appPricePoints?filter[territory]=USA')
        free = next(p for p in points if float(p['attributes']['customerPrice']) == 0)
        create('appPriceSchedules', {}, {
            'app': ref('apps', app_id), 'baseTerritory': ref('territories', 'USA'),
            'manualPrices': {'data': [{'type': 'appPrices', 'id': '${free}'}]}},
            included=[{'type': 'appPrices', 'id': '${free}', 'attributes': {'startDate': None},
                       'relationships': {'appPricePoint': ref('appPricePoints', free['id'])}}])
        print('price: free')
    try:
        call('GET', f'v1/apps/{app_id}/appAvailabilityV2')
        print('availability: already set')
    except AscError as error:
        if error.status != 404:
            raise
        territories = [t['id'] for t in get_all('v1/territories')]
        create('appAvailabilities', {'availableInNewTerritories': True}, {
            'app': ref('apps', app_id),
            'territoryAvailabilities': {'data': [{'type': 'territoryAvailabilities', 'id': f'${{{t}}}'}
                                                 for t in territories]}},
            version='v2',
            included=[{'type': 'territoryAvailabilities', 'id': f'${{{t}}}', 'attributes': {'available': True},
                       'relationships': {'territory': ref('territories', t)}} for t in territories])
        print('availability:', len(territories), 'territories + new ones')


def fill(contact_email, contact_phone):
    t = texts()
    a = app()
    app_id = a['id']
    patch('apps', app_id, {'contentRightsDeclaration': 'DOES_NOT_USE_THIRD_PARTY_CONTENT'})
    print('content rights: no third-party content')

    info = editable_info(app_id)
    patch('appInfos', info['id'], relationships={'primaryCategory': ref('appCategories', 'BUSINESS'),
                                                  'secondaryCategory': ref('appCategories', 'FINANCE')})
    print('categories: Business / Finance')
    existing = {loc['attributes']['locale']: loc for loc in get_all(f'v1/appInfos/{info["id"]}/appInfoLocalizations')}
    for locale, (section, _) in LOCALES.items():
        attributes = {'name': NAME, 'subtitle': t[section]['subtitle'], 'privacyPolicyUrl': PRIVACY_URL}
        if locale in existing:
            patch('appInfoLocalizations', existing[locale]['id'], attributes)
        else:
            create('appInfoLocalizations', {'locale': locale, **attributes}, {'appInfo': ref('appInfos', info['id'])})
        print('app info', locale, repr(attributes['subtitle']))
    fill_age_rating(info['id'])

    v = editable_version(app_id)
    attributes = {'copyright': COPYRIGHT}
    if v['attributes']['versionString'] != VERSION:
        attributes['versionString'] = VERSION
    patch('appStoreVersions', v['id'], attributes)
    print('version', VERSION, 'copyright', repr(COPYRIGHT))
    existing = {loc['attributes']['locale']: loc
                for loc in get_all(f'v1/appStoreVersions/{v["id"]}/appStoreVersionLocalizations')}
    for locale, (section, _) in LOCALES.items():
        attributes = {'description': t[section]['description'], 'keywords': t[section]['keywords'],
                      'promotionalText': t[section]['promo'], 'supportUrl': PRIVACY_URL}
        if locale in existing:
            patch('appStoreVersionLocalizations', existing[locale]['id'], attributes)
        else:
            create('appStoreVersionLocalizations', {'locale': locale, **attributes},
                   {'appStoreVersion': ref('appStoreVersions', v['id'])})
        print('version text', locale, 'description', len(attributes['description']), 'keywords',
              len(attributes['keywords']))

    review = {'contactFirstName': CONTACT[0], 'contactLastName': CONTACT[1], 'demoAccountRequired': False,
              'notes': t['notes']}
    if contact_email:
        review['contactEmail'] = contact_email
    if contact_phone:
        review['contactPhone'] = contact_phone
    try:
        current = call('GET', f'v1/appStoreVersions/{v["id"]}/appStoreReviewDetail').get('data')
    except AscError as error:
        if error.status != 404:
            raise
        current = None
    if current:
        patch('appStoreReviewDetails', current['id'], review)
        print('review details: contact, no demo account, notes', len(t['notes']))
    elif contact_phone:
        create('appStoreReviewDetails', review, {'appStoreVersion': ref('appStoreVersions', v['id'])})
        print('review details: contact, no demo account, notes', len(t['notes']))
    else:  # Apple wants a phone number to create them; App Store Connect's App Review section takes it too
        print('review details: SKIPPED — pass --contact-phone +998… or fill App Review Information by hand')

    fill_price_and_availability(app_id)


def upload_screenshot(set_id, file):
    with open(file, 'rb') as f:
        data = f.read()
    shot = create('appScreenshots', {'fileName': os.path.basename(file), 'fileSize': len(data)},
                  {'appScreenshotSet': ref('appScreenshotSets', set_id)})
    for op in shot['attributes']['uploadOperations']:
        request = urllib.request.Request(op['url'], data=data[op['offset']:op['offset'] + op['length']],
                                         method=op['method'])
        for header in op.get('requestHeaders', []):
            request.add_header(header['name'], header['value'])
        urllib.request.urlopen(request, timeout=120).read()
    patch('appScreenshots', shot['id'], {'uploaded': True, 'sourceFileChecksum': hashlib.md5(data).hexdigest()})
    return shot['id']


def screenshots():
    a = app()
    v = editable_version(a['id'])
    locales = {loc['attributes']['locale']: loc
               for loc in get_all(f'v1/appStoreVersions/{v["id"]}/appStoreVersionLocalizations')}
    pending = []
    for locale, (_, folder) in LOCALES.items():
        assert locale in locales, f'{locale}: run fill first'
        files = sorted(glob.glob(os.path.join(ROOT, 'store', 'screenshots', 'appstore', folder, '*.png')))
        assert files, folder
        sets = get_all(f'v1/appStoreVersionLocalizations/{locales[locale]["id"]}/appScreenshotSets')
        target = next((s for s in sets if s['attributes']['screenshotDisplayType'] == SCREENSHOT_TYPE), None)
        if target:
            for old in get_all(f'v1/appScreenshotSets/{target["id"]}/appScreenshots'):
                call('DELETE', f'v1/appScreenshots/{old["id"]}')
        else:
            target = create('appScreenshotSets', {'screenshotDisplayType': SCREENSHOT_TYPE},
                            {'appStoreVersionLocalization': ref('appStoreVersionLocalizations',
                                                                locales[locale]['id'])})
        for file in files:
            pending.append(upload_screenshot(target['id'], file))
        print('screenshots', locale, len(files))
    for _ in range(60):
        states = [call('GET', f'v1/appScreenshots/{s}')['data']['attributes']['assetDeliveryState']['state']
                  for s in pending]
        if all(state == 'COMPLETE' for state in states):
            print('screenshots processed')
            return
        if any(state == 'FAILED' for state in states):
            sys.exit(f'a screenshot failed: {states}')
        time.sleep(5)
    print('screenshots still processing:', states)


def attach():
    a = app()
    v = editable_version(a['id'])
    builds = get_all(f'v1/builds?filter[app]={a["id"]}&filter[preReleaseVersion.version]={VERSION}'
                     f'&filter[processingState]=VALID&sort=-uploadedDate')
    if not builds:
        sys.exit('no processed build yet: try again in a few minutes')
    build = builds[0]
    call('PATCH', f'v1/appStoreVersions/{v["id"]}/relationships/build', ref('builds', build['id']))
    print('build', build['attributes']['version'], 'attached to', VERSION)


def main():
    parser = argparse.ArgumentParser()
    sub = parser.add_subparsers(dest='command', required=True)
    sub.add_parser('status')
    p = sub.add_parser('fill')
    p.add_argument('--contact-email')
    p.add_argument('--contact-phone', help='+<country code> …, for App Review only')
    sub.add_parser('screenshots')
    sub.add_parser('attach')
    args = parser.parse_args()
    try:
        {'status': status, 'screenshots': screenshots, 'attach': attach}.get(
            args.command, lambda: fill(args.contact_email, args.contact_phone))()
    except AscError as error:
        sys.exit(f'App Store Connect API {error}')


if __name__ == '__main__':
    main()
