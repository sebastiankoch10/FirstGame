"""Der Chor, painted new (user's choice A with seven faces of their own, 24.12.2026): robe, neck and seven heads.

    python chor.py gesichter ORDNER          orders for the faces of the priests, the robe and the neck
    python male.py ORDNER/gesichter.json ORDNER   paints them; the chosen faces become gesicht_NAME.png
    python chor.py koepfe ORDNER             paints every view, mouth and sleeping face that is missing; first the closed
                                             heads, the rest once their necks are outlined in punkte.json
    python chor.py koepfe ORDNER NAME ... STARTWERT   paints only these again, with another start value, as NAME_STARTWERT
    python chor.py bauen ORDNER              packs heads, light, neck and robe for the game (art_paths.CHOR_PAINTED)

The heads move freely in the fight, so robe, necks and heads are painted apart and joined in the game.
"""
import json
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "assets"))
import art_paths

CHOICE = art_paths.ART / "auswahl_2026-12" / "gewaehlt" / "chor_A.png"
STYLE = (" Same painting style as the picture: thin dark brown outlines, hand painted shading with strong contrast, light from "
         "the upper left. Plain flat grey green background, no cast shadow, no light rays, no text.")
# who they are; the first five fight (order of the necks in boss_hydra.gd), the last two stand behind them
WHO = {
    "greis": "a very old starved man: a long narrow skull, deep eye sockets, hollow cheeks, a long wet white beard and thin white hair",
    "strenger": "a stern old bald man with sunken cheeks and a deeply wrinkled forehead",
    "dicker": "a very fat bald man: a wide round head, thick hanging cheeks, a double chin and a small snub nose",
    "narbe": "a strong bald man: a broad heavy jaw, a flat broken nose, one long scar across his left cheek, short black stubble on chin and "
             "jaw, thick black eyebrows",
    "muscheln": "a middle aged man whose bald skull is overgrown with grey barnacles, small shells and red coral like a crown, with a long "
                "narrow nose and thin lips",
    "junger": "a young man, almost a boy: a small smooth oval face, a delicate chin, big round eyes, dark streaks of tears, a shaved head",
    "schliesser": "a thin bald man with a pointed chin and high cheekbones, whose lips are sewn tightly shut with thick golden thread; around his "
                  "neck hangs a thin golden chain with one big golden key",
}
SKIN = ("Pale grey pink wet skin, blank glowing white eyes without pupils, wet green algae hanging from the ears, on a short straight piece of a long "
        "worm-like neck with ring-shaped wrinkles that ends below as a clean cut.")
PORTRAIT = ("Paint a new portrait in the style of this picture: one single head of an undead drowned priest, {who}. " + SKIN + " Seen straight from the "
            "front and a little from above, large in the middle of the picture. {mouth} No robe, no other heads.")
KEEP_ROBE = [(190, 960), (190, 860), (290, 520), (318, 452), (343, 430), (366, 427), (358, 398), (392, 398), (452, 368), (462, 392), (468, 374),
             (508, 372), (548, 372), (552, 352), (572, 376), (590, 384), (628, 404), (636, 404), (664, 412), (690, 436), (712, 470), (735, 560),
             (830, 860), (830, 960)]                 # the robe of the chosen picture without necks and heads


def order(folder, name, jobs, size=1024):
    (folder / name).write_text(json.dumps({"size": size, "refs": [str(CHOICE)], "jobs": jobs}, indent=1), encoding="utf-8")
    print(name, len(jobs))


