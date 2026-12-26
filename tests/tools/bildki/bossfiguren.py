"""Movement of the painted bosses out of their five standing pictures (Sphinx, 26.12.2026). Nothing is painted anew, so it
is the same creature in every picture. The whale has its own tool, wal.py; the maths on the graphics card comes from there.

Started with the Python of the image AI, which has torch (C:/BildKI/ComfyUI_windows_portable/python_embeded/python.exe -s):

    bossfiguren.py FIGUR ORDNER                    the atlas in FirstGame_ArtPack/gegner_2026-12
    bossfiguren.py FIGUR ORDNER blatt [ansichten]  only a sheet to look at, ORDNER/blatt.png
    bossfiguren.py FIGUR ORDNER umriss             the cut outlines over the standing pictures, ORDNER/umriss.png

BOSSES[figure]["views"][view], all in pixels of the standing picture: "mid" where it stands, "ahead" one lunge forward,
"parts" from the farthest to the nearest: kind, outline, root, tip and where it is drawn ("back" or "front" of the body).
A wing turns round its root, a leg keeps its root on the body and its paw where the step wants it, a tail swings. "phase" of
a leg in the walk, "strike": the paw that strikes.
"hangs": a tail that goes along with a leg. "twin": a leg or wing hidden behind its neighbour is that part
again, moved and darker. "bare": the same picture painted without its wings or its tail, for what lies under them, "only":
where it is used. "gap": where background is shut in between two limbs.
"head": (where the bend begins, where it is whole, degrees, shift); "chin": what goes down when it roars.
"""
import json
import math
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import numpy as np
import torch
from PIL import Image, ImageDraw
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))    # the Python of the image AI does not look here by itself
import wal  # noqa: E402
import wesen  # noqa: E402
from wal import ON, PAD, SIDE, art_paths, lay, mask, over, sampled, smooth  # noqa: E402

STEPS, STANCE = 8, 0.6
#          drawn back, up ...            then down
LUNGE = (-0.4, -0.8, -1.0, -1.0, 0.8, 1.1, 0.8, 0.35)
RAISE = (0.35, 0.8, 1.0, 1.0, 0.1, 0.0, 0.0, 0.0)           # the striking paw
REACH = (-0.2, -0.3, -0.2, -0.1, 1.0, 1.0, 0.8, 0.3)
WINGS = (0.4, 0.9, 1.2, 1.25, -0.9, -1.1, -0.6, -0.1)
ROAR = (0.2, 0.5, 0.9, 1.0, 1.0, 0.7, 0.4, 0.1)
FIRE = (0.2, 0.5, 0.85, 1.0, 1.0, 0.6, 0.3, 0.1)


def wing(outline, root, tip, where):
    return {"kind": "wing", "outline": outline, "root": root, "tip": tip, "where": where}


def leg(phase, outline, root, tip, where, strike=False):
    return {"kind": "leg", "phase": phase, "outline": outline, "root": root, "tip": tip, "where": where, "strike": strike}


def tail(outline, root, tip, where):
    return {"kind": "tail", "outline": outline, "root": root, "tip": tip, "where": where}


