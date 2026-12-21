"""Builds the soft particle images of the Godot version (K81, "Wucht ohne Fuelle": soft and glowing, no pixel art).

    python tests/tools/godot/build_fx_textures.py

Output: godot/assets/fx/*.png. Everything is computed (fixed seed), nothing is drawn by hand or taken from elsewhere.
"""
from pathlib import Path

import numpy as np
from PIL import Image

OUT = Path(__file__).resolve().parents[3] / "godot" / "assets" / "fx"
RNG = np.random.default_rng(81)


def grid(n, m=None):
    m = m or n
    y, x = np.mgrid[0:m, 0:n]
    return (x + 0.5) / n * 2 - 1, (y + 0.5) / m * 2 - 1


def periodic_noise(n, falloff=1.6, seed=0):
    """Tileable noise in 0..1: white noise filtered in frequency space."""
    rng = np.random.default_rng(seed)
    f = np.fft.fft2(rng.standard_normal((n, n)))
    fy, fx = np.meshgrid(np.fft.fftfreq(n), np.fft.fftfreq(n), indexing="ij")
    k = np.sqrt(fx * fx + fy * fy)
    k[0, 0] = 1
    v = np.real(np.fft.ifft2(f / k ** falloff))
    v -= v.min()
    return v / v.max()


def save_la(name, lum, alpha):
    a = np.clip(alpha, 0, 1)
    l = np.clip(lum, 0, 1)
    img = np.dstack([l, l, l, a])
    Image.fromarray((img * 255 + 0.5).astype(np.uint8), "RGBA").save(OUT / name)


def save_rgba(name, rgb, alpha):
    img = np.dstack([np.clip(rgb, 0, 1), np.clip(alpha, 0, 1)[..., None]])
    Image.fromarray((img * 255 + 0.5).astype(np.uint8), "RGBA").save(OUT / name)


def soft():
    x, y = grid(64)
    r = np.sqrt(x * x + y * y)
    a = np.exp(-(r * 2.4) ** 2) * np.clip(1.15 - r, 0, 1)
    save_la("soft.png", np.ones_like(a), a)


def glow():
    """Wide falloff with a hot centre: core flashes and light pools on the ground."""
    x, y = grid(128)
    r = np.sqrt(x * x + y * y)
    a = (0.08 / (r * r + 0.08)) * np.clip(1 - r, 0, 1) ** 1.5
    save_la("glow.png", np.ones_like(a), a / a.max())


def spark():
    x, y = grid(64, 16)
    a = np.exp(-(y * 2.6) ** 2) * np.clip(1 - np.abs(x), 0, 1) ** 0.7 * np.clip(x * 0.5 + 0.8, 0, 1)
    save_la("spark.png", np.ones_like(a), a)


def puff():
    n = 128
    x, y = grid(n)
    r = np.sqrt(x * x + y * y)
    nz = periodic_noise(n, 1.9, 3)
    a = np.clip(1 - r * (0.85 + 0.5 * nz), 0, 1) ** 1.6 * (0.55 + 0.45 * nz)
    save_la("puff.png", 0.75 + 0.25 * nz, a)


def flame():
    n = 128
    x, y = grid(n)
    nz = periodic_noise(n, 1.7, 5)
    yy = (y + 1) * 0.5                      # 0 top .. 1 bottom
    width = 0.15 + 0.62 * yy ** 0.8
    wob = (nz - 0.5) * 0.5 * (1 - yy)
    body = np.clip(1 - np.abs(x + wob) / width, 0, 1)
    a = body ** 1.3 * np.clip(yy * 1.6, 0, 1) ** 0.6 * np.clip((1 - yy) * 9, 0, 1) * (0.6 + 0.4 * nz)
    save_la("flame.png", np.clip(0.5 + body, 0, 1), a)


def cracks():
    """Branching cracks from the centre: where an impact leaves the ground glowing."""
    n = 256
    img = np.zeros((n, n))
    rng = np.random.default_rng(7)

    def walk(px, py, ang, length, w):
        steps = int(length)
        for i in range(steps):
            ang += rng.normal(0, 0.16)
            px += np.cos(ang)
            py += np.sin(ang)
            if not (2 <= px < n - 2 and 2 <= py < n - 2):
                return
            k = w * (1 - i / steps) ** 0.7
            ix, iy = int(px), int(py)
            img[iy - 1:iy + 2, ix - 1:ix + 2] = np.maximum(img[iy - 1:iy + 2, ix - 1:ix + 2], k * np.array([[.35, .7, .35], [.7, 1, .7], [.35, .7, .35]]))
            if rng.random() < 0.035 and length - i > 14:
                walk(px, py, ang + rng.choice([-1, 1]) * rng.uniform(0.5, 1.1), (length - i) * 0.6, k * 0.75)

    for j in range(9):
        walk(n / 2, n / 2, j * 2 * np.pi / 9 + rng.uniform(-0.25, 0.25), rng.uniform(70, 118), 1.0)
    x, y = grid(n)
    r = np.sqrt(x * x + y * y)
    img *= np.clip(1.05 - r, 0, 1) ** 0.5
    save_la("cracks.png", img, img)   # the lines in colour and in alpha: a decal reads them as its own light


