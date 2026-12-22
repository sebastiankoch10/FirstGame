"""Symbols of the Godot version, style "Leuchtlinien" (user 22.12.2026): glowing lines in the colour of the element on
nearly black; an active ability fills the square, a passive one sits in a glowing ring. The named talents, the stages of
the class trees and the equipment have the same lines without a ground: talents in the colour of their part of the net,
equipment in the colour of its rarity.

    python tests/tools/godot/icons/build_icons.py                 all symbols -> godot/assets/ui/ (128 px): icon_ab_<id>,
                                                                  tal_<node or stage>, eqi_<kind>_<rarity>
    python tests/tools/godot/icons/build_icons.py sheet [ids]     only contact sheets, %LOCALAPPDATA%/FirstGame-Tests/icons
    python tests/tools/godot/icons/build_icons.py sheet items     the sheet of the talents and the equipment

The motifs are in motifs_active.py, motifs_passive.py and motifs_items.py, their building parts in parts.py. The colours of the elements
come from godot/data/abilities.json (ramps core, light, body, deep). Headless Chrome or Edge draws the SVG at twice the
size, Pillow brings it down. After a build of the symbols: python tests/tools/godot/run.py import
"""
import json
import os
import re
import subprocess
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
sys.path.insert(0, str(HERE))
from motifs_active import ACTIVE  # noqa: E402
from motifs_items import EQUIP, OTHER, STAGES, TALENTS  # noqa: E402
from motifs_passive import PASSIVE  # noqa: E402
from parts import flat  # noqa: E402

