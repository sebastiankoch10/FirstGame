"""Movement of a painted creature with many limbs from its standing pictures (Tempelskorpion, 25.12.2026).

The legs of a scorpion are stiff, so nothing is painted anew: every leg, both pincers and every plate of the tail are cut
out of the one standing picture of a view and moved. The creature is the same in every picture, only its limbs move.
A leg stays at its root and swings its claw by stride and lift; a pincer turns round its root; the tail is a chain of
stiff plates that turn one after the other (seen from the front or from behind it gets longer or shorter instead).

LIMBS[figure][view], all in pixels of the standing picture: "pic" (and "tail_pic": the tail as its own piece, where the
body behind it is painted too), "scale" onto the canvas, "mid": where it stands, "ahead": one step of the walk,
"legs" / "claws": (phase or side, outline, line from the root to the claw), "tail": (outline, joints from the root to the
sting), "strike": what the tail does in the eight pictures of the attack (picture 4 hits, FigureBatch.strike_frame).
Called by wesen.py for figures with "limbs": True.
"""
import math
from concurrent.futures import ThreadPoolExecutor

import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage

import wesen

STEPS, LIFT = 8, 30                                 # pictures of a walk; how high a claw is lifted, in picture pixels
STANCE = 0.6                                        # share of the walk a claw stays on the ground
TURN = (-0.5, -0.9, -1.0, -0.8, 1.0, 0.92, 0.55, 0.2)      # the tail in the eight pictures: back, then over the body
LUNGE = (-0.3, -0.7, -0.9, -0.6, 1.0, 1.0, 0.6, 0.25)      # the body in the same pictures
OPEN = (0.4, 0.8, 1.0, 1.0, -0.6, -0.5, -0.2, 0.0)         # the pincers: wide open, then shut