BOSSES = {"sphinx": {"atlas": "ruin_sphinx", "height": 540, "tall": 890, "fire": (0.18, 1.0, 0.86), "views": {
    "down": {"pic": "stand_down_701", "mid": 505, "ground": 930, "ahead": (0, 40), "raise": 150, "parts": [
        wing([(20, 50), (300, 60), (335, 150), (392, 285), (376, 330), (378, 350), (352, 375), (343, 440), (335, 460), (250, 560), (10, 560)], (375, 310), (60, 300), "back"),
        wing([(700, 50), (1010, 50), (1010, 560), (700, 560), (684, 470), (676, 410), (655, 362), (640, 345), (636, 310), (622, 285), (690, 200)], (640, 310), (960, 300), "back"),
        tail([(705, 720), (830, 720), (830, 840), (690, 840), (690, 795)], (690, 815), (800, 740), "back"),
        leg(0.0, [(330, 540), (415, 540), (432, 610), (430, 690), (424, 780), (422, 850), (430, 955), (270, 955), (275, 870), (340, 858), (342, 740), (308, 720), (308, 690), (322, 610)], (380, 540), (365, 850), "front"),
        leg(0.5, [(600, 540), (690, 540), (706, 600), (728, 670), (722, 712), (692, 740), (690, 800), (708, 860), (735, 880), (730, 960), (585, 955), (585, 880), (602, 850), (598, 760), (602, 640)], (640, 540), (652, 850), "front", True)],
        "head": ((512, 400), (512, 240), 0, (0, 26)), "chin": (513, 368, 42, 34)},
    "down_left": {"pic": "stand_down_left_0", "mid": 480, "ground": 890, "ahead": (-36, 24), "raise": 150, "parts": [
        wing([(100, 50), (280, 55), (345, 180), (368, 205), (345, 215), (345, 250), (330, 290), (350, 330), (345, 365), (325, 385), (310, 395), (200, 545), (20, 470)], (350, 300), (80, 280), "back"),
        wing([(700, 55), (990, 55), (1015, 560), (860, 560), (700, 500), (660, 490), (640, 460), (632, 420), (625, 385), (615, 330), (602, 295), (640, 285), (690, 200)], (620, 310), (960, 300), "back"),
        tail([(752, 685), (800, 715), (860, 690), (865, 625), (920, 625), (920, 690), (850, 760), (752, 745)], (752, 715), (890, 650), "back") | {"hangs": (4, 0.75)},
        leg(0.0, [(365, 720), (400, 690), (440, 680), (508, 685), (505, 710), (460, 750), (400, 765), (362, 755)], (500, 695), (410, 735), "back"),
        leg(0.5, [(655, 690), (655, 580), (690, 535), (745, 575), (765, 680), (752, 730), (770, 835), (640, 835), (645, 765), (680, 740)], (690, 580), (705, 760), "back"),
        leg(0.5, [(295, 570), (400, 570), (412, 640), (402, 690), (387, 720), (390, 795), (355, 830), (340, 885), (240, 912), (172, 890), (178, 815), (240, 800), (285, 760), (300, 700), (284, 640)], (350, 560), (285, 815), "front", True),
        leg(0.0, [(512, 580), (560, 565), (625, 580), (642, 680), (608, 760), (588, 820), (590, 870), (574, 950), (480, 975), (400, 955), (402, 890), (440, 850), (480, 780), (490, 700)], (575, 560), (510, 860), "front")],
        "head": ((470, 420), (450, 240), 3, (-14, 24)), "chin": (445, 398, 44, 32)},
    "left": {"pic": "stand_left_701", "gap": [(760, 545), (800, 560), (880, 760), (800, 760)], "bare": {"wing": "ohne_left_wings_902"}, "mid": 510, "ground": 890, "ahead": (-48, 0), "raise": 150, "parts": [
        wing([(0, 0), (1, 0), (0, 1)], (425, 285), (855, 255), "back") | {"twin": (6, (-45, -46), 0.66)},
        leg(0.5, [(560, 650), (600, 615), (655, 600), (670, 670), (718, 715), (715, 735), (690, 790), (660, 830), (570, 830), (568, 770), (615, 765), (645, 740), (640, 705), (590, 690), (568, 668)], (640, 640), (640, 780), "back"),
        leg(0.5, [(298, 590), (350, 610), (370, 610), (345, 690), (325, 750), (305, 800), (292, 845), (250, 850), (228, 885), (180, 890), (178, 830), (215, 803), (255, 800), (275, 770), (290, 700), (285, 660)], (330, 600), (245, 820), "back") | {"twin": (5, (-45, -46), 0.78)},
        tail([(748, 488), (775, 520), (795, 560), (808, 640), (828, 700), (870, 745), (925, 730), (928, 635), (965, 635), (980, 700), (920, 775), (870, 775), (836, 740), (806, 695), (782, 640), (776, 575)], (755, 500), (900, 760), "back"),
        leg(0.0, [(655, 560), (680, 520), (740, 520), (775, 580), (780, 640), (805, 700), (836, 730), (834, 800), (832, 895), (790, 920), (700, 912), (710, 860), (745, 845), (770, 835), (775, 770), (740, 740), (700, 715), (668, 670)], (715, 560), (785, 830), "front"),
        leg(0.0, [(330, 570), (345, 520), (420, 500), (455, 560), (472, 610), (460, 650), (458, 725), (430, 728), (412, 790), (394, 850), (358, 880), (347, 925), (270, 942), (220, 930), (228, 885), (250, 850), (292, 845), (305, 800), (325, 750), (345, 690), (370, 620)], (410, 530), (315, 850), "front", True),
        wing([(455, 300), (500, 290), (540, 240), (535, 95), (640, 55), (1000, 55), (1022, 560), (870, 560), (780, 530), (770, 455), (700, 460), (655, 455), (640, 442), (600, 442), (560, 427), (520, 412), (503, 392), (505, 370), (520, 345), (470, 360), (440, 345)], (470, 330), (900, 300), "front")],
        "head": ((430, 360), (290, 250), -7, (-22, 10)), "chin": (165, 392, 48, 34)},
    "up_left": {"pic": "stand_up_left_701", "bare": {"wing": "ohne_up_left_wings_902", "tail": "ohne_up_left_tail_901"},
                "only": [(350, 130), (700, 130), (700, 620), (290, 620), (290, 340), (350, 320)], "mid": 540, "ground": 900, "ahead": (-36, -26), "raise": 120, "parts": [
        leg(0.0, [(650, 680), (700, 620), (760, 700), (745, 740), (805, 780), (818, 840), (820, 900), (740, 905), (682, 865), (688, 820), (715, 810), (700, 765)], (700, 650), (765, 820), "back"),
        leg(0.0, [(300, 480), (385, 500), (397, 600), (397, 690), (367, 760), (358, 850), (240, 874), (178, 864), (198, 800), (250, 790), (285, 740), (288, 650), (308, 590)], (350, 490), (290, 800), "back", True),
        leg(0.5, [(445, 705), (448, 620), (505, 520), (600, 500), (690, 565), (672, 650), (614, 720), (638, 790), (648, 830), (617, 880), (622, 935), (560, 968), (480, 962), (466, 900), (540, 860), (560, 810), (520, 760)], (570, 540), (590, 850), "front"),
        tail([(660, 478), (700, 508), (740, 600), (792, 720), (850, 798), (900, 818), (933, 770), (922, 668), (948, 662), (968, 740), (962, 812), (880, 863), (798, 822), (738, 732), (688, 640), (643, 540)], (665, 510), (900, 840), "front"),
        wing([(80, 60), (290, 65), (330, 130), (370, 215), (430, 265), (500, 300), (560, 308), (568, 330), (562, 400), (520, 412), (470, 440), (380, 432), (300, 425), (250, 540), (150, 595), (50, 595), (50, 60)], (555, 340), (150, 300), "front"),
        wing([(570, 310), (600, 298), (660, 230), (695, 90), (780, 60), (920, 70), (1000, 500), (880, 550), (780, 520), (690, 455), (640, 445), (600, 405), (568, 340)], (585, 335), (930, 300), "front")],
        "head": ((470, 330), (440, 190), 2, (-3, 4))},
    "up": {"pic": "stand_up_712", "bare": {"wing": "ohne_up_wings_901", "tail": "ohne_up_tail_901"}, "mid": 515, "ground": 900, "ahead": (0, -34), "raise": 0, "parts": [
        leg(0.0, [(345, 640), (420, 600), (482, 690), (442, 740), (440, 830), (446, 935), (248, 932), (248, 860), (320, 838), (340, 790), (312, 700)], (405, 630), (370, 850), "front"),
        leg(0.5, [(560, 690), (640, 600), (692, 640), (708, 720), (692, 800), (775, 870), (775, 932), (612, 930), (605, 820), (588, 750)], (630, 630), (665, 850), "front"),
        tail([(500, 560), (545, 560), (557, 700), (542, 790), (492, 872), (410, 888), (340, 855), (310, 822), (350, 826), (430, 853), (480, 810), (500, 720)], (522, 580), (440, 870), "front"),
        wing([(10, 50), (300, 70), (335, 160), (410, 245), (445, 265), (445, 400), (400, 428), (380, 428), (330, 445), (250, 600), (0, 600)], (435, 310), (80, 300), "front"),
        wing([(1015, 50), (720, 70), (690, 160), (640, 230), (612, 255), (612, 400), (640, 428), (700, 445), (780, 600), (1015, 600)], (615, 310), (960, 300), "front")],
        "head": ((525, 330), (520, 180), 0, (0, -14))}}}}


