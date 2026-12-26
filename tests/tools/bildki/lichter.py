"""Movement of the two will-o'-the-wisps (26.12.2026), lanterns of roots that float. Nothing is painted anew: smoke waves, the
flame flickers, the little roof lies on the air and follows the cage late. In the strike the light first draws in, then the
flame flares up, the roof is thrown off and everything lunges forward. When it dies the flame goes out and the pieces fall.

Started with the Python of the image AI like bossfiguren.py, with the same words behind it (blatt, umriss):

    lichter.py klein C:/BildKI/bilder/irrlicht [blatt [ansichten]|umriss]

LIGHTS[figure]["views"][view], all in pixels of the picture: "pic", "mid" and "ground": where its shadow falls, "ahead": one
lunge, "flame": (x, y, half as wide, half as high) round the fire, "parts" from the farthest to the nearest: part(...).
"""
import math
import os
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

GLOW = (0.30, 0.95, 0.86)
#        the light draws in ...        then it bursts
DRAW = (0.4, 0.8, 1.0, 1.0, 0.0, 0.0, 0.0, 0.0)
BURST = (0.0, 0.0, 0.0, 0.0, 1.0, 0.9, 0.55, 0.2)
LUNGE = (-0.3, -0.7, -1.0, -1.05, 0.9, 1.0, 0.7, 0.3)


def part(kind, outline, at, waves=(), pic=None, flip=None, shift=0):
    """kind: "cage", "roof" (floats above and lags behind) or "bits" (splinters that float along), at: round which it tips,
    waves: [(root, tip, how far)] smoke that waves more and more from root to tip, pic: cut out of another picture, flip: mirrored
    at this upright line, shift: moved to the right; at and waves are where it is afterwards."""
    return {"kind": kind, "outline": outline, "at": at, "waves": waves, "pic": pic, "flip": flip, "shift": shift}


WHOLE = [(0, 0), (1023, 0), (1023, 1023), (0, 1023)]
TAIL_END = [(518, 742), (530, 800), (600, 850), (620, 1000), (460, 1000), (400, 850), (410, 740)]
ROOF = [(180, 480), (250, 380), (330, 340), (300, 240), (300, 20), (560, 20), (640, 200), (740, 330), (820, 560), (740, 680), (690, 600), (640, 560), (560, 510), (500, 470), (465, 420), (430, 400), (330, 530), (300, 680), (230, 640)]
ROOF_BEHIND = ROOF[:13] + [(515, 485), (500, 450), (482, 445), (470, 466), (445, 471), (420, 470), (330, 530), (300, 680), (230, 640)]
HALF_ROOF = [(486, 275), (500, 295), (512, 318), (530, 303), (560, 298), (583, 285), (585, 262), (565, 240), (592, 205), (608, 235), (603, 285), (640, 280), (650, 300), (647, 328), (700, 328), (714, 370), (692, 416), (680, 400), (740, 430), (780, 560), (720, 650), (690, 600), (640, 560), (560, 510), (520, 488), (500, 470), (486, 440)]
PLUME_CUT = [(300, 20), (560, 20), (540, 180), (578, 280), (595, 298), (530, 304), (470, 270), (425, 251), (412, 255), (384, 250), (372, 255), (345, 246), (300, 220)]
CAGE = [(330, 480), (425, 480), (440, 425), (470, 425), (500, 485), (560, 520), (610, 550), (600, 690), (520, 700), (500, 735), (640, 800), (620, 1000), (460, 1000), (400, 850), (330, 700)]
CAGE_SIDE = [(300, 510), (345, 500), (388, 480), (394, 466), (407, 466), (414, 480), (425, 505), (440, 470), (458, 462), (478, 505), (485, 520), (545, 510), (580, 570), (560, 760), (520, 760), (510, 690), (450, 720), (540, 820), (500, 1000), (380, 1000), (360, 850), (330, 700)]
CAGE_FRONT = [(342, 515), (392, 485), (425, 485), (435, 470), (455, 440), (475, 440), (482, 478), (512, 478), (530, 487), (560, 507), (578, 502), (595, 498), (625, 520), (614, 590), (602, 625), (600, 655), (560, 660), (535, 690), (512, 735)] + TAIL_END + [(342, 640)]
CAGE_BEHIND = [(345, 520), (382, 505), (395, 488), (412, 490), (430, 510), (445, 470), (455, 450), (470, 480), (490, 490), (500, 478), (512, 485), (518, 520), (540, 505), (560, 535), (588, 530), (604, 565), (604, 625), (598, 652), (560, 655), (528, 690), (512, 735)] + TAIL_END + [(395, 700), (345, 600)]
CAGE_BACK = [(340, 505), (352, 500), (372, 515), (376, 500), (395, 500), (398, 488), (415, 488), (440, 520), (448, 490), (455, 484), (470, 500), (482, 480), (490, 448), (502, 450), (508, 500), (518, 512), (540, 505), (560, 530), (598, 500), (606, 510), (598, 548), (615, 530), (630, 515), (640, 520), (622, 560), (615, 600), (625, 572), (648, 565), (652, 625), (625, 660), (645, 680), (632, 710), (652, 772), (640, 774), (600, 735), (560, 722), (512, 737)] + TAIL_END + [(410, 735), (418, 770), (400, 775), (385, 720), (345, 775), (340, 765), (360, 700), (385, 680), (348, 610)]
BITS = [(605, 560), (650, 550), (700, 590), (700, 700), (640, 760), (520, 725), (525, 690), (600, 670)]
STRAND = [(520, 735), (640, 735), (660, 860), (595, 850), (560, 790), (520, 780)]
HORN = [(0, 0), (640, 0), (640, 320), (0, 320)]
LOOP = [(640, 175), (1023, 175), (1023, 425), (700, 418), (668, 402), (652, 385), (655, 345), (640, 320)]   # here a loop of smoke too many was painted
PLUME, TAIL = ((560, 280), (480, 60), 30), ((450, 720), (520, 960), 34)


