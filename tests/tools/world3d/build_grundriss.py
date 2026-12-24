"""Floor plans (greybox) of the 3D worlds: forest, temple, sunken temple (05./06.12.2026).

Writes to FirstGame_ArtPack/world3d/<folder>/grundriss/ (art_paths.WORLD3D_DIRS):
  grundriss.json   walkable area, blocking elements, gates of the boss place, spawn zones, start, and for the new
                   worlds the places (landmarks), ways and shallow water (metres; the game and Codex read the same file)
  grundriss.obj    grey boxes and cylinders, one object per element id (Blender: Z up, +Y north; import with
                   forward_axis='Y', up_axis='Z')
  draufsicht.png   top view with grid, labels and scale

Axes: x east, y north, z up, origin in the middle of the level; 1 m = 48 world units (the game turns y round:
gy = 2048 - y * 48). Every level is 4096 world units (85.33 m) square.

Rule of the user (06.12.2026): from minute 25 the way into the boss place is not always the same. Every boss place has
gates on all sides; the game opens one of them at random per run and closes the others (scripts/world_progression).

Rules checked here (exit code 1 on a failure): the start, every spawn zone and the boss position are free; every gate
approach is clear over 4 m width; every free cell is reachable from the start by a 2 m wide figure; with all gates but
one closed, that one still leads from the start to the boss. --check writes nothing and also fails when grundriss.json
on disk is not the one of this plan.

  python tests/tools/world3d/build_grundriss.py [--world wald|tempel|schrein|nebelgrat] [--check]
"""
from __future__ import annotations

import json
import math
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'assets'))
import art_paths as AP  # noqa: E402

M = 48                      # world units per metre
SIZE = 4096 / M             # 85.33 m
HALF = SIZE / 2
INNER = 39.0                # walkable square: |x|, |y| <= INNER
E, B = 35.0, INNER - 0.5    # band of the spawn zones along the rim

# material of the grey model in the OBJ per element kind
MATS = {'rand': 'rand', 'mauer': 'mauer', 'saeule': 'saeule', 'saeulenstumpf': 'saeule', 'trommel': 'saeule', 'pfeiler': 'mauer',
        'fels': 'fels', 'sockel': 'licht', 'altar': 'saal', 'baum': 'saeule', 'hain': 'fels', 'wurzel': 'mauer', 'stein': 'fels',
        'torbau': 'saal', 'abstieg': 'saal', 'statue': 'saeule', 'laterne': 'licht', 'bruestung': 'mauer',
        'bergfried': 'saal', 'turm': 'mauer', 'moebel': 'holz', 'brunnen': 'saeule', 'abgrund': 'rand', 'haus': 'mauer', 'kranz': 'fels', 'welle': 'mauer',
        'glas': 'fels', 'glutloch': 'licht', 'ruine': 'mauer', 'eisen': 'saeule'}
COLS = {'boden': (.32, .42, .46), 'saal': (.62, .58, .5), 'rand': (.25, .25, .27), 'mauer': (.55, .55, .55), 'saeule': (.7, .7, .7),
        'fels': (.4, .38, .36), 'licht': (.85, .55, .2), 'holz': (.5, .38, .26)}


class Plan:
    """One floor plan. wall: wall thickness of wall_x / wall_y."""

    def __init__(self, key, level, title, wall=0.6):
        self.key, self.level, self.title, self.wall = key, level, title, wall
        self.out = AP.WORLD3D_DIRS[key] / 'grundriss'
        self.elements: list[dict] = []
        self.gates: list[dict] = []
        self.arena: dict = {}
        self.spawns: list[dict] = []
        self.start = [0.0, 0.0]
        self.water: dict = {}
        self.places: list[dict] = []     # landmarks: free middle, what stands around it (new worlds)
        self.ways: list[dict] = []       # old ways as polylines with a width (ground map of Codex)
        self.pools: list[dict] = []      # shallow, walkable water
        self.rules: list[str] = []
        self.bg = (58, 86, 98)
        self.caption = ''
        self.arena_name = 'heiligtum_boden'
        self.extra: dict = {}

    # ---- elements
    def box(self, eid, kind, x0, y0, x1, y1, h, low=False, note='', block=True):
        e = dict(id=eid, art=kind, form='box', mitte=[round((x0 + x1) / 2, 3), round((y0 + y1) / 2, 3)],
                 masse=[round(abs(x1 - x0), 3), round(abs(y1 - y0), 3)], hoehe=h, drehung=0, blockiert=block)
        if low: e['niedrig'] = True
        if note: e['hinweis'] = note
        self.elements.append(e)

    def circle(self, eid, kind, x, y, r, h, note='', low=False):
        e = dict(id=eid, art=kind, form='kreis', mitte=[x, y], radius=r, hoehe=h, blockiert=True)
        if low: e['niedrig'] = True
        if note: e['hinweis'] = note
        self.elements.append(e)

    def wall_x(self, eid, x0, x1, y, h, low=False, note='', kind='mauer'):
        self.box(eid, kind, x0, y - self.wall / 2, x1, y + self.wall / 2, h, low, note)

    def wall_y(self, eid, x, y0, y1, h, low=False, note='', kind='mauer'):
        self.box(eid, kind, x - self.wall / 2, y0, x + self.wall / 2, y1, h, low, note)

    def rim(self, north, south, side, note_n='', note_s='niedrig halten: liegt zwischen Kamera und Spieler'):
        self.box('rand_nord', 'rand', -HALF, INNER, HALF, HALF, north, note=note_n)
        self.box('rand_sued', 'rand', -HALF, -HALF, HALF, -INNER, south, low=True, note=note_s)
        self.box('rand_west', 'rand', -HALF, -INNER, -INNER, INNER, side)
        self.box('rand_ost', 'rand', INNER, -INNER, HALF, INNER, side)

    def gate(self, gid, x, y, width, side):
        self.gates.append(dict(id=gid, mitte=[x, y], breite=width, richtung=side))

    def spawn_ring(self, north=True):
        z = [dict(id='spawn_n', rechteck=[-12, E, 12, B])] if north else \
            [dict(id='spawn_nnw', rechteck=[-24, E, -10, B]), dict(id='spawn_nno', rechteck=[10, E, 24, B])]
        self.spawns = z + [dict(id='spawn_s', rechteck=[-12, -B, 12, -E]),
                           dict(id='spawn_o', rechteck=[E, -12, B, 12]), dict(id='spawn_w', rechteck=[-B, -12, -E, 12]),
                           dict(id='spawn_no', rechteck=[26, E, B, B]), dict(id='spawn_nw', rechteck=[-B, E, -26, B]),
                           dict(id='spawn_so', rechteck=[26, -B, B, -E]), dict(id='spawn_sw', rechteck=[-B, -B, -26, -E])]

    # ---- checks
    def blocked(self, x, y, pad=0.0):
        if abs(x) > INNER - pad or abs(y) > INNER - pad:
            return True
        for e in self.elements:
            if not e['blockiert']: continue
            cx, cy = e['mitte']
            if e['form'] == 'kreis':
                if math.hypot(x - cx, y - cy) < e['radius'] + pad: return True
            else:
                w, d = e['masse']
                if abs(x - cx) < w / 2 + pad and abs(y - cy) < d / 2 + pad: return True
        return False

    def check(self) -> list[str]:
        errs = []
        if self.blocked(*self.start, 1.0): errs.append('start blocked')
        if self.blocked(*self.arena['boss'], 2.0): errs.append('boss position blocked')
        for z in self.spawns:
            x0, y0, x1, y1 = z['rechteck']
            if any(self.blocked(x0 + (x1 - x0) * i / 8, y0 + (y1 - y0) * j / 4) for i in range(9) for j in range(5)):
                errs.append('spawn zone blocked: ' + z['id'])
        # gate approaches: a 4 m wide lane from the gate outward to the walkable edge, and 11 m into the boss place
        vec = {'N': (0, 1), 'S': (0, -1), 'O': (1, 0), 'W': (-1, 0)}
        for gt in self.gates:
            gx, gy = gt['mitte']; dx, dy = vec[gt['richtung']]
            for k in range(1, 60):
                px, py = gx + dx * k, gy + dy * k
                if abs(px) >= INNER - 2 or abs(py) >= INNER - 2: break
                if self.blocked(px, py, 2.0): errs.append(f'gate lane {gt["id"]} blocked at {px:.0f},{py:.0f}'); break
            for k in range(1, 12):
                px, py = gx - dx * k, gy - dy * k
                if self.blocked(px, py, 2.0): errs.append(f'gate {gt["id"]} blocked inside at {px:.0f},{py:.0f}'); break
        # reachability of a 2 m wide figure on a 0.5 m grid
        step = .5; n = int(2 * INNER / step) + 1
        free = [[not self.blocked(-INNER + i * step, -INNER + j * step, 1.0) for j in range(n)] for i in range(n)]
        si, sj = round((self.start[0] + INNER) / step), round((self.start[1] + INNER) / step)

        def flood(grid):
            seen = {(si, sj)}; todo = [(si, sj)]
            while todo:
                i, j = todo.pop()
                for a, b in ((i + 1, j), (i - 1, j), (i, j + 1), (i, j - 1)):
                    if 0 <= a < n and 0 <= b < n and grid[a][b] and (a, b) not in seen: seen.add((a, b)); todo.append((a, b))
            return seen

        seen = flood(free)
        total = sum(sum(r) for r in free)
        if len(seen) < total:
            lost = [(-INNER + i * step, -INNER + j * step) for i in range(n) for j in range(n) if free[i][j] and (i, j) not in seen]
            errs.append(f'{len(lost)} free cells of a 2 m figure not reachable from the start, e.g. ' + ' '.join(f'{x:.1f},{y:.1f}' for x, y in lost[:4]))
        # every gate alone leads to the boss: from minute 25 the game closes all the others (random way in per run)
        def shut(gt):
            x, y = gt['mitte']; h = gt['breite'] / 2 + 1.0; t = self.wall / 2 + 1.0
            return (x - h, y - t, x + h, y + t) if gt['richtung'] in 'NS' else (x - t, y - h, x + t, y + h)
        bi, bj = round((self.arena['boss'][0] + INNER) / step), round((self.arena['boss'][1] + INNER) / step)
        for gt in self.gates:
            boxes = [shut(o) for o in self.gates if o is not gt]
            grid = [[free[i][j] and not any(a < -INNER + i * step < c and b < -INNER + j * step < d for a, b, c, d in boxes) for j in range(n)] for i in range(n)]
            if (bi, bj) not in flood(grid): errs.append(f'boss place not reachable through {gt["id"]} alone')
        return errs

    # ---- output
    def write_obj(self, path: Path):
        lines = [f'# FirstGame {self.level.replace("level", "level ")} floor plan (greybox), metres, Z up, +Y north. Generated by build_grundriss_{self.level}.py'
                 if self.key == 'schrein' else f'# FirstGame floor plan "{self.key}" (greybox), metres, Z up, +Y north. Generated by build_grundriss.py',
                 'mtllib grundriss.mtl']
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
        x0, y0, x1, y1 = self.arena['rechteck']
        w = self.wall / 2 if self.key == 'schrein' else 0
        emit_box(self.arena_name, 'saal', x0 - w, y0 - w, 0.0, x1 + w, y1 + w, max(self.arena['bodenhoehe'], 0.02))
        for e in self.elements:
            cx, cy = e['mitte']
            if e['form'] == 'kreis':
                emit_cyl(e['id'], MATS[e['art']], cx, cy, e['radius'], e['hoehe'], 8 if e['art'] in ('fels', 'hain', 'stein') else 12)
            else:
                w, d = e['masse']
                emit_box(e['id'], MATS[e['art']], cx - w / 2, cy - d / 2, 0.0, cx + w / 2, cy + d / 2, e['hoehe'])
        path.write_text('\n'.join(lines) + '\n', encoding='utf-8')
        (path.parent / 'grundriss.mtl').write_text(''.join(f'newmtl {k}\nKd {r} {g} {b}\n\n' for k, (r, g, b) in COLS.items()), encoding='utf-8')

    def write_png(self, path: Path):
        from PIL import Image, ImageDraw
        px = 12; W = int(SIZE * px)
        def P(x, y): return ((x + HALF) * px, (HALF - y) * px)
        im = Image.new('RGB', (W, W), self.bg); d = ImageDraw.Draw(im, 'RGBA')
        for k in range(-42, 43, 2):
            c = (255, 255, 255, 40 if k % 10 else 90)
            d.line([P(k, -HALF), P(k, HALF)], fill=c); d.line([P(-HALF, k), P(HALF, k)], fill=c)
        for w in self.ways:
            d.line([P(*p) for p in w['punkte']], fill=(150, 140, 120, 150), width=int(w['breite'] * px))
        for a, b, c, e in self.extra.get('abgrund', []):   # the cliff beyond the parapets (castle)
            d.rectangle([P(a, e), P(c, b)], fill=(24, 30, 44, 255))
        for r in self.extra.get('raeume', []):   # interiors without a roof (castle): darker floor
            a, b, c, e = r['rechteck']; d.rectangle([P(a, e), P(c, b)], fill=(40, 44, 56, 150), outline=(230, 200, 120, 200))
            d.text(P(a + .6, e - .6), r['name'], fill=(255, 225, 150))
        for w in self.pools:
            if 'rechteck' in w:
                a, b, c, e = w['rechteck']; d.rectangle([P(a, e), P(c, b)], fill=(70, 150, 190, 170))
            else:
                d.line([P(*p) for p in w['punkte']], fill=(70, 150, 190, 170), width=int(w['breite'] * px))
        x0, y0, x1, y1 = self.arena['rechteck']
        d.rectangle([P(x0, y1), P(x1, y0)], fill=(170, 160, 135, 255) if self.key == 'schrein' else (170, 160, 135, 120))
        for z in self.spawns:
            a, b, c, e = z['rechteck']; d.rectangle([P(a, e), P(c, b)], fill=(220, 60, 60, 90), outline=(220, 60, 60, 200))
            d.text(P((a + c) / 2 - 2.5, (b + e) / 2 + .6), z['id'], fill=(255, 220, 220))
        for e in self.elements:
            cx, cy = e['mitte']
            col = {'rand': (40, 40, 44, 255), 'fels': (95, 88, 80, 255), 'sockel': (230, 150, 50, 255), 'laterne': (230, 150, 50, 255),
                   'baum': (60, 110, 70, 255), 'hain': (46, 92, 58, 255), 'torbau': (200, 170, 90, 255), 'abstieg': (60, 190, 190, 255),
                   'statue': (190, 190, 205, 255), 'stein': (95, 88, 80, 255), 'wurzel': (120, 96, 70, 255), 'moebel': (150, 110, 70, 255),
                   'bergfried': (110, 120, 150, 255), 'brunnen': (120, 160, 190, 255), 'turm': (120, 124, 132, 255),
                   'abgrund': (27, 34, 56, 255), 'haus': (150, 118, 70, 255)}.get(e['art'], (150, 150, 150, 255))
            if e.get('niedrig') and e['art'] not in ('rand',) and self.key != 'schrein': col = tuple(min(255, c + 50) for c in col[:3]) + (255,)
            if e.get('niedrig') and self.key == 'schrein': col = (200, 200, 200, 255)
            if e['form'] == 'kreis':
                r = e['radius']; d.ellipse([P(cx - r, cy + r), P(cx + r, cy - r)], fill=col)
            else:
                w, h = e['masse']; d.rectangle([P(cx - w / 2, cy + h / 2), P(cx + w / 2, cy - h / 2)], fill=col)
        for pl in self.places:
            x, y = pl['mitte']; r = pl['radius']
            d.ellipse([P(x - r, y + r), P(x + r, y - r)], outline=(255, 235, 140, 220), width=2); d.text(P(x - r, y + r + 1.4), pl['name'], fill=(255, 240, 170))
        for gt in self.gates:
            x, y = gt['mitte']; d.text(P(x - 1.2, y + 2.6 if gt['richtung'] != 'S' else y - 1.0), gt['id'], fill=(255, 255, 160))
        bx, by = self.arena['boss']; d.ellipse([P(bx - 1, by + 1), P(bx + 1, by - 1)], outline=(255, 80, 200), width=3); d.text(P(bx + 1.3, by + .6), 'Boss', fill=(255, 120, 220))
        sx, sy = self.start; d.ellipse([P(sx - .8, sy + .8), P(sx + .8, sy - .8)], fill=(80, 230, 90)); d.text(P(sx + 1.2, sy + .6), 'Start', fill=(140, 255, 150))
        d.line([P(-40, -41.5), P(-30, -41.5)], fill=(20, 20, 20), width=3); d.text(P(-40, -40.2), '10 m', fill=(20, 20, 20))
        d.text(P(37.5, 41.8), 'N ^', fill=(255, 255, 255))
        d.text(P(-41.5, 41.8), self.caption, fill=(255, 255, 255))
        im.save(path)

    def data(self) -> dict:
        d = dict(version=1, level=self.level, titel=self.title, einheit='m', welteinheiten_je_m=M,
                 achsen='x Ost, y Nord, z oben; Ursprung Levelmitte; im Spiel gx = 2048 + x * 48, gy = 2048 - y * 48',
                 groesse=[round(SIZE, 3), round(SIZE, 3)], begehbar=dict(rechteck=[-INNER, -INNER, INNER, INNER]),
                 wasser=self.water, elemente=self.elements, tore=self.gates, bossarena=self.arena, spawnzonen=self.spawns,
                 start=self.start, regeln=self.rules)
        if self.key != 'schrein':
            d.update(welt=self.key, plaetze=self.places, wege=self.ways, wasserflaechen=self.pools, **self.extra)
        return d

    def json_text(self) -> str:
        return json.dumps(self.data(), indent=1, ensure_ascii=False) + '\n'

    def write(self):
        self.out.mkdir(parents=True, exist_ok=True)
        (self.out / 'grundriss.json').write_text(self.json_text(), encoding='utf-8')
        self.write_obj(self.out / 'grundriss.obj'); self.write_png(self.out / 'draufsicht.png')


