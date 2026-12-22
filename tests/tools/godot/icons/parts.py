"""Building parts of the ability symbols (build_icons.py): small shapes in SVG path language, centred on the origin
unless a function says otherwise. A picture is a list of layers from back to front, in a square of 100 x 100.

Layers: F (shaded body with a dark outline), L (thick line with an outline), D (thin detail without outline), S (flat
patch: eyes, holes, facets), G (soft light), and a list of layers = one body (one common outline).
c names a ramp of RAMPS in build_icons.py; without it the layer takes the ramp of the element.
"""
import math
import random


def F(d, c=None, hot=False, op=1.0):
    return {"k": "F", "d": d, "c": c, "hot": hot, "op": op, "tf": "", "sc": 1.0}


def L(d, w, c=None, hot=False, op=1.0):
    return {"k": "L", "d": d, "w": w, "c": c, "hot": hot, "op": op, "tf": "", "sc": 1.0}


def D(d, w=1.4, t="ink", c=None, op=.8):
    """t: the tone of the ramp: ink, deep, body, light, core."""
    return {"k": "D", "d": d, "w": w, "t": t, "c": c, "op": op, "tf": "", "sc": 1.0}


def S(d, t="ink", c=None, op=1.0):
    return {"k": "S", "d": d, "t": t, "c": c, "op": op, "tf": "", "sc": 1.0}


def G(x, y, r, t="light", c=None, op=.9):
    return {"k": "G", "x": x, "y": y, "r": r, "t": t, "c": c, "op": op, "tf": "", "sc": 1.0}


def flat(parts):
    """Lists inside a tuple are spread, a list inside a list stays one body."""
    out = []
    for p in parts:
        if isinstance(p, tuple):
            out += flat(p)
        else:
            out.append(p)
    return out


def T(x, y, r, s, *parts):
    """The parts moved to x, y, turned by r degrees and scaled by s (a pair: x and y; a negative x mirrors)."""
    sx, sy = s if isinstance(s, tuple) else (s, s)
    tf = f"translate({x:.2f},{y:.2f}) rotate({r:.2f}) scale({sx:.3f},{sy:.3f}) "

    def one(p):
        if isinstance(p, list):
            return [one(q) for q in p]
        q = dict(p)
        q["tf"] = tf + q["tf"]
        q["sc"] = q["sc"] * math.sqrt(abs(sx * sy))
        return q
    return tuple(one(p) for p in flat(parts))


def M(*parts):
    """Mirrored at the middle line x = 0."""
    return T(0, 0, 0, (-1, 1), *parts)


def pol(a, r, cx=0.0, cy=0.0, ry=None):
    a = math.radians(a)
    return cx + math.cos(a) * r, cy + math.sin(a) * (r if ry is None else ry)


# ---------------------------------------------------------------- paths

def poly(pts, close=True):
    return "M" + " L".join(f"{x:.2f},{y:.2f}" for x, y in pts) + (" Z" if close else "")


def smooth(pts, close=True, k=.5):
    """A soft curve through the points (Catmull-Rom)."""
    n = len(pts)
    d = f"M{pts[0][0]:.2f},{pts[0][1]:.2f}"
    for i in range(n if close else n - 1):
        p0 = pts[(i - 1) % n] if close or i > 0 else pts[i]
        p1, p2 = pts[i], pts[(i + 1) % n]
        p3 = pts[(i + 2) % n] if close or i + 2 < n else p2
        c1 = (p1[0] + (p2[0] - p0[0]) * k / 3, p1[1] + (p2[1] - p0[1]) * k / 3)
        c2 = (p2[0] - (p3[0] - p1[0]) * k / 3, p2[1] - (p3[1] - p1[1]) * k / 3)
        d += f" C{c1[0]:.2f},{c1[1]:.2f} {c2[0]:.2f},{c2[1]:.2f} {p2[0]:.2f},{p2[1]:.2f}"
    return d + (" Z" if close else "")


