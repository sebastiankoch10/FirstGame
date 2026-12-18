"""Icons of the K54 forms (Progression & Builds "Formen und Elementkugeln", technique "Kern mit Schwarm"): a bright core
carries the form, a pixel swarm around it shows the element. One sprite per form, icon_form_<key>, 64 x 64, eight
frames: 0 steel (no element), 1-7 the elements in the order of scripts/reactions (fire, ice, lightning, wind, earth,
light, dark). Frame and background follow the ability icons of Codex (active turquoise, passive violet).

  python tests/tools/art/build_form_icons.py                 build the sprites into the project (files only; the
                                                             project file entries are added by the caller)
  python tests/tools/art/build_form_icons.py --concept OUT   concept board of the three icon styles (no project change)
  python tests/tools/art/build_form_icons.py --style B ...   build with another style
"""
import argparse, math, os, random, sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[3]
# ramps of the own side (scripts/style_colors, the K54 concept boards): core, light, body, shadow
BASE = {'steel': [(255, 255, 255), (230, 233, 238), (174, 182, 194), (94, 102, 114)],
        'fire': [(255, 246, 216), (255, 211, 106), (255, 138, 42), (184, 52, 26)],
        'ice': [(244, 254, 255), (191, 243, 255), (95, 200, 240), (42, 111, 176)],
        'lightning': [(255, 255, 255), (216, 236, 255), (142, 195, 255), (62, 95, 216)],
        'wind': [(242, 255, 216), (184, 242, 122), (108, 203, 58), (46, 122, 42)],
        'earth': [(250, 232, 190), (213, 174, 101), (140, 104, 62), (80, 60, 40)],
        'light': [(255, 255, 240), (255, 240, 176), (255, 208, 112), (176, 122, 32)],
        'dark': [(255, 240, 255), (231, 184, 255), (176, 112, 255), (90, 42, 168)]}
ELEMENTS = ['steel', 'fire', 'ice', 'lightning', 'wind', 'earth', 'light', 'dark']  # frame order
ACC = np.array([200, 255, 246], float)


def ramp(el):
    c = [np.array(x, float) for x in BASE[el]]
    c[1] = c[1] * .7 + ACC * .3
    if el == 'steel': c = [x * .92 for x in c]
    return [tuple(int(v) for v in x) for x in c]


class Cell:
    """64 x 64 RGBA canvas; the form is drawn over an opaque background, light adds."""
    def __init__(self, bg):
        self.img = bg.astype(float).copy(); self.add = np.zeros_like(self.img[..., :3]); self.h, self.w = bg.shape[:2]
    def px(self, x, y, c, a=1.0, add=False):
        x, y = int(round(x)), int(round(y))
        if not (4 <= x < self.w - 4 and 4 <= y < self.h - 4): return
        if add: self.add[y, x] += np.array(c) * a
        else: self.img[y, x, :3] = self.img[y, x, :3] * (1 - a) + np.array(c) * a
    def dark(self, x, y, a):
        x, y = int(round(x)), int(round(y))
        if 4 <= x < self.w - 4 and 4 <= y < self.h - 4: self.img[y, x, :3] *= (1 - a)
    def glow(self, x, y, r, c, a):
        for yy in range(int(y - r), int(y + r) + 1):
            for xx in range(int(x - r), int(x + r) + 1):
                d = math.hypot(xx - x, (yy - y) * 1.3)
                if d <= r: self.px(xx, yy, c, a * (1 - d / r) ** 1.5, add=True)
    def line(self, x0, y0, x1, y1, c, a=1.0):
        n = int(max(abs(x1 - x0), abs(y1 - y0))) + 1
        for i in range(n + 1):
            t = i / max(1, n); self.px(x0 + (x1 - x0) * t, y0 + (y1 - y0) * t, c, a)
    def ell(self, cx, cy, r, yk, c, a=1.0, a0=0, a1=2 * math.pi):
        n = int(r * 8) + 20
        for i in range(n + 1):
            t = a0 + (a1 - a0) * i / n; self.px(cx + math.cos(t) * r, cy + math.sin(t) * r * yk, c, a)
    def done(self):
        out = self.img.copy(); out[..., :3] = np.clip(out[..., :3] + self.add, 0, 255)
        return out.astype(np.uint8)


