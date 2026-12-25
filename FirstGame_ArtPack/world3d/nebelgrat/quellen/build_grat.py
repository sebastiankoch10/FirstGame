"""The castle on its ridge (Claude, 25.12.2026, world rule WR5): roofed bridges that climb over the gorges, broken
parapets, needles of rock in the sea of clouds, a roofed walk, and three landmarks: the rose window, the empty throne,
the beacon.

  blender -b --factory-startup -P FirstGame_ArtPack/world3d/nebelgrat/quellen/build_grat.py [-- --only NAME ...]

Heights: 0 is the ground a piece stands on. A bridge stands on the middle of its slope (MapRidge.STEP between two rows).
"""
import importlib.util
import math
import sys
from pathlib import Path
from random import Random

ROOT = Path(__file__).resolve().parents[1]
SPEC = importlib.util.spec_from_file_location('tempelteile', ROOT.parent / 'tempel/quellen/build_terrassen_tempel.py')
t = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(t)
w = t.w
w.ROOT = ROOT
w.kit.BASE = ROOT
kit, box, span, cyl, rod, card, blob, mesh, light, rock = w.kit, w.box, w.span, w.cyl, w.rod, w.card, w.blob, w.mesh, w.light, w.rock
smooth = t.smooth
WALL, BLOCK, ROOF, ROCK, WOOD, PLANK, DARK = 'schiefer_mauer', 'schiefer_quader', 'schiefer_dach', 'schiefer_fels', 'esche_holz', 'esche_bretter', 'holz_dunkel'
IRON, BRASS, CLOTH, BANNER, GRASS, WINDOW, EMBER = 'eisen', 'messing', 'indigo_stoff', 'indigo_banner', 'gras_buschel', 'fenster', 'glut'
GLASS, SHINE, WAX, LEAF, BIRCH = 'buntglas', 'rosenschein', 'kerze', 'birke_laub', 'birke_rinde'
CUT, GLOW = {GRASS, SHINE, LEAF}, {WINDOW, EMBER, GLASS, SHINE}
t.PALE, t.WALL, t.DARK, t.TILE, t.BRONZE, t.GRASS = BLOCK, WALL, DARK, ROOF, BRASS, GRASS
STEP = 96 / 48                     # MapRidge.STEP in metres
ONLY = sys.argv[sys.argv.index('--only') + 1:] if '--only' in sys.argv else []


def materials():
    for name in [WALL, BLOCK, ROOF, ROCK, WOOD, PLANK, DARK, IRON, BRASS, CLOTH, BANNER, GRASS, WINDOW, EMBER, GLASS, SHINE, WAX, LEAF, BIRCH]:
        m = kit.material(name, (.5, .5, .5), image=Path('materialien') / name / f'{name}_farbe.png', emission=1.0 if name in GLOW else 0)
        if name in CUT:
            tree = m.node_tree
            tex = next(n for n in tree.nodes if n.type == 'TEX_IMAGE' and n.image.filepath.endswith('_farbe.png'))
            tree.links.new(tex.outputs['Alpha'], tree.nodes['Principled BSDF'].inputs['Alpha'])


def finish(name, **kw):
    kw.setdefault('ground', False)
    kw.setdefault('limit', 12000)
    kw.setdefault('block', False)
    w.finish(name, karte=True, **kw)


def lantern(x, y, z, k=1.0):
    """A hanging lantern: iron cage, lit panes."""
    rod('Kette', (x, y, z), (x, y, z - .35 * k), .02, IRON, 4)
    box('Deckel', (x, y, z - .38 * k), (.34 * k, .34 * k, .07), IRON)
    box('Glas', (x, y, z - .60 * k), (.24 * k, .24 * k, .36 * k), WINDOW)
    box('Boden', (x, y, z - .81 * k), (.30 * k, .30 * k, .06), IRON)
    light('licht_laterne', (x, y, z - .6 * k))


OPEN = {(s, k) for s in (-1, 1) for k in (2, 3, 4, 5)} | {(1, 1), (-1, 6)}