def gesichter(folder):
    refs = folder / "vorlagen"
    refs.mkdir(parents=True, exist_ok=True)
    im = Image.open(CHOICE).convert("RGB")
    ground = im.getpixel((900, 500))
    mask = Image.new("L", im.size, 0)
    ImageDraw.Draw(mask).polygon(KEEP_ROBE, fill=255)
    page = Image.new("RGB", im.size, ground)
    page.paste(im, (0, 0), mask)
    page = page.crop((180, 340, 840, 960)).resize((1000, 560), Image.LANCZOS)     # wide and low, as it stands in the pool
    wide = Image.new("RGB", (1024, 1024), ground)
    wide.paste(page, (12, 300))
    wide.save(refs / "gewand_flach.png")
    jobs = [{"name": f"gesicht_{n}_{s}", "seed": s, "prompt": PORTRAIT.format(
        who=WHO[n], mouth="His mouth is shut." if n == "schliesser" else "His mouth is closed.") + STYLE}
        for s in (11, 22) for n in ("narbe", "muscheln", "schliesser")]
    robe = ("Repaint this picture cleanly and sharply: a wide low mound of heavy wet dark teal cloth, the robe of a priest for seven people, with a sash "
            "wrapped across it from the upper left to the lower right and long folds that hang down. Out of its top edge stand five round golden collars "
            "side by side in the same places and with the same tilt as in the picture; {} There are no necks, no heads and no skin. Same shape and same "
            "size as in the picture.")
    jobs += [{"name": f"gewand_{s}", "seed": s, "refs": [str(refs / "gewand_flach.png")], "prompt": robe.format(
        "each collar is a wide golden ring, and through its opening we see only darkness.") + STYLE} for s in (11, 22, 33)]
    order(folder, "gesichter.json", jobs)


VIEW = {"vorn": "Seen straight from the front and a little from above, exactly as in the picture.",
        "halb": "Now he is seen in three quarter view: his face is turned to the lower left of the picture, his neck below leans to the right.",
        "seite": "Now he is seen exactly from the side in profile: his face looks to the left edge of the picture, his neck goes down to the right."}
MOUTH = {"zu": "His mouth is closed, a stern, sad face.",
         "singt": "He sings a long sad tone: his mouth is open as a tall round dark oval.",
         "schreit": "He screams in rage: his jaw is torn open unnaturally wide and far down, the dark throat, the tongue and the teeth are visible.",
         "schlaf": "He is asleep: both eyes are closed, smooth eyelids cover them completely, no white is visible. The mouth is a little open, the face is slack."}
TORN = " The golden threads that sewed his lips are ripped apart: their torn ends hang from his upper lip and from his lower lip."
SAME = ("The same man as in the picture, {who}. An undead drowned priest: one single head on a short straight piece of a long worm-like neck with ring-shaped "
        "wrinkles, wet green algae hanging from the ears, blank glowing white eyes without pupils. Same face, same colours, same size of the head, large in the "
        "middle of the picture. {view} {mouth} No robe, no collar, no other heads.")
TURN = ("Change only the mouth and the eyes in this picture. The same man, {who}, the same view, the same size and the same place in the picture. {mouth}")


def views(n):
    return ("vorn", "halb") if n in ("junger", "schliesser") else ("vorn", "halb", "seite")


def mouths(n, v):
    if n == "schliesser":
        return ("schreit",)
    return ("singt", "schreit") + (("schlaf",) if v == "vorn" and n != "junger" else ())


def jobs_of():
    """Every picture of the heads as [name, picture it is painted from, prompt, whether it changes only one thing in it].
    Views come from the face (gesicht_NAME.png) with a closed mouth. The open mouths and the sleeping face are changes of
    that picture without its neck (NAME_VIEW_frei, frei()), so a head keeps its size and place while it sings."""
    for m in ("zu", "schreit", "schlaf", "singt"):
        for n, who in WHO.items():
            for v in views(n):
                name = f"{n}_{v}_{m}"
                if m == "zu":
                    mouth = "His lips are sewn tightly shut with thick golden thread." if n == "schliesser" else MOUTH["zu"]
                    yield name, f"gesicht_{n}", SAME.format(who=who, view=VIEW[v], mouth=mouth), False
                elif m in mouths(n, v):
                    yield name, f"{n}_{v}_frei", TURN.format(who=who, mouth=MOUTH[m] + (TORN if n == "schliesser" else "")), True


