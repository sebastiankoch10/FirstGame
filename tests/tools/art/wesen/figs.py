"""Figures of the K62 creatures (Beschwoerung, Begleiter), drawn by the agent (user 12.12.2026, docs/Design/Formen &
Elemente.md 7). Each figure is built from simple shapes on a small canvas, 1 pixel = 1 world unit, facing right, and
shaded by rule: bright top, body tone below, dark lower rim; limbs one tone darker. A frame becomes a tone map:
'.' empty, '0' core, '1' light, '2' body, '3' shadow, 'e' dark (eye, mouth), 'w' white. The game colours the tones
with the ramp of the element (scripts/wesen). Write the maps with build.py; `python figs.py out.png` draws a preview.
"""
from PIL import Image, ImageDraw

class Fig:
    def __init__(self, w, h):
        self.w, self.h = w, h
        self.m = Image.new("L", (w, h), 0); self.d = ImageDraw.Draw(self.m)
        self.marks = {}      # (x, y) -> char, set after shading
        self.dark = Image.new("L", (w, h), 0); self.dd = ImageDraw.Draw(self.dark)  # inner dark areas (mouth)
        self.ml = Image.new("L", (w, h), 0); self.dl = ImageDraw.Draw(self.ml)      # limbs: behind the body, one tone darker
        self.night = False   # a dark figure: ink inside, a light rim all round (ravens)
    def poly(self, *p): self.d.polygon(list(p), fill=255); return self
    def ell(self, cx, cy, rx, ry): self.d.ellipse((cx - rx, cy - ry, cx + rx, cy + ry), fill=255); return self
    def limb(self, *p, w=2):
        for a, b in zip(p, p[1:]): self.dl.line((a, b), fill=255, width=w)
        return self
    def bar(self, *p, w=2):   # a thick line that belongs to the body (blade, neck)
        for a, b in zip(p, p[1:]): self.d.line((a, b), fill=255, width=w)
        return self
    def rect(self, x0, y0, x1, y1): self.d.rectangle((x0, y0, x1, y1), fill=255); return self
    def cut(self, *p): self.d.polygon(list(p), fill=0); return self
    def cutrect(self, x0, y0, x1, y1): self.d.rectangle((x0, y0, x1, y1), fill=0); return self
    def hole(self, cx, cy, rx, ry): self.dd.ellipse((cx - rx, cy - ry, cx + rx, cy + ry), fill=255); return self
    def holepoly(self, *p): self.dd.polygon(list(p), fill=255); return self
    def mark(self, ch, *pts):
        for p in pts: self.marks[p] = ch
        return self
    def rows(self):
        w, h = self.w, self.h; M = self.m.load(); D = self.dark.load(); L = self.ml.load()
        ins = lambda x, y: 0 <= x < w and 0 <= y < h and M[x, y] > 0
        any_ = lambda x, y: 0 <= x < w and 0 <= y < h and (M[x, y] > 0 or L[x, y] > 0)
        out = []
        top = [[0] * w for _ in range(h)]; bot = [[0] * w for _ in range(h)]
        for x in range(w):
            y = 0
            while y < h:
                if not ins(x, y): y += 1; continue
                y1 = y
                while y1 + 1 < h and ins(x, y1 + 1): y1 += 1
                for k in range(y, y1 + 1): top[k][x] = y; bot[k][x] = y1
                y = y1 + 1
        for y in range(h):
            r = ""
            for x in range(w):
                if (x, y) in self.marks: r += self.marks[(x, y)]; continue
                if not ins(x, y):
                    if not any_(x, y): r += "."; continue
                    r += "3" if (not any_(x + 1, y) or not any_(x, y + 1)) else "2"; continue   # a limb
                if D[x, y] > 0: r += "e"; continue
                edge = not (any_(x - 1, y) and any_(x + 1, y) and any_(x, y - 1) and any_(x, y + 1))
                low = (not any_(x, y + 1)) or (not any_(x + 1, y))
                t = (y - top[y][x]) / float(max(1, bot[y][x] - top[y][x]))
                if edge: r += ("2" if self.night else "3") if (low and ins(x, y - 1)) else "1"
                elif self.night: r += "e"
                elif t < .3: r += "0"
                elif t < .68: r += "1"
                else: r += "2"
            out.append(r)
        return out

