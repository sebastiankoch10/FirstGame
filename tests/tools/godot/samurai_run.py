"""The running legs of the Samurai, computed (user 25.12.2026: "Das muss ruhiger sein", she hopped while she ran).

The eight painted running pictures stand on one leg in nearly every picture, and in them the head moves up and down by up
to 35 image pixels, up to 26 from one to the next. So the run is made anew without painting: one stride with a foot that stands on the ground while
the body glides over it, PHASES pictures of it per direction, both legs of the same trousers, wraps and boots in the
colours of her painted pictures. Head, cape, arms and sword stay one painted picture per direction (TORSO).

Used by build_living.py; alone it writes a sheet of the legs to look at: python samurai_run.py SHEET.png
"""
import math
import sys
from concurrent.futures import ProcessPoolExecutor

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd

DIRS = ["down", "down_left", "left", "up_left", "up"]
FORWARD = {"down": (0.0, 1.0), "down_left": (-0.75, 0.66), "left": (-1.0, 0.0), "up_left": (-0.75, -0.66), "up": (0.0, -1.0)}
PHASES = 24
CYCLE = 240.0                    # image pixels she covers in one stride (two steps): 120 world units
STANCE = 0.36                    # share of the stride a foot stands on the ground
HIP = 66.0                       # hip above the ground, image pixels
BOB = 1.7                        # the body rises and sinks by this, twice a stride: 2 % of her height
FLAT = 0.4                       # how much of the ground's depth is seen from above
WIDE = 8.5                       # half the width of the hips; from ahead and behind AHEAD times that, so both legs show
AHEAD = 1.35
THIGH, SHIN, ANKLE = 36.0, 36.5, 9.0
RAISE = 14.0                     # the swinging foot
# Which of the eight painted running pictures gives head, cape, arms and sword of a direction (its hands and face are
# the cleanest)
TORSO = {"down": 0, "down_left": 0, "left": 4, "up_left": 4, "up": 2}
CELL, ORIGIN = (150, 118), (75, 90)
K = 4                            # drawn this much larger

INK = np.array([13.0, 16.0, 16.0])
# dark, middle, light of cloth, wraps and boots, read off samurai_1.png
CLOTH = np.array([[26.0, 35.0, 31.0], [38.0, 49.0, 44.0], [52.0, 64.0, 57.0]])
WRAP = np.array([[35.0, 27.0, 26.0], [54.0, 42.0, 39.0], [75.0, 59.0, 53.0]])
BOOT = np.array([[27.0, 25.0, 26.0], [42.0, 38.0, 38.0], [59.0, 54.0, 51.0]])


def hermite(t, a, b, va, vb):
    t2, t3 = t * t, t * t * t
    return a * (2 * t3 - 3 * t2 + 1) + va * (t3 - 2 * t2 + t) + b * (3 * t2 - 2 * t3) + vb * (t3 - t2)


def ease(t):
    t = min(1.0, max(0.0, t))
    return t * t * (3 - 2 * t)


def bob(p):
    """Highest while both feet are off the ground, lowest over the standing foot."""
    return BOB * math.cos(4 * math.pi * (p - (STANCE + 0.5) / 2))


def leg(p, hip_up):
    """Side view of one leg at phase p: knee and ankle as (forward, up) from below the hip, pitch of the foot (toe down)."""
    reach = STANCE * CYCLE / 2
    if p < STANCE:                                   # it stands: the ground carries it back at exactly her pace
        t = p / STANCE
        f = reach * (1 - 2 * t)
        roll = ease((t - 0.55) / 0.45)
        up, pitch = ANKLE + 7.0 * roll, -9 * (1 - ease(t / 0.18)) + 38 * roll
    else:
        t = (p - STANCE) / (1 - STANCE)
        pace = -CYCLE * (1 - STANCE)
        f = hermite(t, -reach, reach, pace * 0.7, pace * 0.45)
        up = ANKLE + 7.0 * (1 - ease(t / 0.9)) + RAISE * math.sin(math.pi * min(1.0, t ** 0.75)) ** 1.35
        pitch = 38 + 30 * ease(t / 0.3) - 77 * ease((t - 0.3) / 0.62)
    dx, dy = f, up - hip_up
    d = math.hypot(dx, dy)
    most = (THIGH + SHIN) * 0.998
    if d > most:
        dx, dy, d = dx * most / d, dy * most / d, most
    along = (THIGH ** 2 - SHIN ** 2 + d * d) / (2 * d)
    out = math.sqrt(max(0.0, THIGH ** 2 - along ** 2))
    ux, uy = dx / d, dy / d
    return (ux * along - uy * out, hip_up + uy * along + ux * out), (dx, hip_up + dy), math.radians(pitch)


