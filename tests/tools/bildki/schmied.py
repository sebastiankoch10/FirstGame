"""Movement of the scissor smith (26.12.2026), a living pair of scissors: two rings on the shoulders, two blades for legs. All of
him is iron and bone, so nothing bends: every limb is a stiff piece that turns in its joint. He walks like a pair of compasses, one
point stays in the ground while the other is carried on, and he strikes by tearing the scissors open and snapping them shut.

Started with the Python of the image AI like bossfiguren.py, with the same words behind it (blatt, umriss):

    schmied.py schmied C:/BildKI/bilder/schmied [blatt [ansichten]|umriss]

SMITHS[figure]["views"][view], all in pixels of the standing picture: "body": the picture with nothing but the trunk and the
head, "grey": cut it by its colour, not along its ink, "patches": [(picture, outline)] what comes on top of it from another
one, "neck": [(three points, half as wide)] cords from the trunk to the head, "joints": [(x, y, half as wide)] the dark balls
the legs turn in, "away": what goes, "smoke": where it rises from the head, "eyes": where they glow, "mid" and "ground": where
he stands, "hip": round which the trunk leans, "lean": degrees clockwise when he draws back and when he has struck, "ahead":
one lunge, "rise", "sway", "roll", "lift": how far the hips rise, swing and tip in the walk and how high a point is lifted,
"limbs" from the farthest to the nearest: limb(...), "trunk" stands where the trunk comes in between.
"""
import math
import sys
from pathlib import Path

import numpy as np
import torch
from PIL import Image
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bossfiguren as boss  # noqa: E402
import tueren  # noqa: E402
from bossfiguren import ON, PAD, SIDE, STEPS, lay, mask, over, smooth  # noqa: E402

#         drawn back, wide open ...  then shut
OPEN = (0.35, 0.8, 1.0, 1.04, -0.7, -1.0, -0.8, -0.25)
LUNGE = (-0.3, -0.7, -1.0, -1.0, 0.7, 1.0, 0.8, 0.3)
FIRE = (0.3, 0.7, 1.0, 1.0, 1.0, 0.7, 0.4, 0.2)


def limb(kind, pic, outline, root, tip, up=0, down=0, start=None, step=(0, 0), phase=0, wide=None, shut=None, on=None, hole=None, elbow=None, solid=None):
    """kind: "ring", "arm" or "leg"; pic: the picture it is cut out of, outline: round it there; up / down: degrees clockwise
    when he draws back and when he has struck. A leg goes where its point has to be: start: where the point is put down (none:
    where it stands), step: how far it is carried back from there, phase: which leg goes first, wide / shut: where the point is
    when the scissors are open and shut (none: it stays in the ground). on: where its root sits on him, if that is another place
    than in its picture; hole: (x, y, half as wide, half as high) what is seen through a ring there goes; elbow: the upper arm
    is cut off below the shoulder and drawn out from there up to its root; solid: here the picture is taken as it is, because
    the cut takes light iron for ground."""
    return {"kind": kind, "pic": pic, "outline": outline, "root": root, "tip": tip, "turn": (up, down),
            "start": start or tip, "step": step, "phase": phase, "wide": wide, "shut": shut, "on": on or root, "hole": hole, "elbow": elbow, "solid": solid}


WHOLE = [(0, 0), (1023, 0), (1023, 1023), (0, 1023)]
LEFT, RIGHT = [(0, 0), (512, 0), (512, 1023), (0, 1023)], [(512, 0), (1023, 0), (1023, 1023), (512, 1023)]

FAR_BLADE = [(497, 455), (503, 480), (503, 516), (514, 526), (536, 528), (543, 533), (530, 562), (515, 580), (480, 660), (450, 750), (405, 890), (370, 920), (300, 950), (240, 960), (240, 840), (388, 640), (398, 590), (430, 530), (445, 500), (470, 487)]

SKULL = [(262, 235), (275, 205), (300, 190), (335, 188), (360, 200), (373, 222), (373, 245), (362, 268), (352, 279), (340, 283), (340, 297), (313, 320), (297, 332), (280, 325), (272, 300), (262, 270)]

FACE = [(352, 137), (340, 142), (324, 155), (312, 173), (308, 189), (310, 200), (305, 213), (310, 231), (316, 233), (317, 248), (323, 257), (322, 267), (329, 273), (336, 271), (352, 260)]