GATE_RULE = ('Zufall je Lauf (Nutzer 06.12.2026): Ab Minute 25 oeffnet das Spiel einen der Zugaenge des Bossplatzes und verschliesst die anderen. '
             'Jeder Zugang braucht deshalb ein eigenes Teil, das ihn verschliesst (Feld verschluss).')


# ---------------------------------------------------------------- sunken temple (level 3, folder level2): unchanged
def plan_schrein() -> Plan:
    p = Plan('schrein', 'level2', 'Versunkener Schrein (Arbeitstitel)')
    box, circle, wall_x, wall_y = p.box, p.circle, p.wall_x, p.wall_y
    # edge of the level: rocks and outer ruin walls outside the walkable square (Codex dresses them)
    p.rim(4.0, 1.5, 3.0, note_n='Felsen und Aussenmauer, Nordseite darf hoch sein')
    # sanctum (boss arena): 30 x 26 m outside, four gates of 5 m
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
    # islands of ruins in the flooded plaza (diagonals; the gate axes stay open)
    wall_x('nw_mauer_a', -32.0, -24.0, 29.0, 2.5, note='zerbrochen, oben unregelmaessig')
    wall_y('nw_mauer_b', -32.0, 22.0, 29.0, 2.5)
    circle('nw_saeule_1', 'saeule', -27.5, 24.5, 0.4, 4.0)
    circle('nw_saeule_2', 'saeulenstumpf', -24.0, 24.5, 0.4, 1.5)
    circle('nw_trommel', 'trommel', -25.5, 20.5, 0.6, 0.8, note='umgestuerzte Saeulentrommel')
    for k, x in enumerate((20.0, 23.5, 27.0, 30.5, 34.0)):
        circle(f'no_kolonnade_{k + 1}', 'saeule' if k in (0, 3) else 'saeulenstumpf', x, 27.0, 0.4, 4.0 if k in (0, 3) else 2.5)
    wall_x('no_mauer', 23.0, 31.0, 32.5, 3.0, note='Nische mit Bogen und Wandlaterne moeglich')
    box('sw_bogen_pfeiler_w', 'pfeiler', -31.6, -22.6, -30.4, -21.4, 4.5, note='Bogen 4 m breit, 4,5 m hoch, darunter begehbar')
    box('sw_bogen_pfeiler_o', 'pfeiler', -26.6, -22.6, -25.4, -21.4, 4.5)
    circle('sw_fels_1', 'fels', -33.5, -30.0, 2.2, 3.0)
    circle('sw_fels_2', 'fels', -22.0, -31.0, 1.5, 2.0)
    wall_x('so_mauer_a', 22.0, 30.0, -20.0, 2.5)
    wall_y('so_mauer_b', 30.0, -28.0, -20.0, 2.5)
    circle('so_stumpf_1', 'saeulenstumpf', 24.0, -26.0, 0.4, 1.5)
    circle('so_stumpf_2', 'saeulenstumpf', 34.0, -24.0, 0.4, 2.0)
    circle('n_saeule_w', 'saeule', -10.0, 30.0, 0.4, 4.0)
    circle('n_saeule_o', 'saeule', 10.0, 30.0, 0.4, 4.0)
    circle('o_fels', 'fels', 31.0, -8.0, 1.8, 2.5)
    circle('o_stumpf', 'saeulenstumpf', 34.0, 7.0, 0.4, 1.5)
    circle('w_fels', 'fels', -31.0, 9.0, 1.8, 2.5)
    circle('w_stumpf', 'saeulenstumpf', -34.0, -6.0, 0.4, 1.5)
    circle('s_fels_w', 'fels', -17.0, -31.0, 2.0, 2.0, note='Vordergrund: am unteren Bildrand unscharf')
    circle('s_fels_o', 'fels', 16.0, -29.0, 1.6, 1.8, note='Vordergrund')
    p.gate('tor_n', 0, SY, GATE, 'N'); p.gate('tor_s', 0, -SY, GATE, 'S'); p.gate('tor_o', SX, 0, GATE, 'O'); p.gate('tor_w', -SX, 0, GATE, 'W')
    p.arena = dict(rechteck=[-SX + p.wall / 2, -SY + p.wall / 2, SX - p.wall / 2, SY - p.wall / 2], boss=[0.0, 2.0], miniboss=[0.0, 0.0],
                   bodenhoehe=0.3, hinweis='trockener Saal mit Fliesen und Teppichbahn; Stufen an den vier Toren hinauf')
    p.spawn_ring()
    p.start = [0.0, -24.0]
    p.water = dict(tiefe=0.2, flaeche='alles Begehbare ausser dem Saal des Heiligtums')
    p.rules = ['Was den Weg versperrt, steht nur dort, wo ein Element mit blockiert=true liegt.',
               'Auf begehbarer Flaeche nur flaches Dekor (Decals, Wasserpflanzen bis 0,4 m).',
               'Elemente mit niedrig=true liegen zwischen Kamera und Spieler und bleiben niedrig oder offen.',
               'Die Tore sind 5 m breit; die Zugaenge (8 m) bleiben frei.']
    p.caption = 'Level 2 Grundriss: hell = niedrig (Kamera), orange = Feuerschale, rot = Spawnzone'
    return p