class Canvas:
    """Draws at K times the size; every part only touches the piece of the canvas it lies on."""

    def __init__(self):
        w, h = CELL[0] * K, CELL[1] * K
        self.rgb = np.zeros((h, w, 3), np.float32)
        self.a = np.zeros((h, w), np.float32)

    def window(self, x0, y0, x1, y1, pad=4.0):
        h, w = self.a.shape
        c0, r0 = max(0, int((x0 - pad) * K)), max(0, int((y0 - pad) * K))
        c1, r1 = min(w, int((x1 + pad) * K) + 1), min(h, int((y1 + pad) * K) + 1)
        yy, xx = np.mgrid[r0:r1, c0:c1].astype(np.float32)
        return (slice(r0, r1), slice(c0, c1)), (xx + 0.5) / K, (yy + 0.5) / K

    def blob(self, discs):
        """Mask of tapered limbs through the discs (x, y, r), one after the other: [window, x, y, mask]."""
        r = max(q[2] for q in discs)
        at, xx, yy = self.window(min(q[0] for q in discs) - r, min(q[1] for q in discs) - r,
                                 max(q[0] for q in discs) + r, max(q[1] for q in discs) + r)
        m = np.zeros(xx.shape, bool)
        for (x0, y0, r0), (x1, y1, r1) in zip(discs, discs[1:]):
            dx, dy = x1 - x0, y1 - y0
            t = np.clip(((xx - x0) * dx + (yy - y0) * dy) / max(1e-6, dx * dx + dy * dy), 0, 1)
            m |= np.hypot(xx - x0 - t * dx, yy - y0 - t * dy) < r0 + (r1 - r0) * t
        return at, xx, yy, m

    def hull(self, points):
        px, py = [q[0] for q in points], [q[1] for q in points]
        at, xx, yy = self.window(min(px), min(py), max(px), max(py))
        im = Image.new("L", xx.shape[::-1])
        c0, r0 = at[1].start, at[0].start
        ImageDraw.Draw(im).polygon([(x * K - c0, y * K - r0) for x, y in convex(points)], fill=255)
        return at, xx, yy, nd.gaussian_filter(np.asarray(im, np.float32), 1.4 * K) > 118

    def paint(self, part, tones, dim, size, lines=(), line=1.5):
        """One part: a dark line around it, three tones by the way its surface faces the light (from the upper left)."""
        at, xx, yy, mask = part
        if not mask.any():
            return
        d = np.clip(nd.distance_transform_edt(mask) / (size * K), 0, 1)
        h = nd.gaussian_filter(np.sqrt(1 - (1 - d) ** 2) * size * K, 0.9 * K)
        gy, gx = np.gradient(h)
        lit = (gx * 0.62 + gy * 0.78) / np.sqrt(gx * gx + gy * gy + 0.35)
        c = tones[1] + (tones[2] - tones[1]) * smooth(lit, 0.22, 0.5)[..., None]
        c = c + (tones[0] - c) * smooth(-lit, 0.12, 0.42)[..., None]
        for x0, y0, x1, y1, wide, deep in lines:
            t = np.clip(((xx - x0) * (x1 - x0) + (yy - y0) * (y1 - y0)) / max(1e-6, (x1 - x0) ** 2 + (y1 - y0) ** 2), 0, 1)
            far = np.hypot(xx - x0 - t * (x1 - x0), yy - y0 - t * (y1 - y0))
            c = c + (INK - c) * (np.clip(wide - far + 0.4, 0, 1) * deep)[..., None]
        rim = np.clip(line + 0.5 - nd.distance_transform_edt(~mask) / K, 0, 1)
        for colour, cover in ((INK * dim, rim), (c * dim, mask.astype(np.float32))):
            self.rgb[at] = self.rgb[at] * (1 - cover[..., None]) + colour * cover[..., None]
            self.a[at] = np.maximum(self.a[at], cover)

    def done(self):
        def small(v):
            return v.reshape(CELL[1], K, CELL[0], K, -1).mean((1, 3))
        a = small(self.a)
        return np.dstack([small(self.rgb * self.a[..., None]) / np.maximum(a, 1e-3), a * 255.0]).astype(np.float32)


