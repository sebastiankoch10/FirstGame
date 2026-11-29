"""Bake the three miniboss models at their in-game size (1 art pixel = 1 world pixel), derived from the one golem
model `spr_fg_boss_golem` (384 px frames, read only): each miniboss gets its own palette and, for the thorn keeper,
thorn spikes along the upper silhouette. Until 28.11. both minibosses were this model scaled x0.33 on the GPU.

  python tests/tools/bosses/build_minibosses.py            # spr_mini_sentinel / _warden / _thornkeeper (3 frames each)
  python tests/tools/bosses/build_minibosses.py --preview  # contact sheet only, nothing written to the project

Frames (order of the source): 0 stand, 1 step (walk, recovery), 2 both fists raised (wind-up). Origin: feet centre. Heights must match `boss_mini_config`
in scripts/boss_combat. The derived looks are an interim identity; own miniboss art is Roadmap 9.
"""
from __future__ import annotations

import math
import os
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'art'))
sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'levels'))
import pixelize as P  # noqa: E402
import json, re  # noqa: E402


def load(sprite: str):
    """Frames and origin of a project sprite (was in build_boss_baked.py, removed 29.11.2026)."""
    d = ROOT / 'sprites' / sprite
    yy = json.loads(re.sub(r',(\s*[}\]])', r'\1', (d / f'{sprite}.yy').read_text(encoding='utf-8')))
    frames = [Image.open(d / f"{f['name']}.png").convert('RGBA') for f in yy['frames']]
    return frames, (yy['sequence']['xorigin'], yy['sequence']['yorigin'])



SOURCE = 'spr_fg_boss_golem'
SRC_HEIGHT = 330          # the figure spans about 330 px of the 384 px frame
SRC_ORIGIN = (192, 360)   # feet centre in the source frame (same as boss_body_mask)
# visual height in world pixels (keep in sync with boss_mini_config in scripts/boss_combat)
VARIANTS = {'sentinel': 116, 'warden': 130, 'thornkeeper': 146}


def rgb_to_hsv(a):
    r, g, b = a[..., 0] / 255.0, a[..., 1] / 255.0, a[..., 2] / 255.0
    mx, mn = np.maximum(np.maximum(r, g), b), np.minimum(np.minimum(r, g), b)
    d = mx - mn
    h = np.zeros_like(mx)
    m = d > 1e-6
    rc = np.where(m & (mx == r), ((g - b) / np.where(m, d, 1)) % 6, 0)
    gc = np.where(m & (mx == g) & (mx != r), (b - r) / np.where(m, d, 1) + 2, 0)
    bc = np.where(m & (mx == b) & (mx != r) & (mx != g), (r - g) / np.where(m, d, 1) + 4, 0)
    h = (rc + gc + bc) * 60 % 360
    s = np.where(mx > 1e-6, d / np.where(mx > 1e-6, mx, 1), 0)
    return h, s, mx