def both(pts):
    """The right half of a figure (from top to bottom) completed with its mirror image."""
    return pts + [(-x, y) for x, y in reversed(pts) if abs(x) > .01]


def circ(x, y, r, ry=None):
    ry = r if ry is None else ry
    return f"M{x - r:.2f},{y:.2f} a{r:.2f},{ry:.2f} 0 1,0 {2 * r:.2f},0 a{r:.2f},{ry:.2f} 0 1,0 {-2 * r:.2f},0 Z"


def arc(cx, cy, r, a0, a1, ry=None):
    n = max(3, int(abs(a1 - a0) / 12))
    return smooth([pol(a0 + (a1 - a0) * i / n, r, cx, cy, ry) for i in range(n + 1)], False, 1.0)


def spiral(cx, cy, r0, r1, turns, a0=0, ry=1.0):
    n = max(8, int(abs(turns) * 14))
    pts = []
    for i in range(n + 1):
        t = i / n
        r = r0 + (r1 - r0) * t
        pts.append(pol(a0 + 360 * turns * t, r, cx, cy, r * ry))
    return smooth(pts, False, 1.0)


def zig(x0, y0, x1, y1, n=5, amp=5.0, seed=1):
    """A jagged line from one point to another."""
    rnd = random.Random(seed)
    dx, dy = x1 - x0, y1 - y0
    ln = math.hypot(dx, dy)
    nx, ny = -dy / ln, dx / ln
    pts = [(x0, y0)]
    for i in range(1, n):
        t = (i + rnd.uniform(-.18, .18)) / n
        o = amp * (1 if i % 2 else -1) * rnd.uniform(.7, 1.15)
        pts.append((x0 + dx * t + nx * o, y0 + dy * t + ny * o))
    pts.append((x1, y1))
    return poly(pts, False)


def taper(pts, w0, w1, wm=None):
    """A band along the points whose width runs from w0 over wm (middle) to w1."""
    n = len(pts)
    left, right = [], []
    for i, (x, y) in enumerate(pts):
        a, b = pts[max(0, i - 1)], pts[min(n - 1, i + 1)]
        ln = math.hypot(b[0] - a[0], b[1] - a[1]) or 1
        nx, ny = -(b[1] - a[1]) / ln, (b[0] - a[0]) / ln
        t = i / (n - 1)
        w = (w0 + (w1 - w0) * t) if wm is None else (w0 + (wm - w0) * t * 2 if t < .5 else wm + (w1 - wm) * (t * 2 - 1))
        left.append((x + nx * w / 2, y + ny * w / 2))
        right.append((x - nx * w / 2, y - ny * w / 2))
    return smooth(left + right[::-1], True, .8)


def curve(p0, p1, p2, p3, n=12):
    out = []
    for i in range(n + 1):
        t = i / n
        u = 1 - t
        out.append(tuple(u ** 3 * a + 3 * u * u * t * b + 3 * u * t * t * c + t ** 3 * d for a, b, c, d in zip(p0, p1, p2, p3)))
    return out


# ---------------------------------------------------------------- weapons

def sword(c="steel", hilt="gold", hot=False):
    """Upright, 40 up and 36 down."""
    return (F("M-3,12 L3,12 L3,28 L-3,28 Z", "leather"), D("M-3,17 L3,15 M-3,21 L3,19 M-3,25 L3,23", 1.1),
            F("M0,-42 C4,-32 6.5,-18 6,-4 L6,8 L-6,8 L-6,-4 C-6.5,-18 -4,-32 0,-42 Z", c, hot),
            S("M0,-40 L0,8 L-6,8 L-6,-4 C-6.5,-18 -4,-32 0,-40 Z", "core", c, .35), D("M0,-32 L0,7", 1.2, "deep", c, .7),
            F("M-16,6 C-10,9 10,9 16,6 L15,12 C8,14 -8,14 -15,12 Z", hilt), F(circ(0, 31, 4.6), hilt))


