"""Takes over figures, world parts and sounds of the GameMaker project into the Godot version (K81).

    python tests/tools/godot/import_assets.py [figures] [world] [sfx] [ui]     (no argument: all four)

Sources are the finished GameMaker resources (sprites/, sounds/, datafiles/fonts) and the world sources of the sunken
temple (FirstGame_ArtPack/world3d/level2). Nothing is copied by hand; the output under godot/assets/ is generated.
"""
import json
import math
import re
import shutil
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tests" / "tools" / "assets"))
import art_paths as AP  # noqa: E402

OUT = ROOT / "godot" / "assets"
WORLD_SRC = AP.WORLD3D_DIRS["schrein"]  # sunken temple

DIRS8 = ["down", "down_left", "left", "up_left", "up", "up_right", "right", "down_right"]
DIRS5 = ["down", "down_left", "left", "up_left", "up"]

# actor -> sprite prefix, actions and drawn directions (five directions: the right side is the mirrored left side).
# sheets: single sprites that hold all their poses in one row of frames (the Samurai's combo sheets: eight facings
# times eight poses), taken into the same atlas under their own name.
SAMURAI_SHEETS = ["combo4", "combo5", "combo6", "combo7", "combo8", "combo9", "combo4_run", "combo5_run", "combo6_run", "combo10"]
ACTORS = {
    "samurai": {
        "prefix": "spr_fg_samurai_",
        "actions": ["idle", "walk", "run", "hit1", "hit2", "hit3", "dodge", "hurt", "death", "jump", "fall", "dive", "slide", "landing"],
        "dirs": DIRS5,
        "sheets": {n: "spr_fg_samurai_" + n for n in SAMURAI_SHEETS},
    },
    "skeleton_warrior": {"prefix": "spr_master_skeleton_warrior_", "actions": ["idle", "walk", "attack", "hurt", "death"], "dirs": DIRS8},
    "skeleton_scout": {"prefix": "spr_master_skeleton_scout_", "actions": ["idle", "walk", "attack", "hurt", "death"], "dirs": DIRS8},
    "skeleton_guard": {"prefix": "spr_master_skeleton_guard_", "actions": ["idle", "walk", "attack", "hurt", "death"], "dirs": DIRS8},
    # the painted Laubpavian, the horde of the sunken temple: eight pictures per pose, one image pixel is one screen pixel
    "baboon": {"prefix": "spr_probe_baboon_", "actions": ["idle", "walk", "attack", "hurt", "death"], "dirs": DIRS5},
}

# the whole sunken temple (metres, x east, y north). WORLD_RECT is what is built, the play area comes from the ground plan.
WORLD_RECT = (-43.0, -43.0, 43.0, 43.0)

SFX_SLOTS = ["w_heavy_swing", "w_heavy_hit", "w_heavy_ring", "f_geschoss", "e_fire_cast", "e_fire_big", "e_fire_hit",
             "f_schritt", "player_hit", "enemy_death", "level_up", "life_lost", "pickup", "game_over", "game_start",
             "heavy_counter", "heavy_slam", "heavy_warn", "k_elite", "k_kill", "roll_ready", "spell_select", "spell_upgrade",
             "ui_click", "ui_hover", "ui_back", "e_dark_cast", "e_dark_hit", "e_ice_cast", "e_ice_hit", "e_earth_big",
             "e_wind_cast", "heartbeat",
             # package 2: lightning, ice, the forms Nova and Schild, the companion
             "e_bolt_cast", "e_bolt_hit", "e_bolt_big", "e_ice_big", "f_nova", "f_schild", "b_moth"]

# pieces of the K75 interface kit (sprites/spr_uk_*) and the ability icons the HUD shows; every frame becomes a PNG
UI_SPRITES = {"plate": "spr_uk_plate", "slot": "spr_uk_slot", "rank": "spr_uk_rank", "medal": "spr_uk_medal",
              "charge": "spr_uk_charge", "globe": "spr_uk_globe", "heart": "spr_uk_heart", "divider": "spr_uk_divider",
              "elem": "spr_uk_elem", "fill": "spr_uk_fill"}
# the symbols of the abilities: one sheet per form with eight pictures (steel, then the seven elements), as
# spell_icon_source of the GameMaker version reads them
FORM_KEYS = ["geschoss", "faecher", "strahl", "kette", "nova", "regen", "flaeche", "wirbel", "welle", "beschwoerung",
             "aura", "schild", "begleiter", "schritt", "wall"]


def load_yy(path):
    text = path.read_text(encoding="utf-8")
    return json.loads(re.sub(r",(\s*[}\]])", r"\1", text))


def sprite_frames(name):
    """Size, origin and frames (RGBA images) of a GameMaker sprite."""
    folder = ROOT / "sprites" / name
    yy = load_yy(folder / f"{name}.yy")
    frames = [Image.open(folder / f"{fr['name']}.png").convert("RGBA") for fr in yy["frames"]]
    return (yy["width"], yy["height"]), (yy["sequence"]["xorigin"], yy["sequence"]["yorigin"]), frames


