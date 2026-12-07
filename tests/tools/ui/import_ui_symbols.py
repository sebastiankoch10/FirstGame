"""Small UI symbols drawn by Codex, taken into the project as they are (no own shapes).

- spr_ui_particle: the neutral elemental pearl (FirstGame_ArtPack/ui/elementarpartikel, 06.12.2026) as the symbol of the
  particle stock in the talent window; its six-frame loop of 16 px, origin in the cell centre (README of the delivery).
- spr_ui_marker, spr_ui_marker_mini, spr_ui_marker_set: the map marker (FirstGame_ArtPack/ui/marker, 07.12.2026), drawn
  in an eight-step grey ramp; the colours are set here, one frame per colour (spr_ui_marker_set: four frames per
  colour), origin at its foot as the delivery gives it.

  python tests/tools/ui/import_ui_symbols.py           # writes the sprites (GameMaker closed)
  python tests/tools/ui/import_ui_symbols.py --check   # compares the project with a fresh import
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
for sub in ("levels", "assets"):
    sys.path.insert(0, str(ROOT / "tests" / "tools" / sub))
import art_paths  # noqa: E402

# sprite -> (source file, cell size, frames)
SYMBOLS = {
    "spr_ui_particle": (art_paths.UI_PARTICLE / "elementarpartikel_16_schleife.png", 16, 6),
}
# marker sprite -> (source file, cell size, frames, origin)
MARKERS = {
    "spr_ui_marker": ("marker.png", 24, 1, (11, 21)),
    "spr_ui_marker_mini": ("marker_minimap.png", 12, 1, (5, 11)),   # its body is drawn in 224: STEP_MINI
    "spr_ui_marker_set": ("marker_setzen.png", 24, 4, (11, 21)),
}
# the five marker colours, as in scripts/map_markers map_marker_colors: red, amber, green, teal, violet
MARKER_COLORS = [(232, 76, 72), (248, 148, 56), (96, 208, 112), (64, 200, 208), (176, 112, 248)]
GREY = [24, 48, 80, 112, 152, 188, 224, 255]   # the ramp of the delivery (lieferung.json)
# where each grey step lands: below 112 towards a tinted ink, 112 (the body) is the colour, above it towards white
STEP = [("ink", .12), ("ink", .35), ("ink", .6), ("col", 0), ("white", .25), ("white", .45), ("white", .62), ("white", .9)]
# the 12 px marker: its body is grey 224, so 224 is the colour there and 112 a dark shade (visual-qa 07.12.2026: as
# pastel the five colours could not be told apart on the minimap)
STEP_MINI = [("ink", .12), ("ink", .35), ("ink", .5), ("ink", .62), ("ink", .8), ("col", 0), ("col", 0), ("white", .55)]


def tinted(cell: np.ndarray, col, step=STEP) -> np.ndarray:
    c = np.array(col, float); ink = np.array((14, 16, 22), float); white = np.array((255, 250, 240), float)
    lut = [c * t + ink * (1 - t) if k == "ink" else (c if k == "col" else c * (1 - t) + white * t) for k, t in step]
    out = cell.copy(); grey = cell[..., 0].astype(int)
    idx = np.abs(grey[..., None] - np.array(GREY)[None, None, :]).argmin(axis=2)
    for i, v in enumerate(lut):
        m = idx == i
        out[m, :3] = np.round(v).astype(np.uint8)
    return out


def marker_frames(name: str):
    file, cell, count, _ = MARKERS[name]
    base = frames(art_paths.UI_MARKER / file, cell, count)
    step = STEP_MINI if name == "spr_ui_marker_mini" else STEP
    return [tinted(f, col, step) for col in MARKER_COLORS for f in base]


def frames(src: Path, cell: int, count: int):
    im = np.asarray(Image.open(src).convert("RGBA"))
    assert im.shape[0] == cell and im.shape[1] == cell * count, f"{src.name}: {im.shape[1]}x{im.shape[0]}, expected {cell * count}x{cell}"
    return [im[:, i * cell:(i + 1) * cell].copy() for i in range(count)]


def check() -> int:
    bad = 0
    for name, (src, cell, count) in SYMBOLS.items():
        yy = ROOT / "sprites" / name / f"{name}.yy"
        if not yy.exists():
            print(f"FAIL {name}: missing"); bad += 1; continue
        from gm_project import read
        data = read(f"sprites/{name}/{name}.yy")
        got = [np.asarray(Image.open(yy.parent / f"{f['name']}.png").convert("RGBA")) for f in data["frames"]]
        want = frames(src, cell, count)
        if len(got) != len(want) or any(not np.array_equal(a, b) for a, b in zip(got, want)):
            print(f"FAIL {name}: frames differ from {src.name}"); bad += 1
        else:
            print(f"PASS {name}: {count} frames of {cell} px")
    for name in MARKERS:
        yy = ROOT / "sprites" / name / f"{name}.yy"
        if not yy.exists():
            print(f"FAIL {name}: missing"); bad += 1; continue
        from gm_project import read
        data = read(f"sprites/{name}/{name}.yy")
        got = [np.asarray(Image.open(yy.parent / f"{f['name']}.png").convert("RGBA")) for f in data["frames"]]
        want = marker_frames(name)
        if len(got) != len(want) or any(not np.array_equal(a, b) for a, b in zip(got, want)):
            print(f"FAIL {name}: frames differ from a fresh import"); bad += 1
        else:
            print(f"PASS {name}: {len(want)} frames ({len(MARKER_COLORS)} colours)")
    return 1 if bad else 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--check", action="store_true")
    a = ap.parse_args()
    if a.check:
        return check()
    from gm_project import Project
    pj = Project()
    for name, (src, cell, count) in SYMBOLS.items():
        pj.sprite(name, frames(src, cell, count), (cell // 2, cell // 2))
        print(f"{name}: {count} frames of {cell} px from {src.name}")
    for name, (file, cell, count, origin) in MARKERS.items():
        fr = marker_frames(name)
        pj.sprite(name, fr, origin)
        print(f"{name}: {len(fr)} frames ({len(MARKER_COLORS)} colours) of {cell} px from {file}")
    pj.save()
    return 0


if __name__ == "__main__":
    sys.exit(main())
