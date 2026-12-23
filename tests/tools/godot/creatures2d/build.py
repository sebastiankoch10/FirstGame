"""The 16 summoned creatures and companions as 2D figures (the user's choice of 23.12.2026, first round of proposals):
one drawing each, facing left, in screen pixels at 1080 lines, and four pictures of its motion made from it.

    python tests/tools/godot/creatures2d/build.py      then run.py import
"""
import json
import sys
from pathlib import Path

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import creatures as C  # noqa: E402
import kit  # noqa: E402

OUT = Path(__file__).resolve().parents[4] / "godot" / "assets" / "figures"
W, H, FEET = 300, 260, 238
NAMES = [("armour", C.armour), ("toad", C.toad), ("wolf", C.wolf), ("lynx", C.lynx), ("falcon", C.falcon), ("worm", C.worm),
         ("crane", C.crane), ("raven", C.one_raven), ("hound", C.hound), ("moth", C.moth), ("ermine", C.ermine),
         ("weasel", C.weasel), ("stag", C.stag), ("golem", C.golem), ("fairy", C.fairy), ("cat", C.cat)]
FLIERS = {"falcon", "raven", "moth", "fairy"}
# (height, width, rise in pixels) of each picture: a step for those on foot, a beat of the wings for those in the air
STEP = [(1.0, 1.0, 0), (1.03, 0.98, 4), (1.0, 1.0, 0), (0.96, 1.03, 0)]
BEAT = [(1.0, 1.0, 0), (0.9, 0.96, 3), (0.8, 0.92, 6), (0.9, 0.96, 3)]


def picture(fig, how):
    sy, sx, up = how
    box = fig.getbbox()
    part = fig.crop(box)
    part = part.resize((max(1, round(part.width * sx)), max(1, round(part.height * sy))), Image.LANCZOS)
    out = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    mid = W / 2 + ((box[0] + box[2]) / 2 - W / 2) * sx
    bottom = FEET + (box[3] - FEET) * sy - up
    out.alpha_composite(part, (max(0, round(mid - part.width / 2)), max(0, round(bottom - part.height))))
    return out


def main():
    plain = kit.Fig.done
    atlas = Image.new("RGBA", (W * 8, H * 8), (0, 0, 0, 0))
    anims = {}
    for i, (name, draw) in enumerate(NAMES):
        kit.Fig.done = lambda self, shadow=(60, 16), air=name in FLIERS: plain(self, (0, 0) if air else shadow)
        fig = draw()[0]
        for k, how in enumerate(BEAT if name in FLIERS else STEP):
            n = i * 4 + k
            atlas.paste(picture(fig, how), ((n % 8) * W, (n // 8) * H))
        anims[name] = [i * 4, 4]
    atlas.save(OUT / "creatures.png")
    meta = {"cell": [W, H], "origin": [W // 2, FEET], "cols": 8, "rows": 8, "dirs": [], "anims": anims}
    (OUT / "creatures.json").write_text(json.dumps(meta, indent=1), encoding="utf-8")
    print("creatures: %d figures, atlas %dx%d" % (len(NAMES), atlas.width, atlas.height))


main()
