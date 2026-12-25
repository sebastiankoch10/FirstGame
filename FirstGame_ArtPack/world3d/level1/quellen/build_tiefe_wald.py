"""Depth of the forest (world rule, 25.12.2026, Claude): the pieces of its ravine, its roofs and its landmarks.

The workbench is the one of the castle (nebelgrat/quellen/build_bausatz_nebelgrat.py), the materials are the forest's.

  blender -b --factory-startup -P FirstGame_ArtPack/world3d/level1/quellen/build_tiefe_wald.py [-- --only NAME ...]

Writes bausatz/<piece>/ like the rest of the kit; "karte": true in the .json marks a piece for the generated maps
(import_assets.py takes it though the floor plan does not place it).
"""
import importlib.util
import math
import sys
from pathlib import Path
from random import Random

ROOT = Path(__file__).resolve().parents[1]
SPEC = importlib.util.spec_from_file_location('werkbank_burg', ROOT.parent / 'nebelgrat/quellen/build_bausatz_nebelgrat.py')
w = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(w)
w.ROOT = ROOT
w.kit.BASE = ROOT
kit, box, cyl, rod, card, blob, mesh, light, rock = w.kit, w.box, w.cyl, w.rod, w.card, w.blob, w.mesh, w.light, w.rock

BARK, MOSS, STONE, CAP, GILL, STEM, SOIL = 'rinde', 'rinde_moos', 'ruinenstein', 'pilzhaut', 'pilzsaum', 'pilzstiel', 'waldboden_erde'
FERN, OAK, OLD, MAPLE = 'farn_blatt', 'eiche_blatt', 'urbaum_blatt', 'ahorn_blatt'
CUT, GLOW = {FERN, OAK, OLD, MAPLE}, {GILL}
ONLY = sys.argv[sys.argv.index('--only') + 1:] if '--only' in sys.argv else []


def materials():
    for name in [BARK, MOSS, STONE, CAP, GILL, STEM, SOIL, FERN, OAK, OLD, MAPLE]:
        m = kit.material(name, (.5, .5, .5), image=Path('materialien') / name / f'{name}_farbe.png', emission=1.0 if name in GLOW else 0)
        if name in CUT:
            tree = m.node_tree
            tex = next(n for n in tree.nodes if n.type == 'TEX_IMAGE' and n.image.filepath.endswith('_farbe.png'))
            tree.links.new(tex.outputs['Alpha'], tree.nodes['Principled BSDF'].inputs['Alpha'])


def finish(name, **kw):
    kw.setdefault('ground', False)
    w.finish(name, karte=True, **kw)


def smooth(ob):
    """Round things are shaded round."""
    for p in ob.data.polygons:
        p.use_smooth = True
    return ob


