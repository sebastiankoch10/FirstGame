"""Placement of Burg Nebelgrat (level 4, 08.12.2026): derives the placement, the ground maps and the openings of the
abyss from the floor plan (grundriss/grundriss.json) and the kit Claude built for this castle (bausatz/, quellen/
build_bausatz_nebelgrat.py). Exception of the user for this castle only: Claude builds and places the models
(docs/Design/Visuelles Leitbild & Animation.md 4.3). The game files come from tests/tools/world3d/build_kit.py.

  python FirstGame_ArtPack/world3d/nebelgrat/quellen/ausgestalten_nebelgrat.py [--vorschau OUT.png]

Writes platzierung.json, bodenkarte.png (red: cobbles of the ways and the gatehouse, green: the great blocks of the
upper court, blue: the tiles of the rooms) and bodenkarte_2.png (red: turf at the feet of walls and rock, in the
corners of the courts and under the birches) beside the floor plan. --vorschau draws the footprints over the plan.

Orientation of the pieces: modelled with the front to -Y (south) and the back (wall side) to +Y; drehung_z_grad turns
counter-clockwise seen from above (Blender), so 0 = back north, 90 = back west, 180 = back south, 270 = back east.
The camera looks north: a piece against a north wall shows its front, against a west or east wall its side.
Collision stays with the floor plan; everything that stands in the way stands on an element with blockiert=true, and
on free ground lie only decals and tufts at the feet of walls.
"""
from __future__ import annotations

import hashlib
import json
import math
import sys
from pathlib import Path
from random import Random

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

BASE = Path(__file__).resolve().parents[1]
PLAN = json.loads((BASE / 'grundriss' / 'grundriss.json').read_text(encoding='utf-8-sig'))
HALF = PLAN['groesse'][0] / 2   # 42.667 m: the level is a square around the origin
RNG = Random(4)
TEILE: list[dict] = []


# ------------------------------------------------------------------ pieces of the kit
def footprint(name: str) -> tuple[float, float, float, float]:
    """Footprint of a piece on the ground (x0, y0, x1, y1 in its own metres): the box of what stands below 0.6 m, so
    that a crown or an arm does not move the piece off its element."""
    pts = []
    for line in (BASE / 'bausatz' / name / f'{name}.obj').read_text(encoding='utf-8').splitlines():
        if line.startswith('v '):
            x, y, z = map(float, line.split()[1:4])
            pts.append((x, y, z))
    low = [p for p in pts if p[2] < .6] or pts
    return min(p[0] for p in low), min(p[1] for p in low), max(p[0] for p in low), max(p[1] for p in low)


def rot(x: float, y: float, deg: float) -> tuple[float, float]:
    c, s = math.cos(math.radians(deg)), math.sin(math.radians(deg))
    return x * c - y * s, x * s + y * c


def put(teil: str, x: float, y: float, z: float = 0.0, r: float = 0.0, sc=(1, 1, 1), rolle: str = 'struktur', gid: str | None = None):
    e = {'teil': teil, 'position_m': [round(x, 4), round(y, 4), round(z, 4)], 'drehung_z_grad': round(r % 360, 3),
         'skalierung': [round(sc[0], 5), round(sc[1], 5), round(sc[2], 5)], 'rolle': rolle}
    if gid:
        e['grundriss_id'] = gid
    TEILE.append(e)


def at_centre(teil: str, cx: float, cy: float, r: float, rolle: str = 'struktur', gid: str | None = None, sc=(1, 1, 1)):
    """A piece turned by r with the middle of its footprint on (cx, cy)."""
    x0, y0, x1, y1 = footprint(teil)
    ox, oy = rot((x0 + x1) / 2 * sc[0], (y0 + y1) / 2 * sc[1], r)
    put(teil, cx - ox, cy - oy, 0, r, sc, rolle, gid)


# ------------------------------------------------------------------ walls
WALL = {'mauer': ((4, 2, 1), 3.4), 'bruestung': ((4, 2, 1), 1.1), 'wehrmauer': ((4,), 1.45), 'ringmauer': ((4,), 6.3)}


