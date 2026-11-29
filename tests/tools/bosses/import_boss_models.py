# -*- coding: utf-8 -*-
"""Import the boss figures of Codex (FirstGame_ArtPack/bosses/directional_2026-11/) as GameMaker sprites.

Delivery (29.11.2026): per figure a pose atlas (8 directions x 8 poses), cycle atlases (8 x 4) and a hit / defeat atlas
(8 x 8: columns 1-4 hit, 5-8 defeat). Rows from top to bottom: down, down_left, left, up_left, up, up_right, right,
down_right (all eight drawn). The pictures are painted (thousands of colours, soft alpha, no pixel grid) and every
atlas has its own cell size and figure scale.

What the tool does per figure:
  - cuts every atlas into its 8 rows and N frames (alpha >= 128; detached bits such as a spark join the nearest frame),
  - brings all atlases of a figure to one scale: the median figure height of the comparable frames of each atlas is
    scaled to the figure's reference height (REF),
  - shrinks with an area filter, cuts the alpha hard at 50 % and maps every frame to one palette per figure (COLORS),
  - places each frame with the bottom of the figure on the foot line and its mass centre on the centre line,
  - enlarges the behemoth by 2 (whole art pixels): the delivery holds it at about 170 px, the game needs it at its
    old size (visual height 340, body radius 130) and a non-integer scale would blur the pixels.

Result: spr_boss_<figure>_<action>_<direction> for figure fire, ice (twin witches), astralice, astralfire (their light
bodies) and mireheart (the toad-like
figure that replaces the behemoth in the game since 29.11.2026; the old behemoth sprites stay next to it), eight directions.
The dragon is not imported here (user decision 29.11.: it keeps its part-based model and is only recoloured green,
tests/tools/bosses/recolor_dragon.py).

usage: python tests/tools/bosses/import_boss_models.py [--check] [--report] [--sheet PNG]
"""
import argparse, re, sys
from pathlib import Path
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tests" / "tools" / "levels"))
sys.path.insert(0, str(ROOT / "tests" / "tools" / "assets"))

DIRS = ("down", "down_left", "left", "up_left", "up", "up_right", "right", "down_right")
ALPHA = 128

# figure -> source folder, reference height (px, before the integer enlargement), enlargement, colours, cell
FIGURES = {
    "fire": dict(folder="zwillingshexen/feuerhexe", ref=128, up=1, colors=64, cell=224, spell="feuerzauber_8x4"),
    "ice": dict(folder="zwillingshexen/eishexe", ref=128, up=1, colors=64, cell=224, spell="frostzauber_8x4"),
    # Astral twin witches (Codex, 29.11.2026): faceless light bodies, narrow ice and broad fire silhouette. Body atlases
    # only (postures and gestures); the projectiles in vfx/ are separate picture sources and are not imported here.
    "astralice": dict(base="drafts", folder="eishexe", ref=132, up=1, colors=48, cell=224, spell="cast_gesture_body_8dir_4frames"),
    "astralfire": dict(base="drafts", folder="feuerhexe", ref=132, up=1, colors=48, cell=224, spell="cast_gesture_body_8dir_4frames"),
    # Mireheart (Codex, 29.11.2026, user decision: the toad-like figure is the behemoth): drafts folder, red fringe of
    # the cut-out removed. The pose atlas holds it at 124 px, which is the pixel density of the game; the size of the
    # mock-up (about 2.7 times the Samurai) needs the integer enlargement by 2, as for the old behemoth.
    "mireheart": dict(base="drafts", folder="mireheart", ref=0, up=2, colors=64, cell=384, spell="spore_attack_body_8dir_4frames", clean="red"),
}
# atlas -> (file, columns, (pose column, own columns) that show the figure at rest (the pose atlas's column 0 is the
# resting figure; the delivery draws its other columns at varying sizes, so every atlas is compared with column 0): the scale of an atlas is the pose
# atlas scale times the median ratio of the body heights (largest piece) of these frames over the eight rows; the pose atlas itself is scaled
# so that its column 0 has the reference height)
WITCH_ATLASES = {"pose": ("pose_atlas_8x8", 8, (0, (0,))), "cycle": ("flugzyklus_8x4", 4, (0, (0, 1, 2, 3))),
                 "spell": (None, 4, (0, (0, 3))), "hit": ("treffer_niederlage_8x8", 8, (0, (0, 1, 2, 3)))}
