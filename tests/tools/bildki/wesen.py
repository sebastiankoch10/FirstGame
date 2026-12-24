"""Figures that have no old pictures (user's choices of 24.12.2026): every view and movement from the chosen picture.

    python wesen.py stand FIGUR ORDNER [STARTWERT ...]       orders for the standing pictures of the views (stand.json);
                                                             a second call orders the views that start from these
    python wesen.py posen FIGUR ORDNER [NAME ... STARTWERT]  orders for the painted poses, each from the standing
                                                             picture of its view (posen.json; with names posen_STARTWERT.json)
    python male.py ORDNER/stand.json ORDNER                  paints them
    python wesen.py blatt FIGUR ORDNER                       all pictures of the atlas, cut free, one row per view
    python wesen.py atlas FIGUR ORDNER                       cuts free and writes the atlas for import_assets.py

FIGUR: schlange. A picture is painted as NAME_STARTWERT.png; the first one is taken unless ORDNER/gewaehlt.json names
another ({"stand_up": "stand_up_44", "spit_left": "spit_left_33"}). The three right views are the left ones mirrored
by the game (five directions in the atlas). A movement is either a row of painted poses or one picture that sways
(FIGURES "moves"): the model cannot paint eight pictures of one movement alike, a computed sway does not flicker.
"""
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageOps

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "assets"))
import art_paths
import freistellen

CANVAS, GROUND = 1024, (128, 138, 128)
ZOOM, FEET = 4, 900                                 # canvas pixels per image pixel of the game; its lowest point on the canvas
VIEWS = ("down", "down_left", "left", "up_left", "up")
ACTIONS = ("idle", "walk", "attack", "hurt", "death")

SEEN = {"down": "seen from the front, its head looks at the viewer",
        "down_left": "seen from the front at an angle, its head points to the lower left",
        "left": "seen from the side, its head points to the left",
        "up_left": "seen from behind at an angle, its head points to the upper left, away from the viewer",
        "up": "seen from behind, its head looks away from the viewer, no face is visible"}
AHEAD = {"down": "toward the viewer", "down_left": "to the lower left", "left": "to the left",
         "up_left": "to the upper left", "up": "away from the viewer"}

TURN = ("The ring of the body on the ground stays exactly as it is: the same flat ellipse seen from the side, the same "
        "size, the same place. Only the raised neck and the head turn: ")
PART = ("The ring of the body on the ground stays exactly as it is: the same flat ellipse, the same size, the same "
        "place. Only the raised neck and the head move: ")
BACK = ("The snake keeps its outline, its size and its place, but now we see it from behind: it has turned its back to "
        "the viewer. ")