def zig(cell, x0, y0, x1, y1, c, rnd, seg=4, amp=2):
    pts = [(x0, y0)]; n = max(2, int(math.hypot(x1 - x0, y1 - y0) / seg))
    for i in range(1, n):
        t = i / n; nx, ny = -(y1 - y0), (x1 - x0); l = math.hypot(nx, ny) or 1
        o = rnd.uniform(-amp, amp); pts.append((x0 + (x1 - x0) * t + nx / l * o, y0 + (y1 - y0) * t + ny / l * o))
    pts.append((x1, y1))
    for a, b in zip(pts, pts[1:]): cell.line(a[0], a[1], b[0], b[1], c)


def behave(el, x, y, rnd, cx, cy):
    if el == 'fire': return x + rnd.uniform(-1, 1), y - rnd.uniform(0, 3), (0 if rnd.random() < .15 else (1 if rnd.random() < .5 else 2)), rnd.uniform(.6, 1)
    if el == 'ice': return round(x / 2) * 2, round(y / 2) * 2, (1 if rnd.random() < .5 else 2), 1.0
    if el == 'lightning': return x + rnd.choice((-2, 0, 0, 2)), y + rnd.choice((-2, 0, 0, 2)), (0 if rnd.random() < .3 else 1), rnd.choice((1.0, 1.0, .4))
    if el == 'wind':
        a = math.atan2(y - cy, x - cx) + math.pi / 2; k = rnd.uniform(1, 3)
        return x + math.cos(a) * k, y + math.sin(a) * k * .7, (1 if rnd.random() < .6 else 2), rnd.uniform(.5, .95)
    if el == 'earth': return round(x / 2) * 2, round((y + rnd.uniform(0, 2)) / 2) * 2, (2 if rnd.random() < .6 else 1), 1.0
    if el == 'light': return x, y, (0 if rnd.random() < .35 else 1), rnd.choice((1.0, .8, .35))
    if el == 'dark': return cx + (x - cx) * .75, cy + (y - cy) * .75, (2 if rnd.random() < .6 else 3), rnd.uniform(.7, 1)
    return x, y, (1 if rnd.random() < .5 else 2), 1.0


def extras(cell, el, pts, rnd, R, cx, cy):
    core, light, body, shadow = R
    if not pts: return
    if el == 'fire':
        for _ in range(6):
            x, y = rnd.choice(pts); cell.px(x + rnd.uniform(-2, 2), y - rnd.uniform(3, 8), light if rnd.random() < .5 else body, .9)
    if el == 'ice':
        for _ in range(10):
            x, y = rnd.choice(pts); cell.px(x + rnd.uniform(-4, 4), y + rnd.uniform(2, 6), (220, 245, 255), .25)
        for _ in range(2):
            x, y = rnd.choice(pts); cell.px(x, y - 2, core)
            for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)): cell.px(x + dx, y - 2 + dy, light, .6)
    if el == 'lightning':
        for _ in range(6):
            a, b = rnd.choice(pts), rnd.choice(pts); dd = math.hypot(a[0] - b[0], a[1] - b[1])
            if 5 < dd < 16: zig(cell, a[0], a[1], b[0], b[1], light, rnd, 3, 1.5)
    if el == 'wind':
        for _ in range(4):
            x, y = rnd.choice(pts); r = rnd.uniform(3, 5); a0 = rnd.uniform(0, 6.28)
            for i in range(7):
                t = a0 + i * .34; cell.px(x + math.cos(t) * r, y + math.sin(t) * r * .5, light, .55 + .05 * i)
    if el == 'earth':
        for _ in range(8):
            x, y = rnd.choice(pts); gx, gy = round(x + rnd.uniform(-3, 3)), round(y + rnd.uniform(-1, 4))
            for dx in range(2):
                for dy in (0, 1): cell.px(gx + dx, gy + dy, body if dy == 0 else shadow)
            cell.px(gx, gy - 1, light, .5)
    if el == 'light':
        for _ in range(3):
            x, y = rnd.choice(pts); cell.px(x, y, core)
            for k in (1, 2):
                for dx, dy in ((-k, 0), (k, 0), (0, -k), (0, k)): cell.px(x + dx, y + dy, light, .8 if k == 1 else .4)
        cell.glow(cx, cy, 9, light, .16)
    if el == 'dark':
        for yy in range(-8, 9):
            for xx in range(-11, 12):
                d = math.hypot(xx / 11, yy / 8)
                if .55 < d < 1: cell.dark(cx + xx, cy + yy, .3 * (1 - abs(d - .78) / .23))
        for _ in range(3):
            x, y = rnd.choice(pts)
            for k in range(rnd.randint(2, 4)): cell.px(x, y + k, body if k < 2 else shadow, .8 - k * .12)