class Puppet:
    def __init__(self, figure, folder, view):
        self.boss, self.view = BOSSES[figure], view
        self.v = v = self.boss["views"][view]
        pic = self.standing(folder / f"{v['pic']}.png")
        bare = {kind: self.standing(folder / f"{name}.png") for kind, name in v.get("bare", {}).items()}
        ys, xs = np.mgrid[:SIDE, :SIDE].astype(np.float32)
        if "gap" in v:                              # background shut in between two limbs
            paper = np.asarray(Image.open(folder / f"{v['pic']}.png").convert("RGB")).astype(np.float32)[4:40, 4:40].mean((0, 1)) / 255
            air = (np.abs(pic[..., :3] - paper).max(-1) < 0.1) & (mask(v["gap"]) > 0.5)
            air = ndimage.binary_dilation(ndimage.binary_opening(air), iterations=3)
            pic = pic * (1 - ndimage.gaussian_filter(air.astype(np.float32), 0.7))[..., None]
        taken, gone, self.parts = np.zeros((SIDE, SIDE), np.float32), np.zeros((SIDE, SIDE), np.float32), []
        # what lies in front is cut first; a part behind goes on a little under what covers it
        order = [p for p in v["parts"] if p["where"] == "front"][::-1] + [p for p in v["parts"] if p["where"] == "back"][::-1]
        cover = np.zeros((SIDE, SIDE), np.float32)
        for k, p in enumerate(order):
            m = np.minimum(mask(p.get("whole", p["outline"]), 0.6), 1 - taken)
            rest = (pic[..., 3] > 0.15) & (m < 0.5) & (taken < 0.5)         # a strip of its rim left beside the cut is its own
            firm = ndimage.binary_opening(rest, np.ones((3, 3)), iterations=4)
            strip = rest & ~ndimage.binary_dilation(firm, iterations=3) & (ndimage.maximum_filter(m, 25) > 0.5)
            m = np.maximum(m, strip.astype(np.float32))
            root, d = p["root"], np.subtract(p["tip"], p["root"]).astype(float)
            if p["kind"] == "leg":
                t = ((xs - PAD - root[0]) * d[0] + (ys - PAD - root[1]) * d[1]) / (d @ d)
            else:
                t = np.hypot(xs - PAD - root[0], ys - PAD - root[1]) / (0.75 * np.hypot(*d))
            t = np.clip(t, 0, 1).astype(np.float32)
            whole = pic * m[..., None]
            covered = taken > 0.5
            if p["where"] == "back" or covered.any():
                sure = (m > 0.9) & (pic[..., 3] > 0.9)
                far, (iy, ix) = ndimage.distance_transform_edt(~ndimage.binary_erosion(sure, iterations=8), return_indices=True)
                more = (far < (20 if p["kind"] == "tail" else 36)) & (m < 0.5) & (pic[..., 3] > 0.9) & (covered | (p["where"] == "back"))
                whole = np.where(more[..., None], pic[iy, ix], whole)
            if p.get("bare", p["kind"]) in bare:    # what lies under it was painted: from here on that is the picture
                cover = np.maximum(cover, m)
                taken = np.maximum(taken, m)
                if k + 1 < len(order) and order[k + 1]["kind"] == p["kind"]:
                    self.parts.append((p, lay(whole), lay(t)))
                    continue                        # both wings first, then what is under them
                there = ndimage.gaussian_filter(ndimage.maximum_filter(cover, 9), 1.0)[..., None]
                new = there * mask(v["only"], 2.0)[..., None] if "only" in v and p["kind"] == "wing" else there
                pic = pic * (1 - there) + bare[p.get("bare", p["kind"])] * new
                cover, taken = np.zeros_like(m), np.where(cover > 0, 0, taken).astype(np.float32)
                self.parts.append((p, lay(whole), lay(t)))
                continue
            taken = np.maximum(taken, m)
            gone = np.maximum(gone, m * smooth((t - (0.12 if p["kind"] == "leg" else 0.05)) / 0.12))
            self.parts.append((p, lay(whole), lay(t)))
        self.parts.reverse()
        for k, (p, _, t) in enumerate(self.parts):  # a leg hidden behind its neighbour is the neighbour again, darker
            if "twin" in p:
                of, (dx, dy), dark = p["twin"]
                like = next(q for q in self.parts if q[0] is v["parts"][of])[1]
                twin = torch.roll(like, (dy, dx), (0, 1)).clone()
                twin[..., :3] *= dark
                self.parts[k] = (p, twin, t)
        body = pic * (1 - gone[..., None])
        parts, _ = ndimage.label(body[..., 3] > 0.15)      # crumbs of the outlines go
        body *= ndimage.binary_dilation(parts == np.bincount(parts.ravel())[1:].argmax() + 1, iterations=3)[..., None]
        self.body, self.ys, self.xs = lay(body), lay(ys), lay(xs)

    @staticmethod
    def standing(path):
        a = wesen.plain(path).astype(np.float32) / 255
        a[..., :3] *= a[..., 3:]
        pic = np.zeros((SIDE, SIDE, 4), np.float32)
        pic[PAD:PAD + 1024, PAD:PAD + 1024] = a
        return pic

    def solved(self, moved, rounds=10):
        """Where a point comes from, when moved(x, y) says how far the point (x, y) of the picture goes."""
        sx, sy = self.xs, self.ys
        for _ in range(rounds):
            dx, dy = moved(sx, sy)
            sx, sy = self.xs - dx, self.ys - dy
        return sy, sx

    def turned(self, pic, t, root, degrees, by):
        """Round the root, the tip more than the root, and moved with the body."""
        r = math.radians(degrees) * smooth(t)
        c, s = r.cos(), r.sin()
        x, y = self.xs - by[0] - root[0] - PAD, self.ys - by[1] - root[1] - PAD
        return sampled(pic, root[1] + PAD - s * x + c * y, root[0] + PAD + c * x + s * y)

    def stepped(self, pic, p, by, foot):
        """The root goes with the body, the paw where it is wanted."""
        d = np.subtract(p["tip"], p["root"]).astype(float)

        def moved(x, y):
            w = (((x - PAD - p["root"][0]) * d[0] + (y - PAD - p["root"][1]) * d[1]) / float(d @ d)).clip(0, 1)
            return by[0] + (foot[0] - by[0]) * w, by[1] + (foot[1] - by[1]) * w
        return sampled(pic, *self.solved(moved, 16))

    def bent(self, by, head, roar):
        a, b, degrees, far = self.v["head"]
        d = np.subtract(b, a).astype(float)
        chin = self.v.get("chin")

        def moved(x, y):
            w = smooth(((x - PAD - a[0]) * d[0] + (y - PAD - a[1]) * d[1]) / float(d @ d))
            r = math.radians(degrees * head) * w
            px, py = x - PAD - a[0], y - PAD - a[1]
            dx = r.cos() * px - r.sin() * py - px + far[0] * head * w + by[0]
            dy = r.sin() * px + r.cos() * py - py + far[1] * head * w + by[1]
            if chin and roar:
                dy = dy + 20 * roar * torch.exp(-((x - PAD - chin[0]) / chin[2]) ** 2 - ((y - PAD - chin[1]) / chin[3]) ** 2)
            return dx, dy
        return sampled(self.body, *self.solved(moved))

    def lit(self, pic, fire):
        """The fire in the ribs and the eyes flares up and shines on the body."""
        if fire <= 0.01:
            return pic
        rgb, a = pic[..., :3], pic[..., 3:]
        own = lay(np.array(self.boss["fire"]))
        hot = ((torch.minimum(rgb[..., 1], rgb[..., 2]) - rgb[..., 0]) * 2.4 - 0.45).clip(0, 1)
        soft = hot[None, None]
        for _ in range(3):
            soft = torch.nn.functional.avg_pool2d(soft, 41, 1, 20)
        rgb = rgb + (a - rgb) * (hot * fire * 0.45)[..., None] + own * a * (soft[0, 0] * fire * 0.75)[..., None]
        return torch.cat([torch.minimum(rgb, a), a], -1).clip(0, 1)

    def foot(self, p, step, strike):
        """Where the paw of a leg goes in this picture, from where it stands."""
        foot, ahead = np.zeros(2), np.array(self.v["ahead"], float)
        if step is not None:
            q = (step + p["phase"]) % 1.0
            if q < STANCE:
                s, up = 1 - 2 * q / STANCE, 0.0
            else:
                q = (q - STANCE) / (1 - STANCE)
                s, up = -math.cos(math.pi * q), math.sin(math.pi * q)
            foot = ahead * s * 0.95 + (0, -46 * up)
        if p["strike"]:
            foot = foot + (0, -self.v["raise"] * strike[0]) + ahead * 1.9 * strike[1]
        return foot

    def pose(self, step=None, by=(0, 0), wings=0.0, tail=0.0, head=0.0, roar=0.0, fire=0.0, strike=(0, 0)):
        """wings in shares of 13 degrees upward; strike: (how high, how far) the paw goes."""
        out, done = torch.zeros((SIDE, SIDE, 4), device=ON), False
        for p, pic, t in self.parts:
            if p["where"] == "front" and not done:
                out, done = over(out, self.bent(by, head, roar)), True
            if p["kind"] == "leg":
                foot = self.foot(p, step, strike)
                shown = self.stepped(pic, p, by, foot)
            elif p["kind"] == "wing":
                side = 1 if p["tip"][0] < p["root"][0] else -1
                shown = self.turned(pic, t, p["root"], side * 13 * wings, by)
            else:
                at = np.array(by, float)
                if "hangs" in p:                    # seen on the hind leg, so it goes along with that
                    k, share = p["hangs"]
                    at += share * (self.foot(self.v["parts"][k], step, strike) - at)
                shown = self.turned(pic, t, p["root"], 13 * tail, tuple(at))
            out = over(out, shown)
        if not done:
            out = over(out, self.bent(by, head, roar))
        return self.small(self.lit(out, fire))

    def small(self, pic):
        k = self.boss["height"] / self.boss["tall"]
        a = pic.cpu().numpy()
        a[..., :3] /= np.maximum(a[..., 3:], 1e-4)
        im = Image.fromarray((a.clip(0, 1) * 255).round().astype(np.uint8), "RGBA").convert("RGBa")
        size = round(SIDE * k)
        return im.resize((size, size), Image.LANCZOS).convert("RGBA")


