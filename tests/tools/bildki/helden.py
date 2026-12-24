"""Repaints the heroes (Samurai, Arkanistin with her fox) and enemies with many frames (Laubpavian) frame by frame over
their old pictures.

    python helden.py posen FIGUR ORDNER [ANIM:N ...]    pose pictures, lage.json and auftrag.json
    python male.py ORDNER/auftrag.json ORDNER           paints them (ComfyUI running); goes on after a stop
    python helden.py pruefe FIGUR ORDNER                compares every painted frame with its pose, writes pruefung.jpg
    python helden.py neu FIGUR ORDNER START [ANIM_N ...] the faulty frames (or the named ones) again: auftrag_neu.json
    python helden.py atlas FIGUR ORDNER [ATLAS ...]     cuts free, evens the colours, builds the atlases (or the named ones)
    python helden.py folge FIGUR ORDNER ANIM [ANIM ...] sheet of whole animations in game size

Four frames of one animation share one picture: they come out with the same face, colours and sword, in a quarter of the
time. Seed 202 keeps every pose; 11 paints its own. A frame painted more than once comes from the sheet that keeps to
its pose best; a sheet field in verworfen.json ("sheet/frame", sorted out by eye) is never taken, the sheet named for a
frame in gewaehlt.json always.
FIGUR: samurai, arkanistin, fuchs, pavian, irrlicht, irrlicht_gross, waechter_wald, waechter_tempel. The looks are the ones the user chose on 23.12.2026 (art_paths.HEROES_PAINTED). The
old atlases are kept in its folder "haltung". The Samurai was drawn in coarse pixels: her new atlas has twice the
resolution. Her blade is drawn into every pose as one long slim nodachi before painting, so it is always the same sword.
"""
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "assets"))
import art_paths
from freistellen import flooded

CANVAS, FEET = 512, 452                           # one frame; the painted picture holds two by two
EDGE = 10
GROUND = (128, 130, 112)
DIRS = ("down_left", "down_right", "up_left", "up_right", "down", "up", "left", "right")

STYLE = (" All figures in the same bright even light with the same colours. Clean hand painted shading with strong contrast "
         "of light and dark, thin dark outlines around the figure and between all parts, muted colours, light from "
         "the upper left, no pixel grain. Keep the pose, the viewing direction, the position of every arm and leg, the size "
         "and the placement of every figure exactly as they are. Plain flat grey green background, no ground, no cast shadow, no text.")
# Only colours and materials: words about the person, her face or the viewing direction make the model paint a pose of
# its own ("an adult woman seen from the front" stood upright in every field).
FIGURES = {
    "samurai": {
        "atlases": ["samurai"], "scale": 3.8, "out": 2, "blade": True, "kind": "small swordswoman",
        "like": ("samurai_A", "run_down_left"),
        "pages": {"samurai_1": ["idle", "run", "hurt", "death", "dodge", "jump", "fall", "dive", "slide", "landing"],
                  "samurai_2": ["hit1", "hit2", "hit3", "hit4", "hit6", "hit7", "hit8", "hit9"]},
        "look": "serious pale face, dark green hair in a long ponytail with a red band, long torn dark red cape, plain dark "
                "green black cloth tunic and trousers, brown belt, wrapped dark boots, bandaged forearms, one long slim curved "
                "sword with a plain grey steel blade."},
    "arkanistin": {
        "atlases": [f"arcanist_{c}" for c in "abcdef"], "scale": 2.0, "out": 1, "kind": "sorceress",
        "light_only": True, "wide": True, "like": ("arkanistin_A", "idle_down"),
        "look": "calm face with fair light skin, light hands, pale lilac hair in a thick braid with brown "
                "wooden flowers, cream shoulder cape with faded embroidery, dark teal coat with old gold leaf embroidery over a cream dress, brown leather belt with a ring "
                "buckle, brown boots, gnarled wooden staff with a pale teal crystal."},
    "fuchs": {
        "atlases": ["fox_a", "fox_b"], "scale": 3.5, "out": 1, "kind": "small lean fox",
        "fur": "red", "wide": True, "like": ("fuchs_A", "idle_down_left"),
        "plain_back": [f"{a}_up" for a in ("run", "hurt", "hit1", "hit2", "hit3", "hit4", "hit8")],
        "look": "rusty orange fur, cream chest, a bushy orange tail with a large cream white tip on every one of the foxes, dark brown "
                "legs, dark ears."},
    # enemies (home: art_paths.ENEMIES_PAINTED). The Laubpavian in look C of 24.12.2026: another creature than the old
    # pictures show, so the painting keeps the poses only ("redo"); from behind there is no mask to tell of ("views")
    "pavian": {
        "atlases": ["baboon"], "home": art_paths.ENEMIES_PAINTED, "scale": 3.1, "out": 1, "fur": "grey", "wide": True, "redo": True,
        "no_gold": True, "grey": True,
        "kind": "wild hunched old baboon",
        "look": "short silver grey fur on body, arms and legs, a mane of dry brown leaves over head, neck and shoulders, a "
                "cracked bronze temple mask covers the upper half of the face, grey muzzle and a white beard below it, two "
                "ropes crossed over the chest with one small clay tablet where they cross, a rope around the waist with a "
                "tuft of pale grey fur below it, grey fur down to the bare grey hands and feet. Every figure wears the mask.",
        "views": {"up": "short silver grey fur on body, arms and legs, seen from behind: a mane of dry brown leaves covers the "
                        "back of the head, the neck and the shoulders, bare grey hands and feet, grey fur on back and hips.",
                  # from the side the tuft of fur below the belt came out as a white patch on the wrist
                  "left": "short silver grey fur on body, arms and legs, seen from the side: a mane of dry brown leaves over "
                          "head, neck, shoulders and upper back, a cracked bronze temple mask covers the upper half of the "
                          "face, grey muzzle and a white beard below it, a rope across the chest and a rope around the "
                          "waist, grey fur on belly and hips, grey fur down to the bare grey hands and feet. Every figure "
                          "wears the mask.",
                  "up_left": "short silver grey fur on body, arms and legs, seen from behind and from the side: a mane of dry "
                             "brown leaves covers the back of the head, the neck, the shoulders and the upper back, a cracked "
                             "bronze temple mask covers the upper half of the face, grey muzzle and a white beard below it, a "
                             "rope around the waist, bare grey hands and feet. Every figure wears the mask."},
        "fallen": ("death", 4, "it lies collapsed flat on the ground, low and wide: a heap of dry brown leaves over head and "
                               "back, short silver grey fur on arms and legs, bare grey hands on the ground.",
                   " A cracked bronze temple mask covers the upper half of the face, grey muzzle below it.")},
    # the two wisps of the forest, look A (as before, painted anew); the great one is a single picture
    "irrlicht": {
        "atlases": ["forest_wisp"], "home": art_paths.ENEMIES_PAINTED, "scale": 2.3, "out": 1, "fur": "cool", "wide": True,
        "kind": "floating will-o'-the-wisp",
        "look": "a bright teal flame inside a small cage of dark brown roots, a little roof of bark and green leaves above "
                "it, strands of dull teal smoke above and below."},
    "irrlicht_gross": {
        "atlases": ["forest_wisp_great"], "home": art_paths.ENEMIES_PAINTED, "scale": 1.5, "out": 1, "fur": "cool", "wide": True,
        "kind": "large floating will-o'-the-wisp",
        "look": "a bright teal flame inside a big round cage of dark brown roots with green and yellow leaves, a long "
                "spiral of teal smoke above it and long strands of teal smoke below."},
    # the two elite guardians, look A (as before, painted anew over the pictures of their 3D models)
    "waechter_wald": {
        "atlases": ["guardian_wald"], "home": art_paths.ENEMIES_PAINTED, "scale": 1.0, "out": 1, "fur": "gold", "wide": True,
        "kind": "hulking monster of roots",
        "look": "thick twisted brown roots wound around dark grey stones, one glowing amber eye in the chest, green leaves "
                "and small orange blossoms on back and shoulders, bare branches as horns, big claws of roots."},
    "waechter_tempel": {
        "atlases": ["guardian_schrein"], "home": art_paths.ENEMIES_PAINTED, "scale": 1.0, "out": 1, "fur": "grey", "wide": True,
        "kind": "hulking temple golem",
        "look": "pale sandstone blocks with bronze edges, dark teal cloth, small red coral branches on the shoulders, two "
                "small glowing eyes in a dark helmet."},
}

