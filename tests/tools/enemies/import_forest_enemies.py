"""Cuts the painted boards of the forest creatures (Codex, 29.11.2026) for tests/tools/godot/import_assets.py
(board_frames). Every board is a grid of 8 directions (columns) x 6 actions (rows: stand, move, wind-up, attack gesture,
hit, death) with one pose per cell. Source: art_paths.FOREST_ENEMIES_2026_11, never changed.
"""
from __future__ import annotations

import sys
from collections import deque
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tests" / "tools" / "assets"))

ORDER_UP = ["up", "up_right", "right", "down_right", "down", "down_left", "left", "up_left"]      # warrior board
ORDER_DOWN = ["down", "down_right", "right", "up_right", "up", "up_left", "left", "down_left"]    # every other board
ROWS = ["stand", "move", "windup", "strike", "hit", "death"]
# game action -> rows of the board
ACTIONS = {"idle": ["stand"], "walk": ["move", "stand"], "attack": ["windup", "strike"], "hurt": ["hit"], "death": ["hit", "death"]}
# name -> file, direction order, background, height of the standing pose in the game, lift
# (lift: pixels the lowest point floats above the ground for hovering enemies)
BOARDS = {
    "warrior": dict(file="skeleton_warrior_8dir_6actions.png", order=ORDER_UP, dark=False, height=92, lift=0),
    "scout": dict(file="skeleton_scout_8dir_6actions.png", order=ORDER_DOWN, dark=False, height=76, lift=0),
    "guard": dict(file="skeleton_guard_8dir_6actions.png", order=ORDER_DOWN, dark=False, height=110, lift=0,
                  hit_file="skeleton_guard_hit_8dir.png"),   # supplementary board: a real recoil pose for the hit row
    "fairy": dict(file="forest_fairy_8dir_6actions.png", order=ORDER_DOWN, dark=True, height=86, lift=14),
    "snake": dict(file="forest_snake_8dir_6actions.png", order=ORDER_DOWN, dark=True, height=62, lift=0),
    "wisp": dict(file="forest_wisp_8dir_6actions_and_elite.png", order=ORDER_DOWN, dark=True, height=74, lift=12, grid_w=1287),
}
ELITE = dict(box=(1290, 150, 1536, 720), height=132, lift=14)



def source_dir() -> Path:
    import art_paths
    return art_paths.FOREST_ENEMIES_2026_11


def components(m: np.ndarray, conn8: bool = True):
    """List of (ys, xs) index arrays, largest first."""
    h, w = m.shape
    seen = np.zeros_like(m, bool)
    nb = [(dy, dx) for dy in (-1, 0, 1) for dx in (-1, 0, 1) if (dy or dx) and (conn8 or dy == 0 or dx == 0)]
    comps = []
    for y0, x0 in zip(*np.nonzero(m)):
        if seen[y0, x0]:
            continue
        q = deque([(y0, x0)]); seen[y0, x0] = True; ys = []; xs = []
        while q:
            y, x = q.popleft(); ys.append(y); xs.append(x)
            for dy, dx in nb:
                ny, nx = y + dy, x + dx
                if 0 <= ny < h and 0 <= nx < w and m[ny, nx] and not seen[ny, nx]:
                    seen[ny, nx] = True; q.append((ny, nx))
        comps.append((np.array(ys), np.array(xs)))
    comps.sort(key=lambda c: -len(c[0]))
    return comps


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
