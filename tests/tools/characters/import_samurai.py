#!/usr/bin/env python3
"""Import the Samurai (fourth class, art_paths.SAMURAI_DRAFTS_2026_11, Codex, 29.11.2026) as GameMaker sprites.

Source: six atlases of 8 directions x 8 poses (run, jump, roll, slash, thrust, fan), 1254 x 1254 px, rows in the order
right, up_right, up, up_left, left, down_left, down, down_right. The figures are painted about 1.3 times the game size.

What the tool does:
  - cuts every pose out of its cell (the body and what is connected to it; a blade may reach into the next cell);
  - scales all poses by one factor, measured on the ready stance, so the figure stands STAND px tall like the other
    classes; premultiplied area filter, alpha cut at 50 %, colours snapped to one palette of the figure;
  - removes the slash smears painted into the attack poses (smear_strip.py; user 03.12.2026: only Codex's effect
    boards show the stroke of a hit);
  - puts the feet on the foot line and the body (not the blade or the cape) on the middle of the cell;
  - writes spr_fg_samurai_<state>_<direction> for the five drawn directions of the engine (the right side is mirrored
    at run time, like every class).

States the delivery does not contain are built from what is there and are placeholders until Codex draws them:
  idle / turn / hurt = ready stance (first slash pose), walk = run, fall and landing = parts of the jump,
  dodge = the low lean and recover poses of the roll atlas without the tumble (a quick phase step), dive and slide = parts of the roll, death = the deep crouch of the jump, attack4 is not used.

  python tests/tools/characters/import_samurai.py            import (GameMaker closed)
  python tests/tools/characters/import_samurai.py --sheet P  contact sheet of the result as PNG, nothing is imported
  python tests/tools/characters/import_samurai.py --check    compare the project sprites with the sources
"""
from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tests" / "tools" / "levels"))
sys.path.insert(0, str(ROOT / "tests" / "tools" / "assets"))
sys.path.insert(0, str(Path(__file__).resolve().parent))
from import_character_models import CELL, FOOT_LINE, ORIGIN, to_lab  # noqa: E402  (same cell, foot line and origin as the other classes)
from smear_strip import strip_smears  # noqa: E402

STAND = 84                    # px: the adult Samurai stands a little taller than the 80 px of the other classes
ROWS = ("right", "up_right", "up", "up_left", "left", "down_left", "down", "down_right")
DRAWN = ("down", "down_left", "left", "up_left", "up")
ATLAS = {"run": "run_8dir_8frames.png", "jump": "jump_8dir_8frames.png", "roll": "roll_8dir_8frames.png",
         "attack1": "attack1_slash_8dir_8frames.png", "attack2": "attack2_thrust_8dir_8frames.png", "attack3": "attack3_fan_8dir_8frames.png"}
# state -> (atlas, poses)
STATES = (("idle", "attack1", (0,)), ("turn", "attack1", (0,)), ("hurt", "attack1", (0,)),
          ("walk", "run", tuple(range(8))), ("run", "run", tuple(range(8))),
          # no attack1-3 states since 09.12.2026: her heavy hits play their own sheets (tests/tools/characters/import_samurai_heavy.py);
          # the atlases attack1-3 stay the source of idle, turn, hurt and the standing height
          ("jump", "jump", (1, 2, 3, 4)), ("fall", "jump", (4, 5)), ("landing", "jump", (6, 7)),
          ("dodge", "roll", (1, 2, 2, 5, 6)), ("dive", "roll", (1, 2, 3, 4)), ("slide", "roll", (3, 4)),  # dodge: a low dash without the tumbling poses 3-4 (user order 29.11.2026: a quick phase step, no roll)
          ("death", "jump", (0, 0)))
PALETTE_COLOURS = 40


def source_dir():
    import art_paths
    return art_paths.SAMURAI_DRAFTS_2026_11


def grow(seed, mask):
    """Region growing: every pixel of mask connected (8 neighbours) to seed."""
    cur = seed & mask
    while True:
        g = cur.copy()
        g[1:, :] |= cur[:-1, :]; g[:-1, :] |= cur[1:, :]; g[:, 1:] |= cur[:, :-1]; g[:, :-1] |= cur[:, 1:]
        g[1:, 1:] |= cur[:-1, :-1]; g[:-1, :-1] |= cur[1:, 1:]; g[1:, :-1] |= cur[:-1, 1:]; g[:-1, 1:] |= cur[1:, :-1]
        g &= mask
        if g.sum() == cur.sum():
            return cur
        cur = g


