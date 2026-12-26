"""Movement of guards made of single stones (26.12.2026): the elite guard of the temple. Nothing of him bends, but he has
joints: elbows, knees and ankles are cut through, and every stone turns stiffly in the next one. He stamps: the foot that
stands stays where it is, the knees give way under his weight. At the end he falls apart into his stones.

Started with the Python of the image AI like bossfiguren.py, with the same words behind it (blatt, umriss):

    waechter.py tempel C:/BildKI/bilder/tempelwaechter [blatt [ansichten]|umriss]

GUARDS[figure]["views"][view], all in pixels of the standing picture: "body": the picture with nothing but the trunk and
the head, "patches": [(picture, outline)] what comes on top of it from
another one, "away": what goes, "solid" and "ink": inside this
outline all is stone and this line is drawn anew, where a shine has eaten the black, "eyes": where they glow, "mid" and "ground": where he stands, "hip": round which the trunk
leans, "tone": the colours times this, "cloth": from this height down the cloth of the trunk sways,
"short": so much shorter it is than painted, "lean": degrees clockwise when he draws back and when he
has struck, "ahead": one lunge, "crouch": how far he goes down with the blow, "sway", "roll", "lift": how far the hips swing
and tip in the walk and how high a foot is lifted, "bend": to which side of the leg a knee gives way (-1 or 1, 0: toward
us), "limbs" from the farthest to the nearest: arm(...) and leg(...), "trunk" stands where the trunk comes in between.
"""
import math
import sys
import zlib
from pathlib import Path

import numpy as np
import torch
from PIL import Image, ImageDraw
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bossfiguren as boss  # noqa: E402
import tueren  # noqa: E402
from bossfiguren import ON, PAD, SIDE, STEPS, lay, mask, over, smooth  # noqa: E402
from schmied import WHOLE, drawn_out, onto  # noqa: E402
from wesen import graded  # noqa: E402

#         drawn back ...         the blow, then up again (FoeAttacks: four pictures while it winds up, one, three)
BLOW = (0.35, 0.8, 1.0, 1.04, -0.9, -1.0, -0.6, -0.2)
LUNGE = (-0.3, -0.7, -1.0, -1.0, 0.9, 1.0, 0.7, 0.3)
FIRE = (0.3, 0.7, 1.0, 1.0, 1.0, 0.7, 0.4, 0.2)
INK = 72                                            # darker is his outline
FALL = (0.12, 0.3, 0.52, 0.74, 0.92, 1.0)


def arm(pic, outline, shoulder, elbow, fist, r, ball, up, down, big=(1.0, 1.0), cut=None):
    """pic: the picture it is cut out of, outline: round the arm below the ring of the shoulder, r: how wide the elbow is, half, ball: the outline round the shoulder with all that is on it, it stays with the trunk, up / down: degrees clockwise
    of (upper arm, forearm) when it is raised and when it has struck, big: how much bigger the forearm comes at us then,
    cut: the upper arm is drawn out from this point up into the shoulder. For an arm that is taken from another view, "on":
    where its shoulder is here, "rest": how far it is turned while it hangs, "size": made bigger or smaller."""
    return {"kind": "arm", "pic": pic, "outline": outline, "at": (shoulder, elbow, fist), "r": (0, r), "ball": ball, "turn": (up, down), "big": big, "cut": cut,
            "on": shoulder, "rest": (0, 0), "size": 1.0}


def leg(pic, outline, hip, knee, ankle, sole, r, step, phase=0, foot=None, mirror=None):
    """r: how wide knee and ankle are, half, step: from where it is put down to where it is
    lifted, phase: which one goes first, foot: the outline round the foot below its band (none: it is cut straight), mirror:
    (x, y) above y the leg is covered from x on by the cloth, there it is its own mirror image."""
    return {"kind": "leg", "pic": pic, "outline": outline, "at": (hip, knee, ankle, sole), "r": (0, *r), "step": step, "phase": phase, "foot": foot, "mirror": mirror, "ball": None, "cut": None}


FIST = [(165, 400), (215, 428), (285, 436), (262, 470), (240, 515), (238, 570), (232, 662), (197, 667), (200, 720), (180, 782), (66, 782), (66, 590), (110, 520), (130, 482), (152, 462)]
PILLAR = [(692, 438), (745, 432), (805, 405), (812, 455), (830, 480), (862, 545), (905, 548), (935, 600), (957, 745), (945, 828), (830, 845), (798, 780), (765, 740), (768, 665), (726, 657), (726, 520), (745, 500), (712, 470)]