def roof_ns(half, L, z0, rise, slope=None, gone=()):
    """A roof along y in fields of 1.2 m: rafters, slates, their undersides. slope(y) lifts it."""
    slope = slope or (lambda y: 0)
    n = int(round(2 * L / 1.2))
    sl = math.hypot(half, rise)
    for k in range(n + 1):
        y = -L + k * 2 * L / n
        for s in (-1, 1):
            rod('Sparren', (0, y, z0 + rise + slope(y) - .1), (s * half, y, z0 + slope(y) - .1), .07, DARK, 4)
    for k in range(n):
        y0, y1 = -L + k * 2 * L / n, -L + (k + 1) * 2 * L / n
        for s in (-1, 1):
            low = 1.0
            if (s, k) in OPEN:                              # fallen in: whoever fights under it stays in sight
                continue
            if (s, k) in gone:
                low = .45
            q = lambda y, u: (s * half * u, y, z0 + rise * (1 - u) + slope(y))
            a, b = (y0, y1) if s < 0 else (y1, y0)
            card('Schiefer', [q(b, low), q(a, low), q(a, 0), q(b, 0)], ROOF, ((b / 6.5, 1 - sl * low / 6.5), (a / 6.5, 1 - sl * low / 6.5), (a / 6.5, 1), (b / 6.5, 1)))
            card('Unterseite', [(p[0], p[1], p[2] - .07) for p in (q(a, low), q(b, low), q(b, 0), q(a, 0))], PLANK)
    smooth(rod('First', (0, -L, z0 + rise + slope(-L)), (0, L, z0 + rise + slope(L)), .10, IRON, 6))


def bruecke():
    """The bridge of an opening (it runs north and south and climbs one step to the north): stone arches from the gorge,
    a deck of slabs in low steps, parapets, a roof of slate on posts of ash over its middle, four lanterns."""
    w.start()
    r = Random(21)
    L, H, G = 6.2, 3.95, 4.8
    lift = lambda y: STEP * max(-.5, min(.5, y / (2 * G)))
    y = -L
    while y < L - .01:
        d = min(.62, L - y)
        x = -H
        while x < H - .01:
            wd = min(r.uniform(1.3, 2.4), H - x)
            if H - x - wd < .7:
                wd = H - x
            box('Stufe', (x + wd / 2, y + d / 2, lift(y + d / 2) - .17 + r.uniform(-.012, .012)), (wd - .025, d - .02, .4), BLOCK, .025)
            x += wd
        y += d
    for k in range(8):                                      # the body under the deck, in pieces that climb with it
        y0, y1 = -L + k * 2 * L / 8, -L + (k + 1) * 2 * L / 8
        span('Kern', -H + .05, y0, lift((y0 + y1) / 2) - 1.3, H - .05, y1, lift((y0 + y1) / 2) - .3, WALL)
    for y in (-5.3, 0, 5.3):                                # piers that go down into the clouds
        for z0, z1, g in ((-7, -1.2, 0), (-15, -7, .5)):
            span('Pfeiler', -H + .1 - g, y - .8 - g, z0 + lift(y), H - .1 + g, y + .8 + g, z1 + lift(y), WALL, .05)
        span('Kaempfer', -H - .1, y - .98, lift(y) - 3.2, H + .1, y + .98, lift(y) - 2.95, BLOCK, .04)
    for c in (-2.65, 2.65):                                 # two arches a side
        for s in (-1, 1):
            q = 1.85
            for k in range(9):
                a0, a1 = math.pi * k / 9, math.pi * (k + 1) / 9
                p0, p1 = (c + q * math.cos(a0), -3.0 + 1.5 * math.sin(a0)), (c + q * math.cos(a1), -3.0 + 1.5 * math.sin(a1))
                X = s * (H + .02)
                pts = [(X, p0[0], p0[1] + lift(c)), (X, p1[0], p1[1] + lift(c)), (X, p1[0], lift(c) - .9), (X, p0[0], lift(c) - .9)]
                card('Bogen', pts if s < 0 else pts[::-1], WALL)
                rod('Bogenstein', (X, p0[0], p0[1] + lift(c)), (X, p1[0], p1[1] + lift(c)), .14, BLOCK, 5)
    for s in (-1, 1):
        for k in range(12):
            y0 = -6.0 + k
            hi = .72 if k % 2 else .98                       # merlons
            if (s, k) in {(1, 3), (-1, 8)}:
                hi = .2
            span('Bruestung', min(s * H, s * (H + .42)), y0 + .01, lift(y0 + .5) - .5, max(s * H, s * (H + .42)), y0 + .99, lift(y0 + .5) + hi, WALL, .04)
        for y in (-3.6, -1.2, 1.2, 3.6):
            box('Pfosten', (s * (H + .18), y, lift(y) + 1.95), (.26, .26, 3.3), WOOD, .02)
            rod('Kopfband', (s * (H + .18), y, lift(y) + 2.7), (s * (H - .8), y, lift(y) + 3.5), .07, WOOD, 4)
        rod('Rahm', (s * (H + .18), -4.4, lift(-4.4) + 3.6), (s * (H + .18), 4.4, lift(4.4) + 3.6), .14, WOOD, 6)
        lantern(s * (H - .55), -4.3, lift(-4.3) + 3.3)
        lantern(s * (H - .55), 4.3, lift(4.3) + 3.3)
    for y in (-3.6, -1.2, 1.2, 3.6):
        rod('Zange', (-H - .2, y, lift(y) + 3.6), (H + .2, y, lift(y) + 3.6), .10, WOOD, 6)
    roof_ns(4.75, 4.8, 3.65, 1.9, lift, {(-1, 1), (1, 6)})
    finish('gratbruecke', limit=22000)


