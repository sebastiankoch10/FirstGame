#!/usr/bin/env python3
"""Import the figures of Codex's December delivery as GameMaker sprites (user order 03.12.2026).

Sources (art_paths.HERO_FOX_2026_12, art_paths.AUTO_HIT_POSES_2026_12), concept sheets of ImageGen, one animation per
sheet, 8 rows = 8 directions, columns = poses:
  - hero with morning star (replaces the Schwertmeister figure, class key Sword stays): 12 movement sheets, hits 1-9;
  - Arkanistin (design 3): 12 movement sheets, hits 1-9 (her fox stands in the hit cells and is left out here);
  - fox (her companion, own figure): stand, run, leap, tail gesture, hurt;
  - Samurai and Waldlaeufer: hits 7-9 (hits 1-6 keep their poses from November, the order asked only for 7-9).

What the sheets do not keep, and what the tool does about it (check of 03.12.2026, docs/Systeme/Charaktergrafik.md):
  - Grid. The canvas is not a 160 px grid; rows and columns are equal parts of it. A pose is cut as connected parts
    (codex_cells.cut), so a chain or a blade reaching over the cell border stays whole and a touching neighbour row
    or the fox beside the Arkanistin stays out.
  - Scale. Every sheet has its own scale (the standing hero is 111 to 176 source px high), and ImageGen drew the rows
    of one sheet at different sizes too (mostly row 0 larger, the Arkanistin standing 1.3 times). The tool measures
    the body height of the reference pose in every row and scales each row so the figure stands STAND px high
    (`per_row`; the fox keeps one factor per sheet, a fox seen from the side is lower than from the front); `ratio`
    gives the height of that reference pose relative to standing (a crouch is lower). Pixel density and head width do not
    predict the scale of these sheets (checked), so the ratios are set by eye on the contact sheet.
  - Directions. Only some sheets draw the left rows as left views (walk, run, fall, dive, slide); most draw right views
    in rows 1-3 as well. Rows 5-7 (up_right, right, down_right) are right views in every sheet, so the tool takes rows
    0, 7, 6, 5, 4 for down, down_left, left, up_left, up and mirrors 7, 6, 5. The weapon thereby keeps its side between
    two animations; the engine mirrors the left views for the right side, as for every class. The fox and the
    hits 7-9 of the Samurai and the Waldlaeufer have true left rows and keep them (rowmap "left").
  - Colours. One palette per figure (median cut), alpha cut at 50 %, colours snapped to it; the hits 7-9 of the
    Samurai and the Waldlaeufer snap to the colours of their sprites in the project (`palette_from`).
  - Smears. The hits 7-9 of the Samurai lose the slash smears painted into the poses (smear_strip.py, `strip_smears`;
    user 03.12.2026: only Codex's effect boards show the stroke of a hit).
  - Canvas. The feet stand on the foot line (one row above the origin), the body axis on the origin; the canvas grows
    for poses that reach far (a thrown chain), all frames of a sprite share it.

  python tests/tools/characters/import_codex_figures.py [--only hero,arcanist,fox,samurai,ranger]   import (GameMaker closed)
  python tests/tools/characters/import_codex_figures.py --sheet PNG [--states idle,run] [--dirs down,left]   contact sheet
  python tests/tools/characters/import_codex_figures.py --check    compare the project sprites with the sources
"""
from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tests" / "tools" / "levels"))
sys.path.insert(0, str(ROOT / "tests" / "tools" / "assets"))
sys.path.insert(0, str(Path(__file__).resolve().parent))
from codex_cells import ALPHA_CUT, body_height, cut  # noqa: E402
from import_character_models import to_lab  # noqa: E402
from smear_strip import strip_smears  # noqa: E402

DRAWN = ("down", "down_left", "left", "up_left", "up")
ROWMAPS = {
    "right": {"down": (0, False), "down_left": (7, True), "left": (6, True), "up_left": (5, True), "up": (4, False)},
    "left": {"down": (0, False), "down_left": (1, False), "left": (2, False), "up_left": (3, False), "up": (4, False)},
}
FOOT_PAD = 15            # rows below the foot line (origin y = canvas height - FOOT_PAD, feet one row above it)
MIN_W, MIN_H = 160, 160  # canvas never smaller than the cells of the other figures


