"""Heavy hits of the Samurai (Codex, 06.12.2026; built in 07.12.2026): poses of hits 1-9 and the Druckkamm band.

  python tests/tools/vfx/import_samurai_heavy.py [--check]

Sources (tests/tools/assets/art_paths.py):
  SAMURAI_HEAVY_POSES  hit1.png .. hit9.png: 8 time columns x 8 direction rows, cells 160 x 160, origin 80/145. The game
                       draws five directions (down, down_left, left, up_left, up) and mirrors the right-hand ones, so
                       rows 0-4 become spr_fg_samurai_hit<k>_<dir> with 8 frames each (exact grid, hard alpha, no change).
  SAMURAI_CUT          the chosen version C "Druckkamm":
    <form>_<layer>_profil.png   32 x 6: cross profile, a row per time picture, column 0 at the outer edge of the hit
    <form>_<layer>_verlauf.png  64 x 6: length gradient, column 0 at the head of the blade, 63 the end of the tail
    zerfall.png                 64 x 64 decay mask with four grey levels (tiled in world pixels)
    einschlag / glanz / boden / rand _fern|_kern|_nah.png: the single pictures the game puts in place

Built here:
  spr_heavy_band    one data picture for the shader sh_heavy_band (64 x 360, opaque so no texture page trims it):
                    row ((form*3 + layer)*2 + kind)*6 + t, kind 0 = length gradient (64 columns), 1 = cross profile
                    (32 columns, the rest empty); red = grey value, green = opacity, blue and alpha 255.
  spr_heavy_decay   the decay mask, opaque grey.
  spr_heavy_hit_<f|k|n>     impact mark, 48 frames (direction row * 6 + time column), origin 48/48
  spr_heavy_glint_<f|k|n>   flash of the blade at the end of the wind-up, 4 frames, origin 24/24
  spr_heavy_ground_<f|k|n>  dust and pressure on the ground for hits 3, 6, 9 (seen from straight above), 6 frames, 64/64
  spr_heavy_rim_<f|k|n>     tile of the reach rim shown during the wind-up, 4 frames of 32 x 8, origin 0/4

Also written: scripts/heavy_tips/heavy_tips.gml (generated), the tip of the blade in the held pose of the wind-up per
hit and direction, where the blade flashes before the blow (Codex gave no blade points; the tool reads them from the
pictures: the longest bright, nearly grey cluster is the blade, its point farthest from the hands is the tip).

Form numbers (scripts/samurai_heavy, heavy_hit_table): 0 basis, 1 doppelschnitt4_1, 2 doppelschnitt4_2, 3 stich5,
4 welle, 5 stich7, 6 kreuzschnitt8_1, 7 kreuzschnitt8_2, 8 mondsichel9, 9 welle9.
"""
from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'assets'))
sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'levels'))
import art_paths  # noqa: E402

DIRS = ['down', 'down_left', 'left', 'up_left', 'up']   # rows 0-4 of the pose sheets; the right side is mirrored
LAYERS = [('fern', 'f'), ('kern', 'k'), ('nah', 'n')]
# form -> file prefix per layer (the basis and the wave of hit 6 name their core file without a layer)
FORMS = [
    {'fern': 'fern', 'kern': 'kern', 'nah': 'nah'},
    {l: 'doppelschnitt4_1_' + l for l, _ in LAYERS},
    {l: 'doppelschnitt4_2_' + l for l, _ in LAYERS},
    {l: 'stich5_' + l for l, _ in LAYERS},
    {'fern': 'welle_fern', 'kern': 'welle', 'nah': 'welle_nah'},
    {l: 'stich7_' + l for l, _ in LAYERS},
    {l: 'kreuzschnitt8_1_' + l for l, _ in LAYERS},
    {l: 'kreuzschnitt8_2_' + l for l, _ in LAYERS},
    {l: 'mondsichel9_' + l for l, _ in LAYERS},
    {l: 'welle9_' + l for l, _ in LAYERS},
]
SINGLES = {  # name: (file stem, cell w, cell h, columns, rows, origin)
    'hit': ('einschlag', 96, 96, 6, 8, (48, 48)),
    'glint': ('glanz', 48, 48, 4, 1, (24, 24)),
    'ground': ('boden', 128, 128, 6, 1, (64, 64)),
    'rim': ('rand', 32, 8, 4, 1, (0, 4)),
}


def rgba(path):
    return np.array(Image.open(path).convert('RGBA'))


def band_atlas(findings):
    src = art_paths.SAMURAI_CUT
    out = np.zeros((len(FORMS) * 3 * 2 * 6, 64, 4), np.uint8)
    out[:, :, 2] = 255; out[:, :, 3] = 255
    for fi, form in enumerate(FORMS):
        for li, (layer, _) in enumerate(LAYERS):
            for kind, (suffix, width) in enumerate((('verlauf', 64), ('profil', 32))):
                p = src / ('%s_%s.png' % (form[layer], suffix))
                if not p.is_file():
                    findings.append('missing ' + str(p)); continue
                a = rgba(p)
                if a.shape[:2] != (6, width):
                    findings.append('%s: %s, expected 6 x %d' % (p.name, a.shape[:2], width)); continue
                row = ((fi * 3 + li) * 2 + kind) * 6
                out[row:row + 6, :width, 0] = a[:, :, 0]
                out[row:row + 6, :width, 1] = a[:, :, 3]
    return out


