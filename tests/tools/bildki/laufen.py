"""Eight walking pictures per direction for a repainted figure (after nachmalen.py).

    python laufen.py skizzen FIGUR ORDNER [VIEW ...]    sketches of the legs under the painted body, and auftrag.json
    python male.py ORDNER/auftrag.json ORDNER           paints them (ComfyUI running)
    python laufen.py bilder FIGUR ORDNER [VIEW ...]     body and painted legs put together: walk_<view>_<n>.png, bogen.jpg

ORDNER holds <view>_rumpf.png: the painted step picture without its legs. Head, cloak, arms and weapon are this one
picture in all eight steps, so nothing flickers; only the legs are painted anew. Flat 2D: the legs are drawn as
shapes along a walk cycle whose stride fits the speed of the enemy in the game.
"""
import json
import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter

from freistellen import cut, flooded
from nachmalen import CANVAS

VIEWS = ("down", "down_left", "left", "up_left", "up", "up_right", "right", "down_right")
FORWARD = {"down": (0, 1), "down_left": (-0.8, 0.6), "left": (-1, 0), "up_left": (-0.8, -0.6), "up": (0, -1),
           "up_right": (0.8, -0.6), "right": (1, 0), "down_right": (0.8, 0.6)}
STEPS = 8
LEVEL = 20                                          # how far a painted step may be moved to the common ground
GROUND = 905                                        # where the soles stand on the canvas
FLAT = 0.34                                         # how much of the ground's depth is seen from obliquely above
BACKGROUND = (134, 140, 130)
LINE = (20, 16, 14)

BONE, BONE_DARK = (226, 212, 182), (168, 148, 120)
WRAP, WRAP_DARK = (112, 76, 50), (70, 46, 32)
IRON, IRON_DARK = (98, 74, 62), (54, 40, 36)

# hips: middle of the hips per view on the canvas; lift: the body moved up or down
# thigh, shin, ankle: lengths; wide: half the width of the hips; stride: half a step on the ground
# swing: of the arms; flutter: of the torn cloth
# seeds: other start values where the first try went wrong
# tuck: the painted legs go this far up under the cloth, where the figure came out taller than standing
# stance: share of the cycle a foot stands; raise_: height of the swinging foot; bob, sway: of the body
WALKS = {
    "skeleton_warrior": {
        "hips": {"down": (516, 548), "down_left": (535, 545), "left": (528, 552), "up_left": (535, 560),
                 "up": (516, 555), "up_right": (502, 550), "right": (492, 590), "down_right": (520, 552)},
        "lift": {"right": -22}, "tuck": {"down": 26}, "seeds": {"down_0": 3, "down_1": 3, "down_4": 3, "down_5": 3},
        "thigh": 166, "shin": 168, "ankle": 40, "wide": 44, "stride": 168, "stance": 0.52, "raise_": 70, "bob": 9,
        "sway": 7, "swing": 26, "flutter": 7, "thick": (24, 21, 27), "foot": 104, "skin": "bone",
        "legs": "two thin skeleton legs: bare ivory thigh bones, round bony knee joints, brown cloth strips wrapped "
                "around the shins, bare bony skeleton feet with toes"},
    "skeleton_scout": {
        "hips": {"down": (510, 598), "down_left": (545, 598), "left": (535, 600), "up_left": (528, 602),
                 "up": (503, 598), "up_right": (490, 592), "right": (508, 598), "down_right": (545, 600)},
        "lift": {}, "tuck": {"down": 26}, "seeds": {"down_0": 5, "down_1": 5, "down_3": 5, "down_4": 5, "down_5": 5},
        "thigh": 150, "shin": 160, "ankle": 38, "wide": 42, "stride": 150, "stance": 0.38, "raise_": 125, "bob": 15,
        "sway": 6, "swing": 24, "flutter": 15, "thick": (23, 20, 26), "foot": 100, "skin": "bone",
        "legs": "two thin skeleton legs: bare ivory thigh bones, round bony knee joints, brown cloth strips wrapped "
                "around the shins, bare bony skeleton feet with toes"},
    "skeleton_guard": {
        "hips": {"down": (492, 580), "down_left": (490, 580), "left": (570, 585), "up_left": (548, 580),
                 "up": (518, 578), "up_right": (505, 585), "right": (495, 580), "down_right": (505, 580)},
        "lift": {}, "tuck": {"down": 46}, "seeds": {f"down_{n}": 5 for n in range(8)},
        "thigh": 150, "shin": 148, "ankle": 46, "wide": 62, "stride": 128, "stance": 0.56, "raise_": 52, "bob": 11,
        "sway": 11, "swing": 11, "flutter": 4, "thick": (45, 42, 47), "foot": 122, "skin": "iron",
        "legs": "two heavy legs in plate armour of dark brown rusty iron: thigh plates, round knee plates, greaves with "
                "leather straps, heavy iron boots"},
}