def boss_place(p: Plan, y0, y1, half, wall_h, kind, low_note, front, front_kind, front_note, gate_w=6.0):
    """Boss place of the new worlds: a rectangle with gates south, west, east and two in the north beside its show
    piece (temple gate, descent). front: (half width, height) of the show piece; it fills the north side from the
    boss place to the rim, so nothing walks behind it."""
    t = p.wall / 2; ym = (y0 + y1) / 2; g = gate_w / 2; fw, fh = front
    p.wall_x('boss_sued_w', -half, -g, y0, 1.2, low=True, note=low_note, kind=kind)
    p.wall_x('boss_sued_o', g, half, y0, 1.2, low=True, note=low_note, kind=kind)
    for s, n in ((-1, 'west'), (1, 'ost')):
        p.wall_y(f'boss_{n}_s', s * half, y0, ym - g, wall_h, kind=kind)
        p.wall_y(f'boss_{n}_n', s * half, ym + g, y1, wall_h, kind=kind)
        a, b = sorted((s * half, s * (12 + g)))
        p.wall_x(f'boss_nord_{n}_aussen', a, b, y1, wall_h, kind=kind)
        a, b = sorted((s * (12 - g), s * fw))
        p.wall_x(f'boss_nord_{n}_innen', a, b, y1, wall_h, kind=kind)
    p.box('boss_schaustueck', front_kind, -fw, y1 - t, fw, INNER, fh, note=front_note)
    p.gate('tor_s', 0, y0, gate_w, 'S'); p.gate('tor_w', -half, ym, gate_w, 'W'); p.gate('tor_o', half, ym, gate_w, 'O')
    p.gate('tor_nw', -12, y1, gate_w, 'N'); p.gate('tor_no', 12, y1, gate_w, 'N')
    return ym


# ---------------------------------------------------------------- forest (level 1)
def plan_wald() -> Plan:
    p = Plan('wald', 'level1', 'Verzauberter Wald', wall=1.4)
    box, circle = p.box, p.circle
    p.bg = (34, 46, 38)
    p.arena_name = 'bossplatz_boden'
    p.rim(5.0, 1.5, 4.0, note_n='dichter Wald, darf hoch sein', note_s='niedrig halten (Stuempfe, Farn, Wurzeln): liegt zwischen Kamera und Spieler')
    # boss glade in front of the outer gate of the temple: giant roots and standing stones around it
    ym = boss_place(p, 6.0, 32.0, 18.0, 3.0, 'wurzel', 'Wurzeln und liegende Steine bis 1,2 m: verdeckt sonst den Spieler',
                    (6.0, 6.0), 'torbau', 'Aussentor des Tempels aus dem Tempel-Bausatz: Schauseite nach Sueden, Torfluegel geschlossen; dahinter Tempelmauer bis zum Waldrand, zugewachsen')
    p.arena = dict(rechteck=[-18 + .7, 6 + .7, 18 - .7, 32 - .7], boss=[0.0, 21.0], miniboss=[0.0, 16.0], bodenhoehe=0.0,
                   hinweis='Bosslichtung: ebener, ruhiger Boden; Rand aus Riesenwurzeln, alten Baeumen und stehenden Steinen',
                   verschluss='Dornendickicht waechst in die Zugaenge, die geschlossen bleiben')
    circle('feuerschale_tor_w', 'sockel', -8.4, 30.2, 0.5, 1.1, note='Feuerschale am Aussentor (licht_feuer)')
    circle('feuerschale_tor_o', 'sockel', 8.4, 30.2, 0.5, 1.1, note='Feuerschale am Aussentor (licht_feuer)')
    # lantern way: the old procession way from the start to the south gate of the glade
    for k, y in enumerate((-24.0, -15.0, -6.0, 2.0)):
        for s, n in ((-1, 'w'), (1, 'o')):
            circle(f'feuerschale_pfad_{k + 1}{n}', 'laterne', s * 3.6, y, 0.4, 2.4, note='Laternenpfeiler mit Flamme (licht_feuer)')
    # places 1 to 6 of Codex's list (level1/README.md), each with a free middle
    # 1 moon mushroom ruin (south-west)
    p.wall_x('pilzruine_mauer_a', -31.0, -25.0, -16.5, 2.6, note='Mauer mit Fensternische', kind='mauer')
    p.wall_y('pilzruine_mauer_b', -31.0, -22.0, -16.5, 2.6, kind='mauer')
    circle('pilzruine_saeule', 'saeulenstumpf', -20.5, -18.5, 0.5, 2.9, note='abgebrochene Saeule mit Spiralrelief')
    circle('pilzruine_fels', 'fels', -29.5, -27.5, 1.4, 1.2, low=True)
    # 2 root arch of the great tree (west): the trunk is an island, the arches stand on root piers
    circle('urbaum_stamm', 'baum', -30.0, 4.5, 1.9, 13.0, note='Riesenbaum, Krone setzt hoch an')
    circle('urbaum_wurzel_1', 'wurzel', -25.6, 1.0, 0.8, 2.8, note='Wurzelpfeiler; die Boegen dazwischen sind begehbar')
    circle('urbaum_wurzel_2', 'wurzel', -24.4, 7.6, 0.8, 2.8)
    circle('urbaum_wurzel_3', 'wurzel', -33.6, -1.4, 0.8, 2.4)
    # 3 mirror brook (east): shallow water, walkable; rocks at the banks
    circle('bach_fels_1', 'fels', 33.4, 6.0, 1.3, 1.4)
    circle('bach_fels_2', 'fels', 23.4, -12.6, 1.1, 1.0, low=True)
    # 4 fallen guardian (south-east)
    box('waechter_koerper', 'statue', 16.5, -31.0, 24.5, -28.6, 1.7, low=True, note='gestuerzte Waechterfigur des Tempels, liegt auf der Seite')
    circle('waechter_kopf', 'statue', 27.2, -27.4, 1.1, 1.5, low=True)
    circle('waechter_fels', 'fels', 14.6, -24.2, 1.2, 1.3)
    # 5 red grove (north-west): maples as single trunks, low rocks
    for k, (x, y) in enumerate(((-30.0, 27.5), (-24.0, 31.5), (-35.5, 33.0), (-25.0, 36.6), (-34.0, 25.6))):
        circle(f'hain_rot_{k + 1}', 'baum', x, y, 0.5, 5.0, note='Ahorn')
    circle('hain_rot_fels', 'fels', -27.4, 24.8, 1.1, 0.9, low=True)
    # oak stand in the north-east
    for k, (x, y) in enumerate(((26.0, 28.0), (32.0, 33.2), (34.4, 26.0), (25.0, 36.6))):
        circle(f'eichen_no_{k + 1}', 'baum', x, y, 0.5, 5.4, note='Eiche')
    # islands of trees between the places (each a group of two to four trunks with undergrowth)
    for k, (x, y, r) in enumerate(((-11.5, -13.5, 2.6), (-15.0, -32.0, 2.8), (10.5, -17.0, 2.4), (9.5, -31.8, 2.3), (-31.0, -12.0, 2.3),
                                   (-21.0, -5.0, 2.2), (15.0, -5.5, 2.5), (36.0, -15.5, 2.3), (27.0, 13.5, 2.4), (-23.5, 13.5, 2.2))):
        circle(f'baumgruppe_{k + 1}', 'hain', x, y, r, 5.5, note='Baumgruppe: zwei bis vier Staemme mit Unterholz, als Insel')
    # single trees between the places (open woodland: about three tree elements per view)
    for k, (x, y) in enumerate(((-8.0, -27.5), (-36.0, -31.0), (-20.0, -35.5), (-37.0, -20.0), (-13.0, -3.0), (30.0, -33.0), (22.0, -17.0),
                                (8.0, -10.0), (-36.0, 14.5), (-21.5, 24.5), (-21.0, 34.0), (22.0, 25.5), (36.0, 16.0), (22.5, 9.5),
                                (-10.5, 2.0), (11.0, 2.5))):
        circle(f'baum_{k + 1}', 'baum', x, y, 0.5, 5.0, note='einzelner Baum, Art frei')
    p.places = [
        dict(id='platz_pilzruine', name='Mondpilzruine', mitte=[-25.0, -22.0], radius=5.0, hinweis='Mondpilze an den Raendern, Mitte frei und dunkel'),
        dict(id='platz_urbaum', name='Wurzelbogen des Urbaums', mitte=[-28.0, 2.5], radius=6.5, hinweis='Lichtung unter den Wurzelboegen'),
        dict(id='platz_bach', name='Spiegelbach', mitte=[28.5, -4.0], radius=6.0, hinweis='flaches Wasser mit Trittsteinen'),
        dict(id='platz_waechter', name='Gestuerzter Waechter', mitte=[20.5, -24.5], radius=5.0, hinweis='freie Flaeche noerdlich der Figur'),
        dict(id='platz_roter_hain', name='Roter Hain', mitte=[-29.5, 30.5], radius=5.0, hinweis='dunkler Boden unter rotem Laub'),
        dict(id='platz_laternenpfad', name='Laternenpfad', mitte=[0.0, -11.0], radius=3.0, hinweis='Prozessionsweg vom Start zum Suedzugang der Bosslichtung'),
        dict(id='platz_bosslichtung', name='Bosslichtung am Tempeltor', mitte=[0.0, ym], radius=12.0, hinweis='groesster Schauplatz'),
    ]
    p.ways = [dict(id='laternenpfad', breite=5.0, punkte=[[0, -39], [0, 6]]),
              dict(id='weg_pilzruine', breite=3.0, punkte=[[0, -22], [-13, -23], [-25, -22]]),
              dict(id='weg_urbaum', breite=3.0, punkte=[[0, -9], [-13, -8], [-22, 1], [-28, 2.5]]),
              dict(id='weg_bach', breite=3.0, punkte=[[0, -2], [12, 0], [22, -3], [28.5, -4]]),
              dict(id='weg_waechter', breite=3.0, punkte=[[0, -27], [11, -26], [20.5, -24.5]]),
              dict(id='weg_west', breite=3.0, punkte=[[-18, 19], [-27, 20], [-39, 19]]),
              dict(id='weg_ost', breite=3.0, punkte=[[18, 19], [28, 21], [39, 19]])]
    p.pools = [dict(id='spiegelbach', breite=5.0, punkte=[[39, 13], [33, 10], [29.5, 2], [28, -8], [30.5, -18], [36, -27], [39, -31]])]
    p.spawn_ring(north=False)
    p.start = [0.0, -30.0]
    p.water = dict(tiefe=0.12, flaeche='nur die Flaechen unter wasserflaechen (knoecheltief, begehbar)')
    p.rules = ['Was den Weg versperrt, steht nur dort, wo ein Element mit blockiert=true liegt.',
               'Auf begehbarer Flaeche nur Flaches (Decals, Pflanzen bis 0,4 m). Der Boden ist ueberall eben.',
               'Elemente mit niedrig=true liegen zwischen Kamera und Spieler und bleiben niedrig oder offen.',
               'Art baum = ein Stamm, Art hain = Insel aus mehreren Staemmen. Kronen duerfen ueber die begehbare Flaeche ragen; das Spiel blendet sie aus.',
               'Die Zugaenge der Bosslichtung sind 6 m breit; ihre Achsen (4 m) bleiben frei.', GATE_RULE]
    p.caption = 'Wald (Level 1): gruen = Baeume, orange = Feuer, blau = flaches Wasser, gelbe Kreise = Schauplaetze, rot = Spawnzone'
    return p


