"""Kit of the desert level "Die Pyramide über der goldenen Stadt" in Blender 5.3 (Claude, 24.12.2026).

The level hangs over an abyss: squares and bridges of a golden city, floating blocks with turquoise signs, the tip of
an upside down pyramid above the main square, the same city again far below. Materials: materialien_goldstadt.py.
The workbench is the one of the castle (nebelgrat/quellen/build_bausatz_nebelgrat.py: blocks, cylinders, cards,
light markers, finish); only the list of materials is this world's.

  blender -b --factory-startup -P FirstGame_ArtPack/world3d/goldstadt/quellen/build_bausatz_goldstadt.py -- [--only NAME ...]

Writes bausatz/<piece>/<piece>.obj, .mtl and .json (origin: the piece's own foot at its modelled (0, 0); axes: Z up,
-Y south, +X east). Light markers: licht_feuer (fire bowls), licht_laterne (windows, lamps), licht_pflanze (the
turquoise of the signs: the game knows this light as the glowing plant, the colour fits).
"""
import importlib.util
import math
import sys
from pathlib import Path
from random import Random

from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
SPEC = importlib.util.spec_from_file_location('werkbank_burg', ROOT.parent / 'nebelgrat/quellen/build_bausatz_nebelgrat.py')
w = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(w)
w.ROOT = ROOT
w.kit.BASE = ROOT
(ROOT / 'bausatz').mkdir(exist_ok=True)
kit, box, span, cyl, rod, card, blob, mesh, quad_uv, light, finish, disc, ring_wall = (
    w.kit, w.box, w.span, w.cyl, w.rod, w.card, w.blob, w.mesh, w.quad_uv, w.light, w.finish, w.disc, w.ring_wall)

WALL, QUADER, ROCK, GOLD, PLASTER, ROOF, BRONZE = 'sandstein_mauer', 'sandstein_quader', 'sandstein_fels', 'gold', 'putz', 'dach', 'bronze'
SIGN, WINDOW, WOOD, RED, BLUE, CLAY, SAND = 'zeichen', 'fenster', 'holz_dunkel', 'tuch_rot', 'tuch_blau', 'keramik', 'boden_sand'
PAVE, SLAB, STARS, FALL, STREAM, DEEP = 'boden_pflaster', 'boden_block', 'boden_decke', 'sandfall', 'sandstrom', 'tiefe'
DRIFT, CRACK, SIGN_FLOOR = 'decal_sand', 'decal_riss', 'decal_zeichen'
FAR_WALL, FAR_ROOF, FAR_STREET, FAR_WATER = 'haus_tief', 'dach_tief', 'gasse_tief', 'kanal_tief'     # the city in the depth
GLASS, MOSAIC_SUN, MOSAIC_NIGHT, FROND, TRUNK = 'decal_glas', 'decal_mosaik_sonne', 'decal_mosaik_nacht', 'palmblatt', 'palmrinde'
POOL, LILY = 'wasser_becken', 'seerose'
GLOW = {SIGN, WINDOW, STREAM, DEEP, SIGN_FLOOR, FAR_WALL, FAR_ROOF, FAR_STREET, FAR_WATER, POOL}
CUT = {FALL, STREAM, DRIFT, CRACK, SIGN_FLOOR, GLASS, MOSAIC_SUN, MOSAIC_NIGHT, FROND, LILY}
ALL = [WALL, QUADER, ROCK, GOLD, PLASTER, ROOF, BRONZE, SIGN, WINDOW, WOOD, RED, BLUE, CLAY, SAND, PAVE, SLAB, STARS, FALL, STREAM, DEEP, DRIFT, CRACK,
       SIGN_FLOOR, FAR_WALL, FAR_ROOF, FAR_STREET, FAR_WATER, GLASS, MOSAIC_SUN, MOSAIC_NIGHT, FROND, TRUNK, POOL, LILY]
RNG = Random(241224)


def materials():
    for name in ALL:
        m = kit.material(name, (.5, .5, .5), image=Path('materialien') / name / f'{name}_farbe.png', emission=1.0 if name in GLOW else 0)
        if name in CUT:
            tree = m.node_tree
            tex = next(n for n in tree.nodes if n.type == 'TEX_IMAGE' and n.image.filepath.endswith('_farbe.png'))
            tree.links.new(tex.outputs['Alpha'], tree.nodes['Principled BSDF'].inputs['Alpha'])


def start():
    kit.start_part()


