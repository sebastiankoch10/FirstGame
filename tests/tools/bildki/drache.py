"""The dragon Aschenfluegel, painted new (user's choice B, 23.12.2026): all views and movements from one picture.

    python drache.py stand ORDNER            orders for the standing pictures of five views
    python drache.py posen ORDNER [NAME ... STARTWERT] orders for the movements, from the standing pictures (or only
                                             these, painted again with another start value)
    python male.py ORDNER/AUFTRAG.json ORDNER   paints them
    python drache.py blatt ORDNER [NAME ...] sheets with a grid (and the points of punkte.json) to read places from
    python drache.py atlas ORDNER            cuts free, writes dragon.png and dragon.json for import_assets.py

The chosen picture is the source of every view; the views from behind take their pose from the old boards of 2026-11.
"""
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont
from scipy import ndimage

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "assets"))
import art_paths
import freistellen

HOME = art_paths.DRAGON_PAINTED
BOARDS = art_paths.BOSS_DESIGNS_2026_11 / "drache"
CHOICE = HOME / "vorschlaege" / "B_gruen_asche.png"
CANVAS, GROUND = 1152, (128, 138, 128)
WIDTH = 800                                        # of the dragon of the chosen picture on the canvas

LOOK = ("deep green scales, pale grey chest plates with thin glowing orange ember cracks between them, three pairs of "
        "dark horns swept back, dark ash grey burnt wing membranes with holes and a glowing orange burning edge, "
        "black claws, a row of dark spikes along neck, back and tail, amber eyes")
SAME = (" It is exactly the same dragon with the same design: " + LOOK + ". Same proportions and same size in the "
        "picture, same thin dark brown outlines and hand painted shading with strong contrast, light from the upper "
        "left. The whole dragon is inside the picture with free space around it. Exactly one head, two wings, four "
        "legs, one tail. Plain flat grey green background, no ground, no cast shadow, no flying sparks, no text.")
BOTH = ("The first picture shows the pose and the viewing direction. The second picture shows the design. Paint the "
        "dragon of the second picture in exactly the pose, the viewing direction and the size of the first picture. ")


def cut(path, body=()):
    """The figure free of its flat background, uncropped. The background may have a soft gradient. body: a line along
    neck and belly, where a grey shadow on the plates is no hole."""
    im = Image.open(path).convert("RGB")
    soft = np.asarray(im.filter(ImageFilter.MedianFilter(3)), float)
    h, w = soft.shape[:2]
    yy, xx = np.mgrid[0:h, 0:w] / max(h, w)
    terms = np.stack([np.ones((h, w)), xx, yy, xx * xx, yy * yy, xx * yy], -1)
    edge = np.zeros((h, w), bool)
    edge[:14] = edge[-14:] = edge[:, :14] = edge[:, -14:] = True
    use = edge & (np.sqrt(((soft - np.median(soft[edge], 0)) ** 2).sum(2)) < 40)
    fit = np.linalg.lstsq(terms[use], soft[use], rcond=None)[0]
    away = np.sqrt(((soft - terms @ fit) ** 2).sum(2))
    out = freistellen.flooded(away < 22)
    calm = Image.fromarray(((away < 20) * 255).astype(np.uint8))         # closed holes: between legs, in the wings
    hole = np.asarray(calm.filter(ImageFilter.MinFilter(5)).filter(ImageFilter.MaxFilter(7))) > 0
    names, _ = ndimage.label(hole & ~out)
    green = soft[..., 1] - soft[..., [0, 2]].max(2)
    for i, part in enumerate(ndimage.find_objects(names), 1):            # a pale shine on its green scales is no hole
        part = tuple(slice(max(0, p.start - 9), p.stop + 9) for p in part)
        here = names[part] == i
        ring = ndimage.binary_dilation(here, iterations=8) & ~ndimage.binary_dilation(here, iterations=4)
        ring &= away[part] > 22
        if not ring.any():
            continue
        if near(body, np.argwhere(here).mean(0) + [p.start for p in part]) and (
                (soft.min(2)[part][ring] > 90).mean() > 0.4 or away[part][here].mean() > 14):
            continue
        if here.sum() > 1500 or (here.sum() > 90 and (green[part][ring] > 8).mean() < 0.3):
            out[part] |= ndimage.binary_propagation(here, mask=away[part] < 26)
    alpha = Image.fromarray(np.where(out, 0, 255).astype(np.uint8)).filter(ImageFilter.MinFilter(3))
    res = im.convert("RGBA")
    res.putalpha(alpha.filter(ImageFilter.GaussianBlur(0.7)))
    return res


