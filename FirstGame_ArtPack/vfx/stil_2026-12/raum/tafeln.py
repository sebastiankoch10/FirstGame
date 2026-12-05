"""Compatible 4 × 6 source sheets for the four missing class effects."""

from functools import lru_cache
import json
from math import cos, pi, sin, tau
from pathlib import Path
from random import Random

import numpy as np
from PIL import Image

from faehigkeiten import arrow
from raster import Bild, NEAREST, RAMPE, art_crops, band, contour, quantize, translated


ROOT = Path(__file__).parents[2] / "attacken_2026-12" / "nachtrag"
CELL = 96
ORIGIN = (48, 62)
ROWS = ("neutral", "feuer", "eis", "blitz")
TABLE = {
    "arkanistin_hit9": "Kometenfall",
    "waldlaeufer_hit4": "Pfeilhagel",
    "waldlaeufer_entladung": "Pfeilregen",
    "samurai_makellos": "Schattenhülle, Flammenhülle, Zeitstillstand, Blitzschritt",
}


def variants():
    return tuple(TABLE)


@lru_cache(maxsize=24)
def source(name, row):
    return art_crops(ROOT / f"quelle_{name}.png", 4)[row]


def figureless_source(im, name, row, x, y, w, h, opacity=1):
    raw = source(name, row)
    a = np.array(raw.resize((max(2, round(w)), max(2, round(h))), Image.Resampling.LANCZOS))
    a[a[..., 3] < 139] = 0
    a[..., 3] = np.round(a[..., 3] * opacity)
    art = quantize(Image.fromarray(a))
    im.paste("kern", art, x - art.width / 2, y - art.height / 2)


def fractures(im, x, y, spread, row, frame):
    rng = Random(749 + row * 53)
    for i in range(7 + row):
        a = i / (7 + row) * tau + rng.uniform(-.26, .26)
        dx = cos(a) * spread * rng.uniform(.53, 1)
        dy = sin(a) * spread * rng.uniform(.46, 1) * .63
        path = [(x + dx * .16, y + dy * .11), (x + dx * .47 - dy * .08, y + dy * .55),
                (x + dx * .7, y + dy * .7), (x + dx, y + dy)]
        if row == 2:
            im.poly("naehe", [path[1], (path[2][0] - 3, path[2][1] - 2), path[3],
                             (path[2][0] + 1, path[2][1] + 2)], (188, 152, 112, 80)[frame])
        elif row == 3:
            im.line("naehe", path, (224, 188, 112, 80)[frame], alpha=(255, 218, 172, 125)[frame])
            if frame < 2:
                im.line("naehe", path[1:3] + [(path[2][0] + 2, path[2][1] - 4)], 152)
        else:
            band(im, "naehe", path, 1.4 + (row > 0) * 1.2, (188, 152, 112, 80)[frame],
                 alpha=(255, 210, 178, 126)[frame])


def comet(im, key, r, f):
    if f <= 2:
        x, y = ((-15, -29), (-7, -16), (4, -7))[f]
        figureless_source(im, key, r, x, y, (42, 48, 53)[f], (41, 47, 44)[f], (0.78, .93, 1)[f])
    if f >= 2:
        stage = f - 2
        size = (24, 35, 40, 42)[stage]
        for i in range(4):
            x = (i - 1.5) * size * .29
            y = (-1) ** i * i * 1.9
            pts = contour(size * .31, 4.5, 202 + i + r, 9)
            im.poly("ferne", translated(pts, x, y), (80, 48, 48, 24)[stage],
                    (242, 206, 166, 112)[stage])
        fractures(im, 0, 0, size, r, stage)
        if r == 1 and stage <= 2:
            for i in range(4):
                x = (i - 1.5) * 9
                band(im, "naehe", [(x, 0), (x - 3, -8), (x + 4, -14 + stage * 3)], 3, 152)


def arrow_drops(im, key, r, f, large):
    count = 7 if large else 4
    rng = Random(170 if large else 83)
    spread = 29 if large else 22
    for i in range(count):
        x = rng.uniform(-spread, spread)
        y = rng.uniform(-9, 13)
        t = f - (.33 if i % 3 == 0 else .03) * (i % 3)
        fall = min(0, -24 + 14 * t)
        tip = (x + fall * .23, y + fall)
        if t < 2.8:
            angle = pi * (.37 + .043 * (i % 3))
            arrow(im, tip, angle, (20 + 2 * (i % 3)) if large else 19, .45 * ((i % 3) - 1),
                  tone=(r != 2), trail=0 < t < 1.9)
        if f == 2 or (f == 3 and i % 2 == 0):
            for n in range(3 + r):
                px = x + (-1) ** n * (2 + 2 * n)
                py = y - rng.uniform(-1, 4)
                tone = (112, 188, 152, 224)[r]
                im.line("naehe", [(x, y), (px, py)], tone, alpha=192)
        if f >= 3:
            stage = f - 3
            im.poly("ferne", translated(contour(5 + stage * 2, 1.6, 2350 + i, 8), x, y), 80,
                    (198, 129, 83)[stage])
    if f < 3:
        figureless_source(im, key, r, -5 + f * 3, -37 + f * 13, 30 if large else 21, 21, .78)
    elif large:
        fractures(im, 0, 2, 26 + 3 * f, r, f - 2)


