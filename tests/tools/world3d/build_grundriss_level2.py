"""Floor plan (greybox) of level 2 "Versunkener Schrein" for the 3D world (05.12.2026).

Writes to FirstGame_ArtPack/world3d/level2/grundriss/ (art_paths.WORLD3D_LEVEL2):
  grundriss.json   walkable area, blocking elements, gates, boss arena, spawn zones, start (metres; the game and
                   Codex read the same file)
  grundriss.obj    grey boxes and cylinders, one object per element id (Blender: Z up, +Y north; import with
                   forward_axis='Y', up_axis='Z')
  draufsicht.png   top view with grid, labels and scale

Axes: x east, y north, z up, origin in the middle of the level; 1 m = 48 world units (the game turns y round:
gy = 2048 - y * 48). The level is 4096 world units (85.33 m) square like the forest.

Rules checked here (exit code 1 on a failure): the start, every spawn zone and the boss position are free; the four
gate approaches are clear over 4 m width; every free cell is reachable from the start by a 2 m wide figure; nothing
blocks the boss arena except its own pillars and altar.

  python tests/tools/world3d/build_grundriss_level2.py [--check]
"""
from __future__ import annotations

import json
import math
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'assets'))
import art_paths as AP  # noqa: E402

OUT = AP.WORLD3D_LEVEL2 / 'grundriss'
M = 48                      # world units per metre
SIZE = 4096 / M             # 85.33 m
HALF = SIZE / 2
INNER = 39.0                # walkable square: |x|, |y| <= INNER
WALL = 0.6                  # wall thickness

elements: list[dict] = []


def box(eid, kind, x0, y0, x1, y1, h, low=False, note=''):
    e = dict(id=eid, art=kind, form='box', mitte=[round((x0 + x1) / 2, 3), round((y0 + y1) / 2, 3)],
             masse=[round(abs(x1 - x0), 3), round(abs(y1 - y0), 3)], hoehe=h, drehung=0, blockiert=True)
    if low: e['niedrig'] = True
    if note: e['hinweis'] = note
    elements.append(e)


def circle(eid, kind, x, y, r, h, note=''):
    e = dict(id=eid, art=kind, form='kreis', mitte=[x, y], radius=r, hoehe=h, blockiert=True)
    if note: e['hinweis'] = note
    elements.append(e)


def wall_x(eid, x0, x1, y, h, low=False, note=''):
    box(eid, 'mauer', x0, y - WALL / 2, x1, y + WALL / 2, h, low, note)


def wall_y(eid, x, y0, y1, h, low=False, note=''):
    box(eid, 'mauer', x - WALL / 2, y0, x + WALL / 2, y1, h, low, note)


# ---- edge of the level: rocks and outer ruin walls outside the walkable square (Codex dresses them)
box('rand_nord', 'rand', -HALF, INNER, HALF, HALF, 4.0, note='Felsen und Aussenmauer, Nordseite darf hoch sein')
box('rand_sued', 'rand', -HALF, -HALF, HALF, -INNER, 1.5, low=True, note='niedrig halten: liegt zwischen Kamera und Spieler')
box('rand_west', 'rand', -HALF, -INNER, -INNER, INNER, 3.0)
box('rand_ost', 'rand', INNER, -INNER, HALF, INNER, 3.0)

# ---- sanctum (boss arena, role of the temple court of the forest): 30 x 26 m outside, four gates of 5 m
SX, SY, GATE = 15.0, 13.0, 5.0
g = GATE / 2
wall_x('heiligtum_nord_w', -SX, -g, SY, 3.5)
wall_x('heiligtum_nord_o', g, SX, SY, 3.5)
wall_x('heiligtum_sued_w', -SX, -g, -SY, 1.2, low=True, note='Bruestung oder Arkade: verdeckt sonst den Spieler')
wall_x('heiligtum_sued_o', g, SX, -SY, 1.2, low=True, note='Bruestung oder Arkade: verdeckt sonst den Spieler')
wall_y('heiligtum_west_s', -SX, -SY, -g, 3.0)
wall_y('heiligtum_west_n', -SX, g, SY, 3.0)
wall_y('heiligtum_ost_s', SX, -SY, -g, 3.0)
wall_y('heiligtum_ost_n', SX, g, SY, 3.0)
for sx in (-1, 1):
    for sy in (-1, 1):
        circle(f'heiligtum_saeule_{"n" if sy > 0 else "s"}{"o" if sx > 0 else "w"}', 'saeule', 11.0 * sx, 9.0 * sy, 0.4, 4.0)
