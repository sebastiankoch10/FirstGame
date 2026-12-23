"""Builds the atlas of a repainted figure with the layout of the old one, plus sheets to look at.

    python atlas.py skeleton_warrior ORDNER [LAUFORDNER]

LAUFORDNER holds the eight walking pictures per view of laufen.py; without it walking keeps the pictures of the old
atlas. ORDNER holds the pictures painted from nachmalen.py. One colour table, taken from the standing pose against the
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
from nachmalen import FEET, FIGURES, Frames

MARGIN = 6                                          # room around the old cell, more with "margin" of the figure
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


def bone_weight(rgb):
    """1 on bright warm pixels, which is bare bone, 0 on cloth, leather and steel."""
    r, g, b = (rgb[..., c].astype(float) for c in range(3))
    return np.clip((g - 95) / 40, 0, 1) * np.clip((r - b - 8) / 16, 0, 1)


def bone_tone(rgb):
    w = bone_weight(rgb)
    return np.array([(rgb[..., c] * w).sum() for c in range(3)]) / max(w.sum(), 1)


def even_bones(rgb, want, have):
    """The model paints bones yellower in the views from behind: pull them to the tone of the standing pose."""
    w = bone_weight(rgb)[..., None]
    gain = (want / want[1]) / (have / have[1])
    return np.clip(rgb * (1 - w) + rgb * gain * w, 0, 255).round().astype(np.uint8)


def sheet(old, frames, anims, size, rows, path):
    w, h = size
    margin = (w - old.meta["cell"][0]) // 2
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
            if new:
                img.alpha_composite(frames[anims[anim][0] + min(n, anims[anim][1] - 1)], (left + x * w, top + y * h))
            else:
                img.alpha_composite(old.cell(anim, min(n, old.meta["anims"][anim][1] - 1)), (left + x * w + margin, top + y * h + margin))
    img.convert("RGB").save(path)


def walk_sheet(frames, anims, size, dirs, path):
    w, h = size
    img = Image.new("RGBA", (8 * w, len(dirs) * h), (110, 110, 90, 255))
    for y, d in enumerate(dirs):
        first, count = anims[f"walk_{d}"]
        for x in range(count):
            img.alpha_composite(frames[first + x], (x * w, y * h))
    img.convert("RGB").save(path)


class Colours:
    """One table for every picture, taken from the standing pose against the chosen painting; a walk of eight pictures
    is corrected with the values of its first picture, so its colours cannot flicker."""

    def __init__(self, figure, out):
        self.spec, self.out, self.kept = FIGURES[figure], out, {}
        standing = solid(cut(out / "idle_down_left_0.png"))
        self.table = colour_table(standing, solid(cut(art_paths.SKELETONS_PAINTED / self.spec["design"])))
        self.bones = bone_tone(self.mapped(standing, self.table))

    @staticmethod
    def mapped(rgb, table):
        return np.stack([table[c][rgb[..., c]] for c in range(3)], -1)

    def apply(self, picture, name, group):
        a = np.asarray(picture).copy()
        a[..., :3] = self.mapped(a[..., :3], self.table)
        part = a[..., 3] > 200
        if group not in self.kept:
            own, like = None, self.spec.get("like", {}).get(name)
            if like:
                own = colour_table(a[part][:, :3], self.mapped(solid(cut(self.out / f"{like}.png")), self.table))
            seen = a[part][:, :3] if own is None else self.mapped(a[part][:, :3], own)
            self.kept[group] = own, bone_tone(seen)
        own, tone = self.kept[group]
        if own is not None:
            a[..., :3] = self.mapped(a[..., :3], own)
        if self.spec.get("even_bones"):
            a[part, :3] = even_bones(a[part][:, :3], self.bones, tone)
        return Image.fromarray(a, "RGBA")


def sole(picture):
    return np.where((np.asarray(picture)[..., 3] > 60).sum(1) > 2)[0][-1]


def to_ground(walk, out, view):
    """How far the walking pictures of a view go down, so that on average the lower foot stands where the figure stands."""
    steps = [sole(Image.open(walk / f"walk_{view}_{n}.png")) for n in range(8)]
    return round(float(sole(cut(out / f"idle_{view}_0.png", crop=False)) - np.mean(steps)))


def main():
    figure, out = sys.argv[1], Path(sys.argv[2])
    walk = Path(sys.argv[3]) if len(sys.argv) > 3 else None
    old = Frames(figure)
    (w, h), (ox, oy), k, cols = old.meta["cell"], old.meta["origin"], old.scale, old.meta["cols"]
    colours = Colours(figure, out)
    margin = FIGURES[figure].get("margin", MARGIN)
    size = (w + 2 * margin, h + 2 * margin)
    x0, y0 = FEET[0] - (ox + margin) * k, FEET[1] - (oy + margin) * k
    frames, anims, done = [], {}, {}
    for anim, (_, count) in old.meta["anims"].items():
        steps = walk is not None and anim.startswith("walk_")
        anims[anim] = [len(frames), 8 if steps else count]
        down = to_ground(walk, out, anim[5:]) if steps else 0
        for n in range(anims[anim][1]):
            name = f"{anim}_{n}" if steps else "%s_%d" % old.same[anim, n]
            if (steps, name) not in done:
                # the whole canvas is kept until the downscale, so nothing moves against the old frame
                picture = Image.open(walk / f"{name}.png") if steps else cut(out / f"{name}.png", crop=False)
                big = Image.new("RGBA", (2048, 2048))
                big.paste(colours.apply(picture, name if not steps else f"{anim}_0", (steps, anim if steps else name)), (512, 512 + down))
                box = (x0 + 512, y0 + 512, x0 + 512 + size[0] * k, y0 + 512 + size[1] * k)
                done[steps, name] = big.convert("RGBa").resize(size, Image.LANCZOS, box=box).convert("RGBA")
            frames.append(done[steps, name])
    rows = (len(frames) - 1) // cols + 1
    atlas = Image.new("RGBA", (cols * size[0], rows * size[1]))
    for i, f in enumerate(frames):
        atlas.paste(f, ((i % cols) * size[0], (i // cols) * size[1]))
        edge = np.asarray(f)[..., 3] > 20
        if edge[0].any() or edge[-1].any() or edge[:, 0].any() or edge[:, -1].any():
            print("am Zellrand:", [a for a, (s, c) in anims.items() if s <= i < s + c][0], i)
    atlas.save(out / f"{figure}.png")
    meta = dict(old.meta, cell=list(size), origin=[ox + margin, oy + margin], rows=rows, anims=anims)
    (out / f"{figure}.json").write_text(json.dumps(meta), encoding="utf-8")
    sheet(old, frames, anims, size, [("down_left", False, "alt"), ("down_left", True, "neu")], out / "vergleich.png")
    sheet(old, frames, anims, size, [(d, True, NAMES[d]) for d in old.meta["dirs"]], out / "alle_richtungen.png")
    if walk:
        walk_sheet(frames, anims, size, old.meta["dirs"], out / "laufen.png")
    print(len(frames), "Bilder,", out / f"{figure}.png")


if __name__ == "__main__":
    main()
