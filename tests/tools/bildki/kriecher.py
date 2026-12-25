"""Sketches of an animal turned to every view, for the local image AI (Tempelskorpion, Blitzechse; 25.12.2026).

The model does not turn a creature with many legs round from a text (Tempelskorpion: 0 of 2 turned, only the tail was
painted anew). It does paint a rough sketch to its end when the sketch shows the wanted view. The sketch is a stick
figure in space (x ahead, y to its left, z up; half the body is 1) seen from above under 42 degrees and drawn from
back to front; colours come from the sketch, the look of the chosen picture goes along as words.

    python tests/tools/bildki/kriecher.py tempelskorpion ORDNER [SEED ...]     writes the sketches and ORDNER/skizze.json
"""
import json
import math
import sys
from pathlib import Path

from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
import wesen  # noqa: E402

CANVAS, BIG = wesen.CANVAS, 2
HEADING = {"down": (0, -1), "down_left": (-0.77, -0.64), "left": (-1, 0), "up_left": (-0.77, 0.64), "up": (0, 1)}
ELEVATION = math.radians(42)
LOOK = {"tempelskorpion": {"skin": (112, 78, 62), "back": (150, 116, 84), "sting": (110, 240, 205), "ink": (20, 14, 12), "size": 178, "change": (0.7, 0.8),
                           "detail": "Its back is covered with rows of big cracked rectangular sandstone blocks, lighter brown than the dark "
                                     "chitin; the legs have knobbly joints and end in sharp claws, the pincers are big, smooth and curved with "
                                     "toothed inner edges, short bristles stand on the joints, small dark eyes sit on the head, the sting is "
                                     "a long glowing turquoise spike.",
                           "tail": [(-0.9, 0.62, 0.36), (-1.25, 0.82, 0.3), (-1.55, 1.1, 0.26), (-1.77, 1.45, 0.23), (-1.9, 1.85, 0.21), (-1.95, 2.25, 0.21)],
                           "tip": (-1.86, 3.0)},
        "blitzechse": {"body": "lizard", "skin": (98, 64, 122), "pale": (196, 176, 146), "glass": (188, 214, 236), "eye": (245, 150, 50),
                       "mouth": (150, 50, 60), "claw": (70, 56, 50), "ink": (20, 14, 18), "size": 165, "change": (0.6, 0.7),
                       "detail": "Its back carries one row of long pointed clear glass spikes with small bright lightning between them, the "
                                 "scales are dark violet with fine wrinkles, throat and belly are pale, the eyes are orange, every foot has "
                                 "dark claws. It has one single tail."}}
SEEN = {"down": "from the front and a little from above: its head is nearest to us, both pincers reach toward us at the lower left and the "
                "lower right, the tail stands up behind the body",
        "left": "exactly from its side and a little from above: its head and both pincers are at the left, the tail rises at the right end",
        "up_left": "from behind and a little from above, it crawls away to the upper left: the root of the tail is nearest to us at the "
                   "lower right, head and pincers are far away at the upper left, no face is visible",
        "up": "from behind and a little from above, it crawls straight away: the root of the tail is nearest to us at the bottom, the two "
              "pincers are far away at the top, no face is visible"}
SEEN_LIZARD = {
    "down": "straight from the front and a little from above: its head with the open mouth is nearest to us in the middle, both eyes are "
            "visible, one front leg stands at the left and one at the right, the glass spikes stand up behind the head",
    "down_left": "from the front at an angle and a little from above: its head is nearest to us at the lower left, the body runs back to "
                 "the upper right, the tail lies behind it",
    "up_left": "from behind at an angle and a little from above, it walks away to the upper left: the tail is nearest to us at the lower "
               "right, the back of its head is far away at the upper left, no face and no mouth is visible",
    "up": "straight from behind and a little from above, it walks away from us: the tail is nearest to us at the bottom in the middle, we "
          "see the back with the glass spikes, the back of the head is far away at the top, no face and no mouth is visible"}