LIMBS = {"tempelskorpion": {
    "down": {
        "pic": "stand_down_702", "scale": 0.8, "mid": (512, 807), "ahead": (0, 34),
        "legs": [
            (0.0, [(140, 425), (355, 425), (432, 500), (412, 597), (345, 533), (300, 540), (240, 600), (140, 615)], [(415, 550), (345, 445), (160, 605)]),
            (0.5, [(412, 597), (345, 533), (325, 533), (300, 560), (240, 620), (200, 880), (235, 890), (300, 690), (345, 620), (410, 665), (420, 610)],
             [(415, 630), (340, 548), (275, 650), (220, 875)]),
            (0.5, [(600, 500), (690, 440), (755, 460), (865, 630), (845, 640), (765, 590), (715, 500), (700, 505), (650, 545), (606, 590)],
             [(608, 550), (695, 455), (855, 628)]),
            (0.0, [(606, 592), (655, 546), (675, 535), (700, 545), (760, 640), (812, 895), (788, 898), (700, 670), (660, 610), (612, 665)],
             [(608, 630), (680, 550), (735, 650), (800, 890)])],
        "claws": [(1, [(285, 700), (375, 670), (440, 700), (437, 748), (400, 752), (432, 900), (450, 968), (390, 965), (280, 880)], (420, 715)),
                  (-1, [(745, 705), (650, 670), (585, 700), (588, 748), (625, 752), (597, 890), (585, 965), (640, 968), (745, 880)], (605, 715))],
        "tail": ([(460, 45), (570, 45), (570, 388), (470, 398)], [(520, 392), (520, 330), (520, 275), (520, 217), (512, 58)]),
        "strike": {"back": 1.12, "hit": -1.1}},
    "up": {
        "pic": "leib_up", "tail_pic": "schwanz", "tail_at": ((512, 700), 0, 0.92), "scale": 0.8, "mid": (512, 838), "ahead": (0, -34),
        "legs": [
            (0.0, [(418, 530), (360, 465), (335, 460), (285, 500), (200, 635), (215, 645), (260, 610), (310, 540), (335, 512), (418, 604)],
             [(420, 560), (345, 475), (210, 635)]),
            (0.5, [(446, 660), (425, 632), (358, 562), (330, 562), (300, 605), (255, 690), (195, 870), (200, 925), (235, 880), (300, 705), (340, 640), (395, 692), (447, 704)],
             [(440, 680), (350, 575), (280, 700), (205, 915)]),
            (0.5, [(606, 550), (690, 480), (720, 485), (752, 530), (822, 640), (800, 645), (760, 612), (720, 560), (695, 537), (606, 620)],
             [(610, 590), (697, 490), (812, 635)]),
            (0.0, [(588, 650), (650, 593), (690, 590), (752, 690), (827, 900), (818, 927), (780, 870), (700, 712), (665, 650), (620, 700), (578, 704)],
             [(590, 680), (672, 598), (730, 700), (817, 918)])],
        "claws": [(-1, [(265, 460), (268, 380), (350, 300), (430, 295), (447, 350), (430, 422), (402, 430), (445, 490), (425, 532), (390, 480), (355, 460)], (435, 505)),
                  (1, [(580, 300), (640, 300), (748, 380), (750, 465), (680, 472), (640, 512), (608, 547), (598, 500), (622, 440), (590, 422), (576, 370)], (615, 520))],
        "strike": {"back": 0.72, "hit": 1.5}},
    "left": {
        "pic": "stand_left_950", "scale": 0.8, "mid": (560, 930), "ahead": (-42, 0),
        "legs": [
            (0.0, [(372, 622), (415, 612), (446, 620), (446, 655), (412, 702), (382, 752), (310, 780), (300, 765), (345, 730), (366, 680)],
             [(425, 630), (395, 690), (365, 745), (315, 772)]),
            (0.5, [(480, 640), (522, 640), (522, 770), (497, 900), (514, 1012), (495, 1010), (460, 960), (455, 900), (461, 760)],
             [(500, 650), (490, 770), (478, 900), (505, 1005)]),
            (0.0, [(600, 615), (640, 625), (660, 740), (662, 800), (640, 838), (622, 800), (608, 742)], [(613, 630), (625, 735), (638, 825)]),
            (0.5, [(695, 615), (727, 625), (767, 725), (784, 870), (794, 960), (780, 970), (748, 920), (743, 870), (713, 745)],
             [(705, 625), (740, 740), (765, 880), (784, 960)])],
        "claws": [(-1, [(85, 650), (200, 640), (245, 595), (290, 576), (330, 578), (354, 610), (350, 665), (300, 715), (240, 727), (85, 680)], (335, 625)),
                  (1, [(40, 642), (45, 560), (145, 458), (240, 416), (262, 418), (262, 490), (205, 522), (112, 594), (65, 642)], (255, 455))],
        "tail": ([(735, 440), (815, 440), (825, 45), (950, 45), (960, 510), (735, 618)],
                 [(745, 530), (800, 505), (855, 465), (893, 415), (900, 355), (895, 285), (885, 217), (858, 60)]),
        "strike": {"turn_back": 12, "turn": -128, "hit": 1.3}},
    "down_left": {
        "pic": "stand_down_left_0", "scale": 1.0, "mid": (540, 840), "ahead": (-24, 18),
        "legs": [
            (0.0, [(440, 624), (485, 620), (487, 660), (462, 700), (402, 757), (345, 797), (340, 788), (375, 740), (422, 680)],
             [(465, 635), (445, 685), (390, 750), (348, 788)]),
            (0.5, [(570, 612), (607, 615), (624, 700), (617, 740), (577, 850), (530, 907), (525, 895), (550, 840), (570, 735), (578, 700)],
             [(588, 630), (600, 715), (565, 830), (533, 898)]),
            (0.0, [(640, 588), (695, 568), (738, 590), (762, 640), (792, 740), (838, 775), (827, 787), (778, 755), (728, 660), (700, 622), (645, 634)],
             [(650, 610), (700, 580), (830, 775)])],
        "claws": [(-1, [(260, 720), (340, 640), (385, 610), (410, 622), (412, 670), (330, 732), (262, 732)], (402, 640)),
                  (1, [(188, 640), (203, 585), (265, 536), (290, 538), (290, 592), (272, 612), (252, 677), (240, 717), (225, 714)], (285, 565))],
        "tail": ([(655, 410), (700, 385), (745, 250), (840, 200), (840, 290), (770, 405), (690, 510)],
                 [(675, 460), (705, 425), (738, 385), (760, 350), (775, 325), (830, 210)]),
        "strike": {"turn_back": 14, "turn": -150, "hit": 1.3}},
    "up_left": {
        "pic": "leib_up_left", "tail_pic": "schwanz", "tail_at": ((497, 575), -10, 1.0), "scale": 0.86, "mid": (440, 765), "ahead": (-24, -18),
        "legs": [
            (0.0, [(370, 577), (300, 543), (255, 533), (228, 560), (220, 600), (220, 700), (200, 770), (210, 780), (247, 745), (252, 640), (268, 602), (302, 604), (306, 578), (322, 563)],
             [(335, 565), (250, 550), (240, 690), (208, 770)]),
            (0.5, [(442, 642), (430, 598), (330, 560), (303, 583), (300, 620), (308, 700), (368, 870), (410, 912), (424, 900), (377, 760), (357, 690), (342, 620), (400, 644)],
             [(430, 620), (325, 580), (335, 700), (415, 900)]),
            (0.5, [(495, 425), (500, 380), (512, 338), (540, 325), (585, 333), (702, 355), (697, 377), (660, 392), (585, 377), (545, 372), (522, 425)],
             [(503, 420), (520, 335), (692, 365)]),
            (0.0, [(558, 548), (553, 480), (563, 410), (600, 410), (667, 440), (867, 555), (850, 567), (770, 542), (660, 492), (595, 467), (590, 525)],
             [(568, 540), (580, 420), (860, 560)])],
        "claws": [(-1, [(148, 540), (148, 440), (173, 368), (235, 362), (282, 430), (267, 460), (307, 470), (377, 540), (370, 567), (330, 550), (252, 507), (200, 542)], (365, 550)),
                  (1, [(348, 250), (400, 233), (530, 258), (537, 310), (502, 337), (491, 337), (499, 422), (455, 407), (443, 340), (410, 352), (355, 302)], (475, 405))],
        "strike": {"back": 0.72, "hit": 1.3, "turn_back": 6, "turn": -38}}}}