def small(cage, x, ahead, *roof, pic=None, flip=None):
    """One view of the small light: cage and tail, the strand and the splinters beside it and its roof."""
    def there(at):
        return (2 * flip - at[0], at[1]) if flip else at
    waves = [(there(root), there(tip), far) for root, tip, far in (((520, 750), (610, 830), 12), TAIL)]
    return {"pic": pic, "mid": there((480, 0))[0], "ground": 965, "ahead": ahead, "flame": (*there((x, 590)), 85, 105), "parts": [
        part("bits", STRAND, there((570, 770)), waves[:1], flip=flip), part("cage", cage, there((x, 590)), waves[1:], flip=flip),
        part("bits", BITS, there((600, 640)), flip=flip), *roof]}


def even():
    """The roof seen straight from the front or from behind: its right half twice."""
    return [part("roof", PLUME_CUT, (487, 420), [PLUME], pic="klein_down_801"), part("roof", HALF_ROOF, (487, 420), pic="klein_down_801"),
            part("roof", HALF_ROOF, (487, 420), pic="klein_down_801", flip=487)]


def great(pic, ahead, *patches):
    """One view of the great light, a round cage in one piece with its smoke above and its strands below; patches:
    (outline, picture) what comes from another picture of the same size and place."""
    waves = [((500, 330), (590, 60), 34), ((510, 600), (510, 960), 36)]
    parts = [part("cage", WHOLE, (505, 530), waves) | {"away": [outline for outline, _ in patches]}]
    parts += [part("cage", outline, (505, 530), waves, pic=other) for outline, other in patches]
    return {"pic": pic, "mid": 510, "ground": 965, "ahead": ahead, "flame": (505, 530, 110, 90), "parts": parts}


LIGHTS = {"klein": {"atlas": "forest_wisp", "height": 174, "tall": 900, "drop": (245, 270), "falls": 58, "views": {
    "down": small(CAGE_FRONT, 490, (0, 38), *even(), pic="klein_down_801"),
    "down_left": small(CAGE, 455, (-36, 20), part("roof", ROOF, (490, 420), [PLUME]), pic="klein_down_left_0"),
    "left": {"pic": "klein_left_811", "mid": 480, "ground": 965, "ahead": (-42, 0), "flame": (445, 590, 70, 100), "parts": [
        part("bits", STRAND, (570, 770), [((520, 750), (610, 830), 12)], pic="klein_down_left_0"),
        part("cage", CAGE_SIDE, (445, 590), [((442, 720), (480, 960), 34)], shift=45),
        part("roof", ROOF, (490, 420), [PLUME], pic="klein_down_left_0")]},
    "up_left": small(CAGE_BEHIND, 455, (-36, -18), part("roof", ROOF_BEHIND, (470, 420), [((400, 280), (480, 60), -30)], flip=480), pic="klein_up_left_801", flip=480),
    "up": small(CAGE_BACK, 478, (0, -32), *even(), pic="klein_up_801"),
}}, "gross": {"atlas": "forest_wisp_great", "height": 265, "tall": 900, "drop": (270, 270), "falls": 34, "views": {
    "down": great("gross_down_0", (0, 40)),
    "down_left": great("gross_down_0", (-38, 22)),
    "left": great("gross_left_821", (-46, 0), (LOOP, "gross_down_0")),
    "up_left": great("gross_hinten", (-38, -20), (HORN, "gross_left_821")),
    "up": great("gross_hinten", (0, -34)),
}}}


