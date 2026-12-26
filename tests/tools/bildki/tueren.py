"""Movement of the three living doors, the guardians of minute 5, 15 and 25 (26.12.2026). They are blocks of stone, so nothing
bends: a door walks like a heavy wardrobe that is rocked from one foot to the other, it leans and is pressed together as a
whole, and its stone arms turn stiffly in their shoulders. When it strikes, the door bursts open.

Started with the Python of the image AI like bossfiguren.py, with the same words behind it (blatt, umriss):

    tueren.py tuer1 C:/BildKI/bilder/tueren [blatt [ansichten]|umriss]

DOORS[door]["views"][view], all in pixels of the standing picture ("pic", only for the outlines): "body": the same
picture painted without the stone arms, "patches": [(picture, outline)] what is better in another one, "open":
(picture, outline) the door burst open and the place where that is taken, "solid": in here it is all stone, "away":
painted ground that goes, "dark": where the ground shows through a gap, black is behind it, "pockets": in here the
ground between claws goes too, "tone": the colours times this, for the model paints the backs lighter, "mid" and
"ground": where it stands, "feet": the outer edges of its feet, round which it rocks, "rock": how far, "lean": degrees
clockwise when it draws back and when it strikes, "ahead": how far it lunges, "arms": stone_arm(...), the left one in
the picture first.
"""
import math
import sys
import zlib
from pathlib import Path

import numpy as np
import torch
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bossfiguren as boss  # noqa: E402
from bossfiguren import ON, PAD, SIDE, STEPS, lay, mask, over, sampled, smooth  # noqa: E402

#          drawn back ...              then down
ARMS = (0.3, 0.75, 1.0, 1.06, -0.8, -1.0, -0.7, -0.2)
LEAN = (0.2, 0.6, 1.0, 1.0, -0.8, -1.0, -0.5, -0.1)
TALL = (0.97, 1.02, 1.04, 1.05, 0.95, 0.92, 0.97, 1.0)
AHEAD = (-0.1, -0.3, -0.4, -0.4, 0.8, 1.0, 0.7, 0.3)
FIRE = (0.3, 0.7, 1.0, 1.0, 1.0, 0.7, 0.4, 0.2)
BLOW = (4, 5, 6)
FADE = 45
WIDE = (1, 2, 3, 4, 5, 6)                           # the pictures in which the door stands open


def stone_arm(pic, whole, root, tip, where, up, down, long=1.18, on=None, rest=0, size=1.0, struck=None, shoulder=0, flip=False):
    """pic: where it is painted alone, whole: the outline round it there, on: where its root sits on the door, if that is another place, rest: degrees clockwise it is turned while it hangs, size: made bigger or smaller, struck: where the root sits when the
    arm strikes toward us in front of the door ("back": it stays behind it), shoulder: half as wide as the arm there, it gets a round
    shoulder instead of growing out of the stone, flip: the mirrored arm, on, struck and all that turns counts after
    that, up / down: degrees clockwise when it is raised and
    when it has struck, long: how much bigger the fist comes at us then. An arm in front of the door
    grows out of its stone: it fades above the root."""
    if flip:
        root, tip = (1023 - root[0], root[1]), (1023 - tip[0], tip[1])
    return {"pic": pic, "flip": flip, "outline": whole, "root": root, "tip": tip, "where": where, "turn": (up, down), "long": long, "on": on or root, "rest": rest, "size": size, "struck": struck or on or root, "shoulder": shoulder}


LEFT, RIGHT = boss.LEFT_HALF, boss.RIGHT_HALF

GROUND = [[(411, 880), (611, 880), (611, 926), (662, 926), (676, 962), (676, 1010), (354, 1010), (354, 962), (371, 926), (411, 926)],
          [(150, 925), (207, 925), (203, 962), (203, 1010), (150, 1010)], [(814, 925), (870, 925), (870, 1010), (818, 1010), (818, 962)], [(150, 962), (870, 962), (870, 1010), (150, 1010)]]

LEAF = [(266, 100), (733, 100), (733, 417), (752, 425), (759, 436), (756, 449), (733, 454), (733, 835), (266, 835), (266, 453), (256, 451), (250, 440), (254, 430), (266, 421)]
SIDEWAYS = [(0, 0), (598, 0), (598, 1024), (388, 1024), (388, 556), (372, 556), (330, 610), (330, 1024), (0, 1024)]
THORNY = [(741, 100), (741, 300), (760, 350), (760, 480), (725, 500), (650, 600), (540, 700), (540, 860), (940, 860), (940, 100)]

