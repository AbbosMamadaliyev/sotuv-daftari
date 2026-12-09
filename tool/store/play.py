#!/usr/bin/env python3
"""Fills Sotuv daftari's Google Play listing and uploads the release bundle through the Play Developer API (#45).

What it does, in one edit (nothing changes unless the whole edit commits):
  listing   the uz and ru texts from store/listing.md (title, short and full description), the icon, the feature
            graphic and the phone screenshots (store/…); contact email and website (the privacy page). Uzbek is the
            default listing language when Play offers it; otherwise the default (en-US) carries the Uzbek texts.
  bundle    build/app/outputs/bundle/release/app-release.aab as a DRAFT release on a testing track (default
            internal) with the "What's new" texts. Rolling it out and sending for review stay in Play Console.

The API can't create the app, fill App content (privacy policy, ads, app access, Data safety, content rating,
target audience) or set the category: those are Play Console forms.

Usage:
  python3 tool/store/play.py status
  python3 tool/store/play.py listing [--contact-email EMAIL] [--dry-run]
  python3 tool/store/play.py bundle [--track internal] [--dry-run]

Key: a service account JSON with Play Console access, $SOTUV_PLAY_KEY or ~/.android/habitwell-play-api.json (the
owner's play-publisher account; never in the repo). Needs only the standard library and openssl.
"""

import argparse
import base64
import glob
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

PACKAGE = 'com.altzet.sotuvdaftari'
KEY_FILE = os.path.expanduser(os.environ.get('SOTUV_PLAY_KEY', '~/.android/habitwell-play-api.json'))
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
API = f'https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{PACKAGE}/'
UPLOAD = f'https://androidpublisher.googleapis.com/upload/androidpublisher/v3/applications/{PACKAGE}/'
BUNDLE = os.path.join(ROOT, 'build', 'app', 'outputs', 'bundle', 'release', 'app-release.aab')
PRIVACY_URL = 'https://sites.google.com/view/sotuv-daftari-privacy/home'
TITLE = 'Sotuv daftari'

# listing.md section -> (Play language code, store asset suffix)
SECTIONS = {'Uzbek': ('uz', 'uz'), 'Russian': ('ru-RU', 'ru')}


# --- auth and calls ---------------------------------------------------------------------------------------------

def _b64(data):
    return base64.urlsafe_b64encode(data).rstrip(b'=').decode()


_token = None


def token():
    global _token
    if _token and _token[1] > time.time() + 120:
        return _token[0]
    with open(KEY_FILE) as f:
        key = json.load(f)
    now = int(time.time())
    unsigned = _b64(json.dumps({'alg': 'RS256', 'typ': 'JWT'}).encode()) + '.' + _b64(json.dumps({
        'iss': key['client_email'], 'scope': 'https://www.googleapis.com/auth/androidpublisher',
        'aud': 'https://oauth2.googleapis.com/token', 'iat': now, 'exp': now + 3600}).encode())
    with tempfile.NamedTemporaryFile(delete=False) as data:
        data.write(unsigned.encode())
    try:
        signature = subprocess.run(['openssl', 'dgst', '-sha256', '-sign', '/dev/stdin', data.name],
                                   input=key['private_key'].encode(), capture_output=True, check=True).stdout
    finally:
        os.unlink(data.name)
    body = urllib.parse.urlencode({'grant_type': 'urn:ietf:params:oauth:grant-type:jwt-bearer',
                                   'assertion': f'{unsigned}.{_b64(signature)}'}).encode()
    with urllib.request.urlopen('https://oauth2.googleapis.com/token', body) as response:
        answer = json.load(response)
    _token = (answer['access_token'], now + answer['expires_in'])
    return _token[0]


class PlayError(Exception):
    def __init__(self, status, text):
        super().__init__(f'{status}: {text[:1500]}')
        self.status = status
        self.text = text


