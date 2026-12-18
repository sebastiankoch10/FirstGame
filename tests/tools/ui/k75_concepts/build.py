"""K75 concept pictures of the new UI: three versions on three screens each, laid over real scenes of the game.

    python tests/tools/ui/k75_concepts/build.py [a b c] [hud menu levelup]

Versions: a dark pixel metal (drawn on the 960 x 540 grid of the world, shown at twice the size), b dark fantasy,
c modern and plain (both in the full 1920 x 1080). The pages a.html, b.html, c.html share the content in data.js
(real names of the game, sample numbers) and are rendered by headless Chrome or Edge.

Scenes: <concept folder>/szenen/boss.jpg, title.jpg, horde.jpg (1920 x 1080 captures of record_scene.py --full).
Work folder: %LOCALAPPDATA%/FirstGame-Tests/k75-concepts (sprite frames of the game, the pages, fonts). The free
fonts of b and c (Cinzel, Alegreya Sans, Barlow; OFL) are fetched once from the Google Fonts repository; they only
enter the project with the version the user chooses.
"""
from __future__ import annotations

import json
import os
import re
import shutil
import subprocess
import sys
import urllib.request
from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'assets'))
import art_paths as AP  # noqa: E402

OUT = AP.UI_CONCEPTS_K75
WORK = Path(os.environ.get('LOCALAPPDATA', str(ROOT.parent))) / 'FirstGame-Tests' / 'k75-concepts'
NAMES = {'hud': '1_kampf_boss', 'menu': '2_hauptmenue', 'levelup': '3_levelup'}
FORMS = ['geschoss', 'faecher', 'strahl', 'kette', 'nova', 'regen', 'flaeche', 'wirbel', 'welle', 'beschwoerung',
         'aura', 'schild', 'begleiter', 'schritt', 'wall']
ELEMENTS = ['fire', 'ice', 'lightning', 'wind', 'earth', 'light', 'dark']
FONT_BASE = 'https://raw.githubusercontent.com/google/fonts/main/ofl/'
FONTS = {'Cinzel.ttf': 'cinzel/Cinzel%5Bwght%5D.ttf', 'CinzelDecorative-Bold.ttf': 'cinzeldecorative/CinzelDecorative-Bold.ttf',
         'AlegreyaSans-Regular.ttf': 'alegreyasans/AlegreyaSans-Regular.ttf', 'AlegreyaSans-Medium.ttf': 'alegreyasans/AlegreyaSans-Medium.ttf',
         'AlegreyaSans-Bold.ttf': 'alegreyasans/AlegreyaSans-Bold.ttf', 'AlegreyaSans-Italic.ttf': 'alegreyasans/AlegreyaSans-Italic.ttf',
         'Barlow-Regular.ttf': 'barlow/Barlow-Regular.ttf', 'Barlow-Medium.ttf': 'barlow/Barlow-Medium.ttf', 'Barlow-SemiBold.ttf': 'barlow/Barlow-SemiBold.ttf',
         'BarlowCondensed-Medium.ttf': 'barlowcondensed/BarlowCondensed-Medium.ttf', 'BarlowCondensed-SemiBold.ttf': 'barlowcondensed/BarlowCondensed-SemiBold.ttf',
         'BarlowCondensed-Bold.ttf': 'barlowcondensed/BarlowCondensed-Bold.ttf'}
BROWSERS = [r'C:\Program Files\Google\Chrome\Application\chrome.exe', r'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe']


def sprite_frames(name: str) -> list[Path]:
    """Frame files of a sprite in the order of its .yy (file names alone are not ordered)."""
    d = ROOT / 'sprites' / name
    yy = json.loads(re.sub(r',(\s*[}\]])', r'\1', (d / (name + '.yy')).read_text(encoding='utf-8')))
    return [d / (f['name'] + '.png') for f in yy['frames']]


def prepare() -> None:
    for sub in ('assets', 'fonts', 'scenes', 'pages'):
        (WORK / sub).mkdir(parents=True, exist_ok=True)
    for f in FORMS:  # icon frames: 0 steel, 1-7 the elements
        for i, p in enumerate(sprite_frames('icon_form_' + f)):
            shutil.copyfile(p, WORK / 'assets' / f'form_{f}_{i}.png')
    for e in ELEMENTS:
        for suf in ('', '_big'):
            shutil.copyfile(sprite_frames('spr_elem_' + e + suf)[0], WORK / 'assets' / f'elem_{e}{suf}.png')
    for p in AP.UI_FONT.glob('PixelOperator*.ttf'):
        shutil.copyfile(p, WORK / 'fonts' / p.name)
    for name, src in FONTS.items():
        if not (WORK / 'fonts' / name).exists():
            urllib.request.urlretrieve(FONT_BASE + src, WORK / 'fonts' / name)
    for n in ('boss', 'title', 'horde'):
        src = OUT / 'szenen' / (n + '.jpg')
        if not src.exists():
            sys.exit(f'scene missing: {src}')
        shutil.copyfile(src, WORK / 'scenes' / (n + '.jpg'))
    for p in list(HERE.glob('*.html')) + [HERE / 'data.js']:
        shutil.copyfile(p, WORK / 'pages' / p.name)


def main() -> int:
    args = [a.lower() for a in sys.argv[1:]]
    vers = [a for a in args if a in ('a', 'b', 'c')] or ['a', 'b', 'c']
    screens = [a for a in args if a in NAMES] or list(NAMES)
    browser = next((b for b in BROWSERS if os.path.exists(b)), None)
    if not browser:
        sys.exit('no Chrome or Edge found')
    prepare()
    OUT.mkdir(parents=True, exist_ok=True)
    bad = 0
    for v in vers:
        for s in screens:
            out = OUT / f'{v.upper()}_{NAMES[s]}.png'
            tmp = WORK / out.name
            if tmp.exists():
                tmp.unlink()
            size, scale = ('960,540', '2') if v == 'a' else ('1920,1080', '1')
            url = (WORK / 'pages' / (v + '.html')).as_uri() + '?s=' + s
            subprocess.run([browser, '--headless=new', '--disable-gpu', '--hide-scrollbars', '--allow-file-access-from-files',
                            '--force-device-scale-factor=' + scale, '--window-size=' + size, '--virtual-time-budget=4000',
                            '--user-data-dir=' + str(WORK / 'browser-profile'), '--screenshot=' + str(tmp), url],
                           capture_output=True, text=True, timeout=180)
            ok = tmp.exists() and Image.open(tmp).size == (1920, 1080)
            if ok:
                Image.open(tmp).convert('RGB').save(out, optimize=True)
            bad += 0 if ok else 1
            print(out.name, 'ok' if ok else 'FAIL')
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())
