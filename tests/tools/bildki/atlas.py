"""Builds the atlas of a repainted figure with the layout of the old one, plus sheets to look at.

    python atlas.py skeleton_warrior ORDNER

ORDNER holds the pictures painted from nachmalen.py. One colour table, taken from the standing pose against the
chosen painting, is used for every frame, so the colours are the same everywhere.
"""
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "assets"))
import art_paths
from freistellen import cut
from nachmalen import FEET, Frames

DESIGN = {"skeleton_warrior": "krieger.png"}
MARGIN = 6                                          # room around the old cell
COLUMNS = [("idle", 0, "Stehen"), ("walk", 0, "Laufen 1"), ("walk", 1, "Laufen 2"), ("attack", 0, "Angriff 1"),
           ("attack", 1, "Angriff 2"), ("hurt", 0, "Treffer"), ("death", 0, "Tod 1"), ("death", 1, "Tod 2")]
NAMES = {"down": "unten", "down_left": "unten links", "left": "links", "up_left": "oben links", "up": "oben",
         "up_right": "oben rechts", "right": "rechts", "down_right": "unten rechts"}


def solid(img):
    a = np.asarray(img)
    return a[a[..., 3] > 200][:, :3]


def colour_table(have, want):
    table = np.zeros((3, 256), np.uint8)
    for c in range(3):
        hv = np.cumsum(np.bincount(have[:, c], minlength=256)) / len(have)
        wv = np.cumsum(np.bincount(want[:, c], minlength=256)) / len(want)
        table[c] = np.clip(np.interp(hv, wv, np.arange(256)) * 0.8 + np.arange(256) * 0.2, 0, 255)
    return table


def sheet(old, frames, size, rows, path):
    w, h = size
    left, top = 170, 40
    font = ImageFont.truetype("C:/Windows/Fonts/segoeui.ttf", 26)
    img = Image.new("RGBA", (left + len(COLUMNS) * w, top + len(rows) * h), (110, 110, 90, 255))
    draw = ImageDraw.Draw(img)
    for x, (_, _, label) in enumerate(COLUMNS):
        draw.text((left + x * w + w // 2, top // 2), label, font=font, fill=(255, 255, 255, 255), anchor="mm")
    for y, (direction, new, label) in enumerate(rows):
        draw.text((12, top + y * h + h // 2), label, font=font, fill=(255, 255, 255, 255), anchor="lm")
        for x, (action, n, _) in enumerate(COLUMNS):
            anim = f"{action}_{direction}"
            n = min(n, old.meta["anims"][anim][1] - 1)
            if new:
                img.alpha_composite(frames[old.index(anim, n)], (left + x * w, top + y * h))
            else:
                img.alpha_composite(old.cell(anim, n), (left + x * w + MARGIN, top + y * h + MARGIN))
    img.convert("RGB").save(path)


def main():
    figure, out = sys.argv[1], Path(sys.argv[2])
    old = Frames(figure)
    (w, h), (ox, oy), k, cols = old.meta["cell"], old.meta["origin"], old.scale, old.meta["cols"]
    table = colour_table(solid(cut(out / "idle_down_left_0.png")), solid(cut(art_paths.SKELETONS_PAINTED / DESIGN[figure])))
    size = (w + 2 * MARGIN, h + 2 * MARGIN)
    x0, y0 = FEET[0] - (ox + MARGIN) * k, FEET[1] - (oy + MARGIN) * k
    frames = {}
    for anim, n in old.names():
        painted = out / f"{anim}_{n}.png"
        # the whole canvas is kept until the downscale, so nothing moves against the old frame
        a = np.asarray(cut(painted, crop=False)).copy()
        for c in range(3):
            a[..., c] = table[c][a[..., c]]
        big = Image.new("RGBA", (2048, 2048))
        big.paste(Image.fromarray(a, "RGBA"), (512, 512))
        box = (x0 + 512, y0 + 512, x0 + 512 + size[0] * k, y0 + 512 + size[1] * k)
        frames[old.index(anim, n)] = big.convert("RGBa").resize(size, Image.LANCZOS, box=box).convert("RGBA")
    rows = max(frames) // cols + 1
    atlas = Image.new("RGBA", (cols * size[0], rows * size[1]))
    for i, f in frames.items():
        atlas.paste(f, ((i % cols) * size[0], (i // cols) * size[1]))
    atlas.save(out / f"{figure}.png")
    meta = dict(old.meta, cell=list(size), origin=[ox + MARGIN, oy + MARGIN], rows=rows)
    (out / f"{figure}.json").write_text(json.dumps(meta), encoding="utf-8")
    sheet(old, frames, size, [("down_left", False, "alt"), ("down_left", True, "neu")], out / "vergleich.png")
    sheet(old, frames, size, [(d, True, NAMES[d]) for d in old.meta["dirs"]], out / "alle_richtungen.png")
    print(len(frames), "Bilder,", out / f"{figure}.png")


if __name__ == "__main__":
    main()