def log_mesh(name, path, radii, mat, n=14, flat=None, moss=None, seed=0, hollow=0.0, gaps=0.0):
    """A trunk along the points of path with a radius at each; flat cuts its top level at that height, moss names the
    material of the faces that look up (in patches). gaps: share of the roof that has fallen in. hollow: share of the radius that is empty (a tube one walks through)."""
    rng = Random(seed)
    lump = [1 + rng.uniform(-.07, .07) for _ in range(n)]
    rings = []
    for (x, y, z), r in zip(path, radii):
        ring = []
        for k in range(n):
            a = math.tau * k / n
            rr = r * lump[k] * (1 + rng.uniform(-.03, .03))
            px, pz = x + rr * math.cos(a), z + rr * math.sin(a)
            if flat is not None and pz > flat:
                pz = flat - rng.uniform(0, .03)
            ring.append((px, y, pz))
        rings.append(ring)
    v = [p for ring in rings for p in ring]
    side, top, gone = [], [], set()
    for i in range(len(rings) - 1):
        for k in range(n):
            f = (i * n + k, i * n + (k + 1) % n, (i + 1) * n + (k + 1) % n, (i + 1) * n + k)
            up = math.sin(math.tau * (k + .5) / n)
            hole = math.sin(i * .83 + seed) * math.cos(k * .74 + i * .31) + .5 * math.sin(k * 1.3 - i * .52 + seed * 2)
            if gaps and .3 < up and 1 < i < len(rings) - 3 and hole > 1.1 - gaps:
                gone.add((i, k))
                continue
            (top if moss and up > .3 else side).append(f)
    m = len(rings) * n
    if hollow:
        inner = [((x - path[i][0]) * hollow + path[i][0], y, (z - path[i][2]) * hollow + path[i][2]) for i, ring in enumerate(rings) for x, y, z in ring]
        v += inner
        for i in range(len(rings) - 1):
            for k in range(n):
                if (i, k) in gone:
                    continue
                side.append((m + i * n + (k + 1) % n, m + i * n + k, m + (i + 1) * n + k, m + (i + 1) * n + (k + 1) % n))
        for i, turn in ((0, 1), (len(rings) - 1, -1)):
            for k in range(n):
                f = (i * n + k, m + i * n + k, m + i * n + (k + 1) % n, i * n + (k + 1) % n)
                side.append(f if turn > 0 else tuple(reversed(f)))
    else:
        side += [tuple(reversed(range(n))), tuple(range(m - n, m))]
    # the winding of the rings: outward for a path that runs to +y
    if gone:                                              # the broken rim of a gap shows the thickness of the wall
        for i, k in gone:
            for (a, b), nb in ((((i, k), (i, k + 1)), (i - 1, k)), (((i + 1, k + 1), (i + 1, k)), (i + 1, k)), (((i + 1, k), (i, k)), (i, (k - 1) % n)), (((i, k + 1), (i + 1, k + 1)), (i, (k + 1) % n))):
                if nb in gone:
                    continue
                p, q = a[0] * n + a[1] % n, b[0] * n + b[1] % n
                side += [(p, q, m + q, m + p), (p, m + p, m + q, q)]
    smooth(mesh(name, v, [tuple(reversed(f)) for f in side], mat))
    if top:
        smooth(mesh(name + ' Moos', v, [tuple(reversed(f)) for f in top], moss))


def fern(x, y, z, s, seed, mat=FERN, n=6, droop=.35):
    rng = Random(seed)
    for i in range(n):
        a = math.tau * (i + rng.uniform(-.2, .2)) / n
        l, wd = s * rng.uniform(.8, 1.1), s * .3
        dx, dy = math.cos(a), math.sin(a)
        nx, ny = -dy * wd, dx * wd
        tip = z + s * (.55 - droop * rng.uniform(.6, 1.3))
        card('Farn', [(x - nx, y - ny, z), (x + nx, y + ny, z), (x + dx * l + nx, y + dy * l + ny, tip), (x + dx * l - nx, y + dy * l - ny, tip)], mat)


def mushroom(x, y, z, r, h, seed, n=14):
    """A giant mushroom: a bent stem, a cap in three rings, a glowing rim under it."""
    rng = Random(seed)
    bx, by = rng.uniform(-.12, .12) * h, rng.uniform(-.1, .1) * h
    kit.tube('Pilzstiel', [(x, y, z - .1), (x + bx * .3, y + by * .3, z + h * .5), (x + bx, y + by, z + h)], [r * .3, r * .19, r * .22], STEM, n=9)
    cx, cy, cz = x + bx, y + by, z + h
    rings = [(1.0, 0.0), (.93, .2), (.68, .43), (.34, .58)]
    v = [(cx + r * k * math.cos(math.tau * i / n), cy + r * k * math.sin(math.tau * i / n), cz + r * up) for k, up in rings for i in range(n)] + [(cx, cy, cz + r * .62)]
    f = [(j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i) for j in range(len(rings) - 1) for i in range(n)]
    f += [((len(rings) - 1) * n + i, (len(rings) - 1) * n + (i + 1) % n, len(v) - 1) for i in range(n)]
    smooth(mesh('Pilzhut', v, f, CAP))
    v = [(cx + r * k * math.cos(math.tau * i / n), cy + r * k * math.sin(math.tau * i / n), cz + r * up) for k, up in ((1.0, 0.0), (1.05, .07), (.96, .13), (.3, -.02)) for i in range(n)]
    f = [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)] + [(n + i, n + (i + 1) % n, 2 * n + (i + 1) % n, 2 * n + i) for i in range(n)]
    f += [(3 * n + i, 3 * n + (i + 1) % n, (i + 1) % n, i) for i in range(n)]
    mesh('Pilzsaum', v, f, GILL)


