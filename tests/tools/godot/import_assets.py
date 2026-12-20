"""Takes over figures, world parts and sounds of the GameMaker project into the Godot version (K81).

    python tests/tools/godot/import_assets.py [figures] [world] [sfx]     (no argument: all three)

Sources are the finished GameMaker resources (sprites/, sounds/) and the world sources of the sunken temple
(FirstGame_ArtPack/world3d/level2). Nothing is copied by hand; the output under godot/assets/ is generated.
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

# actor -> sprite prefix, actions and drawn directions (five directions: the right side is the mirrored left side)
ACTORS = {
    "samurai": {
        "prefix": "spr_fg_samurai_",
        "actions": ["idle", "walk", "run", "hit1", "hit2", "hit3", "dodge", "hurt", "death"],
        "dirs": DIRS5,
    },
    "skeleton_warrior": {
        "prefix": "spr_master_skeleton_warrior_",
        "actions": ["idle", "walk", "attack", "hurt", "death"],
        "dirs": DIRS8,
    },
}

# stage of package 0: the south gate of the sanctuary (metres, x east, y north): water court, gate, dry hall.
# STAGE_RECT is what is built (so the camera never looks into the void), STAGE_PLAY where hero and horde may be.
STAGE_RECT = (-30.0, -40.0, 30.0, 2.0)
STAGE_PLAY = (-16.0, -27.0, 16.0, -7.0)

SFX_SLOTS = ["w_heavy_swing", "w_heavy_hit", "w_heavy_ring", "f_geschoss", "e_fire_cast", "e_fire_big", "e_fire_hit",
             "f_schritt", "player_hit", "enemy_death"]


def load_yy(path):
    text = path.read_text(encoding="utf-8")
    return json.loads(re.sub(r",(\s*[}\]])", r"\1", text))


def import_figures():
    out = OUT / "figures"
    out.mkdir(parents=True, exist_ok=True)
    for actor, spec in ACTORS.items():
        cells, anims, cell, origin = [], {}, None, None
        for action in spec["actions"]:
            for d in spec["dirs"]:
                name = f"{spec['prefix']}{action}_{d}"
                folder = ROOT / "sprites" / name
                if not folder.exists():
                    continue
                yy = load_yy(folder / f"{name}.yy")
                size = (yy["width"], yy["height"])
                org = (yy["sequence"]["xorigin"], yy["sequence"]["yorigin"])
                if cell is None:
                    cell, origin = size, org
                if size != cell or org != origin:
                    raise SystemExit(f"{name}: cell {size} origin {org} differs from {cell} {origin}")
                anims[f"{action}_{d}"] = [len(cells), len(yy["frames"])]
                for fr in yy["frames"]:
                    cells.append(Image.open(folder / f"{fr['name']}.png").convert("RGBA"))
        cols = max(1, min(len(cells), 4096 // cell[0]))
        rows = math.ceil(len(cells) / cols)
        atlas = Image.new("RGBA", (cols * cell[0], rows * cell[1]), (0, 0, 0, 0))
        for i, im in enumerate(cells):
            atlas.paste(im, ((i % cols) * cell[0], (i // cols) * cell[1]))
        atlas.save(out / f"{actor}.png")
        meta = {"cell": list(cell), "origin": list(origin), "cols": cols, "rows": rows, "dirs": spec["dirs"], "anims": anims}
        (out / f"{actor}.json").write_text(json.dumps(meta, indent=1), encoding="utf-8")
        print(f"figures: {actor}: {len(cells)} cells, atlas {atlas.size[0]}x{atlas.size[1]}")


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


def import_world(rect=STAGE_RECT, play=STAGE_PLAY, name="stage"):
    out = OUT / "world" / "schrein"
    parts_out, tex_out = out / "parts", out / "tex"
    parts_out.mkdir(parents=True, exist_ok=True)
    tex_out.mkdir(parents=True, exist_ok=True)
    place = json.loads((WORLD_SRC / "platzierung.json").read_text(encoding="utf-8"))
    plan = json.loads((WORLD_SRC / "grundriss" / "grundriss.json").read_text(encoding="utf-8"))
    x0, y0, x1, y1 = rect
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
    gates = [g["mitte"] for g in plan["tore"] if play[0] <= g["mitte"][0] <= play[2] and play[1] <= g["mitte"][1] <= play[3]]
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


if __name__ == "__main__":
    what = sys.argv[1:] or ["figures", "world", "sfx"]
    if "figures" in what:
        import_figures()
    if "world" in what:
        import_world()
    if "sfx" in what:
        import_sfx()