def cut(atlas, row, col):
    """The pose of one cell with everything connected to its middle part; returns (rgba crop, (cx, cy) of the cell in it)."""
    h, w = atlas.shape[:2]; ch, cw = h / 8.0, w / 8.0; pad = 28
    y0, y1 = int(round(row * ch)), int(round((row + 1) * ch)); x0, x1 = int(round(col * cw)), int(round((col + 1) * cw))
    wy0, wy1, wx0, wx1 = max(0, y0 - pad), min(h, y1 + pad), max(0, x0 - pad), min(w, x1 + pad)
    win = atlas[wy0:wy1, wx0:wx1].copy()
    mask = win[..., 3] > 60
    seed = np.zeros_like(mask)
    my, mx = int(ch * .2), int(cw * .2)
    seed[y0 - wy0 + my:y1 - wy0 - my, x0 - wx0 + mx:x1 - wx0 - mx] = True
    keep = grow(seed, mask)
    win[~keep] = 0
    return win


def scale_pose(pose, factor, pal, pal_lab):
    """Premultiplied area filter, alpha cut at 50 %, nearest palette colour; placed in a CELL x CELL cell with the feet
    on the foot line and the lower body on the middle."""
    a = pose[..., 3] > 0
    out = np.zeros((CELL, CELL, 4), np.uint8)
    if not a.any():
        return out
    ys, xs = np.where(a); y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
    crop = pose[y0:y1, x0:x1].astype(np.float32)
    al = crop[..., 3:4] / 255.0
    pm = np.concatenate([crop[..., :3] * al, crop[..., 3:4]], -1)
    nw, nh = max(1, int(round((x1 - x0) * factor))), max(1, int(round((y1 - y0) * factor)))
    chn = [np.array(Image.fromarray(pm[..., k]).resize((nw, nh), Image.BOX)) for k in range(4)]
    alpha = chn[3] / 255.0; rgb = np.stack(chn[:3], -1) / np.maximum(alpha[..., None], 1e-6)
    keep = alpha >= 0.5
    if not keep.any():
        return out
    small = np.zeros((nh, nw, 4), np.uint8)
    idx = np.argmin(((to_lab(np.clip(rgb[keep], 0, 255))[:, None, :] - pal_lab[None]) ** 2).sum(-1), 1)
    small[keep, :3] = pal[idx].astype(np.uint8); small[keep, 3] = 255
    ys, xs = np.where(small[..., 3] > 0)
    small = small[ys.min():ys.max() + 1, xs.min():xs.max() + 1]; nh, nw = small.shape[:2]
    # body axis: the widest run of opaque pixels in the band between 35 % and 75 % of the height (torso and hips; the
    # blade and the tip of the cape are thin there and do not move it)
    band = small[int(nh * .35):max(int(nh * .35) + 1, int(nh * .75)), :, 3] > 0
    col = band.sum(0).astype(float)
    k = max(3, int(round(22 * 1.0)))
    win = np.convolve(col, np.ones(min(k, len(col))), mode="same")
    cx = int(np.argmax(win))
    # feet: the lowest row with body width under the body axis (a hanging blade tip is thinner and may reach below)
    foot = feet_row(small[..., 3] > 0, cx, 16, 4)
    left = int(round(CELL / 2 - cx)); top = FOOT_LINE - foot
    # clip to the cell
    sy0, sx0 = max(0, -top), max(0, -left)
    dy0, dx0 = max(0, top), max(0, left)
    hh, ww = min(nh - sy0, CELL - dy0), min(nw - sx0, CELL - dx0)
    if hh > 0 and ww > 0:
        out[dy0:dy0 + hh, dx0:dx0 + ww] = small[sy0:sy0 + hh, sx0:sx0 + ww]
    return out


def feet_row(mask, cx, half, need):
    """Lowest row with at least `need` opaque pixels within `half` px of the body axis (last row if none)."""
    lo, hi = max(0, cx - half), min(mask.shape[1], cx + half + 1)
    rows = np.where(mask[:, lo:hi].sum(1) >= need)[0]
    return int(rows.max()) if len(rows) else mask.shape[0] - 1


def body_height(pose):
    """Height from the top of the hair to the feet (source pixels), measured under the body axis."""
    a = pose[..., 3] > 0
    ys, xs = np.where(a)
    if not len(ys): return 0
    crop = a[ys.min():ys.max() + 1, xs.min():xs.max() + 1]; nh = crop.shape[0]
    band = crop[int(nh * .35):max(int(nh * .35) + 1, int(nh * .75))]
    col = np.convolve(band.sum(0).astype(float), np.ones(min(32, crop.shape[1])), mode="same")
    return feet_row(crop, int(np.argmax(col)), 23, 6) + 1