def swarm(cell, el, pts, rnd, R, cx, cy, alpha=.85, shift=1):
    for (x, y) in pts:
        bx, by, tone, al = behave(el, x, y, rnd, cx, cy); cell.px(bx, by, R[min(3, tone + shift)], al * alpha)
    extras(cell, el, pts, rnd, R, cx, cy)


def bold(cell, x0, y0, x1, y1, R, w=1, a=1.0):
    """A core line w px to each side: shadow below, body at the rim, light and core in the middle."""
    n = int(max(abs(x1 - x0), abs(y1 - y0))) + 1; l = math.hypot(x1 - x0, y1 - y0) or 1; nx, ny = -(y1 - y0) / l, (x1 - x0) / l
    for i in range(n + 1):
        t = i / n; x, y = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t
        cell.px(x, y + w + 1, R[3], .6 * a)
        for o in range(-w - 1, w + 2):
            tone = 0 if abs(o) <= max(0, w - 1) else (1 if abs(o) <= w else 2)
            cell.px(x + nx * o, y + ny * o, R[tone], a)


def core_dot(cell, x, y, R, r=2):
    for yy in range(-r, r + 1):
        for xx in range(-r, r + 1):
            if abs(xx) + abs(yy) <= r + 1: cell.px(x + xx, y + yy, R[0] if abs(xx) + abs(yy) <= max(1, r - 1) else R[1])


def figure(cell, x, y, a=1.0, outline=None):
    """The hero as a small dark figure standing at (x, y) (feet); outline: dotted ramp tone for afterimages."""
    for yy in range(-20, 1):
        w = 2 if yy > -6 else (3 if yy > -15 else 0)
        if -20 <= yy <= -16: w = 2 if yy in (-20, -16) else 3
        for xx in range(-w, w + 1):
            if outline is None: cell.px(x + xx, y + yy, (96, 108, 140) if abs(xx) == w or yy == -20 else (52, 60, 88), a)
            elif (abs(xx) == w or yy in (-20, 0)) and (xx + yy) % 2 == 0: cell.px(x + xx, y + yy, outline, a)


# ---- active forms
def geschoss(c, el, rnd, k=1.0):
    R = ramp(el); cx, cy = 42, 27; pts = []
    for i in range(30):
        a = rnd.uniform(0, 6.28); r = abs(rnd.gauss(0, 3.2)) + 3; pts.append((cx + math.cos(a) * r, cy + math.sin(a) * r * .9))
    for i in range(40):
        t = rnd.random() ** 1.3; pts.append((cx - 4 - t * 30 * k, cy + 9 * t * k + rnd.gauss(0, 1.2 + t * 2.2)))
    c.glow(cx, cy, 14, R[2], .55); bold(c, cx - 22 * k, cy + 6.6 * k, cx - 3, cy + 1, R, 0, .8); swarm(c, el, pts, rnd, R, cx, cy, 1, 0); core_dot(c, cx, cy, R, 4)

def faecher(c, el, rnd, k=1.0):
    R = ramp(el); ox, oy = 12, 46; pts = []
    c.glow(ox, oy, 9, R[1], .55); core_dot(c, ox, oy, R, 2)
    for a in (-66, -42, -18, 6):
        t = math.radians(a); d = 42 * k; hx, hy = ox + math.cos(t) * d, oy + math.sin(t) * d
        for i in range(12):
            q = rnd.random() ** 1.2; pts.append((hx - math.cos(t) * q * 20 + rnd.gauss(0, .8), hy - math.sin(t) * q * 20 + rnd.gauss(0, .8)))
        c.glow(hx, hy, 7, R[2], .4); bold(c, hx - math.cos(t) * 12, hy - math.sin(t) * 12, hx, hy, R, 0, .9)
    swarm(c, el, pts, rnd, R, 32, 32, .9, 0)
    for a in (-66, -42, -18, 6):
        t = math.radians(a); core_dot(c, ox + math.cos(t) * 42 * k, oy + math.sin(t) * 42 * k, R, 2)