FINE = 0.5                                          # worked at half the size of the standing picture, twice as fine as the game
PAD = 130                                           # room round the standing picture for what swings out of it
SIDE = round(wesen.CANVAS * FINE) + 2 * PAD


def at_size(spec):
    """The measures of a view at the size it is worked at: every place and length, no angle and no share."""
    def small(q):
        return tuple(v * FINE for v in q)
    out = dict(spec, mid=small(spec["mid"]), ahead=small(spec["ahead"]), scale=spec["scale"] / FINE)
    out["legs"] = [(phase, [small(q) for q in outline], [small(q) for q in line]) for phase, outline, line in spec["legs"]]
    out["claws"] = [(side, [small(q) for q in outline], small(root)) for side, outline, root in spec["claws"]]
    if "tail" in spec:
        out["tail"] = tuple([small(q) for q in part] for part in spec["tail"])
    else:
        out["tail_at"] = (small(spec["tail_at"][0]),) + tuple(spec["tail_at"][1:])
    return out


def mask(outline):
    m = Image.new("L", (SIDE, SIDE))
    ImageDraw.Draw(m).polygon([(x + PAD, y + PAD) for x, y in outline], fill=255)
    return np.asarray(m) > 0


def layer(pic, where):
    out = pic.copy()
    out[..., 3] = np.where(where, pic[..., 3], 0)
    return out


def along(line):
    """How far along the line from the root (0) to the claw (1) every pixel lies."""
    ys, xs = np.mgrid[:SIDE, :SIDE].astype(np.float32)
    pts = np.array(line, float) + PAD
    parts = np.hypot(*(pts[1:] - pts[:-1]).T)
    best, at = np.full(xs.shape, 1e9, np.float32), np.zeros(xs.shape, np.float32)
    for i, size in enumerate(parts):
        a, d = pts[i], (pts[i + 1] - pts[i]) / size
        t = np.clip((xs - a[0]) * d[0] + (ys - a[1]) * d[1], 0, size)
        far = np.hypot(xs - a[0] - t * d[0], ys - a[1] - t * d[1])
        near = far < best
        best[near], at[near] = far[near], (parts[:i].sum() + t[near]) / parts.sum()
    return ndimage.gaussian_filter(at, 3)


def box_of(pic, room):
    ys, xs = np.nonzero(pic[..., 3])
    size = pic.shape[0]
    return slice(max(0, ys.min() - room), min(size, ys.max() + room)), slice(max(0, xs.min() - room), min(size, xs.max() + room))