def import_figures():
    out = OUT / "figures"
    out.mkdir(parents=True, exist_ok=True)
    for actor, spec in ACTORS.items():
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

        for action in spec["actions"]:
            for d in spec["dirs"]:
                name = f"{spec['prefix']}{action}_{d}"
                if (ROOT / "sprites" / name).exists():
                    take(f"{action}_{d}", name)
        for key, name in spec.get("sheets", {}).items():
            take(key, name)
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
        cols = max(1, min(len(cells), 4096 // cell[0]))
        rows = math.ceil(len(cells) / cols)
        atlas = Image.new("RGBA", (cols * cell[0], rows * cell[1]), (0, 0, 0, 0))
        for i, im in enumerate(cells):
            atlas.paste(im, ((i % cols) * cell[0], (i // cols) * cell[1]))
        atlas.save(out / f"{actor}.png")
        meta = {"cell": list(cell), "origin": list(origin), "cols": cols, "rows": rows, "dirs": spec["dirs"], "anims": anims}
        (out / f"{actor}.json").write_text(json.dumps(meta, indent=1), encoding="utf-8")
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


def copy_part(part, parts_out, tex_out):
    """Copies OBJ and MTL of a kit part; textures go to tex/ and the MTL points there."""
    src = WORLD_SRC / "bausatz" / part
    shutil.copyfile(src / f"{part}.obj", parts_out / f"{part}.obj")
    lines = []
    for line in (src / f"{part}.mtl").read_text(encoding="utf-8").splitlines():
        m = re.match(r"\s*(map_\w+)\s+(.+)$", line)
        if m:
            tex = (src / m.group(2).strip()).resolve()
            name = f"{tex.parent.name}__{tex.name}"
            if not (tex_out / name).exists():
                shutil.copyfile(tex, tex_out / name)
            line = f"{m.group(1)} ../tex/{name}"
        lines.append(line)
    (parts_out / f"{part}.mtl").write_text("\n".join(lines) + "\n", encoding="utf-8")


def import_world(rect=WORLD_RECT, name="stage"):
    out = OUT / "world" / "schrein"
    parts_out, tex_out = out / "parts", out / "tex"
    parts_out.mkdir(parents=True, exist_ok=True)
    tex_out.mkdir(parents=True, exist_ok=True)
    place = json.loads((WORLD_SRC / "platzierung.json").read_text(encoding="utf-8"))
    plan = json.loads((WORLD_SRC / "grundriss" / "grundriss.json").read_text(encoding="utf-8"))
    x0, y0, x1, y1 = rect
    play = plan["begehbar"]["rechteck"]
    parts, lights, used = [], [], {}
    for t in place["teile"]:
        x, y, z = t["position_m"]
        if not (x0 <= x <= x1 and y0 <= y <= y1):
            continue
        part = t["teil"]
        if part not in used:
            used[part] = json.loads((WORLD_SRC / "bausatz" / part / f"{part}.json").read_text(encoding="utf-8"))
            copy_part(part, parts_out, tex_out)
        rot = float(t.get("drehung_z_grad", 0))
        sc = t.get("skalierung", [1, 1, 1])
        if t.get("zustand") == "geschlossen" and "drehpunkt_m" in t:
            # wings of a gate are placed shut; the gates of a run stand open: turn each a quarter about its hinge
            # so that it points into the hall
            a0 = math.radians(rot)
            px, py = t["drehpunkt_m"][0], t["drehpunkt_m"][1]
            hx, hy = x + px * math.cos(a0) - py * math.sin(a0), y + px * math.sin(a0) + py * math.cos(a0)
            vx, vy = x - hx, y - hy
            turn = 90.0 if (-vy) * (-hx) + vx * (-hy) > 0 else -90.0
            c, sn = math.cos(math.radians(turn)), math.sin(math.radians(turn))
            x, y = hx + vx * c - vy * sn, hy + vx * sn + vy * c
            rot += turn
        parts.append({"p": part, "pos": [x, y, z], "rot": rot, "scale": sc, "role": t.get("rolle", "")})
        a = math.radians(rot)
        for mk in used[part].get("licht_marker", []):
            mx, my, mz = mk["position_m"]
            mx, my, mz = mx * sc[0], my * sc[1], mz * sc[2]
            lights.append({"kind": mk["art"], "pos": [x + mx * math.cos(a) - my * math.sin(a), y + mx * math.sin(a) + my * math.cos(a), z + mz]})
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
    data = {"einheit": "m, x Ost, y Nord, z oben; Spiel: gx = 2048 + x * 48, gy = 2048 - y * 48", "rect": list(rect),
            "play": list(play), "gates": gates,
            "water": plan["wasser"]["tiefe"], "hall": hall["rechteck"], "hall_height": hall["bodenhoehe"],
            "start": place["start"], "parts": parts, "lights": lights, "blocks": blocks}
    (out / f"{name}.json").write_text(json.dumps(data), encoding="utf-8")
    print(f"world: {name}: {len(parts)} placements of {len(used)} parts, {len(lights)} lights, {len(blocks)} blocks")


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
    (out / "slots.json").write_text(json.dumps(table, indent=1), encoding="utf-8")
    print("sfx:", ", ".join(f"{k} {len(v)}" for k, v in table.items()))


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
    for key in FORM_KEYS:
        _, _, frames = sprite_frames("icon_form_" + key)
        if len(frames) != 8:
            raise SystemExit(f"icon_form_{key}: eight pictures expected, {len(frames)} found")
        for i, im in enumerate(frames):
            im.save(out / f"icon_form_{key}_{i}.png")
            n += 1
    fonts = OUT / "fonts"
    fonts.mkdir(parents=True, exist_ok=True)
    f = 0
    for src in sorted((ROOT / "datafiles" / "fonts").iterdir()):
        if src.suffix.lower() in (".ttf", ".otf", ".txt"):
            shutil.copyfile(src, fonts / src.name)
            f += 1
    print(f"ui: {n} pictures, {f} font files")


if __name__ == "__main__":
    what = sys.argv[1:] or ["figures", "world", "sfx", "ui"]
    if "figures" in what:
        import_figures()
        import_creatures()
    if "world" in what:
        import_world()
    if "sfx" in what:
        import_sfx()
    if "ui" in what:
        import_ui()