def lamp(x, y, z):
    """A lantern of the forest folk on a crooked branch: a glowing pod."""
    rod('Ast', (x, y, z), (x + .05, y, z + 1.5), .07, BARK, 6, r1=.05)
    rod('Ast', (x + .05, y, z + 1.45), (x + .45, y, z + 1.62), .05, BARK, 5, r1=.03)
    blob('Leuchtkapsel', (x + .45, y, z + 1.32), .17, GILL, 1, (1, 1, 1.3))
    light('licht_laterne', (x + .45, y, z + 1.3))


# ------------------------------------------------------------------ the ravine
def bridge():
    """Two fallen trunks over the ravine: their tops are the way (level at 0), 8 m wide, 9.4 m long along Y."""
    kit.start_part()
    ys = [-4.7 + .47 * i for i in range(21)]
    log_mesh('Stamm links', [(-2.05 + .1 * math.sin(y), y, -1.55) for y in ys], [1.9 + .3 * abs(y / 4.7) ** 3 + .04 * math.sin(y * 5) for y in ys], BARK, 30, flat=-.01, moss=MOSS, seed=3)
    log_mesh('Stamm rechts', [(2.0 - .1 * math.sin(y * .8), y, -1.6) for y in ys], [1.95 + .3 * abs(y / 4.7) ** 3 + .04 * math.sin(y * 4 + 1) for y in ys], BARK, 30, flat=-.015, moss=MOSS, seed=4)
    rng = Random(9)
    for sx in (-1, 1):                                  # branches as a railing, ropes of root between them
        pts = []
        for i, y in enumerate((-3.9, -2.0, -.1, 1.8, 3.8)):
            x = sx * 3.85
            h = rng.uniform(.95, 1.25)
            rod('Gelaenderast', (x, y, -.9), (x + sx * rng.uniform(0, .15), y + rng.uniform(-.1, .1), h), .1, BARK, 6, r1=.06)
            pts.append((x + sx * .06, y, h - .1))
        for a, b in zip(pts, pts[1:]):
            mid = tuple((p + q) / 2 for p, q in zip(a, b))
            kit.tube('Wurzelseil', [a, (mid[0], mid[1], mid[2] - .28), b], [.045, .035, .045], BARK, n=5)
        for y in (-4.1, 4.1):
            lamp(sx * 3.75, y, 0)
        for i in range(5):                              # roots that hang under it
            y = rng.uniform(-3.4, 3.4)
            x = sx * rng.uniform(2.6, 3.9)
            z0 = -2.3
            kit.tube('Haengewurzel', [(x, y, z0 + .6), (x + rng.uniform(-.3, .3), y, z0 - .6), (x + rng.uniform(-.4, .4), y + .2, z0 - rng.uniform(1.2, 2.2))], [.09, .06, .02], BARK, n=5)
        for i in range(3):                              # shelf mushrooms on its flank
            y = -2.6 + i * 2.5
            mushroom(sx * 4.1, y, -1.35 + .2 * i, .32, .2, 20 + i, 9)
    for i, (x, y) in enumerate(((-3.3, -4.2), (3.4, 3.9), (-3.4, 2.7), (3.3, -2.8), (.0, 4.5))):
        fern(x, y, -.02, .62, i)
    finish('stammbruecke', block=False, limit=9000, note='Zwei umgestürzte Stämme als Brücke über die Schlucht, Oberseite = Boden (z 0), Weg entlang Y, 8 m breit, 9,4 m lang.')