# hit atlas of the drafts: columns 1-2 hit, 3-5 phase change, 6-8 defeat (README of the drafts folder)
ASTRAL_ATLASES = {"pose": ("pose_atlas_8x8", 8, (0, (0,))), "cycle": ("flight_cycle_8dir_4frames", 4, (0, (0, 1, 2, 3))),
                  "dash": ("dash_cycle_8dir_4frames", 4, (2, (0, 1, 2, 3))), "spell": (None, 4, (0, (0, 3))),
                  "hit": ("hit_phase_defeat_body_8x8", 8, (0, (0, 1)))}
ASTRAL_ACTIONS = {
    "fly": [("cycle", c) for c in range(4)],
    "fast": [("dash", c) for c in range(4)],
    "charge": [("spell", 0), ("spell", 1)],
    "cast": [("spell", 2), ("spell", 3)],
    "hurt": [("hit", 0), ("hit", 1)],
    "phase": [("hit", 2), ("hit", 3), ("hit", 4)],
    "death": [("hit", 5), ("hit", 6), ("hit", 7)],
}
MIREHEART_ATLASES = {"pose": ("pose_atlas_8x8", 8, (0, (0,))), "cycle": ("walk_cycle_8dir_4frames", 4, (0, (0, 1, 2, 3))),
                     "spell": (None, 4, (0, (0, 3))), "maul": ("maul_attack_body_8dir_4frames", 4, (0, (0, 3)))}
# game action -> list of (atlas, column)
WITCH_ACTIONS = {
    "fly": [("cycle", c) for c in range(4)],
    "fast": [("pose", 2)],
    "charge": [("spell", 0), ("spell", 1)],
    "cast": [("spell", 2), ("spell", 3)],
    "hurt": [("hit", c) for c in range(4)],
    "phase": [("pose", 6)],
    "death": [("hit", c) for c in range(4, 8)],
}
# Mireheart pose columns (by eye, 29.11.2026): 0 rest, 2 flinch, 3 roar, 4 paw raised, 5 crouch, 6 paw and roar, 7 flat
MIREHEART_ACTIONS = {
    "idle": [("pose", 0)],
    "walk": [("cycle", c) for c in range(4)],
    "spore_charge": [("spell", 0), ("spell", 1)],
    "spore": [("spell", 2), ("spell", 3)],
    "slam_charge": [("maul", 0), ("maul", 1)],   # paw atlas: rest, paw raised, strike, recover
    "slam": [("maul", 2), ("maul", 3)],
    "hurt": [("pose", 2)],
    "phase": [("pose", 3)],
    "death": [("pose", 5), ("pose", 7)],
}
# Found by eye (29.11.2026): the fire witch's spell atlas holds a lamp instead of her torch and shows her face in the
# "up" row, so her charge and cast come from the pose atlas (charge column 3, release column 4).
ACTION_FIX = {"fire": {"charge": [("pose", 3)], "cast": [("pose", 4)]}}


def source_dir(base=None):
    import art_paths
    return art_paths.BOSS_ATLAS_DRAFTS_2026_11 if base == "drafts" else art_paths.BOSS_DESIGNS_2026_11


# ---------------------------------------------------------------- cutting
def _runs(profile, min_gap):
    on = profile > 0; out = []; i = 0; n = len(on)
    while i < n:
        if not on[i]: i += 1; continue
        j = i
        while j < n and on[j]: j += 1
        if out and i - out[-1][1] < min_gap: out[-1] = (out[-1][0], j)
        else: out.append((i, j))
        i = j
    return out