# ---------------------------------------------------------------- temple (level 2)
def plan_tempel() -> Plan:
    p = Plan('tempel', 'tempel', 'Tempel (Arbeitstitel)', wall=0.8)
    box, circle = p.box, p.circle
    p.bg = (64, 60, 56)
    p.arena_name = 'bossplatz_boden'
    p.rim(6.0, 1.5, 4.0, note_n='Aussenmauer des Tempels, darf hoch sein',
          note_s='Aussentor und Suedmauer: nur niedrige Reste (Schwelle, Stuempfe), sie liegen zwischen Kamera und Spieler')
    # hall of the descent (boss place) in the north: roofless, the great stair down at its north end
    ym = boss_place(p, 8.0, 32.0, 18.0, 3.5, 'mauer', 'Bruestung oder Saeulenstuempfe bis 1,2 m: verdeckt sonst den Spieler',
                    (7.0, 0.6), 'abstieg', 'Abstieg in den versunkenen Tempel: grosse Treppe nach unten, verschlossen bis zum Sieg; tuerkises Leuchten von unten')
    p.arena = dict(rechteck=[-18 + .4, 8 + .4, 18 - .4, 32 - .4], boss=[0.0, 21.0], miniboss=[0.0, 15.0], bodenhoehe=0.0,
                   hinweis='Halle des Abstiegs: dachlos, ebener Boden, vier Saeulen',
                   verschluss='Torfluegel oder Fallgitter schliessen die Zugaenge, die geschlossen bleiben (eigenes Teil je Zugang)')
    for sx in (-1, 1):
        for sy, n in ((14.0, 's'), (26.0, 'n')):
            circle(f'halle_saeule_{n}{"o" if sx > 0 else "w"}', 'saeule', 9.0 * sx, sy, 0.6, 5.0)
        circle(f'halle_waechter_{"o" if sx > 0 else "w"}', 'statue', 8.0 * sx, 30.2, 0.9, 3.6, note='Waechterfigur neben dem Abstieg')
        circle(f'feuerschale_sued_{"o" if sx > 0 else "w"}', 'sockel', 4.4 * sx, 6.2, 0.5, 1.1, note='Feuerschale auf Sockel (licht_feuer)')
        circle(f'feuerschale_seite_{"o" if sx > 0 else "w"}_s', 'sockel', 19.8 * sx, ym - 4.4, 0.5, 1.1, note='Feuerschale auf Sockel (licht_feuer)')
        circle(f'feuerschale_seite_{"o" if sx > 0 else "w"}_n', 'sockel', 19.8 * sx, ym + 4.4, 0.5, 1.1, note='Feuerschale auf Sockel (licht_feuer)')
    # forecourt behind the outer gate (start) and its low balustrade with three openings of 8 m toward the main court
    for k, (a, b) in enumerate(((-39.0, -28.0), (-20.0, -4.0), (4.0, 20.0), (28.0, 39.0))):
        p.wall_x(f'vorhof_bruestung_{k + 1}', a, b, -24.0, 1.0, low=True, note='Bruestung mit Saeulenstuempfen', kind='bruestung')
    for sx in (-1, 1):
        circle(f'vorhof_waechter_{"o" if sx > 0 else "w"}', 'statue', 6.2 * sx, -33.0, 0.9, 3.4, note='Waechterfigur am Aussentor')
        circle(f'feuerschale_vorhof_{"o" if sx > 0 else "w"}', 'sockel', 3.6 * sx, -27.2, 0.5, 1.1, note='Feuerschale auf Sockel (licht_feuer)')
    # main court with the great seal; colonnades on both sides as rows of islands
    for sx in (-1, 1):
        for k, y in enumerate((-20.0, -15.0, -10.0, -5.0, 0.0, 5.0)):
            broken = k in (1, 4)
            circle(f'saeulengang_{"o" if sx > 0 else "w"}_{k + 1}', 'saeulenstumpf' if broken else 'saeule', 20.5 * sx, y, 0.45, 2.2 if broken else 4.5)
    # garden of the open hall (west): a tree has grown through the paving of a roofless ruin; root islands around it
    circle('garten_baum', 'baum', -30.0, -9.0, 1.3, 8.0, note='alter Baum aus dem Wald-Bausatz, Wurzeln sprengen das Pflaster')
    circle('garten_wurzel_1', 'wurzel', -26.6, -13.0, 0.9, 0.8, low=True, note='Wurzelinsel mit aufgebrochenem Pflaster')
    circle('garten_wurzel_2', 'wurzel', -33.4, -5.2, 0.8, 0.8, low=True, note='Wurzelinsel')
    p.wall_x('garten_wand_nord', -34.0, -27.0, -1.0, 2.8, note='Wandrest der dachlosen Halle, oben gebrochen')
    p.wall_y('garten_wand_ost', -23.6, -18.5, -13.5, 2.4, note='Wandrest der dachlosen Halle')
    # basin court (east): shallow water, walkable; a figure on a plinth in the middle
    for k, (x, y) in enumerate(((24.5, -18.0), (33.5, -18.0), (24.5, 1.0), (33.5, 1.0))):
        circle(f'becken_stumpf_{k + 1}', 'saeulenstumpf', x, y, 0.45, 1.5)
    circle('becken_figur', 'statue', 29.0, -8.5, 1.0, 3.2, note='Figur auf Sockel im Becken')
    # hall of the faded banners (north-west) and a free court (north-east): roofless, tall walls only run north-south
    p.wall_y('bannerhalle_wand', -25.0, 27.0, 33.0, 3.2, note='Wandrest mit Fackelhaltern und Banner')
    p.wall_x('bannerhalle_bruestung', -39.0, -30.0, 13.4, 1.0, low=True, kind='bruestung')
    for k, (x, y) in enumerate(((-34.0, 28.0), (-29.5, 28.0), (-34.0, 14.6), (-28.0, 12.0))):
        circle(f'bannerhalle_saeule_{k + 1}', 'saeule' if k < 2 else 'saeulenstumpf', x, y, 0.45, 4.5 if k < 2 else 1.8)
    p.wall_y('nordost_wand', 25.0, 27.0, 33.0, 3.2, note='Wandrest mit Nische')
    for k, (x, y) in enumerate(((33.0, 29.0), (29.0, 13.0), (35.0, 14.0))):
        circle(f'nordost_insel_{k + 1}', 'statue', x, y, 0.9, 3.0, note='Insel: Statue, Sockel oder Truemmer nach Entwurf von Codex')
    p.places = [
        dict(id='platz_vorhof', name='Vorhof der Waechter', mitte=[0.0, -31.0], radius=5.0, hinweis='Start hinter dem Aussentor, zwei Statuen und offene Feuer'),
        dict(id='platz_haupthof', name='Haupthof des Vogelsiegels', mitte=[0.0, -7.5], radius=9.0, hinweis='Siegel flach im Pflaster, traegt Warnflaechen; Saeulengaenge an den Seiten'),
        dict(id='platz_garten', name='Garten der offenen Halle', mitte=[-30.0, -9.0], radius=6.5, hinweis='dachlose Ruine, freie Kampfflaeche zwischen den Wurzelinseln'),
        dict(id='platz_beckenhof', name='Beckenhof', mitte=[29.0, -8.5], radius=6.5, hinweis='flaches Wasser spiegelt die Feuer'),
        dict(id='platz_bannerhalle', name='Halle der erloschenen Banner', mitte=[-31.0, 22.0], radius=5.0, hinweis='dachlos, niedrige Kerzengruppen und Banner am Rand, Mitte frei'),
        dict(id='platz_nordost', name='Nordosthof (frei belegbar)', mitte=[31.0, 22.0], radius=5.0, hinweis='nicht in der Liste von Codex: Wandrest und drei Inseln als Vorschlag, Motiv frei'),
        dict(id='platz_abstieg', name='Halle des Abstiegs', mitte=[0.0, ym], radius=12.0, hinweis='Bossarena'),
    ]
    p.ways = [dict(id='hauptachse', breite=6.0, punkte=[[0, -39], [0, 8]]),
              dict(id='querachse', breite=4.0, punkte=[[-23, -7.5], [24, -7.5]]),
              dict(id='umgang_west', breite=4.0, punkte=[[-18, 20], [-39, 20]]),
              dict(id='umgang_ost', breite=4.0, punkte=[[18, 20], [39, 20]])]
    p.pools = [dict(id='becken', rechteck=[24.5, -18.0, 33.5, 1.0])]
    p.spawn_ring(north=False)
    p.start = [0.0, -31.0]
    p.water = dict(tiefe=0.12, flaeche='nur die Flaechen unter wasserflaechen (knoecheltief, begehbar)')
    p.rules = ['Was den Weg versperrt, steht nur dort, wo ein Element mit blockiert=true liegt.',
               'Auf begehbarer Flaeche nur Flaches (Decals, Laub, Kerzen bis 0,4 m). Der Boden ist ueberall eben.',
               'Elemente mit niedrig=true liegen zwischen Kamera und Spieler und bleiben niedrig oder offen.',
               'Kein Dach ueber begehbarer Flaeche. Hohe geschlossene Waende nur im Norden, an den Seiten und in Nord-Sued-Richtung.',
               'Die Zugaenge der Halle sind 6 m breit; ihre Achsen (4 m) bleiben frei.', GATE_RULE]
    p.caption = 'Tempel (Level 2): hell = niedrig (Kamera), orange = Feuer, blau = flaches Wasser, gelbe Kreise = Orte, rot = Spawnzone'
    return p