def clean(atlas):
    """Drop the thin coloured fringe the background removal left: pixels that are much more saturated than every
    opaque neighbour of the figure and nearly transparent."""
    a = atlas.copy()
    a[a[..., 3] < 60] = 0
    return a


def build():
    src = source_dir(); findings = []
    atl = {}
    for key, name in ATLAS.items():
        p = src / name
        if not p.is_file():
            findings.append("missing atlas " + name); continue
        atl[key] = clean(np.array(Image.open(p).convert("RGBA")))
    if findings:
        return [], findings
    # scale: the ready stance (first slash pose) of all eight directions gives the standing height
    heights = []
    for r in range(8):
        h = body_height(cut(atl["attack1"], r, 0))
        if h: heights.append(h)
    stand_src = float(np.median(heights)); factor = STAND / stand_src
    # palette: median cut over the opaque pixels of every atlas (every fourth pixel)
    px = np.concatenate([a[a[..., 3] > 200][::4, :3] for a in atl.values()])
    strip = Image.fromarray(px.reshape(1, -1, 3).astype(np.uint8), "RGB")
    q = strip.quantize(colors=PALETTE_COLOURS, method=Image.MEDIANCUT)
    pal = np.array(q.getpalette()[:PALETTE_COLOURS * 3], float).reshape(-1, 3)
    pal = np.unique(pal, axis=0); pal_lab = to_lab(pal)
    plan = []
    for state, key, poses in STATES:
        for d in DRAWN:
            row = ROWS.index(d)
            frames = [scale_pose(cut(atl[key], row, c), factor, pal, pal_lab) for c in poses]
            if state.startswith("attack"):  # the hit's effect is Codex's board (user 03.12.2026), not a painted smear
                frames = [strip_smears(f)[0] for f in frames]
            for i, f in enumerate(frames):
                if not (f[..., 3] > 0).any(): findings.append("%s %s pose %d is empty" % (state, d, poses[i]))
            plan.append(("spr_fg_samurai_%s_%s" % (state, d), frames))
    print("standing height in the source %.0f px, factor %.3f, %d colours" % (stand_src, factor, len(pal)))
    return plan, findings


def sheet(plan, path, states=("idle", "run", "jump", "landing", "dodge", "death")):
    rows = [(n, f) for n, f in plan if any(n.startswith("spr_fg_samurai_%s_" % s) for s in states)]
    width = max(len(f) for _, f in rows)
    img = Image.new("RGBA", (width * CELL, len(rows) * CELL), (58, 86, 60, 255))
    for r, (_, frames) in enumerate(rows):
        for c, f in enumerate(frames):
            img.alpha_composite(Image.fromarray(f, "RGBA"), (c * CELL, r * CELL))
    img.save(path)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--check", action="store_true"); ap.add_argument("--sheet")
    args = ap.parse_args()
    plan, findings = build()
    print("samurai: %d sprites, %d frames" % (len(plan), sum(len(f) for _, f in plan)))
    if args.sheet:
        sheet(plan, args.sheet); print("sheet: " + args.sheet)
    if args.check:
        for name, frames in plan:
            folder = ROOT / "sprites" / name
            yy = folder / (name + ".yy")
            if not yy.is_file(): findings.append(name + ": not in the project"); continue
            order = re.findall(r'\{"\$GMSpriteFrame":"v1","%Name":"([^"]+)"', yy.read_text(encoding="utf-8"))
            if len(order) != len(frames): findings.append("%s: %d frames in the project, %d expected" % (name, len(order), len(frames))); continue
            for i, f in enumerate(frames):
                if not np.array_equal(np.array(Image.open(folder / (order[i] + ".png")).convert("RGBA")), f): findings.append("%s %d: differs from the source" % (name, i)); break
    for f in findings: print("FINDING " + f)
    if args.check or args.sheet:
        print("check: %d findings" % len(findings)); return 1 if findings else 0
    if findings: raise SystemExit("findings above; nothing imported")
    import gm_project
    proj = gm_project.Project()
    for name, frames in plan:
        proj.sprite(name, frames, ORIGIN, texgroup="Default")
    proj.save()
    print("imported %d sprites (%d new in the project file)" % (len(plan), len(proj.added)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
