"""The runes as set stones (user 26.12.2026: the coloured six-sided chips looked poor): every rune is a polished stone of
its colour in a dark metal setting, its sign cut in and glowing; an empty socket is the setting alone.

    python tests/tools/ui/runes.py            writes godot/assets/ui/rune_<key>.png (128), rune_<key>_s.png (64, for the
                                              fight: bolder sign, simple setting), rune_empty(.|_s).png
    python tests/tools/ui/runes.py sheet FILE a sheet of all of them on dark ground, large and as small as in the fight
"""
import functools
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, str(Path(__file__).resolve().parent))
import metal  # noqa: E402

OUT = metal.OUT
COL = {"faecher": "F2B63A", "echo": "4FB4FF", "salve": "FF7030", "rundum": "B07BFF", "splitter": "D8D2C2", "spur": "5CCB5A",
       "sprung": "2FD8C4", "sog": "6A78FF", "zuender": "FF4030", "riese": "D08A48", "ausweichen": "BFE040", "vergeltung": "FF5AA4",
       "blut": "D8203F", "schutz": "86B4E6"}
N = 512                                 # the working size; the stone has radius R in it
C = N / 2


def rgb(h):
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)]) / 255.0


def sign(key, k, bold):
    """The sign of a rune as a mask, white on black. Its units are those of a stone of radius 20."""
    im = Image.new("L", (N, N), 0)
    d = ImageDraw.Draw(im)
    w = 3.1 * k * bold
    p = lambda x, y: (C + x * k, C + y * k)  # noqa: E731

    def line(pts, width=w):
        q = [p(*a) for a in pts]
        d.line(q, fill=255, width=round(width), joint="curve")
        for a in q:
            d.ellipse([a[0] - width / 2, a[1] - width / 2, a[0] + width / 2, a[1] + width / 2], fill=255)

    def poly(pts):
        d.polygon([p(*a) for a in pts], fill=255)

    def dot(x, y, r):
        a = p(x, y)
        d.ellipse([a[0] - r * k, a[1] - r * k, a[0] + r * k, a[1] + r * k], fill=255)

    def arc(r, a0, a1, width=w, x=0.0, y=0.0):
        a = p(x, y)
        o = r * k + width / 2
        d.arc([a[0] - o, a[1] - o, a[0] + o, a[1] + o], a0, a1, fill=255, width=round(width))

    def turn(x, y, deg):
        a = np.radians(deg)
        return x * np.cos(a) - y * np.sin(a), x * np.sin(a) + y * np.cos(a)

    if key == "faecher":                # three ways from one
        for a in (-44, 0, 44):          # three blades from one hand
            blade = [(0, -4.5), (2.0 * bold, -11.0), (3.4 * bold, -15.0), (0, -22.0), (-3.4 * bold, -15.0), (-2.0 * bold, -11.0)]
            poly([tuple(np.add((0, 11.5), turn(x, y, a))) for x, y in blade])
    elif key == "echo":                 # out and back
        arc(8.2, -150, 120)
        poly([(-10.5, -7.5), (-1.5, -8.5), (-7.8, 1.2)])
    elif key == "salve":                # three, one after the other
        for i in range(3):
            y = 9.0 - i * 7.6
            line([(-7.5, y), (0, y - 6.2), (7.5, y)], w * 0.95)
    elif key == "rundum":               # to all sides
        for i in range(8):
            line([turn(0, -5.0, i * 45), turn(0, -11.5, i * 45)], w * 0.8)
        dot(0, 0, 2.6)
    elif key == "splitter":             # a shard and what springs off it
        poly([(0, -12.5), (4.6, -2), (0, 3.4), (-4.6, -2)])
        for s in (-1, 1):
            poly([(s * 5.0, 4.0), (s * 11.5, 6.0), (s * 8.0, 11.5)])
        poly([(0, 6.2), (3.0, 12.4), (-3.0, 12.4)])
    elif key == "spur":                 # a trail
        for i in range(4):
            dot(-8.6 + i * 5.6, 8.6 - i * 5.6, 1.9 + i * 0.85)
    elif key == "sprung":               # from one to the next
        line([(-9.5, 6.5), (-3.6, -7), (2.6, 6.5), (8.6, -7)], w * 0.95)
        dot(8.6, -7, 3.7)
    elif key == "sog":                  # a whirl
        for i in range(3):
            pts = []
            for j in range(15):
                t = j / 14
                pts.append(turn(0, -(3.0 + 9.0 * t), i * 120 + t * 150))
            line(pts, w * 0.9)
    elif key == "zuender":              # it bursts
        pts = []
        for i in range(16):
            r = 13.2 if i % 4 == 0 else (9.4 if i % 2 == 0 else 4.8)
            pts.append(turn(0, -r, i * 22.5))
        poly(pts)
    elif key == "riese":                # it grows to all corners
        for a in (0, 90, 180, 270):
            line([turn(4.4, -10.4, a), turn(10.4, -10.4, a), turn(10.4, -4.4, a)], w * 0.95)
        dot(0, 0, 4.6)
    elif key == "ausweichen":           # aside
        for i, x in enumerate((-9.5, -2.0, 5.5)):
            line([(x, -7.5), (x + 6.0, 0), (x, 7.5)], w * (0.7 + 0.15 * i))
    elif key == "vergeltung":           # two blades
        for s in (-1, 1):
            line([(s * 7.6, 8.2), (-s * 8.2, -9.4)], w)
            line([(s * 10.2, 3.0), (s * 3.2, 10.0)], w * 0.85)
    elif key == "blut":                 # a drop
        pts = [(0, -13.0)]
        for i in range(25):
            a = -0.46 + i * (np.pi + 0.92) / 24
            pts.append((7.9 * np.cos(a), 3.6 + 7.9 * np.sin(a)))
        poly(pts)
    elif key == "schutz":               # a shield
        out = [(0, -12), (9.6, -8.4), (9.0, 1.6), (0, 12.2), (-9.0, 1.6), (-9.6, -8.4)]
        line(out + [out[0]], w * 0.95)
        poly([(0, -6.6), (4.8, -4.8), (4.5, 0.8), (0, 6.2), (-4.5, 0.8), (-4.8, -4.8)])
    return np.asarray(im, float) / 255.0


