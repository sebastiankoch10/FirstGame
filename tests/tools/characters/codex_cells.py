#!/usr/bin/env python3
"""Cutting poses out of Codex concept sheets (2026-12): grid cells, connected parts, scale measures.

Codex delivered ImageGen sheets whose canvas does not keep the 160 x 160 cell grid: the rows and columns of a sheet are
equal parts of the canvas, but a pose (a swung chain, a long blade, a fox beside the figure) may reach over the cell
border and neighbouring rows may touch. A pose is therefore cut as connected parts, not as a rectangle:

  - the window is the cell plus a margin (wide sideways, small up and down, so a touching neighbour row stays out);
  - the main part is the connected region (8 neighbours, alpha > ALPHA_CUT) that covers most of the middle of the cell;
  - detached bits (a ball whose chain has a gap, a staff orb) join it when their centre lies in the cell and, with
    `beside=False`, inside the main part's box; `beside=False` keeps a companion standing next to the figure out.

No SciPy in this project: labelling runs over row runs with a small union-find.
Used by import_codex_figures.py (figures, auto-hit poses) and import_attack_fx.py (effect boards).
"""
from __future__ import annotations

import numpy as np

ALPHA_CUT = 60


def label(mask: np.ndarray) -> tuple[np.ndarray, int]:
    """Connected components (8 neighbours) of a boolean mask; returns (labels int32, count). 0 = background."""
    h, w = mask.shape
    runs = []          # (row, x0, x1) half open
    starts = []        # index of the first run of each row
    for y in range(h):
        starts.append(len(runs))
        row = mask[y]
        if not row.any():
            continue
        d = np.diff(np.concatenate(([0], row.view(np.int8), [0])))
        for a, b in zip(np.where(d == 1)[0], np.where(d == -1)[0]):
            runs.append((y, int(a), int(b)))
    starts.append(len(runs))
    parent = list(range(len(runs)))

    def find(i):
        while parent[i] != i:
            parent[i] = parent[parent[i]]; i = parent[i]
        return i
    for y in range(1, h):
        prev = range(starts[y - 1], starts[y]); cur = range(starts[y], starts[y + 1])
        j0 = prev.start
        for i in cur:
            _, a, b = runs[i]
            # runs are half open [a, b); with 8 neighbours [pa, pb) touches when pb >= a and pa <= b
            while j0 < prev.stop and runs[j0][2] < a:
                j0 += 1
            for j in range(j0, prev.stop):
                _, pa, pb = runs[j]
                if pa > b:
                    break
                ri, rj = find(i), find(j)
                if ri != rj: parent[ri] = rj
    lab = np.zeros((h, w), np.int32); ids = {}
    for i, (y, a, b) in enumerate(runs):
        r = find(i)
        if r not in ids: ids[r] = len(ids) + 1
        lab[y, a:b] = ids[r]
    return lab, len(ids)


def _segments(profile, gap):
    on = profile > 2
    segs, s = [], None
    for i, v in enumerate(on):
        if v and s is None: s = i
        if not v and s is not None: segs.append([s, i]); s = None
    if s is not None: segs.append([s, len(on)])
    out = []
    for q in segs:
        if out and q[0] - out[-1][1] < gap: out[-1][1] = q[1]
        else: out.append(q)
    return [q for q in out if q[1] - q[0] > 8]