def lizard():
    """The lizard: body on four bent legs, open mouth, one row of spikes, one tail."""
    out = []
    for side in (-1, 1):
        legs = [[(0.62, 0.34, 0.72, 0.24), (0.42, 0.66, 0.48, 0.17), (0.62, 0.7, 0.08, 0.1)],
                [(-0.62, 0.36, 0.72, 0.31), (-0.3, 0.7, 0.5, 0.21), (-0.72, 0.74, 0.26, 0.12), (-0.56, 0.76, 0.07, 0.1)]]
        for leg in legs:
            leg = [(x, side * y, z, r) for x, y, z, r in leg]
            out += [("limb", (a[:3], a[3]), (b[:3], b[3]), "skin") for a, b in zip(leg, leg[1:])]
            x, y, z, _ = leg[-1]
            for spread in (-0.13, 0.0, 0.13):
                toe = (x + 0.24, y + spread, 0.04)
                out += [("limb", ((x, y, z), 0.07), (toe, 0.05), "skin"), ("limb", (toe, 0.04), ((x + 0.36, y + spread * 1.3, 0.0), 0.008), "claw")]
        out.append(("limb", ((1.74, side * 0.21, 1.3), 0.07), ((1.78, side * 0.22, 1.29), 0.06), "eye"))
    back = [(1.55, 1.08, 0.24), (1.15, 0.92, 0.29), (0.65, 0.88, 0.42), (0.0, 0.95, 0.47), (-0.6, 0.85, 0.42), (-1.1, 0.62, 0.3),
            (-1.65, 0.42, 0.21), (-2.15, 0.28, 0.13), (-2.65, 0.2, 0.03)]
    out += [("limb", ((a, 0, z), r), ((b, 0, zz), rr), "skin") for (a, z, r), (b, zz, rr) in zip(back, back[1:])]
    out += [("limb", ((1.5, 0, 0.92), 0.15), ((0.6, 0, 0.66), 0.3), "pale"), ("limb", ((0.6, 0, 0.62), 0.3), ((-0.4, 0, 0.62), 0.32), "pale"),
            ("limb", ((1.62, 0, 1.12), 0.28), ((2.14, 0, 1.04), 0.17), "skin"), ("limb", ((1.6, 0, 0.94), 0.2), ((2.1, 0, 0.8), 0.13), "mouth"),
            ("limb", ((1.55, 0, 0.82), 0.19), ((2.1, 0, 0.64), 0.12), "pale")]
    for x, z, tall in ((1.05, 1.15, 0.4), (0.66, 1.26, 0.8), (0.2, 1.38, 0.62), (-0.22, 1.36, 0.85), (-0.66, 1.22, 0.62), (-1.05, 0.9, 0.45), (-1.42, 0.7, 0.3)):
        out.append(("limb", ((x, 0, z), 0.1), ((x - tall * 0.42, 0, z + tall * 0.9), 0.008), "glass"))
    return out


def parts(look):
    """The stick figure: (kind, points with radii, colour)."""
    if look.get("body") == "lizard":
        return lizard()
    out = []
    for side in (-1, 1):
        for along in (0.55, 0.18, -0.2, -0.58):
            root, knee = (along, side * 0.3, 0.42), (along * 1.5 + 0.02, side * 0.92, 0.8)
            shin, foot = (along * 1.85, side * 1.28, 0.34), (along * 2.1, side * 1.5, 0.0)
            out += [("limb", (root, 0.11), (knee, 0.13), "skin"), ("limb", (knee, 0.13), (shin, 0.075), "skin"),
                    ("limb", (shin, 0.1), (foot, 0.012), "skin")]
        out += [("limb", ((0.85, side * 0.3, 0.42), 0.12), ((1.2, side * 0.82, 0.55), 0.13), "skin"),
                ("limb", ((1.2, side * 0.82, 0.55), 0.17), ((1.55, side * 0.95, 0.45), 0.27), "skin"),
                ("limb", ((1.55, side * 1.0, 0.45), 0.24), ((2.05, side * 0.92, 0.34), 0.16), "skin"),
                ("limb", ((2.05, side * 0.92, 0.34), 0.16), ((2.42, side * 0.55, 0.26), 0.02), "skin"),
                ("limb", ((1.6, side * 0.76, 0.42), 0.14), ((2.0, side * 0.5, 0.32), 0.02), "skin")]
    spine = [(1.05, 0.42, 0.24, "skin"), (0.72, 0.5, 0.34, "skin"), (0.35, 0.56, 0.42, "back"), (-0.05, 0.6, 0.47, "back"),
             (-0.45, 0.62, 0.46, "back"), (-0.8, 0.6, 0.4, "back")]
    out += [("limb", ((a, 0, z), r), ((b, 0, zz), rr), c) for (a, z, r, _), (b, zz, rr, c) in zip(spine, spine[1:])]
    for row, (a, b, wide, top) in enumerate(((0.52, 0.16, 0.42, 0.98), (0.12, -0.32, 0.5, 1.1), (-0.36, -0.82, 0.48, 1.06))):
        out += [("block", (a, b, 0.02, side * wide, 0.62, top), "back") for side in (-1, 1)]
    out += [("limb", ((a, 0, z), r), ((b, 0, zz), rr), "skin") for (a, z, r), (b, zz, rr) in zip(look["tail"], look["tail"][1:])]
    a, z, r = look["tail"][-1]
    out.append(("limb", ((a, 0, z), r * 0.6), ((look["tip"][0], 0, look["tip"][1]), 0.01), "sting"))
    return out