DOORS = {"tuer1": {"atlas": "door_first", "height": 360, "tall": 900, "fire": (0.25, 1.0, 0.86), "views": {
    "down": {"body": "tuer1_koerper_down_901", "open": ("tuer1_offen_down_901", [(285, 0), (735, 0), (735, 850), (285, 850)]),
             "mid": 506, "ground": 940, "feet": (205, 810), "rock": 4.5, "lean": (0, 0), "ahead": (0, 44), "arms": [
        stone_arm("tuer1_arme_down_911", [(80, 150), (400, 150), (400, 480), (330, 540), (285, 560), (278, 618), (230, 662), (240, 740), (80, 740)],
                  (305, 240), (215, 600), "back", 128, -24, 1.26, on=(305, 272), struck=(290, 300), shoulder=58),
        stone_arm("tuer1_arme_down_911", [(680, 120), (940, 120), (940, 760), (750, 760), (775, 655), (738, 622), (735, 420), (680, 380)],
                  (820, 215), (810, 600), "back", -122, 37, 1.26, on=(728, 268), rest=-17, struck=(732, 300), shoulder=60)]},
    "down_left": {"body": "tuer1_koerper_down_left_902", "solid": [(626, 120), (765, 120), (765, 800), (600, 812), (606, 720), (626, 590)], "open": ("tuer1_frei_down_left_902", [(0, 0), (612, 0), (612, 600), (606, 600), (600, 820), (545, 835), (545, 1024), (0, 1024)]),
                  "mid": 500, "ground": 925, "feet": (195, 785), "rock": 4, "lean": (4, -5), "ahead": (-36, 26), "arms": [
        stone_arm("tuer1_arme_down_left_911", LEFT, (315, 235), (200, 600), "back", 122, 10, 1.25, on=(302, 272), struck="back"),
        stone_arm("tuer1_arme_down_left_911", [(640, 100), (960, 100), (960, 720), (812, 720), (803, 668), (752, 682), (719, 689), (672, 677), (648, 650), (630, 600)],
                  (820, 215), (720, 620), "front", -120, 34, 1.36, on=(715, 240), rest=-9)]},
    "left": {"body": "tuer1_mauer_roh", "dark": [(300, 215), (318, 180), (420, 200), (436, 795), (402, 797), (388, 780), (330, 400)], "open": ("tuer1_offen_left_901", [(0, 0), (550, 0), (550, 1024), (0, 1024)]),
             "mid": 575, "ground": 930, "feet": (335, 812), "rock": 2.5, "lean": (7, -8), "ahead": (-46, 0), "arms": [
        stone_arm("tuer1_arme_left_911", [(350, 80), (760, 80), (760, 900), (350, 900)], (505, 230), (505, 810), "front", 130, 44, 1.3, on=(655, 285), size=0.72)]},
    "up_left": {"body": "tuer1_koerper_up_left_902", "solid": [(256, 126), (340, 96), (440, 112), (560, 130), (650, 132), (680, 114), (770, 135), (770, 225), (752, 300), (756, 790), (800, 800), (800, 850), (825, 885), (745, 908), (560, 870), (560, 826), (470, 834), (463, 884), (508, 902), (508, 940), (396, 958), (240, 905), (258, 866), (256, 810)], "mid": 540, "ground": 925, "feet": (240, 835), "rock": 4, "lean": (4, -5), "ahead": (-30, -22), "arms": [
        stone_arm("tuer1_arme_up_left_911", LEFT, (297, 235), (205, 650), "front", 112, -8, 1.0, on=(312, 250)),
        stone_arm("tuer1_arme_up_left_911", [(684, 90), (900, 90), (900, 740), (750, 740), (745, 520), (700, 360), (696, 225), (684, 210)], (740, 220), (815, 640), "back", -118, 8, 1.0, on=(735, 252))]},
    "up": {"body": "tuer1_koerper_up_901", "away": GROUND, "mid": 508, "ground": 940, "feet": (205, 812), "rock": 4.5, "lean": (0, 0), "ahead": (0, -34), "arms": [
        stone_arm("tuer1_arme_up_911", LEFT, (305, 215), (200, 620), "back", 128, -10, 1.0, on=(305, 275)),
        stone_arm("tuer1_arme_up_911", [(690, 110), (940, 110), (940, 860), (775, 860), (780, 690), (762, 640), (740, 560), (740, 400), (725, 300), (690, 270)],
                  (820, 215), (810, 640), "back", -122, 10, 1.0, on=(728, 278), rest=-17)]}}},
    "tuer2": {"atlas": "door_second", "height": 400, "tall": 900, "fire": (0.8, 0.25, 1.0), "glow": "violet", "views": {
    "down": {"body": "tuer2_koerper_down_901", "patches": [("tuer2_down", [(272, 0), (736, 0), (736, 1024), (272, 1024)])],
             "open": ("tuer2_offen_down_901", [(272, 0), (736, 0), (736, 1024), (272, 1024)]),
             "mid": 508, "ground": 942, "feet": (215, 800), "rock": 4.5, "lean": (0, 0), "ahead": (0, 44), "arms": [
        stone_arm("tuer2_arme_down_911", LEFT, (288, 276), (215, 600), "back", 128, -30, 1.34, struck=(290, 296), shoulder=57),
        stone_arm("tuer2_arme_down_911", LEFT, (288, 276), (215, 600), "back", -128, 30, 1.34, on=(722, 276), struck=(720, 296), shoulder=57, flip=True)]},
    "down_left": {"tone": (0.94, 0.90, 0.86), "pockets": [(0, 540), (264, 540), (264, 900), (0, 900)], "body": "tuer2_koerper_down_left_901", "patches": [("tuer2_down_left_701", [(262, 0), (686, 0), (686, 590), (728, 590), (728, 728), (686, 728), (686, 1024), (262, 1024)])],
                  "open": ("tuer2_offen_down_left_902", [(262, 0), (668, 0), (668, 590), (722, 590), (722, 728), (668, 728), (668, 1024), (0, 1024), (0, 700), (150, 700), (160, 678), (200, 668), (235, 655), (262, 606)]),
                  "away": [[(775, 820), (1024, 820), (1024, 1000), (780, 1000), (772, 935), (772, 880)]],
                  "mid": 485, "ground": 930, "feet": (200, 768), "rock": 4, "lean": (4, -5), "ahead": (-36, 26), "arms": [
        stone_arm("tuer2_arme_down_left_911", LEFT, (318, 262), (215, 600), "back", 122, 10, 1.25, struck="back"),
        stone_arm("tuer2_arme_down_left_911", RIGHT, (819, 240), (735, 730), "front", -112, 42, 1.36, on=(716, 262), rest=-19, size=0.78, shoulder=73)]},
    "left": {"tone": (0.855, 0.81, 0.78), "pockets": [(0, 250), (265, 250), (265, 760), (0, 760)], "body": "tuer2_koerper_left_901", "patches": [("tuer2_left_701", [(0, 0), (606, 0), (606, 1024), (0, 1024)])],
             "open": ("tuer2_offen_left_901", [(0, 0), (606, 0), (606, 1024), (0, 1024)]),
             "mid": 630, "ground": 935, "feet": (440, 830), "rock": 2.5, "lean": (7, -8), "ahead": (-46, 0), "arms": [
        stone_arm("tuer2_arme_left_911", [(350, 215), (700, 215), (700, 900), (350, 900)], (512, 305), (515, 800), "front", 130, 44, 1.3, on=(688, 282), size=0.76, shoulder=109)]},
    "up_left": {"tone": (0.87, 0.835, 0.82), "body": "tuer2_koerper_up_left_901", "away": [[(0, 790), (262, 790), (262, 868), (250, 882), (250, 1024), (0, 1024)],
                                                             [(449, 842), (540, 832), (540, 890), (640, 907), (735, 922), (850, 910), (850, 1024), (522, 1024), (518, 945), (505, 893), (449, 878)]],
                "mid": 540, "ground": 930, "feet": (255, 830), "rock": 4, "lean": (4, -5), "ahead": (-30, -22), "arms": [
        stone_arm("tuer2_arme_up_left_911", LEFT, (292, 274), (260, 640), "front", 108, -8, 1.0, on=(312, 268), rest=11, size=1.05, shoulder=53),
        stone_arm("tuer2_arme_up_left_911", RIGHT, (778, 275), (825, 620), "back", -118, 8, 1.0, on=(736, 275), rest=-6, size=1.05)]},
    "up": {"tone": (0.92, 0.89, 0.87), "body": "tuer2_koerper_up_901", "mid": 508, "ground": 935, "feet": (215, 803), "rock": 4.5, "lean": (0, 0), "ahead": (0, -34), "arms": [
        stone_arm("tuer2_arme_up_911", LEFT, (268, 288), (190, 680), "back", 128, -10, 1.0, on=(300, 275), rest=3),
        stone_arm("tuer2_arme_up_911", RIGHT, (757, 295), (828, 690), "back", -128, 10, 1.0, on=(722, 275), rest=-4)]}}},
    "tuer3": {"atlas": "door_third", "height": 450, "tall": 900, "fire": (1.0, 0.55, 0.15), "glow": "orange", "views": {
    "down": {"tone": (1.16, 1.16, 1.16), "body": "tuer3_koerper_down_901", "patches": [("tuer3_down", LEAF)], "open": ("tuer3_offen_down_901", LEAF),
             "mid": 507, "ground": 945, "feet": (208, 805), "rock": 4.5, "lean": (0, 0), "ahead": (0, 44), "arms": [
        stone_arm("tuer3_arme_down_911", THORNY, (820, 235), (650, 780), "back", 131, -24, 1.34, on=(312, 290), rest=28, size=0.74, struck=(290, 300), shoulder=67, flip=True),
        stone_arm("tuer3_arme_down_911", THORNY, (820, 235), (650, 780), "back", -131, 24, 1.34, on=(700, 290), rest=-28, size=0.74, struck=(712, 300), shoulder=67)]},
    "down_left": {"tone": (1.16, 1.16, 1.16), "body": "tuer3_koerper_down_left_901", "patches": [("tuer3_down_left_701", [(264, 140), (658, 140), (658, 840), (264, 840), (264, 458), (238, 448), (233, 436), (240, 425), (264, 408)])],
                  "open": ("tuer3_offen_down_left_901", [(150, 140), (658, 140), (658, 840), (150, 840)]),
                  "mid": 480, "ground": 935, "feet": (190, 770), "rock": 4, "lean": (4, -5), "ahead": (-36, 26), "arms": [
        stone_arm("tuer3_arme_down_left_911", LEFT, (318, 268), (220, 610), "back", 122, 10, 1.25, struck="back"),
        stone_arm("tuer3_arme_down_911", THORNY, (820, 235), (650, 780), "front", -111, 43, 1.36, on=(722, 300), rest=-28, size=0.73, shoulder=67)]},
    "left": {"tone": (1.16, 1.16, 1.16), "pockets": [(0, 250), (384, 250), (384, 760), (0, 760)], "body": "tuer3_koerper_left_911", "patches": [("tuer3_left_701", SIDEWAYS)],
             "open": ("tuer3_offen_left_901", SIDEWAYS),
             "mid": 625, "ground": 935, "feet": (400, 852), "rock": 2.5, "lean": (7, -8), "ahead": (-46, 0), "arms": [
        stone_arm("tuer3_arme_left_911", [(340, 90), (720, 90), (720, 950), (340, 950)], (525, 305), (480, 800), "front", 125, 40, 1.3, on=(712, 300), size=0.74, shoulder=93)]},
    "up_left": {"tone": (1.16, 1.16, 1.16), "body": "tuer3_koerper_up_left_901", "mid": 547, "ground": 935, "feet": (257, 835), "rock": 4, "lean": (4, -5), "ahead": (-30, -22), "arms": [
        stone_arm("tuer3_arme_down_911", THORNY, (820, 235), (650, 780), "front", 114, -8, 1.0, on=(305, 303), rest=28, size=0.74, shoulder=67, flip=True),
        stone_arm("tuer3_arme_down_911", THORNY, (820, 235), (650, 780), "back", -131, 8, 1.0, on=(712, 300), rest=-28, size=0.66)]},
    "up": {"tone": (1.16, 1.16, 1.16), "body": "tuer3_koerper_up_901", "mid": 507, "ground": 945, "feet": (208, 806), "rock": 4.5, "lean": (0, 0), "ahead": (0, -34), "arms": [
        stone_arm("tuer3_arme_down_911", THORNY, (820, 235), (650, 780), "back", 124, -10, 1.0, on=(314, 290), rest=35, size=0.74, flip=True),
        stone_arm("tuer3_arme_down_911", THORNY, (820, 235), (650, 780), "back", -124, 10, 1.0, on=(698, 290), rest=-35, size=0.74)]}}}}


