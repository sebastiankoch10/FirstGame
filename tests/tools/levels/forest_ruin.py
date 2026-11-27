"""Forest ruin kit for Dynamic World Progression (level 1): thorn thickets, fallen log, root carpet, ruin floor, boss seal.

  python tests/tools/levels/forest_ruin.py            # build sprites into the project (texture group Level_Ruin)
  python tests/tools/levels/forest_ruin.py --preview  # only write a contact sheet to %LOCALAPPDATA%/FirstGame-Tests/overhaul/ruin_kit.png

Everything is derived from the existing forest set (spr_master_*: shrubs, paving, palette) plus pixel-drawn vines, roots and
stone, so the new pieces match the painted forest. The source sprites are only read, never changed. Standing props use the
forest prop canvas (256x320, origin 128/304); ground pieces have their own size. Reusable later for a ruin level.
"""
from __future__ import annotations

import argparse
import math
import os
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(Path(__file__).resolve().parent))

GROUP = 'Level_Ruin'
W, H, OX, OY = 256, 320, 128, 304


def src(name: str) -> Image.Image:
    f = [p for p in (ROOT / 'sprites' / name).glob('*.png')][0]
    return Image.open(f).convert('RGBA')


def crop_bbox(im: Image.Image) -> Image.Image:
    a = np.asarray(im)
    ys, xs = np.where(a[..., 3] > 10)
    return im.crop((xs.min(), ys.min(), xs.max() + 1, ys.max() + 1))


def tint(im: Image.Image, mul=(1.0, 1.0, 1.0), sat=1.0, add=(0, 0, 0)) -> Image.Image:
    a = np.asarray(im).astype(np.float32)
    rgb = a[..., :3]
    grey = rgb.mean(axis=2, keepdims=True)
    rgb = grey + (rgb - grey) * sat
    rgb = rgb * np.array(mul, dtype=np.float32) + np.array(add, dtype=np.float32)
    out = np.concatenate([np.clip(rgb, 0, 255), a[..., 3:]], axis=2).astype(np.uint8)
    return Image.fromarray(out, 'RGBA')


def hard_alpha(im: Image.Image, cut=96) -> Image.Image:
    """Pixel art: no soft edges after compositing."""
    a = np.asarray(im).copy()
    a[..., 3] = np.where(a[..., 3] >= cut, 255, 0)
    return Image.fromarray(a, 'RGBA')