def sign(name, pts, cell):
    """A carved sign: one of the sixteen of the sheet on a quad (points counter clockwise from its lower left)."""
    u, v = (cell % 4) / 4, (cell // 4 % 4) / 4
    return card(name, pts, SIGN, ((u, v), (u + .25, v), (u + .25, v + .25), (u, v + .25)))


def sign_top(x, y, z, s, cell, name='Zeichen'):
    """A sign that lies on the floor: the carving alone, the floor shows through (decal_zeichen)."""
    u, v = (cell % 4) / 4, (cell // 4 % 4) / 4
    return card(name, [(x - s, y - s, z), (x + s, y - s, z), (x + s, y + s, z), (x - s, y + s, z)], SIGN_FLOOR,
                ((u, v), (u + .25, v), (u + .25, v + .25), (u, v + .25)))


def window(x, y, z, wide, high, face):
    """A lit window on a wall face: face 's' looks south (-Y), 'n' north, 'w' west, 'e' east."""
    a, h = wide / 2, high
    pts = {'s': [(x - a, y, z), (x + a, y, z), (x + a, y, z + h), (x - a, y, z + h)],
           'n': [(x + a, y, z), (x - a, y, z), (x - a, y, z + h), (x + a, y, z + h)],
           'w': [(x, y + a, z), (x, y - a, z), (x, y - a, z + h), (x, y + a, z + h)],
           'e': [(x, y - a, z), (x, y + a, z), (x, y + a, z + h), (x, y - a, z + h)]}[face]
    return card('Fenster', pts, WINDOW)


def taper(name, x, y, z0, z1, a0, b0, a1, b1, mat, dx=0.0, dy=0.0):
    """A block whose top (half sizes a1, b1, shifted by dx, dy) differs from its foot (a0, b0)."""
    v = [(x + sx * a0, y + sy * b0, z0) for sy in (-1, 1) for sx in (-1, 1)] + [(x + dx + sx * a1, y + dy + sy * b1, z1) for sy in (-1, 1) for sx in (-1, 1)]
    f = [(0, 2, 3, 1), (4, 5, 7, 6), (0, 1, 5, 4), (2, 6, 7, 3), (0, 4, 6, 2), (1, 3, 7, 5)]
    return mesh(name, v, f, mat)


def upright_disc(name, x, y, z, r, thick, mat, n=20):
    """A disc that stands upright, its faces to the south and north (the sun of a gate)."""
    v = [(x + r * math.cos(k * math.tau / n), yy, z + r * math.sin(k * math.tau / n)) for yy in (y - thick / 2, y + thick / 2) for k in range(n)]
    f = [tuple(range(n)), tuple(reversed(range(n, 2 * n)))] + [(k, k + n, (k + 1) % n + n, (k + 1) % n) for k in range(n)]
    return mesh(name, v, f, mat)


def jar(x, y, z, s=1.0, lying=False):
    if lying:
        rod('Krug', (x - .28 * s, y, z + .2 * s), (x + .1 * s, y, z + .2 * s), .2 * s, CLAY, 8, r1=.16 * s)
        rod('Krughals', (x + .1 * s, y, z + .2 * s), (x + .3 * s, y, z + .2 * s), .16 * s, CLAY, 8, r1=.09 * s)
        return
    cyl('Krugfuss', x, y, z, z + .16 * s, .1 * s, CLAY, r1=.22 * s, n=8, top=False)
    cyl('Krugbauch', x, y, z + .16 * s, z + .46 * s, .22 * s, CLAY, r1=.18 * s, n=8, top=False)
    cyl('Krughals', x, y, z + .46 * s, z + .62 * s, .18 * s, CLAY, r1=.1 * s, n=8)


def dune(x, y, rx, ry, h, seed):
    """A heap of blown sand: a flattened blob cut at the floor."""
    ob = blob('Sandhaufen', (x, y, 0), 1.0, SAND, 2, (rx, ry, h))
    rng = Random(seed)
    for v in ob.data.vertices:
        v.co.z = max(0.0, v.co.z * (.85 + .3 * rng.random()))
    return ob


# ------------------------------------------------------------------ what one stands on, seen from below and beside
def blocks():
    """Bodies of the floating blocks: the walkable top is the floor of the level (z = 0), the body hangs below it and
    ends in broken stone. Sizes fit the squares of the floor plan; signs glow on the south and east face."""
    for size, deep in ((6, 3.4), (7, 4.0), (4, 2.6), (2, 1.4)):
        start()
        a = size / 2
        rng = Random(size * 7)
        span('Blockkoerper', -a, -a, -deep * .55, a, a, -.02, QUADER, wear=.12)
        taper('Blockbruch', 0, 0, -deep, -deep * .55, a * .62, a * .58, a * .96, a * .96, ROCK, dx=rng.uniform(-.2, .2))
        for i in range(4):
            x, y = rng.uniform(-a * .6, a * .6), rng.uniform(-a * .6, a * .6)
            taper('Zacken', x, y, -deep - rng.uniform(.5, 1.4), -deep + .1, .12, .12, rng.uniform(.5, .9), rng.uniform(.5, .9), ROCK)
        if size >= 4:
            s = min(1.1, deep * .28)
            sign('Zeichen', [(-s, -a - .02, -deep * .3 - s), (s, -a - .02, -deep * .3 - s), (s, -a - .02, -deep * .3 + s), (-s, -a - .02, -deep * .3 + s)], size)
            sign('Zeichen', [(a + .02, -s, -deep * .3 - s), (a + .02, s, -deep * .3 - s), (a + .02, s, -deep * .3 + s), (a + .02, -s, -deep * .3 + s)], size + 5)
            light('licht_pflanze', (0, -a - .6, -deep * .3))
        finish(f'block_{size}m', ground=False, block=False, limit=1500,
               note=f'Körper eines schwebenden Blocks, {size} x {size} m, hängt von 0 bis -{deep} m unter dem Boden; die Oberseite ist der Boden des Levels.')
    # the sign on top of a block: flat on the floor, it glows
    for k in range(4):
        start()
        sign_top(0, 0, .02, 1.25, k * 5 + 1)
        light('licht_pflanze', (0, 0, .5))
        finish(f'zeichen_{k + 1}', ground=False, block=False, note='Leuchtendes Zeichen auf dem Boden eines Blocks, 2,5 m, flach.')
    # small stones that float between two blocks as steps (they are looked at, the way itself is floor)
    start()
    rng = Random(5)
    for i in range(5):
        x, y, z = rng.uniform(-1.6, 1.6), rng.uniform(-1.2, 1.2), rng.uniform(-2.6, -.5)
        box('Trittstein', (x, y, z), (rng.uniform(.5, 1.0), rng.uniform(.5, .9), rng.uniform(.3, .5)), QUADER, wear=.05, rot=(rng.uniform(-10, 10), rng.uniform(-10, 10), rng.uniform(0, 90)))
    finish('schwebesteine', ground=False, block=False, note='Fünf kleine schwebende Steine unter und neben einem Weg (0,5 bis 2,6 m unter dem Boden).')


def cliffs():
    """What carries the squares of the city: a slab of masonry with lit windows whose underside is broken off, so the
    squares hang over the city in the depth and one looks on under them. In pieces of 8 m."""
    for k, seed in ((1, 31), (2, 32)):
        start()
        rng = Random(seed)
        span('Stadtmauer', -4, 0, -2.9, 4, 1.2, -.02, WALL)
        span('Mauerband', -4, -.12, -.62, 4, 1.25, -.4, GOLD)
        span('Mauerfuss', -4, -.2, -3.25, 4, 1.4, -2.9, QUADER)
        x = -4.0
        while x < 3.9:                                    # broken stone that hangs under it
            w = min(4 - x, rng.uniform(.7, 1.7))
            d = rng.uniform(.7, 2.9)
            taper('Abbruch', x + w / 2, .55, -3.2 - d, -3.2, w * rng.uniform(.05, .3), rng.uniform(.08, .3), w / 2, rng.uniform(.6, .85), ROCK,
                  dx=rng.uniform(-.15, .15))
            x += w
        for wx in ((-2.9, -.4, 2.4) if k == 1 else (-1.8, 1.3)):
            window(wx + rng.uniform(-.2, .2), -.03, -2.45, .8, 1.35, 's')
        finish(f'stadtwand_{k}', ground=False, block=False, limit=1200,
               note='Rand unter einem Platz der Stadt: 3 m Mauer mit Fenstern und Goldband, darunter abgebrochener Stein bis -6 m; 8 m breit, Schauseite -Y. Darunter sieht man die Stadt in der Tiefe.')
    start()
    rng = Random(41)
    for i in range(6):
        x = -4 + i * 1.6 + rng.uniform(-.2, .2)
        h = rng.uniform(20, 30)
        box('Felsplatte', (x, rng.uniform(.3, 1.5), rng.uniform(-.2, 0) - h / 2), (rng.uniform(1.8, 2.6), rng.uniform(1.6, 2.6), h), ROCK,
            rot=(rng.uniform(-7, 7), rng.uniform(-4, 4), rng.uniform(-10, 10)))
    finish('klippe', ground=False, block=False, limit=800, note='Klippe am aufgerissenen Rand der Wüste: Fels von 0 bis etwa -30 m, 8 m breit, Schauseite -Y.')


def bridges():
    """Bodies of the bridges (the deck is the floor of the level): an arch of masonry under 4 m of way, and the low
    golden railing that stands at its sides."""
    start()
    span('Brueckenplatte', -2.2, -2, -.5, 2.2, 2, -.02, QUADER)
    n = 8
    v, f = [], []
    for i in range(n + 1):
        a = math.pi * i / n
        y, z = -2 * math.cos(a), -.5 - 1.5 * (1 - math.sin(a))
        v += [(-2.0, y, z), (2.0, y, z)]
    for i in range(n):
        f.append((2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2))
    mesh('Bogen', v, f, WALL)
    for sx in (-1, 1):
        v2 = [(sx * 2.0, -2, -.5)] + [(sx * 2.0, -2 * math.cos(math.pi * i / n), -.5 - 1.5 * (1 - math.sin(math.pi * i / n))) for i in range(n + 1)] + [(sx * 2.0, 2, -.5)]
        mesh('Bogenwange', v2, [tuple(range(len(v2))) if sx > 0 else tuple(reversed(range(len(v2))))], WALL)
    finish('bruecke_4m', ground=False, block=False, note='Körper einer Brücke, 4 m lang (entlang Y), 4,4 m breit: Platte und Bogen unter dem Boden.')
    start()
    span('Gelaendersockel', -2, -.16, 0, 2, .16, .28, QUADER)
    for x in (-1.6, -.8, 0, .8, 1.6):
        cyl('Baluster', x, 0, .28, .74, .09, GOLD, r1=.06, n=6)
    span('Handlauf', -2, -.13, .74, 2, .13, .88, GOLD)
    finish('gelaender_4m', note='Goldenes Geländer, 4 m lang (entlang X), 0,9 m hoch.')
    start()
    span('Bruestung', -2, -.3, 0, 2, .3, .7, WALL)
    span('Abdeckung', -2, -.36, .7, 2, .36, .84, QUADER)
    finish('bruestung_4m', note='Niedrige Mauer am Rand eines Platzes, 4 m lang (entlang X), 0,85 m hoch.')


# ------------------------------------------------------------------ the city
def house(name, wx, wy, h, seed, dome=False, awning=None, note=''):
    """A house of the golden city: plastered walls, a flat roof with a parapet (the camera sees the roof first), lit
    windows on the south and on one side, a door, jars and cloth on the roof."""
    start()
    rng = Random(seed)
    a, b = wx / 2, wy / 2
    span('Sockel', -a - .08, -b - .08, 0, a + .08, b + .08, .4, QUADER)
    span('Hauswand', -a, -b, .4, a, b, h, PLASTER)
    span('Dachflaeche', -a + .25, -b + .25, h - .02, a - .25, b - .25, h + .04, ROOF)
    for x0, y0, x1, y1 in ((-a, -b, a, -b + .25), (-a, b - .25, a, b), (-a, -b, -a + .25, b), (a - .25, -b, a, b)):
        span('Attika', x0, y0, h, x1, y1, h + .45, PLASTER)
    span('Gesims', -a - .1, -b - .1, h - .18, a + .1, -b, h - .02, GOLD)
    box('Tuer', (rng.uniform(-a * .4, a * .4), -b - .02, 1.05), (.9, .08, 1.9), WOOD)
    for x in (-a * .55, a * .55):
        window(x, -b - .03, 1.5, .8, 1.15, 's')
    window(a + .03, 0, 1.5, .8, 1.15, 'e')
    light('licht_laterne', (0, -b - .7, 1.9))
    if dome:
        cyl('Kuppelring', 0, 0, h + .04, h + .4, min(a, b) * .62, PLASTER, n=14)
        ob = blob('Kuppel', (0, 0, h + .4), min(a, b) * .6, GOLD, 2, (1, 1, .8))
        for v in ob.data.vertices:
            v.co.z = max(h + .4, v.co.z)
    else:
        for i in range(rng.randint(1, 3)):
            jar(rng.uniform(-a + .7, a - .7), rng.uniform(-b + .7, b - .7), h + .04, rng.uniform(.8, 1.2))
        box('Dachluke', (a * .4, b * .3, h + .22), (.9, .9, .4), WOOD)
    if awning:
        y0 = -b
        v = [(-a * .8, y0, 2.5), (a * .8, y0, 2.5), (a * .8, y0 - 1.3, 2.05), (-a * .8, y0 - 1.3, 2.05)]
        card('Sonnensegel', v, awning)
        for x in (-a * .8, a * .8):
            rod('Segelstange', (x, y0 - 1.3, 0), (x, y0 - 1.3, 2.05), .04, WOOD, 5)
    finish(name, limit=1500, note=note)


def houses():
    house('haus_klein', 4.0, 3.6, 3.0, 51, note='Kleines Haus der goldenen Stadt, 4 x 3,6 m, 3,4 m hoch, Tür und Fenster nach Süden (-Y).')
    house('haus_breit', 6.4, 4.0, 3.4, 52, awning=RED, note='Breites Haus mit rotem Sonnensegel, 6,4 x 4 m, Tür nach Süden.')
    house('haus_kuppel', 5.0, 5.0, 3.8, 53, dome=True, note='Haus mit goldener Kuppel, 5 x 5 m, 5,8 m hoch.')
    house('haus_hoch', 3.6, 3.6, 5.2, 54, awning=BLUE, note='Hohes schmales Haus mit blauem Sonnensegel, 3,6 x 3,6 m, 5,6 m hoch.')
    # market stall: four posts and a cloth, jars below
    start()
    for sx in (-1, 1):
        for sy in (-1, 1):
            rod('Standpfosten', (sx * 1.3, sy * .9, 0), (sx * 1.3, sy * .9, 2.2 if sy > 0 else 1.9), .05, WOOD, 5)
    card('Standtuch', [(-1.5, -1.1, 1.9), (1.5, -1.1, 1.9), (1.5, 1.1, 2.2), (-1.5, 1.1, 2.2)], RED)
    span('Standtisch', -1.1, -.5, 0, 1.1, .3, .8, WOOD)
    for x in (-.7, 0, .7):
        jar(x, -.1, .8, .7)
    jar(1.7, -.4, 0, 1.3)
    finish('marktstand', note='Marktstand mit rotem Tuch, 3 x 2,2 m.')


def column(name, broken=False, lying=False, note=''):
    start()
    n = 12
    if lying:
        rng = Random(61)
        for i, x in enumerate((-2.3, -.7, 1.0)):
            rod('Saeulentrommel', (x, rng.uniform(-.1, .1), .52), (x + 1.45, rng.uniform(-.1, .1), .5 + rng.uniform(-.06, .06)), .62, QUADER, n)
        box('Kapitell', (3.0, .1, .5), (.5, 1.5, 1.5), QUADER, wear=.06, rot=(12, 0, 8))
        dune(-.6, .5, 2.6, 1.3, .62, 62)
        finish(name, limit=1500, note=note)
        return
    span('Saeulenfuss', -.85, -.85, 0, .85, .85, .4, QUADER, wear=.05)
    top = 2.4 if broken else 5.0
    cyl('Saeulenschaft', 0, 0, .4, top, .62, QUADER, r1=.56 if not broken else .6, n=n)
    for z in (1.6, 2.9, 4.2):
        if z < top:
            cyl('Trommelfuge', 0, 0, z - .03, z + .03, .64, WALL, n=n)
    if broken:
        taper('Bruchkante', 0, 0, top, top + .5, .5, .5, .2, .3, QUADER, dx=.2)
    else:
        cyl('Kapitellhals', 0, 0, top, top + .3, .58, GOLD, r1=.8, n=n)
        span('Kapitell', -.9, -.9, top + .3, .9, .9, top + .62, QUADER, wear=.05)
        s = .42
        sign('Zeichen', [(-s, -.66, 2.0), (s, -.66, 2.0), (s, -.66, 2.0 + 2 * s), (-s, -.66, 2.0 + 2 * s)], 9)
    finish(name, note=note)


def columns():
    column('saeule', note='Säule aus Sandsteintrommeln mit goldenem Kapitell, 5,6 m.')
    column('saeule_bruch', broken=True, note='Abgebrochene Säule, 2,9 m.')
    column('saeule_liegend', lying=True, note='Umgestürzte Säule in drei Trommeln, halb im Sand, 6 m lang (entlang X).')
    start()
    span('Obeliskfuss', -.9, -.9, 0, .9, .9, .6, QUADER, wear=.05)
    taper('Obelisk', 0, 0, .6, 6.2, .6, .6, .36, .36, QUADER)
    taper('Obeliskspitze', 0, 0, 6.2, 7.0, .36, .36, .02, .02, GOLD)
    for k, z in enumerate((1.4, 2.7, 4.0)):
        s = .4 - k * .04
        sign('Zeichen', [(-s, -.6 + (z - .6) * .043 - .02, z), (s, -.6 + (z - .6) * .043 - .02, z), (s, -.6 + (z + 2 * s - .6) * .043 - .02, z + 2 * s), (-s, -.6 + (z + 2 * s - .6) * .043 - .02, z + 2 * s)], k * 3 + 2)
    light('licht_pflanze', (0, -1.0, 2.8))
    finish('obelisk', note='Obelisk mit goldener Spitze und drei leuchtenden Zeichen nach Süden, 7 m.')


def statues():
    """The broken head of a colossal golden statue (it lies on its side, half in the sand), and a seated guardian with
    the head of a jackal at a gate."""
    start()
    ob = blob('Kopf', (0, 0, 1.25), 1.0, GOLD, 3, (1.25, 1.5, 1.45))
    for v in ob.data.vertices:
        x, y, z = v.co.x, v.co.y, v.co.z - 1.25
        if y < -.5:                                           # the face: flattened, a chin
            v.co.y = -.5 + (y + .5) * .55
            v.co.x = x * (1 - .25 * max(0, -z) / 1.45)
        if z < -1.2:
            v.co.z = 1.25 - 1.2                                # cut at the neck
    taper('Nase', 0, -1.2, .95, 1.75, .2, .26, .1, .12, GOLD)
    span('Brauen', -.8, -1.22, 1.75, .8, -1.0, 1.9, GOLD, wear=.04)
    span('Lippen', -.38, -1.2, .55, .38, -1.02, .68, GOLD, wear=.03)
    for sx in (-1, 1):
        span('Auge', sx * .5 - .22, -1.18, 1.45, sx * .5 + .22, -1.04, 1.58, BRONZE)
        taper('Kopftuch', sx * 1.25, .1, -.1, 2.5, .28, 1.15, .22, 1.1, GOLD, dx=-sx * .2)     # the cloth that falls beside the face
    taper('Kopftuchdach', 0, .15, 2.3, 2.9, 1.35, 1.3, .8, .9, GOLD)
    span('Bruch', -.7, -.4, -.02, .7, .6, .1, GOLD)
    finish('statuenkopf', limit=2500, note='Abgebrochener Kopf einer goldenen Kolossalstatue, steht auf dem Hals, 2,6 x 3 x 2,9 m, Gesicht nach Süden. Die Ausgestaltung kippt ihn nicht; er wirkt durch die Größe.')
    start()
    span('Statuensockel', -1.1, -1.5, 0, 1.1, 1.5, .7, QUADER, wear=.05)
    taper('Leib', 0, .2, .7, 2.5, .7, .9, .6, .55, GOLD)
    span('Vorderbeine', -.55, -1.3, .7, .55, -.3, 1.1, GOLD, wear=.05)
    taper('Hals', 0, -.15, 2.5, 3.1, .42, .42, .34, .36, GOLD, dy=-.15)
    taper('Kopf', 0, -.35, 3.1, 3.7, .36, .4, .3, .34, GOLD)
    taper('Schnauze', 0, -.95, 3.15, 3.45, .16, .34, .14, .3, GOLD)
    for sx in (-1, 1):
        taper('Ohr', sx * .24, -.2, 3.7, 4.5, .1, .14, .02, .03, GOLD)
    span('Kragen', -.5, -.7, 2.4, .5, .5, 2.56, BLUE)
    sign('Zeichen', [(-.45, -1.52, .12), (.45, -1.52, .12), (.45, -1.52, .62), (-.45, -1.52, .62)], 6)
    finish('schakalstatue', note='Sitzende goldene Schakalstatue auf einem Sockel mit Zeichen, 4,5 m, Blick nach Süden.')


def things():
    start()
    for k in range(3):
        a = math.radians(90 + k * 120)
        rod('Schalenbein', (math.cos(a) * .5, math.sin(a) * .5, 0), (math.cos(a) * .22, math.sin(a) * .22, 1.05), .045, BRONZE, 5)
    cyl('Schale', 0, 0, 1.0, 1.32, .25, BRONZE, r1=.62, n=12, top=False)
    disc('Glut', 0, 0, 1.26, .55, WOOD, 12)
    light('licht_feuer', (0, 0, 1.3))
    finish('feuerbecken', note='Feuerbecken aus Bronze auf drei Beinen, 1,3 m; Feuerlicht.')
    start()
    rng = Random(71)
    for i in range(5):
        jar(rng.uniform(-.8, .8), rng.uniform(-.6, .6), 0, rng.uniform(.9, 1.5), lying=i == 4)
    finish('kruege', note='Fünf Tonkrüge, einer liegt.')
    start()
    dune(0, 0, 2.4, 1.7, .8, 72)
    jar(.9, -.5, .12, 1.3)
    jar(-.6, .3, .2, 1.1, lying=True)
    box('Goldkiste', (-1.1, -.7, .25), (.8, .55, .5), GOLD, wear=.04, rot=(0, 8, 24))
    finish('sandhaufen', block=False, note='Sandverwehung mit halb begrabenen Krügen und einer goldenen Kiste, 4,8 x 3,4 m; begehbar.')
    start()
    dune(0, 0, 3.4, 2.2, .55, 73)
    finish('duene', block=False, note='Flache Sandverwehung, 6,8 x 4,4 m; begehbar.')
    # the gate with the sun disc: the way into the boss place
    start()
    for sx in (-1, 1):
        span('Torpfeiler', sx * 3.6 - .8, -.8, 0, sx * 3.6 + .8, .8, 5.2, QUADER, wear=.06)
        sign('Zeichen', [(sx * 3.6 - .5, -.83, 1.6), (sx * 3.6 + .5, -.83, 1.6), (sx * 3.6 + .5, -.83, 2.6), (sx * 3.6 - .5, -.83, 2.6)], 3 + (sx > 0) * 7)
        light('licht_pflanze', (sx * 3.6, -1.4, 2.1))
    span('Torsturz', -4.6, -.9, 5.2, 4.6, .9, 6.1, QUADER, wear=.06)
    upright_disc('Sonne', 0, -.3, 7.6, 1.5, .3, GOLD)
    for k in range(12):
        a = k * math.tau / 12
        rod('Strahl', (math.cos(a) * 1.5, -.3, 7.6 + math.sin(a) * 1.5), (math.cos(a) * 2.1, -.3, 7.6 + math.sin(a) * 2.1), .07, GOLD, 4, r1=.01)
    finish('sonnentor', limit=2500, note='Tor mit Sonnenscheibe: zwei Pfeiler mit Zeichen, Sturz, goldene Scheibe mit Strahlen; Durchgang 5,6 m breit, 5,2 m hoch, entlang X.')
    # what shuts a gate: a slab of stone with a sign
    start()
    span('Torplatte', -2.8, -.35, 0, 2.8, .35, 4.6, QUADER, wear=.05)
    sign('Zeichen', [(-1.4, -.37, 1.0), (1.4, -.37, 1.0), (1.4, -.37, 3.8), (-1.4, -.37, 3.8)], 12)
    light('licht_pflanze', (0, -1.0, 2.4))
    finish('torplatte', note='Steinplatte mit großem Zeichen, die ein Tor verschließt, 5,6 x 4,6 m.')


# ------------------------------------------------------------------ sand in the air, the pyramid, the depth
def sand():
    for name, wide, length, mat, note in (
            ('sandfall', 6.0, 30.0, FALL, 'Vorhang aus fallendem Sand, 6 m breit, von 0 bis -30 m; das Spiel lässt ihn laufen.'),
            ('sandstrom', 3.0, 26.0, STREAM, 'Sandstrom, der nach oben fließt: 3 m breit, von -6 bis +20 m; das Spiel lässt ihn laufen.')):
        start()
        z0, z1 = (-length, 0) if mat == FALL else (-6, length - 6)
        for k in range(2 if mat == FALL else 3):
            a = k * math.pi / (2 if mat == FALL else 3) + (.0 if mat == FALL else .3)
            cx, cy = math.cos(a) * wide / 2, math.sin(a) * wide / 2 * (.25 if mat == FALL else 1)
            card('Sand', [(-cx, -cy, z0), (cx, cy, z0), (cx, cy, z1), (-cx, -cy, z1)], mat, ((0, 0), (1, 0), (1, length / wide / 2), (0, length / wide / 2)))
        if mat == STREAM:
            light('licht_pflanze', (0, 0, 1.5))
        finish(name, ground=False, block=False, note=note)


def pyramid():
    """The tip of the upside down pyramid: it hangs over a square and its golden point ends 1.2 m above the floor. It is
    steep (the camera looks down at 52 degrees and always sees the south face; a flatter face would lie over the whole
    picture), widens upward in courses of stone with golden joints and carries glowing signs on all four faces. The
    piece ends 7 m up, and there one looks into it: a field of stars in a golden rim, the night sky one later fights on
    in the hall."""
    start()
    tip, cap, top = 1.2, 2.8, 7.0
    steep, ledge, steps = .22, .08, 4
    taper('Pyramidenspitze', 0, 0, tip, cap, .01, .01, .54, .54, GOLD)
    z0, a0 = cap, .62
    faces = []
    for i in range(steps):
        z1 = cap + (top - cap) * (i + 1) / steps
        a1 = a0 + (z1 - z0) * steep
        taper('Pyramidenlage', 0, 0, z0, z1, a0, a0, a1, a1, QUADER if i % 2 else WALL)
        taper('Lagenfuge', 0, 0, z1 - .08, z1 + .02, a1 + .05, a1 + .05, a1 + ledge + .02, a1 + ledge + .02, GOLD)
        faces.append((z0, z1, a0, a1))
        z0, a0 = z1, a1 + ledge
    r = a0 + .02
    for x0, y0, x1, y1 in ((-r, -r, r, -r + .3), (-r, r - .3, r, r), (-r, -r + .3, -r + .3, r - .3), (r - .3, -r + .3, r, r - .3)):
        span('Sternenrand', x0, y0, top, x1, y1, top + .34, GOLD)
    q = r - .28
    card('Sternenfeld', [(-q, -q, top + .12), (q, -q, top + .12), (q, q, top + .12), (-q, q, top + .12)], STARS,
         ((.1, .1), (.1 + q / 2.6, .1), (.1 + q / 2.6, .1 + q / 2.6), (.1, .1 + q / 2.6)))
    cell = 1
    for course, half in ((0, .42), (2, .62)):
        c0, c1, w0, w1 = faces[course]
        zb, zt = c0 + (c1 - c0) * .16, c1 - (c1 - c0) * .2
        yb, yt = w0 + (zb - c0) * steep + .025, w0 + (zt - c0) * steep + .025
        for k in range(4):
            a = k * math.pi / 2
            c, sn = math.cos(a), math.sin(a)
            pts = [Vector((-half, -yb, zb)), Vector((half, -yb, zb)), Vector((half, -yt, zt)), Vector((-half, -yt, zt))]
            sign('Zeichen', [(q2.x * c - q2.y * sn, q2.x * sn + q2.y * c, q2.z) for q2 in pts], cell)
            cell += 3
    light('licht_pflanze', (0, 0, tip - .5))
    light('licht_pflanze', (0, -1.7, 3.4))
    finish('pyramidenspitze', ground=False, block=False, limit=600,
           note='Spitze der umgedrehten Pyramide: steile goldene Spitze, hängt von 1,2 m bis 7 m über einem Platz, oben 3,8 m breit; von oben blickt man in ein Sternenfeld mit goldenem Rand. Rolle ueberhang.')


def dome(x, y, z, r, h, mat, n=14, rings=4, tip=True):
    """A smooth dome of rings on z, h high, with a small golden point."""
    v, f = [], []
    for j in range(rings):
        a = j / rings * math.pi / 2
        v += [(x + r * math.cos(a) * math.cos(k * math.tau / n), y + r * math.cos(a) * math.sin(k * math.tau / n), z + h * math.sin(a)) for k in range(n)]
    v.append((x, y, z + h))
    for j in range(rings - 1):
        f += [(j * n + k, j * n + (k + 1) % n, (j + 1) * n + (k + 1) % n, (j + 1) * n + k) for k in range(n)]
    f += [((rings - 1) * n + k, (rings - 1) * n + (k + 1) % n, rings * n) for k in range(n)]
    ob = mesh('Kuppel', v, f, mat)
    if tip:
        cyl('Kuppelspitze', x, y, z + h - .05, z + h + r * .6, r * .1, GOLD, r1=0, n=5)
    return ob


def far_house(x0, y0, x1, y1, h, rng, z=0.0, steps=None):
    """A house of the city below: one to three stepped terraces, golden edges, sometimes a dome."""
    steps = steps or rng.choice((1, 2, 2, 3))
    for i in range(steps):
        z1 = z + h * (i + 1) / steps
        span('Haus', x0, y0, z + h * i / steps, x1, y1, z1, FAR_WALL)
        span('Hausdach', x0 - .12, y0 - .12, z1, x1 + .12, y1 + .12, z1 + .14, GOLD)
        span('Terrasse', x0 + .18, y0 + .18, z1 + .1, x1 - .18, y1 - .18, z1 + .18, FAR_ROOF)
        w, d = x1 - x0, y1 - y0
        if i == steps - 1:
            if rng.random() < .3 and min(w, d) > 1.8:
                r = min(w, d) * .4
                dome((x0 + x1) / 2, (y0 + y1) / 2, z1 + .14, r, r * .95, GOLD)
            elif rng.random() < .4:
                box('Dachaufbau', ((x0 + x1) / 2 + rng.uniform(-.2, .2) * w, (y0 + y1) / 2 + .2 * d, z1 + .6), (w * .3, d * .3, 1.0), FAR_WALL)
        side = rng.randrange(4)
        cut = rng.uniform(.28, .42)
        x0, x1 = (x0 + w * cut, x1) if side == 0 else ((x0, x1 - w * cut) if side == 1 else (x0 + w * .12, x1 - w * .12))
        y0, y1 = (y0 + d * cut, y1) if side == 2 else ((y0, y1 - d * cut) if side == 3 else (y0 + d * .12, y1 - d * .12))


def deep_city():
    """The city again, far below: quarters of 18 x 18 m on rock that join to one city, with streets, terraces, domes,
    canals and temples. z = 0 is the street, the houses rise 3 to 9 m; the light (windows, lamps, water) is in the
    pictures, so the quarters cost no lamp. The map sets them 13 to 20 m under the floor, the haze lies over them."""
    H = 9.3                                               # half a quarter, a little over so neighbours close
    def ground(rng, water=None):
        taper('Fels', 0, 0, -14, -.4, H - 1.5, H - 1.5, H, H, ROCK, dx=rng.uniform(-.4, .4))
        span('Gasse', -H, -H, -.4, H, H, 0, FAR_STREET)

    def lots(rng, xs, ys, free=(), low=3.0, high=8.0):
        for i in range(len(xs) - 1):
            for j in range(len(ys) - 1):
                if (i, j) in free:
                    continue
                far_house(xs[i] + .7, ys[j] + .7, xs[i + 1] - .7, ys[j + 1] - .7, rng.uniform(low, high), rng)

    # 1 and 2: dense quarters
    for k, seed in ((1, 81), (2, 82)):
        start()
        rng = Random(seed)
        ground(rng)
        xs = (-9.0, -4.4, .2, 4.2, 9.0) if k == 1 else (-9.0, -3.0, 2.6, 9.0)
        lots(rng, xs, (-9.0, -3.6, 1.8, 9.0) if k == 1 else (-9.0, -5.0, -.2, 4.4, 9.0), free=((1, 1),) if k == 1 else ((1, 2), (2, 0)))
        cyl('Brunnen', (xs[1] + xs[2]) / 2, -.9 if k == 1 else 2.1, 0, .5, 1.1, GOLD, n=12)
        disc('Brunnenwasser', (xs[1] + xs[2]) / 2, -.9 if k == 1 else 2.1, .52, .85, FAR_WATER, 12)
        finish(f'tiefe_stadt_{k}', block=False, ground=False, limit=2600, note='Viertel der Stadt in der Tiefe, 18 x 18 m: Gassen, Terrassenhäuser, ein Brunnen; Straße auf z = 0.')
    # 3: a canal with bridges
    start()
    rng = Random(83)
    ground(rng)
    span('Kanal', -H, -1.7, .02, H, 1.7, .06, FAR_WATER)
    for y in (-1.95, 1.95):
        span('Kai', -H, y - .25, 0, H, y + .25, .45, GOLD)
    for x in (-5.4, 4.6):
        span('Steg', x - .9, -2.4, .5, x + .9, 2.4, .8, FAR_ROOF)
        for sx in (-1, 1):
            span('Steggeländer', x + sx * .9 - .1, -2.4, .8, x + sx * .9 + .1, 2.4, 1.2, GOLD)
    lots(rng, (-9.0, -4.0, 1.0, 5.2, 9.0), (-9.0, -2.4), low=3.0, high=5.5)
    lots(rng, (-9.0, -5.0, .4, 9.0), (2.4, 9.0), low=4.0, high=8.5)
    finish('tiefe_stadt_3', block=False, ground=False, limit=2600, note='Viertel der Stadt in der Tiefe: ein leuchtender Kanal mit zwei Stegen zwischen Terrassenhäusern.')
    # 4: a stepped temple with a golden top
    start()
    rng = Random(84)
    ground(rng)
    a, z = 7.2, 0.0
    for i in range(5):
        h = 1.7
        taper('Tempelstufe', 0, 0, z, z + h, a, a, a - .35, a - .35, FAR_WALL if i % 2 == 0 else QUADER)
        span('Tempelkante', -a + .3, -a + .3, z + h, a - .3, a - .3, z + h + .16, GOLD)
        span('Tempelterrasse', -a + .6, -a + .6, z + h + .1, a - .6, a - .6, z + h + .2, FAR_ROOF)
        z += h + .16
        a -= 1.35
    taper('Tempelspitze', 0, 0, z, z + 2.4, .75, .75, .02, .02, GOLD)
    for i in range(11):
        span('Tempeltreppe', -1.1, -7.6 + i * .52, i * .72, 1.1, -7.6 + i * .52 + 1.4, i * .72 + .72, FAR_ROOF)
    for sx in (-1, 1):
        for sy in (-1, 1):
            cyl('Eckturm', sx * 8.2, sy * 8.2, 0, 3.4, .75, FAR_WALL, n=8)
            dome(sx * 8.2, sy * 8.2, 3.4, .85, .9, GOLD, n=8, rings=3)
    finish('tiefe_stadt_4', block=False, ground=False, limit=2600, note='Viertel der Stadt in der Tiefe: ein Stufentempel mit goldener Spitze und vier Ecktürmen.')
    # 5: a hall with a great dome and four slender towers over a square of water
    start()
    rng = Random(85)
    ground(rng)
    span('Becken', -7.8, -8.6, .02, 7.8, -4.2, .08, FAR_WATER)
    for x0, y0, x1, y1 in ((-8.0, -8.8, 8.0, -8.5), (-8.0, -4.3, 8.0, -4.0), (-8.0, -8.5, -7.7, -4.3), (7.7, -8.5, 8.0, -4.3)):
        span('Beckenrand', x0, y0, 0, x1, y1, .4, GOLD)
    span('Halle', -6.2, -2.4, 0, 6.2, 7.6, 4.2, FAR_WALL)
    span('Hallenkante', -6.4, -2.6, 4.2, 6.4, 7.8, 4.45, GOLD)
    span('Hallendach', -6.0, -2.2, 4.4, 6.0, 7.4, 4.5, FAR_ROOF)
    cyl('Tambour', 0, 2.6, 4.45, 5.7, 3.9, FAR_WALL, n=18)
    dome(0, 2.6, 5.7, 3.9, 3.5, GOLD, n=18, rings=5)
    for sx in (-1, 1):
        for y in (-1.6, 7.0):
            cyl('Turm', sx * 7.6, y, 0, 8.4, .6, FAR_WALL, r1=.45, n=8)
            dome(sx * 7.6, y, 8.4, .62, .9, GOLD, n=8, rings=3)
    finish('tiefe_stadt_5', block=False, ground=False, limit=2600, note='Viertel der Stadt in der Tiefe: Kuppelhalle mit vier Türmen vor einem leuchtenden Becken.')
    # 6: a market square with an obelisk
    start()
    rng = Random(86)
    ground(rng)
    lots(rng, (-9.0, -4.6, .2, 4.6, 9.0), (3.8, 9.0), low=4.5, high=8.5)
    lots(rng, (-9.0, -4.8), (-9.0, -4.0, .4, 3.8), low=3.0, high=6.0)
    lots(rng, (4.8, 9.0), (-9.0, -4.4, 3.8), low=3.0, high=6.5)
    span('Sockel', -1.3, -1.9, 0, 1.3, .7, .7, GOLD)
    taper('Obelisk', 0, -.6, .7, 6.6, .55, .55, .34, .34, QUADER)
    taper('Obeliskspitze', 0, -.6, 6.6, 7.5, .34, .34, .02, .02, GOLD)
    for x, y, mat in ((-2.9, -6.6, RED), (.2, -7.2, BLUE), (3.0, -6.4, RED), (-3.0, 1.9, BLUE), (2.9, 1.9, RED)):
        taper('Marktdach', x, y, 1.5, 2.0, 1.15, 1.0, .5, .45, mat)
        cyl('Marktstange', x, y, 0, 1.6, .08, BRONZE, n=4)
    finish('tiefe_stadt_6', block=False, ground=False, limit=2600, note='Viertel der Stadt in der Tiefe: Marktplatz mit Obelisk und Zelten zwischen Häusern.')
    start()
    plane = mesh('Tiefe', [(-70, -70, 0), (70, -70, 0), (70, 70, 0), (-70, 70, 0)], [(0, 1, 2, 3)], DEEP)
    uv = plane.data.uv_layers.active.data
    for loop in plane.data.loops:
        c = plane.data.vertices[loop.vertex_index].co
        uv[loop.index].uv = (c.x / 35, c.y / 35)
    finish('tiefe', ground=False, block=False, note='Grund des Abgrunds: Dunst mit fernen Lichtern, 140 x 140 m; die Ausgestaltung setzt ihn 42 m unter den Boden.')


# ------------------------------------------------------------------ inside the pyramid, where everything stands on its head
def inside():
    # a chandelier that stands upward on its stiff chain
    start()
    rod('Kette', (0, 0, 0), (0, 0, 2.3), .05, BRONZE, 5)
    cyl('Deckenrose', 0, 0, 0, .1, .4, GOLD, n=10)
    cyl('Leuchterring', 0, 0, 2.3, 2.42, .95, GOLD, n=14)
    for k in range(8):
        a = k * math.tau / 8
        x, y = math.cos(a) * .9, math.sin(a) * .9
        cyl('Kerze', x, y, 2.42, 2.75, .05, 'putz', n=5)
        rod('Arm', (0, 0, 2.3), (x, y, 2.36), .03, GOLD, 4)
    light('licht_feuer', (0, 0, 2.7))
    finish('leuchter_kopf', note='Kronleuchter, der auf seiner steifen Kette nach oben steht (in der Pyramide ist die Decke der Boden), 2,8 m.')
    # a stair that hangs the wrong way round: it climbs to nothing, its steps face down
    start()
    for i in range(8):
        span('Stufe', -1.1, i * .45, 3.4 - i * .42, 1.1, i * .45 + .5, 3.6 - i * .42, QUADER)
    span('Treppenwange', -1.25, 0, 3.55, -1.1, 3.8, 3.75, GOLD)
    span('Treppenwange', 1.1, 0, 3.55, 1.25, 3.8, 3.75, GOLD)
    span('Treppenpfeiler', -1.1, -.6, 0, 1.1, 0, 3.75, WALL)
    finish('treppe_kopf', note='Treppe, die verkehrt herum hängt: Stufen nach unten, sie führt ins Nichts; 2,5 x 4,4 m, 3,75 m.')
    # a column standing on its capital, and a statue on its head
    start()
    span('Kapitell', -.9, -.9, 0, .9, .9, .35, QUADER, wear=.05)
    cyl('Kapitellhals', 0, 0, .35, .65, .8, GOLD, r1=.58, n=12)
    cyl('Schaft', 0, 0, .65, 4.6, .56, QUADER, r1=.62, n=12)
    span('Saeulenfuss', -.85, -.85, 4.6, .85, .85, 5.0, QUADER, wear=.05)
    finish('saeule_kopf', note='Säule, die auf ihrem Kapitell steht (kopfüber), 5 m.')
    start()
    span('Sockel', -.8, -.8, 3.6, .8, .8, 4.3, QUADER, wear=.05)
    taper('Leib', 0, 0, 1.4, 3.6, .34, .3, .5, .4, GOLD)
    taper('Kopf', 0, 0, .7, 1.4, .26, .28, .3, .3, GOLD)
    taper('Schnabel', 0, -.42, .85, 1.1, .05, .1, .1, .2, GOLD)
    span('Krone', -.3, -.3, .3, .3, .3, .7, GOLD, wear=.04)
    for sx in (-1, 1):
        box('Arm', (sx * .55, 0, 2.6), (.2, .26, 1.5), GOLD, rot=(0, sx * 8, 0))
    finish('statue_kopf', note='Goldene Falkenstatue, die mit dem Kopf nach unten auf ihrer Krone steht, der Sockel oben; 4,3 m.')
    # the sun in the middle of the arena: a flat golden disc with rays in the floor
    start()
    disc('Sonnenscheibe', 0, 0, .02, 3.0, GOLD, 28)
    for k in range(16):
        a = k * math.tau / 16
        c, s = math.cos(a), math.sin(a)
        r0, r1, wd = 3.3, 5.6 if k % 2 == 0 else 4.4, .32
        mesh('Sonnenstrahl', [(c * r0 - s * wd, s * r0 + c * wd, .02), (c * r0 + s * wd, s * r0 - c * wd, .02), (c * r1, s * r1, .02)], [(0, 1, 2)], GOLD)
    finish('bodensonne', ground=False, block=False, note='Goldene Sonne im Boden der Arena, Durchmesser 11 m, flach (Rolle flachdekor).')


# ------------------------------------------------------------------ what a generated map is made of (MapGen STYLE "goldstadt")
def edges():
    """The torn edge of a square over the depth: a row of slabs that reach a little over it (4 m, its outside to -Y),
    the bridge that fills an opening between two squares, the walls and the pillar of the arenas and of the hall."""
    start()
    rng = Random(301)
    x = -2.0
    while x < 1.99:
        wd = min(2.0 - x, rng.uniform(.6, 1.1))
        out = rng.uniform(.18, .5)
        span('Randplatte', x + .02, -out, -.26, x + wd - .02, .32, .035, SLAB, wear=.03)
        x += wd
    span('Randunterbau', -2, -.12, -.9, 2, .3, -.26, QUADER)
    finish('kante_4m', ground=False, block=False, note='Aufgerissene Kante eines Platzes über der Tiefe: Platten, die überstehen, 4 m lang (entlang X), die Tiefe liegt in -Y.')
    # the bridge of an opening: 7.9 m wide (along X), it crosses 5 m of depth (along Y); its deck is the floor of the level
    start()
    span('Brueckenplatte', -3.96, -2.75, -.7, 3.96, 2.75, -.04, QUADER)
    n = 8
    for sx in (-1, 1):
        v2 = [(sx * 3.9, -2.6, -.7)] + [(sx * 3.9, -2.6 * math.cos(math.pi * i / n), -.7 - 1.7 * math.sin(math.pi * i / n)) for i in range(n + 1)] + [(sx * 3.9, 2.6, -.7)]
        v2 = [v2[0]] + [(q[0], q[1], -.7 - 1.9 + (-.7 - q[2])) if False else q for q in v2[1:-1]] + [v2[-1]]
        mesh('Bogenwange', v2, [tuple(range(len(v2))) if sx > 0 else tuple(reversed(range(len(v2))))], WALL)
    v, f = [], []
    for i in range(n + 1):
        a = math.pi * i / n
        y, z = -2.6 * math.cos(a), -.7 - 1.7 * math.sin(a)
        v += [(-3.9, y, z), (3.9, y, z)]
    for i in range(n):
        f.append((2 * i, 2 * i + 2, 2 * i + 3, 2 * i + 1))
    mesh('Bogen', v, f, WALL)
    for sx in (-1, 1):
        span('Wange', sx * 3.74 - .18, -2.75, 0, sx * 3.74 + .18, 2.75, .34, QUADER)
        for y in (-1.8, -.9, 0, .9, 1.8):
            cyl('Baluster', sx * 3.74, y, .34, .78, .09, GOLD, r1=.06, n=6)
        span('Handlauf', sx * 3.74 - .13, -2.75, .78, sx * 3.74 + .13, 2.75, .92, GOLD)
        for sy in (-1, 1):
            span('Pfostenfuss', sx * 3.74 - .42, sy * 2.75 - .42, 0, sx * 3.74 + .42, sy * 2.75 + .42, .5, QUADER, wear=.04)
            taper('Pfosten', sx * 3.74, sy * 2.75, .5, 2.3, .3, .3, .2, .2, QUADER)
            taper('Pfostenspitze', sx * 3.74, sy * 2.75, 2.3, 2.75, .2, .2, .02, .02, GOLD)
            s2 = .2
            sign('Zeichen', [(sx * 3.74 - s2, sy * 2.75 - .29, 1.1), (sx * 3.74 + s2, sy * 2.75 - .29, 1.1), (sx * 3.74 + s2, sy * 2.75 - .25, 1.5), (sx * 3.74 - s2, sy * 2.75 - .25, 1.5)], 2 + (sx > 0) * 5 + (sy > 0) * 3)
        light('licht_pflanze', (sx * 3.74, -3.2, 1.5))
    finish('bruecke', ground=False, block=False, limit=1500,
           note='Brücke eines Durchgangs: 7,9 m breit (entlang X), 5,5 m über die Tiefe (entlang Y); Platte und Bogen unter dem Boden, Geländer und vier Pfosten mit Zeichen.')
    # walls: of the hall inside the pyramid and of the arenas
    start()
    span('Mauerfuss', -2, -.46, 0, 2, .46, .4, QUADER)
    span('Mauer', -2, -.4, .4, 2, .4, 3.1, WALL)
    span('Mauerkrone', -2, -.46, 3.1, 2, .46, 3.4, GOLD)
    sign('Zeichen', [(-.55, -.42, 1.3), (.55, -.42, 1.3), (.55, -.42, 2.4), (-.55, -.42, 2.4)], 10)
    finish('mauer_4m', note='Mauer der Halle und der Arenen: Sandstein mit goldener Krone und einem Zeichen nach Süden, 4 m lang (entlang X), 3,4 m hoch.')
    start()
    span('Pfeilerfuss', -.7, -.7, 0, .7, .7, .45, QUADER, wear=.04)
    span('Pfeiler', -.56, -.56, .45, .56, .56, 3.5, QUADER)
    span('Pfeilerkopf', -.68, -.68, 3.5, .68, .68, 3.8, GOLD, wear=.04)
    taper('Pfeilerspitze', 0, 0, 3.8, 4.4, .5, .5, .02, .02, GOLD)
    finish('pfeiler', note='Pfeiler mit goldener Spitze an Ecken und Toren, 4,4 m.')
    start()
    span('Schwelle', -2.8, -.3, 0, 2.8, .3, .3, QUADER)
    for k in range(9):
        x = -2.4 + k * .6
        taper('Dorn', x, 0, .3, 1.15, .1, .1, .015, .015, GOLD)
    finish('torschwelle', note='Was das Südtor verschließt: eine Schwelle mit goldenen Dornen, 5,6 m breit, 1,15 m hoch (man sieht darüber).')
    # a piece of broken wall as clutter
    start()
    rng = Random(305)
    x = -2.0
    for k in range(5):
        h = (2.2, 1.6, .9, 1.3, .5)[k]
        span('Mauerrest', x, -.38, 0, x + .8, .38, h, WALL, wear=.05)
        x += .8
    box('Sturzblock', (1.3, -1.0, .25), (.9, .6, .5), QUADER, wear=.05, rot=(0, 6, 28))
    box('Sturzblock', (-.4, -1.2, .2), (.6, .5, .4), QUADER, wear=.05, rot=(4, 0, -16))
    finish('ruinenmauer', note='Rest einer Mauer, 4 m lang, bis 2,2 m hoch, zwei gestürzte Blöcke davor.')


def street():
    """What stands along the ways and lies on the floor."""
    start()
    span('Laternenfuss', -.3, -.3, 0, .3, .3, .5, QUADER, wear=.04)
    cyl('Laternenstange', 0, 0, .5, 2.3, .07, BRONZE, n=6)
    for k in range(4):
        a = k * math.pi / 2 + math.pi / 4
        rod('Kaefig', (math.cos(a) * .2, math.sin(a) * .2, 2.3), (math.cos(a) * .2, math.sin(a) * .2, 2.85), .022, GOLD, 4)
    cyl('Kaefigboden', 0, 0, 2.28, 2.34, .26, GOLD, n=8)
    taper('Kaefigdach', 0, 0, 2.85, 3.15, .3, .3, .02, .02, GOLD)
    span('Laternenlicht', -.13, -.13, 2.36, .13, .13, 2.8, WINDOW)
    light('licht_laterne', (0, 0, 2.6))
    finish('stadtlaterne', note='Laterne der Stadt: Sandsteinfuß, Bronzestange, goldener Käfig mit warmem Licht, 3,15 m.')
    start()
    card('Sandwehe', [(-1.6, -1.25, 0), (1.6, -1.25, 0), (1.6, 1.25, 0), (-1.6, 1.25, 0)], DRIFT)
    finish('sandwehe', ground=False, block=False, note='Sandverwehung flach auf dem Pflaster, 3,2 x 2,5 m (Decal).')
    start()
    card('Bodenriss', [(-1.3, -1.3, 0), (1.3, -1.3, 0), (1.3, 1.3, 0), (-1.3, 1.3, 0)], CRACK)
    finish('bodenriss', ground=False, block=False, note='Risse im Pflaster, 2,6 m (Decal).')
    start()
    rng = Random(311)
    for k in range(7):
        s2 = rng.uniform(.18, .4)
        box('Truemmer', (rng.uniform(-.9, .9), rng.uniform(-.7, .7), s2 * .3), (s2 * 1.3, s2, s2 * .6), QUADER if k % 2 else WALL, wear=.03, rot=(rng.uniform(-8, 8), rng.uniform(-8, 8), rng.uniform(0, 90)))
    finish('truemmer', block=False, note='Kleine Trümmer, unter 0,3 m, begehbar.')
    start()
    rng = Random(313)
    for k in range(6):
        a = rng.uniform(0, math.tau)
        x, y = rng.uniform(-.7, .7), rng.uniform(-.6, .6)
        mesh('Scherbe', [(x, y, .01), (x + math.cos(a) * .3, y + math.sin(a) * .3, .03), (x + math.cos(a + 1.3) * .22, y + math.sin(a + 1.3) * .22, .09)], [(0, 1, 2), (0, 2, 1)], CLAY)
    jar(.2, .1, 0, .9, lying=True)
    finish('scherben', block=False, note='Scherben und ein liegender Krug, begehbar.')


def sites():
    """The pieces of the places of a run (ruin, altar, spring, shrine, camp): each leaves its middle free, there the
    heroine stands while she explores it."""
    # ruin: three columns of different height and a corner of wall round the free middle
    start()
    for x, y, h in ((-2.0, 1.6, 2.6), (2.1, 1.2, 1.5), (-2.3, -1.4, .9)):
        span('Saeulenfuss', x - .6, y - .6, 0, x + .6, y + .6, .3, QUADER, wear=.04)
        cyl('Saeulenstumpf', x, y, .3, h, .44, QUADER, r1=.42, n=10)
    span('Mauerecke', .6, 2.0, 0, 2.6, 2.6, 1.7, WALL, wear=.05)
    span('Mauerecke', 2.2, .2, 0, 2.8, 2.0, 1.0, WALL, wear=.05)
    box('Sturzblock', (1.6, -1.8, .25), (1.0, .6, .5), QUADER, wear=.05, rot=(0, 5, 30))
    dune(-.4, 2.4, 1.6, .9, .4, 321)
    finish('fundort_ruine', limit=1500, note='Fundort Ruine: drei Säulenstümpfe, eine Mauerecke, die Mitte frei; 5,6 x 5,2 m.')
    # altar: a block with a golden bowl and a glowing sign at the north side, two small obelisks beside it
    start()
    span('Altarstufe', -1.6, 1.3, 0, 1.6, 2.7, .25, QUADER, wear=.04)
    span('Altar', -1.1, 1.6, .25, 1.1, 2.5, 1.15, QUADER, wear=.05)
    span('Altarplatte', -1.25, 1.5, 1.15, 1.25, 2.6, 1.3, GOLD, wear=.03)
    cyl('Opferschale', 0, 2.05, 1.3, 1.5, .2, GOLD, r1=.42, n=10, top=False)
    sign('Zeichen', [(-.45, 1.58, .35), (.45, 1.58, .35), (.45, 1.58, 1.1), (-.45, 1.58, 1.1)], 7)
    for sx in (-1, 1):
        taper('Altarobelisk', sx * 2.3, 2.0, 0, 2.4, .3, .3, .16, .16, QUADER)
        taper('Obeliskspitze', sx * 2.3, 2.0, 2.4, 2.8, .16, .16, .01, .01, GOLD)
    light('licht_pflanze', (0, 1.2, 1.2))
    finish('fundort_altar', limit=1500, note='Fundort Altar: Altar mit goldener Schale und leuchtendem Zeichen im Norden, zwei kleine Obelisken; die Mitte frei.')
    # spring: a basin at a wall with the head of a jackal, the water glows turquoise
    start()
    span('Brunnenwand', -1.5, 2.1, 0, 1.5, 2.7, 2.3, WALL, wear=.05)
    span('Brunnenkrone', -1.6, 2.05, 2.3, 1.6, 2.75, 2.55, GOLD, wear=.03)
    ring_wall('Becken', 0, 1.5, 0, .55, 1.0, .8, QUADER, n=12)
    ob = disc('Wasser', 0, 1.5, .42, .82, SIGN, 12)
    quad_uv(ob, .02, .02, .06, .06, 'xy')
    taper('Schakalkopf', 0, 1.95, 1.3, 1.75, .2, .16, .16, .12, GOLD, dy=-.12)
    taper('Schnauze', 0, 1.7, 1.32, 1.5, .09, .14, .07, .1, GOLD)
    light('licht_pflanze', (0, 1.4, .8))
    finish('fundort_quelle', limit=1500, note='Fundort Quelle: Becken an einer Wand mit goldenem Schakalkopf, das Wasser leuchtet türkis; die Mitte frei.')
    # shrine: a seated golden guardian on a plinth in the north, two fire bowls
    start()
    span('Schreinsockel', -.9, 1.6, 0, .9, 3.0, .6, QUADER, wear=.05)
    taper('Leib', 0, 2.4, .6, 1.9, .5, .55, .42, .36, GOLD)
    span('Vorderbeine', -.38, 1.7, .6, .38, 2.3, .9, GOLD, wear=.04)
    taper('Kopf', 0, 2.2, 1.9, 2.5, .26, .3, .22, .24, GOLD)
    taper('Schnauze', 0, 1.8, 1.95, 2.2, .1, .22, .08, .2, GOLD)
    for sx in (-1, 1):
        taper('Ohr', sx * .17, 2.3, 2.5, 3.05, .07, .1, .015, .02, GOLD)
        for k in range(3):
            a = math.radians(90 + k * 120)
            rod('Schalenbein', (sx * 2.0 + math.cos(a) * .4, 2.2 + math.sin(a) * .4, 0), (sx * 2.0 + math.cos(a) * .18, 2.2 + math.sin(a) * .18, .85), .04, BRONZE, 5)
        cyl('Schale', sx * 2.0, 2.2, .8, 1.06, .2, BRONZE, r1=.5, n=10, top=False)
        light('licht_feuer', (sx * 2.0, 2.2, 1.05))
    finish('fundort_schrein', limit=1500, note='Fundort Schrein: goldener Schakalwächter auf einem Sockel im Norden, zwei Feuerbecken; die Mitte frei.')
    # camp: a sun sail on poles in the north, jars, a chest, a fire at the side
    start()
    for sx in (-1, 1):
        rod('Segelstange', (sx * 1.9, 1.5, 0), (sx * 1.9, 1.5, 1.9), .05, WOOD, 5)
        rod('Segelstange', (sx * 1.9, 3.0, 0), (sx * 1.9, 3.0, 2.4), .05, WOOD, 5)
    card('Sonnensegel', [(-2.1, 1.4, 1.9), (2.1, 1.4, 1.9), (2.1, 3.1, 2.4), (-2.1, 3.1, 2.4)], BLUE)
    card('Sonnensegel', [(2.1, 1.4, 1.9), (-2.1, 1.4, 1.9), (-2.1, 3.1, 2.4), (2.1, 3.1, 2.4)], BLUE)
    span('Lagerdecke', -1.3, 1.9, 0, .3, 2.8, .08, RED)
    box('Lagerkiste', (1.2, 2.4, .3), (.9, .6, .6), WOOD, wear=.04, rot=(0, 0, 12))
    jar(1.6, 1.7, 0, 1.2)
    jar(-1.7, 2.6, 0, 1.0)
    for k in range(6):
        a = k * math.tau / 6
        box('Feuerstein', (-2.4 + math.cos(a) * .4, .2 + math.sin(a) * .4, .1), (.24, .2, .2), QUADER, rot=(0, 0, math.degrees(a)))
    light('licht_feuer', (-2.4, .2, .25))
    finish('fundort_lager', limit=1500, note='Fundort Lager: blaues Sonnensegel im Norden, Decke, Kiste, Krüge, eine Feuerstelle an der Seite; die Mitte frei.')


def rim_rocks():
    """The rock of the desert that rises at the rim of the level (north and sides may be high), sand at its foot."""
    for k, seed in ((1, 331), (2, 332)):
        start()
        rng = Random(seed)
        for i in range(6):
            x = -4 + i * 1.6 + rng.uniform(-.2, .2)
            h = rng.uniform(4.5, 8.5)
            box('Felsplatte', (x, rng.uniform(.8, 1.8), h / 2 - .3), (rng.uniform(1.8, 2.6), rng.uniform(1.8, 2.8), h), ROCK,
                rot=(rng.uniform(-5, 5), rng.uniform(-4, 4), rng.uniform(-10, 10)))
        dune(0, -.5, 4.2, 1.3, .7, seed + 5)
        finish(f'felswand_{k}', limit=800, note='Fels am Rand der Wüste, 8 m breit (entlang X), 4 bis 8 m hoch, Sand am Fuß; Schauseite -Y.')


# ------------------------------------------------------------------ what fills a square: windows in the floor, water, green
def flat_ring(name, r0, r1, z0, z1, mat, n=32, y=0.0):
    """A ring that lies in the floor from z0 to z1 (its top and both sides)."""
    v = []
    for k in range(n):
        c, sn = math.cos(k * math.tau / n), math.sin(k * math.tau / n)
        v += [(c * r0, y + sn * r0, z1), (c * r1, y + sn * r1, z1), (c * r0, y + sn * r0, z0), (c * r1, y + sn * r1, z0)]
    f = []
    for k in range(n):
        a, b = k * 4, (k + 1) % n * 4
        f += [(a, a + 1, b + 1, b), (a + 2, a, b, b + 2), (a + 1, a + 3, b + 3, b + 1)]
    return mesh(name, v, f, mat)


def bar(x0, y0, x1, y1, w, mat=GOLD, z0=-.16, z1=.03):
    """A bar of a lattice in the floor between two points."""
    l = math.hypot(x1 - x0, y1 - y0) or 1.0
    nx, ny = -(y1 - y0) / l * w / 2, (x1 - x0) / l * w / 2
    v = [(x0 - nx, y0 - ny, z) for z in (z0, z1)] + [(x1 - nx, y1 - ny, z) for z in (z0, z1)] + [(x1 + nx, y1 + ny, z) for z in (z0, z1)] + [(x0 + nx, y0 + ny, z) for z in (z0, z1)]
    return mesh('Gitterstab', v, [(1, 3, 5, 7), (0, 1, 7, 6), (2, 4, 5, 3), (0, 2, 3, 1), (6, 7, 5, 4)], mat)


def border(a, b, w=.07):
    """A line of gold let into the outer edge of a window's frame: it reads as a frame, not as a patch of paving."""
    for x0, y0, x1, y1 in ((-a, -b, a, -b + w), (-a, b - w, a, b), (-a, -b + w, -a + w, b - w), (a - w, -b + w, a, b - w)):
        span('Goldlinie', x0, y0, -.05, x1, y1, .042, GOLD)


def glass(a, b):
    """The pane one walks on, a hand under the bars; one repeat of its picture on 4 m."""
    return card('Glas', [(-a, -b, -.02), (a, -b, -.02), (a, b, -.02), (-a, b, -.02)], GLASS, ((0, 0), (a / 2, 0), (a / 2, b / 2), (0, b / 2)))


def floor_windows():
    """Windows in the floor (user 24.12.2026: more depth): one walks on glass between golden bars and sees the city
    below. The map cuts the ground under them (MapGen panes); their frame covers the edge of the cut."""
    # round, 6 m: a sun of bars in a stone square
    start()
    n, R, A = 32, 2.72, 3.1
    v, f = [], []
    for k in range(n):                                    # the corners of the square between the circle and its sides
        a = k * math.tau / n
        c, sn = math.cos(a), math.sin(a)
        q = A / max(abs(c), abs(sn))
        v += [(c * R, sn * R, .03), (c * q, sn * q, .03), (c * R, sn * R, -.5)]
    for k in range(n):
        a, b = k * 3, (k + 1) % n * 3
        f += [(a, a + 1, b + 1, b), (a + 2, a, b, b + 2)]
    mesh('Fensterrahmen', v, f, SLAB)
    border(A, A)
    flat_ring('Goldring', R - .2, R + .04, -.3, .05, GOLD)
    flat_ring('Goldring', 1.28, 1.44, -.18, .035, GOLD, 24)
    flat_ring('Sonnenscheibe', .34, .56, -.18, .035, GOLD, 16)
    for k in range(8):
        a = k * math.tau / 8
        r0, r1 = .5 if k % 2 == 0 else 1.4, R - .1
        bar(math.cos(a) * r0, math.sin(a) * r0, math.cos(a) * r1, math.sin(a) * r1, .09)
    for k in range(8):                                    # pointed arches between the rays
        a, b, c = k * math.tau / 8, (k + 1) * math.tau / 8, (k + .5) * math.tau / 8
        for q in (a, b):
            bar(math.cos(q) * 1.9, math.sin(q) * 1.9, math.cos(c) * (R - .25), math.sin(c) * (R - .25), .06)
    glass(R, R)
    finish('bodenfenster_rund', ground=False, block=False, limit=2200, note='Rundes Fenster im Boden, 6,2 x 6,2 m: begehbares Glas zwischen goldenen Strahlen, Rahmen aus Stein; die Karte schneidet den Boden darunter aus.')
    # long, 4 x 8 m: panes of a metre and a row of diamonds
    start()
    for x0, y0, x1, y1 in ((-2.1, -4.1, 2.1, -3.72), (-2.1, 3.72, 2.1, 4.1), (-2.1, -3.72, -1.72, 3.72), (1.72, -3.72, 2.1, 3.72)):
        span('Fensterrahmen', x0, y0, -.5, x1, y1, .03, SLAB)
    for x0, y0, x1, y1 in ((-1.74, -3.74, 1.74, -3.6), (-1.74, 3.6, 1.74, 3.74), (-1.74, -3.6, -1.6, 3.6), (1.6, -3.6, 1.74, 3.6)):
        span('Goldrand', x0, y0, -.3, x1, y1, .045, GOLD)
    border(2.1, 4.1)
    for i in range(1, 4):
        bar(-1.6, -3.6 + i * 1.8, 1.6, -3.6 + i * 1.8, .1)
    for i in range(4):
        y0 = -3.6 + i * 1.8
        for p, q in (((-1.6, y0 + .9), (0, y0)), ((0, y0), (1.6, y0 + .9)), ((1.6, y0 + .9), (0, y0 + 1.8)), ((0, y0 + 1.8), (-1.6, y0 + .9))):
            bar(*p, *q, .07)
        flat_ring('Knauf', .04, .2, -.14, .035, GOLD, 10, y0 + .9)
    glass(1.74, 3.74)
    finish('bodenfenster_lang', ground=False, block=False, limit=2200, note='Langes Fenster im Boden, 4,2 x 8,2 m (entlang Y): begehbares Glas zwischen goldenen Rauten.')
    # square, 4 x 4 m: a star of eight points
    start()
    for x0, y0, x1, y1 in ((-2.1, -2.1, 2.1, -1.72), (-2.1, 1.72, 2.1, 2.1), (-2.1, -1.72, -1.72, 1.72), (1.72, -1.72, 2.1, 1.72)):
        span('Fensterrahmen', x0, y0, -.5, x1, y1, .03, SLAB)
    for x0, y0, x1, y1 in ((-1.74, -1.74, 1.74, -1.6), (-1.74, 1.6, 1.74, 1.74), (-1.74, -1.6, -1.6, 1.6), (1.6, -1.6, 1.74, 1.6)):
        span('Goldrand', x0, y0, -.3, x1, y1, .045, GOLD)
    border(2.1, 2.1)
    for turn in (0, 45):
        pts = [(1.24 * math.cos(math.radians(turn + 45 + 90 * k)), 1.24 * math.sin(math.radians(turn + 45 + 90 * k))) for k in range(4)]
        for k in range(4):
            bar(*pts[k], *pts[(k + 1) % 4], .08)
    for k in range(8):
        a = math.radians(45 * k)
        q = 1.62 / max(abs(math.cos(a)), abs(math.sin(a)))
        bar(math.cos(a) * 1.24, math.sin(a) * 1.24, math.cos(a) * q, math.sin(a) * q, .07)
    flat_ring('Mitte', .34, .5, -.16, .035, GOLD, 16)
    glass(1.74, 1.74)
    finish('bodenfenster_stern', ground=False, block=False, limit=2200, note='Quadratisches Fenster im Boden, 4,2 x 4,2 m: begehbares Glas, ein goldener Stern mit acht Spitzen.')
    for name, mat, r in (('mosaik_sonne', MOSAIC_SUN, 2.6), ('mosaik_nacht', MOSAIC_NIGHT, 2.6)):
        start()
        card('Mosaik', [(-r, -r, .015), (r, -r, .015), (r, r, .015), (-r, r, .015)], mat)
        finish(name, ground=False, block=False, note='Rundes Mosaik im Pflaster, 5,2 m, abgetreten, flach.')


def frond(x, y, z, turn, length, wide, rise, droop, rng):
    """One leaf of a palm: a strip of four pieces that rises a little and bends down, a shallow V across."""
    c, sn = math.cos(turn), math.sin(turn)
    v, uv, f = [], [], []
    n = 5
    for i in range(n + 1):
        t = i / n
        r = length * (t - .10 * t * t)
        h = rise * math.sin(t * math.pi * .55) - droop * t ** 2.2
        w = wide / 2
        for side, dz in ((-1, -.16), (0, .02), (1, -.16)):
            v.append((x + c * r - sn * side * w, y + sn * r + c * side * w, z + h + dz * wide * (1 if side else 0)))
            uv.append((t, .5 + side * .5))
    for i in range(n):
        a = i * 3
        f += [(a, a + 3, a + 4, a + 1), (a + 1, a + 4, a + 5, a + 2)]
    ob = mesh('Palmwedel', v, f, FROND)
    lay = ob.data.uv_layers.active.data
    for loop in ob.data.loops:
        lay[loop.index].uv = uv[loop.vertex_index]
    return ob


def palm(x, y, z, h, seed, leaves=10, size=2.3):
    """A date palm: a trunk that leans a little, a crown of fronds in two rows, dates below them."""
    rng = Random(seed)
    lean, turn = rng.uniform(.25, .6), rng.uniform(0, math.tau)
    px, py, pz = x, y, z
    for i in range(5):
        t = (i + 1) / 5
        nx, ny, nz = x + math.cos(turn) * lean * t * t, y + math.sin(turn) * lean * t * t, z + h * t
        rod('Palmstamm', (px, py, pz), (nx, ny, nz + .04), .2 - .02 * i, TRUNK, 8, r1=.18 - .02 * i)
        px, py, pz = nx, ny, nz
    for k in range(leaves):
        a = k * math.tau / leaves + rng.uniform(-.15, .15)
        low = k % 2 == 1
        frond(px, py, pz, a, size * rng.uniform(.9, 1.08), size * .46, .75 if not low else .35, .9 if not low else 1.25, rng)
    for k in range(4):
        a = k * math.tau / 4 + .4
        blob('Datteln', (px + math.cos(a) * .26, py + math.sin(a) * .26, pz - .32), .16, CLAY, 1, (1, 1, 1.6))


def shrub(x, y, z, s, seed):
    rng = Random(seed)
    for k in range(7):
        frond(x, y, z, k * math.tau / 7 + rng.uniform(-.2, .2), s * rng.uniform(.8, 1.1), s * .44, s * .55, s * .45, rng)


def green():
    """Water and green on the squares: a basin with a fountain, palms in stone planters, a bed of shrubs."""
    start()
    A, B = 2.8, 1.6
    for x0, y0, x1, y1 in ((-A, -B, A, -B + .34), (-A, B - .34, A, B), (-A, -B + .34, -A + .34, B - .34), (A - .34, -B + .34, A, B - .34)):
        span('Beckenrand', x0, y0, 0, x1, y1, .5, QUADER, wear=.02)
    for x0, y0, x1, y1 in ((-A - .05, -B - .05, A + .05, -B + .12), (-A - .05, B - .12, A + .05, B + .05), (-A - .05, -B + .12, -A + .12, B - .12), (A - .12, -B + .12, A + .05, B - .12)):
        span('Beckenkante', x0, y0, .5, x1, y1, .57, GOLD)
    card('Wasser', [(-A + .3, -B + .3, .36), (A - .3, -B + .3, .36), (A - .3, B - .3, .36), (-A + .3, B - .3, .36)], POOL, ((0, 0), (1.0, 0), (1.0, .55), (0, .55)))
    cyl('Brunnenschaft', 0, 0, .2, 1.05, .2, QUADER, r1=.14, n=8)
    cyl('Brunnenschale', 0, 0, 1.05, 1.28, .22, GOLD, r1=.62, n=14)
    disc('Schalenwasser', 0, 0, 1.24, .54, POOL, 14)
    rng = Random(91)
    for k in range(7):
        x, y = rng.choice((-1, 1)) * rng.uniform(.9, 2.2), rng.uniform(-1.0, 1.0)
        r, t = rng.uniform(.24, .4), rng.uniform(0, math.tau)
        c, sn = math.cos(t) * r * 1.414, math.sin(t) * r * 1.414
        card('Seerose', [(x - c, y - sn, .375 + k * .002), (x + sn, y - c, .375 + k * .002), (x + c, y + sn, .375 + k * .002), (x - sn, y + c, .375 + k * .002)], LILY)
        if k % 3 == 0:
            blob('Lotus', (x, y, .43), .1, RED, 1, (1, 1, .8))
    light('licht_pflanze', (0, 0, 1.0))
    finish('wasserbecken', limit=1500, note='Wasserbecken mit goldener Schale und Seerosen, 5,6 x 3,2 m, 1,3 m hoch; das Wasser leuchtet türkis.')
    for k, (h, seed, size) in enumerate(((3.9, 92, 2.4), (3.1, 93, 2.1))):
        start()
        cyl('Kuebel', 0, 0, 0, .62, .82, QUADER, r1=.95, n=8)
        flat_ring('Kuebelrand', .74, .98, .5, .68, GOLD, 8)
        disc('Erde', 0, 0, .58, .8, SAND, 8)
        palm(0, 0, .5, h, seed, size=size)
        shrub(.35, -.25, .55, .75, seed + 10)
        finish(f'palme_{k + 1}', limit=2500, note=f'Dattelpalme in einem Steinkübel, {h + 1.2:.1f} m hoch, Krone {2 * size:.1f} m breit (Rolle ueberhang).')
    start()
    for x0, y0, x1, y1 in ((-2, -.6, 2, -.38), (-2, .38, 2, .6), (-2, -.38, -1.78, .38), (1.78, -.38, 2, .38)):
        span('Beet', x0, y0, 0, x1, y1, .52, WALL, wear=.02)
    span('Beetkante', -2.04, -.64, .46, 2.04, -.52, .54, GOLD)
    card('Erde', [(-1.8, -.4, .44), (1.8, -.4, .44), (1.8, .4, .44), (-1.8, .4, .44)], SAND)
    for i in range(5):
        shrub(-1.45 + i * .72, Random(i).uniform(-.08, .08), .42, .85 + .2 * (i % 2), 95 + i)
    finish('pflanzbeet', limit=2000, note='Steinbeet mit niedrigen Palmbüschen, 4 x 1,2 m, 1,1 m hoch.')


JOBS = [('platz', floor_windows), ('gruen', green), ('bloecke', blocks), ('klippen', cliffs), ('bruecken', bridges), ('haeuser', houses), ('saeulen', columns), ('statuen', statues),
        ('dinge', things), ('sand', sand), ('pyramide', pyramid), ('tiefe', deep_city), ('innen', inside), ('kanten', edges), ('strasse', street), ('fundorte', sites), ('rand', rim_rocks)]


def main():
    argv = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
    only = argv[argv.index('--only') + 1:] if '--only' in argv else None
    kit.reset()
    materials()
    for key, fn in JOBS:
        if only and key not in only:
            continue
        fn()
    total = sum(t for _, t in w.DONE)
    print(f'PASS BAUSATZ {len(w.DONE)} Teile, {total} Dreiecke')


if __name__ == '__main__':
    main()
