"""The Erzrivale, the knight without a face (user 26.12.2026: choice A), cut into pieces that the game moves
(godot/scripts/view/rival_figure.gd). Nothing is painted for a motion: helmet, trunk, arms, legs, cape and sword come out of one
painted picture per view, so he is the same knight in every moment, and a later meeting adds pieces.

    python tests/tools/bildki/ritter.py auftrag            the orders for male.py in C:/BildKI/bilder/ritter (views, then the rest)
    python tests/tools/bildki/ritter.py umriss [ansichten] the cuts and joints over the pictures, ORDNER/umriss.png
    python tests/tools/bildki/ritter.py teile  [ansichten] every piece alone on pink, ORDNER/teile.png
    python tests/tools/bildki/ritter.py atlas              rival.png and rival.json in FirstGame_ArtPack/bosses/rivale_2026-12

VIEWS[view], all in pixels of the painted pictures (1024): "mid" and "ground": where he stands; "side": 1 if the sword is in the
hand it is in seen from the front; "joints": how he stands painted; "pieces": name: piece(...); "order": from the farthest to the
nearest; the game lays the sword behind him or over him when it swings there.
"""
import json
import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, str(Path(__file__).resolve().parent))
import wesen  # noqa: E402

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "assets"))
import art_paths  # noqa: E402

FOLDER = Path("C:/BildKI/bilder/ritter")
HOME = art_paths.RIVAL_PAINTED
TALL, HEIGHT = 955, 580                             # his height in the painted pictures and in the game
K = HEIGHT / TALL
DARK = (11, 11, 14)                                 # the shadow between two plates
REACH, BLADE, SECOND = 304, 500, 62                 # shoulder to hand, hand to the point of the sword, one fist to the other


def piece(pic, outline, bone=None, balls=(), fill=(), edge=(), dim=()):
    """outline: round it in the picture pic; bone: from which joint to which it lies there (none: it goes with the trunk or the
    head); balls: (x, y, half as wide) dark joints under it; fill: dark outlines under it, what its neighbour hid;
    edge: a cut through cloth gets its dark line along these points; dim: (outline, share) a glare painted too bright."""
    return {"pic": pic, "outline": outline, "bone": bone, "balls": balls, "fill": fill, "edge": edge, "dim": dim}


FRONT = ["cape", "thigh_a", "shin_a", "boot_a", "thigh_b", "shin_b", "boot_b", "trunk", "head", "sword", "arm_a", "fore_a", "fist", "pad_a", "arm_b", "fore_b", "hand_b", "pad_b"]
SIDE = ["cape", "sword", "arm_a", "fore_a", "fist", "thigh_a", "shin_a", "boot_a", "thigh_b", "shin_b", "boot_b", "trunk", "head", "arm_b", "fore_b", "hand_b", "pad_b"]
BACK = ["sword", "arm_a", "fore_a", "fist", "arm_b", "fore_b", "hand_b", "thigh_a", "shin_a", "boot_a", "thigh_b", "shin_b", "boot_b", "trunk", "pad_a", "pad_b", "cape", "head"]

D, DL, L = "stand_down_0", "stand_down_left_701", "stand_left_701"

