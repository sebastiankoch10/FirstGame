"""Movement of a painted four-legged creature from its standing pictures (Blitzechse, 25.12.2026).

Flesh bends where a scorpion turns stiffly: every leg is cut out and swings smoothly from its root (glieder.swung), head
and tail bend smoothly with the body. Nothing is painted anew, so the creature is the same in every picture.

BEASTS[figure][view], all in pixels of the standing picture: "pic", "scale" onto the canvas, "mid": where it stands,
"ahead": one step of the walk, "legs": (phase, near, outline, line from the root to the foot); a near leg lies over the
body, "head" / "tail": (where the bend begins, where it is whole, degrees, shift) for a full bite and a full swing,
"tips": the points of the glass spikes, lightning jumps between them in the attack. If needed "drop": outline of a limb too
many, "squash": (left, right, from, share) a tail toward us made shorter, "tint": outline of a part that was painted in
other colours than the skin.
Called by wesen.py for figures with "limbs": "beast".
"""
import math
import random
from concurrent.futures import ThreadPoolExecutor

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

import glieder as g
import wesen

FINE, PAD, SIDE, STEPS, STANCE = g.FINE, g.PAD, g.SIDE, g.STEPS, g.STANCE
LIFT = 44                                                       # how high a foot is lifted, in picture pixels
BITE = (-0.5, -0.9, -1.0, 0.5, 1.0, 0.85, 0.5, 0.15)            # the head in the eight pictures: back, then forward
LUNGE = (-0.4, -0.9, -1.1, 0.4, 1.4, 1.2, 0.7, 0.25)            # the body in the same pictures
SPARK = (0.0, 0.3, 0.7, 1.0, 1.0, 0.6, 0.2, 0.0)                # the lightning on the spikes

