"""Guardians of the map places (Codex: style samples 06.12.2026, animations 07.12.2026; built in 07.12.2026):
the Wurzelwaechter of the forest and the Torwaechter of the temples.

  python tests/tools/enemies/import_guardians.py            # writes the sprites (then choose "Neu laden" in GameMaker)
  python tests/tools/enemies/import_guardians.py --check    # compares the project with a fresh import

Source (tests/tools/assets/art_paths.py GUARDIANS): <kind>/animation/<state>.png with cells of 256 x 256 px, foot
origin 128/233, time from left to right, rows down, down_left, left, up_left, up, up_right, right, down_right (ruhen
and erwachen: one row, facing down); <kind>/zeichen.png six pictures of 48 x 48 (the floating sign),
<kind>/zeichen_16.png and zeichen_12.png the map symbols.

Built (1 art pixel = 1 world pixel, exact grid, pictures unchanged):
  spr_en_guardian_<kind>_<action>_<dir>   idle (ruhen) and awaken (erwachen) only _down; walk, attack, hurt and death
                                          in all eight directions (Codex drew every direction, nothing is mirrored)
  spr_ui_guardian_sign_<kind>             6 frames, origin 24/47 (it floats above the head)
  spr_ui_guardian_map16_<kind>, spr_ui_guardian_map12_<kind>   map symbols, origin in the middle
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'assets'))
sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'levels'))
import art_paths  # noqa: E402

KINDS = ['wald', 'schrein']
STATES = [('ruhen', 'idle'), ('erwachen', 'awaken'), ('laufen', 'walk'), ('angriff', 'attack'), ('treffer', 'hurt'), ('tod', 'death')]
DIRS = ['down', 'down_left', 'left', 'up_left', 'up', 'up_right', 'right', 'down_right']
CELL = 256
ORIGIN = (128, 233)


def rgba(path):
    return Image.open(path).convert('RGBA')


def build():
    plan, findings = [], []
    for kind in KINDS:
        base = art_paths.GUARDIANS / kind
        meta = json.loads((base / 'figur.json').read_text(encoding='utf-8'))
        if list(meta.get('zelle_px', [])) != [CELL, CELL] or list(meta.get('ursprung_px', [])) != list(ORIGIN):
            findings.append('%s: cell or origin differ from %d/%s' % (kind, CELL, ORIGIN))
        for src, action in STATES:
            im = rgba(base / 'animation' / (src + '.png'))
            info = meta['dateien'].get('animation/%s.png' % src, {})
            n, rows = info.get('bilder', im.width // CELL), info.get('zeilen', im.height // CELL)
            if im.width != n * CELL or im.height != rows * CELL:
                findings.append('%s/%s: %dx%d is not %d x %d cells' % (kind, src, im.width, im.height, n, rows))
                continue
            a = np.asarray(im)[:, :, 3]
            soft = int(((a > 0) & (a < 255)).sum())
            if soft:
                findings.append('%s/%s: %d half transparent pixels' % (kind, src, soft))
            for r in range(rows):
                d = DIRS[r] if rows == 8 else 'down'
                frames = [im.crop((c * CELL, r * CELL, (c + 1) * CELL, (r + 1) * CELL)) for c in range(n)]
                plan.append(('spr_en_guardian_%s_%s_%s' % (kind, action, d), frames, ORIGIN))
        sign = rgba(base / 'zeichen.png')
        plan.append(('spr_ui_guardian_sign_%s' % kind, [sign.crop((i * 48, 0, (i + 1) * 48, 48)) for i in range(sign.width // 48)], (24, 47)))
        plan.append(('spr_ui_guardian_map16_%s' % kind, [rgba(base / 'zeichen_16.png')], (8, 8)))
        plan.append(('spr_ui_guardian_map12_%s' % kind, [rgba(base / 'zeichen_12.png')], (6, 6)))
    return plan, findings


def check(plan, findings):
    for name, frames, origin in plan:
        d = ROOT / 'sprites' / name
        yy = d / (name + '.yy')
        if not yy.is_file():
            findings.append(name + ': not in the project')
            continue
        txt = yy.read_text(encoding='utf-8')
        if '"xorigin":%d,' % origin[0] not in txt.replace(' ', '') or '"yorigin":%d,' % origin[1] not in txt.replace(' ', ''):
            findings.append(name + ': origin differs')
        pngs = [p for p in d.glob('*.png')]
        if len(pngs) != len(frames):
            findings.append('%s: %d frames in the project, %d in the source' % (name, len(pngs), len(frames)))


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--check', action='store_true')
    args = ap.parse_args()
    plan, findings = build()
    print('guardians: %d sprites, %d frames' % (len(plan), sum(len(f) for _, f, _ in plan)))
    if args.check:
        check(plan, findings)
        for f in findings:
            print('FINDING ' + f)
        print('check: %d findings' % len(findings))
        return 1 if findings else 0
    if findings:
        for f in findings:
            print('FINDING ' + f)
        raise SystemExit('findings above; nothing imported')
    import gm_project
    proj = gm_project.Project()
    for name, frames, origin in plan:
        proj.sprite(name, frames, origin, texgroup='Default')
    proj.save()
    print('imported %d sprites (%d new in the project file)' % (len(plan), len(proj.added)))
    return 0


if __name__ == '__main__':
    sys.exit(main())