def strahl(c, el, rnd, k=1.0):
    R = ramp(el); x0, y0, x1, y1 = 10, 48, 54, 16; pts = []
    c.glow(x0, y0, 10, R[1], .55); c.glow(x1, y1, 9, R[2], .45)
    bold(c, x0, y0, x1, y1, R, 1)
    for i in range(50):
        t = rnd.random(); s = rnd.choice((-1, 1)) * (3 + abs(rnd.gauss(0, 2)))
        pts.append((x0 + (x1 - x0) * t + s * .59, y0 + (y1 - y0) * t + s * .81))
    swarm(c, el, pts, rnd, R, 32, 32); core_dot(c, x0, y0, R, 3)

def kette(c, el, rnd, k=1.0):
    R = ramp(el); P = [(9, 46), (24, 18), (40, 44), (55, 16)]; pts = []
    for a, b in zip(P, P[1:]):
        bold(c, a[0], a[1], b[0], b[1], R, 0)
        for i in range(12):
            t = rnd.random(); pts.append((a[0] + (b[0] - a[0]) * t + rnd.gauss(0, 1.6), a[1] + (b[1] - a[1]) * t + rnd.gauss(0, 1.6)))
    swarm(c, el, pts, rnd, R, 32, 32)
    for p in P: c.glow(p[0], p[1], 8, R[2], .45); core_dot(c, p[0], p[1], R, 2)

def nova(c, el, rnd, k=1.0):
    R = ramp(el); cx, cy, r = 32, 33, 23 * k; pts = []
    c.glow(cx, cy, 20, R[2], .25)
    for o, tone in ((-3, 3), (-2, 2), (-1, 1), (0, 0), (1, 0), (2, 1)): c.ell(cx, cy, r + o, .74, R[tone], .9 if o > -3 else .5)
    for i in range(60):
        a = rnd.uniform(0, 6.28); rr = r - abs(rnd.gauss(0, 4)) - 3; pts.append((cx + math.cos(a) * rr, cy + math.sin(a) * rr * .74))
    swarm(c, el, pts, rnd, R, cx, cy); core_dot(c, cx, cy, R, 2)

def regen(c, el, rnd, k=1.0):
    R = ramp(el); pts = []
    for (x, y, h) in ((15, 46, 22), (29, 36, 28), (42, 52, 16), (51, 38, 24)):
        bold(c, x, y - 24, x, y - 24 + h, R, 0, .85); c.glow(x, y - 24 + h, 6, R[2], .4)
        for o, tone in ((0, 1), (1, 2)): c.ell(x, y + 2, 5 + o, .45, R[tone], .9)
        core_dot(c, x, y - 24 + h, R, 2)
        for j in range(9): pts.append((x + rnd.gauss(0, 1.8), y - 24 + h - rnd.uniform(0, h)))
    swarm(c, el, pts, rnd, R, 32, 32, .8)

def flaeche(c, el, rnd, k=1.0):
    R = ramp(el); cx, cy, r = 32, 36, int(25 * k); pts = []
    c.glow(cx, cy, 22, R[2], .22)
    for yy in range(-int(r * .5), int(r * .5) + 1, 2):
        for xx in range(-r, r + 1, 2):
            if (xx / r) ** 2 + (yy / (r * .5)) ** 2 < .86 and (xx + yy) % 4 == 0: c.px(cx + xx, cy + yy, R[2], .55)
    for o, tone in ((-1, 1), (0, 0), (1, 1), (2, 2)): c.ell(cx, cy, r + o, .5, R[tone])
    for i in range(60):
        a = rnd.uniform(0, 6.28); rr = r * math.sqrt(rnd.random()) * .9; pts.append((cx + math.cos(a) * rr, cy + math.sin(a) * rr * .5 - rnd.uniform(0, 7)))
    swarm(c, el, pts, rnd, R, cx, cy, .9)