def kanten():
    """The broken edge of a court over the clouds, 4 m: a parapet of the castle (a whole, b fallen, c only stones)."""
    for name, seed in (('gratkante_a', 31), ('gratkante_b', 32), ('gratkante_c', 33)):
        w.start()
        r = Random(seed)
        for k in range(4):
            x0 = -2 + k
            hi = {'a': .95 if k % 2 else .7, 'b': (.9, .55, .2, 0)[k], 'c': 0}[name[-1]]
            if hi:
                span('Bruestung', x0 + .01, -.22, -.6, x0 + .99, .24, hi + r.uniform(-.04, .04), WALL, .05)
                box('Deckstein', (x0 + .5, .01, hi + .06), (.98, .58, .14), BLOCK, .03, (0, r.uniform(-3, 3), 0))
        for k in range({'a': 1, 'b': 4, 'c': 6}[name[-1]]):
            s = r.uniform(.22, .5)
            box('Brocken', (r.uniform(-1.9, 1.9), r.uniform(-.2, .7), s * .3), (s * 1.5, s, s * .8), WALL, .04, (r.uniform(-20, 20), r.uniform(-20, 20), r.uniform(0, 180)))
        for k in range(3):
            t.tuft(r.uniform(-1.8, 1.8), r.uniform(.35, .7), 0, r.uniform(.5, .8), seed + k)
        finish(name)


def needle(x, y, z0, z1, r0, r1, seed, n=9, rows=7):
    """A needle of rock, faceted, narrowing upward with ledges."""
    r = Random(seed)
    prof = []
    for k in range(rows + 1):
        u = k / rows
        rad = r0 + (r1 - r0) * u ** .7
        prof.append((z0 + (z1 - z0) * u, rad * (1 + (.14 if k % 2 else -.06)), r.uniform(-.25, .25) * r1, r.uniform(-.25, .25) * r1))
    v = [(x + ox + R * (1 + r.uniform(-.13, .13)) * math.cos(math.tau * q / n), y + oy + R * (1 + r.uniform(-.13, .13)) * math.sin(math.tau * q / n), z) for z, R, ox, oy in prof for q in range(n)]
    f = [(j * n + q, j * n + (q + 1) % n, (j + 1) * n + (q + 1) % n, (j + 1) * n + q) for j in range(rows) for q in range(n)] + [tuple(range(rows * n, (rows + 1) * n))]
    mesh('Nadel', v, f, ROCK)