# ---------------------------------------------------------------- castle Nebelgrat (level 4, user 08.12.2026)
def plan_nebelgrat() -> Plan:
    """Slate castle on a mountain ridge (style B of Codex's comparison, user 07./08.12.2026; Claude builds it from the
    selection boards). North: the keep and the rock of the mountain; west: the curtain wall; east and south: the cliff
    over a valley full of mist, with a parapet. Rooms without a roof (user 08.12.2026: a cut like a doll's house): tall
    back and side walls, south walls no higher than 1.2 m, two or three openings of at least 4 m each, no dead ends.
    Besides the fields of the other worlds the plan carries for the placement (ausgestalten_nebelgrat.py): raeume
    (interiors: tiled floor, darker light), tueren (openings and their frames), ausstattung (every furnishing group with
    the piece of the kit, its place and turn; the blocking element of the same id stands in elemente) and abgrund (the
    cliff beyond the parapets, no ground there)."""
    p = Plan('nebelgrat', 'nebelgrat', 'Burg Nebelgrat', wall=1.0)
    box, circle = p.box, p.circle
    p.bg = (78, 86, 96)
    p.arena_name = 'bossplatz_boden'
    rooms, doors, props = [], [], []

    def prop(pid, piece, x, y, rot=0.0, r=None, size=None, h=1.2, note=''):
        """A furnishing group: blocking as a circle (r) or an axis box (size w, d after the turn), kit piece at its middle."""
        if r is not None:
            circle(pid, 'moebel', x, y, r, h, note=note)
        else:
            w, d = size
            box(pid, 'moebel', x - w / 2, y - d / 2, x + w / 2, y + d / 2, h, note=note)
        props.append(dict(id=pid, teil=piece, mitte=[x, y], drehung=rot))

    def room(rid, name, x0, y0, x1, y1):
        rooms.append(dict(id=rid, name=name, rechteck=[x0, y0, x1, y1]))

    def door(did, x, y, width, wall, high):
        """An opening: wall 'x' runs east-west (opening along x), 'y' north-south; high: in a tall wall (frame with lintel)."""
        doors.append(dict(id=did, mitte=[x, y], breite=width, wand=wall, hoch=high))

    def wall_x_gaps(pid, x0, x1, y, h, gaps, low=False, note='', kind='mauer'):
        """An east-west wall from x0 to x1 with openings [(middle, width)]."""
        pts = [x0] + [v for m, w in sorted(gaps) for v in (m - w / 2, m + w / 2)] + [x1]
        for k in range(0, len(pts), 2):
            if pts[k + 1] - pts[k] > .2:
                p.wall_x(f'{pid}_{k // 2 + 1}', pts[k], pts[k + 1], y, h, low=low, note=note, kind=kind)
        for k, (m, w) in enumerate(sorted(gaps)):
            door(f'{pid}_tuer_{k + 1}', m, y, w, 'x', not low)

    def wall_y_gaps(pid, x, y0, y1, h, gaps, note='', kind='mauer'):
        pts = [y0] + [v for m, w in sorted(gaps) for v in (m - w / 2, m + w / 2)] + [y1]
        for k in range(0, len(pts), 2):
            if pts[k + 1] - pts[k] > .2:
                p.wall_y(f'{pid}_{k // 2 + 1}', x, pts[k], pts[k + 1], h, note=note, kind=kind)
        for k, (m, w) in enumerate(sorted(gaps)):
            door(f'{pid}_tuer_{k + 1}', x, m, w, 'y', True)

    # rims: the rock of the mountain and the back walls in the north, the curtain wall in the west, the parapet over the
    # cliff in the south (low: between camera and hero) and east (the wall walk looks over it into the valley); the
    # outer wall of the store room closes the north-east corner
    box('rand_nord', 'rand', -HALF, INNER, HALF, HALF, 7.0, note='Fels des Berges, Rueckwaende von Schlafsaal und Lager, darf hoch sein')
    box('rand_sued', 'rand', -HALF, -HALF, HALF, -INNER, 1.1, low=True, note='Bruestung am Abgrund, hoechstens 1,2 m: liegt zwischen Kamera und Spieler; das Aussentor als Gitter')
    box('rand_west', 'rand', -HALF, -INNER, -INNER, INNER, 6.0, note='Ringmauer mit Zinnen und Wehrgang oben')
    box('rand_ost', 'rand', INNER, -INNER, HALF, 24.0, 1.4, note='Zinnenbruestung des Wehrgangs am Abgrund')
    box('rand_ost_lager', 'rand', INNER, 24.0, HALF, INNER, 6.0, note='Aussenwand des Lagers')
    # upper court before the keep (boss place): low curtain in the south, tall walls in west and east, the keep in the north
    ym = boss_place(p, 10.0, 32.0, 17.0, 3.6, 'mauer', 'Zwingermauer bis 1,2 m: verdeckt sonst den Spieler',
                    (7.0, 9.0), 'bergfried', 'Front des Bergfrieds: grosses Tor, Banner mit Bergzeichen, warme Fenster, Schieferdach')
    p.arena = dict(rechteck=[-17 + .5, 10 + .5, 17 - .5, 32 - .5], boss=[0.0, 22.0], miniboss=[0.0, 16.0], bodenhoehe=0.0,
                   hinweis='Oberer Hof vor dem Bergfried: ebener Boden aus grossen Quadern, zwei Feuerkoerbe am Tor',
                   verschluss='Fallgatter in jedem Zugang, der geschlossen bleibt (im Sueden ein Gitter, durch das man die Figur sieht)')
    for sx in (-1, 1):
        circle(f'feuerschale_bergfried_{"o" if sx > 0 else "w"}', 'sockel', 4.6 * sx, 29.6, 0.5, 1.3, note='Feuerkorb auf Eisenfuss (licht_feuer)')
    # dormitory (north-west): back wall = rim, door east into the corridor, two in the low south wall
    room('raum_schlafsaal', 'Schlafsaal', -INNER, 24.5, -22.5, INNER)
    wall_y_gaps('schlafsaal_ost', -22.0, 23.5, INNER, 3.4, [(32.0, 4.0)], note='Innenwand mit Balken und Wandlaterne')
    wall_x_gaps('schlafsaal_sued', -INNER, -22.5, 24.0, 1.1, [(-33.0, 4.0), (-26.0, 4.0)], low=True, note='Bruestungswand bis 1,1 m', kind='bruestung')
    prop('schlafsaal_kamin', 'c5_kamin', -30.5, 38.2, 0, size=(3.4, 1.6), h=2.6, note='Kamin mit Sitzbank an der Rueckwand (licht_feuer)')
    prop('schlafsaal_regal', 'c7_buecherregal', -25.0, 38.6, 0, size=(2.2, .8), h=2.2)
    prop('schlafsaal_bett_1', 'c1_etagenbett', -37.9, 34.6, 90, size=(1.2, 2.4), h=1.9)
    prop('schlafsaal_bett_2', 'c1_etagenbett', -37.9, 29.4, 90, size=(1.2, 2.4), h=1.9)
    prop('schlafsaal_tisch', 'c3_esstisch', -30.0, 31.0, 0, size=(3.4, 2.0), h=.9)
    prop('schlafsaal_pult', 'c4_schreibpult', -24.2, 27.2, 270, size=(1.0, 1.4), h=1.3)
    # guard room (west): tall back and side walls, door into the west court and two into the supply yard
    room('raum_wachstube', 'Wachstube', -INNER, -7.5, -24.5, 5.5)
    p.wall_x('wachstube_nord', -INNER, -23.5, 6.0, 3.2, note='Rueckwand mit Waffen und Wandlaternen')
    wall_y_gaps('wachstube_ost', -24.0, -8.5, 5.5, 3.2, [(-1.0, 4.0)], note='Innenwand mit Balken')
    wall_x_gaps('wachstube_sued', -INNER, -24.5, -8.0, 1.1, [(-33.0, 4.0), (-27.5, 4.0)], low=True, note='Bruestungswand bis 1,1 m', kind='bruestung')
    prop('wachstube_waffenbank', 'b2_waffenbank', -34.0, 4.5, 0, size=(2.6, 1.0), h=1.0)
    prop('wachstube_ruestung', 'b3_ruestung', -29.0, 4.7, 0, r=.6, h=1.9)
    prop('wachstube_bogen', 'b8_bogenstaender', -38.3, 0.5, 270, size=(1.2, 2.6), h=1.9)
    prop('wachstube_speere', 'b1_speerstaender', -38.3, -4.6, 270, size=(1.0, 2.2), h=2.2)
    prop('wachstube_spieltisch', 'c8_spieltisch', -31.0, -1.5, 0, r=1.3, h=.8)
    # west court between guard room and dormitory: fire basket with seats, practice dummy, birches
    prop('feuerschale_westhof', 'a5_feuerkorb', -30.5, 14.0, 0, r=1.7, h=1.0, note='Feuerkorb mit zwei Steinsitzen (licht_feuer)')
    prop('westhof_puppe', 'b4_uebungspuppe', -36.0, 16.4, 90, r=1.2, h=1.8)
    prop('westhof_birken', 'a1_windbirken', -24.5, 15.0, 0, r=1.5, h=5.0)
    # gatehouse (south, the start): side walls and two tower stumps toward the court; the outer gate lies in the rim
    room('raum_torhaus', 'Torhaus', -6.5, -INNER, 6.5, -28.5)
    for sx, n in ((-1, 'w'), (1, 'o')):
        p.wall_y(f'torhaus_{n}', 7.0 * sx, -INNER, -29.5, 4.2, note='Seitenwand des Torhauses')
        circle(f'torhaus_turm_{n}', 'turm', 7.0 * sx, -28.0, 1.5, 5.0, note='Turmstumpf mit Schieferkappe am Ausgang des Torhauses')
    prop('torhaus_winde', 'b9_seilwinde', 4.6, -36.6, 0, size=(2.0, 1.8), h=1.4, note='Winde des Fallgatters')
    prop('torhaus_speere', 'b1_speerstaender', -5.6, -36.0, 90, size=(1.0, 2.2), h=2.2)
    # supply yard (south-west): cart, woodpile, side door, the stair to the wall walk with the store under it, niche
    prop('versorgung_karren', 'd1_karren', -21.0, -19.0, 15, size=(3.8, 2.2), h=1.6)
    prop('versorgung_holz', 'd2_holzstapel', -37.4, -13.0, 270, size=(1.6, 3.0), h=1.3)
    prop('versorgung_treppe', 'd6_treppenlager', -37.7, -27.0, 270, size=(2.6, 5.0), h=2.4, note='Treppe zum Wehrgang der Ringmauer, darunter Kisten')
    prop('versorgung_nische', 'd8_truhennische', -38.5, -34.5, 270, size=(1.0, 1.8), h=1.4, note='Truhe in beleuchteter Nische (licht_laterne)')
    prop('versorgung_seile', 'd4_seilrollen', -28.0, -36.6, 0, size=(2.6, 1.0), h=1.9)
    prop('versorgung_traenke', 'a4_traenke', -14.0, -24.0, 0, size=(2.8, 1.2), h=.9)
    prop('versorgung_regen', 'a9_regenfaesser', -9.0, -31.0, 270, size=(1.4, 2.4), h=1.6)
    # outer court (middle): the well, fire basket, birches, drying rack
    prop('burghof_brunnen', 'a3_ziehbrunnen', -5.0, -12.0, 0, r=1.7, h=3.2)
    prop('feuerschale_burghof', 'a5_feuerkorb', 9.0, -16.0, 0, r=1.7, h=1.0, note='Feuerkorb mit zwei Steinsitzen (licht_feuer)')
    prop('burghof_birken_w', 'a1_windbirken', -13.0, 4.0, 0, r=1.5, h=5.0)
    prop('burghof_birken_o', 'a1_windbirken', 13.0, 3.0, 180, r=1.5, h=5.0)
    prop('burghof_gestell', 'a8_trockengestell', 12.0, -24.0, 0, size=(2.6, 1.0), h=1.9)
    # store room (north-east): back wall = rim, door west into the corridor, two into the east court
    room('raum_lager', 'Lager', 22.5, 24.5, INNER, INNER)
    wall_y_gaps('lager_west', 22.0, 23.5, INNER, 3.4, [(32.0, 4.0)], note='Innenwand mit Balken')
    wall_x_gaps('lager_sued', 22.5, INNER, 24.0, 1.1, [(27.0, 4.0), (35.0, 4.0)], low=True, note='Bruestungswand bis 1,1 m', kind='bruestung')
    prop('lager_treppe', 'd6_treppenlager', 32.5, 37.7, 0, size=(5.0, 2.6), h=2.4, note='Treppe zum Wehrgang, darunter Kisten')
    prop('lager_nische', 'd8_truhennische', 26.0, 38.5, 0, size=(1.8, 1.0), h=1.4, note='Truhe in beleuchteter Nische (licht_laterne)')
    prop('lager_seile', 'd4_seilrollen', 38.3, 30.0, 270, size=(1.0, 2.6), h=1.9)
    prop('lager_holz', 'd2_holzstapel', 24.2, 27.4, 90, size=(1.6, 3.0), h=1.3)
    # east court and the wall walk along the cliff: practice ground, bow rack, birches, lantern posts
    prop('osthof_puppe', 'b4_uebungspuppe', 27.0, 12.0, 270, r=1.2, h=1.8)
    prop('osthof_bogen', 'b8_bogenstaender', 22.6, 16.5, 90, size=(1.2, 2.6), h=1.9)
    prop('osthof_birken', 'a1_windbirken', 26.0, -6.0, 0, r=1.5, h=5.0)
    prop('osthof_karren', 'd1_karren', 24.0, -20.0, 200, size=(3.8, 2.2), h=1.6)
    prop('suedterrasse_birken', 'a1_windbirken', 22.0, -32.5, 90, r=1.5, h=5.0)
    prop('suedterrasse_traenke', 'a4_traenke', -22.0, -30.5, 90, size=(1.2, 2.8), h=.9)
    for k, y in enumerate((-27.0, -12.0, 3.0, 18.0)):
        circle(f'wehrgang_laterne_{k + 1}', 'laterne', 38.5, y, 0.35, 2.4, note='Laternenpfahl an der Bruestung (licht_laterne)')
    p.places = [
        dict(id='platz_torhaus', name='Torhaus', mitte=[0.0, -33.0], radius=4.0, hinweis='Start: das Fallgatter des Aussentors hinter sich, Winde und Speere'),
        dict(id='platz_burghof', name='Burghof', mitte=[0.0, -10.0], radius=10.0, hinweis='Ziehbrunnen, Feuerkorb, vom Wind gebeugte Birken'),
        dict(id='platz_wachstube', name='Wachstube', mitte=[-31.5, -1.0], radius=6.0, hinweis='Waffen, Ruestung, Spieltisch, warme Laternen'),
        dict(id='platz_westhof', name='Westhof', mitte=[-29.0, 15.0], radius=6.0, hinweis='Feuerkorb, Uebungspuppe'),
        dict(id='platz_schlafsaal', name='Schlafsaal', mitte=[-30.5, 31.0], radius=6.0, hinweis='Etagenbetten, Esstisch, Kamin, Buecher'),
        dict(id='platz_versorgung', name='Versorgungshof', mitte=[-24.0, -24.0], radius=8.0, hinweis='Karren, Holz, Seile, Treppe zum Wehrgang'),
        dict(id='platz_lager', name='Lager', mitte=[30.5, 31.0], radius=6.0, hinweis='Treppe, Nische, Seile, Holz'),
        dict(id='platz_wehrgang', name='Wehrgang', mitte=[36.0, -5.0], radius=3.0, hinweis='Zinnen ueber dem Nebeltal, Laternen'),
        dict(id='platz_bergfried', name='Oberer Hof', mitte=[0.0, ym], radius=11.0, hinweis='Bossplatz vor dem Bergfried'),
    ]
    p.ways = [dict(id='torweg', breite=5.0, punkte=[[0, -39], [0, 10]]),
              dict(id='versorgungsweg', breite=3.5, punkte=[[-7, -33], [-21, -27], [-30, -20], [-33, -10]]),
              dict(id='westweg', breite=3.5, punkte=[[-7, -2], [-17, 2], [-24, -1]]),
              dict(id='ostweg', breite=3.5, punkte=[[7, -2], [20, 0], [33, 0]])]
    p.spawns = [dict(id='spawn_sw', rechteck=[-24, -38, -12, -35]), dict(id='spawn_so', rechteck=[12, -38, 26, -35]),
                dict(id='spawn_versorgung', rechteck=[-35, -22, -30, -16]), dict(id='spawn_w', rechteck=[-38, 8, -34, 12]),
                dict(id='spawn_nw', rechteck=[-16, 34, -9, 38]), dict(id='spawn_no', rechteck=[9, 34, 16, 38]),
                dict(id='spawn_o', rechteck=[34, -10, 38, 0]), dict(id='spawn_ost_sued', rechteck=[34, -36, 38, -30]),
                dict(id='spawn_ost_nord', rechteck=[34, 6, 38, 14])]
    p.start = [0.0, -33.0]
    p.water = dict(tiefe=0.0, flaeche='keine: die Burg ist trocken (Wasser nur in Traenke, Brunnen und Faessern als Teil der Modelle)')
    p.extra = dict(raeume=rooms, tueren=doors, ausstattung=props,
                   abgrund=[[INNER + 1.4, -HALF - 14, HALF + 14, 24.0], [-HALF - 14, -HALF - 14, HALF + 14, -INNER - 1.4]])
    p.rules = ['Was den Weg versperrt, steht nur dort, wo ein Element mit blockiert=true liegt; jede Ausstattungsgruppe hat ihr Element gleicher id.',
               'Auf begehbarer Flaeche nur Flaches (Decals, Kleinkram bis 0,4 m). Der Boden ist ueberall eben.',
               'Raeume ohne Dach (Nutzer 08.12.2026): Rueck- und Seitenwaende hoch, Suedwaende hoechstens 1,2 m, je zwei bis drei Durchgaenge von 4 m.',
               'Elemente mit niedrig=true liegen zwischen Kamera und Spieler und bleiben niedrig oder offen (Gitter).',
               'Jenseits der Bruestungen im Osten und Sueden faellt der Fels in ein Nebeltal (abgrund: dort kein Boden).',
               'Die Zugaenge des Oberen Hofs sind 6 m breit; ihre Achsen (4 m) bleiben frei.', GATE_RULE]
    p.caption = 'Burg Nebelgrat (Level 4): Rahmen = Raeume ohne Dach, braun = Ausstattung, orange = Feuer, dunkelblau = Abgrund, rot = Spawnzone'
    return p