def knife(c="steel", hot=False):
    """Upright, point at -34, end of the handle at 20."""
    return (F("M-2.8,6 L2.8,6 L2.4,20 L-2.4,20 Z", "leather"),
            F("M0,-34 C5,-22 5.5,-8 4.5,5 L-4.5,5 C-5.5,-8 -5,-22 0,-34 Z", c, hot),
            S("M0,-33 L0,5 L-4.5,5 C-5.5,-8 -5,-22 0,-33 Z", "core", c, .4), F("M-7,4 L7,4 L6,8 L-6,8 Z", "gold"))


def crescent(r, w, c=None, hot=False):
    """A sickle open to the left, r high to both sides."""
    b = r * 1.25
    return (F(f"M0,{-r} C{b},{-r * .55} {b},{r * .55} 0,{r} C{b - w * 1.4},{r * .5} {b - w * 1.4},{-r * .5} 0,{-r} Z", c, hot),
            D(f"M{r * .22},{-r * .8} C{b - w * .35},{-r * .45} {b - w * .35},{r * .3} {r * .35},{r * .7}", w * .13, "core", c, .8))


# ---------------------------------------------------------------- elements

def flame(c=None, hot=True):
    """32 up, 24 down."""
    return (F("M1,-34 C3,-20 18,-12 17,7 C16,19 8,25 0,25 C-9,25 -17,18 -16,6 C-15,-4 -8,-7 -8,-18 C-4,-15 -2,-22 1,-34 Z", c, hot),
            S("M1,-14 C2,-6 10,-1 9,10 C8,18 4,21 0,21 C-5,21 -9,17 -9,10 C-9,3 -4,2 -4,-5 C-1,-3 0,-8 1,-14 Z", "light", c, .95),
            S("M1,2 C2,6 5,8 4,13 C4,17 2,19 0,19 C-3,19 -5,16 -4,12 C-4,9 0,8 1,2 Z", "core", c, 1))


def crystal(w, h, c=None, hot=False):
    """Stands on the origin, h high."""
    a, b = w / 2, w * .38
    return (F(f"M0,{-h} L{a},{-h * .7} L{b},0 L{-b},0 L{-a},{-h * .7} Z", c, hot),
            S(f"M0,{-h} L{-a},{-h * .7} L{-b},0 L{-w * .06},0 L{-w * .1},{-h * .62} Z", "core", c, .55),
            S(f"M0,{-h} L{a},{-h * .7} L{b},0 L{w * .16},0 L{w * .14},{-h * .6} Z", "deep", c, .45))


def shard(w, h, c=None, hot=False):
    """A splinter with two points, from 0 up to -h."""
    return (F(f"M0,{-h} L{w / 2},{-h * .58} L0,0 L{-w / 2},{-h * .58} Z", c, hot),
            S(f"M0,{-h} L{-w / 2},{-h * .58} L0,0 Z", "core", c, .5))


def bolt(c=None, hot=True):
    """44 up, 44 down."""
    return (F("M7,-44 L-16,3 L-3,3 L-9,44 L18,-9 L4,-9 L17,-44 Z", c, hot),
            S("M8,-41 L-12,1 L-3,1 L3,-11 L10,-41 Z", "core", c, .8))


def rock(r, seed=1, c="earth", hot=False):
    rnd = random.Random(seed)
    n = 9
    out = [pol(i * 360 / n + rnd.uniform(-9, 9), r * rnd.uniform(.86, 1.06)) for i in range(n)]
    inn = [(x * .52 - r * .1, y * .52 - r * .14) for x, y in out]
    ps = [F(poly(out), c, hot), S(poly(inn), "light", c, .5)]
    for i in range(0, n):
        x, y = out[i]
        a, b = inn[i], inn[(i + 1) % n]
        q = out[(i + 1) % n]
        up = -(x + q[0]) - (y + q[1]) * 1.3
        ps.append(S(poly([out[i], q, b, a]), "core" if up > 0 else "ink", c, min(.5, abs(up) / r * .16 + (0 if up > 0 else .1))))
    ps.append(D(" ".join(f"M{inn[i][0]:.1f},{inn[i][1]:.1f} L{out[i][0]:.1f},{out[i][1]:.1f}" for i in range(0, n, 2)), r * .045, "ink", c, .45))
    return tuple(ps)