def _split(profile, span, parts):
    spans = [span]
    while len(spans) < parts:
        k = max(range(len(spans)), key=lambda i: spans[i][1] - spans[i][0])
        a, b = spans[k]; q = (b - a) // 4
        cut = a + q + int(np.argmin(profile[a + q:b - q]))
        spans[k:k + 1] = [(a, cut), (cut, b)]
    return spans


def strip_red(im):
    """Remove the red fringe a cut-out left around the figures: clear every pure red pixel, then peel reddish pixels
    off the outline (three passes). The figures themselves hold pinks and browns, never pure red."""
    r, g, b = im[..., 0].astype(int), im[..., 1].astype(int), im[..., 2].astype(int)
    im[(r > 110) & (g < 70) & (b < 70) & (r - np.maximum(g, b) > 70)] = 0
    for _ in range(3):
        a = im[..., 3] >= ALPHA
        edge = a & ~(np.roll(a, 1, 0) & np.roll(a, -1, 0) & np.roll(a, 1, 1) & np.roll(a, -1, 1))
        r, g, b = im[..., 0].astype(int), im[..., 1].astype(int), im[..., 2].astype(int)
        im[edge & (r > 90) & (r > 1.7 * g) & (r > 1.7 * b)] = 0
    return im


def cut_atlas(path, cols, clean=None):
    """8 rows x cols frames as RGBA crops (hard alpha). Rows and frames are found from the empty lines between them;
    figures that touch are split at the emptiest line, small detached pieces join the nearest frame."""
    im = np.array(Image.open(path).convert("RGBA"))
    if clean == "red": im = strip_red(im)
    a = im[..., 3] >= ALPHA
    im[~a] = 0; im[a, 3] = 255
    prof = a.sum(axis=1)
    rows = [r for r in _runs(prof, 4) if r[1] - r[0] > 20 and a[r[0]:r[1]].sum() > 2000]
    while len(rows) < 8:
        k = max(range(len(rows)), key=lambda i: rows[i][1] - rows[i][0])
        rows[k:k + 1] = _split(prof, rows[k], 2)
    if len(rows) != 8: raise ValueError("%s: %d rows" % (path.name, len(rows)))
    out = []
    for y0, y1 in rows:
        colp = a[y0:y1].sum(axis=0)
        pieces = _runs(colp, 3)
        big = [p for p in pieces if a[y0:y1, p[0]:p[1]].sum() > 1500]
        while len(big) < cols:
            k = max(range(len(big)), key=lambda i: big[i][1] - big[i][0])
            big[k:k + 1] = _split(colp, big[k], 2)
        while len(big) > cols:                                       # two big pieces of one frame: join the closest pair
            k = min(range(len(big) - 1), key=lambda i: big[i + 1][0] - big[i][1])
            big[k:k + 2] = [(big[k][0], big[k + 1][1])]
        spans = [list(b) for b in big]
        for p in pieces:                                             # small detached bits join the nearest frame
            if any(p[0] >= s[0] and p[1] <= s[1] for s in spans): continue
            k = min(range(len(spans)), key=lambda i: max(0, spans[i][0] - p[1], p[0] - spans[i][1]))
            if max(0, spans[k][0] - p[1], p[0] - spans[k][1]) < 40: spans[k] = [min(spans[k][0], p[0]), max(spans[k][1], p[1])]
        row = []
        for x0, x1 in spans:
            sub = im[y0:y1, x0:x1]; m = sub[..., 3] > 0
            ys = np.where(m.any(axis=1))[0]; xs = np.where(m.any(axis=0))[0]
            row.append(sub[ys.min():ys.max() + 1, xs.min():xs.max() + 1].copy())
        out.append(row)
    return out


# ---------------------------------------------------------------- scale, palette, placement
def body_height(crop):
    """Height of the largest connected piece of the frame: the body without detached wake lines, sparks, stress marks
    or spores, which the delivery draws differently from atlas to atlas. Compares the scale of two atlases."""
    m = crop[..., 3] > 0
    small = m[::2, ::2]; h, w = small.shape; seen = np.zeros_like(small); best = (0, 0, 0)
    for y0, x0 in zip(*np.where(small)):
        if seen[y0, x0]: continue
        stack = [(y0, x0)]; seen[y0, x0] = True; n = 0; top = bot = y0
        while stack:
            y, x = stack.pop(); n += 1; top = min(top, y); bot = max(bot, y)
            for yy, xx in ((y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1)):
                if 0 <= yy < h and 0 <= xx < w and small[yy, xx] and not seen[yy, xx]:
                    seen[yy, xx] = True; stack.append((yy, xx))
        if n > best[0]: best = (n, top, bot)
    return float((best[2] - best[1] + 1) * 2)