def near(body, spot, far=135):
    """Whether a spot (y, x) lies on the neck or the belly."""
    q = np.array(spot[::-1], float)
    for a, b in zip(body, body[1:]):
        a, d = np.array(a, float), np.subtract(b, a)
        if np.linalg.norm(q - a - d * np.clip((q - a) @ d / max(1.0, d @ d), 0, 1)) < far:
            return True
    return False


def box(fig):
    return fig.getchannel("A").point(lambda v: 255 if v > 60 else 0).getbbox()


def on_canvas(fig, width=None, height=None, feet=1080):
    """A free figure on the flat canvas, its lowest point at feet, in the middle."""
    fig = fig.crop(box(fig))
    k = width / fig.width if width else height / fig.height
    fig = fig.convert("RGBa").resize((round(fig.width * k), round(fig.height * k)), Image.LANCZOS).convert("RGBA")
    page = Image.new("RGBA", (CANVAS, CANVAS), GROUND + (255,))
    page.alpha_composite(fig, ((CANVAS - fig.width) // 2, feet - fig.height))
    return page.convert("RGB")


def board_cell(name, row, col):
    """A pose of the old boards (rows: down, down_left, left, up_left, up, ...)."""
    im = Image.open(BOARDS / name).convert("RGBA")
    cols, rows = (8, 8) if "8x8" in name else (4, 8)
    w, h = im.width / cols, im.height / rows
    return im.crop((round(col * w), round(row * h), round((col + 1) * w), round((row + 1) * h)))


def order(folder, name, jobs):
    for j in jobs:
        j["refs"] = [str(r) for r in j["refs"]]
    (folder / name).write_text(json.dumps({"size": CANVAS, "jobs": jobs}, indent=1), encoding="utf-8")
    print(folder / name, len(jobs))


def stand(folder):
    refs = folder / "vorlagen"
    refs.mkdir(parents=True, exist_ok=True)
    on_canvas(cut(CHOICE), width=WIDTH).save(refs / "wahl.png")
    on_canvas(board_cell("laufzyklus_8x4.png", 4, 0), height=690).save(refs / "alt_up.png")
    on_canvas(board_cell("laufzyklus_8x4.png", 3, 3), height=680).save(refs / "alt_up_left.png")
    w = refs / "wahl.png"
    text = {
        # from high above and with a low head: upright, its head was over the edge of the screen while she fought it
        "down": ([w], "Turn this dragon so that it faces the viewer and we look down on it from high above at a steep "
                 "angle, like the camera of a top-down game: the neck reaches forward and down toward the viewer, the "
                 "head is large and low in front of the breast, close to the front feet, and looks at the viewer. "
                 "Behind and above the head we see the top of the neck with its spikes, the shoulders, the back and "
                 "the tail. Both wings are half open left and right. All four feet stand on the ground. The figure is "
                 "wider than tall." + SAME),
        "left": ([w], "Turn this dragon so that it is seen exactly from the side, the head on the left and the tail on "
                 "the right, the body stretched horizontally, all four feet on the ground, both wings half folded over "
                 "the back, seen from slightly above." + SAME),
        "up": ([refs / "alt_up.png", w], BOTH + "It is seen from behind: we see the back of the head with the horns, "
               "the spiked back, both wings from behind, the hind legs and the tail coming towards the viewer. No face "
               "is visible." + SAME),
        "up_left": ([refs / "alt_up_left.png", w], BOTH + "It is seen from behind at an angle: it walks away from the "
                    "viewer to the upper left, the head is on the left in side view, the tail is on the right." + SAME),
    }
    order(folder, "stand.json", [{"name": f"stand_{d}_{s}", "seed": s, "prompt": t, "refs": r}
                                 for s in (11, 22) for d, (r, t) in text.items()])


# the picture of every view that was taken, and its size against the others
STANDS = {"down": ("stand_down_11.png", 0.84), "down_left": (None, 1.0), "left": ("stand_left_22.png", 1.0),
          "up_left": ("stand_up_left_22.png", 0.87), "up": ("stand_up_11.png", 0.87)}
GAME = 690 / 800                                   # canvas of the standing pictures -> image pixels in the game
POSE_CANVAS, POSE_SCALE, POSE_FEET = 1280, 1.11, 1130    # the movements are painted a little larger than the game shows them

SEEN = {"down": "seen from the front and from high above like in a top-down game",
        "down_left": "seen from the front at an angle, its head on the left and its tail on the right",
        "left": "seen exactly from the side, its head on the left and its tail on the right",
        "up_left": "seen from behind at an angle, its head on the left turned away from the viewer, its tail on the right",
        "up": "seen from behind, its face is not visible, its tail comes toward the viewer"}
AHEAD = {"down": "toward the viewer", "down_left": "to the lower left", "left": "to the left",
         "up_left": "to the upper left", "up": "away from the viewer"}
POSES = {
    "breath": "it threatens: the neck is stretched far forward {ahead}, the jaws are wide open so that all teeth and the "
              "tongue are visible, the inside of the throat shines orange. The air in front of the mouth is empty. All "
              "four feet stay on the ground, the wings are pulled back a little.",
    "rear": "it rears up on its hind legs: the breast is raised high, both front legs are lifted off the ground with "
            "spread claws, both wings are spread wide, the jaws are open. Only the two hind feet touch the ground.",
    "slam": "it has just crashed down with both front feet: the front of the body is low, both front feet are pressed "
            "wide apart into the ground, the head is low {ahead} with open jaws, the back is arched, both wings are swung "
            "upward.",
    "roar": "it roars at the sky: the neck is stretched straight up, the head points upward with wide open jaws and a "
            "bright orange glow in its throat, both wings are spread wide open to the sides. All four feet stay on the "
            "ground.",
    "up": "it is flying in the air: both wings are raised high above the body, fully spread and open like sails. All "
          "four legs hang under the body with relaxed claws, the tail hangs down.",
    "beat": "it is flying in the air: both wings are beaten far down, their tips are lower than the belly, fully "
            "spread. All four legs hang under the body with relaxed claws, the tail hangs down.",
    "lying": "it lies defeated on the ground: the belly, the neck and the head lie flat on the ground, the eyes are "
             "closed, the legs are stretched out limply, both wings hang limply to the ground. All cracks and wing edges "
             "are burnt out, dark grey, without any glow.",
}
# pictures that needed other words or another start value (looked at one by one, 23.12.2026)
FRONT = {"rear", "roar"}                            # from the front these start from the upright picture of the first try
OTHER = {
    ("breath", "down"): "it threatens: its head stays low in front of the breast. The upper jaw with the nostrils and the "
                        "eyes stays as it is, below it the lower jaw is dropped wide open, so that between them all teeth, the "
                        "tongue and the orange shining throat are visible. The air in front of the mouth is empty.",
    ("breath", "up_left"): "only its head changes: the jaws are wide open, the inside of the throat shines orange. The air "
                           "in front of the mouth is empty. Body, neck, horns, wings, legs and tail stay exactly as they "
                           "are in the picture, in the same places and the same size.",
    ("up", "up_left"): "it is flying in the air: both wings are raised high above the body, fully spread and open like sails. "
                       "Its two hind legs hang down side by side with relaxed claws, both feet are visible. The tail starts "
                       "between them and curves far out to the right in the air, away from the legs, and ends in one thin tip.",
    **{("lying", view): text + (" The eyes are closed, both wings hang limply down to the ground. All cracks and wing edges are "
                                "burnt out, dark grey, without any glow.") for view, text in {
        "down": "it has collapsed dead on the ground, a new pose: the belly lies flat on the ground, the front legs are bent and "
                "spread far out to the left and to the right side, the hind legs too, no leg carries it any more. The head lies "
                "with the chin on the ground in front, turned a little to one side.",
        "down_left": "it has collapsed dead on the ground, a new pose: the belly lies flat on the ground, the legs are stretched "
                     "out limply. The long neck lies stretched out flat on the ground toward the lower left, the head lies on "
                     "its cheek on the ground, lower than the shoulders, at the height of the front claws.",
        "left": "it has collapsed dead on the ground, a new pose: the belly lies flat on the ground, the legs are stretched out "
                "limply. The long neck lies stretched out flat on the ground toward the left, the head lies on its chin on the "
                "ground, lower than the shoulders, at the height of the front claws.",
        "up_left": "it has collapsed dead on the ground, a new pose: the belly lies flat on the ground, the two hind legs are "
                   "stretched out limply to both sides. The neck is sunk down, the head lies on the ground behind the left wing. "
                   "The one tail starts at the rump, lies on the ground toward the lower right in a gentle curve and ends there "
                   "in one thin tip; it does not come back to the body.",
    }.items()},
    ("beat", "up_left"): "it is flying in the air: both wings are beaten far down, their tips are lower than the belly, fully "
                         "spread. Head, neck and body stay exactly as they are in the picture, in the same places and the same "
                         "size. Its two hind legs hang down side by side with relaxed claws, both feet are visible. The tail "
                         "starts between them and curves far out to the right in the air, away from the legs, and ends in one "
                         "thin tip.",
    ("beat", "down_left"): "it is flying in the air: both wings are beaten far down, their tips are lower than the belly, fully "
                           "spread. Head, neck, breast and body stay exactly as they are in the picture, in the same places and "
                           "the same size. All four legs hang down with relaxed claws, two front feet and two hind feet are visible.",
}


def posen(folder, only, seed=11):
    refs = folder / "vorlagen"
    for view, (name, size) in [*STANDS.items(), ("aufrecht", ("alt/stand_down_aufrecht_11.png", 0.85))]:
        fig = cut(folder / name if name else refs / "wahl.png")
        k = GAME * POSE_SCALE * size
        fig = fig.crop(box(fig))
        fig = fig.convert("RGBa").resize((round(fig.width * k), round(fig.height * k)), Image.LANCZOS).convert("RGBA")
        page = Image.new("RGBA", (POSE_CANVAS, POSE_CANVAS), GROUND + (255,))
        page.alpha_composite(fig, ((POSE_CANVAS - fig.width) // 2, POSE_FEET - fig.height))
        page.convert("RGB").save(refs / ("aufrecht_down.png" if view == "aufrecht" else f"stand_{view}.png"))
    upright = {(pose, "down"): "aufrecht_down" for pose in FRONT}
    jobs = [{"name": f"{pose}_{view}_{seed}", "seed": seed, "refs": [str(refs / f"{upright.get((pose, view), 'stand_' + view)}.png")],
             "prompt": f"Edit this picture. The dragon is {'seen straight from the front' if (pose, view) in upright else SEEN[view]}: it keeps this viewing direction, its size and its "
                       f"place in the picture. Only its pose changes: {OTHER.get((pose, view), text).format(ahead=AHEAD[view])}" + SAME}
            for pose, text in POSES.items() for view in STANDS]
    jobs = [j for j in jobs if not only or j["name"].rsplit("_", 1)[0] in only]
    name = f"posen_{seed}.json" if only else "posen.json"
    (folder / name).write_text(json.dumps({"size": POSE_CANVAS, "jobs": jobs}, indent=1), encoding="utf-8")
    print(name, len(jobs))


# the named points of every picture, in the order of DragonFigure.P (godot/scripts/view/dragon_figure.gd); left and right
# are the animal's own sides. HOME/punkte.json holds them per picture in pixels of the painted canvas; a point that is
# hidden is left out and follows its neighbour (LIKE).
POINTS = ["mouth", "crown", "breast", "hip", "wing_l", "claw_l", "wing_r", "claw_r", "tail_mid", "tail",
          "foot_fl", "foot_fr", "foot_hl", "foot_hr"]
LIKE = {"mouth": ("crown",), "wing_l": ("wing_r",), "wing_r": ("wing_l",), "claw_l": ("claw_r",), "claw_r": ("claw_l",),
        "foot_fl": ("foot_fr", "foot_hl"), "foot_fr": ("foot_fl", "foot_hr"), "foot_hl": ("foot_hr",), "foot_hr": ("foot_hl",),
        "tail_mid": ("tail", "hip"), "tail": ("tail_mid", "hip")}
FOOT = (POSE_CANVAS / 2, POSE_FEET - 38)           # the ground under the middle of its body, the same in every picture
PICKS = {n: f"{n}_22" for n in ("breath_down", "breath_up_left", "up_up_left", "beat_down_left", "beat_up_left")}
PICKS.update(lying_down="lying_down_23", lying_up_left="lying_up_left_23", lying_down_left="lying_down_left_24",
             lying_left="lying_left_24")                 # picture -> file where not the first try was taken
# what the model painted too much, as polygons on the canvas: a third pair of feet behind the hind legs, a second tail
# below the chin, a loose tip beside the tail
ERASE = {"lying_up_left": [[(1112, 960), (1279, 960), (1279, 1060), (1112, 1060)],
                           [(364, 952), (420, 946), (420, 972), (354, 976)]],
         "up_down": [[(627, 1021), (640, 1029), (651, 1031), (662, 1028), (676, 1015), (684, 1030), (672, 1215), (636, 1215)]],
         "beat_down": [[(633, 1015), (645, 1020), (656, 1022), (667, 1018), (680, 1006), (692, 1020), (692, 1070), (655, 1180),
                        (625, 1180), (625, 1105), (597, 1080), (596, 1056), (636, 1066)]],
         "up_up_left": [[(1000, 870), (1279, 870), (1279, 1100), (1000, 1100)]],
         "beat_up_left": [[(1079, 1022), (1107, 1022), (1137, 1019), (1142, 1024), (1113, 1049), (1030, 1080), (1018, 1070)]],
         "rear_down": [[(434, 1064), (439, 1013), (482, 986), (500, 989), (504, 1008), (507, 1057), (477, 1059), (452, 1058)],
                      [(790, 989), (811, 984), (848, 1013), (848, 1068), (830, 1059), (805, 1055), (789, 1046)],
                      [(708, 976), (731, 976), (734, 1055), (720, 1068), (712, 1063)],
                      [(566, 984), (582, 1024), (572, 1047), (564, 1048)]]}
NONE = {"breath_up", "slam_up", "roar_up", "slam_down"}    # not needed (DragonFigure.SAME)


def pictures():
    return [n for pose in ("stand", *POSES) for view in STANDS if (n := f"{pose}_{view}") not in NONE]


def file_of(folder, name):
    if name.startswith("stand_"):
        return folder / "vorlagen" / f"{name}.png"
    return folder / f"{PICKS.get(name, name + '_11')}.png"


# a shadow painted on the ground: spots in its parts
SHADE = {"lying_left": [(170, 985), (640, 1000), (900, 960), (470, 985)]}


def shade(im, spots):
    """Where the painted shadow lies, with its soft edge."""
    a = np.asarray(im.convert("RGB")).astype(np.float32)
    tone = np.median([a[y - 2:y + 3, x - 2:x + 3].reshape(-1, 3).mean(0) for x, y in spots], 0)
    names, _ = ndimage.label(np.abs(a - tone).max(2) < 14)
    lies = np.isin(names, [names[y, x] for x, y in spots if names[y, x]])
    return ndimage.binary_dilation(ndimage.binary_closing(lies, iterations=2), iterations=5, mask=a.min(2) > tone.min() - 14)


def free(folder, name):
    """The picture of a pose cut free, without what was painted too much."""
    pts = json.loads((HOME / "punkte.json").read_text(encoding="utf-8")).get(name, {})
    front = not name.endswith(("_up", "up_left"))      # only there its belly is seen
    fig = cut(file_of(folder, name), [pts[k] for k in ("crown", "breast", "hip") if front and pts.get(k)])
    if name in SHADE:
        dark = Image.fromarray(np.where(shade(Image.open(file_of(folder, name)), SHADE[name]), 0, 255).astype(np.uint8))
        fig.putalpha(ImageChops.multiply(fig.getchannel("A"), dark.filter(ImageFilter.GaussianBlur(0.7))))
    if name in ERASE:
        keep = Image.new("L", fig.size, 255)
        for shape in ERASE[name]:
            ImageDraw.Draw(keep).polygon(shape, fill=0)
        fig.putalpha(ImageChops.multiply(fig.getchannel("A"), keep.filter(ImageFilter.GaussianBlur(0.7))))
    return fig


def blatt(folder, only):
    marks = json.loads((HOME / "punkte.json").read_text(encoding="utf-8")) if (HOME / "punkte.json").exists() else {}
    font = ImageFont.truetype("C:/Windows/Fonts/segoeui.ttf", 22)
    for name in only or [n for n in pictures() if file_of(folder, n).exists()]:
        im = Image.open(file_of(folder, name)).convert("RGB")
        d = ImageDraw.Draw(im)
        for k in range(100, POSE_CANVAS, 100):
            d.line((k, 0, k, POSE_CANVAS), fill=(255, 255, 255) if k % 500 == 0 else (165, 172, 165))
            d.line((0, k, POSE_CANVAS, k), fill=(255, 255, 255) if k % 500 == 0 else (165, 172, 165))
            d.text((k + 3, 2), str(k), font=font, fill=(255, 255, 255))
            d.text((3, k + 2), str(k), font=font, fill=(255, 255, 255))
        for key, (x, y) in marks.get(name, {}).items():
            d.ellipse((x - 7, y - 7, x + 7, y + 7), fill=(255, 40, 200), outline=(255, 255, 255), width=2)
            d.text((x + 9, y - 14), key, font=font, fill=(255, 255, 0), stroke_width=2, stroke_fill=(0, 0, 0))
        (folder / "blatt").mkdir(exist_ok=True)
        im.save(folder / "blatt" / f"{name}.png")


def atlas(folder):
    marks = json.loads((HOME / "punkte.json").read_text(encoding="utf-8"))
    cells, k = [], 1 / POSE_SCALE
    for name in pictures():
        if name not in marks or not file_of(folder, name).exists():
            print("FEHLT", name)
            continue
        fig = free(folder, name)
        x0, y0, x1, y1 = box(fig)
        fig = fig.crop((x0, y0, x1, y1))
        fig = fig.convert("RGBa").resize((round(fig.width * k), round(fig.height * k)), Image.LANCZOS).convert("RGBA")
        here = marks[name]
        dx, dy = here.get("shift", (0, 0))           # where the model moved the whole animal in the picture
        foot = ((FOOT[0] + dx - x0) * k + 4, (FOOT[1] + dy - y0) * k + 4)
        used = [p if p in here else next(q for q in [*LIKE[p], "hip", "breast"] if q in here) for p in POINTS]
        pts = [[round((here[p][0] - FOOT[0] - dx) * k, 1), round((FOOT[1] + dy - here[p][1]) * k, 1)] for p in used]
        cells.append((name, fig, [round(v, 1) for v in foot], pts, [POINTS.index(p) for p in used]))
    cells.sort(key=lambda c: -c[1].height)
    x = y = row = 0
    spots = []
    for name, fig, foot, pts, used in cells:               # rows of falling height
        w, h = fig.width + 8, fig.height + 8
        if x + w > 4096:
            x, y, row = 0, y + row, 0
        spots.append((x, y, w, h))
        x, row = x + w, max(row, h)
    page = Image.new("RGBA", (4096, (y + row + 3) // 4 * 4))
    meta = {"cells": {}}
    for (name, fig, foot, pts, used), (x, y, w, h) in zip(cells, spots):
        page.paste(fig, (x + 4, y + 4))
        meta["cells"][name] = {"rect": [x, y, w, h], "foot": foot, "points": pts, "as": used}
    page.save(HOME / "dragon.png")
    (HOME / "dragon.json").write_text(json.dumps(meta, indent=1), encoding="utf-8")
    print("dragon.png", page.size, len(cells))


if __name__ == "__main__":
    what, where = sys.argv[1], Path(sys.argv[2])
    where.mkdir(parents=True, exist_ok=True)
    {"stand": lambda: stand(where), "posen": lambda: posen(where, [a for a in sys.argv[3:] if not a.isdigit()], *[int(a) for a in sys.argv[3:] if a.isdigit()]),
     "blatt": lambda: blatt(where, sys.argv[3:]), "atlas": lambda: atlas(where)}[what]()