def frei(folder):
    """Takes the neck off the closed heads whose outline is in punkte.json ("neck": polygon): in the game it comes from below
    or from above. Told to leave it out, the image AI keeps it in every turned view."""
    for n in WHO:
        for v in views(n):
            path, spot = folder / f"{n}_{v}_zu.png", points().get(n, {}).get(v)
            if spot and path.exists():        # the seventh keeps his: the chain with the key hangs on it
                im = Image.open(path).convert("RGB")
                big = Image.new("L", (im.width * 4, im.height * 4), 0)
                if spot["neck"]:
                    ImageDraw.Draw(big).polygon([(x * 4, y * 4) for x, y in spot["neck"]], fill=255)
                im.paste(im.getpixel((12, im.height // 2)), (0, 0), big.resize(im.size, Image.LANCZOS))
                im.save(folder / f"{n}_{v}_frei.png")


def koepfe(folder, only=(), seed=11):
    """Paints whatever is missing; with names only those, as NAME_SEED.png beside the old ones."""
    import subprocess
    if points():
        frei(folder)
    jobs = [{"name": name + (f"_{seed}" if only else ""), "seed": seed, "refs": [str(folder / f"{ref}.png")], "match": match, "prompt": prompt + STYLE}
            for name, ref, prompt, match in jobs_of()
            if (name in only if only else not (folder / f"{name}.png").exists() and (folder / f"{ref}.png").exists())]
    if jobs:
        file = f"koepfe_{jobs[0]['name']}.json"
        order(folder, file, jobs)
        subprocess.run([sys.executable, "-u", str(Path(__file__).with_name("male.py")), str(folder / file), str(folder)], check=True)


# ---------------------------------------------------------------- the pictures of the game
HOME = art_paths.CHOR_PAINTED
SHARP = 1.5                     # image pixels per screen pixel at 1080 lines: a biting head is drawn larger
HEAD = 124                      # crown to chin of a head on the screen


def points():
    """punkte.json: per priest his size (crown to chin in his front picture); per view the joint under the jaw where the
    neck ends, the height of the eyes and the outline of the painted neck, in pixels of the painted picture; the robe."""
    path = HOME / "punkte.json"
    return json.loads(path.read_text(encoding="utf-8")) if path.exists() else {}


def blobs(mask):
    from scipy import ndimage
    lab, n = ndimage.label(mask)
    if n == 0:
        return lab, []
    size = ndimage.sum(mask, lab, range(1, n + 1))
    mid = ndimage.center_of_mass(mask, lab, range(1, n + 1))
    return lab, sorted(((size[j], mid[j][1], mid[j][0], j + 1) for j in range(n)), reverse=True)


def eyes(path, pt):
    """The blank white eyes of the picture with the closed mouth: every other mouth sits on the same head."""
    from scipy import ndimage
    a = np.asarray(Image.open(path).convert("RGB"), float)
    out = np.zeros(a.shape[:2], bool)
    lab, found = blobs(a.min(2) > 228)
    for x, y in pt["eyes"]:
        near = [f for f in found if f[0] > 60 and np.hypot(f[1] - x, f[2] - y) < 45][:1]
        if near:
            out |= ndimage.binary_fill_holes(lab == near[0][3])
        else:
            print("Auge nicht gefunden", path.name, x, y)
    return out


def glow(img, pt, mouth, white):
    """The light of a head as a mask: its blank eyes with a soft halo, a screaming throat dimly."""
    from scipy import ndimage
    a = np.asarray(img, float)
    solid = a[..., 3] > 200
    if mouth == "schlaf":
        return np.zeros(solid.shape)
    out = white.astype(float)
    halo = ndimage.gaussian_filter(out, 11) * 0.9
    out = np.maximum(ndimage.gaussian_filter(out, 1.2), halo)
    if mouth == "schreit":
        dark = solid & (a[..., :3].max(2) < 88)
        lab, found = blobs(ndimage.binary_erosion(dark, iterations=5))      # the throat, not the ink lines that run into it
        low = [f for f in found if f[2] > max(e[1] for e in pt["eyes"]) + 60 and f[0] > 150]
        if low:
            throat = ndimage.binary_dilation(lab == low[0][3], iterations=6) & dark     # behind the teeth, not on them
            out = np.maximum(out, ndimage.gaussian_filter(throat.astype(float), 5) * 0.2)
    return out


def free(path):
    """The picture off its ground, whole: nothing inside it is ground, and everything beside it goes."""
    from freistellen import cut
    from scipy import ndimage
    img = cut(path, crop=False)
    a = np.asarray(img).copy()
    inside = ndimage.binary_fill_holes(a[..., 3] > 128)
    lab, found = blobs(inside)
    keep = lab == found[0][3]                      # one piece; blots of the ground beside it are none of it
    rgb = np.asarray(Image.open(path).convert("RGB"))
    deep = ndimage.binary_erosion(inside, iterations=2)
    a[..., :3][deep], a[..., 3][deep] = rgb[deep], 255
    a[..., 3][~ndimage.binary_dilation(keep, iterations=3)] = 0
    return Image.fromarray(a)


def one(job):
    """One head cut out at the size of the game, and the light of its eyes and mouth; both with the place of the joint."""
    path, pt, m, k, closed = job
    img = free(path)
    if m != "zu" and pt["neck"]:                   # the neck grew again under some mouths; an open jaw hangs lower
        a, drop = np.asarray(img).copy(), 34 if m == "schreit" else 6
        big = Image.new("L", (img.width * 4, img.height * 4), 0)
        ImageDraw.Draw(big).polygon([(x * 4, (y + drop) * 4) for x, y in pt["neck"]], fill=255)
        a[..., 3] = np.minimum(a[..., 3], 255 - np.asarray(big.resize(img.size, Image.LANCZOS)))
        img = Image.fromarray(a)
    white = eyes(closed, pt)
    if m in ("singt", "schreit"):                  # no pupils and no grey: the eyes stay blank
        a = np.asarray(img).copy()
        a[..., :3][white] = np.maximum(a[..., :3][white], 236)
        img = Image.fromarray(a)
    mask = Image.fromarray((glow(img, pt, m, white) * 255).clip(0, 255).astype(np.uint8))
    light = Image.merge("RGBA", (Image.new("L", mask.size, 255),) * 3 + (mask,))
    size, at = (round(img.width * k), round(img.height * k)), (pt["joint"][0] * k, pt["joint"][1] * k)
    return [(pic.convert("RGBa").resize(size, Image.LANCZOS).convert("RGBA"), at) for pic in (img, light)]


def bauen(folder):
    P = points()
    frei(folder)
    jobs, anims = [], {}
    for n in WHO:
        if n not in P:
            print("nicht vermessen", n)
            continue
        for v in views(n):
            pt = P[n].get(v)
            if pt is None:
                print("nicht vermessen", n, v)
                continue
            for m in ("zu",) + mouths(n, v):
                path = folder / f"{n}_{v}_{'frei' if m == 'zu' else m}.png"
                if not path.exists():
                    print("fehlt", path.name)
                    continue
                anims[f"{n}_{v}_{m}"] = [len(jobs), 1]
                jobs.append((path, pt, m, HEAD * SHARP / P[n]["size"], folder / f"{n}_{v}_frei.png"))
    with ProcessPoolExecutor(6) as pool:
        done = list(pool.map(one, jobs))
    cells, lights = [d[0] for d in done], [d[1] for d in done]
    box = [1e9, 1e9, -1e9, -1e9]
    for pic, at in cells + lights:
        b = pic.getchannel("A").point(lambda q: 255 if q > 6 else 0).getbbox()
        if b:
            box = [min(box[0], b[0] - at[0]), min(box[1], b[1] - at[1]), max(box[2], b[2] - at[0]), max(box[3], b[3] - at[1])]
    ox, oy = int(-box[0]) + 3, int(-box[1]) + 3
    w, h = (ox + int(box[2]) + 6 + 3) // 4 * 4, (oy + int(box[3]) + 6 + 3) // 4 * 4
    cols = max(1, 4096 // w)
    rows = (len(cells) + cols - 1) // cols
    HOME.mkdir(parents=True, exist_ok=True)
    for name, store in (("chor_head", cells), ("chor_glow", lights)):
        atlas = Image.new("RGBA", (cols * w, rows * h), (0, 0, 0, 0))
        for i, (pic, at) in enumerate(store):
            page = Image.new("RGBA", (w, h), (0, 0, 0, 0))
            page.paste(pic, (round(ox - at[0]), round(oy - at[1])))
            atlas.paste(page, ((i % cols) * w, (i // cols) * h))
        if name == "chor_glow":
            atlas = Image.merge("RGBA", (Image.new("L", atlas.size, 255),) * 3 + (atlas.getchannel("A"),))
        atlas.save(HOME / f"{name}.png", optimize=True)
        meta = {"cell": [w, h], "origin": [ox, oy], "cols": cols, "rows": rows, "dirs": ["down"], "anims": anims}
        (HOME / f"{name}.json").write_text(json.dumps(meta, indent=1), encoding="utf-8")
        print(name, len(store), "Bilder", (w, h), atlas.size)
    look = {"art": 0.5 / SHARP, "neck": strip(folder), "robe": robe(folder)}
    (HOME / "chor.json").write_text(json.dumps(look, indent=1), encoding="utf-8")


def strip(folder):
    """The painted neck straightened: every row as wide as the others, with a thin clear rim for a soft edge."""
    from freistellen import cut
    a = np.asarray(cut(folder / "hals.png", crop=False), float)
    solid = a[..., 3] > 128
    rows = [y for y in range(110, 905) if solid[y, 440:590].sum() > 60]
    wide, rim = 84, 2
    out = np.zeros((len(rows), wide + 2 * rim, 4))
    for i, y in enumerate(rows):
        xs = np.where(solid[y, 440:590])[0] + 440
        x = np.linspace(xs[0] + 0.5, xs[-1] - 0.5, wide)
        for c in range(3):
            out[i, rim:-rim, c] = np.interp(x, np.arange(a.shape[1]), a[y, :, c])
        out[i, :rim, :3], out[i, -rim:, :3] = out[i, rim, :3], out[i, -rim - 1, :3]
        out[i, rim:-rim, 3] = 255
    Image.fromarray(out.clip(0, 255).astype(np.uint8)).save(HOME / "chor_neck.png")
    return [wide + 2 * rim, len(rows)]


def robe(folder):
    """The robe and, for the layer before the necks, the same without the openings of its collars (punkte.json)."""
    R = points()["robe"]
    img = free(folder / "gewand.png")
    b = img.getchannel("A").getbbox()
    img = img.crop(b)
    k = R["width"] / img.width                       # screen pixels per pixel of the picture, which stays as it was painted
    img.save(HOME / "chor_robe.png", optimize=True)
    holes = Image.new("L", img.size, 255)
    for poly in R["holes"]:
        ImageDraw.Draw(holes).polygon([(x - b[0], y - b[1]) for x, y in poly], fill=0)
    img.putalpha(Image.fromarray(np.minimum(np.asarray(img.getchannel("A")), np.asarray(holes.filter(ImageFilter.GaussianBlur(0.7))))))
    img.save(HOME / "chor_robe_front.png", optimize=True)
    foot = R["foot"]
    rings = [[round((x - foot[0]) * k, 1), round((foot[1] - y) * k, 1)] for x, y in R["collars"]]
    print("Halsringe (Bildpunkte rechts und ueber dem Fuss):", rings)
    return {"size": [round(img.width * k, 1), round(img.height * k, 1)], "origin": [round((foot[0] - b[0]) * k, 1), round((foot[1] - b[1]) * k, 1)],
            "collars": R["still"], "rings": rings}


if __name__ == "__main__":
    what, where, rest = sys.argv[1], Path(sys.argv[2]), sys.argv[3:]
    if what == "gesichter":
        gesichter(where)
    elif what == "koepfe":
        koepfe(where, set(rest[:-1]), int(rest[-1]) if rest else 11)
    elif what == "bauen":
        bauen(where)