def birch(x, y, z, k, seed):
    """A small birch bent by the wind."""
    r = Random(seed)
    lean = .35 * k
    smooth(kit.tube('Stamm', [(x, y, z - .2), (x + lean * .4, y, z + 1.2 * k), (x + lean, y, z + 2.4 * k)], [.09 * k, .07 * k, .03 * k], BIRCH, n=6))
    for q in range(6):
        a, h = r.uniform(0, math.tau), r.uniform(1.3, 2.6) * k
        s = r.uniform(.6, .9) * k
        cx, cy = x + lean * h / (2.4 * k) + math.cos(a) * .35 * k, y + math.sin(a) * .35 * k
        card('Laub', [(cx - s, cy - s * .3, z + h - s * .6), (cx + s, cy + s * .3, z + h - s * .6), (cx + s, cy + s * .5, z + h + s * .6), (cx - s, cy, z + h + s * .6)], LEAF)


def nadeln():
    for name, seed, h, r0, r1 in (('felsnadel_a', 41, 13.0, 4.2, 2.0), ('felsnadel_b', 42, 10.5, 3.4, 1.3)):
        w.start()
        r = Random(seed)
        needle(0, 0, 0, h, r0, r1, seed)
        needle(r0 * .8, -r0 * .3, 0, h * .55, r0 * .5, r0 * .2, seed + 7, 7, 5)
        for k in range(5):
            a = r.uniform(0, math.tau)
            t.tuft(math.cos(a) * r1 * .5, math.sin(a) * r1 * .5, h - .05, .9, seed + k)
        birch(0, 0, h, 1.2, seed)
        birch(-r1 * .4, .2, h, .85, seed + 1)
        finish(name)
    w.start()                                               # a needle with a watch tower that still shows a light
    needle(0, 0, 0, 11.0, 4.6, 2.6, 43)
    cyl('Turm', 0, 0, 10.6, 15.4, 1.7, WALL, 1.5, 12)
    cyl('Kranz', 0, 0, 15.4, 15.8, 1.85, BLOCK, 1.85, 12)
    cyl('Dach', 0, 0, 15.8, 19.2, 2.15, ROOF, 0, 12)
    for a, z in ((-90, 13.6), (-150, 12.2), (-30, 14.2)):
        c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
        R = 1.66
        px, py = -s * .27, c * .27
        card('Fenster', [(c * R - px, s * R - py, z), (c * R + px, s * R + py, z), (c * (R - .03) + px, s * (R - .03) + py, z + .95), (c * (R - .03) - px, s * (R - .03) - py, z + .95)], WINDOW)
    rod('Fahne', (0, 0, 19.0), (0, 0, 21.0), .05, IRON, 5)
    card('Tuch', [(0, 0, 19.8), (1.5, -.2, 19.7), (1.5, -.2, 20.6), (0, 0, 20.8)], CLOTH)
    birch(2.1, -.6, 10.9, .9, 44)
    light('licht_laterne', (0, -1.9, 14.0))
    finish('nadelturm')


def wehrgang():
    """A roofed walk over a way (it runs north and south): posts of ash, a roof of slate, shields of planks, lanterns."""
    w.start()
    for s in (-1, 1):
        for y in (-3.9, -1.3, 1.3, 3.9):
            box('Stein', (s * 2.95, y, .15), (.6, .6, .5), BLOCK, .04)
            box('Pfosten', (s * 2.95, y, 1.95), (.3, .3, 3.4), WOOD, .03)
            rod('Kopfband', (s * 2.95, y, 2.7), (s * 2.1, y, 3.5), .07, WOOD, 4)
        rod('Rahm', (s * 2.95, -4.4, 3.6), (s * 2.95, 4.4, 3.6), .14, WOOD, 6)
        for y in (-2.6, 2.6):
            span('Schirm', s * 2.95 - .05, y - 1.1, .55, s * 2.95 + .05, y + 1.1, 1.35, PLANK, .02)
    for y in (-3.9, -1.3, 1.3, 3.9):
        rod('Zange', (-3.1, y, 3.6), (3.1, y, 3.6), .10, WOOD, 6)
    lantern(0, -3.9, 3.55)
    lantern(0, 1.3, 3.55)
    roof_ns(3.6, 4.8, 3.65, 1.7, None, {(-1, 1), (1, 6)})
    finish('wehrgang')


