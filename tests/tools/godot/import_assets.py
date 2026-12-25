"""Builds figures and worlds of the Godot version from their sources.

    python tests/tools/godot/import_assets.py [figures] [world] [chor]     (no argument: all three)
    python tests/tools/godot/import_assets.py figures=arcanist,fox          (only these figures)
    python tests/tools/godot/import_assets.py world=wald,nebelgrat          (only these worlds)

Sources: the painted figures and boards under FirstGame_ArtPack (art_paths.py), the jointed models of figures3d
(rendered by Blender) and the world sources (FirstGame_ArtPack/world3d/<world>, art_paths.WORLD3D_DIRS). Sounds, music,
fonts and the pieces of the interface have no step here: their files under godot/assets are the originals, written by
Audio/Sources, tests/tools/musik, tests/tools/ui/ui_kit.py and tests/tools/godot/icons.
"""
import json
import math
import re
import shutil
import os
import subprocess
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tests" / "tools" / "assets"))
import art_paths as AP  # noqa: E402

OUT = ROOT / "godot" / "assets"

DIRS8 = ["down", "down_left", "left", "up_left", "up", "up_right", "right", "down_right"]
DIRS5 = ["down", "down_left", "left", "up_left", "up"]

# actor -> sprite prefix, actions and drawn directions (five directions: the right side is the mirrored left side).
# The Samurai's nine hits show her own figure (hit1..hit9; the fifth hit plays the pictures of the eighth, Heavy.TABLE).
# Never a second figure for an attack (user 21.12.2026): the combo sheets of 19.12. are not taken over.
ACTORS = {
    # the heroes in the figure standard of 23.12.2026: every picture painted anew over the old pose by the local image AI
    # (tests/tools/bildki/helden.py); the Samurai's hits have their own atlas
    "samurai_1": {"painted": True, "dirs": DIRS5, "vram": True},
    "samurai_2": {"painted": True, "dirs": DIRS5, "vram": True},
    # the skeletons in the figure standard of 23.12.2026: every picture painted anew over the old pose by the local
    # image AI (tests/tools/bildki/nachmalen.py, atlas.py), one image pixel is one screen pixel
    "skeleton_warrior": {"painted": True, "dirs": DIRS8},
    "skeleton_scout": {"painted": True, "dirs": DIRS8},
    "skeleton_guard": {"painted": True, "dirs": DIRS8},
    # the other creatures of the forest in the late levels, cut from Codex' painted boards of 29.11.2026 at the
    # resolution of the screen; one pose per action and facing, the great wisp is one pose for every facing
    "forest_fairy": {"board": "fairy", "dirs": DIRS8},
    "forest_snake": {"painted": True, "dirs": DIRS5},        # look C of 24.12.2026 (tests/tools/bildki/wesen.py)
    "forest_wisp": {"board": "wisp", "dirs": DIRS8},
    "forest_wisp_great": {"board": "elite", "dirs": DIRS8},
    # the Laubpavian, the horde of the sunken temple, look C of 24.12.2026: painted anew by the local image AI over
    # the old poses (tests/tools/bildki/helden.py), eight pictures per pose, one image pixel is one screen pixel
    "baboon": {"painted": True, "dirs": DIRS5},
    # the Schakalwache, the fighter of the golden city (user 24.12.2026): a figure without old pictures, every view and
    # movement from the chosen picture (tests/tools/bildki/wesen.py)
    "jackal_guard": {"painted": True, "dirs": DIRS5},
    "crocodile_breaker": {"painted": True, "dirs": DIRS5},
    "golden_guard": {"painted": True, "dirs": DIRS5},
    "ember_stoker": {"painted": True, "dirs": DIRS5},
    "temple_scorpion": {"painted": True, "dirs": DIRS5},
    "glass_scorpion": {"painted": True, "dirs": DIRS5},
    "storm_lizard": {"painted": True, "dirs": DIRS5},
    # the dragon Aschenfluegel in the figure standard (user 23.12.2026, choice B): one picture per key pose and view with
    # named points, moved by godot/scripts/view/dragon_figure.gd; painted and packed by tests/tools/bildki/drache.py
    "dragon": {"morph": "DRAGON_PAINTED", "vram": True},
    # the Sumpfbehemoth Mireheart (K81 package 3): a jointed model after the pixel sprites of the template at the
    # resolution of the screen (figures3d/behemoth.py, 23.12.2026), their actions and picture counts.
    "behemoth": {"model": "behemoth", "script": "behemoth.py", "cell": (800, 780), "origin": (400, 540), "vram": True,
                 "actions": ["idle", "walk", "spore_charge", "spore", "slam_charge", "slam", "hurt", "phase", "death"], "dirs": DIRS8},
    # the Zwillingshexen (K81 package 3): spirits of flowing locks after the pixel sprites of the template at the
    # resolution of the screen (figures3d/witch.py, 23.12.2026), their actions and picture counts.
    "astralfire": {"model": "astralfire", "script": "witch.py", "cell": (560, 480), "origin": (280, 420), "vram": True,
                   "actions": ["fly", "fast", "charge", "cast", "hurt", "phase", "death"], "dirs": DIRS8},
    "astralice": {"model": "astralice", "script": "witch.py", "cell": (560, 480), "origin": (280, 420), "vram": True,
                  "actions": ["fly", "fast", "charge", "cast", "hurt", "phase", "death"], "dirs": DIRS8},
    # the Seidenkoenigin (K81 package 3): the painted poses of the temple delivery (K66), already two image pixels per
    # world pixel (at the resolution of the screen): four poses, each followed by its transition to the next; she looks
    # to the right. Her pieces: lower leg, upper leg, cocoon, pearl.
    "silk": {"sprites": {"pose": "silk"}, "dirs": ["right"]},
    "silk_parts": {"sprites": {"piece": "silk_parts"}, "dirs": ["none"]},
    # the Glasheilige, painted the same way; her pieces: the rose window over her head, a long glass feather, a rose flower, a small shard
    "glass": {"sprites": {"pose": "glass"}, "dirs": ["right"]},
    "glass_parts": {"sprites": {"piece": "glass_parts"}, "dirs": ["none"]},
    # the Grabastronom: cut from the 1254 px boards of the court delivery at the resolution of the screen (two image
    # pixels per world pixel, the sizes of the template doubled; the sprites of GameMaker have half of it). His pieces:
    # the broken ring of the sky, a stone moon with a face, a star, a cracked moon.
    "grave": {"court": "grave", "dirs": ["right"]},
    "grave_parts": {"court": "grave", "parts": True, "dirs": ["none"]},
    # the Aschebraut, painted: four poses with their transitions, all eight danced through on her steps; her pieces:
    # the burning lace of her veil, a swirl of flame, a black rose, a drop of flame
    "ash": {"sprites": {"pose": "ash"}, "dirs": ["right"]},
    "ash_parts": {"sprites": {"piece": "ash_parts"}, "dirs": ["none"]},
    # the Maskenprozession: the same way (four pictures of its fluttering mantle). Its pieces: the masks of laurel, of
    # the sun and of weeping, a ribbon.
    "masks": {"court": "masks", "dirs": ["right"]},
    "masks_parts": {"court": "masks", "parts": True, "dirs": ["none"]},
    # the three minibosses: the golem of the forest (golem, 330 px tall) in the palette of each, the thorn
    # keeper with its thorns (tests/tools/bosses/build_minibosses.py), not the small pictures baked from it for GameMaker:
    # at the resolution of the screen, twice their visual height of 116, 130 and 146 world pixels. Three poses: stand,
    # step, both fists raised; they look to the right and are mirrored.
    "sentinel": {"poses": {"pose": "golem"}, "height": 116.0, "ref_height": 330.0, "mini": "sentinel", "dirs": ["right"]},
    "warden": {"poses": {"pose": "golem"}, "height": 130.0, "ref_height": 330.0, "mini": "warden", "dirs": ["right"]},
    "thornkeeper": {"poses": {"pose": "golem"}, "height": 146.0, "ref_height": 330.0, "mini": "thornkeeper", "dirs": ["right"]},
    # the Arkanistin and her fox, painted anew in the same way over the figures of the 13.12. delivery (spr_alt_*):
    # several atlases each, because one with all poses would be larger than a texture may be (FigurePages)
    "arcanist_a": {"painted": True, "dirs": DIRS5, "vram": True},
    "arcanist_b": {"painted": True, "dirs": DIRS5, "vram": True},
    "arcanist_c": {"painted": True, "dirs": DIRS5, "vram": True},
    "arcanist_d": {"painted": True, "dirs": DIRS5, "vram": True},
    "arcanist_e": {"painted": True, "dirs": DIRS5, "vram": True},
    "arcanist_f": {"painted": True, "dirs": DIRS5, "vram": True},
    "fox_a": {"painted": True, "dirs": DIRS5, "vram": True},
    "fox_b": {"painted": True, "dirs": DIRS5, "vram": True},
    # the guardians of the guard places (K81 package 5 part 3): jointed models after Codex' boards at the resolution
    # of the screen (tests/tools/godot/figures3d/guardian.py, rendered by Blender; 23.12.2026), with the actions and
    # picture counts of the pixel sprites of the GameMaker version. Rest and rising only facing down.
    "guardian_wald": {"model": "wald", "actions": ["idle", "awaken", "walk", "attack", "hurt", "death"], "dirs": DIRS8, "vram": True},
    "guardian_schrein": {"model": "schrein", "actions": ["idle", "awaken", "walk", "attack", "hurt", "death"], "dirs": DIRS8, "vram": True},
}