VIEWS = {
    "down": {"mid": 512, "ground": 945, "side": 1, "eye": (509, 123), "order": FRONT,
             "joints": {"hip": (500, 560), "neck": (512, 200), "shoulder_a": (412, 268), "elbow_a": (398, 412), "hand_a": (325, 556), "tip": (207, 1010),
                        "shoulder_b": (652, 262), "elbow_b": (682, 408), "hand_b": (698, 535), "hip_a": (440, 560), "knee_a": (424, 705), "ankle_a": (430, 885),
                        "hip_b": (590, 560), "knee_b": (616, 712), "ankle_b": (648, 902)},
             "pieces": {
        "head": piece(D, [(440, 15), (580, 15), (582, 112), (562, 168), (556, 180), (514, 217), (473, 189), (466, 160), (452, 112)]),
        "trunk": piece(D, [(474, 165), (556, 165), (590, 158), (640, 188), (668, 205), (690, 232), (694, 262), (676, 222), (655, 216), (622, 232), (597, 254), (603, 275), (620, 297), (614, 300), (618, 336),
                           (612, 372), (612, 400), (605, 470), (640, 478), (650, 500), (628, 506), (655, 595), (642, 632), (605, 622), (566, 598), (542, 580), (546, 668), (532, 663), (522, 672), (510, 676), (496, 693), (486, 681), (470, 673), (456, 661), (449, 662), (446, 580), (418, 600), (383, 626), (375, 616), (390, 560),
                           (412, 470), (432, 455), (430, 400), (440, 372), (434, 355), (422, 290), (421, 262), (412, 258), (400, 225), (412, 206), (428, 190), (446, 172)],
                       fill=[[(480, 120), (548, 120), (560, 200), (514, 230), (470, 200)]]),
        "arm_a": piece(D, [(384, 316), (400, 300), (424, 292), (436, 352), (440, 372), (430, 400), (432, 430), (403, 449), (350, 402), (356, 380), (374, 350)], ("shoulder_a", "elbow_a"), [(412, 268, 30), (398, 412, 30)], [[(384, 270), (440, 270), (436, 330), (384, 330)]]),
        "fore_a": piece(D, [(330, 376), (350, 401), (403, 449), (396, 480), (370, 512), (352, 538), (326, 531), (300, 522), (302, 508), (322, 450), (330, 415)], ("elbow_a", "hand_a"), [(326, 535, 17)]),
        "pad_a": piece(D, [(413, 210), (396, 226), (378, 280), (360, 322), (392, 322), (404, 306), (422, 288), (422, 262), (412, 256), (400, 226)]),
        "arm_b": piece(D, [(622, 312), (650, 314), (698, 320), (700, 360), (714, 392), (690, 402), (654, 446), (640, 412), (628, 380), (618, 340)], ("shoulder_b", "elbow_b"), [(655, 268, 32), (682, 408, 30)], [[(624, 270), (690, 270), (694, 330), (624, 330)]]),
        "fore_b": piece(D, [(738, 378), (700, 394), (652, 445), (664, 480), (676, 522), (670, 534), (720, 544), (722, 500), (726, 440)], ("elbow_b", "hand_b"), [(698, 530, 20)]),
        "hand_b": piece(D, [(674, 526), (722, 544), (724, 588), (705, 612), (672, 636), (664, 626), (668, 604), (652, 608), (656, 570)], ("elbow_b", "hand_b")),
        "pad_b": piece(D, [(655, 216), (622, 232), (596, 255), (604, 276), (620, 297), (633, 294), (652, 315), (706, 320), (694, 262), (682, 226), (672, 214)]),
        "thigh_a": piece(D, [(392, 590), (460, 560), (470, 640), (472, 705), (462, 703), (420, 680), (402, 652), (396, 640)], ("hip_a", "knee_a"), [(438, 700, 30)], [[(400, 520), (468, 520), (472, 640), (398, 640)]]),
        "shin_a": piece(D, [(400, 648), (424, 680), (470, 704), (470, 724), (484, 740), (482, 790), (464, 830), (462, 852), (472, 872), (456, 880), (440, 900), (424, 900), (408, 880), (372, 886), (392, 866), (400, 840), (404, 800), (400, 752), (368, 700)], ("knee_a", "ankle_a")),
        "boot_a": piece(D, [(376, 884), (408, 880), (424, 900), (440, 900), (456, 880), (468, 872), (472, 922), (440, 928), (400, 944), (312, 952), (330, 912)], ("knee_a", "ankle_a"), [(430, 882, 24)]),
        "thigh_b": piece(D, [(548, 560), (566, 598), (605, 622), (642, 632), (650, 690), (604, 656), (572, 706), (556, 640)], ("hip_b", "knee_b"), [(612, 700, 34)], [[(552, 520), (640, 520), (646, 640), (552, 640)]]),
        "shin_b": piece(D, [(604, 654), (666, 696), (656, 730), (672, 780), (668, 850), (692, 902), (686, 918), (652, 902), (612, 918), (606, 902), (614, 860), (600, 810), (584, 780), (580, 746), (562, 720)], ("knee_b", "ankle_b")),
        "boot_b": piece(D, [(614, 916), (652, 902), (686, 918), (708, 960), (704, 975), (672, 994), (626, 970), (612, 936)], ("knee_b", "ankle_b"), [(650, 905, 26)]),
        "cape": piece("umhang_down_901", [(300, 120), (900, 120), (900, 1000), (300, 1000)])}},
    "down_left": {"mid": 505, "ground": 945, "side": 1, "eye": (483, 131), "order": FRONT,
                  "joints": {"hip": (490, 560), "neck": (500, 200), "shoulder_a": (420, 268), "elbow_a": (404, 412), "hand_a": (337, 552), "tip": (98, 948),
                             "shoulder_b": (655, 262), "elbow_b": (690, 408), "hand_b": (704, 535), "hip_a": (440, 560), "knee_a": (424, 705), "ankle_a": (452, 885),
                             "hip_b": (585, 560), "knee_b": (580, 712), "ankle_b": (590, 918)},
                  "pieces": {
        "head": piece(DL, [(440, 25), (570, 25), (572, 100), (570, 162), (548, 172), (493, 217), (482, 205), (474, 170), (450, 128)]),
        "trunk": piece(DL, [(478, 160), (560, 160), (595, 158), (632, 178), (668, 194), (688, 222), (692, 262), (684, 236), (668, 218), (644, 218), (612, 236), (592, 254), (602, 278), (614, 298), (612, 330),
                            (620, 338), (610, 376), (604, 400), (604, 470), (644, 480), (652, 498), (638, 506), (662, 600), (634, 634), (590, 618), (556, 598), (532, 580), (533, 661), (513, 661), (506, 673), (498, 673), (489, 677), (475, 665), (460, 661), (449, 656), (446, 580), (424, 596), (392, 628), (384, 620), (408, 540),
                            (424, 470), (440, 456), (438, 400), (450, 372), (440, 352), (426, 300), (424, 262), (418, 252), (410, 222), (416, 208), (436, 196), (452, 172), (472, 168)],
                       fill=[[(470, 120), (548, 120), (556, 195), (500, 228), (468, 200)]]),
        "arm_a": piece(DL, [(396, 316), (410, 296), (426, 290), (438, 352), (446, 372), (438, 400), (440, 430), (420, 452), (364, 402), (374, 380), (388, 350)], ("shoulder_a", "elbow_a"), [(420, 268, 30), (404, 412, 30)], [[(392, 270), (444, 270), (440, 330), (394, 330)]]),
        "fore_a": piece(DL, [(348, 376), (366, 402), (421, 451), (410, 482), (384, 516), (366, 541), (340, 532), (316, 520), (320, 508), (338, 450), (346, 415)], ("elbow_a", "hand_a"), [(340, 533, 17)]),
        "pad_a": piece(DL, [(418, 206), (402, 226), (390, 280), (374, 322), (404, 323), (412, 306), (424, 284), (427, 262), (418, 254), (412, 226)]),
        "arm_b": piece(DL, [(614, 312), (650, 314), (700, 318), (702, 350), (722, 392), (700, 400), (660, 446), (650, 412), (630, 380), (612, 340)], ("shoulder_b", "elbow_b"), [(655, 268, 32), (690, 408, 30)], [[(624, 270), (692, 270), (698, 330), (620, 330)]]),
        "fore_b": piece(DL, [(746, 376), (702, 396), (656, 444), (668, 480), (680, 522), (674, 532), (726, 544), (728, 500), (736, 440)], ("elbow_b", "hand_b"), [(702, 530, 20)]),
        "hand_b": piece(DL, [(680, 524), (728, 544), (730, 588), (710, 612), (678, 636), (668, 626), (676, 604), (656, 608), (660, 570)], ("elbow_b", "hand_b")),
        "pad_b": piece(DL, [(645, 216), (612, 236), (590, 255), (600, 278), (614, 299), (628, 294), (648, 316), (710, 320), (694, 268), (684, 234), (668, 216)]),
        "thigh_a": piece(DL, [(400, 600), (450, 580), (470, 640), (480, 706), (464, 703), (424, 680), (406, 650), (402, 640)], ("hip_a", "knee_a"), [(440, 702, 30)], [[(404, 520), (468, 520), (476, 640), (404, 640)]]),
        "shin_a": piece(DL, [(404, 648), (430, 680), (474, 704), (478, 722), (496, 742), (500, 790), (486, 840), (500, 868), (480, 874), (458, 900), (440, 898), (420, 880), (398, 882), (424, 866), (432, 840), (430, 800), (416, 752), (378, 700)], ("knee_a", "ankle_a")),
        "boot_a": piece(DL, [(402, 880), (420, 880), (440, 898), (458, 900), (480, 874), (499, 868), (502, 920), (464, 928), (420, 938), (334, 942), (356, 908)], ("knee_a", "ankle_a"), [(452, 882, 24)]),
        "thigh_b": piece(DL, [(536, 560), (556, 598), (590, 618), (628, 632), (628, 690), (566, 654), (540, 700), (534, 640)], ("hip_b", "knee_b"), [(580, 700, 34)], [[(536, 520), (630, 520), (628, 640), (536, 640)]]),
        "shin_b": piece(DL, [(566, 652), (634, 698), (624, 724), (640, 770), (642, 810), (628, 860), (630, 905), (633, 940), (610, 934), (584, 914), (556, 942), (554, 932), (570, 890), (568, 830), (552, 790), (548, 744), (526, 716)], ("knee_b", "ankle_b")),
        "boot_b": piece(DL, [(562, 932), (584, 914), (612, 936), (628, 940), (628, 985), (606, 996), (572, 1006), (544, 984), (550, 960)], ("knee_b", "ankle_b"), [(592, 920, 24)]),
        "cape": piece("umhang_down_left_901", [(408, 120), (960, 120), (960, 1000), (394, 1000), (394, 780), (396, 700), (404, 330)], edge=[(408, 120), (404, 330), (396, 700), (394, 780), (394, 1000)])}},
    "left": {"mid": 540, "ground": 950, "side": 1, "eye": (466, 135), "order": SIDE,
             "joints": {"hip": (560, 560), "neck": (530, 195), "shoulder_a": (480, 278), "elbow_a": (440, 400), "hand_a": (352, 508), "tip": (110, 906),
                        "shoulder_b": (628, 256), "elbow_b": (676, 400), "hand_b": (672, 530), "hip_a": (500, 560), "knee_a": (468, 705), "ankle_a": (496, 880),
                        "hip_b": (590, 560), "knee_b": (604, 720), "ankle_b": (664, 908)},
             "pieces": {
        "head": piece(L, [(425, 30), (580, 30), (582, 158), (548, 176), (520, 192), (470, 225), (462, 222), (440, 160), (436, 120)], fill=[[(457, 115), (500, 112), (500, 162), (457, 158)]]),
        "trunk": piece(L, [(480, 190), (520, 185), (548, 168), (575, 158), (606, 154), (636, 172), (668, 196), (684, 224), (690, 250), (680, 238), (664, 216), (640, 212), (606, 222), (572, 246), (580, 270), (592, 292), (600, 296), (606, 332), (602, 372),
                           (612, 420), (618, 460), (650, 480), (652, 498), (634, 502), (652, 560), (660, 618), (640, 634), (590, 616), (548, 592), (530, 580), (527, 656), (513, 650), (506, 665), (496, 662), (488, 675), (477, 661), (466, 653), (456, 648), (450, 622), (442, 622), (448, 540), (462, 474), (466, 440), (468, 350), (458, 290), (470, 236)],
                       fill=[[(490, 140), (572, 140), (570, 190), (500, 226), (474, 214)]],
                       dim=[([(484, 232), (500, 238), (488, 262), (482, 300), (482, 345), (474, 380), (458, 380), (460, 300), (464, 262)], 0.42)]),
        "arm_a": piece(L, [(398, 330), (418, 306), (440, 290), (462, 280), (468, 360), (448, 380), (424, 388), (404, 384)], ("arm0", "arm1"), [(470, 300, 30), (412, 348, 28)]),
        "fore_a": piece(L, [(404, 298), (398, 330), (404, 366), (430, 392), (400, 390), (314, 384), (304, 338), (330, 332)], ("fore0", "fore1"), [(312, 360, 18)]),
        "arm_b": piece(L, [(600, 300), (616, 302), (692, 304), (700, 340), (722, 376), (690, 388), (648, 420), (636, 390), (612, 350)], ("shoulder_b", "elbow_b"), [(632, 262, 32), (678, 398, 30)], [[(600, 262), (680, 262), (690, 320), (604, 320)]]),
        "fore_b": piece(L, [(724, 370), (690, 386), (644, 418), (650, 460), (654, 505), (646, 520), (700, 534), (704, 490), (718, 440)], ("elbow_b", "hand_b"), [(674, 520, 20)]),
        "hand_b": piece(L, [(654, 512), (698, 532), (696, 580), (676, 606), (644, 630), (636, 622), (642, 598), (618, 596), (628, 548)], ("elbow_b", "hand_b")),
        "pad_b": piece(L, [(638, 210), (606, 222), (570, 247), (580, 270), (592, 293), (602, 288), (620, 306), (694, 308), (688, 262), (680, 236), (664, 214)]),
        "thigh_a": piece(L, [(448, 620), (540, 600), (540, 640), (536, 720), (500, 704), (470, 684), (448, 656)], ("hip_a", "knee_a"), [(486, 704, 32)], [[(452, 520), (536, 520), (538, 660), (452, 660)]]),
        "shin_a": piece(L, [(446, 652), (470, 684), (504, 704), (506, 718), (536, 722), (545, 760), (540, 810), (528, 840), (538, 874), (510, 880), (492, 904), (470, 894), (446, 876), (468, 856), (474, 820), (464, 752), (428, 700)], ("knee_a", "ankle_a")),
        "boot_a": piece(L, [(450, 880), (470, 894), (492, 904), (510, 880), (534, 872), (540, 926), (496, 932), (440, 936), (370, 932), (390, 904)], ("knee_a", "ankle_a"), [(496, 882, 26)]),
        "thigh_b": piece(L, [(540, 590), (590, 616), (640, 634), (642, 700), (600, 676), (568, 660), (556, 690), (544, 650)], ("hip_b", "knee_b"), [(604, 706, 36)], [[(544, 520), (640, 520), (640, 650), (544, 650)]]),
        "shin_b": piece(L, [(566, 658), (610, 676), (650, 698), (650, 716), (672, 750), (688, 800), (684, 860), (702, 906), (692, 938), (664, 924), (644, 916), (626, 936), (624, 926), (634, 890), (628, 850), (604, 800), (590, 768), (546, 722)], ("knee_b", "ankle_b")),
        "boot_b": piece(L, [(626, 936), (644, 916), (664, 924), (692, 938), (702, 916), (708, 966), (690, 974), (660, 990), (590, 1000), (598, 960)], ("knee_b", "ankle_b"), [(664, 912, 26)]),
        "cape": piece("umhang_left_901", [(560, 100), (980, 100), (980, 1000), (520, 1000), (530, 760), (556, 400)], edge=[(560, 100), (556, 400), (530, 760), (520, 1000)])}},
}
U, UL, BU, BUL = "stand_up_701", "stand_up_left_701", "koerper_up_901", "koerper_up_left_901"
VIEWS |= {
    "up_left": {"mid": 535, "ground": 960, "side": -1, "eye": None, "order": BACK,
                "joints": {"hip": (560, 560), "neck": (530, 180), "shoulder_a": (436, 268), "elbow_a": (404, 400), "hand_a": (334, 544), "tip": (78, 803),
                           "shoulder_b": (668, 262), "elbow_b": (698, 405), "hand_b": (680, 535), "hip_a": (480, 580), "knee_a": (448, 712), "ankle_a": (468, 928),
                           "hip_b": (600, 580), "knee_b": (612, 708), "ankle_b": (612, 922)},
                "pieces": {
        "head": piece(UL, [(455, 20), (560, 20), (575, 110), (582, 160), (560, 161), (530, 160), (500, 172), (474, 184), (462, 120)]),
        "trunk": piece(BUL, [(488, 172), (560, 170), (592, 180), (642, 208), (652, 240), (654, 290), (640, 350), (622, 400), (620, 450), (642, 480), (666, 592), (612, 612), (600, 628), (560, 618), (537, 602), (518, 628), (470, 630), (455, 614), (402, 622), (430, 480), (441, 460),
                             (444, 400), (462, 330), (478, 250), (462, 215), (440, 200)]),
        "arm_b": piece(BUL, [(646, 310), (706, 316), (714, 362), (726, 380), (729, 400), (700, 441), (664, 437), (656, 400), (638, 350)], ("shoulder_b", "elbow_b"), [(668, 262, 28), (696, 402, 28)], [[(642, 264), (694, 264), (704, 330), (646, 330)]]),
        "fore_b": piece(BUL, [(734, 398), (716, 420), (690, 439), (658, 428), (660, 480), (654, 516), (700, 528), (718, 470)], ("elbow_b", "hand_b"), [(678, 522, 18)]),
        "hand_b": piece(BUL, [(654, 512), (699, 525), (702, 560), (692, 580), (662, 574), (646, 530)], ("elbow_b", "hand_b")),
        "pad_b": piece(BUL, [(648, 208), (682, 232), (694, 270), (712, 312), (670, 324), (650, 300), (646, 250)]),
        "thigh_a": piece(BUL, [(412, 612), (470, 626), (522, 612), (502, 690), (470, 692), (430, 684), (412, 656)], ("hip_a", "knee_a"), [(456, 704, 30)], [[(424, 560), (516, 560), (508, 640), (418, 640)]]),
        "shin_a": piece(BUL, [(410, 654), (440, 692), (500, 684), (502, 720), (504, 750), (512, 800), (502, 870), (508, 924), (440, 950), (434, 930), (440, 880), (422, 800), (420, 762), (410, 768), (386, 705)], ("knee_a", "ankle_a")),
        "boot_a": piece(BUL, [(394, 916), (434, 916), (440, 948), (508, 924), (510, 988), (470, 994), (440, 980), (398, 962)], ("knee_a", "ankle_a"), [(470, 926, 26)]),
        "thigh_b": piece(BUL, [(538, 604), (612, 612), (646, 598), (646, 650), (640, 676), (600, 678), (566, 690)], ("hip_b", "knee_b"), [(610, 702, 30)], [[(552, 560), (646, 560), (644, 640), (556, 640)]]),
        "shin_b": piece(BUL, [(558, 678), (600, 676), (638, 670), (645, 645), (668, 690), (654, 745), (664, 790), (658, 850), (647, 910), (610, 940), (576, 926), (580, 870), (572, 800), (577, 752), (564, 742)], ("knee_b", "ankle_b")),
        "boot_b": piece(BUL, [(554, 908), (576, 922), (610, 940), (647, 908), (650, 940), (634, 968), (606, 984), (580, 968), (556, 946)], ("knee_b", "ankle_b"), [(612, 922, 24)]),
        "arm_a": piece(UL, [(394, 314), (420, 306), (454, 316), (452, 400), (446, 420), (424, 441), (400, 440), (370, 410), (374, 370), (388, 350)], ("shoulder_a", "elbow_a"), [(436, 268, 30), (406, 404, 30)], [[(410, 270), (460, 270), (456, 330), (398, 330)]]),
        "fore_a": piece(UL, [(356, 382), (370, 411), (396, 441), (428, 441), (410, 470), (370, 506), (366, 534), (346, 536), (314, 522), (318, 505), (338, 450), (350, 405)], ("elbow_a", "hand_a"), [(342, 528, 19)]),
        "pad_a": piece(BUL, [(437, 198), (410, 218), (397, 260), (393, 300), (380, 322), (438, 326), (455, 322), (466, 290), (477, 245), (464, 214)]),
        "cape": piece(UL, [(474, 181), (500, 171), (530, 159), (560, 160), (600, 160), (625, 176), (645, 192), (670, 202), (690, 230), (702, 290), (714, 380), (730, 440), (747, 560), (782, 700), (817, 800), (840, 850), (838, 885), (828, 922), (812, 947),
                           (804, 900), (796, 869), (782, 852), (770, 833), (755, 879), (745, 852), (728, 833), (718, 869), (704, 831), (698, 873), (680, 852), (655, 833), (645, 852), (632, 886), (615, 877), (605, 884), (590, 864), (577, 839), (568, 881), (558, 870),
                           (545, 882), (522, 862), (510, 876), (500, 916), (476, 930), (470, 892), (460, 872), (450, 889), (436, 910), (430, 800), (426, 700), (432, 600), (438, 480), (448, 400), (456, 320), (450, 240), (438, 214), (418, 212), (424, 204), (445, 194)])}},
    "up": {"mid": 512, "ground": 960, "side": 1, "eye": None, "order": BACK,
           "joints": {"hip": (510, 560), "neck": (508, 185), "shoulder_a": (640, 268), "elbow_a": (666, 408), "hand_a": (706, 560), "tip": (900, 995),
                      "shoulder_b": (376, 268), "elbow_b": (346, 408), "hand_b": (318, 535), "hip_a": (572, 580), "knee_a": (606, 712), "ankle_a": (615, 940),
                      "hip_b": (446, 580), "knee_b": (426, 712), "ankle_b": (400, 940)},
           "pieces": {
        "head": piece(U, [(440, 25), (580, 25), (582, 110), (558, 166), (530, 167), (508, 158), (486, 163), (460, 169), (440, 110)]),
        "trunk": piece(BU, [(444, 174), (508, 170), (570, 174), (600, 196), (618, 212), (612, 330), (605, 380), (604, 460), (620, 470), (658, 596), (648, 610), (600, 600), (603, 628), (570, 620), (533, 636), (507, 610), (470, 638), (440, 612), (413, 598), (412, 604), (370, 612), (368, 594),
                            (400, 470), (414, 460), (416, 416), (404, 360), (396, 300), (386, 212), (410, 196)]),
        "thigh_a": piece(BU, [(524, 606), (600, 584), (642, 598), (642, 694), (590, 697), (563, 710), (545, 660)], ("hip_a", "knee_a"), [(606, 712, 30)], [[(526, 560), (630, 560), (640, 640), (534, 640)]]),
        "shin_a": piece(BU, [(560, 706), (590, 695), (642, 690), (648, 700), (658, 745), (654, 768), (660, 796), (652, 870), (645, 915), (655, 932), (650, 954), (622, 960), (588, 952), (585, 935), (588, 895), (567, 805), (570, 765), (570, 750)], ("knee_a", "ankle_a")),
        "boot_a": piece(BU, [(587, 936), (640, 934), (672, 942), (696, 960), (692, 980), (632, 989), (624, 1000), (587, 994)], ("knee_a", "ankle_a"), [(616, 938, 24)]),
        "thigh_b": piece(BU, [(384, 594), (420, 584), (500, 610), (482, 665), (467, 709), (430, 697), (386, 694)], ("hip_b", "knee_b"), [(426, 712, 30)], [[(390, 560), (494, 560), (486, 640), (390, 640)]]),
        "shin_b": piece(BU, [(378, 690), (430, 694), (471, 708), (468, 740), (454, 768), (458, 806), (442, 857), (426, 912), (430, 943), (424, 956), (400, 960), (370, 952), (364, 930), (375, 915), (371, 850), (362, 793), (370, 766), (377, 758), (370, 742)], ("knee_b", "ankle_b")),
        "boot_b": piece(BU, [(368, 938), (400, 932), (424, 938), (424, 1000), (376, 996), (364, 986), (333, 976), (333, 955)], ("knee_b", "ankle_b"), [(400, 938, 24)]),
        "arm_a": piece(U, [(622, 300), (668, 318), (678, 352), (692, 380), (691, 402), (668, 429), (650, 456), (638, 400), (628, 340)], ("shoulder_a", "elbow_a"), [(640, 268, 30), (668, 406, 28)], [[(614, 270), (668, 270), (672, 330), (618, 330)]]),
        "fore_a": piece(U, [(701, 380), (691, 403), (668, 430), (647, 456), (662, 482), (684, 506), (690, 526), (705, 537), (732, 521), (718, 450), (706, 392)], ("elbow_a", "hand_a"), [(708, 530, 18)]),
        "pad_a": piece(BU, [(612, 204), (642, 222), (663, 260), (671, 300), (684, 327), (640, 327), (625, 303), (612, 287), (594, 262), (598, 228)]),
        "arm_b": piece(U, [(394, 300), (348, 322), (338, 355), (326, 378), (317, 402), (334, 429), (352, 453), (366, 456), (378, 400), (390, 330)], ("shoulder_b", "elbow_b"), [(376, 268, 30), (346, 406, 28)], [[(350, 270), (404, 270), (398, 330), (346, 330)]]),
        "fore_b": piece(U, [(306, 380), (317, 403), (340, 432), (370, 456), (346, 480), (337, 512), (341, 523), (328, 529), (290, 520), (300, 450)], ("elbow_b", "hand_b"), [(320, 520, 16)]),
        "hand_b": piece(U, [(302, 516), (340, 522), (354, 550), (353, 578), (339, 571), (331, 556), (333, 580), (340, 602), (318, 600), (290, 576), (288, 550)], ("elbow_b", "hand_b")),
        "pad_b": piece(BU, [(398, 204), (370, 220), (350, 258), (341, 298), (328, 327), (374, 328), (390, 298), (406, 263), (410, 232)]),
        "cape": piece(U, [(440, 182), (462, 166), (508, 160), (554, 166), (572, 180), (600, 194), (624, 210), (616, 222), (614, 285), (626, 330), (640, 420), (656, 520), (672, 640), (694, 860), (692, 930), (676, 874), (668, 889), (662, 891), (655, 863),
                          (648, 881), (640, 886), (633, 899), (622, 909), (610, 899), (600, 886), (590, 881), (575, 863), (570, 859), (565, 879), (560, 863), (552, 881), (545, 903), (530, 871), (526, 863), (522, 891), (510, 921), (500, 906), (494, 937), (480, 916),
                          (470, 901), (462, 871), (455, 896), (440, 863), (430, 891), (420, 909), (408, 891), (395, 881), (385, 873), (374, 896), (366, 856), (362, 851), (352, 876), (345, 899), (335, 876), (325, 901), (314, 937), (300, 890), (302, 860), (328, 690),
                          (350, 560), (364, 460), (374, 400), (386, 330), (396, 280), (396, 222), (388, 212), (408, 194), (430, 182)])}},
}
BONES = {"left": {"arm0": (474, 292), "arm1": (412, 348), "fore0": (412, 346), "fore1": (276, 366)}}      # a piece that lies elsewhere in its picture than in his stand
SWORD = {"pic": "schwert_901", "hand": (515, 288), "tip": (518, 998), "wider": 1.2}
FIST = {"pic": D, "outline": [(304, 518), (326, 530), (352, 537), (358, 556), (354, 586), (338, 594), (326, 576), (300, 590), (284, 566), (288, 552)], "hand": (325, 556), "way": (207, 1010), "balls": [(322, 556, 17)]}