def blur(a, r):
    return np.asarray(Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(r)), float) / 255.0


YY, XX = np.mgrid[0:N, 0:N]
DX, DY = (XX - C) / C, (YY - C) / C
D = np.hypot(DX, DY)
rng = np.random.default_rng(4)


@functools.lru_cache(None)
def cloud(size, seed):
    r = np.random.default_rng(seed).random((size, size))
    return np.asarray(Image.fromarray((r * 255).astype(np.uint8)).resize((N, N), Image.BICUBIC), float) / 255.0


def over(base, alpha, col, a):
    """col with coverage a over base."""
    out = alpha + a * (1 - alpha)
    c = (np.asarray(col) if np.ndim(col) > 1 else np.asarray(col)[None, None]) * a[..., None] + base * (1 - a[..., None])
    return c, np.maximum(alpha, a) if out is None else out


HOLE = 0.735


@functools.lru_cache(None)
def painted_ring():
    im = metal.ring(False)
    im = im.crop(im.getchannel("A").point(lambda v: 255 * (v > 40)).getbbox()).resize((N, N), Image.LANCZOS)
    a = np.asarray(im, float) / 255.0
    a[..., :3] = np.clip(a[..., :3] * 1.15, 0, 1)
    return a


def stone(key, small):
    """A set stone; key None: the empty socket."""
    R = HOLE if not small else 0.80      # of the stone, of half the picture
    img = np.zeros((N, N, 3))
    al = np.zeros((N, N))
    edge = 1.6 / C
    cover = lambda r: np.clip((r - D) / edge + 0.5, 0, 1)  # noqa: E731
    # the setting: a dark metal band, lit from above left, with a thin gold lip towards the stone
    outer = 0.985
    img, al = over(img, al, [0.012, 0.012, 0.018], cover(outer))
    band = cover(outer - 0.03) * (1 - cover(R + 0.005))
    mid = (outer - 0.03 + R) / 2
    half = (outer - 0.03 - R) / 2
    t = np.clip((D - mid) / half, -1, 1)
    ang = np.arctan2(DY, DX)
    light = np.cos(ang - np.radians(-125))
    up = np.sqrt(np.clip(1 - t * t, 0, 1))
    lum = 0.24 + 0.26 * up + 0.34 * np.clip(t * light, -1, 1) + 0.10 * (cloud(150, 7) - 0.5)
    tone = np.array([0.86, 0.80, 0.72])
    img, al = over(img, al, np.clip(lum, 0.03, 1)[..., None] * tone[None, None], band)
    if not small:                       # the large ones lie in the painted ring of the metal kit
        ring = painted_ring()
        img, al = ring[..., :3] * ring[..., 3:], ring[..., 3]
    lip = cover(R + 0.030) * (1 - cover(R))
    img, al = over(img, al, (0.30 + 0.45 * np.clip(-light, -0.4, 1))[..., None] * np.array([1.0, 0.80, 0.48])[None, None], lip * (1.0 if key else 0.75))
    inside = cover(R)
    q = np.clip(D / R, 0, 1)
    if key is None:                     # a hollow: dark, its lower rim catches the light
        deep = 0.050 + 0.055 * np.clip(DY / R, 0, 1) + 0.30 * np.clip(DY / np.maximum(D, 1e-3), 0, 1) * np.clip((q - 0.62) / 0.38, 0, 1) ** 2
        img, al = over(img, al, deep[..., None] * np.array([0.9, 0.92, 1.1])[None, None], inside)
        return img, al
    c = rgb(COL[key])
    nz = np.sqrt(np.clip(1 - q * q, 0, 1))
    nx, ny = DX / R, DY / R
    diff = np.clip(-0.50 * nx - 0.62 * ny + 0.60 * nz, 0, 1)
    veins = 0.72 + 0.56 * cloud(9, 11) * cloud(23, 12) + 0.18 * (cloud(60, 13) - 0.5)
    body = c[None, None] * (0.13 + 0.46 * diff * veins)[..., None]
    body = body + (c ** 0.8)[None, None] * (0.50 * np.clip(0.60 * nx + 0.80 * ny, 0, 1) ** 2 * q ** 2 * veins)[..., None]      # light gathers in its lower edge
    body = body * (1 - 0.72 * np.clip((q - 0.80) / 0.20, 0, 1) ** 2)[..., None]
    # the sign, cut in and full of light
    k = C * R / 20.0 * (1.10 if not small else 1.22)
    m = sign(key, k, 1.0 if not small else 1.28)
    m = blur(m, 1.0)
    s = N / 1024
    dark = np.clip(blur(m, 13 * s) * 2.2, 0, 1)
    body = body * (1 - 0.62 * dark)[..., None]
    halo = blur(m, 40 * s) * 0.75 + blur(m, 16 * s) * 0.55
    body = body + c[None, None] * halo[..., None] * 0.85
    pale = c * 0.30 + 0.72
    cut = np.clip(m - np.roll(m, (-4, -3), (0, 1)), 0, 1)       # its upper edge lies in shadow
    body = body * (1 - m[..., None]) + pale[None, None] * m[..., None]
    body = body * (1 - 0.35 * cut)[..., None]
    # the shine of the polish
    e = np.hypot((nx + 0.24) / 0.62, (ny + 0.60) / 0.27)
    body = body + (np.clip(1 - e, 0, 1) ** 0.8 * (0.42 if not small else 0.30))[..., None]
    img, al = over(img, al, np.clip(body, 0, 1), inside)
    return img, al