def rosenfenster():
    """The west front of the fallen chapel: a wall with the great rose window, its buttresses, broken shoulders; the
    window faces south, its light lies on the floor before it (rosenlicht)."""
    w.start()
    r = Random(61)
    R, cz = 2.7, 4.9
    n = 32
    out = []                                                # the outline of the wall seen from the south: x, z
    for k in range(n + 1):
        a = math.tau * k / n
        c, s = math.cos(a), math.sin(a)
        X = 4.6 if c > 0 else -4.6
        m = min(4.4 / max(abs(c), 1e-3), (4.9 if s < 0 else 4.4) / max(abs(s), 1e-3))
        out.append((c * m, cz + s * m))
    for k in range(n):
        a0, a1 = math.tau * k / n, math.tau * (k + 1) / n
        i0, i1 = (R * math.cos(a0), cz + R * math.sin(a0)), (R * math.cos(a1), cz + R * math.sin(a1))
        o0, o1 = out[k], out[k + 1]
        drop = lambda p: (p[0], p[1] - (r.uniform(.2, 1.1) if p[1] > 8.6 and abs(p[0]) > 1.2 else 0))
        o0, o1 = drop(o0), drop(o1)
        for y, flip in ((-.45, False), (.45, True)):
            pts = [(i0[0], y, i0[1]), (o0[0], y, o0[1]), (o1[0], y, o1[1]), (i1[0], y, i1[1])]
            f = card('Mauer', pts if not flip else pts[::-1], WALL)
            uv = f.data.uv_layers.active.data
            for loop in f.data.loops:
                co = f.data.vertices[loop.vertex_index].co
                uv[loop.index].uv = (co.x / 6.5, co.z / 6.5)
        mesh('Laibung', [(i0[0], -.45, i0[1]), (i1[0], -.45, i1[1]), (i1[0], .45, i1[1]), (i0[0], .45, i0[1])], [(0, 1, 2, 3)], BLOCK)
        mesh('Krone', [(o0[0], -.45, o0[1]), (o0[0], .45, o0[1]), (o1[0], .45, o1[1]), (o1[0], -.45, o1[1])], [(0, 1, 2, 3)], BLOCK)
        for rr, th in ((R + .16, .2), (R * .5, .07), (R * .8, .07)):
            rod('Masswerk', (rr * math.cos(a0), -.5 if rr > R else -.14, cz + rr * math.sin(a0)), (rr * math.cos(a1), -.5 if rr > R else -.14, cz + rr * math.sin(a1)), th, BLOCK, 5)
    for k in range(8):
        a = math.tau * k / 8
        rod('Speiche', (.55 * math.cos(a), -.14, cz + .55 * math.sin(a)), (R * math.cos(a), -.14, cz + R * math.sin(a)), .07, BLOCK, 5)
    for y, flip in ((-.06, False), (.06, True)):
        card('Rose', [(-R, y, cz - R), (R, y, cz - R), (R, y, cz + R), (-R, y, cz + R)] if not flip else [(R, y, cz - R), (-R, y, cz - R), (-R, y, cz + R), (R, y, cz + R)], GLASS)
    for s in (-1, 1):
        for z0, z1, d in ((0, 3.2, 1.5), (3.2, 6.2, 1.0), (6.2, 8.4 if s > 0 else 7.2, .6)):
            span('Strebe', s * 4.5 - .55, -.4 - d, z0 - .2, s * 4.5 + .55, .5, z1, WALL, .06)
            box('Abdeckung', (s * 4.5, -.4 - d / 2, z1 + .05), (1.25, d + .5, .16), BLOCK, .03, (8, 0, 0))
        cyl('Fiale', s * 4.5, -.1, 8.4 if s > 0 else 7.2, 10.2 if s > 0 else 8.2, .42, BLOCK, .0 if s > 0 else .3, 8)
    span('Sockel', -4.6, -.7, -.2, 4.6, .7, .5, BLOCK, .05)
    for k in range(10):
        s = r.uniform(.25, .7)
        box('Brocken', (r.uniform(-5, 5), r.uniform(-2.2, -1.0), s * .3), (s * 1.5, s, s * .8), WALL, .05, (r.uniform(-25, 25), r.uniform(-25, 25), r.uniform(0, 180)))
    for k in range(5):
        cyl('Kerze', -2.2 + k * 1.1, -1.0 + .15 * (k % 2), .5 if False else 0, .28 + .1 * (k % 3), .07, WAX, .06, 7)
    light('licht_kerze', (0, -1.1, .6))
    finish('rosenfenster', block=True)
    w.start()                                               # its light on the floor, longer than it is wide
    card('Rosenlicht', [(-2.9, -4.2, .03), (2.9, -4.2, .03), (2.9, 4.2, .03), (-2.9, 4.2, .03)], SHINE)
    finish('rosenlicht')