def sampled(pic, ys, xs):
    """Picture values at these places, colours weighted with their cover so no dark or grey rim appears."""
    a = pic.astype(np.float32)
    a[..., :3] *= a[..., 3:] / 255
    out = np.stack([ndimage.map_coordinates(a[..., c], (ys, xs), order=1) for c in range(4)], -1)
    out[..., :3] /= np.maximum(out[..., 3:], 1) / 255
    return out.clip(0, 255).round().astype(np.uint8)


def swung(pic, t, dx, dy):
    """A leg whose claw goes by (dx, dy) while its root stays."""
    out, box = np.zeros_like(pic), box_of(pic, 36)
    ys, xs = np.mgrid[box].astype(np.float32)
    part, share = pic[box], t[box] ** 1.2
    lx, ly = xs - box[1].start, ys - box[0].start
    sx, sy = lx, ly
    for _ in range(3):
        s = ndimage.map_coordinates(share, (sy, sx), order=1, mode="nearest")
        sx, sy = lx - dx * s, ly - dy * s
    out[box] = sampled(part, sy, sx)
    return out


def turned(pic, root, degrees, shift=(0, 0), size=(1.0, 1.0)):
    """A stiff piece turned round its root (counted clockwise as seen), made longer, then moved."""
    c, s = math.cos(math.radians(degrees)), math.sin(math.radians(degrees))
    x0, y0 = root[0] + PAD, root[1] + PAD
    x1, y1 = x0 + shift[0], y0 + shift[1]
    if min(abs(size[0]), abs(size[1])) < 0.05:
        return np.zeros_like(pic)
    grid = (c / size[0], s / size[0], x0 - (c * x1 + s * y1) / size[0], -s / size[1], c / size[1], y0 - (-s * x1 + c * y1) / size[1])
    im = Image.fromarray(pic, "RGBA").convert("RGBa")
    return np.asarray(im.transform(im.size, Image.AFFINE, grid, Image.BICUBIC).convert("RGBA"))


def over(under, *layers):
    im = Image.fromarray(under, "RGBA")
    for one in layers:
        im.alpha_composite(Image.fromarray(one, "RGBA"))
    return np.asarray(im)


