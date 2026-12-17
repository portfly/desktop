#!/usr/bin/env python3
"""
Ilova ikonkasi — yagona manba: assets/icon/icon.png (kvadrat, to'liq fonli, ≥ 1024 px).

Platformalarga mos variantlar build/app_icons/ ga yoziladi (repo'ga kirmaydi):
  rounded.png            — yumaloq burchakli (Windows .ico, Linux)
  macos.png              — Apple shabloni: chekka 10%, yumaloq (macOS .icns)
  linux/<N>x<N>.png      — hicolor o'lchamlari (.deb, AppImage)

Keyin `dart run flutter_launcher_icons` Windows/macOS ikonkalarini yozadi.
Hammasi bitta buyruq: scripts/generate_icons.sh (yoki build skriptlari o'zi chaqiradi).

Talab: Pillow (pip install pillow)
"""
import pathlib
import sys

from PIL import Image, ImageDraw

ROOT = pathlib.Path(__file__).resolve().parent.parent
SOURCE = ROOT / 'assets' / 'icon' / 'icon.png'
OUT = ROOT / 'build' / 'app_icons'
LINUX_SIZES = [16, 24, 32, 48, 64, 128, 256, 512]
CANVAS = 1024


def rounded(image: Image.Image, radius_ratio: float) -> Image.Image:
    """Kvadrat rasmni yumaloq burchakli qilish (supersampling bilan silliq chekka)."""
    size = image.size[0]
    scale = 4
    mask = Image.new('L', (size * scale, size * scale), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, size * scale - 1, size * scale - 1), radius=int(size * scale * radius_ratio), fill=255)
    mask = mask.resize((size, size), Image.LANCZOS)
    out = image.convert('RGBA')
    out.putalpha(mask)
    return out


def main() -> int:
    if not SOURCE.exists():
        print(f'Manba topilmadi: {SOURCE}', file=sys.stderr)
        return 1
    src = Image.open(SOURCE).convert('RGBA')
    if src.size[0] != src.size[1]:
        print('icon.png kvadrat bo\'lishi kerak', file=sys.stderr)
        return 1
    src = src.resize((CANVAS, CANVAS), Image.LANCZOS)
    OUT.mkdir(parents=True, exist_ok=True)

    round_icon = rounded(src, 0.176)
    round_icon.save(OUT / 'rounded.png')

    plate = rounded(src.resize((824, 824), Image.LANCZOS), 0.225)
    mac = Image.new('RGBA', (CANVAS, CANVAS), (0, 0, 0, 0))
    mac.alpha_composite(plate, (100, 100))
    mac.save(OUT / 'macos.png')

    linux = OUT / 'linux'
    linux.mkdir(exist_ok=True)
    for n in LINUX_SIZES:
        round_icon.resize((n, n), Image.LANCZOS).save(linux / f'{n}x{n}.png')

    print(f'Ikonkalar: {OUT.relative_to(ROOT)}')
    return 0


if __name__ == '__main__':
    sys.exit(main())