def edges():
    kit.start_part()
    rng = Random(14)
    for i in range(4):                                  # roots of the bank that hang into the ravine (it lies at +Y ... -Y side)
        x = -1.9 + i * 1.25 + rng.uniform(-.4, .4)
        s = rng.uniform(-.9, .9)
        kit.tube('Randwurzel', [(x + s * 1.4, 1.1, .0), (x + s * .7, .7, .1), (x, .25, .13), (x - s * .2, -.2, .0), (x - s * .1, -.5, -.6), (x + s * .3, -.62, -1.5), (x + s * .2, -.7, -2.0 - rng.uniform(0, 1.2))],
                 [.03, .07, .1, .1, .08, .05, .015], BARK, n=7)
    for i in range(4):
        rock('Randstein', (-1.8 + i * 1.2 + rng.uniform(-.3, .3), rng.uniform(-.1, .4), -.1), (rng.uniform(.25, .5), rng.uniform(.22, .36), rng.uniform(.25, .45)), 40 + i, STONE)
    for i in range(3):
        fern(-1.5 + i * 1.5, .1, .05, .7, 60 + i)
    mushroom(1.9, .35, 0, .24, .34, 71, 9)
    mushroom(1.55, .6, 0, .15, .2, 72, 8)
    finish('wurzelkante', block=False, note='Rand der Schlucht: Wurzeln, die nach -Y hinabhängen, Steine, Farn; 5 m breit.')
    kit.start_part()
    rock('Bachfels', (0, 0, -.3), (1.15, .85, .95), 80, STONE, 2)
    rock('Bachfels', (1.2, .4, -.3), (.6, .5, .55), 81, STONE)
    rock('Bachfels', (-.9, -.7, -.3), (.45, .5, .4), 82, STONE)
    fern(-.3, .2, .55, .5, 83)
    finish('bachfels', block=False, note='Steine im Bach auf dem Grund der Schlucht.')


# ------------------------------------------------------------------ roofs over the way
def hollow_log():
    """A hollow trunk one walks through along Y: 6 m wide inside, its floor is the ground."""
    kit.start_part()
    ys = [-4.6 + .5 * i for i in range(19)]
    log_mesh('Hohlstamm', [(.12 * math.sin(y * .7), y, 1.25) for y in ys], [3.42 + .45 * abs(y / 4.6) ** 3 + .07 * math.sin(y * 3.1) for y in ys], BARK, 34, moss=MOSS, seed=27, hollow=.88, gaps=.42)
    rng = Random(23)
    for i, (x, y, z) in enumerate(((-2.0, -2.2, 4.1), (1.4, 1.2, 4.55), (.2, -3.6, 4.6), (-1.2, 3.0, 4.55), (2.4, -1.0, 3.8))):
        fern(x, y, z, .9, 90 + i, n=7)
    for i in range(5):
        a = rng.uniform(.35, 1.1)
        side = -1 if i % 2 else 1
        mushroom(side * 3.0 * math.cos(a) * .9, -3.2 + i * 1.6, 1.0, .34, .25, 110 + i, 9)
    for y in (-4.5, 4.3):
        for sx in (-1, 1):
            kit.tube('Vorhangranke', [(sx * 2.0, y, 3.9), (sx * 2.2, y, 3.0), (sx * 2.1, y, rng.uniform(1.8, 2.4))], [.05, .04, .015], BARK, n=5)
    light('licht_pflanze', (0, 0, 2.6))
    for i in range(4):                                  # branches that still stand out of it
        y, side = -3.4 + i * 2.2, -1 if i % 2 else 1
        kit.tube('Aststumpf', [(side * 2.6, y, 3.0), (side * 3.9, y + .3, 4.2), (side * 4.6, y + .9, 5.4 - i * .3)], [.42, .27, .08], BARK, n=8)
    finish('hohler_stamm', block=True, limit=9000, note='Hohler Stamm, durch den der Weg führt (entlang Y, innen 6 m breit); Rolle ueberhang.')


