#!/usr/bin/env python3
"""
Soat yonidagi belgi (tray) rasmlari: assets/icon/icon.png -> assets/tray/ (repo'da saqlanadi).

    python3 tool/gen_tray_icons.py

  tray.png, tray_unread.png                — Linux (rangli, o'qilmagan bo'lsa qizil nuqta)
  tray.ico, tray_unread.ico                — Windows (16-64 px)
  tray_template.png, tray_template_unread.png — macOS: bir rangli shablon, tizim uni menyu rangiga moslaydi

Talab: Pillow (pip install pillow)
"""
import pathlib

from PIL import Image, ImageChops, ImageDraw

from gen_app_icons import LOGO_RADIUS, SOURCE, rounded

OUT = pathlib.Path(__file__).resolve().parent.parent / 'assets' / 'tray'
CANVAS = 1024
PNG_SIZE = 64
TEMPLATE_SIZE = 54
ICO_SIZES = [(n, n) for n in (16, 20, 24, 32, 40, 48, 64)]
DOT = (229, 72, 77, 255)
DOT_RADIUS = 215
DOT_RING = 60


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


def template(source):
    mask = source.convert('RGB').getchannel('R').point(lambda v: max(0, min(255, round((v - 43) * 255 / 212))))
    mask.paste(0, (0, 0, CANVAS, 200))
    mask = ImageChops.multiply(mask, source.getchannel('A'))
    glyph = mask.crop(mask.getbbox())
    ratio = CANVAS * 0.92 / max(glyph.size)
    glyph = glyph.resize((round(glyph.width * ratio), round(glyph.height * ratio)), Image.LANCZOS)
    alpha = Image.new('L', (CANVAS, CANVAS), 0)
    alpha.paste(glyph, ((CANVAS - glyph.width) // 2, (CANVAS - glyph.height) // 2))
    out = Image.new('RGBA', (CANVAS, CANVAS), (0, 0, 0, 0))
    out.putalpha(alpha)
    return out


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


if __name__ == '__main__':
    main()
