"""Drawn pieces of the interface as sprites spr_uk_* (K75; called by ui_kit_assets.py sprites).

Each piece is drawn by ui_kit_pieces.html and rendered with Chrome or Edge (headless) on a clear ground, at twice the
size it has on a 1080p screen (the element signs at four times), into the texture group UI, which keeps mipmaps: the
game draws them at half size (uk_piece in scripts/ui_kit), sharp at 1080p and clean on smaller and larger windows.
"""
from __future__ import annotations

import copy
import os
import subprocess
import sys
import tempfile
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'levels'))
from gm_project import Project  # noqa: E402

PAGE = Path(__file__).with_name('ui_kit_pieces.html')
BROWSERS = [r'C:\Program Files\Google\Chrome\Application\chrome.exe', r'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe']
GROUP = 'UI'
# pieces drawn as thin stretched strips go to a group without mipmaps (uk_fill must not switch the mip mode: on a page
# with mipmaps every switch unpacks the whole page again)
GROUP_OF = {'fill': 'Default'}
# piece -> (width, height, frames, origin x, origin y, scale); sizes and origin in pixels of a 1080p screen
PIECES = {
    'globe': (260, 264, 2, 130, 130, 2),
    'motes': (160, 160, 1, 80, 80, 2),
    'phial': (60, 60, 2, 30, 30, 2),
    'elem': (24, 24, 7, 12, 12, 4),
    'heart': (26, 24, 2, 13, 12, 2),
    'plate': (688, 190, 1, 44, 30, 2),
    'mapframe': (324, 322, 2, 44, 30, 2),
    'slot': (80, 80, 1, 4, 4, 2),
    'rank': (34, 34, 1, 17, 17, 2),
    'medal': (70, 70, 1, 35, 35, 2),
    'bosscap': (64, 38, 1, 0, 0, 2),
    'divider': (300, 20, 1, 150, 0, 2),
    'fill': (8, 22, 3, 0, 0, 2),
}
# full pictures -> (constant in art_paths, file below it, size on a 1080p screen); drawn behind the menus of concept C
PICTURES = {
    'title': ('UI_CONCEPTS_K75', 'szenen/title.jpg', (1920, 1080)),
}


def picture(name: str) -> Image.Image:
    sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'assets'))
    import art_paths
    const, rel, size = PICTURES[name]
    im = Image.open(getattr(art_paths, const) / rel).convert('RGBA')
    return im if im.size == size else im.resize(size, Image.LANCZOS)


def render(browser: str, work: Path, piece: str, frame: int) -> Image.Image:
    w, h, _n, _ox, _oy, k = PIECES[piece]
    out = work / f'{piece}_{frame}.png'
    url = PAGE.as_uri() + f'?p={piece}&f={frame}&w={w}&h={h}'
    subprocess.run([browser, '--headless=new', '--disable-gpu', '--hide-scrollbars', '--allow-file-access-from-files',
                    '--default-background-color=00000000', f'--force-device-scale-factor={k}', f'--window-size={w},{h}',
                    '--virtual-time-budget=2000', '--user-data-dir=' + str(work / 'profile'), '--screenshot=' + str(out), url],
                   capture_output=True, text=True, timeout=120)
    im = Image.open(out).convert('RGBA')
    if im.size != (w * k, h * k):
        raise SystemExit(f'{piece} frame {frame}: {im.size}, expected {(w * k, h * k)}')
    return im


def run(check: bool, only: list[str] | None = None) -> int:
    if check:
        bad = []
        for piece, (w, h, n, _ox, _oy, k) in PIECES.items():
            d = ROOT / 'sprites' / f'spr_uk_{piece}'
            pngs = [p for p in d.glob('*.png')] if d.exists() else []
            if len(pngs) != n or any(Image.open(p).size != (w * k, h * k) for p in pngs):
                bad.append(piece)
        for name, (_c, _r, size) in PICTURES.items():
            d = ROOT / 'sprites' / f'spr_uk_{name}'
            pngs = [p for p in d.glob('*.png')] if d.exists() else []
            if len(pngs) != 1 or Image.open(pngs[0]).size != size:
                bad.append(name)
        print('sprites:', 'ok' if not bad else f'missing or wrong size: {bad}')
        return 1 if bad else 0
    browser = next((b for b in BROWSERS if os.path.exists(b)), None)
    if not browser:
        sys.exit('no Chrome or Edge found')
    p = Project()
    groups = p.yyp['TextureGroups']
    if not any(g['name'] == GROUP for g in groups):
        g = copy.deepcopy(next(g for g in groups if g['name'] == 'Probe_Tempel'))   # a group with mipmaps
        g['name'] = g['%Name'] = GROUP
        groups.append(g)
    with tempfile.TemporaryDirectory() as tmp:
        work = Path(tmp)
        for piece, (w, h, n, ox, oy, k) in PIECES.items():
            if only and piece not in only:
                continue
            frames = [render(browser, work, piece, f) for f in range(n)]
            if all(im.getextrema()[3][1] == 0 for im in frames):
                raise SystemExit(f'{piece}: empty picture')
            import numpy as np
            p.sprite(f'spr_uk_{piece}', [np.asarray(im) for im in frames], (ox * k, oy * k), texgroup=GROUP_OF.get(piece, GROUP))
            print(f'spr_uk_{piece}', n, 'frames', frames[0].size)
    import numpy as np
    for name in PICTURES:
        if only and name not in only:
            continue
        im = picture(name)
        p.sprite(f'spr_uk_{name}', [np.asarray(im)], (0, 0), texgroup=GROUP)
        print(f'spr_uk_{name}', im.size)
    p.save()
    return 0
