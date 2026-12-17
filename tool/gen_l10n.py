#!/usr/bin/env python3
"""
Matnlar: lib/l10n/en/*.json (feature bo'yicha inglizcha manba) -> lib/l10n/arb/app_en.arb, keyin tarjimalarni tekshiradi.

    python3 tool/gen_l10n.py && flutter gen-l10n

Tarjimalar — lib/l10n/arb/app_<til>.arb. Skript ulardan eskirgan kalitlarni olib tashlaydi, yetishmaganini ro'yxat qiladi,
{o'rin egalari} mosligini tekshiradi. Sonli matnlar ICU plural bilan yoziladi.
"""
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SOURCE = ROOT / 'lib' / 'l10n' / 'en'
OUT = ROOT / 'lib' / 'l10n' / 'arb'
LOCALES = ['uz', 'ru', 'tr', 'de', 'fr', 'ar', 'zh', 'ja', 'ko']


def blocks(text):
    depth = start = 0
    for index, char in enumerate(text):
        if char == '{':
            depth += 1
            if depth == 1:
                start = index + 1
        elif char == '}':
            depth -= 1
            if depth == 0:
                yield start, index


def collect(text, names):
    for start, end in blocks(text):
        inner = text[start:end]
        head = re.match(r'\s*([A-Za-z_][A-Za-z0-9_]*)\s*(,|$)', inner)
        if not head:
            continue
        names.add(head.group(1))
        if head.group(2) == ',':
            body = inner[inner.index(',', inner.index(',') + 1) + 1:]
            for branch_start, branch_end in blocks(body):
                collect(body[branch_start:branch_end], names)


def placeholders(text):
    names = set()
    collect(text, names)
    return sorted(names)


def main():
    arb = {'@@locale': 'en'}
    for path in sorted(SOURCE.glob('*.json')):
        part = json.loads(path.read_text(encoding='utf-8'))
        clash = [k for k in part if k in arb]
        if clash:
            sys.exit(f'{path.name}: takroriy kalitlar {clash}')
        arb.update(part)
    for key, value in list(arb.items()):
        if key.startswith('@'):
            continue
        names = placeholders(value)
        if names and f'@{key}' not in arb:
            arb[f'@{key}'] = {'placeholders': {n: {'type': 'int' if re.search(rf'\{{{n}, plural', value) else 'String'} for n in names}}
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / 'app_en.arb').write_text(json.dumps(arb, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')

    keys = [k for k in arb if not k.startswith('@')]
    problems = 0
    for loc in LOCALES:
        path = OUT / f'app_{loc}.arb'
        saved = json.loads(path.read_text(encoding='utf-8')) if path.exists() else {}
        kept = {'@@locale': loc, **{k: saved[k] for k in keys if k in saved}}
        path.write_text(json.dumps(kept, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
        missing = [k for k in keys if k not in kept]
        wrong = [k for k in keys if k in kept and placeholders(kept[k]) != placeholders(arb[k])]
        if missing or wrong:
            problems += 1
            print(f'{loc}: yetishmaydi {len(missing)}, o\'rin egasi xato {len(wrong)} {wrong[:5]}')
    print(f'{len(keys)} ta kalit' + ('' if problems else ', hamma tilda to\'liq'))


if __name__ == '__main__':
    main()