def plain(name):
    """A painted picture cut free, colours times alpha. Cutting takes seconds, so the result stays beside the picture."""
    if name not in plain.known:
        src, kept = FOLDER / f"{name}.png", FOLDER / "frei" / f"{name}.npy"
        if not kept.exists() or kept.stat().st_mtime < src.stat().st_mtime:
            kept.parent.mkdir(exist_ok=True)
            np.save(kept, wesen.plain(src))
        a = np.load(kept).astype(np.float32) / 255
        a[..., :3] *= a[..., 3:]
        plain.known[name] = a
    return plain.known[name]


plain.known = {}


def drawn(shapes, box):
    """Shapes with soft edges inside this box: polygons and (x, y, half as wide)."""
    x0, y0, x1, y1 = box
    im = Image.new("L", (2 * (x1 - x0), 2 * (y1 - y0)))
    d = ImageDraw.Draw(im)
    for s in shapes:
        if isinstance(s, tuple):
            x, y, r = s[0] - x0, s[1] - y0, s[2]
            d.ellipse((2 * (x - r), 2 * (y - r), 2 * (x + r), 2 * (y + r)), fill=255)
        else:
            d.polygon([(2 * (x - x0), 2 * (y - y0)) for x, y in s], fill=255)
    return np.asarray(im.resize((x1 - x0, y1 - y0), Image.LANCZOS).filter(ImageFilter.GaussianBlur(0.6))).astype(np.float32) / 255