def wolf(stride):
    f = Fig(40, 25)
    f.ell(17, 12, 11, 5).poly((24, 8), (31, 5), (34, 9), (28, 15)).poly((29, 4), (34, 4), (38, 7), (39, 9), (34, 11), (29, 10))
    f.poly((29, 4), (30, 0), (32, 4)).poly((32, 4), (34, 1), (35, 5)).poly((8, 9), (2, 3), (0, 8), (4, 14))
    if stride == 0: f.limb((25, 14), (27, 23), w=3).limb((22, 15), (21, 23), w=2).limb((10, 14), (8, 23), w=3).limb((13, 15), (14, 23), w=2)
    else: f.limb((25, 14), (32, 21), w=3).limb((22, 15), (18, 22), w=2).limb((10, 14), (3, 20), w=3).limb((13, 15), (17, 22), w=2)
    f.mark("e", (34, 7)).mark("w", (38, 10), (36, 11))
    return f
def lynx(pose):
    f = Fig(44, 28)
    def head(dy):
        f.ell(35, 8 + dy, 5, 4).poly((38, 7 + dy), (42, 9 + dy), (38, 11 + dy)).poly((31, 6 + dy), (30, 0 + dy), (34, 4 + dy)).poly((35, 4 + dy), (38, 0 + dy), (39, 6 + dy))
        f.poly((32, 10 + dy), (30, 15 + dy), (35, 12 + dy)).mark("e", (37, 7 + dy)).mark("3", (30, 0 + dy), (38, 0 + dy))
    if pose == 0:   # leap
        f.poly((6, 11), (13, 6), (26, 6), (32, 9), (31, 15), (22, 17), (9, 15)).poly((6, 11), (2, 8), (1, 11), (5, 14)); head(0)
        f.limb((28, 14), (38, 19), w=3).limb((25, 15), (34, 22), w=3).limb((10, 13), (1, 19), w=3).limb((13, 15), (5, 23), w=3)
        f.mark("3", (1, 9), (2, 9), (1, 10))
    else:           # crouch
        f.poly((7, 14), (13, 9), (26, 9), (32, 12), (31, 19), (9, 19)).poly((7, 14), (3, 11), (2, 14), (6, 17)); head(3)
        f.limb((28, 18), (29, 26), w=3).limb((23, 19), (23, 26), w=3).limb((11, 18), (9, 26), w=3).limb((15, 19), (16, 26), w=3)
        f.mark("3", (2, 12), (3, 12), (2, 13))
    return f
def toad(spit):
    f = Fig(38, 27); dy = -2 if spit else 0
    f.ell(17, 17 + dy, 14, 8).ell(27, 14 + dy, 8, 6).ell(22, 8 + dy, 3, 3).ell(30, 8 + dy, 3, 3)
    f.ell(8, 21, 6, 5).poly((2, 24), (13, 24), (13, 26), (1, 26)).limb((25, 20 + dy), (27, 25), w=3).rect(25, 25, 32, 26)
    if spit: f.holepoly((30, 13), (37, 9), (37, 16))
    f.mark("e", (23, 8 + dy), (31, 8 + dy)).mark("0", (10, 13 + dy), (11, 14 + dy), (15, 11 + dy), (18, 15 + dy), (19, 15 + dy), (13, 18 + dy), (6, 17 + dy), (22, 18 + dy))
    return f
