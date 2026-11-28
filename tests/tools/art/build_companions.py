"""Companion sprites (passive abilities, order 28.11.): the stag spirit of the forest, drawn procedurally as a small
ghostly pixel figure (four gallop frames, facing right; the game mirrors it). Interim art until a drawn companion exists.

  python tests/tools/art/build_companions.py            # spr_comp_stag (32 x 30, 4 frames, origin at the hooves)
  python tests/tools/art/build_companions.py --preview  # contact sheet only

The light fairy is drawn from pixels in code (scripts/passives_v3, pv3_draw).
"""
from __future__ import annotations

import math
import os
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'levels'))

W, H = 32, 30
FILL = (188, 246, 226, 220)
SHADE = (118, 212, 190, 220)
LINE = (34, 108, 102, 235)
BRIGHT = (240, 255, 248, 255)


def leg(d, x, y, ang, length, col):
    """Two-part leg: thigh and shin with a slight bend, drawn as pixel lines."""
    kx, ky = x + math.sin(ang) * length * .5, y + math.cos(ang) * length * .5
    bend = ang * -.6
    fx, fy = kx + math.sin(bend) * length * .5, ky + math.cos(bend) * length * .5
    d.line([(x, y), (kx, ky)], fill=col, width=2)
    d.line([(kx, ky), (fx, fy)], fill=col, width=1)
    d.point((round(fx), round(fy)), fill=LINE)


def frame(i: int) -> np.ndarray:
    im = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    phase = [(.75, -.75), (.2, -.15), (-.6, .65), (-.1, .2)][i]   # front legs, hind legs (radians)
    lift = [0, -1, 0, -1][i]                                       # the body rises in the gathered frames
    by = 16 + lift
    # far legs first (darker), then the body, then the near legs
    leg(d, 19, by + 3, phase[0] * .7, 8, SHADE)
    leg(d, 9, by + 3, phase[1] * .7, 8, SHADE)
    d.ellipse([5, by - 4, 22, by + 4], fill=FILL, outline=LINE)
    d.ellipse([7, by, 20, by + 4], fill=SHADE)
    d.polygon([(18, by - 2), (21, by - 9), (24, by - 8), (22, by + 1)], fill=FILL, outline=LINE)   # neck
    d.ellipse([21, by - 11, 27, by - 6], fill=FILL, outline=LINE)                                   # head
    d.point((27, by - 8), fill=LINE)
    d.point((28, by - 8), fill=LINE)                                                               # snout
    d.point((25, by - 9), fill=LINE)                                                               # eye
    d.line([(22, by - 11), (20, by - 13)], fill=LINE)                                              # ear
    for sx, lean in ((23, -1), (25, 1)):                                                           # antlers
        d.line([(sx, by - 11), (sx + lean, by - 16)], fill=BRIGHT)
        d.line([(sx + lean, by - 14), (sx + lean * 3, by - 15)], fill=BRIGHT)
        d.line([(sx + lean, by - 16), (sx + lean * 2, by - 18)], fill=BRIGHT)
    d.line([(6, by - 2), (3, by - 4)], fill=FILL, width=1)                                         # tail
    d.point((3, by - 4), fill=BRIGHT)
    leg(d, 20, by + 3, phase[0], 9, FILL)
    leg(d, 8, by + 3, phase[1], 9, FILL)
    d.line([(8, by - 4), (19, by - 4)], fill=BRIGHT)                                               # light along the back
    return np.asarray(im)


def main():
    frames = [frame(i) for i in range(4)]
    if '--preview' in sys.argv:
        sheet = Image.new('RGBA', (W * 4 + 10, H + 6), (44, 62, 44, 255))
        for i, f in enumerate(frames):
            sheet.alpha_composite(Image.fromarray(f, 'RGBA'), (3 + i * (W + 1), 3))
        path = Path(os.path.expandvars(r'%LOCALAPPDATA%\FirstGame-Tests\overhaul\companions.png'))
        path.parent.mkdir(parents=True, exist_ok=True)
        sheet.resize((sheet.width * 6, sheet.height * 6), Image.NEAREST).save(path)
        print('preview:', path)
        return
    from gm_project import Project
    pj = Project()
    pj.sprite('spr_comp_stag', frames, (16, 27))
    pj.save()
    print('companion sprites: 1 | new:', len(pj.added))


if __name__ == '__main__':
    main()