class View:
    def __init__(self, figure, folder, view):
        self.v = v = at_size(LIMBS[figure][view])
        chosen = self.skin(self.wide(folder / "stand_down_left_0.png"))
        pic = self.like(self.wide(folder / f"{v['pic']}.png"), chosen)
        taken = np.zeros(pic.shape[:2], bool)
        self.legs, self.claws, self.tail = [], [], None
        keep = np.zeros_like(taken)                 # the roots stay on the body too: nothing opens there
        for phase, outline, line in v["legs"]:
            where, t = mask(outline) & ~taken, along(line)
            taken |= where
            keep |= where & (t < 0.13)
            self.legs.append((phase, layer(pic, where), t))
        for side, outline, root in v["claws"]:
            where = mask(outline) & ~taken
            taken |= where
            ys, xs = np.mgrid[:pic.shape[0], :pic.shape[1]]
            keep |= where & (np.hypot(xs - root[0] - PAD, ys - root[1] - PAD) < 13)
            self.claws.append((side, layer(pic, where), root))
        if "tail" in v:
            outline, joints = v["tail"]
            where = mask(outline) & ~taken
            taken |= where
            tail = layer(pic, where)
            ys, xs = np.mgrid[:pic.shape[0], :pic.shape[1]]
            keep |= where & (np.hypot(xs - joints[0][0] - PAD, ys - joints[0][1] - PAD) < 15)
        else:
            spec = at_size(LIMBS[figure]["down"])["tail"]
            source = self.like(View.wide(folder / f"{v['tail_pic']}.png"), chosen)
            at, degrees, size = v["tail_at"]
            root = spec[1][0]
            tail = turned(layer(source, mask(spec[0])), root, -degrees, (at[0] - root[0], at[1] - root[1]), (size, size))
            c, s = math.cos(math.radians(-degrees)), math.sin(math.radians(-degrees))
            joints = [(at[0] + size * (c * (x - root[0]) - s * (y - root[1])), at[1] + size * (s * (x - root[0]) + c * (y - root[1]))) for x, y in spec[1]]
        self.joints, self.plates = joints, self.cut_tail(tail, joints)
        parts, _ = ndimage.label((pic[..., 3] > 40) & (~taken | keep))      # crumbs beside the outlines of the limbs go
        most = np.bincount(parts.ravel())[1:].argmax() + 1
        self.body = layer(pic, ndimage.binary_dilation(parts == most, iterations=2) & (~taken | keep))

    @staticmethod
    def wide(path):
        a = np.asarray(wesen.plain(path)) if path.stem not in ("schwanz",) and not path.stem.startswith("leib") else np.asarray(Image.open(path).convert("RGBA"))
        size = round(wesen.CANVAS * FINE)
        a = np.asarray(Image.fromarray(a, "RGBA").convert("RGBa").resize((size, size), Image.LANCZOS).convert("RGBA"))
        return np.pad(a, ((PAD, PAD), (PAD, PAD), (0, 0)))

    @staticmethod
    def skin(a):
        """The mean colour of the creature without its glowing sting."""
        rgb = a[a[..., 3] > 200][:, :3].astype(float)
        return rgb[rgb[:, 1] < rgb[:, 0]].mean(0)

    @staticmethod
    def like(a, colour):
        """The views were painted one by one, some redder and some lighter: drawn to the colour of the chosen picture,
        a little lighter than that because it is dark on the ground of the city."""
        gain = np.clip(colour * 1.1 / View.skin(a), 0.8, 1.25)
        out = a.astype(float)
        brown = (out[..., 1] < out[..., 0])[..., None]
        out[..., :3] = np.where(brown, out[..., :3] * gain, out[..., :3])
        return out.clip(0, 255).round().astype(np.uint8)

    @staticmethod
    def cut_tail(tail, joints):
        """The tail in stiff plates from joint to joint; each reaches a little under the next one."""
        ys, xs = np.mgrid[:tail.shape[0], :tail.shape[1]]
        plates, count = [], len(joints) - 1
        for i in range(count):
            where = np.ones(tail.shape[:2], bool)
            for j, sign, reach in ((i, 1, 4), (i + 1, -1, 4)):
                if j == 0 or j == count:
                    continue
                a, b, c = (np.array(joints[q], float) for q in (j - 1, j, j + 1))
                d = (b - a) / np.linalg.norm(b - a) + (c - b) / np.linalg.norm(c - b)
                d /= np.linalg.norm(d)
                where &= sign * ((xs - b[0] - PAD) * d[0] + (ys - b[1] - PAD) * d[1]) > -reach
            plates.append(layer(tail, where))
        return plates

    def tail_at(self, degrees, longer=1.0, shift=(0, 0)):
        """The tail turned by degrees at its end, each joint its share, and longer or shorter (below 0: toward us)."""
        out, count = [], len(self.plates)
        wide = longer if self.v["ahead"][0] and "tail" in self.v else 1.0       # seen from the side it stretches whole
        x, y = self.joints[0][0] + shift[0], self.joints[0][1] + shift[1]
        for i, plate in enumerate(self.plates):
            a, b = self.joints[i], self.joints[i + 1]
            angle = degrees * ((i + 1) / count) ** (0.62 if abs(degrees) > 60 else 1)     # a blow swings from the root
            out.append(turned(plate, a, angle, (x - a[0], y - a[1]), (wide, longer)))
            c, s = math.cos(math.radians(angle)), math.sin(math.radians(angle))
            dx, dy = (b[0] - a[0]) * wide, (b[1] - a[1]) * longer
            x, y = x + c * dx - s * dy, y + s * dx + c * dy
        return out

    def pose(self, step=None, body=(0, 0), claws=0.0, tail=0.0, longer=1.0):
        """One picture. step: place in the walk 0..1, None stands; body: moved with its limbs while the claws of the
        legs stay on the ground; claws: degrees the pincers open; tail: degrees at the sting."""
        layers, ahead, body = [], self.v["ahead"], (body[0] * FINE, body[1] * FINE)
        for phase, leg, t in self.legs:
            fx = fy = 0.0
            if step is not None:
                p = (step + phase) % 1.0
                if p < STANCE:
                    s, up = 1 - 2 * p / STANCE, 0.0
                else:
                    q = (p - STANCE) / (1 - STANCE)
                    s, up = -math.cos(math.pi * q), math.sin(math.pi * q)
                fx, fy = ahead[0] * s, ahead[1] * s - LIFT * FINE * up
            leg = np.roll(leg, (round(body[1]), round(body[0])), (0, 1))
            layers.append(swung(leg, np.roll(t, (round(body[1]), round(body[0])), (0, 1)), fx - round(body[0]), fy - round(body[1])))
        moved = np.roll(self.body, (round(body[1]), round(body[0])), (0, 1))
        pincers = [turned(claw, root, side * claws, body) for side, claw, root in self.claws]
        behind = self.v["ahead"][1] > 0 and longer > 0 and self.v["ahead"][0] == 0      # seen from the front the tail is behind
        plates = self.tail_at(tail, longer, body)
        whole = over(np.zeros_like(self.body), *(plates if behind else []), *layers, *([] if behind else plates[:1]), moved, *pincers,
                     *([] if behind else plates if "tail_pic" in self.v else plates[1:]))
        return self.placed(whole)

    def placed(self, a):
        """On the canvas, at its size, its place on the ground at (CANVAS / 2, FEET)."""
        k, (mx, my) = self.v["scale"], self.v["mid"]
        im, size = Image.fromarray(a, "RGBA").convert("RGBa"), wesen.CANVAS
        x, y = mx + PAD - size / 2 / k, my + PAD - wesen.FEET / k
        return np.asarray(im.transform((size, size), Image.AFFINE, (1 / k, 0, x, 0, 1 / k, y), Image.BICUBIC).convert("RGBA"))


