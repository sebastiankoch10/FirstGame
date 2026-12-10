"""Forest enemies from the reference boards of Codex (user order 29.11.2026): skeleton warrior, scout and guard,
forest fairy, forest snake, forest wisp with its elite form, and their attack effects.

Source: FirstGame_ArtPack/enemies/forest_enemies_2026-11 (copies of the boards; the originals stay untouched). Every
board is a grid of 8 directions (columns) x 6 actions (rows: stand, move, wind-up, attack gesture, hit, death) with one
pose per cell. Bodies carry no attack effects; those come from the separate effect board.

What the tool does (prototype quality, one pose per action and direction):
- cuts every cell (transparent boards: connected pieces by their centre; dark boards: background keyed per cell),
- scales a board with ONE factor so that the standing pose has the enemy's height in the game (1 art pixel = 1 world
  pixel, sizes after the size sheet of Codex with the Samurai of 84 px),
- reduces every enemy to one palette and puts each pose on its feet in the middle of a common canvas,
- writes the sprites the game reads: spr_master_skeleton_<role>_<action>_<dir> for the three skeletons (the role sets
  master_skeleton_prefix was prepared for) and spr_en_<kind>_<action>_<dir> for fairy, snake and wisp, spr_en_wispelite
  (one pose) and the effects spr_fx_en_<name> (three phases each).

  python tests/tools/enemies/import_forest_enemies.py            # writes the sprites (GameMaker closed)
  python tests/tools/enemies/import_forest_enemies.py --check    # compares the project with a fresh import
  python tests/tools/enemies/import_forest_enemies.py --sheet X  # review sheet only
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
for sub in ("art", "characters", "levels", "assets"):
    sys.path.insert(0, str(ROOT / "tests" / "tools" / sub))
import pixelize as P  # noqa: E402
from morph import components  # noqa: E402

ORDER_UP = ["up", "up_right", "right", "down_right", "down", "down_left", "left", "up_left"]      # warrior board
ORDER_DOWN = ["down", "down_right", "right", "up_right", "up", "up_left", "left", "down_left"]    # every other board
ROWS = ["stand", "move", "windup", "strike", "hit", "death"]
# game action -> rows of the board
ACTIONS = {"idle": ["stand"], "walk": ["move", "stand"], "attack": ["windup", "strike"], "hurt": ["hit"], "death": ["hit", "death"]}
# name -> file, direction order, background, height of the standing pose in the game, sprite prefix, colours, lift
# (lift: pixels the lowest point floats above the ground for hovering enemies)
BOARDS = {
    "warrior": dict(file="skeleton_warrior_8dir_6actions.png", order=ORDER_UP, dark=False, height=92, prefix="spr_master_skeleton_warrior_", colors=32, lift=0),
    "scout": dict(file="skeleton_scout_8dir_6actions.png", order=ORDER_DOWN, dark=False, height=76, prefix="spr_master_skeleton_scout_", colors=32, lift=0),
    "guard": dict(file="skeleton_guard_8dir_6actions.png", order=ORDER_DOWN, dark=False, height=110, prefix="spr_master_skeleton_guard_", colors=40, lift=0,
                  hit_file="skeleton_guard_hit_8dir.png"),   # supplementary board: a real recoil pose for the hit row
    "fairy": dict(file="forest_fairy_8dir_6actions.png", order=ORDER_DOWN, dark=True, height=86, prefix="spr_en_fairy_", colors=32, lift=14),
    "snake": dict(file="forest_snake_8dir_6actions.png", order=ORDER_DOWN, dark=True, height=62, prefix="spr_en_snake_", colors=32, lift=0),
    "wisp": dict(file="forest_wisp_8dir_6actions_and_elite.png", order=ORDER_DOWN, dark=True, height=74, prefix="spr_en_wisp_", colors=32, lift=12, grid_w=1287),
}
ELITE = dict(box=(1290, 150, 1536, 720), height=132, name="spr_en_wispelite", lift=14)
# effect board: 3 x 2 fields, three phases each; name -> (column, row, largest phase in game pixels)
# (column, row, size in the game). The game draws every effect at 1 (user 05.12.2026: no free scale), so the size of an
# area effect is its hit diameter times 1.1: leaves 50 * 2.2, wisp 66 * 2.2, the elite wisp 116 * 2.2 as its own sprite.
# the spit (1, 1) is no longer imported: the snake fires a salvo of the bullet hell since 10.12.2026
EFFECTS = {"slash": (0, 0, 58), "dart": (1, 0, 64), "quake": (2, 0, 84), "leaves": (0, 1, 110), "wisp": (2, 1, 145),
           "wisp_big": (2, 1, 255)}
EFFECT_FILE = "attack_effects_reference.png"


def source_dir() -> Path:
    import art_paths
    return art_paths.FOREST_ENEMIES_2026_11


def keyed(cell: np.ndarray) -> np.ndarray:
    """Dark board cell -> RGBA: everything that is connected to the border and close to the background goes."""
    rgb = cell[..., :3].astype(np.int32); h, w = rgb.shape[:2]
    ring = np.concatenate([rgb[2:5].reshape(-1, 3), rgb[-5:-2].reshape(-1, 3), rgb[:, 2:5].reshape(-1, 3), rgb[:, -5:-2].reshape(-1, 3)])
    bg = np.median(ring, axis=0)
    close = np.abs(rgb - bg).max(axis=2) <= 16
    edge = np.zeros((h, w), bool); edge[:3] = edge[-3:] = True; edge[:, :3] = edge[:, -3:] = True
    close |= edge                                                    # grid lines
    out = np.dstack([cell[..., :3], np.full((h, w), 255, np.uint8)]).copy()
    for ys, xs in components(close):
        if ys.min() <= 2 or xs.min() <= 2 or ys.max() >= h - 3 or xs.max() >= w - 3:
            out[ys, xs, 3] = 0
    # soften the rim: a pixel that is still nearly background colour next to transparency goes too
    near = np.abs(rgb - bg).max(axis=2) <= 30
    a = out[..., 3] > 0
    pad = np.pad(a, 1, constant_values=False)
    touch = ~(pad[:-2, 1:-1] & pad[2:, 1:-1] & pad[1:-1, :-2] & pad[1:-1, 2:])
    out[a & touch & near, 3] = 0
    for ys, xs in components(out[..., 3] > 0)[1:]:
        if len(ys) < 14:
            out[ys, xs, 3] = 0
    return out


def cut_board(name: str) -> list[list[np.ndarray]]:
    """rows x 8 RGBA crops of one board (tight boxes)."""
    cfg = BOARDS[name]
    im = np.asarray(Image.open(source_dir() / cfg["file"]).convert("RGBA")).copy()
    H, W = im.shape[:2]; gw = cfg.get("grid_w", W); cw, ch = gw / 8, H / 6
    cells = [[None] * 8 for _ in range(6)]
    if cfg["dark"]:
        for r in range(6):
            for c in range(8):
                x0, x1, y0, y1 = int(round(c * cw)), int(round((c + 1) * cw)), int(round(r * ch)), int(round((r + 1) * ch))
                cells[r][c] = tight(keyed(im[y0:y1, x0:x1]))
        return cells
    alpha = im[..., 3] > 40
    occupied = alpha.any(axis=0); runs = int(np.sum(occupied[1:] & ~occupied[:-1]) + occupied[0])
    if runs != 8:                                                    # neighbours touch: separate them on the column lines
        for c in range(1, 8):
            alpha[:, int(round(c * cw))] = False
    masks = [[np.zeros((H, W), bool) for _ in range(8)] for _ in range(6)]
    for ys, xs in components(alpha):
        if len(ys) < 10:
            continue
        r, c = min(5, int(ys.mean() // ch)), min(7, int(xs.mean() // cw))
        masks[r][c][ys, xs] = True
    for r in range(6):
        for c in range(8):
            part = im.copy(); part[~masks[r][c], 3] = 0
            cells[r][c] = tight(part)
    return cells


def cut_row(file: str) -> list[np.ndarray]:
    """Eight poses of a board with one row (transparent ground), left to right."""
    im = np.asarray(Image.open(source_dir() / file).convert("RGBA")).copy()
    H, W = im.shape[:2]; cw = W / 8; masks = [np.zeros((H, W), bool) for _ in range(8)]
    for ys, xs in components(im[..., 3] > 40):
        if len(ys) >= 10:
            masks[min(7, int(xs.mean() // cw))][ys, xs] = True
    out = []
    for c in range(8):
        part = im.copy(); part[~masks[c], 3] = 0; out.append(tight(part))
    return out


def tight(a: np.ndarray) -> np.ndarray:
    ys, xs = np.nonzero(a[..., 3] > 0)
    if len(ys) == 0:
        return np.zeros((2, 2, 4), np.uint8)
    out = a[ys.min():ys.max() + 1, xs.min():xs.max() + 1].copy()
    out[out[..., 3] == 0] = 0
    return out


def shrink(a: np.ndarray, factor: float) -> Image.Image:
    return P.sharpen(P.premul_down(Image.fromarray(np.ascontiguousarray(a), "RGBA"), factor), .5)


def place(img: Image.Image, canvas: int, lift: int) -> np.ndarray:
    """Pose on its lowest point, the weight of its body in the middle of the canvas."""
    a = np.asarray(img.convert("RGBA")); h, w = a.shape[:2]
    weight = (a[..., 3] > 0).sum(axis=0); cx = float((weight * np.arange(w)).sum() / max(1, weight.sum()))
    out = np.zeros((canvas, canvas, 4), np.uint8)
    x0 = int(round(canvas / 2 - cx)); y0 = canvas - 6 - lift - h
    sx0, sy0 = max(0, -x0), max(0, -y0); dx0, dy0 = max(0, x0), max(0, y0)
    w2, h2 = min(w - sx0, canvas - dx0), min(h - sy0, canvas - dy0)
    if w2 > 0 and h2 > 0:
        out[dy0:dy0 + h2, dx0:dx0 + w2] = a[sy0:sy0 + h2, sx0:sx0 + w2]
    return out


def plan_enemy(name: str, report: bool):
    cfg = BOARDS[name]; cells = cut_board(name)
    stand = float(np.median([cells[0][c].shape[0] for c in range(8)])); factor = cfg["height"] / stand
    if report:
        print("%-8s standing pose %.0f px in the board, factor %.3f" % (name, stand, factor))
    small = [[shrink(cells[r][c], factor) for c in range(8)] for r in range(6)]
    if cfg.get("hit_file"):                                          # the recoil poses are as tall as the standing figure
        hits = cut_row(cfg["hit_file"]); hf = cfg["height"] / float(np.median([h.shape[0] for h in hits]))
        small[ROWS.index("hit")] = [shrink(h, hf) for h in hits]
        if report:
            print("%-8s hit row from %s, factor %.3f" % (name, cfg["hit_file"], hf))
    pal = P.palette_of([im for row in small for im in row], cfg["colors"])
    canvas = int(np.ceil(max(max(im.size) for row in small for im in row) / 8) * 8 + 16 + 2 * cfg["lift"])
    out = []
    for action, rows in ACTIONS.items():
        for c, d in enumerate(cfg["order"]):
            frames = [place(P.quantize(small[ROWS.index(rn)][c], pal), canvas, cfg["lift"]) for rn in rows]
            out.append((cfg["prefix"] + action + "_" + d, frames, (canvas // 2, canvas - 6)))
    return out


def plan_elite(report: bool):
    im = np.asarray(Image.open(source_dir() / BOARDS["wisp"]["file"]).convert("RGBA")).copy()
    x0, y0, x1, y1 = ELITE["box"]; cell = tight(keyed(im[y0:y1, x0:x1]))
    factor = ELITE["height"] / cell.shape[0]; img = shrink(cell, factor)
    if report:
        print("%-8s pose %d px in the board, factor %.3f" % ("elite", cell.shape[0], factor))
    canvas = int(np.ceil(max(img.size) / 8) * 8 + 16 + 2 * ELITE["lift"])
    return [(ELITE["name"], [place(P.quantize(img, P.palette_of([img], 32)), canvas, ELITE["lift"])], (canvas // 2, canvas - 6))]


def plan_effects(report: bool):
    """Three phases per field. The board is drawn on black: brightness becomes opacity, so the glow keeps its soft rim."""
    im = np.asarray(Image.open(source_dir() / EFFECT_FILE).convert("RGB")).astype(np.float32)
    H, W = im.shape[:2]; fw, fh = W / 3, H / 2; out = []
    for name, (col, row, size) in EFFECTS.items():
        f = im[int(row * fh) + 6:int((row + 1) * fh) - 6, int(col * fw) + 6:int((col + 1) * fw) - 6]
        lum = f.max(axis=2); lit = lum > 38
        cols = lit.any(axis=0); edges = []; start = None
        for x, v in enumerate(cols):                                # phases are separated by empty columns
            if v and start is None: start = x
            if not v and start is not None:
                if x - start > 14: edges.append((start, x))
                start = None
        if start is not None: edges.append((start, len(cols)))
        while len(edges) > 3:                                       # join the two closest runs until three are left
            gaps = [edges[i + 1][0] - edges[i][1] for i in range(len(edges) - 1)]; k = int(np.argmin(gaps))
            edges[k:k + 2] = [(edges[k][0], edges[k + 1][1])]
        if len(edges) != 3:
            w3 = f.shape[1] // 3; edges = [(i * w3, (i + 1) * w3) for i in range(3)]
        parts = []
        for x0, x1 in edges:
            p = f[:, max(0, x0 - 4):x1 + 4]; pl = p.max(axis=2); ys = np.nonzero((pl > 38).any(axis=1))[0]
            p = p[max(0, ys.min() - 4):ys.max() + 5]
            alpha = np.clip((p.max(axis=2) - 22) * 2.6, 0, 255)
            rgb = np.clip(p * (255.0 / np.maximum(p.max(axis=2, keepdims=True), 60.0)) * (np.clip(p.max(axis=2, keepdims=True), 60, 255) / 255.0) ** .5, 0, 255)
            parts.append(np.dstack([rgb, alpha]).astype(np.uint8))
        factor = size / max(max(p.shape[0], p.shape[1]) for p in parts)
        small = [np.asarray(P.premul_down(Image.fromarray(np.ascontiguousarray(p), "RGBA"), factor)) for p in parts]
        canvas = int(np.ceil(max(max(s.shape[0], s.shape[1]) for s in small) / 8) * 8 + 8)
        frames = []
        for s in small:
            o = np.zeros((canvas, canvas, 4), np.uint8); y0 = (canvas - s.shape[0]) // 2; x0 = (canvas - s.shape[1]) // 2
            o[y0:y0 + s.shape[0], x0:x0 + s.shape[1]] = s; frames.append(o)
        if report:
            print("%-8s effect, phases %s, factor %.3f, canvas %d" % (name, [e[1] - e[0] for e in edges], factor, canvas))
        out.append(("spr_fx_en_" + name, frames, (canvas // 2, canvas // 2)))
    return out


def sheet(plan, path):
    by = {}
    for name, frames, _ in plan:
        by.setdefault(name.rsplit("_", 1)[0] if "_fx_" not in name and "elite" not in name else name, []).append((name, frames))
    rows = [(n, f) for n, f, _ in plan if n.endswith("_down") or n.endswith("_right") or "_fx_" in n or "elite" in n]
    cell = max(f[0].shape[0] for _, f in rows); W = 4 * cell; Hh = len(rows) * cell
    im = Image.new("RGBA", (W, Hh), (46, 58, 46, 255))
    for r, (name, frames) in enumerate(rows):
        for c, f in enumerate(frames[:4]):
            im.alpha_composite(Image.fromarray(f), (c * cell + (cell - f.shape[1]) // 2, r * cell + (cell - f.shape[0])))
    im.convert("RGB").save(path)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--check", action="store_true"); ap.add_argument("--report", action="store_true"); ap.add_argument("--sheet")
    args = ap.parse_args()
    plan = []
    for name in BOARDS:
        part = plan_enemy(name, args.report); plan += part
        print("%-8s %d sprites, %d frames" % (name, len(part), sum(len(f) for _, f, _ in part)))
    plan += plan_elite(args.report); fx = plan_effects(args.report); plan += fx
    print("elite and effects: %d sprites" % (1 + len(fx)))
    if args.sheet:
        sheet(plan, args.sheet); print("sheet: " + args.sheet)
    if args.check:
        findings = []
        for name, frames, _ in plan:
            d = ROOT / "sprites" / name
            if not (d / (name + ".yy")).exists():
                findings.append("%s: missing in the project" % name); continue
            pngs = sorted(p for p in d.glob("*.png"))
            if len(pngs) != len(frames):
                findings.append("%s: %d frames in the project, %d in the source" % (name, len(pngs), len(frames)))
        for f in findings[:20]:
            print("  " + f)
        print("check: %d findings" % len(findings)); return 1 if findings else 0
    if args.sheet:
        return 0
    from gm_project import Project
    proj = Project(); before = len(proj.added) if hasattr(proj, "added") else 0
    for name, frames, origin in plan:
        proj.sprite(name, [Image.fromarray(f) for f in frames], origin, texgroup="Default")
    proj.save()
    print("imported %d sprites (%d new in the project file)" % (len(plan), len(proj.added) - before if hasattr(proj, "added") else -1))
    return 0


if __name__ == "__main__":
    sys.exit(main())