def S(src, name, rows, cols, poses, ratio=1.0, ref=0, rowmap="right", beside=True, per_row=True, contact=-1):
    """One state: sheet `name` in folder key `src`, grid rows x cols, the columns `poses` in play order, reference
    column `ref` whose body height is `ratio` x standing height."""
    return dict(src=src, name=name, rows=rows, cols=cols, poses=tuple(poses), ratio=ratio, ref=ref, rowmap=rowmap, beside=beside, per_row=per_row, contact=contact)


# Contact pose (the frame of the blow) of every hit sheet, in frames of the imported sprite; read by the game
# (scripts/player_artpack, player_hit_contact) so the contact frame shows when the hit lands.
FIGURES = {
    "hero": dict(stand=84, colours=48, states={
        "idle": S("move", "held/stehen", 8, 4, (0, 1, 2, 3)),
        "turn": S("move", "held/drehen", 8, 2, (0, 1)),
        "walk": S("move", "held/gehen", 8, 8, range(8), 1.0),
        "run": S("move", "held/laufen", 8, 8, range(8), .93),
        "jump": S("move", "held/sprung", 8, 3, (0, 1, 2), .84),
        "fall": S("move", "held/fallen", 8, 2, (0, 1), .82),
        "landing": S("move", "held/landen", 8, 2, (0, 1), .86),
        "dodge": S("move", "held/ausweichrolle", 8, 6, range(6), .98),
        "dive": S("move", "held/hechtsprung", 8, 3, (0, 1, 2), 1.1),
        "slide": S("move", "held/slide", 8, 3, (0, 1, 2), 1.0),
        "hurt": S("move", "held/treffer", 8, 3, (0, 1, 2), .97),
        "death": S("move", "held/tod", 8, 5, range(5)),
        "hit1": S("hits", "held/hit1", 8, 4, range(4), .93, contact=1), "hit2": S("hits", "held/hit2", 8, 4, range(4), .93, contact=2),
        "hit3": S("hits", "held/hit3", 8, 4, range(4), .93, contact=2), "hit4": S("hits", "held/hit4", 8, 4, range(4), .93, contact=2),
        "hit5": S("hits", "held/hit5", 8, 4, range(4), .95, contact=2), "hit6": S("hits", "held/hit6", 8, 4, range(4), .93, contact=3),
        "hit7": S("hits", "held/hit7", 8, 6, range(6), .93, contact=3), "hit8": S("hits", "held/hit8", 8, 6, range(6), .93, contact=3),
        "hit9": S("hits", "held/hit9", 8, 6, range(6), .93, contact=3),
    }),
    "arcanist": dict(stand=88, colours=48, states={
        "idle": S("move", "arkanistin/stehen", 8, 4, (0, 1, 2, 3)),
        "turn": S("move", "arkanistin/stehen", 8, 4, (0,)),                   # placeholder: the turn sheet is 4 x 6
        "walk": S("move", "arkanistin/gehen", 8, 7, range(7)),
        "run": S("move", "arkanistin/laufen", 8, 7, range(7), .92),
        "jump": S("move", "arkanistin/sprung", 8, 3, (0, 1, 2), .9),
        "fall": S("move", "arkanistin/fallen", 8, 2, (0, 1)),
        "landing": S("move", "arkanistin/sprung", 8, 3, (0,), .9),            # placeholder: the landing sheet is 5 x 4
        "dodge": S("move", "arkanistin/ausweichrolle", 8, 6, range(6)),
        "dive": S("move", "arkanistin/hechtsprung", 8, 3, (0, 1, 2)),
        "slide": S("move", "arkanistin/slide", 8, 3, (0, 1, 2)),
        "hurt": S("move", "arkanistin/treffer", 8, 3, (0, 1, 2)),
        "death": S("move", "arkanistin/tod", 8, 5, range(5)),
        "hit1": S("hits", "arkanistin/hit1", 8, 4, range(4), beside=False, contact=3), "hit2": S("hits", "arkanistin/hit2", 8, 4, range(4), beside=False, contact=3),
        "hit3": S("hits", "arkanistin/hit3", 8, 4, range(4), beside=False, contact=3), "hit4": S("hits", "arkanistin/hit4", 8, 6, range(6), beside=False, contact=3),
        "hit5": S("hits", "arkanistin/hit7", 8, 6, range(6), beside=False, contact=3),   # placeholder: hit5.png shows design 2 (antler hat)
        "hit6": S("hits", "arkanistin/hit6", 8, 6, range(6), beside=False, contact=4), "hit7": S("hits", "arkanistin/hit7", 8, 6, range(6), beside=False, contact=3),
        "hit8": S("hits", "arkanistin/hit8", 8, 6, range(6), beside=False, contact=3), "hit9": S("hits", "arkanistin/hit4", 8, 6, range(6), beside=False, contact=3),   # placeholder: hit9.png has the staff of design 2
    }),
    "fox": dict(stand=40, colours=24, states={
        "idle": S("move", "fuchs/stehen", 8, 4, (0, 1, 2, 3), rowmap="left", per_row=False),
        "run": S("move", "fuchs/laufen", 8, 6, range(6), .9, rowmap="left", per_row=False),
        "leap": S("move", "fuchs/sprung_zum_ziel", 8, 5, range(5), .7, rowmap="left", per_row=False),
        "cast": S("move", "fuchs/schweifgeste", 8, 4, range(4), rowmap="left", per_row=False),
        "hurt": S("move", "fuchs/treffer", 8, 2, (0, 1), rowmap="left", per_row=False),
    }),
    "samurai": dict(stand=84, colours=40, palette_from="samurai", strip_smears=True, states={
        "hit7": S("hits", "samurai/hit7", 8, 5, range(5), .97, rowmap="left", contact=3),
        "hit8": S("hits", "samurai/hit8", 8, 6, range(6), .97, rowmap="left", contact=3),
        "hit9": S("hits", "samurai/hit9", 8, 6, range(6), .97, rowmap="left", contact=3),
    }),
    "ranger": dict(stand=80, colours=24, palette_from="ranger", states={
        "hit7": S("hits", "waldlaeufer/hit7", 8, 7, range(7), rowmap="left", contact=4),
        "hit8": S("hits", "waldlaeufer/hit8", 8, 6, range(6), rowmap="left", contact=3),
        "hit9": S("hits", "waldlaeufer/hit9", 8, 6, range(6), rowmap="left", contact=4),
    }),
}