# old blades find_blade cannot see (yellowish, hidden, or strands of hair taken for one): hand end and tip in the cell
BEHIND, IN_SHEATH = ((90, 64), (98, 87)), None
BLADES = {
    "hit1_up_1": ((84, 49), (107, 42)), "hit1_up_2": BEHIND, "hit2_up_1": BEHIND, "hit2_up_6": BEHIND, "hit3_up_1": BEHIND,
    "hit2_up_5": ((66, 22), (64, 5)), "hit4_up_left_0": ((47, 33), (27, 22)), "hit8_up_2": ((109, 21), (92, 15)),
    "death_up_0": ((92, 78), (112, 62)), "landing_up_1": ((87, 74), (110, 68)),
    "hit3_left_2": ((51, 73), (23, 78)), "hit6_left_1": ((51, 73), (23, 78)), "hit3_left_5": ((53, 74), (22, 72)),
    "hit1_down_left_2": ((53, 74), (26, 88)), "hit3_down_left_2": ((53, 74), (26, 88)), "hit3_down_left_5": ((68, 73), (56, 98)),
    "hit3_down_5": ((71, 73), (86, 98)), "hit3_up_left_5": ((43, 49), (14, 57)),
    "hit4_up_left_3": ((50, 71), (28, 94)), "hit4_up_left_4": ((50, 71), (28, 94)),
    "hit7_down_left_2": IN_SHEATH, "hit7_down_left_6": IN_SHEATH, "hit7_left_1": IN_SHEATH, "hit7_left_2": IN_SHEATH,
    "hit7_left_6": IN_SHEATH, "hit7_up_1": IN_SHEATH, "hit7_up_2": IN_SHEATH, "hit7_up_6": IN_SHEATH,
    "hit8_up_1": ((110, 43), (132, 32)),
}
# skin the model takes for a second face: a box in the cell that becomes sleeve
SLEEVE = {"hit4_up_1": (77, 0, 90, 24), "hit4_up_2": (77, 0, 90, 24)}
# frames of a fast swing where the old picture lost the crystal of the staff: from where on the staff, and the crystal's
# middle (on the canvas)
CRYSTALS = {
    "arkanistin": {"hit4_down_left_4": ((178, 317), (148, 322)), "hit6_left_5": ((165, 252), (136, 265)),
                   "hit9_down_left_6": ((226, 346), (187, 389))},
}
# what the model cannot see in a pose by itself
RAISED = "is seen from behind with both arms and the sword raised over the head: only the back of the hair is seen, no face"
FROM_BEHIND = "is seen from behind: only the back of the lilac hair with the braid, no face, no eyes"
NOTES = {
    "samurai": {
        "dodge_down_1": "is rolled up like a ball in a forward roll: the head is bent down to the chest, only the top of the hair is "
                        "seen, no face, no eyes, the ponytail flies up over the head",
        "hit4_up_1": RAISED, "hit4_up_2": RAISED,
        "dodge_left_1": "dives into a roll with the head bent down, a thick dark green fringe covers the forehead",
        "hit1_left_4": "has one head only and leans far forward",
    },
    "arkanistin": {
        "dodge_up_4": "is upside down in the middle of a roll: two brown boots point up into the air, the rest is only the coat and the "
                      "cape rolled up like a ball, no head, no face",
        **{f"hit2_up_{n}": FROM_BEHIND for n in range(7)}, 
        **{n: "wears dark brown leather boots" for n in
           ("hit5_down_6", "hit7_down_6", "hit8_down_6", "hit8_down_left_6", "hit8_up_left_6")},
        "hit3_up_4": FROM_BEHIND, "jump_up_1": FROM_BEHIND,
        "dive_up_1": FROM_BEHIND + ", one short staff with one single crystal that ends beside her head",
        "hit6_down_left_1": "holds one staff with one single crystal",
        "hit9_down_left_6": "has a large pale teal crystal at the end of the staff in front of the knee, the other hand is empty",
        "hit6_up_left_6": "holds one straight short staff that ends in the crystal, no branch above it",
        "hit7_left_2": "stretches out an empty hand, the only staff is held at the chest",
        "hit7_left_3": "stretches out an empty hand, the only staff is held at the chest",
        "hit7_left_7": "stretches out an empty hand, the only staff is held at the chest",
        "dive_down_left_1": "crouches and has one head only",
    },
    "fuchs": {
        **{n: "has a bushy tail whose end is cream white" for n in ("run_down_7", "hit4_down_3", "hit6_down_7")},
        "hit5_left_3": "has one single tail",
    },
}
CORNERS = "top left", "top right", "bottom left", "bottom right"


def view_of(anim):
    return next(d for d in DIRS if anim.endswith("_" + d))


def home(figure):
    """Where the chosen look, the old atlases ("haltung") and the finished atlases of a figure lie."""
    return FIGURES[figure].get("home", art_paths.HEROES_PAINTED)