def smooth(t):
    t = min(1.0, max(0.0, t))
    return t * t * (3 - 2 * t)


def keys(t, points):
    for (t0, v0), (t1, v1) in zip(points, points[1:]):
        if t <= t1:
            return v0 + (v1 - v0) * smooth((t - t0) / (t1 - t0))
    return points[-1][1]


def leg(w, p, hip_up):
    """One leg at phase p, seen from the side: (forward, up) of hip, knee, ankle and the pitch of the foot (toe down)."""
    s, stance = w["stride"], w["stance"]
    if p < stance:
        t = p / stance
        f, up = s * (1 - 2 * t), w["ankle"] + 44 * smooth((t - 0.62) / 0.38)
        pitch = keys(t, [(0, -20), (0.16, 0), (0.62, 0), (1, 42)])
    else:
        t = (p - stance) / (1 - stance)
        f = -s + 2 * s * smooth(0.04 + 0.96 * t)
        up = w["ankle"] + keys(t, [(0, 44), (0.38, w["raise_"]), (1, 6)])
        pitch = keys(t, [(0, 42), (0.2, 55), (0.62, 8), (1, -20)])
    a, b = w["thigh"], w["shin"]
    dx, dy = f, up - hip_up
    d = math.hypot(dx, dy)
    if d > (a + b) * 0.995:                          # the leg does not reach: the foot comes to the hip
        k = (a + b) * 0.995 / d
        dx, dy, d = dx * k, dy * k, d * k
    along = (a * a - b * b + d * d) / (2 * d)
    out = math.sqrt(max(0.0, a * a - along * along))
    ux, uy = dx / d, dy / d
    knee = (ux * along - uy * out, uy * along + ux * out)   # the knee bends forward
    return (0.0, hip_up), (knee[0], hip_up + knee[1]), (dx, hip_up + dy), math.radians(pitch)


class Sketch:
    """Draws at double size: shapes with a dark line around them, light from the upper left."""

    def __init__(self):
        self.k = 2
        self.image = Image.new("RGBA", (CANVAS * 2, CANVAS * 2))
        self.draw = ImageDraw.Draw(self.image)

    def disc(self, p, r, colour):
        x, y, r = p[0] * self.k, p[1] * self.k, r * self.k
        self.draw.ellipse((x - r, y - r, x + r, y + r), fill=colour)

    def limb(self, a, b, ra, rb, light, dark, line=5):
        n = 24
        for grow, colour, dx in ((line, LINE, 0), (0, dark, 0), (-0.35, light, -0.3)):
            for i in range(n + 1):
                t = i / n
                r = ra + (rb - ra) * t
                r = r + grow if grow >= 0 else r * 0.62
                self.disc((a[0] + (b[0] - a[0]) * t + dx * ra, a[1] + (b[1] - a[1]) * t + dx * ra * 0.4), r, colour)

    def shape(self, points, light, dark, line=5):
        pts = [(x * self.k, y * self.k) for x, y in points]
        self.draw.polygon(pts, fill=dark)
        self.draw.line(pts + [pts[0], pts[1]], fill=LINE, width=line * self.k, joint="curve")
        cx, cy = sum(p[0] for p in pts) / len(pts), sum(p[1] for p in pts) / len(pts)
        self.draw.polygon([(cx + (x - cx) * 0.68 - 4, cy + (y - cy) * 0.6 - 6) for x, y in pts], fill=light)

    def done(self):
        return self.image.resize((CANVAS, CANVAS), Image.LANCZOS)


def hull(points):
    pts = sorted(set((round(x, 1), round(y, 1)) for x, y in points))

    def half(seq):
        out = []
        for p in seq:
            while len(out) > 1 and ((out[-1][0] - out[-2][0]) * (p[1] - out[-2][1])
                                    - (out[-1][1] - out[-2][1]) * (p[0] - out[-2][0])) <= 0:
                out.pop()
            out.append(p)
        return out[:-1]
    return half(pts) + half(pts[::-1])


def body_shift(w, view, n):
    """How the body moves in step n: (x, y) on the canvas and its tilt in degrees."""
    p = n / STEPS
    up = w["bob"] * math.cos(4 * math.pi * (p - 0.31))
    side = w["sway"] * math.sin(2 * math.pi * (p + 0.02))
    fx, fy = FORWARD[view]
    return side * -fy, w["lift"].get(view, 0) - up, 0.9 * math.sin(2 * math.pi * (p + 0.02)) * (-1 if fy > 0 else 1)