def free(path):
    """The picture cut free with all its loose pieces. The ground is what can be reached from the rim without crossing ink or smoke;
    a beam of light on it is ground too."""
    a = np.asarray(Image.open(path).convert("RGB")).astype(np.float32)
    ground = np.median(np.concatenate([a[:40].reshape(-1, 3), a[-40:].reshape(-1, 3)]), 0)
    d = a - ground
    like = (d[..., 0] > -0.14 * ground[0]) & (d[..., 0] < 45) & (np.abs(d[..., 1]) < 42) & (np.abs(d[..., 2]) < 42)
    areas, count = ndimage.label(like)
    rim = np.unique(np.concatenate([areas[0], areas[-1], areas[:, 0], areas[:, -1]]))
    index = np.arange(count + 1)
    tone = np.stack([ndimage.median(d[..., c], areas, index) for c in range(3)], -1)
    is_ground = (np.abs(tone).max(1) < 16) & (np.bincount(areas.ravel()) > 25)
    is_ground[rim], is_ground[0] = True, False
    pieces, count = ndimage.label(~is_ground[areas], np.ones((3, 3)))
    ink = np.asarray(ndimage.minimum(a.max(-1), pieces, np.arange(count + 1)))
    keep = (np.bincount(pieces.ravel()) > 60) & (ink < 0.55 * ground.mean())
    keep[0] = False
    alpha = ndimage.gaussian_filter(keep[pieces].astype(np.float32), 0.6)[..., None]
    return np.concatenate([a / 255 * alpha, alpha], -1)