BEASTS = {"blitzechse": {
    "left": {
        "pic": "stand_left_0", "scale": 1.0, "mid": (560, 850), "ahead": (-46, 0),
        "legs": [
            (0.0, True, [(440, 565), (470, 548), (498, 562), (503, 600), (512, 650), (526, 690), (510, 740), (487, 790), (476, 812), (470, 850), (435, 874),
                         (376, 858), (383, 798), (440, 800), (462, 730), (478, 690), (455, 655), (435, 620)], [(470, 570), (495, 690), (430, 850)]),
            (0.5, True, [(600, 560), (620, 540), (650, 533), (675, 560), (684, 610), (672, 660), (662, 685), (684, 740), (696, 760), (700, 860), (685, 904),
                         (600, 902), (583, 880), (600, 846), (640, 830), (640, 780), (604, 738), (590, 698), (590, 640)],
             [(640, 570), (625, 690), (670, 770), (640, 880)]),
            (0.5, False, [(412, 655), (455, 668), (452, 695), (435, 762), (395, 770), (390, 735), (415, 700)], [(430, 665), (430, 700), (410, 760)]),
            (0.0, False, [(510, 692), (565, 697), (594, 740), (550, 810), (505, 824), (474, 812), (490, 776), (530, 775), (540, 750), (512, 732)],
             [(540, 700), (575, 745), (500, 810)])],
        "head": ((420, 560), (330, 540), -10, (-28, 8)), "tail": ((690, 580), (790, 720), 10, (0, 0)),
        "tips": [(417, 405), (517, 302), (542, 356), (632, 306), (720, 381), (735, 468), (750, 536)]},
    "down_left": {
        "pic": "stand_down_left_702", "scale": 1.0, "mid": (540, 715), "ahead": (-36, 24),
        "legs": [
            (0.0, True, [(410, 605), (430, 576), (465, 568), (500, 583), (534, 620), (520, 660), (482, 700), (486, 767), (410, 770), (378, 735), (388, 698),
                         (430, 691), (465, 640), (425, 642), (410, 625)], [(440, 600), (505, 630), (470, 690), (440, 735)]),
            (0.5, True, [(613, 592), (607, 550), (625, 515), (660, 503), (684, 540), (680, 566), (706, 578), (718, 690), (710, 710), (640, 714), (613, 680),
                         (650, 643), (668, 622), (640, 627)], [(645, 530), (660, 610), (700, 610), (680, 690)]),
            (0.5, False, [(350, 636), (412, 640), (408, 670), (350, 654)], [(385, 636), (390, 662)])],
        "head": ((385, 570), (310, 570), -8, (-24, 14)), "tail": ((640, 420), (790, 380), 9, (0, 0)),
        "tips": [(360, 430), (460, 325), (490, 345), (555, 274), (620, 267), (678, 336), (695, 425)]},
    "down": {
        "pic": "stand_down_702", "scale": 1.05, "mid": (525, 725), "ahead": (0, 30), "stay": 0.3,
        "tint": [(250, 440), (450, 440), (440, 480), (412, 545), (400, 575), (300, 700), (250, 700)],
        "legs": [
            (0.0, False, [(398, 550), (425, 543), (440, 570), (462, 572), (460, 630), (438, 640), (438, 690), (442, 747), (390, 759), (338, 747), (348, 710),
                          (395, 675), (372, 630), (385, 590)], [(450, 600), (395, 620), (415, 670), (390, 740)]),
            (0.5, False, [(602, 560), (640, 550), (670, 570), (674, 625), (647, 675), (667, 705), (702, 747), (660, 759), (600, 747), (606, 690), (612, 625),
                          (602, 627)], [(612, 590), (650, 600), (630, 670), (645, 740)]),
            (0.0, False, [(692, 565), (727, 625), (759, 660), (759, 692), (703, 692), (698, 650), (672, 612)], [(685, 575), (720, 635), (735, 680)])],
        "head": ((528, 510), (528, 590), 0, (0, 22)), "tail": ((410, 520), (290, 520), -9, (0, 0)),
        "tips": [(436, 378), (468, 342), (514, 247), (566, 330), (611, 352), (615, 432)]},
    "up_left": {
        "pic": "stand_up_left_702", "scale": 0.95, "mid": (500, 725), "ahead": (-34, -26),
        "legs": [
            (0.0, True, [(300, 460), (320, 441), (348, 453), (352, 500), (362, 565), (335, 592), (287, 625), (300, 670), (270, 694), (250, 675), (260, 615),
                         (325, 545), (305, 500), (292, 480)], [(325, 465), (340, 560), (270, 625), (275, 670)]),
            (0.5, True, [(425, 545), (455, 515), (500, 501), (545, 520), (567, 560), (560, 607), (520, 622), (495, 625), (499, 660), (515, 697), (495, 750),
                         (440, 759), (395, 760), (368, 732), (408, 698), (460, 695), (420, 652), (380, 615), (390, 580)],
             [(500, 560), (400, 610), (495, 700), (410, 740)]),
            (0.0, False, [(640, 652), (708, 700), (702, 724), (640, 727), (583, 712), (588, 680), (640, 668)], [(680, 690), (600, 705)])],
        "head": ((330, 370), (250, 320), 5, (-18, -14)), "tail": ((620, 560), (820, 740), 8, (0, 0)),
        "tips": [(370, 332), (454, 271), (472, 333), (577, 322), (645, 391)]},
    "up": {
        "pic": "stand_up_702", "scale": 0.92, "mid": (520, 725), "ahead": (0, -28),
        "drop": [(682, 526), (764, 640), (760, 690), (692, 684), (668, 612), (676, 570)], "squash": (445, 592, 600, 0.5),
        "legs": [
            (0.0, False, [(450, 470), (415, 460), (375, 478), (348, 520), (355, 600), (388, 660), (386, 683), (345, 698), (343, 722), (385, 744), (440, 737),
                          (434, 690), (427, 620), (425, 575), (445, 587), (440, 520)], [(430, 505), (370, 530), (400, 620), (400, 730)]),
            (0.5, False, [(585, 473), (620, 460), (660, 478), (690, 520), (680, 600), (652, 650), (650, 680), (700, 712), (690, 727), (645, 744), (600, 737),
                          (608, 680), (610, 600), (615, 585), (595, 592), (590, 520)], [(602, 505), (660, 540), (635, 620), (635, 730)])],
        "head": ((518, 330), (518, 240), 0, (0, -14)), "tail": ((515, 620), (510, 760), 10, (0, 0)),
        "tips": [(515, 198), (515, 280), (518, 390)]}}}