def wirbel(c, el, rnd, k=1.0):
    R = ramp(el); cx, cy = 32, 32; pts = []
    c.glow(cx, cy, 16, R[2], .35)
    for arm in range(3):
        for i in range(70):
            t = i / 70; a = arm * 2.094 + t * 4.2; r = 3 + t * 23 * k; x, y = cx + math.cos(a) * r, cy + math.sin(a) * r * .66
            tone = 0 if t < .45 else (1 if t < .8 else 2)
            c.px(x, y, R[tone], 1 - t * .4); c.px(x, y + 1, R[min(3, tone + 1)], .8 - t * .4)
    for i in range(56):
        a = rnd.uniform(0, 6.28); r = rnd.uniform(6, 25 * k); pts.append((cx + math.cos(a) * r, cy + math.sin(a) * r * .66))
    swarm(c, el, pts, rnd, R, cx, cy, .75); core_dot(c, cx, cy, R, 3)

def welle(c, el, rnd, k=1.0):
    R = ramp(el); cx, cy = 0, 33; pts = []
    for (r, tone, al) in ((52, 1, .9), (51, 0, 1), (50, 0, 1), (49, 1, 1), (47, 2, .85), (44, 2, .45), (40, 3, .3), (36, 3, .15)):
        c.ell(cx, cy, r * k, .62, R[tone], al, -.92, .92)
    for i in range(60):
        a = rnd.uniform(-.9, .9); r = 51 * k - abs(rnd.gauss(0, 4)) - 2; pts.append((cx + math.cos(a) * r, cy + math.sin(a) * r * .62))
    swarm(c, el, pts, rnd, R, 46, 33, .9)

def beschwoerung(c, el, rnd, k=1.0):
    R = ramp(el); x, y = 22, 55; pts = []
    for o, tone in ((0, 3), (1, 2)): c.ell(x, y + 1, 8 + o, .4, R[tone], .8)
    for kk in range(30):
        w = 3 if kk < 25 else 2
        for o in range(-w, w + 1): c.px(x + o, y - kk, R[2] if abs(o) == w else (R[1] if abs(o) == w - 1 else R[0]), 1)
    c.glow(x, y - 33, 11, R[1], .6); core_dot(c, x, y - 33, R, 4)
    for i in range(40):
        a = rnd.uniform(0, 6.28); r = rnd.uniform(5, 11); pts.append((x + math.cos(a) * r, y - 33 + math.sin(a) * r * .8))
    swarm(c, el, pts, rnd, R, x, y - 33, .9)
    bold(c, x + 5, y - 33, 53, 30, R, 0); c.glow(53, 30, 7, R[2], .45); core_dot(c, 53, 30, R, 2)

# ---- passive forms (the hero as a small dark figure, feet at y 48)
FX, FY = 32, 48
def aura(c, el, rnd, k=1.0):
    R = ramp(el); pts = []
    c.glow(FX, FY - 2, 22, R[2], .2)
    for o, tone, al in ((-1, 2, .6), (0, 0, 1), (1, 1, .9), (2, 2, .6)): c.ell(FX, FY, 25 * k + o, .42, R[tone], al)
    for i in range(60):
        a = rnd.uniform(0, 6.28); r = rnd.uniform(12, 26 * k); pts.append((FX + math.cos(a) * r, FY + math.sin(a) * r * .42 - rnd.uniform(0, 9)))
    figure(c, FX, FY); swarm(c, el, pts, rnd, R, FX, FY - 4, .9)

def schild(c, el, rnd, k=1.0):
    R = ramp(el); pts = []; figure(c, FX, FY)
    cx, cy = FX, FY - 12
    for i in range(260):
        a = i / 260 * 6.28; front = math.sin(a) > -.2
        for o, tone in ((0, 0 if front else 2), (1, 1 if front else 3)):
            c.px(cx + math.cos(a) * (15 * k + o), cy + math.sin(a) * (21 * k + o), R[tone], .95 if front else .5)
    for kk in range(6):
        a = kk * 1.047 + .5; c.line(cx + math.cos(a) * 15 * k, cy + math.sin(a) * 21 * k, cx + math.cos(a) * 9 * k, cy + math.sin(a) * 14 * k, R[1], .45)
    c.glow(cx, cy + 10, 12, R[1], .25)
    for i in range(50):
        a = rnd.uniform(0, 6.28); pts.append((cx + math.cos(a) * (16 * k + rnd.gauss(0, 1.2)), cy + math.sin(a) * (22 * k + rnd.gauss(0, 1.2))))
    swarm(c, el, pts, rnd, R, cx, cy, .9, 0)