class Atlas:
    def __init__(self, name, poses):
        self.name = name
        self.meta = json.loads((poses / f"{name}.json").read_text(encoding="utf-8"))
        self.image = Image.open(poses / f"{name}.png").convert("RGBA")

    def cell(self, anim, n):
        (w, h), cols, i = self.meta["cell"], self.meta["cols"], self.meta["anims"][anim][0] + n
        return self.image.crop(((i % cols) * w, (i // cols) * h, (i % cols + 1) * w, (i // cols + 1) * h))


def frames_of(figure):
    """All frames as (atlas, anim, n), and for each the first one that is the same picture."""
    every, same, first = [], {}, {}
    for atlas in (Atlas(a, home(figure) / "haltung") for a in FIGURES[figure]["atlases"]):
        for anim, (_, count) in atlas.meta["anims"].items():
            for n in range(count):
                every.append((atlas, anim, n))
                same[anim, n] = first.setdefault(atlas.cell(anim, n).tobytes(), (anim, n))
    return every, same


def pieces(mask):
    """The connected parts of a small mask, each as an array of (x, y)."""
    seen, out = np.zeros(mask.shape, bool), []
    for y, x in zip(*np.nonzero(mask)):
        if seen[y, x]:
            continue
        seen[y, x], todo, part = True, [(y, x)], []
        while todo:
            cy, cx = todo.pop()
            part.append((cx, cy))
            for ny in range(max(cy - 1, 0), min(cy + 2, mask.shape[0])):
                for nx in range(max(cx - 1, 0), min(cx + 2, mask.shape[1])):
                    if mask[ny, nx] and not seen[ny, nx]:
                        seen[ny, nx] = True
                        todo.append((ny, nx))
        out.append(np.array(part, float))
    return out


def find_blade(a):
    """The blade in an old cell: the longest thin bright piece that is neither hair nor cloth. (hand end, tip) or None."""
    r, g, b = (a[..., c].astype(int) for c in range(3))
    top, low = a[..., :3].max(2).astype(int), a[..., :3].min(2).astype(int)
    mask = (a[..., 3] > 128) & (top > 112) & (top - low < np.maximum(18, top * 0.32)) & (r - g < 26) & (g - r < 3)
    ys, xs = np.nonzero(a[..., 3] > 128)
    middle, best = np.array([np.median(xs), np.median(ys)]), None
    for part in pieces(mask):
        if len(part) < 9:
            continue
        centre = part.mean(0)
        axis = np.linalg.svd(part - centre, full_matrices=False)[2][0]
        along = (part - centre) @ axis
        length = along.max() - along.min()
        if length >= 11 and length * length / len(part) > 3 and (best is None or length > best[0]):
            ends = centre + axis * along.min(), centre + axis * along.max()
            best = length, min(ends, key=lambda p: np.hypot(*(p - middle))), max(ends, key=lambda p: np.hypot(*(p - middle)))
    return best and (best[1] + 0.5, best[2] + 0.5)


def filled(a, hole):
    """Takes the hole out of a cell and lets the neighbours grow into it: cloth stays cloth, air stays air."""
    a, hole = a.copy(), hole.copy()
    while hole.any():
        grown = False
        for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            src, free = np.roll(a, (dy, dx), (0, 1)), ~np.roll(hole, (dy, dx), (0, 1))
            take = hole & free
            if take.any():
                a[take], grown = src[take], True
                hole &= ~take
        if not grown:
            break
    return a


SHADOW = [(65, 66, 49), (53, 54, 40), (48, 47, 36)]


def without_shadow(a):
    """The old pictures have a flat shadow drawn under the feet: strips of three colours. Takes them away with the crumbs
    that are left, and closes boots that were drawn hollow."""
    a = a.copy()
    foot = np.nonzero((a[..., 3] > 128).any(1))[0][-1]
    tone = np.zeros(a.shape[:2], bool)
    for colour in SHADOW:
        tone |= (a[..., :3] == colour).all(2) & (a[..., 3] > 0)
    tone[:foot - 5] = False
    for y in range(foot - 5, foot + 1):
        x = 0
        while x < a.shape[1]:
            end = x
            while end < a.shape[1] and tone[y, end]:
                end += 1
            if end - x >= 7:
                a[y, x:end] = 0
            x = end + 1
    solid = a[..., 3] > 128
    for x in range(a.shape[1]):
        run = foot
        while run > foot - 6 and not solid[run, x]:
            run -= 1
        top = run
        while top >= 0 and solid[top, x]:
            top -= 1
        if run > foot - 6 and run - top <= 4 and tone[top + 1:run + 1, x].all():
            a[top + 1:run + 1, x] = 0
    for part in pieces(a[..., 3] > 0):
        if len(part) < 14:
            a[part[:, 1].astype(int), part[:, 0].astype(int)] = 0
    hollow = np.zeros(tone.shape, bool)
    for part in pieces(a[..., 3] == 0):
        if len(part) < 40 and part[:, 1].min() > foot - 14:
            hollow[part[:, 1].astype(int), part[:, 0].astype(int)] = True
    return filled(a, hollow)


def nodachi(base, tip, view):
    """The sketch of the blade in cell coordinates: (outline, bright edge) as polygons."""
    along = tip - base
    length = np.hypot(*along)
    along = along / length
    tip, length = base + along * (length * 1.22 + 3), length * 1.22 + 3
    side = np.array([-along[1], along[0]])
    if abs(side[1]) > 0.3:
        side *= np.sign(side[1])                    # the back sags, the tip points up
    else:
        side *= 1 if side[0] > 0 else -1
    t = np.linspace(0, 1, 40)[:, None]
    line = base - along * 0.8 + (tip - base + along * 0.8) * t + side * length * 0.075 * 4 * t * (1 - t)
    half = 1.5 * np.where(t > 0.86, np.sqrt(np.clip((1 - t) / 0.14, 0, 1)), 1.0) * (1 - 0.18 * t)
    return np.vstack([line - side * half, (line + side * half)[::-1]]), np.vstack([line, (line + side * half)[::-1]])


def crystal(start, middle):
    """The end of her staff with its pale teal crystal, drawn from start on the staff to the middle of the crystal."""
    s, (start, middle) = 3, np.array([start, middle], float)
    d = (middle - start) / np.hypot(*(middle - start))
    side = np.array([-d[1], d[0]])
    layer = Image.new("RGBA", (CANVAS * s, CANVAS * s))
    draw = ImageDraw.Draw(layer)
    def shape(points, fill):
        points = [tuple(p * s) for p in points]
        draw.polygon(points, fill=fill)
        draw.line(points + points[:2], fill=(18, 18, 20, 255), width=2 * s, joint="curve")
    foot = middle - d * 14
    shape([start - side * 4, foot - side * 4, foot + side * 4, start + side * 4], (104, 66, 44, 255))
    shape([foot - side * 9 - d * 4, foot - side * 9 + d * 2, foot + side * 9 + d * 2, foot + side * 9 - d * 4], (176, 130, 66, 255))
    tip, back = middle + d * 24, middle - d * 13
    shape([back, middle - side * 11, tip, middle + side * 11], (112, 178, 178, 255))
    draw.polygon([tuple(p * s) for p in (back, middle - side * 9, tip - d * 3)], fill=(190, 226, 222, 255))
    return layer.resize((CANVAS, CANVAS), Image.LANCZOS)


def smooth(cell, k):
    """Enlarges a cell and rounds the steps of its pixels, otherwise the painting keeps them as a jagged outline."""
    size = round(cell.width * k), round(cell.height * k)
    big = cell.convert("RGBa").resize(size, Image.BICUBIC).filter(ImageFilter.GaussianBlur(k * 0.3)).convert("RGBA")
    edge = np.asarray(cell.getchannel("A").resize(size, Image.BICUBIC).filter(ImageFilter.GaussianBlur(k * 0.55)), float)
    big.putalpha(Image.fromarray(np.clip((edge - 127) * 2.2 + 127, 0, 255).astype(np.uint8)))
    return big


def pose(figure, atlas, anim, n):
    """The old frame enlarged on the canvas, and where it lies: canvas = cell * scale + offset."""
    f = FIGURES[figure]
    k, a, blade = f["scale"], np.asarray(atlas.cell(anim, n)).copy(), None
    if f.get("blade"):
        name = f"{anim}_{n}"
        found = BLADES[name] and np.array(BLADES[name], float) + 0.5 if name in BLADES else find_blade(a)
        if found is not None:
            base, tip = found
            y, x = np.mgrid[0:a.shape[0], 0:a.shape[1]] + 0.5
            d = (tip - base) / np.hypot(*(tip - base))
            along = (x - base[0]) * d[0] + (y - base[1]) * d[1]
            across = np.abs((x - base[0]) * -d[1] + (y - base[1]) * d[0])
            a = filled(a, (across < 4.6) & (along > 1.5) & (along < np.hypot(*(tip - base)) + 3))
            blade = nodachi(base, tip, view_of(anim))
        a = without_shadow(a)
        if name in SLEEVE:
            x0, y0, x1, y1 = SLEEVE[name]
            box = a[y0:y1, x0:x1]
            skin = (box[..., 0].astype(int) > box[..., 1] + 14) & (box[..., 3] > 0)
            box[skin, :3] = (box[skin, :3].mean(1, keepdims=True) * (0.45, 0.5, 0.36)).astype(np.uint8)
    if f.get("no_gold"):                            # bracelets of the old look would come back as iron or rope: fur grows over them
        r, g, b = (a[..., c].astype(float) for c in range(3))
        gold = (r > 85) & (g < r * 0.8) & ((g > r * 0.68) & (b < r * 0.5) | (g > r * 0.62) & (b < r * 0.4)) & (a[..., 3] > 24)
        bands = np.zeros(gold.shape, np.uint8)
        for part in pieces(gold):                       # not the specks of light in the mane
            if len(part) >= 12:
                bands[part[:, 1].astype(int), part[:, 0].astype(int)] = 255
        hole = (np.asarray(Image.fromarray(bands).filter(ImageFilter.MaxFilter(9))) > 0) & (a[..., 3] > 24)
        known, (ys, xs), dice = (a[..., 3] > 24) & ~hole, np.nonzero(hole), np.random.default_rng(7)
        left, rgb = np.ones(len(ys), bool), a[..., :3].copy()
        for reach in (3, 5, 8, 12, 20, 40):             # every point takes the colour of a point of fur near by: no flat band is left
            for _ in range(6):
                i = np.nonzero(left)[0]
                y = (ys[i] + dice.normal(0, reach, len(i)).round().astype(int)).clip(0, a.shape[0] - 1)
                x = (xs[i] + dice.normal(0, reach, len(i)).round().astype(int)).clip(0, a.shape[1] - 1)
                ok = known[y, x]
                rgb[ys[i[ok]], xs[i[ok]]], left[i[ok]] = a[y[ok], x[ok], :3], False
        soft = np.asarray(Image.fromarray(rgb).filter(ImageFilter.GaussianBlur(1.3)))
        a[..., :3] = np.where(hole[..., None], soft, rgb)
    if f.get("grey"):                               # the old colours would decide the new ones (red hands read as cuffs)
        a[..., :3] = (a[..., :3] @ np.array((0.299, 0.587, 0.114)))[..., None].round().astype(np.uint8)
    ys, xs = np.nonzero(a[..., 3] > 24)
    if blade:
        xs, ys = np.append(xs, blade[0][:, 0]), np.append(ys, blade[0][:, 1])
    ox, oy = atlas.meta["origin"]
    dx = round(CANVAS / 2 - (xs.min() + xs.max() + 1) / 2 * k)
    dy = round(FEET - oy * k)
    dy = min(max(dy, round(EDGE - ys.min() * k)), round(CANVAS - EDGE - (ys.max() + 1) * k))
    if (xs.max() + 1 - xs.min()) * k > CANVAS - 2 * EDGE or (ys.max() + 1 - ys.min()) * k > CANVAS - 2 * EDGE:
        print("zu gross fuer das Feld:", anim, n, round((xs.max() + 1 - xs.min()) * k), round((ys.max() + 1 - ys.min()) * k))
    big = smooth(Image.fromarray(a, "RGBA"), k)
    canvas = Image.new("RGBA", (CANVAS, CANVAS), GROUND + (255,))
    layer = Image.new("RGBA", (CANVAS, CANVAS))
    layer.paste(big, (dx, dy))
    if blade:
        s = 3
        sword = Image.new("RGBA", (CANVAS * s, CANVAS * s))
        draw = ImageDraw.Draw(sword)
        outline, edge = ([tuple(p) for p in (q * k + (dx, dy)) * s] for q in blade)
        draw.polygon(outline, fill=(112, 118, 128, 255))
        draw.polygon(edge, fill=(190, 196, 202, 255))
        draw.line(outline + outline[:2], fill=(18, 18, 20, 255), width=round(2.5 * s), joint="curve")
        layer.alpha_composite(sword.resize((CANVAS, CANVAS), Image.LANCZOS))
    if f"{anim}_{n}" in CRYSTALS.get(figure, {}):
        layer.alpha_composite(crystal(*CRYSTALS[figure][f"{anim}_{n}"]))
    canvas.alpha_composite(layer)
    return canvas.convert("RGB"), layer.getchannel("A"), (dx, dy), blade is not None


def prompt(figure, names=()):
    f = FIGURES[figure]
    told = NOTES.get(figure, {})
    notes = "".join(f" The {CORNERS[i]} figure {told[n]}." for i, n in enumerate(names) if n in told)
    look = f.get("views", {}).get(view_of(names[0].rsplit("_", 1)[0]), f["look"]) if names else f["look"]
    if names and "fallen" in f:                     # the last pictures of a death lie on the ground: the standing look would raise them
        action, n = names[0].rsplit("_", 1)
        if action.startswith(f["fallen"][0]) and int(n) >= f["fallen"][1]:
            look = f["fallen"][2] + ("" if view_of(action) == "up" else f["fallen"][3])
    if f.get("redo"):
        return (f"Repaint this sheet as a clean high resolution hand painted dark fantasy illustration with smooth contours. "
                f"Every figure becomes the same {f['kind']}, in exactly the pose it has now: same place, same size, same "
                f"viewing direction, same position of head, body, arms and legs. Its look: {look}{notes}{STYLE}")
    return (f"Turn this low resolution sheet of a {f['kind']} into a clean high resolution hand painted dark fantasy "
            "illustration with smooth contours. Trace every figure exactly: same silhouettes, same poses, same proportions, same "
            f"heads and hands, only the rendering changes. Dark muted colours and materials: {look}{notes}{STYLE}")


def groups(names):
    """Four frames to a picture: first within an animation, then the rests of one viewing direction together."""
    by_view = {}
    for anim, n in names:
        by_view.setdefault(view_of(anim), {}).setdefault(anim, []).append((anim, n))
    out = []
    for anims in by_view.values():
        rest = []
        for frames in anims.values():
            whole = len(frames) // 4 * 4
            out += [frames[i:i + 4] for i in range(0, whole, 4)]
            rest += frames[whole:]
        out += [rest[i:i + 4] for i in range(0, len(rest), 4)]
    return out


def job(figure, out, title, names, seed):
    """Puts the pose pictures of up to four frames on one page and returns the painting order for it."""
    page = Image.new("RGB", (CANVAS * 2, CANVAS * 2), GROUND)
    for i, name in enumerate(names):
        page.paste(Image.open(out / "posen" / f"{name}.png"), (i % 2 * CANVAS, i // 2 * CANVAS))
    page.save(out / "posen" / f"{title}.png")
    return {"name": title, "seed": seed, "prompt": prompt(figure, names), "refs": [(out / "posen" / f"{title}.png").resolve().as_posix()]}


def poses(figure, out, asked):
    (out / "posen").mkdir(parents=True, exist_ok=True)
    every, same = frames_of(figure)
    places, bare, todo = {}, [], []
    for atlas, anim, n in every:
        if same[anim, n] != (anim, n) or (asked and f"{anim}:{n}" not in asked and anim not in asked):
            continue
        name = f"{anim}_{n}"
        picture, shape, places[name], sword = pose(figure, atlas, anim, n)
        picture.save(out / "posen" / f"{name}.png")
        shape.save(out / "posen" / f"{name}_form.png")
        if FIGURES[figure].get("blade") and not sword:
            bare.append(name)
        todo.append((anim, n))
    jobs, sheets = [], json.loads((out / "bogen.json").read_text()) if (out / "bogen.json").exists() else {}
    for four in groups(todo):
        names = ["%s_%d" % f for f in four]
        title = "bogen_" + names[0]
        sheets[title] = names
        jobs.append(job(figure, out, title, names, 202))
    old = json.loads((out / "lage.json").read_text()) if (out / "lage.json").exists() else {}
    (out / "lage.json").write_text(json.dumps(old | places), encoding="utf-8")
    (out / "bogen.json").write_text(json.dumps(sheets), encoding="utf-8")
    (out / "auftrag.json").write_text(json.dumps({"size": CANVAS * 2, "jobs": jobs}), encoding="utf-8")
    print(len(todo), "Bilder in", len(jobs), "Auftraegen; ohne erkannte Klinge:", ", ".join(bare) or "keine")


def backdrop(a, away_from):
    """The painted background: never quite one colour, so a gentle curved surface through all of it that is seen."""
    bg = np.median(np.concatenate([a[:8].reshape(-1, 3), a[:, :6].reshape(-1, 3), a[:, -6:].reshape(-1, 3)]), 0)
    y, x = (np.mgrid[0:CANVAS, 0:CANVAS] / CANVAS - 0.5)
    terms = np.stack([np.ones_like(x), x, y, x * x, y * y, x * y], -1)
    use = (np.abs(a - bg).max(2) < 16) & away_from
    if use.sum() < 5000:
        return np.broadcast_to(bg, a.shape)
    return terms @ np.linalg.lstsq(terms[use][::7], a[use][::7], rcond=None)[0]


def cut(picture, form, wide=False, fur=False):
    """Cuts a painted frame free. The old frame says where the figure is, so cast shadows and spots of the background
    away from it go, and hair or steel as grey as the background stay. Wide: the painting may leave the old outline
    (chosen by eye, or a figure without shadows and stray blades). Fur: the shade in cream fur is as light as the
    background but not as green, so it stays; grey fur is as dull and dark as a cast shadow, but a shadow on the ground
    keeps the green of the ground, so only what is that green goes as shadow."""
    a = np.asarray(picture.convert("RGB"), float)
    near = np.asarray(form.point(lambda v: 255 if v > 90 else 0).resize((256, 256)).filter(ImageFilter.MaxFilter(41 if wide else 9)).resize((CANVAS, CANVAS))) > 127
    bg = backdrop(a, ~near)
    soft = np.asarray(picture.convert("RGB").filter(ImageFilter.GaussianBlur(0.6)), float)
    core = np.asarray(form.point(lambda v: 255 if v > 90 else 0).filter(ImageFilter.MinFilter(5))) > (255 if wide else 0)
    away = np.abs(soft - bg).max(2)
    light, dark = soft.max(2), soft.min(2)
    shadow = (away < 46) & (soft.max(2) < bg.max(2) + 4) & (light - dark < 20)     # the background, only darker
    calm = np.asarray(picture.convert("RGB").filter(ImageFilter.GaussianBlur(1.5)), float)
    green, there = (c[..., 1] - (c[..., 0] + c[..., 2]) / 2 for c in (calm, bg))
    if fur == "grey":
        shadow &= green > there * 0.35
        free = flooded((((away < 13) & (green > there * 0.5)) | (shadow & ~core)) | ~near)
    else:
        free = flooded(((away < 13) | (shadow & ~core)) | ~near)
    off = np.abs(a - bg).max(2)                     # between hair and neck, under an arm: closed in, but background
    if fur:
        off = np.where(green < there * 0.6, 255, off)
    inside = Image.fromarray(((off < 9) | ((off < 13) & ~core)).astype(np.uint8) * 255).filter(ImageFilter.MedianFilter(5))
    free |= np.asarray(inside) > 0
    solid = Image.fromarray(np.where(free, 0, 255).astype(np.uint8)).filter(ImageFilter.MinFilter(3))
    out = picture.convert("RGBA")
    out.putalpha(solid)
    return out


FAULTY = 0.035                                      # share of the figure that may lie wrong before a frame is painted again


def fault(sheet, i, out, name):
    """How far a painted field strays from its pose: (share painted beside the figure, share of the figure left out,
    mean difference of the colours inside). A second head, a blade too many or another posture show up here."""
    box = (i % 2 * CANVAS, i // 2 * CANVAS, i % 2 * CANVAS + CANVAS, i // 2 * CANVAS + CANVAS)
    a = np.asarray(sheet.crop(box).filter(ImageFilter.GaussianBlur(1)), float)
    bg = np.median(np.concatenate([a[:8].reshape(-1, 3), a[:, :6].reshape(-1, 3), a[:, -6:].reshape(-1, 3)]), 0)
    drawn = Image.fromarray((np.abs(a - bg).max(2) > 26).astype(np.uint8) * 255).filter(ImageFilter.MedianFilter(5))
    form = Image.open(out / "posen" / f"{name}_form.png").point(lambda v: 255 if v > 90 else 0)
    f, p = np.asarray(form) > 0, np.asarray(drawn) > 0
    wide, slim = np.asarray(form.filter(ImageFilter.MaxFilter(17))) > 0, np.asarray(form.filter(ImageFilter.MinFilter(17))) > 0
    full = np.asarray(drawn.filter(ImageFilter.MaxFilter(17))) > 0
    old = np.asarray(Image.open(out / "posen" / f"{name}.png").convert("RGB").filter(ImageFilter.GaussianBlur(9)), float)
    new = np.asarray(sheet.crop(box).filter(ImageFilter.GaussianBlur(9)), float)
    inner = f & p
    if inner.sum() < 50:
        return 1.0, 1.0, 1.0
    x, y = old[inner], new[inner]
    x, y = (x - x.mean(0)) / x.std(), (y - y.mean(0)) / y.std()
    return (p & ~wide).sum() / f.sum(), (slim & ~full).sum() / f.sum(), float(np.abs(x - y).mean())


def plain_back(picture):
    """The fox from behind: its old frames have a cream collar in some moves and none in others. Every cream patch but the
    end of the tail (the large one away from the neck) turns into the fur colour of the back."""
    a = np.asarray(picture).astype(float)
    rgb, high = a[..., :3], a[..., :3].max(2)
    pale = 1 - rgb.min(2) / np.maximum(high, 1)                     # 0 grey, 0.2 cream, 0.7 orange fur
    seen = a[..., 3] > 128
    ys = np.nonzero(seen)[0]
    dark = Image.fromarray(((high < 95) & seen).astype(np.uint8) * 255).filter(ImageFilter.MinFilter(9))
    ey, ex = np.nonzero(np.asarray(dark)[:(ys.min() + ys.max()) // 2])
    parts = pieces((pale < 0.42) & (high > 100) & seen)
    if len(parts) < 2 or not len(ey):
        return picture
    neck = np.array((ex.mean(), ey.mean()))
    parts.sort(key=lambda q: len(q) * (np.abs(q.mean(0) - neck) @ (1, 0.3)))

    def around(which, wide):
        mask = np.zeros(seen.shape, np.uint8)
        for q in which:
            mask[q[:, 1].astype(int), q[:, 0].astype(int)] = 255
        return np.asarray(Image.fromarray(mask).filter(ImageFilter.MaxFilter(wide))) > 0
    near = around(parts[:-1], 9) & ~around(parts[-1:], 5)
    share = (near * np.clip((0.62 - pale) / 0.2, 0, 1))[..., None]
    a[..., :3] = rgb * (1 - share) + share * (rgb.mean(2) / 205)[..., None] * (170, 84, 48)
    return Image.fromarray(a.clip(0, 255).astype(np.uint8), "RGBA")


class Choice:
    """For every frame the painted fields that show it, and the best of them."""

    def __init__(self, out):
        self.out, self.file = out, out / "guete.json"
        self.sheets = json.loads((out / "bogen.json").read_text())
        self.known = json.loads(self.file.read_text()) if self.file.exists() else {}
        bad = out / "verworfen.json"
        self.bad = set(json.loads(bad.read_text())) if bad.exists() else set()
        taken = out / "gewaehlt.json"
        self.taken = json.loads(taken.read_text()) if taken.exists() else {}
        before, self.fields = len(self.known), {}
        for title, names in self.sheets.items():
            path = out / f"{title}.png"
            if not path.exists():
                continue
            sheet = None
            for i, name in enumerate(names):
                key = f"{title}/{name}"
                if key not in self.known:
                    sheet = sheet or Image.open(path).convert("RGB")
                    self.known[key] = [round(float(v), 4) for v in fault(sheet, i, out, name)]
                self.fields.setdefault(name, []).append((title, i))
        if len(self.known) != before:
            self.file.write_text(json.dumps(self.known))

    def score(self, name, title):
        key = f"{title}/{name}"
        if self.taken.get(name) == title:
            return 0
        beside, missing, colour = self.known[key]
        return beside + missing + (10 if key in self.bad else 0) + 0.02 * colour

    def best(self, name):
        return min(self.fields[name], key=lambda t: self.score(name, t[0]))

    def faulty(self):
        return sorted((n for n in self.fields if self.score(n, self.best(n)[0]) > FAULTY), key=lambda n: -self.score(n, self.best(n)[0]))


MARGIN = 60                                         # room around the old cell while the frames are laid out, in game pixels


class Painted:
    """The painted frames of a figure at game size, cut free, all on one common canvas."""

    def __init__(self, figure, out):
        self.f, self.out, self.home = FIGURES[figure], out, home(figure)
        self.every, self.same = frames_of(figure)
        self.places = json.loads((out / "lage.json").read_text())
        choice = Choice(out)
        self.where, self.taken = {name: choice.best(name) for name in choice.fields}, choice.taken
        w, h = (max(at.meta["cell"][i] for at, _, _ in self.every) for i in (0, 1))
        self.origin = tuple(max(at.meta["origin"][i] for at, _, _ in self.every) * self.f["out"] + MARGIN for i in (0, 1))
        self.size = (w + 20) * self.f["out"] + 2 * MARGIN, (h + 20) * self.f["out"] + 2 * MARGIN
        self.kept, self.tones = {}, Tones(self)

    def name(self, anim, n):
        return "%s_%d" % self.same[anim, n]

    def field(self, name):
        """The painted field of a frame, cut free."""
        title, i = self.where[name]
        x, y = i % 2 * CANVAS, i // 2 * CANVAS
        sheet = Image.open(self.out / f"{title}.png").convert("RGB")
        picture = cut(sheet.crop((x, y, x + CANVAS, y + CANVAS)), Image.open(self.out / "posen" / f"{name}_form.png"),
                      self.f.get("wide") or name in self.taken, self.f.get("fur"))
        return plain_back(picture) if name.rsplit("_", 1)[0] in self.f.get("plain_back", ()) else picture

    def frame(self, atlas, anim, n):
        name = self.name(anim, n)
        if name not in self.kept:
            z = self.f["scale"] / self.f["out"]         # canvas pixels per game pixel
            big = Image.new("RGBA", (CANVAS * 5, CANVAS * 5))
            big.paste(self.tones.apply(self.field(name), name), (CANVAS * 2, CANVAS * 2))
            foot = [self.places[name][i] + atlas.meta["origin"][i] * self.f["scale"] + CANVAS * 2 for i in (0, 1)]
            x, y = foot[0] - self.origin[0] * z, foot[1] - self.origin[1] * z
            self.kept[name] = big.convert("RGBa").resize(self.size, Image.LANCZOS, box=(x, y, x + self.size[0] * z, y + self.size[1] * z)).convert("RGBA")
        return self.kept[name]


class Tones:
    """Every frame comes out a little lighter, darker or warmer than the next one, which flickers in motion. Each kind of
    colour of a figure (hair, cloth, skin ...) is pulled to its middle over all frames, then all of them to the colours
    and the contrast of the picture the user chose ("like": picture, frames of its direction)."""

    ENOUGH = np.array([0.02, 0.02, 0.02, 0.02, 0.02, 0.004])      # share of a kind in a frame that says something

    def __init__(self, painted):
        self.painted, self.middles, self.look = painted, None, None
        self.file = painted.out / "farben.json"                     # measured once; delete it after a change of kinds or cut
        self.seen = {k: np.array(v) for k, v in json.loads(self.file.read_text()).items()} if self.file.exists() else {}

    def chosen(self):
        """From the evened frames to the chosen picture: a gain for each kind of colour and a curve of brightness."""
        picture, anim = self.painted.f["like"]
        a = np.asarray(Image.open(self.painted.home / f"{picture}.png").convert("RGB"), float)
        want = a[np.abs(a - np.median(a[:8].reshape(-1, 3), 0)).max(2) > 30]
        have = {self.painted.name(a, n) for _, a, n in self.painted.every if a == anim} & set(self.painted.where)
        have = np.concatenate([solid(self.evened(self.painted.field(n), n)) for n in have]).astype(float)
        want, have = (q[q.max(1) > 26] for q in (want, have))
        gains = []
        for k in range(6):
            w, h = self.kinds(want)[:, k], self.kinds(have)[:, k]
            both = min(w.mean(), h.mean()) > self.ENOUGH[k] * 1.5
            gains.append((w @ want / w.sum()) / (h @ have / h.sum()) if both else np.ones(3))
        gains = np.array(gains).clip(0.75, 1.35)
        have = self.gained(have, gains)
        steps = [10, 30, 50, 70, 90]
        self.look = gains, np.r_[0, np.percentile(have.mean(1), steps), 255], np.r_[0, np.percentile(want.mean(1), steps), 255]
        print("zum gewaehlten Bild:", gains.mean(1).round(2), *(q.round() for q in self.look[1:]))

    def gained(self, rgb, gain):
        """The kinds of a whole picture are told apart on a softened copy, or dull green cloth breaks up into dots."""
        soft = rgb
        if rgb.ndim == 3:
            soft = np.asarray(Image.fromarray(rgb.clip(0, 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.6)), float)
        w = self.kinds(soft)
        if self.painted.f.get("light_only"):            # the hues are right already: lilac hair must not drift to rose
            gain = np.repeat(gain.mean(1, keepdims=True), 3, 1)
        w = w / np.maximum(w.sum(-1, keepdims=True), 1e-6)
        return rgb * (w @ gain)

    @staticmethod
    def kinds(rgb):
        """Soft weights of the kinds of colour: reds, warm lights, greens and blues, violets, greys, skin."""
        r, g, b = (rgb[..., c].astype(float) for c in range(3))
        top, low = np.maximum(np.maximum(r, g), b), np.minimum(np.minimum(r, g), b)
        ratio = g / np.maximum(r, 1)
        skin = (np.clip((top - 95) / 30, 0, 1) * np.clip((ratio - 0.6) / 0.06, 0, 1) * np.clip((0.93 - ratio) / 0.04, 0, 1)
                * np.clip(((r - g) - 0.6 * (g - b)) / 6, 0, 1))
        vivid = np.clip(((top - low) / np.maximum(top, 1) - 0.12) / 0.15, 0, 1) * (1 - skin)
        warm = np.clip((r - np.maximum(g, b)) / np.maximum(top - low, 1) + 0.25, 0, 1)
        red = vivid * warm * np.clip(1.6 - (g - b) / np.maximum(r - b, 1) * 3, 0, 1)
        gold = np.clip(vivid * warm - red, 0, 1)
        cool = vivid * np.clip((np.maximum(g, b) - r) / np.maximum(top - low, 1), 0, 1) * (g >= b * 0.9)
        violet = vivid * np.clip((b - g) / np.maximum(top - low, 1), 0, 1) * (1 - cool)
        return np.stack([red, gold, cool, violet, np.clip(1 - red - gold - cool - violet - skin, 0, 1), skin], -1)

    def measure(self, name):
        """Mean colour and weight of each kind in a frame, as rows of four."""
        key = f"{self.painted.where[name][0]}/{name}"
        if key not in self.seen:
            rgb = solid(self.painted.field(name))
            rgb = rgb[rgb.max(1) > 26]                  # not the outlines
            w = self.kinds(rgb)
            self.seen[key] = np.c_[(w[..., None] * rgb[:, None, :]).sum(0) / np.maximum(w.sum(0), 1)[:, None], w.sum(0) / len(rgb)]
        return self.seen[key]

    def middle(self):
        if self.middles is None:
            all_ = np.stack([self.measure(n) for n in self.painted.where])
            self.file.write_text(json.dumps({k: v.round(3).tolist() for k, v in self.seen.items()}))
            use = all_[..., 3] > self.ENOUGH
            self.middles = np.stack([np.median(all_[use[:, k] if use[:, k].any() else slice(None), k, :3], 0) for k in range(6)])
        return self.middles

    def apply(self, picture, name):
        if self.painted.f.get("fur"):                   # one fur, right as painted: only as light as in the other frames
            k = ("red", "gold", "cool", "violet", "grey").index(self.painted.f["fur"])
            gain = (self.middle()[k].mean() / self.measure(name)[k, :3].mean()).clip(0.85, 1.18)
            return Image.merge("RGBA", [c.point(lambda v: round(v * gain)) for c in picture.split()[:3]] + [picture.getchannel("A")])
        if self.look is None:
            self.chosen()
        gains, have, want = self.look
        a = np.asarray(self.evened(picture, name)).copy()
        rgb = self.gained(a[..., :3].astype(float), gains)
        light = np.maximum(rgb.mean(-1), 1)
        a[..., :3] = (rgb * (np.interp(light, have, want) / light).clip(0.7, 1.4)[..., None]).clip(0, 255).round()
        return Image.fromarray(a, "RGBA")

    def evened(self, picture, name):
        got = self.measure(name)
        gain = np.where(got[:, 3:] > self.ENOUGH[:, None], self.middle() / np.maximum(got[:, :3], 1), 1).clip(0.7, 1.35)
        a = np.asarray(picture).copy()
        a[..., :3] = self.gained(a[..., :3].astype(float), gain).clip(0, 255).round()
        return Image.fromarray(a, "RGBA")


def solid(img):
    a = np.asarray(img)
    return a[a[..., 3] > 200][:, :3]


def sheet(figure, out, anims):
    """Whole animations in game size, one per row, and each as a moving picture."""
    painted, rows = Painted(figure, out), []
    for want in anims:
        rows.append([painted.frame(*f) for f in painted.every if f[1] == want])
    box = [f.getbbox() for r in rows for f in r]
    box = min(b[0] for b in box) - 4, min(b[1] for b in box) - 4, max(b[2] for b in box) + 4, max(b[3] for b in box) + 4
    w, h = box[2] - box[0], box[3] - box[1]
    s = Image.new("RGBA", (w * max(len(r) for r in rows), h * len(rows)), (74, 78, 66, 255))
    for y, row in enumerate(rows):
        for x, f in enumerate(row):
            s.alpha_composite(f.crop(box), (x * w, y * h))
    s.convert("RGB").save(out / "folge.png")
    print(s.size)


def atlases(figure, out, only=()):
    painted = Painted(figure, out)
    for page, actions in FIGURES[figure].get("pages", {}).items() or [(a, None) for a in FIGURES[figure]["atlases"]]:
        if only and page not in only:
            continue
        frames, anims, known = [], {}, {}
        for atlas in {id(at): at for at, _, _ in painted.every}.values():
            for anim, (_, count) in atlas.meta["anims"].items():
                action = anim[:-len(view_of(anim)) - 1]
                if action not in actions if actions else atlas.name != page:
                    continue
                key = tuple(painted.name(anim, n) for n in range(count))
                if key not in known:                    # running is walking: the same pictures only once
                    known[key] = [len(frames), count]
                    frames += [painted.frame(atlas, anim, n) for n in range(count)]
                anims[anim] = known[key]
        boxes = [f.getchannel("A").point(lambda v: 255 if v > 6 else 0).getbbox() for f in frames]
        (ox, oy), edge = painted.origin, 2
        box = (min(ox - 1, *(b[0] for b in boxes)) - edge, min(b[1] for b in boxes) - edge,
               max(ox + 1, *(b[2] for b in boxes)) + edge, max(oy, *(b[3] for b in boxes)) + edge)
        if box[0] < 0 or box[1] < 0 or box[2] > painted.size[0] or box[3] > painted.size[1]:
            raise SystemExit(f"{page}: ein Bild reicht ueber den Rand, MARGIN erhoehen")
        w, h = box[2] - box[0], box[3] - box[1]
        cols = min(len(frames), 4096 // w)
        rows = (len(frames) - 1) // cols + 1
        whole = Image.new("RGBA", (cols * w, rows * h))
        for i, f in enumerate(frames):
            whole.paste(f.crop(box), (i % cols * w, i // cols * h))
        target = painted.home
        whole.save(target / f"{page}.png")
        meta = {"cell": [w, h], "origin": [ox - box[0], oy - box[1]], "cols": cols, "rows": rows, "anims": anims}
        (target / f"{page}.json").write_text(json.dumps(meta), encoding="utf-8")
        print(page, len(frames), "Bilder zu", w, "x", h, "Atlas", whole.size)


def check(out):
    """Lists the frames that stray from their pose and shows pose and painting side by side, the worst first."""
    choice = Choice(out)
    worst = choice.faulty()
    print(len(choice.fields), "Bilder gemalt,", len(worst), "fehlerhaft")
    for name in worst:
        title, _ = choice.best(name)
        print("%-26s %-30s daneben %.3f, fehlt %.3f, Farbe %.2f" % (name, title, *choice.known[f"{title}/{name}"]))
    shown = worst[:48]
    page = Image.new("RGB", (8 * 300, max(1, -(-len(shown) // 4)) * 316), (40, 43, 40))
    draw = ImageDraw.Draw(page)
    for k, name in enumerate(shown):
        (title, i), x, y = choice.best(name), k % 4 * 600, k // 4 * 316
        box = (i % 2 * CANVAS, i // 2 * CANVAS, i % 2 * CANVAS + CANVAS, i // 2 * CANVAS + CANVAS)
        page.paste(Image.open(out / "posen" / f"{name}.png").resize((298, 298), Image.LANCZOS), (x, y + 16))
        page.paste(Image.open(out / f"{title}.png").convert("RGB").crop(box).resize((298, 298), Image.LANCZOS), (x + 300, y + 16))
        draw.text((x + 4, y + 2), name, fill="white")
    page.save(out / "pruefung.jpg", quality=90)


def again(figure, out, seed, names):
    """New sheets for the faulty frames; other neighbours on the sheet and another seed give another painting."""
    names = names or Choice(out).faulty()
    sheets, jobs = json.loads((out / "bogen.json").read_text()), []
    for four in groups([(n.rsplit("_", 1)[0], int(n.rsplit("_", 1)[1])) for n in names]):
        four = ["%s_%d" % f for f in four]
        title = f"bogen_neu{seed}_{four[0]}"
        sheets[title] = four
        jobs.append(job(figure, out, title, four, seed))
    (out / "bogen.json").write_text(json.dumps(sheets), encoding="utf-8")
    old = json.loads((out / "auftrag_neu.json").read_text())["jobs"] if (out / "auftrag_neu.json").exists() else []
    titles = {j["name"] for j in jobs}
    (out / "auftrag_neu.json").write_text(json.dumps({"size": CANVAS * 2, "jobs": [j for j in old if j["name"] not in titles] + jobs}), encoding="utf-8")
    print(len(names), "Bilder in", len(jobs), "Auftraegen")


def main():
    todo, figure, out = sys.argv[1], sys.argv[2], Path(sys.argv[3])
    if todo == "posen":
        poses(figure, out, sys.argv[4:])
    elif todo == "pruefe":
        check(out)
    elif todo == "neu":
        again(figure, out, int(sys.argv[4]), sys.argv[5:])
    elif todo == "atlas":
        atlases(figure, out, sys.argv[4:])
    elif todo == "folge":
        sheet(figure, out, sys.argv[4:])


if __name__ == "__main__":
    main()