def sketch(look, view):
    fx, fy = HEADING[view]
    n = math.hypot(fx, fy)
    fx, fy = fx / n, fy / n
    size = look["size"] * BIG

    def seen(p):
        x, y, z = p
        east, north = x * fx - y * fy, x * fy + y * fx
        return east * size, -(north * math.sin(ELEVATION) + z * math.cos(ELEVATION)) * size, north * math.cos(ELEVATION) - z * math.sin(ELEVATION)
    drawn = []
    blocks = []
    for part in parts(look):
        if fy > 0 and part[-1] in ("eye", "mouth"):
            continue                                # it looks away from us
        if part[0] == "block":
            x0, x1, y0, y1, z0, z1 = part[1]
            faces = [[(x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1)]]
            faces += [[(x, y0, z0), (x, y1, z0), (x, y1, z1), (x, y0, z1)] for x in (x0, x1)]
            faces += [[(x0, y1, z0), (x1, y1, z0), (x1, y1, z1), (x0, y1, z1)]]
            for k, face in enumerate(faces):        # only the faces turned to us: top, and sides whose outside is near
                mid = [sum(q[c] for q in face) / 4 for c in range(3)]
                out = (0, 0, 1) if k == 0 else ((mid[0] - (x0 + x1) / 2, 0, 0) if k < 3 else (0, y1 - y0, 0))
                if seen(out)[2] < 0:
                    blocks.append((seen(((x0 + x1) / 2, (y0 + y1) / 2, 0.8))[2] - 0.4, k, [seen(q) for q in face]))
            continue
        _, (a, ra), (b, rb), colour = part
        pa, pb = seen(a), seen(b)
        drawn.append(((pa[2] + pb[2]) / 2, pa, ra * size, pb, rb * size, colour))
    xs = [v for d in drawn for v in (d[1][0], d[3][0])]
    ys = [v for d in drawn for v in (d[1][1], d[3][1])]
    ox, oy = CANVAS * BIG / 2 - (min(xs) + max(xs)) / 2, CANVAS * BIG / 2 - (min(ys) + max(ys)) / 2
    page = Image.new("RGB", (CANVAS * BIG, CANVAS * BIG), wesen.GROUND)
    d = ImageDraw.Draw(page)

    def capsule(a, ra, b, rb, colour):
        if ra > rb and rb > 0.05 * size:            # plates: every piece is a little wider where the next one begins
            rb *= 0.86
        steps = max(2, int(math.hypot(b[0] - a[0], b[1] - a[1]) / 4))
        for i in range(steps + 1):
            t = i / steps
            x, y, r = a[0] + (b[0] - a[0]) * t + ox, a[1] + (b[1] - a[1]) * t + oy, ra + (rb - ra) * t
            d.ellipse((x - r, y - r, x + r, y + r), fill=colour)
    everything = [(q[0], 0, q) for q in drawn] + [(q[0], 1, q) for q in blocks]
    for _, block, part in sorted(everything, key=lambda q: -q[0]):              # far parts first
        if block:
            _, k, face = part
            edge = [(q[0] + ox, q[1] + oy) for q in face]
            d.polygon(edge, fill=tuple(int(v * (1.0 if k == 0 else 0.7)) for v in look["back"]))
            d.line(edge + edge[:2], fill=look["ink"], width=5 * BIG, joint="curve")
            continue
        _, a, ra, b, rb, colour = part
        c = look[colour]
        capsule(a, ra + 5 * BIG, b, rb + 5 * BIG, look["ink"])
        capsule(a, ra, b, rb, tuple(int(v * 0.72) for v in c))
        off = (-ra * 0.18, -ra * 0.2)
        capsule((a[0] + off[0], a[1] + off[1]), ra * 0.72, (b[0] + off[0], b[1] + off[1]), rb * 0.72, c)
    return page.resize((CANVAS, CANVAS), Image.LANCZOS)


def main():
    figure, folder = sys.argv[1], Path(sys.argv[2])
    seeds = [int(s) for s in sys.argv[3:]] or [1, 2, 3]
    f, look, refs = wesen.FIGURES[figure], LOOK[figure], folder / "vorlagen"
    refs.mkdir(parents=True, exist_ok=True)
    choice = wesen.art_paths.FIGURE_CHOICES / f["choice"]
    jobs, words = [], SEEN_LIZARD if look.get("body") == "lizard" else SEEN
    for view in HEADING:
        sketch(look, view).save(refs / f"skizze_{view}.png")
        if view not in words:
            continue                                # the chosen picture itself is this view
        # the chosen picture as a second reference wins over the sketch (0 of 2 turned): its look goes along as words
        jobs += [{"name": f"stand_{view}_{int(change * 100)}{seed}", "seed": seed, "start": str(refs / f"skizze_{view}.png"), "change": change,
                  "refs": [str(choice)],
                  "prompt": f"Repaint this drawing as the {f['kind']} of the reference picture, seen {words[view]}: {f['look']}. {look['detail']} "
                            "The same skin, the same bold dark outlines and painted shading as in the reference "
                            f"picture. {f['one']} Plain flat grey green background, no ground, no cast shadow, no text."}
                 for seed in seeds for change in look["change"]]
    (folder / "skizze.json").write_text(json.dumps({"size": CANVAS, "jobs": jobs}, indent=1), encoding="utf-8")
    print(folder / "skizze.json", len(jobs))


if __name__ == "__main__":
    main()