def cut(p):
    """The piece (colours times alpha) and the corner of the painted picture it begins at."""
    dots = [*p["outline"], *(q for s in p.get("fill", ()) for q in s), *(q for x, y, r in p.get("balls", ()) for q in ((x - r, y - r), (x + r, y + r)))]
    box = (max(min(q[0] for q in dots) - 6, 0), max(min(q[1] for q in dots) - 6, 0), min(max(q[0] for q in dots) + 6, 1024), min(max(q[1] for q in dots) + 6, 1024))
    pic = plain(p["pic"])[box[1]:box[3], box[0]:box[2]] * drawn([p["outline"]], box)[..., None]
    for shape, share in p.get("dim", ()):
        pic[..., :3] *= 1 - (1 - share) * drawn([shape], box)[..., None]
    if p.get("edge"):
        line = drawn([[*p["edge"], *((x + 5, y) for x, y in reversed(p["edge"]))]], box)[..., None]
        pic[..., :3] = pic[..., :3] * (1 - line) + line * pic[..., 3:] * np.array(DARK) / 255
    under = drawn([*p.get("balls", ()), *p.get("fill", ())], box)
    dark = np.dstack([under * c / 255 for c in DARK] + [under])
    return pic + dark * (1 - pic[..., 3:]), box[:2]