# ---------------------------------------------------------------- the pyramid over the golden city (desert, 24.12.2026)
# The floor as cells of 3 m, north on top: s sand of the torn rim, p paving of the city, w bridge, b floating block,
# q the base round the pyramid, d the floor inside the pyramid (boss place), # the depth. The same raster is the picture
# of the proposal (tests/tools/bildki/wueste.py) and the mask of the ground (ausgestalten_goldstadt.py).
GOLD_RASTER = (["ssssssssssssssssssssssssss"] * 2 + ["ss####qqddddddddddqq####ss"] * 3 + ["sswwwwqqddddddddddqqwwwwss"] * 2
               + ["ss####qqddddddddddqq####ss"] * 3 + ["ss##bbqqqqqqqqqqqqqqbb##ss"] * 2 + ["ss#bb#######ww#######bb#ss"] * 2
               + ["ss#ppp##pppppppppp##ppp#ss"] * 2 + ["sswpppwwppppppppppwwpppwss"] * 2 + ["ss#ppp##pppppppppp##ppp#ss"] * 2
               + ["ss##bb######ww######bb##ss"] * 2 + ["ssssssssssssssssssssssssss"] * 4)
GOLD_CELL = 3.0


def raster_rects(rows, what, cell=GOLD_CELL):
    """The cells of one kind as few boxes (x0, y0, x1, y1 in metres): runs along a row, equal runs of rows joined."""
    n = len(rows)
    runs, out = {}, []
    for r, row in enumerate(rows):
        c = 0
        now = set()
        while c < len(row):
            if row[c] in what:
                c0 = c
                while c < len(row) and row[c] in what:
                    c += 1
                now.add((c0, c))
            else:
                c += 1
        for key in list(runs):
            if key not in now:
                out.append((key, runs.pop(key), r))
        for key in now:
            runs.setdefault(key, r)
    out += [(key, r0, n) for key, r0 in runs.items()]
    half = n * cell / 2
    return sorted((-half + c0 * cell, half - r1 * cell, -half + c1 * cell, half - r0 * cell) for (c0, c1), r0, r1 in out)


