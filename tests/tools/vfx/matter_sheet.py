"""Fire, smoke and dust of the effects, step 2: the simulations (matter_sim.py) become picture sequences for the game.

  python tests/tools/vfx/matter_sheet.py DIR [NAME ...]        DIR: where matter_sim.py wrote its files

Writes godot/assets/fx/matter/<name>.png, 8 x 8 pictures read row by row. The channels are no colours, so every
element dyes the same matter (shaders/matter.gdshaderinc):
  red    light from above left on the matter, with its own shadow
  green  light from below (a fire inside it, the glow of the ground)
  blue   flame: how hot it burns
  alpha  how much it covers
"""
from __future__ import annotations

import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

OUT = Path(__file__).resolve().parents[3] / "godot/assets/fx/matter"
GRID = 8
# px: edge of one picture; tilt: how far the view looks down (degrees; the game's camera: 52, upright fire less);
# thick: how dense; flame: how bright; loop: frames that overlap; narrow: the picture is this much narrower than high;
# fit: the picture is as high as the matter and as much wider as that is (its height and width are printed);
# crisp: from where to where the heat rises, so that tongues have an edge
VIEWS = {
    "flame": dict(px=192, tilt=12, thick=1.1, flame=2.9, loop=20, narrow=.44, crisp=(.20, .99)),
    "blaze": dict(px=256, tilt=14, thick=1.1, flame=2.6, loop=20, fit=True, crisp=(.20, .99)),
    "burst": dict(px=256, tilt=38, thick=7.0, flame=5.0, loop=0),
    "puff": dict(px=160, tilt=30, thick=7.5, flame=0, loop=0),
    "cloud": dict(px=192, tilt=30, thick=7.5, flame=0, loop=20),
    "dust": dict(px=256, tilt=52, thick=8.0, flame=0, loop=0),
}


def framed(dens, fire, size, V):
    """Middle height and width of the picture that hold the matter of every frame."""
    t = np.radians(V["tilt"])
    lo, hi, wide = 9.0, -9.0, 0.1
    for i in range(0, len(dens), 4):
        full = np.maximum(dens[i], fire[i]).astype(np.float32) > .06
        if not full.any():
            continue
        x, y, z = [np.nonzero(full.any(tuple(k for k in range(3) if k != ax)))[0] * size[ax] / full.shape[ax] for ax in range(3)]
        wide = max(wide, abs(x[[0, -1]] - size[0] / 2).max())
        up = [zz * np.cos(t) + (yy - size[1] / 2) * np.sin(t) * .8 for zz in (z[0], z[-1]) for yy in (y[0], y[-1])]
        lo, hi = min(lo, *up), max(hi, *up)
    if V.get("fit"):
        return dict(V, mid=(lo + hi) / 2 / np.cos(t), span=(hi - lo) * 1.04, narrow=wide * 2 * 1.1 / ((hi - lo) * 1.04))
    return dict(V, mid=(lo + hi) / 2 / np.cos(t), span=min(max(wide * 2, hi - lo) * 1.12, max(size) * 1.1))


def turned(vol, size, V):
    """The volume seen by the camera: axes picture y (down), picture x, depth (away)."""
    n = V["px"]
    step = V["span"] / n
    deep = n // 2
    dz = V["span"] * 1.15 / deep
    t = np.radians(V["tilt"])
    right = np.array([1.0, 0, 0])
    away = np.array([0, np.cos(t), -np.sin(t)])
    down = np.array([0, -np.sin(t), -np.cos(t)])
    dims = np.array(vol.shape)
    per = dims / np.array(size)
    M = np.column_stack([down * step, right * step * V.get("narrow", 1.0), away * dz]) * per[:, None]
    centre = np.array([size[0] / 2, size[1] / 2, V["mid"]]) * per
    off = centre - M @ np.array([n / 2, n / 2, deep / 2])
    return ndimage.affine_transform(vol.astype(np.float32), M, off, (n, n, deep), order=1), dz, step


