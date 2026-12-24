"""Placement of the desert level "Die Pyramide über der goldenen Stadt" (Claude, 24.12.2026).

Reads grundriss/grundriss.json (tests/tools/world3d/build_grundriss.py --world goldstadt) and writes platzierung.json,
bodenkarte.png (red: sand over the paving, green: the great slabs of bridges, blocks and ways, blue: the starry ceiling
that is the floor inside the pyramid) and leerkarte.png (white: the depth, where the level has no ground).

  python FirstGame_ArtPack/world3d/goldstadt/quellen/ausgestalten_goldstadt.py [--vorschau out.png]

What stands where:
- inside the pyramid (boss place): walls with golden crowns, pillars at corners and gates, the shut gate of the sun in
  the north, what the plan lists as ausstattung (chandeliers that stand upward, a stair that hangs the wrong way);
- every edge of ground over the depth: a row of slabs that reach over it; below it, where the camera can see the
  face (it looks north: faces to the south, east and west), masonry with windows under the city and raw rock under
  the sand of the rim; floating blocks and bridges get their bodies;
- the depth: its hazy ground 42 m down, groups of houses of the city 14 to 28 m down, veils of sand that fall from
  the rim;
- the rim: rock in the north and at the sides, low dunes in the south.
"""
from __future__ import annotations

import hashlib
import json
import math
import sys
from pathlib import Path
from random import Random

import numpy as np
from PIL import Image, ImageFilter

BASE = Path(__file__).resolve().parents[1]
PLAN = json.loads((BASE / 'grundriss' / 'grundriss.json').read_text(encoding='utf-8-sig'))
HALF = PLAN['groesse'][0] / 2
ROWS, CELL = PLAN['raster']['zeilen'], PLAN['raster']['zelle_m']
N = len(ROWS)
EDGE = N * CELL / 2            # 39 m: the raster covers the walkable square
RNG = Random(24)
TEILE: list[dict] = []


def put(teil, x, y, z=0.0, r=0.0, sc=(1, 1, 1), rolle='struktur', gid=None):
    e = {'teil': teil, 'position_m': [round(x, 4), round(y, 4), round(z, 4)], 'drehung_z_grad': round(r % 360, 3),
         'skalierung': [round(sc[0], 5), round(sc[1], 5), round(sc[2], 5)], 'rolle': rolle}
    if gid:
        e['grundriss_id'] = gid
    TEILE.append(e)


def element(eid):
    return next(e for e in PLAN['elemente'] if e['id'] == eid)


def cell(r, c):
    """The sign of a cell; outside the raster the rim counts as sand."""
    return ROWS[r][c] if 0 <= r < N and 0 <= c < N else 's'


def cx(c):
    return -EDGE + (c + .5) * CELL


def cy(r):
    return EDGE - (r + .5) * CELL


def wall_run(eid, piece, length=4.0, r=None):
    """Pieces of `length` along a wall element of the plan, stretched to fill it; its sign looks into the hall."""
    e = element(eid)
    (mx, my), (w, d) = e['mitte'], e['masse']
    along_x = w >= d
    run = w if along_x else d
    n = max(1, round(run / length))
    k = run / (n * length)
    for i in range(n):
        t = -run / 2 + (i + .5) * run / n
        if along_x:
            put(piece, mx + t, my, 0, 0 if r is None else r, (k, 1, 1), 'struktur', eid)
        else:
            put(piece, mx, my + t, 0, (90 if mx < 0 else 270) if r is None else r, (k, 1, 1), 'struktur', eid)


