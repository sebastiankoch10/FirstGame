"""Icons from the icon sheets of Codex (user order 29.11.2026): abilities, talents and equipment.

Source: FirstGame_ArtPack/ui/icons_2026-11 (copies of the sheets; the originals stay untouched).

- Abilities: two sheets of 3 x 6 icons. Every row is one ability of the pool, the three columns are its three looks.
  They become the three bands of the ability (levels 1-3, 4-6, 7-9): icon_ab_<spell id>, 3 frames of 64 px.
- Talents: one sheet per class (3 columns x 6 or 7 rows, a row per class node in the order of the tree) and two general
  sheets (5 columns x 3 rows, a column per general node). The three looks of a node are its ranks: icon_tal_<node id>,
  3 frames of 64 px.
- Equipment: one sheet per item kind with four pieces in gold frames (the four item tiers) above their looks as drops.
  Only the framed pieces are used, cut free from frame and ground: spr_eqi_<kind>, 4 frames of 48 px.

  python tests/tools/ui/import_icons.py            # writes the sprites (GameMaker closed)
  python tests/tools/ui/import_icons.py --check    # compares the project with a fresh import
  python tests/tools/ui/import_icons.py --sheet X  # review sheet only
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
for sub in ("characters", "levels", "assets"):
    sys.path.insert(0, str(ROOT / "tests" / "tools" / sub))
from morph import components  # noqa: E402

# sheet -> (columns, rows, names by row or by column, "row" | "col")
ABILITIES = {
    "abilities_active_3x6.png": (3, 6, ["icon_ab_101", "icon_ab_103", "icon_ab_104", "icon_ab_113", "icon_ab_114", "icon_ab_118"], "row"),
    "abilities_passive_3x6.png": (3, 6, ["icon_ab_301", "icon_ab_302", "icon_ab_303", "icon_ab_304", "icon_ab_305", "icon_ab_306"], "row"),
}
TALENTS = {
    "talents_samurai_3x6.png": (3, 6, ["k_edge", "k_core", "k_reach", "k_rhythm", "k_flow", "k_stance"], "row"),
    "talents_sword_3x6.png": (3, 6, ["s_edge", "s_core", "s_reach", "s_rhythm", "s_flow", "s_stance"], "row"),
    "talents_mage_3x7.png": (3, 7, ["m_power", "m_core", "m_glyph", "m_flow", "m_ward", "m_flow_cd", "m_elem"], "row"),
    "talents_ranger_3x7.png": (3, 7, ["r_tips", "r_core", "r_string", "r_flow", "r_eye", "r_hunt", "r_crit"], "row"),
    "talents_general_a_5x3.png": (5, 3, ["g_focus", "g_mend", "g_luck", "g_leap", "g_roll"], "col"),
    "talents_general_b_5x3.png": (5, 3, ["g_vigor", "g_stride", "g_scav", "g_hide", "g_breath"], "col"),
}
EQUIPMENT = {"equip_ring.png": "ring", "equip_amulet.png": "trinket", "equip_gloves.png": "hands", "equip_boots.png": "feet", "equip_helmet.png": "head",
             "equip_armor.png": "chest", "equip_sword.png": "weapon_sword", "equip_katana.png": "weapon_samurai", "equip_staff.png": "weapon_mage", "equip_bow.png": "weapon_ranger"}


def source_dir() -> Path:
    import art_paths
    return art_paths.UI_ICONS_2026_11


def load(name):
    return np.asarray(Image.open(source_dir() / name).convert("RGB")).astype(np.int32)


def content(im):
    bg = np.median(np.concatenate([im[:4].reshape(-1, 3), im[-4:].reshape(-1, 3)]), axis=0)
    return np.abs(im - bg).max(axis=2) > 44, bg


def grid_cells(im, cols, rows):
    """Icons of a regular sheet: the content box split evenly, every cell cut to its own content and made square."""
    mask, _ = content(im)
    ys, xs = np.nonzero(mask); x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
    cw, ch = (x1 - x0) / cols, (y1 - y0) / rows; out = []
    for r in range(rows):
        row = []
        for c in range(cols):
            ax, bx, ay, by = int(x0 + c * cw), int(x0 + (c + 1) * cw), int(y0 + r * ch), int(y0 + (r + 1) * ch)
            m = mask[ay:by, ax:bx]; my, mx = np.nonzero(m)
            if len(my) == 0:
                row.append(np.zeros((8, 8, 3), np.uint8)); continue
            cx0, cx1, cy0, cy1 = ax + mx.min(), ax + mx.max() + 1, ay + my.min(), ay + my.max() + 1
            side = max(cx1 - cx0, cy1 - cy0); mxc, myc = (cx0 + cx1) // 2, (cy0 + cy1) // 2
            sx0, sy0 = max(0, mxc - side // 2), max(0, myc - side // 2)
            row.append(im[sy0:sy0 + side, sx0:sx0 + side].astype(np.uint8))
        out.append(row)
    return out


def icon(rgb, size):
    return np.dstack([np.asarray(Image.fromarray(rgb, "RGB").resize((size, size), Image.LANCZOS)), np.full((size, size), 255, np.uint8)])


def free_piece(rgb, size):
    """Framed equipment piece -> the piece alone: the frame is cut off, the dark ground keyed from the border."""
    h, w = rgb.shape[:2]; ix, iy = int(w * .13), int(h * .11)
    a = rgb[iy:h - iy, ix:w - ix].astype(np.int32); hh, ww = a.shape[:2]
    ring = np.concatenate([a[:3].reshape(-1, 3), a[-3:].reshape(-1, 3), a[:, :3].reshape(-1, 3), a[:, -3:].reshape(-1, 3)])
    bg = np.median(ring, axis=0); close = np.abs(a - bg).max(axis=2) <= 26
    alpha = np.full((hh, ww), 255, np.uint8)
    for ys, xs in components(close):
        if ys.min() == 0 or xs.min() == 0 or ys.max() == hh - 1 or xs.max() == ww - 1:
            alpha[ys, xs] = 0
    for ys, xs in components(alpha > 0)[1:]:
        if len(ys) < 60:
            alpha[ys, xs] = 0
    ys, xs = np.nonzero(alpha)
    if len(ys) == 0:
        return np.zeros((size, size, 4), np.uint8)
    y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
    piece = np.dstack([a[y0:y1, x0:x1].astype(np.uint8), alpha[y0:y1, x0:x1]])
    side = max(piece.shape[0], piece.shape[1]); k = (size - 4) / side
    im = Image.fromarray(piece, "RGBA")
    pm = np.asarray(im).astype(np.float32); pm[..., :3] *= pm[..., 3:4] / 255.0                  # premultiplied scaling: no dark rim
    small = np.asarray(Image.fromarray(pm.astype(np.uint8), "RGBA").resize((max(1, round(piece.shape[1] * k)), max(1, round(piece.shape[0] * k))), Image.LANCZOS)).astype(np.float32)
    al = small[..., 3:4]; small[..., :3] = np.where(al > 0, small[..., :3] * 255.0 / np.maximum(al, 1), 0)
    out = np.zeros((size, size, 4), np.uint8); oy, ox = (size - small.shape[0]) // 2, (size - small.shape[1]) // 2
    out[oy:oy + small.shape[0], ox:ox + small.shape[1]] = np.clip(small, 0, 255).astype(np.uint8)
    return out


def equipment_pieces(name):
    im = load(name); mask, _ = content(im); H, W = im.shape[:2]; boxes = []
    for ys, xs in components(mask):
        w, h = xs.max() - xs.min() + 1, ys.max() - ys.min() + 1
        if W * .13 < w < W * .34 and H * .25 < h < H * .5 and ys.min() < H * .3:
            boxes.append((int(xs.min()), int(ys.min()), int(w), int(h)))
    boxes.sort(); keep = []
    for b in boxes:                                                   # inner frames repeat the outer box: keep one per column
        if not keep or b[0] > keep[-1][0] + keep[-1][2] * .6:
            keep.append(b)
    return [free_piece(im[y:y + h, x:x + w].astype(np.uint8), 48) for x, y, w, h in keep]


def plan(report=False):
    out = []
    for sheet, (cols, rows, names, by) in list(ABILITIES.items()) + list(TALENTS.items()):
        cells = grid_cells(load(sheet), cols, rows)
        for i, n in enumerate(names):
            frames = [icon(cells[i][c] if by == "row" else cells[c][i], 64) for c in range(3)]
            out.append((n if n.startswith("icon_ab_") else "icon_tal_" + n, frames, (0, 0)))
    for sheet, kind in EQUIPMENT.items():
        frames = equipment_pieces(sheet)
        if report:
            print("%-18s %d pieces" % (sheet, len(frames)))
        if len(frames) == 3:                                          # a sheet with three pieces: the best one also stands for tier 4
            frames.append(frames[-1])
        out.append(("spr_eqi_" + kind, frames, (24, 24)))
    return out


def sheet_image(pl, path):
    cell = 68; rows = len(pl); im = Image.new("RGBA", (4 * cell, rows * cell), (40, 46, 60, 255))
    for r, (name, frames, _) in enumerate(pl):
        for c, f in enumerate(frames):
            im.alpha_composite(Image.fromarray(f), (c * cell + (cell - f.shape[1]) // 2, r * cell + (cell - f.shape[0]) // 2))
    im.convert("RGB").save(path)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--check", action="store_true"); ap.add_argument("--report", action="store_true"); ap.add_argument("--sheet")
    args = ap.parse_args()
    pl = plan(args.report)
    print("%d icon sprites, %d frames" % (len(pl), sum(len(f) for _, f, _ in pl)))
    if args.sheet:
        sheet_image(pl, args.sheet); print("sheet: " + args.sheet); return 0
    if args.check:
        findings = []
        for name, frames, _ in pl:
            d = ROOT / "sprites" / name
            if not (d / (name + ".yy")).exists():
                findings.append("%s: missing in the project" % name); continue
            if len(list(d.glob("*.png"))) != len(frames):
                findings.append("%s: frame count differs" % name)
            if len(frames) < 3:
                findings.append("%s: only %d frames" % (name, len(frames)))
        for f in findings[:20]:
            print("  " + f)
        print("check: %d findings" % len(findings)); return 1 if findings else 0
    from gm_project import Project
    proj = Project()
    for name, frames, origin in pl:
        proj.sprite(name, frames, origin, texgroup="Default")
    proj.save()
    print("imported %d sprites" % len(pl))
    return 0


if __name__ == "__main__":
    sys.exit(main())
