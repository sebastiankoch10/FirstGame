"""Repaints the frames of a figure in the game: pose and view stay, the painting becomes the new standard.

    python nachmalen.py skeleton_warrior ORDNER [ANIM:N ...]     writes ORDNER/posen and ORDNER/auftrag.json
    python male.py ORDNER/auftrag.json ORDNER                    paints them (ComfyUI running)
    python male.py ORDNER/auftrag_zwei.json ORDNER               second pass over the painted frames, run it once
    python atlas.py skeleton_warrior ORDNER                      builds the atlas

The old frame is the only reference. With the chosen painting as a second one the model copies its pose.
A flaw that every seed repeats goes away in the second pass: the painted frame is the reference and the text names
the one thing to change ("second").
Frames that are the same picture in the old atlas are painted once. The old atlases are kept in
art_paths.SKELETONS_PAINTED / "haltung"; in the game the painted ones have replaced them.
"""
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "assets"))
import art_paths

POSES = art_paths.SKELETONS_PAINTED / "haltung"
CANVAS, FEET = 1024, (512, 920)                    # where a frame sits on the canvas

ONE_WEAPON = "It holds exactly one dagger in one hand; there is no second handle, no second blade and no scabbard. "
ONE_MACE = "It has exactly one skull, holds exactly one mace in one hand and exactly one shield on the other arm. "
BARE_FEET = "Both feet are bare bony skeleton feet with toes, without shoes or soles. "
BARE_LEGS = "The legs are bare bone under the loincloth, it wears no trousers. "
PLAIN_BLADE = "The blade below the hand is one plain piece of steel down to the tip, without any wrapping. "
LYING = ("This skeleton has collapsed and lies low on the ground, its body stretched out close to the floor. It has "
         "exactly one skull and one ribcage and nobody stands behind it: paint only the shapes that are in the source "
         "frame, nothing above them. ")