def star5(r, c=None, hot=True, q=.45):
    p = [pol(-90 + i * 36, r if i % 2 == 0 else r * q) for i in range(10)]
    ps = [F(poly(p), c, hot)]
    for i in range(0, 10, 2):
        ps.append(S(poly([p[i], p[(i - 1) % 10], (0, 0)]), "core", c, .55))
    return tuple(ps)


def star4(r, c=None, hot=True, q=.16):
    d = f"M0,{-r} Q{r * q},{-r * q} {r},0 Q{r * q},{r * q} 0,{r} Q{-r * q},{r * q} {-r},0 Q{-r * q},{-r * q} 0,{-r} Z"
    return (F(d, c, hot), S(circ(0, 0, r * .2), "core", c, 1))


def orb(r, c=None, hot=True):
    return (F(circ(0, 0, r), c, hot), S(circ(-r * .28, -r * .32, r * .34, r * .26), "core", c, .85))


def curl(c=None, w=4.0, hot=False):
    """A gust from the left that rolls in at its end, 60 wide."""
    return (L("M-32,8 C-12,8 8,9 17,1 C25,-7 18,-18 9,-15 C2,-12 4,-4 10,-5", w, c, hot),)


def cloud(c=None):
    return (F("M-34,12 C-44,10 -42,-6 -30,-6 C-30,-20 -10,-26 -2,-15 C6,-26 26,-20 25,-6 C38,-8 42,10 31,12 Z", c),
            D("M-26,4 C-24,-4 -14,-6 -10,0 M-2,-4 C2,-12 14,-12 16,-3", 1.8, "core", c, .6))


def wave(c=None, hot=False):
    """A breaker rolling to the right, 84 wide, its foot at 28."""
    return (F("M-42,28 C-36,2 -22,-26 8,-30 C28,-32 41,-18 38,-4 C36,7 24,9 20,2 C25,0 26,-10 16,-10 C3,-9 2,10 11,19 C18,26 32,28 42,28 Z", c, hot),
            D("M-32,24 C-26,2 -12,-19 9,-22 C20,-23 29,-17 30,-9", 3, "core", c, .75),
            D("M-18,25 C-15,10 -8,-6 4,-13 M-4,26 C-5,18 -4,8 0,1", 2, "light", c, .7))


# ---------------------------------------------------------------- creatures and signs

def skull(c="bone", eye=None):
    ps = [F("M0,-15 C10,-15 14,-8 14,-1 C14,4 10,6 9,8 L8,14 L-8,14 L-9,8 C-10,6 -14,4 -14,-1 C-14,-8 -10,-15 0,-15 Z", c),
          S(circ(-5.4, 0, 3.8, 4.1), "ink", c), S(circ(5.4, 0, 3.8, 4.1), "ink", c), S("M0,4 L2.2,8 L-2.2,8 Z", "ink", c),
          D("M-3.6,10 L-3.6,14 M0,10 L0,14 M3.6,10 L3.6,14", 1.3, "ink", c, .9)]
    if eye:
        ps += [S(circ(-5.2, .4, 1.6), "light", eye), S(circ(5.2, .4, 1.6), "light", eye)]
    return tuple(ps)


def soul(c=None, hot=True):
    """A small ghost light, its tail down."""
    return (F("M0,-14 C9,-14 12,-6 11,2 C10,10 4,11 6,24 C0,20 -3,14 -6,12 C-11,8 -12,-3 -9,-9 C-7,-13 -3,-14 0,-14 Z", c, hot),
            S(circ(-3.6, -2, 2, 2.9), "ink", c), S(circ(4.2, -2, 2, 2.9), "ink", c))