def smooth(v, a, b):
    t = np.clip((v - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def convex(points):
    pts = sorted(set((round(x, 2), round(y, 2)) for x, y in points))

    def half(seq):
        out = []
        for p in seq:
            while len(out) > 1 and ((out[-1][0] - out[-2][0]) * (p[1] - out[-2][1]) - (out[-1][1] - out[-2][1]) * (p[0] - out[-2][0])) <= 0:
                out.pop()
            out.append(p)
        return out[:-1]
    return half(pts) + half(pts[::-1])


def boot_points(at, ankle, pitch, lat):
    """The boot as a solid: its side outline at both sides of the foot, turned by the pitch around the ankle."""
    c, s = math.cos(pitch), math.sin(pitch)
    out = []
    for f, u, wide in ((-6.0, 4.0, 4.4), (-7.0, -3.0, 4.8), (-6.5, -8.8, 4.8), (5.5, -9.0, 5.8), (12.5, -9.0, 5.2), (14.5, -6.8, 4.0),
                       (11.5, -3.2, 4.4), (5.5, 4.0, 4.4)):
        for x in (-wide, wide):
            out.append(at(ankle[0] + f * c + u * s, ankle[1] + u * c - f * s, lat + x))
    return out


def picture(view, phase):
    """The two legs at a phase (0..1): RGBA in a CELL with the ground under her at ORIGIN; and the hip in it."""
    fx, fy = FORWARD[view]
    lx, ly = -fy, fx
    rise = bob(phase)
    hip_up = HIP + rise

    def at(f, up, lat):
        return ORIGIN[0] + f * fx + lat * lx, ORIGIN[1] - up + FLAT * (f * fy + lat * ly)

    cv = Canvas()
    legs = []
    for side in (-1, 1):
        knee, ankle, pitch = leg((phase + (0.5 if side > 0 else 0.0)) % 1.0, hip_up)
        legs.append((side * ly, side, knee, ankle, pitch))
    if abs(ly) < 0.1:                                # from ahead or behind: the leg nearer to the viewer covers the other
        legs.sort(key=lambda q: q[3][0] * fy)
    else:
        legs.sort(key=lambda q: q[0])
    for n, (_, side, knee, ankle, pitch) in enumerate(legs):
        dim = (0.66 if n == 0 else 1.0) if abs(ly) > 0.1 else 1.0 - 0.2 * smooth(-(ankle[0] * fy), -10.0, 40.0)
        lat = side * WIDE * (1.0 if abs(ly) > 0.1 else AHEAD)
        h, k, a = at(0.0, hip_up - 3.0, lat), at(knee[0], knee[1], lat * 1.06), at(ankle[0], ankle[1], lat * 0.8)
        dx, dy = a[0] - k[0], a[1] - k[1]
        long = max(1.0, math.hypot(dx, dy))
        nx, ny = -dy / long, dx / long
        gather = min(9.0, long * 0.4)
        end = (k[0] + dx / long * gather, k[1] + dy / long * gather)
        mid = ((h[0] + k[0]) / 2, (h[1] + k[1]) / 2)
        # a wide pair of trousers, gathered below the knee
        cloth = cv.blob([(h[0], h[1], 14.0), (mid[0], mid[1], 14.6), (k[0], k[1], 13.2), (end[0], end[1], 9.4)])
        folds = [(end[0] + nx * o, end[1] + ny * o, end[0] + nx * o * 1.15 - dx / long * 9, end[1] + ny * o * 1.15 - dy / long * 9, 0.55, 0.6)
                 for o in (-4.5, 0.5, 5.0)]
        behind = fy < -0.1 and ankle[0] < knee[0] - 4.0      # from behind the lower leg is nearer to the viewer than the knee
        top = min(0.42, (gather + 5.0) / long) if behind else 0.0
        shin = cv.blob([(k[0] + dx * top, k[1] + dy * top, 8.4), (k[0] + dx * 0.5, k[1] + dy * 0.5, 8.0), (a[0], a[1], 6.6)])
        bands = []
        for i, t in enumerate((0.34, 0.48, 0.62, 0.76, 0.9)):
            q, r, lean = (k[0] + dx * t, k[1] + dy * t), 8.4, 2.4 if i % 2 else -2.4
            bands.append((q[0] - nx * r - dx / long * lean, q[1] - ny * r - dy / long * lean,
                          q[0] + nx * r + dx / long * lean, q[1] + ny * r + dy / long * lean, 0.55, 0.72))
        boot = cv.hull(boot_points(at, ankle, pitch, lat * 0.8))
        parts = [lambda: cv.paint(boot, BOOT, dim, 6.0), lambda: cv.paint(shin, WRAP, dim, 6.5, bands),
                 lambda: cv.paint(cloth, CLOTH, dim, 11.0, folds)]
        if behind:
            parts = [parts[2], parts[1], parts[0]]
        for part in parts:
            part()
    hip = at(0.0, hip_up, 0.0)
    return cv.done(), (hip[0] - ORIGIN[0], ORIGIN[1] - hip[1])


def job(q):
    return picture(*q)


if __name__ == "__main__":
    n = 12
    sheet = Image.new("RGBA", (n * CELL[0], 5 * CELL[1]), (150, 160, 150, 255))
    with ProcessPoolExecutor(4) as pool:
        for i, (im, _) in enumerate(pool.map(job, [(d, c / n) for d in DIRS for c in range(n)])):
            sheet.alpha_composite(Image.fromarray(im.clip(0, 255).astype(np.uint8)), (i % n * CELL[0], i // n * CELL[1]))
    sheet.convert("RGB").save(sys.argv[1])