def frames(figure, folder, view, keys=False):
    w = Puppet(figure, folder, view)
    ahead = np.array(w.v["ahead"], float)
    wave = [math.sin(2 * math.pi * n / STEPS) for n in range(STEPS)]
    late = [math.sin(2 * math.pi * (n - 1.5) / STEPS) for n in range(STEPS)]
    out = []
    for n in range(STEPS):
        out.append(("idle", n, dict(by=(0, 5 * wave[n]), wings=0.22 * late[n], tail=0.6 * late[n], head=0.18 * late[n], fire=0.12 + 0.12 * wave[n])))
    for n in range(STEPS):
        out.append(("walk", n, dict(step=n / STEPS, by=(0, 7 * wave[2 * n % STEPS]), wings=0.4 * late[n], tail=late[n], head=0.35 * wave[(2 * n + 2) % STEPS], fire=0.1)))
    for n in range(STEPS):                          # it rears back with its paw and wings high, then everything comes down
        by = tuple(ahead * LUNGE[n] + (0, (-16, 14)[n > 3] * abs(LUNGE[n])))
        out.append(("attack", n, dict(by=by, wings=WINGS[n], tail=-LUNGE[n], head=LUNGE[n], roar=ROAR[n], fire=FIRE[n], strike=(RAISE[n], REACH[n]))))
    out.append(("hurt", 0, dict(by=tuple(-ahead * 0.7 + (0, 8)), wings=-0.7, tail=1.0, head=-0.9, fire=0.0)))
    if keys:
        out = [out[i] for i in (0, 9, 12, 19, 20, 22, 24)]
    done = [(f"{action}_{view}", n, w.pose(**how)) for action, n, how in out]
    print(view, len(done), flush=True)
    return done