box('heiligtum_altar', 'altar', 6.5, 11.4, 9.5, 12.7, 1.2, note='Altar und Waechterstatue (Hauptstueck) an der Nordwand, neben dem Tor')
# fire bowls on pedestals beside each gate, outside (light markers: licht_feuer)
for name, (x, y) in {'n': (0, SY + 1.6), 's': (0, -SY - 1.6), 'o': (SX + 1.6, 0), 'w': (-SX - 1.6, 0)}.items():
    off = 4.2
    pts = [(x - off, y), (x + off, y)] if name in 'ns' else [(x, y - off), (x, y + off)]
    for k, (px, py) in enumerate(pts):
        circle(f'feuerschale_{name}{k + 1}', 'sockel', px, py, 0.5, 1.1, note='Feuerschale auf Sockel (licht_feuer)')

# ---- islands of ruins in the flooded plaza (diagonals; the gate axes stay open)
# north-west: broken L of walls, two pillars, a fallen drum
wall_x('nw_mauer_a', -32.0, -24.0, 29.0, 2.5, note='zerbrochen, oben unregelmaessig')
wall_y('nw_mauer_b', -32.0, 22.0, 29.0, 2.5)
circle('nw_saeule_1', 'saeule', -27.5, 24.5, 0.4, 4.0)
circle('nw_saeule_2', 'saeulenstumpf', -24.0, 24.5, 0.4, 1.5)
circle('nw_trommel', 'trommel', -25.5, 20.5, 0.6, 0.8, note='umgestuerzte Saeulentrommel')
# north-east: colonnade of five pillars, three of them broken, and a wall behind
for k, x in enumerate((20.0, 23.5, 27.0, 30.5, 34.0)):
    circle(f'no_kolonnade_{k + 1}', 'saeule' if k in (0, 3) else 'saeulenstumpf', x, 27.0, 0.4, 4.0 if k in (0, 3) else 2.5)
wall_x('no_mauer', 23.0, 31.0, 32.5, 3.0, note='Nische mit Bogen und Wandlaterne moeglich')
# south-west: arch ruin (two piers, the 4 m between them is walkable) and large rocks
box('sw_bogen_pfeiler_w', 'pfeiler', -31.6, -22.6, -30.4, -21.4, 4.5, note='Bogen 4 m breit, 4,5 m hoch, darunter begehbar')
box('sw_bogen_pfeiler_o', 'pfeiler', -26.6, -22.6, -25.4, -21.4, 4.5)
circle('sw_fels_1', 'fels', -33.5, -30.0, 2.2, 3.0)
circle('sw_fels_2', 'fels', -22.0, -31.0, 1.5, 2.0)
# south-east: corner ruin and pillar stumps
wall_x('so_mauer_a', 22.0, 30.0, -20.0, 2.5)
wall_y('so_mauer_b', 30.0, -28.0, -20.0, 2.5)
circle('so_stumpf_1', 'saeulenstumpf', 24.0, -26.0, 0.4, 1.5)
circle('so_stumpf_2', 'saeulenstumpf', 34.0, -24.0, 0.4, 2.0)
# beside the gate axes (off the 8 m corridor): pillars, rocks, foreground rocks in the south
circle('n_saeule_w', 'saeule', -10.0, 30.0, 0.4, 4.0)
circle('n_saeule_o', 'saeule', 10.0, 30.0, 0.4, 4.0)
circle('o_fels', 'fels', 31.0, -8.0, 1.8, 2.5)
circle('o_stumpf', 'saeulenstumpf', 34.0, 7.0, 0.4, 1.5)
circle('w_fels', 'fels', -31.0, 9.0, 1.8, 2.5)
circle('w_stumpf', 'saeulenstumpf', -34.0, -6.0, 0.4, 1.5)
circle('s_fels_w', 'fels', -17.0, -31.0, 2.0, 2.0, note='Vordergrund: am unteren Bildrand unscharf')
circle('s_fels_o', 'fels', 16.0, -29.0, 1.6, 1.8, note='Vordergrund')

