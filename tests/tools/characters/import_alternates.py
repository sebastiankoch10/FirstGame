"""Import the alternate player looks of 13.12.2026 (K65/K66) into GameMaker.

Sprites: spr_alt_<actor>_<action>_<direction> (drawn directions down, down_left, left, up_left, up; the game mirrors
the right-hand views), the flail parts spr_alt_flail_ball / _link_flat / _link_edge.

- Painterly looks C (hero, ranger, samurai) are resampled once to the new standard of 2 image pixels per world unit
  (docs/Design/Visuelles Leitbild & Animation.md 4.4), alpha-premultiplied Lanczos, colour bled into the transparent
  border so filtering shows no dark rim. The game draws them in the sharp layer at the resolution of the output
  (scripts/fine_layer), never into the 960x540 grid; their texture groups have mipmaps for small windows and menus.
- Arkanistin and fox (look A): since K77 (user 19.12.2026: too pixelated in the game) painted from their sources too.
  Their delivered frames are pixel exports (palette, hard edges, about 2.6 screen pixels per art pixel); this importer
  exports the same drawn cels again from the sources at their full resolution (alternate_delivery.prepare_actor with
  pixel=False, into a temporary folder) and brings them to the same standard as C. Same poses, same world size.
- The hero C holds only the grip of the flail. The importer finds the grip ring in every frame (a small transparent hole
  enclosed by grey metal), fills frames where it is hidden from the neighbouring frames of the same sequence and writes
  the anchors (with a flag: ring seen or hidden in that frame) and the contact frames to scripts/alt_figures
  (generated, do not edit).

Usage:
  python tests/tools/characters/import_alternates.py            # import everything, write scripts/alt_figures
  python tests/tools/characters/import_alternates.py --measure  # only measure anchors and contacts, write a contact sheet
  python tests/tools/characters/import_alternates.py --check    # verify sprites, texture groups and generated script
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'levels'))
sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'assets'))
import art_paths  # noqa: E402

SRC = art_paths.CHARACTER_ALTERNATES_ANIMATION
DIRS = ['down', 'down_left', 'left', 'up_left', 'up']
TARGET = 0.5  # world units per image pixel in the new standard (2 image pixels per unit)
GROUPS = {'hero': 'Figur_Alt_Held', 'ranger': 'Figur_Alt_Waldlaeufer', 'samurai': 'Figur_Alt_Samurai',
          'arcanist': 'Figur_Alt_Arkanistin', 'fox': 'Figur_Alt_Arkanistin'}
PAINTERLY = ('hero', 'ranger', 'samurai')
FINE = ('arcanist', 'fox')  # pixel looks exported painted from their sources (K77)
ACTORS = ('hero', 'ranger', 'samurai', 'arcanist', 'fox')
_FINE = {}  # actor -> (temporary frames root, actor spec of the painted export)


def fine_export(man, actor):
    """Painted export of a pixel look from its sources into a temporary folder (cached for this run)."""
    if actor not in _FINE:
        import copy
        import tempfile
        import alternate_delivery
        tmp = Path(tempfile.mkdtemp(prefix=f'fg_fine_{actor}_'))
        m = copy.deepcopy(man)
        _, spec = alternate_delivery.prepare_actor(SRC, m, actor, out=tmp, pixel=False)
        _FINE[actor] = (tmp, spec)
    return _FINE[actor]
SCRIPT = 'alt_figures'


def manifest():
    return json.loads((SRC / 'lieferung.json').read_text(encoding='utf-8'))


def actions(actor):
    return sorted(p.name for p in (SRC / 'frames' / actor).iterdir() if p.is_dir())


def spec_of(man, actor):
    return fine_export(man, actor)[1] if actor in FINE else man['actors'][actor]


def scale_of(man, actor):
    return spec_of(man, actor)['native_to_world'] / TARGET


def frame_path(actor, action, d, i):
    root = _FINE[actor][0] if actor in FINE and actor in _FINE else SRC
    return root / 'frames' / actor / action / d / f'{i:02d}.png'


def resample(im, r):
    if abs(r - 1) < 1e-6:
        return im
    w, h = max(1, round(im.width * r)), max(1, round(im.height * r))
    return im.convert('RGBa').resize((w, h), Image.LANCZOS).convert('RGBA')


def bleed(im, steps=6):
    """Spread the colour of covered pixels into the transparent ones around them (alpha stays 0), so bilinear filtering
    and mipmaps of the straight-alpha texture do not pull black into the edge."""
    a = np.asarray(im).astype(np.float32)
    rgb, alpha = a[..., :3].copy(), a[..., 3]
    have = alpha > 0
    for _ in range(steps):
        acc = np.zeros_like(rgb)
        cnt = np.zeros(alpha.shape, np.float32)
        for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            sh = np.roll(have, (dy, dx), (0, 1))
            acc += np.roll(rgb, (dy, dx), (0, 1)) * sh[..., None]
            cnt += sh
        new = ~have & (cnt > 0)
        rgb[new] = acc[new] / cnt[new][:, None]
        have = have | new
    out = np.dstack([np.clip(rgb, 0, 255), alpha]).astype(np.uint8)
    return Image.fromarray(out, 'RGBA')


# ---------------------------------------------------------------- grip ring of the hero's flail
def find_ring(rgba):
    """Centre (x, y) of the grip ring in one frame, or None: the small enclosed hole with the greyest metal rim.
    The ring's edge is half transparent and its hole is not always closed, so solid means alpha > 128 and one step of
    closing seals one-pixel gaps; gaps between arm and body are larger than 14 px and drop out."""
    a = rgba[..., 3] > 128
    a = ndimage.binary_closing(a, iterations=1) | a
    lab, n = ndimage.label(~a)
    if n == 0:
        return None
    border = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]])))
    rgb = rgba[..., :3].astype(np.float32)
    mx, mn = rgb.max(2), rgb.min(2)
    sat = np.where(mx > 0, (mx - mn) / np.maximum(mx, 1), 0)
    grey = (sat < 0.40) & (mx > 40) & (mx < 220) & a
    best, best_score = None, 0.0
    for k, sl in enumerate(ndimage.find_objects(lab), start=1):
        if sl is None or k in border:
            continue
        if sl[0].stop - sl[0].start > 14 or sl[1].stop - sl[1].start > 14:
            continue
        y0, x0 = max(0, sl[0].start - 4), max(0, sl[1].start - 4)
        y1, x1 = sl[0].stop + 4, sl[1].stop + 4
        hole = lab[y0:y1, x0:x1] == k
        if hole.sum() < 2:
            continue
        rim = ndimage.binary_dilation(hole, iterations=2) & ~hole & a[y0:y1, x0:x1]
        if rim.sum() < 6:
            continue
        score = grey[y0:y1, x0:x1][rim].mean()
        if score > best_score:
            ys, xs = np.nonzero(hole)
            best, best_score = (float(xs.mean() + x0), float(ys.mean() + y0)), score
    return best if best_score >= 0.40 else None


def drop_jumps(seq, limit=40.0):
    """Drop a detection that lies far from every other detection of its sequence (a hole in the coat, not the ring)."""
    pts = [c for c in seq if c is not None]
    if len(pts) < 3:
        return seq
    out = []
    for c in seq:
        if c is None:
            out.append(None)
            continue
        near = sum(1 for p in pts if p is not c and (p[0] - c[0]) ** 2 + (p[1] - c[1]) ** 2 <= limit * limit)
        out.append(c if near >= 1 else None)
    return out


def snap_inside(solid, c, org):
    """A filled grip that lies in the air moves to the nearest pixel of the figure (the hidden hand is on the body)."""
    x, y = int(round(c[0] + org[0])), int(round(c[1] + org[1]))
    h, w = solid.shape
    if 0 <= y < h and 0 <= x < w and solid[max(0, y - 2):y + 3, max(0, x - 2):x + 3].any():
        return c
    ys, xs = np.nonzero(solid)
    if len(xs) == 0:
        return c
    k = int(np.argmin((xs - x) ** 2 + (ys - y) ** 2))
    return (float(xs[k] - org[0]), float(ys[k] - org[1]))


def measure_grips(man):
    """{(action, dir): [(x, y) or None] * 8} in source pixels relative to the origin, gaps filled; plus statistics.
    Gaps are filled relative to the centre of the figure in each frame, so the guess moves with the body, and a guess
    in the air is moved onto the figure."""
    org = man['actors']['hero']['origin']
    raw, out, found, total, cen, solids = {}, {}, 0, 0, {}, {}
    loops = {j['action']: j.get('loop', False) for j in man['jobs'] if j['actor'] == 'hero'}
    for action in actions('hero'):
        for d in DIRS:
            seq, cs = [], []
            for i in range(8):
                p = frame_path('hero', action, d, i)
                rgba = np.asarray(Image.open(p).convert('RGBA'))
                solid = rgba[..., 3] > 128
                solids[(action, d, i)] = solid
                ys, xs = np.nonzero(solid)
                cs.append((float(xs.mean() - org[0]), float(ys.mean() - org[1])) if len(xs) else (0.0, -80.0))
                c = find_ring(rgba)
                seq.append(None if c is None else (c[0] - org[0], c[1] - org[1]))
            seq = drop_jumps(seq)
            raw[(action, d)] = seq
            cen[(action, d)] = cs
            found += sum(c is not None for c in seq)
            total += len(seq)
    # per drawn direction, the median of every ring found: the grip of a sequence where the ring never shows
    median = {}
    for d in DIRS:
        pts = [c for (a, dd), seq in raw.items() if dd == d for c in seq if c is not None]
        median[d] = (float(np.median([p[0] for p in pts])), float(np.median([p[1] for p in pts]))) if pts else (-40.0, -60.0)
    for key, seq in raw.items():
        action, d = key
        cs = cen[key]
        known = [i for i, c in enumerate(seq) if c is not None]
        if not known:  # hidden in the whole sequence: the idle grip of that direction, else the median of the direction
            ref = [c for c in raw.get(('idle', d), []) if c is not None]
            filled = [ref[0] if ref else median[d]] * 8
        else:
            # offsets from the centre of the figure, interpolated over the hidden frames
            off = [None if c is None else (c[0] - cs[i][0], c[1] - cs[i][1]) for i, c in enumerate(seq)]
            filled = []
            for i in range(8):
                if seq[i] is not None:
                    filled.append(seq[i])
                    continue
                loop = loops.get(action, False)
                prev = [j for j in known if j < i] or ([j - 8 for j in known] if loop else [])
                nxt = [j for j in known if j > i] or ([j + 8 for j in known] if loop else [])
                if prev and nxt:
                    a, b = max(prev), min(nxt)
                    oa, ob = off[a % 8], off[b % 8]
                    t = (i - a) / (b - a)
                    o = (oa[0] + (ob[0] - oa[0]) * t, oa[1] + (ob[1] - oa[1]) * t)
                else:
                    o = off[(max(prev) if prev else min(nxt)) % 8]
                filled.append((cs[i][0] + o[0], cs[i][1] + o[1]))
        out[key] = [c if seq[i] is not None else snap_inside(solids[(action, d, i)], c, org) for i, c in enumerate(filled)]
    return out, raw, found, total


# ---------------------------------------------------------------- contact frames
def measure_contacts(man):
    """Blow frame of each hit sheet. The prompts of the delivery fix the phases (frames 0-2 wind-up, 3-4 blow, 5-7
    follow-through) and contact_frame repeats them; a silhouette-change measure was tried and is noisier than that.
    The spin (wirbel) has no single blow: frame 3 as well."""
    res = {}
    for j in man['jobs']:
        if j['actor'] in ('hero', 'arcanist', 'ranger', 'samurai', 'fox') and (j['action'].startswith('hit') or j['action'].startswith('wirbel')):
            res[(j['actor'], j['action'])] = int(j['contact_frame']) if j.get('contact_frame') is not None else 3
    return res


def script_text(man, grips, contacts, raw):
    r = scale_of(man, 'hero')
    lines = ['/// Generated by tests/tools/characters/import_alternates.py - do not edit by hand.',
             '/// Grip ring of the hero\'s flail in look C per action, drawn direction and frame: x,y,seen for frames 0-7 in',
             '/// sprite pixels relative to the origin (2 image pixels per world unit). Measured where the ring is seen (1),',
             '/// the rest filled from neighbouring frames of the same sequence (0: hidden behind the body in that frame).',
             'function alt_grip(_action,_dir,_frame) {',
             '    static t={']
    keys = sorted(grips)
    for n, key in enumerate(keys):
        vals = ','.join(f'{c[0] * r:.1f},{c[1] * r:.1f},{int(raw[key][i] is not None)}' for i, c in enumerate(grips[key]))
        lines.append(f'        {key[0]}_{key[1]}:[{vals}]' + (',' if n < len(keys) - 1 else ''))
    lines += ['    };',
              '    var a=t[$ _action+"_"+_dir];',
              '    if(is_undefined(a))return undefined;',
              '    var f=clamp(floor(_frame),0,7);',
              '    return [a[f*3],a[f*3+1],a[f*3+2]];',
              '}',
              '/// Blow frame of the hit sheets of the new looks (measured by the importer; -1: no own sheet).',
              'function alt_contact(_actor,_action) {',
              '    static t={']
    ck = sorted(contacts)
    for n, key in enumerate(ck):
        lines.append(f'        {key[0]}_{key[1]}:{contacts[key]}' + (',' if n < len(ck) - 1 else ''))
    lines += ['    };',
              '    var v=t[$ _actor+"_"+_action];',
              '    return is_undefined(v) ? -1 : v;',
              '}',
              '']
    return '\n'.join(lines)


def contact_sheet(grips, raw, path):
    picks = [('idle', 'down'), ('walk', 'left'), ('run', 'down_left'), ('hit1', 'down'), ('hit2', 'left'), ('hit3', 'up_left'),
             ('hit7', 'down'), ('hit8', 'left'), ('hit9', 'up'), ('wirbel', 'down'), ('dodge', 'left'), ('hurt', 'down_left')]
    W, H = 192, 128
    sheet = Image.new('RGBA', (W * 8, H * len(picks)), (58, 66, 58, 255))
    d = ImageDraw.Draw(sheet)
    org = manifest()['actors']['hero']['origin']
    for row, key in enumerate(picks):
        for i in range(8):
            im = Image.open(frame_path('hero', key[0], key[1], i)).convert('RGBA').resize((W, H), Image.LANCZOS)
            x, y = i * W, row * H
            sheet.alpha_composite(im, (x, y))
            c = grips[key][i]
            px, py = x + (c[0] + org[0]) / 2, y + (c[1] + org[1]) / 2
            col = (60, 255, 60) if raw[key][i] is not None else (255, 200, 0)
            d.ellipse((px - 4, py - 4, px + 4, py + 4), outline=col, width=2)
        d.text((4, row * H + 4), f'{key[0]} {key[1]}', fill=(255, 255, 255))
    sheet.save(path)


# ---------------------------------------------------------------- GameMaker resources
def sprite_names(man):
    names = []
    for actor in ('hero', 'ranger', 'samurai', 'arcanist', 'fox'):
        for action in actions(actor):
            for d in DIRS:
                names.append(f'spr_alt_{actor}_{action}_{d}')
    return names + ['spr_alt_flail_ball', 'spr_alt_flail_link_flat', 'spr_alt_flail_link_edge']


def build(man, grips, contacts, raw, actors=ACTORS):
    import gm_project
    proj = gm_project.Project()
    for g in sorted(set(GROUPS.values())):
        proj.ensure_texture_group(g)
    for g in proj.yyp['TextureGroups']:
        if g['name'] in (GROUPS[a] for a in PAINTERLY + FINE):
            g['mipsToGenerate'] = 2   # half size in the 960x540 grid, quarter for the menu thumbnails
            g['border'] = 4
    count = 0
    for actor in actors:
        r = scale_of(man, actor)
        org = spec_of(man, actor)['origin']
        origin = (round(org[0] * r), round(org[1] * r))
        for action in actions(actor):
            for d in DIRS:
                frames = [resample(Image.open(frame_path(actor, action, d, i)).convert('RGBA'), r) for i in range(8)]
                frames = [bleed(f) for f in frames]
                proj.sprite(f'spr_alt_{actor}_{action}_{d}', [np.asarray(f) for f in frames], origin, texgroup=GROUPS[actor])
                count += 1
        print(f'{actor}: scale {r:.4f}, origin {origin}', flush=True)
    if actors != ACTORS:  # only some looks again: their sprites exist, so only the texture groups change in the project
        yyp = ROOT / 'FirstGame.yyp'
        t = yyp.read_text(encoding='utf-8-sig')
        for a in actors:
            n = GROUPS[a]
            old = f'"%Name":"{n}","autocrop":true,"border":2,'
            if old in t:
                i = t.index(old)
                j = t.index('"mipsToGenerate":0,', i)
                if j - i < 400:
                    t = t[:j] + '"mipsToGenerate":2,' + t[j + len('"mipsToGenerate":0,'):]
                t = t.replace(old, f'"%Name":"{n}","autocrop":true,"border":4,', 1)
        yyp.write_text(t, encoding='utf-8')
        print(f'imported {count} sprites (only {", ".join(actors)})')
        return
    wp = man['weapons']
    for part, name in (('ball_roll', 'spr_alt_flail_ball'), ('link_flat', 'spr_alt_flail_link_flat'), ('link_edge', 'spr_alt_flail_link_edge')):
        files = sorted((SRC / 'frames' / 'weapon' / part).glob('*.png'))
        imgs = [Image.open(f).convert('RGBA') for f in files]
        big = max(max(i.size) for i in imgs)
        r = wp[part]['world_max_dimension'] / TARGET / big
        frames = [bleed(resample(i, r)) for i in imgs]
        w = max(f.width for f in frames); h = max(f.height for f in frames)
        proj.sprite(name, [np.asarray(f) for f in frames], (w // 2, h // 2), texgroup=GROUPS['hero'])
        count += 1
    (ROOT / 'scripts' / SCRIPT).mkdir(exist_ok=True)
    if not (ROOT / 'scripts' / SCRIPT / f'{SCRIPT}.yy').exists():
        proj.script(SCRIPT, script_text(man, grips, contacts, raw))
    else:
        (ROOT / 'scripts' / SCRIPT / f'{SCRIPT}.gml').write_text(script_text(man, grips, contacts, raw), encoding='utf-8')
    proj.save()
    print(f'imported {count} sprites, {len(proj.added)} new resources')


def check(man, grips, contacts, raw):
    yyp = (ROOT / 'FirstGame.yyp').read_text(encoding='utf-8-sig')
    missing = [n for n in sprite_names(man) if f'"{n}"' not in yyp or not (ROOT / 'sprites' / n / f'{n}.yy').exists()]
    groups = [g for g in set(GROUPS.values()) if f'"{g}"' not in yyp]
    gml = ROOT / 'scripts' / SCRIPT / f'{SCRIPT}.gml'
    stale = not gml.exists() or gml.read_text(encoding='utf-8') != script_text(man, grips, contacts, raw)
    print(f'sprites missing {len(missing)}, texture groups missing {len(groups)}, script stale {stale}')
    for n in missing[:10]:
        print('  missing', n)
    return not missing and not groups and not stale


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--measure', metavar='SHEET', help='measure only and write a contact sheet of the grip anchors')
    ap.add_argument('--check', action='store_true')
    ap.add_argument('--actors', help='comma list, e.g. arcanist,fox: import only these looks again (project file: only texture groups)')
    args = ap.parse_args()
    man = manifest()
    grips, raw, found, total = measure_grips(man)
    contacts = measure_contacts(man)
    print(f'grip ring found in {found}/{total} hero frames; contacts: ' + ', '.join(f'{a}/{b}={c}' for (a, b), c in sorted(contacts.items())))
    if args.measure:
        contact_sheet(grips, raw, args.measure)
        return 0
    if args.check:
        return 0 if check(man, grips, contacts, raw) else 1
    build(man, grips, contacts, raw, tuple(args.actors.split(',')) if args.actors else ACTORS)
    return 0


if __name__ == '__main__':
    sys.exit(main())