# height: of the standing figure on the canvas, small enough for the widest frame
# fixes: frames that came out wrong with the plain text: (extra sentence, seed)
# second: frames whose painting gets one correction: (what to change, seed)
# like: frames that came out in other colours: the frame whose colours they take
# margin: room around the old cell in the new atlas, where the painting is bigger than the old frame
# erase: shapes taken out of the old frame before painting, polygon on the canvas
FIGURES = {
    "skeleton_warrior": {
        "height": 780, "design": "krieger.png", "kind": "skeleton warrior", "back": "only the back of the skull, no face",
        "look": "Bare warm ivory skull and bones, torn brownish olive shoulder cape, open ribcage, rope belt with a big "
                "bronze ring buckle and one small brass bell hanging from the belt at the hip, ragged brown loincloth, "
                "leather wrapped shins, bare bony feet, a rusty dagger with a grey steel blade and a brown leather grip.",
        "fixes": {
            "hurt_left_0": (ONE_WEAPON, 11), "walk_up_0": (BARE_LEGS, 11), "attack_down_left_0": ("", 21),
            "attack_up_1": (ONE_WEAPON, 11), "walk_down_left_0": (ONE_WEAPON + PLAIN_BLADE, 11),
            "walk_up_right_0": (BARE_FEET, 11), "walk_down_right_0": (BARE_FEET, 11), "attack_left_0": (BARE_FEET, 11)}},
    "skeleton_scout": {
        "margin": 14, "height": 700, "design": "spaeher.png", "even_bones": True, "kind": "skeleton scout", "back": "only the back of the hood, no face",
        "look": "A skull of warm ivory bone with black empty eye sockets inside a big brownish olive hood, the hood ends "
                "in long torn flying cloth strips, the ribcage is completely bare and open, thin skeleton arms and "
                "skeleton legs of bare bone with visible joints, one brown belt around the waist with a round buckle, "
                "ragged brownish olive loincloth, brown wrapped shins, bony skeleton feet with toes, a short dagger with "
                "a plain grey steel blade and a small brown grip.",
        "look_back": "A big brownish olive hood covers the whole head, so the head is only cloth, the torn cape of the "
                     "hood covers the shoulders and ends in long flying cloth strips, thin skeleton arms and skeleton "
                     "legs of warm ivory yellowish bone with visible joints, one brown belt around the waist, ragged brownish olive "
                     "loincloth, brown wrapped shins, bony skeleton feet, a short dagger with a plain grey steel blade "
                     "and a small brown grip.",
        "fixes": {
            "walk_down_left_0": ("", 21), "walk_up_0": ("", 11), "walk_up_right_0": ("", 11), "attack_up_left_0": ("", 11),
            "attack_right_0": ("", 11), "attack_up_1": ("", 21), "hurt_left_0": ("", 21), "hurt_up_right_0": ("", 21),
            "hurt_down_left_0": (ONE_WEAPON, 31), "death_up_1": (LYING, 21), "attack_down_left_0": ("", 11)},
        "second": {
            "walk_down_left_0": ("Remove the small knife blade below the raised hand on the left side of the picture. That "
                                 "raised hand is an empty closed bony fist. The dagger in the other hand on the right "
                                 "stays.", 15),
            "walk_up_0": ("Move the dagger: the hand on the left side of the picture is empty, and the hand on the right "
                          "side of the picture holds the same short dagger with the grey blade pointing down.", 5),
            "walk_up_right_0": ("Remove the dagger blade and the grip on the left side of the picture, the hand on the left "
                                "is an empty bony hand. The hand on the right side of the picture now holds one dagger, "
                                "pointing down to the right.", 25),
            "attack_right_0": ("Remove the thin bone spike that sticks out above the dagger blade. The raised hand holds "
                               "one simple dagger.", 25),
            "hurt_up_right_0": ("Remove the knife blade under the cloak on the left side of the picture. The dagger in the "
                                "hand on the right stays.", 25),
            "death_up_1": ("Remove the dagger on the left side of the picture, the left hand is an empty bony hand lying on "
                           "the ground. The dagger on the right stays.", 5),
            "death_up_left_1": ("Remove the bone hand that sticks up out of the cloth strips at the top right, there is "
                                "only a torn cloth strip.", 15)},
        "like": {"walk_up_0": "idle_up_0", "walk_up_right_0": "idle_up_right_0", "walk_up_left_0": "idle_up_left_0",
                 "attack_right_0": "attack_right_1"}},
    "skeleton_guard": {
        "height": 720, "design": "wache.png", "margin": 24, "kind": "heavy skeleton guard in armour",
        "back": "only the back of the helmet, no face",
        "look": "Round helmet of dark brown rusty iron with a small spike and a red plume, ivory skull with black empty "
                "eye sockets, ivory ribs, heavy plate armour of dark brown rusty iron on shoulders, arms and legs, rope "
                "belt with a ring buckle, ragged dark red loincloth, a big shield of plain brown wooden planks with a "
                "dark brown iron rim, iron bands and rivets, and one mace with a square spiked head of dark brown iron "
                "and a wrapped handle.",
        "look_back": "Round helmet of dark brown rusty iron with a small spike and a red plume covers the whole head, the "
                     "back is closed by heavy plate armour of dark brown rusty iron, plates on shoulders, arms and legs, "
                     "rope belt, ragged dark red loincloth, a big shield of plain brown wooden planks with a dark brown "
                     "iron rim, and one mace with a square spiked head of dark brown iron and a wrapped handle.",
        "fixes": {
            "attack_left_0": (ONE_MACE, 31), "attack_left_1": ("", 21),
            "death_left_1": (LYING + ONE_MACE, 31)},
        "second": {
            "death_left_1": ("Replace the small skull at the end of the wooden handle on the right with a square spiked "
                             "mace head of dark brown rusty iron.", 5),
            "death_down_left_1": ("Replace the small metal cap at the end of the wrapped wooden handle on the right with a "
                                  "square spiked mace head of dark brown rusty iron, a bit smaller than the helmet.", 5)},
        "erase": {"attack_up_right_0": [(662, 326), (770, 360), (770, 430), (648, 555), (651, 497), (630, 472), (658, 455),
                                        (664, 418), (658, 364)]}},
}


def prompt(figure, extra="", view="down"):
    f = FIGURES[figure]
    look = f.get("look_back", f["look"]) if view in ("up", "up_left", "up_right") else f["look"]
    return (f"Repaint this low resolution pixel art {f['kind']} as a high resolution illustration. " + extra + look
            + " Clean hand painted shading with strong contrast of light and dark, thin dark outlines around the figure "
            "and between all parts, muted colours, light from the upper left, no pixel grain. Keep the pose, the viewing "
            "direction, the position of every arm and leg, the size and the placement in the picture exactly as they "
            "are. Plain flat grey green background, no ground, no cast shadow, no text.")


def second_prompt(change):
    return (change + " Change nothing else: same figure, same pose, same position, same size, same colours, same line art, "
            "same flat background.")


def view_text(figure, view):
    back = FIGURES[figure]["back"]
    if view == "up":
        return f"It is seen from behind: {back}. "
    return "It is seen from behind at an angle, the face is turned away. " if view in ("up_left", "up_right") else ""


