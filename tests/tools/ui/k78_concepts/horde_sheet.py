"""K78 concept picture "Effekte in voller Horde": the same two moments of one recording, today and in two versions.

    python tests/tools/ui/k78_concepts/horde_sheet.py

Reads <concept folder>/szenen/horde_<heute|A|B|stand>_<30|55>.jpg (frames of tests/tools/record_scene.py, minute 20, the
build of the playtest; A and B through --patch on scripts/form_skill3d) and writes effekte_horde.png (the choice:
heute, A, B) and effekte_horde_stand.png (before and what is built). Prints how much of the picture the large bodies
cover today (pixels that differ clearly between "heute" and A).
"""
from __future__ import annotations

import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'assets'))
import art_paths as AP  # noqa: E402

OUT = AP.UI_CONCEPTS_K78
FONTS = ROOT / 'datafiles' / 'fonts'
COLS = [('heute', 'Heute', 'große durchscheinende Körper liegen über allem'),
        ('A', 'A · Nur feine Pixel', 'die Körper fallen weg, es bleiben die Pixel'),
        ('B', 'B · Pixel und ein Hauch Form', 'die Körper bleiben als schwacher Füller')]
ROWS = ['30', '55']
W, H, PAD, HEAD = 960, 540, 12, 74


def covered(a, b):
    """Share of the picture where two frames of the same moment differ clearly."""
    d = np.abs(np.asarray(a, float) - np.asarray(b, float)).max(axis=2)
    return float((d > 28).mean())


STAND = [COLS[0], ('stand', 'Eingebaut (20.12.)', 'ohne Körper, ohne Ringlinien; Glut, Wolken, Blitz und Sonnenfeuer aus feinen Pixeln')]


def sheet_of(cols, name, bold, body):
    sheet = Image.new('RGB', (PAD + (W + PAD) * len(cols), HEAD + (H + PAD) * len(ROWS)), (16, 20, 22))
    dr = ImageDraw.Draw(sheet)
    pics = {}
    for ci, (key, title, note) in enumerate(cols):
        x = PAD + ci * (W + PAD)
        dr.text((x + 4, 8), title, font=bold, fill=(244, 214, 140) if ci else (200, 206, 210))
        dr.text((x + 4, 44), note, font=body, fill=(170, 178, 182))
        for ri, row in enumerate(ROWS):
            im = Image.open(OUT / 'szenen' / f'horde_{key}_{row}.jpg').convert('RGB').resize((W, H), Image.LANCZOS)
            pics[key, row] = im
            sheet.paste(im, (x, HEAD + ri * (H + PAD)))
    sheet.save(OUT / name)
    return pics


def main():
    bold = ImageFont.truetype(str(FONTS / 'AlegreyaSans-Bold.ttf'), 30)
    body = ImageFont.truetype(str(FONTS / 'AlegreyaSans-Medium.ttf'), 21)
    pics = sheet_of(COLS, 'effekte_horde.png', bold, body)
    sheet_of(STAND, 'effekte_horde_stand.png', bold, body)
    for row in ROWS:
        print(f'frame {row}: bodies cover {covered(pics["heute", row], pics["A", row]) * 100:.0f} % today, '
              f'{covered(pics["B", row], pics["A", row]) * 100:.0f} % in B')
    print('effekte_horde.png, effekte_horde_stand.png ok')


if __name__ == '__main__':
    main()