def call(method, path, body=None, query=None, base=API, data=None, content_type=None, timeout=120):
    url = base + path + ('?' + urllib.parse.urlencode(query) if query else '')
    if body is not None:
        data, content_type = json.dumps(body, ensure_ascii=False).encode(), 'application/json; charset=utf-8'
    request = urllib.request.Request(url, data=data, method=method)
    request.add_header('Authorization', f'Bearer {token()}')
    if content_type:
        request.add_header('Content-Type', content_type)
    try:
        with urllib.request.urlopen(request, timeout=timeout) as response:
            text = response.read().decode()
            return json.loads(text) if text else {}
    except urllib.error.HTTPError as error:
        raise PlayError(error.code, error.read().decode()) from None


def upload(path, file, content_type, query=None, timeout=120):
    with open(file, 'rb') as f:
        data = f.read()
    return call('POST', path, base=UPLOAD, data=data, content_type=content_type,
                query={'uploadType': 'media', **(query or {})}, timeout=timeout)


class Edit:
    """One Play edit: committed on success, deleted on any failure or a dry run."""

    def __init__(self, dry_run):
        self.dry_run = dry_run

    def __enter__(self):
        self.id = call('POST', 'edits', body={})['id']
        return self

    def path(self, rest=''):
        return f'edits/{self.id}' + (f'/{rest}' if rest else '')

    def __exit__(self, kind, value, trace):
        if kind is None and not self.dry_run:
            try:
                try:
                    call('POST', self.path() + ':commit')
                except PlayError as error:
                    if 'changesNotSentForReview' not in error.text:
                        raise
                    call('POST', self.path() + ':commit', query={'changesNotSentForReview': 'true'})
            except PlayError:
                call('DELETE', self.path())
                print('edit discarded (commit refused)')
                raise
            print('committed')
        else:
            call('DELETE', self.path())
            print('edit discarded' + (' (dry run)' if kind is None else ''))
        return False


# --- store/listing.md ---------------------------------------------------------------------------------------------

def texts():
    """{section: {'short', 'full', 'new'}} from store/listing.md, limits checked."""
    with open(os.path.join(ROOT, 'store', 'listing.md'), encoding='utf-8') as f:
        md = f.read()
    result = {}
    for section in SECTIONS:
        match = re.search(rf'^## {section} .*?$(.*?)(?=^---$|\Z)', md, re.M | re.S)
        part = match.group(1)

        def field(label, multiline=False):
            m = re.search(rf'^\*\*{re.escape(label)}[^\n]*\*\*\n(.*?)(?=^\*\*|\Z)', part, re.M | re.S)
            value = m.group(1).strip()
            return value if multiline else value.splitlines()[0].strip()

        t = {'short': field('Short description (Google Play'), 'full': field('Description (both', True),
             'new': field("What's new", True)}
        for key, limit in (('short', 80), ('full', 4000), ('new', 500)):
            assert 0 < len(t[key]) <= limit, f'{section} {key}: {len(t[key])} > {limit}'
        result[section] = t
    return result


# --- commands -----------------------------------------------------------------------------------------------------

def status():
    with Edit(dry_run=True) as edit:
        print('details', json.dumps(call('GET', edit.path('details')), ensure_ascii=False))
        for listing in call('GET', edit.path('listings')).get('listings', []):
            language = listing['language']
            images = {kind: len(call('GET', edit.path(f'listings/{language}/{kind}')).get('images', []))
                      for kind in ('icon', 'featureGraphic', 'phoneScreenshots')}
            print('listing', language, repr(listing.get('title')), 'short', len(listing.get('shortDescription', '')),
                  'full', len(listing.get('fullDescription', '')), images)
        print('bundles', [b['versionCode'] for b in call('GET', edit.path('bundles')).get('bundles', [])])
        for track in call('GET', edit.path('tracks')).get('tracks', []):
            print('track', track['track'], [(r.get('name'), r.get('status'), r.get('versionCodes'))
                                            for r in track.get('releases', [])])


def language_supported(edit, language):
    """Whether Play takes a listing in `language` (tried inside the edit; the caller writes it properly after)."""
    try:
        call('PUT', edit.path(f'listings/{language}'), body={'language': language, 'title': TITLE})
        return True
    except PlayError as error:
        if error.status == 400:
            return False
        raise


