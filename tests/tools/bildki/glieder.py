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
LIMBS["glasskorpion"] = {
    "down": {
        "pic": "stand_down_702", "scale": 0.6, "mid": (512, 807), "ahead": (0, 34),
        "legs": [
            (0.0, [(125, 628), (190, 580), (245, 490), (290, 440), (330, 422), (350, 427), (428, 540), (414, 600), (362, 552), (328, 470), (308, 490), (210, 608), (170, 630)],
             [(415, 575), (335, 435), (240, 530), (138, 620)]),
            (0.5, [(414, 602), (352, 545), (340, 533), (315, 545), (262, 620), (243, 710), (200, 875), (225, 872), (260, 830), (290, 727), (302, 650), (338, 592), (370, 640), (412, 664)],
             [(412, 635), (340, 545), (280, 650), (212, 870)]),
            (0.5, [(598, 545), (690, 430), (712, 433), (745, 480), (775, 520), (877, 620), (870, 637), (818, 637), (737, 542), (704, 468), (658, 548), (612, 602)],
             [(607, 580), (700, 440), (765, 525), (870, 628)]),
            (0.0, [(612, 604), (658, 548), (682, 538), (702, 550), (747, 625), (772, 720), (822, 885), (808, 890), (763, 837), (713, 690), (670, 592), (640, 650), (612, 664)],
             [(612, 635), (680, 548), (735, 650), (815, 885)])],
        "claws": [(1, [(420, 688), (440, 735), (405, 752), (430, 870), (422, 900), (482, 965), (470, 974), (380, 952), (294, 850), (298, 780), (345, 693), (385, 683)], (425, 712)),
                  (-1, [(600, 688), (585, 738), (620, 752), (610, 870), (600, 905), (561, 955), (570, 967), (640, 952), (730, 850), (727, 780), (692, 698), (640, 683)], (600, 712))],
        "tail": ([(465, 45), (570, 45), (570, 386), (470, 394)], [(520, 388), (520, 328), (520, 268), (518, 185), (513, 58)]),
        "strike": {"back": 1.2, "hit": -1.2}},
    "up": {
        "pic": "leib_up", "tail_pic": "schwanz", "tail_at": ((512, 705), 0, 0.92), "scale": 0.6, "mid": (512, 838), "ahead": (0, -34), "claws_first": True,
        "legs": [
            (0.0, [(418, 520), (397, 468), (352, 406), (330, 413), (283, 480), (262, 515), (215, 605), (170, 637), (210, 642), (245, 627), (300, 502), (330, 457), (352, 528), (367, 537), (404, 602), (414, 570)],
             [(412, 560), (343, 415), (280, 500), (178, 630)]),
            (0.5, [(404, 605), (367, 540), (350, 523), (320, 543), (285, 600), (248, 700), (213, 830), (176, 882), (210, 877), (247, 845), (302, 725), (322, 612), (340, 607), (400, 692), (422, 692), (412, 620)],
             [(412, 680), (350, 535), (285, 700), (182, 878)]),
            (0.5, [(612, 530), (642, 480), (690, 418), (714, 430), (747, 490), (767, 535), (834, 640), (790, 644), (763, 632), (710, 502), (700, 467), (677, 535), (615, 606)],
             [(615, 570), (695, 425), (740, 510), (830, 638)]),
            (0.0, [(618, 602), (670, 538), (692, 543), (732, 615), (767, 705), (792, 830), (824, 888), (812, 893), (763, 848), (718, 720), (698, 640), (682, 602), (650, 662), (600, 697)],
             [(605, 685), (680, 545), (735, 700), (818, 888)])],
        "claws": [(-1, [(425, 522), (412, 430), (425, 412), (452, 365), (440, 345), (422, 300), (400, 298), (320, 333), (276, 400), (284, 467), (345, 405), (397, 470)], (420, 500)),
                  (1, [(600, 517), (623, 430), (613, 407), (583, 360), (590, 350), (608, 306), (635, 303), (702, 345), (737, 410), (734, 460), (700, 423), (642, 480)], (607, 505))],
        "strike": {"back": 0.55, "hit": 1.55}},
    "left": {
        "pic": "stand_left_702", "scale": 0.6, "mid": (560, 920), "ahead": (-42, 0),
        "legs": [
            (0.0, [(385, 662), (414, 675), (380, 752), (345, 770), (310, 777), (316, 745), (350, 720)], [(400, 665), (365, 735), (318, 768)]),
            (0.5, [(485, 650), (522, 650), (522, 765), (502, 900), (510, 990), (495, 988), (463, 945), (460, 760)], [(505, 660), (492, 765), (483, 900), (502, 985)]),
            (0.0, [(598, 692), (627, 690), (642, 712), (667, 745), (655, 755), (608, 730)], [(610, 692), (625, 720), (658, 745)]),
            (0.5, [(710, 620), (737, 622), (774, 740), (782, 885), (800, 955), (790, 965), (743, 900), (723, 745), (710, 650)],
             [(720, 630), (745, 745), (765, 885), (793, 955)])],
        "claws": [(-1, [(55, 660), (130, 653), (190, 648), (235, 626), (260, 650), (280, 685), (250, 707), (165, 724), (95, 707)], (264, 668)),
                  (1, [(28, 600), (58, 530), (140, 443), (228, 406), (252, 425), (250, 480), (232, 507), (180, 514), (132, 554), (105, 577), (50, 664)], (245, 450))],
        "tail": ([(776, 438), (830, 400), (840, 360), (855, 200), (780, 200), (780, 20), (960, 20), (960, 480), (880, 522), (812, 588), (808, 500)],
                 [(795, 507), (850, 455), (890, 395), (908, 345), (912, 265), (893, 170), (815, 110)]),
        "strike": {"turn_back": 34, "turn": -104, "hit": 1.35}},
    "down_left": {
        "pic": "stand_down_left_0", "scale": 0.75, "mid": (560, 830), "ahead": (-24, 18),
        "legs": [
            (0.0, [(558, 625), (580, 640), (562, 700), (532, 790), (500, 860), (470, 887), (443, 902), (438, 890), (473, 850), (498, 770), (530, 700), (546, 640)],
             [(568, 635), (545, 700), (505, 800), (447, 893)]),
            (0.5, [(653, 582), (674, 580), (702, 630), (729, 705), (742, 790), (760, 820), (752, 840), (728, 810), (713, 715), (688, 660), (660, 610)],
             [(665, 590), (700, 680), (720, 770), (753, 830)]),
            (0.0, [(726, 530), (747, 530), (792, 615), (827, 700), (864, 718), (858, 730), (813, 724), (763, 640), (733, 565)],
             [(738, 540), (775, 625), (815, 705), (858, 720)])],
        "claws": [(-1, [(256, 780), (330, 743), (398, 660), (440, 642), (462, 642), (470, 625), (488, 638), (480, 680), (465, 692), (390, 767), (310, 794)], (476, 648)),
                  (1, [(158, 700), (173, 640), (228, 575), (280, 540), (307, 550), (314, 580), (307, 607), (257, 662), (207, 700), (210, 760), (163, 720)], (312, 575))],
        "tail": ([(650, 403), (690, 368), (700, 260), (660, 305), (600, 312), (600, 150), (792, 150), (792, 360), (747, 440), (708, 487), (697, 440)],
                 [(684, 443), (712, 405), (738, 347), (750, 281), (735, 215), (684, 190), (648, 210), (614, 298)]),
        "strike": {"turn_back": 40, "turn": -92, "hit": 1.4}},
    "up_left": {
        "pic": "leib_up_left", "tail_pic": "schwanz", "tail_at": ((505, 590), -10, 1.0), "scale": 0.645, "mid": (440, 765), "ahead": (-24, -18),
        "legs": [
            (0.0, [(395, 592), (320, 546), (268, 526), (243, 530), (213, 615), (222, 640), (222, 712), (201, 755), (210, 777), (247, 745), (252, 640), (264, 565), (305, 582), (320, 570), (345, 580)],
             [(375, 580), (258, 535), (235, 640), (210, 765)]),
            (0.5, [(398, 594), (340, 580), (318, 570), (302, 590), (316, 712), (370, 838), (386, 872), (415, 899), (414, 862), (394, 825), (364, 735), (360, 695), (340, 620), (390, 648), (440, 642), (432, 600)],
             [(425, 620), (318, 580), (340, 710), (410, 890)]),
            (0.5, [(540, 428), (563, 340), (580, 333), (630, 348), (702, 358), (694, 377), (665, 392), (590, 377), (587, 380), (584, 455)], [(560, 440), (575, 345), (690, 365)]),
            (0.0, [(572, 520), (590, 425), (608, 416), (690, 453), (728, 478), (842, 535), (837, 550), (800, 564), (783, 557), (713, 520), (660, 500), (620, 462), (607, 510), (580, 550)],
             [(580, 535), (605, 425), (720, 495), (835, 545)])],
        "claws": [(-1, [(324, 490), (262, 460), (272, 440), (264, 383), (225, 370), (180, 383), (136, 480), (150, 517), (205, 540), (255, 512), (320, 532)], (325, 508)),
                  (1, [(500, 416), (497, 358), (478, 347), (440, 347), (308, 347), (306, 325), (330, 278), (410, 234), (460, 234), (522, 285), (542, 310), (537, 350), (534, 427)], (515, 418))],
        "strike": {"back": 0.55, "hit": 1.4, "turn_back": 14, "turn": -38}}}

