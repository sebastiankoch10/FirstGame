"""Takes over figures, world parts and sounds of the GameMaker project into the Godot version (K81).

    python tests/tools/godot/import_assets.py [figures] [world] [sfx] [music] [ui] [hydra]     (no argument: all six)
    python tests/tools/godot/import_assets.py figures=arcanist,fox                     (only these figures)
    python tests/tools/godot/import_assets.py world=wald,nebelgrat                     (only these worlds)

Sources are the finished GameMaker resources (sprites/, sounds/, datafiles/fonts) and the world sources of the four
worlds of the campaign (FirstGame_ArtPack/world3d/<world>, art_paths.WORLD3D_DIRS); the hydra comes from the renders of its Blender model (build_hydra.py, run
with Blender when its renders are missing). Nothing is copied by hand; the output under godot/assets/ is generated.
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
    "samurai": {
        "prefix": "spr_fg_samurai_",
        "actions": ["idle", "walk", "run", "hit1", "hit2", "hit3", "hit4", "hit6", "hit7", "hit8", "hit9", "dodge", "hurt", "death",
                    "jump", "fall", "dive", "slide", "landing"],
        "dirs": DIRS5,
    },
    # the skeletons, cut from their painted boards at the resolution of the screen (user 21.12.2026: "mach die einfach
    # auch hd bildschirmaufloesend"): one image pixel is one screen pixel, like the Laubpavian. One pose per action
    # and facing as on the boards (tests/tools/enemies/import_forest_enemies.py reads the same boards for GameMaker).
    "skeleton_warrior": {"board": "warrior", "dirs": DIRS8},
    "skeleton_scout": {"board": "scout", "dirs": DIRS8},
    "skeleton_guard": {"board": "guard", "dirs": DIRS8},
    # the other creatures of the forest in the late levels (Codex' boards of 29.11.2026, cut like the skeletons); the
    # great wisp is one pose for every facing
    "forest_fairy": {"board": "fairy", "dirs": DIRS8},
    "forest_snake": {"board": "snake", "dirs": DIRS8},
    "forest_wisp": {"board": "wisp", "dirs": DIRS8},
    "forest_wisp_great": {"board": "elite", "dirs": DIRS8},
    # the painted Laubpavian, the horde of the sunken temple: eight pictures per pose, one image pixel is one screen pixel
    "baboon": {"prefix": "spr_probe_baboon_", "actions": ["idle", "walk", "attack", "hurt", "death"], "dirs": DIRS5},
    # the dragon Aschenfluegel (K81 package 3): its painted 512 px poses of the GameMaker version, green as there
    # (recolor_dragon.py), at the resolution of the screen: its visual height of 300 world pixels is 600 image pixels.
    # The poses look to the right; the picture mirrors them when it looks left (as dragon_draw does).
    "dragon": {"poses": {"idle": "spr_fg_dragonboss_idle", "walk": "spr_fg_dragonboss_walk", "breath": "spr_fg_dragonboss_breath",
                         "breath_up": "spr_fg_dragonboss_breath_up", "breath_down": "spr_fg_dragonboss_breath_down",
                         "charge": "spr_fg_dragonboss_charge", "death": "spr_fg_dragonboss_death", "hurt": "spr_fg_dragonboss_hurt",
                         "phase": "spr_fg_dragonboss_phase", "stomp": "spr_fg_dragonboss_stomp", "leap": "spr_fg_dragonextra_leap",
                         "wingbeat": "spr_fg_dragonextra_wingbeat", "channel": "spr_fg_dragonextra_channel",
                         "summon": "spr_fg_dragonextra_summon"},
               "height": 300.0, "ref_height": 430.0, "recolor": True, "dirs": ["right"]},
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
    "silk": {"sprites": {"pose": "spr_probe_court_silk"}, "dirs": ["right"]},
    "silk_parts": {"sprites": {"piece": "spr_probe_court_silk_parts"}, "dirs": ["none"]},
    # the Glasheilige, painted the same way; her pieces: the rose window over her head, a long glass feather, a rose flower, a small shard
    "glass": {"sprites": {"pose": "spr_probe_court_glass"}, "dirs": ["right"]},
    "glass_parts": {"sprites": {"piece": "spr_probe_court_glass_parts"}, "dirs": ["none"]},
    # the Grabastronom: cut from the 1254 px boards of the court delivery at the resolution of the screen (two image
    # pixels per world pixel, the sizes of the template doubled; the sprites of GameMaker have half of it). His pieces:
    # the broken ring of the sky, a stone moon with a face, a star, a cracked moon.
    "grave": {"court": "grave", "dirs": ["right"]},
    "grave_parts": {"court": "grave", "parts": True, "dirs": ["none"]},
    # the Aschebraut, painted: four poses with their transitions, all eight danced through on her steps; her pieces:
    # the burning lace of her veil, a swirl of flame, a black rose, a drop of flame
    "ash": {"sprites": {"pose": "spr_probe_court_ash"}, "dirs": ["right"]},
    "ash_parts": {"sprites": {"piece": "spr_probe_court_ash_parts"}, "dirs": ["none"]},
    # the Maskenprozession: the same way (four pictures of its fluttering mantle). Its pieces: the masks of laurel, of
    # the sun and of weeping, a ribbon.
    "masks": {"court": "masks", "dirs": ["right"]},
    "masks_parts": {"court": "masks", "parts": True, "dirs": ["none"]},
    # the three minibosses: the golem of the forest (spr_fg_boss_golem, 330 px tall) in the palette of each, the thorn
    # keeper with its thorns (tests/tools/bosses/build_minibosses.py), not the small pictures baked from it for GameMaker:
    # at the resolution of the screen, twice their visual height of 116, 130 and 146 world pixels. Three poses: stand,
    # step, both fists raised; they look to the right and are mirrored.
    "sentinel": {"poses": {"pose": "spr_fg_boss_golem"}, "height": 116.0, "ref_height": 330.0, "mini": "sentinel", "dirs": ["right"]},
    "warden": {"poses": {"pose": "spr_fg_boss_golem"}, "height": 130.0, "ref_height": 330.0, "mini": "warden", "dirs": ["right"]},
    "thornkeeper": {"poses": {"pose": "spr_fg_boss_golem"}, "height": 146.0, "ref_height": 330.0, "mini": "thornkeeper", "dirs": ["right"]},
    # the Arkanistin (K81 package 4): the painted figure "Sternengaertnerin" of the 13.12. delivery (spr_alt_arcanist_*,
    # tests/tools/art/import_alternates.py), already at the resolution of the screen (one image pixel is half a world
    # pixel). Her 19 actions of eight pictures in five directions do not fit one atlas: six pages, each cut to the poses
    # on it (godot/scripts/view/figure_pages.gd joins them), stored compressed in video memory (BPTC, "vram"); walk and
    # turn are not taken over (the Godot hero runs or stands, like the Samurai).
    "arcanist_a": {"prefix": "spr_alt_arcanist_", "actions": ["idle", "run", "hurt", "landing"], "dirs": DIRS5, "vram": True},
    "arcanist_b": {"prefix": "spr_alt_arcanist_", "actions": ["jump", "fall", "dodge"], "dirs": DIRS5, "vram": True},
    "arcanist_c": {"prefix": "spr_alt_arcanist_", "actions": ["dive", "slide", "death"], "dirs": DIRS5, "vram": True},
    "arcanist_d": {"prefix": "spr_alt_arcanist_", "actions": ["hit1", "hit2", "hit3"], "dirs": DIRS5, "vram": True},
    "arcanist_e": {"prefix": "spr_alt_arcanist_", "actions": ["hit4", "hit5", "hit6"], "dirs": DIRS5, "vram": True},
    "arcanist_f": {"prefix": "spr_alt_arcanist_", "actions": ["hit7", "hit8", "hit9"], "dirs": DIRS5, "vram": True},
    # her fox of the same delivery (spr_alt_fox_*): stands, runs, sits, flinches and has its own pose for each of her
    # nine hits (fox_alt_pose); its leap and gesture of the older fox are not used by the new one
    "fox_a": {"prefix": "spr_alt_fox_", "actions": ["idle", "run", "sit", "hurt"], "dirs": DIRS5, "vram": True},
    "fox_b": {"prefix": "spr_alt_fox_", "actions": [f"hit{k}" for k in range(1, 10)], "dirs": DIRS5, "vram": True},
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

SFX_SLOTS = ["w_heavy_swing", "w_heavy_hit", "w_heavy_ring", "f_geschoss", "e_fire_cast", "e_fire_big", "e_fire_hit",
             "f_schritt", "player_hit", "enemy_death", "level_up", "life_lost", "pickup", "game_over", "game_start",
             "heavy_counter", "heavy_slam", "heavy_warn", "k_elite", "k_kill", "roll_ready", "spell_select", "spell_upgrade",
             "ui_click", "ui_hover", "ui_back", "e_dark_cast", "e_dark_hit", "e_ice_cast", "e_ice_hit", "e_earth_big",
             "e_wind_cast", "heartbeat",
             # package 2: lightning, ice, the forms Nova and Schild, the companion
             "e_bolt_cast", "e_bolt_hit", "e_bolt_big", "e_ice_big", "f_nova", "f_schild", "b_moth",
             # the rest of package 2: every element with cast, hit and big step, every form, the creatures, healing
             "e_steel_cast", "e_steel_hit", "e_steel_big", "e_wind_hit", "e_wind_big", "e_earth_cast", "e_earth_hit",
             "e_light_cast", "e_light_hit", "e_light_big", "e_dark_big", "f_faecher", "f_strahl", "f_regen", "f_flaeche",
             "f_wirbel", "f_welle", "f_beschwoerung", "b_cat", "b_dog", "b_falcon", "b_golem", "b_raven", "b_wolf", "b_worm",
             "heal_cast", "chest_open",
             # package 3: the bosses
             "dragon_roar", "dragon_fire", "dragon_wing", "boss_spawn", "boss_phase", "boss_defeated",
             "hydra_water", "hydra_bubble", "hydra_geyser", "hydra_hiss", "hydra_roar",
             "swamp_spit", "swamp_mud", "swamp_roots", "swamp_spores", "swamp_roar", "swamp_breath",
             # the cues of the court bosses (court_roster)
             "w_bow_shot", "w_sword_swing", "w_arrow_hit", "w_crossbow",
             # package 4: the Arkanistin's staff (fg_sfx mage_*: bolt, nova, hit)
             "w_mage_bolt", "w_mage_nova", "w_mage_hit"]

GODOT_SLOTS = ["x_fuse"]

# pieces of the K75 interface kit (sprites/spr_uk_*) and the ability icons the HUD shows; every frame becomes a PNG
UI_SPRITES = {"plate": "spr_uk_plate", "slot": "spr_uk_slot", "rank": "spr_uk_rank", "medal": "spr_uk_medal",
              "charge": "spr_uk_charge", "globe": "spr_uk_globe", "heart": "spr_uk_heart", "divider": "spr_uk_divider",
              "elem": "spr_uk_elem", "fill": "spr_uk_fill", "phial": "spr_uk_phial", "motes": "spr_uk_motes",
              "bosscap": "spr_uk_bosscap",
              # the floating sign over a resting guardian (six pictures of 48 px, guardian_sign_draw)
              "guardian_sign_wald": "spr_ui_guardian_sign_wald", "guardian_sign_schrein": "spr_ui_guardian_sign_schrein",
              # the minimap in its stone frame and the marks of the maps (hud_minimap, map_markers, world_map_icon)
              "mapframe": "spr_uk_mapframe", "marker": "spr_ui_marker", "marker_mini": "spr_ui_marker_mini",
              "marker_set": "spr_ui_marker_set", "guardian_map16_wald": "spr_ui_guardian_map16_wald",
              "guardian_map16_schrein": "spr_ui_guardian_map16_schrein", "guardian_map12_wald": "spr_ui_guardian_map12_wald",
              "guardian_map12_schrein": "spr_ui_guardian_map12_schrein"}


def load_yy(path):
    text = path.read_text(encoding="utf-8")
    return json.loads(re.sub(r",(\s*[}\]])", r"\1", text))


def sprite_frames(name):
    """Size, origin and frames (RGBA images) of a GameMaker sprite."""
    folder = ROOT / "sprites" / name
    yy = load_yy(folder / f"{name}.yy")
    frames = [Image.open(folder / f"{fr['name']}.png").convert("RGBA") for fr in yy["frames"]]
    return (yy["width"], yy["height"]), (yy["sequence"]["xorigin"], yy["sequence"]["yorigin"]), frames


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


def board_frames(board):
    """A skeleton from its painted board: key -> frames, all on one canvas, and the canvas with its origin. Every pose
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
    (twice its visual height in world pixels), coloured as in the GameMaker version (a miniboss: the palette and the
    thorns of build_minibosses.py on the full picture, before it is scaled)."""
    factor = 2.0 * spec["height"] / spec["ref_height"]
    frames, canvas, origin = {}, None, None
    sys.path.insert(0, str(ROOT / "tests" / "tools" / "bosses"))
    if spec.get("recolor"):
        import recolor_dragon as R  # noqa: E402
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
            a = np.asarray(im)
            if spec.get("recolor"):
                a = R.recolor_rgba(a)
            out.append(Image.fromarray(_bled(_resized(a, factor)), "RGBA"))
        frames[action] = out
        if canvas is None:
            canvas = out[0].size
            origin = (round(org[0] * factor), round(org[1] * factor))
    print(f"figures: poses scaled by {factor:.3f}")
    return frames, canvas, origin


def _vram_import(png):
    """Sets the import of an atlas to compressed video memory; Godot keeps these settings when it imports anew."""
    path = png.with_name(png.name + ".import")
    if not path.exists():
        lines = ["[remap]", "", 'importer="texture"', 'type="CompressedTexture2D"', "", "[params]", ""]
        lines += [f"{k}={v}" for k, v in VRAM_PARAMS.items()]
        path.write_text("\n".join(lines) + "\n", encoding="utf-8")
        return
    text = path.read_text(encoding="utf-8")
    for k, v in VRAM_PARAMS.items():
        text, n = re.subn(rf"^{re.escape(k)}=.*$", f"{k}={v}", text, flags=re.M)
        if n == 0:
            text = text.rstrip("\n") + f"\n{k}={v}\n"
    path.write_text(text, encoding="utf-8")


def import_samurai_styles():
    """K84: the trial styles of the Samurai (Codex): their pages as delivered, pictures kept lossless (no mipmaps, and
    not turned into video memory by a use in 3D)."""
    for style in ("arcade", "diorama"):
        for page in "abcde":
            stem = f"samurai_{style}_{page}"
            for ext in (".png", ".json"):
                shutil.copyfile(AP.SAMURAI_STYLES / style / (stem + ext), OUT / "figures" / (stem + ext))
            path = OUT / "figures" / (stem + ".png.import")
            if not path.exists():
                path.write_text('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\n'
                                'compress/mode=0\nmipmaps/generate=false\ndetect_3d/compress_to=0\nprocess/size_limit=0\n',
                                encoding="utf-8")
    print("samurai styles: 10 pages")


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
        for action in (spec.get("actions", []) if "model" not in spec else []):
            for d in spec["dirs"]:
                name = f"{spec['prefix']}{action}_{d}"
                if (ROOT / "sprites" / name).exists():
                    take(f"{action}_{d}", name)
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


def import_creatures():
    """The small creatures of the forms Begleiter and Beschwoerung (tests/tools/art/wesen/figs.py): one atlas, every
    creature in the colours of its element, its feet on the origin of the cell."""
    sys.path.insert(0, str(ROOT / "tests" / "tools" / "art" / "wesen"))
    import figs as F  # noqa: E402
    ink = (20, 20, 28, 255)
    w = max(max(F.ORIGIN[n], f.w - F.ORIGIN[n]) for n, (_, frames) in F.FIGS.items() for f in frames) * 2 + 2
    h = max(f.h for _, frames in F.FIGS.values() for f in frames) + 1
    cells, anims = [], {}
    for name, (el, frames) in F.FIGS.items():
        ramp = F.RAMPS[el]
        anims[name] = [len(cells), len(frames)]
        for f in frames:
            im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
            px = im.load()
            x0, y0 = w // 2 - F.ORIGIN[name], h - f.h
            for y, row in enumerate(f.rows()):
                for x, ch in enumerate(row):
                    if ch != ".":
                        px[x0 + x, y0 + y] = ink if ch == "e" else ((255, 255, 255, 255) if ch == "w" else ramp[int(ch)] + (255,))
            cells.append(im)
    cols = 8
    rows = math.ceil(len(cells) / cols)
    atlas = Image.new("RGBA", (cols * w, rows * h), (0, 0, 0, 0))
    for i, im in enumerate(cells):
        atlas.paste(im, ((i % cols) * w, (i // cols) * h))
    out = OUT / "figures"
    atlas.save(out / "wesen.png")
    meta = {"cell": [w, h], "origin": [w // 2, h], "cols": cols, "rows": rows, "dirs": [], "anims": anims}
    (out / "wesen.json").write_text(json.dumps(meta, indent=1), encoding="utf-8")
    print(f"figures: wesen: {len(cells)} cells of {w}x{h}, atlas {atlas.size[0]}x{atlas.size[1]}")


def _kit_tools():
    """The kit builder of the GameMaker version (ground layers, kind of light of a piece, alpha of a texture): read, not copied."""
    sys.path.insert(0, str(ROOT / "tests" / "tools" / "world3d"))
    import build_kit as BK  # noqa: E402
    return BK


def copy_part(src, part, parts_out, tex_out, alpha):
    """Copies OBJ and MTL of a kit part from its folder src; textures go to tex/ and the MTL points there. alpha
    collects how a texture is drawn: "blend" (a decal, flat on the floor), "cut" (leaves, ferns, vines: alpha test)."""
    BK = _kit_tools()
    shutil.copyfile(src / f"{part}.obj", parts_out / f"{part}.obj")
    flat = _obj_height(src / f"{part}.obj") < 8.0 / 48.0
    lines = []
    for line in (src / f"{part}.mtl").read_text(encoding="utf-8").splitlines():
        m = re.match(r"\s*(map_\w+)\s+(.+)$", line)
        if m:
            tex = (src / m.group(2).strip()).resolve()
            name = f"{tex.parent.name}__{tex.name}"
            if not (tex_out / name).exists():
                shutil.copyfile(tex, tex_out / name)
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
# included), light the light of the world (WorldView.LIGHT_PROFILES: the night of the Versunkener Tempel, the brighter
# night of the forest and the temple, the day of the castle, w3_light_profile). The ground of a world without slabs comes from the kit builder's table (build_kit.KITS).
WORLDS = {
    "wald": {"rect": None, "light": "forest"},
    "tempel": {"rect": None, "light": "temple"},
    "schrein": {"rect": WORLD_RECT, "light": "night"},
    "nebelgrat": {"rect": None, "light": "day"},
}
WORLD_HALF_M = 2048.0 / 48.0   # the square of the ground maps and of the water grid (85.333 m)
WATER_CELL = 16                # units per cell of the water grid (build_kit.WATER_CELL)
WATER_SOFT = 6.0               # blur of the shown water mask in texels of a 1024 map (about 0.5 m)


def _ground(key, src, out):
    """Materials of a ground without slabs (base first, then up to four layers) and its two maps of cover: the
    layers lie in the order of the GameMaker kit (map 1 red, green, blue, map 2 red), each mixed over the one before."""
    cfg = _kit_tools().KITS.get(key, {}).get("ground")
    if not cfg:
        return None
    gdir = out / "ground"
    gdir.mkdir(parents=True, exist_ok=True)
    order = [("bodenkarte.png", "R"), ("bodenkarte.png", "G"), ("bodenkarte.png", "B"), ("bodenkarte_2.png", "R")]
    if [(m, c) for m, c, _ in cfg["layers"]] != order[:len(cfg["layers"])]:
        raise SystemExit(f"{key}: ground layers in an order the shader does not know")
    mats = [cfg["base"]] + [layer[2] for layer in cfg["layers"]]
    for i, m in enumerate(mats):
        Image.open((src / m).resolve()).convert("RGB").save(gdir / f"g{i}.png")
    for i, name in enumerate(["bodenkarte.png", "bodenkarte_2.png"]):
        if (src / name).is_file():
            Image.open(src / name).convert("RGB").save(gdir / f"map{i}.png")
    return {"layers": len(cfg["layers"]), "tile_m": 8.0}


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


def import_world(key="schrein", name="stage"):
    src = AP.WORLD3D_DIRS[key]
    BK = _kit_tools()
    out = OUT / "world" / key
    parts_out, tex_out = out / "parts", out / "tex"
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
    # the parts of the whole placement, and their size, lights and the radius that blocks feet as the GameMaker kit
    # gives them (datafiles/world3d/<key>/kit.json, world units; marks [light kind, flame or -1, x, y, height])
    for t in place["teile"]:
        take(t["teil"])
    gm_kit = json.loads((ROOT / "datafiles" / "world3d" / key / "kit.json").read_text(encoding="utf-8"))
    kit = {pc["name"]: {"size": pc["size"], "solid": pc["solid"], "marks": pc["marks"]} for pc in gm_kit["pieces"] if pc["name"] in used}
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
    if ground:
        data["ground"] = ground
    (out / f"{name}.json").write_text(json.dumps(data), encoding="utf-8")
    print(f"world: {key}: {len(parts)} placements of {len(used)} parts, {len(lights)} lights, {len(blocks)} blocks, "
          f"{len(closures)} closures, {len(sites)} site pieces, {len(kit)} kit pieces, ground {'yes' if ground else 'no'}, water {'map' if isinstance(data.get('wet'), dict) else data.get('wet', 'none')}")


def import_sfx():
    out = OUT / "sfx"
    out.mkdir(parents=True, exist_ok=True)
    table = {}
    for slot in SFX_SLOTS:
        files = []
        for n in range(1, 5):
            name = f"sfx_rec_{slot}_{n}"
            src = ROOT / "sounds" / name / f"{name}.wav"
            if src.exists():
                shutil.copyfile(src, out / f"{slot}_{n}.wav")
                files.append(f"{slot}_{n}.wav")
        table[slot] = files
    for slot in GODOT_SLOTS:   # built by Audio/Sources/build_godot_sfx.py, not taken over from GameMaker
        table[slot] = sorted(q.name for q in out.glob(f"{slot}_*.wav"))
    (out / "slots.json").write_text(json.dumps(table, indent=1), encoding="utf-8")
    print("sfx:", ", ".join(f"{k} {len(v)}" for k, v in table.items()))


MUSIC = ["title", "wald", "tempel", "schrein", "nebelgrat", "boss_a", "boss_b", "endboss"]


def import_music():
    """The eight pieces of the K74 music (sounds/mus_fg_<key>, Kevin MacLeod, CC BY 4.0) as godot/assets/music/<key>.ogg."""
    out = OUT / "music"
    out.mkdir(parents=True, exist_ok=True)
    done = []
    for key in MUSIC:
        src = ROOT / "sounds" / f"mus_fg_{key}" / f"mus_fg_{key}.ogg"
        if src.exists():
            shutil.copyfile(src, out / f"{key}.ogg")
            done.append(key)
    print(f"music: {len(done)} of {len(MUSIC)} pieces" + ("" if len(done) == len(MUSIC) else " (missing: " + ", ".join(k for k in MUSIC if k not in done) + ")"))


def import_ui():
    """Pieces of the interface kit, ability icons and the fonts of the K75 interface."""
    out = OUT / "ui"
    out.mkdir(parents=True, exist_ok=True)
    n = 0
    for key, name in UI_SPRITES.items():
        _, _, frames = sprite_frames(name)
        for i, im in enumerate(frames):
            im.save(out / (f"{key}.png" if len(frames) == 1 else f"{key}_{i}.png"))
            n += 1
    # the symbols of abilities, talents and equipment are drawn by tests/tools/godot/icons/build_icons.py
    # the signs of the buffs (spr_buff_glyph, K78): 0 Gift, 1 Wurzeln, 2 Verlangsamt, 3 Brennen, 4 Markierung
    _, _, frames = sprite_frames("spr_buff_glyph")
    for i, im in enumerate(frames):
        im.save(out / f"buff_glyph_{i}.png")
        n += 1
    fonts = OUT / "fonts"
    fonts.mkdir(parents=True, exist_ok=True)
    f = 0
    for src in sorted((ROOT / "datafiles" / "fonts").iterdir()):
        if src.suffix.lower() in (".ttf", ".otf", ".txt"):
            shutil.copyfile(src, fonts / src.name)
            f += 1
    print(f"ui: {n} pictures, {f} font files")


def _majority2(rgba):
    """2 x 2 blocks of a render -> one image pixel: opaque if at least two of the four are, its colour the most common
    opaque colour of the block (no mixed colours: the bands of the toon light stay hard)."""
    h, w = rgba.shape[0] // 2, rgba.shape[1] // 2
    b = rgba[:h * 2, :w * 2].reshape(h, 2, w, 2, 4).transpose(0, 2, 1, 3, 4).reshape(h, w, 4, 4)
    op = b[:, :, :, 3] > 127
    key = (b[:, :, :, 0].astype(np.int64) << 16) | (b[:, :, :, 1].astype(np.int64) << 8) | b[:, :, :, 2]
    key = np.where(op, key, -1)
    count = ((key[:, :, :, None] == key[:, :, None, :]) & op[:, :, None, :]).sum(axis=3)
    count = np.where(op, count, -1)
    pick = np.take_along_axis(b, count.argmax(axis=2)[:, :, None, None].repeat(4, axis=3), axis=2)[:, :, 0]
    out = np.zeros((h, w, 4), np.uint8)
    keep = op.sum(axis=2) >= 2
    out[keep, :3] = pick[keep, :3]
    out[keep, 3] = 255
    return out


def import_hydra():
    """The hydra (K81 package 3) from the toon renders of its own Blender model (tests/tools/bosses/build_hydra.py, as
    for GameMaker) at the resolution of the screen: the renders at four times the art pixels are halved instead of
    quartered, so one image pixel is one screen pixel (user 21.12.2026: every figure in the pixel look of the new
    skeletons, no coarse pixel art). Hard bands, the shared palette of the design, a dark edge of one image pixel. Three
    atlases (body, heads, glow of eyes and throat) and hydra.json with the light and colours of the neck tubes."""
    sys.path.insert(0, str(ROOT / "tests" / "tools" / "bosses"))
    import build_hydra as BH  # noqa: E402
    if not (BH.WORK / "renders.json").is_file() or not list(BH.WORK.glob("head_open_31.png")):
        BH.run_render()
    meta = json.loads((BH.WORK / "renders.json").read_text(encoding="utf-8"))
    steps = BH.HEAD_STEPS
    groups = {"hydra_body": [f"body_{p}_{k}" for p, n in (("idle", 4), ("dive", 6), ("death", 6)) for k in range(n)],
              "hydra_head": [f"head_{t}_{i:02d}" for t in ("closed", "open") for i in range(steps)],
              "hydra_glow": [f"glow_{t}_{i:02d}" for t in ("closed", "open") for i in range(steps)]}
    red = {n: _majority2(np.asarray(Image.open(BH.WORK / f"{n}.png").convert("RGBA"))) for g in groups.values() for n in g}
    colour = [n for n in red if not n.startswith("glow_")]
    sample = np.concatenate([red[n][red[n][:, :, 3] > 0][:, :3] for n in colour])
    uniq = np.unique(sample, axis=0)
    if len(uniq) <= BH.PALETTE_SIZE:
        pal = uniq
    else:
        q = Image.fromarray(sample.reshape(-1, 1, 3)).quantize(BH.PALETTE_SIZE, method=Image.Quantize.MEDIANCUT)
        pal = np.array(q.getpalette()[:BH.PALETTE_SIZE * 3], np.uint8).reshape(-1, 3)
    ink = np.array(BH.hex_rgb(BH.INK), np.uint8)
    for n, a in red.items():
        op = a[:, :, 3] > 0
        if n.startswith("glow_"):
            a[op, :3] = 255
        elif op.any():
            px = a[op][:, :3].astype(np.int32)
            best = np.zeros(len(px), np.int64)
            for s in range(0, len(px), 200000):
                d = ((px[s:s + 200000, None, :] - pal[None, :, :].astype(np.int32)) ** 2).sum(axis=2)
                best[s:s + 200000] = d.argmin(axis=1)
            a[op, :3] = pal[best]
            BH.outline(a, ink)
        red[n] = BH.drop_specks(a)
    out = OUT / "figures"
    out.mkdir(parents=True, exist_ok=True)
    origins = {"hydra_body": meta["body"]["idle"][0]["origin"], "hydra_head": meta["head"]["closed"][0]["origin"]}
    origins["hydra_glow"] = origins["hydra_head"]
    anims = {"hydra_body": {"idle": [0, 4], "dive": [4, 6], "death": [10, 6]},
             "hydra_head": {"closed": [0, steps], "open": [steps, steps]}}
    anims["hydra_glow"] = anims["hydra_head"]
    box = {}
    for g, names in groups.items():                  # heads and glow share one cell, so a glow sits on its head
        key = "hydra_head" if g == "hydra_glow" else g
        for n in names:
            b = Image.fromarray(red[n]).getchannel("A").getbbox()
            if b:
                o = box.get(key)
                box[key] = b if o is None else (min(o[0], b[0]), min(o[1], b[1]), max(o[2], b[2]), max(o[3], b[3]))
    for g, names in groups.items():
        bx = box["hydra_head" if g == "hydra_glow" else g]
        org = (origins[g][0] * 2.0, origins[g][1] * 2.0)
        bx = (max(0, min(bx[0], int(org[0]) - 1) - 1), max(0, min(bx[1], int(org[1]) - 1) - 1), max(bx[2], int(org[0]) + 2) + 1, max(bx[3], int(org[1]) + 2) + 1)
        cells = [Image.fromarray(red[n]).crop(bx) for n in names]
        cell = (bx[2] - bx[0], bx[3] - bx[1])
        cols = max(1, min(len(cells), 4096 // cell[0]))
        rows = math.ceil(len(cells) / cols)
        atlas = Image.new("RGBA", (cols * cell[0], rows * cell[1]), (0, 0, 0, 0))
        for i, im in enumerate(cells):
            atlas.paste(im, ((i % cols) * cell[0], (i // cols) * cell[1]))
        atlas.save(out / f"{g}.png", optimize=True)
        m = {"cell": list(cell), "origin": [round(org[0] - bx[0], 1), round(org[1] - bx[1], 1)], "cols": cols, "rows": rows,
             "dirs": ["right"], "anims": anims[g]}
        (out / f"{g}.json").write_text(json.dumps(m, indent=1), encoding="utf-8")
        print(f"hydra: {g}: {len(cells)} cells of {cell[0]}x{cell[1]}, atlas {atlas.size[0]}x{atlas.size[1]}")

    def near(c):
        d = ((pal.astype(np.int32) - np.array(c, np.int32)[None, :]) ** 2).sum(axis=1)
        return [round(int(v) / 255.0, 4) for v in pal[d.argmin()]]
    # the suns of the model: game axes (x east, y south, z down) -> Godot (x east, y up, z south)
    suns = [[s[0], -s[2], s[1], s[3]] for s in BH.light_dirs()]
    look = {"suns": suns, "ambient": BH.AMBIENT, "bands": BH.BAND_EDGES, "ink": [round(int(v) / 255.0, 4) for v in ink],
            "neck_radius": meta["neck_radius_px"], "palette": len(pal),
            "ramps": {t: [near(BH.hex_rgb(h)) for h in BH.RAMPS[t]] for t in ("scale", "scale_seam", "belly", "belly_seam")}}
    (out / "hydra.json").write_text(json.dumps(look, indent=1), encoding="utf-8")
    print(f"hydra: palette {len(pal)} colours ({len(uniq)} in the renders)")


if __name__ == "__main__":
    what = sys.argv[1:] or ["figures", "world", "sfx", "music", "ui", "hydra"]
    if "hydra" in what:
        import_hydra()
    if "figures" in what:
        import_figures()
        import_creatures()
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
    if "samurai_styles" in what:
        import_samurai_styles()
    if "sfx" in what:
        import_sfx()
    if "music" in what:
        import_music()
    if "ui" in what:
        import_ui()