def plan_goldstadt() -> Plan:
    """The desert level "Die Pyramide über der goldenen Stadt" (user 24.12.2026: the upside down pyramid mixed with the
    golden city in the abyss). The desert has torn open: round the rim sand, in the crack the squares of a golden city
    on pillars over the depth, joined by bridges and floating blocks; in the north the base of the pyramid, inside it
    the boss place, where the ceiling is the floor. The depth blocks feet and carries no ground (leere: the cells of
    the raster the ground leaves out). A run plays on a generated map of the same kit (MapGen STYLE "goldstadt": the
    walls between its zones are clefts, the openings bridges); this plan is the boss block of it and the level of the
    boss test."""
    p = Plan('goldstadt', 'goldstadt', 'Die Pyramide ueber der goldenen Stadt', wall=1.0)
    box, circle = p.box, p.circle
    p.bg = (201, 160, 90)
    p.arena_name = 'bossplatz_boden'
    props = []

    def prop(pid, piece, x, y, rot=0.0, r=None, size=None, h=1.2, note='', kind='moebel', role='struktur'):
        if r is not None:
            circle(pid, kind, x, y, r, h, note=note)
        elif size is not None:
            w, d = size
            box(pid, kind, x - w / 2, y - d / 2, x + w / 2, y + d / 2, h, note=note)
        props.append(dict(id=pid, teil=piece, mitte=[x, y], drehung=rot, rolle=role))

    p.rim(6.0, 1.0, 5.0, note_n='Fels und Duenen der Wueste, darf hoch sein', note_s='Duenen und gestuerzte Saeulen, niedrig halten: liegt zwischen Kamera und Spieler')
    void = raster_rects(GOLD_RASTER, '#')
    for k, (x0, y0, x1, y1) in enumerate(void):
        box(f'abgrund_{k + 1}', 'abgrund', x0, y0, x1, y1, 0.1, low=True, note='Die Tiefe: kein Boden, man sieht auf die Stadt weit unten')
    # inside the pyramid (boss place): low threshold in the south, walls of sandstone with golden crowns, in the north
    # the great gate of the sun, shut
    ym = boss_place(p, 9.0, 33.0, 15.0, 3.4, 'mauer', 'Schwelle bis 1,2 m: verdeckt sonst den Spieler',
                    (6.0, 9.0), 'torbau', 'Das grosse Sonnentor: zwei Pfeiler mit Zeichen, die goldene Scheibe darueber, verschlossen')
    p.arena = dict(rechteck=[-15 + .5, 9 + .5, 15 - .5, 33 - .5], boss=[0.0, 22.0], miniboss=[0.0, 16.0], bodenhoehe=0.0,
                   hinweis='In der Pyramide steht alles kopf: der Boden ist die blaue Decke mit goldenen Sternen, Leuchter stehen nach oben, Treppen haengen verkehrt',
                   verschluss='Steinplatte mit Zeichen in jedem Zugang, der geschlossen bleibt (im Sueden eine Schwelle mit goldenen Dornen)')
    for sx, n in ((-1, 'w'), (1, 'o')):
        prop(f'halle_leuchter_s{n}', 'leuchter_kopf', 8.0 * sx, 13.5, 0, r=.5, h=2.8, note='Kronleuchter, steht nach oben (licht_feuer)')
        prop(f'halle_leuchter_n{n}', 'leuchter_kopf', 8.0 * sx, 28.5, 0, r=.5, h=2.8, note='Kronleuchter, steht nach oben (licht_feuer)')
        prop(f'halle_saeule_{n}', 'saeule_kopf', 13.6 * sx, 15.0, 0, r=.7, h=5.0, note='Saeule, die auf ihrem Kapitell steht')
        prop(f'halle_treppe_{n}', 'treppe_kopf', 6.2 * sx, 30.4, 0, size=(2.6, 4.2), h=3.7, note='Treppe, die verkehrt herum haengt')
        prop(f'sockel_feuer_{n}', 'feuerbecken', 4.4 * sx, 7.4, 0, r=.6, h=1.3, note='Feuerbecken vor dem Suedtor (licht_feuer)')
        prop(f'sockel_obelisk_{n}', 'obelisk', 18.0 * sx, 6.0, 0, r=.9, h=7.0, note='Obelisk an der Ecke des Sockels')
    prop('halle_statue', 'statue_kopf', 0.0, 31.4, 0, r=.8, h=4.3, note='Falkenstatue, die auf dem Kopf steht')
    # the place of the sun: houses only at its north corners (what stands south of her hides her), low things in the south
    prop('platz_haus_w', 'haus_breit', -11.0, -5.6, 0, size=(6.4, 4.0), h=3.8, kind='haus', role='ueberhang')
    prop('platz_haus_o', 'haus_kuppel', 11.5, -6.0, 0, size=(5.0, 5.0), h=5.8, kind='haus', role='ueberhang')
    prop('platz_saeule_w', 'saeule', -6.0, -18.5, 0, r=.8, h=5.6)
    prop('platz_saeule_o', 'saeule_bruch', 6.0, -18.5, 0, r=.8, h=2.9)
    prop('platz_kopf', 'statuenkopf', -10.5, -15.5, 20, r=1.6, h=2.9, note='Abgebrochener Kopf einer Kolossalstatue')
    prop('platz_laterne_w', 'stadtlaterne', -4.2, -4.4, 0, r=.35, h=3.1)
    prop('platz_laterne_o', 'stadtlaterne', 4.2, -4.4, 0, r=.35, h=3.1)
    prop('platz_feuer_w', 'feuerbecken', -13.6, -12.0, 0, r=.6, h=1.3)
    prop('platz_feuer_o', 'feuerbecken', 13.6, -12.0, 0, r=.6, h=1.3)
    prop('platz_spitze', 'pyramidenspitze', 0.0, -12.0, 0, role='ueberhang')
    prop('platz_sonne', 'bodensonne', 0.0, -12.0, 0, role='flachdekor')
    # bazaar (west) and court of the statues (east)
    prop('basar_stand_1', 'marktstand', -27.6, -6.0, 0, size=(3.0, 2.2), h=2.2)
    prop('basar_stand_2', 'marktstand', -23.4, -18.6, 180, size=(3.0, 2.2), h=2.2)
    prop('basar_kruege', 'kruege', -28.6, -19.0, 0, r=.9, h=.9)
    prop('basar_haus', 'haus_klein', -23.6, -5.2, 0, size=(4.0, 3.6), h=3.4, kind='haus', role='ueberhang')
    prop('hof_schakal_w', 'schakalstatue', 22.8, -5.0, 0, size=(2.2, 3.0), h=4.5)
    prop('hof_schakal_o', 'schakalstatue', 28.4, -5.0, 0, size=(2.2, 3.0), h=4.5)
    prop('hof_obelisk', 'obelisk', 25.5, -18.4, 0, r=.9, h=7.0)
    prop('hof_saeule', 'saeule_liegend', 25.0, -14.4, 8, size=(6.0, 1.6), h=1.2)
    # the torn rim: fallen columns, drifts of sand
    prop('rand_saeule_w', 'saeule_liegend', -17.0, -31.0, -14, size=(6.0, 1.6), h=1.2)
    prop('rand_saeule_o', 'saeule_bruch', 15.0, -30.0, 0, r=.8, h=2.9)
    prop('rand_kopf', 'statuenkopf', 31.0, -31.5, -30, r=1.6, h=2.9)
    prop('rand_obelisk_w', 'obelisk', -36.0, 4.0, 0, r=.9, h=7.0)
    prop('rand_obelisk_o', 'obelisk', 36.0, 4.0, 0, r=.9, h=7.0)
    p.places = [
        dict(id='platz_rand', name='Der aufgerissene Rand', mitte=[0.0, -33.0], radius=4.0, hinweis='Start: Duenen, gestuerzte Saeulen, der Sand faellt in die Tiefe'),
        dict(id='platz_sonne', name='Platz der Sonne', mitte=[0.0, -12.0], radius=9.0, hinweis='Darueber haengt die Spitze der Pyramide; goldene Sonne im Pflaster'),
        dict(id='platz_basar', name='Basar', mitte=[-25.5, -12.0], radius=4.0, hinweis='Marktstaende, Kruege'),
        dict(id='platz_statuen', name='Statuenhof', mitte=[25.5, -12.0], radius=4.0, hinweis='Schakalstatuen, Obelisk'),
        dict(id='platz_bloecke_w', name='Schwebende Bloecke', mitte=[-25.5, 3.0], radius=3.0, hinweis='Bloecke mit leuchtenden Zeichen, darunter die Tiefe'),
        dict(id='platz_bloecke_o', name='Schwebende Bloecke', mitte=[25.5, 3.0], radius=3.0, hinweis='Bloecke mit leuchtenden Zeichen, darunter die Tiefe'),
        dict(id='platz_sockel', name='Sockel der Pyramide', mitte=[0.0, 6.0], radius=3.0, hinweis='Feuerbecken vor dem Suedtor'),
        dict(id='platz_pyramide', name='In der Pyramide', mitte=[0.0, ym], radius=11.0, hinweis='Bossplatz: die Welt steht kopf'),
    ]
    p.ways = [dict(id='sonnenweg', breite=5.0, punkte=[[0, -39], [0, 9]]),
              dict(id='stadtweg', breite=4.0, punkte=[[-33, -12], [33, -12]]),
              dict(id='westbruecke', breite=4.0, punkte=[[-36, 21], [-15, 21]]),
              dict(id='ostbruecke', breite=4.0, punkte=[[36, 21], [15, 21]])]
    p.spawns = [dict(id='spawn_s', rechteck=[-12, -38, 12, -35]), dict(id='spawn_sw', rechteck=[-36, -38, -26, -35]),
                dict(id='spawn_so', rechteck=[26, -38, 36, -35]), dict(id='spawn_w', rechteck=[-38, -12, -34.5, 0]),
                dict(id='spawn_o', rechteck=[34.5, -12, 38, 0]), dict(id='spawn_nw', rechteck=[-38, 34.5, -26, 38]),
                dict(id='spawn_no', rechteck=[26, 34.5, 38, 38]), dict(id='spawn_wn', rechteck=[-38, 26, -34.5, 32]),
                dict(id='spawn_on', rechteck=[34.5, 26, 38, 32])]
    p.start = [0.0, -33.0]
    p.water = dict(tiefe=0.0, flaeche='keine: die Wueste ist trocken; was fliesst, ist Sand')
    p.extra = dict(ausstattung=props, abgrund=[list(r) for r in void], raster=dict(zelle_m=GOLD_CELL, zeilen=GOLD_RASTER,
                   zeichen='s Sand des Randes, p Pflaster, w Bruecke, b schwebender Block, q Sockel der Pyramide, d Boden in der Pyramide, # Tiefe'))
    p.rules = ['Was den Weg versperrt, steht nur dort, wo ein Element mit blockiert=true liegt; jede Ausstattungsgruppe hat ihr Element gleicher id.',
               'Die Tiefe (abgrund_*) versperrt den Weg und hat keinen Boden; Geschosse fliegen darueber.',
               'Haeuser stehen nur noerdlich eines Platzes; was suedlich der Heldin steht, bleibt unter 1,2 m.',
               'Elemente mit niedrig=true liegen zwischen Kamera und Spieler und bleiben niedrig oder offen.',
               'Die Zugaenge der Pyramide sind 6 m breit; ihre Achsen (4 m) bleiben frei.', GATE_RULE]
    p.caption = 'Die Pyramide ueber der goldenen Stadt: dunkelblau = Tiefe, braun = Ausstattung, rot = Spawnzone'
    return p