def hall():
    for eid in ('boss_sued_w', 'boss_sued_o'):
        wall_run(eid, 'bruestung_4m')
    for side in ('west', 'ost'):
        for part in ('s', 'n'):
            wall_run(f'boss_{side}_{part}', 'mauer_4m')
        wall_run(f'boss_nord_{side}_aussen', 'mauer_4m')
        wall_run(f'boss_nord_{side}_innen', 'mauer_4m')
    # pillars: the four corners, both sides of every gate but the south one (a feuerbecken stands there, low)
    for x, y, gid in ((-15, 9, 'boss_west_s'), (15, 9, 'boss_ost_s'), (-15, 33, 'boss_west_n'), (15, 33, 'boss_ost_n'),
                      (-15, 18, 'boss_west_s'), (-15, 24, 'boss_west_n'), (15, 18, 'boss_ost_s'), (15, 24, 'boss_ost_n'),
                      (-15.2, 33, 'boss_nord_west_aussen'), (-8.8, 33, 'boss_nord_west_innen'), (15.2, 33, 'boss_nord_ost_aussen'), (8.8, 33, 'boss_nord_ost_innen')):
        put('pfeiler', x, y, 0, 0, (1, 1, 1), 'struktur', gid)
    # the gate of the sun, shut: the show piece of the north side
    put('sonnentor', 0, 35.4, 0, 0, (1.25, 1.2, 1.25), 'struktur', 'boss_schaustueck')
    put('torplatte', 0, 35.4, 0, 0, (1.25, 1.2, 1.38), 'struktur', 'boss_schaustueck')
    for sx in (-1, 1):
        put('felswand_1' if sx < 0 else 'felswand_2', sx * 2.2, 37.6, 0, 0, (.55, 1, 1.1), 'struktur', 'boss_schaustueck')
    put('bodensonne', 0, 21, .012, 0, (1.15, 1.15, 1), 'flachdekor')
    for x, y, k in ((-10, 12.5, 1), (10, 12.5, 2), (-10.5, 26, 3), (10.5, 26, 4)):
        put(f'zeichen_{k}', x, y, .012, 0, (1, 1, 1), 'flachdekor')


def furnishing():
    for a in PLAN['ausstattung']:
        x, y = a['mitte']
        put(a['teil'], x, y, 0, a['drehung'], (1, 1, 1), a.get('rolle', 'struktur'), a['id'] if a.get('rolle', 'struktur') == 'struktur' else None)


def runs(edges):
    """Edges [(along index, fixed index)] of one direction joined into runs: {fixed: [(first, last), ...]}."""
    out = {}
    for fixed in sorted({f for _, f in edges}):
        idx = sorted(a for a, f in edges if f == fixed)
        start = prev = idx[0]
        for a in idx[1:]:
            if a != prev + 1:
                out.setdefault(fixed, []).append((start, prev))
                start = a
            prev = a
        out.setdefault(fixed, []).append((start, prev))
    return out


def edges():
    """Rows of slabs along every edge over the depth and the faces below those the camera sees."""
    faces = {'s': [], 'o': [], 'w': [], 'n': []}       # the side of the ground cell where the depth lies
    for r in range(N):
        for c in range(N):
            if cell(r, c) == '#':
                continue
            if cell(r + 1, c) == '#': faces['s'].append((c, r))
            if cell(r - 1, c) == '#': faces['n'].append((c, r))
            if cell(r, c + 1) == '#': faces['o'].append((r, c))
            if cell(r, c - 1) == '#': faces['w'].append((r, c))
    for side, turn in (('s', 0), ('o', 90), ('n', 180), ('w', 270)):
        for fixed, rr in runs(faces[side]).items():
            for a0, a1 in rr:
                length = (a1 - a0 + 1) * CELL
                mid = (a0 + a1 + 1) / 2
                if side in 'sn':
                    x, y = -EDGE + mid * CELL, EDGE - (fixed + (1 if side == 's' else 0)) * CELL
                    kinds = {cell(fixed, c) for c in range(a0, a1 + 1)}
                else:
                    x, y = -EDGE + (fixed + (1 if side == 'o' else 0)) * CELL, EDGE - mid * CELL
                    kinds = {cell(r, fixed) for r in range(a0, a1 + 1)}
                n = max(1, round(length / 4))
                for i in range(n):
                    t = -length / 2 + (i + .5) * length / n
                    px, py = (x + t, y) if side in 'sn' else (x, y + t)
                    put('kante_4m', px, py, 0, turn, (length / n / 4, 1, 1), 'flachdekor')
                if side == 'n' or kinds <= {'b', 'w'}:
                    continue                             # the camera never sees a face to the north; blocks and bridges have bodies
                rock = kinds <= {'s'}
                n = max(1, round(length / 8))
                for i in range(n):
                    t = -length / 2 + (i + .5) * length / n
                    px, py = (x + t, y) if side == 's' else (x, y + t)
                    piece = 'klippe' if rock else f'stadtwand_{1 + (i + fixed) % 2}'
                    put(piece, px, py, 0, turn, (length / n / 8, 1, 1), 'kulisse')
                    if rock and RNG.random() < .6:
                        fx, fy = {'s': (0, -.5), 'o': (.5, 0), 'w': (-.5, 0)}[side]
                        put('sandfall', px + fx, py + fy, 0, turn, (RNG.uniform(.6, 1.1), 1, 1), 'kulisse')