def without_scraps(cell):
    """Old cells can hold a cut off piece of their neighbour at the edge: keep the big connected shape."""
    a = np.asarray(cell).copy()
    left = a[..., 3] > 24
    label, sizes = np.zeros(left.shape, int), [0]
    for y, x in zip(*np.nonzero(left)):
        if label[y, x]:
            continue
        sizes.append(0)
        label[y, x], todo = len(sizes) - 1, [(y, x)]
        while todo:
            cy, cx = todo.pop()
            sizes[-1] += 1
            for ny in range(max(cy - 1, 0), min(cy + 2, left.shape[0])):
                for nx in range(max(cx - 1, 0), min(cx + 2, left.shape[1])):
                    if left[ny, nx] and not label[ny, nx]:
                        label[ny, nx] = label[y, x]
                        todo.append((ny, nx))
    for i, size in enumerate(sizes[1:], 1):
        ys, xs = np.nonzero(label == i)
        if size < max(sizes) and (xs.min() < 4 or xs.max() > left.shape[1] - 5):
            a[label == i] = 0
    return Image.fromarray(a, "RGBA")


class Frames:
    """The frames of an atlas in the game. anims[name] is [first cell, number of pictures]."""

    def __init__(self, figure):
        self.meta = json.loads((POSES / f"{figure}.json").read_text(encoding="utf-8"))
        self.image = Image.open(POSES / f"{figure}.png").convert("RGBA")
        box = self.cell("idle_down_left", 0).getchannel("A").point(lambda v: 255 if v > 24 else 0).getbbox()
        self.scale = FIGURES[figure]["height"] / (box[3] - box[1])      # canvas pixels per game pixel
        first = {}
        self.same = {(a, n): first.setdefault(self.cell(a, n).tobytes(), (a, n)) for a, n in self.names()}

    def names(self):
        return [(anim, n) for anim, (_, count) in self.meta["anims"].items() for n in range(count)]

    def index(self, anim, n):
        first, count = self.meta["anims"][anim]
        assert n < count, (anim, n)
        return first + n

    def cell(self, anim, n):
        (w, h), cols, i = self.meta["cell"], self.meta["cols"], self.index(anim, n)
        return self.image.crop(((i % cols) * w, (i // cols) * h, (i % cols + 1) * w, (i // cols + 1) * h))


def main():
    figure, out = sys.argv[1], Path(sys.argv[2])
    (out / "posen").mkdir(parents=True, exist_ok=True)
    frames = Frames(figure)
    (w, h), (ox, oy), k = frames.meta["cell"], frames.meta["origin"], frames.scale
    jobs, second = [], []
    asked = [(a, int(i)) for a, i in (s.rsplit(":", 1) for s in sys.argv[3:])]
    for anim, n in asked or [f for f in frames.names() if frames.same[f] == f]:
        name = f"{anim}_{n}"
        big = without_scraps(frames.cell(anim, n)).resize((round(w * k), round(h * k)), Image.LANCZOS)
        canvas = Image.new("RGBA", (CANVAS, CANVAS), (128, 130, 112, 255))
        canvas.paste(big, (round(FEET[0] - ox * k), round(FEET[1] - oy * k)), big)
        if name in FIGURES[figure].get("erase", {}):
            ImageDraw.Draw(canvas).polygon(FIGURES[figure]["erase"][name], fill=(128, 130, 112, 255))
        pose = out / "posen" / f"{name}.png"
        canvas.convert("RGB").save(pose)
        action, view = anim.split("_", 1)
        extra, seed = (LYING, 7) if action == "death" and n == 1 else ("", 202)
        extra, seed = FIGURES[figure]["fixes"].get(name, (extra, seed))
        jobs.append({"name": name, "seed": seed, "prompt": prompt(figure, extra + view_text(figure, view), view),
                     "refs": [pose.resolve().as_posix()]})
        if name in FIGURES[figure].get("second", {}):
            change, seed = FIGURES[figure]["second"][name]
            second.append({"name": name, "seed": seed, "match": True, "prompt": second_prompt(change),
                           "refs": [(out / f"{name}.png").resolve().as_posix()]})
    (out / "auftrag.json").write_text(json.dumps({"size": CANVAS, "jobs": jobs}), encoding="utf-8")
    (out / "auftrag_zwei.json").write_text(json.dumps({"size": CANVAS, "jobs": second}), encoding="utf-8")
    print(len(jobs), "Auftraege,", len(second), "im zweiten Durchgang")


if __name__ == "__main__":
    main()