def begleiter(c, el, rnd, k=1.0):
    R = ramp(el); pts = []; figure(c, 20, FY + 2)
    wx, wy = 42, 24
    for o, tone in ((0, 3), (1, 2)): c.ell(wx, FY + 2, 5 + o, .4, R[tone], .6)
    c.glow(wx, wy, 12, R[1], .6); core_dot(c, wx, wy, R, 5)
    for i in range(20): t = rnd.random() ** 1.5; pts.append((wx + 5 + t * 13, wy + 4 + t * 10 + rnd.gauss(0, 1.2)))
    for i in range(30):
        a = rnd.uniform(0, 6.28); r = rnd.uniform(6, 11); pts.append((wx + math.cos(a) * r, wy + math.sin(a) * r))
    swarm(c, el, pts, rnd, R, wx, wy, .9)
    for kk in (-2, 2): c.px(wx + kk, wy - 1, (30, 30, 40))

def schritt(c, el, rnd, k=1.0):
    R = ramp(el); pts = []
    for x, al in ((13, .5), (26, .85)):
        figure(c, x, FY, al, outline=R[0]); figure(c, x + 1, FY, al * .6, outline=R[2])
        for o, tone in ((0, 1), (1, 2)): c.ell(x, FY + 1, 4 + o, .4, R[tone], al)
        for j in range(10): pts.append((x + rnd.gauss(0, 3), FY - rnd.uniform(0, 20)))
    bold(c, 8, FY + 3, 40, FY + 3, R, 0, .5)
    figure(c, 44, FY); swarm(c, el, pts, rnd, R, 22, FY - 8, .9)

def wall(c, el, rnd, k=1.0):
    R = ramp(el); pts = []
    def spikes(front):
        for kk in range(12):
            a = kk / 12 * 6.283 + .2; x, y = FX + math.cos(a) * 25 * k, FY + math.sin(a) * 9 * k
            if (math.sin(a) > 0) != front: continue
            h = 11 + (kk % 3) * 3; al = 1 if front else .6
            for yy in range(h):
                w = max(0, int(2.6 * (1 - yy / h)))
                for o in range(-w, w + 1): c.px(x + o, y - yy, R[0] if (abs(o) <= 0 and yy > h * .4) else (R[1] if abs(o) < w or w == 0 else R[2]), al)
            for j in range(4): pts.append((x + rnd.gauss(0, 1.5), y - rnd.uniform(0, h)))
    for o, tone in ((0, 2), (1, 3)): c.ell(FX, FY + o, 25 * k, .36, R[tone], .5)
    spikes(False); figure(c, FX, FY - 2); spikes(True)
    swarm(c, el, pts, rnd, R, FX, FY - 6, .85)

# key, drawing, active; keys are the ids of scripts/forms (fm_key) and the sprite names icon_form_<key>
FORMS = [('geschoss', geschoss, True), ('faecher', faecher, True), ('strahl', strahl, True), ('kette', kette, True),
         ('nova', nova, True), ('regen', regen, True), ('flaeche', flaeche, True), ('wirbel', wirbel, True),
         ('welle', welle, True), ('beschwoerung', beschwoerung, True),
         ('aura', aura, False), ('schild', schild, False), ('begleiter', begleiter, False), ('schritt', schritt, False), ('wall', wall, False)]


def frame_parts():
    """Frame of the ability icons of Codex (3 px rim, ornate 9 px corners): turquoise for active, violet for passive."""
    out = {}
    for active, name in ((True, 'icon_v2_101'), (False, 'icon_v2_201')):
        d = ROOT / 'sprites' / name; png = next(p for p in d.iterdir() if p.suffix == '.png')
        a = np.array(Image.open(png).convert('RGBA'))
        m = np.zeros(a.shape[:2], bool); m[:3, :] = m[-3:, :] = m[:, :3] = m[:, -3:] = True
        for y0 in (0, 55):
            for x0 in (0, 55): m[y0:y0 + 9, x0:x0 + 9] = True
        out[active] = (a, m)
    return out