GUARDS = {"tempel": {"atlas": "guardian_temple", "height": 290, "tall": 815, "grade": (1.55, 1.1), "fire": (1.0, 0.82, 0.16), "views": {
    "down": {"body": "stand_down_901", "eyes": [(456, 321, 13), (508, 320, 13)], "mid": 490, "ground": 912, "hip": (490, 600), "cloth": 650, "low": 90, "tips": 9,
             "away": [[(-60, 385), (146, 390), (250, 443), (300, 439), (300, 470), (298, 545), (318, 560), (322, 600), (265, 640), (265, 1100), (-60, 1100)], [(1100, 385), (824, 388), (700, 441), (660, 432), (662, 470), (660, 548), (642, 560), (645, 600), (715, 640), (715, 1100), (1100, 1100)],
                      [(260, 600), (334, 600), (350, 628), (390, 655), (421, 664), (421, 826), (463, 829), (463, 940), (260, 940)], [(558, 662), (600, 645), (630, 615), (640, 590), (720, 590), (720, 940), (521, 940), (521, 798), (558, 797)]],
             "lean": (-4, 4), "ahead": (0, 26), "crouch": (4, 48), "sway": 22, "roll": 3.5, "lift": 46, "bend": 0, "limbs": [
        leg("stand_down_901", [(340, 585), (420, 640), (420, 700), (425, 760), (434, 860), (400, 928), (285, 928), (272, 870), (288, 850), (278, 790), (312, 735), (314, 660), (325, 600)],
            (372, 630), (362, 752), (352, 852), (352, 902), (55, 62), (0, -34), 0, [(262, 835), (285, 842), (320, 854), (360, 856), (428, 842), (440, 842), (440, 935), (262, 935)]),
        leg("stand_down_901", [(640, 585), (655, 640), (664, 700), (686, 780), (702, 880), (690, 925), (580, 925), (562, 880), (556, 790), (556, 690), (560, 640)],
            (608, 630), (624, 766), (630, 862), (630, 912), (58, 62), (0, -34), 1),
        "trunk",
        arm("stand_down_901", FIST, (240, 320), (188, 497), (138, 740), 42,
            [(160, 180), (225, 172), (285, 172), (288, 240), (314, 262), (319, 330), (312, 385), (305, 436), (250, 440), (146, 388), (144, 332), (160, 300), (185, 262), (160, 215)], (30, 55), (-10, -18), (1.0, 1.1), cut=(210, 465)),
        arm("stand_down_901", PILLAR,
            (728, 320), (784, 497), (870, 740), 42,
            [(675, 178), (755, 172), (800, 185), (798, 235), (775, 262), (800, 300), (812, 335), (824, 385), (700, 438), (656, 430), (650, 380), (645, 300), (650, 262), (685, 240)], (-80, -165), (22, 28), (1.0, 1.28), cut=(755, 465))]},
    "down_left": {"tone": (0.92, 0.95, 0.99), "body": "down_left_0!86", "eyes": [(415, 284, 11), (451, 298, 12)], "mid": 520, "ground": 915, "hip": (560, 610), "cloth": 650, "low": 90, "tips": -9,
                  "solid": [(262, 245), (268, 238), (267, 212), (271, 193), (279, 177), (291, 162), (306, 151), (322, 145), (345, 141), (380, 139), (400, 143), (414, 149), (425, 200), (410, 300), (370, 340), (325, 335), (300, 300)], "ink": [(268, 238), (268, 212), (272, 194), (280, 178), (292, 163), (307, 152), (323, 146), (345, 142)],
                  "away": [[(120, 300), (256, 294), (290, 324), (325, 338), (325, 450), (364, 455), (366, 560), (120, 680)], [(0, 575), (395, 575), (640, 500), (672, 507), (700, 509), (795, 472), (812, 463), (1100, 440), (1100, 1100), (-60, 1100), (-60, 575)]],
                  "patches": [("beine_down_left_931", [(380, 540), (600, 500), (640, 470), (686, 455), (684, 470), (672, 500), (690, 512), (708, 590), (692, 625), (640, 648), (533, 652), (533, 805), (502, 852), (453, 835), (418, 790), (418, 640), (383, 605)])],
                  "lean": (6, -9), "ahead": (-40, 22), "crouch": (4, 46), "sway": 12, "roll": 2.5, "lift": 50, "bend": -1, "limbs": [
        arm("down_left_0", [(280, 318), (325, 338), (325, 450), (364, 455), (352, 547), (310, 560), (264, 600), (264, 620), (225, 646), (153, 600), (160, 545), (200, 490), (208, 455), (268, 362), (285, 355)],
            (345, 225), (312, 392), (235, 590), 60, None, (12, 12), (-18, -18), (1.0, 1.06)),
        leg("beine_down_left_931", [(385, 580), (470, 640), (470, 790), (500, 830), (480, 852), (420, 868), (385, 885), (300, 850), (308, 800), (360, 765), (360, 750), (373, 705), (376, 650)],
            (445, 625), (420, 690), (412, 762), (412, 812), (44, 50), (84, -40), 0, [(295, 780), (358, 768), (370, 782), (400, 797), (455, 806), (520, 800), (520, 895), (295, 895)], (418, 792)),
        leg("beine_down_left_931", [(535, 640), (600, 640), (700, 590), (712, 650), (716, 700), (716, 745), (726, 800), (728, 830), (745, 860), (762, 895), (762, 925), (740, 947), (640, 948), (585, 912), (590, 880), (598, 850), (575, 800), (560, 720), (535, 690)],
            (640, 640), (645, 782), (668, 864), (668, 914), (62, 62), (84, -40), 1, [(580, 842), (620, 842), (668, 850), (722, 835), (775, 850), (775, 950), (580, 950)]),
        "trunk",
        arm("down_left_0", [(672, 505), (700, 508), (795, 470), (805, 550), (832, 610), (838, 690), (868, 700), (868, 765), (850, 770), (850, 925), (830, 960), (745, 965), (655, 930), (655, 870), (668, 860), (665, 705), (685, 690), (695, 610), (722, 590), (700, 560)],
            (705, 390), (772, 585), (755, 830), 30,
            [(655, 235), (690, 245), (720, 250), (722, 300), (760, 280), (782, 290), (778, 330), (795, 370), (799, 400), (813, 420), (809, 462), (700, 507), (616, 482), (616, 445), (606, 400), (625, 345), (668, 310), (655, 260)], (-85, -170), (38, 46), (1.0, 1.14), cut=(745, 545))]},
    "left": {"tone": (1.05, 1.035, 1.02), "body": "rumpf_left_931", "eyes": [(406, 266, 12)], "mid": 540, "ground": 935, "hip": (535, 590), "cloth": 620, "short": 0.8, "low": 90, "tips": -10,
             "away": [[(449, 664), (520, 664), (590, 654), (619, 640), (624, 780), (630, 921), (700, 913), (760, 890), (800, 980), (390, 980), (405, 866), (437, 858), (443, 808), (455, 806), (450, 720)]],
             "lean": (8, -12), "ahead": (-54, 0), "crouch": (4, 44), "sway": 0, "roll": 1.5, "lift": 54, "bend": -1, "limbs": [
        arm("stand_down_901", FIST, (240, 320), (188, 497), (138, 740), 42, None, (-35, -45), (25, 25), cut=(210, 465)) | {"on": (470, 350), "rest": (8, 34), "size": 0.92},
        leg("beine_left_931", [(405, 600), (430, 600), (510, 640), (511, 665), (513, 700), (530, 735), (536, 790), (526, 835), (528, 880), (525, 907), (360, 916), (323, 885), (335, 843), (393, 833), (400, 822), (413, 770), (403, 750), (400, 700)],
            (480, 620), (464, 722), (460, 862), (460, 912), (60, 62), (124, 0), 0, [(320, 835), (392, 843), (395, 856), (430, 872), (470, 880), (526, 870), (540, 870), (540, 930), (320, 930)]),
        leg("beine_left_931", [(511, 640), (545, 590), (640, 570), (661, 640), (661, 690), (666, 780), (670, 830), (682, 845), (697, 866), (713, 878), (713, 930), (700, 947), (565, 967), (526, 947), (533, 915), (563, 905), (566, 870), (573, 863), (560, 790), (543, 782), (537, 742), (530, 722), (513, 700)],
            (600, 610), (598, 742), (638, 885), (638, 935), (62, 66), (124, 0), 1, [(515, 900), (562, 900), (568, 908), (600, 916), (650, 918), (715, 902), (725, 902), (725, 975), (515, 975)]),
        "trunk",
        arm("stand_left_921", [(585, 447), (700, 410), (700, 455), (720, 480), (722, 520), (712, 618), (745, 612), (764, 648), (764, 692), (750, 700), (750, 795), (768, 800), (764, 832), (755, 862), (680, 874), (606, 852), (600, 800), (605, 700), (563, 682), (568, 620), (580, 600), (580, 565), (595, 550), (598, 490), (620, 480)],
            (616, 345), (652, 456), (680, 760), 52,
            [(588, 205), (635, 215), (640, 290), (660, 240), (685, 240), (685, 290), (690, 320), (695, 370), (702, 408), (580, 445), (558, 410), (538, 375), (538, 330), (560, 300), (600, 285)], (-95, -165), (38, 48), (1.0, 1.05), cut=(645, 442)) | {"on": (614, 358)}]},
    "up_left": {"body": "stand_up_left_901", "mid": 540, "ground": 910, "hip": (555, 590), "cloth": 520, "low": 90, "tips": -9,
                "away": [[(120, 440), (316, 440), (390, 480), (440, 484), (440, 560), (396, 600), (396, 612), (420, 632), (470, 644), (533, 650), (536, 703), (578, 687), (592, 683), (594, 740), (636, 713), (644, 749), (670, 736), (692, 701), (712, 691), (712, 640), (900, 640), (900, 1000), (120, 1000)],
                         [(718, 364), (797, 336), (900, 300), (900, 640), (738, 640), (742, 604), (735, 560), (722, 500), (717, 440)]],
                "patches": [("rumpf_up_left_921", [(388, 478), (442, 478), (442, 648), (420, 634), (396, 618), (394, 598), (397, 572), (409, 551), (398, 521), (388, 494)])],
                "lean": (6, -8), "ahead": (-34, -20), "crouch": (4, 38), "sway": 12, "roll": 2.5, "lift": 48, "bend": -1, "limbs": [
        arm("stand_up_left_901", [(718, 362), (795, 337), (800, 395), (830, 420), (837, 510), (837, 540), (815, 592), (775, 607), (738, 597), (735, 560), (720, 500), (715, 440), (725, 430)],
            (712, 262), (777, 415), (780, 580), 50,
            None, (-35, -55), (10, 16), (1.0, 0.92), cut=(755, 385)),
        leg("stand_up_left_901", [(543, 745), (572, 745), (572, 700), (705, 700), (712, 770), (727, 795), (724, 830), (655, 862), (600, 835), (572, 790)],
            (650, 640), (641, 725), (650, 800), (650, 850), (66, 70), (84, 40), 0, [(545, 745), (572, 748), (578, 795), (620, 822), (680, 820), (712, 790), (740, 785), (740, 870), (545, 870)]),
        leg("stand_up_left_901", [(398, 600), (532, 640), (537, 700), (530, 755), (562, 785), (602, 850), (622, 880), (617, 925), (520, 960), (358, 870), (360, 820), (425, 810), (412, 770), (425, 745), (392, 700)],
            (475, 635), (484, 748), (525, 872), (525, 922), (62, 76), (84, 40), 1, [(345, 805), (432, 808), (440, 840), (455, 884), (493, 905), (545, 893), (603, 862), (640, 850), (640, 970), (345, 970)]),
        "trunk",
        arm("stand_up_left_901", [(335, 457), (440, 482), (415, 535), (400, 575), (390, 620), (374, 630), (355, 667), (298, 672), (298, 715), (285, 742), (215, 754), (168, 710), (153, 665), (170, 635), (198, 600), (198, 560), (215, 538), (255, 543), (300, 508), (320, 505)],
            (405, 385), (355, 540), (235, 690), 52,
            [(370, 258), (400, 270), (415, 248), (437, 255), (434, 330), (470, 345), (487, 385), (482, 430), (474, 482), (390, 477), (316, 442), (323, 405), (330, 380), (340, 350), (370, 335), (368, 310)], (70, 130), (22, 32), (1.0, 0.94), cut=(378, 500))]},
    "up": {"body": "stand_up_901", "mid": 545, "ground": 938, "hip": (545, 590), "cloth": 520, "low": 90, "tips": 9,
           "away": [[(-60, 400), (203, 420), (285, 465), (357, 474), (362, 500), (378, 535), (385, 560), (372, 690), (335, 710), (335, 1100), (-60, 1100)], [(1100, 400), (857, 412), (815, 449), (725, 474), (716, 500), (700, 535), (700, 560), (716, 690), (775, 730), (775, 1100), (1100, 1100)],
                    [(330, 703), (465, 708), (455, 776), (510, 783), (515, 813), (560, 821), (600, 821), (634, 807), (634, 727), (718, 724), (780, 724), (780, 960), (330, 960)]],
           "lean": (4, -4), "ahead": (0, -22), "crouch": (4, 34), "sway": 22, "roll": 3.5, "lift": 42, "bend": 0, "limbs": [
        leg("stand_up_901", [(382, 700), (470, 705), (464, 780), (472, 800), (486, 860), (480, 892), (470, 944), (343, 944), (339, 860), (360, 848), (368, 790)],
            (428, 640), (417, 792), (412, 872), (412, 922), (50, 62), (0, 34), 0, [(330, 888), (410, 886), (490, 892), (490, 950), (330, 950)]),
        leg("stand_up_901", [(628, 725), (714, 728), (717, 785), (735, 815), (752, 840), (752, 944), (615, 947), (602, 892), (600, 850), (620, 838), (628, 790)],
            (674, 640), (675, 798), (677, 885), (677, 935), (54, 66), (0, 34), 1, [(595, 895), (620, 908), (680, 913), (740, 900), (760, 892), (760, 955), (595, 955)]),
        arm("stand_up_901", [(235, 452), (335, 472), (315, 510), (292, 548), (297, 640), (280, 692), (250, 710), (240, 737), (218, 745), (216, 790), (180, 800), (73, 772), (68, 730), (83, 655), (98, 655), (96, 620), (113, 538), (180, 536), (215, 515)],
            (300, 350), (242, 545), (160, 740), 44,
            None, (80, 160), (-14, -20), (1.0, 0.88), cut=(268, 505)),
        arm("stand_up_901", [(722, 470), (835, 442), (857, 510), (880, 510), (907, 520), (952, 620), (950, 727), (885, 744), (830, 737), (818, 700), (793, 670), (778, 560), (745, 510)],
            (775, 350), (828, 550), (880, 690), 44,
            None, (-30, -55), (12, 20), (1.0, 0.95), cut=(800, 500)),
        "trunk"]}}}}


