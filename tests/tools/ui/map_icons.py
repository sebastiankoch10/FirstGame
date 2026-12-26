"""Symbols of the map of a run (user 26.12.2026: "die Icons muessen besser werden", "das Icon soll sich aendern"): small
painted objects with a dark rim that read at 22 px on the minimap and at 46 px on the map over the game. Every place has
two pictures: what still waits is whole, coloured and lit; what is done is another shape (the chest open and empty, the
flame out, the crystal broken), grey, with a green tick. What closed for good carries a lock.

    python tests/tools/ui/map_icons.py            all symbols -> godot/assets/ui/map_<name>.png (128 px)
    python tests/tools/ui/map_icons.py sheet      only a sheet: %LOCALAPPDATA%/FirstGame-Tests/icons/map_icons.png

map_gate, map_pin and map_dot are white: the game gives them their colour. Headless Chrome or Edge draws the SVG, as in
tests/tools/godot/icons/build_icons.py. After a build: python tests/tools/godot/run.py import
"""
import os
import subprocess
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[3]
ASSETS = ROOT / "godot" / "assets" / "ui"
WORK = Path(os.environ.get("LOCALAPPDATA", str(ROOT.parent))) / "FirstGame-Tests" / "icons"
BROWSERS = [r"C:\Program Files\Google\Chrome\Application\chrome.exe", r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"]
SIZE = 128
CELL = 256
COLS = 9

GRADS = {
    "gold": ("#fff0b8", "#e0a53a", "#7a4a12"), "wood": ("#c98a4e", "#8a5128", "#4a2712"), "stone": ("#e3e6ee", "#9aa3b4", "#4c5466"),
    "dark": ("#3a3f4d", "#1d202b", "#0d0e15"), "red": ("#ffb59a", "#d8432f", "#6c1414"), "blue": ("#dcf6ff", "#4aa9f0", "#174a9c"),
    "teal": ("#e2fffb", "#3fc6cf", "#0f5a72"), "violet": ("#fbeaff", "#b16cf4", "#4b1d92"), "steel": ("#f6f9ff", "#aab6ca", "#525d74"),
    "cloth": ("#f3dcae", "#c98f4c", "#6e4320"), "fire": ("#fff6c8", "#ffab35", "#d8431a"), "bone": ("#fffaf0", "#d9cdb4", "#83745a"),
    "white": ("#ffffff", "#ffffff", "#dfe3ec")}


def f(name):
    return f"url(#{name})"


def p(d, fill, extra=""):
    return f'<path d="{d}" fill="{fill}" {extra}/>'


def ln(d, col, w, extra=""):
    return f'<path d="{d}" fill="none" stroke="{col}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round" {extra}/>'


def el(x, y, rx, ry, fill, extra=""):
    return f'<ellipse cx="{x}" cy="{y}" rx="{rx}" ry="{ry}" fill="{fill}" {extra}/>'


def sword(turn, hilt="gold"):
    return (f'<g transform="rotate({turn} 32 32)">' + p("M32 3 L36 9 L35 40 L29 40 L28 9 Z", f("steel")) + ln("M32 7 L32 39", "#ffffff", 1.2, 'opacity=".8"')
            + p("M22 40 H42 V45 H22 Z", f(hilt)) + p("M30 45 H34 V55 H30 Z", f("wood")) + el(32, 57, 3.4, 3.4, f(hilt)) + "</g>")


def flame(x, y, s, col="fire", core="#fffbe0"):
    return (f'<g transform="translate({x} {y}) scale({s})">' + p("M0 -22 C4 -13 12 -9 11 1 C10 8 5 11 0 11 C-6 11 -11 7 -10.5 0 C-10 -5 -6 -6 -6 -12 C-3 -10 -2 -8 -2 -6 C1 -10 1 -16 0 -22 Z", f(col))
            + p("M1 -8 C3 -3 6 -1 5 4 C4 8 2 9 0 9 C-3 9 -5 7 -5 4 C-5 0 0 -1 1 -8 Z", core) + "</g>")


def chest(done):
    if done:         # the lid thrown back, nothing inside
        return (p("M13 25 L17 8 H47 L51 25 Z", f("wood")) + ln("M15 24 L18.5 10 H45.5 L49 24", "#e0a53a", 2.6) + p("M11 25 H53 V37 H11 Z", "#0a0708")
                + p("M9 33 H55 V54 H9 Z", f("wood")) + p("M9 33 H55 V37.5 H9 Z", f("gold")) + p("M17 33 H22 V54 H17 Z M42 33 H47 V54 H42 Z", f("gold")))
    return (p("M9 30 C9 16 16 11 24 11 H40 C48 11 55 16 55 30 Z", f("wood")) + p("M9 32 H55 V54 H9 Z", f("wood")) + ln("M13 20 C16 15 20 14 25 14 H39", "#f0c08a", 1.8, 'opacity=".7"')
            + p("M9 28.5 H55 V35 H9 Z", f("gold")) + p("M16 12.6 L21.5 11 V54 H16 Z M42.5 11 L48 12.6 V54 H42.5 Z", f("gold"))
            + p("M26 25 H38 V41 L32 45 L26 41 Z", f("gold")) + el(32, 32.5, 2.8, 2.8, "#1a0f06") + p("M30.6 33 H33.4 L34.2 39 H29.8 Z", "#1a0f06"))


def ruin(done):
    s = p("M6 54 H58 V59 H6 Z", f("stone"))
    if done:         # the lintel has come down, the doorway is dark
        return (s + p("M11 24 L22 21 V54 H11 Z", f("stone")) + p("M42 32 L53 35 V54 H42 Z", f("stone")) + p("M20 47 L46 36 L49 43 L24 54 Z", f("stone"))
                + ln("M15 29 V48 M47 40 V50", "#4c5466", 1.8))
    return (p("M22 24 H42 V54 H22 Z", f("fire")) + p("M26 30 H38 V54 H26 Z", "#fff3c0") + s + p("M10 20 H22 V54 H10 Z M42 20 H54 V54 H42 Z", f("stone"))
            + p("M5 10 L18 8 L24 11 L38 7.5 L59 11 V21 H5 Z", f("stone")) + ln("M14 26 V48 M18 26 V48 M46 26 V48 M50 26 V48", "#4c5466", 1.6) + ln("M8 14 H54", "#ffffff", 1.4, 'opacity=".6"'))


def guard(done):
    helm = (p("M14 30 C14 15 22 9 32 9 C42 9 50 15 50 30 L48 45 L39 56 H25 L16 45 Z", f("steel")) + p("M30 9 H34 L35 32 L32 40 L29 32 Z", f("gold"))
            + p("M14 24 C5 22 2 13 5 4 C8 13 13 15 18 16 Z M50 24 C59 22 62 13 59 4 C56 13 51 15 46 16 Z", f("bone")))
    if done:         # the helmet split, its eyes out
        return ('<g transform="rotate(-9 32 34)">' + helm + p("M18 28 L29 33 L28 39 L19 36 Z M46 28 L35 33 L36 39 L45 36 Z", "#0d0e15")
                + ln("M37 9 L33 19 L39 26 L34 35 L38 44 L35 56", "#0a0a10", 3.4) + "</g>")
    return (helm + p("M18 28 L29 33 L28 39 L19 36 Z M46 28 L35 33 L36 39 L45 36 Z", "#1a0606") + p("M20 30.5 L28 34.4 L27 37 L21 34.8 Z M44 30.5 L36 34.4 L37 37 L43 34.8 Z", "#ff4a2e")
            + ln("M27 47 V52 M32 47 V54 M37 47 V52", "#2a3040", 2.4))


def altar(done):
    s = (p("M10 53 H54 V59 H10 Z", f("stone")) + p("M20 37 H44 L46 53 H18 Z", f("stone")) + p("M12 29 H52 L47 38 H17 Z", f("stone")) + ln("M15 31.5 H48", "#ffffff", 1.4, 'opacity=".6"')
         + p("M32 40 L36 46 L32 52 L28 46 Z", "#2c3344" if done else f("blue")))
    if done:         # the flame is out: a thread of smoke
        return s + ln("M32 27 C27 22 37 18 32 13 C29 10 31 7 33 5", "#c4cad6", 2.6, 'opacity=".85"')
    return s + flame(32, 20, .92, "blue", "#f4fdff")


def spring(done):
    bowl = p("M7 36 H57 C56 50 46 58 32 58 C18 58 8 50 7 36 Z", f("stone")) + el(32, 36, 25, 7.5, f("stone"))
    if done:         # the basin is dry
        return bowl + el(32, 36.5, 19, 4.4, "#2b303d") + ln("M22 42 L26 48 L23 53 M42 44 L39 50", "#3a4152", 2)
    return (bowl + el(32, 36, 21, 5.4, f("blue")) + p("M32 3 C37 13 43 18 43 25 C43 31.5 38 35 32 35 C26 35 21 31.5 21 25 C21 18 27 13 32 3 Z", f("blue"))
            + ln("M27 25 C27 28 29 30.5 32 31", "#ffffff", 2.2, 'opacity=".9"') + ln("M14 44 C17 50 24 53 32 53", "#ffffff", 1.4, 'opacity=".45"'))


def shrine(done):
    base = p("M14 56 L20 48 H44 L50 56 V60 H14 Z", f("stone"))
    if done:         # only the stump of the crystal still stands
        return (base + p("M22 40 L27 30 L32 36 L38 26 L42 40 L37 50 H27 Z", f("violet")) + p("M47 38 L53 35 L56 42 L50 46 Z", f("violet")) + p("M8 42 L14 37 L16 45 L11 48 Z", f("violet")))
    return (base + p("M32 3 L45 21 L41 42 L32 50 L23 42 L19 21 Z", f("violet")) + p("M32 3 L32 50 L23 42 L19 21 Z", "#ffffff", 'opacity=".28"') + p("M32 3 L36 21 L32 50 L28 21 Z", "#ffffff", 'opacity=".45"')
            + p("M9 28 L14 22 L18 30 L13 37 Z M55 28 L50 22 L46 30 L51 37 Z", f("violet")))


def camp(done):
    if done:         # struck: the poles bare, the fire out
        return (ln("M14 54 L38 12 M44 54 L22 12", "#c9a27a", 5.5) + p("M8 55 C14 46 24 50 30 47 C38 44 46 48 56 55 Z", f("cloth")) + ln("M16 52 C22 49 30 53 40 50", "#6e4320", 1.8))
    return (p("M26 8 L52 54 H4 Z", f("cloth")) + p("M26 8 L34 54 H14 Z", "#2a150a") + p("M26 8 L20 54 H4 Z", "#ffffff", 'opacity=".22"') + ln("M22 3 L28 13 M30 3 L24 13", "#8a5128", 2.8)
            + ln("M40 57 L56 52 M42 52 L57 57", "#8a5128", 3.6) + flame(49, 45, .72))


def arena(done):
    ring = '<circle cx="32" cy="32" r="{}" fill="none" stroke="{}" stroke-width="{}"/>'
    s = ('<circle cx="32" cy="32" r="27" fill="%s"/>' % ("#23262f" if done else "#3a0d0c") + ring.format(26.5, f("stone") if done else f("red"), 5.5)
         + "".join(f'<rect x="29.5" y="2" width="5" height="7" rx="1" fill="{f("stone")}" transform="rotate({a} 32 32)"/>' for a in range(0, 360, 45)))
    if done:         # the winner's wreath
        leaf = "M0 -6 C4 -4 4 3 0 6 C-4 3 -4 -4 0 -6 Z"
        for a in range(30, 151, 24):
            for k in (1, -1):
                s += f'<g transform="translate({32 + k * 14.5 * __import__("math").sin(__import__("math").radians(a)):.2f} {32 - 14.5 * __import__("math").cos(__import__("math").radians(a)):.2f}) rotate({k * (a + 62)})">' + p(leaf, f("gold")) + "</g>"
        return s
    return s + f'<g transform="translate(32 32) scale(.78) translate(-32 -31)">{sword(45)}{sword(-45)}</g>'


def wave(done):
    stone = p("M25 50 L27 20 L33 12 L39 22 L41 50 Z", f("stone")) + ln("M29 24 L32 17", "#ffffff", 1.6, 'opacity=".7"')
    if done:         # the circle is quiet: the stone fallen, the rings gone
        return el(32, 48, 26, 9, f("stone")) + el(32, 47, 20, 6, "#1d202b") + f'<g transform="rotate(64 32 40) translate(0 4)">{stone}</g>'
    arc = "M{} {} A{} {} 0 0 {} {} {}"
    s = el(32, 49, 28, 10, f("teal")) + el(32, 49, 21.5, 7, "#07303c") + el(32, 49, 15, 4.6, f("teal")) + stone + p("M31 30 H35 L36 42 H30 Z", "#b8fbff")
    for r in (13, 21):
        s += ln(arc.format(32 - r, 32, r, r, 1, 32 - r * .5, 32 - r * .87), "#9ff4f7", 3.2) + ln(arc.format(32 + r, 32, r, r, 0, 32 + r * .5, 32 - r * .87), "#9ff4f7", 3.2)
    return s


def way(opened):
    """The way to the next stage: an arch with violet light; shut it glimmers behind bars, open it burns."""
    frame = (p("M8 58 V28 C8 13 18 4 32 4 C46 4 56 13 56 28 V58 H45 V29 C45 20 40 14.5 32 14.5 C24 14.5 19 20 19 29 V58 Z", f("stone"))
             + p("M28 3 H36 L38 16 H26 Z", f("gold")) + p("M5 55 H22 V60 H5 Z M42 55 H59 V60 H42 Z", f("stone")) + ln("M12 50 V29 C12 18 19 9 29 8", "#ffffff", 1.5, 'opacity=".55"'))
    hole = "M19 58 V29 C19 20 24 14.5 32 14.5 C40 14.5 45 20 45 29 V58 Z"
    if opened:
        return (p(hole, f("violet")) + ln("M32 24 C40 26 40 38 32 39 C25 40 24 31 30 30 C34 30 34 35 32 35", "#ffffff", 2.6) + ln("M23 34 C22 44 27 50 34 49 C40 48 42 42 41 36", "#f3dcff", 2) + frame)
    return p(hole, "#2a1450") + p(hole, f("violet"), 'opacity=".45"') + ln("M25.5 20 V57 M32 16 V57 M38.5 20 V57 M20 32 H44 M20 45 H44", "#14101f", 3.4) + frame


def boss():
    return (p("M32 2 L62 32 L32 62 L2 32 Z", f("gold")) + p("M32 7.5 L56.5 32 L32 56.5 L7.5 32 Z", "#2a0b0a")
            + p("M19 24 C13 21 12 15 14 10 C17 15 21 16 25 17 Z M45 24 C51 21 52 15 50 10 C47 15 43 16 39 17 Z", f("bone"))
            + p("M18 29 C18 20 24 16 32 16 C40 16 46 20 46 29 C46 35 43 37 41 39 V46 H23 V39 C21 37 18 35 18 29 Z", f("bone"))
            + p("M22 28 L30 31 L28 36 L23 35 Z M42 28 L34 31 L36 36 L41 35 Z", "#ff3b22") + p("M32 35 L34.4 40 H29.6 Z", "#2a0b0a") + ln("M27.5 42 V46 M32 42 V46 M36.5 42 V46", "#3a2a1c", 1.8))


def hero():
    return p("M32 5 L55 55 L32 43 L9 55 Z", f("steel")) + p("M32 5 L32 43 L9 55 Z", "#ffffff", 'opacity=".55"') + p("M32 21 L42 45 L32 39.5 L22 45 Z", "#3aa0ff")


def gate():
    """An opening to the next square: two arrow heads, pointing up."""
    return p("M32 8 L54 30 L46 36 L32 22 L18 36 L10 30 Z", f("white")) + p("M32 30 L54 52 L46 58 L32 44 L18 58 L10 52 Z", f("white"), 'opacity=".72"')


def pin():
    return p("M32 61 C28 48 13 38 13 22 C13 11 21 3 32 3 C43 3 51 11 51 22 C51 38 36 48 32 61 Z", f("white")) + el(32, 22, 8.5, 8.5, "#0b0910") + ln("M19 21 C19 14 24 9 30 8.5", "#ffffff", 2.4)


def dot():
    return p("M32 14 L50 32 L32 50 L14 32 Z", f("white"))


TICK = ('<g transform="translate(47 48)"><circle r="14.5" fill="#07060b"/><circle r="12" fill="#2fae62"/><circle r="12" fill="none" stroke="#b9f7cd" stroke-width="1.6"/>'
        '<path d="M-5.8 .4 L-1.6 4.8 L6.2 -4.6" fill="none" stroke="#fff" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/></g>')
LOCK = ('<g transform="translate(47 48)"><circle r="14.5" fill="#07060b"/><circle r="12" fill="#7a2222"/><circle r="12" fill="none" stroke="#ffb7a8" stroke-width="1.6"/>'
        '<path d="M-3.6 -1 V-4 A3.6 3.6 0 0 1 3.6 -4 V-1" fill="none" stroke="#fff" stroke-width="2.4"/><rect x="-5.6" y="-1.4" width="11.2" height="8.4" rx="1.4" fill="#fff"/></g>')

#      name: (art, state, colour of its light)
PLACES = {"chest": (chest, "#ffc24a"), "ruin": (ruin, "#ffb04a"), "guard": (guard, "#ff5236"), "altar": (altar, "#6cc4ff"), "spring": (spring, "#58b8ff"),
          "shrine": (shrine, "#c388ff"), "camp": (camp, "#ff9d3c"), "arena": (arena, "#ff5236"), "wave": (wave, "#54e0e8")}


def symbols():
    out = {}
    for k, (fn, light) in PLACES.items():
        out[k] = (fn(False), "open", light)
        out[k + "_done"] = (fn(True), "done", "")
    for k in ("arena", "wave"):
        out[k + "_shut"] = (PLACES[k][0](False), "shut", "")
    out["way"] = (way(False), "open", "#8a5fd0")
    out["way_open"] = (way(True), "open", "#b878ff")
    out["boss"] = (boss(), "open", "#ff6a3a")
    out["hero"] = (hero(), "open", "#5ab4ff")
    out["gate"] = (gate(), "plain", "")
    out["pin"] = (pin(), "plain", "")
    out["dot"] = (dot(), "plain", "")
    return out


def picture(uid, art, state, light):
    defs = "".join(f'<linearGradient id="{uid}{n}" x1=".25" y1="0" x2=".7" y2="1"><stop offset="0" stop-color="{a}"/><stop offset=".5" stop-color="{b}"/><stop offset="1" stop-color="{c}"/></linearGradient>'
                   for n, (a, b, c) in GRADS.items())
    art = art.replace("url(#", f"url(#{uid}")
    grey = '<feColorMatrix in="SourceGraphic" type="saturate" values=".12" result="s"/><feComponentTransfer in="s" result="art"><feFuncR type="linear" slope="1.12"/><feFuncG type="linear" slope="1.14"/><feFuncB type="linear" slope="1.22"/></feComponentTransfer>'
    glow = f'<feMorphology in="SourceAlpha" operator="dilate" radius="2.6" result="g0"/><feGaussianBlur in="g0" stdDeviation="3.4" result="g1"/><feFlood flood-color="{light}" flood-opacity=".95"/><feComposite in2="g1" operator="in" result="glow"/>'
    flt = (f'<filter id="{uid}F" x="-20" y="-20" width="104" height="104" filterUnits="userSpaceOnUse" color-interpolation-filters="sRGB">'
           + (grey if state in ("done", "shut") else '<feOffset in="SourceGraphic" result="art"/>') + (glow if state == "open" else "")
           + '<feMorphology in="SourceAlpha" operator="dilate" radius="2.4" result="o"/><feGaussianBlur in="o" stdDeviation=".45" result="o2"/><feFlood flood-color="#07060b"/><feComposite in2="o2" operator="in" result="rim"/>'
           + "<feMerge>" + ('<feMergeNode in="glow"/>' if state == "open" else "") + '<feMergeNode in="rim"/><feMergeNode in="art"/></feMerge></filter>')
    badge = {"done": TICK, "shut": LOCK}.get(state, "")
    return f'<defs>{defs}{flt}</defs><g transform="translate(32 32) scale(.8) translate(-32 -32)"><g filter="url(#{uid}F)">{art}</g>{badge}</g>'


def render(jobs):
    browser = next((b for b in BROWSERS if os.path.exists(b)), None)
    if not browser:
        sys.exit("no Chrome or Edge found")
    WORK.mkdir(parents=True, exist_ok=True)
    w, h = CELL * COLS, CELL * ((len(jobs) + COLS - 1) // COLS)
    cells = [f'<svg style="position:absolute;left:{k % COLS * CELL}px;top:{k // COLS * CELL}px" width="{CELL}" height="{CELL}" viewBox="0 0 64 64" xmlns="http://www.w3.org/2000/svg">{s}</svg>'
             for k, (_, s) in enumerate(jobs)]
    page, png = WORK / "map_page.html", WORK / "map_page.png"
    page.write_text(f'<!doctype html><html><body style="margin:0;width:{w}px;height:{h}px;position:relative">{"".join(cells)}</body></html>', encoding="utf-8")
    png.unlink(missing_ok=True)
    subprocess.run([browser, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--force-device-scale-factor=1", "--default-background-color=00000000",
                    f"--user-data-dir={WORK / 'profile_map'}", f"--window-size={w},{h}", f"--screenshot={png}", page.as_uri()], check=False, capture_output=True, timeout=120)
    im = Image.open(png).convert("RGBA")
    out = {k: im.crop((i % COLS * CELL, i // COLS * CELL, i % COLS * CELL + CELL, i // COLS * CELL + CELL)) for i, (k, _) in enumerate(jobs)}
    page.unlink()
    png.unlink()
    return out


def sheet(pics):
    """Every symbol large and in the two sizes of the game, on a dark and on a bright ground."""
    names = list(PLACES)
    W, H = 150, 218
    im = Image.new("RGB", (W * 9, H * 3 + 10), "#12141b")
    d = ImageDraw.Draw(im)
    font = ImageFont.truetype("arial.ttf", 15)
    rest = [k for k in pics if k.split("_")[0] not in PLACES or k.endswith("_shut")]
    for row, keys in enumerate((names, [n + "_done" for n in names], rest)):
        for i, k in enumerate(keys):
            x, y = i * W, row * H
            d.rectangle((x + 78, y + 128, x + W - 6, y + 188), fill="#b99d6c")
            for px, py, s in ((x + 11, y + 2, 128), (x + 8, y + 134, 46), (x + 54, y + 146, 24), (x + 80, y + 134, 46), (x + 122, y + 146, 24)):
                t = pics[k].resize((s, s), Image.LANCZOS)
                im.paste(t, (px, py), t)
            d.text((x + W / 2, y + 202), k, font=font, fill="#c8cedb", anchor="mm")
    out = WORK / "map_icons.png"
    im.save(out)
    print(out)


def main():
    pics = render([(k, picture(f"m{i}_", *v)) for i, (k, v) in enumerate(symbols().items())])
    sheet(pics)
    if "sheet" in sys.argv[1:]:
        return
    for k, im in pics.items():
        im.resize((SIZE, SIZE), Image.LANCZOS).save(ASSETS / f"map_{k}.png")
        imp = ASSETS / f"map_{k}.png.import"
        if not imp.exists():                     # drawn far smaller than stored: with mipmaps; Godot fills in the rest
            imp.write_text('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\nmipmaps/generate=true\n', encoding="utf-8", newline="\n")
    print(len(pics), "symbols ->", ASSETS)


if __name__ == "__main__":
    main()
