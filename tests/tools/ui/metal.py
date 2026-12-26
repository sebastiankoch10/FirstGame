"""The metal of the interface (user 26.12.2026, "1 Gemalt"): the painted frame and ring of the local image AI, cut free
and made into pieces of any size.

    python tests/tools/ui/metal.py        godot/assets/ui/metal_*.png, slate.png (then tests/tools/godot/run.py import)

metal_frame_l, _m, _s   a frame whose corners stay and whose bars repeat (Ui.metal draws it round any box): windows,
                        cards, small boxes. Its box begins INSET[size] pixels inside the picture.
metal_gem_l, _m         the stone in the middle of the upper bar
metal_ring              the ring of the life globe with its two dragons, metal_ring_plain the same without them,
                        metal_ring_s that one small (places of the world map, runes)
slate                   the dark stone behind the windows, repeats without a seam
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage as nd

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tests" / "tools" / "assets"))
import art_paths as AP  # noqa: E402

OUT = ROOT / "godot" / "assets" / "ui"
BOX = (172, 148, 864, 900)          # the frame in its painting
CORNER = 200                        # a corner with its leaves
TOP, LEFT = (638, 658), (352, 424)  # a plain stretch of the upper and the left bar
GEM = (436, 126, 590, 246)
SIZES = {"l": 0.46, "m": 0.36, "s": 0.2}
BAR = 128                           # length of the repeating bar; mirrored in itself, so it has no seam
TONE = np.array([0.80, 0.76, 0.72])


def frame_free():
    im = np.asarray(Image.open(AP.UI_METAL / "rahmen_1.png").convert("RGB")).astype(float)
    dark = nd.gaussian_filter(im.max(2), 1.0) < 30
    lab, _ = nd.label(dark)
    keep = {lab[y, x] for x, y in ((5, 512), (1018, 512), (512, 1018), (512, 560), (100, 100), (920, 960), (512, 60))} - {0}
    solid = ~np.isin(lab, list(keep))
    solid = nd.binary_closing(np.pad(solid, 20), nd.generate_binary_structure(2, 1), iterations=11)[20:-20, 20:-20]
    solid = nd.binary_opening(solid, iterations=2)
    a = np.clip((nd.gaussian_filter(solid.astype(float), 1.1) - 0.35) / 0.5, 0, 1)
    x0, y0, x1, y1 = BOX[0], GEM[1], BOX[2], BOX[3]
    a[:y0] = a[y1:] = 0
    a[:, :x0] = a[:, x1:] = 0
    return Image.fromarray(np.dstack([im * TONE, a * 255]).clip(0, 255).astype(np.uint8), "RGBA")


def small(im, k):
    """Smaller with its alpha weighed in: no dark edge from the clear pixels."""
    a = np.asarray(im).astype(np.float32)
    pre = np.dstack([a[..., :3] * a[..., 3:] / 255, a[..., 3]])
    w, h = max(1, round(im.width * k)), max(1, round(im.height * k))
    ch = [np.asarray(Image.fromarray(pre[..., c]).resize((w, h), Image.LANCZOS)) for c in range(4)]
    al = np.clip(ch[3], 0, 255)
    rgb = np.dstack(ch[:3]) * 255 / np.maximum(al, 1)[..., None]
    return Image.fromarray(np.dstack([rgb, al]).clip(0, 255).astype(np.uint8), "RGBA")


def bar(piece, axis, rng):
    """The middle profile of a plain bar along its length, a little brushed; mirrored, so it repeats."""
    a = np.asarray(piece).astype(float)
    a = np.repeat(np.median(a, axis=axis, keepdims=True), BAR // 2, axis=axis)
    r = nd.gaussian_filter(rng.normal(size=a.shape[:2]), (1.2, 9) if axis == 1 else (9, 1.2))
    a[..., :3] *= (r / r.std() * 0.05 + 1)[..., None]
    a = np.concatenate([a, np.flip(a, axis)], axis)
    return Image.fromarray(a.clip(0, 255).astype(np.uint8), "RGBA")


def nine(free, k):
    x0, y0, _x1, _y1 = BOX
    rng = np.random.default_rng(4)
    c = small(free.crop((x0, y0, x0 + CORNER, y0 + CORNER)), k)
    top = bar(small(free.crop((TOP[0], y0, TOP[1], y0 + CORNER)), k), 1, rng)
    left = bar(small(free.crop((x0, LEFT[0], x0 + CORNER, LEFT[1])), k), 0, rng)
    n = c.width
    s = 2 * n + BAR
    o = Image.new("RGBA", (s, s))
    h, v = Image.FLIP_LEFT_RIGHT, Image.FLIP_TOP_BOTTOM
    low = np.asarray(top.transpose(v)).astype(float)
    low[..., :3] *= 0.62                       # the lower bar lies in its own shadow
    o.paste(top, (n, 0))
    o.paste(Image.fromarray(low.astype(np.uint8), "RGBA"), (n, s - n))
    o.paste(left, (0, n))
    o.paste(left.transpose(h), (s - n, n))
    for im, at in ((c, (0, 0)), (c.transpose(h), (s - n, 0)), (c.transpose(v), (0, s - n)), (c.transpose(h).transpose(v), (s - n, s - n))):
        o.paste(im, at)
    return o


def ring(dragons):
    """The ring of the globe, cut free: all outside its outline and inside its hole is clear."""
    im = np.asarray(Image.open(AP.UI_METAL / "kugel.png").convert("RGB")).astype(float)
    dark = nd.gaussian_filter(im.max(2), 1.0) < 26
    lab, _ = nd.label(dark)
    solid = ~np.isin(lab, [lab[5, 5], lab[490, 512]])
    solid = nd.binary_opening(nd.binary_closing(solid, iterations=6), iterations=2)
    a = np.clip((nd.gaussian_filter(solid.astype(float), 1.1) - 0.35) / 0.5, 0, 1)
    if not dragons:
        # the plain ring: its upper half turned over the lower one
        half = 494
        im[half:half + 400] = im[half - 400:half][::-1] * 0.72
        a[half:half + 400] = a[half - 400:half][::-1]
        a[half + 400:] = 0
    out = Image.fromarray(np.dstack([im * 0.92, a * 255]).clip(0, 255).astype(np.uint8), "RGBA")
    return out.crop((92, 84, 932, 904))        # the hole's middle lies at 420, 411 (radius 286) of this cut


def slate(n=512):
    """Dark stone: worn plates of several grains, lit from above, without a seam."""
    rng = np.random.default_rng(12)
    h = np.zeros((n, n))
    for s, w in ((42, 1.0), (17, 0.5), (6, 0.26), (2, 0.12), (0.8, 0.05)):
        g = nd.gaussian_filter(rng.normal(size=(n, n)), (s * 0.7, s), mode="wrap")
        h += g / g.std() * w
    light = np.roll(h, 1, 0) - np.roll(h, -1, 0)
    light = light / light.std()
    base = np.array([17.0, 19.0, 26.0])
    v = 1 + 0.11 * light + 0.07 * (h - h.mean()) / h.std()
    return Image.fromarray((base[None, None] * v[..., None]).clip(0, 255).astype(np.uint8), "RGB")


def main():
    free = frame_free()
    for name, k in SIZES.items():
        nine(free, k).save(OUT / f"metal_frame_{name}.png", optimize=True)
        if name != "s":
            small(free.crop(GEM), k).save(OUT / f"metal_gem_{name}.png", optimize=True)
    small(ring(True), 0.29).save(OUT / "metal_ring.png", optimize=True)
    small(ring(False), 0.22).save(OUT / "metal_ring_plain.png", optimize=True)
    small(ring(False), 0.095).save(OUT / "metal_ring_s.png", optimize=True)
    slate().save(OUT / "slate.png", optimize=True)
    for f in sorted(OUT.glob("metal_*.png")) + [OUT / "slate.png"]:
        print(f.name, Image.open(f).size)


if __name__ == "__main__":
    main()
