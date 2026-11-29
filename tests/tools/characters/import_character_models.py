# -*- coding: utf-8 -*-
"""Import the player figures (art_paths.CHARACTER_DESIGNS_2026_11, Codex, 28.11.2026) as GameMaker sprites.

Source per class: <folder>/A/animationen/richtungen/<direction>/<state>.png, horizontal strips of 160 x 160 cells.
The delivery draws down, down_left, left, up_left and up; the right-hand directions are mirrors and are mirrored at
draw time in the game (scripts/player_artpack), so only the five drawn directions are imported.

What the tool corrects (findings of 29.11.2026):
  - Scale. Apart from "down", Codex enlarged every frame on its own until it filled the cell (144 px high or 154 px
    wide), so a crouching attack frame came out much larger than a walking frame. The source storyboards
    (quellen/<name>_animation_<direction>_atlas.png) draw all frames of a direction at one scale. The tool reads the
    figure height of every frame there and shrinks the delivered frame so that the standing figure is STAND px high
    and every other frame keeps its height relative to it. "down" was delivered at one scale (checked against
    quellen/*_animation_atlas_01/02): it is shrunk by one factor. Frames the storyboard does not hold (the separately
    delivered back view dodge of the ranger) take their height ratio from the "down" strip.
  - Size. 80 px standing height like the earlier figures (enemies 58 px, view 960 x 540, drawn 1:1).
  - Colours. "down" used 24 colours more than the other directions (another cape and hair shade, so the figure
    changed colour when it turned). Every frame is mapped to the 24 colours of the drawn side and back views.
  - Hard alpha (50 %), nothing left in transparent pixels.
The feet stay on line 144 of the 160 x 160 cell (origin 80/145, like before). Horizontal placement is Codex's.

Result: spr_fg_<actor>_<state>_<direction> for actor swordsman, mage, ranger; 15 states (16 for the mage) in five
directions. The evade tiers of the delivery (bewegungsstufen/) are not imported (user decision 29.11.2026: no mechanic
yet).

usage: python tests/tools/characters/import_character_models.py [--check] [--report] [--sheet PNG]
  --check   rebuild in memory and compare with the project sprites, change nothing (exit 1 on a finding)
  --report  print the target height of every frame (standing = STAND) per direction
  --sheet   write a contact sheet of every imported frame at game scale (for review), change nothing
"""
import argparse, re, sys
from pathlib import Path
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tests" / "tools" / "levels"))
sys.path.insert(0, str(ROOT / "tests" / "tools" / "assets"))

CELL, FOOT_LINE, ORIGIN, STAND = 160, 144, (80, 145), 80
DRAWN = ("down", "down_left", "left", "up_left", "up")
STATES = ("idle", "walk", "run", "turn", "attack1", "attack2", "attack3", "attack4", "jump", "fall", "landing", "hurt",
          "dodge", "dive", "slide", "death")                       # row order of the storyboards
MODELS = (("schwertmeister", "swordsman", "swordsman"), ("arkanistin", "mage", "mage"), ("waldlaeufer", "ranger", "ranger"))
DENSITY_TOLERANCE = 0.10      # storyboard scale is used while it agrees with the pixel density within 10 %
# Frames whose scale neither the storyboards nor the pixel density can give, set by eye (29.11.2026):
# the ranger's back view dodge was drawn on a sheet of its own with coarser pixels; Codex fitted its frames and the
# standing figure to the same 144 px, and the heads are the same size, so it takes the factor of the standing figure.
SAME_AS_STANDING = {("ranger", "up", "dodge")}
# Codex centred every frame on its outline, so a cape or sword reaching out pushed the body aside (walk -> run jumped
# about 10 px). Upright states are placed by the head instead: the head stays where the standing figure has it.
# Dodge, dive, slide and death move the head on purpose and keep Codex's placement.
HEAD_ALIGNED = ("idle", "walk", "run", "turn", "attack1", "attack2", "attack3", "attack4", "jump", "fall", "landing", "hurt")
HEAD_BAND = 14                # px below the top of the figure that count as the head (game scale)

_D1 = ("idle", "walk", "run", "turn", "attack1", "attack2", "attack3", "attack4")
_D2 = ("jump", "fall", "landing", "hurt", "dodge", "dive", "slide")