def paste(dst: Image.Image, piece: Image.Image, cx: int, base_y: int, mirror=False):
    if mirror:
        piece = piece.transpose(Image.FLIP_LEFT_RIGHT)
    dst.alpha_composite(piece, (int(cx - piece.width // 2), int(base_y - piece.height)))


BARK_D, BARK, BARK_L = (34, 22, 18), (86, 56, 38), (132, 94, 62)
THORN_L, THORN_D = (196, 176, 142), (58, 36, 28)
LEAF = [(150, 40, 36), (196, 62, 44), (116, 30, 30)]
MOSS = [(64, 92, 46), (88, 118, 54), (48, 70, 40)]


def bezier(p0, p1, p2, n):
    for i in range(n + 1):
        t = i / n
        yield ((1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * p1[0] + t * t * p2[0], (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * p1[1] + t * t * p2[1])


def vine(d: ImageDraw.ImageDraw, rng, p0, p1, p2, thick=3, leaves=True):
    pts = list(bezier(p0, p1, p2, 64))  # dense sampling: a continuous stroke, no chain of blocks
    for (x, y) in pts:  # dark body
        d.rectangle([x - thick // 2 - 1, y - thick // 2 - 1, x + (thick - 1) // 2 + 1, y + (thick - 1) // 2 + 1], fill=BARK_D)
    for (x, y) in pts:
        d.rectangle([x - thick // 2, y - thick // 2, x + (thick - 1) // 2, y + (thick - 1) // 2], fill=BARK)
    for (x, y) in pts[::2]:
        d.point((x - thick // 2, y - thick // 2), fill=BARK_L)
    for i in range(4, len(pts) - 2, 7):  # thorns, alternating sides
        x, y = pts[i]
        nx, ny = pts[i + 1][0] - pts[i - 1][0], pts[i + 1][1] - pts[i - 1][1]
        ln = math.hypot(nx, ny) or 1
        sx, sy = -ny / ln, nx / ln
        s = 1 if (i // 7) % 2 == 0 else -1
        tx, ty = x + sx * s * (thick + 5), y + sy * s * (thick + 5) - 1
        d.line([(x + sx * s * thick, y + sy * s * thick), (tx, ty)], fill=THORN_D, width=2)
        d.line([(x + sx * s * (thick + 2), y + sy * s * (thick + 2)), (tx, ty)], fill=THORN_L, width=1)
    if leaves:
        for (x, y) in pts[8::11]:
            if rng.random() < .55:
                c = LEAF[rng.integers(0, 3)]
                ox, oy = int(rng.integers(-5, 6)), int(rng.integers(-5, 4))
                d.rectangle([x + ox, y + oy, x + ox + 2, y + oy + 1], fill=c)
                d.point((x + ox + 1, y + oy - 1), fill=LEAF[1])


def thicket(seed: int) -> Image.Image:
    """Dense bramble mound: dark undergrowth of the forest shrubs, bound by thick thorn vines (blocks movement)."""
    rng = np.random.default_rng(seed)
    im = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    shrubs = [crop_bbox(src(n)) for n in ('spr_master_redshrub', 'spr_master_goldbush', 'spr_master_ferns')]
    dark = [tint(s, (.40, .50, .42), .30) for s in shrubs]       # deep undergrowth
    mid = [tint(s, (.56, .64, .50), .42) for s in shrubs]
    front = [tint(s, (.66, .72, .56), .5) for s in shrubs]

    def mound(x):  # height factor of the mound at x (tapers to the sides)
        return max(0.0, 1 - ((x - 128) / 104) ** 2) ** .5

    for i in range(8):  # back row: wide dark mass
        x = 48 + i * 23 + int(rng.integers(-5, 6)); k = mound(x)
        s = dark[int(rng.integers(0, 3))]
        s = s.resize((int(s.width * 1.3), max(8, int(s.height * (0.7 + 0.85 * k)))), Image.NEAREST)
        paste(im, s, x, 268 + int(rng.integers(-6, 4)), bool(rng.integers(0, 2)))
    d = ImageDraw.Draw(im)
    for i in range(4):  # tall arching vines behind the front bushes
        x0 = int(rng.integers(52, 190)); x2 = int(np.clip(x0 + rng.integers(-80, 81), 44, 212))
        vine(d, rng, (x0, 286), ((x0 + x2) / 2 + rng.integers(-24, 25), 168 + rng.integers(-20, 30)), (x2, 290), thick=2)
    for i in range(6):  # middle row
        x = 56 + i * 29 + int(rng.integers(-6, 7)); k = mound(x)
        s = mid[int(rng.integers(0, 3))]
        s = s.resize((int(s.width * 1.12), max(8, int(s.height * (0.75 + 0.5 * k)))), Image.NEAREST)
        paste(im, s, x, 288 + int(rng.integers(-5, 4)), bool(rng.integers(0, 2)))
    for i in range(4):  # front tufts
        paste(im, front[int(rng.integers(0, 3))], 66 + i * 42 + int(rng.integers(-8, 9)), 304, bool(rng.integers(0, 2)))
    d = ImageDraw.Draw(im)
    for i in range(5):  # bold thorn loops across the front: the readable "do not enter"
        x0 = int(rng.integers(40, 150)); x2 = int(np.clip(x0 + rng.integers(56, 110), 60, 222))
        vine(d, rng, (x0, 300), ((x0 + x2) / 2 + rng.integers(-10, 11), 214 + rng.integers(-22, 24)), (x2, 302), thick=2, leaves=False)
    for i in range(3):
        x0 = int(rng.integers(50, 170)); x2 = int(np.clip(x0 + rng.integers(30, 70), 60, 216))
        vine(d, rng, (x0, 302), ((x0 + x2) / 2, 262 + rng.integers(-10, 10)), (x2, 303), thick=1)
    return hard_alpha(im)


def roots(seed: int, w=256, h=176) -> Image.Image:
    """Ground carpet of creeping roots (flat, top-down squashed)."""
    rng = np.random.default_rng(seed)
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    for i in range(18):
        a = rng.uniform(0, math.tau)
        x, y = w / 2 + math.cos(a) * rng.uniform(0, 40), h / 2 + math.sin(a) * rng.uniform(0, 22)
        th = float(rng.uniform(4.5, 7.5))
        for s in range(int(rng.integers(16, 30))):
            a += rng.uniform(-.5, .5)
            nx, ny = x + math.cos(a) * 6, y + math.sin(a) * 3.6
            if not (8 < nx < w - 8 and 8 < ny < h - 8):
                break
            t = max(1, int(round(th)))
            d.line([(x, y + 1), (nx, ny + 1)], fill=BARK_D, width=t + 2)
            d.line([(x, y), (nx, ny)], fill=BARK, width=t)
            if t >= 2:
                d.line([(x, y - 1), (nx, ny - 1)], fill=BARK_L, width=1)
            if s % 4 == 3 and rng.random() < .7:  # thorn
                d.line([(nx, ny), (nx + rng.integers(-3, 4), ny - 4)], fill=THORN_D, width=1)
                d.point((nx, ny - 4), fill=THORN_L)
            x, y, th = nx, ny, th * .94
    return hard_alpha(im)


def log_prop(seed: int) -> Image.Image:
    rng = np.random.default_rng(seed)
    im = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    x0, x1, yc, r = 22, 226, 276, 24
    for y in range(-r, r + 1):  # lying trunk, lit from above
        k = y / r
        half = math.sqrt(max(0, 1 - k * k))
        c = BARK_L if k < -.55 else (BARK if k < .35 else BARK_D)
        if abs(k) > .93:
            c = BARK_D
        d.line([(x0 + (1 - half) * 6, yc + y), (x1 - (1 - half) * 4, yc + y)], fill=c)
    for i in range(46):  # bark streaks
        x = int(rng.integers(x0 + 6, x1 - 16)); y = int(rng.integers(-r + 3, r - 2)); ln = int(rng.integers(6, 22))
        d.line([(x, yc + y), (x + ln, yc + y)], fill=BARK_D if rng.random() < .6 else BARK_L)
    d.ellipse([x1 - 13, yc - r, x1 + 9, yc + r], fill=(122, 92, 60), outline=BARK_D)  # cut end with rings
    d.ellipse([x1 - 8, yc - r + 7, x1 + 4, yc + r - 7], outline=(92, 64, 42))
    d.ellipse([x1 - 4, yc - 7, x1, yc + 7], outline=(78, 52, 36))
    for i in range(7):  # torn root end on the left
        a = math.pi + rng.uniform(-1.0, 1.0)
        x, y = x0 + 6, yc + rng.integers(-14, 15)
        for s in range(int(rng.integers(4, 9))):
            a += rng.uniform(-.4, .4)
            nx, ny = x + math.cos(a) * 5, y + math.sin(a) * 4
            d.line([(x, y), (nx, ny)], fill=BARK_D, width=3); d.line([(x, y), (nx, ny)], fill=BARK, width=1)
            x, y = nx, ny
    for i in range(26):  # moss on top
        x = int(rng.integers(x0 + 10, x1 - 20)); c = MOSS[int(rng.integers(0, 3))]
        y0 = yc - r + int(rng.integers(0, 6))
        d.rectangle([x, y0, x + int(rng.integers(2, 7)), y0 + int(rng.integers(0, 3))], fill=c)
    shrubs = [crop_bbox(src(n)) for n in ('spr_master_ferns', 'spr_master_redshrub')]
    paste(im, tint(shrubs[0], (.8, .86, .7), .7), 70, 304); paste(im, tint(shrubs[1], (.7, .74, .6), .6), 176, 304, True)
    d = ImageDraw.Draw(im)
    vine(d, rng, (40, 300), (96, 226), (150, 300), thick=2)
    vine(d, rng, (120, 302), (176, 236), (226, 300), thick=2)
    return hard_alpha(im)


def ruin_floor(seed: int, size=512) -> Image.Image:
    """Tileable flagstone floor: stones of the forest paving, wrapped at the borders, over dark earth with moss."""
    rng = np.random.default_rng(seed)
    g = src('spr_master_ground').resize((size, size), Image.NEAREST)
    base = tint(g, (.62, .62, .62), .45)
    st = np.asarray(crop_bbox(src('spr_master_paving'))).astype(np.float32)
    red = (st[..., 0] > st[..., 1] * 1.18) & (st[..., 3] > 10)   # ivy leaves on the source stones -> plain stone
    grey = st[..., :3].mean(axis=2)
    for c in range(3):
        st[..., c] = np.where(red, np.minimum(grey * .82, 120), st[..., c])
    stones = tint(Image.fromarray(st.astype(np.uint8), 'RGBA'), (.74, .76, .76), .4)
    im = base.copy()
    sw, sh = stones.width - 14, stones.height - 16
    row = 0
    y = -sh // 2
    while y < size + sh:
        x = -sw + (row % 2) * (sw // 2)
        while x < size + sw:
            s = stones if rng.random() < .5 else stones.transpose(Image.FLIP_LEFT_RIGHT)
            k = float(rng.uniform(.84, 1.03)); s = tint(s, (k, k, k), 1.0)
            jx, jy = int(rng.integers(-4, 5)), int(rng.integers(-3, 4))
            for wx in (-size, 0, size):
                for wy in (-size, 0, size):
                    px, py = x + jx + wx, y + jy + wy
                    if px < size and py < size and px + s.width > 0 and py + s.height > 0:
                        im.paste(s, (px, py), s)
            x += sw
        y += sh
        row += 1
    d = ImageDraw.Draw(im)
    for i in range(150):  # moss in the joints, a few fallen leaves
        x, y = int(rng.integers(0, size)), int(rng.integers(0, size))
        c = MOSS[int(rng.integers(0, 3))] if rng.random() < .93 else LEAF[int(rng.integers(0, 3))]
        d.rectangle([x, y, x + int(rng.integers(1, 4)), y + int(rng.integers(0, 2))], fill=c)
    a = np.asarray(im).copy(); a[..., 3] = 255
    return Image.fromarray(a, 'RGBA')


def ruin_seal(seed: int, w=256, h=160) -> Image.Image:
    """Boss seal in the floor: a ring of worn stones around a rune disc (top-down ellipse)."""
    rng = np.random.default_rng(seed)
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    cx, cy, rx, ry = w / 2, h / 2, 118, 70
    S_D, S_M, S_L = (54, 58, 58), (104, 110, 104), (150, 154, 142)
    d.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=S_D)
    d.ellipse([cx - rx + 3, cy - ry + 2, cx + rx - 3, cy + ry - 3], fill=S_M)
    d.ellipse([cx - rx * .74, cy - ry * .74, cx + rx * .74, cy + ry * .74], fill=S_D)
    d.ellipse([cx - rx * .70, cy - ry * .70, cx + rx * .70, cy + ry * .70], fill=(76, 80, 80))
    for i in range(16):  # ring stones
        a = i * math.tau / 16 + .1
        d.line([(cx + math.cos(a) * rx * .74, cy + math.sin(a) * ry * .74), (cx + math.cos(a) * (rx - 3), cy + math.sin(a) * (ry - 3))], fill=S_D, width=2)
        a2 = a + math.tau / 32
        d.point((cx + math.cos(a2) * rx * .88, cy + math.sin(a2) * ry * .88 - 1), fill=S_L)
        d.point((cx + math.cos(a2) * rx * .86 + 1, cy + math.sin(a2) * ry * .86 - 1), fill=S_L)
    pts = [(cx + math.cos(i * math.tau / 3 - math.pi / 2) * rx * .58, cy + math.sin(i * math.tau / 3 - math.pi / 2) * ry * .58) for i in range(3)]
    for i in range(3):  # carved sigil: triangle with three spokes
        d.line([pts[i], pts[(i + 1) % 3]], fill=S_D, width=3)
        d.line([pts[i], pts[(i + 1) % 3]], fill=(40, 44, 46), width=1)
        d.line([(cx, cy), ((pts[i][0] + pts[(i + 1) % 3][0]) / 2, (pts[i][1] + pts[(i + 1) % 3][1]) / 2)], fill=(40, 44, 46), width=1)
    d.ellipse([cx - rx * .34, cy - ry * .34, cx + rx * .34, cy + ry * .34], outline=S_D)
    d.ellipse([cx - 12, cy - 7, cx + 12, cy + 7], fill=(40, 44, 46), outline=S_L)
    for i in range(40):
        a = rng.uniform(0, math.tau); k = rng.uniform(.2, 1)
        x, y = cx + math.cos(a) * rx * k, cy + math.sin(a) * ry * k
        d.rectangle([x, y, x + int(rng.integers(1, 4)), y + 1], fill=MOSS[int(rng.integers(0, 3))])
    return hard_alpha(im)


def build_all():
    return {
        'spr_dwp_thicket_0': (thicket(11), (OX, OY)),
        'spr_dwp_thicket_1': (thicket(29), (OX, OY)),
        'spr_dwp_log': (log_prop(5), (OX, OY)),
        'spr_dwp_roots': (roots(7), (128, 88)),
        'spr_ruin_floor': (ruin_floor(3), (0, 0)),
        'spr_ruin_seal': (ruin_seal(13), (128, 80)),
    }


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--preview', action='store_true')
    a = ap.parse_args()
    kit = build_all()
    out = Path(os.environ['LOCALAPPDATA']) / 'FirstGame-Tests' / 'overhaul'
    out.mkdir(parents=True, exist_ok=True)
    sheet = Image.new('RGB', (256 * 4 + 512, 512 + 320), (38, 52, 40))
    x = 0
    for n in ('spr_dwp_thicket_0', 'spr_dwp_thicket_1', 'spr_dwp_log'):
        sheet.paste(kit[n][0], (x, 0), kit[n][0]); x += 256
    sheet.paste(kit['spr_dwp_roots'][0], (x, 60), kit['spr_dwp_roots'][0])
    sheet.paste(kit['spr_ruin_floor'][0], (1024, 0))
    sheet.paste(kit['spr_ruin_seal'][0], (1024 + 128, 512 + 80), kit['spr_ruin_seal'][0])
    sheet.save(out / 'ruin_kit.png')
    print(out / 'ruin_kit.png')
    if a.preview:
        return
    import gm_project
    p = gm_project.Project()
    p.ensure_texture_group(GROUP)
    for name, (im, origin) in kit.items():
        p.sprite(name, [np.asarray(im)], origin, texgroup=GROUP)
    p.save()
    print('sprites:', ', '.join(kit), '| new in yyp:', p.added)


if __name__ == '__main__':
    main()