def small(a, corner, foot, turn=0.0):
    """The piece at the size of the game (turned round its foot, degrees clockwise) without the air round it, and where its
    upper left corner is, pixels right / up from the foot."""
    b = np.pad(a, ((60, 60), (60, 60), (0, 0)))
    b[..., :3] /= np.maximum(b[..., 3:], 1e-4)
    im = Image.fromarray((b.clip(0, 1) * 255).round().astype(np.uint8), "RGBA").convert("RGBa")
    x, y = foot[0] - corner[0] + 60, foot[1] - corner[1] + 60
    if turn:
        c, s = math.cos(math.radians(turn)), math.sin(math.radians(turn))
        im = Image.merge("RGBa", [q.transform(q.size, Image.AFFINE, (c, s, x - c * x - s * y, -s, c, y + s * x - c * y), Image.BICUBIC) for q in im.split()])
    size = [round(q * K) for q in im.size]
    return boxed(im.resize(size, Image.LANCZOS).convert("RGBA"), (x * size[0] / im.size[0], y * size[1] / im.size[1]))


def boxed(im, foot):
    x0, y0, x1, y1 = im.getchannel("A").point(lambda q: 255 if q > 4 else 0).getbbox()
    x0, y0, x1, y1 = max(x0 - 2, 0), max(y0 - 2, 0), min(x1 + 2, im.size[0]), min(y1 + 2, im.size[1])
    return im.crop((x0, y0, x1, y1)), (round(x0 - foot[0], 2), round(foot[1] - y0, 2))