def draw_legs(w, view, n):
    if "draw" in w:                                  # legs of another build (wesen.py: crawling figures)
        return w["draw"](w, view, n)
    fx, fy = FORWARD[view]
    lx, ly = -fy, fx                                 # to the side of the figure, on the ground
    hx, hy = w["hips"][view]
    mx, my, _ = body_shift(w, view, n)
    ground = GROUND - w["stride"] * FLAT * abs(fy) * 0.55       # the front foot stands lower in the picture than the rear one
    legs = []
    for side in (-1, 1):
        p = (n / STEPS + (0.5 if side > 0 else 0.0)) % 1.0
        hip_up = ground - (hy + my)

        def at(f, up, lat, narrow=1.0):
            x = f * fx + lat * lx * narrow
            y = (f * fy + lat * ly * narrow) * FLAT
            return hx + mx * 0.6 + x, ground - up + y
        hip, knee, ankle, pitch = leg(w, p, hip_up)
        lat = side * w["wide"]
        c, s = math.cos(pitch), math.sin(pitch)
        size, high = w["foot"], w["ankle"]

        def foot(along, up, across):                 # around the ankle, turned by the pitch
            f, u = along * c + up * s, up * c - along * s
            return at(ankle[0] + f, ankle[1] + u, lat * 0.8 + across)
        half = size * 0.21
        sole = [foot(a, u, x * wide) for x in (-half, half) for a, u, wide in
                ((-size * 0.30, -high * 0.86, 0.8), (-size * 0.28, -high * 0.2, 0.8), (size * 0.05, high * 0.1, 0.9),
                 (size * 0.45, -high * 0.45, 1.25), (size * 0.72, -high * 0.62, 1.2), (size * 0.72, -high * 0.95, 1.2),
                 (size * 0.1, -high * 0.95, 1.0))]
        if view == "down":                           # from straight ahead the painted toes always come out longer
            tip = foot(size * 0.72, -high * 0.95, 0)
            sole += [(tip[0] + x, tip[1] + 20) for x in (-half * 1.1, half * 1.1)]
        if view == "up":                             # from behind the foot points away and the sketch shows none: the
            heel = foot(-size * 0.30, -high * 0.95, 0)   # painter then leaves a shin without a foot (24.12.2026), so
            sole += [(heel[0] + x, heel[1] + y) for x, y in      # the heel is drawn, broad and low under the ankle
                     ((-half * 1.5, -14), (half * 1.5, -14), (-half * 1.7, 12), (half * 1.7, 12))]
        depth = lat * ly + (ankle[0] * fy) * 0.5
        legs.append((depth, at(hip[0], hip[1], lat), at(knee[0], knee[1], lat), at(ankle[0], ankle[1], lat * 0.8), hull(sole)))
    sk = Sketch()
    thigh, shin, knee_r = w["thick"]
    for _, hip, knee, ankle, sole in sorted(legs, key=lambda q: q[0]):
        if w["skin"] == "bone":
            sk.shape(sole, BONE, BONE_DARK)
            sk.limb(hip, knee, thigh * 1.05, thigh * 0.8, BONE, BONE_DARK)
            sk.limb(knee, ankle, shin * 0.85, shin * 0.8, BONE, BONE_DARK)
            top = (knee[0] + (ankle[0] - knee[0]) * 0.36, knee[1] + (ankle[1] - knee[1]) * 0.36)
            sk.limb(top, ankle, shin * 1.35, shin * 1.15, WRAP, WRAP_DARK)
            for t in (0.12, 0.38, 0.64, 0.9):
                q = (top[0] + (ankle[0] - top[0]) * t, top[1] + (ankle[1] - top[1]) * t)
                dx, dy = ankle[0] - top[0], ankle[1] - top[1]
                d = max(1.0, math.hypot(dx, dy))
                nx, ny, r = -dy / d, dx / d, shin * 1.25
                sk.draw.line([((q[0] - nx * r) * 2, (q[1] - ny * r - 4) * 2), ((q[0] + nx * r) * 2, (q[1] + ny * r + 4) * 2)],
                             fill=LINE, width=6)
            sk.limb(knee, (knee[0] + 1, knee[1] + 1), knee_r, knee_r, BONE, BONE_DARK)
        elif w["skin"] == "paint":                  # a figure of its own: (light, dark) of thigh, knee, shin and foot
            c = w["paint"]
            sk.shape(sole, *c["foot"])
            sk.limb(hip, knee, thigh * 1.1, thigh * 0.92, *c["thigh"])
            sk.limb(knee, ankle, shin, shin * 0.86, *c["shin"])
            if "hollow" in c and view.startswith("up"):     # from behind no knee cap shows, but the wrapped hollow of the knee
                size = max(1.0, math.hypot(ankle[0] - knee[0], ankle[1] - knee[1]))
                end = tuple(k + (a - k) * 26 / size for k, a in zip(knee, ankle))
                sk.limb(knee, end, thigh * 0.86, shin * 0.94, *c["hollow"])
            else:
                sk.limb(knee, (knee[0] + 1, knee[1] + 1), knee_r, knee_r, *c["knee"])
        else:
            sk.shape(sole, IRON, IRON_DARK)
            sk.limb(hip, knee, thigh * 1.1, thigh * 0.95, IRON, IRON_DARK)
            sk.limb(knee, ankle, shin * 0.98, shin * 0.92, IRON, IRON_DARK)
            sk.limb(knee, (knee[0] + 1, knee[1] + 1), knee_r, knee_r, IRON, IRON_DARK)
    return sk.done()