# import settings of an atlas stored compressed in video memory (ACTORS "vram"): BPTC keeps painted pictures whole at
# a quarter of the memory; no mipmaps, as for every figure
VRAM_PARAMS = {"compress/mode": "2", "compress/high_quality": "true", "mipmaps/generate": "false", "detect_3d/compress_to": "0"}

# the whole sunken temple (metres, x east, y north). WORLD_RECT is what is built of it, the play area comes from the ground plan.
WORLD_RECT = (-43.0, -43.0, 43.0, 43.0)




def sprite_frames(name):
    """Size, origin and frames (RGBA images) of a figure kept as finished pictures (art_paths.GODOT_FIGURES)."""
    meta = json.loads((AP.GODOT_FIGURES / "figuren.json").read_text(encoding="utf-8"))[name]
    frames = [Image.open(AP.GODOT_FIGURES / f"{name}_{k}.png").convert("RGBA") for k in range(meta["frames"])]
    return tuple(meta["size"]), tuple(meta["origin"]), frames


def _resized(a, factor):
    """RGBA array at another size: colours weighted by their cover, so no dark seam grows at the edge."""
    f = a.astype(np.float64) / 255.0
    pre = np.dstack([f[..., :3] * f[..., 3:4], f[..., 3:4]])
    w, h = max(1, round(a.shape[1] * factor)), max(1, round(a.shape[0] * factor))
    chans = [np.asarray(Image.fromarray(pre[..., i].astype(np.float32), "F").resize((w, h), Image.LANCZOS)) for i in range(4)]
    al = np.clip(chans[3], 0.0, 1.0)
    rgb = np.dstack(chans[:3]) / np.maximum(al, 1e-4)[..., None]
    out = np.zeros((h, w, 4), np.uint8)
    out[..., :3] = np.clip(rgb * 255.0, 0, 255).round()
    out[..., 3] = np.where(al < 0.02, 0, al * 255.0).round()
    out[out[..., 3] == 0] = 0
    return out