def background(style, active, F):
    yy, xx = np.mgrid[0:64, 0:64]; d = np.hypot(xx - 32, yy - 30) / 40
    if style == 'B':
        bg = np.zeros((64, 64, 4)); bg[..., :3] = (22, 26, 36); bg[..., 3] = 255
        rim = (xx < 1) | (xx > 62) | (yy < 1) | (yy > 62); bg[rim, :3] = (120, 130, 146) if active else (150, 120, 176)
        return bg
    lo, hi = np.array((2, 8, 36), float), (np.array((22, 40, 78), float) if active else np.array((34, 26, 74), float))
    bg = np.zeros((64, 64, 4)); t = np.clip(1 - d, 0, 1)[..., None] ** 1.2
    bg[..., :3] = lo + (hi - lo) * t; bg[..., 3] = 255
    if style == 'C':  # a faint ground grid under the form
        g = ((xx + yy * 2) % 8 == 0) & (yy > 30)
        bg[g, :3] = bg[g, :3] * .7 + np.array((60, 80, 120)) * .3
    return bg


def icon(key, fn, active, el, style, F):
    bg = background(style, active, F); c = Cell(bg)
    fn(c, el, random.Random(sum(map(ord, key)) * 7 + ELEMENTS.index(el)), 1.12 if style == 'B' else 1.0)
    out = c.done()
    if style in ('A', 'C'):
        a, m = F[active]; out[m] = a[m]
    return out


def build(style):
    sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'levels')); sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'assets'))
    from gm_project import Project
    P = Project(); F = frame_parts()
    for key, fn, active in FORMS:
        P.sprite('icon_form_' + key, [icon(key, fn, active, el, style, F) for el in ELEMENTS], (0, 0))
    print('built', len(FORMS), 'icons; project entries to add:', ','.join('sprites/icon_form_' + k for k, _, _ in FORMS))


def concept(out):
    F = frame_parts(); Z = 3; font = ImageFont.truetype('C:/Windows/Fonts/consola.ttf', 18); big = ImageFont.truetype('C:/Windows/Fonts/consolab.ttf', 22)
    styles = [('A', 'A: wie die heutigen Symbole (Rahmen, dunkelblau)'), ('B', 'B: schlichte Glyphe (flach, duenner Rand)'), ('C', 'C: wie A mit Bodenraster')]
    cols = [(e, n) for e, n in (('steel', 'farblos'), ('fire', 'Feuer'))]
    W = 20 + len(FORMS) * (64 * Z // 2 + 6); H = 70 + len(styles) * (2 * (64 * Z // 2 + 6) + 40) + 140
    sh = Image.new('RGB', (W, H), (18, 20, 26)); d = ImageDraw.Draw(sh)
    d.text((12, 10), 'K54 Symbole der Formen: drei Stile (1,5-fach; oben farblos, darunter mit Feuer)', fill=(255, 226, 150), font=big)
    y = 50
    for s, label in styles:
        d.text((12, y), label, fill=(220, 220, 220), font=font); y += 26
        for ei, (el, en) in enumerate(cols):
            for fi, (key, fn, active) in enumerate(FORMS):
                im = Image.fromarray(icon(key, fn, active, el, s, F), 'RGBA').resize((96, 96), Image.NEAREST)
                sh.paste(im.convert('RGB'), (12 + fi * 102, y))
            y += 102
        y += 12
    d.text((12, y), 'Kleine Groesse wie in der Leiste (40 px, Stil A, alle Elemente fuer Geschoss und Schild):', fill=(220, 220, 220), font=font); y += 26
    x = 12
    for key in ('geschoss', 'schild'):
        fn, active = next((f, a) for k, f, a in FORMS if k == key)
        for el in ELEMENTS:
            im = Image.fromarray(icon(key, fn, active, el, 'A', F), 'RGBA').resize((40, 40), Image.BILINEAR); sh.paste(im.convert('RGB'), (x, y)); x += 46
        x += 20
    sh.save(out); print(out, sh.size)


if __name__ == '__main__':
    ap = argparse.ArgumentParser(); ap.add_argument('--concept'); ap.add_argument('--style', default='A')
    a = ap.parse_args()
    if a.concept: concept(a.concept)
    elif a.style=='A':
        from build_skill_icons import build as build_current_icons
        build_current_icons()
    else: build(a.style)