def body(out, view):
    path = out / f"{view}_rumpf.png"
    picture = Image.open(path)
    return picture if picture.mode == "RGBA" else cut(path, crop=False)      # already cut free, or still on its background


def swung(picture, w, view, n):
    """The arms swing against each other and the torn cloth flutters: a soft shift of the picture that grows away from
    the middle of the body, so nothing bends sharply."""
    fx, fy = FORWARD[view]
    hx, hy = w["hips"][view]
    a = np.asarray(picture.convert("RGBa"), np.float32)
    y, x = np.mgrid[0:CANVAS, 0:CANVAS].astype(np.float32)
    turn = 2 * math.pi * n / STEPS
    side = np.clip((x - hx) / 170, -1, 1)
    low = np.clip((y - (hy - 290)) / 200, 0, 1)
    low = low * low * (3 - 2 * low)
    push = w["swing"] * math.cos(turn) * side * low
    far = np.clip((np.abs(x - hx) - 110) / 170, 0, 1)
    wave = w["flutter"] * np.sin(turn - np.abs(x - hx) / 60) * far * (1 - low * 0.8)
    dx, dy = push * fx, push * fy * 0.6 + wave
    sx, sy = np.clip(x - dx, 0, CANVAS - 1.01), np.clip(y - dy, 0, CANVAS - 1.01)
    x0, y0 = sx.astype(int), sy.astype(int)
    u, v = (sx - x0)[..., None], (sy - y0)[..., None]
    out = (a[y0, x0] * (1 - u) + a[y0, x0 + 1] * u) * (1 - v) + (a[y0 + 1, x0] * (1 - u) + a[y0 + 1, x0 + 1] * u) * v
    return Image.fromarray(out.round().clip(0, 255).astype(np.uint8), "RGBa").convert("RGBA")


def moved(picture, w, view, n):
    x, y, tilt = body_shift(w, view, n)
    return picture.convert("RGBa").rotate(tilt, Image.BICUBIC, center=w["hips"][view], translate=(x, y)).convert("RGBA")


def prompt(w, view, n):
    feet = {"down": "Both feet point straight towards the viewer and look short, seen from above. ",
            "up": "The figure walks away from the viewer: of each foot only the round heel can be seen from behind, the toes "
                  "point away from the viewer and are hidden behind the heel. "}.get(view, "")
    if view == "down" and n % 4 != 2:                # otherwise the painter puts both feet on the ground
        feet += ("One leg is lifted: its foot hangs in the air directly below its knee, much higher in the picture than the "
                 "other foot. Below the lifted foot there is only empty background. ")
    return (f"The legs in this picture are only a rough sketch. Paint them finished: {w['legs']}. The legs get the same hand "
            "painted shading, the same thin dark outlines and the same light from the upper left as the rest of the figure. "
            "Keep the position, the bend, the length and the direction of each leg and each foot exactly as in the sketch. "
            f"{feet}There are exactly two legs. Change nothing else: the body above, the cloth, the arms and the weapon stay exactly "
            "as they are, same place, same size, same flat background, no ground, no cast shadow.")


def sketches(figure, out, views):
    w, jobs = WALKS[figure], []
    (out / "skizzen").mkdir(exist_ok=True)
    for view in views:
        top = body(out, view)
        for n in range(STEPS):
            img = Image.new("RGBA", (CANVAS, CANVAS), BACKGROUND + (255,))
            img.alpha_composite(draw_legs(w, view, n))
            img.alpha_composite(moved(top, w, view, n))
            name = f"{view}_{n}"
            img.convert("RGB").save(out / "skizzen" / f"{name}.png")
            jobs.append({"name": f"{name}_beine", "seed": w.get("seeds", {}).get(name, 11), "match": True, "prompt": prompt(w, view, n),
                         "refs": [(out / "skizzen" / f"{name}.png").resolve().as_posix()]})
    (out / "auftrag.json").write_text(json.dumps({"size": CANVAS, "jobs": jobs}), encoding="utf-8")
    sheet(out, views, lambda v, n: out / "skizzen" / f"{v}_{n}.png", "skizzen.jpg")
    print(len(jobs), "Auftraege")