def canopy():
    """Boughs of the roof of leaves high over the ground: seen from above between camera and ground, they thin out round her."""
    for name, leaf, seed in (('kronendach_a', OAK, 31), ('kronendach_b', OLD, 32), ('kronendach_c', MAPLE, 33)):
        kit.start_part()
        rng = Random(seed)
        kit.tube('Dachast', [(-4.2, .3, -.3), (-2.2, 0, .2), (.8, -.3, .3), (4.2, .5, -.2)], [.12, .26, .2, .06], BARK, n=8)
        kit.tube('Dachast', [(-1.6, 0, .2), (.2, 1.6, .5), (1.5, 3.1, .2)], [.2, .13, .04], BARK, n=6)
        kit.tube('Dachast', [(-.4, -.2, .2), (1.0, -1.9, .5), (1.6, -3.0, .1)], [.18, .11, .04], BARK, n=6)
        for i in range(46):
            a, r = rng.uniform(0, math.tau), math.sqrt(rng.random()) * 3.9
            x, y, z = .6 + r * 1.15 * math.cos(a), r * .95 * math.sin(a), .35 + rng.uniform(-.3, .75)
            s = rng.uniform(1.0, 1.7)
            t = rng.uniform(0, math.tau)
            tilt = rng.uniform(-.45, .45)
            ux, uy = math.cos(t) * s * .5, math.sin(t) * s * .5
            vx, vy = -math.sin(t) * s * .5, math.cos(t) * s * .5
            card('Laub', [(x - ux - vx, y - uy - vy, z - tilt * s * .5), (x + ux - vx, y + uy - vy, z - tilt * s * .3), (x + ux + vx, y + uy + vy, z + tilt * s * .5), (x - ux + vx, y - uy + vy, z + tilt * s * .3)], leaf)
        for i in range(9):                                  # leaves hide the end of the bough
            x, y, s, u = -4.0 + rng.uniform(-.8, 1.0), .3 + rng.uniform(-.8, .8), rng.uniform(1.1, 1.6), rng.uniform(0, math.tau)
            card('Laub', [(x + s * .7 * math.cos(u + k * math.pi / 2), y + s * .7 * math.sin(u + k * math.pi / 2), rng.uniform(-.1, .45)) for k in range(4)], leaf)
        for i in range(4):
            x, y = rng.uniform(-1.5, 3), rng.uniform(-2.2, 2.2)
            kit.tube('Ranke', [(x, y, .2), (x + .1, y, -.9), (x, y + .1, -rng.uniform(1.4, 2.6))], [.03, .025, .01], BARK, n=4)
        finish(name, block=False, limit=3000, note='Ast des Kronendachs, 10 m, hängt 8 bis 10 m über dem Boden; Rolle ueberhang.')


# ------------------------------------------------------------------ landmarks
def mushrooms():
    kit.start_part()
    mushroom(0, 0, 0, 1.65, 3.1, 1, 30)
    mushroom(1.7, -.7, 0, .75, 1.35, 2, 14)
    mushroom(-1.4, -.9, 0, .55, .9, 3, 12)
    mushroom(-1.1, 1.1, 0, .8, 1.8, 4, 14)
    fern(.9, -1.4, 0, .7, 5)
    light('licht_pflanze', (0, -.4, 2.2))
    finish('riesenpilz_a', ground=True, note='Gruppe riesiger Leuchtpilze, 4 m hoch.', limit=4000)
    kit.start_part()
    mushroom(0, 0, 0, .85, 1.5, 11, 14)
    mushroom(.8, .35, 0, .42, .75, 12, 11)
    mushroom(-.55, -.55, 0, .34, .5, 13, 10)
    light('licht_pflanze', (0, -.2, 1.1))
    finish('riesenpilz_b', ground=True, note='Kleine Gruppe hoher Leuchtpilze, 2 m.')


def main():
    materials()
    for fn, names in ((bridge, ['stammbruecke']), (edges, ['wurzelkante', 'bachfels']), (hollow_log, ['hohler_stamm']),
                      (canopy, ['kronendach_a', 'kronendach_b', 'kronendach_c']), (mushrooms, ['riesenpilz_a', 'riesenpilz_b'])):
        if not ONLY or any(n in ONLY for n in names):
            fn()


main()