def folders():
    import art_paths as AP
    return {"move": AP.HERO_FOX_2026_12, "hits": AP.AUTO_HIT_POSES_2026_12}


_SHEETS: dict = {}


def sheet_array(path: Path) -> np.ndarray:
    if path not in _SHEETS:
        a = np.array(Image.open(path).convert("RGBA"))
        a[a[..., 3] <= ALPHA_CUT] = 0
        _SHEETS[path] = a
    return _SHEETS[path]


def source_pose(spec, row, col, mirror):
    a = sheet_array(folders()[spec["src"]] / (spec["name"] + ".png"))
    p = cut(a, spec["rows"], spec["cols"], row, col, beside=spec["beside"])
    if p is None:
        return None
    return p[:, ::-1].copy() if mirror else p


def sheet_factors(spec, stand):
    """Game px per source px for each drawn direction: the body height of the reference column in that row. ImageGen
    drew the rows of one sheet at different sizes (Arkanistin standing: row 0 about 1.4 times the others), so every
    row is scaled on its own; a row more than 25 % off the sheet's median is held at that limit."""
    heights = {}
    for d in DRAWN:
        row, mirror = ROWMAPS[spec["rowmap"]][d]
        p = source_pose(spec, row, spec["ref"], mirror)
        if p is not None:
            heights[d] = body_height(p)
    med = float(np.median(list(heights.values())))
    out = {}
    for d in DRAWN:
        h = min(max(heights.get(d, med), med / 1.25), med * 1.25) if spec["per_row"] else med
        out[d] = stand * spec["ratio"] / h
    return out, heights


def project_palette(actor):
    """Colours of the figure's sprites already in the project (the new hits of the Samurai and the Waldlaeufer take the
    palette of their November figure, so the colours do not change between hit 6 and hit 7)."""
    cols = set()
    for folder in (ROOT / "sprites").glob("spr_fg_%s_*" % actor):
        if re.search(r"_hit\d_", folder.name):
            continue
        for png in folder.glob("*.png"):
            a = np.array(Image.open(png).convert("RGBA"))
            cols.update(map(tuple, a[a[..., 3] > 0][:, :3].tolist()))
    pal = np.array(sorted(cols), float)
    return pal, to_lab(pal)