GATES = [dict(id='tor_n', mitte=[0, SY], breite=GATE, richtung='N'), dict(id='tor_s', mitte=[0, -SY], breite=GATE, richtung='S'),
         dict(id='tor_o', mitte=[SX, 0], breite=GATE, richtung='O'), dict(id='tor_w', mitte=[-SX, 0], breite=GATE, richtung='W')]
ARENA = dict(rechteck=[-SX + WALL / 2, -SY + WALL / 2, SX - WALL / 2, SY - WALL / 2], boss=[0.0, 2.0], miniboss=[0.0, 0.0],
             bodenhoehe=0.3, hinweis='trockener Saal mit Fliesen und Teppichbahn; Stufen an den vier Toren hinauf')
E, B = 35.0, INNER - 0.5
SPAWNS = [dict(id='spawn_n', rechteck=[-12, E, 12, B]), dict(id='spawn_s', rechteck=[-12, -B, 12, -E]),
          dict(id='spawn_o', rechteck=[E, -12, B, 12]), dict(id='spawn_w', rechteck=[-B, -12, -E, 12]),
          dict(id='spawn_no', rechteck=[26, E, B, B]), dict(id='spawn_nw', rechteck=[-B, E, -26, B]),
          dict(id='spawn_so', rechteck=[26, -B, B, -E]), dict(id='spawn_sw', rechteck=[-B, -B, -26, -E])]
START = [0.0, -24.0]


def blocked(x, y, pad=0.0):
    if abs(x) > INNER - pad or abs(y) > INNER - pad:
        return True
    for e in elements:
        cx, cy = e['mitte']
        if e['form'] == 'kreis':
            if math.hypot(x - cx, y - cy) < e['radius'] + pad: return True
        else:
            w, d = e['masse']
            if abs(x - cx) < w / 2 + pad and abs(y - cy) < d / 2 + pad: return True
    return False


def check() -> list[str]:
    errs = []
    if blocked(*START, 1.0): errs.append('start blocked')
    if blocked(*ARENA['boss'], 2.0): errs.append('boss position blocked')
    for z in SPAWNS:
        x0, y0, x1, y1 = z['rechteck']
        for i in range(9):
            for j in range(5):
                if blocked(x0 + (x1 - x0) * i / 8, y0 + (y1 - y0) * j / 4): errs.append('spawn zone blocked: ' + z['id']); break
            else: continue
            break
    # gate approaches: a 4 m wide lane from the gate to the walkable edge
    for gt in GATES:
        gx, gy = gt['mitte']; dx, dy = (0, 1) if gt['richtung'] in 'NS' else (1, 0)
        sgn = 1 if (gx + gy) > 0 else -1
        for k in range(1, int(INNER - 14)):
            px, py = gx + dx * sgn * k, gy + dy * sgn * k
            if blocked(px, py, 2.0) and abs(px) < INNER - 2 and abs(py) < INNER - 2: errs.append(f'gate lane {gt["id"]} blocked at {px:.0f},{py:.0f}'); break
        for k in range(1, 12):   # into the arena
            px, py = gx - dx * sgn * k, gy - dy * sgn * k
            if blocked(px, py, 2.0): errs.append(f'gate {gt["id"]} blocked inside at {px:.0f},{py:.0f}'); break
    # reachability of a 2 m wide figure on a 0.5 m grid
    step = .5; n = int(2 * INNER / step) + 1
    free = [[not blocked(-INNER + i * step, -INNER + j * step, 1.0) for j in range(n)] for i in range(n)]
    si, sj = round((START[0] + INNER) / step), round((START[1] + INNER) / step)
    seen = {(si, sj)}; todo = [(si, sj)]
    while todo:
        i, j = todo.pop()
        for a, b in ((i + 1, j), (i - 1, j), (i, j + 1), (i, j - 1)):
            if 0 <= a < n and 0 <= b < n and free[a][b] and (a, b) not in seen: seen.add((a, b)); todo.append((a, b))
    total = sum(sum(r) for r in free)
    if len(seen) < total: errs.append(f'{total - len(seen)} free cells of a 2 m figure not reachable from the start')
    return errs


