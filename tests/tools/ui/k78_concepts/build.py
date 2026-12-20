"""K78 concept pictures of the display: buffs and debuffs with the heal number, three versions over a real HUD picture.

    python tests/tools/ui/k78_concepts/build.py

Writes <concept folder>/buffs_<A|B|C>_<hud|pause>.png and symbole_stile.png (eight symbols in three styles; 1920 x 1080),
rendered by headless Chrome or Edge from buffs.html and icons.html. The scene is <concept folder>/szenen/hud.png, a capture of the run HUD (run_native_harness.py uik75,
hud-calm-1080.png). Work folder: %LOCALAPPDATA%/FirstGame-Tests/k78-concepts.
"""
from __future__ import annotations

import json
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'assets'))
import art_paths as AP  # noqa: E402

OUT = AP.UI_CONCEPTS_K78
WORK = Path(os.environ.get('LOCALAPPDATA', str(ROOT.parent))) / 'FirstGame-Tests' / 'k78-concepts'
BROWSERS = [r'C:\Program Files\Google\Chrome\Application\chrome.exe', r'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe']
# picture in the page -> (sprite, frame)
ICONS = {'form_schild_0': ('icon_form_schild', 0), 'ab_302': ('icon_ab_302', 0), 'ab_309': ('icon_v2_205', 0), 'ab_312': ('icon_v2_218', 0),
         'tal_215': ('icon_v2_215', 0), 'eq_ring': ('spr_eqi_ring', 2),
         # the symbols of today next to the three new styles (icons.html)
         'form_regen_1': ('icon_form_regen', 1), 'form_geschoss_2': ('icon_form_geschoss', 2), 'form_nova_3': ('icon_form_nova', 3), 'form_flaeche_4': ('icon_form_flaeche', 4),
         'form_welle_5': ('icon_form_welle', 5), 'form_nova_6': ('icon_form_nova', 6), 'form_faecher_7': ('icon_form_faecher', 7)}


def sprite_frames(name: str) -> list[Path]:
    d = ROOT / 'sprites' / name
    yy = json.loads(re.sub(r',(\s*[}\]])', r'\1', (d / (name + '.yy')).read_text(encoding='utf-8')))
    return [d / (f['name'] + '.png') for f in yy['frames']]


def shots(page: str, jobs: list[tuple[str, str]]) -> int:
    """jobs: (query, output name). Returns the number of failed pictures."""
    browser = next((b for b in BROWSERS if os.path.exists(b)), None)
    if not browser:
        sys.exit('no Chrome or Edge found')
    for sub in ('assets', 'fonts', 'scenes', 'pages'):
        (WORK / sub).mkdir(parents=True, exist_ok=True)
    for p in (ROOT / 'datafiles' / 'fonts').glob('*.ttf'):
        shutil.copyfile(p, WORK / 'fonts' / p.name)
    for p in (OUT / 'szenen').glob('*.*'):
        shutil.copyfile(p, WORK / 'scenes' / p.name)
    for key, (spr, frame) in ICONS.items():
        fr = sprite_frames(spr)
        shutil.copyfile(fr[min(frame, len(fr) - 1)], WORK / 'assets' / (key + '.png'))
    shutil.copyfile(HERE / page, WORK / 'pages' / page)
    bad = 0
    for query, name in jobs:
        out, tmp = OUT / name, WORK / name
        tmp.unlink(missing_ok=True)
        subprocess.run([browser, '--headless=new', '--disable-gpu', '--hide-scrollbars', '--allow-file-access-from-files',
                        '--force-device-scale-factor=1', '--window-size=1920,1080', '--virtual-time-budget=4000',
                        '--user-data-dir=' + str(WORK / 'browser-profile'), '--screenshot=' + str(tmp),
                        (WORK / 'pages' / page).as_uri() + '?' + query], capture_output=True, text=True, timeout=180)
        ok = tmp.exists() and Image.open(tmp).size == (1920, 1080)
        if ok:
            Image.open(tmp).convert('RGB').save(out, optimize=True)
        bad += 0 if ok else 1
        print(name, 'ok' if ok else 'FAIL')
    return bad


if __name__ == '__main__':
    OUT.mkdir(parents=True, exist_ok=True)
    bad = shots('buffs.html', [(f'v={v}&s={s}', f'buffs_{v.upper()}_{s}.png') for v in 'abc' for s in ('hud', 'pause')])
    bad += shots('icons.html', [('', 'symbole_stile.png')])
    sys.exit(1 if bad else 0)