def thron():
    """The empty throne of the king who is missing: three steps, a seat four metres high, his cloak over it, his crown
    hung on the arm, candles someone still lights."""
    w.start()
    r = Random(71)
    for k, (a, b) in enumerate(((4.6, 3.8), (3.8, 3.1), (3.0, 2.4))):
        span('Stufe', -a, -b, k * .4 - .2, a, b * .8, (k + 1) * .4, BLOCK, .05)
    z = 1.2
    span('Sitz', -1.35, -1.1, z, 1.35, 1.3, z + 1.5, WALL, .06)
    span('Sitzplatte', -1.5, -1.25, z + 1.5, 1.5, 1.2, z + 1.72, BLOCK, .04)
    for s in (-1, 1):
        span('Lehne', s * 1.6 - .32, -1.2, z, s * 1.6 + .32, 1.4, z + 2.7, WALL, .06)
        box('Armplatte', (s * 1.6, -.0, z + 2.78), (.86, 2.8, .2), BLOCK, .05)
        smooth(blob('Knauf', (s * 1.6, -1.25, z + 2.95), .3, BRASS, 2))
        span('Pfeiler', s * 1.75 - .35, 1.0, z, s * 1.75 + .35, 1.8, z + 6.4, BLOCK, .05)
        cyl('Spitze', s * 1.75, 1.4, z + 6.4, z + 7.9, .42, ROOF, 0, 8)
    span('Ruecken', -1.6, 1.1, z, 1.6, 1.65, z + 5.6, WALL, .05)
    mesh('Giebel', [(-1.6, 1.1, z + 5.6), (1.6, 1.1, z + 5.6), (0, 1.1, z + 7.6), (-1.6, 1.65, z + 5.6), (1.6, 1.65, z + 5.6), (0, 1.65, z + 7.6)], [(0, 1, 2), (4, 3, 5), (1, 4, 5, 2), (3, 0, 2, 5)], WALL)
    card('Rose', [(-.75, 1.04, z + 5.0), (.75, 1.04, z + 5.0), (.75, 1.04, z + 6.5), (-.75, 1.04, z + 6.5)], GLASS)
    card('Banner', [(-1.05, 1.03, z + 1.8), (1.05, 1.03, z + 1.8), (1.05, 1.03, z + 4.7), (-1.05, 1.03, z + 4.7)], BANNER)
    pts = [(-.2, 1.0, z + 3.3), (.0, .2, z + 1.80), (.1, -1.0, z + 1.80), (.15, -1.32, z + 1.5), (.25, -1.42, z + .3), (.4, -2.2, z + .08), (.6, -3.0, z - .32), (.8, -3.7, z - .75)]
    for a, b in zip(pts, pts[1:]):                           # the cloak runs over the seat and down the steps
        mesh('Mantel', [(a[0] - .85, a[1], a[2]), (a[0] + .85, a[1], a[2]), (b[0] + .9, b[1], b[2]), (b[0] - .9, b[1], b[2])], [(3, 2, 1, 0), (0, 1, 2, 3)], CLOTH)
    cx, cy, cz = 1.6, -1.35, z + 2.72                        # the crown hangs askew on the knob
    n = 10
    for k in range(n):
        a0, a1 = math.tau * k / n, math.tau * (k + 1) / n
        P = lambda a: (cx + .46 * math.cos(a), cy + .46 * math.sin(a), cz + .16 * math.cos(a))
        rod('Reif', P(a0), P(a1), .07, BRASS, 6)
        p = P(a0)
        rod('Zacke', p, (p[0] * 1.0, p[1], p[2] + (.42 if k % 2 else .28)), .06, BRASS, 5, .01)
    for k in range(14):
        a = math.pi * (1.08 + .84 * k / 13)
        x, y = 4.0 * math.cos(a), 3.2 * math.sin(a)
        if abs(x) < 1.0:
            continue
        h = r.uniform(.2, .55)
        cyl('Kerze', x, y, .4, .4 + h, .09, WAX, .08, 7)
        smooth(blob('Flamme', (x, y, .4 + h + .1), .06, EMBER, 1, (1, 1, 1.8)))
    light('licht_kerze', (-2.8, -2.4, 1.0))
    light('licht_kerze', (2.8, -2.4, 1.0))
    finish('koenigsthron', block=True)


