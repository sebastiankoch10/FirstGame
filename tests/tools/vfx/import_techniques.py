#!/usr/bin/env python3
"""Import Codex's technique book (art_paths.TECHNIQUE_BOOK_2026_12, deliveries of 04.12.2026) as GameMaker sprites.

Source: FirstGame_ArtPack/vfx/stil_2026-12/{techniken,bausteine}/<name>/<sheet>_{ferne,kern,naehe}.png, RGBA gray,
cells of 512 x 512, eight time columns, three rows (Stufe 1, 6, 9; building blocks and the shell break have one row),
one art pixel = 2 x 2 file pixels (contract in the
folder READMEs). The tool keeps every second pixel, so one stored pixel is one art pixel (--check verifies that the
blocks are exact); the game draws them 1:1, never scaled (scripts/technique_fx; a larger area takes several pieces, tech_fill), one art
pixel = one world unit like the figures (Visuelles Leitbild 4.2), and colours the gray through the ramp of the element
and side (sh_fx_ramp with the dark foot, scripts/style_colors). Gray 24..255 maps to shadow, body, light and core.

Writes spr_tech_<key>_<layer> (layer f = ferne, k = kern, n = naehe) with 24 or 8 frames (row * 8 + column) and the origin
on the anchor of lieferung.json. A layer that is empty in every cell is not written (scripts/technique_fx checks
sprite_exists). Only the sheets in USED are imported, the project keeps nothing it does not draw: add a line when an
effect starts to use a sheet (docs/Design/Techniken & Farben.md, section 5).

  python tests/tools/vfx/import_techniques.py            import (GameMaker closed)
  python tests/tools/vfx/import_techniques.py --check    compare the project sprites with the sheets
  python tests/tools/vfx/import_techniques.py --report   size of every sprite

Figures (formen/<name>, coloured and drawn as they are; the Eisgeist of the second delivery is gray and drawn through the
ice ramp, tech_form_draw _el): cells of 160 x 160, eight direction rows (down, down-left, left, up-left, up,
up-right, right, down-right), one file per state (stehen 1, laufen 6, angriff 2, treffer 1, tod 2 columns), feet on
(80, 144), art pixel 1 (drawn 1:1 like the hero). Written as spr_form_<name>_<state> with direction-major frames
(row * columns + column); FIGURES lists the ones the game draws.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tests" / "tools" / "levels"))
sys.path.insert(0, str(ROOT / "tests" / "tools" / "assets"))
import art_paths  # noqa: E402

BOOK = art_paths.TECHNIQUE_BOOK_2026_12
CELL, COLS, ROWS = 512, 8, 3
LAYERS = {"f": "ferne", "k": "kern", "n": "naehe"}

# key: (folder under the book, sheet prefix). Users in scripts/technique_fx (tech_fx_table).
USED = {
    "einschlag": ("techniken/einschlag", "einschlag"),      # impacts: Feuerball, Sonnenurteil, boss strikes, dragon meteor and magma
    "fall": ("techniken/fall", "fall"),                     # falling bodies: Sternenfall, the dragon's meteors
    "aura": ("techniken/aura_schild", "aura_schild"),       # shells: Splitterschild, Lebensschild, Bollwerk
    "aura_bruch": ("techniken/aura_schild", "aura_schild_bruch"),
    "lichtsaeule": ("bausteine/lichtsaeule", "lichtsaeule"),  # Sonnenurteil
    "wirbel": ("techniken/wirbel", "wirbel"),               # the dragon's fire tornados (hzd_tornado)
    "flug": ("techniken/flug", "flug"),                     # projectiles: Frostlanze, every enemy shot
    "kette": ("techniken/kette", "kette"),                  # Kettenblitz rank 6: the crackle at each target
    "flaeche": ("techniken/flaeche", "flaeche"),            # lasting ice and earth areas of the bosses (hz_act_spikes)
    "beschwoerung": ("techniken/beschwoerung", "beschwoerung"),  # companions, totems and clones appear
    "vergehen": ("techniken/beschwoerung", "beschwoerung_vergehen"),  # ... and vanish
    "staubkranz": ("bausteine/staubkranz", "staubkranz"),   # earth impacts: the dragon's slam, boss stomps
    # second delivery (04.12.2026): one sprite set per variant file (the combined sheets of a folder hold the same drawings)
    "ring_band": ("techniken/ring_band", "ring_band"),      # band laid round a ring (tech_band_ring): the dragon's fire rings, the twins' ring, the brood's poison ring
    "welle_erde": ("techniken/welle_boden", "welle_boden_erde"),  # crests of earth (tech_crest_draw): the crack of the Bollwerk burst
    "welle_eis": ("techniken/welle_boden", "welle_boden_eis"),    # crests of ice: Frostnova, Gletscher
    "ring_nova": ("techniken/ring_nova", "ring_nova"),      # nova rings: the twins' novas, Notwehr (Letzter Funke), Erdung
    "front_seite": ("techniken/welle_front", "welle_front_seitlich"),  # the travelling front (tech_front_draw): Sumpfwelle
    "front_oben": ("techniken/welle_front", "welle_front_oben"),
    "front_unten": ("techniken/welle_front", "welle_front_unten"),
    "schlag_skelett": ("techniken/schlagbogen_klein", "schlagbogen_klein_skelett"),  # skeleton warrior and guard
    "schlag_hirsch": ("techniken/schlagbogen_klein", "schlagbogen_klein_hirschgeist"),  # the stag's antler arc
    "aura_aufrecht": ("techniken/aura_koerper", "aura_koerper_aufrecht"),  # body aura of the elites (upright bodies)
    "aura_niedrig": ("techniken/aura_koerper", "aura_koerper_niedrig"),    # ... and of low bodies (the snake)
}


# figures of the technique book drawn by the game (key: folder name). Users: scripts/technique_fx (tech_form_draw).
FIGURES = ["hirschgeist", "lichtfee", "moosgolem", "eisgolem", "frostwolf", "phoenix", "sturmadler", "falke", "eisgeist"]
STATES = ["stehen", "laufen", "angriff", "treffer", "tod"]
FCELL = 160
# Figures shown smaller than drawn (user 04.12.2026: the Hirschgeist at two thirds, "nur halb so klein oder 2/3"). The
# game draws every figure at whole factors, so the smaller size is made here: area average, hard alpha at one half and
# every pixel snapped to the figure's own colours (no new colours, one pixel size everywhere).
FIGURE_SCALE = {"hirschgeist": 2 / 3}


def shrink(frame, k):
    h, w = frame.shape[:2]
    nh, nw = round(h * k), round(w * k)
    rgb = frame[..., :3].astype(np.float32) * (frame[..., 3:4] / 255.0)
    small_a = np.array(Image.fromarray(frame[..., 3]).resize((nw, nh), Image.BOX), dtype=np.float32)
    small_rgb = np.stack([np.array(Image.fromarray(rgb[..., c].astype(np.float32), mode="F").resize((nw, nh), Image.BOX)) for c in range(3)], -1)
    out = np.zeros((nh, nw, 4), np.uint8)
    on = small_a >= 128
    if not on.any():
        return out
    col = small_rgb[on] / (small_a[on, None] / 255.0)
    pal = np.unique(frame[frame[..., 3] > 0][:, :3], axis=0).astype(np.float32)
    idx = ((col[:, None, :] - pal[None, :, :]) ** 2).sum(-1).argmin(1)
    out[on, :3] = pal[idx].astype(np.uint8)
    out[on, 3] = 255
    return out


def figure_plan(findings):
    plan = []
    for name in FIGURES:
        folder = BOOK / "formen" / name
        meta = json.loads((folder / "figur.json").read_text(encoding="utf-8"))
        foot = tuple(meta.get("foot", (80, 144)))
        for state in STATES:
            p = folder / f"{name}_{state}.png"
            if not p.is_file():
                findings.append("%s: missing %s" % (name, p.name)); continue
            a = np.array(Image.open(p).convert("RGBA"))
            h, w = a.shape[:2]
            if h != FCELL * 8 or w % FCELL:
                findings.append("%s: %dx%d, expected eight rows of %d" % (p.name, w, h, FCELL)); continue
            a[a[..., 3] == 0] = 0
            cols = w // FCELL
            fr = [a[r * FCELL:(r + 1) * FCELL, c * FCELL:(c + 1) * FCELL].copy() for r in range(8) for c in range(cols)]
            k = FIGURE_SCALE.get(name, 1)
            if k != 1:
                fr = [shrink(f, k) for f in fr]
            plan.append(("spr_form_%s_%s" % (name, state), fr, (round(foot[0] * k), round(foot[1] * k))))
    return plan


# Element reactions of Codex (delivery of 05.12.2026, reaktionen/README.md): neutral gray in three layers, no rank rows,
# cells of 512 or 1024 file pixels, four or eight time columns, one art pixel = 2 x 2 file pixels, anchor in lieferung.json
# (feet or ground point; the manifest of a sheet may name its own). Lasting forms have a loop of eight columns and their own build-up (_an) and fade (_aus) of
# four; the ignition has one row per element and becomes one sprite per element. Written as spr_tech_rx_<key>_<layer>
# with one frame per column. Users: scripts/reactions (rx_*), drawn through scripts/technique_fx.
RX = "reaktionen"
RX_ELEMENTS = ["feuer", "eis", "blitz", "wind", "erde", "licht", "dunkel"]  # rows of zuendung = rx element order
RX_LOOPS = ["dampf", "gewitterwolke", "magma", "schneesturm", "sonnenfeuer", "seelenflamme",
            "dampf_gross", "magma_gross", "schneesturm_gross"]  # addendum of 05.12.2026: the forms of a gift, drawn 1.25 times as large
RX_BOLTS = 7  # rows of gewitterwolke_schlag_schraeg: slanted bolts of the storm cloud (rx_strike holds their cloud points)
RX_ONCE = ["gewitterwolke_schlag", "ueberladung", "zerspringen", "eissplitter", "prisma", "richtspruch", "leerenriss", "seelenflamme_sprung"]


K72 = ("sandhose", "lichtschwingen", "spuk", "bergkristall", "erdgrab", "finsternis")


def rx_sheets():
    out = [("rx_zuend_" + e, "zuendung", "zuendung", i) for i, e in enumerate(RX_ELEMENTS)]
    out += [("rx_zuend_gross_" + e, "zuendung_gross", "zuendung_gross", i) for i, e in enumerate(RX_ELEMENTS)]  # bosses and minibosses
    out += [("rx_blitz_%d" % i, "gewitterwolke_schlag_schraeg", "gewitterwolke_schlag_schraeg", i) for i in range(RX_BOLTS)]
    for n in RX_LOOPS:
        out += [("rx_" + n, n, n, None), ("rx_" + n + "_an", n, n + "_an", None), ("rx_" + n + "_aus", n, n + "_aus", None)]
    for n in K72:
        out.extend(("rx_" + n + phase, n, n + phase, None) for phase in ("", "_an", "_aus", "_fusion"))
    return out + [("rx_" + n, n, n, None) for n in (*RX_ONCE, "spuk_zeichen", "sandhose_aufschlag")]


def reaction_plan(findings, only=None):
    plan = []
    for key, folder, prefix, row in rx_sheets():
        if only is not None and folder not in only:
            continue
        meta = json.loads((BOOK / RX / folder / "lieferung.json").read_text(encoding="utf-8"))
        cell = meta.get("cell", 512)
        cell = int(cell[0] if isinstance(cell, list) else cell)  # the addendum writes [width, height]; these sheets are square
        ax, ay = meta.get("anchor", (.5, .75))
        for layer in LAYERS:
            p = BOOK / RX / folder / f"{prefix}_{LAYERS[layer]}.png"
            if not p.is_file():
                findings.append("%s: missing %s" % (key, p.relative_to(ROOT))); continue
            a = np.array(Image.open(p).convert("RGBA"))
            h, w = a.shape[:2]
            if w % cell or h % cell or (row is None and h != cell):
                findings.append("%s: %dx%d does not fit cells of %d" % (p.name, w, h, cell)); continue
            if row is not None:
                a = a[row * cell:(row + 1) * cell]
            grid = 1 if folder == "spuk_zeichen" else 2
            b = a.reshape(cell // grid, grid, w // grid, grid, 4)
            if int((b.max((1, 3)).astype(int) - b.min((1, 3))).max()) > 0:
                findings.append(p.name + ": art pixels are not exact 2 x 2 blocks"); continue
            s = a[::grid, ::grid].copy()
            s[s[..., 3] == 0] = 0
            c = cell // grid
            fr = [s[:, k * c:(k + 1) * c] for k in range(w // cell)]
            if not any(f[..., 3].any() for f in fr):
                continue  # this form draws nothing on this layer
            plan.append(("spr_tech_%s_%s" % (key, layer), fr, (round(ax * c), round(ay * c))))
    return plan


# Pixel effects of the 3D world of level 2 (Codex 05.12.2026, welt_level2/<folder>; order
# FirstGame_ArtPack/world3d/AUFTRAG_CODEX_WELT3D_PIXELEFFEKTE_2026-12.md): gray in up to three layers, cells as in
# lieferung.json (also not square), eight time columns, one row per form (a shorter row ends in empty cells). Written as
# spr_tech_w3_<key>_<layer> with row-major frames (row * 8 + column). Users: scripts/w3_pixfx.
W3 = "welt_level2"
W3_SHEETS = {"w3_flamme": "feuerschale_flamme", "w3_ringe": "wasser_ringe", "w3_nebel": "nebel_schwaden"}


def world_plan(findings):
    plan = []
    for key, folder in W3_SHEETS.items():
        meta = json.loads((BOOK / W3 / folder / "lieferung.json").read_text(encoding="utf-8"))
        cw, ch = meta["cell"]
        ax, ay = meta["anchor"]
        cols = int(meta.get("columns", 8))
        for layer in LAYERS:
            p = BOOK / W3 / folder / f"{folder}_{LAYERS[layer]}.png"
            if not p.is_file():
                continue  # the water rings have no far layer
            a = np.array(Image.open(p).convert("RGBA"))
            h, w = a.shape[:2]
            if w != cw * cols or h % ch:
                findings.append("%s: %dx%d does not fit cells of %dx%d in %d columns" % (p.name, w, h, cw, ch, cols)); continue
            b = a.reshape(h // 2, 2, w // 2, 2, 4)
            if int((b.max((1, 3)).astype(int) - b.min((1, 3))).max()) > 0:
                findings.append(p.name + ": art pixels are not exact 2 x 2 blocks"); continue
            s = a[::2, ::2].copy()
            s[s[..., 3] == 0] = 0
            fw, fh = cw // 2, ch // 2
            fr = [s[r * fh:(r + 1) * fh, k * fw:(k + 1) * fw] for r in range(h // ch) for k in range(cols)]
            if not any(f[..., 3].any() for f in fr):
                continue
            plan.append(("spr_tech_%s_%s" % (key, layer), fr, (round(ax * fw), round(ay * fh))))
    return plan


def sheet_path(folder, prefix, layer):
    return BOOK / folder / f"{prefix}_{LAYERS[layer]}.png"


def anchor(folder):
    data = json.loads((BOOK / folder / "lieferung.json").read_text(encoding="utf-8"))
    return tuple(data.get("anchor", (.5, .5)))


def frames_of(path, findings):
    a = np.array(Image.open(path).convert("RGBA"))
    h, w = a.shape[:2]
    if w != CELL * COLS or h not in (CELL, CELL * ROWS):
        findings.append("%s: %dx%d, expected %d wide and %d or %d high" % (path.name, w, h, CELL * COLS, CELL, CELL * ROWS)); return None
    b = a.reshape(h // 2, 2, w // 2, 2, 4)
    if int((b.max((1, 3)).astype(int) - b.min((1, 3))).max()) > 0:
        findings.append(path.name + ": art pixels are not exact 2 x 2 blocks"); return None
    s = a[::2, ::2].copy()
    s[s[..., 3] == 0] = 0
    c = CELL // 2
    return [s[r * c:(r + 1) * c, k * c:(k + 1) * c] for r in range(h // CELL) for k in range(COLS)]


def build():
    plan, findings = [], []
    for key, (folder, prefix) in USED.items():
        ax, ay = anchor(folder)
        for layer in LAYERS:
            p = sheet_path(folder, prefix, layer)
            if not p.is_file():
                findings.append("%s: missing %s" % (key, p.relative_to(ROOT))); continue
            fr = frames_of(p, findings)
            if fr is None:
                continue
            if not any(f[..., 3].any() for f in fr):
                continue  # this element draws nothing on this layer
            plan.append(("spr_tech_%s_%s" % (key, layer), fr, (round(ax * CELL / 2), round(ay * CELL / 2))))
    plan += figure_plan(findings)
    plan += reaction_plan(findings)
    plan += world_plan(findings)
    return plan, findings


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--check", action="store_true"); ap.add_argument("--report", action="store_true")
    args = ap.parse_args()
    plan, findings = build()
    raw = 0
    for name, fr, origin in plan:
        n = 0
        for f in fr:
            m = f[..., 3] > 0
            if m.any():
                n += int(m.any(1).sum() * m.any(0).sum()) * 4
        raw += n
        if args.report:
            print("%-28s origin %s  %.2f MB cropped" % (name, origin, n / 1e6))
    print("technique and figure sprites: %d, %d frames, about %.1f MB as cropped frames" % (len(plan), sum(len(f) for _, f, _ in plan), raw / 1e6))
    if args.check:
        for name, frames, origin in plan:
            folder = ROOT / "sprites" / name; yy = folder / (name + ".yy")
            if not yy.is_file():
                findings.append(name + ": not in the project"); continue
            order = re.findall(r'\{"\$GMSpriteFrame":"v1","%Name":"([^"]+)"', yy.read_text(encoding="utf-8"))
            if len(order) != len(frames):
                findings.append("%s: %d frames, %d expected" % (name, len(order), len(frames))); continue
            for i, f in enumerate(frames):
                if not np.array_equal(np.array(Image.open(folder / (order[i] + ".png")).convert("RGBA")), f):
                    findings.append("%s %d differs from the sheet" % (name, i)); break
        used = {n for n, _, _ in plan}
        for d in list((ROOT / "sprites").glob("spr_tech_*")) + list((ROOT / "sprites").glob("spr_form_*")):
            if d.name not in used:
                findings.append(d.name + ": in the project but not in USED (remove it with resources.py remove)")
    for f in findings:
        print("FINDING " + f)
    if args.check or args.report:
        print("check: %d findings" % len(findings)); return 1 if findings else 0
    if findings:
        raise SystemExit("findings above; nothing imported")
    import gm_project
    proj = gm_project.Project()
    for name, frames, origin in plan:
        proj.sprite(name, frames, origin, texgroup="Default")
    proj.save()
    print("imported %d sprites (%d new in the project file)" % (len(plan), len(proj.added)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