def listing(contact_email, dry_run):
    all_texts = texts()
    with Edit(dry_run) as edit:
        details = call('GET', edit.path('details'))
        uzbek_default = language_supported(edit, 'uz')
        languages = dict(SECTIONS)
        if not uzbek_default:
            languages['Uzbek'] = (details.get('defaultLanguage', 'en-US'), 'uz')
            print('Play has no "uz" listing; the default', languages['Uzbek'][0], 'carries the Uzbek texts')

        new_details = {'defaultLanguage': languages['Uzbek'][0], 'contactWebsite': PRIVACY_URL}
        if contact_email:
            new_details['contactEmail'] = contact_email
        call('PATCH', edit.path('details'), body=new_details)
        print('details', new_details)

        for section, (language, suffix) in languages.items():
            t = all_texts[section]
            call('PUT', edit.path(f'listings/{language}'), body={
                'language': language, 'title': TITLE, 'shortDescription': t['short'], 'fullDescription': t['full']})
            print('listing', language, 'short', len(t['short']), 'full', len(t['full']))
            images = {
                'icon': [os.path.join(ROOT, 'store', 'icon-512.png')],
                'featureGraphic': [os.path.join(ROOT, 'store', f'feature-graphic-{suffix}.png')],
                'phoneScreenshots': sorted(glob.glob(os.path.join(ROOT, 'store', 'screenshots', 'play', suffix,
                                                                  '*.png'))),
            }
            for kind, files in images.items():
                assert files and all(os.path.exists(f) for f in files), (kind, files)
                call('DELETE', edit.path(f'listings/{language}/{kind}'))
                for file in files:
                    upload(edit.path(f'listings/{language}/{kind}'), file, 'image/png')
                print('  ', kind, len(files))

        if uzbek_default:
            for other in call('GET', edit.path('listings')).get('listings', []):
                if other['language'] not in {lang for lang, _ in languages.values()}:
                    call('DELETE', edit.path(f'listings/{other["language"]}'))
                    print('removed listing', other['language'])


def bundle(track, dry_run):
    all_texts = texts()
    assert os.path.exists(BUNDLE), f'build it first: flutter build appbundle ({BUNDLE})'
    with Edit(dry_run) as edit:
        print('uploading', os.path.relpath(BUNDLE, ROOT), f'{os.path.getsize(BUNDLE) / 1e6:.1f} MB')
        answer = upload(edit.path('bundles'), BUNDLE, 'application/octet-stream', timeout=900)
        code = answer['versionCode']
        listed = {item['language'] for item in call('GET', edit.path('listings')).get('listings', [])}
        uzbek = 'uz' if 'uz' in listed else call('GET', edit.path('details'))['defaultLanguage']
        notes = [{'language': uzbek, 'text': all_texts['Uzbek']['new']},
                 {'language': 'ru-RU', 'text': all_texts['Russian']['new']}]
        name = f'1.0.0 ({code})'
        call('PUT', edit.path(f'tracks/{track}'), body={'track': track, 'releases': [
            {'name': name, 'versionCodes': [str(code)], 'status': 'draft', 'releaseNotes': notes}]})
        print('draft release', name, 'on', track, 'notes', [n['language'] for n in notes])


def main():
    parser = argparse.ArgumentParser()
    sub = parser.add_subparsers(dest='command', required=True)
    sub.add_parser('status')
    p = sub.add_parser('listing')
    p.add_argument('--contact-email')
    p.add_argument('--dry-run', action='store_true')
    p = sub.add_parser('bundle')
    p.add_argument('--track', default='internal')
    p.add_argument('--dry-run', action='store_true')
    args = parser.parse_args()
    try:
        if args.command == 'status':
            status()
        elif args.command == 'listing':
            listing(args.contact_email, args.dry_run)
        else:
            bundle(args.track, args.dry_run)
    except PlayError as error:
        sys.exit(f'Play API {error}')


if __name__ == '__main__':
    main()
