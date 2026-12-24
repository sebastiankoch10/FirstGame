"""Palettes and thorns of the three minibosses, all made from the one painted golem (art_paths.GODOT_FIGURES, golem_*):
the forest guardian keeps its colours, the rune guardian and the thorn keeper get their own, the thorn keeper thorns along
its upper silhouette. Read by tests/tools/godot/import_assets.py (pose_frames).
"""
from __future__ import annotations

import math

import numpy as np
from PIL import Image, ImageDraw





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