SMITHS = {"schmied": {"atlas": "scissor_smith", "height": 560, "tall": 905, "fire": (1.0, 0.5, 0.12), "views": {
    "down": {"body": "rumpf_down_901", "joints": [(478, 485, 30), (560, 492, 32)], "smoke": (505, 95), "away": [[(645, 200), (705, 200), (705, 325), (645, 325)]], "eyes": [(467, 148, 11), (504, 147, 12)], "mid": 487, "ground": 965, "hip": (520, 470),
             "lean": (-7, 6), "ahead": (0, 30), "rise": 10, "roll": 4.5, "sway": 24, "lift": 84, "limbs": [
        limb("arm", "ohne_down_901", [(375, 308), (423, 300), (428, 345), (425, 420), (380, 500), (370, 660), (285, 660), (285, 560), (335, 480), (375, 380)], (410, 250), (330, 590), 56, -14, elbow=(400, 390)),
        limb("arm", "ohne_down_901", [(636, 300), (692, 308), (700, 360), (745, 380), (750, 500), (775, 540), (775, 640), (700, 670), (670, 620), (675, 570), (725, 530), (700, 430), (680, 390)], (620, 245), (735, 600), -56, 14, elbow=(715, 390)),
        "trunk",
        limb("leg", "stand_down_711", [(447, 438), (456, 455), (462, 482), (462, 512), (472, 516), (488, 510), (497, 520), (492, 550), (480, 565), (470, 600), (440, 720), (400, 880), (370, 920), (290, 965), (240, 960), (240, 830), (361, 655), (385, 560), (403, 498), (425, 486)], (470, 490), (273, 946), step=(0, -40)),
        limb("leg", "stand_down_711", [(546, 512), (546, 480), (560, 466), (585, 453), (602, 453), (608, 480), (616, 499), (634, 505), (648, 560), (664, 640), (700, 700), (770, 850), (775, 900), (740, 980), (697, 1000), (630, 940), (600, 740), (560, 590), (546, 545)], (575, 490), (697, 988), step=(0, -40), phase=1, wide=(885, 830), shut=(430, 1000)),
        limb("ring", "ringe_down_901", LEFT, (421, 245), (320, 200), -14, 9),
        limb("ring", "ringe_down_901", RIGHT, (604, 245), (705, 200), 14, -9)]},
    "down_left": {"body": "rumpf_down_left_901", "joints": [(515, 492, 30), (603, 492, 40)], "smoke": (465, 115), "away": [[(655, 190), (720, 190), (720, 325), (655, 325)]], "eyes": [(450, 169, 12), (414, 180, 7)], "mid": 525, "ground": 955, "hip": (555, 480),
                  "lean": (7, -8), "ahead": (-36, 24), "rise": 34, "roll": 1.5, "sway": 0, "limbs": [
        limb("ring", "ringe_down_901", LEFT, (421, 245), (320, 200), -10, 8, on=(527, 236)),
        limb("arm", "ohne_down_left_901", [(458, 335), (485, 362), (498, 372), (500, 440), (470, 470), (405, 525), (390, 610), (370, 635), (325, 625), (325, 560), (390, 500), (455, 435), (470, 415), (458, 360)], (455, 285), (360, 580), 30, -12, elbow=(490, 430)),
        limb("leg", "stand_left_711", FAR_BLADE, (505, 500), (257, 943), step=(430, -20)),
        "trunk",
        limb("leg", "stand_down_left_721", [(551, 540), (551, 488), (563, 466), (585, 455), (610, 455), (618, 498), (636, 505), (650, 512), (655, 540), (668, 580), (672, 615), (676, 640), (692, 656), (718, 668), (735, 680), (858, 865), (840, 920), (800, 975), (750, 945), (700, 860), (600, 680), (575, 600)], (595, 500), (794, 964), start=(364, 985), step=(430, -21), phase=1, wide=(930, 830), shut=(230, 985)),
        limb("arm", "ohne_down_left_901", [(655, 312), (700, 300), (715, 340), (755, 380), (760, 500), (775, 540), (770, 640), (690, 665), (670, 610), (700, 550), (735, 525), (715, 440), (700, 400)], (640, 255), (725, 600), -36, 24, elbow=(730, 385)),
        limb("ring", "stand_down_left_721", [(607, 200), (640, 140), (670, 79), (725, 74), (750, 79), (780, 105), (805, 140), (823, 180), (825, 215), (815, 250), (795, 285), (765, 312), (735, 326), (700, 331), (664, 330), (645, 312), (625, 285), (612, 262), (605, 235)], (610, 245), (735, 190), 14, -12)]},
    "left": {"body": "rumpf_left_901", "joints": [(512, 492, 30), (597, 492, 40)], "smoke": (335, 198), "patches": [("ohne_left_901", SKULL)],
             "neck": [([(335, 278), (395, 292), (436, 262)], 9), ([(340, 262), (395, 270), (448, 242)], 10), ([(340, 246), (400, 250), (458, 226)], 9)], "eyes": [(291, 259, 10)], "mid": 525, "ground": 955, "hip": (560, 480),
             "lean": (8, -10), "ahead": (-46, 0), "rise": 48, "roll": 1.5, "sway": 0, "limbs": [
        limb("ring", "ringe_down_901", LEFT, (421, 245), (320, 200), -10, 8, on=(416, 250)),
        limb("arm", "ohne_left_901", [(436, 362), (482, 372), (500, 400), (500, 440), (470, 470), (400, 520), (395, 600), (380, 640), (315, 640), (315, 560), (380, 500), (440, 440), (465, 420), (450, 395)], (455, 295), (350, 580), 28, -12, elbow=(485, 430)),
        limb("leg", "stand_left_711", FAR_BLADE, (505, 500), (257, 944), step=(520, 14)),
        "trunk",
        limb("leg", "stand_left_711", [(542, 535), (542, 485), (558, 463), (582, 455), (600, 455), (612, 497), (632, 503), (643, 510), (648, 540), (662, 580), (668, 615), (672, 640), (690, 656), (716, 668), (732, 680), (858, 862), (840, 920), (797, 975), (740, 945), (695, 860), (595, 680), (565, 600)], (590, 500), (793, 965), start=(280, 962), step=(513, 3), phase=1, wide=(950, 850), shut=(150, 900)),
        limb("arm", "ohne_left_901", [(612, 318), (640, 285), (700, 350), (740, 380), (755, 500), (765, 540), (765, 610), (745, 650), (675, 665), (660, 610), (690, 560), (725, 530), (700, 440), (685, 400), (640, 360)], (595, 250), (715, 600), -30, 34, elbow=(715, 385)),
        limb("ring", "stand_left_711", [(545, 200), (600, 88), (660, 75), (750, 110), (795, 200), (780, 270), (730, 325), (680, 342), (620, 338), (598, 325), (572, 297), (552, 262), (545, 230)], (560, 250), (665, 200), 14, -14, hole=(663, 200, 56, 76))]},
    "up_left": {"body": "rumpf_up_left_901", "grey": True, "joints": [(530, 490, 28), (583, 505, 30)], "smoke": (415, 100), "patches": [("stand_up_left_711", FACE)],
                "eyes": [(318, 200, 7)], "away": [[(335, 80), (388, 80), (388, 96), (376, 101), (364, 110), (352, 122), (340, 140), (325, 140)],
        [(360, 262), (432, 270), (425, 300), (430, 345), (360, 345)], [(633, 225), (690, 225), (690, 330), (633, 330)], [(410, 445), (476, 445), (492, 470), (497, 540), (410, 540)],
        [(598, 448), (665, 448), (665, 535), (590, 535), (586, 505)], [(497, 495), (526, 511), (562, 532), (590, 510), (640, 510), (640, 640), (480, 640)], [(380, 536), (700, 536), (700, 760), (380, 760)],
        [(425, 385), (440, 385), (451, 392), (464, 398), (468, 415), (425, 415)]],
                "mid": 525, "ground": 950, "hip": (555, 480),
                "lean": (6, -7), "ahead": (-30, -20), "rise": 22, "roll": 1.5, "sway": 0, "limbs": [
        limb("arm", "ohne_up_left_901", [(618, 345), (630, 305), (655, 310), (690, 390), (720, 450), (745, 510), (765, 570), (760, 620), (710, 645), (680, 600), (685, 560), (705, 520), (650, 410)], (615, 255), (725, 590), -34, 14, elbow=(672, 390)),
        limb("ring", "stand_up_left_711", [(613, 200), (640, 145), (666, 95), (675, 90), (725, 90), (750, 108), (775, 140), (788, 180), (790, 210), (782, 245), (765, 280), (740, 305), (705, 323), (668, 326), (650, 310), (640, 290), (630, 268), (628, 250), (622, 222), (613, 214)], (620, 250), (690, 200), 12, -9),
        limb("leg", "stand_up_left_711", [(597, 456), (607, 455), (622, 485), (637, 507), (650, 550), (690, 650), (790, 850), (785, 890), (760, 945), (690, 910), (650, 780), (590, 620), (568, 560), (548, 525), (560, 520), (575, 528), (592, 522), (600, 500), (597, 480)], (605, 495), (756, 935), start=(456, 910), step=(300, 25), phase=1, wide=(900, 800), shut=(330, 880),
             solid=[(600, 458), (606, 462), (620, 487), (635, 508), (648, 545), (652, 585), (616, 585), (602, 557), (570, 556), (553, 528), (597, 530), (596, 480)]),
        "trunk",
        limb("leg", "stand_up_left_711", [(487, 458), (520, 455), (540, 470), (548, 490), (548, 520), (545, 540), (530, 570), (500, 630), (470, 700), (430, 800), (400, 900), (380, 935), (330, 965), (290, 975), (245, 880), (250, 860), (388, 655), (392, 630), (430, 530), (447, 505), (468, 497), (475, 470)], (525, 495), (294, 968), start=(294, 955), step=(300, 25)),
        limb("arm", "ohne_up_left_901", [(390, 322), (435, 305), (435, 400), (425, 450), (392, 530), (395, 610), (375, 660), (325, 650), (325, 570), (350, 520), (375, 420), (393, 380)], (450, 275), (355, 600), 34, -14, elbow=(408, 410)),
        limb("ring", "stand_up_left_711", [(430, 74), (462, 79), (498, 90), (510, 125), (523, 170), (535, 213), (530, 240), (524, 262), (512, 285), (495, 303), (470, 315), (440, 319), (400, 312), (370, 290), (350, 260), (340, 225), (337, 190), (345, 160), (360, 130), (385, 103), (410, 84)], (500, 265), (410, 190), -12, 9, hole=(436, 189, 44, 74))]},
    "up": {"body": "rumpf_up_901", "joints": [(470, 490, 32), (550, 490, 30)], "smoke": (517, 112), "mid": 512, "ground": 972, "hip": (512, 480),
           "lean": (-7, 6), "ahead": (0, -26), "rise": 10, "roll": 4.5, "sway": 24, "lift": 84, "limbs": [
        limb("leg", "stand_up_702", [(540, 535), (540, 500), (548, 480), (565, 465), (578, 452), (592, 455), (600, 495), (614, 508), (625, 560), (650, 640), (735, 850), (762, 890), (750, 940), (716, 985), (640, 935), (610, 800), (580, 650), (545, 565)], (575, 490), (716, 976), step=(0, 36), phase=1, wide=(890, 810), shut=(430, 930)),
        limb("leg", "stand_up_702", [(443, 453), (455, 458), (468, 480), (473, 505), (476, 520), (486, 520), (492, 530), (488, 555), (470, 570), (460, 640), (430, 760), (395, 900), (380, 950), (310, 980), (262, 900), (270, 870), (378, 662), (390, 610), (398, 560), (406, 508), (425, 495), (435, 465)], (455, 490), (308, 970), step=(0, 36)),
        "trunk",
        limb("arm", "ohne_up_901", [(380, 295), (422, 285), (415, 350), (395, 400), (385, 450), (355, 520), (382, 590), (372, 630), (335, 665), (295, 610), (300, 560), (320, 510), (335, 430), (350, 380)], (420, 245), (335, 600), 56, -12, elbow=(372, 390)),
        limb("arm", "ohne_up_901", [(610, 285), (650, 295), (665, 370), (690, 440), (715, 520), (735, 590), (700, 665), (660, 640), (650, 600), (670, 540), (690, 515), (640, 420), (625, 380)], (608, 245), (695, 600), -56, 12, elbow=(650, 385)),
        limb("ring", "ringe_up_901", LEFT, (421, 245), (320, 200), -14, 9),
        limb("ring", "ringe_up_901", RIGHT, (606, 245), (705, 200), 14, -9)]}}}}


