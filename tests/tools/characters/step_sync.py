"""Walk and run frames that stand on the ground (K77): register on the body, measure the stride, write scripts/step_sync.

The deliveries placed every frame on its feet (a landmark in the band of the lowest pixels). With one foot on the
ground that foot sits on the origin in every frame, so it slides along with the figure while the body jumps back and
forth by up to a quarter of its height. This tool measures every walk and run sheet of the player looks and the fox:

- x offset of each frame so the body keeps its place (median x of the upper body, which long thin weapons barely move);
  the frames keep their height, so the feet stay on the ground line. The classic looks keep their alignment: their
  import already set upright frames on the head, and a big ponytail or cape would pull the median off;
- in the side view: how far the standing foot moves back per frame relative to the body. That speed times the number of
  frames is the stride of one cycle; the game advances the cycle by the distance the figure really covers;
- the frame of the first contact (front foot furthest ahead), so walk and run and all directions share one phase.

Usage:
  python tests/tools/characters/step_sync.py            write scripts/step_sync/step_sync.gml and print the table
  python tests/tools/characters/step_sync.py --check    exit 1 if the generated script is not current
  python tests/tools/characters/step_sync.py --sheet NAME [--out PNG]  frames before and after, body line, feet marks
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[3]
OUT = ROOT / 'scripts' / 'step_sync' / 'step_sync.gml'
DIRS = ['left', 'down_left', 'down', 'up_left', 'up']  # left first: the side view gives stride and contact
# Only the classic Samurai and the new Arkanistin with her fox (user 19.12.2026); every other look keeps its old
# playback. --all measures the others too (table only, never written).
LOOKS = [('spr_fg_', 'samurai'), ('spr_alt_', 'arcanist'), ('spr_alt_', 'fox')]
ALL = [('spr_fg_', a) for a in ('hero', 'arcanist', 'ranger', 'samurai', 'fox')] + \
      [('spr_alt_', a) for a in ('hero', 'arcanist', 'ranger', 'samurai', 'fox')]
ACTIONS = ['walk', 'run']
# Authored playback before K77 (objects/ObjectPlayer Step_0, scripts/arcanist_fox) and the class speeds
# (objects/ObjectPlayer Create_0, units per step at 60 steps/s): only for the before/after table.
OLD_FPS = {'walk': 8, 'run': 11, 'fox': 12}
SPEED = {'hero': 3.2, 'arcanist': 2.8, 'ranger': 4.2, 'samurai': 3.4}
PLAYER_SCALE = 1.3
PAINTED = ('hero', 'ranger', 'samurai', 'arcanist', 'fox')  # new looks drawn at half size (2 image pixels per unit)
LAMBDA = 1.0


def sprite(name):
    d = ROOT / 'sprites' / name
    yy = d / f'{name}.yy'
    if not yy.exists():
        return None
    y = json.loads(re.sub(r',(\s*[}\]])', r'\1', yy.read_text(encoding='utf-8-sig')))
    seq = y.get('sequence', {})
    ox = y.get('xorigin', seq.get('xorigin'))
    oy = y.get('yorigin', seq.get('yorigin'))
    frames = [np.array(Image.open(d / f"{f['name']}.png").convert('RGBA')) for f in y['frames']]
    return dict(name=name, frames=frames, ox=ox, oy=oy)


def runs(v):
    out, s = [], None
    for i, b in enumerate(list(v) + [False]):
        if b and s is None:
            s = i
        if not b and s is not None:
            out.append((s, i - 1))
            s = None
    return out


def analyse(sp, keep=False):
    """Per frame: body x (median of the upper body; keep: the sprite's own origin, nothing moves), figure height,
    ground contacts (centres, sprite x)."""
    rows = []
    masks = [f[:, :, 3] >= 96 for f in sp['frames']]
    lows = [int(np.where(m.any(1))[0].max()) for m in masks]
    ground = int(np.median(lows))
    for m in masks:
        ys = np.where(m.any(1))[0]
        top = int(ys.min())
        h = max(1, ground - top)
        band = m[top + int(.08 * h):top + int(.5 * h)]
        xs = np.where(band)[1]
        body = float(sp['ox']) if keep or not len(xs) else float(np.median(xs))
        # the band just above the ground line: drawn ground lines and shadows under the feet are one or two rows thin,
        # the flail's ball and cut-off scraps lie far from the body
        cut = 2 if sp['name'].startswith('spr_fg_') else max(1, int(.015 * h))  # the classic art draws a 2-row line
        g = m[max(0, ground - max(3, int(.07 * h))):ground - cut + 1].any(0)
        feet = [(s + e) / 2 for s, e in runs(g) if e - s >= max(1, int(.025 * h)) and abs((s + e) / 2 - body) <= .42 * h]
        rows.append(dict(body=body, h=h, feet=feet))
    return rows


def stride(rows):
    """Standing foot travel per frame (relative to the body, + = backwards for a figure facing left), the matched
    transitions and the contact frame."""
    n = len(rows)
    h = float(np.median([r['h'] for r in rows]))
    rel = [[f - r['body'] for f in r['feet']] for r in rows]
    pairs = []
    for k in range(n):
        a, b = rel[k], rel[(k + 1) % n]
        cand = [(fb - fa, fa, fb) for fa in a for fb in b if -.03 * h <= fb - fa <= .4 * h]
        if cand:
            t = min(cand, key=lambda c: abs(c[0]))
            pairs.append((k, t[1], t[2]))
    travel = [fb - fa for k, fa, fb in pairs]
    v = float(np.mean(travel)) if travel else 0.0
    doubles = [(min(r), k) for k, r in enumerate(rel) if len(r) >= 2 and max(r) - min(r) > .15 * h]
    contact = min(doubles)[1] if doubles else 0
    return v, pairs, contact, h


def offsets(rows):
    ref = float(np.mean([r['body'] for r in rows]))
    return [round(ref - r['body']) for r in rows]


def family(prefix, actor, action):
    out = {}
    for d in DIRS:
        sp = sprite(f'{prefix}{actor}_{action}_{d}')
        if sp is not None:
            out[d] = sp
    return out


def smooth(pairs, n, v, h, lam=LAMBDA):
    """Small extra x shift per frame so the standing foot moves back more evenly: least squares of the foot's slip
    plus lam times the shift (the body may move a little unevenly, as it does in a real step), capped at 4 % of
    the height."""
    if len(pairs) < 3:
        return [0.0] * n
    rows, rhs = [], []
    for k, fa, fb in pairs:
        r = np.zeros(n); r[(k + 1) % n] += 1; r[k] -= 1
        rows.append(r); rhs.append(v - (fb - fa))
    for k in range(n):
        r = np.zeros(n); r[k] = np.sqrt(lam); rows.append(r); rhs.append(0.0)
    r = np.ones(n) * 10; rows.append(r); rhs.append(0.0)
    c = np.linalg.lstsq(np.array(rows), np.array(rhs), rcond=None)[0]
    return list(np.clip(c, -.04 * h, .04 * h))


def measure(looks=LOOKS):
    sheets, table = {}, []
    for prefix, actor in looks:
        walked = None
        for action in ACTIONS:
            fam = family(prefix, actor, action)
            if 'left' not in fam:
                continue
            keep = prefix == 'spr_fg_'  # the classic import already aligned upright frames on the head: keep that
            side = analyse(fam['left'], keep)
            v, pairs, contact, h = stride(side)  # relative to the body, so the registration does not change it
            n_left = len(side)
            same = action == 'run' and walked is not None and walked[0] == [f.tobytes() for f in fam['left']['frames']]
            if same:  # the run is the walk's drawing (classic Samurai): the same stride, not a second guess
                v, pairs, contact, h = walked[1]
            scale = (1.0 if actor == 'fox' else PLAYER_SCALE) * (.5 if prefix == 'spr_alt_' and actor in PAINTED else 1.0)
            v_base = SPEED.get(actor, SPEED['arcanist']) * 60  # the fox keeps up with the Arkanistin
            fps = OLD_FPS['fox' if actor == 'fox' else action]
            d_old = v_base / fps / scale  # sprite px the figure moved per frame before K77
            # a cycle of two steps is about one to two body heights; drawings whose feet barely move (the classic looks
            # shuffle under armour and cloak) keep their old rate at the class speed and only follow the real speed
            measured = len(pairs) >= 4 and v * n_left >= (.6 if action == 'walk' or same else 1.0) * h
            if action == 'walk':
                walked = ([f.tobytes() for f in fam['left']['frames']], (v, pairs, contact, h))
            if not measured:
                v = d_old
            length = v * n_left
            c = smooth(pairs, n_left, v, h) if measured and not keep else [0.0] * n_left
            before, after, after2 = [], [], []
            for k, fa, fb in pairs:
                k1 = (k + 1) % n_left
                after.append((fb - fa) - v)
                after2.append((fb - fa) + c[k1] - c[k] - v)
                before.append((side[k1]['body'] + fb) - (side[k]['body'] + fa) - d_old)
            rms = lambda xs: float(np.sqrt(np.mean(np.square(xs)))) * scale if xs else float('nan')
            table.append(dict(sheet=f'{prefix}{actor}_{action}', frames=n_left, stride=length * scale, height=h * scale,
                              measured=measured, contact=contact, matched=len(pairs), before=rms(before), after=rms(after),
                              after2=rms(after2), shift=float(np.max(np.abs(c))) * scale,
                              body=float(np.ptp([r['body'] for r in side])) * scale))
            p0 = contact / n_left if measured else 0.0
            for d, sp in fam.items():
                rows = side if d == 'left' else analyse(sp, keep)
                ox = offsets(rows)
                if d == 'left' and len(c) == len(ox):
                    ox = [round(o + ci) for o, ci in zip([ref_free(rows, k) for k in range(len(rows))], c)]
                sheets[sp['name']] = dict(n=len(rows), len=round(length, 2), p0=round(p0, 4), ox=ox)
    return sheets, table


def ref_free(rows, k):
    ref = float(np.mean([r['body'] for r in rows]))
    return ref - rows[k]['body']


def script_text(sheets):
    lines = ['// Generated by tests/tools/characters/step_sync.py (K77). Do not edit by hand.',
             '/// Walk or run sheet of a player look or the fox: n frames, len = stride of one cycle in sprite pixels (side',
             '/// view), p0 = phase of the first contact, ox = x offset per frame that keeps the body in place (sprite pixels).',
             '/// undefined for any other sprite.',
             'function step_sync_sheet(_name) {',
             '    static t={']
    keys = sorted(sheets)
    for i, k in enumerate(keys):
        s = sheets[k]
        lines.append(f"        {k}:{{n:{s['n']},len:{s['len']},p0:{s['p0']},ox:[{','.join(str(o) for o in s['ox'])}]}}" + (',' if i < len(keys) - 1 else ''))
    lines += ['    };', '    return variable_struct_exists(t,_name) ? t[$ _name] : undefined;', '}', '']
    return '\n'.join(lines)


def contact_sheet(name, out):
    sp = sprite(name)
    if sp is None:
        raise SystemExit(f'no sprite {name}')
    rows = analyse(sp)
    offs = offsets(rows)
    fr = sp['frames']
    h, w = fr[0].shape[:2]
    s = 3
    img = Image.new('RGBA', (w * s * len(fr), h * s * 2 + 30), (34, 36, 44, 255))
    dr = ImageDraw.Draw(img)
    for row, shift in enumerate([[0] * len(fr), offs]):
        for k, f in enumerate(fr):
            im = Image.fromarray(f).resize((w * s, h * s), Image.NEAREST)
            x0, y0 = k * w * s, row * (h * s + 15)
            img.alpha_composite(im, (x0 + shift[k] * s, y0))
            bx = rows[k]['body'] + shift[k]
            dr.line([(x0 + bx * s, y0), (x0 + bx * s, y0 + h * s)], fill=(90, 200, 255, 140))
            dr.line([(x0 + sp['ox'] * s, y0 + sp['oy'] * s - 6), (x0 + sp['ox'] * s, y0 + sp['oy'] * s + 6)], fill=(255, 90, 90, 255))
            for ft in rows[k]['feet']:
                fx = x0 + (ft + shift[k]) * s
                dr.ellipse([fx - 4, y0 + sp['oy'] * s - 4, fx + 4, y0 + sp['oy'] * s + 4], outline=(255, 230, 80, 255))
        dr.text((4, row * (h * s + 15) + 2), 'vorher (am Fuss)' if row == 0 else 'nachher (am Koerper)', fill=(255, 255, 255, 255))
    img.convert('RGB').save(out)
    print(out)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--check', action='store_true')
    ap.add_argument('--sheet')
    ap.add_argument('--out')
    ap.add_argument('--all', action='store_true')
    a = ap.parse_args()
    if a.sheet:
        contact_sheet(a.sheet, a.out or str(ROOT / f'{a.sheet}_steps.png'))
        return
    sheets, table = measure(ALL if a.all else LOOKS)
    text = script_text(sheets)
    print(f"{'Folge':26} {'Bilder':>6} {'Hoehe':>6} {'Zyklus':>7} {'gemessen':>8} {'Kontakt':>7} {'Paare':>5} {'vorher':>7} {'Koerper':>8} {'nachher':>8} {'geglaettet':>10} {'Versatz':>7}")
    for r in table:
        print(f"{r['sheet']:26} {r['frames']:6} {r['height']:6.0f} {r['stride']:7.1f} {('ja' if r['measured'] else 'alt'):>8} {r['contact']:7} {r['matched']:5} "
              f"{r['before']:7.1f} {r['body']:8.1f} {r['after']:8.1f} {r['after2']:10.1f} {r['shift']:7.1f}")
    print('Welteinheiten. Zyklus: zwei Schritte; gemessen alt = bisheriger Takt bei Klassentempo. vorher/nachher/geglaettet: '
          'mittleres Gleiten des Standfusses je Bild; Koerper: Hin- und Herspringen vorher; Versatz: groesste Zusatzverschiebung.')
    if a.all:
        return
    if a.check:
        cur = OUT.read_text(encoding='utf-8') if OUT.exists() else ''
        if cur.replace('\r\n', '\n') != text:
            print('step_sync: scripts/step_sync/step_sync.gml is not current')
            sys.exit(1)
        print('step_sync: current')
        return
    sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'levels'))
    import gm_project
    gm_project.Project().script('step_sync', text)  # writes .gml and .yy (IDE folder); the project file only below
    yyp = ROOT / 'FirstGame.yyp'
    t = yyp.read_text(encoding='utf-8-sig')
    added = '"step_sync"' not in t
    if added:  # one line, so the rest of the project file (possibly others' uncommitted edits) stays as it is
        anchor = '    {"id":{"name":"style_colors","path":"scripts/style_colors/style_colors.yy",},},'
        line = '    {"id":{"name":"step_sync","path":"scripts/step_sync/step_sync.yy",},},'
        t = t.replace(anchor, line + '\n' + anchor, 1) if anchor in t else t.replace('\n  ],\n  "templateType"', '\n' + line + '\n  ],\n  "templateType"', 1)
        yyp.write_text(t, encoding='utf-8')
    print(f'{OUT.relative_to(ROOT)}: {len(sheets)} sheets' + (' (registered in FirstGame.yyp)' if added else ''))


if __name__ == '__main__':
    main()
