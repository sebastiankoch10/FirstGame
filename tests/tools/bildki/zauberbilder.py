"""The painted pictures of the spell cards: one per spell (user 26.12.2026, "1 Gemalt").

    python tests/tools/bildki/zauberbilder.py paint [ID ...]    paint what is still missing (needs the running ComfyUI)
    python tests/tools/bildki/zauberbilder.py pack              cut the paintings for the game (then run.py import)
    python tests/tools/bildki/zauberbilder.py sheet [ID ...]    a contact sheet beside the paintings

The subjects stand in tests/tools/godot/ability_texts.py. The paintings lie in C:/BildKI/bilder/zauber, the game reads
godot/assets/ui/spell/<id>.webp; a card without one shows the symbol of the spell.
"""
import importlib.util
import json
import subprocess
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
WORK = Path(r"C:\BildKI\bilder\zauber")
OUT = ROOT / "godot" / "assets" / "ui" / "spell"
SIZE = 640
LIGHT = {0: "strong orange light", 1: "cold turquoise light", 2: "blue violet light", 3: "pale mint green light",
         4: "warm amber light on brown rock", 5: "warm golden light", 6: "dark violet light", -1: "cold silver light"}
STYLE = ("Dark fantasy painted illustration: {what}, {light}, deep black background fading to pure black at the bottom, "
         "dramatic, painterly, rich detail, {people}no text, no letters, no frame, no border.")


def texts():
    spec = importlib.util.spec_from_file_location("ability_texts", ROOT / "tests/tools/godot/ability_texts.py")
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod.TEXTS


def element(sid):
    data = json.loads((ROOT / "godot/data/abilities.json").read_text(encoding="utf-8"))["catalog"][str(sid)]
    if 401 <= sid <= 410 or 501 <= sid <= 505:
        return -1
    return data.get("form_el", data.get("element", -1))


def jobs(ids):
    out = []
    for sid, (_text, _ranks, what) in texts().items():
        if ids and sid not in ids:
            continue
        people = "" if any(w in what for w in ("warrior", "twin", "silhouette", "statue", "armour", "fairy")) else "no people, "
        out.append({"name": str(sid), "seed": sid, "prompt": STYLE.format(what=what, light=LIGHT[element(sid)], people=people)})
    return out


def paint(ids):
    WORK.mkdir(parents=True, exist_ok=True)
    order = WORK / ("auftrag_%s.json" % (ids[0] if ids else "alle"))
    order.write_text(json.dumps({"refs": [], "size": 768, "jobs": jobs(ids)}), encoding="utf-8")
    subprocess.run([sys.executable, str(Path(__file__).with_name("male.py")), str(order), str(WORK)], check=True)


def pack():
    OUT.mkdir(parents=True, exist_ok=True)
    n = 0
    for sid in texts():
        src = WORK / f"{sid}.png"
        if src.exists():
            Image.open(src).convert("RGB").resize((SIZE, SIZE), Image.LANCZOS).save(OUT / f"{sid}.webp", quality=88, method=6)
            n += 1
    print(n, "of", len(texts()), "paintings packed")


def sheet(ids):
    have = [s for s in texts() if (WORK / f"{s}.png").exists() and (not ids or s in ids)]
    cols = 8
    o = Image.new("RGB", (cols * 240, (len(have) + cols - 1) // cols * 240))
    for i, s in enumerate(have):
        o.paste(Image.open(WORK / f"{s}.png").convert("RGB").resize((236, 236), Image.LANCZOS), (i % cols * 240, i // cols * 240))
    o.save(WORK / "blatt.png")
    print(WORK / "blatt.png", have)


if __name__ == "__main__":
    what, ids = sys.argv[1], [int(x) for x in sys.argv[2:]]
    {"paint": lambda: paint(ids), "pack": pack, "sheet": lambda: sheet(ids)}[what]()