def raw(path, where):
    """What is inside this outline, uncut."""
    pic = np.zeros((SIDE, SIDE, 4), np.float32)
    pic[PAD:PAD + 1024, PAD:PAD + 1024] = np.dstack([np.asarray(Image.open(path).convert("RGB")).astype(np.float32) / 255, np.ones((1024, 1024), np.float32)])
    return pic * mask(where, 0.6)[..., None]


def onto(below, above):
    return above + below * (1 - above[..., 3:])


def ball(x, y, wide, xs, ys):
    """The dark joint a leg turns in."""
    far = np.hypot(xs - PAD - x, ys - PAD - y)
    alpha, tone = smooth(wide - far + 0.5), (0.25 - 0.13 * (far / wide) ** 2) * smooth((wide - 3 - far) / 2 + 0.5)
    return np.stack([alpha * tone, alpha * tone, alpha * tone * 0.96, alpha], -1)


def sinew(points, wide, xs, ys):
    """A cord of the neck, bent over three points."""
    (ax, ay), (bx, by), (cx, cy) = points
    near, light = np.full(xs.shape, 1e9, np.float32), np.zeros(xs.shape, np.float32)
    for t in np.linspace(0, 1, 60):
        x, y = xs - PAD - ((1 - t) ** 2 * ax + 2 * t * (1 - t) * bx + t * t * cx), ys - PAD - ((1 - t) ** 2 * ay + 2 * t * (1 - t) * by + t * t * cy)
        far = np.hypot(x, y)
        light, near = np.where(far < near, 0.75 - 0.35 * y / wide, light), np.minimum(near, far)
    alpha, tone = smooth(wide - near + 0.5), light * smooth((wide - 3.5 - near) / 2 + 0.5)
    return np.stack([alpha * tone * c for c in (0.42, 0.33, 0.32)] + [alpha], -1)


