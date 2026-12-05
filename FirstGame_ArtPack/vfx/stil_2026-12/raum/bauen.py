#!/usr/bin/env python3
"""Build and validate the space-layered asset source sheets. No game import."""

import argparse
from dataclasses import dataclass
import json
from pathlib import Path
from typing import Callable

import numpy as np
from PIL import Image, ImageDraw

import bosse
import faehigkeiten
from raster import Bild, EBENEN, NEAREST, RAMPE, quantize


ROOT = Path(__file__).parent
LEGACY = ROOT.parents[1] / "attacken_2026-12" / "nachtrag"
DATE = "2026-12-06"
GLOW = ("glimmen", "brennen_a", "brennen_b", "brennen_c")
SIZES = ("klein", "gross")
GROUND = ("boden", "naehe")
AIRBORNE = ("ferne", "kern", "naehe")
WEAPON = ("kern", "naehe")
PARTICLES = ("funke", "glutflocke", "asche", "staubflocke", "brocken", "eissplitter",
             "tropfen", "blatt", "spore", "rauchballen", "lichtpunkt", "heilfunke")


@dataclass(frozen=True)
class Sheet:
    key: str
    paint: Callable
    rows: tuple[str, ...]
    cell: int                      # art pixels, before 2x nearest-neighbor
    origin: tuple[int, int]
    layers: tuple[str, ...]
    mode: str = "loop"
    columns: int = 8
    suffix: str = ""

    @property
    def name(self):
        return self.key + self.suffix


