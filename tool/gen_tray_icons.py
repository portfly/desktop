#!/usr/bin/env python3
"""
Soat yonidagi belgi (tray) rasmlari: assets/icon/icon.png -> assets/tray/ (repo'da saqlanadi).

    python3 tool/gen_tray_icons.py

  tray.png, tray_unread.png                — Linux bildirishnomasi (rangli, o'qilmagan bo'lsa qizil nuqta)
  tray.ico, tray_unread.ico                — Windows (16-64 px)
  tray_template.png, tray_template_unread.png — macOS: bir rangli shablon, tizim uni menyu rangiga moslaydi
  tray_on_dark*.png, tray_on_light*.png    — Linux paneli: bir rangli chamadon, to'q panelda oq, och panelda qora
  tray-symbolic.svg, tray-unread-symbolic.svg — Linux: GNOME/KDE panel rangiga o'zi bo'yaydi (.deb hicolor/symbolic/apps ga qo'yadi)

Bir rangli belgilarda chamadon dastasi logodagidan pastroq: kichik o'lchamda qulfga o'xshamasin.

Talab: Pillow (pip install pillow)
"""
import pathlib
import re

from PIL import Image, ImageChops, ImageDraw

from gen_app_icons import LOGO_RADIUS, SOURCE, rounded

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / 'assets' / 'tray'
BRAND = ROOT / 'assets' / 'brand' / 'portfly.svg'
CANVAS = 1024
PNG_SIZE = 64
TEMPLATE_SIZE = 54
ICO_SIZES = [(n, n) for n in (16, 20, 24, 32, 40, 48, 64)]
DOT = (229, 72, 77, 255)
DOT_RADIUS = 215
DOT_RING = 60
ON_DARK = (255, 255, 255, 255)
ON_LIGHT = (36, 36, 36, 255)
HANDLE_BASE = 373
HANDLE_DROP = 16
SYMBOLIC_SIDE = 640
SYMBOLIC_DOT = 134
SYMBOLIC_RING = 38


def dot_box(radius):
    center = CANVAS - DOT_RADIUS
    return (center - radius, center - radius, center + radius, center + radius)


def with_dot(image, color):
    ring = Image.new('L', image.size, 255)
    ImageDraw.Draw(ring).ellipse(dot_box(DOT_RADIUS + DOT_RING), fill=0)
    out = image.copy()
    out.putalpha(ImageChops.multiply(image.getchannel('A'), ring))
    ImageDraw.Draw(out).ellipse(dot_box(DOT_RADIUS - 2), fill=color)
    return out


def short_handle(mask):
    top = mask.crop((0, 0, CANVAS, HANDLE_BASE))
    out = mask.copy()
    out.paste(0, (0, 0, CANVAS, HANDLE_BASE))
    moved = Image.new('L', mask.size, 0)
    moved.paste(top, (0, HANDLE_DROP))
    return ImageChops.lighter(out, moved)


def template(source):
    mask = source.convert('RGB').getchannel('R').point(lambda v: max(0, min(255, round((v - 43) * 255 / 212))))
    mask.paste(0, (0, 0, CANVAS, 200))
    mask = short_handle(ImageChops.multiply(mask, source.getchannel('A')))
    glyph = mask.crop(mask.getbbox())
    ratio = CANVAS * 0.92 / max(glyph.size)
    glyph = glyph.resize((round(glyph.width * ratio), round(glyph.height * ratio)), Image.LANCZOS)
    alpha = Image.new('L', (CANVAS, CANVAS), 0)
    alpha.paste(glyph, ((CANVAS - glyph.width) // 2, (CANVAS - glyph.height) // 2))
    out = Image.new('RGBA', (CANVAS, CANVAS), (0, 0, 0, 0))
    out.putalpha(alpha)
    return out


def colored(glyph, color):
    out = Image.new('RGBA', glyph.size, color)
    out.putalpha(glyph.getchannel('A'))
    return out


def brand_glyph():
    path = re.search(r'<path fill="#FFFFFF" fill-rule="evenodd" d="([^"]+)"', BRAND.read_text()).group(1)

    def point(match):
        y = int(match[3])
        return f'{match[1]}{match[2]} {y + HANDLE_DROP if y < HANDLE_BASE else y}'

    return re.sub(r'([ML])(\d+) (\d+)', point, path)


def symbolic(unread):
    path = brand_glyph()
    xs = [int(v) for v in re.findall(r'[ML](\d+) ', path)]
    ys = [int(v) for v in re.findall(r'[ML]\d+ (\d+)', path)]
    side = SYMBOLIC_SIDE
    x = (min(xs) + max(xs) - side) // 2
    y = (min(ys) + max(ys) - side) // 2
    cx, cy = x + side - SYMBOLIC_DOT, y + side - SYMBOLIC_DOT
    ring = SYMBOLIC_DOT + SYMBOLIC_RING
    style = '.ColorScheme-Text{color:#bebebe}.ColorScheme-NegativeText{color:#e5484d}'
    parts = [
        f'<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="{x} {y} {side} {side}">',
        f'<style id="current-color-scheme" type="text/css">{style}</style>',
    ]
    clip = ''
    if unread:
        parts.append(
            f'<clipPath id="cut"><path clip-rule="evenodd" d="M{x} {y}h{side}v{side}H{x}z'
            f'M{cx + ring} {cy}a{ring} {ring} 0 1 0 {-2 * ring} 0a{ring} {ring} 0 1 0 {2 * ring} 0z"/></clipPath>'
        )
        clip = ' clip-path="url(#cut)"'
    parts.append(f'<path class="ColorScheme-Text" fill="currentColor" fill-rule="evenodd"{clip} d="{path}"/>')
    if unread:
        parts.append(f'<circle class="error ColorScheme-NegativeText" fill="currentColor" cx="{cx}" cy="{cy}" r="{SYMBOLIC_DOT}"/>')
    parts.append('</svg>')
    return '\n'.join(parts) + '\n'


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    source = Image.open(SOURCE).convert('RGBA').resize((CANVAS, CANVAS), Image.LANCZOS)
    glyph = template(source)
    logo = rounded(source, LOGO_RADIUS)
    for name, image in (('tray', logo), ('tray_unread', with_dot(logo, DOT))):
        image.resize((PNG_SIZE, PNG_SIZE), Image.LANCZOS).save(OUT / f'{name}.png')
        image.save(OUT / f'{name}.ico', sizes=ICO_SIZES)
    for name, image in (('tray_template', glyph), ('tray_template_unread', with_dot(glyph, (0, 0, 0, 255)))):
        image.resize((TEMPLATE_SIZE, TEMPLATE_SIZE), Image.LANCZOS).save(OUT / f'{name}.png')
    for name, color in (('tray_on_dark', ON_DARK), ('tray_on_light', ON_LIGHT)):
        mono = colored(glyph, color)
        for suffix, image in (('', mono), ('_unread', with_dot(mono, DOT))):
            image.resize((PNG_SIZE, PNG_SIZE), Image.LANCZOS).save(OUT / f'{name}{suffix}.png')
    (OUT / 'tray-symbolic.svg').write_text(symbolic(False))
    (OUT / 'tray-unread-symbolic.svg').write_text(symbolic(True))


if __name__ == '__main__':
    main()