def stones(q, pic, xs, ys):
    """The limb, cut through its joints: every stone keeps a round end that turns in the next one."""
    at = [np.array(p, float) for p in q["at"]]
    along = [(b - a) / np.linalg.norm(b - a) for a, b in zip(at, at[1:])]
    out = []
    for i in range(len(along)):
        keep = np.ones(xs.shape, np.float32)
        for j, sign in ((i, 1), (i + 1, -1)):
            if 0 < j < len(along):
                n = along[j - 1] + along[j]
                n = n / np.linalg.norm(n)
                x, y = xs - PAD - at[j][0], ys - PAD - at[j][1]
                beyond = sign * (x * n[0] + y * n[1])
                round_end = smooth(q["r"][j] - 3 - np.hypot(x, y) + 0.5)
                if j == 2 and q.get("foot"):        # the band round the ankle goes over the foot
                    foot = mask(q["foot"], 0.6)
                    keep = keep * (np.maximum(foot, round_end) if sign > 0 else 1 - foot)
                else:
                    keep = keep * np.maximum(smooth(beyond + 0.5), round_end)
        out.append(lay(pic * keep[..., None]))
    return out


def carved(path, only, ink):
    """Cut free along the black outline: his stones are as grey as the ground, but the ground does not get past the ink."""
    a = np.asarray(Image.open(path).convert("RGB")).astype(np.float32)
    areas, _ = ndimage.label(a @ np.array((0.3, 0.59, 0.11), np.float32) >= ink)
    border = np.unique(np.concatenate([areas[0], areas[-1], areas[:, 0], areas[:, -1]]))
    figure = ~np.isin(areas, border[border > 0]) & (mask(only)[PAD:PAD + 1024, PAD:PAD + 1024] >= 0.5)
    pieces, _ = ndimage.label(figure, np.ones((3, 3)))
    big = np.bincount(pieces[pieces > 0])
    alpha = ndimage.gaussian_filter(np.isin(pieces, np.flatnonzero(big > 0.05 * big.max())).astype(np.float32), 0.6)[..., None]
    return np.concatenate([a / 255 * alpha, alpha], -1)


