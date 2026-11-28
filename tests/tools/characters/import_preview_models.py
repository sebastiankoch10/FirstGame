# -*- coding: utf-8 -*-
"""Import the new character designs (art_paths.CHARACTER_DESIGNS_2026_11) as preview models.

What the delivery of 28.11.2026 contains and what this tool imports:
  - drehbogen.png per class: the standing figure in five drawn directions (down, down_left, left, up_left, up),
    cells of 160 x 160, feet on line 144, figure 80 px high, hard alpha, 24 colours.  -> imported, 1:1, unchanged.
  - animationen/*.png: every action, but only facing down, drawn with other proportions (larger head) and at another
    scale (120-144 px instead of 80), partly with a different scale from frame to frame.  -> NOT imported.
    Mixing them with the turnaround would give two different figures in one model.

Result: five sprites per class, spr_fg_<actor>_idle_<direction>. The three right-hand directions are mirrored at
draw time (scripts/player_artpack, player_visual_asset). The game shows the standing figure of the facing direction
for every action until the animations are delivered in all directions (docs/Systeme/Spieler & Bewegung.md).

usage: python tests/tools/characters/import_preview_models.py [--check]
  --check   validate the source sheets and the imported sprites, change nothing (exit 1 on a finding)
"""
import argparse, os, sys
from pathlib import Path
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tests" / "tools" / "levels"))
sys.path.insert(0, str(ROOT / "tests" / "tools" / "assets"))

CELL, FOOT_LINE, HEIGHT, ORIGIN = 160, 144, 80, (80, 145)
DIRECTIONS = ("down", "down_left", "left", "up_left", "up")           # order of the cells in drehbogen.png
MODELS = (("schwertmeister", "swordsmanv4"), ("arkanistin", "magev4"), ("waldlaeufer", "rangerv4"))


def source_dir():
    import art_paths                                                   # the one table of source art paths
    return art_paths.CHARACTER_DESIGNS_2026_11


def cells_of(path):
    im = Image.open(path).convert("RGBA")
    if im.height != CELL or im.width != CELL * len(DIRECTIONS):
        raise SystemExit("%s: expected %d x %d, found %d x %d" % (path, CELL * len(DIRECTIONS), CELL, im.width, im.height))
    return [np.array(im.crop((i * CELL, 0, (i + 1) * CELL, CELL))) for i in range(len(DIRECTIONS))]


def check_cell(cell, label):
    """Technical rules of docs/Design/Visuelles Leitbild & Animation.md for a character cell."""
    out = []; a = cell[..., 3]
    if not set(np.unique(a).tolist()) <= {0, 255}: out.append("%s: soft alpha" % label)
    ys, xs = np.where(a > 0)
    if len(ys) == 0: return ["%s: empty cell" % label]
    if ys.max() != FOOT_LINE: out.append("%s: feet on line %d, expected %d" % (label, ys.max(), FOOT_LINE))
    if ys.max() - ys.min() + 1 != HEIGHT: out.append("%s: figure %d px high, expected %d" % (label, ys.max() - ys.min() + 1, HEIGHT))
    if ys.min() == 0 or ys.max() == CELL - 1 or xs.min() == 0 or xs.max() == CELL - 1: out.append("%s: touches the cell border" % label)
    if (cell[a == 0][:, :3] != 0).any(): out.append("%s: colour left in transparent pixels" % label)
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--check", action="store_true")
    args = ap.parse_args()
    src = source_dir(); findings = []; plan = []
    for folder, actor in MODELS:
        sheet = src / folder / "A" / "drehbogen.png"
        cells = cells_of(sheet)
        colours = len(np.unique(np.concatenate([c[c[..., 3] > 0][:, :3] for c in cells]), axis=0))
        if colours > 32: findings.append("%s: %d colours, at most 32" % (folder, colours))
        for d, cell in zip(DIRECTIONS, cells):
            cell = cell.copy(); cell[cell[..., 3] == 0] = 0
            findings += check_cell(cell, "%s %s" % (folder, d))
            plan.append(("spr_fg_%s_idle_%s" % (actor, d), cell))
        print("%-15s %s: 5 directions, %d colours" % (folder, actor, colours))
    if args.check:
        for name, cell in plan:
            png = sorted((ROOT / "sprites" / name).glob("*.png"))
            if not png: findings.append("%s: sprite missing in the project" % name); continue
            if not np.array_equal(np.array(Image.open(png[0]).convert("RGBA")), cell): findings.append("%s: differs from the source sheet" % name)
        for f in findings: print("FINDING " + f)
        print("check: %d findings" % len(findings)); return 1 if findings else 0
    if findings:
        for f in findings: print("FINDING " + f)
        raise SystemExit("source sheets do not meet the rules; nothing imported")
    import gm_project
    proj = gm_project.Project()
    for name, cell in plan:
        proj.sprite(name, [cell], ORIGIN, texgroup="Default")
    proj.save()
    print("imported %d sprites (%d new in the project file)" % (len(plan), len(proj.added)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