FIGURES = {
    # the Waldschlange, look C: it spits from afar (Horde.FOREST), so the two pictures of its attack are aim and spit
    "schlange": {
        "atlas": "forest_snake", "choice": "schlange_C.png", "mirror": True, "width": 140, "kind": "snake",
        "look": "a heavy snake with a thick body of cracked brown bark plates, green moss in the cracks between the "
                "plates, a few small pale mushrooms on its back, pale grey belly plates on its underside, a compact "
                "wedge-shaped snake head covered with brown bark plates, yellow eyes",
        "one": "Exactly one snake with one head and one tail.",
        "stand": {
            "down": TURN + "the head now looks straight at the viewer, seen from the front: a compact rounded "
                    "snake head, hardly wider than the neck, with both yellow eyes and the two nostrils, the pale grey "
                    "belly plates of the neck face the viewer.",
            "down_left": TURN + "the head now points toward the viewer and to the left in three quarter view: we see "
                         "its left side and both yellow eyes, the pale grey belly plates of the neck face the viewer.",
            # from behind it has the outline of the view from the front: only what the surface shows changes
            "up_left": ("down_left", BACK + "The head still points to the left, but away from the viewer. Where the "
                        "pale belly plates of the neck were we now see the back of the neck: brown bark plates with "
                        "moss and small mushrooms. We see the head from behind: bark plates, the snout points away "
                        "to the upper left, no mouth, at most the corner of one eye."),
            "up": ("down", BACK + "The head looks straight away from the viewer. Where the face was we now see the "
                   "back of the head: brown bark plates with moss, no eyes, no nostrils, no mouth. Where the pale "
                   "belly plates of the neck were we now see the back of the neck: brown bark plates with moss and "
                   "small mushrooms."),
        },
        "poses": {
            "aim": PART + "the neck is drawn back and high into a tight S, the head is pulled back, the mouth is wide "
                   "open and shows two long fangs and a dark throat.",
            "spit": PART + "neck and head are thrust far forward {ahead}, stretched out long, the mouth is wide open "
                    "with two long fangs. The air in front of the mouth is empty.",
            "hurt": PART + "the neck bends back and to the side, the head is thrown back with the mouth half open, the "
                    "eyes are squeezed shut.",
        },
        # a movement: painted poses in a row, (pose, pictures, how far its head sways in image pixels of the game) or
        # {"sink": (height of the neck, lean in image pixels) per picture}: the neck of the standing picture gives way
        # (the model would not lay it down: it painted a second ring instead)
        "moves": {"idle": ("stand", 8, 3.0), "walk": ("stand", 8, 6.0), "attack": ["aim", "spit"], "hurt": ["hurt"],
                  "death": {"sink": ((0.85, 3), (0.66, 8), (0.5, 13), (0.38, 17))}},
        # from behind the model turns the head round as soon as a pose names mouth or eyes: there the poses are the
        # standing picture bent (how far the head leans ahead and to the side in image pixels, height of the neck);
        # "bent_too": poses of other views that came out like the standing picture
        "behind": ("up", "up_left"),
        "bend": {"aim": (-5, 0, 1.06), "spit": (9, 0, 0.86), "hurt": (-6, 8, 0.94)},
        "bent_too": {"hurt_down"},
    },
}


def same(f):
    return (f" It is exactly the same {f['kind']} with the same design: {f['look']}. Same size in the picture, same thin "
            "dark outlines and hand painted shading with strong contrast, muted colours, light from the upper left. The "
            f"whole {f['kind']} is inside the picture with free space around it. {f['one']} Plain flat grey green "
            "background, no ground, no cast shadow, no text.")


