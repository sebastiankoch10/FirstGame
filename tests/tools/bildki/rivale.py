"""Proposals for the Erzrivale of the Zwischenlevels (user 26.12.2026: always the same enemy, a little different with every
level, his abilities build on each other; beaten he does not die but leaves). Three rivals to choose from, each at the first,
the third and the sixth meeting, so one sees how he changes.

    python tests/tools/bildki/rivale.py auftrag       writes C:/BildKI/bilder/rivale/auftrag.json for male.py (first meeting, two seeds each)
    python tests/tools/bildki/rivale.py weiter        writes weiter.json: the later meetings, painted over the better seed (PICK)
    python tests/tools/bildki/rivale.py erste ZIEL    one board: the three side by side, the first meeting and (once painted) the last below
    python tests/tools/bildki/rivale.py tafel ZIEL    one board: a row for each rival with all three meetings
"""
import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bossfassungen import LOOK, PLAIN, STYLE  # noqa: E402

OUT = Path("C:/BildKI/bilder/rivale")
SEEDS = (11, 47)
PICK = {"A": 47, "B": 11, "C": 11}
LATER = ("Repaint this same figure of a game, the same character in the same pose, seen from the same side, with the same face, colours and "
         "hand painted technique, but years later and far more dangerous: ")

RIVALS = {
    "A": ("Der Ritter ohne Gesicht",
          "a gigantic gaunt black knight, very tall and slender, in old broken black plate armour with sharp edges, the visor of his tall "
          "helmet is a black hole with one cold white light in it, a long torn dark red royal cloak hangs from one shoulder, both hands "
          "rest on an enormous notched greatsword that is as tall as he is, he stands calm and proud and looks down on the viewer.",
          "his armour is split by many glowing white cracks, two crooked black horns have grown out of the helmet, a second greatsword is "
          "tied to his back with chains, the cloak is burnt and longer.",
          "he still wears the very same tall closed black iron helmet with the round black hole and the single cold white light in it, now "
          "twice as bright and with cracks of white light running through the iron; black plate armour covers him from head to foot and "
          "white light burns out of its many cracks; a circle of broken black swords floats behind his helmet like a dark halo, one "
          "enormous ragged wing of black iron blades grows from his left shoulder, the longer dark red cloak is torn to ribbons, the "
          "greatsword is broken and its missing half is made of cold white light."),
    "B": ("Der ungebetene Gast",
          "a gigantic very tall and thin gentleman of death in a long black old fashioned festive coat with a high collar and tarnished "
          "silver buttons, a smooth pale porcelain mask with two narrow black eye slits and a hairline crack, long white gloves with "
          "fingers that are far too long, in one hand he holds a scythe whose blade is the broken black hand of a tower clock, he bows "
          "slightly, polite and terrifying.",
          "the porcelain mask is half broken and black smoke with one burning white eye shows behind it, a second pair of long thin arms in "
          "white gloves has grown out of the coat, broken clock hands and small gears float around his shoulders.",
          "he is now a nightmare: the mask is only splinters that float in front of a black void with many white eyes, six long arms in "
          "torn white gloves, a gigantic broken clock face stands behind him like a halo, its hands are scythes, the coat dissolves into "
          "black smoke and ravens."),
    "C": ("Dein Schatten",
          "a tall dark warrior woman, an evil mirror of a heroine: long wild black hair, pale grey skin, narrow burning white eyes, black "
          "lacquered samurai armour with sharp edges, a torn black cape, a short horn on the forehead, two long black curved swords, one "
          "pointed at the viewer, black smoke like a second shadow behind her.",
          "two long crooked horns, the hair ends in black flames, the armour is cracked and glows white from inside, two more shadow arms "
          "made of black smoke hold two more swords.",
          "she is now a demon goddess: a mane of black fire, four shadow arms with long curved swords, a cracked white halo of broken "
          "blades behind the head, half of her face is a snarling horned demon mask, a huge shadow with claws rises behind her."),
}
WHEN = ["1. Treffen (Wald)", "3. Treffen (Versunkener Tempel)", "6. Treffen (Goldene Stadt)"]


def order():
    OUT.mkdir(parents=True, exist_ok=True)
    jobs = [{"name": f"{k}1_{s}", "seed": s, "refs": [str(STYLE)], "prompt": LOOK + r[1] + PLAIN} for s in SEEDS for k, r in RIVALS.items()]
    (OUT / "auftrag.json").write_text(json.dumps({"refs": [], "jobs": jobs, "size": 1024}, indent=1), encoding="utf-8")
    print(OUT / "auftrag.json", len(jobs))


def later():
    jobs = [{"name": f"{k}{n}", "seed": 11, "refs": [str(OUT / f"{k}1_{PICK[k]}.png")], "prompt": LATER + RIVALS[k][2 if n == 3 else 3] + PLAIN}
            for n in (6, 3) for k in RIVALS]
    (OUT / "weiter.json").write_text(json.dumps({"refs": [], "jobs": jobs, "size": 1024}, indent=1), encoding="utf-8")
    print(OUT / "weiter.json", len(jobs))


def first(to):
    big = ImageFont.truetype("C:/Windows/Fonts/georgiab.ttf", 38)
    w = 720
    last = all((OUT / f"{k}6.png").exists() for k in RIVALS)
    S = Image.new("RGB", (3 * w + 80, w + 90 + (w + 60 if last else 0)), (24, 26, 28))
    small = ImageFont.truetype("C:/Windows/Fonts/georgiab.ttf", 28)
    d = ImageDraw.Draw(S)
    for x, (k, r) in enumerate(RIVALS.items()):
        d.text((24 + x * (w + 20), 14), f"{k}  {r[0]}", font=big, fill=(236, 220, 180))
        S.paste(Image.open(OUT / f"{k}1_{PICK[k]}.png").convert("RGB").resize((w, w), Image.LANCZOS), (20 + x * (w + 20), 70))
        if last:
            d.text((24 + x * (w + 20), w + 86), WHEN[2], font=small, fill=(200, 190, 160))
            S.paste(Image.open(OUT / f"{k}6.png").convert("RGB").resize((w, w), Image.LANCZOS), (20 + x * (w + 20), w + 130))
    S.save(to, quality=92)
    print(to)


def board(to):
    big, small = (ImageFont.truetype("C:/Windows/Fonts/georgiab.ttf", s) for s in (40, 26))
    w = 560
    S = Image.new("RGB", (3 * w + 80, len(RIVALS) * (w + 110) + 20), (24, 26, 28))
    d = ImageDraw.Draw(S)
    for y, (k, r) in enumerate(RIVALS.items()):
        top = 20 + y * (w + 110)
        d.text((20, top), f"{k}  {r[0]}", font=big, fill=(236, 220, 180))
        for x, name in enumerate([f"{k}1_{PICK[k]}", f"{k}3", f"{k}6"]):
            S.paste(Image.open(OUT / f"{name}.png").convert("RGB").resize((w, w), Image.LANCZOS), (20 + x * (w + 20), top + 56))
            d.text((32 + x * (w + 20), top + 64), WHEN[x], font=small, fill=(20, 22, 22))
    S.save(to, quality=92)
    print(to)


if __name__ == "__main__":
    what = sys.argv[1] if len(sys.argv) > 1 else ""
    if what == "auftrag":
        order()
    elif what == "weiter":
        later()
    elif what == "erste":
        first(sys.argv[2])
    elif what == "tafel":
        board(sys.argv[2])
    else:
        sys.exit(__doc__)