def build():
    findings, plan = [], []
    for k in range(1, 10):
        p = art_paths.SAMURAI_HEAVY_POSES / ('hit%d.png' % k)
        if not p.is_file():
            findings.append('missing ' + str(p)); continue
        a = rgba(p)
        if a.shape[:2] != (1280, 1280):
            findings.append('%s: %s, expected 1280 x 1280' % (p.name, a.shape[:2])); continue
        a[:, :, 3] = np.where(a[:, :, 3] >= 128, 255, 0)  # hard transparency (already so in the delivery)
        for r, d in enumerate(DIRS):
            frames = [a[r * 160:(r + 1) * 160, c * 160:(c + 1) * 160].copy() for c in range(8)]
            plan.append(('spr_fg_samurai_hit%d_%s' % (k, d), frames, (80, 145)))
    plan.append(('spr_heavy_band', [band_atlas(findings)], (0, 0)))
    z = art_paths.SAMURAI_CUT / 'zerfall.png'
    if z.is_file():
        g = np.array(Image.open(z).convert('L'))
        plan.append(('spr_heavy_decay', [np.dstack([g, g, g, np.full_like(g, 255)])], (0, 0)))
    else:
        findings.append('missing ' + str(z))
    for name, (stem, w, h, cols, rows, origin) in SINGLES.items():
        for layer, short in LAYERS:
            p = art_paths.SAMURAI_CUT / ('%s_%s.png' % (stem, layer))
            if not p.is_file():
                findings.append('missing ' + str(p)); continue
            a = rgba(p)
            if a.shape[:2] != (h * rows, w * cols):
                findings.append('%s: %s, expected %d x %d' % (p.name, a.shape[:2], h * rows, w * cols)); continue
            frames = [a[r * h:(r + 1) * h, c * w:(c + 1) * w].copy() for r in range(rows) for c in range(cols)]
            plan.append(('spr_heavy_%s_%s' % (name, short), frames, origin))
    return plan, findings


HOLD = {4: 1, 8: 1}   # pose held at the end of the wind-up: column 3, or 2 for the two-cut hits 4 and 8


def blade_tip(cell):
    """(dx, dy) of the blade tip from the origin 80/145, or None when the blade is hidden (sheathed, behind the body)."""
    from scipy import ndimage
    c = cell.astype(int); mx = c[..., :3].max(2); mn = c[..., :3].min(2)
    bright = (c[..., 3] > 0) & (mx >= 170) & ((mx - mn) <= 0.27 * mx)
    lab, n = ndimage.label(bright, structure=np.ones((3, 3)))
    best = None
    for i in range(1, n + 1):
        ys, xs = np.nonzero(lab == i)
        ext = max(xs.max() - xs.min(), ys.max() - ys.min())
        if len(xs) >= 6 and ext >= 9 and (best is None or ext > best[0]):
            best = (ext, xs, ys)
    if best is None:
        return None
    _, xs, ys = best
    d = (xs - 80) ** 2 + (ys - 108) ** 2   # farthest from the hands at the middle of the body
    i = int(np.argmax(d))
    return int(xs[i]) - 80, int(ys[i]) - 145


def tips_source():
    rows = []
    for k in range(1, 10):
        a = rgba(art_paths.SAMURAI_HEAVY_POSES / ('hit%d.png' % k))
        col = HOLD.get(k, 2); row = []
        for r in range(len(DIRS)):
            t = blade_tip(a[r * 160:(r + 1) * 160, col * 160:(col + 1) * 160])
            row.append('[%d,%d]' % t if t else 'undefined')
        rows.append('[' + ','.join(row) + ']')
    nl = chr(10)
    return nl.join([
        '// Generated by tests/tools/vfx/import_samurai_heavy.py from the poses of Codex - do not edit.',
        '/// Tip of the blade in the held wind-up pose of heavy hit _k (1-9), drawn direction _d (0 down, 1 down_left,',
        '/// 2 left, 3 up_left, 4 up): [dx, dy] from the foot origin, undefined when the blade is hidden.',
        'function heavy_tip(_k,_d) {',
        '    static T=[' + (',' + nl + '        ').join(rows) + '];',
        '    return T[clamp(_k,1,9)-1][clamp(_d,0,4)];',
        '}', ''])


def check(plan, findings):
    for name, frames, origin in plan:
        folder = ROOT / 'sprites' / name; yy = folder / (name + '.yy')
        if not yy.is_file():
            findings.append(name + ': not in the project'); continue
        text = yy.read_text(encoding='utf-8')
        order = re.findall(r'\{"\$GMSpriteFrame":"v1","%Name":"([^"]+)"', text)
        if len(order) != len(frames):
            findings.append('%s: %d frames in the project, %d expected' % (name, len(order), len(frames))); continue
        m = re.search(r'"xorigin":(\d+),\s*"yorigin":(\d+)', text)
        if m and (int(m.group(1)), int(m.group(2))) != tuple(origin):
            findings.append('%s: origin %s, expected %s' % (name, m.groups(), origin))
        for i, f in enumerate(frames):
            if not np.array_equal(rgba(folder / (order[i] + '.png')), f):
                findings.append('%s %d: differs from the source' % (name, i)); break


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--check', action='store_true')
    args = ap.parse_args()
    plan, findings = build()
    print('samurai heavy: %d sprites, %d frames' % (len(plan), sum(len(f) for _, f, _ in plan)))
    if args.check:
        check(plan, findings)
        tp = ROOT / 'scripts' / 'heavy_tips' / 'heavy_tips.gml'
        if not tp.is_file() or tp.read_text(encoding='utf-8').replace(chr(13), '') != tips_source():
            findings.append('scripts/heavy_tips/heavy_tips.gml is not current')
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
    proj.script('heavy_tips', tips_source())
    proj.save()
    print('imported %d sprites (%d new in the project file)' % (len(plan), len(proj.added)))
    return 0


if __name__ == '__main__':
    sys.exit(main())