# How a creature moves, where it is not as above: "turn" is the tail in the eight pictures of the attack (the fourth is on
# its way over), "go" the body, "open" how far the pincers open, "lift" of a claw in the walk; "tone": the views are drawn
# to the colour of the chosen picture.
MANNER = {"tempelskorpion": {"turn": TURN, "go": LUNGE, "open": 9, "lift": LIFT, "tone": True},
          "glasskorpion": {"turn": (-0.6, -1.0, -1.0, 0.35, 1.0, 0.92, 0.55, 0.2), "go": (-0.4, -0.9, -1.1, 0.2, 1.3, 1.2, 0.7, 0.25),
                           "open": 17, "lift": 46, "tone": False}}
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
        self.how = MANNER[figure]
        self.v = v = at_size(LIMBS[figure][view])
        chosen = self.skin(self.wide(folder / "stand_down_left_0.png")) if self.how["tone"] else None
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
        if colour is None:
            return a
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
        far = []
        for a, b in zip(joints, joints[1:]):        # a curled tail comes back beside itself: a pixel belongs to what is near
            d, size = np.subtract(b, a), math.dist(a, b)
            t = np.clip(((xs - a[0] - PAD) * d[0] + (ys - a[1] - PAD) * d[1]) / size ** 2, 0, 1)
            far.append(np.hypot(xs - a[0] - PAD - t * d[0], ys - a[1] - PAD - t * d[1]))
        nearest = np.argmin(far, 0)
        for i in range(count):
            where = np.abs(nearest - i) <= 1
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
                fx, fy = ahead[0] * s, ahead[1] * s - self.how["lift"] * FINE * up
            leg = np.roll(leg, (round(body[1]), round(body[0])), (0, 1))
            layers.append(swung(leg, np.roll(t, (round(body[1]), round(body[0])), (0, 1)), fx - round(body[0]), fy - round(body[1])))
        moved = np.roll(self.body, (round(body[1]), round(body[0])), (0, 1))
        pincers = [turned(claw, root, side * claws, body) for side, claw, root in self.claws]
        behind = self.v["ahead"][1] > 0 and longer > 0 and self.v["ahead"][0] == 0      # seen from the front the tail is behind
        plates, first = self.tail_at(tail, longer, body), self.v.get("claws_first")
        whole = over(np.zeros_like(self.body), *(plates if behind else []), *(pincers if first else []), *layers,
                     *([] if behind else plates[:1]), moved, *([] if first else pincers),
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
                for turn, go, wide in zip(w.how["turn"], w.how["go"], OPEN):
                    if turn < 0:
                        degrees, longer = hit.get("turn_back", 0) * -turn, 1 + (hit.get("back", 1) - 1) * -turn
                    else:                           # it does not shrink through nothing: long until it has whipped over
                        degrees, longer = hit.get("turn", 0) * turn, hit.get("hit", 1) if turn > 0.5 else 1.0
                        longer = 1 + (longer - 1) * turn if longer > 0 else longer
                    pics.append(w.pose(None, tuple(ahead * go), w.how["open"] * wide, degrees, longer))
            elif action == "hurt":
                pics = [w.pose(None, tuple(-ahead * 0.7 + (0, 4)), 12, 14, 0.94)]
            else:
                pics = [dropped(w.pose(None, (0, 14), 10, 16, 0.92), 0.94), dropped(w.pose(None, (0, 30), 18, 34, 0.8), 0.84),
                        dropped(w.pose(None, (0, 40), 24, 50, 0.7), 0.72)]
            out += [(f"{action}_{view}", n, wesen.small(p)) for n, p in enumerate(pics)]
    return out
