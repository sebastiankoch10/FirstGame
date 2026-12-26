"""Movement of the painted Glutwal (boss of the glass desert, chosen by the user 26.12.2026, picture C) out of its five
standing pictures. Nothing is painted anew, so it is the same animal in every picture.

Started with the Python of the image AI, which has torch (C:/BildKI/ComfyUI_windows_portable/python_embeded/python.exe -s):

    wal.py ORDNER            the atlas ember_whale.{png,json} in FirstGame_ArtPack/gegner_2026-12
    wal.py ORDNER blatt      only a sheet to look at, ORDNER/blatt.png

VIEWS, all in pixels of the standing picture: "mid" where it is in the middle, "fins": (outline, root, tip, near), a near fin
lies over the body, for it near is the outline of the skin under it; "lip": the edge of the lower lip, "throat": (points under the chin, points on the neck) for
the skin that stretches between them; "jaw": (outline of the lower jaw with its teeth, hinge, what is in front of it:
snout and upper teeth, the inside of the mouth); "chin": the front view, whose jaw moves straight up instead: rows (nothing
moves above, whole from, whole to, nothing below), middle and half width; "tail" / "head": (where the bend begins, where it
is whole, degrees for a full bend).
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
import wesen  # noqa: E402

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "assets"))
import art_paths  # noqa: E402

ON = "cuda" if torch.cuda.is_available() else "cpu"
PAD, SIDE = 130, 1024 + 260
HEIGHT, TALL = 590, 890                             # height in the game, height of the animal in the standing pictures
STEPS = 8
GROUND = (128, 138, 128)
# jaw in degrees: under 0 it opens wider, SHUT is shut
JAW = (-3, -8, -11, -11, 9, 1, 1, 0.4)              # the attack; from the fifth picture on shares of SHUT, see frames()
HEAT = (0.25, 0.6, 1.0, 1.0, 0.5, 0.15, 0.1, 0.0)
LUNGE = (-0.35, -0.8, -1.0, -0.7, 0.9, 1.15, 0.8, 0.3)

VIEWS = {
    "down": {"pic": "stand_down_821", "mid": 525, "ahead": (0, 46),
             "fins": [([(395, 490), (320, 505), (180, 700), (180, 840), (225, 830), (300, 735), (375, 670), (375, 600), (390, 540)], (365, 520), (205, 800), False),
                      ([(690, 470), (740, 520), (870, 740), (860, 810), (810, 770), (740, 690), (690, 660), (684, 590)], (695, 520), (840, 770), False)],
             "chin": (240, 392, 505, 780, 530, 150), "tail": ((560, 640), (575, 930), 11), "head": ((520, 560), (510, 100), 3)},
    "down_left": {"pic": "stand_down_left_801", "mid": 520, "ahead": (-40, 26),
                  "fins": [([(372, 525), (340, 540), (270, 680), (280, 765), (330, 730), (398, 655), (385, 590)], (375, 550), (296, 730), False),
                           ([(715, 505), (760, 540), (860, 760), (850, 850), (800, 790), (730, 700), (698, 640), (700, 580)], (712, 540), (838, 820), False),
                           ([(548, 478), (575, 462), (612, 470), (640, 540), (645, 640), (650, 752), (628, 748), (590, 640), (560, 540)], (585, 490), (640, 740), [(540, 460), (650, 460), (690, 610), (643, 725), (622, 765), (560, 640)])],
                  "jaw": ([(196, 345), (225, 355), (300, 380), (350, 325), (420, 330), (495, 298), (522, 300), (545, 340), (520, 420), (455, 478), (400, 505), (300, 505), (235, 480), (205, 440)],
                          (512, 300), [(170, 60), (540, 60), (540, 296), (440, 292), (400, 325), (290, 322), (215, 325), (180, 270)],
                          [(190, 200), (512, 290), (512, 305), (380, 400), (290, 430), (225, 430)]),
                  "lip": [(215, 442), (300, 422), (380, 382), (440, 350), (500, 310)],
                  "throat": ([(300, 494), (420, 480), (520, 420)], [(560, 440), (540, 530), (450, 548), (376, 530)]),
                  "tail": ((560, 640), (610, 930), 10), "head": ((560, 560), (380, 200), 5)},
    "left": {"pic": "stand_left_801", "mid": 480, "ahead": (-48, 0),
             "fins": [([(350, 530), (380, 580), (392, 600), (365, 640), (345, 680), (315, 768), (285, 740), (290, 650), (325, 560)], (365, 560), (305, 750), False),
                      ([(445, 470), (490, 448), (535, 470), (545, 530), (520, 590), (440, 640), (385, 705), (352, 766), (340, 740), (365, 650), (420, 540)], (500, 480), (352, 750), [(395, 585), (440, 650), (560, 610), (560, 440), (450, 440), (400, 500)])],
             "jaw": ([(138, 340), (165, 350), (215, 345), (250, 340), (290, 340), (340, 325), (395, 328), (430, 312), (460, 325), (478, 350), (460, 410), (420, 465), (320, 505), (230, 495), (175, 465), (150, 420)],
                     (446, 322), [(110, 80), (455, 80), (455, 318), (380, 300), (300, 318), (240, 325), (120, 300)],
                     [(140, 180), (446, 312), (440, 328), (330, 400), (240, 425), (170, 430)]),
             "lip": [(172, 440), (250, 412), (330, 392), (400, 350), (430, 330)],
             "throat": ([(255, 488), (380, 475), (465, 400)], [(500, 420), (480, 530), (410, 570), (346, 532)]),
             "tail": ((640, 620), (800, 890), 9), "head": ((580, 520), (330, 200), 5)},
    "up_left": {"pic": "stand_up_left_802", "mid": 520, "ahead": (-38, -28),
                "fins": [([(345, 470), (400, 450), (440, 470), (440, 530), (412, 590), (380, 645), (320, 725), (235, 825), (220, 790), (240, 690), (300, 570)], (405, 490), (238, 800), [(345, 440), (450, 440), (450, 660), (388, 645), (352, 520)]),
                         ([(706, 475), (760, 530), (855, 740), (850, 790), (800, 740), (735, 665), (692, 610), (700, 540)], (706, 510), (840, 765), False)],
                "jaw": ([(272, 280), (292, 275), (330, 240), (360, 245), (378, 290), (350, 380), (334, 405), (300, 360), (295, 320)],
                        (372, 250), [(260, 90), (400, 90), (400, 244), (345, 240), (300, 255), (268, 255)],
                        [(290, 160), (362, 225), (362, 262), (312, 335), (296, 310)]),
                "lip": [(312, 335), (345, 285)],
                "tail": ((560, 640), (610, 930), 10), "head": ((560, 560), (440, 100), 4)},
    "up": {"pic": "stand_up_801", "mid": 527, "ahead": (0, -34),
           "fins": [([(350, 440), (362, 470), (362, 590), (345, 660), (260, 760), (205, 830), (175, 790), (180, 690), (230, 545)], (355, 490), (207, 800), False),
                    ([(690, 440), (730, 455), (810, 550), (870, 690), (860, 800), (825, 830), (760, 720), (690, 655), (680, 590)], (695, 490), (828, 800), False)],
           "tail": ((527, 640), (527, 930), 11), "head": ((527, 560), (520, 100), 3)}}
SHUT = {"down_left": 23, "left": 23, "up_left": 20}


def mask(outline, soft=0.0):
    m = Image.new("L", (SIDE, SIDE))
    ImageDraw.Draw(m).polygon([(x + PAD, y + PAD) for x, y in outline], fill=255)
    m = np.asarray(m).astype(np.float32) / 255
    return ndimage.gaussian_filter(m, soft) if soft else m


def lay(a):
    """A picture of numpy on the graphics card."""
    return torch.from_numpy(np.ascontiguousarray(a, np.float32)).to(ON)


def sampled(pic, ys, xs):
    """pic (rows, columns[, colours]) at these places; it is weighted with its cover, so no dark or grey rim appears."""
    flat = pic.ndim == 2
    t = (pic[..., None] if flat else pic).permute(2, 0, 1)[None]
    grid = torch.stack([xs, ys], -1)[None] * (2 / (SIDE - 1)) - 1
    out = torch.nn.functional.grid_sample(t, grid, mode="bilinear" if flat else "bicubic", align_corners=True)[0]
    out = out.permute(1, 2, 0).clamp(0, 1)
    return out[..., 0] if flat else torch.cat([torch.minimum(out[..., :3], out[..., 3:]), out[..., 3:]], -1)


def over(under, one):
    return one + under * (1 - one[..., 3:])


def smooth(t):
    t = t.clip(0, 1)
    return t * t * (3 - 2 * t)


class Whale:
    def __init__(self, folder, view):
        self.v = v = VIEWS[view]
        self.view = view
        a = wesen.plain(folder / f"{v['pic']}.png").astype(np.float32) / 255
        a[..., :3] *= a[..., 3:]
        pic = np.zeros((SIDE, SIDE, 4), np.float32)
        pic[PAD:PAD + 1024, PAD:PAD + 1024] = a
        self.ys, self.xs = np.mgrid[:SIDE, :SIDE].astype(np.float32)
        body, self.fins = pic.copy(), []
        for outline, root, tip, near in v["fins"]:
            m = mask(outline, 0.7)[..., None]
            d = np.subtract(tip, root).astype(float)
            t = ((self.xs - PAD - root[0]) * d[0] + (self.ys - PAD - root[1]) * d[1]) / (d @ d)
            self.fins.append((pic * m, np.clip(t, 0, 1.2), root, near))
            gone = m[..., 0]
            if near:                                # the skin goes on under it, taken from beside the fin
                solid = (ndimage.binary_dilation(gone > 0.02, iterations=9) | (ndimage.minimum_filter(body[..., 3], 9) < 0.98))
                iy, ix = ndimage.distance_transform_edt(solid, return_distances=False, return_indices=True)
                skin = ndimage.gaussian_filter(body[iy, ix], (7, 7, 0))
                skin[..., :3] = 0.35 * skin[..., :3] + 0.65 * np.array((0.11, 0.105, 0.13)) * skin[..., 3:]
                inside = mask(near, 1.5)
                body = body * (1 - gone[..., None]) + skin * (gone * inside)[..., None]
            else:                                   # its root stays on the body
                body = body * (1 - gone * smooth((t - 0.09) / 0.1))[..., None]
        parts, _ = ndimage.label(body[..., 3] > 0.15)      # crumbs of the outlines of the fins go
        body *= ndimage.binary_dilation(parts == np.bincount(parts.ravel())[1:].argmax() + 1, iterations=3)[..., None]
        self.body = body
        if "jaw" in v:
            jaw, self.hinge, front, inner = v["jaw"]
            lower, upper = mask(jaw, 0.7), mask(front, 0.7)
            rgb = pic[..., :3]
            lit = (rgb[..., 0] - rgb[..., 2] > 0.14) | (rgb.min(-1) > 0.72)    # not the shine in the air before it
            warm = np.clip((rgb.max(-1) - 0.33) / 0.12, 0, 1) * lit      # teeth are black, the inside of the mouth glows
            hole = mask(inner)
            self.jaw = pic * lower[..., None]
            self.front = pic * (upper * (1 - hole * warm))[..., None]
            seen = hole * warm * (1 - lower)                        # the throat goes on behind the lower jaw
            far, (iy, ix) = ndimage.distance_transform_edt(seen < 0.9, return_indices=True)
            behind = ((far < 90) & (mask(jaw) + hole > 0.5) & (self.xs - PAD > self.hinge[0] - 165)).astype(np.float32)
            deep = ndimage.gaussian_filter(pic[iy, ix], (3, 3, 0))
            self.inner = np.where((seen > 0.5)[..., None], pic * seen[..., None], deep * ndimage.gaussian_filter(behind, 1)[..., None])
            lip = v["lip"]                                          # what is under the lower lip is no throat
            self.under = mask([*lip, self.hinge, (self.hinge[0] + 20, 1000), (-120, 1000), (-120, lip[0][1])])
            off = ndimage.maximum_filter(lower, 5) * np.clip((self.hinge[0] - 60 - self.xs + PAD) / 60, 0, 1)      # only the root of the jaw stays on the body
            self.rest = self.body * (1 - np.maximum(hole, off))[..., None]
            self.mouth = np.mean(np.array(inner), 0)
        else:
            self.mouth = np.array((530, 380)) if view == "down" else None
        self.xs, self.ys, self.body = lay(self.xs), lay(self.ys), lay(self.body)
        self.fins = [(lay(pic), lay(t), root, near) for pic, t, root, near in self.fins]
        for name in ("jaw", "front", "inner", "under", "rest"):
            if hasattr(self, name):
                setattr(self, name, lay(getattr(self, name)))

    def turned(self, pic, degrees):
        """Round the hinge, clockwise as seen."""
        c, s = math.cos(math.radians(-degrees)), math.sin(math.radians(-degrees))
        x, y = self.xs - self.hinge[0] - PAD, self.ys - self.hinge[1] - PAD
        return sampled(pic, self.hinge[1] + PAD + s * x + c * y, self.hinge[0] + PAD + c * x - s * y)

    def throat(self, degrees):
        """The skin between the chin and the neck, stretched when the jaw goes up."""
        c, s = math.cos(math.radians(degrees)), math.sin(math.radians(degrees))
        chin = [(self.hinge[0] + c * (x - self.hinge[0]) - s * (y - self.hinge[1]), self.hinge[1] + s * (x - self.hinge[0]) + c * (y - self.hinge[1]))
                for x, y in self.v["throat"][0]]
        neck = self.v["throat"][1]
        (x0, y0), (x1, y1) = chin[0], neck[-1]
        front = [(x0 + (x1 - x0) * t + 26 * math.sin(math.pi * t), y0 + (y1 - y0) * t) for t in np.linspace(0, 1, 12)]      # drawn in a little
        im = Image.new("RGBA", (SIDE * 2, SIDE * 2))
        d = ImageDraw.Draw(im)
        big = [((x + PAD) * 2, (y + PAD) * 2) for x, y in chin[::-1] + front + neck[::-1]]
        d.polygon(big, fill=(30, 28, 33, 255))
        for k in (0.3, 0.6):                        # folds
            d.line([((x + 60 * k + PAD) * 2, (y + 14 * k + PAD) * 2) for x, y in front[1:-1]], fill=(12, 11, 14, 255), width=5)
        d.line([((x + PAD) * 2, (y + PAD) * 2) for x, y in front], fill=(6, 5, 8, 255), width=12, joint="curve")
        a = np.asarray(im.convert("RGBa").resize((SIDE, SIDE), Image.LANCZOS)).astype(np.float32) / 255
        return lay(a)

    def bitten(self, shut):
        """The animal without its fins, its mouth shut by so many degrees (or, from the front, by this share of 23)."""
        if "jaw" in self.v:
            if abs(shut) < 0.1:
                return self.body
            low = self.rest if shut < 1 or "throat" not in self.v else over(self.throat(shut), self.rest)
            inner = self.inner * (1 - self.turned(self.under, shut))[..., None]
            out = over(over(inner, low), self.turned(self.jaw, shut))
            return over(out, self.front)
        if "chin" in self.v:
            y0, y1, y2, y3, mid, half = self.v["chin"]
            side = 1 - smooth(((self.xs - PAD - mid).abs() - half) / 45)
            sy = self.ys
            for _ in range(14):
                y = sy - PAD
                sy = self.ys + 118 * shut / 23 * side * ((y - y0) / (y1 - y0)).clip(0, 1) * (1 - smooth((y - y2) / (y3 - y2)))
            return sampled(self.body, sy, self.xs)
        return self.body

    def heated(self, pic, heat):
        """The furnace in its throat flares up and shines on what is round it."""
        if heat <= 0.01:
            return pic
        rgb, a = pic[..., :3], pic[..., 3:]
        fire = ((rgb[..., 0] - rgb[..., 2]) * 2.2 - 0.35).clip(0, 1) * heat
        rgb = rgb + (lay(np.array((1.0, 0.86, 0.55))) * a - rgb) * (fire * 0.6)[..., None]
        out = torch.cat([rgb, a], -1)
        if self.mouth is not None:
            x, y = (float(q) + PAD for q in self.mouth)
            glow = torch.exp(-(((self.xs - x) / 150) ** 2 + ((self.ys - y) / 120) ** 2)) * heat * (0.42 if self.view != "up_left" else 0.25)
            out[..., :3] += glow[..., None] * lay(np.array((1.0, 0.42, 0.1))) * a * 0.55
        return out.clip(0, 1)

    def pose(self, shut=0.0, fin=0.0, tail=0.0, head=0.0, heat=0.0, shift=(0, 0)):
        back, near = torch.zeros((SIDE, SIDE, 4), device=ON), []
        for k, (pic, t, root, close) in enumerate(self.fins):
            side = 1 if VIEWS[self.view]["fins"][k][2][0] < root[0] else -1
            r = math.radians(-side * 17 * fin) * t.clip(0, 1)      # the tip goes further than the root
            c, s = r.cos(), r.sin()
            x, y = self.xs - root[0] - PAD, self.ys - root[1] - PAD
            moved = sampled(pic, root[1] + PAD + s * x + c * y, root[0] + PAD + c * x - s * y)
            if close:
                near.append(moved)
            else:
                back = over(back, moved)
        out = over(back, self.bitten(shut))
        for one in near:
            out = over(out, one)
        out = self.heated(out, heat)
        sx, sy = self.xs - float(shift[0]), self.ys - float(shift[1])
        px, py = sx, sy
        for _ in range(3):
            dx, dy = torch.zeros_like(px), torch.zeros_like(py)
            for amount, (a, b, degrees) in ((tail, self.v["tail"]), (head, self.v["head"])):
                d = np.subtract(b, a).astype(float)
                w = smooth(((sx - a[0] - PAD) * d[0] + (sy - a[1] - PAD) * d[1]) / (d @ d)) * math.radians(degrees * amount)
                x, y = sx - a[0] - PAD, sy - a[1] - PAD
                dx += w.cos() * x - w.sin() * y - x
                dy += w.sin() * x + w.cos() * y - y
            sx, sy = px - dx, py - dy
        return self.small(sampled(out, sy, sx))

    def small(self, pic):
        """At the size of the game on a canvas whose middle is (mid, 960)."""
        k = HEIGHT / TALL
        a = pic.cpu().numpy()
        a[..., :3] /= np.maximum(a[..., 3:], 1e-4)
        im = Image.fromarray((a.clip(0, 1) * 255).round().astype(np.uint8), "RGBA").convert("RGBa")
        size = round(SIDE * k)
        return im.resize((size, size), Image.LANCZOS).convert("RGBA")


def frames(folder, view):
    w = Whale(folder, view)
    ahead, shut = np.array(w.v["ahead"], float), SHUT.get(view, 23)
    wave = [math.sin(2 * math.pi * n / STEPS) for n in range(STEPS)]
    late = [math.sin(2 * math.pi * (n - 1.5) / STEPS) for n in range(STEPS)]
    out = []
    for n in range(STEPS):                          # it breathes: jaw and glow follow the beat of the fins
        out.append(("idle", n, w.pose(2.5 * wave[n], 0.55 * wave[n], 0.55 * late[n], 0.3 * late[n], 0.12 + 0.12 * wave[n], (0, 5 * wave[n]))))
    for n in range(STEPS):
        out.append(("walk", n, w.pose(1.5 * wave[n], 1.25 * wave[n], 1.3 * late[n], 0.6 * late[n], 0.1, (0, 9 * wave[n]))))
    for n in range(STEPS):                          # back and wide open, the furnace flares, then the jaws snap shut
        jaw = JAW[n] if n < 4 else shut * (0.55, 1.0, 1.0, 0.4)[n - 4]
        far = LUNGE[n]
        out.append(("attack", n, w.pose(jaw, -1.1 * far, -0.9 * far, 1.6 * far, HEAT[n], tuple(ahead * far))))
    out.append(("hurt", 0, w.pose(12, 1.2, 1.2, -1.2, 0.0, tuple(-ahead * 0.5))))
    print(view, len(out), flush=True)
    return [(f"{action}_{view}", n, im) for action, n, im in out]


def main():
    folder = Path(sys.argv[1])
    only = sys.argv[3].split(",") if len(sys.argv) > 3 else list(VIEWS)
    with ThreadPoolExecutor(3) as pool:
        per = dict(zip(only, pool.map(lambda view: frames(folder, view), only)))
    k = HEIGHT / TALL
    if len(sys.argv) > 2:
        cell = 330
        sheet = Image.new("RGB", (cell * 13, cell * len(only)), GROUND)
        for r, view in enumerate(only):
            for c, i in enumerate((0, 2, 4, 10, 14, 16, 18, 20, 21, 22, 23, 24)):
                im = per[view][i][2].resize((cell, cell), Image.LANCZOS)
                sheet.paste(im, (c * cell, r * cell), im)
        sheet.save(folder / "blatt.png")
        return print(folder / "blatt.png")
    pics, anims = [], {}
    for action in ("idle", "walk", "attack", "hurt"):
        for view in only:
            pics += [(key, VIEWS[view]["mid"], im) for key, _, im in per[view] if key == f"{action}_{view}"]
    # every picture is cut to its own middle, so all views share one origin: the middle, the lowest point of the tail
    boxes = []
    for i, (key, mid, im) in enumerate(pics):
        anims.setdefault(key, [i, 0])[1] += 1
        b, x = im.getchannel("A").point(lambda q: 255 if q > 6 else 0).getbbox(), round((mid + PAD) * k)
        boxes.append((b[0] - x, b[1], b[2] - x, b[3]))
    box = (min(b[0] for b in boxes) - 2, min(b[1] for b in boxes) - 2, max(b[2] for b in boxes) + 2, max(b[3] for b in boxes) + 2)
    w, h = box[2] - box[0], box[3] - box[1]
    cols = 8192 // w
    whole = Image.new("RGBA", (cols * w, ((len(pics) - 1) // cols + 1) * h))
    for i, (_, mid, im) in enumerate(pics):
        x = round((mid + PAD) * k)
        whole.paste(im.crop((box[0] + x, box[1], box[2] + x, box[3])), (i % cols * w, i // cols * h))
    home = art_paths.ENEMIES_PAINTED
    whole.save(home / "ember_whale.png")
    meta = {"cell": [w, h], "origin": [-box[0], round((960 + PAD) * k) - box[1]], "cols": cols, "rows": (len(pics) - 1) // cols + 1, "anims": anims}
    (home / "ember_whale.json").write_text(json.dumps(meta), encoding="utf-8")
    print("ember_whale", len(pics), "Bilder zu", w, "x", h, "Atlas", whole.size)


if __name__ == "__main__":
    main()