def pieces(view):
    v = VIEWS[view]
    out = {}
    for name, p in v["pieces"].items():
        if (FOLDER / f"{p['pic']}.png").exists():
            out[name] = small(*cut(p), (v["mid"], v["ground"]))
    return out


def rel(view, p):
    return [round((p[0] - VIEWS[view]["mid"]) * K, 2), round((VIEWS[view]["ground"] - p[1]) * K, 2)]


def sword():
    """The one sword, its point straight down, as long as BLADE; and the fist that holds it, turned to it."""
    s = SWORD
    a = plain(s["pic"])
    long = s["tip"][1] - s["hand"][1]
    b = a.copy()
    b[..., :3] /= np.maximum(b[..., 3:], 1e-4)
    im = Image.fromarray((b.clip(0, 1) * 255).round().astype(np.uint8), "RGBA").convert("RGBa")
    k = BLADE * K / long
    wide = k * s["wider"]
    im = im.resize((round(1024 * wide), round(1024 * k)), Image.LANCZOS).convert("RGBA")
    blade = boxed(im, (s["hand"][0] * wide, s["hand"][1] * k))
    f = FIST
    way = np.subtract(f["way"], f["hand"])
    return blade, small(*cut(f), f["hand"], math.degrees(math.atan2(way[0], way[1])))