class Light(boss.Puppet):
    def __init__(self, light, folder, view):
        self.boss, self.v = light, light["views"][view]
        v = self.v
        ys, xs = np.mgrid[:SIDE, :SIDE].astype(np.float32)
        self.parts = []
        for p in v["parts"]:
            pic = self.cut(folder / f"{p['pic'] or v['pic']}.png") * mask(p["outline"], 0.7)[..., None]
            for outline in p.get("away", ()):
                pic = pic * (1 - mask(outline, 0.7))[..., None]
            if p["flip"]:
                pic = ndimage.shift(pic[:, ::-1], (0, 2 * (p["flip"] + PAD) - (SIDE - 1), 0), order=1)
            if p["shift"]:
                pic = np.roll(pic, p["shift"], 1)
            self.parts.append((p, lay(pic)))
        x, y, wide, high = v["flame"]
        far = np.hypot((xs - PAD - x) / wide, (ys - PAD - y) / high)
        self.fire = lay(smooth((1.15 - far) / 0.45))
        self.ys, self.xs = lay(ys), lay(xs)

    @staticmethod
    def cut(path):
        kept = path.parent / "schnitt" / f"{path.stem}_{path.stat().st_mtime_ns}_{zlib.crc32(b'2')}.npy"
        if not kept.exists():
            kept.parent.mkdir(exist_ok=True)
            own = kept.with_name(f"{kept.stem}_{os.getpid()}.npy")        # the views are made side by side
            np.save(own, free(path).astype(np.float16))
            os.replace(own, kept)
        pic = np.zeros((SIDE, SIDE, 4), np.float32)
        pic[PAD:PAD + 1024, PAD:PAD + 1024] = np.load(kept)
        return pic

    def pose(self, by=(0.0, 0.0), tilt=0.0, roof=(0.0, 0.0, 0.0), phase=0.0, wave=1.0, drag=(0.0, 0.0), fire=0.0, grow=0.0, glow=0.1, fade=0.0):
        """by, tilt: how far it moves and tips (degrees clockwise), roof: (x, y, degrees) on top of that, phase and wave: of the smoke,
        drag: where the ends of the smoke are pulled, fire: how much brighter (below 0 darker) the flame is, grow: how much bigger,
        glow: the light round it, fade: how much of the smoke is gone, from the ends on."""
        out = torch.zeros((SIDE, SIDE, 4), device=ON)
        cx, cy = self.v["flame"][:2]
        if glow > 0:
            x, y, wide, high = self.v["flame"]
            far = ((self.xs - PAD - x - by[0]) / (2.3 * wide)) ** 2 + ((self.ys - PAD - y - by[1]) / (2.0 * high)) ** 2
            cover = (glow * torch.exp(-1.6 * far))[..., None]
            out = torch.cat([cover * tone for tone in GLOW] + [cover * 0.8], -1)
            out[..., :3] = torch.minimum(out[..., :3], out[..., 3:])
        for p, pic in self.parts:
            move, turn, at = np.array(by, float), tilt, p["at"]
            if p["kind"] == "cage":
                at = (cx, cy)
            else:
                r = math.radians(tilt)
                x, y = at[0] - cx, at[1] - cy
                move += (math.cos(r) * x - math.sin(r) * y - x, math.sin(r) * x + math.cos(r) * y - y)
                k = 1.0 if p["kind"] == "roof" else 0.55
                move += np.array(roof[:2]) * (k, k) if p["kind"] == "roof" else np.array((-roof[1] * 0.4, roof[1] * 0.3))
                turn += roof[2] * k
            out = over(out, self.moved(p, pic, move, turn, at, phase, wave, drag, fire, grow, fade))
        return self.small(out)

    def moved(self, p, pic, move, turn, at, phase, wave, drag, fire, grow, fade):
        r = math.radians(turn)
        x, y = self.xs - PAD - at[0] - float(move[0]), self.ys - PAD - at[1] - float(move[1])
        px, py = math.cos(r) * x + math.sin(r) * y + at[0], -math.sin(r) * x + math.cos(r) * y + at[1]
        dx, dy, left = torch.zeros_like(px), torch.zeros_like(px), torch.ones_like(px)
        for n, (root, tip, far) in enumerate(p["waves"]):
            long = math.dist(root, tip)
            ax, ay = (tip[0] - root[0]) / long, (tip[1] - root[1]) / long
            s = (((px - root[0]) * ax + (py - root[1]) * ay) / long).clip(0, 1.3)
            bend = far * wave * s ** 1.2 * torch.sin(phase - 4.2 * s + 1.3 * n)
            pull = min(1.0, long / 220) * s ** 1.5
            dx, dy = dx - ay * bend + drag[0] * pull, dy + ax * bend + drag[1] * pull
            if fade > 0:
                left = left * (1 - ((s - 1.12 + fade) / 0.22).clip(0, 1))
        px, py = px - dx, py - dy
        if p["kind"] == "cage":
            fx, fy, wide, high = self.v["flame"]
            u, v = (px - fx) / wide, (py - fy) / high
            hold = (1.25 - torch.sqrt(u * u + v * v)).clip(0, 1) ** 0.8 * (py < fy + high * 1.2)
            up = (0.6 - 0.5 * v).clip(0, 1)                       # the tip of the flame dances, its foot stays
            px = px - hold * up * wide * (0.13 * torch.sin(phase * 2 - 3.0 * v) + 0.07 * torch.sin(phase * 3 + 5 * v))
            py = py - hold * up * high * 0.10 * math.sin(phase * 2 + 1.0)
            if grow:
                px, py = px - hold * (px - fx) * grow * 0.45, py - hold * (py - fy - 0.5 * high) * grow * 0.45
        out = sampled(pic, py + PAD, px + PAD)
        if p["waves"] and fade > 0:
            out = out * left[..., None]
        if p["kind"] == "cage" and fire:
            lit = sampled(self.fire, py + PAD, px + PAD)
            rgb, a = out[..., :3], out[..., 3:]
            teal = ((rgb[..., 1] - rgb[..., 0]) * 3.2).clip(0, 1) * lit
            if fire > 0:
                own = lay(np.array(GLOW))
                rgb = rgb + (a - rgb) * (teal * fire * 0.42)[..., None] + own * a * (lit * fire * 0.10)[..., None]
            else:
                white = ((rgb.amin(-1) - 0.45) * 5).clip(0, 1) * lit
                rgb = rgb * (1 + fire * torch.maximum(teal, white))[..., None]
            out = torch.cat([torch.minimum(rgb, a), a], -1)
        return out