def cut_legs(path):
    """Legs stand on the plain background without any shadow: everything that hangs together with it is free. Pale bone
    is as grey as a shadow, so the general cut would eat it."""
    im = Image.open(path).convert("RGB")
    a = np.asarray(im, float)
    ground = np.asarray(im.filter(ImageFilter.GaussianBlur(1)), float)
    bg = np.median(a[-60:].reshape(-1, 3), 0)
    free = flooded(np.abs(ground - bg).max(2) < 20)
    free |= np.asarray(Image.fromarray((np.abs(a - bg).max(2) < 12).astype(np.uint8) * 255).filter(ImageFilter.MedianFilter(9))) > 0
    im = im.convert("RGBA")
    im.putalpha(Image.fromarray(np.where(free, 0, 255).astype(np.uint8)).filter(ImageFilter.MinFilter(3)))
    return im


def tuned(legs, top):
    """Bare bone in the colour of the bones of the body: the painted legs sometimes come out grey or greenish."""
    def bright(im):
        a = np.asarray(im, float)
        light, low = a[..., :3].max(2), a[..., :3].min(2)
        return a, (a[..., 3] > 200) & (light > 150) & ((light - low) / np.maximum(light, 1) < 0.36)
    a, m = bright(legs)
    b, k = bright(top)
    if m.sum() < 500 or k.sum() < 500:
        return legs
    gain = np.median(b[k][:, :3], 0) / np.median(a[m][:, :3], 0)
    light = a[..., :3].max(2)
    grey = 1 - np.clip(((light - a[..., :3].min(2)) / np.maximum(light, 1) - 0.34) / 0.12, 0, 1)      # not the brown cloth
    a[..., :3] = (a[..., :3] * (1 + (gain - 1) * grey[..., None])).clip(0, 255)
    return Image.fromarray(a.round().astype(np.uint8), "RGBA")


def clothed(legs):
    """Under the armour the painter sometimes leaves bare skin above the knee: it becomes dark leather."""
    a = np.asarray(legs).copy()
    f = a[..., :3].astype(float)
    skin = np.clip((f.max(2) - 135) / 25, 0, 1) * np.clip((f[..., 0] - f[..., 2] - 18) / 14, 0, 1)
    skin = np.asarray(Image.fromarray((skin * 255).astype(np.uint8)).filter(ImageFilter.MedianFilter(7)), float)[..., None] / 255
    a[..., :3] = f * (1 - skin * 0.7)
    return Image.fromarray(a, "RGBA")


def sole(picture):
    return int(np.where((np.asarray(picture)[..., 3] > 60).sum(1) > 6)[0][-1])


def without_gaps(picture):
    """Ground the painter closed in between a leg and a tail is still ground, though he painted it lighter than the
    ground round the figure and the flood from the border does not reach it (Krokodilbrecher 24.12.2026: light patches
    between the rear leg and the tail). Only whole areas of the grey green of the ground, no specks; for figures whose
    legs have no such grey (WALKS "gaps")."""
    rgb = picture.convert("RGB")
    a, soft = np.asarray(rgb, float), np.asarray(rgb.filter(ImageFilter.GaussianBlur(1)), float)
    bg = np.median(a[-60:].reshape(-1, 3), 0)
    share = soft.mean(2) / bg.mean()
    gap = (np.sqrt(((soft - share[..., None] * bg) ** 2).sum(2)) < 11) & (share > 0.85) & (share < 1.35)
    gap = Image.fromarray(gap.astype(np.uint8) * 255).filter(ImageFilter.MedianFilter(5)).filter(ImageFilter.MinFilter(5)).filter(ImageFilter.MaxFilter(9))
    picture.putalpha(ImageChops.multiply(picture.getchannel("A"), ImageChops.invert(gap)))
    return picture


def parts(mask):
    """The pieces of a mask that hang together, one after the other. The mask touches no border of the picture."""
    rest = mask.copy()
    while rest.any():
        y, x = np.argwhere(rest)[0]                 # its topmost point: a thread from the upper border reaches only its piece
        thread = rest.copy()
        thread[:y + 1, x] = True
        piece = flooded(thread) & rest
        rest &= ~piece
        yield piece


