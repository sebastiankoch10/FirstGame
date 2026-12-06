#!/usr/bin/env python3
"""Import Codex's effect boards of the auto hits and discharges (art_paths.ATTACK_FX_2026_12, 03.12.2026) as sprites.

A board is a concept sheet of 4 rows x 6 columns: rows = element (neutral, fire, ice, lightning), columns = six moments
of the effect, painted (not pixel art) with a far layer, a bright core, a near layer and a ground shadow. The tool:
  - splits the canvas into 4 x 6 equal cells (the boards keep that grid, unlike the figure sheets);
  - cuts each moment along the quietest line near the equal division (a cloud or a ring of the painting may cross it),
    drops separate patches of the neighbouring moment left at the side and lets the outer 10 % of a cell fade (`fade`, more for boards whose mist reaches the cell border);
  - removes the haze some boards have instead of transparency (`key`): a black veil (hero hits 1-3, border alpha
    36-96) by tying alpha to brightness, a light one (Arkanistin hits 4-5) where a pixel is as pale as the veil;
  - scales each board to its size in the game (`size` = cell width in game px, from the reach of the hit) with a
    premultiplied area filter and stores it at that size (STORE 1; melee hits of Held and Samurai at 85 %, SOFT): the
    game draws every board at 1, in the pixel size of the figures (Visuelles Leitbild 8.3, user 05.12.2026; until
    06.12.2026 stored at half size and drawn at 2);
  - writes spr_fx_atk_<class>_<key> with 24 frames (element row x 6 + moment) and its origin on the board's anchor
    (`anchor`, fractions of the cell: where the effect starts or stands).

Directions: the boards show one direction. The game turns directional effects in the ground plane (unsquash, rotate,
squash; scripts/attack_fx), which gives every angle, not only eight; --sheet shows that turn for eight directions.

Not imported (findings of 03.12.2026, the boards need a transparent background or the effect alone):
  arkanistin/hit9 and waldlaeufer/hit4 (nearly opaque white background), waldlaeufer/entladung (a painted landscape),
  samurai/makellos (the figure with a veil). These hits keep their drawn effects.

  python tests/tools/vfx/import_attack_fx.py                import (GameMaker closed)
  python tests/tools/vfx/import_attack_fx.py --sheet DIR    contact sheets per class (frames and eight directions)
  python tests/tools/vfx/import_attack_fx.py --check        compare the project sprites with the boards
"""
from __future__ import annotations

import argparse
import math
import re
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tests" / "tools" / "levels"))
sys.path.insert(0, str(ROOT / "tests" / "tools" / "assets"))

ROWS, COLS = 4, 6
STORE = 1                  # stored at the drawn size: the game draws every board at 1 (user 05.12.2026: the pixel size of the
                           # figures, no scale in the game; until then .5, drawn at 2)
SOFT = .85                 # melee hits of Held and Samurai are 85 % of the board size (user 04.12.2026: the weapon stays
                           # visible); the factor lives here since 06.12.2026, the game no longer scales (ATTACK_FX_HIT_SCALE 1)
SOFT_CLASSES = ("sword", "samurai")
GROUND_K = .8              # vertical squash of the ground plane (the same value as ATTACK_FX_GROUND in scripts/attack_fx)
CLASSES = {"held": "sword", "arkanistin": "mage", "waldlaeufer": "ranger", "samurai": "samurai"}


def B(file, size, anchor, key=None, fade=.1):
    return dict(file=file, size=size, anchor=anchor, key=key, fade=fade)