def ground_areas(a):
    """The areas between the dark lines of a picture are ground or figure as a whole: the ones that are ground."""
    ground = np.median(np.concatenate([a[:40].reshape(-1, 3), a[-40:].reshape(-1, 3)]), 0)
    dark = a.mean(2) < 0.5 * ground.mean()
    areas, count = ndimage.label(~dark)
    border = np.unique(np.concatenate([areas[0], areas[-1], areas[:, 0], areas[:, -1]]))
    tone = np.stack([ndimage.median(a[..., c], areas, np.arange(count + 1)) for c in range(3)], -1)
    free = np.abs(tone - ground).max(1) < 24
    free[border], free[0] = True, False
    return free[areas]


def inked(path, only):
    """An arm cut free along its black outline. (Cut by colour like the figures it kept crumbs, for the ground of these
    pictures is stained.)"""
    a = np.asarray(Image.open(path).convert("RGB")).astype(np.float32)
    inside = mask(only)[PAD:PAD + 1024, PAD:PAD + 1024] >= 0.5
    pieces, _ = ndimage.label(~ground_areas(a) & inside, np.ones((3, 3)))
    figure = pieces == np.bincount(pieces[pieces > 0]).argmax()
    alpha = ndimage.gaussian_filter(figure.astype(np.float32), 0.6)[..., None]
    return np.concatenate([a / 255 * alpha, alpha], -1)