def packed(pics):
    """All pieces on one sheet, the tallest first."""
    wide, x, y, high, places = 2048, 0, 0, 0, {}
    for key, im in sorted(pics.items(), key=lambda q: -q[1].size[1]):
        w, h = im.size[0] + 4, im.size[1] + 4
        if x + w > wide:
            x, y, high = 0, y + high, 0
        places[key], x, high = (x + 2, y + 2), x + w, max(high, h)
    sheet = Image.new("RGBA", (wide, (y + high + 3) // 4 * 4))
    for key, at in places.items():
        sheet.paste(pics[key], at)
    return sheet, places


def atlas():
    pics, meta = {}, {"reach": round(REACH * K, 2), "blade": round(BLADE * K, 2), "second": round(SECOND * K, 2), "views": {}}
    where = {}
    for view, v in VIEWS.items():
        for name, (im, at) in pieces(view).items():
            pics[(view, name)], where[(view, name)] = im, at
    for name, (im, at) in zip(("sword", "fist"), sword()):
        pics[("", name)], where[("", name)] = im, at
    sheet, places = packed(pics)

    def entry(key):
        return {"rect": [*places[key], *pics[key].size], "at": list(where[key])}
    for view, v in VIEWS.items():
        joints = {n: rel(view, p) for n, p in v["joints"].items()} | ({"eye": rel(view, v["eye"])} if v["eye"] else {})
        there = {}
        for name, p in v["pieces"].items():
            if (view, name) in pics:
                there[name] = entry((view, name))
                if p["bone"]:
                    spots = v["joints"] | BONES.get(view, {})
                    there[name]["bone"] = [rel(view, spots[b]) for b in p["bone"]]
        meta["views"][view] = {"side": v["side"], "joints": joints, "order": v["order"], "pieces": there}
    meta |= {"sword": entry(("", "sword")), "fist": entry(("", "fist"))}
    HOME.mkdir(parents=True, exist_ok=True)
    sheet.save(HOME / "rival.png")
    (HOME / "rival.json").write_text(json.dumps(meta), encoding="utf-8")
    print("rival", sheet.size, len(pics), "Teile")


# What the local image AI was asked for: first the views after the chosen picture (stand_down_0.png), then what lies under a piece.
WHO = ("The same black knight as in the reference image: {head}, black broken plate armour with sharp edges and pale scratches, a dark red cloth over the shoulders "
     "and a long torn dark red cape down to the ankles, brown leather belt, black torn tabard, black plate boots, one broad notched grey steel greatsword as long as his leg, "
     "the same dark outlines, painting style and size. One head, two arms, two legs, one sword. ")
FACE = "tall closed black iron helmet with a small spike on top and one single round white glowing hole instead of a face"
FROM_BEHIND = "tall closed black iron helmet with a small spike on top, seen from behind as smooth dark iron"
END = " Grim, evil, calm and proud, a towering end boss. One single complete figure, plain flat grey green background, no ground, no cast shadow, no text."
TURNED = {
    "down_left": (FACE, "Turn the whole figure to a three quarter view: body, helmet and the white hole point to the lower left, he walks slowly forward. The arm on the left side of the picture holds the greatsword away from the body, the blade points down to the lower left. The other arm hangs free on the right side, its hand empty. The cape hangs behind him on the right."),
    "left": (FACE, "Turn the whole figure to an exact side view facing the left edge of the picture: helmet in profile, the white glow shines out of the front of the helmet on its left edge. One arm is stretched out in front of him to the left and holds the greatsword, the blade points down to the lower left, away from the legs. The other arm hangs free beside the body, its hand empty. The legs stand in a stride. The cape hangs behind him on the right."),
    "up_left": (FROM_BEHIND, "Turn the whole figure away from the viewer at an angle: we see his back, he walks to the upper left, away from us. The long dark red cape covers his back from the shoulders down to the ankles, below it only the heels of his black boots. The arm on the left side of the picture is stretched out from under the cape and holds the greatsword away from the body, the blade points down to the lower left. The white hole of the helmet is not visible."),
    "up": (FROM_BEHIND, "Turn the whole figure completely away from the viewer: an exact view from behind. The long dark red cape covers his whole back from the shoulders down to the ankles, below it only the heels of his black boots. The arm on the right side of the picture holds the greatsword away from the body, the blade points down to the lower right. The other arm hangs free on the left side, its hand empty. The white hole of the helmet is not visible."),
}
KEEP = " Everything else stays exactly the same at exactly the same place and size: same pose, same outlines, same colours, same plain background. No text."
CAPE_ONLY = ("Edit this image: remove the whole knight: helmet, armour, arms, belt, black cloth, legs, boots and sword are gone. Only the long torn dark red cape with its red shoulder cloth remains "
      "and hangs in the air by itself, at exactly the same place, with the same size, the same outline and the same torn hem. Where the knight stood before it, we see the dark red inner side of the cape with "
      "long hanging folds, complete from the shoulders down to the hem.")
NO_CAPE = ("Edit this image: remove the whole long red cape and the red shoulder cloth. Now we see the back of the knight in black plate armour: the neck, both shoulder plates, the black back plate with a dark ridge down the middle, "
   "the brown leather belt, black hip plates and a torn black cloth below the belt, both complete legs from behind with black knee straps, greaves and boots. The helmet, the arms, the sword and the boots stay exactly the same at exactly the "
   "same place and size: same pose, same outlines, same colours, same plain background. No cape, no red cloth. No text.")
SWORD_ONLY = ("Only the greatsword of the knight in the reference image, alone, without the knight, without any hand. The same broad notched grey steel blade with the same dark ridge, the same scratches, the same "
   "broken corner near the tip and the same small dark steel cross guard with one small round stud. Above the guard we see the whole long two handed grip wrapped in black leather and a round dark steel pommel at the end. "
   "The sword hangs exactly vertical in the middle of the picture, the pommel at the top, the tip at the bottom. The same dark outlines, painting style and hard cold light on the left edge. "
   "One single sword, plain flat grey green background, no ground, no cast shadow, no text.")


def orders():
    """ansichten.json, then (they use the views) rest.json: python tests/tools/bildki/male.py ORDNER/ansichten.json ORDNER."""
    ref = lambda n: [f"{FOLDER.as_posix()}/{n}.png"]  # noqa: E731
    views = [{"name": f"stand_{v}_701", "seed": 701, "refs": ref("stand_down_0"), "prompt": WHO.format(head=h) + t + END} for v, (h, t) in TURNED.items()]
    rest = [{"name": f"umhang_{v}_901", "seed": 901, "refs": ref(p), "prompt": CAPE_ONLY + KEEP} for v, p in (("down", "stand_down_0"), ("down_left", "stand_down_left_701"), ("left", "stand_left_701"))]
    rest += [{"name": f"koerper_{v}_901", "seed": 901, "refs": ref(f"stand_{v}_701"), "prompt": NO_CAPE} for v in ("up_left", "up")]
    rest.append({"name": "schwert_901", "seed": 901, "refs": ref("stand_down_0"), "prompt": SWORD_ONLY})
    for name, jobs in (("ansichten", views), ("rest", rest)):
        (FOLDER / f"{name}.json").write_text(json.dumps({"refs": [], "size": 1024, "jobs": jobs}, indent=1), encoding="utf-8")


COLOURS = ((255, 80, 80), (80, 255, 80), (255, 255, 60), (255, 120, 255), (90, 170, 255), (255, 160, 40), (255, 255, 255), (140, 255, 220))


def outlines(views):
    sheet = Image.new("RGB", (1024 * len(views), 1024))
    for c, view in enumerate(views):
        v = VIEWS[view]
        main = v["pieces"]["trunk"]["pic"]
        im = Image.open(FOLDER / f"{main}.png").convert("RGB").point(lambda q: min(255, int(255 * (q / 255) ** 0.55)))
        d = ImageDraw.Draw(im)
        for n, p in enumerate(v["pieces"].values()):
            if p["pic"] == main:
                d.line(p["outline"] + p["outline"][:1], fill=COLOURS[n % 8], width=2)
        for x, y in v["joints"].values():
            d.ellipse((x - 5, y - 5, x + 5, y + 5), outline=(0, 255, 255), width=2)
        sheet.paste(im, (1024 * c, 0))
    sheet.save(FOLDER / "umriss.png")


def shown(views):
    rows = []
    for view in views:
        x, row, got = 0, Image.new("RGB", (2600, 640), (255, 0, 200)), pieces(view)
        for name in VIEWS[view]["order"]:
            if name in got:
                im = got[name][0]
                row.paste(im, (x, 0), im)
                x += im.size[0] + 10
        rows.append(row)
    sheet = Image.new("RGB", (2600, 640 * len(rows)))
    for n, row in enumerate(rows):
        sheet.paste(row, (0, 640 * n))
    sheet.save(FOLDER / "teile.png")


if __name__ == "__main__":
    what = sys.argv[1] if len(sys.argv) > 1 else ""
    some = sys.argv[2].split(",") if len(sys.argv) > 2 else list(VIEWS)
    if what == "auftrag":
        orders()
    elif what == "umriss":
        outlines(some)
    elif what == "teile":
        shown(some)
    elif what == "atlas":
        atlas()
    else:
        sys.exit(__doc__)