# key: sprite suffix (hit1-9, dis = discharge of the charge, flaw = flawless discharge; the row is the element)
BOARDS = {
    "sword": {
        "hit1": B("held/hit1", 200, (.5, .62), "dark"), "hit2": B("held/hit2", 180, (.5, .62), "dark"),
        "hit3": B("held/hit3", 170, (.5, .8), "dark"), "hit4": B("held/hit4", 260, (.5, .55)),
        "hit5": B("held/hit5", 250, (.08, .55)), "hit6": B("held/hit6", 260, (.5, .7)),
        "hit7": B("held/hit7", 260, (.5, .6)), "hit8": B("held/hit8", 190, (.15, .8)),
        "hit9": B("held/hit9", 210, (.3, .85)), "dis": B("held/entladung", 300, (.5, .6)),
        "flaw": B("held/makellos", 200, (.5, .75)),
    },
    "mage": {
        "hit1": B("arkanistin/hit1", 130, (.25, .5)), "hit2": B("arkanistin/hit2", 200, (.4, .55)),
        "hit3": B("arkanistin/hit3", 180, (.5, .85)), "hit4": B("arkanistin/hit4", 200, (.5, .75), "light"),
        "hit5": B("arkanistin/hit5", 230, (.1, .5), "light", fade=.16), "hit6": B("arkanistin/hit6", 230, (.5, .7), fade=.16),
        "hit7": B("arkanistin/hit7", 280, (.08, .5), fade=.16), "hit8": B("arkanistin/hit8", 210, (.5, .6), fade=.2),
        "dis": B("arkanistin/entladung", 300, (.2, .8)), "flaw": B("arkanistin/makellos", 240, (.5, .8)),
    },
    "ranger": {
        "hit1": B("waldlaeufer/hit1", 150, (.1, .5)), "hit2": B("waldlaeufer/hit2", 170, (.1, .5)),
        "hit3": B("waldlaeufer/hit3", 200, (.12, .55)), "hit5": B("waldlaeufer/hit5", 220, (.1, .5)),
        "hit6": B("waldlaeufer/hit6", 230, (.5, .8)), "hit7": B("waldlaeufer/hit7", 230, (.05, .5), fade=.16),
        "hit8": B("waldlaeufer/hit8", 200, (.08, .5), fade=.22), "hit9": B("waldlaeufer/hit9", 220, (.5, .8)),
        "flaw": B("waldlaeufer/makellos", 230, (.5, .6)),
    },
    "samurai": {
        "hit1": B("samurai/hit1", 180, (.35, .55)), "hit2": B("samurai/hit2", 170, (.08, .5)),
        "hit3": B("samurai/hit3", 170, (.3, .6)), "hit4": B("samurai/hit4", 180, (.4, .6)),
        "hit5": B("samurai/hit5", 220, (.05, .5)), "hit6": B("samurai/hit6", 200, (.3, .6)),
        "hit7": B("samurai/hit7", 280, (.05, .5)), "hit8": B("samurai/hit8", 190, (.45, .6)),
        "hit9": B("samurai/hit9", 210, (.3, .65)), "dis": B("samurai/entladung", 300, (.05, .6)),
    },
}


def board_dir():
    import art_paths as AP
    return AP.ATTACK_FX_2026_12


def veil(a, q=50):
    """Alpha on the borders of all cells (percentile q): the haze the board has instead of transparency."""
    h, w = a.shape[:2]; ch, cw = h / ROWS, w / COLS; px = []
    for r in range(ROWS):
        for c in range(COLS):
            y0, y1, x0, x1 = int(r * ch), int((r + 1) * ch), int(c * cw), int((c + 1) * cw)
            for sl in (a[y0:y0 + 3, x0:x1], a[y1 - 3:y1, x0:x1], a[y0:y1, x0:x0 + 3], a[y0:y1, x1 - 3:x1]):
                px.append(sl[..., 3].ravel())
    return float(np.percentile(np.concatenate(px), q))


def unveil(a, key):
    """Subtract the veil: dark pixels (key dark) or pale, unsaturated ones (key light) lose the veil's alpha; the
    bright or coloured parts of the effect keep theirs."""
    if not key:
        return a
    h = veil(a, 85)
    f = a.astype(np.float32)
    rgb = f[..., :3] / 255.0
    mx, mn = rgb.max(-1), rgb.min(-1)
    if key == "dark":   # the veil is black: alpha follows the brightness up to a quarter of full
        out = a.copy(); out[..., 3] = (f[..., 3] * np.clip((mx - .04) / .22, 0, 1)).astype(np.uint8)
        return out
    else:
        sat = np.where(mx > 0, (mx - mn) / np.maximum(mx, 1e-6), 0)
        w = mx * (1 - sat)
    d = h * w
    al = np.clip((f[..., 3] - d) / np.maximum(255 - d, 1) * 255, 0, 255)
    out = a.copy(); out[..., 3] = al.astype(np.uint8)
    return out