def _bled(a, steps=6):
    """The colours of the rim drawn out into the transparent surround: a filtered picture then shows no dark edge."""
    rgb = a[..., :3].astype(np.float64)
    known = a[..., 3] > 0
    for _ in range(steps):
        acc = np.zeros_like(rgb)
        cnt = np.zeros(known.shape)
        for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            k = np.roll(known, (dy, dx), (0, 1))
            acc += np.roll(rgb, (dy, dx), (0, 1)) * k[..., None]
            cnt += k
        new = ~known & (cnt > 0)
        rgb[new] = acc[new] / cnt[new][:, None]
        known |= new
    out = a.copy()
    out[..., :3] = np.clip(rgb, 0, 255).round()
    return out


def painted_frames(actor):
    """A finished atlas of the image AI (art_paths, SKELETONS_PAINTED, HEROES_PAINTED or ENEMIES_PAINTED): its cells in
    order, with bled edges for the filter."""
    home = next(h for h in (AP.SKELETONS_PAINTED, AP.HEROES_PAINTED, AP.ENEMIES_PAINTED) if (h / f"{actor}.json").exists())
    meta = json.loads((home / f"{actor}.json").read_text(encoding="utf-8"))
    atlas = Image.open(home / f"{actor}.png").convert("RGBA")
    (w, h), cols = meta["cell"], meta["cols"]
    cells = []
    for i in range(max(first + count for first, count in meta["anims"].values())):
        x, y = (i % cols) * w, (i // cols) * h
        cells.append(Image.fromarray(_bled(np.asarray(atlas.crop((x, y, x + w, y + h))).copy()), "RGBA"))
    return cells, meta["anims"], (w, h), tuple(meta["origin"])


def morph_atlas(actor, home, out):
    """The packed pictures of a big figure that moves by its points: every picture has its own place in the atlas."""
    atlas = Image.open(home / f"{actor}.png").convert("RGBA")
    Image.fromarray(_bled(np.asarray(atlas).copy()), "RGBA").save(out / f"{actor}.png")
    shutil.copyfile(home / f"{actor}.json", out / f"{actor}.json")
    _vram_import(out / f"{actor}.png")
    print(f"figures: {actor}: atlas {atlas.size[0]}x{atlas.size[1]}")


def board_frames(board):
    """A creature from its painted board: key -> frames, all on one canvas, and the canvas with its origin. Every pose
    stands on its lowest point with the weight of its body over the origin, as in the pixel import; the standing pose
    is twice the enemy's height in art pixels, so one image pixel is one screen pixel."""
    sys.path.insert(0, str(ROOT / "tests" / "tools" / "enemies"))
    import import_forest_enemies as B  # noqa: E402
    if board == "elite":                                             # one pose, cut out of the wisp's board
        cfg = dict(B.ELITE, order=B.ORDER_DOWN)
        im = np.asarray(Image.open(B.source_dir() / B.BOARDS["wisp"]["file"]).convert("RGBA")).copy()
        x0, y0, x1, y1 = B.ELITE["box"]
        pose = B.tight(B.keyed(im[y0:y1, x0:x1]))
        cells = [[pose] * 8 for _ in range(6)]
    else:
        cfg = B.BOARDS[board]
        cells = B.cut_board(board)
    factor = 2.0 * cfg["height"] / float(np.median([cells[0][c].shape[0] for c in range(8)]))
    poses = [[_resized(cells[r][c], factor) for c in range(8)] for r in range(6)]
    lift = 2 * cfg.get("lift", 0)                                    # a hovering creature floats above its ground
    if cfg.get("hit_file"):                                          # the guard's recoil comes from its own board
        hits = B.cut_row(cfg["hit_file"])
        hf = 2.0 * cfg["height"] / float(np.median([h.shape[0] for h in hits]))
        poses[B.ROWS.index("hit")] = [_resized(h, hf) for h in hits]
    canvas = int(math.ceil((max(max(p.shape[:2]) for row in poses for p in row) + lift) / 8) * 8 + 32)
    org = (canvas // 2, canvas - 12)

    def placed(p):
        h, w = p.shape[:2]
        weight = (p[..., 3] > 0).sum(axis=0)
        cx = float((weight * np.arange(w)).sum() / max(1, weight.sum()))
        x0, y0 = int(round(org[0] - cx)), org[1] - lift - h
        out = np.zeros((canvas, canvas, 4), np.uint8)
        sx, sy, dx, dy = max(0, -x0), max(0, -y0), max(0, x0), max(0, y0)
        w2, h2 = min(w - sx, canvas - dx), min(h - sy, canvas - dy)
        out[dy:dy + h2, dx:dx + w2] = p[sy:sy + h2, sx:sx + w2]
        return Image.fromarray(_bled(out), "RGBA")

    frames = {}
    for action, rows in B.ACTIONS.items():
        for c, d in enumerate(cfg["order"]):
            frames[f"{action}_{d}"] = [placed(poses[B.ROWS.index(rn)][c]) for rn in rows]
    print(f"figures: {board}: board scaled by {factor:.3f}")
    return frames, (canvas, canvas), org


def pose_frames(spec):
    """A boss from its painted poses: action -> frames on one canvas, scaled so one image pixel is one screen pixel
    (twice its visual height in world pixels), a miniboss with the palette and the
    thorns of build_minibosses.py on the full picture, before it is scaled."""
    factor = 2.0 * spec["height"] / spec["ref_height"]
    frames, canvas, origin = {}, None, None
    sys.path.insert(0, str(ROOT / "tests" / "tools" / "bosses"))
    mini = spec.get("mini")
    if mini:
        import build_minibosses as MB  # noqa: E402
    for action, name in spec["poses"].items():
        size, org, pics = sprite_frames(name)
        out = []
        for k, im in enumerate(pics):
            if mini:
                if MB.RULES[mini] is not None:
                    im = MB.recolour(im, MB.RULES[mini])
                if mini == "thornkeeper":
                    im = MB.thorns(im, 7 + k)
            out.append(Image.fromarray(_bled(_resized(np.asarray(im), factor)), "RGBA"))
        frames[action] = out
        if canvas is None:
            canvas = out[0].size
            origin = (round(org[0] * factor), round(org[1] * factor))
    print(f"figures: poses scaled by {factor:.3f}")
    return frames, canvas, origin


# pictures of the 3D worlds (25.12.2026): video memory in good quality, smaller copies for the distance; leaves keep
# their fullness there (Godot 4.8); a relief is data, no colour
WORLD_TEX = {"compress/mode": "2", "compress/high_quality": "true", "compress/normal_map": "2", "roughness/mode": "1",
             "mipmaps/generate": "true", "detect_3d/compress_to": "0"}
CUT_TEX = {**WORLD_TEX, "mipmaps/preserve_alpha_test_coverage": "true", "mipmaps/alpha_test_threshold": "0.4"}


def _vram_import(png, params=None):
    """Sets the import of an atlas (or of a picture of a world) to compressed video memory; Godot keeps these settings when it imports anew."""
    params = params or VRAM_PARAMS
    path = png.with_name(png.name + ".import")
    if not path.exists():
        lines = ["[remap]", "", 'importer="texture"', 'type="CompressedTexture2D"', "", "[params]", ""]
        lines += [f"{k}={v}" for k, v in params.items()]
        path.write_text("\n".join(lines) + "\n", encoding="utf-8")
        return
    text = before = path.read_text(encoding="utf-8")
    for k, v in params.items():
        text, n = re.subn(rf"^{re.escape(k)}=.*$", f"{k}={v}", text, flags=re.M)
        if n == 0:
            text = text.rstrip("\n") + f"\n{k}={v}\n"
    if text != before:                 # a file written anew makes Godot pack its picture again (15 s each)
        path.write_text(text, encoding="utf-8", newline="\n")


def court_frames(key, parts):
    """A figure of the court from its 2x2 board (tests/tools/bosses/import_court.py) at twice the size of the template."""
    sys.path.insert(0, str(ROOT / "tests" / "tools" / "bosses"))
    import import_court as C  # noqa: E402
    height, sizes, _ = C.SIZES[key]
    if parts:
        frames, origin = C.bake(list(C.cells(key + "_parts")), [2 * v for v in sizes])
    else:
        frames, origin = C.bake(list(C.cells(key)), [2 * height] * 4, True)
    pics = [Image.fromarray(a) for a in frames]
    return pics, pics[0].size, origin


BLENDER = Path(os.environ.get("BLENDER_BIN", r"C:\Program Files\Blender Foundation\Blender 5.3\blender.exe"))
MODEL_CELL, MODEL_ORIGIN = (576, 576), (288, 464)


def model_frames(kind, actions, dirs, script_name="guardian.py"):
    """The pictures of a jointed model, rendered fresh by Blender outside the project: {action_dir: [picture]}."""
    out = Path(os.environ["LOCALAPPDATA"]) / "FirstGame-Tests" / "godot" / "figures3d"
    shutil.rmtree(out / kind, ignore_errors=True)
    script = ROOT / "tests" / "tools" / "godot" / "figures3d" / script_name
    subprocess.run([str(BLENDER), "-b", "-P", str(script), "--", str(out), "--kind", kind], check=True, stdout=subprocess.DEVNULL)
    frames = {}
    for action in actions:
        for d in dirs:
            pics = []
            while (out / kind / f"{action}_{d}_{len(pics)}.png").exists():
                pics.append(Image.open(out / kind / f"{action}_{d}_{len(pics)}.png").convert("RGBA"))
            if pics:
                frames[f"{action}_{d}"] = pics
    if not frames:
        raise SystemExit(f"model {kind}: Blender rendered nothing")
    return frames


def import_figures(only=None):
    out = OUT / "figures"
    out.mkdir(parents=True, exist_ok=True)
    for actor, spec in ACTORS.items():
        if only and not any(actor.startswith(o) for o in only):
            continue
        if "morph" in spec:
            morph_atlas(actor, getattr(AP, spec["morph"]), out)
            continue
        cells, anims, cell, origin = [], {}, None, None

        def take(key, name):
            nonlocal cell, origin
            size, org, frames = sprite_frames(name)
            if cell is None:
                cell, origin = size, org
            if size != cell or org != origin:
                raise SystemExit(f"{name}: cell {size} origin {org} differs from {cell} {origin}")
            anims[key] = [len(cells), len(frames)]
            cells.extend(frames)

        if "poses" in spec:
            frames, cell, origin = pose_frames(spec)
            for action, pics in frames.items():
                anims[action] = [len(cells), len(pics)]
                cells.extend(pics)
        if spec.get("painted"):
            cells, anims, cell, origin = painted_frames(actor)
        if "board" in spec:
            frames, cell, origin = board_frames(spec["board"])
            for action in ["idle", "walk", "attack", "hurt", "death"]:
                for d in spec["dirs"]:
                    anims[f"{action}_{d}"] = [len(cells), len(frames[f"{action}_{d}"])]
                    cells.extend(frames[f"{action}_{d}"])
        if "court" in spec:
            pics, cell, origin = court_frames(spec["court"], spec.get("parts", False))
            anims["piece" if spec.get("parts") else "pose"] = [0, len(pics)]
            cells.extend(pics)
        for key, name in spec.get("sprites", {}).items():
            take(key, name)
        if "model" in spec:
            cell, origin = spec.get("cell", MODEL_CELL), spec.get("origin", MODEL_ORIGIN)
            for key, pics in model_frames(spec["model"], spec["actions"], spec["dirs"], spec.get("script", "guardian.py")).items():
                anims[key] = [len(cells), len(pics)]
                cells.extend(pics)
        # every cell is cut to the part of the sheet that any pose of this actor uses (the atlas of the Samurai would
        # otherwise be twice as big); the origin moves with the cut
        box = None
        for im in cells:
            b = im.getchannel("A").getbbox()
            if b:
                box = b if box is None else (min(box[0], b[0]), min(box[1], b[1]), max(box[2], b[2]), max(box[3], b[3]))
        box = (max(0, min(box[0], origin[0] - 1) - 1), max(0, box[1] - 1), min(cell[0], max(box[2], origin[0] + 1) + 1), min(cell[1], max(box[3], origin[1]) + 1))
        cells = [im.crop(box) for im in cells]
        cell = (box[2] - box[0], box[3] - box[1])
        origin = (origin[0] - box[0], origin[1] - box[1])
        cols = max(1, min(len(cells), (8192 if "model" in spec else 4096) // cell[0]))   # no side over 16384
        rows = math.ceil(len(cells) / cols)
        atlas = Image.new("RGBA", (cols * cell[0], rows * cell[1]), (0, 0, 0, 0))
        for i, im in enumerate(cells):
            atlas.paste(im, ((i % cols) * cell[0], (i // cols) * cell[1]))
        atlas.save(out / f"{actor}.png")
        meta = {"cell": list(cell), "origin": list(origin), "cols": cols, "rows": rows, "dirs": spec["dirs"], "anims": anims}
        (out / f"{actor}.json").write_text(json.dumps(meta, indent=1), encoding="utf-8")
        if spec.get("vram"):
            _vram_import(out / f"{actor}.png")
        print(f"figures: {actor}: {len(cells)} cells of {cell[0]}x{cell[1]}, atlas {atlas.size[0]}x{atlas.size[1]}")


def _kit_tools():
    """The table of the kits (ground layers, kind of light of a piece, alpha of a texture): read, not copied."""
    sys.path.insert(0, str(ROOT / "tests" / "tools" / "world3d"))
    import build_kit as BK  # noqa: E402
    return BK


FRESH = set()        # pictures of the world in work that lie in the game already (this run)


def _one_surface_each(src, dst):
    """Copies a model with all faces of a material in one object: Godot makes a surface of every object and material and
    drops what comes after the 256th (25.12.2026: the bridge of the castle lost its roof). Glass keeps its pieces, they
    are sorted one by one."""
    lines = src.read_text(encoding="utf-8").splitlines()
    if "glaswueste" in src.parts or sum(l.startswith("usemtl ") for l in lines) < 2:
        shutil.copyfile(src, dst)
        return
    head, faces, mat, shade = [], {}, "", "s 0"
    for l in lines:
        if l.startswith("usemtl "):
            mat = l
        elif l.startswith("s "):
            shade = l
        elif l.startswith("f "):
            faces.setdefault(mat, {}).setdefault(shade, []).append(l)
        elif not l.startswith(("o ", "g ")):
            head.append(l)
    out = head + [f"o {src.stem}"]
    for m, by_shade in faces.items():
        out += [m] if m else []
        for sh, fs in by_shade.items():
            out += [sh] + fs
    dst.write_text("\n".join(out) + "\n", encoding="utf-8", newline="\n")


def copy_part(src, part, parts_out, tex_out, alpha):
    """Copies OBJ and MTL of a kit part from its folder src; textures go to tex/ and the MTL points there. alpha
    collects how a texture is drawn: "blend" (a decal, flat on the floor), "cut" (leaves, ferns, vines: alpha test)."""
    BK = _kit_tools()
    _one_surface_each(src / f"{part}.obj", parts_out / f"{part}.obj")
    flat = _obj_height(src / f"{part}.obj") < 8.0 / 48.0
    lines = []
    for line in (src / f"{part}.mtl").read_text(encoding="utf-8").splitlines():
        m = re.match(r"\s*(map_\w+)\s+(.+)$", line)
        if m:
            tex = (src / m.group(2).strip()).resolve()
            name = f"{tex.parent.name}__{tex.name}"
            if name not in FRESH:
                FRESH.add(name)
                shutil.copyfile(tex, tex_out / name)
                deep = tex.with_name(tex.name.replace("_farbe", "_relief"))      # tests/tools/world3d/relief.py
                if deep != tex and deep.is_file():
                    shutil.copyfile(deep, tex_out / f"{deep.parent.name}__{deep.name}")
            if m.group(1) == "map_Kd" and BK.has_alpha(tex):
                alpha[name] = "blend" if flat and alpha.get(name) != "cut" else "cut"
            line = f"{m.group(1)} ../tex/{name}"
        lines.append(line)
    (parts_out / f"{part}.mtl").write_text("\n".join(lines) + "\n", encoding="utf-8")


def _obj_height(path):
    """Height of a model in metres (its z, Blender's up), as the kit builder tells a decal from a plant."""
    lo, hi = 1e9, -1e9
    for line in path.read_text(encoding="utf-8", errors="replace").splitlines():
        if line.startswith("v "):
            z = float(line.split()[3])
            lo, hi = min(lo, z), max(hi, z)
    return hi - lo if hi >= lo else 0.0


# the four worlds of the campaign (K81 package 5, level_worlds: Wald, Tempel, Versunkener Tempel, Burg Nebelgrat):
# rect is the area whose parts are built (metres; None: every part, the cliffs and the sea of mist of the castle
# included), light the light of the world (WorldView.LIGHT_PROFILES: the clear afternoon of the Versunkener Tempel, the brighter
# night of the forest and the temple, the day of the castle, w3_light_profile). The ground of a world without slabs comes from the kit builder's table (build_kit.KITS).
WORLDS = {
    "wald": {"rect": None, "light": "forest"},
    "tempel": {"rect": None, "light": "temple"},
    "schrein": {"rect": WORLD_RECT, "light": "lagoon"},
    "nebelgrat": {"rect": None, "light": "ridge"},
    # the desert of the Godot version (24.12.2026): the evening over the golden city
    "goldstadt": {"rect": None, "light": "dusk"},
    # and its desert of glass: a night of thunder
    "glaswueste": {"rect": None, "light": "storm"},
}
WORLD_HALF_M = 2048.0 / 48.0   # the square of the ground maps and of the water grid (85.333 m)
WATER_CELL = 16                # units per cell of the water grid (build_kit.WATER_CELL)
WATER_SOFT = 6.0               # blur of the shown water mask in texels of a 1024 map (about 0.5 m)


def _ground(key, src, out):
    """Materials of a ground without slabs (base first, then up to four layers) and its two maps of cover: the
    layers lie in the order of the kit (map 1 red, green, blue, map 2 red), each mixed over the one before."""
    BK = _kit_tools()
    cfg = (BK.KITS.get(key) or BK.PENDING.get(key, {})).get("ground")
    if not cfg:
        return None
    gdir = out / "ground"
    gdir.mkdir(parents=True, exist_ok=True)
    order = [("bodenkarte.png", "R"), ("bodenkarte.png", "G"), ("bodenkarte.png", "B"), ("bodenkarte_2.png", "R")]
    if [(m, c) for m, c, _ in cfg["layers"]] != order[:len(cfg["layers"])]:
        raise SystemExit(f"{key}: ground layers in an order the shader does not know")
    mats = [cfg["base"]] + [layer[2] for layer in cfg["layers"]]
    for i, m in enumerate(mats):
        tex = (src / m).resolve()
        Image.open(tex).convert("RGB").save(gdir / f"g{i}.png")
        deep = tex.with_name(tex.name.replace("_farbe", "_relief"))
        if deep.is_file():
            shutil.copyfile(deep, gdir / f"g{i}_relief.png")
    for i, name in enumerate(["bodenkarte.png", "bodenkarte_2.png"]):
        if (src / name).is_file():
            Image.open(src / name).convert("RGB").save(gdir / f"map{i}.png")
    g = {"layers": len(cfg["layers"]), "tile_m": 8.0}
    if "shader" in cfg:                        # a ground of its own (StageBuilder.GROUNDS), not a mix of materials
        g["shader"] = cfg["shader"]
    if (src / "leerkarte.png").is_file():      # where the world has no ground (the depth of the golden city): white
        Image.open(src / "leerkarte.png").convert("L").save(gdir / "void.png")
        g["void"] = True
    return g


def _water(src, plan, out):
    """Shallow water of a world with a water map: its mask over the level (white: water), a grid of it for the game
    (one byte per cell of 16 units, 1 where most of the cell is water, build_kit.water_files) and the box it fills.
    The maps are drawn in steps of about half a metre: the mask the water plane shows is blurred by WATER_SOFT texels
    (about 0.5 m), so that its bank is soft and round; the grid of the game keeps the hard map."""
    name = plan.get("wasserkarte")
    if not name or not (src / name).is_file():
        return None
    im = Image.open(src / name).convert("L")
    im.filter(ImageFilter.GaussianBlur(WATER_SOFT * im.size[0] / 1024.0)).save(out / "water_mask.png")
    cols = 4096 // WATER_CELL
    grid = (np.asarray(im.resize((cols, cols), Image.Resampling.BOX)) >= 128).astype(np.uint8)
    a = np.asarray(im) > 8
    ys, xs = np.nonzero(a)
    k = 2.0 * WORLD_HALF_M / a.shape[0]
    box = [round(xs.min() * k - WORLD_HALF_M - 1.0, 2), round(WORLD_HALF_M - (ys.max() + 1) * k - 1.0, 2),
           round((xs.max() + 1) * k - WORLD_HALF_M + 1.0, 2), round(WORLD_HALF_M - ys.min() * k + 1.0, 2)]
    import base64
    return {"cols": cols, "cell": WATER_CELL, "b64": base64.b64encode(grid.tobytes()).decode("ascii"), "box": box}


ALL_PIECES = ("goldstadt", "glaswueste")


def import_world(key="schrein", name="stage"):
    src = AP.WORLD3D_DIRS[key]
    BK = _kit_tools()
    out = OUT / "world" / key
    parts_out, tex_out = out / "parts", out / "tex"
    FRESH.clear()
    parts_out.mkdir(parents=True, exist_ok=True)
    tex_out.mkdir(parents=True, exist_ok=True)
    place = json.loads((src / "platzierung.json").read_text(encoding="utf-8"))
    plan = json.loads((src / "grundriss" / "grundriss.json").read_text(encoding="utf-8"))
    rect = WORLDS[key]["rect"]
    x0, y0, x1, y1 = rect if rect else (-1e9, -1e9, 1e9, 1e9)
    play = plan["begehbar"]["rechteck"]
    parts, lights, used, alpha = [], [], {}, {}

    def take(teil):
        """A kit part once: "<world>/<part>" is the part of another world's kit (the outer gate of the temple in the forest)."""
        part, folder = BK.source(src, teil)
        if part not in used:
            used[part] = json.loads((folder / f"{part}.json").read_text(encoding="utf-8"))
            copy_part(folder, part, parts_out, tex_out, alpha)
        return part

    def lamps(part, x, y, z, rot, sc):
        a = math.radians(rot)
        marks = used[part].get("licht_marker", [])
        # the colour of a part's lights is the kind of the part (build_kit.light_kind: corals blue, blossoms violet
        # though both carry coral markers), its places are those of the markers
        kind = ["licht_feuer", "licht_kerze", "licht_laterne", "licht_koralle", "licht_bluete", "licht_pflanze"][BK.light_kind(part, [m["art"] for m in marks])]
        for mk in marks:
            mx, my, mz = mk["position_m"]
            mx, my, mz = mx * sc[0], my * sc[1], mz * sc[2]
            lights.append({"kind": kind, "flame": mk["art"], "pos": [x + mx * math.cos(a) - my * math.sin(a), y + mx * math.sin(a) + my * math.cos(a), z + mz]})

    for t in place["teile"]:
        x, y, z = t["position_m"]
        if not (x0 <= x <= x1 and y0 <= y <= y1):
            continue
        part = take(t["teil"])
        rot = float(t.get("drehung_z_grad", 0))
        sc = t.get("skalierung", [1, 1, 1])
        shut = None
        if t.get("zustand") == "geschlossen" and "drehpunkt_m" in t:
            # wings of a gate are placed shut; the gates of a run stand open: turn each a quarter about its hinge
            # so that it points into the hall; the shut place is kept for the course of the level (package 5 part 2)
            shut = {"pos": [x, y, z], "rot": rot}
            a0 = math.radians(rot)
            px, py = t["drehpunkt_m"][0], t["drehpunkt_m"][1]
            hx, hy = x + px * math.cos(a0) - py * math.sin(a0), y + px * math.sin(a0) + py * math.cos(a0)
            vx, vy = x - hx, y - hy
            turn = 90.0 if (-vy) * (-hx) + vx * (-hy) > 0 else -90.0
            c, sn = math.cos(math.radians(turn)), math.sin(math.radians(turn))
            x, y = hx + vx * c - vy * sn, hy + vx * sn + vy * c
            rot += turn
        parts.append({"p": part, "pos": [x, y, z], "rot": rot, "scale": sc, "role": t.get("rolle", "")})
        if shut and t.get("grundriss_id"):
            parts[-1]["gate"] = t["grundriss_id"]
            parts[-1]["shut"] = shut
        lamps(part, x, y, z, rot, sc)
    # a part the placement reserves a place for stands closed, its wings at their places in its frame (build_kit:
    # the outer gate of the temple behind the clearing of the forest)
    for r in place.get("reservierte_teile", []):
        q = r.get("vorgesehene_quelle", "").split("/")
        if len(q) < 3 or q[1] != "bausatz":
            continue
        teil = f"{q[0]}/{q[2]}"
        part = take(teil)
        p0 = r["position_m"]
        parts.append({"p": part, "pos": list(p0), "rot": 0.0, "scale": [1, 1, 1], "role": "tor"})
        lamps(part, p0[0], p0[1], p0[2], 0.0, [1, 1, 1])
        for w in used[part].get("fluegel", []):
            wp = take(f"{q[0]}/{w['teil']}")
            wpos = [p0[0] + w["position_m"][0], p0[1] + w["position_m"][1], p0[2] + w["position_m"][2]]
            parts.append({"p": wp, "pos": wpos, "rot": 0.0, "scale": [1, 1, 1], "role": "tor"})
    # what closes a gate of the boss place in the course of the level (Teil 2 of package 5): the part, its place
    closures = []
    for c in place.get("torverschluesse", []):
        closures.append({"gate": c["tor_id"], "p": take(c["teil"]), "pos": c["position_m"], "rot": float(c.get("drehung_z_grad", 0)),
                         "scale": c.get("skalierung", [1, 1, 1])})
    # the pieces of the places of a run (ruin, altar, spring, shrine, camp; build_kit "sites"), which the game stands
    # where each run puts its places (package 5 part 3, run_progress_w3_sites): one light at the middle of the markers
    # of a piece (metres of the piece), and the islands that block feet (build_kit.islands: world units of the piece,
    # x east, y south; its middle stays free, the hero explores the place standing there)
    sites = {}
    for k, teil in sorted((place.get("fundort_teile") or BK.KITS.get(key, {}).get("sites") or {}).items()):
        if k not in BK.SITE_KIND:
            continue
        part = take(teil)
        pname, folder = BK.source(src, teil)
        marks = used[part].get("licht_marker", [])
        light = None
        if marks:
            kind = ["licht_feuer", "licht_kerze", "licht_laterne", "licht_koralle", "licht_bluete", "licht_pflanze"][BK.light_kind(pname, [m["art"] for m in marks])]
            light = {"kind": kind, "pos": [round(sum(m["position_m"][i] for m in marks) / len(marks), 3) for i in range(3)]}
        BK.CO.ORIGIN = 0.0
        conv, _ = BK.CO.convert(folder / f"{pname}.obj")
        sites[BK.SITE_KIND[k]] = {"p": part, "light": light, "islands": BK.islands(conv)}
    # every piece of the kit, for the generated maps of a run (package 5 part 5, w3g_world: they set pieces by name):
    # the parts of the whole placement, and their size, lights and the radius that blocks feet
    # (world units; marks [light kind, flame or -1, x, y, height])
    for t in place["teile"]:
        take(t["teil"])
    if key in ALL_PIECES:         # a world whose generated maps may set every piece of its kit, placed or not
        for d in sorted((src / "bausatz").iterdir()):
            if (d / f"{d.name}.obj").is_file():
                take(d.name)
    for d in sorted((src / "bausatz").iterdir()):      # pieces made for the generated maps alone
        if (d / f"{d.name}.json").is_file() and json.loads((d / f"{d.name}.json").read_text(encoding="utf-8")).get("karte"):
            take(d.name)
    kit = {}
    for part, desc in used.items():
        size = [round(v * 48.0, 1) for v in desc["masse_m"]]
        marks = desc.get("licht_marker", [])
        lk = BK.light_kind(part, [m["art"] for m in marks])
        kit[part] = {"size": size, "solid": round(min(size[0], size[1]) * .4, 1) if desc.get("blockiert") else 0,
                     "marks": [[lk, BK.FLAME.get(m["art"], -1), round(m["position_m"][0] * 48.0, 1), round(-m["position_m"][1] * 48.0, 1),
                                round(m["position_m"][2] * 48.0, 1)] for m in marks]}
    blocks = []
    for e in plan["elemente"]:
        if not e.get("blockiert"):
            continue
        ex, ey = e["mitte"]
        reach = e["radius"] if e["form"] == "kreis" else max(e["masse"]) * 0.5
        if ex + reach < x0 or ex - reach > x1 or ey + reach < y0 or ey - reach > y1:
            continue
        b = {"id": e["id"], "form": e["form"], "mitte": e["mitte"], "hoehe": e.get("hoehe", 1)}
        if e["form"] == "kreis":
            b["radius"] = e["radius"]
        else:
            b["masse"] = e["masse"]
            b["drehung"] = e.get("drehung", 0)
        blocks.append(b)
    hall = plan["bossarena"]
    gates = [g["mitte"] for g in plan["tore"]]
    W = WORLD_HALF_M
    data = {"einheit": "m, x Ost, y Nord, z oben; Spiel: gx = 2048 + x * 48, gy = 2048 - y * 48", "world": key,
            "title": plan.get("titel", key), "light": WORLDS[key]["light"], "rect": list(rect) if rect else [-W, -W, W, W],
            "play": list(play), "gates": gates, "gate_info": plan["tore"],
            "water": plan["wasser"]["tiefe"], "hall": hall["rechteck"], "hall_height": hall["bodenhoehe"],
            "boss": hall["boss"], "miniboss": hall["miniboss"], "start": place["start"], "parts": parts, "lights": lights, "blocks": blocks,
            "closures": closures, "sites": sites, "alpha": alpha, "kit": kit,
            "holes": [h["rechteck"] for h in place.get("bodenoeffnungen", [])],
            "rooms": [r["rechteck"] for r in plan.get("raeume", [])],
            "spawns": [z["rechteck"] for z in plan.get("spawnzonen", [])],
            "places": [{"id": p["id"], "name": p.get("name", ""), "mitte": p["mitte"], "radius": p.get("radius", 0)} for p in plan.get("plaetze", [])],
            "ways": [{"id": w["id"], "breite": w["breite"], "punkte": w["punkte"]} for w in plan.get("wege", [])]}
    # where the water lies: everything outside the hall (the sunken temple), the cells of its map (forest and temple:
    # a brook, a basin), nowhere (the castle)
    if plan["wasser"]["tiefe"] > 0.0:
        wet = _water(src, place, out)
        data["wet"] = wet if wet else "all"
    ab = place.get("abstieg")
    if ab and ab.get("wasser_rechteck_m"):
        data["deep"] = list(ab["wasser_rechteck_m"]) + [ab["wasser_z_m"]]   # water at the foot of the descent, below the floor
    ground = _ground(key, src, out)
    cliff = BK.KITS.get(key, {}).get("cliff")          # rock where the ground of a generated map falls steeply
    if cliff:
        Image.open(src / cliff).convert("RGB").save(out / "ground" / "cliff.png", optimize=True)
        deep = src / cliff.replace("_farbe", "_relief")
        if deep.is_file():
            shutil.copyfile(deep, out / "ground" / "cliff_relief.png")
    if ground:
        data["ground"] = ground
    (out / f"{name}.json").write_text(json.dumps(data), encoding="utf-8")
    for png in list(tex_out.glob("*.png")) + list((out / "ground").glob("g?*.png")) + list((out / "ground").glob("cliff*.png")):
        _vram_import(png, CUT_TEX if alpha.get(png.name) == "cut" else WORLD_TEX)
    print(f"world: {key}: {len(parts)} placements of {len(used)} parts, {len(lights)} lights, {len(blocks)} blocks, "
          f"{len(closures)} closures, {len(sites)} site pieces, {len(kit)} kit pieces, ground {'yes' if ground else 'no'}, water {'map' if isinstance(data.get('wet'), dict) else data.get('wet', 'none')}")


def import_chor():
    """Der Chor (user 24.12.2026), painted and packed by tests/tools/bildki/chor.py: heads and the light of their eyes in
    one grid, the robe in two layers, the strip of the necks, and chor.json with their measures."""
    home, out = AP.CHOR_PAINTED, OUT / "figures"
    out.mkdir(parents=True, exist_ok=True)
    for name in ("chor_head", "chor_glow", "chor_robe", "chor_robe_front", "chor_neck"):
        a = np.asarray(Image.open(home / f"{name}.png").convert("RGBA")).copy()
        Image.fromarray(a if name == "chor_glow" else _bled(a), "RGBA").save(out / f"{name}.png")
        print(f"chor: {name} {a.shape[1]}x{a.shape[0]}")
    for name in ("chor_head", "chor_glow", "chor"):
        shutil.copyfile(home / f"{name}.json", out / f"{name}.json")
    for name in ("chor_head", "chor_glow"):
        _vram_import(out / f"{name}.png")


if __name__ == "__main__":
    what = sys.argv[1:] or ["figures", "world", "chor"]
    if "chor" in what:
        import_chor()
    if "figures" in what:
        import_figures()
    for w in what:
        if w.startswith("figures="):          # only some actors: figures=arcanist,fox (every actor whose name begins so)
            import_figures(w.split("=", 1)[1].split(","))
    if "world" in what:
        for key in WORLDS:
            import_world(key)
    for w in what:
        if w.startswith("world="):            # only some worlds: world=wald,nebelgrat
            for key in w.split("=", 1)[1].split(","):
                import_world(key)