def leuchtfeuer():
    """The beacon of the pass: a round tower with an outer stair, a great basket of fire over its battlements."""
    w.start()
    r = Random(81)
    smooth(cyl('Fuss', 0, 0, -.2, 1.0, 3.0, ROCK, 2.7, 14))
    cyl('Turm', 0, 0, .8, 7.0, 2.45, WALL, 2.2, 16)
    for z in (2.9, 5.0):
        cyl('Band', 0, 0, z, z + .2, 2.5, BLOCK, 2.48, 16)
    cyl('Kranz', 0, 0, 7.0, 7.5, 2.4, BLOCK, 2.75, 16)
    for k in range(10):
        a = math.tau * k / 10
        box('Zinne', (2.55 * math.cos(a), 2.55 * math.sin(a), 7.9), (.45, .85, .9), WALL, .05, (0, 0, math.degrees(a)))
    for k in range(20):                                     # the stair winds up its south side
        a = math.radians(200 + k * 11)
        box('Stufe', (3.0 * math.cos(a), 3.0 * math.sin(a), .2 + k * .34), (1.25, .62, .16), BLOCK, .02, (0, 0, math.degrees(a)))
    for k in range(8):
        a = math.tau * k / 8
        rod('Korb', (.7 * math.cos(a), .7 * math.sin(a), 7.5), (1.35 * math.cos(a), 1.35 * math.sin(a), 9.2), .07, IRON, 5)
    for z, R in ((8.1, .98), (8.7, 1.2), (9.2, 1.37)):
        for k in range(12):
            a0, a1 = math.tau * k / 12, math.tau * (k + 1) / 12
            rod('Reif', (R * math.cos(a0), R * math.sin(a0), z), (R * math.cos(a1), R * math.sin(a1), z), .05, IRON, 4)
    smooth(blob('Glut', (0, 0, 8.8), .95, EMBER, 2, (1, 1, .55)))
    for k in range(6):
        a = r.uniform(0, math.tau)
        rod('Scheit', (.9 * math.cos(a), .9 * math.sin(a), 8.9), (-.4 * math.cos(a), -.4 * math.sin(a), 9.7), .12, DARK, 6)
    for a, z in ((-90, 3.5), (-60, 5.6)):
        c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
        R, px, py = 2.42, -math.sin(math.radians(a)) * .28, math.cos(math.radians(a)) * .28
        card('Fenster', [(c * R - px, s * R - py, z), (c * R + px, s * R + py, z), (c * (R - .04) + px, s * (R - .04) + py, z + 1.0), (c * (R - .04) - px, s * (R - .04) - py, z + 1.0)], WINDOW)
    light('licht_feuer', (0, 0, 9.4))
    finish('leuchtfeuer', block=True)


PARTS = [bruecke, kanten, nadeln, wehrgang, rosenfenster, thron, leuchtfeuer]
materials()
for part in PARTS:
    if ONLY and part.__name__ not in ONLY:
        continue
    part()
    print('GEBAUT', part.__name__)