def sources(prefix, direction):
    """Storyboards of one direction: [(file stem in quellen/, states in row order)]. Every state not listed in an
    earlier entry falls to the last entry whose states are None (= all remaining states)."""
    if direction == "down":
        death_late = prefix == "mage"                                   # the mage's death row is on the second sheet
        return [("%s_animation_atlas_01" % prefix, _D1 + (() if death_late else ("death",))),
                ("%s_animation_atlas_02" % prefix, _D2 + (("death",) if death_late else ()))]
    name = {"down_left": "downleft", "left": "left", "up_left": "upleft", "up": "up"}[direction]
    if (prefix, direction) == ("ranger", "up"):                         # back view dodge delivered separately
        return [("ranger_animation_up_dodge_atlas", ("dodge",)), ("ranger_animation_up_atlas", None)]
    return [("%s_animation_%s_atlas" % (prefix, name), None)]


def source_dir():
    import art_paths                                                   # the one table of source art paths
    return art_paths.CHARACTER_DESIGNS_2026_11


def strip_dir(src, folder, direction):
    return src / folder / "A" / "animationen" / "richtungen" / direction


def load_strip(path):
    im = np.array(Image.open(path).convert("RGBA"))
    if im.shape[0] != CELL or im.shape[1] % CELL: raise SystemExit("%s: not a strip of %d px cells" % (path, CELL))
    return [im[:, i * CELL:(i + 1) * CELL] for i in range(im.shape[1] // CELL)]


def run_length(cell):
    """Mean length of the runs of one colour along rows and columns (opaque pixels only). Codex enlarged pixel art of
    one density, so this grows with the enlargement factor of the frame, whatever the pose (checked 29.11.2026 against
    the storyboards: predicts the relative scale of a frame within +-5 %, 10th to 90th percentile)."""
    a = cell[..., 3] > 0; rgb = cell[..., :3].astype(np.int64)
    key = (rgb[..., 0] << 16) | (rgb[..., 1] << 8) | rgb[..., 2]
    pixels = runs = 0
    for k, msk in ((key, a), (key.T, a.T)):
        same = (k[:, 1:] == k[:, :-1]) & msk[:, 1:] & msk[:, :-1]
        pixels += int(msk.sum()); runs += int(msk.sum() - same.sum())
    return pixels / max(1, runs)


def head(cell):
    """(centre x, width) of the head: the top HEAD_BAND rows of the figure."""
    a = cell[..., 3] > 0; top = int(np.where(a.any(axis=1))[0].min())
    cols = np.where(a[top:top + HEAD_BAND].any(axis=0))[0]
    return (cols.min() + cols.max()) / 2.0, int(cols.max() - cols.min() + 1)


def shift_x(cell, dx):
    """Move the figure dx px sideways inside its cell (it never reaches the border, see the checks)."""
    if dx == 0: return cell
    out = np.zeros_like(cell)
    if dx > 0: out[:, dx:] = cell[:, :-dx]
    else: out[:, :dx] = cell[:, -dx:]
    return out


def opaque_height(cell):
    ys = np.where((cell[..., 3] > 0).any(axis=1))[0]
    return int(ys.max() - ys.min() + 1) if len(ys) else 0


def bbox(cell):
    ys, xs = np.where(cell[..., 3] > 0)
    return ys.min(), xs.min(), ys.max() + 1, xs.max() + 1


# ---------------------------------------------------------------- storyboards
def _runs(profile, min_gap):
    """(start, end) of the stretches where profile > 0; gaps shorter than min_gap are bridged."""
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
    """Split span into parts at the emptiest columns/lines (for figures that touch their neighbours)."""
    spans = [span]
    while len(spans) < parts:
        k = max(range(len(spans)), key=lambda i: spans[i][1] - spans[i][0])
        a, b = spans[k]; q = (b - a) // 4
        cut = a + q + int(np.argmin(profile[a + q:b - q]))
        spans[k:k + 1] = [(a, cut), (cut, b)]
    return spans


def atlas_sizes(path, counts):
    """Figure size (height, width) per state and frame in a storyboard (one row per state, rows in STATES order).
    counts: frames per state (from the delivered strips). Returns {state: [(h, w), ...]} or raises on a mismatch."""
    a = np.array(Image.open(path).convert("RGBA"))[..., 3] >= 128
    states = [s for s in STATES if s in counts]
    prof = a.sum(axis=1)
    rows = [r for r in _runs(prof, 3) if r[1] - r[0] > 12]
    while len(rows) < len(states):                                     # rows that touch: split the tallest
        k = max(range(len(rows)), key=lambda i: rows[i][1] - rows[i][0])
        rows[k:k + 1] = _split(prof, rows[k], 2)
    if len(rows) != len(states): raise ValueError("%d rows, expected %d" % (len(rows), len(states)))
    out = {}
    for (y0, y1), st in zip(rows, states):
        colp = a[y0:y1].sum(axis=0)
        cols = _runs(colp, 6)
        big = [c for c in cols if a[y0:y1, c[0]:c[1]].sum() > 400]
        while len(big) < counts[st]:                                   # figures that touch: split the widest
            k = max(range(len(big)), key=lambda i: big[i][1] - big[i][0])
            if big[k][1] - big[k][0] < 60: break
            big[k:k + 1] = _split(colp, big[k], 2)
        if len(big) != counts[st]: raise ValueError("%s: %d frames, expected %d" % (st, len(big), counts[st]))
        hs = []
        for x0, x1 in big:
            sub = a[y0:y1, x0:x1]; ys = np.where(sub.any(axis=1))[0]; xs = np.where(sub.any(axis=0))[0]
            hs.append((int(ys.max() - ys.min() + 1), int(xs.max() - xs.min() + 1)))
        out[st] = hs
    return out


# ---------------------------------------------------------------- colour and shrinking
def to_lab(rgb):
    c = np.asarray(rgb, float) / 255.0
    c = np.where(c > 0.04045, ((c + 0.055) / 1.055) ** 2.4, c / 12.92)
    xyz = c @ np.array([[0.4124, 0.3576, 0.1805], [0.2126, 0.7152, 0.0722], [0.0193, 0.1192, 0.9505]]).T
    xyz = xyz / np.array([0.9505, 1.0, 1.089])
    f = np.where(xyz > 0.008856, np.cbrt(xyz), 7.787 * xyz + 16 / 116)
    return np.stack([116 * f[..., 1] - 16, 500 * (f[..., 0] - f[..., 1]), 200 * (f[..., 1] - f[..., 2])], -1)


def class_palette(src, folder):
    """The 24 colours of the drawn side and back views (down_left, left, up_left, up share them)."""
    cols = set()
    for d in DRAWN[1:]:
        for p in strip_dir(src, folder, d).glob("*.png"):
            a = np.array(Image.open(p).convert("RGBA")); cols |= set(map(tuple, a[a[..., 3] > 0][:, :3].tolist()))
    pal = np.array(sorted(cols), float)
    return pal, to_lab(pal)


def shrink(cell, factor, pal, pal_lab):
    """Scale a 160 x 160 cell about the foot point (80, 144) by factor < 1: premultiplied area filter, alpha cut at
    50 %, nearest palette colour in Lab. Returns a new 160 x 160 cell with the feet on FOOT_LINE."""
    y0, x0, y1, x1 = bbox(cell)
    crop = cell[y0:y1, x0:x1].astype(np.float32)
    al = crop[..., 3:4] / 255.0
    pm = np.concatenate([crop[..., :3] * al, crop[..., 3:4]], -1)
    # the crop keeps its position relative to the foot point: new corner = foot + (corner - foot) * factor
    fx, fy = 80.0, float(FOOT_LINE)
    nx0, ny0 = fx + (x0 - fx) * factor, fy + (y0 - fy) * factor
    nw, nh = max(1, int(round((x1 - x0) * factor))), max(1, int(round((y1 - y0) * factor)))
    ch = [np.array(Image.fromarray(pm[..., k]).resize((nw, nh), Image.BOX)) for k in range(4)]
    a = ch[3] / 255.0; rgb = np.stack(ch[:3], -1) / np.maximum(a[..., None], 1e-6)
    keep = a >= 0.5
    out = np.zeros((CELL, CELL, 4), np.uint8)
    if keep.any():
        idx = np.argmin(((to_lab(np.clip(rgb[keep], 0, 255))[:, None, :] - pal_lab[None]) ** 2).sum(-1), 1)
        small = np.zeros((nh, nw, 4), np.uint8); small[keep, :3] = pal[idx].astype(np.uint8); small[keep, 3] = 255
        ys, _ = np.where(small[..., 3] > 0)
        top = int(FOOT_LINE - ys.max())                               # feet exactly on the foot line
        left = int(round(nx0))
        out[top:top + nh, left:left + nw] = small
    return out


# ---------------------------------------------------------------- plan
def plan_class(src, folder, prefix, actor, findings, report):
    pal, pal_lab = class_palette(src, folder)
    if len(pal) > 32: findings.append("%s: %d colours in the side views, at most 32" % (folder, len(pal)))
    plan = []
    strips, target, how, pending = {}, {}, {}, []
    for d in DRAWN:
        strips[d] = {st: load_strip(strip_dir(src, folder, d) / (st + ".png")) for st in STATES if (strip_dir(src, folder, d) / (st + ".png")).exists()}
        counts = {st: len(v) for st, v in strips[d].items()}
        if d != "down" and counts != {st: len(v) for st, v in strips["down"].items()}:
            findings.append("%s %s: states or frame counts differ from down" % (folder, d))
        target[d], how[d], left = {}, {}, dict(counts)
        for stem, states in sources(prefix, d):
            want = {st: left[st] for st in (states if states is not None else list(left)) if st in left}
            for st in want: left.pop(st)
            try:
                hs = atlas_sizes(src / "quellen" / (stem + ".png"), want)
            except (ValueError, FileNotFoundError) as e:
                findings.append("%s %s: storyboard %s not readable (%s)" % (folder, d, stem, e)); continue
            if "idle" in hs:                                            # the sheet holds the standing figure
                for st, h in hs.items(): target[d][st] = [(v[0] * STAND / hs["idle"][0][0], v[1] * STAND / hs["idle"][0][0]) for v in h]; how[d][st] = stem
            else: pending.append((d, stem, hs))
        if left: findings.append("%s %s: no storyboard for %s" % (folder, d, sorted(left)))
    f_idle, r_idle = {}, {}
    for d in DRAWN:
        y0, x0, y1, x1 = bbox(strips[d]["idle"][0])
        f_idle[d], r_idle[d] = STAND / (y1 - y0), run_length(strips[d]["idle"][0])
        # the 50 % alpha cut can drop a thin top row: enlarge the factor in small steps until the standing figure is
        # exactly STAND px high
        for k in range(1, 16):
            if opaque_height(shrink(strips[d]["idle"][0], f_idle[d], pal, pal_lab)) >= STAND: break
            f_idle[d] = STAND / (y1 - y0) * (1 + 0.004 * k)
    # Sheets without a standing figure: one factor per sheet from the pixel density of its frames in the delivered
    # strip (the heights inside the sheet keep the storyboard's proportions).
    for d, stem, hs in pending:
        ratios = []
        for st, h in hs.items():
            for i, v in enumerate(h):
                c = strips[d][st][i]; y0, x0, y1, x1 = bbox(c)
                ratios.append(f_idle[d] * r_idle[d] / run_length(c) * (y1 - y0) / v[0])
        k = float(np.median(ratios))
        for st, h in hs.items(): target[d][st] = [(v[0] * k, v[1] * k) for v in h]; how[d][st] = stem + " (density)"
    head_ref = {d: head(shrink(strips[d]["idle"][0], f_idle[d], pal, pal_lab)) for d in DRAWN}
    for d in DRAWN:
        for st, cells in strips[d].items():
            if st not in target[d]: continue
            frames, heights, marks = [], [], ""
            for i, c in enumerate(cells):
                y0, x0, y1, x1 = bbox(c)
                th, tw = target[d][st][i]
                # Storyboard scale, never larger than the storyboard frame in either direction ...
                f = min(th / (y1 - y0), tw / (x1 - x0))
                # ... unless the delivered frame is another drawing than the storyboard slot (lying instead of
                # crouching, another attack pose): then its pixel density decides.
                f_density = f_idle[d] * r_idle[d] / run_length(c)
                if st == "idle": f = f_idle[d]
                elif (actor, d, st) in SAME_AS_STANDING: f = f_idle[d]; marks += " s%d" % i
                elif abs(f / f_density - 1) > DENSITY_TOLERANCE: f = f_density; marks += " d%d" % i
                frames.append(shrink(c, f, pal, pal_lab)); heights.append(round(f * (y1 - y0)))
            if st in HEAD_ALIGNED: frames = align_heads(frames, head_ref[d])
            plan.append(("spr_fg_%s_%s_%s" % (actor, st, d), frames))
            if report: print("%-9s %-10s %-8s %-40s %s%s" % (actor, d, st, how[d][st], " ".join("%3d" % h for h in heights), marks))
    for name, frames in plan:
        if "_idle_" in name and opaque_height(frames[0]) != STAND: findings.append("%s: standing figure %d px, expected %d" % (name, opaque_height(frames[0]), STAND))
        for i, f in enumerate(frames):
            ys, xs = np.where(f[..., 3] > 0)
            if len(ys) == 0: findings.append("%s %d: empty" % (name, i)); continue
            if ys.max() != FOOT_LINE: findings.append("%s %d: feet on line %d" % (name, i, ys.max()))
            if ys.min() == 0 or xs.min() == 0 or xs.max() == CELL - 1: findings.append("%s %d: touches the cell border" % (name, i))
    return plan


def align_heads(frames, ref):
    """Shift each frame so that its head is where the standing figure's head is. A frame whose head band is not a head
    (a raised sword or staff above it: width off by more than 20 %) takes the shift of the nearest frame before it,
    or after it at the start of the strip."""
    dxs = []
    for f in frames:
        cx, w = head(f)
        dxs.append(int(round(ref[0] - cx)) if 0.8 * ref[1] <= w <= 1.25 * ref[1] else None)
    known = [d for d in dxs if d is not None]
    last = known[0] if known else 0
    for i, d in enumerate(dxs):
        if d is None: dxs[i] = last
        else: last = d
    return [shift_x(f, d) for f, d in zip(frames, dxs)]


def sheet(plan, path):
    """One row per sprite (state and direction), frames side by side, on a dark green ground."""
    tiles = [(name, frames) for name, frames in plan]
    w = max(len(f) for _, f in tiles) * 96; h = len(tiles) * 96
    im = Image.new("RGBA", (w, h), (52, 62, 52, 255))
    for r, (name, frames) in enumerate(tiles):
        for c, f in enumerate(frames):
            im.alpha_composite(Image.fromarray(f).crop((32, 54, 128, 150)), (c * 96, r * 96))
    im.convert("RGB").save(path)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--check", action="store_true"); ap.add_argument("--report", action="store_true"); ap.add_argument("--sheet")
    args = ap.parse_args()
    src = source_dir(); findings = []; plan = []
    for folder, prefix, actor in MODELS:
        part = plan_class(src, folder, prefix, actor, findings, args.report)
        print("%-15s %-9s %d sprites, %d frames" % (folder, actor, len(part), sum(len(f) for _, f in part)))
        plan += part
    if args.sheet:
        sheet(plan, args.sheet); print("sheet: " + args.sheet)
    if args.check:
        for name, frames in plan:
            pngs = sorted((ROOT / "sprites" / name).glob("*.png"))
            if len(pngs) != len(frames): findings.append("%s: %d frames in the project, %d expected" % (name, len(pngs), len(frames))); continue
            yy = (ROOT / "sprites" / name / (name + ".yy")).read_text(encoding="utf-8")
            order = re.findall(r'\{"\$GMSpriteFrame":"v1","%Name":"([^"]+)"', yy)
            for i, f in enumerate(frames):
                png = ROOT / "sprites" / name / (order[i] + ".png") if i < len(order) else pngs[i]
                if not np.array_equal(np.array(Image.open(png).convert("RGBA")), f): findings.append("%s %d: differs from the source" % (name, i)); break
    for f in findings: print("FINDING " + f)
    if args.check or args.sheet or args.report:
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