def guard(strike):
    f = Fig(50, 54)
    f.ell(17, 8, 6, 7).poly((15, 0), (20, 0), (19, 4), (16, 4)).ell(8, 18, 6, 4).ell(26, 18, 6, 4)
    f.poly((9, 16), (25, 16), (26, 31), (8, 31)).poly((9, 31), (25, 31), (28, 38), (6, 38))
    f.limb((12, 38), (11, 51), w=5).limb((22, 38), (23, 51), w=5).rect(8, 50, 15, 53).rect(20, 50, 27, 53)
    f.limb((5, 19), (4, 32), w=4)
    if strike: f.limb((29, 19), (35, 24), w=4).bar((36, 23), (49, 18), w=3).rect(35, 19, 36, 27)
    else: f.limb((29, 19), (31, 31), w=4).bar((32, 30), (32, 52), w=3).rect(28, 29, 36, 30)
    f.hole(17, 9, 4, 1).mark("e", (17, 20), (17, 23), (17, 26))
    return f
def falcon(pose):
    f = Fig(48, 40)
    if pose == 2:   # dive: wings folded back
        f.poly((8, 20), (16, 15), (32, 17), (38, 20), (32, 24), (16, 25)).ell(37, 20, 4, 3).poly((40, 19), (46, 21), (40, 22))
        f.poly((18, 16), (3, 11), (11, 19)).poly((18, 24), (3, 29), (11, 21))
        f.mark("e", (38, 19))
    else:
        f.ell(24, 21, 8, 3).ell(33, 20, 3, 3).poly((35, 19), (41, 21), (35, 22)).poly((16, 20), (7, 16), (5, 21), (8, 26), (16, 23))
        if pose == 0: f.poly((20, 20), (16, 7), (21, 0), (27, 6), (31, 13), (30, 20)).poly((22, 20), (10, 9), (13, 5), (24, 14))
        else: f.poly((20, 22), (16, 33), (22, 39), (28, 33), (31, 27), (30, 22)).poly((22, 22), (11, 31), (14, 35), (25, 26))
        f.mark("e", (34, 19))
    return f
def worm(sway):
    K = 1.6; S = lambda v: int(round(v * K))   # it swallows enemies: more than half again as large as the first draft (picture check 13.12.2026)
    f = Fig(S(32), S(62)); s = -2 if sway == 0 else 2
    f.poly(*[(S(x), S(y)) for x, y in ((9 + s, 12), (23 + s, 12), (24, 30), (23 - s, 46), (23, 58), (9, 58), (9 - s, 46), (8, 30))])
    f.ell(S(16 + s), S(9), S(10), S(8)).ell(S(16), S(58), S(14), S(4))
    f.hole(S(16 + s), S(8), S(6), S(5))
    for i, yy in enumerate((20, 27, 34, 41, 48)):
        sx = s * (1 - i / 4.0)
        for x in range(S(10 + sx), S(23 + sx)): f.mark("3", (x, S(yy)), (x, S(yy) + 1))
    for x, y in ((11 + s, 6), (13 + s, 4), (16 + s, 3), (19 + s, 4), (21 + s, 6), (12 + s, 12), (16 + s, 13), (20 + s, 12)):
        f.mark("w", (S(x), S(y)), (S(x) + 1, S(y)), (S(x), S(y) + 1), (S(x) + 1, S(y) + 1))
    return f
def crane(dance):
    K = 1.4; S = lambda v: int(round(v * K)); P = lambda *p: [(S(x), S(y)) for x, y in p]   # as tall as the hero, neck and legs two pixels thick (picture check 13.12.2026: the first draft was lost between the enemies)
    f = Fig(S(34), S(47) + 2)
    f.ell(S(14), S(27), S(9), S(6)).bar(*P((20, 24), (23, 16), (21, 9), (24, 5)), w=3).ell(S(25), S(5), S(3), 3).bar(*P((27, 5), (32, 7)), w=2).poly(*P((6, 25), (0, 29), (1, 32), (8, 30)))
    if dance: f.poly(*P((10, 24), (3, 9), (9, 12), (15, 13), (19, 23))).limb(*P((13, 32), (13, 47)), w=2).limb(*P((16, 32), (21, 37), (17, 41)), w=2).rect(S(11), S(47), S(15), S(47) + 1)
    else: f.limb(*P((13, 32), (13, 47)), w=2).limb(*P((17, 32), (17, 47)), w=2).rect(S(11), S(47), S(15), S(47) + 1).rect(S(16), S(47), S(20), S(47) + 1)
    f.mark("e", (S(26), S(4))).mark("0", (S(24), S(2)), (S(24) + 1, S(2)))
    return f