def palette(fig, n):
    if fig.get("palette_from"):
        return project_palette(fig["palette_from"])
    px = []
    for spec in fig["states"].values():
        for d in DRAWN:
            row, mirror = ROWMAPS[spec["rowmap"]][d]
            for c in spec["poses"][:3]:
                p = source_pose(spec, row, c, mirror)
                if p is not None:
                    q = p[p[..., 3] > 200][:, :3]
                    px.append(q[::7])
    px = np.concatenate(px)
    q = Image.fromarray(px.reshape(1, -1, 3).astype(np.uint8), "RGB").quantize(colors=n, method=Image.Quantize.MEDIANCUT)
    pal = np.unique(np.array(q.getpalette()[:n * 3], float).reshape(-1, 3), axis=0)
    return pal, to_lab(pal)


def shrink(pose, factor, pal, pal_lab):
    """Premultiplied area filter, alpha cut at 50 %, nearest palette colour. Returns (rgba, axis x, foot row)."""
    a = pose[..., 3] > 0
    ys, xs = np.where(a)
    crop = pose[ys.min():ys.max() + 1, xs.min():xs.max() + 1].astype(np.float32)
    al = crop[..., 3:4] / 255.0
    pm = np.concatenate([crop[..., :3] * al, crop[..., 3:4]], -1)
    nw, nh = max(1, int(round(crop.shape[1] * factor))), max(1, int(round(crop.shape[0] * factor)))
    chn = [np.array(Image.fromarray(pm[..., k]).resize((nw, nh), Image.BOX)) for k in range(4)]
    alpha = chn[3] / 255.0; rgb = np.stack(chn[:3], -1) / np.maximum(alpha[..., None], 1e-6)
    keep = alpha >= .5
    small = np.zeros((nh, nw, 4), np.uint8)
    if keep.any():
        idx = np.argmin(((to_lab(np.clip(rgb[keep], 0, 255))[:, None, :] - pal_lab[None]) ** 2).sum(-1), 1)
        small[keep, :3] = pal[idx].astype(np.uint8); small[keep, 3] = 255
    m = small[..., 3] > 0
    if not m.any():
        return small, nw // 2, nh - 1
    ys, xs = np.where(m); small = small[ys.min():ys.max() + 1, xs.min():xs.max() + 1]; m = small[..., 3] > 0
    nh, nw = m.shape
    # body axis: the densest column band between 35 % and 75 % of the height (torso and hips; a chain, a blade or the
    # tip of a cape are thin there)
    band = m[int(nh * .35):max(int(nh * .35) + 1, int(nh * .75))]
    col = np.convolve(band.sum(0).astype(float), np.ones(min(max(3, nw // 4), nw)), mode="same")
    cx = int(np.argmax(col))
    half = max(4, nw // 6)
    rows = np.where(m[:, max(0, cx - half):cx + half + 1].sum(1) >= 3)[0]
    foot = int(rows.max()) if len(rows) else nh - 1
    return small, cx, foot


def compose(parts):
    """Frames (rgba, axis, foot) on one canvas: axis on the origin x, feet on the foot line."""
    left = max(p[1] for p in parts); right = max(p[0].shape[1] - p[1] for p in parts)
    up = max(p[2] + 1 for p in parts); down = max(p[0].shape[0] - p[2] - 1 for p in parts)
    half = max(MIN_W // 2, left, right)
    w = 2 * half
    oy = max(MIN_H - FOOT_PAD, up + 1)          # origin row; feet on oy - 1
    h = oy + max(FOOT_PAD, down)
    frames = []
    for img, ax, foot in parts:
        f = np.zeros((h, w, 4), np.uint8)
        x0 = half - ax; y0 = oy - 1 - foot
        f[y0:y0 + img.shape[0], x0:x0 + img.shape[1]] = img
        frames.append(f)
    return frames, (half, oy)


def build(only=None):
    plan, findings, notes = [], [], []
    for actor, fig in FIGURES.items():
        if only and actor not in only:
            continue
        pal, pal_lab = palette(fig, fig["colours"])
        for state, spec in fig["states"].items():
            path = folders()[spec["src"]] / (spec["name"] + ".png")
            if not path.is_file():
                findings.append("missing sheet " + str(path)); continue
            factors, heights = sheet_factors(spec, fig["stand"])
            notes.append("%-8s %-8s %-24s ref px %s" % (actor, state, spec["name"], " ".join("%3d" % heights.get(d, 0) for d in DRAWN)))
            for d in DRAWN:
                factor = factors[d]
                row, mirror = ROWMAPS[spec["rowmap"]][d]
                parts = []
                for c in spec["poses"]:
                    p = source_pose(spec, row, c, mirror)
                    if p is None:
                        findings.append("%s %s %s pose %d is empty" % (actor, state, d, c)); continue
                    parts.append(shrink(p, factor, pal, pal_lab))
                if parts:
                    frames, origin = compose(parts)
                    if fig.get("strip_smears"):  # the hit's effect is Codex's board (user 03.12.2026)
                        frames = [strip_smears(f)[0] for f in frames]
                    plan.append(("spr_fg_%s_%s_%s" % (actor, state, d), frames, origin))
    return plan, findings, notes


def contact_findings():
    """The game reads the contact frames from player_hit_contact (scripts/player_artpack); it must match `contact`."""
    text = (ROOT / "scripts" / "player_artpack" / "player_artpack.gml").read_text(encoding="utf-8")
    out = []
    for actor, fig in FIGURES.items():
        want = [fig["states"].get("hit%d" % k, {}).get("contact", -1) for k in range(1, 10)]
        if all(w < 0 for w in want):
            continue
        m = re.search(actor + r":\[([-0-9,]+)\]", text)
        have = [int(v) for v in m.group(1).split(",")] if m else None
        if have != want:
            out.append("player_hit_contact %s: %s in the game, %s in the import" % (actor, have, want))
    return out


def contact_sheet(plan, path, states=None, dirs=None):
    rows = [(n, f, o) for n, f, o in plan
            if (not states or any("_%s_" % s in n for s in states)) and (not dirs or re.sub(r"^spr_fg_[a-z]+_[a-z0-9]+_", "", n) in dirs)]
    cw = max(f[0].shape[1] for _, f, _ in rows); chh = max(f[0].shape[0] for _, f, _ in rows)
    width = max(len(f) for _, f, _ in rows)
    img = Image.new("RGBA", (width * cw + 150, len(rows) * chh), (58, 86, 60, 255)); d = ImageDraw.Draw(img)
    for r, (name, frames, origin) in enumerate(rows):
        d.text((4, r * chh + 4), name.replace("spr_fg_", ""), fill=(255, 255, 255, 255))
        for c, f in enumerate(frames):
            x = 150 + c * cw + cw // 2 - origin[0]; y = r * chh + chh - f.shape[0]
            img.alpha_composite(Image.fromarray(f, "RGBA"), (x, y))
            d.line([(150 + c * cw, r * chh + chh - FOOT_PAD), (150 + c * cw + cw - 1, r * chh + chh - FOOT_PAD)], fill=(90, 120, 90, 255))
    img.save(path)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--check", action="store_true"); ap.add_argument("--sheet"); ap.add_argument("--only")
    ap.add_argument("--states"); ap.add_argument("--dirs"); ap.add_argument("--report", action="store_true")
    args = ap.parse_args()
    only = set(args.only.split(",")) if args.only else None
    plan, findings, notes = build(only)
    if args.report:
        print("\n".join(notes))
    print("codex figures: %d sprites, %d frames" % (len(plan), sum(len(f) for _, f, _ in plan)))
    if args.sheet:
        contact_sheet(plan, args.sheet, args.states.split(",") if args.states else None, args.dirs.split(",") if args.dirs else None)
        print("sheet: " + args.sheet)
    if args.check:
        for name, frames, origin in plan:
            folder = ROOT / "sprites" / name; yy = folder / (name + ".yy")
            if not yy.is_file():
                findings.append(name + ": not in the project"); continue
            text = yy.read_text(encoding="utf-8")
            order = re.findall(r'\{"\$GMSpriteFrame":"v1","%Name":"([^"]+)"', text)
            if len(order) != len(frames):
                findings.append("%s: %d frames in the project, %d expected" % (name, len(order), len(frames))); continue
            m = re.search(r'"xorigin":(\d+),\s*"yorigin":(\d+)', text)
            if m and (int(m.group(1)), int(m.group(2))) != origin:
                findings.append("%s: origin %s, expected %s" % (name, m.groups(), origin))
            for i, f in enumerate(frames):
                if not np.array_equal(np.array(Image.open(folder / (order[i] + ".png")).convert("RGBA")), f):
                    findings.append("%s %d: differs from the source" % (name, i)); break
    if args.check:
        findings += contact_findings()
    for f in findings:
        print("FINDING " + f)
    if args.check or args.sheet or args.report:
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
