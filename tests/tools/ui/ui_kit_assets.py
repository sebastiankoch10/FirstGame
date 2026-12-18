"""Assets of the new interface (K75, 18.12.2026; scripts/ui_kit): the free fonts and the drawn pieces of the HUD.

  python tests/tools/ui/ui_kit_assets.py fonts     # datafiles/fonts: TTF files and their licences, registered as
                                                   # Included Files; prints the metric table of uk_faces() (ui_kit.gml)
  python tests/tools/ui/ui_kit_assets.py sprites   # spr_uk_*: pieces of the HUD, rendered from pieces.html with Chrome,
                                                   # and the full pictures behind the menus (spr_uk_title)
  python tests/tools/ui/ui_kit_assets.py sprites title   # only the named pieces or pictures
  python tests/tools/ui/ui_kit_assets.py --check   # fonts present and registered, sprites equal to a fresh render

Fonts (SIL Open Font License 1.1, licence texts beside the files): Barlow and Barlow Condensed (Jeremy Tribby) for the
menus, Cinzel (Natanael Gama) and Alegreya Sans (Juan Pablo del Peral, Huerta Tipografica) for the HUD. They come from
the Google Fonts repository and the Cinzel repository; the game loads them at run time (font_add, SDF), so one file
serves every size and every window resolution. GameMaker must be closed while the project file is written.
"""
from __future__ import annotations

import shutil
import subprocess
import sys
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'levels'))
from gm_project import Project, read, write  # noqa: E402

FONT_DIR = ROOT / 'datafiles' / 'fonts'
GF = 'https://raw.githubusercontent.com/google/fonts/main/ofl/'
# file -> source; the order is the order of the faces in uk_faces() (ui_kit.gml)
FONTS = {
    'Barlow-Regular.ttf': GF + 'barlow/Barlow-Regular.ttf',
    'Barlow-SemiBold.ttf': GF + 'barlow/Barlow-SemiBold.ttf',
    'BarlowCondensed-SemiBold.ttf': GF + 'barlowcondensed/BarlowCondensed-SemiBold.ttf',
    'BarlowCondensed-Bold.ttf': GF + 'barlowcondensed/BarlowCondensed-Bold.ttf',
    'Cinzel-Regular.ttf': 'https://raw.githubusercontent.com/NDISCOVER/Cinzel/master/fonts/ttf/Cinzel-Regular.ttf',
    'Cinzel-Bold.ttf': 'https://raw.githubusercontent.com/NDISCOVER/Cinzel/master/fonts/ttf/Cinzel-Bold.ttf',
    'AlegreyaSans-Medium.ttf': GF + 'alegreyasans/AlegreyaSans-Medium.ttf',
    'AlegreyaSans-Bold.ttf': GF + 'alegreyasans/AlegreyaSans-Bold.ttf',
    'AlegreyaSans-Italic.ttf': GF + 'alegreyasans/AlegreyaSans-Italic.ttf',
}
LICENCES = {'OFL-Barlow.txt': GF + 'barlow/OFL.txt', 'OFL-BarlowCondensed.txt': GF + 'barlowcondensed/OFL.txt',
            'OFL-Cinzel.txt': GF + 'cinzel/OFL.txt', 'OFL-AlegreyaSans.txt': GF + 'alegreyasans/OFL.txt'}
REF = 'Hamburgefonstiv 0123456789'   # the game measures this string to learn the em size of a loaded font


def included(yyp, name, folder):
    files = yyp['IncludedFiles']
    if any(f['name'] == name and f['filePath'] == folder for f in files):
        return False
    files.append({'$GMIncludedFile': '', '%Name': name, 'CopyToMask': -1, 'filePath': folder, 'name': name,
                  'resourceType': 'GMIncludedFile', 'resourceVersion': '2.0'})
    files.sort(key=lambda f: (f['filePath'].lower(), f['name'].lower()))
    return True


def metrics(path: Path):
    """Advance of REF, ascender and capital height, each as a share of the em (FreeType, as the game's loader)."""
    from PIL import ImageFont
    f = ImageFont.truetype(str(path), 1000)
    asc, _desc = f.getmetrics()
    cap = -f.getbbox('H', anchor='ls')[1]
    return f.getlength(REF) / 1000, asc / 1000, cap / 1000


def fonts(check: bool) -> int:
    FONT_DIR.mkdir(parents=True, exist_ok=True)
    missing = [n for n in list(FONTS) + list(LICENCES) if not (FONT_DIR / n).exists()]
    if check:
        yyp = read('FirstGame.yyp')
        reg = {f['name'] for f in yyp['IncludedFiles'] if f['filePath'] == 'datafiles/fonts'}
        bad = missing + [n for n in list(FONTS) + list(LICENCES) if n not in reg]
        print('fonts:', 'ok' if not bad else f'missing or unregistered: {bad}')
        return 1 if bad else 0
    for n in missing:
        urllib.request.urlretrieve({**FONTS, **LICENCES}[n], FONT_DIR / n)
        print('fetched', n)
    p = Project()
    changed = [n for n in list(FONTS) + list(LICENCES) if included(p.yyp, n, 'datafiles/fonts')]
    if changed:
        p.save()
        print('registered', len(changed), 'included files')
    print('// uk_faces(): file, ref (advance of the reference string), asc, cap; shares of the em')
    for n in FONTS:
        ref, asc, cap = metrics(FONT_DIR / n)
        print(f'{{file:"{n}",ref:{ref:.4f},asc:{asc:.4f},cap:{cap:.4f}}},')
    return 0


def main() -> int:
    args = sys.argv[1:]
    check = '--check' in args
    rc = 0
    if 'fonts' in args or check:
        rc |= fonts(check)
    if 'sprites' in args or check:
        import ui_kit_sprites
        only = [a for a in args if a not in ('fonts', 'sprites', '--check')] or None   # e.g. "sprites title"
        rc |= ui_kit_sprites.run(check, only)
    return rc


if __name__ == '__main__':
    sys.exit(main())
