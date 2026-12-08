#!/usr/bin/env python3
"""Store screenshots (PLAN.md Phase 11.4): simulator shots + a caption, in each store's size.

Input: OUT/<lang>/<NN-name>.png from integration_test/store_screenshots_test.dart (iPhone 17 Pro Max, 1320 × 2868).
Output (committed): store/screenshots/appstore/<lang>/ (1320 × 2868, the 6.9" set Apple asks for) and
store/screenshots/play/<lang>/ (1080 × 1920: Google Play wants at most 2:1, so the shot sits under its caption).

    python3 tool/store/compose_screenshots.py OUT
"""

import os
import sys
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
FONTS = os.path.join(ROOT, 'assets', 'fonts', 'onest')

# Design-system tokens (lib/design_system/tokens/colors.dart).
LIGHT = {'canvas': '#F6F4EF', 'text': '#1C1B18', 'muted': '#5C5850', 'border': '#DEDAD1'}
DARK = {'canvas': '#121211', 'text': '#F1EEE7', 'muted': '#B5B0A5', 'border': '#33312D'}

CAPTIONS = {
    'uz': {
        '01-home': ('Oy hisobini ilova oʻzi qiladi', 'Foyda, sotuv, xarajat va qoldiq — bir qarashda'),
        '02-quick-add': ('Sotuvni 3 bosishda yozing', 'Mahsulotni tanlang — narx oʻzi qoʻyiladi'),
        '03-products': ('Har bir mahsulot: qoldiq va foyda', 'Kam qolganlari belgilanadi'),
        '04-owed': ('Nasiyalar va eslatmalar', 'Kim qancha qarz va qachon toʻlashi kerak'),
        '05-archive': ('Oʻtgan oylar — arxivda', 'Yopilgan oy raqamlari oʻzgarmaydi'),
        '06-home-dark': ('Internetsiz, hisobsiz', 'Maʼlumotlaringiz faqat shu telefonda'),
    },
    'ru': {
        '01-home': ('Итоги месяца — автоматически', 'Прибыль, продажи, расходы и остаток — на одном экране'),
        '02-quick-add': ('Продажа — в 3 касания', 'Выберите товар — цена подставится сама'),
        '03-products': ('Остаток и прибыль по каждому товару', 'Заканчивающиеся товары отмечены'),
        '04-owed': ('Долги и напоминания', 'Кто сколько должен и когда вернёт'),
        '05-archive': ('Прошлые месяцы — в архиве', 'Цифры закрытого месяца не меняются'),
        '06-home-dark': ('Без интернета и аккаунта', 'Ваши данные — только на этом телефоне'),
    },
}

# (width, height, side margin, top margin, title size, subtitle size, gap under the caption, bottom margin)
SIZES = {
    'appstore': (1320, 2868, 110, 170, 92, 50, 90, 120),
    'play': (1080, 1920, 80, 90, 64, 36, 56, 60),
}


def font(weight, size):
    return ImageFont.truetype(os.path.join(FONTS, f'Onest-{weight}.ttf'), size)


def wrap(draw, text, face, width):
    lines, line = [], ''
    for word in text.split(' '):
        candidate = f'{line} {word}'.strip()
        if draw.textlength(candidate, font=face) <= width or not line:
            line = candidate
        else:
            lines.append(line)
            line = word
    lines.append(line)
    return lines


def caption_lines(draw, title, subtitle, size):
    w, _, margin, _, title_px, sub_px, _, _ = size
    return (wrap(draw, title, font('Bold', title_px), w - 2 * margin),
            wrap(draw, subtitle, font('Medium', sub_px), w - 2 * margin))


def caption_height(titles, subs, size):
    _, _, _, _, title_px, sub_px, _, _ = size
    return round(title_px * 1.18) * titles + round(sub_px * 0.6) + round(sub_px * 1.3) * subs


def compose(shot_path, title, subtitle, size, dark, area):
    """[area]: the caption block's height, the same on every image of a set so the phones line up."""
    w, h, margin, top, title_px, sub_px, gap, bottom = size
    colors = DARK if dark else LIGHT
    canvas = Image.new('RGB', (w, h), colors['canvas'])
    draw = ImageDraw.Draw(canvas)
    titles, subs = caption_lines(draw, title, subtitle, size)
    y = top + (area - caption_height(len(titles), len(subs), size)) // 2
    for lines, face, colour, leading in (
        (titles, font('Bold', title_px), colors['text'], 1.18),
        (subs, font('Medium', sub_px), colors['muted'], 1.3),
    ):
        for line in lines:
            draw.text((w / 2, y), line, font=face, fill=colour, anchor='ma')
            y += round(face.size * leading)
        y += round(sub_px * 0.6)
    y = top + area + gap

    shot = Image.open(shot_path).convert('RGB')
    shot_h = h - y - bottom
    shot_w = round(shot.width * shot_h / shot.height)
    shot = shot.resize((shot_w, shot_h), Image.LANCZOS)
    radius = round(shot_w * 0.075)
    mask = Image.new('L', (shot_w * 4, shot_h * 4), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, shot_w * 4 - 1, shot_h * 4 - 1], radius=radius * 4, fill=255)
    mask = mask.resize((shot_w, shot_h), Image.LANCZOS)
    x = (w - shot_w) // 2
    # A hairline around the screen (no shadows: design system §7.4).
    border = 3 if w > 1100 else 2
    draw.rounded_rectangle([x - border, y - border, x + shot_w + border - 1, y + shot_h + border - 1],
                           radius=radius + border, fill=colors['border'])
    canvas.paste(shot, (x, y), mask)
    return canvas


def main():
    source = sys.argv[1]
    probe = ImageDraw.Draw(Image.new('RGB', (1, 1)))
    areas = {store: max(caption_height(*map(len, caption_lines(probe, t, st, size)), size)
                        for captions in CAPTIONS.values() for (t, st) in captions.values())
             for store, size in SIZES.items()}
    for lang, captions in CAPTIONS.items():
        for name, (title, subtitle) in captions.items():
            path = os.path.join(source, lang, f'{name}.png')
            if not os.path.exists(path):
                print(f'missing {path}')
                continue
            for store, size in SIZES.items():
                out = os.path.join(ROOT, 'store', 'screenshots', store, lang, f'{name}.png')
                os.makedirs(os.path.dirname(out), exist_ok=True)
                compose(path, title, subtitle, size, name.endswith('dark'), areas[store]).save(out, optimize=True)
                print(os.path.relpath(out, ROOT))


if __name__ == '__main__':
    main()