def shrink(crop, f):
    """Premultiplied area filter, alpha cut at 50 %."""
    al = crop[..., 3:4] / 255.0
    pm = np.concatenate([crop[..., :3] * al, crop[..., 3:4]], -1).astype(np.float32)
    nw, nh = max(1, int(round(crop.shape[1] * f))), max(1, int(round(crop.shape[0] * f)))
    ch = [np.array(Image.fromarray(pm[..., k]).resize((nw, nh), Image.BOX if f < 1 else Image.BILINEAR)) for k in range(4)]
    a = ch[3] / 255.0; rgb = np.stack(ch[:3], -1) / np.maximum(a[..., None], 1e-6)
    out = np.zeros((nh, nw, 4), np.uint8); keep = a >= .5
    out[keep, :3] = np.clip(rgb[keep], 0, 255).astype(np.uint8); out[keep, 3] = 255
    return out


def build_palette(frames, colors):
    px = np.concatenate([f[f[..., 3] > 0][:, :3] for f in frames])
    rng = np.random.default_rng(7); px = px[rng.choice(len(px), min(len(px), 200000), replace=False)]
    side = int(np.ceil(np.sqrt(len(px))))
    mosaic = np.zeros((side * side, 3), np.uint8); mosaic[:len(px)] = px; mosaic[len(px):] = px[0]
    return Image.fromarray(mosaic.reshape(side, side, 3)).quantize(colors=colors, method=Image.MEDIANCUT, dither=Image.NONE)


def apply_palette(frame, pal):
    rgb = Image.fromarray(np.ascontiguousarray(frame[..., :3])).quantize(palette=pal, dither=Image.NONE).convert("RGB")
    out = frame.copy(); out[..., :3] = np.array(rgb); out[frame[..., 3] == 0] = 0
    return out


def place(frame, cell, up):
    """Frame into a cell: bottom of the figure on the foot line, mass centre on the centre line; integer enlargement."""
    if up > 1: frame = np.repeat(np.repeat(frame, up, axis=0), up, axis=1)
    h, w = frame.shape[:2]; foot = cell - 8 * up
    m = frame[..., 3] > 0; cx = int(round(np.where(m)[1].mean()))
    x0, y0 = cell // 2 - cx, foot - h
    out = np.zeros((cell, cell, 4), np.uint8)
    sx0, sy0 = max(0, -x0), max(0, -y0); dx0, dy0 = max(0, x0), max(0, y0)
    w2, h2 = min(w - sx0, cell - dx0), min(h - sy0, cell - dy0)
    out[dy0:dy0 + h2, dx0:dx0 + w2] = frame[sy0:sy0 + h2, sx0:sx0 + w2]
    return out, (w2 < w - sx0 or h2 < h - sy0 or sx0 > 0 or sy0 > 0)


