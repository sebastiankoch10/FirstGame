"""Elemental particles (the pickups that replace the coins, order 28.11.): one small and one large pixel sprite per
element, drawn procedurally. Every element has its own silhouette, colours and motion so it is recognisable at a
glance on any ground (dark outline, bright core).

  python tests/tools/art/build_elements.py            # spr_elem_<id> (16 px, 6 frames) and spr_elem_<id>_big (28 px)
  python tests/tools/art/build_elements.py --preview  # contact sheet only, nothing written to the project

Element ids and order must match element_definitions() in scripts/elements. Colours follow vfx_palette (spell_vfx).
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

FRAMES = 6
# dark, mid, light, core
PAL = {
    'fire': [(110, 26, 14), (236, 96, 28), (255, 178, 60), (255, 240, 170)],
    'ice': [(30, 78, 132), (78, 176, 232), (150, 232, 255), (240, 253, 255)],
    'lightning': [(52, 58, 150), (112, 150, 255), (190, 222, 255), (250, 252, 255)],
    'wind': [(22, 96, 78), (70, 206, 150), (160, 246, 200), (236, 255, 244)],
    'earth': [(74, 50, 26), (168, 120, 60), (224, 184, 108), (252, 236, 190)],
    'light': [(140, 96, 20), (246, 200, 76), (255, 236, 150), (255, 254, 232)],
    'dark': [(34, 12, 62), (118, 52, 190), (196, 120, 250), (246, 226, 255)],
}
ORDER = ['fire', 'ice', 'lightning', 'wind', 'earth', 'light', 'dark']


def poly(size, pts):
    m = Image.new('L', (size, size), 0)
    ImageDraw.Draw(m).polygon([(round(x), round(y)) for x, y in pts], fill=255)
    return np.asarray(m) > 0


def disc(size, cx, cy, r):
    yy, xx = np.mgrid[0:size, 0:size]
    return (xx - cx) ** 2 + (yy - cy) ** 2 <= r * r


def grow(m):
    o = m.copy()
    o[1:] |= m[:-1]
    o[:-1] |= m[1:]
    o[:, 1:] |= m[:, :-1]
    o[:, :-1] |= m[:, 1:]
    return o


def shrink(m):
    o = m.copy()
    o[1:] &= m[:-1]
    o[:-1] &= m[1:]
    o[:, 1:] &= m[:, :-1]
    o[:, :-1] &= m[:, 1:]
    o[0] = o[-1] = False
    o[:, 0] = o[:, -1] = False
    return o


def shapes(el, size, f):
    """Body mask, highlight mask and core mask of one frame. s scales the 16 px design to the canvas."""
    s = size / 16.0
    cx, cy = size / 2 - .5, size / 2
    t = f / FRAMES * math.tau
    if el == 'fire':
        # flame: round belly, tip that sways and flickers
        sway, lift = math.sin(t) * 1.6 * s, (math.sin(t * 2) * .8 + .4) * s
        body = disc(size, cx, cy + 2.2 * s, 3.6 * s) | poly(size, [(cx - 3.3 * s, cy + 1.6 * s), (cx + 3.3 * s, cy + 1.6 * s), (cx + sway, cy - 5.4 * s - lift)])
        hi = disc(size, cx + .2 * s, cy + 2.8 * s, 2.3 * s) | poly(size, [(cx - 1.8 * s, cy + 2 * s), (cx + 1.8 * s, cy + 2 * s), (cx + sway * .6, cy - 2.6 * s - lift * .6)])
        core = disc(size, cx, cy + 3.3 * s, 1.2 * s)
    elif el == 'ice':
        # crystal: pointed diamond with a facet that glints across
        w, h = 3.1 * s, 6.2 * s
        body = poly(size, [(cx, cy - h), (cx + w, cy - .6 * s), (cx + .9 * s, cy + h * .78), (cx - .9 * s, cy + h * .78), (cx - w, cy - .6 * s)])
        g = (f % FRAMES) / (FRAMES - 1)
        hi = poly(size, [(cx - w * .8, cy - .9 * s), (cx - .2 * s, cy - h * .9), (cx - .2 * s, cy + h * .6)]) & body
        yy, xx = np.mgrid[0:size, 0:size]
        band = np.abs((xx - cx) + (yy - cy) * .5 - (g * 9 - 4.5) * s) < .8 * s
        core = band & shrink(body)
    elif el == 'lightning':
        # bolt: zigzag shard that jumps between two states
        k = 1 if f % 2 == 0 else -1
        j = (.5 if f % 3 == 0 else 0) * s
        body = poly(size, [(cx + 1.2 * s * k, cy - 6.2 * s), (cx + 3.2 * s * k, cy - 6.2 * s), (cx + .4 * s * k, cy - 1.2 * s + j), (cx + 2.6 * s * k, cy - 1.2 * s + j),
                           (cx - 2.4 * s * k, cy + 6.2 * s), (cx - .4 * s * k, cy + .6 * s + j), (cx - 2.6 * s * k, cy + .6 * s + j)])
        hi = shrink(body) | (body & disc(size, cx, cy, 2.2 * s))
        core = hi & disc(size, cx, cy - .3 * s, 1.4 * s)
    elif el == 'wind':
        # swirl: crescent that turns around its centre
        a = t
        r1, r2 = 4.6 * s, 3.5 * s
        ox, oy = math.cos(a) * 1.9 * s, math.sin(a) * 1.9 * s
        body = disc(size, cx, cy, r1) & ~disc(size, cx + ox, cy + oy, r2)
        body |= disc(size, cx + math.cos(a + math.pi) * 3.0 * s, cy + math.sin(a + math.pi) * 3.0 * s, 1.0 * s) & disc(size, cx, cy, r1)
        hi = body & disc(size, cx - ox * .9, cy - oy * .9, 3.4 * s)
        core = hi & disc(size, cx - ox * 1.6, cy - oy * 1.6, 1.5 * s)
    elif el == 'earth':
        # stone: chunky faceted gem, a sparkle wanders over it
        body = poly(size, [(cx - 2 * s, cy - 4.4 * s), (cx + 2.4 * s, cy - 4.6 * s), (cx + 4.6 * s, cy - .6 * s), (cx + 2.8 * s, cy + 4.4 * s), (cx - 2.6 * s, cy + 4.6 * s), (cx - 4.6 * s, cy + .2 * s)])
        hi = poly(size, [(cx - 1.8 * s, cy - 3.8 * s), (cx + 2 * s, cy - 4 * s), (cx + .4 * s, cy - .2 * s), (cx - 3.6 * s, cy + .2 * s)]) & body
        sp = [(-2, -2), (0, -3), (2, -2), (1, 0), (-1, 1), (-3, 0)][f % 6]
        core = disc(size, cx + sp[0] * s, cy + sp[1] * s, .9 * s) & body
    elif el == 'light':
        # star: four long and four short rays that pulse against each other
        p = .5 + .5 * math.sin(t)
        long_r, short_r, w = (5.2 + 1.4 * p) * s, (2.6 + 1.2 * (1 - p)) * s, 1.25 * s
        body = disc(size, cx, cy, 2.3 * s)
        for i in range(4):
            a = i * math.pi / 2
            body |= poly(size, [(cx + math.cos(a) * long_r, cy + math.sin(a) * long_r), (cx + math.cos(a + math.pi / 2) * w, cy + math.sin(a + math.pi / 2) * w), (cx + math.cos(a - math.pi / 2) * w, cy + math.sin(a - math.pi / 2) * w)])
            b = a + math.pi / 4
            body |= poly(size, [(cx + math.cos(b) * short_r, cy + math.sin(b) * short_r), (cx + math.cos(b + math.pi / 2) * w * .8, cy + math.sin(b + math.pi / 2) * w * .8), (cx + math.cos(b - math.pi / 2) * w * .8, cy + math.sin(b - math.pi / 2) * w * .8)])
        hi = shrink(body) | disc(size, cx, cy, 1.9 * s)
        core = disc(size, cx, cy, (1.0 + .5 * p) * s)
    else:
        # dark: orb with a void core that drifts, two motes circle it
        body = disc(size, cx, cy, 4.2 * s)
        for i in range(2):
            a = t + i * math.pi
            body |= disc(size, cx + math.cos(a) * 5.6 * s, cy + math.sin(a) * 3.6 * s, .9 * s)
        hi = disc(size, cx - 1.1 * s, cy - 1.2 * s, 2.6 * s) & body
        core = None
        void = disc(size, cx + math.cos(t) * .9 * s, cy + math.sin(t) * .9 * s, 1.7 * s)
        return body, hi, core, void
    return body, hi, core, None


def frame(el, size, f):
    body, hi, core, void = shapes(el, size, f)
    dark, mid, light, white = PAL[el]
    out = np.zeros((size, size, 4), np.uint8)
    edge = grow(body) & ~body
    out[edge] = (*tuple(int(c * .45) for c in dark), 255)
    out[body] = (*mid, 255)
    rim = body & ~shrink(body)
    out[rim] = (*dark, 255)
    out[hi & ~rim] = (*light, 255)
    if core is not None:
        out[core & body & ~rim] = (*white, 255)
    if void is not None:
        out[void & body] = (18, 6, 34, 255)
        out[(grow(void) & ~void) & body & ~rim] = (*white, 255)
    return out


def build():
    out = {}
    for el in ORDER:
        out['spr_elem_' + el] = ([frame(el, 16, f) for f in range(FRAMES)], (8, 9))
        out['spr_elem_' + el + '_big'] = ([frame(el, 28, f) for f in range(FRAMES)], (14, 16))
    return out


def main():
    out = build()
    if '--preview' in sys.argv:
        cell = 30
        sheet = Image.new('RGBA', (cell * FRAMES * 2 + 8, cell * len(ORDER) + 4), (0, 0, 0, 255))
        grounds = [(44, 62, 44), (86, 96, 70), (70, 66, 60), (32, 40, 52), (92, 84, 66), (40, 40, 44), (120, 120, 112)]
        d = ImageDraw.Draw(sheet)
        for r, el in enumerate(ORDER):
            d.rectangle([0, r * cell, sheet.width, r * cell + cell], fill=grounds[r] + (255,))
            for f in range(FRAMES):
                sheet.alpha_composite(Image.fromarray(out['spr_elem_' + el][0][f], 'RGBA'), (4 + f * 18, r * cell + 7))
                sheet.alpha_composite(Image.fromarray(out['spr_elem_' + el + '_big'][0][f], 'RGBA'), (4 + 6 * 18 + 6 + f * 30, r * cell + 1))
        big = sheet.resize((sheet.width * 4, sheet.height * 4), Image.NEAREST)
        path = Path(os.path.expandvars(r'%LOCALAPPDATA%\FirstGame-Tests\overhaul\elements.png'))
        path.parent.mkdir(parents=True, exist_ok=True)
        big.save(path)
        print('preview:', path)
        return
    from gm_project import Project
    pj = Project()
    for name, (frames, origin) in out.items():
        pj.sprite(name, frames, origin)
    pj.save()
    print('element sprites:', len(out), '| new:', len(pj.added))


if __name__ == '__main__':
    main()