ASSETS = ROOT / "godot" / "assets" / "ui"
WORK = Path(os.environ.get("LOCALAPPDATA", str(ROOT.parent))) / "FirstGame-Tests" / "icons"
BROWSERS = [r"C:\Program Files\Google\Chrome\Application\chrome.exe", r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"]
SIZE = 128          # the largest a symbol is shown (the card of a choice)
CELL = 256
COLS = 14
BG = "#07060a"

DATA = json.loads((ROOT / "godot" / "data" / "abilities.json").read_text(encoding="utf-8"))
CAT = {int(k): e for k, e in DATA["catalog"].items()}
EL = [e["ramp"] for e in DATA["elements"]]
# as thin lines three ramps of the game lie too close to a neighbour: earth to light, ice and lightning to each other
EL[1] = ["#f2ffff", "#a6f4fb", "#35c6dc", "#12627c"]
EL[2] = ["#ffffff", "#c3d0ff", "#6a82ff", "#2f3fc0"]
EL[4] = ["#e6d3b8", "#b98f68", "#7a5233", "#43301f"]
STEEL = DATA["steel"]
LIFE = ["#fff0ea", "#ffb8ae", "#ee5a52", "#7a1a20"]
# ramps a layer may name; every other name (steel, gold, leather ...) takes the colour of the element: one colour a symbol
RAMPS = {"bone": ["#ffffff", "#e6e4dc", "#a8a49a", "#4c4a48"], "life": LIFE, "fire": EL[0], "ice": EL[1], "light": EL[5], "dark": EL[6]}
# the parts of the talent net (AREA_COL of talent_window.gd) and the rarities of the equipment (Gear.RARITY_COL)
AREA = {"fight": ["#fff0ea", "#ffbda6", "#e8694a", "#74240f"], "magic": ["#f0f6ff", "#b9d0ff", "#5f8cf5", "#233f94"],
        "move": ["#fff9e2", "#f8e3a0", "#e3b33c", "#74540f"], "survive": ["#f0fff2", "#b6f0c2", "#54c46e", "#1d6636"]}
TREE = {"k": STEEL, "m": ["#fbf4ff", "#dcc6ff", "#a06cf5", "#4a2596"]}
RARITY = [["#ffffff", "#dfe5ea", "#9aa4b0", "#4a525e"], ["#f0f6ff", "#a9cdff", "#4a8cff", "#1c3f96"],
          ["#fffbe6", "#ffe596", "#f0b830", "#80560c"], ["#fff2e4", "#ffc08a", "#ff7a1e", "#8a300a"]]
OWN = {301: LIFE, 309: LIFE, 312: LIFE}     # the three abilities without a form: life


def ramp_of(sid):
    e = CAT[sid]
    return OWN.get(sid) or (EL[e["form_el"]] if e.get("form_el") is not None else STEEL)


def mix(a, b, t):
    a, b = (tuple(int(c[i:i + 2], 16) for i in (1, 3, 5)) for c in (a, b))
    return "#%02x%02x%02x" % tuple(round(x + (y - x) * t) for x, y in zip(a, b))


def size_of(d):
    """Half the larger side of a path, roughly."""
    m = re.findall(r"a([\d.]+),([\d.]+)", d)
    if m:
        return max(float(v) for v in m[0])
    n = [float(v) for v in re.findall(r"-?\d+\.?\d*", d)]
    xs, ys = n[0::2], n[1::2]
    return max(max(xs) - min(xs), max(ys) - min(ys)) / 2


class Draw:
    def __init__(self, uid, ramp):
        self.uid, self.ramp, self.defs, self.n = uid, ramp, [], 0

    def tones(self, c):
        return dict(zip(("core", "light", "body", "deep"), RAMPS.get(c, self.ramp)))

    def path(self, e, fill="none", stroke="none", w=0.0, op=1.0):
        s = f' stroke="{stroke}" stroke-width="{w:.2f}" stroke-linecap="round" stroke-linejoin="round"' if stroke != "none" else ""
        return f'<path d="{e["d"]}"' + (f' transform="{e["tf"].strip()}"' if e["tf"] else "") + f' fill="{fill}"{s}' + (f' opacity="{op:.2f}"' if op < 1 else "") + "/>"

    def width(self, e, w):
        """The outline of a part drawn small stays readable, but gets a little finer."""
        return w / max(.05, e["sc"]) ** .8

    def body(self, ps):
        """One body: glow, bright outline, dark filling that hides what lies behind; pure lines glow through and through."""
        lines = all(p["k"] == "L" for p in ps)
        glow, rim, fill = [], [], []
        for p in ps:
            t, op = self.tones(p["c"]), p["op"]
            if lines:
                w = p["w"]
                glow.append(self.path(p, stroke=t["body"], w=w + self.width(p, 2.6), op=op * .95))
                rim.append(self.path(p, stroke=t["light"], w=w, op=op))
                fill.append(self.path(p, stroke=t["core"], w=w * .42, op=op))
                continue
            line = p["k"] == "L"
            w = p["w"] if line else 0.0
            glow.append(self.path(p, "none" if line else t["body"], t["body"], w + self.width(p, 6.0), op))
            rim.append(self.path(p, "none" if line else t["light"], t["light"], w + self.width(p, 3.5), op))
            rim.append(self.path(p, "none" if line else t["core"], t["core"], w + self.width(p, 1.8), op))
            dark = mix(BG, t["body"], .42 if p["hot"] else .17)
            fill.append(self.path(p, "none", dark, w) if line else self.path(p, dark))
        return f'<g filter="url(#{self.uid}g)">{"".join(glow)}</g>' + "".join(rim) + "".join(fill)

    def layer(self, e):
        if isinstance(e, list):
            return self.body(e)
        t, op = self.tones(e["c"]), e["op"]
        if e["k"] in "FL":
            return self.body([e])
        if e["k"] == "D":
            if e["t"] in ("ink", "deep"):
                return self.path(e, stroke=t["body"], w=max(e["w"], self.width(e, 1.3)), op=min(1, op + .15))
            return self.path(e, stroke=t[e["t"]], w=max(e["w"], self.width(e, 1.2)), op=op)
        if e["k"] == "G":
            self.n += 1
            g = f"{self.uid}s{self.n}"
            self.defs.append(f'<radialGradient id="{g}"><stop offset="0" stop-color="{t["core"]}"/><stop offset=".35" stop-color="{t[e["t"]]}" stop-opacity=".6"/>'
                             f'<stop offset="1" stop-color="{t["body"]}" stop-opacity="0"/></radialGradient>')
            tf = f' transform="{e["tf"].strip()}"' if e["tf"] else ""
            return f'<circle cx="{e["x"]}" cy="{e["y"]}" r="{e["r"]}"{tf} fill="url(#{g})" opacity="{op * .8:.2f}"/>'
        r = size_of(e["d"]) * e["sc"]
        if e["t"] == "ink":                      # a hole: black, its rim drawn when it is large enough to matter
            return self.path(e, BG, t["light"], self.width(e, 1.1), op) if op > .7 else self.path(e, "#000000", op=op * .6)
        if e["t"] == "deep":
            return self.path(e, t["deep"], op=op * .45)
        if op < .7:                              # a facet: a breath of light
            return self.path(e, t[e["t"]], op=op * .36)
        if r < 6.5:                              # an eye, a spark
            return f'<g filter="url(#{self.uid}g)">' + self.path(e, t["body"], t["body"], self.width(e, 2.4)) + "</g>" + self.path(e, t["core"])
        return self.path(e, t["body"], op=op * .4) + self.path(e, "none", t["light"], self.width(e, 1.2), op * .9)

    def bare(self, motif):
        """Without a ground: for a circle or a cell that has its own."""
        u = self.uid
        art = "".join(self.layer(e) for e in flat(motif))
        self.defs.append(f'<filter id="{u}g" x="-20" y="-20" width="140" height="140" filterUnits="userSpaceOnUse"><feGaussianBlur stdDeviation="1.9"/></filter>')
        return f"<defs>{''.join(self.defs)}</defs><g transform=\"translate(50,50) scale(.86) translate(-50,-50)\">{art}</g>"

    def picture(self, motif, active):
        core, light, body, deep = self.ramp
        u = self.uid
        art = "".join(self.layer(e) for e in flat(motif))
        self.defs += [f'<filter id="{u}g" x="-40%" y="-40%" width="180%" height="180%" filterUnits="objectBoundingBox"><feGaussianBlur stdDeviation="1.9"/></filter>'.replace(
                          'x="-40%" y="-40%" width="180%" height="180%" filterUnits="objectBoundingBox"', 'x="-20" y="-20" width="140" height="140" filterUnits="userSpaceOnUse"'),
                      f'<radialGradient id="{u}b" cx="50%" cy="50%" r="68%"><stop offset="0" stop-color="{deep}" stop-opacity=".62"/><stop offset="1" stop-color="{BG}" stop-opacity="0"/></radialGradient>',
                      f'<clipPath id="{u}c"><circle cx="50" cy="50" r="42.5"/></clipPath>']
        ground = f'<rect width="100" height="100" fill="{BG}"/>'
        if active:
            s = ground + f'<rect width="100" height="100" fill="url(#{u}b)"/><g transform="translate(50,50) scale(.93) translate(-50,-50)">{art}</g>'
        else:
            ring = '<circle cx="50" cy="50" r="44.5" fill="none" stroke="{}" stroke-width="{}"{}/>'
            s = (ground + f'<circle cx="50" cy="50" r="44" fill="url(#{u}b)"/><g clip-path="url(#{u}c)"><g transform="translate(50,50) scale(.76) translate(-50,-50)">{art}</g></g>'
                 + ring.format(body, 5, f' filter="url(#{u}g)"') + ring.format(light, 2.2, "") + ring.format(core, .9, ""))
        return f"<defs>{''.join(self.defs)}</defs>{s}"


def render(jobs):
    """jobs: [(key, svg)] -> {key: picture at CELL px with its transparency}."""
    browser = next((b for b in BROWSERS if os.path.exists(b)), None)
    if not browser:
        sys.exit("no Chrome or Edge found")
    WORK.mkdir(parents=True, exist_ok=True)
    cells = [f'<svg style="position:absolute;left:{k % COLS * CELL}px;top:{k // COLS * CELL}px" width="{CELL}" height="{CELL}" viewBox="0 0 100 100" '
             f'xmlns="http://www.w3.org/2000/svg">{svg}</svg>' for k, (_, svg) in enumerate(jobs)]
    w, h = CELL * COLS, CELL * ((len(jobs) + COLS - 1) // COLS)
    page, png = WORK / "page.html", WORK / "page.png"
    page.write_text(f'<!doctype html><html><body style="margin:0;width:{w}px;height:{h}px;position:relative">{"".join(cells)}</body></html>', encoding="utf-8")
    png.unlink(missing_ok=True)
    subprocess.run([browser, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--force-device-scale-factor=1", "--default-background-color=00000000",
                    f"--user-data-dir={WORK / 'profile'}", f"--window-size={w},{h}", f"--screenshot={png}", page.as_uri()], check=False, capture_output=True, timeout=300)
    im = Image.open(png).convert("RGBA")
    out = {key: im.crop((k % COLS * CELL, k // COLS * CELL, k % COLS * CELL + CELL, k // COLS * CELL + CELL)) for k, (key, _) in enumerate(jobs)}
    page.unlink()
    png.unlink()
    return out


def abilities(ids):
    jobs = []
    for sid in ids:
        active = CAT[sid]["type"] == 1
        jobs.append((sid, Draw(f"i{sid}", ramp_of(sid)).picture(ACTIVE[sid] if active else PASSIVE[sid], active)))
    return {k: im.convert("RGB") for k, im in render(jobs).items()}


def items():
    """{file name: picture}: the talents, the stages of the class trees, the equipment in every rarity."""
    net = json.loads((ROOT / "godot" / "data" / "talent_net.json").read_text(encoding="utf-8"))
    named = {n["id"]: n for n in net["nodes"] if n["kind"] in ("notable", "keystone")}
    stages = [s["id"] for tree in net["trees"].values() for s in tree]
    if set(named) != set(TALENTS) or set(stages) != set(STAGES):
        sys.exit(f"talents without a motif or motifs without a talent: {set(named) ^ set(TALENTS) | set(stages) ^ set(STAGES)}")
    jobs = [(f"tal_{k}", Draw(f"t{k}", LIFE if k in ("g_despair", "g_warbreath") else AREA.get(named[k]["area"], STEEL)).bare(m)) for k, m in TALENTS.items()]
    jobs += [(f"tal_{k}", Draw(f"s{k}", TREE[k[0]]).bare(m)) for k, m in STAGES.items()]
    jobs += [(f"tal_{k}", Draw(f"o{k}", AREA["survive"]).bare(m)) for k, m in OTHER.items()]
    jobs += [(f"eqi_{k}_{r}", Draw(f"e{k}{r}", RARITY[r]).bare(m)) for k, m in EQUIP.items() for r in range(4)]
    return render(jobs)


def order():
    """Every ability: form after form, steel first, then the elements; at the end the three without a form."""
    forms = [401 + k for k in range(10)] + [501 + k for k in range(5)]
    out = []
    for f in forms:
        out += [f] + sorted((i for i, e in CAT.items() if e.get("form") == f and i != f), key=lambda i: CAT[i]["form_el"])
    return out + sorted(set(CAT) - set(out))


def sheet(pics, path, cols=8, big=200, name=lambda k: f"{k} {CAT[k]['title']}"):
    f = ImageFont.truetype("arialbd.ttf", 15)
    ids = list(pics)
    rows = (len(ids) + cols - 1) // cols
    im = Image.new("RGB", (cols * (big + 14) + 14, rows * (big + 40) + 14), (24, 22, 28))
    d = ImageDraw.Draw(im)
    for k, sid in enumerate(ids):
        x, y = 14 + k % cols * (big + 14), 14 + k // cols * (big + 40)
        p = pics[sid].convert("RGBA").resize((big, big), Image.LANCZOS)
        im.paste(p, (x, y), p)
        d.text((x, y + big + 5), name(sid), font=f, fill=(222, 206, 170))
    im.save(path)
    print(path, im.size)


def mipmaps(path):
    """The import of a symbol makes smaller copies: it is shown from 30 to 128 px. Godot keeps the setting."""
    if path.exists():
        s = path.read_text(encoding="utf-8").replace("mipmaps/generate=false", "mipmaps/generate=true")
    else:
        s = '[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\nmipmaps/generate=true\n'
    path.write_text(s, encoding="utf-8", newline="\n")


def main():
    args = sys.argv[1:]
    if args == ["sheet", "items"]:
        sheet(items(), WORK / "items.png", 10, 150, str)
        return 0
    only = [int(a) for a in args if a.isdigit()]
    ids = only or order()
    missing = [i for i in ids if i not in ACTIVE and i not in PASSIVE]
    if missing:
        print("without a motif:", missing)
        ids = [i for i in ids if i not in missing]
    pics = abilities(ids)
    if "sheet" in args:
        for n in range(0, len(ids), 40):
            sheet({i: pics[i] for i in ids[n:n + 40]}, WORK / f"sheet_{n // 40 + 1}.png")
        return 0
    files = {f"icon_ab_{sid}": im for sid, im in pics.items()}
    if not only:
        files |= items()
    for name, im in files.items():
        png = ASSETS / f"{name}.png"
        im.resize((SIZE, SIZE), Image.LANCZOS).save(png, optimize=True)
        mipmaps(png.with_name(png.name + ".import"))
    print(f"{len(files)} symbols -> {ASSETS}")
    return 1 if missing else 0


if __name__ == "__main__":
    sys.exit(main())