def plan_figure(src, name, report, findings):
    cfg = FIGURES[name]; base = source_dir(cfg.get("base")) / cfg["folder"]
    astral = name.startswith("astral")
    atlases = dict(MIREHEART_ATLASES if name == "mireheart" else (ASTRAL_ATLASES if astral else WITCH_ATLASES))
    actions = dict(MIREHEART_ACTIONS if name == "mireheart" else (ASTRAL_ACTIONS if astral else WITCH_ACTIONS)); actions.update(ACTION_FIX.get(name, {}))
    cut, scale = {}, {}
    for key, (stem, cols, match) in atlases.items():
        stem = stem or cfg["spell"]
        try: cut[key] = cut_atlas(base / (stem + ".png"), cols, cfg.get("clean"))
        except ValueError as e: findings.append("%s %s: %s" % (name, stem, e)); return []
    painted = float(np.median([cut["pose"][r][0].shape[0] for r in range(8)]))
    scale["pose"] = (cfg["ref"] or painted) / painted                 # ref 0: the painted size is the game size
    if report: print("%-9s painted height %.0f px" % (name, painted))
    for key, (stem, cols, (pcol, own)) in atlases.items():
        if key == "pose": continue
        ratio = np.median([body_height(cut["pose"][r][pcol]) / np.median([body_height(cut[key][r][c]) for c in own]) for r in range(8)])
        scale[key] = scale["pose"] * float(ratio)
    if report:
        for key in atlases: print("%-9s %-6s x%.3f" % (name, key, scale[key]))
    plan = {}
    for action, cells in actions.items():
        for r, d in enumerate(DIRS):
            frames = []
            for key, col in cells:
                frames.append(shrink(cut[key][r][col], scale[key]))
            plan["spr_boss_%s_%s_%s" % (name, action, d)] = frames
    pal = build_palette([f for fr in plan.values() for f in fr], cfg["colors"])
    out = []
    for sname, frames in plan.items():
        placed = []
        for i, f in enumerate(frames):
            p, clipped = place(apply_palette(f, pal), cfg["cell"], cfg["up"])
            if clipped: findings.append("%s %d: does not fit the %d px cell" % (sname, i, cfg["cell"]))
            placed.append(p)
        out.append((sname, placed))
    return out


def sheet(plan, path, scale=1):
    """Rows: sprite; frames side by side; cell crops on a dark green ground (review only)."""
    cell = max(f[0].shape[0] for _, f in plan)
    W = 4 * cell; H = len(plan) * cell
    im = Image.new("RGBA", (W, H), (52, 62, 52, 255))
    for r, (name, frames) in enumerate(plan):
        for c, f in enumerate(frames[:4]):
            im.alpha_composite(Image.fromarray(f), (c * cell + (cell - f.shape[1]) // 2, r * cell + (cell - f.shape[0])))
    if scale != 1: im = im.resize((int(W * scale), int(H * scale)), Image.NEAREST)
    im.convert("RGB").save(path)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--check", action="store_true"); ap.add_argument("--report", action="store_true")
    ap.add_argument("--sheet"); ap.add_argument("--only")
    args = ap.parse_args()
    src = source_dir(); findings = []; plan = []
    for name in FIGURES:
        if args.only and name != args.only: continue
        part = plan_figure(src, name, args.report, findings)
        print("%-9s %d sprites, %d frames" % (name, len(part), sum(len(f) for _, f in part)))
        plan += part
    if args.sheet: sheet(plan, args.sheet, .5); print("sheet: " + args.sheet)
    if args.check:
        for name, frames in plan:
            yy = ROOT / "sprites" / name / (name + ".yy")
            if not yy.exists(): findings.append("%s: missing in the project" % name); continue
            order = re.findall(r'\{"\$GMSpriteFrame":"v1","%Name":"([^"]+)"', yy.read_text(encoding="utf-8"))
            if len(order) != len(frames): findings.append("%s: %d frames, %d expected" % (name, len(order), len(frames))); continue
            for i, f in enumerate(frames):
                if not np.array_equal(np.array(Image.open(ROOT / "sprites" / name / (order[i] + ".png")).convert("RGBA")), f):
                    findings.append("%s %d: differs from the source" % (name, i)); break
    for f in findings: print("FINDING " + f)
    if args.check or args.sheet or args.report:
        print("check: %d findings" % len(findings)); return 1 if findings else 0
    if findings: raise SystemExit("findings above; nothing imported")
    import gm_project
    proj = gm_project.Project()
    for name, frames in plan:
        c = frames[0].shape[0]; up = FIGURES[name.split("_")[2]]["up"]
        proj.sprite(name, frames, (c // 2, c - 8 * up), texgroup="Default")
    proj.save()
    print("imported %d sprites (%d new in the project file)" % (len(plan), len(proj.added)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
