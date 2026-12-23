"""Cuts a figure painted on a flat background free and puts it at game size next to the skeleton warrior.

    python freistellen.py AUSGABEORDNER BILD:HOEHE [BILD:HOEHE ...]
"""
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

ATLAS = Path(__file__).resolve().parents[3] / "godot" / "assets" / "figures"


def flooded(free):
    """The part of free that hangs together with the border of the picture."""
    seen = np.zeros(free.shape, bool)
    seen[0], seen[-1], seen[:, 0], seen[:, -1] = free[0], free[-1], free[:, 0], free[:, -1]
    runs = []
    for turned in (free, free.T):                   # numbers of the unbroken runs in every row and in every column
        start = turned.copy()
        start[:, 1:] &= ~turned[:, :-1]
        runs.append(np.where(turned, np.cumsum(start).reshape(turned.shape), 0))
    count = 0
    while seen.sum() != count:
        count = seen.sum()
        for run, view in ((runs[0], seen), (runs[1], seen.T)):
            hit = np.zeros(run.max() + 1, bool)
            hit[run[view]] = True
            hit[0] = False
            view |= hit[run]
    return seen


def cut(path, crop=True):
    im = Image.open(path).convert("RGB")
    a = np.asarray(im, float)
    edge = np.concatenate([a[:8].reshape(-1, 3), a[-8:].reshape(-1, 3), a[:, :8].reshape(-1, 3), a[:, -8:].reshape(-1, 3)])
    bg = np.median(edge, 0)
    # background, light rays and cast shadows are all a cool grey; figures are warm or closed by their dark outline,
    # so a flood from the border through cool grey stops at the figure
    soft = np.asarray(im.filter(ImageFilter.MedianFilter(3)), float)
    r, g, b = soft[..., 0], soft[..., 1], soft[..., 2]
    top = soft.max(2)
    sat = (top - soft.min(2)) / np.maximum(top, 1.0)
    # steel is grey as well: the background always has a little green in it, a shadow is neutral, a blade is bluish
    calm = np.asarray(im.filter(ImageFilter.MedianFilter(5)), float)
    green, green_bg = calm[..., 1] - (calm[..., 0] + calm[..., 2]) / 2, bg[1] - (bg[0] + bg[2]) / 2
    grey_green = green > green_bg * 0.4 if green_bg > 4 else np.ones(green.shape, bool)
    cool = (r <= g + 2) & (sat < 0.24) & (top > 70) & (calm[..., 2] - calm[..., 1] < 3)
    out = flooded(cool)
    out |= (np.sqrt(((a - bg) ** 2).sum(2)) < 14) & grey_green      # holes between arm and body
    alpha = Image.fromarray(np.where(out, 0, 255).astype(np.uint8)).filter(ImageFilter.MinFilter(3))
    res = im.convert("RGBA")
    res.putalpha(alpha)
    return res.crop(alpha.getbbox()) if crop else res


def small(img, height):
    k = height / img.height
    return img.convert("RGBa").resize((round(img.width * k), height), Image.LANCZOS).convert("RGBA")


def skeleton():
    d = json.loads((ATLAS / "skeleton_warrior.json").read_text())
    a = Image.open(ATLAS / "skeleton_warrior.png").convert("RGBA")
    i = d["anims"]["idle_down_left"][0]
    w, h = d["cell"]
    c = d.get("cols") or a.width // w
    f = a.crop(((i % c) * w, (i // c) * h, (i % c + 1) * w, (i // c + 1) * h))
    return f.crop(f.getchannel("A").point(lambda v: 255 if v > 24 else 0).getbbox())


def main():
    out = Path(sys.argv[1])
    figs = [skeleton()]
    for n, arg in enumerate(sys.argv[2:]):
        path, height = arg.rsplit(":", 1)
        f = small(cut(path), int(height))
        f.save(out / f"figur{n + 1}.png")
        figs.append(f)
    H = max(f.height for f in figs) + 30
    W = sum(f.width for f in figs) + 30 * (len(figs) + 1)
    row = Image.new("RGBA", (W, H), (110, 110, 90, 255))
    x = 30
    for f in figs:
        row.alpha_composite(f, (x, H - 15 - f.height))
        x += f.width + 30
    row.convert("RGB").resize((W * 3, H * 3), Image.NEAREST).save(out / "neben_dem_skelett.png")


if __name__ == "__main__":
    main()
