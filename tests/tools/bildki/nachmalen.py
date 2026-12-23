"""Repaints the frames of a figure in the game: pose and view stay, the painting becomes the new standard.

    python nachmalen.py skeleton_warrior ORDNER [ANIM:N ...]     writes ORDNER/posen and ORDNER/auftrag.json
    python male.py ORDNER/auftrag.json ORDNER                    paints them (ComfyUI running)
    python atlas.py skeleton_warrior ORDNER                      builds the atlas

The old frame is the only reference. With the chosen painting as a second one the model copies its pose.
"""
import json
import sys
from pathlib import Path

from PIL import Image

ATLAS = Path(__file__).resolve().parents[3] / "godot" / "assets" / "figures"
CANVAS, FEET, STANDING = 1024, (512, 920), 780     # where a frame sits on the canvas, height of the standing figure

LOOKS = {
    "skeleton_warrior": "Bare warm ivory skull and bones, torn brownish olive shoulder cape, open ribcage, rope belt with "
                        "a big bronze ring buckle and one small brass bell hanging from the belt at the hip, ragged brown "
                        "loincloth, leather wrapped shins, bare bony feet, a rusty dagger with a grey steel blade and a "
                        "brown leather grip.",
}
BEHIND = {"up": "It is seen from behind: only the back of the skull, no face. ",
          "up_left": "It is seen from behind at an angle, the face is turned away. ",
          "up_right": "It is seen from behind at an angle, the face is turned away. "}
ONE_WEAPON = "It holds exactly one dagger in one hand; there is no second handle, no second blade and no scabbard. "
LYING = ("This skeleton has collapsed and lies low on the ground, its body stretched out close to the floor. It has "
         "exactly one skull and one ribcage and nobody stands behind it: paint only the shapes that are in the source "
         "frame, nothing above them. ")
BARE_FEET = "Both feet are bare bony skeleton feet with toes, without shoes or soles. "
BARE_LEGS = "The legs are bare bone under the loincloth, it wears no trousers. "
PLAIN_BLADE = "The blade below the hand is one plain piece of steel down to the tip, without any wrapping. "
# frames that came out wrong with the plain text: (extra sentence, seed)
FIXES = {"skeleton_warrior": {
    "hurt_left_0": (ONE_WEAPON, 11), "death_left_0": (ONE_WEAPON, 11), "walk_up_0": (BARE_LEGS, 11),
    "attack_down_left_0": ("", 21), "attack_up_1": (ONE_WEAPON, 11),
    "walk_down_left_0": (ONE_WEAPON + PLAIN_BLADE, 11), "walk_up_right_0": (BARE_FEET, 11),
    "walk_down_right_0": (BARE_FEET, 11), "attack_left_0": (BARE_FEET, 11)}}


def prompt(figure, extra):
    return ("Repaint this low resolution pixel art skeleton warrior as a high resolution illustration. " + extra
            + LOOKS[figure] + " Clean hand painted shading with strong contrast of light and dark, thin dark outlines "
            "around the figure and between all parts, muted colours, light from the upper left, no pixel grain. Keep the "
            "pose, the viewing direction, the position of every arm and leg, the size and the placement in the picture "
            "exactly as they are. Plain flat grey green background, no ground, no cast shadow, no text.")


class Frames:
    """The frames of an atlas in the game. anims[name] is [first cell, number of pictures]."""

    def __init__(self, figure):
        self.meta = json.loads((ATLAS / f"{figure}.json").read_text(encoding="utf-8"))
        self.image = Image.open(ATLAS / f"{figure}.png").convert("RGBA")
        box = self.cell("idle_down_left", 0).getchannel("A").point(lambda v: 255 if v > 24 else 0).getbbox()
        self.scale = STANDING / (box[3] - box[1])      # canvas pixels per game pixel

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
    jobs = []
    for anim, n in [(a, int(i)) for a, i in (s.rsplit(":", 1) for s in sys.argv[3:])] or frames.names():
        name = f"{anim}_{n}"
        big = frames.cell(anim, n).resize((round(w * k), round(h * k)), Image.LANCZOS)
        canvas = Image.new("RGBA", (CANVAS, CANVAS), (128, 130, 112, 255))
        canvas.paste(big, (round(FEET[0] - ox * k), round(FEET[1] - oy * k)), big)
        pose = out / "posen" / f"{name}.png"
        canvas.convert("RGB").save(pose)
        action, view = anim.split("_", 1)
        extra, seed = FIXES.get(figure, {}).get(name, ("", 202))
        if action == "death" and n == 1:
            extra, seed = LYING, 7
        jobs.append({"name": name, "seed": seed, "prompt": prompt(figure, extra + BEHIND.get(view, "")),
                     "refs": [pose.resolve().as_posix()]})
    (out / "auftrag.json").write_text(json.dumps({"size": CANVAS, "jobs": jobs}), encoding="utf-8")
    print(len(jobs), "Auftraege")


if __name__ == "__main__":
    main()