def shown_legs(painted, over, sketch, wide=55, cut=None, start=None):
    """Painted legs as the painter set them, for figures whose legs he paints beside the sketch (a foot further out, a
    leg less bent): all of the painted figure that shows beside and below the body that goes over it and is thick, so
    the thin rims of a painted body that lies a little off do not show. Only round the sketch, and under the body only
    next to the legs: the painted picture is moved to the common ground, its body would show beside ours. wide: how
    far round the sketch (big feet with claws reach further than their sketch and were cut off straight). Legs begin
    at the hip: what shows higher up through a gap between arm and body is the top of a painted thigh and no leg.
    cut: where our body has gaps cut by hand (wesen.py "erase"); a small piece of the painted body that shows mostly
    there is no leg either (Krokodilbrecher 24.12.2026)."""
    a = np.asarray(painted.getchannel("A")) > 60
    body = np.asarray(over.getchannel("A")) > 60
    zone = np.asarray(sketch.resize((256, 256)).filter(ImageFilter.MaxFilter(wide)).resize((CANVAS, CANVAS))) > 0
    zone[:max(int(np.nonzero(np.asarray(sketch).any(1))[0][0]) - 10, 0) if start is None else start] = False
    beside = a & ~body & zone
    grow = np.asarray(Image.fromarray(beside.astype(np.uint8) * 255).filter(ImageFilter.MinFilter(11))) > 0
    for _ in range(30):                             # back to their whole shape: claws and toes are thin too
        grow = (np.asarray(Image.fromarray(grow.astype(np.uint8) * 255).filter(ImageFilter.MaxFilter(3))) > 0) & beside
    for piece in parts(grow) if cut is not None else ():
        if piece.sum() < 1500 and (piece & cut).sum() > piece.sum() / 2:
            grow &= ~piece
    under = Image.fromarray(grow.astype(np.uint8) * 255).resize((256, 256)).filter(ImageFilter.MaxFilter(15))    # wide filters are slow
    under = np.asarray(under.resize((CANVAS, CANVAS))) > 0
    keep = Image.fromarray((grow | body & under).astype(np.uint8) * 255).filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.GaussianBlur(1.2))
    painted.putalpha(ImageChops.multiply(painted.getchannel("A"), keep))
    return painted


def hues(rgb):
    """Hue in degrees, saturation and value (0 to 1) of every pixel."""
    hsv = np.asarray(Image.fromarray(np.ascontiguousarray(rgb, np.uint8), "RGB").convert("HSV"), float)
    return hsv[..., 0] * 360 / 255, hsv[..., 1] / 255, hsv[..., 2] / 255


def bronze(h, s):
    """Hue with red on both sides of nought, and how much a pixel belongs to the warm browns of armour and skin: from
    dark red to brass (minus 25 to 52 degrees; olive cloth lies above, grey cloth has no colour)."""
    h = np.where(h > 180, h - 360, h)
    return h, np.clip((h + 25) / 8, 0, 1) * np.clip((52 - h) / 7, 0, 1) * (s > 0.2)


def tone_of(a, above):
    """The colour of the bronze in a band of rows of a cut picture, counted up from its sole (above = from, to in
    canvas pixels; None: in all of it): median hue, saturation and value, and the value of its lit parts (85th
    percentile). None where there is too little of it."""
    low = int(np.where((a[..., 3] > 60).sum(1) > 6)[0][-1])
    part = a if above is None else a[max(low - above[0], 0):low - above[1]]
    h, s, v = hues(part[part[..., 3] > 200][:, :3].reshape(-1, 1, 3))
    h, weight = bronze(h, s)
    use = (weight > 0.5) & (s > 0.25)
    if use.sum() < 200:
        return None
    return float(np.median(h[use])), float(np.median(s[use])), float(np.median(v[use])), float(np.percentile(v[use], 85))