def scorch():
    n = 256
    x, y = grid(n)
    r = np.sqrt(x * x + y * y)
    nz = periodic_noise(n, 1.8, 11)
    ang = np.arctan2(y, x)
    rays = 0.5 + 0.5 * np.sin(ang * 11 + nz * 6)
    edge = r * (0.9 + 0.35 * nz + 0.12 * rays)
    a = np.clip(1 - edge, 0, 1) ** 1.2 * (0.55 + 0.45 * nz)
    save_rgba("scorch.png", np.dstack([0.035 + 0.03 * nz, 0.03 + 0.02 * nz, 0.03 + 0.02 * nz]), a * 0.9)


def shard():
    n = 32
    x, y = grid(n)
    ang = np.arctan2(y, x)
    r = np.sqrt(x * x + y * y)
    rad = 0.62 + 0.2 * np.sin(ang * 3 + 0.7) + 0.12 * np.sin(ang * 5 + 2.1)
    a = np.clip((rad - r) * 8, 0, 1)
    save_la("shard.png", 0.55 + 0.35 * (x * 0.5 - y * 0.5), a)


def noise():
    n = 256
    rgb = np.dstack([periodic_noise(n, 1.7, 21), periodic_noise(n, 1.7, 22), periodic_noise(n, 2.2, 23)])
    Image.fromarray((rgb * 255 + 0.5).astype(np.uint8), "RGB").save(OUT / "noise.png")


def arc():
    """Profile across a blade arc (u: along the sweep, v: across): a thin hot edge with a fading wake behind it."""
    w, h = 256, 64
    x, y = grid(w, h)
    u = (x + 1) * 0.5                      # 0 tail .. 1 head
    v = (y + 1) * 0.5                      # 0 inner .. 1 outer rim
    edge = np.exp(-((v - 0.86) * 16) ** 2)
    wake = np.clip(v - 0.1, 0, 1) ** 2.2 * np.clip(1 - (v - 0.86) * 9, 0, 1) * 0.3
    a = (edge + wake) * u ** 1.6 * np.clip((1 - u) * 14, 0, 1)
    save_la("arc.png", np.clip(0.4 + edge, 0, 1), a)


def rime():
    """Hoarfrost on the ground: many small ferns of ice lying where the cold ran, no two alike and none in the middle,
    with a thin broken sheet of frost between them. A decal reads the picture as its own pale light, so frozen ground
    glitters and thaws. Never one big star: that would read as a sign painted on the floor."""
    n = 512
    img = np.zeros((n, n))
    rng = np.random.default_rng(13)

    def needle(px, py, ang, length, w):
        for i in range(int(length)):
            px += np.cos(ang)
            py += np.sin(ang)
            if not (1 <= px < n - 1 and 1 <= py < n - 1):
                return
            k = w * (1 - i / length) ** 0.5
            ix, iy = int(px), int(py)
            img[iy, ix] = max(img[iy, ix], k)
            img[iy, ix + 1] = max(img[iy, ix + 1], k * 0.45)
            img[iy + 1, ix] = max(img[iy + 1, ix], k * 0.45)
            if rng.random() < 0.16 and length - i > 5:
                needle(px, py, ang + rng.choice([-1, 1]) * np.pi / 3, (length - i) * 0.5, k * 0.8)

    for j in range(150):
        a = rng.uniform(0, 2 * np.pi)
        r0 = n * 0.47 * np.sqrt(rng.uniform(0.0, 1.0))
        px, py = n / 2 + np.cos(a) * r0, n / 2 + np.sin(a) * r0
        heading = rng.uniform(0, 2 * np.pi)
        for arm in range(int(rng.integers(2, 5))):
            needle(px, py, heading + arm * np.pi / 3 * rng.choice([1, 2, 4]) + rng.normal(0, 0.12), rng.uniform(9, 30), rng.uniform(0.5, 1.0))
    x, y = grid(n)
    r = np.sqrt(x * x + y * y)
    nz = periodic_noise(n, 2.2, 31)
    fine = periodic_noise(n, 1.0, 5)
    patches = np.clip((nz - 0.42) * 3.0, 0, 1)                                   # the frost lies in patches, not as a disc
    haze = patches * (0.1 + 0.22 * fine)
    lum = np.clip(img * (0.45 + 0.55 * patches) + haze, 0, 1) * np.clip((1.0 - r) * 3.0, 0, 1) ** 0.8
    save_la("rime.png", lum, lum)


def crystal():
    """A splinter of ice standing on its foot: two faces, the left one lit, a bright edge between them."""
    w, h = 32, 64
    x, y = grid(w, h)
    yy = (y + 1) * 0.5                                   # 0 tip .. 1 foot
    half = np.where(yy < 0.3, yy / 0.3 * 0.62, 0.62 - (yy - 0.3) / 0.7 * 0.14)
    a = np.clip((half - np.abs(x)) * 14, 0, 1) * np.clip((1.0 - yy) * 30, 0, 1)
    face = np.where(x < 0.06, 0.95, 0.5) - 0.25 * yy
    edge = np.exp(-((x - 0.06) * 12) ** 2) * 0.6
    save_la("crystal.png", np.clip(face + edge, 0, 1), a)


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    for f in (soft, glow, spark, puff, flame, cracks, scorch, shard, noise, arc, rime, crystal):
        f()
    print("fx textures:", ", ".join(sorted(p.name for p in OUT.glob("*.png"))))