def splits(a):
    """Cell borders (rows, columns): near every equal division the line with the least effect on it (the boards are
    painted, a cloud or a ring can cross the equal border; the quietest line in +-22 % of a cell lies between two
    moments). The outer cells end at the canvas edge."""
    al = a[..., 3].astype(np.float32) * (a[..., :3].max(-1) > 12)
    out = []
    for axis, parts in ((1, ROWS), (0, COLS)):
        prof = al.sum(axis); n = len(prof); step = n / parts
        prof = np.convolve(prof, np.ones(5) / 5, mode="same")
        cuts = [0]
        for i in range(1, parts):
            lo, hi = int(i * step - .22 * step), int(i * step + .22 * step)
            cuts.append(lo + int(np.argmin(prof[lo:hi])))
        cuts.append(n)
        out.append(cuts)
    return out


def drop_neighbour_bits(cell, x0=0, x1=None):
    """Parts of a neighbouring moment that the cut left at the side: a separate patch (alpha > 40) that touches the
    left or right cut line (x0, x1), is smaller than half the largest patch and has its middle in the outer 30 % of
    the kept width (the moments of some boards overlap, so the quietest line still cuts the next cloud)."""
    sys.path.insert(0, str(ROOT / "tests" / "tools" / "characters"))
    from codex_cells import label
    m = cell[..., 3] > 40
    lab, n = label(m)
    if n <= 1:
        return cell
    w = cell.shape[1]; out = cell.copy(); x1 = w if x1 is None else x1
    sizes = np.bincount(lab.ravel(), minlength=n + 1); sizes[0] = 0
    big = sizes.max(); span = max(1, x1 - x0)
    for k in range(1, n + 1):
        if sizes[k] == big:
            continue
        ys, xs = np.where(lab == k)
        touches = xs.min() <= x0 + 2 or xs.max() >= x1 - 3
        outer = xs.mean() < x0 + .3 * span or xs.mean() > x1 - .3 * span
        if touches and outer and sizes[k] < .5 * big:
            out[lab == k] = 0
    return out


def fade_edges(cell, k=.1):
    """Soft fall-off over the outer 10 % of a cell, so a glow or cloud cut at the border does not end in a hard line."""
    h, w = cell.shape[:2]
    ry = np.minimum(np.arange(h), np.arange(h)[::-1]) / max(1, k * h)
    rx = np.minimum(np.arange(w), np.arange(w)[::-1]) / max(1, k * w)
    m = np.clip(np.minimum(ry[:, None], rx[None, :]), 0, 1)
    out = cell.copy(); out[..., 3] = (cell[..., 3] * m).astype(np.uint8)
    return out


def scaled(cell, w, hgt):
    f = cell.astype(np.float32); al = f[..., 3:4] / 255.0
    pm = np.concatenate([f[..., :3] * al, f[..., 3:4]], -1)
    ch = [np.array(Image.fromarray(pm[..., k]).resize((w, hgt), Image.BOX)) for k in range(4)]
    alpha = ch[3] / 255.0
    rgb = np.stack(ch[:3], -1) / np.maximum(alpha[..., None], 1e-6)
    out = np.zeros((hgt, w, 4), np.uint8)
    out[..., :3] = np.clip(rgb, 0, 255).astype(np.uint8); out[..., 3] = np.clip(ch[3], 0, 255).astype(np.uint8)
    out[out[..., 3] < 16] = 0
    return out