def bodies():
    """Bodies of the floating blocks and of the bridges: groups of b and w cells as boxes."""
    seen = set()
    for r in range(N):
        for c in range(N):
            ch = cell(r, c)
            if ch not in 'bw' or (r, c) in seen:
                continue
            c1 = c
            while cell(r, c1 + 1) == ch and (r, c1 + 1) not in seen: c1 += 1
            r1 = r
            while all(cell(r1 + 1, k) == ch and (r1 + 1, k) not in seen for k in range(c, c1 + 1)): r1 += 1
            for a in range(r, r1 + 1):
                for b in range(c, c1 + 1):
                    seen.add((a, b))
            w, d = (c1 - c + 1) * CELL, (r1 - r + 1) * CELL
            x, y = -EDGE + (c + c1 + 1) / 2 * CELL, EDGE - (r + r1 + 1) / 2 * CELL
            if ch == 'b':
                put('block_6m', x, y, 0, 0, (w / 6, d / 6, 1), 'kulisse')
                put(f'zeichen_{1 + (r + c) % 4}', x, y, .012, 0, (1, 1, 1), 'flachdekor')
                put('schwebesteine', x + RNG.uniform(-1, 1), y - d / 2 - 1.5, 0, RNG.uniform(0, 360), (1, 1, 1), 'kulisse')
            elif w > d:                                   # a bridge that runs east-west: railings along its long sides
                put('bruecke_4m', x, y, 0, 90, (d / 4.4, w / 4, 1), 'kulisse')
                for i in range(max(1, round(w / 4))):
                    t = -w / 2 + (i + .5) * w / max(1, round(w / 4))
                    for sy in (-1, 1):
                        put('gelaender_4m', x + t, y + sy * (d / 2 - .2), 0, 0, (w / max(1, round(w / 4)) / 4, 1, 1), 'flachdekor')
            else:
                put('bruecke_4m', x, y, 0, 0, (w / 4.4, d / 4, 1), 'kulisse')
                for i in range(max(1, round(d / 4))):
                    t = -d / 2 + (i + .5) * d / max(1, round(d / 4))
                    for sx in (-1, 1):
                        put('gelaender_4m', x + sx * (w / 2 - .2), y + t, 0, 90, (d / max(1, round(d / 4)) / 4, 1, 1), 'flachdekor')


def depth():
    """The ground of the depth and the city on it: a group of houses under every wider piece of open depth."""
    put('tiefe', 0, 0, -42, 0, (1, 1, 1), 'kulisse')
    spots = []
    for r in range(1, N, 4):
        for c in range(1, N, 4):
            if all(cell(r + a, c + b) == '#' for a in (0, 1) for b in (0, 1)):
                spots.append((cx(c) + CELL / 2, cy(r) - CELL / 2))
    for r in range(0, N, 3):                              # and under the narrow clefts between the squares
        for c in range(0, N, 3):
            if cell(r, c) == '#' and not any(math.hypot(cx(c) - x, cy(r) - y) < 12 for x, y in spots):
                spots.append((cx(c), cy(r)))
    for k, (x, y) in enumerate(spots):
        sz = RNG.uniform(.9, 1.3)                         # the piece stands on its lowest point: its roofs lie 9 to 18 m down
        put(f'tiefe_stadt_{1 + k % 3}', x + RNG.uniform(-2, 2), y + RNG.uniform(-2, 2), -RNG.uniform(9, 18) - 16.5 * sz, RNG.choice((0, 90, 180, 270)),
            (1, 1, sz), 'kulisse')


def rim():
    """Rock in the north and at the sides, beyond the walkable square; low dunes and fallen columns in the south."""
    k = 0
    for x in np.arange(-HALF + 4, HALF, 8):
        if abs(x) > 6.5:                                  # the gate of the sun fills the middle of the north side
            put(f'felswand_{1 + k % 2}', float(x), 40.2, 0, 0, (1, 1, RNG.uniform(.8, 1.15)), 'struktur', 'rand_nord')
        put('duene', float(x) + RNG.uniform(-1.5, 1.5), -40.6 + RNG.uniform(-.6, .6), 0, RNG.uniform(-20, 20), (1.2, 1, 1.4), 'struktur', 'rand_sued')
        k += 1
    for y in np.arange(-HALF + 4, HALF, 8):
        put(f'felswand_{1 + k % 2}', -40.2, float(y), 0, 270, (1, 1, RNG.uniform(.7, 1.0)), 'struktur', 'rand_west')
        put(f'felswand_{2 - k % 2}', 40.2, float(y), 0, 90, (1, 1, RNG.uniform(.7, 1.0)), 'struktur', 'rand_ost')
        k += 1
    for x, y, rot in ((-28, -40.4, 6), (22, -40.6, -8)):
        put('saeule_liegend', x, y, 0, rot, (1, 1, 1), 'struktur', 'rand_sued')