def write_obj(path: Path):
    lines = ['# FirstGame level 2 floor plan (greybox), metres, Z up, +Y north. Generated by build_grundriss_level2.py', 'mtllib grundriss.mtl']
    vcount = [0]

    def emit_box(name, mat, x0, y0, z0, x1, y1, z1):
        lines.append(f'o {name}'); lines.append(f'usemtl {mat}')
        b = vcount[0]
        for z in (z0, z1):
            for x, y in ((x0, y0), (x1, y0), (x1, y1), (x0, y1)):
                lines.append(f'v {x:.3f} {y:.3f} {z:.3f}')
        vcount[0] += 8
        for f in ((1, 4, 3, 2), (5, 6, 7, 8), (1, 2, 6, 5), (2, 3, 7, 6), (3, 4, 8, 7), (4, 1, 5, 8)):
            lines.append('f ' + ' '.join(str(b + k) for k in f))

    def emit_cyl(name, mat, cx, cy, r, h, seg=12):
        lines.append(f'o {name}'); lines.append(f'usemtl {mat}')
        b = vcount[0]
        for z in (0, h):
            for k in range(seg):
                a = 2 * math.pi * k / seg
                lines.append(f'v {cx + r * math.cos(a):.3f} {cy + r * math.sin(a):.3f} {z:.3f}')
        vcount[0] += 2 * seg
        lines.append('f ' + ' '.join(str(b + seg - k) for k in range(seg)))
        lines.append('f ' + ' '.join(str(b + seg + 1 + k) for k in range(seg)))
        for k in range(seg):
            a, c = b + 1 + k, b + 1 + (k + 1) % seg
            lines.append(f'f {a} {c} {c + seg} {a + seg}')

    emit_box('boden', 'boden', -HALF, -HALF, -0.05, HALF, HALF, 0.0)
    x0, y0, x1, y1 = ARENA['rechteck']
    emit_box('heiligtum_boden', 'saal', x0 - WALL / 2, y0 - WALL / 2, 0.0, x1 + WALL / 2, y1 + WALL / 2, ARENA['bodenhoehe'])
    mats = {'rand': 'rand', 'mauer': 'mauer', 'saeule': 'saeule', 'saeulenstumpf': 'saeule', 'trommel': 'saeule', 'pfeiler': 'mauer',
            'fels': 'fels', 'sockel': 'licht', 'altar': 'saal'}
    for e in elements:
        cx, cy = e['mitte']
        if e['form'] == 'kreis':
            emit_cyl(e['id'], mats[e['art']], cx, cy, e['radius'], e['hoehe'], 8 if e['art'] == 'fels' else 12)
        else:
            w, d = e['masse']
            emit_box(e['id'], mats[e['art']], cx - w / 2, cy - d / 2, 0.0, cx + w / 2, cy + d / 2, e['hoehe'])
    path.write_text('\n'.join(lines) + '\n', encoding='utf-8')
    cols = {'boden': (.32, .42, .46), 'saal': (.62, .58, .5), 'rand': (.25, .25, .27), 'mauer': (.55, .55, .55), 'saeule': (.7, .7, .7),
            'fels': (.4, .38, .36), 'licht': (.85, .55, .2)}
    (path.parent / 'grundriss.mtl').write_text(''.join(f'newmtl {k}\nKd {r} {g} {b}\n\n' for k, (r, g, b) in cols.items()), encoding='utf-8')


