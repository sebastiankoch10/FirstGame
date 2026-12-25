"""The ring of islands of the sunken temple (Claude, 25.12.2026, world rule WR5): causeways, coral trees, shell lanterns,
three landmarks, and the drowned city that lies in the channels and the lagoon.

  blender -b --factory-startup -P FirstGame_ArtPack/world3d/level2/quellen/build_inseln.py [-- --only NAME ...]

Heights: 0 is the ground a piece stands on; the drowned ones stand on the ground of the sea (MapIsles.fall: 4 m under
the floor in a channel, 7.7 m in the lagoon; the water stands 0.2 m over the floor).
"""
import importlib.util
import math
import sys
from pathlib import Path
from random import Random

ROOT = Path(__file__).resolve().parents[1]


def load(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


t = load('tempelteile', ROOT.parent / 'tempel/quellen/build_terrassen_tempel.py')
w = t.w
w.ROOT = ROOT
w.kit.BASE = ROOT
kit, box, span, cyl, rod, card, blob, mesh, light = w.kit, w.box, w.span, w.cyl, w.rod, w.card, w.blob, w.mesh, w.light
smooth, lathe = t.smooth, t.lathe

STONE, OLD, PAVE, ROOF, REEF = 'inselstein', 'kalkstein', 'inselpflaster', 'kupferdach', 'riffstein'
CORAL, BARK, REED, KELP, LILY = 'korallenlaub', 'korallenrinde', 'schilfhalme', 'seetang_blatt', 'seerose_blatt'
BEACH, LAMP, WINDOW, BRONZE, WOOD = 'strandgras_blatt', 'laternenglas', 'fensterglut', 'bronze', 'bootsholz'
CUT, GLOW = {CORAL, REED, KELP, LILY, BEACH}, {LAMP, WINDOW}
t.PALE, t.WALL, t.DARK, t.TILE, t.BRONZE, t.SIGN = STONE, STONE, OLD, ROOF, BRONZE, WINDOW


def materials():
    for name in [STONE, OLD, PAVE, ROOF, REEF, CORAL, BARK, REED, KELP, LILY, BEACH, LAMP, WINDOW, BRONZE, WOOD]:
        m = kit.material(name, (.5, .5, .5), image=Path('materialien') / name / f'{name}_farbe.png', emission=1.0 if name in GLOW else 0)
        if name in CUT:
            tree = m.node_tree
            tex = next(n for n in tree.nodes if n.type == 'TEX_IMAGE' and n.image.filepath.endswith('_farbe.png'))
            tree.links.new(tex.outputs['Alpha'], tree.nodes['Principled BSDF'].inputs['Alpha'])


def finish(name, **kw):
    kw.setdefault('ground', False)
    kw.setdefault('limit', 9000)
    kw.setdefault('block', False)
    w.finish(name, karte=True, **kw)


def fan(x, y, z, wide, high, mat, n=3, seed=0, lean=.14):
    """A clump of cards that stand up (reeds, kelp, beach grass)."""
    r = Random(seed)
    for k in range(n):
        a = k * math.pi / n + r.uniform(-.2, .2)
        dx, dy = math.cos(a) * wide / 2, math.sin(a) * wide / 2
        ox, oy = r.uniform(-.2, .2) * wide, r.uniform(-.2, .2) * wide
        card('Halme', [(x + ox - dx, y + oy - dy, z), (x + ox + dx, y + oy + dy, z), (x + ox + dx, y + oy + dy - high * lean, z + high), (x + ox - dx, y + oy - dy - high * lean, z + high)], mat)


def rubble(r, n, x0, x1, y0, y1, z=0, big=.6, mat=STONE):
    for _ in range(n):
        s = r.uniform(.2, big)
        box('Brocken', (r.uniform(x0, x1), r.uniform(y0, y1), z + s * .3), (s * 1.6, s, s * .8), mat, .03, (r.uniform(-20, 20), r.uniform(-20, 20), r.uniform(0, 180)))


# ------------------------------------------------------------------ ways and shores
def steg():
    """The causeway of an opening (it runs north and south): a deck of slabs on three arches, broken railings, shell lamps."""
    w.start()
    r = Random(11)
    L, H = 6.0, 3.95
    y = -L
    while y < L - .01:
        d = min(r.uniform(.8, 1.2), L - y)
        if L - y - d < .4:
            d = L - y
        x = -H
        while x < H - .01:
            wd = min(r.uniform(1.2, 2.1), H - x)
            if H - x - wd < .6:
                wd = H - x
            box('Platte', (x + wd / 2, y + d / 2, -.17 + r.uniform(-.018, .014)), (wd - .03, d - .03, .4), STONE, .03)
            x += wd
        y += d
    span('Kern', -H + .1, -L + .1, -1.0, H - .1, L - .1, -.34, STONE)
    for y in (-3.9, 0, 3.9):
        span('Pfeiler', -H + .2, y - .75, -5.2, H - .2, y + .75, -.9, STONE, .05)
        for s in (-1, 1):
            mesh('Eisbrecher', [(s * (H - .25), y - .75, -5.2), (s * (H + .7), y, -5.2), (s * (H - .25), y + .75, -5.2), (s * (H - .25), y - .75, -1.0), (s * (H + .5), y, -1.0), (s * (H - .25), y + .75, -1.0)],
                 [(0, 1, 4, 3), (1, 2, 5, 4), (3, 4, 5)] if s > 0 else [(1, 0, 3, 4), (2, 1, 4, 5), (5, 4, 3)], STONE)
    for y0, y1 in ((-3.15, -.75), (.75, 3.15)):             # arches between the piers
        for s in (-1, 1):
            n = 7
            c, q = (y0 + y1) / 2, (y1 - y0) / 2
            for k in range(n):
                a0, a1 = math.pi * k / n, math.pi * (k + 1) / n
                P = [(c + q * math.cos(a), -2.3 + 1.2 * math.sin(a)) for a in (a0, a1)]
                xs = (s * (H - .22), s * (H - .1))
                pts = [(xs[1], P[0][0], P[0][1]), (xs[1], P[1][0], P[1][1]), (xs[1], P[1][0], -.9), (xs[1], P[0][0], -.9)]
                card('Bogen', pts if s < 0 else pts[::-1], STONE)
    for s in (-1, 1):
        gone = {2, 7} if s > 0 else {5, 6}
        for k in range(10):
            y0 = -5.0 + k
            if k in gone:
                continue
            span('Bruestung', min(s * (H - .02), s * (H + .34)), y0 + .02, -.5, max(s * (H - .02), s * (H + .34)), y0 + .98, .52 + r.uniform(-.03, .03), STONE, .04)
        for y in (-5.5, 5.5):
            shell_lamp(s * (H + .15), y, 0, 1.0)
    rubble(r, 3, H - .5, H - .1, 1.6, 3.0, 0, .3)
    finish('steg', limit=16000)


def shell_lamp(x, y, z, k):
    """A post of stone, two halves of a shell on it, a warm light between them."""
    box('Fuss', (x, y, z + .12), (.62, .62, .34), STONE, .04)
    smooth(cyl('Pfosten', x, y, z + .2, z + 1.35 * k, .17, STONE, .13, 8))
    lathe('Teller', x, y, [(.13, z + 1.32 * k), (.36, z + 1.42 * k), (.38, z + 1.5 * k)], BRONZE, 10)
    zz = z + 1.5 * k
    smooth(blob('Glas', (x, y, zz + .28), .24, LAMP, 2, (1, 1, 1.1)))
    for s in (-1, 1):                                       # the ribs of the shell stand round the light
        for q in range(5):
            a = math.radians(-60 + q * 30)
            bx, by = x + s * .34 * math.cos(a), y + .34 * math.sin(a)
            rod('Rippe', (bx, by, zz), (x + s * .10 * math.cos(a), y + .10 * math.sin(a), zz + .74), .035, BARK, 5)
    light('licht_laterne', (x, y - .1, zz + .3))


def kleines():
    w.start()
    shell_lamp(0, 0, 0, 1.15)
    fan(.4, -.2, 0, .7, .6, BEACH, 2, 3)
    finish('muschellaterne', block=True)
    w.start()
    for k, (x, y, s) in enumerate(((0, 0, 1.0), (.7, -.4, .8), (-.6, -.5, .85), (-.3, .6, .7))):
        fan(x, y, -.1, 1.5 * s, 1.9 * s, REED, 3, k)
    finish('schilfgruppe')
    w.start()
    fan(0, 0, -.03, .95, .7, BEACH, 3, 5)
    finish('strandgras')
    w.start()
    for k in range(5):
        a = math.tau * k / 5
        fan(math.cos(a) * 1.0, math.sin(a) * .9, -.1, 1.5, 2.6 + .5 * (k % 3), KELP, 3, 20 + k, .05)
    finish('seetang')
    w.start()
    r = Random(8)
    for x, y, s in ((0, 0, 1.0), (1.35, .5, .75), (-1.1, .9, .62), (.4, -1.25, .55), (-1.3, -.7, .8)):
        a = r.uniform(0, math.tau)
        P = [(x + s * .75 * (cx * math.cos(a) - cy * math.sin(a)), y + s * .75 * (cx * math.sin(a) + cy * math.cos(a)), r.uniform(.0, .02)) for cx, cy in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        card('Blatt', P, LILY)
    finish('seerosen')
    w.start()                                              # slabs of an old quay that slid into the water
    r = Random(12)
    for k in range(3):
        for q in range(3):
            if (k, q) in ((2, 0), (2, 2)):
                continue
            box('Uferplatte', (-1.5 + q * 1.5 + r.uniform(-.1, .1), .6 - k * 1.05, .02 - k * .24), (1.42, 1.0, .34), PAVE, .04, (8 + k * 4, r.uniform(-5, 5), r.uniform(-6, 6)))
    fan(1.9, .2, -.05, .8, .7, BEACH, 2, 9)
    finish('uferplatten')


def boot():
    """A small wooden boat with a lamp at its bow."""
    w.start()
    n, L = 9, 2.1
    ring = []
    for k in range(n):
        u = k / (n - 1) * 2 - 1
        half = .62 * (1 - abs(u) ** 2.4) + .03
        up = .42 + .30 * u * u
        ring.append([(half, u * L, up), (half * .62, u * L * .94, .02 + .12 * u * u), (0, u * L * .9, -.10 + .16 * u * u), (-half * .62, u * L * .94, .02 + .12 * u * u), (-half, u * L, up)])
    v = [p for q in ring for p in q]
    m = 5
    f = [(k * m + j, k * m + j + 1, (k + 1) * m + j + 1, (k + 1) * m + j) for k in range(n - 1) for j in range(m - 1)]
    v += [(x * .9, y * .97, z + .03) for x, y, z in v]
    o = n * m
    f += [tuple(o + i for i in reversed(q)) for q in f[:(n - 1) * (m - 1)]]
    f += [(k * m, (k + 1) * m, o + (k + 1) * m, o + k * m) for k in range(n - 1)] + [((k + 1) * m + 4, k * m + 4, o + k * m + 4, o + (k + 1) * m + 4) for k in range(n - 1)]
    mesh('Rumpf', v, f, WOOD)
    for y in (-.7, .6):
        box('Bank', (0, y, .3), (1.02, .26, .05), WOOD, .01)
    rod('Ruder', (-.5, -1.2, .48), (.35, 1.3, .52), .03, WOOD, 5)
    rod('Mast', (0, 1.75, .3), (0, 1.75, 1.5), .035, WOOD, 6)
    rod('Mast', (0, 1.75, 1.48), (0, 2.1, 1.5), .025, WOOD, 5)
    smooth(blob('Glas', (0, 2.08, 1.24), .16, LAMP, 2, (1, 1, 1.25)))
    light('licht_laterne', (0, 2.0, 1.3))
    finish('boot')


# ------------------------------------------------------------------ coral trees
def korallenbaum():
    """Trees of rose coral: bent trunks that fork, crowns of flat boughs in layers."""
    for name, seed, high, forks in (('korallenbaum_a', 31, 3.3, 5), ('korallenbaum_b', 37, 2.6, 4)):
        w.start()
        r = Random(seed)
        lean = r.uniform(-.3, .3)
        base = [(0, 0, -.2), (lean * .4, .05, high * .3), (lean, -.1, high * .55)]
        smooth(kit.tube('Stamm', base, [.36, .27, .24], BARK, n=9))
        for k in range(5):
            a = math.tau * k / 5 + .3
            smooth(kit.tube('Wurzel', [(0, 0, .35), (math.cos(a) * .5, math.sin(a) * .5, .1), (math.cos(a) * .95, math.sin(a) * .95, -.12)], [.16, .11, .04], BARK, n=6))
        for k in range(forks):
            a = math.tau * k / forks + r.uniform(-.3, .3)
            q, z = r.uniform(1.0, 1.7), high * r.uniform(.86, 1.12)
            tip = (lean + math.cos(a) * q, math.sin(a) * q, z)
            smooth(kit.tube('Ast', [base[-1], (lean + math.cos(a) * q * .5, math.sin(a) * q * .5 - .05, high * .74), tip], [.2, .13, .06], BARK, n=7))
            for j in range(3):                              # boughs lie flat like the layers of an old pine
                s = r.uniform(1.5, 2.3)
                b = r.uniform(0, math.tau)
                cx, cy, cz = tip[0] + r.uniform(-.4, .4), tip[1] + r.uniform(-.4, .4), tip[2] + .05 + j * .2
                tilt = r.uniform(-.2, .2)
                P = []
                for u, v in ((-.5, -.5), (.5, -.5), (.5, .5), (-.5, .5)):
                    P.append((cx + s * (u * math.cos(b) - v * math.sin(b)), cy + s * (u * math.sin(b) + v * math.cos(b)), cz + tilt * u * s - .12 * abs(v) * s))
                card('Korallenlaub', P, CORAL)
        for j in range(4):
            s, b = r.uniform(1.7, 2.3), r.uniform(0, math.tau)
            cx, cy, cz = lean + r.uniform(-.5, .5), r.uniform(-.5, .5), high * 1.12 + j * .16
            card('Korallenlaub', [(cx + s * (u * math.cos(b) - v * math.sin(b)), cy + s * (u * math.sin(b) + v * math.cos(b)), cz) for u, v in ((-.5, -.5), (.5, -.5), (.5, .5), (-.5, .5))], CORAL)
        finish(name, block=True)


# ------------------------------------------------------------------ landmarks
def rundtempel():
    """A round temple one can walk through: eight columns, half a dome of copper scales, a well of light in its middle."""
    w.start()
    R = 3.5
    lathe('Stufe', 0, 0, [(4.5, -.6), (4.5, .02), (4.1, .05), (4.1, .10), (0.01, .12)], PAVE, 24)
    for k in range(8):
        a = math.tau * (k + .5) / 8
        t.column(R * math.cos(a), R * math.sin(a), .1, 3.4, .27, STONE, k == 6, k)
    n = 24
    for k in range(n):                                     # the ring of the beam, open where a column broke
        if k in (18, 19, 20):
            continue
        a0, a1 = math.tau * k / n, math.tau * (k + 1) / n
        v = [(q * math.cos(a), q * math.sin(a), z) for a in (a0, a1) for q in (R - .38, R + .38) for z in (3.4, 3.95)]
        mesh('Gebaelk', v, [(0, 1, 5, 4), (2, 6, 7, 3), (1, 3, 7, 5), (0, 4, 6, 2), (0, 2, 3, 1), (4, 5, 7, 6)], STONE)
    m = 5
    for k in range(n):
        for j in range(m):
            if k in (17, 18, 19, 20, 21) and j < 4 or (k * 7 + j * 3) % 19 == 0:
                continue
            e0, e1 = math.pi / 2 * j / m, math.pi / 2 * (j + 1) / m
            a0, a1 = math.tau * k / n, math.tau * (k + 1) / n
            P = [((R + .45) * math.cos(e) * math.cos(a), (R + .45) * math.cos(e) * math.sin(a), 3.95 + 2.5 * math.sin(e)) for a, e in ((a0, e0), (a1, e0), (a1, e1), (a0, e1))]
            u0, u1, v0, v1 = k * .22, (k + 1) * .22, j * .26, (j + 1) * .26
            card('Kuppel', P, ROOF, ((u0, v0), (u1, v0), (u1, v1), (u0, v1)))
            card('Kuppel innen', [(x * .97, y * .97, z - .06) for x, y, z in P[::-1]], OLD)
    cyl('Knauf', 0, 0, 6.4, 7.1, .2, BRONZE, .03, 8)
    lathe('Brunnen', 0, 0, [(.95, .1), (.95, .75), (.8, .8), (.72, .75), (.72, .3)], STONE, 16)
    w.disc('Licht', 0, 0, .55, .74, WINDOW, 16)
    light('licht_pflanze', (0, 0, 1.1))
    rubble(Random(5), 6, -1.6, .6, -4.6, -3.9, 0, .5)
    finish('rundtempel', limit=14000)


def lampenturm():
    """The tower of the lamp: a leaning lighthouse of three drums, a great shell with a warm light on top."""
    w.start()
    lathe('Sockel', 0, 0, [(2.5, -.6), (2.5, .5), (2.2, .6), (2.2, .9), (1.8, 1.0)], STONE, 16)
    lathe('Turm', 0, 0, [(1.75, .9), (1.5, 3.4), (1.72, 3.5), (1.72, 3.75), (1.4, 3.85), (1.2, 5.9), (1.6, 6.05), (1.7, 6.35), (.01, 6.4)], STONE, 16)
    for k in range(7):                                     # a stair winds up its side
        a = -math.pi * .9 + k * .3
        box('Stufe', (2.0 * math.cos(a), 2.0 * math.sin(a), 1.1 + k * .36), (.9, .55, .18), PAVE, .02, (0, 0, math.degrees(a)))
    for a, z in ((-1.57, 2.2), (-1.2, 4.7), (-2.4, 4.6)):
        q = 1.62 if z < 3 else 1.36
        box('Fenster', (q * math.cos(a), q * math.sin(a), z), (.12, .42, .8), LAMP, 0, (0, 0, math.degrees(a)))
    smooth(blob('Grosses Licht', (0, 0, 7.25), .72, LAMP, 3, (1, 1, 1.1)))
    for q in range(12):
        a = math.tau * q / 12
        if q in (8, 9, 10):                                # the shell stands open to the south
            continue
        smooth(kit.tube('Schale', [(1.05 * math.cos(a), 1.05 * math.sin(a), 6.3), (1.3 * math.cos(a), 1.3 * math.sin(a), 7.2), (.75 * math.cos(a), .75 * math.sin(a) + .1, 8.5), (.1 * math.cos(a), .3, 9.0)], [.2, .26, .2, .06], BARK, n=6))
    light('licht_laterne', (0, -.6, 7.2))
    light('licht_laterne', (0, -1.9, 2.4))
    fan(2.6, -1.2, -.05, 1.3, 1.5, REED, 3, 2)
    finish('lampenturm', block=True, limit=14000)


def steinhand():
    """A giant hand of stone reaches out of the sea and holds up a light (12 m, 5 m of it over the water)."""
    w.start()
    smooth(kit.tube('Arm', [(.5, .7, -1.0), (.3, .4, 3.5), (0, 0, 7.4), (0, -.1, 8.4)], [2.0, 1.75, 1.35, 1.5], STONE, n=14))
    lathe('Armreif', .12, .15, [(1.62, 5.6), (1.86, 5.7), (1.86, 6.3), (1.62, 6.4)], BRONZE, 16)
    smooth(blob('Handflaeche', (0, -.1, 9.0), 1.75, STONE, 3, (1.15, 1.0, .62)))
    for k, (a, l) in enumerate(((20, 2.6), (62, 3.0), (104, 3.1), (146, 2.7))):      # four fingers behind, the thumb before
        c, s = math.cos(math.radians(a)), math.sin(math.radians(a))
        P = [(c * 1.35, s * 1.15 - .1, 9.0), (c * 2.2, s * 1.9 - .1, 9.7 + l * .1), (c * 2.35, s * 2.0 - .1, 9.6 + l * .55), (c * 1.65, s * 1.4 - .1, 9.4 + l * .95)]
        smooth(kit.tube('Finger', P, [.56, .5, .43, .28], STONE, n=9))
    smooth(kit.tube('Daumen', [(-1.2, -.7, 8.8), (-2.2, -1.3, 9.3), (-2.3, -1.3, 10.2), (-1.8, -1.0, 10.9)], [.6, .55, .46, .3], STONE, n=9))
    smooth(blob('Licht', (0, 0, 10.35), .78, LAMP, 3))
    light('licht_laterne', (0, -.5, 10.5))
    light('licht_laterne', (0, -.9, 8.6))
    for k in range(5):
        a = math.tau * k / 5
        fan(math.cos(a) * 2.2, math.sin(a) * 2.2, -.3, 1.8, 3.2, KELP, 2, 40 + k, .05)
    finish('steinhand', limit=16000)


def grosstempel():
    """The great temple in the lagoon, sunk askew: its roof and the tops of its columns stand out of the water."""
    w.start()
    X, Y, Z0, Z1 = 8.2, 5.4, .8, 7.3
    for k in range(3):
        span('Stufenbau', -X - 1.6 + k * .5, -Y - 1.6 + k * .5, -1.5 + k * .8, X + 1.6 - k * .5, Y + 1.6 - k * .5, -.7 + k * .8 + .05, STONE, .05)
    span('Cella', -X + 2.2, -Y + 2.0, Z0, X - 2.2, Y - 2.0, Z1, STONE)
    for x in (-4.6, -1.6, 1.6, 4.6):
        span('Fenster', x - .5, -Y + 1.9, 3.0, x + .5, -Y + 2.05, 5.6, WINDOW)
    r = Random(3)
    for i in range(7):
        x = -X + i * 2 * X / 6
        for y in (-Y, Y):
            broken = (i, y > 0) in ((5, False), (2, True))
            t.column(x, y, Z0, Z1 if not broken else r.uniform(3, 5), .52, STONE, broken, i)
    for y in (-1.8, 1.8):
        for x in (-X, X):
            t.column(x, y, Z0, Z1, .52, STONE)
    span('Gebaelk', -X - .7, -Y - .7, Z1, X + .7, Y + .7, Z1 + .9, STONE, .04)
    z, rise = Z1 + .9, 2.7
    half, slope = Y + 1.1, math.hypot(Y + 1.1, 2.7)
    n = 9
    gone = {(0, 6), (0, 7), (1, 2)}
    for i in range(n):
        x0, x1 = -X - 1.0 + i * (2 * X + 2) / n, -X - 1.0 + (i + 1) * (2 * X + 2) / n
        for s in (0, 1):
            low = .45 if (s, i) in gone else 1.0
            yy = lambda q: (-half if s == 0 else half) * q
            P = [(x0, yy(low), z + rise * (1 - low)), (x1, yy(low), z + rise * (1 - low)), (x1, 0, z + rise), (x0, 0, z + rise)]
            uv = ((x0 / 5, 1 - slope * low / 5), (x1 / 5, 1 - slope * low / 5), (x1 / 5, 1), (x0 / 5, 1))
            if s:
                P, uv = P[::-1], uv[::-1]
            card('Dach', P, ROOF, uv)
            card('Dach unten', [(a, b, c - .1) for a, b, c in P[::-1]], OLD)
    for s in (-1, 1):
        x = s * (X + .5)
        v = [(x, -Y - .7, z), (x, Y + .7, z), (x, 0, z + rise - .25)]
        mesh('Giebel', v, [(0, 1, 2) if s > 0 else (1, 0, 2)], STONE)
        smooth(blob('Giebelstern', (x + s * .05, 0, z + 1.0), .55, WINDOW, 2, (.3, 1, 1)))
    smooth(rod('First', (-X - 1.0, 0, z + rise + .05), (X + 1.0, 0, z + rise + .05), .2, BRONZE, 8))
    for s in (-1, 1):
        smooth(kit.tube('Firsthorn', [(s * (X + .9), 0, z + rise), (s * (X + 1.7), 0, z + rise + .6), (s * (X + 1.5), 0, z + rise + 1.5)], [.24, .18, .05], BRONZE, n=7))
    rubble(r, 12, -X - 3, X + 3, -Y - 4, -Y - 2, -.3, 1.4)
    for x, y in ((-X - 2, -3), (X + 2, 2), (-3, -Y - 2.6), (5, -Y - 2.8)):
        fan(x, y, -.4, 2.0, 3.4, KELP, 3, int(x * 3 + 60), .05)
    light('licht_pflanze', (-3, -Y + 1.2, 6.6))
    light('licht_pflanze', (3, -Y + 1.2, 6.6))
    finish('grosstempel', limit=30000)


# ------------------------------------------------------------------ the drowned city
def haus_versunken():
    for name, seed, x, y, h in (('haus_versunken_a', 51, 2.2, 1.7, 2.3), ('haus_versunken_b', 57, 1.7, 1.7, 2.9)):
        w.start()
        r = Random(seed)
        span('Haus', -x, -y, -.6, x, y, h, STONE, .03)
        span('Gurt', -x - .08, -y - .08, h - .28, x + .08, y + .08, h, STONE, .02)
        span('Tuer', -.38, -y - .04, -.1, .38, -y + .02, 1.35, OLD)
        for q in (-1, 1):
            span('Fenster', q * x * .62 - .26, -y - .03, .9, q * x * .62 + .26, -y + .02, 1.7, WINDOW)
            span('Fenster', min(q * x, q * (x + .03)), -.3, .9, max(q * x, q * (x + .03)), .3, 1.7, WINDOW)
        if seed == 51:
            t.gable(-x - .4, x + .4, 0, y + .5, h, 1.25)
        else:
            t.hip(0, 0, h, x + .45, 1.5)
        rubble(r, 4, -x - 1, x + 1, -y - 1.6, -y - .6, 0, .7)
        fan(x + .8, -.9, -.1, 1.3, 2.4, KELP, 2, seed, .05)
        fan(-x - .7, .9, -.1, 1.2, 1.9, KELP, 2, seed + 1, .05)
        finish(name)


def versunkenes():
    w.start()                                              # a row of columns, two carry their beam
    r = Random(61)
    tops = (3.5, 3.5, 2.1, 2.9)
    for k, z in enumerate(tops):
        t.column(-3.3 + k * 2.2, 0, -.3, z, .34, STONE, k > 1, k)
    span('Balken', -3.9, -.42, 3.5, -.6, .42, 4.0, STONE, .04)
    smooth(rod('Gestuerzt', (1.0, -1.6, .2), (4.0, -1.0, .35), .34, STONE, 12))
    rubble(r, 5, -3, 3, -1.8, -.8, -.1, .7)
    fan(-3.8, -.9, -.2, 1.4, 2.6, KELP, 3, 62, .05)
    finish('saeulenreihe_versunken')
    w.start()                                              # a street lamp that still burns under water
    box('Sockel', (0, 0, .2), (1.0, 1.0, .6), STONE, .05)
    smooth(cyl('Schaft', 0, 0, .4, 2.3, .22, STONE, .15, 8))
    box('Kappe', (0, 0, 2.95), (.86, .86, .14), ROOF, .03)
    smooth(blob('Glas', (0, 0, 2.62), .3, WINDOW, 2))
    light('licht_pflanze', (0, -.2, 2.7))
    fan(.8, .3, -.1, 1.1, 1.7, KELP, 2, 64, .05)
    finish('laterne_versunken')


if __name__ == '__main__':
    materials()
    ONLY = sys.argv[sys.argv.index('--only') + 1:] if '--only' in sys.argv else []
    for job in (steg, kleines, boot, korallenbaum, rundtempel, lampenturm, steinhand, grosstempel, haus_versunken, versunkenes):
        if not ONLY or job.__name__ in ONLY:
            job()
            print('GEBAUT', job.__name__)