class Beast(g.View):
    def __init__(self, figure, folder, view):
        spec = BEASTS[figure][view]

        def small(q):
            return tuple(v * FINE for v in q)
        self.v = dict(spec, scale=spec["scale"] / FINE, mid=small(spec["mid"]), ahead=small(spec["ahead"]))
        self.tips = [small(q) for q in spec["tips"]]
        self.bends = {k: (small(spec[k][0]), small(spec[k][1]), spec[k][2], small(spec[k][3])) for k in ("head", "tail")}
        pic = self.mended(self.wide(folder / f"{spec['pic']}.png"), spec)
        chosen = BEASTS[figure][wesen.FIGURES[figure]["view"]]["pic"]
        if spec["pic"] != chosen:                   # one skin in all views: that of the chosen picture, a little lighter
            gain = np.clip(self.hide(self.wide(folder / f"{chosen}.png")) * 1.12 / self.hide(pic), 0.75, 1.3)
            rgb = pic[..., :3].astype(float)
            pic[..., :3] = np.where(self.violet(rgb)[..., None], rgb * gain, rgb).clip(0, 255).round()
        taken, fill, self.legs = np.zeros(pic.shape[:2], bool), np.zeros(pic.shape[:2], bool), []
        stay, front = np.zeros_like(taken), np.zeros_like(taken)
        for phase, near, outline, line in spec["legs"]:
            outline, line = [small(q) for q in outline], [small(q) for q in line]
            where, t = g.mask(outline) & ~taken & (pic[..., 3] > 0), g.along(line)
            taken |= where
            if not near:                            # its root stays on the body too: nothing opens there
                stay |= where & (t < spec.get("stay", 0.1))
            else:                                   # skin goes on under the thigh, so nothing opens when it swings
                fill |= where & (t < spec.get("under", 0.4))
            leg = g.layer(pic, where)
            if near:
                front |= where
            else:                                   # it goes on a little behind the leg in front of it
                more = ndimage.binary_dilation(where & (pic[..., 3] > 200), iterations=9) & front
                iy, ix = ndimage.distance_transform_edt(~ndimage.binary_erosion(where, iterations=3), return_distances=False, return_indices=True)
                leg[more] = pic[iy[more], ix[more]]
            self.legs.append((phase, near, leg, t))
        if "drop" in spec:
            taken |= g.mask([small(q) for q in spec["drop"]])
        body = g.layer(pic, ~taken | stay)
        parts, _ = ndimage.label(body[..., 3] > 40)
        most = np.bincount(parts.ravel())[1:].argmax() + 1
        sparks = np.zeros_like(taken)               # the small painted lightning beside the spikes stays
        for x, y in self.tips:
            sparks[max(0, int(y + PAD - 45)):int(y + PAD + 60), max(0, int(x + PAD - 45)):int(x + PAD + 45)] = True
        body = g.layer(body, ndimage.binary_dilation(parts == most, iterations=2) | sparks)
        solid = ndimage.binary_erosion(body[..., 3] > 250, iterations=5)
        near_y, near_x = ndimage.distance_transform_edt(~solid, return_distances=False, return_indices=True)
        skin = body[near_y, near_x].astype(float)
        for c in range(3):
            skin[..., c] = ndimage.gaussian_filter(skin[..., c], 5)
        body = body.copy()
        body[fill, :3], body[fill, 3] = (skin[fill][:, :3] * 0.8).astype(np.uint8), pic[fill][:, 3]
        self.body = body

    @staticmethod
    def violet(rgb):
        return (rgb[..., 2] > rgb[..., 1] + 8) & (rgb[..., 0] > rgb[..., 1] + 4)

    @staticmethod
    def hide(a):
        rgb = a[a[..., 3] > 200][:, :3].astype(float)
        return rgb[Beast.violet(rgb)].mean(0)

    @staticmethod
    def mended(pic, spec):
        """What the model painted wrong in one view is put right."""
        pic = pic.copy()
        if "tint" in spec:                          # one skin: light and dark stay, the colour is that of the back
            where = g.mask([tuple(v * FINE for v in q) for q in spec["tint"]]) & (pic[..., 3] > 0)
            rgb = pic[where][:, :3].astype(float)
            light = np.minimum(rgb @ (0.3, 0.59, 0.11), 82)
            pic[where, :3] = np.clip(light[:, None] * np.array((1.13, 0.8, 1.23)), 0, 255)
        if "squash" in spec:
            left, right, top, share = spec["squash"]
            x0, x1, y0 = (round(v * FINE) + PAD for v in (left, right, top))
            part = Image.fromarray(pic[y0:, x0:x1], "RGBA").convert("RGBa")
            tall = round(part.height * share)
            pic[y0:, x0:x1] = 0
            pic[y0:y0 + tall, x0:x1] = np.asarray(part.resize((part.width, tall), Image.LANCZOS).convert("RGBA"))
        return pic

    def bent(self, pic, head, tail, shift):
        """The body with its head bitten forward (or drawn back) and its tail swung, moved by shift."""
        ys, xs = np.mgrid[:SIDE, :SIDE].astype(np.float32)
        px, py = xs - shift[0], ys - shift[1]
        sx, sy = px.copy(), py.copy()
        for _ in range(4):
            dx, dy = np.zeros_like(px), np.zeros_like(py)
            for amount, (a, b, degrees, by) in ((head, self.bends["head"]), (tail, self.bends["tail"])):
                d = np.subtract(b, a)
                t = np.clip(((sx - a[0] - PAD) * d[0] + (sy - a[1] - PAD) * d[1]) / (d @ d), 0, 1)
                w = t * t * (3 - 2 * t) * amount
                c, s = np.cos(np.radians(degrees * w)), np.sin(np.radians(degrees * w))
                x, y = sx - a[0] - PAD, sy - a[1] - PAD
                dx += c * x - s * y - x + by[0] * w
                dy += s * x + c * y - y + by[1] * w
            sx, sy = px - dx, py - dy
        return g.sampled(pic, sy, sx)

    def moved_tip(self, tip, shift):
        return tip[0] + PAD + shift[0], tip[1] + PAD + shift[1]

    def lightning(self, share, shift, seed):
        """Bolts from spike to spike and off into the air, with their glow."""
        rng, big = random.Random(seed), 2
        im = Image.new("L", (SIDE * big, SIDE * big))
        d = ImageDraw.Draw(im)
        tips = [self.moved_tip(q, shift) for q in self.tips]

        def bolt(a, b, wide, rough):
            pts, n = [a], 6
            for i in range(1, n):
                k = i / n
                pts.append((a[0] + (b[0] - a[0]) * k + rng.uniform(-rough, rough), a[1] + (b[1] - a[1]) * k + rng.uniform(-rough, rough)))
            pts.append(b)
            d.line([(x * big, y * big) for x, y in pts], fill=255, width=round(wide * big), joint="curve")
        for a, b in zip(tips, tips[1:]):
            if rng.random() < 0.35 + 0.6 * share:
                bolt(a, b, 1.6 + 1.2 * share, 7)
        for x, y in tips:
            if rng.random() < 0.75 * share:
                turn, far = rng.uniform(-2.6, -0.5), rng.uniform(22, 48) * share
                bolt((x, y), (x + far * math.cos(turn), y + far * math.sin(turn)), 1.3 + share, 5)
        line = np.asarray(im.resize((SIDE, SIDE), Image.LANCZOS)).astype(float) / 255
        glow = np.clip(ndimage.gaussian_filter(line, 4) * 3.2, 0, 1) * 0.6 * share
        out = np.zeros((SIDE, SIDE, 4))
        cover = np.clip(line + glow * (1 - line), 0, 1)
        hot = np.where(cover > 0, line / np.maximum(cover, 1e-6), 0)[..., None]
        out[..., :3] = np.array((120, 190, 255)) * (1 - hot) + np.array((240, 250, 255)) * hot
        out[..., 3] = cover * 255
        return out.round().astype(np.uint8)

    def lit(self, a, share):
        """The glass of the spikes lights up."""
        rgb = a[..., :3].astype(float)
        glass = np.clip((rgb.min(-1) - 95) / 60, 0, 1) * (rgb[..., 2] >= rgb[..., 0] - 4)
        out = a.copy()
        k = (glass * share * 0.6)[..., None]
        out[..., :3] = (rgb * (1 - k) + np.array((214, 240, 255)) * k).round()
        return out

    def pose(self, step=None, body=(0, 0), head=0.0, tail=0.0, spark=0.0, seed=0):
        body, ahead, far, near = (body[0] * FINE, body[1] * FINE), self.v["ahead"], [], []
        for phase, close, leg, t in self.legs:
            fx = fy = 0.0
            if step is not None:
                p = (step + phase) % 1.0
                if p < STANCE:
                    s, up = 1 - 2 * p / STANCE, 0.0
                else:
                    q = (p - STANCE) / (1 - STANCE)
                    s, up = -math.cos(math.pi * q), math.sin(math.pi * q)
                fx, fy = ahead[0] * s, ahead[1] * s - LIFT * FINE * up
            by = (round(body[1]), round(body[0]))
            (near if close else far).append(g.swung(np.roll(leg, by, (0, 1)), np.roll(t, by, (0, 1)), fx - by[1], fy - by[0]))
        shown = self.bent(self.lit(self.body, spark) if spark else self.body, head, tail, body)
        whole = g.over(np.zeros_like(self.body), *far, shown, *near, *([self.lightning(spark, body, seed)] if spark else []))
        return self.placed(whole)