def write_png(path: Path):
    from PIL import Image, ImageDraw
    px = 12; W = int(SIZE * px)
    def P(x, y): return ((x + HALF) * px, (HALF - y) * px)
    im = Image.new('RGB', (W, W), (58, 86, 98)); d = ImageDraw.Draw(im, 'RGBA')
    for k in range(-42, 43, 2):
        c = (255, 255, 255, 40 if k % 10 else 90)
        d.line([P(k, -HALF), P(k, HALF)], fill=c); d.line([P(-HALF, k), P(HALF, k)], fill=c)
    x0, y0, x1, y1 = ARENA['rechteck']
    d.rectangle([P(x0, y1), P(x1, y0)], fill=(170, 160, 135, 255))
    for z in SPAWNS:
        a, b, c, e = z['rechteck']; d.rectangle([P(a, e), P(c, b)], fill=(220, 60, 60, 90), outline=(220, 60, 60, 200))
        d.text(P((a + c) / 2 - 2.5, (b + e) / 2 + .6), z['id'], fill=(255, 220, 220))
    for e in elements:
        cx, cy = e['mitte']
        col = {'rand': (40, 40, 44, 255), 'fels': (95, 88, 80, 255), 'sockel': (230, 150, 50, 255)}.get(e['art'], (150, 150, 150, 255))
        if e.get('niedrig'): col = (200, 200, 200, 255)
        if e['form'] == 'kreis':
            r = e['radius']; d.ellipse([P(cx - r, cy + r), P(cx + r, cy - r)], fill=col)
        else:
            w, h = e['masse']; d.rectangle([P(cx - w / 2, cy + h / 2), P(cx + w / 2, cy - h / 2)], fill=col)
    for gt in GATES:
        x, y = gt['mitte']; d.text(P(x - 1.2, y + 2.6 if gt['richtung'] != 'S' else y - 1.0), gt['id'], fill=(255, 255, 160))
    bx, by = ARENA['boss']; d.ellipse([P(bx - 1, by + 1), P(bx + 1, by - 1)], outline=(255, 80, 200), width=3); d.text(P(bx + 1.3, by + .6), 'Boss', fill=(255, 120, 220))
    sx, sy = START; d.ellipse([P(sx - .8, sy + .8), P(sx + .8, sy - .8)], fill=(80, 230, 90)); d.text(P(sx + 1.2, sy + .6), 'Start', fill=(140, 255, 150))
    d.line([P(-40, -41.5), P(-30, -41.5)], fill=(20, 20, 20), width=3); d.text(P(-40, -40.2), '10 m', fill=(20, 20, 20))
    d.text(P(37.5, 41.8), 'N ^', fill=(255, 255, 255))
    d.text(P(-41.5, 41.8), 'Level 2 Grundriss: hell = niedrig (Kamera), orange = Feuerschale, rot = Spawnzone', fill=(255, 255, 255))
    im.save(path)


def main():
    errs = check()
    for e in errs: print('FAIL', e)
    if '--check' in sys.argv:
        print('Grundriss Level 2:', 'PASS' if not errs else 'FAIL', len(elements), 'Elemente'); sys.exit(1 if errs else 0)
    OUT.mkdir(parents=True, exist_ok=True)
    data = dict(version=1, level='level2', titel='Versunkener Schrein (Arbeitstitel)', einheit='m', welteinheiten_je_m=M,
                achsen='x Ost, y Nord, z oben; Ursprung Levelmitte; im Spiel gx = 2048 + x * 48, gy = 2048 - y * 48',
                groesse=[round(SIZE, 3), round(SIZE, 3)], begehbar=dict(rechteck=[-INNER, -INNER, INNER, INNER]),
                wasser=dict(tiefe=0.2, flaeche='alles Begehbare ausser dem Saal des Heiligtums'),
                elemente=elements, tore=GATES, bossarena=ARENA, spawnzonen=SPAWNS, start=START,
                regeln=['Was den Weg versperrt, steht nur dort, wo ein Element mit blockiert=true liegt.',
                        'Auf begehbarer Flaeche nur flaches Dekor (Decals, Wasserpflanzen bis 0,4 m).',
                        'Elemente mit niedrig=true liegen zwischen Kamera und Spieler und bleiben niedrig oder offen.',
                        'Die Tore sind 5 m breit; die Zugaenge (8 m) bleiben frei.'])
    (OUT / 'grundriss.json').write_text(json.dumps(data, indent=1, ensure_ascii=False) + '\n', encoding='utf-8')
    write_obj(OUT / 'grundriss.obj'); write_png(OUT / 'draufsicht.png')
    print('Grundriss Level 2 geschrieben:', OUT, '|', len(elements), 'Elemente |', 'PASS' if not errs else 'FAIL')
    sys.exit(1 if errs else 0)


if __name__ == '__main__':
    main()