def dressing():
    """Flat things on free ground: drifts of sand where the paving meets the rim, cracks, shards, small rubble."""
    def free(x, y):
        c, r = int((x + EDGE) // CELL), int((EDGE - y) // CELL)
        if cell(r, c) == '#':
            return False
        for e in PLAN['elemente']:
            if not e['blockiert']:
                continue
            ex, ey = e['mitte']
            if e['form'] == 'kreis':
                if math.hypot(x - ex, y - ey) < e['radius'] + .8: return False
            elif abs(x - ex) < e['masse'][0] / 2 + .8 and abs(y - ey) < e['masse'][1] / 2 + .8:
                return False
        return True

    hx0, hy0, hx1, hy1 = PLAN['bossarena']['rechteck']
    for teil, n, s in (('sandwehe', 46, (.8, 1.6)), ('bodenriss', 30, (.8, 1.4)), ('truemmer', 18, (.8, 1.2)), ('scherben', 14, (.8, 1.2)), ('sandhaufen', 7, (.7, 1.0))):
        done = tries = 0
        while done < n and tries < n * 30:
            tries += 1
            x, y = RNG.uniform(-37, 37), RNG.uniform(-37, 37)
            inside = hx0 < x < hx1 and hy0 < y < hy1
            if not free(x, y) or (inside and teil != 'bodenriss') or (teil == 'sandhaufen' and abs(x) < 4):
                continue
            k = RNG.uniform(*s)
            put(teil, x, y, .014 if teil in ('sandwehe', 'bodenriss') else 0, RNG.uniform(0, 360), (k, k, k if teil not in ('sandwehe', 'bodenriss') else 1), 'flachdekor')
            done += 1


def ground_maps():
    """bodenkarte.png and leerkarte.png over the square of the world (2048 texels a side: 24 a metre)."""
    size = 2048
    k = size / (2 * HALF)
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32)
    mx, my = xx / k - HALF, HALF - yy / k
    col = np.clip(((mx + EDGE) // CELL).astype(int), -1, N)
    row = np.clip(((EDGE - my) // CELL).astype(int), -1, N)
    grid = np.array([[ord(ch) for ch in ('s' + r + 's')] for r in (['s' * N] + list(ROWS) + ['s' * N])], np.uint8)
    kind = grid[row + 1, col + 1]
    rng = np.random.default_rng(7)

    def noise(scale, seed):
        r2 = np.random.default_rng(seed)
        small = r2.random((size // scale + 2, size // scale + 2)).astype(np.float32)
        im = Image.fromarray((small * 255).astype(np.uint8)).resize((size, size), Image.Resampling.BICUBIC)
        return np.asarray(im, np.float32) / 255

    def soft(mask, px):
        return np.asarray(Image.fromarray((mask * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(px)), np.float32) / 255

    sand = soft((kind == ord('s')).astype(np.float32), 22)
    drift = noise(48, 3) * .6 + noise(14, 4) * .4
    red = np.clip((sand - .5 + (drift - .5) * .9) * 3.2 + .5, 0, 1)                    # the sand of the rim blows onto the paving
    red = np.maximum(red, np.clip((noise(64, 5) - .72) * 5, 0, 1) * (kind != ord('d')))  # and lies in drifts in the city
    slab = np.isin(kind, [ord('b'), ord('w'), ord('q')]).astype(np.float32)
    for w in PLAN['wege']:
        pts = w['punkte']
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            vx, vy = x1 - x0, y1 - y0
            t = np.clip(((mx - x0) * vx + (my - y0) * vy) / max(1e-6, vx * vx + vy * vy), 0, 1)
            slab = np.maximum(slab, (np.hypot(mx - x0 - vx * t, my - y0 - vy * t) < w['breite'] / 2).astype(np.float32))
    green = soft(slab, 5) * (1 - red * .8)
    hx0, hy0, hx1, hy1 = PLAN['bossarena']['rechteck']
    blue = soft(((mx > hx0 - .5) & (mx < hx1 + .5) & (my > hy0 - .5) & (my < hy1 + .5)).astype(np.float32), 3)
    red, green = red * (1 - blue), green * (1 - blue)
    karte = Image.fromarray((np.dstack([red, green, blue]) * 255).astype(np.uint8), 'RGB')
    leer = Image.fromarray(((kind == ord('#')) * 255).astype(np.uint8), 'L')
    return karte, leer


def preview(path: Path):
    from PIL import ImageDraw
    px = 14
    W = int(2 * HALF * px)
    karte, leer = ground_maps()
    base = np.asarray(karte.resize((W, W)), np.float32) / 255
    img = np.zeros((W, W, 3), np.float32) + (176, 150, 104)
    img = img * (1 - base[..., 0:1]) + np.array((214, 176, 104)) * base[..., 0:1]
    img = img * (1 - base[..., 1:2]) + np.array((150, 132, 100)) * base[..., 1:2]
    img = img * (1 - base[..., 2:3]) + np.array((40, 56, 110)) * base[..., 2:3]
    void = np.asarray(leer.resize((W, W)), np.float32)[..., None] / 255
    img = img * (1 - void) + np.array((27, 34, 56)) * void
    im = Image.fromarray(img.astype(np.uint8))
    d = ImageDraw.Draw(im)
    for t in TEILE:
        x, y, z = t['position_m']
        col = {'struktur': (60, 40, 20), 'kulisse': (90, 110, 150), 'flachdekor': (240, 230, 200), 'ueberhang': (240, 200, 60)}.get(t['rolle'], (255, 0, 255))
        r = 3 if t['rolle'] == 'flachdekor' else 5
        d.ellipse(((x + HALF) * px - r, (HALF - y) * px - r, (x + HALF) * px + r, (HALF - y) * px + r), fill=col)
    im.save(path)


def main():
    argv = sys.argv[1:]
    hall()
    furnishing()
    edges()
    bodies()
    depth()
    rim()
    dressing()
    raw = (BASE / 'grundriss' / 'grundriss.json').read_bytes().replace(b'\r\n', b'\n')
    gates = {'tor_s': ('torschwelle', 0), 'tor_w': ('torplatte', 90), 'tor_o': ('torplatte', 90), 'tor_nw': ('torplatte', 0), 'tor_no': ('torplatte', 0)}
    plan = {
        'version': 1, 'level': 'goldstadt', 'einheit': 'm', 'achsen': PLAN['achsen'], 'grundriss': 'grundriss/grundriss.json',
        'grundriss_sha256': hashlib.sha256(raw).hexdigest(), 'modellbasis': 'bausatz', 'start': PLAN['start'],
        'bossarena': PLAN['bossarena'], 'tore': PLAN['tore'],
        'torverschluesse': [{'tor_id': t['id'], 'teil': gates[t['id']][0], 'position_m': [t['mitte'][0], t['mitte'][1], 0],
                             'drehung_z_grad': gates[t['id']][1], 'skalierung': [1, 1, 1]} for t in PLAN['tore']],
        'spawnzonen': PLAN['spawnzonen'], 'bodenkarten': ['bodenkarte.png'], 'leerkarte': 'leerkarte.png',
        'fundort_teile': {'ruine': 'fundort_ruine', 'altar': 'fundort_altar', 'quelle': 'fundort_quelle', 'schrein': 'fundort_schrein', 'lager': 'fundort_lager'},
        'teile': TEILE,
    }
    (BASE / 'platzierung.json').write_text(json.dumps(plan, ensure_ascii=False, indent=1) + '\n', encoding='utf-8', newline='\n')
    karte, leer = ground_maps()
    karte.save(BASE / 'bodenkarte.png', optimize=True)
    leer.save(BASE / 'leerkarte.png', optimize=True)
    roles: dict[str, int] = {}
    for t in TEILE:
        roles[t['rolle']] = roles.get(t['rolle'], 0) + 1
    print(f'PASS AUSGESTALTUNG {len(TEILE)} Plaetze ' + ', '.join(f'{k} {v}' for k, v in sorted(roles.items())))
    if '--vorschau' in argv:
        preview(Path(argv[argv.index('--vorschau') + 1]))


if __name__ == '__main__':
    main()
