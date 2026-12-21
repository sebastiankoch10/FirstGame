"""Godot version (K81 package 2): pictures of the abilities in a full horde, one contact sheet per ability.

    python tests/tools/godot/record_abilities.py                 every take of TAKES
    python tests/tools/godot/record_abilities.py kette nova      only the takes whose name starts like this
    python tests/tools/godot/record_abilities.py --film          also one film of all six together (outside the project)

Every take lets the game play by itself with one ability (godot/scripts/main.gd: demo, build=, frames_on=), waits for
a moment of that ability with enough enemies in the picture and saves the steps after it. The pictures lie in
%LOCALAPPDATA%/FirstGame-Tests/godot; only the sheets go into the project (SHEETS).
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "assets"))
import art_paths as AP  # noqa: E402
import run  # noqa: E402

SHEETS = AP.GODOT_ABILITY_SHEETS
RUN = ["demo", "seed=3", "time=600", "level=14", "nodeath"]
WIDTH = 1280
CROP = (170, 10, 1110, 580)        # around the hero, in pictures of WIDTH
WIDE = (0, 0, 1280, 720)           # the whole picture: a shot flies far
# another run for a take: the moth is lost in the horde of minute 10, so its sheet shows minute 3
RUNS = {"begleiter": ["demo", "seed=3", "time=150", "level=6", "nodeath"], "begleiter_nah": ["demo", "seed=5", "nodeath"]}
NEAR = (420, 120, 890, 400)        # close around her: the figure of a companion
# more conditions for a moment: the big blast close to her, a chain that runs its whole length
EXTRA = {"geschoss_r6": ["frames_near=230"], "kette_r3": ["frames_len=5"], "kette_r6": ["frames_len=20"]}
# name, title, build, event that starts the row, steps after it, every k-th step, columns, enemies in the picture, moments to skip
TAKES = [
    ("geschoss_r3", "Feuerball, Rang 3 (Geschoss, Feuer)", "101:3", "ab_cast", 55, 5, 4, 40, 2),
    ("geschoss_r6", "Feuerball, Rang 6: grosse Explosion (ab dem Einschlag)", "101:6", "ab_burst", 33, 3, 4, 40, 0),
    ("kette_r3", "Kettenblitz, Rang 3 (Kette, Blitz)", "103:3", "ab_chain", 22, 2, 4, 40, 1),
    ("kette_r6", "Kettenblitz, Rang 6: rund dreissig Gegner, jeder Einschlag in die Flaeche", "103:6", "ab_chain", 44, 4, 4, 15, 1),
    ("nova_r3", "Frostnova, Rang 3 (Nova, Eis)", "104:3", "ab_nova", 66, 6, 4, 40, 1),
    ("nova_r6", "Frostnova, Rang 6: das halbe Bild", "104:6", "ab_nova", 66, 6, 4, 40, 1),
    ("begleiter", "Glutmotte, Rang 3 (Begleiter, Feuer): sitzt, der Gegner ist eine Fackel, fliegt weiter (Minute 3, kleinere Horde)", "720:3", "ab_perch", 220, 20, 4, 12, 2),
    ("begleiter_nah", "Glutmotte aus der Naehe (Laufbeginn, wenige Gegner)", "720:3", "ab_perch", 110, 10, 4, 1, 0),
    ("aura", "Elmsfeuer, Rang 4 (Aura, Blitz): ein Funke je Sekunde, springt weiter", "702:4", "ab_spark", 22, 2, 4, 40, 3),
    ("schild", "Splitterschild, Rang 3 (Schild, Eis): faengt ab, zerbricht, explodiert", "302:3", "ab_shield_break", 33, 3, 4, 25, 0),
    ("alle_r6", "Alle sechs zusammen auf Rang 6", "all:6", "ab_nova", 110, 10, 4, 45, 2),
]


def font(size):
    for name in ("arialbd.ttf", "arial.ttf"):
        try:
            return ImageFont.truetype(name, size)
        except OSError:
            pass
    return ImageFont.load_default()


def take(t):
    name, title, build, event, after, every, cols, need, skip = t
    folder = "p2_" + name
    if build.startswith("all:"):
        build_opts = ["build=all", "rank=" + build[4:]]
    else:
        build_opts = ["build=" + build]
    code = run.cmd_frames([folder, "--steps", "7200", "--every", str(every), "--width", str(WIDTH)] + RUNS.get(name, RUN) + build_opts + [
        f"frames_on={event}", f"frames_after={after}", f"frames_min={need}", f"frames_skip={skip}"] + EXTRA.get(name, []))
    files = sorted((run.OUT / folder).glob("f*.png"))
    if code != 0 or not files:
        print(f"{name}: FAIL (no moment with {need} enemies in the picture)")
        return 1
    wide = name.startswith("geschoss")
    near = name.endswith("_nah")
    tiles = [Image.open(f).convert("RGB").crop(WIDE if wide else NEAR if near else CROP) for f in files]
    if near:
        tiles = [im.resize((940, 560), Image.LANCZOS) for im in tiles]
    if wide:
        tiles = [im.resize((940, 529), Image.LANCZOS) for im in tiles]
    w, h = tiles[0].size
    rows = (len(tiles) + cols - 1) // cols
    head = 44
    sheet = Image.new("RGB", (cols * w + (cols - 1) * 3, head + rows * h + (rows - 1) * 3), (18, 16, 20))
    d = ImageDraw.Draw(sheet)
    d.text((14, 8), f"{title}   -   Bilder alle {every} Schritte ({every / 60:.2f} s), von links nach rechts", font=font(24), fill=(240, 222, 170))
    for i, im in enumerate(tiles):
        sheet.paste(im, ((i % cols) * (w + 3), head + (i // cols) * (h + 3)))
    SHEETS.mkdir(parents=True, exist_ok=True)
    out = SHEETS / f"{name}.png"
    sheet.save(out)
    print(f"{name}: {len(tiles)} pictures -> {out.relative_to(run.ROOT)}")
    return 0


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    bad = 0
    for t in TAKES:
        if args and not any(t[0].startswith(a) for a in args):
            continue
        bad += take(t)
    if "--film" in sys.argv:
        bad += run.cmd_record(["p2_alle_sechs", "--steps", "2700"] + RUN + ["build=all", "rank=6"])
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