def drawn_out(pic, root, elbow, xs, ys):
    """The upper arm, stretched from where it is cut off up to the root."""
    long = math.dist(root, elbow)
    dx, dy = (elbow[0] - root[0]) / long, (elbow[1] - root[1]) / long
    x, y = xs - PAD - root[0], ys - PAD - root[1]
    along, side = x * dx + y * dy, y * dx - x * dy
    there = (pic[..., 3] > 0.5) & (along < long)
    cut = np.percentile(along[there], 4) + 3
    off = side[there & (along < cut + 8)].mean()
    k = (along / long).clip(0, 1)
    along2, side2 = cut + (long - cut) * k, side + off * (1 - k)
    at = [root[1] + PAD + along2 * dy + side2 * dx, root[0] + PAD + along2 * dx - side2 * dy]
    new = np.stack([ndimage.map_coordinates(pic[..., c], at, order=1) for c in range(4)], -1) * smooth(along + 0.5)[..., None]
    return np.where((along < long)[..., None], new, pic)


class Smith(tueren.Door):
    def __init__(self, smith, folder, view):
        self.boss, self.v = smith, smith["views"][view]
        v = self.v
        ys, xs = np.mgrid[:SIDE, :SIDE].astype(np.float32)
        body = self.standing(folder / f"{v['body']}.png", None if v.get("grey") else WHOLE)
        for where in v.get("away", []):
            body = body * (1 - mask(where, 0.6))[..., None]
        for points, wide in v.get("neck", []):
            body = onto(sinew(points, wide, xs, ys), body)
        for name, where in v.get("patches", []):
            body = onto(body, (raw if v.get("grey") else self.standing)(folder / f"{name}.png", where))
        for x, y, wide in v["joints"]:
            body = onto(ball(x, y, wide, xs, ys), body)
        body = self.toned(body)
        self.body = lay(body)
        eyes = np.zeros((SIDE, SIDE), np.float32)
        for x, y, r in v.get("eyes", []):
            eyes = np.maximum(eyes, smooth((r - np.hypot(xs - PAD - x, ys - PAD - y)) / 4 + 0.5))
        self.eyes = lay(np.repeat((eyes * body[..., 3])[..., None], 4, -1)) if v.get("eyes") else None
        self.limbs = []
        for q in v["limbs"]:
            if q != "trunk":
                pic = self.standing(folder / f"{q['pic']}.png", q["outline"])
                if q["solid"]:
                    pic = onto(pic, raw(folder / f"{q['pic']}.png", q["solid"]))
                if q["elbow"]:
                    pic = drawn_out(pic, q["root"], q["elbow"], xs, ys)
                pic = self.toned(pic)
                if q["hole"]:
                    x, y, wide, high = q["hole"]
                    pic = pic * smooth((np.hypot((xs - PAD - x) / wide, (ys - PAD - y) / high) - 1) * wide / 2 + 0.5)[..., None]
                q = (q, lay(pic))
            self.limbs.append(q)
        self.ys, self.xs = lay(ys), lay(xs)

    def leaned(self, at, lean, by):
        """Where a point of the trunk goes when he leans and moves."""
        r, hip = math.radians(lean), self.v["hip"]
        x, y = at[0] - hip[0], at[1] - hip[1]
        return hip[0] + math.cos(r) * x - math.sin(r) * y + by[0], hip[1] + math.sin(r) * x + math.cos(r) * y + by[1]

    def pose(self, by=(0.0, 0.0), lean=0.0, rings=(0.0, 0.0), arms=(0.0, 0.0), points=(None, None), fire=0.0, smoke=0.0):
        """by: how far the hips move, rings / arms: 1 drawn back, -1 has struck, points: where the points of the
        legs are, smoke: 0 to 1, then it begins again."""
        out, count = torch.zeros((SIDE, SIDE, 4), device=ON), {"ring": 0, "arm": 0, "leg": 0}
        for q in self.limbs:
            if q == "trunk":
                out = over(out, self.placed(self.body, self.v["hip"], lean, by=by))
                continue
            p, pic = q
            n = count[p["kind"]]
            count[p["kind"]] += 1
            root = self.leaned(p["on"], lean, by)
            move = (root[0] - p["root"][0], root[1] - p["root"][1])
            if p["kind"] == "leg":
                to = points[n] or p["tip"]
                a, b = np.subtract(p["tip"], p["root"]), np.subtract(to, root)
                turn = math.degrees(math.atan2(b[1], b[0]) - math.atan2(a[1], a[0]))
                turn = (turn + 180) % 360 - 180
                out = over(out, self.stretched(pic, p, turn, math.hypot(*b) / math.hypot(*a), move))
            else:
                k = (rings if p["kind"] == "ring" else arms)[n]
                out = over(out, self.placed(pic, p["root"], lean + p["turn"][k < 0] * abs(k), by=move))
        return self.small(over(self.smoke(self.leaned(self.v["smoke"], lean, by), smoke), self.shining(out, lean, by, fire)))

    def smoke(self, at, t):
        """A thin thread of it, twelve puffs one behind the other; behind him, so that nothing of him is covered."""
        clear = torch.ones((SIDE, SIDE), device=ON)
        for k in range(12):
            age = (t + k / 12) % 1
            x, y, wide = at[0] + (4 + 16 * age) * math.sin(7 * age - 2 * math.pi * t) + 20 * age, at[1] + 14 - 125 * age, 8 + 17 * age
            far = ((self.xs - PAD - x) ** 2 + (self.ys - PAD - y) ** 2) / wide ** 2
            clear = clear * (1 - 0.42 * (1 - age) ** 0.8 * min(1, age * 8) * torch.exp(-far))
        cover = (1 - clear)[..., None]
        return torch.cat([cover * tone for tone in (0.13, 0.125, 0.13)] + [cover], -1)

    def stretched(self, pic, p, turn, long, move):
        """A blade that comes toward us or goes away gets a little shorter or longer, but not wider."""
        r, d = math.radians(turn), np.subtract(p["tip"], p["root"]) / math.dist(p["tip"], p["root"])
        x, y = self.xs - PAD - p["root"][0] - move[0], self.ys - PAD - p["root"][1] - move[1]
        px, py = math.cos(r) * x + math.sin(r) * y, -math.sin(r) * x + math.cos(r) * y
        along = px * float(d[0]) + py * float(d[1])
        less = along.clip(min=0) * (1 / long - 1)
        return boss.sampled(pic, py + less * float(d[1]) + p["root"][1] + PAD, px + less * float(d[0]) + p["root"][0] + PAD)

    def shining(self, pic, lean, by, fire):
        """The eyes flare up and shine on the iron round them."""
        if fire <= 0.01 or self.eyes is None:
            return pic
        hot = self.placed(self.eyes, self.v["hip"], lean, by=by)[..., 3]
        soft = hot[None, None]
        for _ in range(3):
            soft = torch.nn.functional.avg_pool2d(soft, (35, 1), 1, (17, 0))
            soft = torch.nn.functional.avg_pool2d(soft, (1, 35), 1, (0, 17))
        rgb, a, own = pic[..., :3], pic[..., 3:], lay(np.array(self.boss["fire"]))
        rgb = rgb + (a - rgb) * (hot * fire * 0.3)[..., None] + own * a * (soft[0, 0] * fire * 0.6)[..., None]
        return torch.cat([torch.minimum(rgb, a), a], -1).clip(0, 1)