def picture(key, small):
    img, al = stone(key, small)
    a = np.dstack([np.clip(img / np.maximum(al, 1e-4)[..., None], 0, 1), al])
    pre = np.dstack([a[..., :3] * a[..., 3:], a[..., 3]])
    size = 64 if small else 128
    f = N // size
    s = pre.reshape(size, f, size, f, 4).mean((1, 3))
    rgb_ = s[..., :3] / np.maximum(s[..., 3:], 1e-4)
    return Image.fromarray((np.dstack([np.clip(rgb_, 0, 1), s[..., 3]]) * 255 + 0.5).astype(np.uint8), "RGBA")


def main():
    if sys.argv[1:2] == ["sheet"]:
        W, H = 14 * 134, 330
        o = Image.new("RGBA", (W, H), (24, 22, 26, 255))
        for i, k in enumerate(list(COL)):
            a = Image.open(OUT / f"rune_{k}.png")
            o.alpha_composite(a, (i * 134 + 3, 8))
            b = Image.open(OUT / f"rune_{k}_s.png").resize((30, 30), Image.LANCZOS)
            o.alpha_composite(b, (i * 134 + 52, 146))
            o.alpha_composite(b.resize((90, 90), Image.NEAREST), (i * 134 + 22, 190))
        for j, n in enumerate(("rune_empty", "rune_empty_s")):
            e = Image.open(OUT / f"{n}.png").resize((36, 36), Image.LANCZOS)
            o.alpha_composite(e, (20 + j * 60, 288))
        o.convert("RGB").save(sys.argv[2])
        return
    for key in [None] + list(COL):
        for small in (False, True):
            picture(key, small).save(OUT / f"rune_{key or 'empty'}{'_s' if small else ''}.png", optimize=True)
    print("runes:", len(COL), "and the empty socket, large and small")


if __name__ == "__main__":
    main()