def heart(c="life", hot=False):
    return (F("M0,17 C-25,0 -22,-19 -10,-19 C-4,-19 0,-14 0,-10 C0,-14 4,-19 10,-19 C22,-19 25,0 0,17 Z", c, hot),
            D("M-15,-6 C-15,-12 -11,-14 -8,-13", 2.6, "core", c, .9))


def shield(c=None, rim="gold", hot=False):
    """40 up, 42 down."""
    return (F("M0,-41 L33,-29 C33,4 21,29 0,42 C-21,29 -33,4 -33,-29 Z", rim), F("M0,-33 L26,-23.5 C26,3 17,23 0,33.5 C-17,23 -26,3 -26,-23.5 Z", c, hot),
            S("M0,-33 L0,33.5 C-17,23 -26,3 -26,-23.5 Z", "core", c, .28))


def hood(c=None, eye=None):
    """A hooded figure down to the chest."""
    return (F("M0,-36 C13,-36 20,-23 19,-12 C18,-4 15,1 17,6 C28,10 33,22 34,38 L-34,38 C-33,22 -28,10 -17,6 C-15,1 -18,-4 -19,-12 C-20,-23 -13,-36 0,-36 Z", c),
            S("M0,-25 C9,-25 12,-16 11,-9 C10,-1 5,4 0,4 C-5,4 -10,-1 -11,-9 C-12,-16 -9,-25 0,-25 Z", "ink", c),
            S("M-8,-11 L-1.5,-8 L-7,-6.5 Z M8,-11 L1.5,-8 L7,-6.5 Z", "core", eye),
            D("M-12,10 C-6,18 -5,28 -6,37 M12,10 C6,18 5,28 6,37", 1.6, "ink", c, .6))


def wing(c=None):
    """From the origin up to the left, 38 wide."""
    return (F("M2,4 C-2,-12 -14,-25 -38,-30 C-34,-23 -34,-20 -36,-17 C-30,-15 -28,-12 -30,-8 C-23,-6 -21,-3 -22,1 C-15,5 -5,9 2,4 Z", c),
            D("M-4,-1 C-12,-12 -22,-19 -33,-24 M-6,2 C-14,-6 -20,-9 -28,-11", 1.4, "ink", c, .5))


def boot(c="leather"):
    return (F("M-12,-28 L9,-28 L8,0 C13,8 26,7 30,15 L30,22 L-13,22 C-14,6 -11,-10 -12,-28 Z", c),
            F("M-14,-32 L11,-32 L11,-24 L-14,-24 Z", "gold"), F("M-14,20 L31,20 L31,26 L-14,26 Z", "gold"),
            D("M-7,-18 L5,-14 M-7,-9 L6,-5 M-6,0 L8,5", 1.8, "core", c, .55))


def hand(c="bone"):
    """A bony hand reaching up, its wrist at 24."""
    fingers = [((-12, 6), (-17, -8), (-14, -18)), ((-5, 0), (-7, -16), (-4, -27)), ((3, 0), (4, -17), (7, -28)), ((10, 4), (13, -9), (18, -18))]
    body = [L(smooth(list(f), False, 1.0), 5, c) for f in fingers]
    body += [L("M12,14 C18,10 22,6 26,2", 4.6, c), F("M-14,4 C-6,-3 8,-3 13,4 C14,14 8,18 7,26 L-7,26 C-8,18 -14,14 -14,4 Z", c)]
    return (body, D("M-5,6 L-3,16 M3,5 L2,16 M-15,-6 L-19,-9 M-8,-13 L-4,-14 M2,-14 L7,-15 M10,-7 L15,-9", 1.2, "ink", c, .6))


def feather(c=None, hot=False):
    return (F("M0,-26 C9,-16 9,4 1,18 L0,28 L-1,18 C-9,4 -9,-16 0,-26 Z", c, hot), D("M0,-20 L0,26 M0,-8 L5,-13 M0,0 L6,-5 M0,8 L5,3 M0,-4 L-5,-9 M0,4 L-6,-1", 1.1, "ink", c, .55))
