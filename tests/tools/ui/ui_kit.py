"""Drawn pieces of the interface (K75): godot/assets/ui/<piece>.png, or <piece>_<n>.png with several pictures.

  python tests/tools/ui/ui_kit.py [PIECE ...]     render them anew (then tests/tools/godot/run.py import)
  python tests/tools/ui/ui_kit.py --check         every piece is there in its size

Each piece is drawn by ui_kit_pieces.html and rendered with Chrome or Edge (headless) on a clear ground, at twice the
size it has on a 1080p screen (the element signs at four times). The fonts beside them (godot/assets/fonts) are free
(SIL Open Font License 1.1, licence texts beside the files).
"""
from __future__ import annotations

import os
import subprocess
import sys
import tempfile
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
OUT = ROOT / 'godot' / 'assets' / 'ui'

PAGE = Path(__file__).with_name('ui_kit_pieces.html')
BROWSERS = [r'C:\Program Files\Google\Chrome\Application\chrome.exe', r'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe']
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


def path(piece: str, frame: int) -> Path:
    return OUT / (f'{piece}.png' if PIECES[piece][2] == 1 else f'{piece}_{frame}.png')


def main() -> int:
    if '--check' in sys.argv:
        bad = [path(p, f).name for p, (w, h, n, _x, _y, k) in PIECES.items() for f in range(n)
               if not path(p, f).exists() or Image.open(path(p, f)).size != (w * k, h * k)]
        print('ui pieces:', 'ok' if not bad else f'missing or wrong size: {bad}')
        return 1 if bad else 0
    browser = next((b for b in BROWSERS if os.path.exists(b)), None)
    if not browser:
        sys.exit('no Chrome or Edge found')
    with tempfile.TemporaryDirectory() as tmp:
        for piece in sys.argv[1:] or PIECES:
            for f in range(PIECES[piece][2]):
                im = render(browser, Path(tmp), piece, f)
                if im.getextrema()[3][1] == 0:
                    raise SystemExit(f'{piece}: empty picture')
                im.save(path(piece, f))
            print(piece)
    return 0


if __name__ == '__main__':
    sys.exit(main())
