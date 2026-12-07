"""Small UI symbols drawn by Codex, taken into the project as they are (no own shapes).

- spr_ui_particle: the neutral elemental pearl (FirstGame_ArtPack/ui/elementarpartikel, 06.12.2026) as the symbol of the
  particle stock in the talent window; its six-frame loop of 16 px, origin in the cell centre (README of the delivery).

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
    pj.save()
    return 0


if __name__ == "__main__":
    sys.exit(main())
