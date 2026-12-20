"""Signs of the debuffs in the buff bar (K78): renders glyphs.html with headless Chrome or Edge and writes the sprite
spr_buff_glyph (5 frames of 96 px: Gift, Wurzeln, Verlangsamt, Brennen, Markierung). GameMaker closed.

    python tests/tools/ui/k78_concepts/glyphs.py
"""
from __future__ import annotations

import os
import subprocess
import sys
from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'levels'))
from gm_project import Project  # noqa: E402

WORK = Path(os.environ.get('LOCALAPPDATA', str(ROOT.parent))) / 'FirstGame-Tests' / 'k78-concepts'
BROWSERS = [r'C:\Program Files\Google\Chrome\Application\chrome.exe', r'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe']
N, SIZE = 5, 96

if __name__ == '__main__':
    browser = next((b for b in BROWSERS if os.path.exists(b)), None)
    if not browser:
        sys.exit('no Chrome or Edge found')
    WORK.mkdir(parents=True, exist_ok=True)
    tmp = WORK / 'glyphs.png'
    tmp.unlink(missing_ok=True)
    subprocess.run([browser, '--headless=new', '--disable-gpu', '--hide-scrollbars', '--force-device-scale-factor=1', f'--window-size={N * SIZE},{SIZE}',
                    '--user-data-dir=' + str(WORK / 'browser-profile'), '--screenshot=' + str(tmp), (HERE / 'glyphs.html').as_uri()],
                   capture_output=True, text=True, timeout=120)
    strip = Image.open(tmp).convert('RGBA')
    if strip.size != (N * SIZE, SIZE):
        sys.exit(f'unexpected size {strip.size}')
    p = Project()
    p.sprite('spr_buff_glyph', [np.asarray(strip.crop((i * SIZE, 0, (i + 1) * SIZE, SIZE))) for i in range(N)], (0, 0), texgroup='UI')
    p.save()
    print('spr_buff_glyph', N, 'frames')