def outlines(figure, folder):
    views = BOSSES[figure]["views"]
    sheet = Image.new("RGB", (1024 * len(views), 1024))
    for c, v in enumerate(views.values()):
        im = Image.open(folder / f"{v['pic']}.png").convert("RGB").point(lambda q: min(255, int(q * 1.5 + 12)))
        d = ImageDraw.Draw(im)
        for k, p in enumerate(v["parts"]):
            col = ((255, 80, 80), (80, 255, 80), (255, 255, 60), (255, 120, 255), (90, 170, 255), (255, 160, 40), (255, 255, 255), (140, 255, 220))[k]
            d.line(p["outline"] + p["outline"][:1], fill=col, width=4)
            d.line([p["root"], p["tip"]], fill=col, width=2)
            d.ellipse((p["root"][0] - 8, p["root"][1] - 8, p["root"][0] + 8, p["root"][1] + 8), fill=col)
        sheet.paste(im, (c * 1024, 0))
    sheet.save(folder / "umriss.png")


def main():
    figure, folder = sys.argv[1], Path(sys.argv[2])
    boss = BOSSES[figure]
    if sys.argv[3:4] == ["umriss"]:
        return outlines(figure, folder)
    only = sys.argv[4].split(",") if len(sys.argv) > 4 else list(boss["views"])
    keys = len(sys.argv) > 3
    with ThreadPoolExecutor(3) as pool:
        per = dict(zip(only, pool.map(lambda view: frames(figure, folder, view, keys), only)))
    if keys:
        cell = 620
        sheet = Image.new("RGB", (cell * 7, cell * len(only)), wal.GROUND)
        for r, view in enumerate(only):
            for c, (_, _, im) in enumerate(per[view]):
                im = im.resize((cell, cell), Image.LANCZOS)
                sheet.paste(im, (c * cell, r * cell), im)
        return sheet.save(folder / "blatt.png")
    k = boss["height"] / boss["tall"]
    pics, anims, boxes = [], {}, []
    for action in ("idle", "walk", "attack", "hurt"):
        for view in only:
            v = boss["views"][view]
            pics += [(key, round((v["mid"] + PAD) * k), round((v["ground"] + PAD) * k), im) for key, _, im in per[view] if key == f"{action}_{view}"]
    for i, (key, x, y, im) in enumerate(pics):      # all views share one origin: the middle on the ground
        anims.setdefault(key, [i, 0])[1] += 1
        b = im.getchannel("A").point(lambda q: 255 if q > 6 else 0).getbbox()
        boxes.append((b[0] - x, b[1] - y, b[2] - x, b[3] - y))
    box = (min(b[0] for b in boxes) - 2, min(b[1] for b in boxes) - 2, max(b[2] for b in boxes) + 2, max(b[3] for b in boxes) + 2)
    w, h = box[2] - box[0], box[3] - box[1]
    cols = 8192 // w
    whole = Image.new("RGBA", (cols * w, ((len(pics) - 1) // cols + 1) * h))
    for i, (_, x, y, im) in enumerate(pics):
        whole.paste(im.crop((box[0] + x, box[1] + y, box[2] + x, box[3] + y)), (i % cols * w, i // cols * h))
    home = art_paths.ENEMIES_PAINTED
    whole.save(home / f"{boss['atlas']}.png")
    meta = {"cell": [w, h], "origin": [-box[0], -box[1]], "cols": cols, "rows": (len(pics) - 1) // cols + 1, "anims": anims}
    (home / f"{boss['atlas']}.json").write_text(json.dumps(meta), encoding="utf-8")
    print(boss["atlas"], len(pics), "Bilder zu", w, "x", h, "Atlas", whole.size)


if __name__ == "__main__":
    main()