def raven(wing):
    K = 1.5; S = lambda v: int(round(v * K)); P = lambda *p: [(S(x), S(y)) for x, y in p]   # half again as large and dark with a light rim (picture check 13.12.2026: light violet birds vanished in front of the enemies they had tinted violet)
    f = Fig(S(27), S(19)); f.night = True
    f.ell(S(12), S(10), S(7), S(4)).ell(S(19), S(7), S(3), S(3)).poly(*P((21, 6), (26, 8), (21, 9))).poly(*P((6, 9), (0, 7), (0, 12), (6, 12)))
    if wing == 0: f.poly(*P((8, 9), (9, 0), (15, 2), (17, 9)))
    else: f.poly(*P((8, 10), (9, 18), (15, 16), (17, 10)))
    f.mark("w", (S(20), S(7)), (S(20) + 1, S(7)))
    return f

# name -> (element of the ramp: -1 steel, 0 fire ... 6 dark, [frames])
FIGS = {
    "waechter": (-1, [guard(0), guard(1)]),
    "kroete": (0, [toad(0), toad(1)]),
    "wolf": (1, [wolf(0), wolf(1)]),
    "luchs": (2, [lynx(0), lynx(1)]),
    "falke": (3, [falcon(0), falcon(1), falcon(2)]),
    "wurm": (4, [worm(0), worm(1)]),
    "kranich": (5, [crane(0), crane(1)]),
    "rabe": (6, [raven(0), raven(1)]),
}
# x of the feet in the map: the middle of the body (the game mirrors the figure round it)
ORIGIN = {"waechter": 17, "kroete": 17, "wolf": 18, "luchs": 20, "falke": 24, "wurm": 26, "kranich": 21, "rabe": 18}
RAMPS = {  # scripts/style_colors, own side: the light tone leans to the own accent (200,255,246) by .3
    -1: [(255, 255, 255), (230, 233, 238), (174, 182, 194), (94, 102, 114)],
    0: [(255, 246, 216), (255, 211, 106), (255, 138, 42), (184, 52, 26)],
    1: [(244, 254, 255), (191, 243, 255), (95, 200, 240), (42, 111, 176)],
    2: [(255, 255, 255), (216, 236, 255), (142, 195, 255), (62, 95, 216)],
    3: [(242, 255, 216), (184, 242, 122), (108, 203, 58), (46, 122, 42)],
    4: [(250, 232, 190), (213, 174, 101), (140, 104, 62), (80, 60, 40)],
    5: [(255, 255, 240), (255, 240, 176), (255, 208, 112), (176, 122, 32)],
    6: [(255, 240, 255), (231, 184, 255), (176, 112, 255), (90, 42, 168)],
}
def preview(path, zoom=4):
    names = list(FIGS); pad = 6
    W = max(sum(f.w + pad for f in FIGS[n][1]) for n in names) + pad; H = sum(max(f.h for f in FIGS[n][1]) + pad for n in names) + pad
    im = Image.new("RGB", (W, H), (26, 40, 30)); px = im.load(); y0 = pad
    for n in names:
        el, frames = FIGS[n]; R = RAMPS[el]; x0 = pad
        for f in frames:
            for y, row in enumerate(f.rows()):
                for x, ch in enumerate(row):
                    if ch == ".": continue
                    px[x0 + x, y0 + y] = (20, 20, 28) if ch == "e" else ((255, 255, 255) if ch == "w" else R[int(ch)])
            x0 += f.w + pad
        y0 += max(f.h for f in frames) + pad
    im.resize((W * zoom, H * zoom), Image.NEAREST).save(path)
if __name__ == "__main__":
    import sys
    preview(sys.argv[1])
    print("ok")