def boss(key, rows, layers=EBENEN, size=256, origin=None, mode="loop", columns=8, suffix=""):
    return Sheet(key, getattr(bosse, key), rows, size, origin or (size // 2, size * 3 // 4),
                 layers, mode, columns, suffix)


def phases(key, rows, layers=EBENEN, size=256, origin=None):
    return [boss(key, rows, layers, size, origin, mode, cols, suffix) for mode, cols, suffix in
            (("loop", 8, ""), ("an", 4, "_an"), ("aus", 4, "_aus"))]


PACKAGES = {
    1: [
        boss("flammenteppich", GLOW),
        boss("flammenteppich", GLOW[1:], mode="an", columns=4, suffix="_an"),
        boss("flammenteppich", GLOW[1:], mode="aus", columns=4, suffix="_aus"),
        boss("feuersaeule", ("70_we", "130_we"), mode="strike"),
        boss("feuersaeule", ("70_we", "130_we"), suffix="_schleife"),
        boss("dornen", ("bueschel_klein", "bueschel_gross", "ranke"), mode="strike"),
        boss("meteor", ("32_we", "56_we"), AIRBORNE, origin=(128, 128)),
        *phases("runenmal", ("radius_60_we",), GROUND, origin=(128, 128)),
        *phases("runenmal_gross", ("radius_110_we",), GROUND, 512, (256, 256)),
        *phases("wirbel_gross", ("100_we", "190_we"), size=512, origin=(256, 410)),
    ],
    2: [
        Sheet("klinge", faehigkeiten.klinge, ("30_we", "42_we"), 256, (128, 128), WEAPON, "rotation"),
        Sheet("seele", faehigkeiten.seele, ("seele", "irrlicht"), 256, (128, 128), AIRBORNE),
        Sheet("pfeil", faehigkeiten.pfeil, ("flug", "fall_60_grad", "steckt"), 256, (128, 128),
              ("boden", "kern", "naehe"), "mixed"),
    ],
    3: [
        Sheet("teilchen", faehigkeiten.teilchen, PARTICLES, 32, (16, 16), ("kern",), columns=4),
    ],
}


CAPTIONS = {
    "flammenteppich": "Seitlich offene Glutstücke, drei brennende Varianten und eine Vorzeichen-Schleife.",
    "feuersaeule": "Feuersäule aus Schichtbändern in 70 und 130 WE. Boden mit unregelmäßiger Glut am Fuß.",
    "dornen": "Zwei verzweigte Büschel und eine offene Ranke mit zweigeteilter Wicklung.",
    "meteor": "Vier Felsansichten zu acht Taumelstellungen. Der Mittelpunkt dient als Fluganker. "
              "Die Diagonale von oben links nach unten rechts und der lange Schweif kommen aus dem Spiel.",
    "runenmal": "Versetzt gesetzte Einzelglyphen für Radius 60 WE, mit zeitversetzt pulsierenden Gravuren.",
    "runenmal_gross": "Eigene Anordnung mit zusätzlichen Einzelglyphen für Radius 110 WE.",
    "wirbel_gross": "Niedrige und hohe Wicklung mit unterschiedlichen Bändern und abgesetzter Schleifspur.",
    "klinge": "Einzelne Klinge mit einer ein Pixel schmalen Spur. Spalte 1 steht am rechten Kreispunkt "
              "und ist tangential nach unten ausgerichtet. Danach folgen 45°-Schritte im Uhrzeigersinn.",
    "seele": "Sichtbarer Kern mit kurzem abgesetztem Schweif nach links. Das Irrlicht steht ohne Schweif.",
    "pfeil": "Zeile 1 fliegt nach rechts, Zeile 2 fällt um etwa 60° in Bildschirmkoordinaten, "
             "Zeile 3 landet an der Zellmitte und steht danach dort. Nur Zeile 3 nutzt die Bodenebene.",
    "teilchen": "Zwölf Partikel. Die vier Zeitbilder drehen oder verändern den einzelnen Körper. "
               "Flugbahn und Lebenszeit werden je Instanz im Spiel gesetzt.",
}


def setup_frame(spec, r, f):
    im = Bild(spec.cell, spec.origin, spec.layers)
    spec.paint(im, r, f, spec.mode)
    return im


def merged(frame):
    img = Image.new("RGBA", next(iter(frame.layers.values())).size)
    for layer in frame.layers.values():
        img = Image.alpha_composite(img, layer)
    return img


def write_sheet(spec):
    root = ROOT / spec.key
    root.mkdir(exist_ok=True, parents=True)
    side = spec.cell
    atlas = {name: Image.new("RGBA", (side * spec.columns * 2, side * len(spec.rows) * 2))
             for name in spec.layers}
    for row in range(len(spec.rows)):
        for col in range(spec.columns):
            im = setup_frame(spec, row, col)
            for name, sheet in atlas.items():
                tile = quantize(im.layers[name]).resize((side * 2, side * 2), NEAREST)
                sheet.paste(tile, (col * side * 2, row * side * 2))
    for layer, img in atlas.items():
        img.save(root / f"{spec.name}_{layer}.png", compress_level=7)


def checksheet(spec):
    reasons = []
    root = ROOT / spec.key
    size = spec.cell * 2
    shape = (size * spec.columns, size * len(spec.rows))
    occupancy = np.zeros((len(spec.rows), spec.columns), dtype=bool)
    for name in spec.layers:
        path = root / f"{spec.name}_{name}.png"
        if not path.is_file():
            return [f"{path.name} fehlt"]
        with Image.open(path) as im:
            if im.mode != "RGBA" or im.size != shape:
                return [f"{path.name}: Modus oder Maße"]
            for r in range(len(spec.rows)):
                for c in range(spec.columns):
                    tile = np.asarray(im.crop((c * size, r * size, (c + 1) * size, (r + 1) * size)))
                    try:
                        check_tile(tile, spec, name, r, c)
                    except ValueError as exc:
                        reasons.append(f"{path.name}: {exc}")
                    if tile[..., 3].any():
                        occupancy[r, c] = True
    for r, c in np.argwhere(~occupancy):
        reasons.append(f"Leeres Bild {spec.name}, Zeile {r + 1}, Spalte {c + 1}")
    return reasons


def check_tile(tile, spec, layer, row, col):
    alpha = tile[..., 3] != 0
    why = None
    if not np.array_equal(tile[::2, ::2], tile[1::2, ::2]) or not np.array_equal(tile[:, ::2], tile[:, 1::2]):
        why = "2×2-Raster"
    elif np.any(tile[~alpha]):
        why = "RGB bei Alpha 0"
    elif not np.array_equal(tile[..., 0], tile[..., 1]) or not np.array_equal(tile[..., 0], tile[..., 2]):
        why = "Farbkanäle"
    elif not np.isin(tile[alpha, 0], RAMPE).all():
        why = "Grautreppe"
    elif alpha[:2].any() or alpha[-2:].any() or alpha[:, :2].any() or alpha[:, -2:].any():
        why = "Zellkante berührt"
    if why:
        raise ValueError(f"{why} in Zeile {row + 1}, Spalte {col + 1}")


def descriptor(spec):
    contact = 3 if spec.mode in ("strike", "an") else None
    if spec.mode == "mixed":
        contact = {"steckt": 3}
    return {
        "bogen": spec.name,
        "zelle_dateipixel": [spec.cell * 2] * 2,
        "ansatz_dateipixel": [x * 2 for x in spec.origin],
        "ansatz_normalisiert": [x / spec.cell for x in spec.origin],
        "spalten": spec.columns,
        "zeilen": list(spec.rows),
        "ablauf": spec.mode,
        "trefferspalte_1basiert": contact,
        "ebenen": {x: f"{spec.name}_{x}.png" for x in spec.layers},
    }


def documents(specs, package):
    unique = tuple(dict.fromkeys(x.key for x in specs))
    for key in unique:
        root = ROOT / key
        items = [descriptor(s) for s in specs if s.key == key]
        meta = root / "lieferung.json"
        prev = json.loads(meta.read_text(encoding="utf-8-sig")) if meta.exists() else {}
        meta.write_text(json.dumps({
            "stand": DATE,
            "name": key,
            "grautreppe": RAMPE,
            "dateipixel_pro_welteinheit": 2,
            "projektion_boden_y": .8,
            "bildentwurf": prev.get("bildentwurf", {}),
            "boegen": items,
        }, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        notes = [
            f"# {key.replace('_', ' ').capitalize()}",
            "",
            CAPTIONS[key],
            "",
            "RGBA-PNG. Ein Kunstpixel entspricht einer Welteinheit und belegt 2 × 2 Dateipixel. "
            "Der Ansatzpunkt ist in Dateipixeln ab der linken oberen Zellkante angegeben. "
            "Die Zeit läuft von links nach rechts. Zeilen stehen in Leserichtung von oben nach unten.",
            "",
            "| Bogen | Zelle (px) | Ansatz (px) | Zeitspalten | Zeilen | Ebenen |",
            "|---|---:|---|---:|---|---|",
        ]
        for item in items:
            x, y = item["ansatz_dateipixel"]
            notes.append(f"| `{item['bogen']}` | {item['zelle_dateipixel'][0]}² | {x}/{y} | "
                         f"{item['spalten']} | {', '.join(item['zeilen'])} | {', '.join(item['ebenen'])} |")
        notes += ["", "Trefferbild bei Aufbau und einmaligen Abläufen ist Spalte 3. "
                  "Bei `pfeil` gilt das für die dritte Zeile. Schleifen haben keine Schadensmarke. "
                  "Bodenanteile verwenden 0,8-fache Y-Projektion. Ansatz und Maße sind Grafikangaben.",
                  "", f"Formatprüfung **PASS**. Einbau und Laufzeit **NOT RUN**. "
                  f"[Kontaktbogen Paket {package}](../kontakt_paket_{package}.png) · [Manifest](lieferung.json)",
                  ""]
        (root / "README.md").write_text("\n".join(notes), encoding="utf-8")


def contact(specs, package, include_legacy=False):
    w, h = 104, 100
    rows = sum(len(s.rows) for s in specs)
    if include_legacy:
        rows += 16
    panel = Image.new("RGB", (148 + w * 8 + w * 3, 32 + h * rows), "#202d39")
    draw = ImageDraw.Draw(panel)
    draw.text((10, 10), f"RAUM  /  PAKET {package}       Folgebilder (Boden + Ferne + Kern + Naehe)      "
                         "rechts: Ebenen eines Schluesselbilds", fill="#edf1f0")
    y = 31
    for spec in specs:
        for r, label in enumerate(spec.rows):
            draw.text((7, y + 32), spec.name, fill="#ecf1f3")
            draw.text((7, y + 47), label, fill="#a2c6cb")
            cut = CONTACT_CROPS.get(spec.key)
            for c in range(spec.columns):
                full = setup_frame(spec, r, c)
                thumb(panel, merged(full), 148 + w * c, y, w, h, spec.origin, cut)
            full = setup_frame(spec, r, min(spec.columns - 1, 2))
            for c, layer in enumerate(("boden", "ferne", "naehe")):
                if layer in full.layers:
                    thumb(panel, full.layers[layer], 148 + w * (8 + c), y, w, h, spec.origin, cut)
                    draw.text((151 + w * (8 + c), y + 3), layer, fill="#a6c1cb")
            y += h
    if include_legacy:
        import tafeln
        for record in tafeln.variants():
            board = Image.open(LEGACY / (record + ".png"))
            for r in range(4):
                draw.text((7, y + 23), record.replace("_", " "), fill="#ecf1f3")
                draw.text((7, y + 43), tafeln.ROWS[r], fill="#a2c6cb")
                for c in range(6):
                    size = tafeln.CELL * 2
                    tile = board.crop((c * size, r * size, (c + 1) * size, (r + 1) * size))
                    thumb(panel, tile, 148 + w * c, y, w, h, (size // 2, size // 2))
                y += h
    panel.save(ROOT / f"kontakt_paket_{package}.png", compress_level=7)


CONTACT_CROPS = {
    "flammenteppich": (-58, -65, 58, 27),
    "feuersaeule": (-37, -139, 37, 25),
    "dornen": (-48, -73, 48, 23),
    "meteor": (-43, -43, 42, 42),
    "runenmal": (-66, -53, 66, 53),
    "runenmal_gross": (-117, -95, 117, 95),
    "wirbel_gross": (-76, -204, 76, 22),
    "klinge": (-29, -29, 29, 29),
    "seele": (-40, -22, 18, 22),
    "pfeil": (-35, -51, 35, 18),
    "teilchen": (-10, -10, 10, 10),
}


def thumb(panel, im, x, y, w, h, origin, crop=None):
    ImageDraw.Draw(panel).rectangle((x + 1, y + 1, x + w - 2, y + h - 2), fill="#273747")
    art = im.crop(tuple(v + origin[i % 2] for i, v in enumerate(crop))) if crop else im
    ratio = min((w - 8) / art.width, (h - 14) / art.height, 2.5)
    art = art.resize((round(art.width * ratio), round(art.height * ratio)), NEAREST)
    dx, dy = (w - art.width) // 2, (h - art.height) // 2
    panel.paste(art, (x + dx, y + dy), art)


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--paket", type=int, required=True, choices=PACKAGES)
    p.add_argument("--build", action="store_true")
    args = p.parse_args()
    specs = PACKAGES[args.paket]
    if args.build:
        for spec in specs:
            write_sheet(spec)
    issues = [w for spec in specs for w in checksheet(spec)]
    if args.paket == 3:
        import tafeln
        issues.extend(tafeln.build_and_verify(args.build))
    if issues:
        for issue in issues:
            print(f"FAIL: {issue}")
        return 1
    if args.build:
        documents(specs, args.paket)
        contact(specs, args.paket, include_legacy=args.paket == 3)
    files = sum(len(s.layers) for s in specs) + (4 if args.paket == 3 else 0)
    cells = sum(s.columns * len(s.rows) for s in specs) + (4 * 4 * 6 if args.paket == 3 else 0)
    print(f"PASS: Paket {args.paket}, {files} PNGs, {cells} Zeitbilder vor Ebenentrennung.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