def build(only=None):
    plan, findings = [], []
    for cls, boards in BOARDS.items():
        if only and cls not in only:
            continue
        for key, b in boards.items():
            p = board_dir() / (b["file"] + ".png")
            if not p.is_file():
                findings.append("missing board " + str(p)); continue
            a = unveil(np.array(Image.open(p).convert("RGBA")), b["key"])
            hh, ww = a.shape[:2]; ch, cw = hh / ROWS, ww / COLS
            size = b["size"] * STORE * (SOFT if cls in SOFT_CLASSES and key not in ("dis", "flaw") else 1)
            w = max(8, int(round(size))); hgt = max(8, int(round(size * ch / cw)))
            ys, xs = splits(a)
            frames = []
            for r in range(ROWS):
                for c in range(COLS):
                    # the cell keeps the equal size (one canvas for all frames); what lies beyond its quiet borders is cut
                    y0, x0 = int(r * ch), int(c * cw)
                    cell = a[y0:y0 + int(ch), x0:x0 + int(cw)].copy()
                    yy0, yy1, xx0, xx1 = ys[r] - y0, ys[r + 1] - y0, xs[c] - x0, xs[c + 1] - x0
                    keep = np.zeros(cell.shape[:2], bool)
                    keep[max(0, yy0):max(0, yy1), max(0, xx0):max(0, xx1)] = True
                    cell[~keep] = 0
                    frames.append(scaled(fade_edges(drop_neighbour_bits(cell, max(0, xx0), min(cell.shape[1], xx1)), b["fade"]), w, hgt))
            empty = sum(1 for f in frames if not (f[..., 3] > 0).any())
            if empty:
                findings.append("%s %s: %d empty frames" % (cls, key, empty))
            origin = (int(round(b["anchor"][0] * w)), int(round(b["anchor"][1] * hgt)))
            plan.append(("spr_fx_atk_%s_%s" % (cls, key), frames, origin))
    return plan, findings


def ground_turn(img, origin, deg):
    """The game's turn in the ground plane (scripts/attack_fx attack_fx_draw) on a PIL image: unsquash, rotate, squash."""
    t = math.radians(deg)
    # screen y points down; a direction deg turns the +x axis of the board to (cos, -sin)
    m = np.array([[1, 0], [0, GROUND_K]]) @ np.array([[math.cos(t), math.sin(t)], [-math.sin(t), math.cos(t)]]) @ np.array([[1, 0], [0, 1 / GROUND_K]])
    inv = np.linalg.inv(m)
    size = 2 * int(max(img.width, img.height) * 1.2)
    cx = cy = size / 2
    # output pixel (u, v) -> source: inv @ (u - cx, v - cy) + origin
    a, b_, c_, d = inv[0, 0], inv[0, 1], inv[1, 0], inv[1, 1]
    coeffs = (a, b_, origin[0] - a * cx - b_ * cy, c_, d, origin[1] - c_ * cx - d * cy)
    return img.transform((size, size), Image.AFFINE, coeffs, Image.BILINEAR)


GML_CLASS = {"sword": "Sword", "mage": "Mage", "ranger": "Ranger", "samurai": "Samurai"}


def game_table():
    """attack_fx_table of scripts/attack_fx: {(class prefix, sprite key): mode}."""
    text = (ROOT / "scripts" / "attack_fx" / "attack_fx.gml").read_text(encoding="utf-8")
    inv = {v: k for k, v in GML_CLASS.items()}
    out = {}
    for cls, key, spr, mode in re.findall(r'(Sword|Mage|Ranger|Samurai)_(\w+):\{spr:"(\w+)",mode:"(\w+)"', text):
        out[(inv[cls], spr)] = mode
    return out