class Door(boss.Puppet):
    def __init__(self, door, folder, view):
        self.boss, self.v = door, door["views"][view]
        v = self.v
        body = self.whole(folder / f"{v['body']}.png")
        if "solid" in v:                            # light stones are as grey as the ground, the cut makes holes in them
            raw = np.ones((SIDE, SIDE, 4), np.float32)
            raw[PAD:PAD + 1024, PAD:PAD + 1024, :3] = np.asarray(Image.open(folder / f"{v['body']}.png").convert("RGB")).astype(np.float32) / 255
            body = np.where((mask(v["solid"]) > 0.5)[..., None], raw, body)
        for name, where in v.get("patches", []):
            body = self.patched(body, folder / f"{name}.png", where)
        for where in v.get("away", []):
            body = body * (1 - mask(where, 0.6))[..., None]
        self.body = self.wide = lay(self.toned(self.backed(body)))
        if "open" in v:
            self.wide = lay(self.toned(self.backed(self.patched(body, folder / f"{v['open'][0]}.png", v["open"][1]))))
        ys, xs = np.mgrid[:SIDE, :SIDE].astype(np.float32)
        self.arms = []
        for a in v["arms"]:
            pic = self.toned(self.standing(folder / f"{a['pic']}.png", a["outline"]))
            if a["flip"]:
                pic = pic[:, ::-1]
            down = np.subtract(a["tip"], a["root"]) / math.dist(a["tip"], a["root"])
            along = (xs - PAD - a["root"][0]) * down[0] + (ys - PAD - a["root"][1]) * down[1]
            grown, front = smooth(along / FADE + 1), pic
            if a["shoulder"]:
                far = a["shoulder"] - np.hypot(xs - PAD - a["root"][0], ys - PAD - a["root"][1])
                ball, rim = np.where(along > 0, 1, far.clip(0, 1)), np.where(along > 0, 1, ((far - 5) / 2).clip(0.08, 1))
                grown, front = np.ones_like(grown), pic * np.stack([rim * ball] * 3 + [ball], -1)
            self.arms.append((a, {"back": lay(pic), "front": lay(front)}, lay(grown)))
        self.ys, self.xs = lay(ys), lay(xs)

    @staticmethod
    def standing(path, only=None):
        """The cut takes seconds a picture and hardly ever changes: it is kept beside the pictures."""
        kept = path.parent / "schnitt" / f"{'t' if only else ''}{path.stem}_{path.stat().st_mtime_ns}_{zlib.crc32(repr(only).encode())}.npy"
        if not kept.exists():
            kept.parent.mkdir(exist_ok=True)
            np.save(kept, (inked(path, only) if only else boss.Puppet.standing(path)[PAD:PAD + 1024, PAD:PAD + 1024]).astype(np.float16))
        pic = np.zeros((SIDE, SIDE, 4), np.float32)
        pic[PAD:PAD + 1024, PAD:PAD + 1024] = np.load(kept)
        return pic

    def toned(self, pic):
        return np.minimum(pic * np.array((*self.v.get("tone", (1, 1, 1)), 1), np.float32), pic[..., 3:])

    def backed(self, pic):
        if "dark" in self.v:
            pic = pic.copy()
            pic[..., 3] += (1 - pic[..., 3]) * mask(self.v["dark"], 1.0)
        return pic

    def whole(self, path):
        pic = self.standing(path)
        if "pockets" in self.v:
            ground = ground_areas(np.asarray(Image.open(path).convert("RGB")).astype(np.float32))
            ground = ndimage.gaussian_filter(ground.astype(np.float32), 0.6) * mask(self.v["pockets"])[PAD:PAD + 1024, PAD:PAD + 1024]
            pic[PAD:PAD + 1024, PAD:PAD + 1024] *= 1 - ground[..., None]
        return pic

    def patched(self, pic, path, where):
        m = mask(where, 1.0)[..., None]
        return pic * (1 - m) + self.whole(path) * m

    def placed(self, pic, at, degrees, wide=1.0, tall=1.0, by=(0.0, 0.0)):
        """Made wider and taller, turned clockwise and moved, all round the point at."""
        r = math.radians(degrees)
        x, y = self.xs - PAD - at[0] - by[0], self.ys - PAD - at[1] - by[1]
        px, py = math.cos(r) * x + math.sin(r) * y, -math.sin(r) * x + math.cos(r) * y
        return sampled(pic, py / tall + at[1] + PAD, px / wide + at[0] + PAD)

    def pose(self, arms=(0.0, 0.0), wide=False, angle=0.0, tall=1.0, by=(0.0, 0.0), fire=0.0, blow=False):
        """blow: the fists come down in front of the door; arms: 1 is raised, -1 has struck; angle: it tips over its right foot (clockwise) or its left one."""
        out = torch.zeros((SIDE, SIDE, 4), device=ON)
        for where in ("back", "front"):
            for (a, pic, grown), k in zip(self.arms, arms):
                strikes = blow and self.v["ahead"][1] >= 0 and a["struck"] != "back"
                if ("front" if strikes else a["where"]) == where:
                    on = a["struck"] if strikes else a["on"]
                    size = a["size"] * (1 + (a["long"] - 1) * max(0.0, -k))
                    there = (a["root"], a["rest"] + a["turn"][k < 0] * abs(k), size, size, (on[0] - a["root"][0], on[1] - a["root"][1]))
                    arm = self.placed(pic[where], *there)
                    if where == "front":            # above its root it is stone of the door, and nothing beside the door
                        grow = self.placed(grown, *there)[..., None]
                        arm = arm * grow * (grow ** 4 + (1 - grow ** 4) * out[..., 3:])
                    out = over(out, arm)
            if where == "back":
                out = over(out, self.wide if wide else self.body)
        foot = (self.v["feet"][angle > 0], self.v["ground"])
        return self.small(self.placed(self.lit(out, fire), foot, angle, tall ** -0.5, tall, by))


