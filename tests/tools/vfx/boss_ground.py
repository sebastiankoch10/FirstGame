"""The ground under a boss attack (shaders/boss_ground.gdshader): one tile of 4.6 m that repeats without a seam.

    "C:/Program Files/Python310/python.exe" tests/tools/vfx/boss_ground.py

godot/assets/fx/boss_ground.png (then run.py import):
  red    how near the next great crack is (1 on it): the broken plates of the ground
  green  the same for the fine cracks between them
  blue   a number of its own for every plate (cracks spread plate by plate, plates lie a little brighter or darker)
  alpha  ferns of frost
godot/assets/fx/boss_plates.png, for vast places (13 m a tile): slabs with straight broken edges, not the winding cracks:
  red    how near the next break between two slabs is, green the same for the splinters, blue a number for every slab
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import gaussian_filter, map_coordinates
from scipy.spatial import cKDTree

ROOT = Path(__file__).resolve().parents[3]
SIZE = 1024
rng = np.random.default_rng(20261225)


def soft_noise(sigma):
    n = gaussian_filter(rng.standard_normal((SIZE, SIZE)), sigma, mode="wrap")
    return n / np.abs(n).max()


def plates(count, bend, wobble=0.18):
    """Distance to the nearest border between cells (share of a cell) and the number of the cell, both repeating."""
    side = int(np.sqrt(count))
    g = np.stack(np.meshgrid(np.arange(side), np.arange(side)), -1).reshape(-1, 2)
    pts = (g + 0.5 + rng.uniform(-0.42, 0.42, g.shape)) / side
    own = rng.uniform(0, 1, len(pts))
    near = np.concatenate([pts + (i, j) for i in (-1, 0, 1) for j in (-1, 0, 1)])
    own = np.tile(own, 9)
    y, x = np.mgrid[0:SIZE, 0:SIZE] / SIZE
    x = x + soft_noise(18) * bend / side + soft_noise(5) * bend * wobble / side
    y = y + soft_noise(18) * bend / side + soft_noise(5) * bend * wobble / side
    q = np.stack([x, y], -1).reshape(-1, 2)
    _, at = cKDTree(near).query(q, k=5)
    a = near[at[:, 0]]
    d = np.full(len(q), 9.0)
    for k in range(1, 5):
        b = near[at[:, k]]
        ab = b - a
        d = np.minimum(d, (((a + b) * 0.5 - q) * ab).sum(1) / np.maximum(1e-6, np.linalg.norm(ab, axis=1)))
    return (d * side).reshape(SIZE, SIZE), own[at[:, 0]].reshape(SIZE, SIZE)


def ferns():
    k = 2
    n = SIZE * k
    img = Image.new("L", (n, n), 0)
    draw = ImageDraw.Draw(img)

    def twig(x, y, a, length, wide, deep):
        steps = max(3, int(length / 14))
        for i in range(steps):
            a += rng.normal(0, 0.05)
            nx, ny = x + np.cos(a) * length / steps, y + np.sin(a) * length / steps
            tone = int(255 * min(1.0, 0.45 + 0.2 * wide) * (1.0 - 0.45 * i / steps))
            for ox in (-n, 0, n):
                for oy in (-n, 0, n):
                    draw.line([x + ox, y + oy, nx + ox, ny + oy], fill=tone, width=max(1, int(wide * (1.0 - 0.6 * i / steps))))
            x, y = nx, ny
            if deep > 0 and i > 0:
                for s in (-1, 1):
                    if rng.random() < 0.85:
                        twig(x, y, a + s * np.pi / 3.2, length * 0.42 * (1.0 - 0.75 * i / steps), wide * 0.6, deep - 1)

    for _ in range(70):
        x, y = rng.uniform(0, n, 2)
        a = rng.uniform(0, 2 * np.pi)
        for j in range(rng.integers(3, 6)):
            twig(x, y, a + j * np.pi / 3 * rng.choice([1, 1, 2]), rng.uniform(70, 210), 3.6, 2)
    f = np.asarray(img.resize((SIZE, SIZE), Image.LANCZOS), float) / 255
    return np.clip(f + 0.55 * gaussian_filter(f, 5, mode="wrap") + 0.10 * (soft_noise(7) + 0.6).clip(0, 1), 0, 1)


big, own = plates(64, 0.8)
fine, _ = plates(484, 0.8)
out = np.stack([np.clip(1 - big / 0.34, 0, 1), np.clip(1 - fine / 0.40, 0, 1), own, ferns().clip(0.02, 1)], -1)
path = ROOT / "godot/assets/fx/boss_ground.png"
Image.fromarray((out * 255).astype(np.uint8), "RGBA").save(path)
print(path, out.mean((0, 1)).round(3))

slab, own = plates(49, 0.09, 0.8)
splinter, _ = plates(256, 0.10, 0.8)
out = np.stack([np.clip(1 - slab / 0.26, 0, 1), np.clip(1 - splinter / 0.34, 0, 1), own], -1)
path = ROOT / "godot/assets/fx/boss_plates.png"
Image.fromarray((out * 255).astype(np.uint8), "RGB").save(path)
print(path, out.mean((0, 1)).round(3))