def walked(p, n, high):
    """The point of a leg in picture n of the walk: half the time it stands and is carried back, then it is lifted forward."""
    t = (n / STEPS + 0.5 * p["phase"]) % 1
    back, lift = (2 * t, 0.0) if t < 0.5 else (1 - smooth(np.float32(2 * t - 1)), math.sin(math.pi * (2 * t - 1)))
    return p["start"][0] + p["step"][0] * back, p["start"][1] + p["step"][1] * back - high * lift


def struck(p, k):
    """The point of a leg while the scissors open (0 to 1) and shut (0 to -1)."""
    to = p["wide"] if k > 0 else p["shut"]
    if to is None:
        return p["tip"]
    return tuple(a + (b - a) * abs(k) for a, b in zip(p["tip"], to))


def frames(name, folder, view, keys=False):
    w = Smith(SMITHS[name], folder, view)
    v, legs = w.v, [q for q in w.v["limbs"] if q != "trunk" and q["kind"] == "leg"]
    ahead = np.array(v["ahead"], float)
    wave = [math.sin(2 * math.pi * n / STEPS) for n in range(STEPS)]
    out = []
    for n in range(STEPS):
        out.append(("idle", n, dict(smoke=n / STEPS, by=(0, 4 * wave[n]), rings=(0.10 * wave[n - 1], 0.10 * wave[n - 1]), arms=(0.07 * wave[n - 2], 0.07 * wave[n - 2]), fire=0.3 + 0.25 * wave[n])))
    for n in range(STEPS):                          # the hips rise while one blade passes the other, and he sways over the one that stands
        out.append(("walk", n, dict(smoke=n / STEPS, by=(v["sway"] * wave[n], -v["rise"] * abs(wave[n])), lean=v["roll"] * wave[n], rings=(0.12 * wave[n], -0.12 * wave[n]),
                                    arms=(0.2 * wave[n], -0.2 * wave[n]), points=[walked(p, n, v.get("lift", 44)) for p in legs], fire=0.25)))
    for n in range(STEPS):
        by = tuple(ahead * LUNGE[n] + (0, 10 * abs(LUNGE[n])))
        out.append(("attack", n, dict(smoke=n / STEPS, by=by, lean=v["lean"][LUNGE[n] > 0] * abs(LUNGE[n]), rings=(OPEN[n], OPEN[n]), arms=(OPEN[n], OPEN[n]),
                                      points=[struck(p, OPEN[n]) for p in legs], fire=FIRE[n])))
    out.append(("hurt", 0, dict(by=tuple(-ahead * 0.5 + (0, 8)), lean=v["lean"][0] * 0.9, rings=(-0.7, 0.7), arms=(0.45, 0.45))))
    if keys:
        out = [out[i] for i in (0, 10, 14, 19, 20, 21, 24)]
    done = [(f"{action}_{view}", n, w.pose(**how)) for action, n, how in out]
    print(view, len(done), flush=True)
    return done


def outlines(smith, folder):
    """The outlines round the limbs, over the pictures they are cut out of."""
    views = {f"{view}{k}": {"pic": q["pic"], "parts": [q | {"outline": q["outline"] or [(0, 0), (1023, 0), (1023, 1023), (0, 1023)]}]}
             for view, v in smith["views"].items() for k, q in enumerate(v["limbs"]) if q != "trunk"}
    boss.outlines({"views": views}, folder)


if __name__ == "__main__":
    boss.main(SMITHS, frames, outlines)