class Guard(tueren.Door):
    def __init__(self, guard, folder, view):
        self.boss, self.v = guard, guard["views"][view]
        v = self.v
        ys, xs = np.mgrid[:SIDE, :SIDE].astype(np.float32)
        body = self.standing(folder / f"{v['body']}.png")
        if "solid" in v:
            whole = np.ones((SIDE, SIDE, 4), np.float32)
            whole[PAD:PAD + 1024, PAD:PAD + 1024, :3] = np.asarray(Image.open(folder / f"{v['body'].split('!')[0]}.png").convert("RGB")).astype(np.float32) / 255
            line = Image.new("L", (4096, 4096))
            ImageDraw.Draw(line).line([(4 * x, 4 * y) for x, y in v["ink"]], fill=255, width=22, joint="curve")
            whole[PAD:PAD + 1024, PAD:PAD + 1024, :3] *= 1 - 0.92 * np.asarray(line.resize((1024, 1024), Image.LANCZOS)).astype(np.float32)[..., None] / 255
            body = onto(body, whole * mask(v["solid"], 0.8)[..., None])
        for where in v.get("away", []):
            body = body * (1 - mask(where, 0.6))[..., None]
        for name, where in v.get("patches", []):
            body = onto(body, self.standing(folder / f"{name}.png", where))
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
                if q.get("mirror"):
                    x, y = q["mirror"][0] + PAD, q["mirror"][1] + PAD
                    pic[:y, x:2 * x - PAD] = pic[:y, x:PAD:-1]
                if q["cut"]:
                    pic = drawn_out(pic, q["at"][0], q["cut"], xs, ys)
                ball = lay(self.toned(self.standing(folder / f"{q['pic']}.png", q["ball"]))) if q["ball"] else None
                q = (q, stones(q, self.toned(pic), xs, ys), ball)
            self.limbs.append(q)
        self.ys, self.xs = lay(ys), lay(xs)

    @staticmethod
    def standing(path, only=WHOLE):
        name, _, ink = path.stem.partition("!")     # "picture!86": there his outline is lighter, darker than 86
        path, ink = path.parent / f"{name}.png", int(ink or INK)
        kept = path.parent / "schnitt" / f"w{name}_{path.stat().st_mtime_ns}_{zlib.crc32(repr((only, ink)).encode())}.npy"
        if not kept.exists():
            kept.parent.mkdir(exist_ok=True)
            np.save(kept, carved(path, only, ink).astype(np.float16))
        pic = np.zeros((SIDE, SIDE, 4), np.float32)
        pic[PAD:PAD + 1024, PAD:PAD + 1024] = np.load(kept)
        return pic

    def leaned(self, at, lean, by):
        r, hip = math.radians(lean), self.v["hip"]
        x, y = at[0] - hip[0], at[1] - hip[1]
        return np.array((hip[0] + math.cos(r) * x - math.sin(r) * y + by[0], hip[1] + math.sin(r) * x + math.cos(r) * y + by[1]))

    def trunk(self, pic, lean, by, sway, fall):
        r, (hx, hy) = math.radians(lean), self.v["hip"]
        x, y = self.xs - PAD - hx - by[0], self.ys - PAD - hy - by[1]
        px, py = math.cos(r) * x + math.sin(r) * y, -math.sin(r) * x + math.cos(r) * y
        low = (py + hy - self.v["cloth"]).clip(min=0)
        px, py = px - sway * (low / 200).clip(0, 1.5) ** 1.5, py + low * (1 / (self.v.get("short", 1) * (1 - 0.8 * fall)) - 1)      # what lies on the ground does not hang
        return boss.sampled(pic, py + hy + PAD, px + hx + PAD)

    def stone(self, pic, a, b, a2, b2, size=1.0):
        """The stone from a to b now goes from a2 to b2: turned, and longer or shorter, but not wider unless size says so."""
        d, d2 = np.subtract(b, a), np.subtract(b2, a2)
        r = math.atan2(d2[1], d2[0]) - math.atan2(d[1], d[0])
        d, long = d / np.linalg.norm(d), np.linalg.norm(d2) / np.linalg.norm(d)
        x, y = self.xs - PAD - float(a2[0]), self.ys - PAD - float(a2[1])
        px, py = (math.cos(r) * x + math.sin(r) * y) / size, (-math.sin(r) * x + math.cos(r) * y) / size
        less = (px * float(d[0]) + py * float(d[1])).clip(min=0) * (size / long - 1)
        return boss.sampled(pic, py + less * float(d[1]) + a[1] + PAD, px + less * float(d[0]) + a[0] + PAD)

    def dark(self, at, r):
        """The shadow inside a joint, seen where two stones open."""
        return smooth_t(r - torch.hypot(self.xs - PAD - float(at[0]), self.ys - PAD - float(at[1])) + 0.5)[..., None] * self.ink

    def kneed(self, q, hip, ankle):
        """Where the knee is."""
        a, b, c = (np.array(p, float) for p in q["at"][:3])
        if not self.v["bend"]:                      # it gives way toward us: only shorter
            d, d2 = c - a, ankle - hip
            r, k = math.atan2(d2[1], d2[0]) - math.atan2(d[1], d[0]), np.linalg.norm(d2) / np.linalg.norm(d)
            x, y = b - a
            return hip + k * np.array((math.cos(r) * x - math.sin(r) * y, math.sin(r) * x + math.cos(r) * y))
        one, two, d = np.linalg.norm(b - a), np.linalg.norm(c - b), np.linalg.norm(ankle - hip)
        u = (ankle - hip) / d
        if d >= one + two - 0.5:
            return hip + u * d * one / (one + two)
        x = (d * d + one * one - two * two) / (2 * d)
        return hip + u * x + self.v["bend"] * math.sqrt(max(0.0, one * one - x * x)) * np.array((u[1], -u[0]))

    def pose(self, by=(0.0, 0.0), lean=0.0, arms=((0, 0), (0, 0)), big=(1.0, 1.0), feet=((0, 0), (0, 0)), sway=0.0, fire=0.0, fall=0.0):
        """by: how far the hips move, arms: degrees clockwise of upper arm and forearm, big: the forearms, feet: how far they
        are from where they stand, fire: his eyes, less than nothing: they go out, fall: 0 whole to 1 a heap of stones."""
        self.ink = torch.tensor((0.055, 0.05, 0.055, 1.0), device=ON)
        out, count = torch.zeros((SIDE, SIDE, 4), device=ON), {"arm": 0, "leg": 0}
        for q in self.limbs:
            if q == "trunk":
                pic = self.trunk(self.shining(fire), lean, by, sway, fall)
                out = over(out, self.fallen(pic, self.leaned(self.v["hip"], lean, by), fall, trunk=True))
                continue
            p, pics, ball = q
            n = count[p["kind"]]
            count[p["kind"]] += 1
            root = self.leaned(p.get("on", p["at"][0]), lean, by)
            if p["kind"] == "leg":
                ankle = np.array(p["at"][2], float) + feet[n]
                there = [root, self.kneed(p, root, ankle), ankle, ankle + np.subtract(p["at"][3], p["at"][2])]
                sizes = (1.0, 1.0, 1.0)
            else:
                there = [root]
                sizes = (p["size"], p["size"] * big[n])
                for i, size in enumerate(sizes):
                    d, r = np.subtract(p["at"][i + 1], p["at"][i]) * size, math.radians(lean + p["rest"][i] + arms[n][i])
                    there.append(there[-1] + (math.cos(r) * d[0] - math.sin(r) * d[1], math.sin(r) * d[0] + math.cos(r) * d[1]))
            if fall < 0.2:
                for j in range(1, len(there) - 1):
                    out = over(out, self.dark(there[j], min(26, 0.6 * p["r"][j])))
            for i in ((2, 0, 1) if p["kind"] == "leg" else (0, 1)):
                pic = pics[i]
                out = over(out, self.fallen(self.stone(pic, p["at"][i], p["at"][i + 1], there[i], there[i + 1], sizes[i]), (there[i] + there[i + 1]) / 2, fall))
            if ball is not None:
                pic = self.placed(ball, p["at"][0], lean, by=(root[0] - p["at"][0][0], root[1] - p["at"][0][1]))
                out = over(out, self.fallen(pic, self.leaned(self.v["hip"], lean, by), fall, trunk=True))
        return self.small(out)

    def small(self, pic):
        """"grade": the light of the game made his pale stone white, so he is painted darker than he looks there."""
        return graded(super().small(pic), *self.boss["grade"])

    def fallen(self, pic, at, k, trunk=False):
        """One stone on its way down: it falls to the ground, rolls outward and stays there."""
        if k <= 0:
            return pic
        out, low = np.sign(at[0] - self.v["mid"]) or 1.0, self.v["ground"] - (self.v["low"] if trunk else 45)
        far = 0.0 if trunk else (40 + 0.35 * abs(at[0] - self.v["mid"])) * k
        down = max(0.0, low - at[1]) * min(1.0, k * 1.05) ** 2
        turn = (self.v["tips"] if trunk else out * 75) * k ** 1.5
        return self.placed(pic, (float(at[0]), float(at[1])), turn, by=(float(out * far), float(down)))

    def shining(self, fire):
        """The trunk with eyes that flare up and shine on the stone round them, or go out."""
        pic = self.body
        if abs(fire) <= 0.01 or self.eyes is None:
            return pic
        rgb, a, hot = pic[..., :3], pic[..., 3:], self.eyes[..., 3]
        if fire < 0:
            return torch.cat([rgb * (1 + 0.93 * fire * hot)[..., None], a], -1)
        soft = hot[None, None]
        for _ in range(3):
            soft = torch.nn.functional.avg_pool2d(soft, (35, 1), 1, (17, 0))
            soft = torch.nn.functional.avg_pool2d(soft, (1, 35), 1, (0, 17))
        rgb = rgb + (a - rgb) * (hot * fire * 0.35)[..., None] + lay(np.array(self.boss["fire"])) * a * (soft[0, 0] * fire * 0.7)[..., None]
        return torch.cat([torch.minimum(rgb, a), a], -1).clip(0, 1)