def frames(name, folder, view, keys=False):
    w = Light(LIGHTS[name], folder, view)
    v, light = w.v, w.boss
    ahead = np.array(v["ahead"], float)
    side = 1 if ahead[0] > 0 else -1 if ahead[0] < 0 else 0
    lean = 10 * side * min(1, abs(ahead[0]) / 40)                 # it tips to where it flies
    wave = [math.sin(2 * math.pi * n / STEPS) for n in range(STEPS)]
    late = [math.sin(2 * math.pi * (n - 1.3) / STEPS) for n in range(STEPS)]
    turn = [2 * math.pi * n / STEPS for n in range(STEPS)]
    out = []
    for n in range(STEPS):
        out.append(("idle", n, dict(by=(0, 13 * wave[n]), tilt=1.8 * late[n], roof=(4 * late[n], 9 * late[n], 2.2 * wave[n]), phase=turn[n],
                                    fire=0.25 + 0.25 * wave[2 * n % STEPS], glow=0.16 + 0.05 * wave[2 * n % STEPS])))
    for n in range(STEPS):
        out.append(("walk", n, dict(by=(9 * late[n] * (side == 0), 17 * wave[n]), tilt=lean + 2.5 * late[n], roof=(-6 * side + 5 * late[n], 13 * late[n], 3.0 * wave[n] - 0.4 * lean),
                                    phase=turn[n], wave=1.35, drag=tuple(-1.7 * ahead), fire=0.25 + 0.2 * wave[2 * n % STEPS], glow=0.18)))
    for n in range(STEPS):
        d, b = DRAW[n], BURST[n]
        out.append(("attack", n, dict(by=tuple(ahead * LUNGE[n] * 1.5 + (0, 16 * d - 14 * b)), tilt=lean * 1.4 * LUNGE[n], roof=(-0.5 * ahead[0] * b, 26 * d - 74 * b, -1.2 * lean * b + (0 if side else 7 * b)),
                                      phase=turn[n], wave=1.0 + 0.8 * b, drag=tuple(ahead * (1.2 * d - 2.6 * b) + (0, 0)), fire=-0.55 * d + 1.35 * b, grow=-0.55 * d + 1.0 * b, glow=0.05 + 0.75 * b)))
    out.append(("hurt", 0, dict(by=tuple(-ahead * 0.9), tilt=-1.5 * lean - (0 if side else 9), roof=(14 * (side or 1), -34, 13), phase=2.0, wave=1.8, drag=tuple(ahead * 1.6), fire=-0.45, glow=0.0)))
    drop = light["drop"]                                            # how far cage and roof are above the ground
    for n, (k, dim, gone) in enumerate(((0.16, -0.45, 0.35), (0.58, -0.8, 0.75), (1.0, -0.93, 1.0))):
        out.append(("death", n, dict(by=(-10 * k, drop[0] * k ** 1.3), tilt=-light["falls"] * k, roof=(70 * k, (drop[1] - drop[0]) * k ** 1.3, (light["falls"] + 17) * k),
                                     phase=1.0 + n, wave=1.2, fire=dim, fade=gone, glow=0.0)))
    if keys:
        out = [out[i] for i in (0, 11, 19, 20, 24, 25, 27)]
    else:                                                          # the game cuts figures hard and draws the soft light itself
        out = [(action, n, how | {"glow": 0.0}) for action, n, how in out]      # (WorldView, WISP_LIGHT)
    done = [(f"{action}_{view}", n, w.pose(**how)) for action, n, how in out]
    print(view, len(done), flush=True)
    return done


def outlines(light, folder):
    views = {f"{view}{k}": {"pic": p["pic"] or v["pic"], "parts": [p | {"root": p["at"], "tip": p["at"]}]}
             for view, v in light["views"].items() for k, p in enumerate(v["parts"])}
    boss.outlines({"views": views}, folder)


if __name__ == "__main__":
    boss.main(LIGHTS, frames, outlines)