def makellos(im, key, r, f):
    if r in (0, 1):
        spread = (15, 22, 29, 33, 35, 36)[f]
        for j in range(5 + r):
            p = (f / 6 + j * .172) * tau
            h = 20 + j * 2.5
            trajectory = [(spread * sin(p + t * 1.82) * (.75 + .08 * j),
                           7 - t * h + 4 * cos(p + t)) for t in (0, .13, .27, .38, .52, .66, .82, 1)]
            band(im, "ferne" if j % 3 == 0 else "naehe", trajectory, 1.7 + .6 * r,
                 (80, 112, 152, 188, 112, 80)[f], alpha=(150, 203, 249, 218, 164, 112)[f])
        figureless_source(im, key, r, 0, -7, spread * 1.5, 20 + spread * .32, (0.58, .78, 1, .84, .72, .46)[f])
    elif r == 2:
        size = (14, 27, 38, 40, 42, 43)[f]
        fractures(im, 1, -8, size, r, min(f, 3))
        figureless_source(im, key, r, 0, -12, size * 1.4, size * .75, .86 if f < 4 else .48)
    else:
        for i in range(4):
            x = -37 + ((10 * f + i * 15) % 42)
            path = [(x, -3 - i * 3), (x + 12, -9 - i * 3), (x + 9, -5 - i * 3),
                    (x + 28, -10 - i * 2), (x + 24, -6 - i * 2), (x + 34, -9 - i * 3)]
            im.line("ferne" if i % 2 else "naehe", path, 152 if i % 2 else 224,
                    alpha=(150, 218, 247, 215, 159, 119)[f])
        figureless_source(im, key, r, -9 + f * 4, -9, 49, 26, .87 if f < 4 else .52)


def write_board(key):
    side = CELL * 2
    board = Image.new("RGBA", (side * 6, side * 4))
    for r in range(4):
        for f in range(6):
            im = Bild(CELL, ORIGIN, ("ferne", "kern", "naehe"))
            if key == "arkanistin_hit9":
                comet(im, key, r, f)
            elif key == "samurai_makellos":
                makellos(im, key, r, f)
            else:
                arrow_drops(im, key, r, f, key.endswith("_entladung"))
            tile = Image.new("RGBA", (CELL, CELL))
            for layer in im.layers.values():
                tile = Image.alpha_composite(tile, layer)
            board.paste(quantize(tile).resize((side, side), NEAREST), (f * side, r * side))
    board.save(ROOT / (key + ".png"), compress_level=7)


def checkboard(key):
    path = ROOT / (key + ".png")
    if not path.is_file():
        return [f"{path.name} fehlt"]
    im = Image.open(path)
    side = CELL * 2
    if im.mode != "RGBA" or im.size != (side * 6, side * 4):
        return [f"{path.name}: Modus oder Maße"]
    failures = []
    for r in range(4):
        for c in range(6):
            tile = np.asarray(im.crop((c * side, r * side, (c + 1) * side, (r + 1) * side)))
            alpha = tile[..., 3] > 0
            if not alpha.any() or np.any(tile[~alpha]):
                failures.append(f"{key} Zeile {r + 1} Spalte {c + 1}: Alpha")
            elif not (np.array_equal(tile[::2, ::2], tile[1::2, ::2]) and np.array_equal(tile[:, ::2], tile[:, 1::2])):
                failures.append(f"{key} Zeile {r + 1} Spalte {c + 1}: Raster")
            elif alpha[:2].any() or alpha[-2:].any() or alpha[:, :2].any() or alpha[:, -2:].any():
                failures.append(f"{key} Zeile {r + 1} Spalte {c + 1}: Zellkante")
            elif not (np.array_equal(tile[...,0], tile[...,1]) and np.array_equal(tile[...,1], tile[...,2])
                      and np.isin(tile[alpha, 0], RAMPE).all()):
                failures.append(f"{key} Zeile {r + 1} Spalte {c + 1}: Grautreppe")
    return failures


def build_and_verify(build):
    if build:
        for key in TABLE:
            write_board(key)
    findings = [error for key in TABLE for error in checkboard(key)]
    if build and not findings:
        manifest = ROOT / "lieferung.json"
        data = json.loads(manifest.read_text(encoding="utf-8-sig"))
        data.update({
            "zelle_dateipixel": [CELL * 2] * 2,
            "ansatz_dateipixel": [x * 2 for x in ORIGIN],
            "dateipixel_pro_welteinheit": 2,
            "zeilen": list(ROWS),
            "zeitspalten": 6,
            "trefferspalte_1basiert": 3,
            "tafeln": TABLE,
        })
        manifest.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        notes = [
            "# Vier Auto-Hit-Tafeln – Nachtrag 06.12.2026",
            "",
            "PNG RGBA, vier Elementzeilen (neutral, Feuer, Eis, Blitz), sechs Zeitspalten. "
            "Zellen 192 × 192 Dateipixel, Ursprung 96/124, Trefferbild Spalte 3. "
            "Jedes Kunstpixel belegt 2 × 2 Dateipixel. Die Elementformen unterscheiden sich im Detail "
            "und liegen auf derselben Grautreppe wie die neuen Raumeffekte zur Färbung beim Einbau.",
            "",
            "| Datei | Grafik |",
            "|---|---|",
        ] + [f"| `{key}.png` | {label} |" for key, label in TABLE.items()] + [
            "",
            "Die gezeichneten Teile hier liegen in einer gemeinsamen Ebene im 4×6-Bestandsformat. "
            "Die beiden ersten Samurai-Zeilen liefern die Hüllen beim Auftauchen. Die Körper der "
            "Klone liegen in den getrennten Figurenlieferungen. Die vier `quelle_*.png` sind Rohmaterial.",
            "",
            "**PASS** für Zuschnitt, Raster, Palette, Alpha und Zellränder. "
            "**NOT RUN** für GameMaker-Import und Laufzeit. "
            "[Kontaktbogen](../../stil_2026-12/raum/kontakt_paket_3.png) · [Manifest](lieferung.json)",
            "",
        ]
        (ROOT / "README.md").write_text("\n".join(notes), encoding="utf-8")
    return findings