def placed(fig, width):
    """A free figure on the flat canvas: as wide as width image pixels of the game, its lowest point at FEET, in the middle."""
    fig = fig.crop(fig.getchannel("A").point(lambda v: 255 if v > 60 else 0).getbbox())
    k = width * ZOOM / fig.width
    fig = fig.convert("RGBa").resize((round(fig.width * k), round(fig.height * k)), Image.LANCZOS).convert("RGBA")
    page = Image.new("RGBA", (CANVAS, CANVAS), GROUND + (255,))
    page.alpha_composite(fig, ((CANVAS - fig.width) // 2, FEET - fig.height))
    return page.convert("RGB")


def order(folder, name, jobs):
    (folder / name).write_text(json.dumps({"size": CANVAS, "jobs": jobs}, indent=1), encoding="utf-8")
    print(folder / name, len(jobs))


def painted(folder, name):
    """The painted files of a picture, the first start value first (stand_down is not stand_down_left)."""
    found = [p for p in folder.glob(name + "_*.png") if p.stem.rsplit("_", 1)[0] == name]
    return sorted(found, key=lambda p: int(p.stem.rsplit("_", 1)[1]))


def taken(folder, name):
    """The painted file of a picture: the one named in gewaehlt.json, else the first start value."""
    picks = json.loads((folder / "gewaehlt.json").read_text()) if (folder / "gewaehlt.json").exists() else {}
    if name in picks:
        return folder / (picks[name] + ".png")
    if not painted(folder, name):
        raise SystemExit(f"{name}: noch nicht gemalt")
    return painted(folder, name)[0]


def stand(figure, folder, seeds):
    """The views in two steps: those from the front come from the chosen picture, those from behind from these (a text
    is then a pair: the view it starts from, the text)."""
    f, refs = FIGURES[figure], folder / "vorlagen"
    refs.mkdir(parents=True, exist_ok=True)
    choice = freistellen.cut(art_paths.FIGURE_CHOICES / f["choice"])
    placed(ImageOps.mirror(choice) if f["mirror"] else choice, f["width"]).save(refs / "wahl.png")
    Image.open(refs / "wahl.png").save(folder / "stand_left_0.png")    # the chosen picture is the view from the side
    jobs = []
    for view, text in f["stand"].items():
        source = refs / "wahl.png"
        if not isinstance(text, str):
            if not painted(folder, f"stand_{text[0]}"):
                print(view, "wartet auf", text[0])
                continue
            source = refs / f"stand_{text[0]}.png"
            placed(freistellen.cut(taken(folder, f"stand_{text[0]}")), f["width"]).save(source)
            text = text[1]
        jobs += [{"name": f"stand_{view}_{seed}", "seed": seed, "refs": [str(source)],
                  "prompt": "Edit this picture. " + text + same(f)} for seed in seeds]
    order(folder, "stand.json", jobs)


def posen(figure, folder, only, seed):
    f, refs = FIGURES[figure], folder / "vorlagen"
    for view in VIEWS:                              # every view starts at the same size and place
        placed(freistellen.cut(taken(folder, f"stand_{view}")), f["width"] * f.get("sizes", {}).get(view, 1.0)).save(refs / f"stand_{view}.png")
    jobs = [{"name": f"{pose}_{view}_{seed}", "seed": seed, "refs": [str(refs / f"stand_{view}.png")],
             "prompt": f"Edit this picture. The {f['kind']} is {SEEN[view]}: it keeps this viewing direction, its size "
                       f"and its place in the picture. {text.format(ahead=AHEAD[view])}" + same(f)}
            for pose, text in f["poses"].items() for view in VIEWS if not computed(f, pose, view)]
    jobs = [j for j in jobs if not only or j["name"].rsplit("_", 1)[0] in only]
    order(folder, f"posen_{seed}.json" if only else "posen.json", jobs)


def computed(f, pose, view):
    return pose in f.get("bend", {}) and (view in f.get("behind", ()) or f"{pose}_{view}" in f.get("bent_too", ()))


def free(path):
    """A painted picture cut free on its canvas. Two things the cut for figures on legs gets wrong here are put right:
    ground closed in by the body (the floor inside a ring, in the open or in the shadow) goes, and specks it took out
    of pale plates because they are grey like the background come back."""
    raw = np.asarray(Image.open(path).convert("RGB"), float)
    a = np.asarray(freistellen.cut(path, crop=False)).copy()
    bg = np.median(np.concatenate([raw[:8].reshape(-1, 3), raw[-8:].reshape(-1, 3)]), 0)
    gone = a[..., 3] == 0
    inside = ~freistellen.flooded(gone)
    share = raw.mean(2) / bg.mean()                                         # how dark the ground is here
    green, green_bg = raw[..., 1] - (raw[..., 0] + raw[..., 2]) / 2, bg[1] - (bg[0] + bg[2]) / 2
    ground = (np.sqrt(((raw - share[..., None] * bg) ** 2).sum(2)) < 9) & (share > 0.45) & (share < 1.1) & (green > 0.4 * share * green_bg)
    ground = Image.fromarray((inside & (gone | ground)).astype(np.uint8) * 255)
    wide = ground.filter(ImageFilter.MinFilter(15)).filter(ImageFilter.MaxFilter(21))   # only areas, no specks
    hole = (np.asarray(wide) > 0) & (np.asarray(ground) > 0)
    hole = np.asarray(Image.fromarray(hole.astype(np.uint8) * 255).filter(ImageFilter.MaxFilter(3))) > 0
    a[..., 3] = np.where(hole, 0, np.where(inside, 255, a[..., 3]))
    return a


def base_of(a):
    """The row where the part that sways begins: the upper edge of what lies broad on the ground."""
    solid = a[..., 3] > 60
    rows = np.nonzero(solid.any(1))[0]
    wide = np.array([np.ptp(np.nonzero(solid[y])[0]) for y in rows])
    return int(rows[np.argmax(wide > 0.6 * wide.max())]), int(rows[0])


def swayed(a, base, top, dx):
    """The picture with everything above base leaning dx canvas pixels at its top: every row is pushed a little
    further than the one below it, so the foot of the neck stays where it is."""
    out = a.copy()
    for y in range(top, base):
        out[y] = np.roll(a[y], round(dx * ((base - y) / (base - top)) ** 1.5), 0)
    return out


AHEAD_X = {"down": 0.0, "down_left": -0.7, "left": -1.0, "up_left": -1.0, "up": 0.0}    # where ahead is in the picture


def bent(a, base, view, ahead, side, height):
    """The standing picture with its neck higher or lower and leaning: a pose of a view that shows no face."""
    top = int(np.nonzero((a[..., 3] > 60).any(1))[0][0])
    part = Image.fromarray(a[top:base], "RGBA").convert("RGBa")
    part = np.asarray(part.resize((part.width, round((base - top) * height)), Image.LANCZOS).convert("RGBA"))
    out = a.copy()
    out[:base] = 0
    out[base - len(part):base] = part
    return swayed(out, base, base - len(part), (ahead * AHEAD_X[view] + side) * ZOOM)


HEAD = 0.3      # share of the raised part that is the head and keeps its height when the neck gives way


def sunk(a, base, height, side):
    """The standing picture with its neck given way: the head keeps its size and comes down onto the ring, leaning
    side pixels of the game to the right. Turning the neck over instead tears it off the ring it stands in."""
    top = int(np.nonzero((a[..., 3] > 60).any(1))[0][0])
    head = round((base - top) * HEAD)
    neck = Image.fromarray(a[top + head:base], "RGBA").convert("RGBa")
    neck = np.asarray(neck.resize((neck.width, max(round((base - top) * height) - head, 8)), Image.LANCZOS).convert("RGBA"))
    out = a.copy()
    out[:base] = 0
    out[base - len(neck):base] = neck
    out[base - len(neck) - head:base - len(neck)] = a[top:top + head]
    return swayed(out, base, base - len(neck) - head, side * ZOOM)


def small(a, light=None):
    """At the size of the game; its foot is at (CANVAS / 2, FEET) / ZOOM. light: the mean brightness it is brought to,
    so no picture of a movement is darker than the next."""
    pic = Image.fromarray(a, "RGBA").convert("RGBa").resize((CANVAS // ZOOM, CANVAS // ZOOM), Image.LANCZOS).convert("RGBA")
    if light:
        s = np.asarray(pic).astype(float)
        mean = (s[..., :3][s[..., 3] > 200] @ (0.299, 0.587, 0.114)).mean()
        s[..., :3] = (s[..., :3] * min(max(light / mean, 0.85), 1.18)).clip(0, 255)
        pic = Image.fromarray(s.round().astype(np.uint8), "RGBA")
    return pic


def cut_all(figure, folder):
    """Every picture of the atlas in its order: (key of the row, number, picture at the size of the game)."""
    f, refs, out = FIGURES[figure], folder / "vorlagen", []
    stand = {view: free(refs / f"stand_{view}.png") for view in VIEWS}
    solid = stand["left"][..., 3] > 200
    light = (stand["left"][..., :3][solid] @ (0.299, 0.587, 0.114)).mean()

    def pose_of(pose, view):
        base, _ = base_of(stand[view])
        if pose == "stand":
            return stand[view]
        if computed(f, pose, view):
            return bent(stand[view], base, view, *f["bend"][pose])
        return free(taken(folder, f"{pose}_{view}"))

    for action in ACTIONS:
        move = f["moves"][action]
        for view in VIEWS:
            base, _ = base_of(stand[view])
            if isinstance(move, dict):
                out += [(f"{action}_{view}", n, small(sunk(stand[view], base, *step), light)) for n, step in enumerate(move["sink"])]
            elif isinstance(move, tuple):
                pose, count, far = move
                a = pose_of(pose, view)
                top = int(np.nonzero((a[..., 3] > 60).any(1))[0][0])
                out += [(f"{action}_{view}", n, small(swayed(a, base, top, far * ZOOM * np.sin(2 * np.pi * n / count)), light))
                        for n in range(count)]
            else:
                out += [(f"{action}_{view}", n, small(pose_of(pose, view), light)) for n, pose in enumerate(move)]
    return out


def blatt(figure, folder):
    pics, side = cut_all(figure, folder), CANVAS // ZOOM
    per_view = len(pics) // len(VIEWS)
    sheet = Image.new("RGB", (per_view * side, len(VIEWS) * side), GROUND)
    draw, column = ImageDraw.Draw(sheet), {}
    for key, n, pic in pics:
        view = next(v for v in sorted(VIEWS, key=len, reverse=True) if key.endswith("_" + v))
        x, y = column.get(view, 0) * side, VIEWS.index(view) * side
        column[view] = column.get(view, 0) + 1
        sheet.paste(pic, (x, y), pic)
        draw.line((x + side // 2 - 5, y + FEET // ZOOM, x + side // 2 + 5, y + FEET // ZOOM), fill=(255, 60, 60))
        draw.text((x + 3, y + 3), f"{key} {n}", fill="white")
    sheet.save(folder / "blatt.png")
    print(folder / "blatt.png", sheet.size)


def atlas(figure, folder):
    f, pics = FIGURES[figure], cut_all(figure, folder)
    anims = {}
    for i, (key, n, _) in enumerate(pics):
        anims.setdefault(key, [i, 0])[1] += 1
    boxes = [p.getchannel("A").point(lambda v: 255 if v > 6 else 0).getbbox() for _, _, p in pics]
    ox, oy, edge = CANVAS // 2 // ZOOM, FEET // ZOOM, 2
    box = (min(ox - 1, *(b[0] for b in boxes)) - edge, min(b[1] for b in boxes) - edge,
           max(ox + 1, *(b[2] for b in boxes)) + edge, max(oy, *(b[3] for b in boxes)) + edge)
    box = (max(box[0], 0), max(box[1], 0), min(box[2], CANVAS // ZOOM), min(box[3], CANVAS // ZOOM))
    w, h = box[2] - box[0], box[3] - box[1]
    cols = min(len(pics), 4096 // w)
    whole = Image.new("RGBA", (cols * w, ((len(pics) - 1) // cols + 1) * h))
    for i, (_, _, p) in enumerate(pics):
        whole.paste(p.crop(box), (i % cols * w, i // cols * h))
    home = art_paths.ENEMIES_PAINTED
    whole.save(home / f"{f['atlas']}.png")
    meta = {"cell": [w, h], "origin": [ox - box[0], oy - box[1]], "cols": cols, "rows": (len(pics) - 1) // cols + 1, "anims": anims}
    (home / f"{f['atlas']}.json").write_text(json.dumps(meta), encoding="utf-8")
    print(f["atlas"], len(pics), "Bilder zu", w, "x", h, "Atlas", whole.size)


def main():
    todo, figure, folder = sys.argv[1], sys.argv[2], Path(sys.argv[3])
    folder.mkdir(parents=True, exist_ok=True)
    rest = sys.argv[4:]
    if todo == "stand":
        stand(figure, folder, [int(s) for s in rest] or [11, 22])
    elif todo == "posen":
        posen(figure, folder, rest[:-1], int(rest[-1]) if rest else 11)
    elif todo == "blatt":
        blatt(figure, folder)
    elif todo == "atlas":
        atlas(figure, folder)


if __name__ == "__main__":
    main()