def picture(args):
    d, f, size, V = args
    d, dz, step = turned(np.clip(d, 0, 4), size, V)
    k = V["thick"]
    # light that comes through the matter: from above, from the left, from the camera's side, from below
    top = np.exp(-(np.cumsum(d, 0) - d) * step * k * .55)
    left = np.exp(-(np.cumsum(d, 1) - d) * step * k * .55)
    below = np.exp(-(np.cumsum(d[::-1], 0)[::-1] - d) * step * k * .55)
    seen = np.exp(-(np.cumsum(d, 2) - d) * dz * k)
    part = 1 - np.exp(-d * dz * k)
    w = seen * part
    cover = w.sum(2)
    lit = ((.55 * top + .30 * left + .15 * seen) * w).sum(2) / np.maximum(cover, 1e-3)
    low = (below * w).sum(2) / np.maximum(cover, 1e-3)
    heat = np.zeros_like(cover)
    if V["flame"]:
        fl, _, _ = turned(np.clip(f, 0, 4), size, V)
        heat = 1 - np.exp(-(fl * seen ** .5).sum(2) * dz * V["flame"])
        if "crisp" in V:
            u = np.clip((heat - V["crisp"][0]) / (V["crisp"][1] - V["crisp"][0]), 0, 1)
            heat = u * u * (3 - 2 * u)
            cover = np.clip(heat * 2.6, 0, 1)
        cover = np.maximum(cover, heat)
    return np.dstack([lit, low, heat, cover]).astype(np.float32)


def sheet(name, home, pool):
    V = VIEWS[name]
    with np.load(home / f"{name}.npz") as z:
        dens, fire, size = z["density"], z["flame"], z["size"]
    V = framed(dens, fire, size, V)
    frames = list(pool.map(picture, [(dens[i], fire[i], size, V) for i in range(len(dens))], chunksize=4))
    n, L = GRID * GRID, V["loop"]
    if L:                                    # the end fades into what came before the beginning: no jump
        whole = frames
        frames = whole[L:L + n]
        for i in range(L):
            t = (i + 1) / (L + 1)
            frames[n - L + i] = whole[n + i] * (1 - t) + whole[i] * t
    frames = frames[:n]
    px = V["px"]
    r = np.abs(np.linspace(-1, 1, px))
    edge = np.clip((1 - r) / .10, 0, 1)      # nothing is cut at the edge of a picture
    rim = np.minimum.outer(edge, edge)[..., None] if name not in ("flame", "blaze") else np.minimum.outer(np.clip((1 - np.linspace(-1, 1, px)) / .02, 0, 1) * edge.clip(0, 1) ** .5, edge)[..., None]
    top = max(float(np.percentile(f[..., 0][f[..., 3] > .3], 98)) for f in frames if (f[..., 3] > .3).any())
    out = np.zeros((px * GRID, px * GRID, 4), np.float32)
    for i, f in enumerate(frames):
        f = f.copy()
        f[..., 0] = np.clip(f[..., 0] / top, 0, 1)
        f[..., 2:] *= rim
        solid = f[..., 3] > .02              # colours run on under the thin edge
        if solid.any():
            ind = ndimage.distance_transform_edt(~solid, return_distances=False, return_indices=True)
            f[..., :2] = f[..., :2][tuple(ind)]
        y, x = divmod(i, GRID)
        out[y * px:(y + 1) * px, x * px:(x + 1) * px] = f
    OUT.mkdir(parents=True, exist_ok=True)
    Image.fromarray((np.clip(out, 0, 1) * 255 + .5).astype(np.uint8)).save(OUT / f"{name}.png", compress_level=6)
    return f"{name}: {len(frames)} pictures of {px} px, covers up to {out[..., 3].max():.2f}, flame up to {out[..., 2].max():.2f}, {V['span'] * V.get('narrow', 1.0):.1f} m wide, {V['span']:.1f} m high"


def main():
    home = Path(sys.argv[1])
    with ProcessPoolExecutor(max_workers=8) as pool:
        for name in sys.argv[2:] or list(VIEWS):
            print(sheet(name, home, pool), flush=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