def hsv_to_rgb(h, s, v):
    c = v * s
    x = c * (1 - np.abs((h / 60) % 2 - 1))
    m = v - c
    z = np.zeros_like(h)
    k = (h // 60).astype(int) % 6
    r = np.choose(k, [c, x, z, z, x, c]) + m
    g = np.choose(k, [x, c, c, x, z, z]) + m
    b = np.choose(k, [z, z, x, c, c, x]) + m
    return np.stack([r, g, b], -1)


def recolour(im: Image.Image, rules: dict) -> Image.Image:
    """Remap the four material classes of the golem (glow, moss, wood, stone) to another palette."""
    a = np.asarray(im).astype(np.float64)
    h, s, v = rgb_to_hsv(a)
    glow = (h >= 150) & (h < 215) & (s > .35) & (v > .5)
    moss = (h >= 55) & (h < 150) & (s > .22) & ~glow
    wood = (h >= 8) & (h < 55) & (s > .25)
    stone = ~(glow | moss | wood)
    nh, ns, nv = h.copy(), s.copy(), v.copy()
    for name, mask in (('glow', glow), ('moss', moss), ('wood', wood), ('stone', stone)):
        r = rules.get(name)
        if r is None:
            continue
        if 'h' in r:
            nh[mask] = (r['h'] + (h[mask] - r.get('h0', h[mask])) * r.get('spread', 0)) % 360 if 'h0' in r else r['h']
        if 'smin' in r:
            ns[mask] = np.maximum(ns[mask], r['smin'])
        ns[mask] = np.clip(ns[mask] * r.get('s', 1), 0, 1)
        nv[mask] = np.clip(nv[mask] * r.get('v', 1), 0, 1)
    out = a.copy()
    out[..., :3] = np.clip(hsv_to_rgb(nh, ns, nv) * 255, 0, 255)
    return Image.fromarray(out.astype(np.uint8), 'RGBA')


def thorns(im: Image.Image, seed: int) -> Image.Image:
    """Thorn spikes behind the upper silhouette: one per angle bin, pointing away from the body centre."""
    a = np.asarray(im)
    alpha = a[..., 3] > 96
    ys, xs = np.nonzero(alpha)
    cx, cy = xs.mean(), ys.mean() + 10
    rng = np.random.default_rng(seed)
    layer = Image.new('RGBA', im.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    bins = 15
    for i in range(bins):
        ang = math.radians(18 + (144 / (bins - 1)) * i)  # 18..162 degrees, measured upwards
        dx, dy = math.cos(ang), -math.sin(ang)
        # farthest opaque pixel along the ray
        far = None
        for t in range(10, 230):
            x, y = int(round(cx + dx * t)), int(round(cy + dy * t))
            if 0 <= x < im.width and 0 <= y < im.height and alpha[y, x]:
                far = t
        if far is None:
            continue
        ln = float(rng.uniform(24, 44)) * (1.0 if i % 2 == 0 else .72)
        skew = float(rng.uniform(-.22, .22))
        ddx, ddy = math.cos(ang + skew), -math.sin(ang + skew)
        bx, by = cx + dx * (far - 9), cy + dy * (far - 9)
        tx, ty = bx + ddx * (ln + 9), by + ddy * (ln + 9)
        px, py = -dy, dx
        w = 7.5 if i % 2 == 0 else 5.5
        d.polygon([(bx + px * w, by + py * w), (bx - px * w, by - py * w), (tx, ty)], fill=(52, 20, 28, 255))
        d.line([(bx + px * (w - 2), by + py * (w - 2)), (tx, ty)], fill=(150, 56, 60, 255), width=2)
        d.line([(bx - px * (w - 3), by - py * (w - 3)), (tx, ty)], fill=(30, 10, 16, 255), width=1)
    layer.alpha_composite(im)
    return layer


RULES = {
    'sentinel': None,  # the forest guardian keeps the original moss green and cyan runes
    # rune guardian: cold slate stone, pale blue lichen, violet runes
    'warden': {'glow': {'h': 288, 's': 1.0, 'v': 1.05}, 'moss': {'h': 208, 's': .5, 'v': .98},
               'wood': {'h': 246, 's': .55, 'v': .8}, 'stone': {'h': 226, 'smin': .2, 's': 1.0, 'v': .9}},
    # thorn keeper: dark bark, dry olive growth, crimson vines, ember runes
    'thornkeeper': {'glow': {'h': 24, 's': 1.0, 'v': 1.0}, 'moss': {'h': 78, 's': .62, 'v': .5},
                    'wood': {'h': 352, 's': .95, 'v': .72}, 'stone': {'h': 28, 'smin': .24, 's': 1.0, 'v': .6}},
}


def build():
    frames, _ = load(SOURCE)
    out = {}
    for name, height in VARIANTS.items():
        s = height / SRC_HEIGHT
        src = [f if RULES[name] is None else recolour(f, RULES[name]) for f in frames]
        if name == 'thornkeeper':
            src = [thorns(f, 7 + i) for i, f in enumerate(src)]
        small = [P.sharpen(P.premul_down(f, s)) for f in src]
        pal = P.palette_of(small, 40)
        baked = [P.outline(P.quantize(f, pal)) for f in small]
        out[name] = (baked, (round(SRC_ORIGIN[0] * s), round(SRC_ORIGIN[1] * s)))
    return out


def main():
    out = build()
    if '--preview' in sys.argv:
        w = sum(sum(f.width for f in v[0]) + 12 for v in out.values())
        h = max(f.height for v in out.values() for f in v[0]) + 16
        sheet = Image.new('RGBA', (w, h), (44, 62, 44, 255))
        x = 6
        for name, (frames, origin) in out.items():
            for f in frames:
                sheet.alpha_composite(f, (x, h - 8 - f.height))
                x += f.width
            x += 12
        big = sheet.resize((sheet.width * 3, sheet.height * 3), Image.NEAREST)
        path = Path(os.path.expandvars(r'%LOCALAPPDATA%\FirstGame-Tests\overhaul\minibosses.png'))
        path.parent.mkdir(parents=True, exist_ok=True)
        big.save(path)
        print('preview:', path, {k: (v[0][0].size, v[1]) for k, v in out.items()})
        return
    from gm_project import Project
    pj = Project()
    for name, (frames, origin) in out.items():
        pj.sprite('spr_mini_' + name, [np.asarray(f) for f in frames], origin)
    pj.save()
    print('minibosses baked:', {k: (v[0][0].size, v[1]) for k, v in out.items()}, '| new:', len(pj.added))


if __name__ == '__main__':
    main()