def modules(length: float, sizes: tuple[int, ...]) -> list[int]:
    if sizes == (4,):
        return [4] * max(1, round(length / 4))
    out = [4] * int(length // 4)
    rest = length - 4 * len(out)
    if rest >= 1.5:
        out.append(2)
        rest -= 2
    if rest >= .5:
        out.append(1)
    return out or [1]


def run(gid: str, x0: float, y0: float, x1: float, y1: float, kind: str, height: float | None = None, r: float | None = None, rolle='struktur'):
    """A wall from (x0, y0) to (x1, y1) of modules of the kit, stretched along their length to fill it exactly and in
    height to the wall of the floor plan. r: rotation (default: along the run; +180 turns the field side round)."""
    sizes, base_h = WALL[kind]
    length = math.hypot(x1 - x0, y1 - y0)
    mods = modules(length, sizes)
    k = length / sum(mods)
    ang = math.degrees(math.atan2(y1 - y0, x1 - x0)) if r is None else r
    ux, uy = (x1 - x0) / length, (y1 - y0) / length
    sz = (height or base_h) / base_h
    s = 0.0
    for m in mods:
        c = s + m * k / 2
        name = f'{kind}_{m}m' if len(sizes) > 1 else kind
        put(name, x0 + ux * c, y0 + uy * c, 0, ang, (k, 1, sz), rolle, gid)
        s += m * k


def post(x: float, y: float, h: float, w: float = 1.0, gid: str | None = None):
    """A pier of dressed stone of height h and width w (the kit's pier is 1.44 m wide and 3.62 m high)."""
    put('pfeiler', x, y, 0, 0, (w / 1.44, w / 1.44, h / 3.62), 'struktur', gid)


def element(eid: str) -> dict:
    return next(e for e in PLAN['elemente'] if e['id'] == eid)


def box_run(eid: str, kind: str, along: str, r: float | None = None, rolle='struktur'):
    """A wall along a box element of the floor plan, at its middle line and its height."""
    e = element(eid)
    (cx, cy), (w, d) = e['mitte'], e['masse']
    if along == 'x':
        run(eid, cx - w / 2, cy, cx + w / 2, cy, kind, e['hoehe'], r, rolle)
    else:
        run(eid, cx, cy - d / 2, cx, cy + d / 2, kind, e['hoehe'], r, rolle)


# ------------------------------------------------------------------ the castle
def rim():
    """The rim: the rock of the mountain in the north, the high ring wall in the west and at the store, the parapet of
    the wall walk over the valley in the east and south with the outer gate, the cliffs and the sea of mist below."""
    for i, x in enumerate(np.arange(-40.5, 41, 9.0)):
        put(f'fels_nord_{1 + i % 2}', float(x) + RNG.uniform(-.6, .6), 41.4 + RNG.uniform(-.2, .3), 0, RNG.uniform(-4, 4),
            (RNG.uniform(.92, 1.08), 1, RNG.uniform(.94, 1.08)), 'struktur', 'rand_nord')
    run('rand_west', -40.0, -40.2, -40.0, 41.0, 'ringmauer', r=90)          # field side (+Y of the piece) to the west
    post(-40.0, -39.6, 6.3, 2.1, 'rand_west')
    run('rand_ost_lager', 40.0, 24.0, 40.0, 41.0, 'ringmauer', r=270)        # field side to the east
    post(40.0, 24.0, 6.3, 2.1, 'rand_ost_lager')
    run('rand_ost', 39.58, -40.16, 39.58, 24.0, 'wehrmauer', r=90)
    run('rand_sued', -41.0, -39.58, -4.2, -39.58, 'wehrmauer')
    run('rand_sued', 4.2, -39.58, 40.16, -39.58, 'wehrmauer')
    put('aussentor', 0, -39.58, 0, 0, (1, 1, 1), 'struktur', 'rand_sued')
    # cliffs under the south and east rim, their face to the valley, in three steps down into the mist (a single row
    # read as stacked blocks before the wall)
    for k, (off, z) in enumerate(((0, -.1), (3.0, -5.0), (6.0, -10.0))):
        for x in np.arange(-52 - k * 2.8, 53, 8.5):
            put('klippe', float(x) + RNG.uniform(-.8, .8), -40.5 - off + RNG.uniform(-.4, .4), z, 180 + RNG.uniform(-6, 6),
                (RNG.uniform(.95, 1.15), 1, RNG.uniform(.9, 1.1)), 'kulisse', 'abgrund_sued')
        for y in np.arange(-52 - k * 2.8, 25 - off, 8.5):
            put('klippe', 40.5 + off + RNG.uniform(-.4, .4), float(y) + RNG.uniform(-.8, .8), z, 270 + RNG.uniform(-6, 6),
                (RNG.uniform(.95, 1.15), 1, RNG.uniform(.9, 1.1)), 'kulisse', 'abgrund_ost')
    put('nebelmeer', 0, -72, -9.0, 0, (1, 1, 1), 'kulisse', 'abgrund_sued')
    put('nebelmeer', 72, 0, -9.3, 90, (1, 1, 1), 'kulisse', 'abgrund_ost')
    for y in (-27.0, -12.0, 3.0, 18.0):         # lantern posts of the wall walk, the lantern to the west over the walk
        put('laternenpfahl', 38.5, y, 0, 270, (1, 1, 1), 'struktur', f'wehrgang_laterne_{(-27, -12, 3, 18).index(int(y)) + 1}')


def upper_court():
    """The boss place before the keep: low south wall with the posts of the south gate, high walls west and east, the
    stubs beside the north gates, four gate frames, the keep with its fire bowls, banners on the walls."""
    box_run('boss_sued_w', 'bruestung', 'x')
    box_run('boss_sued_o', 'bruestung', 'x')
    put('torpfosten_sued', 0, 10, 0, 0, (1, 1, 1), 'struktur', 'tor_s')
    for side in ('west', 'ost'):
        box_run(f'boss_{side}_s', 'mauer', 'y', r=90)
        box_run(f'boss_{side}_n', 'mauer', 'y', r=90)
        box_run(f'boss_nord_{side}_aussen', 'mauer', 'x')
        box_run(f'boss_nord_{side}_innen', 'mauer', 'x')
    put('torrahmen', -17, 21, 0, 90, (1, 1, 1), 'ueberhang', 'tor_w')     # the front (brass sign) to the court
    put('torrahmen', 17, 21, 0, 270, (1, 1, 1), 'ueberhang', 'tor_o')
    put('torrahmen', -12, 32, 0, 0, (1, 1, 1), 'ueberhang', 'tor_nw')
    put('torrahmen', 12, 32, 0, 0, (1, 1, 1), 'ueberhang', 'tor_no')
    # piers where the high side walls meet the low south wall, inside the corner of both (the north corners stand in
    # the piers of the gate frames)
    for x, gid in ((-16.85, 'boss_west_s'), (16.85, 'boss_ost_s')):
        post(x, 10.15, 3.62, 1.0, gid)
    # the keep stands a metre behind the front of its element: the steps of its door end where the element begins
    put('bergfried', 0, 36.25, 0, 0, (1, 1, 1), 'struktur', 'boss_schaustueck')
    for x, gid in ((-4.6, 'feuerschale_bergfried_w'), (4.6, 'feuerschale_bergfried_o')):
        put('feuerschale_hof', x, 29.6, 0, 0, (1, 1, 1), 'struktur', gid)
    for y in (14.0, 28.0):
        put('wandbanner', -16.42, y, 1.0, 90, (1, 1, 1), 'wanddekor', 'boss_west_s' if y < 21 else 'boss_west_n')
        put('wandbanner', 16.42, y, 1.0, 270, (1, 1, 1), 'wanddekor', 'boss_ost_s' if y < 21 else 'boss_ost_n')


def low_wall(eids: list[str], door_xs: list[float]):
    """The low south wall of a room: its pieces of breastwall and a low post at each end that borders a door."""
    for eid in eids:
        box_run(eid, 'bruestung', 'x')
        e = element(eid)
        x0, x1 = e['mitte'][0] - e['masse'][0] / 2, e['mitte'][0] + e['masse'][0] / 2
        ends = [x for x in (x0, x1) if any(abs(abs(x - d) - 2) < .01 for d in door_xs)]
        if x1 - x0 < 2.2 and ends:
            post((x0 + x1) / 2, e['mitte'][1], 1.5, min(1.0, x1 - x0), eid)
            continue
        for x in ends:
            post(x + (.5 if x == x0 else -.5), e['mitte'][1], 1.5, 1.0, eid)


def rooms():
    """Rooms without a roof (user 08.12.2026): high side and back walls with arched doors, low south walls, lanterns,
    banners; the gatehouse between its towers."""
    # sleeping hall (north-west)
    box_run('schlafsaal_ost_1', 'mauer', 'y', r=90)
    box_run('schlafsaal_ost_2', 'mauer', 'y', r=90)
    put('d5_tuerbogen', -22, 32, 0, 90, (1, 1, 1), 'struktur', 'schlafsaal_ost_tuer_1')
    low_wall(['schlafsaal_sued_1', 'schlafsaal_sued_2', 'schlafsaal_sued_3'], [-33, -26])
    run('rand_nord', -39, 39.56, -22, 39.56, 'mauer')
    post(-22, 24, 3.62, 1.44, 'schlafsaal_ost_1')
    post(-22, 39.3, 3.62, 1.44, 'schlafsaal_ost_2')
    put('wandlaterne', -35.5, 39.0, 0, 0, (1, 1, 1), 'wanddekor', 'rand_nord')
    put('wandlaterne', -22.47, 27.0, 0, 270, (1, 1, 1), 'wanddekor', 'schlafsaal_ost_1')
    put('wandlaterne', -38.97, 32.0, 0, 90, (1, 1, 1), 'wanddekor', 'rand_west')       # between the bunks
    put('wandbanner', -27.5, 39.0, 1.0, 0, (1, 1, 1), 'wanddekor', 'rand_nord')
    # guard room (west)
    box_run('wachstube_nord', 'mauer', 'x', rolle='ueberhang')     # fades: it stands before the west court and the hero
    box_run('wachstube_ost_1', 'mauer', 'y', r=90)
    box_run('wachstube_ost_2', 'mauer', 'y', r=90)
    put('d5_tuerbogen', -24, -1, 0, 90, (1, 1, 3.2 / 3.4), 'struktur', 'wachstube_ost_tuer_1')
    low_wall(['wachstube_sued_1', 'wachstube_sued_2', 'wachstube_sued_3'], [-33, -27.5])
    post(-24, -8, 3.4, 1.44, 'wachstube_ost_1')
    post(-24, 6, 3.4, 1.44, 'wachstube_nord')
    put('wandlaterne', -31.5, 5.44, -.2, 0, (1, 1, 1), 'wanddekor', 'wachstube_nord')
    put('wandlaterne', -24.56, 3.3, -.2, 270, (1, 1, 1), 'wanddekor', 'wachstube_ost_2')
    put('wandlaterne', -38.97, -2.0, 0, 90, (1, 1, 1), 'wanddekor', 'rand_west')
    put('wandbanner', -37.4, 5.44, .8, 0, (1, 1, 1), 'wanddekor', 'wachstube_nord')
    # store (north-east)
    box_run('lager_west_1', 'mauer', 'y', r=90)
    box_run('lager_west_2', 'mauer', 'y', r=90)
    put('d5_tuerbogen', 22, 32, 0, 270, (1, 1, 1), 'struktur', 'lager_west_tuer_1')
    low_wall(['lager_sued_1', 'lager_sued_2', 'lager_sued_3'], [27, 35])
    run('rand_nord', 22, 39.56, 39, 39.56, 'mauer')
    post(22, 24, 3.62, 1.44, 'lager_west_1')
    post(22, 39.3, 3.62, 1.44, 'lager_west_2')
    put('wandlaterne', 28.3, 39.0, 0, 0, (1, 1, 1), 'wanddekor', 'rand_nord')
    put('wandlaterne', 22.47, 27.6, 0, 90, (1, 1, 1), 'wanddekor', 'lager_west_1')
    put('wandlaterne', 38.97, 34.0, 0, 270, (1, 1, 1), 'wanddekor', 'rand_ost_lager')
    put('wandbanner', 36.8, 39.0, 1.0, 0, (1, 1, 1), 'wanddekor', 'rand_nord')
    # gatehouse: two walls of 4.2 m, the towers at their north ends, four lanterns for the start
    box_run('torhaus_w', 'mauer', 'y', r=90)
    box_run('torhaus_o', 'mauer', 'y', r=90)
    for x, gid in ((-7, 'torhaus_turm_w'), (7, 'torhaus_turm_o')):
        put('turm', x, -28, 0, 0, (1, 1, 1), 'ueberhang', gid)      # fades, so nothing hides behind it at the start
    for y in (-31.2, -37.0):
        put('wandlaterne', -6.44, y, .6, 90, (1, 1, 1), 'wanddekor', 'torhaus_w')
        put('wandlaterne', 6.44, y, .6, 270, (1, 1, 1), 'wanddekor', 'torhaus_o')
    put('wandbanner', -6.44, -34.0, 1.6, 90, (1, 1, 1), 'wanddekor', 'torhaus_w')
    put('wandbanner', 6.44, -34.0, 1.6, 270, (1, 1, 1), 'wanddekor', 'torhaus_o')


# rotation of each furnishing (the plan's own is a hint): its back to the nearest wall, free pieces as the plan has them
# or to the camera
TURN = {'schlafsaal_kamin': 0, 'schlafsaal_regal': 0, 'schlafsaal_bett_1': 90, 'schlafsaal_bett_2': 90, 'schlafsaal_tisch': 0,
        'schlafsaal_pult': 270, 'wachstube_waffenbank': 0, 'wachstube_ruestung': 0, 'wachstube_bogen': 90, 'wachstube_speere': 90,
        'wachstube_spieltisch': 0, 'feuerschale_westhof': 0, 'westhof_puppe': 90, 'westhof_birken': 0, 'torhaus_winde': 0,
        'torhaus_speere': 90, 'versorgung_karren': 15, 'versorgung_holz': 90, 'versorgung_treppe': 90, 'versorgung_nische': 90,
        'versorgung_seile': 0, 'versorgung_traenke': 0, 'versorgung_regen': 270, 'burghof_brunnen': 0, 'feuerschale_burghof': 0,
        'burghof_birken_w': 0, 'burghof_birken_o': 180, 'burghof_gestell': 0, 'lager_treppe': 0, 'lager_nische': 0,
        'lager_seile': 270, 'lager_holz': 90, 'osthof_puppe': 0, 'osthof_bogen': 90, 'osthof_birken': 0, 'osthof_karren': 200,
        'suedterrasse_birken': 90, 'suedterrasse_traenke': 90}


def furnishing():
    for a in PLAN['ausstattung']:
        # the birches and the well (it stands before a site of the run) fade around the hero
        rolle = 'krone' if a['teil'] in ('a1_windbirken', 'a3_ziehbrunnen') else 'struktur'
        at_centre(a['teil'], a['mitte'][0], a['mitte'][1], TURN[a['id']], rolle, a['id'])


# ------------------------------------------------------------------ what lies on the ground
def free_ground():
    """Mask of the walkable ground (12 cells a metre) without the blocking elements: decals only lie there."""
    n = 1024
    m = np.zeros((n, n), bool)
    b = PLAN['begehbar']['rechteck']
    m[row(b[3]):row(b[1]), col(b[0]):col(b[2])] = True
    yy, xx = np.mgrid[0:n, 0:n]
    for e in PLAN['elemente']:
        if not e['blockiert']:
            continue
        cx, cy = e['mitte']
        if e['form'] == 'box':
            w, d = e['masse']
            m[row(cy + d / 2 + .3):row(cy - d / 2 - .3), col(cx - w / 2 - .3):col(cx + w / 2 + .3)] = False
        else:
            m[(xx + .5 - (cx + HALF) * 12) ** 2 + (yy + .5 - (HALF - cy) * 12) ** 2 < ((e['radius'] + .4) * 12) ** 2] = False
    return m


def col(x: float) -> int:
    """Column of the maps (1024 over the level, growing east) for an x."""
    return min(1024, max(0, int(round((x + HALF) * 12))))


def row(y: float) -> int:
    """Row of the maps (growing south) for a y."""
    return min(1024, max(0, int(round((HALF - y) * 12))))


def cell(x: float, y: float) -> tuple[int, int]:
    return int((x + HALF) * 12), int((HALF - y) * 12)


def scatter(free, teil: str, n: int, area, near=None, s=(.8, 1.25), rolle='flachdekor', gid=None, tries=400):
    """n pieces at random places of an area [x0, y0, x1, y1] on free ground (near: only within that many metres of a
    blocked cell, for tufts at the feet of walls)."""
    edge = None
    if near is not None:
        edge = ndimage.distance_transform_edt(free) / 12.0
    placed = 0
    for _ in range(tries):
        if placed >= n:
            break
        x, y = RNG.uniform(area[0], area[2]), RNG.uniform(area[1], area[3])
        c, r = cell(x, y)
        if not (0 <= c < 1024 and 0 <= r < 1024) or not free[r, c]:
            continue
        if edge is not None and not (.15 < edge[r, c] < near):
            continue
        k = RNG.uniform(*s)
        put(teil, x, y, 0, RNG.uniform(0, 360), (k, k, k if teil == 'grasbueschel' else 1), rolle, gid)
        placed += 1


def dressing():
    free = free_ground()
    # tufts at the feet of the rock, the ring wall, the parapets and the court walls
    for area, n in (([-21, 36, -8, 39], 5), ([8, 36, 21, 39], 5), ([-39, 7, -31, 23], 4), ([-39, -38, -30, -9], 5),
                    ([36, -38, 39, 22], 7), ([-38, -39, -9, -36], 4), ([9, -39, 36, -36], 5), ([-23, 7, -17.6, 23], 3),
                    ([17.6, -7, 23, 23], 3), ([-16, 10.6, 16, 13], 3)):
        scatter(free, 'grasbueschel', n, area, near=.9, s=(.8, 1.2))
    # moss near walls, cracks and grit in the courts, straw in the store and by the drying rack, leaves under the
    # birches, soot round the fires
    for teil, n, area in (('decal_moos', 6, [-39, -39, -9, 23]), ('decal_moos', 6, [9, -39, 39, 23]), ('decal_moos', 3, [-21, 33, 21, 39]),
                          ('decal_risse', 6, [-16, 11, 16, 30]), ('decal_risse', 5, [-14, -24, 14, 8]), ('decal_risse', 2, [-6, -38, 6, -29]),
                          ('decal_splitt', 4, [-34, -32, -16, -14]), ('decal_splitt', 2, [20, -24, 28, -16]),
                          ('decal_stroh', 4, [23, 25, 38, 36]), ('decal_stroh', 2, [-38, 25, -34, 37]), ('decal_stroh', 2, [9, -27, 15, -21])):
        scatter(free, teil, n, area)
    for a in PLAN['ausstattung']:
        x, y = a['mitte']
        if a['teil'] == 'a1_windbirken':
            scatter(free, 'decal_laub', 2, [x - 3.2, y - 3.2, x + 3.2, y + 3.2], s=(.9, 1.3))
        if a['teil'] in ('a5_feuerkorb', 'c5_kamin'):
            scatter(free, 'decal_russ', 1, [x - 2.4, y - 2.6, x + 2.4, y + 2.4] if a['teil'] == 'a5_feuerkorb' else [x - 1.2, y - 2.4, x + 1.2, y - 1.4], s=(.9, 1.2))
    for x in (-4.6, 4.6):        # soot under the fire bowls before the keep, its middle hidden by the bowl
        put('decal_russ', x + RNG.uniform(-.15, .15), 29.6 + RNG.uniform(-.15, .15), 0, RNG.uniform(0, 360), (.75, .75, 1), 'flachdekor', 'feuerschale_bergfried_w' if x < 0 else 'feuerschale_bergfried_o')


# ------------------------------------------------------------------ ground maps
def ground_maps() -> tuple[Image.Image, Image.Image]:
    """Cover of the four ground layers over the base of slate slabs: cobbles on the ways and in the gatehouse (red),
    the great blocks of the upper court (green), the tiles of the rooms (blue), turf (second map, red) at the feet of
    rock and walls, in the corners of the courts and under the birches, never on ways, rooms and the court."""
    n = 1024
    yy, xx = np.mgrid[0:n, 0:n]
    X, Y = (xx + .5) / 12 - HALF, HALF - (yy + .5) / 12
    rng = np.random.default_rng(8)

    def noise(scale: float) -> np.ndarray:
        g = rng.random((int(n / scale) + 2, int(n / scale) + 2))
        return ndimage.zoom(g, scale, order=3)[:n, :n]

    wob = noise(24) * .6 + noise(8) * .4 - .5       # wobble of soft edges, about +-0.3
    ways = np.zeros((n, n))
    for w in PLAN['wege']:
        pts = w['punkte']
        for (ax, ay), (bx, by) in zip(pts, pts[1:]):
            dx, dy = bx - ax, by - ay
            t = np.clip(((X - ax) * dx + (Y - ay) * dy) / (dx * dx + dy * dy), 0, 1)
            d = np.hypot(X - (ax + t * dx), Y - (ay + t * dy))
            ways = np.maximum(ways, np.clip((w['breite'] / 2 + .5 + wob * 1.6 - d) / .4, 0, 1))
    rooms = np.zeros((n, n))
    gate = np.zeros((n, n))
    for r in PLAN['raeume']:
        x0, y0, x1, y1 = r['rechteck']
        inside = (X > x0 - .5) & (X < x1 + .5) & (Y > y0 - .5) & (Y < y1 + .5)
        (gate if r['id'] == 'raum_torhaus' else rooms)[inside] = 1
    b = PLAN['bossarena']['rechteck']
    court = ((X > b[0] - .5) & (X < b[2] + .5) & (Y > b[1] - .5) & (Y < b[3] + .5)).astype(float)
    red = np.clip(np.maximum(ways, gate) - court - rooms, 0, 1)
    # turf: near the rim and the walls of the courts, patches of noise elsewhere, under the birches
    free = free_ground()
    edge = ndimage.distance_transform_edt(free) / 12.0
    turf = np.clip((1.3 + wob * 2.4 - edge) / 1.0, 0, 1) * (noise(40) > .45)
    turf = np.maximum(turf, np.clip((noise(30) - .8) * 6, 0, 1))
    for a in PLAN['ausstattung']:
        if a['teil'] == 'a1_windbirken':
            ax, ay = a['mitte']
            turf = np.maximum(turf, np.clip((3.0 + wob * 2 - np.hypot(X - ax, Y - ay)) / 1.0, 0, 1))
    # beyond the ring wall and the rock the mountain goes on as turf (no abyss there)
    outside = (X < -39) | (Y > 39) | ((X > 39) & (Y > 24))
    turf = np.where(outside, 1.0, np.clip(turf - red * 1.5 - court * 2 - rooms * 2 - gate * 2, 0, 1))
    m1 = np.dstack([red, court, rooms]) * 255
    m2 = np.dstack([turf, np.zeros_like(turf), np.zeros_like(turf)]) * 255
    return Image.fromarray(m1.round().astype(np.uint8), 'RGB'), Image.fromarray(m2.round().astype(np.uint8), 'RGB')


# ------------------------------------------------------------------ output
def preview(path: Path):
    """Footprints of the placed pieces over the top view of the floor plan."""
    im = Image.open(BASE / 'grundriss' / 'draufsicht.png').convert('RGB')
    s = im.size[0] / (2 * HALF)
    d = ImageDraw.Draw(im)
    cols = {'struktur': (200, 60, 40), 'krone': (40, 160, 60), 'ueberhang': (230, 160, 30), 'wanddekor': (60, 90, 220),
            'flachdekor': (150, 120, 200), 'kulisse': (120, 120, 120)}
    cache: dict[str, tuple] = {}
    for t in TEILE:
        fp = cache.setdefault(t['teil'], footprint(t['teil']))
        sc, r, (x, y, _) = t['skalierung'], t['drehung_z_grad'], t['position_m']
        pts = [rot(a * sc[0], b * sc[1], r) for a, b in ((fp[0], fp[1]), (fp[2], fp[1]), (fp[2], fp[3]), (fp[0], fp[3]))]
        d.polygon([((x + a + HALF) * s, (HALF - y - b) * s) for a, b in pts], outline=cols.get(t['rolle'], (0, 0, 0)))
        bx, by = rot(0, .5, r)                       # a tick to the back of each piece
        d.line([((x + HALF) * s, (HALF - y) * s), ((x + bx + HALF) * s, (HALF - y - by) * s)], fill=(0, 0, 0))
    im.save(path)


def blocked(x: float, y: float) -> bool:
    """Whether a point lies outside the walkable ground or on an element of the plan that blocks."""
    b = PLAN['begehbar']['rechteck']
    if not (b[0] < x < b[2] and b[1] < y < b[3]):
        return True
    for e in PLAN['elemente']:
        if e['blockiert'] and (abs(x - e['mitte'][0]) < e['masse'][0] / 2 and abs(y - e['mitte'][1]) < e['masse'][1] / 2 if e['form'] == 'box'
                               else math.hypot(x - e['mitte'][0], y - e['mitte'][1]) < e['radius']):
            return True
    return False


def main():
    argv = sys.argv[1:]
    rim()
    upper_court()
    rooms()
    furnishing()
    dressing()
    # what can hide a figure stands on blocked ground (the frames of doors and gates stand in their openings)
    loose = [t for t in TEILE if t['rolle'] in ('struktur', 'krone') and not any(k in t['teil'] for k in ('tuerbogen', 'torpfosten'))
             and not blocked(*t['position_m'][:2])]
    if loose:
        print('FAIL AUSGESTALTUNG: auf freiem Boden ' + ', '.join(f"{t['teil']} {t['position_m'][:2]}" for t in loose))
        sys.exit(1)
    raw = (BASE / 'grundriss' / 'grundriss.json').read_bytes().replace(b'\r\n', b'\n')
    gates = {'tor_s': ('fallgitter_sued', 0), 'tor_w': ('fallgitter', 90), 'tor_o': ('fallgitter', 90), 'tor_nw': ('fallgitter', 0), 'tor_no': ('fallgitter', 0)}
    plan = {
        'version': 1, 'level': 'nebelgrat', 'einheit': 'm', 'achsen': PLAN['achsen'], 'grundriss': 'grundriss/grundriss.json',
        'grundriss_sha256': hashlib.sha256(raw).hexdigest(), 'modellbasis': 'bausatz', 'start': PLAN['start'],
        'bossarena': PLAN['bossarena'], 'tore': PLAN['tore'],
        'torverschluesse': [{'tor_id': t['id'], 'teil': gates[t['id']][0], 'position_m': [t['mitte'][0], t['mitte'][1], 0],
                             'drehung_z_grad': gates[t['id']][1], 'skalierung': [1, 1, 1]} for t in PLAN['tore']],
        'spawnzonen': PLAN['spawnzonen'], 'bodenkarten': ['bodenkarte.png', 'bodenkarte_2.png'],
        'bodenoeffnungen': [{'rechteck': [round(v, 3) for v in r], 'grundriss_id': gid} for r, gid in zip(PLAN['abgrund'], ('abgrund_ost', 'abgrund_sued'))],
        'fundort_teile': {'ruine': 'fundort_ruine', 'altar': 'fundort_altar', 'quelle': 'fundort_quelle', 'schrein': 'fundort_schrein', 'lager': 'fundort_lager'},
        'teile': TEILE,
    }
    (BASE / 'platzierung.json').write_text(json.dumps(plan, ensure_ascii=False, indent=1) + '\n', encoding='utf-8', newline='\n')
    m1, m2 = ground_maps()
    m1.save(BASE / 'bodenkarte.png', optimize=True)
    m2.save(BASE / 'bodenkarte_2.png', optimize=True)
    roles: dict[str, int] = {}
    for t in TEILE:
        roles[t['rolle']] = roles.get(t['rolle'], 0) + 1
    print(f'PASS AUSGESTALTUNG {len(TEILE)} Plaetze ' + ', '.join(f'{k} {v}' for k, v in sorted(roles.items())))
    if '--vorschau' in argv:
        preview(Path(argv[argv.index('--vorschau') + 1]))


if __name__ == '__main__':
    main()