def game_view(img, origin, deg, mode):
    """The effect as the game draws it toward deg: ground = turned in the ground plane, side = mirrored to the side
    and tilted up to 35 degrees, round = mirrored only."""
    if mode == "ground":
        return ground_turn(img, origin, deg)
    left = math.cos(math.radians(deg)) < -1e-6
    if left:
        img = img.transpose(Image.FLIP_LEFT_RIGHT); origin = (img.width - origin[0], origin[1])
    tilt = 0
    if mode == "side":
        base = 180 if left else 0
        tilt = max(-35, min(35, ((deg - base + 180) % 360) - 180))
    size = 2 * int(max(img.width, img.height) * 1.2)
    canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    canvas.alpha_composite(img, (size // 2 - origin[0], size // 2 - origin[1]))
    return canvas.rotate(tilt, resample=Image.BILINEAR)


def sheets(plan, folder):
    folder = Path(folder); folder.mkdir(parents=True, exist_ok=True)
    by_cls = {}
    for name, frames, origin in plan:
        by_cls.setdefault(name.split("_")[3], []).append((name, frames, origin))
    for cls, items in by_cls.items():
        cw = max(f[0].shape[1] for _, f, _ in items); chh = max(f[0].shape[0] for _, f, _ in items)
        img = Image.new("RGBA", (130 + 6 * cw, len(items) * chh * 2), (40, 52, 44, 255)); d = ImageDraw.Draw(img)
        for i, (name, frames, origin) in enumerate(items):
            y = i * chh * 2
            d.text((4, y + 4), name.replace("spr_fx_atk_", ""), fill=(255, 255, 255, 255))
            for c in range(6):
                for r in range(2):   # neutral and fire rows
                    f = Image.fromarray(frames[r * 6 + c], "RGBA")
                    img.alpha_composite(f, (130 + c * cw, y + r * chh))
                    d.ellipse([130 + c * cw + origin[0] - 2, y + r * chh + origin[1] - 2, 130 + c * cw + origin[0] + 2, y + r * chh + origin[1] + 2], outline=(255, 255, 0, 255))
        img.save(folder / ("fx_%s_frames.png" % cls))
        # eight directions of the brightest moment (column 3, neutral row) as the game draws them (attack_fx_table)
        modes = game_table()
        cell = 150
        img = Image.new("RGBA", (130 + 8 * cell, len(items) * cell), (40, 52, 44, 255)); d = ImageDraw.Draw(img)
        for i, (name, frames, origin) in enumerate(items):
            mode = modes.get((cls, name.split("_")[-1]), "ground")
            d.text((4, i * cell + 4), name.replace("spr_fx_atk_", "") + " " + mode, fill=(255, 255, 255, 255))
            src = Image.fromarray(frames[3], "RGBA")
            for k, deg in enumerate((270, 225, 180, 135, 90, 45, 0, 315)):
                t = game_view(src, origin, deg, mode)
                t.thumbnail((cell, cell))
                img.alpha_composite(t, (130 + k * cell + (cell - t.width) // 2, i * cell + (cell - t.height) // 2))
        img.save(folder / ("fx_%s_directions.png" % cls))


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--check", action="store_true"); ap.add_argument("--sheet"); ap.add_argument("--only")
    args = ap.parse_args()
    only = set(args.only.split(",")) if args.only else None
    plan, findings = build(only)
    raw = sum(int((f[..., 3] > 0).any(1).sum() * (f[..., 3] > 0).any(0).sum()) * 4 for _, fr, _ in plan for f in fr)
    print("attack effects: %d sprites, %d frames, about %.0f MB as cropped frames" % (len(plan), sum(len(f) for _, f, _ in plan), raw / 1e6))
    if args.sheet:
        sheets(plan, args.sheet); print("sheets in " + args.sheet)
    if args.check:
        table = game_table()
        for cls, boards in BOARDS.items():
            for key in boards:
                if (cls, key) not in table:
                    findings.append("%s %s: board without an entry in attack_fx_table (scripts/attack_fx)" % (cls, key))
        for cls, key in table:
            if key not in BOARDS.get(cls, {}):
                findings.append("attack_fx_table %s %s: no board imports this sprite" % (cls, key))
        for name, frames, origin in plan:
            folder = ROOT / "sprites" / name; yy = folder / (name + ".yy")
            if not yy.is_file():
                findings.append(name + ": not in the project"); continue
            order = re.findall(r'\{"\$GMSpriteFrame":"v1","%Name":"([^"]+)"', yy.read_text(encoding="utf-8"))
            if len(order) != len(frames):
                findings.append("%s: %d frames, %d expected" % (name, len(order), len(frames))); continue
            for i, f in enumerate(frames):
                if not np.array_equal(np.array(Image.open(folder / (order[i] + ".png")).convert("RGBA")), f):
                    findings.append("%s %d differs from the board" % (name, i)); break
    for f in findings:
        print("FINDING " + f)
    if args.check or args.sheet:
        print("check: %d findings" % len(findings)); return 1 if findings else 0
    if findings:
        raise SystemExit("findings above; nothing imported")
    import gm_project
    proj = gm_project.Project()
    for name, frames, origin in plan:
        proj.sprite(name, frames, origin, texgroup="Default")
    proj.save()
    print("imported %d sprites (%d new in the project file)" % (len(plan), len(proj.added)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