def _bounds(profile, parts):
    """Cell borders along one axis: the gaps between the figures when exactly `parts` groups are found, else equal
    parts of the content's extent (some sheets draw their figures only in the middle of the canvas)."""
    n = len(profile)
    segs = _segments(profile, max(4, n // 200))
    if len(segs) == parts:
        cuts = [0] + [(segs[i][1] + segs[i + 1][0]) // 2 for i in range(parts - 1)] + [n]
        # the outer cells end one cell size beyond their figure's middle, not at the canvas edge
        mids = [(a + b) / 2 for a, b in segs]
        size = float(np.median(np.diff(mids))) if parts > 1 else float(n)
        cuts[0] = max(0, int(mids[0] - size / 2)); cuts[-1] = min(n, int(mids[-1] + size / 2) + 1)
        return cuts
    on = np.where(profile > 2)[0]
    lo, hi = (int(on.min()), int(on.max()) + 1) if len(on) else (0, n)
    step = (hi - lo) / parts
    cuts = [int(round(lo + i * step)) for i in range(parts + 1)]
    cuts[0], cuts[-1] = 0, n
    return cuts


_GRIDS: dict = {}


def _kmeans1(values, k, iters=30):
    v = np.sort(np.asarray(values, float))
    c = np.array([v[int((i + .5) * len(v) / k)] for i in range(k)])
    for _ in range(iters):
        a = np.argmin(np.abs(v[:, None] - c[None]), 1)
        nc = np.array([v[a == i].mean() if (a == i).any() else c[i] for i in range(k)])
        if np.allclose(nc, c): break
        c = nc
    return np.sort(c)


def _cluster_bounds(centres, parts, n):
    c = _kmeans1(centres, parts)
    size = float(np.median(np.diff(c))) if parts > 1 else float(n)
    cuts = [max(0, int(c[0] - size / 2))] + [int((c[i] + c[i + 1]) / 2) for i in range(parts - 1)] + [min(n, int(c[-1] + size / 2) + 1)]
    return cuts


def grid(sheet, rows, cols):
    """Cell borders (row borders, column borders). The figures are found as connected parts; when about one large
    part per cell exists, the borders lie halfway between the clustered figure centres (ImageGen drew rows of
    different size on one sheet, so equal parts of the canvas cut a large row). Otherwise the gaps in the projections
    or equal parts of the content decide (_bounds)."""
    key = (id(sheet), sheet.shape, rows, cols)
    if key not in _GRIDS:
        m = sheet[..., 3] > ALPHA_CUT
        lab, n = label(m)
        sizes = np.bincount(lab.ravel(), minlength=n + 1); sizes[0] = 0
        top = np.sort(sizes)[::-1][:rows * cols]
        big = [k for k in range(1, n + 1) if len(top) and sizes[k] >= .3 * np.median(top)]
        if rows * cols * .85 <= len(big) <= rows * cols * 1.3:
            ys, xs = [], []
            for k in big:
                ky, kx = np.where(lab == k); ys.append(ky.mean()); xs.append(kx.mean())
            _GRIDS[key] = (_cluster_bounds(ys, rows, m.shape[0]), _cluster_bounds(xs, cols, m.shape[1]))
        else:
            _GRIDS[key] = (_bounds(m.sum(1), rows), _bounds(m.sum(0), cols))
    return _GRIDS[key]


def _erode(m, k):
    for _ in range(k):
        e = m.copy()
        e[1:, :] &= m[:-1, :]; e[:-1, :] &= m[1:, :]; e[:, 1:] &= m[:, :-1]; e[:, :-1] &= m[:, 1:]
        m = e
    return m


def _dilate(m, k):
    for _ in range(k):
        d = m.copy()
        d[1:, :] |= m[:-1, :]; d[:-1, :] |= m[1:, :]; d[:, 1:] |= m[:, :-1]; d[:, :-1] |= m[:, 1:]
        d[1:, 1:] |= m[:-1, :-1]; d[:-1, :-1] |= m[1:, 1:]; d[1:, :-1] |= m[:-1, 1:]; d[:-1, 1:] |= m[1:, :-1]
        m = d
    return m


def cell_box(sheet, rows, cols, row, col):
    ys, xs = grid(sheet, rows, cols)
    return ys[row], ys[row + 1], xs[col], xs[col + 1]


def cut(sheet: np.ndarray, rows: int, cols: int, row: int, col: int, beside: bool = True,
        side_pad: float = .45, vert_pad: float = .06, min_bit: int = 12) -> np.ndarray | None:
    """RGBA crop of the pose in cell (row, col) with everything that belongs to it; None if the cell is empty.
    The crop keeps the cell's origin: returns (crop, (ox, oy)) where (ox, oy) is the crop's top left in sheet pixels."""
    h, w = sheet.shape[:2]
    y0, y1, x0, x1 = cell_box(sheet, rows, cols, row, col)
    ch, cw = y1 - y0, x1 - x0
    wy0, wy1 = max(0, y0 - int(ch * vert_pad)), min(h, y1 + int(ch * vert_pad))
    wx0, wx1 = max(0, x0 - int(cw * side_pad)), min(w, x1 + int(cw * side_pad))
    win = sheet[wy0:wy1, wx0:wx1]
    mask = win[..., 3] > ALPHA_CUT
    # without companions: thin bridges (a glowing tail touching the robe) are opened by an erosion of two pixels,
    # the chosen part is grown back inside the mask afterwards
    work = _erode(mask, 2) if not beside else mask
    lab, n = label(work)
    if n == 0:
        return None
    # middle of the cell: the central 40 % across, 70 % down
    my0, my1 = y0 - wy0 + int(ch * .15), y1 - wy0 - int(ch * .15)
    mx0, mx1 = x0 - wx0 + int(cw * .3), x1 - wx0 - int(cw * .3)
    mid = lab[my0:my1, mx0:mx1]
    counts = np.bincount(mid.ravel(), minlength=n + 1); counts[0] = 0
    if counts.max() == 0:
        return None
    main = int(np.argmax(counts))
    keep = lab == main
    if not beside:
        keep = _dilate(keep, 2) & mask
        lab, n = label(mask & ~keep)
        lab[keep] = 0
    ys, xs = np.where(keep)
    by0, by1, bx0, bx1 = ys.min(), ys.max(), xs.min(), xs.max()
    sizes = np.bincount(lab.ravel(), minlength=n + 1)
    for k in range(1, n + 1):
        if k == main or sizes[k] < min_bit:
            continue
        ky, kx = np.where(lab == k)
        # a part cut by the top or bottom edge of the window is the foot or head of the neighbour row
        if ky.min() == 0 or ky.max() == lab.shape[0] - 1:
            continue
        # a part far above or below the main part belongs to the neighbour row as well
        if ky.max() < by0 - ch * .08 or ky.min() > by1 + ch * .08:
            continue
        cy, cx = ky.mean(), kx.mean()
        in_cell = (y0 - wy0) <= cy < (y1 - wy0) and (x0 - wx0) <= cx < (x1 - wx0)
        if not in_cell:
            continue
        if not beside:
            # only small bits inside her box (a staff ornament); the fox is a large part of its own
            my, mx = (by1 - by0) * .1, (bx1 - bx0) * .1
            if not (by0 - my <= cy <= by1 + my and bx0 - mx <= cx <= bx1 + mx) or len(ky) > .04 * keep.sum():
                continue
        keep |= lab == k
    out = win.copy(); out[~keep] = 0
    ys, xs = np.where(keep)
    return out[ys.min():ys.max() + 1, xs.min():xs.max() + 1]


def body_height(pose: np.ndarray) -> int:
    """Height from the top of the figure to the feet under the body axis (a hanging ball or blade tip beside the
    feet may reach lower; the widest column band of the torso marks the axis)."""
    a = pose[..., 3] > 0
    if not a.any():
        return 0
    nh = a.shape[0]
    band = a[int(nh * .3):max(int(nh * .3) + 1, int(nh * .7))]
    col = np.convolve(band.sum(0).astype(float), np.ones(min(24, a.shape[1])), mode="same")
    cx = int(np.argmax(col)); half = max(6, a.shape[1] // 8)
    rows = np.where(a[:, max(0, cx - half):cx + half + 1].sum(1) >= 3)[0]
    return int(rows.max()) + 1 if len(rows) else nh


def head_width(pose: np.ndarray, band: float = .16) -> float:
    """Median opaque width of the top `band` of the figure (hair and head): a scale measure that does not depend on
    whether the figure stands, crouches or jumps."""
    a = pose[..., 3] > 0
    ys = np.where(a.any(1))[0]
    if not len(ys):
        return 0.0
    top = ys.min(); hh = ys.max() - top + 1
    rows = a[top + int(hh * .03):top + max(2, int(hh * band))]
    widths = [r.sum() for r in rows if r.any()]
    return float(np.median(widths)) if widths else 0.0