def smooth_t(t):
    t = t.clip(0, 1)
    return t * t * (3 - 2 * t)


def walked(p, n, high):
    """How far a foot is from where it stands in picture n of the walk: half the time it stands and is carried back, then it
    is lifted forward and stamped down."""
    t = (n / STEPS + 0.5 * p["phase"]) % 1
    back, lift = (2 * t, 0.0) if t < 0.5 else (1 - float(smooth(np.float32(2 * t - 1))), math.sin(math.pi * (2 * t - 1)) ** 0.8)
    return p["step"][0] * (back - 0.5), p["step"][1] * (back - 0.5) - high * lift


def frames(name, folder, view, keys=False):
    w = Guard(GUARDS[name], folder, view)
    v = w.v
    legs, hands = ([q for q in v["limbs"] if q != "trunk" and q["kind"] == kind] for kind in ("leg", "arm"))
    ahead = np.array(v["ahead"], float)
    wave = [math.sin(2 * math.pi * n / STEPS) for n in range(STEPS)]
    out = []
    for n in range(STEPS):                          # he keeps his watch like a statue, only his eyes glimmer
        out.append(("idle", n, dict(by=(0, 2.5 + 2.5 * wave[n]), arms=((0.8 * wave[n - 1], 1.2 * wave[n - 2]), (-0.8 * wave[n - 1], -1.2 * wave[n - 2])), sway=6 * wave[n - 1], fire=-0.62 - 0.3 * wave[n])))
    if view == "down":                              # he rises: a jolt, his eyes catch fire, he heaves his arms up
        for n in range(8):
            k = float(smooth(np.float32(n / 6)))
            shake = 5 * (-1) ** n * (1 - n / 8)
            spread = 16 * math.sin(math.pi * k)
            out.append(("awaken", n, dict(by=(shake, 26 * math.sin(math.pi * min(1, k * 1.1)) + 2), arms=((spread, spread * 1.6), (-spread, -spread * 1.6)), sway=shake * 1.5, fire=-0.9 + 1.9 * k if n < 7 else 0.6)))
    for n in range(STEPS):                          # he sways over the foot that stands and drops onto the one he puts down
        drop = max(0.0, math.cos(4 * math.pi * n / STEPS)) * v.get("drop", 16)
        out.append(("walk", n, dict(by=(v["sway"] * wave[n], drop), lean=v["roll"] * wave[n], arms=tuple((s * 9 * wave[n - 1], s * 14 * wave[n - 2]) for s in (1, -1 if v["bend"] else 1)),
                                    feet=[walked(p, n, v["lift"]) for p in legs], sway=-10 * wave[n - 1], fire=0.2)))
    for n in range(STEPS):
        k, up = abs(BLOW[n]), BLOW[n] < 0
        out.append(("attack", n, dict(by=tuple(ahead * LUNGE[n] + (0, v["crouch"][int(up)] * k)), lean=v["lean"][int(up)] * k, arms=[tuple(k * t for t in p["turn"][int(up)]) for p in hands],
                                      big=[1 + (p["big"][int(up)] - 1) * k for p in hands], sway=12 * LUNGE[n], fire=FIRE[n])))
    out.append(("hurt", 0, dict(by=tuple(-ahead * 0.5 + (0, 12)), lean=v["lean"][0] * 1.1, arms=((14, 26), (-14, -26)), sway=-14, fire=-0.4)))
    for n, k in enumerate(FALL):
        out.append(("death", n, dict(by=(0, 60 * min(1, 4 * k)), lean=v["lean"][0] * 0.6, arms=((8, 14), (-8, -14)), fire=-min(1.0, 0.4 + k), fall=k)))
    if keys:
        pick = [("idle", 0), ("walk", 1), ("walk", 6), ("attack", 3), ("attack", 5), ("death", 2), ("death", 5)]
        out = [q for q in out if q[:2] in pick]
    done = [(f"{action}_{view}", n, w.pose(**how)) for action, n, how in out]
    print(view, len(done), flush=True)
    return done


def outlines(guard, folder):
    """The outlines round the limbs, over the pictures they are cut out of."""
    views = {}
    for view, v in guard["views"].items():
        for k, q in enumerate(q for q in v["limbs"] if q != "trunk"):
            shown = [q | {"root": a, "tip": b} for a, b in zip(q["at"], q["at"][1:])]
            if q["ball"]:
                shown.append(shown[0] | {"outline": q["ball"]})
            views.setdefault(f"{view}_{q['pic']}", {"pic": q["pic"], "parts": []})["parts"] += shown
    boss.outlines({"views": views}, folder)


if __name__ == "__main__":
    boss.main(GUARDS, frames, outlines)