def dropped(a, share):
    """Dying: it sinks onto its belly (the picture gets lower from the ground up)."""
    im, size = Image.fromarray(a, "RGBA").convert("RGBa"), wesen.CANVAS
    return np.asarray(im.transform((size, size), Image.AFFINE, (1, 0, 0, 0, 1 / share, wesen.FEET * (1 - 1 / share)), Image.BICUBIC).convert("RGBA"))


def cut_all(figure, folder):
    """Every picture of the atlas in its order, as wesen.cut_all."""
    with ThreadPoolExecutor(3) as pool:
        views, out = dict(zip(wesen.VIEWS, pool.map(lambda view: View(figure, folder, view), wesen.VIEWS))), []
    wave = [math.sin(2 * math.pi * n / STEPS) for n in range(STEPS)]
    for action in wesen.ACTIONS:
        for view, w in views.items():
            hit, ahead = w.v["strike"], np.array(w.v["ahead"], float)
            if action == "idle":
                pics = [w.pose(None, (0, 2 * wave[n]), 2 * wave[(n + 2) % STEPS], 5 * wave[(n + 6) % STEPS], 1 + 0.02 * wave[n]) for n in range(STEPS)]
            elif action == "walk":
                pics = [w.pose(n / STEPS, (0, 3 * wave[2 * n % STEPS]), 3 * wave[n], 7 * wave[(n + 3) % STEPS]) for n in range(STEPS)]
            elif action == "attack":
                pics = []
                for turn, go, wide in zip(TURN, LUNGE, OPEN):
                    if turn < 0:
                        degrees, longer = hit.get("turn_back", 0) * -turn, 1 + (hit.get("back", 1) - 1) * -turn
                    else:                           # it does not shrink through nothing: long until it has whipped over
                        degrees, longer = hit.get("turn", 0) * turn, hit.get("hit", 1) if turn > 0.5 else 1.0
                        longer = 1 + (longer - 1) * turn if longer > 0 else longer
                    pics.append(w.pose(None, tuple(ahead * go), 9 * wide, degrees, longer))
            elif action == "hurt":
                pics = [w.pose(None, tuple(-ahead * 0.7 + (0, 4)), 12, 14, 0.94)]
            else:
                pics = [dropped(w.pose(None, (0, 14), 10, 16, 0.92), 0.94), dropped(w.pose(None, (0, 30), 18, 34, 0.8), 0.84),
                        dropped(w.pose(None, (0, 40), 24, 50, 0.7), 0.72)]
            out += [(f"{action}_{view}", n, wesen.small(p)) for n, p in enumerate(pics)]
    return out