# ---------------------------------------------------------------- the desert of glass (24.12.2026)
def plan_glaswueste() -> Plan:
    """The desert level "Die Wüste aus Glas" (user 24.12.2026, place D): a thunderstorm has burnt the desert to black
    glass, molten glass glows under it. Dunes only in the south, frozen waves in the east, trees of glass in the west,
    in the north a crater with a crown of spikes: the boss place, kept empty inside, because its boss swims under the
    glass, is seen coming and breaks through. A run plays on a generated map of the same kit (MapGen STYLE
    "glaswueste"); this plan is the boss block of it and the level of the boss test. loecher: holes with molten glass
    (x, y, radius), there is no ground."""
    p = Plan('glaswueste', 'glaswueste', 'Die Wueste aus Glas', wall=1.2)
    box, circle = p.box, p.circle
    p.bg = (22, 35, 43)
    p.arena_name = 'bossplatz_boden'
    props, holes = [], []

    def prop(pid, piece, x, y, rot=0.0, r=None, size=None, h=1.2, note='', kind='glas', role='struktur'):
        if r is not None:
            circle(pid, kind, x, y, r, h, note=note)
        elif size is not None:
            wide, d = size
            box(pid, kind, x - wide / 2, y - d / 2, x + wide / 2, y + d / 2, h, note=note)
        props.append(dict(id=pid, teil=piece, mitte=[x, y], drehung=rot, rolle=role))

    def hole(pid, piece, x, y, r):
        circle(pid, 'glutloch', x, y, round(r * 1.12, 2), .3, note='Loch mit fluessigem Glas: kein Boden, versperrt den Weg', low=True)
        props.append(dict(id=pid, teil=piece, mitte=[x, y], drehung=0, rolle='struktur'))
        holes.append([x, y, r])

    p.rim(6.5, 1.2, 5.0, note_n='Riesige Glaswellen, duerfen hoch sein', note_s='Duenen, niedrig halten: liegt zwischen Kamera und Spieler')
    ym = boss_place(p, 6.0, 32.0, 18.0, 4.0, 'kranz', 'Kranz aus kurzen Spitzen bis 1,2 m: verdeckt sonst den Spieler',
                    (6.0, 7.0), 'welle', 'Eine riesige Welle, erstarrt in dem Augenblick, in dem sie in den Krater bricht')
    p.arena = dict(rechteck=[-18 + .7, 6 + .7, 18 - .7, 32 - .7], boss=[0.0, 21.0], miniboss=[0.0, 16.0], bodenhoehe=0.0,
                   hinweis='Der Glutkrater: duennes dunkles Glas, darunter glueht es in Ringen. Innen steht nichts: Der Boss schwimmt unter dem Glas und bricht durch',
                   verschluss='Glasspitzen wachsen in die Zugaenge, die geschlossen bleiben (im Sueden niedrige)')
    for sx, n in ((-1, 'w'), (1, 'o')):
        for sy, y, q in ((-1, 7.9, 's'), (1, 30.2, 'n')):
            circle(f'krater_ecke_{q}{n}', 'kranz', sx * 16.6, y, 1.6, 5.0 if sy > 0 else 1.2, note='Ecke des Kraters')
        prop(f'krater_schale_{n}', 'glutschale', 4.6 * sx, 4.2, 0, r=.7, h=1.2, note='Eisenschale mit fluessigem Glas vor dem Suedtor (licht_feuer)')
        prop(f'krater_fels_{n}', 'stachel_1', 21.5 * sx, 4.0, 0, r=.7, h=5.4)
    # the mirror: open glass in the middle of the way, low things round it
    for k, (x, y, piece, r) in enumerate(((-8.6, -2.6, 'kristalle_1', .7), (8.4, -3.0, 'kristalle_2', .9), (-9.4, -13.6, 'stachel_3', .8), (9.2, -14.0, 'scholle_2', 1.3))):
        prop(f'spiegel_{k + 1}', piece, x, y, 0, r=r, h=1.6)
    # west: the forest the lightning made
    for k, (x, y, piece) in enumerate(((-22.0, 1.0, 'a'), (-28.5, 2.6, 'b'), (-33.8, -.6, 'c'), (-24.6, -4.8, 'c'), (-32.4, -7.6, 'a'), (-21.6, -12.6, 'b'),
                                       (-28.0, -14.2, 'a'), (-34.4, -15.6, 'b'), (-24.8, -20.6, 'c'), (-32.0, -22.4, 'a'))):
        circle(f'blitzbaum_{k + 1}', 'baum', x, y, .55, 5.0, note='Glasbaum')
        props.append(dict(id=f'blitzbaum_{k + 1}', teil=f'blitzbaum_{piece}', mitte=[x, y], drehung=(k * 67) % 360, rolle='baum'))
    # east: the frozen sea, breakers that roll south
    for k, (x, y, piece, rot, wide) in enumerate(((26.5, 1.4, 'welle_2', 0, 5.6), (33.4, -1.2, 'welle_1', -6, 5.6), (24.0, -8.4, 'welle_1', 5, 5.6), (31.2, -10.4, 'welle_2', 0, 5.6),
                                                  (27.0, -18.4, 'welle_3', -4, 4.2), (34.6, -19.6, 'welle_1', 4, 5.4))):
        prop(f'meer_welle_{k + 1}', piece, x, y, rot, size=(wide, 2.4), h=3.6, note='Erstarrte Welle')
    # north-west the tower that melted, north-east the old lightning rods
    prop('turm', 'turm_geschmolzen', -29.5, 28.0, 0, r=2.3, h=5.9, kind='ruine', note='Halb geschmolzener Turm')
    prop('turm_mauer_1', 'ruine_mauer_1', -24.4, 24.6, 90, size=(1.0, 4.0), h=2.6, kind='ruine')
    prop('turm_mauer_2', 'ruine_mauer_2', -35.0, 23.4, 0, size=(4.0, 1.2), h=2.3, kind='ruine')
    prop('turm_saeule', 'saeule_dunkel', -23.4, 30.4, 0, r=.8, h=4.4, kind='ruine')
    prop('faenger_1', 'blitzfaenger', 27.0, 29.0, 0, r=.9, h=6.0, kind='eisen', note='Alter Blitzfaenger')
    prop('faenger_2', 'blitzfaenger', 34.0, 24.4, 50, r=.9, h=6.0, kind='eisen', note='Alter Blitzfaenger')
    prop('faenger_3', 'blitzfaenger_liegend', 25.6, 24.4, 0, size=(5.4, 1.0), h=.9, kind='eisen')
    hole('glutloch_1', 'glutloch', -13.6, -21.5, 2.1)
    hole('glutloch_2', 'glutloch', 14.8, -24.0, 2.1)
    hole('glutloch_3', 'glutloch_klein', 19.2, -29.0, 1.25)
    # where the sand turns to glass
    prop('sand_spitzen_w', 'duene_glas', -16.0, -31.6, 0, r=2.0, h=2.6)
    prop('sand_spitzen_o', 'stachel_2', 9.6, -30.6, 0, r=1.0, h=4.2)
    prop('sand_ruine', 'ruine_bogen', 29.5, -30.6, 0, size=(4.6, 1.0), h=4.8, kind='ruine')
    prop('sand_saeule', 'saeule_stumpf', -30.0, -30.4, 0, r=.8, h=1.7, kind='ruine')
    for k, y in enumerate((-26.0, -18.0, 0.5)):
        for sx, n in ((-1, 'w'), (1, 'o')):
            prop(f'weg_laterne_{k + 1}{n}', 'blitzlaterne', 4.0 * sx, y, 0, r=.35, h=3.1, note='Laterne: ein gefangener Blitz (licht_laterne)')
    p.places = [
        dict(id='platz_rand', name='Wo der Sand zu Glas wird', mitte=[0.0, -33.0], radius=4.0, hinweis='Start: Duenen laufen in schwarzen Glasboden aus'),
        dict(id='platz_spiegel', name='Spiegelsee', mitte=[0.0, -8.0], radius=8.0, hinweis='Glatte schwarze Glasflaeche, darunter Glut'),
        dict(id='platz_wald', name='Blitzwald', mitte=[-28.0, -9.6], radius=4.0, hinweis='Veraestelte Glasbaeume, von Blitzen gemacht'),
        dict(id='platz_meer', name='Das erstarrte Meer', mitte=[27.6, -13.8], radius=3.0, hinweis='Glaswellen, hoeher als eine Figur'),
        dict(id='platz_turm', name='Geschmolzener Turm', mitte=[-29.5, 24.0], radius=2.0, hinweis='Ruine, halb zu Glas zerlaufen'),
        dict(id='platz_faenger', name='Alte Blitzfaenger', mitte=[30.0, 25.0], radius=3.0, hinweis='Eiserne Masten mit Ketten'),
        dict(id='platz_krater', name='Glutkrater', mitte=[0.0, ym], radius=12.0, hinweis='Bossplatz: duennes Glas ueber der Glut, innen leer'),
    ]
    p.ways = [dict(id='sandweg', breite=5.0, punkte=[[0, -39], [0, 6]]),
              dict(id='querweg', breite=4.0, punkte=[[-36, -10], [36, -14.4]]),
              dict(id='westweg', breite=4.0, punkte=[[-28, -10], [-28, 16], [-18, 19]]),
              dict(id='ostweg', breite=4.0, punkte=[[29.6, -5], [29.6, 16], [18, 19]])]
    p.spawns = [dict(id='spawn_s', rechteck=[-12, -38, 12, -35]), dict(id='spawn_sw', rechteck=[-37, -38, -26, -35]),
                dict(id='spawn_so', rechteck=[26, -38, 37, -35]), dict(id='spawn_w', rechteck=[-38, 5, -34, 14]),
                dict(id='spawn_o', rechteck=[34, 6, 38, 15]), dict(id='spawn_nw', rechteck=[-38, 34.5, -26, 38]),
                dict(id='spawn_no', rechteck=[26, 34.5, 38, 38])]
    p.start = [0.0, -33.0]
    p.water = dict(tiefe=0.0, flaeche='keine: was hier wie Wasser aussieht, ist Glas')
    p.extra = dict(ausstattung=props, loecher=holes)
    p.rules = ['Was den Weg versperrt, steht nur dort, wo ein Element mit blockiert=true liegt; jede Ausstattungsgruppe hat ihr Element gleicher id.',
               'Im Glutkrater steht nichts: Der Platz gehoert dem Boss, der unter dem Glas schwimmt.',
               'Loecher (loecher) haben keinen Boden und versperren den Weg; Geschosse fliegen darueber.',
               'Elemente mit niedrig=true liegen zwischen Kamera und Spieler und bleiben niedrig oder offen.',
               'Die Zugaenge des Kraters sind 6 m breit; ihre Achsen (4 m) bleiben frei.', GATE_RULE]
    p.caption = 'Die Wueste aus Glas (Level 5): orange = Glutloecher und Ausstattung, rot = Spawnzone, oben der Glutkrater'
    return p


PLANS = {'wald': plan_wald, 'tempel': plan_tempel, 'schrein': plan_schrein, 'nebelgrat': plan_nebelgrat, 'goldstadt': plan_goldstadt,
         'glaswueste': plan_glaswueste}


def main():
    keys = [sys.argv[sys.argv.index('--world') + 1]] if '--world' in sys.argv else list(PLANS)
    bad = 0
    for k in keys:
        p = PLANS[k]()
        errs = p.check()
        f = p.out / 'grundriss.json'   # the file the game data and Codex read must be the one of this plan
        if '--check' in sys.argv and (not f.is_file() or f.read_text(encoding='utf-8') != p.json_text()):
            errs.append(f'grundriss.json veraltet: python tests/tools/world3d/build_grundriss.py --world {k}')
        for e in errs: print('FAIL', k, e)
        bad += bool(errs)
        if '--check' not in sys.argv: p.write()
        print(f'Grundriss {k}:', 'PASS' if not errs else 'FAIL', '|', len(p.elements), 'Elemente,', len(p.gates), 'Zugaenge',
              '' if '--check' in sys.argv else f'| geschrieben: {p.out.relative_to(ROOT)}')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
