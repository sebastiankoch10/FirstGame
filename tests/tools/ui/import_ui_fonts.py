"""Pixel fonts of the menus and the HUD (package F, 07.12.2026): Pixel Operator (Jayvee Enaguas, CC0 1.0) as
GameMaker font resources with ready glyph bitmaps, drawn 1:1 and never scaled.

Each font is rendered without antialiasing at the size its pixel grid was designed for (16 px; the 8 px cut for the
small size; the 32 px cut is the same grid doubled), so every glyph pixel is a whole GUI pixel. The line box is cropped
to the ink of ASCII 32..126 (no empty accent rows above the capitals), so centring by the line box centres the text.

  python tests/tools/ui/import_ui_fonts.py           # writes fonts/fnt_ui_* and registers them (GameMaker closed)
  python tests/tools/ui/import_ui_fonts.py --check   # compares the project with a fresh render
"""
from __future__ import annotations

import argparse
import io
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[3]
for sub in ("levels", "assets"):
    sys.path.insert(0, str(ROOT / "tests" / "tools" / sub))
import art_paths  # noqa: E402

# resource -> (source file, pixel size, style name, family)
FONTS = {
    "fnt_ui_small": ("PixelOperator8.ttf", 8, "Regular", "Pixel Operator 8"),
    "fnt_ui_body": ("PixelOperator.ttf", 16, "Regular", "Pixel Operator"),
    "fnt_ui_bold": ("PixelOperator-Bold.ttf", 16, "Bold", "Pixel Operator"),
    "fnt_ui_title": ("PixelOperator-Bold.ttf", 32, "Bold", "Pixel Operator"),
}
FIRST, LAST = 32, 126
SHEET_W = 256
PAD = 2


def render(src: Path, size: int):
    """Glyph cells cropped to the shared line box; returns (sheet RGBA, glyphs dict, line height, ascender)."""
    font = ImageFont.truetype(str(src), size)
    cells = {}
    top, bottom = 10 ** 6, -1
    big = size * 3
    for code in range(FIRST, LAST + 1):
        ch = chr(code)
        im = Image.new("L", (big, big), 0)
        d = ImageDraw.Draw(im)
        d.fontmode = "1"
        d.text((size, 0), ch, font=font, fill=255)
        a = np.array(im)
        ys = np.where(a.max(1) > 0)[0]
        xs = np.where(a.max(0) > 0)[0]
        adv = int(round(font.getlength(ch)))
        if len(xs):
            top, bottom = min(top, ys.min()), max(bottom, ys.max())
            cells[code] = (a, xs.min(), xs.max(), adv)
        else:
            cells[code] = (a, None, None, adv)
    top, bottom = int(top), int(bottom)
    line_h = bottom - top + 1
    ascent = font.getmetrics()[0]
    # pack into rows
    glyphs = {}
    x, y = PAD, PAD
    placed = []
    for code in range(FIRST, LAST + 1):
        a, x0, x1, adv = cells[code]
        if x0 is None:
            w, img, off = max(1, adv), np.zeros((line_h, max(1, adv)), np.uint8), 0
        else:
            w = x1 - x0 + 1
            img = a[top:bottom + 1, x0:x1 + 1]
            off = int(x0 - size)
        if x + w + PAD > SHEET_W:
            x, y = PAD, y + line_h + PAD
        placed.append((x, y, img))
        glyphs[str(code)] = {"character": code, "h": int(line_h), "offset": off, "shift": adv, "w": int(w), "x": int(x), "y": int(y)}
        x += w + PAD
    sheet_h = y + line_h + PAD
    sheet_h = 1 << (sheet_h - 1).bit_length()
    alpha = np.zeros((sheet_h, SHEET_W), np.uint8)
    for gx, gy, img in placed:
        alpha[gy:gy + img.shape[0], gx:gx + img.shape[1]] = img
    rgba = np.zeros((sheet_h, SHEET_W, 4), np.uint8)
    rgba[..., :3] = 255
    rgba[..., 3] = alpha
    return Image.fromarray(rgba, "RGBA"), glyphs, int(line_h), int(ascent - top)


def font_yy(name, family, style, size, glyphs, line_h, ascender, parent):
    return {
        "$GMFont": "", "%Name": name, "AntiAlias": 0, "applyKerning": 0, "ascender": ascender, "ascenderOffset": 0,
        "bold": style == "Bold", "canGenerateBitmap": False, "charset": 0, "ConfigValues": {}, "first": 0, "fontName": family,
        "glyphOperations": 0, "glyphs": glyphs, "hinting": 0, "includeTTF": False, "interpreter": 0, "italic": False,
        "kerningPairs": [], "last": 0, "lineHeight": line_h, "maintainGms1Font": False, "name": name, "parent": parent,
        "pointRounding": 0, "ranges": [{"lower": FIRST, "upper": LAST}], "regenerateBitmap": False, "resourceType": "GMFont",
        "resourceVersion": "2.0", "sampleText": "FORTSETZEN Ausruestung 1234/5678 +12%", "sdfSpread": 8, "size": float(size),
        "styleName": style, "textureGroupId": {"name": "Default", "path": "texturegroups/Default"}, "TTFName": "", "usesSDF": False,
    }


def build():
    out = {}
    for name, (file, size, style, family) in FONTS.items():
        sheet, glyphs, line_h, asc = render(art_paths.UI_FONT / file, size)
        out[name] = (sheet, glyphs, line_h, asc, size, style, family)
    return out


def main(argv):
    ap = argparse.ArgumentParser()
    ap.add_argument("--check", action="store_true")
    args = ap.parse_args(argv)
    import gm_project as G
    built = build()
    if args.check:
        bad = 0
        for name, (sheet, glyphs, line_h, asc, *_r) in built.items():
            yy = ROOT / "fonts" / name / f"{name}.yy"
            png = ROOT / "fonts" / name / f"{name}.png"
            if not (yy.is_file() and png.is_file()):
                print(f"FAIL {name}: missing"); bad += 1; continue
            data = G.read(f"fonts/{name}/{name}.yy")
            same = data.get("glyphs") == glyphs and data.get("lineHeight") == line_h and \
                np.array_equal(np.array(Image.open(png).convert("RGBA")), np.array(sheet))
            print(("PASS" if same else "FAIL") + f" {name}: line {line_h}, {len(glyphs)} glyphs")
            bad += 0 if same else 1
        return 1 if bad else 0
    P = G.Project()
    from ide_folders import ensure_folders, folder_for
    for name, (sheet, glyphs, line_h, asc, size, style, family) in built.items():
        folder = folder_for("fonts", name) or "Schriftarten"
        ensure_folders(P.yyp, folder)
        parent = {"name": folder.rsplit("/", 1)[-1], "path": f"folders/{folder}.yy"}
        d = ROOT / "fonts" / name
        d.mkdir(parents=True, exist_ok=True)
        sheet.save(d / f"{name}.png", optimize=True)
        G.write(f"fonts/{name}/{name}.yy", font_yy(name, family, style, size, glyphs, line_h, asc, parent))
        P._register(name, f"fonts/{name}/{name}.yy")
        print(f"{name}: {family} {style} {size} px, line {line_h}, ascender {asc}, sheet {sheet.size}")
    P.save()
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