def cut_all(figure, folder):
    """Every picture of the atlas in its order, as wesen.cut_all."""
    with ThreadPoolExecutor(3) as pool:
        views, out = dict(zip(wesen.VIEWS, pool.map(lambda view: Beast(figure, folder, view), wesen.VIEWS))), []
    wave = [math.sin(2 * math.pi * n / STEPS) for n in range(STEPS)]
    for action in wesen.ACTIONS:
        for view, w in views.items():
            ahead = np.array(w.v["ahead"], float)
            if action == "idle":
                pics = [w.pose(None, (0, 2.5 * wave[n]), 0.14 * wave[(n + 2) % STEPS], 0.35 * wave[n]) for n in range(STEPS)]
            elif action == "walk":
                pics = [w.pose(n / STEPS, (0, 5 * wave[2 * n % STEPS]), 0.18 * wave[(2 * n + 2) % STEPS], 0.8 * wave[n]) for n in range(STEPS)]
            elif action == "attack":
                pics = [w.pose(None, tuple(ahead * go), bite, -0.8 * bite, spark, 7 * n + 3) for n, (bite, go, spark) in enumerate(zip(BITE, LUNGE, SPARK))]
            elif action == "hurt":
                pics = [w.pose(None, tuple(-ahead * 0.8 + (0, 4)), -0.8, 0.8)]
            else:
                pics = [g.dropped(w.pose(None, (0, 12), -0.5, 0.5), 0.94), g.dropped(w.pose(None, (0, 26), 0.6, -0.5), 0.82),
                        g.dropped(w.pose(None, (0, 36), 0.9, -0.8), 0.7)]
            out += [(f"{action}_{view}", n, wesen.small(p)) for n, p in enumerate(pics)]
    return out