def frames(name, folder, view, keys=False):
    door = Door(DOORS[name], folder, view)
    v, ahead = door.v, np.array(door.v["ahead"], float)
    wave = [math.sin(2 * math.pi * n / STEPS) for n in range(STEPS)]
    out = []
    for n in range(STEPS):
        out.append(("idle", n, dict(tall=1 + 0.007 * wave[n], arms=(0.05 * wave[n - 2], 0.05 * wave[n - 2]), fire=0.2 + 0.2 * wave[n])))
    for n in range(STEPS):                          # both feet touch the ground in pictures 0 and 4: there it lands heavily
        out.append(("walk", n, dict(angle=v["rock"] * wave[n], tall=0.985 if n % 4 == 0 else 1.0, arms=(0.12 * wave[n], -0.12 * wave[n]), fire=0.15)))
    for n in range(STEPS):
        lean = v["lean"][LEAN[n] < 0] * abs(LEAN[n])
        out.append(("attack", n, dict(arms=(ARMS[n], ARMS[n]), wide=n in WIDE, angle=lean, tall=TALL[n], by=tuple(ahead * AHEAD[n]), fire=FIRE[n], blow=n in BLOW)))
    out.append(("hurt", 0, dict(arms=(0.3, 0.3), angle=v["lean"][0] * 0.8, tall=0.96, by=tuple(-ahead * 0.6))))
    if keys:
        out = [out[i] for i in (0, 9, 13, 19, 20, 21, 24)]
    done = [(f"{action}_{view}", n, door.pose(**how)) for action, n, how in out]
    print(view, len(done), flush=True)
    return done


def outlines(door, folder):
    """The outlines round the arms, over the pictures in which they stand alone."""
    views = {f"{view}{k}": {"pic": a["pic"], "parts": [a]} for view, v in door["views"].items() for k, a in enumerate(v["arms"])}
    boss.outlines({"views": views}, folder)


if __name__ == "__main__":
    boss.main(DOORS, frames, outlines)
