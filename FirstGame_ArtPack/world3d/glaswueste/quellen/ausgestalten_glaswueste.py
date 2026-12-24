"""Placement of the desert level "Die Wüste aus Glas" (Claude, 24.12.2026).

Reads grundriss/grundriss.json (tests/tools/world3d/build_grundriss.py --world glaswueste) and writes platzierung.json,
bodenkarte.png (for glass_ground.gdshader: red = sand over the glass, green = smooth clear glass of the ways, blue = thin
glass over the ember) and leerkarte.png (white: the holes with molten glass, where the level has no ground).

  python FirstGame_ArtPack/world3d/glaswueste/quellen/ausgestalten_glaswueste.py [--vorschau out.png]

What stands where:
- the crater of the boss: a crown of glass spikes that the blow threw outward, low ones in the south, a giant wave in the
  north; inside nothing, because the boss swims under the glass;
- what the plan lists as ausstattung: trees of glass, waves, ruins, lightning rods, holes with molten glass, lanterns;
- the rim: rows of frozen breakers that roll toward the level in the north, west and east, low dunes in the south;
- flat things on free ground: shards, marks of lightning, drifts of sand in the south.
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
RNG = Random(25)
TEILE: list[dict] = []
CROWN = {'blitzbaum_a': 1.9, 'blitzbaum_b': 1.9, 'blitzbaum_c': 1.9}      # height of the foot of a crown on its trunk
SAND_Y = -27.0                 # south of this line the desert is still sand


def put(teil, x, y, z=0.0, r=0.0, sc=(1, 1, 1), rolle='struktur', gid=None):
    e = {'teil': teil, 'position_m': [round(x, 4), round(y, 4), round(z, 4)], 'drehung_z_grad': round(r % 360, 3),
         'skalierung': [round(sc[0], 5), round(sc[1], 5), round(sc[2], 5)], 'rolle': rolle}
    if gid:
        e['grundriss_id'] = gid
    TEILE.append(e)


def element(eid):
    return next(e for e in PLAN['elemente'] if e['id'] == eid)


def ring_run(eid, piece, turn, length=4.0):
    """Spikes along a wall element of the plan, stretched to fill it; turn: they lean away from the crater."""
    e = element(eid)
    (mx, my), (w, d) = e['mitte'], e['masse']
    run = max(w, d)
    n = max(1, round(run / length))
    k = run / (n * length)
    for i in range(n):
        t = -run / 2 + (i + .5) * run / n
        x, y = (mx + t, my) if w >= d else (mx, my + t)
        put(piece, x, y, 0, turn, (k, 1, RNG.uniform(.85, 1.12) if piece == 'kranz_hoch' else 1), 'struktur', eid)


def breaker(piece, x, y, way, sc=(1, 1, 1), gid=None, turn=0.0):
    """A breaker seen from the side: it rolls east (way 1) or west (-1, mirrored), its high ribs in the north."""
    put(piece, x, y, 0, (90 if way > 0 else 270) + turn, (sc[0] * way, sc[1], sc[2]), 'struktur', gid)


def crater():
    for eid in ('boss_sued_w', 'boss_sued_o'):
        ring_run(eid, 'kranz_flach', 180)
    for side, turn in (('west', 90), ('ost', 270)):
        for part in ('s', 'n'):
            ring_run(f'boss_{side}_{part}', 'kranz_hoch', turn)
        ring_run(f'boss_nord_{side}_aussen', 'kranz_hoch', 0)
        ring_run(f'boss_nord_{side}_innen', 'kranz_hoch', 0)
    for q, y, h in (('s', 7.9, .34), ('n', 30.2, 1.0)):
        for sx, n in ((-1, 'w'), (1, 'o')):
            # the corner piece lies with its two arms to +Y and -X: turned so that it leans out of its corner
            turn = {('s', 'w'): 90, ('s', 'o'): 180, ('n', 'w'): 0, ('n', 'o'): 270}[(q, n)]
            put('kranz_ecke', sx * 16.6, y, 0, turn, (1, 1, h), 'struktur', f'krater_ecke_{q}{n}')
    # the show piece: a giant wave that froze while it broke into the crater
    breaker('welle_gross', -2.6, 37.0, 1, (.95, 1.0, 1.0), 'boss_schaustueck')
    breaker('welle_gross', 3.4, 37.4, -1, (.9, .8, .8), 'boss_schaustueck')
    breaker('welle_gross', -.4, 42.2, 1, (1, 1.35, 1.4), 'boss_schaustueck')


def furnishing():
    for a in PLAN['ausstattung']:
        x, y = a['mitte']
        rolle = a.get('rolle', 'struktur')
        if rolle == 'baum':
            s = RNG.uniform(.92, 1.12)
            put(a['teil'] + '_stamm', x, y, 0, a['drehung'], (s, s, s), 'struktur', a['id'])
            put(a['teil'] + '_krone', x, y, CROWN[a['teil']] * s, a['drehung'], (s, s, s), 'krone')
        elif a['teil'].startswith('welle'):
            breaker(a['teil'], x, y, 1 if x < 30 else -1, (1, 1, 1), a['id'], a['drehung'])
        else:
            put(a['teil'], x, y, 0, a['drehung'], (1, 1, 1), rolle, a['id'] if rolle == 'struktur' else None)


def rim():
    """Breakers in the north, west and east that roll toward the level, a higher row behind them; dunes in the south."""
    for x in np.arange(-HALF + 3, HALF, 6.0):
        if abs(x) > 6.5:                                      # toward the crater, from both sides
            s = RNG.uniform(.62, .95)
            breaker('welle_gross', float(x) + RNG.uniform(-.6, .6), 42.6 + RNG.uniform(-.5, 1.0), -1 if x > 0 else 1, (.7, s, s), 'rand_nord', RNG.uniform(-9, 9))
    for y in np.arange(-HALF + 14, HALF - 4, 8.2):
        s = min(1.0, max(.45, (float(y) + 40) / 40))         # toward the south the waves run out into the sand
        for sx, side in ((-1, 'west'), (1, 'ost')):
            k = s * RNG.uniform(.75, .95)
            breaker('welle_gross', sx * 42.4, float(y), -sx, (1, k, k), 'rand_' + side, RNG.uniform(-7, 7))
    for x in np.arange(-HALF + 3, HALF, 6.4):
        put('duene_1', float(x) + RNG.uniform(-1, 1), -40.6 + RNG.uniform(-.5, .5), 0, RNG.uniform(-12, 12), (1.2, 1, 1.3), 'struktur', 'rand_sued')
    for x, y, r in ((-24, -40.8, 10), (17, -40.6, -14)):
        put('stachelreihe_flach', x, y, 0, r, (1, 1, 1), 'struktur', 'rand_sued')


def free(x, y, pad=.8):
    for lx, ly, r in PLAN['loecher']:
        if math.hypot(x - lx, y - ly) < r + 1.4: return False
    for e in PLAN['elemente']:
        if not e['blockiert']: continue
        ex, ey = e['mitte']
        if e['form'] == 'kreis':
            if math.hypot(x - ex, y - ey) < e['radius'] + pad: return False
        elif abs(x - ex) < e['masse'][0] / 2 + pad and abs(y - ey) < e['masse'][1] / 2 + pad:
            return False
    return True


def dressing():
    hx0, hy0, hx1, hy1 = PLAN['bossarena']['rechteck']
    for teil, n, s, where in (('splitter_1', 26, (.8, 1.3), 'glas'), ('splitter_2', 22, (.8, 1.3), 'glas'), ('splitter_3', 22, (.8, 1.3), 'glas'),
                              ('einschlag', 9, (.8, 1.3), 'glas'), ('sandwehe', 16, (.9, 1.6), 'sand')):
        done = tries = 0
        while done < n and tries < n * 40:
            tries += 1
            x, y = RNG.uniform(-37, 37), RNG.uniform(-37, 37)
            if (y < SAND_Y) != (where == 'sand') or not free(x, y) or (hx0 < x < hx1 and hy0 < y < hy1):
                continue
            k = RNG.uniform(*s)
            flat = teil in ('glutriss', 'einschlag', 'sandwehe')
            put(teil, x, y, .014 if flat else 0, RNG.uniform(0, 360), (k, k, 1 if flat else k), 'flachdekor')
            done += 1


def ground_maps():
    """bodenkarte.png and leerkarte.png over the square of the world (2048 texels a side: 24 a metre)."""
    size = 2048
    k = size / (2 * HALF)
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32)
    mx, my = xx / k - HALF, HALF - yy / k

    def noise(scale, seed):
        r2 = np.random.default_rng(seed)
        small = r2.random((size // scale + 2, size // scale + 2)).astype(np.float32)
        im = Image.fromarray((small * 255).astype(np.uint8)).resize((size, size), Image.Resampling.BICUBIC)
        return np.asarray(im, np.float32) / 255

    def soft(a, px):
        return np.asarray(Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(px)), np.float32) / 255

    drift = noise(150, 3) * .6 + noise(48, 4) * .3 + noise(16, 5) * .1
    # the sand ends in tongues where the desert turned to glass
    red = np.clip((SAND_Y + 1.5 + (drift - .5) * 13 - my) / 3.4, 0, 1)
    way = np.zeros_like(red)
    for w in PLAN['wege']:
        pts = w['punkte']
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            vx, vy = x1 - x0, y1 - y0
            t = np.clip(((mx - x0) * vx + (my - y0) * vy) / max(1e-6, vx * vx + vy * vy), 0, 1)
            d = np.hypot(mx - x0 - vx * t, my - y0 - vy * t)
            way = np.maximum(way, np.clip((w['breite'] * .62 - d) / (w['breite'] * .3), 0, 1))
    mirror = np.clip((8.6 - np.hypot(mx, my + 8)) / 2.5, 0, 1)
    green = np.maximum(way, mirror) * (1 - red * .8)
    hx0, hy0, hx1, hy1 = PLAN['bossarena']['rechteck']
    cx, cy, rx, ry = (hx0 + hx1) / 2, (hy0 + hy1) / 2, (hx1 - hx0) / 2, (hy1 - hy0) / 2
    round_k = (np.abs((mx - cx) / rx) ** 5 + np.abs((my - cy) / ry) ** 5) ** .2          # 1 along the crown, its corners round
    inside = (1 - round_k) * min(rx, ry)
    # the ember stands in a ring along the crown of the crater; its middle is calm dark glass, thin enough to see below
    a = np.arctan2(my - 20, mx)
    waver = .5 * np.sin(a * 5 + 1) + .35 * np.sin(a * 11 + 2)
    blue = np.clip(1.2 - np.abs(inside - 1.3 - waver) / 2.4, 0, 1) * .85 + .16 * np.clip(inside / 3, 0, 1)
    for x, y, r in PLAN['loecher']:
        blue = np.maximum(blue, np.clip(1.15 - (np.hypot(mx - x, my - y) - r) / 2.6, 0, 1))
    green = np.maximum(green * (1 - np.clip(blue * 1.5, 0, 1)), np.clip((inside - 3.5) / 3, 0, 1))
    red = red * (1 - np.clip(blue * 2, 0, 1))
    leer = np.zeros_like(red)
    for x, y, r in PLAN['loecher']:
        leer = np.maximum(leer, (np.hypot(mx - x, my - y) < r + .12).astype(np.float32))
    karte = Image.fromarray((np.dstack([soft(red, 3), soft(green, 3), soft(blue, 3)]) * 255).astype(np.uint8), 'RGB')
    return karte, Image.fromarray((leer * 255).astype(np.uint8), 'L')


def preview(path: Path):
    from PIL import ImageDraw
    px = 12
    W = int(2 * HALF * px)
    karte, leer = ground_maps()
    base = np.asarray(karte.resize((W, W)), np.float32) / 255
    img = np.zeros((W, W, 3), np.float32) + (24, 26, 40)
    for c, col in enumerate(((196, 160, 104), (46, 66, 92), (200, 90, 30))):
        img = img * (1 - base[..., c:c + 1]) + np.array(col) * base[..., c:c + 1]
    void = np.asarray(leer.resize((W, W)), np.float32)[..., None] / 255
    im = Image.fromarray((img * (1 - void) + np.array((255, 190, 60)) * void).astype(np.uint8))
    d = ImageDraw.Draw(im)
    for t in TEILE:
        x, y, z = t['position_m']
        col = {'struktur': (220, 220, 240), 'krone': (150, 120, 255), 'flachdekor': (120, 130, 140)}.get(t['rolle'], (255, 0, 255))
        r = 2 if t['rolle'] == 'flachdekor' else 5
        d.ellipse(((x + HALF) * px - r, (HALF - y) * px - r, (x + HALF) * px + r, (HALF - y) * px + r), fill=col)
    im.save(path)


def main():
    argv = sys.argv[1:]
    crater()
    furnishing()
    rim()
    dressing()
    raw = (BASE / 'grundriss' / 'grundriss.json').read_bytes().replace(b'\r\n', b'\n')
    gates = {'tor_s': ('glasschwelle', 0), 'tor_w': ('glaswand', 90), 'tor_o': ('glaswand', 90), 'tor_nw': ('glaswand', 0), 'tor_no': ('glaswand', 0)}
    plan = {
        'version': 1, 'level': 'glaswueste', 'einheit': 'm', 'achsen': PLAN['achsen'], 'grundriss': 'grundriss/grundriss.json',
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