def toned(painted, tone, above, most=None):
    """Painted legs take the colour of the standing legs (tone, above: tone_of the standing picture). The painter gives
    the same plates in one sheet as red brown bronze, in the next as brass and in the third as dark red, and flatter and
    darker than on the standing picture (Schakalwache 24.12.2026: hue from minus 3 to 34 degrees where the standing
    picture has 8 to 14, lit parts at 0.35 instead of 0.5): the legs would change colour from step to step and against
    the standing picture. All that is bronze is drawn to the hue of the standing picture, its middle value to the middle
    value there and its lit parts to the lit parts there; outlines and all other colours stay. most: how much lighter
    the legs may get at most (dark shiny legs of bare skin turned pale pink at 1.6 and more, Krokodilbrecher
    24.12.2026). Returns the picture and what the legs measured before."""
    a = np.asarray(painted.convert("RGBA")).copy()
    own = tone_of(a, above)
    if own is None:
        return painted, None
    h, s, v = hues(a[..., :3])
    h, weight = bronze(h, s)
    weight = weight * (a[..., 3] > 0)
    turn = h + (tone[0] - h) * 0.9 * weight
    full = s * (1 + (np.clip(tone[1] / own[1], 0.8, 1.25) - 1) * weight)
    low, high = np.clip(tone[2] / own[2], 0.8, most or 1.45), np.clip(tone[3] / own[3], 0.8, most or 1.6)
    there = Image.fromarray(((weight > 0) * 255).astype(np.uint8))     # how light it is round a pixel: one gain for a
    around = np.asarray(Image.fromarray((v * (weight > 0) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(5)), float)
    around = around / np.maximum(np.asarray(there.filter(ImageFilter.GaussianBlur(5)), float), 1)     # whole patch, or fur turns grainy
    gain = low + (high - low) * np.clip((around - own[2]) / max(own[3] - own[2], 0.02), 0, 1.0 if most else 1.5)
    lit = v * (1 + (gain - 1) * weight * np.clip((v - 0.12) / 0.1, 0, 1))      # outlines stay dark
    turned = np.stack([turn % 360 * 255 / 360, full * 255, lit * 255], -1).clip(0, 255).astype(np.uint8)
    new = np.asarray(Image.fromarray(turned, "HSV").convert("RGB"))
    a[..., :3] = np.where(weight[..., None] > 0, new, a[..., :3])      # untouched pixels keep their exact colour
    return Image.fromarray(a, "RGBA"), own


def warmed(legs, hue, full):
    """Grey skin of painted legs in the colour of the standing picture (Glutschuerer 25.12.2026: grey brown legs under a
    body with warm skin): pixels with little colour get this hue and at least this saturation, lines stay dark."""
    a = np.asarray(legs.convert("RGBA")).copy()
    h, s, v = hues(a[..., :3])
    grey = np.clip((0.34 - s) / 0.08, 0, 1) * np.clip((v - 0.12) / 0.1, 0, 1) * (a[..., 3] > 0)
    new = np.stack([np.full(h.shape, hue * 255 / 360), np.maximum(s, full) * 255, v * 255], -1).clip(0, 255).astype(np.uint8)
    new = np.asarray(Image.fromarray(new, "HSV").convert("RGB"))
    a[..., :3] = (a[..., :3] * (1 - grey[..., None]) + new * grey[..., None]).round().astype(np.uint8)
    return Image.fromarray(a, "RGBA")


def painted_legs(w, out, view, n, top):
    """The painted legs of one step, only where the sketch has legs."""
    painted = cut_legs(out / f"{view}_{n}_beine.png")
    painted = without_gaps(painted) if w.get("gaps") else painted
    painted = tuned(painted, top) if w["skin"] == "bone" else clothed(painted) if w["skin"] == "iron" else painted
    near = draw_legs(w, view, n).getchannel("A").point(lambda v: 255 if v > 40 else 0)
    if w["skin"] == "paint":
        legs = shown_legs(painted, moved(swung(top, w, view, n), w, view, n), near, w.get("zone", 55), w.get("cut", {}).get(view),
                          w.get("from", {}).get(view))
        if w.get("tone", {}).get(view):             # only the legs that stay: the body comes from the standing picture
            tone, above = w["tone"][view]
            legs, own = toned(legs, tone, above, w.get("tone_most"))
            if own and (abs(own[0] - tone[0]) > 8 or own[3] < 0.75 * tone[3]):
                print(f"{view} {n}: Beine gemalt mit Farbton {own[0]:.0f} Grad und Lichtern bei {own[3]:.2f}, "
                      f"Standbild {tone[0]:.0f} Grad und {tone[3]:.2f}: angeglichen")
        return warmed(legs, *w["warm"]) if w.get("warm") else legs
    feet = near.copy()
    feet.paste(0, (0, 0, CANVAS, GROUND - 130))                 # painted feet may be longer than the sketch
    near = ImageChops.lighter(near.filter(ImageFilter.MaxFilter(25)),
                              feet.resize((256, 256)).filter(ImageFilter.MaxFilter(25)).resize((CANVAS, CANVAS)))
    painted.putalpha(ImageChops.multiply(painted.getchannel("A"), near.filter(ImageFilter.GaussianBlur(2))))
    return painted


def mended(legs, w, view, n):
    """What a look at the finished steps found (wesen.py "legs", all in canvas pixels). "stray": outlines where nothing of
    a leg belongs (for a view, or for one step as "<view>_<step>"), crumbs of the painted weapon go. "smooth": boxes per step whose drawing goes, the skin around them
    closes over it (a sign on the knee that only two of eight steps had). "trim": outlines beside the hips (they
    move with the body), painted thighs that stand out over the belt end there with an outline. "behind": what a leg covered on the standing
    picture and a step now shows, as an outline with its colours and lines (the root of a tail), drawn behind the legs."""
    for points in (*w.get("stray", {}).get(view, ()), *w.get("stray", {}).get(f"{view}_{n}", ())):
        hide = Image.new("L", (CANVAS, CANVAS), 255)
        ImageDraw.Draw(hide).polygon(points, fill=0)
        legs.putalpha(ImageChops.multiply(legs.getchannel("A"), hide))
    if w.get("trim", {}).get(view):                 # what stands out beside the hips goes, and the new edge gets its outline
        hide = Image.new("L", (CANVAS, CANVAS), 0)
        for points in w["trim"][view]:
            ImageDraw.Draw(hide).polygon(points, fill=255)
        hide = moved(Image.merge("RGBA", (hide, hide, hide, hide)), w, view, n).getchannel("A")
        a, rim = np.asarray(legs).copy(), np.asarray(hide.filter(ImageFilter.MaxFilter(7)).filter(ImageFilter.GaussianBlur(0.7)), float) / 255
        a[..., :3] = (a[..., :3] * (1 - rim[..., None]) + np.array((22, 16, 12)) * rim[..., None]).astype(np.uint8)
        a[..., 3] = (a[..., 3] * (1 - np.asarray(hide, float) / 255)).astype(np.uint8)
        legs = Image.fromarray(a, "RGBA")
    for box in w.get("smooth", {}).get(view, {}).get(n, ()):
        a = np.asarray(legs.crop(box)).astype(float)
        rim = np.ones(a.shape[:2], bool)
        rim[3:-3, 3:-3] = False
        fill = a[..., :3].copy()
        fill[~rim] = fill[rim].mean(0)
        for _ in range(1500):                       # the colours of the rim run into the box until they meet
            mean = (np.roll(fill, 1, 0) + np.roll(fill, -1, 0) + np.roll(fill, 1, 1) + np.roll(fill, -1, 1)) / 4
            fill[~rim] = mean[~rim]
        a[..., :3] = fill
        legs.paste(Image.fromarray(a.astype(np.uint8), "RGBA"), box[:2])
    if view in w.get("behind", {}):
        outline, light, dark, lines = w["behind"][view]
        big = [Image.new("L", (CANVAS * 2, CANVAS * 2), 0) for _ in range(2)]
        ImageDraw.Draw(big[0]).polygon([(x * 2, y * 2) for x, y in outline], fill=255)
        for line in lines:
            ImageDraw.Draw(big[1]).line([(x * 2, y * 2) for x, y in line], fill=255, width=5, joint="curve")
        shape, ink = (np.asarray(m.resize((CANVAS, CANVAS), Image.LANCZOS), float) / 255 for m in big)
        rows = [y for _, y in outline]
        down = np.clip((np.arange(CANVAS) - min(rows)) / (max(rows) - min(rows)), 0, 1)[:, None, None]
        rgb = (np.array(light) * (1 - down) + np.array(dark) * down) * (1 - ink[..., None]) + np.array((18, 14, 12)) * ink[..., None]
        root = np.dstack([np.broadcast_to(rgb, (CANVAS, CANVAS, 3)), np.maximum(shape, ink) * 255]).astype(np.uint8)
        root = moved(Image.fromarray(root, "RGBA"), w, view, n)
        root.alpha_composite(legs)
        legs = root
    return legs


def together(figure, out, views):
    """The painted legs, and over them the one body picture. The painter sets the feet a little higher or lower than the
    sketch: every step is drawn towards the mean height of its view, so the figure does not hop."""
    w = WALKS[figure]
    for view in views:
        top = body(out, view)
        legs = [painted_legs(w, out, view, n, top) for n in range(STEPS)]
        soles = [sole(p) for p in legs]
        mean = round(float(np.mean(soles)))
        tuck = w["tuck"].get(view, 0)
        if view not in w["tuck"] and view in w.get("ground", {}):   # no measure set by hand: the walk stands where the
            tuck = mean - w["ground"][view]                         # standing picture stands, or the figure sinks and grows
            print(f"{view}: gemalte Sohlen bei {mean}, Stand bei {w['ground'][view]}, Beine {tuck} hoch")
        for n, painted in enumerate(legs):
            off = max(-LEVEL, min(LEVEL, mean - soles[n]))
            img = Image.new("RGBA", (CANVAS, CANVAS))
            img.paste(painted, (0, off - tuck))
            img = mended(img, w, view, n)
            img.alpha_composite(moved(swung(top, w, view, n), w, view, n))
            img.save(out / f"walk_{view}_{n}.png")
    sheet(out, views, lambda v, n: out / f"walk_{v}_{n}.png", "bogen.jpg")


def sheet(out, views, path, name, size=300):
    s = Image.new("RGB", (STEPS * size, len(views) * size), (110, 110, 90))
    for r, view in enumerate(views):
        for n in range(STEPS):
            im = Image.open(path(view, n)).convert("RGBA").crop((130, 110, 970, 950)).resize((size, size), Image.LANCZOS)
            s.paste(im, (n * size, r * size), im)
    s.save(out / name, quality=90)


def main():
    todo, figure, out = sys.argv[1], sys.argv[2], Path(sys.argv[3])
    {"skizzen": sketches, "bilder": together}[todo](figure, out, sys.argv[4:] or VIEWS)


if __name__ == "__main__":
    main()
