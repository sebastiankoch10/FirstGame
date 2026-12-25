"""The terraces of the temple (Claude, 25.12.2026, world rule WR5): retaining walls with a carved frieze, stairs, walls
under glazed tiles, gates, roofed walks, the cistern under gratings and three landmarks.

  blender -b --factory-startup -P FirstGame_ArtPack/world3d/tempel/quellen/build_terrassen_tempel.py [-- --only NAME ...]

One terrace is STEP high (MapGen STYLE tempel, relief.step: 110 units). "karte": true marks a piece for the generated maps.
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
kit, box, span, cyl, rod, card, blob, mesh, light = w.kit, w.box, w.span, w.cyl, w.rod, w.card, w.blob, w.mesh, w.light

WALL, PALE, DARK, WET, BRONZE = 'tempelquader', 'kalkstein_hoch', 'kalkstein_dunkel', 'nassstein', 'tempel_bronze'
TILE, FRIEZE, IVY, GRASS, SIGN, FALL, POOL = 'dachziegel', 'fries', 'efeu_blatt', 'grashalme', 'leuchtstein', 'wasserfall', 'wasserspiegel'
CUT, GLOW = {IVY, GRASS}, {SIGN}
STEP = 110 / 48
ONLY = sys.argv[sys.argv.index('--only') + 1:] if '--only' in sys.argv else []


def materials():
    for name in [WALL, PALE, DARK, WET, BRONZE, TILE, FRIEZE, IVY, GRASS, SIGN, FALL, POOL]:
        m = kit.material(name, (.5, .5, .5), image=Path('materialien') / name / f'{name}_farbe.png', emission=1.0 if name in GLOW else 0)
        if name in CUT:
            tree = m.node_tree
            tex = next(n for n in tree.nodes if n.type == 'TEX_IMAGE' and n.image.filepath.endswith('_farbe.png'))
            tree.links.new(tex.outputs['Alpha'], tree.nodes['Principled BSDF'].inputs['Alpha'])


def finish(name, **kw):
    kw.setdefault('ground', False)
    kw.setdefault('limit', 9000)
    w.finish(name, karte=True, **kw)


def smooth(ob):
    for p in ob.data.polygons:
        p.use_smooth = True
    return ob


def band(row, x0, x1, y, z0, z1, turn=False):
    """A strip of the frieze (row 0 birds, 1 waves, 2 stars, 3 meander), 4 m a repeat, facing south (turn: north)."""
    v0, v1 = 1 - (row + 1) / 4 + .012, 1 - row / 4 - .012
    if turn:
        card('Fries', [(x1, y, z0), (x0, y, z0), (x0, y, z1), (x1, y, z1)], FRIEZE, ((x0 / 4, v0), (x1 / 4, v0), (x1 / 4, v1), (x0 / 4, v1)))
    else:
        card('Fries', [(x0, y, z0), (x1, y, z0), (x1, y, z1), (x0, y, z1)], FRIEZE, ((x0 / 4, v0), (x1 / 4, v0), (x1 / 4, v1), (x0 / 4, v1)))


def pitch(name, a, b, c, d, u0, u1, v1):
    """One slope of a roof: a, b along the ridge, c, d the eave under b and a; the tiles run down it, 4 m a repeat."""
    card(name, [d, c, b, a], TILE, ((u0 / 4, 1 - v1 / 4), (u1 / 4, 1 - v1 / 4), (u1 / 4, 1), (u0 / 4, 1)))


def gable(x0, x1, y, half, z, rise, thick=.12, ridge=True):
    """A roof along x: two slopes, their undersides, a ridge of round tiles."""
    slope = math.hypot(half, rise)
    pitch('Dach S', (x0, y, z + rise), (x1, y, z + rise), (x1, y - half, z), (x0, y - half, z), x0, x1, slope)
    pitch('Dach N', (x1, y, z + rise), (x0, y, z + rise), (x0, y + half, z), (x1, y + half, z), -x1, -x0, slope)
    v = [(x, yy, zz) for x in (x0, x1) for yy, zz in ((y - half, z), (y, z + rise), (y + half, z), (y + half, z - thick), (y, z + rise - thick * 1.6), (y - half, z - thick))]
    mesh('Dachkern', v, [(3, 2, 8, 9), (5, 11, 6, 0), (4, 3, 9, 10), (4, 10, 11, 5), (0, 1, 4, 5), (1, 2, 3, 4), (6, 11, 10, 7), (7, 10, 9, 8)], DARK)
    if ridge:
        smooth(rod('First', (x0, y, z + rise + .02), (x1, y, z + rise + .02), .11, TILE, 8))


def hip(x, y, z, half, rise, top=.12):
    """A tent roof over a square, its corners swept up a little."""
    lift = rise * .12
    for k in range(4):
        a, b = math.pi / 4 + k * math.pi / 2, math.pi / 4 + (k + 1) * math.pi / 2
        q = half * math.sqrt(2)
        A = (x + q * math.cos(a), y + q * math.sin(a), z + lift)
        B = (x + q * math.cos(b), y + q * math.sin(b), z + lift)
        M = ((A[0] + B[0]) / 2, (A[1] + B[1]) / 2, z)
        t = top * math.sqrt(2)
        T0 = (x + t * math.cos(a), y + t * math.sin(a), z + rise)
        T1 = (x + t * math.cos(b), y + t * math.sin(b), z + rise)
        s = math.hypot(half, rise)
        for P, Q, u0, u1, m0, m1 in ((A, M, -half, 0, T0, None), (M, B, 0, half, None, T1)):
            tm = ((T0[0] + T1[0]) / 2, (T0[1] + T1[1]) / 2, z + rise)
            hi0, hi1 = (m0 or tm), (m1 or tm)
            card('Zeltdach', [P, Q, hi1, hi0], TILE, ((u0 / 4, 1 - s / 4), (u1 / 4, 1 - s / 4), ((top if m1 else 0) / 4, 1), ((-top if m0 else 0) / 4, 1)))
        smooth(rod('Grat', A, T0, .07, TILE, 6))
    v = [(x - half, y - half, z + lift), (x + half, y - half, z + lift), (x + half, y + half, z + lift), (x - half, y + half, z + lift), (x, y, z + rise * .6)]
    mesh('Dach unten', v, [(1, 0, 4), (2, 1, 4), (3, 2, 4), (0, 3, 4)], DARK)
    cyl('Knauf', x, y, z + rise - .05, z + rise + .14, .13, BRONZE, .09, 8)
    smooth(blob('Knauf', (x, y, z + rise + .26), .13, BRONZE, 1, (1, 1, 1.25)))


def ivy(x, y, z, wide, long, seed=0, turn=0):
    """Ivy over an edge: two curtains, one a little in front of the other. turn: degrees round z (0 hangs on a face to the south)."""
    r = Random(seed)
    c, s = math.cos(math.radians(turn)), math.sin(math.radians(turn))
    for off, k in ((.10, 1.0), (.22, .72)):
        l, dx = long * k, r.uniform(-.2, .2)
        u = r.uniform(0, .4)
        P = [(-wide / 2 + dx, -off, -l), (wide / 2 + dx, -off, -l), (wide / 2 + dx, -off * .6, .05), (-wide / 2 + dx, -off * .6, .05)]
        card('Efeu', [(x + px * c - py * s, y + px * s + py * c, z + pz) for px, py, pz in P], IVY, ((u, 0), (u + wide / 2.2, 0), (u + wide / 2.2, 1), (u, 1)))


def tuft(x, y, z, s, seed=0):
    r = Random(seed)
    for k in range(3):
        a = k * math.pi / 3 + r.uniform(-.2, .2)
        dx, dy = math.cos(a) * s * .5, math.sin(a) * s * .5
        card('Gras', [(x - dx, y - dy, z - .03), (x + dx, y + dy, z - .03), (x + dx, y + dy - s * .12, z + s * .85), (x - dx, y - dy - s * .12, z + s * .85)], GRASS)


def lathe(name, x, y, prof, mat, n=16):
    v = [(x + r * math.cos(math.tau * k / n), y + r * math.sin(math.tau * k / n), z) for r, z in prof for k in range(n)]
    f = [(j * n + k, j * n + (k + 1) % n, (j + 1) * n + (k + 1) % n, (j + 1) * n + k) for j in range(len(prof) - 1) for k in range(n)]
    return smooth(mesh(name, v, f, mat))


def column(x, y, z0, z1, r, mat=PALE, broken=False, seed=0):
    """A round column with a square foot; whole ones carry a capital of two slabs."""
    box('Fuss', (x, y, z0 + .12), (r * 2.9, r * 2.9, .24), mat, .03)
    lathe('Wulst', x, y, [(r * 1.3, z0 + .24), (r * 1.36, z0 + .33), (r * 1.08, z0 + .42)], mat, 12)
    if broken:
        rng = Random(seed)
        n = 12
        v = [(x + r * math.cos(math.tau * k / n), y + r * math.sin(math.tau * k / n), z0 + .4) for k in range(n)]
        v += [(x + r * .95 * math.cos(math.tau * k / n), y + r * .95 * math.sin(math.tau * k / n), z1 + rng.uniform(-.22, .22)) for k in range(n)] + [(x, y, z1 - .1)]
        mesh('Schaft', v, [(k, (k + 1) % n, n + (k + 1) % n, n + k) for k in range(n)] + [(n + k, n + (k + 1) % n, 2 * n) for k in range(n)], mat)
        return
    smooth(cyl('Schaft', x, y, z0 + .4, z1 - .34, r, mat, r * .86, 12, top=False))
    lathe('Kapitell', x, y, [(r * .9, z1 - .4), (r * 1.1, z1 - .3), (r * 1.34, z1 - .18)], mat, 12)
    box('Kapitellplatte', (x, y, z1 - .09), (r * 3, r * 3, .18), mat, .02)


def feather_fan(x, y, z, side, span_m, a0, a1, n, mat, lean=0.0, thick=.09):
    """A wing of stone: feathers fanned from the shoulder (x, y, z) in the plane of x and z; lean tips it to the south."""
    for k in range(n):
        t = k / (n - 1)
        a = math.radians(a0 + (a1 - a0) * t)
        l = span_m * (1 - .45 * t ** 1.5)
        wd = span_m * .13
        dx, dz = side * math.cos(a), math.sin(a)
        nx, nz = -side * math.sin(a), math.cos(a)
        y0 = y + k * thick * .55
        P = []
        for u, h in ((.05, .5), (.8, .62), (.97, .3), (1.0, -.1), (.86, -.5), (.05, -.5)):
            P.append((x + dx * l * u + nx * wd * h * side, z + dz * l * u + nz * wd * h * side))
        v = [(px, y0 + yy - lean * (pz - z), pz) for yy in (0, thick) for px, pz in P]
        m = len(P)
        f = [tuple(range(m)), tuple(reversed(range(m, 2 * m)))] + [(j, m + j, m + (j + 1) % m, (j + 1) % m) for j in range(m)]
        if side < 0:
            f = [tuple(reversed(q)) for q in f]
        ob = mesh('Feder', v, [tuple(reversed(q)) for q in f], mat)


def bird(x, y, z, s, mat=PALE, a0=62, a1=-6):
    """The bird of the seal with spread wings, looking south; s: height of its body in metres."""
    smooth(blob('Leib', (x, y, z + s * .52), s * .3, mat, 2, (.95, .9, 1.75)))
    smooth(blob('Kopf', (x, y - s * .1, z + s * 1.13), s * .17, mat, 2, (1, 1.15, 1)))
    cone = cyl('Schnabel', 0, 0, 0, s * .26, s * .075, BRONZE, 0, 6)
    for v in cone.data.vertices:
        v.co = (x + v.co.x, y - s * .22 - v.co.z, z + s * 1.12 - v.co.y * .8 - v.co.z * .35)
    for k in (-1, 0, 1):
        box('Haube', (x + k * s * .07, y + s * .06, z + s * 1.36), (s * .05, s * .06, s * .3), mat, 0, (18, k * 16, 0))
    for sd in (-1, 1):
        smooth(blob('Auge', (x + sd * s * .125, y - s * .2, z + s * 1.17), s * .038, SIGN, 1))
        feather_fan(x + sd * s * .16, y + s * .02, z + s * .8, sd, s * 1.35, a0, a1, 7, mat, .12, s * .06)
        box('Klaue', (x + sd * s * .14, y - s * .1, z + s * .04), (s * .13, s * .26, s * .1), mat, .01)


# ------------------------------------------------------------------ terraces
def terrace_core(row, x0=-2.0, x1=2.0):
    span('Mauer', x0, -.30, -.35, x1, 1.25, 2.06, WALL)
    span('Sockel', x0, -.46, -.35, x1, -.28, .34, DARK, .03)
    band(row, x0, x1, -.315, 1.22, 2.04)
    span('Leiste', x0, -.38, 1.12, x1, -.28, 1.22, PALE)
    span('Gesims', x0, -.52, 2.04, x1, 1.32, STEP + .05, PALE, .03)


def parapet(x0, x1, y=-.22, gap=None):
    z = STEP + .05
    n = max(2, round((x1 - x0) / .5))
    for k in range(n):
        x = x0 + (k + .5) * (x1 - x0) / n
        if gap and gap[0] < x < gap[1]:
            continue
        lathe('Docke', x, y, [(.10, z), (.13, z + .16), (.07, z + .34), (.11, z + .46)], PALE, 7)
    for a, b in ([(x0, x1)] if not gap else [(x0, gap[0]), (gap[1], x1)]):
        if b - a > .1:
            box('Handlauf', ((a + b) / 2, y, z + .53), (b - a, .34, .15), PALE, .02)


def post(x, y=-.22):
    z = STEP + .05
    box('Pfosten', (x, y, z + .36), (.46, .46, .72), WALL, .02)
    box('Pfostenkappe', (x, y, z + .77), (.6, .6, .12), PALE, .02)
    smooth(blob('Pfostenknauf', (x, y, z + .95), .15, PALE, 1))


def terrassenwand():
    for name, row, seed in (('terrassenwand_a', 0, 1), ('terrassenwand_b', 2, 2)):
        w.start()
        terrace_core(row)
        parapet(-1.75, 1.75)
        post(-2.0)
        if name.endswith('b'):
            for x in (-1.25, 1.25):
                span('Wandpfeiler', x - .24, -.44, .34, x + .24, -.28, 1.14, PALE, .02)
            span('Zeichen', -.42, -.36, .42, .42, -.28, 1.06, SIGN)
            for a, b, c, d in ((-.55, .34, -.42, 1.14), (.42, .34, .55, 1.14)):
                span('Rahmen', a, -.42, b, c, -.28, d, PALE, .01)
        else:
            ivy(-.9, -.5, STEP + .1, 1.9, 1.5, seed)
        tuft(1.5, -.62, 0, .55, seed)
        finish(name)
    w.start()                                              # the parapet fell, ivy took the wall
    terrace_core(3)
    parapet(-1.75, 1.75, gap=(-1.0, 1.1))
    post(-2.0)
    ivy(0, -.52, STEP + .1, 3.0, 2.2, 5)
    r = Random(7)
    for k in range(7):
        s = r.uniform(.16, .4)
        box('Brocken', (r.uniform(-1.3, 1.5), r.uniform(-1.2, -.7), s * .3), (s * 1.5, s, s * .8), WALL, .03, (r.uniform(-20, 20), r.uniform(-20, 20), r.uniform(0, 90)))
    tuft(-1.4, -.8, 0, .7, 8)
    tuft(.7, .4, STEP + .05, .6, 9)
    finish('terrassenwand_bruch')


def terrassenwand_speier():
    """The spout: a bird's head pours the water of the upper terrace into a basin."""
    w.start()
    terrace_core(1)
    parapet(-1.75, 1.75)
    post(-2.0)
    for x in (-1.45, 1.45):
        span('Wandpfeiler', x - .26, -.52, .3, x + .26, -.28, 2.04, PALE, .02)
    smooth(blob('Speierkopf', (0, -.52, 1.5), .34, PALE, 2, (1, 1.1, 1)))
    cone = cyl('Speierschnabel', 0, 0, 0, .5, .2, BRONZE, .1, 8)
    for v in cone.data.vertices:
        v.co = (v.co.x * 1.5, -.7 - v.co.z, 1.42 - v.co.y * .6 - v.co.z * .22)
    for s in (-1, 1):
        smooth(blob('Auge', (s * .2, -.8, 1.62), .06, SIGN, 1))
        feather_fan(s * .3, -.42, 1.5, s, .95, 50, -30, 5, PALE, 0, .05)
    P = [(-.20, -1.17, 1.32), (.20, -1.17, 1.32), (.24, -1.42, 1.0), (-.24, -1.42, 1.0), (.32, -1.56, .3), (-.32, -1.56, .3)]
    card('Strahl', [P[3], P[2], P[1], P[0]], FALL, ((0, .7), (1, .7), (1, 1), (0, 1)))
    card('Strahl', [P[5], P[4], P[2], P[3]], FALL, ((0, 0), (1, 0), (1, .7), (0, .7)))
    span('Becken S', -1.5, -2.05, -.3, 1.5, -1.8, .42, PALE, .04)
    for s in (-1, 1):
        span('Becken', min(s * 1.5, s * 1.25), -1.82, -.3, max(s * 1.5, s * 1.25), -.4, .42, PALE, .04)
    span('Beckengrund', -1.3, -1.85, -.3, 1.3, -.4, .06, WET)
    card('Spiegel', [(-1.27, -1.82, .3), (1.27, -1.82, .3), (1.27, -.44, .3), (-1.27, -.44, .3)], POOL)
    ivy(1.55, -.56, 2.1, .9, 1.4, 12)
    light('licht_pflanze', (0, -1.3, .9))
    finish('terrassenwand_speier')


def treppe():
    """The flight between two terraces: 0 is the upper ground at the line, it runs 215 units south; two cheeks, bowls of
    fire above, birds below."""
    w.start()
    L, n = 215 / 48, 10
    r = Random(3)
    for k in range(n):
        y1, y0, z = -k * L / n, -(k + 1) * L / n, -(k + .5) * STEP / n
        x = -3.98
        while x < 3.97:
            wd = min(r.uniform(1.1, 2.0), 3.98 - x)
            if 3.98 - x - wd < .5:
                wd = 3.98 - x
            box('Stufe', (x + wd / 2, (y0 + y1) / 2 - .02, z - .2), (wd - .015, y1 - y0 + .04, .4), PALE if r.random() < .6 else WALL, .025)
            x += wd
    for s in (-1, 1):
        for k in range(3):
            y1, y0 = .3 - k * 1.6, .3 - (k + 1) * 1.6 - .02
            z = .42 - k * STEP * .36
            span('Wange', min(s * 3.96, s * 5.05), y0, -STEP - .4, max(s * 3.96, s * 5.05), y1, z, WALL, .02)
            box('Wangenplatte', (s * 4.5, (y0 + y1) / 2, z + .06), (1.24, y1 - y0 + .06, .14), PALE, .025)
        box('Schalenfuss', (s * 4.5, -.4, .72), (.8, .8, .46), WALL, .03)
        lathe('Schale', s * 4.5, -.4, [(.2, .94), (.52, 1.12), (.62, 1.32), (.55, 1.32), (.42, 1.2)], BRONZE, 14)
        w.disc('Glut', s * 4.5, -.4, 1.22, .46, DARK, 14)
        light('licht_feuer', (s * 4.5, -.4, 1.2))
        zb = .42 - 2 * STEP * .36 + .13
        bird(s * 4.5, -3.75, zb, .95, PALE, 80, 30)
        ivy(s * 5.1, -2.0, .3, 1.7, 1.7, 20 + s, 90 * s)
    finish('treppe_terrasse', limit=14000)


# ------------------------------------------------------------------ walls
def tempelmauer():
    for name, row, seed in (('tempelmauer_a', 0, 1), ('tempelmauer_b', 3, 2)):
        w.start()
        span('Mauer', -2, -.42, -STEP - .2, 2, .42, 2.2, WALL)
        span('Sockel', -2, -.56, -STEP - .2, 2, .56, .3, DARK, .03)
        for t in (False, True):
            band(row, -2, 2, -.44 if not t else .44, 1.3, 2.05, t)
        gable(-2, 2, 0, 1.0, 2.2, .62)
        ivy(-.4 if seed == 1 else .9, -.95, 2.25, 1.6, 1.9, seed)
        ivy(.8, .95, 2.25, 1.7, 2.0, seed + 4, 180)
        tuft(-1.3, -.75, 0, .6, seed)
        tuft(1.2, .78, 0, .7, seed + 1)
        finish(name)
    w.start()
    r = Random(9)
    tops = [2.2, 1.9, 1.2, .7, 1.1, 1.75, 2.2, 2.2]
    for k, t in enumerate(tops):
        span('Mauer', -2 + k * .5, -.42, -STEP - .2, -1.5 + k * .5, .42, t, WALL, .02)
    span('Sockel', -2, -.56, -STEP - .2, 2, .56, .3, DARK, .03)
    gable(-2, -1.45, 0, 1.0, 2.2, .62)
    gable(1.0, 2, 0, 1.0, 2.2, .62)
    for k in range(9):
        s = r.uniform(.2, .45)
        box('Brocken', (r.uniform(-1.2, 1.0), r.choice([-1, 1]) * r.uniform(.7, 1.2), s * .3), (s * 1.6, s, s * .8), WALL, .03, (r.uniform(-25, 25), r.uniform(-25, 25), r.uniform(0, 90)))
    ivy(-.4, -.45, 1.3, 1.8, 1.3, 31)
    ivy(-.3, .45, 1.3, 2.0, 1.3, 32, 180)
    tuft(0, -.9, 0, .8, 33)
    tuft(.5, .9, 0, .7, 34)
    finish('tempelmauer_bruch')
    w.start()
    span('Pfeiler', -.62, -.62, -STEP - .2, .62, .62, 2.75, WALL, .03)
    span('Sockel', -.78, -.78, -STEP - .2, .78, .78, .4, DARK, .03)
    span('Kranz', -.76, -.76, 2.6, .76, .76, 2.86, PALE, .03)
    hip(0, 0, 2.86, 1.05, .95)
    finish('mauerpfeiler')


def tempeltor():
    """The gate of a way from court to court: two double pillars, a beam with the birds, a roof of tiles."""
    w.start()
    for s in (-1, 1):
        for y in (-.62, .62):
            column(s * 4.5, y, -.05, 4.3, .34)
        span('Torsockel', s * 4.5 - .85, -1.15, -.3, s * 4.5 + .85, 1.15, .1, DARK, .04)
    span('Balken', -5.3, -.85, 4.3, 5.3, .85, 5.0, WALL, .03)
    for t in (False, True):
        band(0, -5.2, 5.2, -.87 if not t else .87, 4.32, 4.98, t)
    gable(-5.6, 5.6, 0, 1.55, 5.05, 1.0)
    for s in (-1, 1):
        cyl('Firstknauf', s * 5.6, 0, 6.0, 6.5, .16, BRONZE, .05, 8)
        rod('Kette', (s * 2.6, -.7, 4.3), (s * 2.6, -.7, 3.75), .02, BRONZE, 4)
        smooth(blob('Laterne', (s * 2.6, -.7, 3.55), .22, SIGN, 1, (1, 1, 1.3)))
    light('licht_pflanze', (-2.6, -.7, 3.2))
    light('licht_pflanze', (2.6, -.7, 3.2))
    ivy(-3.4, -1.5, 5.1, 2.0, 1.5, 41)
    ivy(3.0, 1.5, 5.1, 2.4, 1.7, 42, 180)
    finish('tempeltor', limit=14000)


def wandelgang():
    """A roofed walk over a way (it runs north and south): eight columns, rafters, half of the tiles fallen."""
    w.start()
    r = Random(4)
    ys = (-3.9, -1.3, 1.3, 3.9)
    for s in (-1, 1):
        for y in ys:
            column(s * 2.95, y, -.05, 3.5, .3)
        span('Laengsbalken', s * 2.95 - .28, -4.5, 3.5, s * 2.95 + .28, 4.5, 3.85, WALL, .03)
    H, Z = 1.35, 3.85
    n = 7
    for k in range(n + 1):
        y = -4.4 + k * 8.8 / n
        for s in (-1, 1):
            box('Sparren', (s * 1.7, y, Z + H / 2), (math.hypot(3.4, H), .13, .16), DARK, 0, (0, s * math.degrees(math.atan2(H, 3.4)), 0))
    rod('Firstbalken', (0, -4.5, Z + H), (0, 4.5, Z + H), .12, DARK, 6)
    gone = {(-1, 2), (-1, 3), (1, 4), (1, 5), (1, 3), (-1, 6)}
    sl = math.hypot(3.4, H)
    for k in range(n):
        y0, y1 = -4.4 + k * 8.8 / n, -4.4 + (k + 1) * 8.8 / n
        for s in (-1, 1):
            low = 1.0
            if (s, k) in gone:
                low = r.choice([0, .4])
            if low == 0:
                continue
            P = lambda y, t: (s * 3.4 * t, y, Z + H * (1 - t) + .13)
            a, b = (y0, y1) if s < 0 else (y1, y0)
            card('Ziegel', [P(b, low), P(a, low), P(a, 0), P(b, 0)], TILE, ((b / 4, 1 - sl * low / 4), (a / 4, 1 - sl * low / 4), (a / 4, 1), (b / 4, 1)))
            card('Ziegel unten', [(q[0], q[1], q[2] - .06) for q in (P(a, low), P(b, low), P(b, 0), P(a, 0))], DARK)
    ivy(-3.3, .4, 3.9, 2.6, 2.0, 51, -90)
    ivy(3.3, -2.2, 3.9, 2.4, 1.8, 52, 90)
    ivy(.6, -4.45, 4.9, 2.6, 1.0, 53)
    for s, y in ((-1, 2.4), (1, .2)):
        for k in range(4):
            box('Ziegelbruch', (s * (2.3 + r.uniform(-.3, .9)), y + r.uniform(-.8, .8), .06), (.34, .28, .07), TILE, 0, (r.uniform(-15, 15), r.uniform(-15, 15), r.uniform(0, 180)))
    finish('wandelgang', limit=14000)


# ------------------------------------------------------------------ the cistern
def shaft(hx, hy, deep, mat=WET):
    t = .35
    span('Schacht N', -hx - t, hy, -deep, hx + t, hy + t, -.02, mat)
    span('Schacht S', -hx - t, -hy - t, -deep, hx + t, -hy, -.02, mat)
    for s in (-1, 1):
        span('Schacht', min(s * hx, s * (hx + t)), -hy, -deep, max(s * hx, s * (hx + t)), hy, -.02, mat)


def zisternengitter():
    """A bronze grating in the floor (one walks over it) with the lit water of the cistern under it."""
    w.start()
    a = 1.62
    shaft(a, a, 3.7)
    for s in (-1, 1):
        span('Rahmen', -a - .32, min(s * a, s * (a + .32)), -.3, a + .32, max(s * a, s * (a + .32)), .045, PALE, .02)
        span('Rahmen', min(s * a, s * (a + .32)), -a, -.3, max(s * a, s * (a + .32)), a, .045, PALE, .02)
    for k in range(-3, 4):
        x = k * a / 3.5
        h = math.sqrt(max(0, a * a - x * x)) if abs(k) < 3 else a
        span('Stab', x - .035, -a, -.05, x + .035, a, .02, BRONZE)
        span('Stab', -a, x - .035, -.05, a, x + .035, .02, BRONZE)
    for q, t in ((1.1, .09), (.5, .08)):
        w.ring_wall('Ring', 0, 0, -.05, .035, q, q - t, BRONZE, 24)
    span('Bogen', -1.2, a - .05, -3.6, -.9, a + .02, -.9, PALE)
    span('Bogen', .9, a - .05, -3.6, 1.2, a + .02, -.9, PALE)
    span('Bogen', -1.2, a - .06, -.9, 1.2, a + .02, -.6, PALE)
    span('Zeichen', -.9, a - .02, -1.5, .9, a + .02, -1.2, SIGN)
    light('licht_pflanze', (0, .2, -1.7))
    finish('zisternengitter', block=False, limit=9000)


def zisternenbruch():
    """The floor has fallen into the cistern: a hole of 8 x 6 m, columns stand in the water below."""
    w.start()
    r = Random(6)
    hx, hy, deep = 3.9, 2.9, 3.8
    shaft(hx, hy, deep)
    for side in range(4):                                   # slabs that jut out over the hole
        long, across = (hx, hy) if side % 2 == 0 else (hy, hx)
        p = -long - .5
        while p < long + .4:
            wd = r.uniform(.7, 1.3)
            jut = r.uniform(.05, .6)
            c = across + .5 - jut / 2
            x, y, sx, sy = (p + wd / 2, c, wd - .03, 1.0 + jut) if side % 2 == 0 else (c, p + wd / 2, 1.0 + jut, wd - .03)
            s = -1 if side >= 2 else 1
            box('Bodenplatte', (x if side % 2 == 0 else x * s, y * s if side % 2 == 0 else y, -.08 + r.uniform(0, .05)), (sx, sy, .26), PALE if r.random() < .5 else WALL, .03, (r.uniform(-2, 2), r.uniform(-2, 2), 0))
            p += wd
    for x in (-2.5, 0, 2.5):                                # arches in the north wall
        span('Bogenpfeiler', x - .22, hy - .22, -deep, x + .22, hy, -.3, PALE, .02)
    span('Bogenbalken', -hx, hy - .26, -.75, hx, hy, -.4, PALE, .02)
    for x in (-1.25, 1.25):
        span('Zeichen', x - .55, hy - .04, -1.5, x + .55, hy, -1.15, SIGN)
    column(-1.9, .7, -deep, .9, .36, PALE, True, 1)
    column(1.0, 1.0, -deep, -.7, .36, PALE, True, 2)
    column(2.6, -.6, -deep, .2, .36, PALE, True, 3)
    ob = smooth(rod('Gestuerzt', (-3.2, -1.7, -3.2), (.6, -.4, -1.9), .34, PALE, 12))
    for k in range(6):
        s = r.uniform(.4, .9)
        box('Brocken', (r.uniform(-3, 3), r.uniform(-1.8, 1.4), -3.25), (s * 1.4, s, s * .6), WALL, .04, (r.uniform(-25, 25), r.uniform(-25, 25), r.uniform(0, 90)))
    ivy(-2.4, hy - .3, .05, 2.0, 2.2, 61)
    ivy(2.0, hy - .3, .05, 2.4, 1.7, 62)
    ivy(-hx + .2, -.6, .05, 2.0, 1.8, 63, 90)
    for x, y in ((-4.4, 3.2), (4.3, 2.0), (-4.5, -2.4), (3.4, -3.3)):
        tuft(x, y, .05, .7, int(x * 10))
    light('licht_pflanze', (-1.2, .6, -1.9))
    light('licht_pflanze', (2.0, .2, -1.9))
    finish('zisternenbruch', limit=14000)


# ------------------------------------------------------------------ landmarks and small things
def vogelbrunnen():
    """The fountain: the great bird over two basins."""
    w.start()
    n = 24
    lathe('Beckenrand', 0, 0, [(3.3, -.2), (3.3, .5), (3.42, .56), (3.42, .7), (2.86, .7), (2.86, .1)], PALE, n)
    lathe('Stufe', 0, 0, [(3.95, -.3), (3.95, .2), (3.3, .2)], WALL, n)
    w.disc('Spiegel', 0, 0, .5, 2.9, POOL, n)
    w.disc('Grund', 0, 0, .12, 2.9, WET, n)
    lathe('Stiel', 0, 0, [(.95, .1), (.8, .6), (.48, 1.0), (.5, 1.5), (.9, 1.75), (1.75, 2.0), (1.85, 2.14), (1.62, 2.14), (1.5, 2.0)], PALE, n)
    w.disc('Spiegel oben', 0, 0, 2.07, 1.62, POOL, n)
    for k in range(n):
        if k % 4 == 3:
            continue
        a, b = math.tau * k / n, math.tau * (k + 1) / n
        P = lambda t, q, z: (q * math.cos(t), q * math.sin(t), z)
        card('Schleier', [P(a, 2.12, .5), P(b, 2.12, .5), P(b, 1.87, 2.1), P(a, 1.87, 2.1)], FALL, ((k / 3, 0), ((k + 1) / 3, 0), ((k + 1) / 3, 1), (k / 3, 1)))
    lathe('Sockel', 0, 0, [(.75, 2.0), (.7, 2.5), (.86, 2.6), (.86, 2.78), (0, 2.78)], PALE, 12)
    bird(0, .1, 2.76, 2.3, PALE, 66, -4)
    light('licht_pflanze', (0, -2.4, 1.1))
    light('licht_pflanze', (0, 2.0, 1.1))
    finish('vogelbrunnen', limit=16000)


def vogelkoloss():
    """The head of a bird of stone, tall as a house once, half sunk in the court; the tip of a wing stands beside it."""
    w.start()
    smooth(blob('Kopf', (0, 0, .9), 1.9, PALE, 3, (1.0, 1.25, .95)))
    smooth(blob('Stirn', (0, -.75, 1.95), 1.1, PALE, 2, (1.25, 1.15, .62)))
    path = [(0, -1.5, 1.35), (0, -2.6, 1.3), (0, -3.6, .85), (0, -4.2, .05)]
    ob = smooth(kit.tube('Schnabel', path, [1.0, .78, .44, .06], BRONZE, n=12))
    ob = smooth(kit.tube('Unterschnabel', [(0, -1.4, .55), (0, -2.4, .4), (0, -3.1, .1)], [.72, .5, .12], DARK, n=10))
    for s in (-1, 1):
        smooth(blob('Auge', (s * 1.35, -1.3, 1.65), .36, SIGN, 2, (.6, 1, 1)))
        ob = w.ring_wall('Augenring', 0, 0, -.12, .12, .55, .38, BRONZE, 18)
        for v in ob.data.vertices:
            x, y, z = v.co
            v.co = (s * (1.5 + z), -1.3 + x, 1.65 + y)
    for k in range(-3, 4):
        l = 2.7 - abs(k) * .35                               # the crest sweeps back over the skull
        box('Haubenfeder', (k * .46, 1.25 + abs(k) * .05, 2.35 - abs(k) * .2), (.36, l, .26), DARK if k % 2 else PALE, .06, (16 - abs(k) * 3, 0, -k * 9))
    for s in (-1, 1):
        box('Braue', (s * 1.25, -1.35, 2.12), (.9, .5, .2), PALE, .06, (-12, s * 22, s * 28))
    r = Random(8)
    feather_fan(3.1, .8, -.6, 1, 4.6, 78, 22, 6, WALL, .1, .26)
    for k in range(11):
        s = r.uniform(.3, .8)
        a = r.uniform(0, math.tau)
        box('Brocken', (math.cos(a) * r.uniform(2.3, 3.6), .4 + math.sin(a) * r.uniform(1.8, 2.8), s * .25), (s * 1.5, s, s * .8), WALL, .05, (r.uniform(-25, 25), r.uniform(-25, 25), r.uniform(0, 90)))
    ivy(-1.3, -1.35, 2.2, 1.6, 1.9, 71, -50)
    ivy(1.7, .9, 2.2, 2.2, 2.0, 72, 100)
    for k in range(6):
        tuft(math.cos(k) * 2.7, math.sin(k) * 2.5 + .3, 0, .75, 73 + k)
    light('licht_pflanze', (-1.9, -1.9, 1.7))
    light('licht_pflanze', (1.9, -1.9, 1.7))
    finish('vogelkoloss', limit=14000)


def glockenhaus():
    """The house of the bell: a platform, four pillars, two roofs one over the other, the bronze bell."""
    w.start()
    box('Podest', (0, 0, .1), (5.6, 5.6, .5), WALL, .05)
    box('Podest', (0, 0, .42), (4.7, 4.7, .26), PALE, .04)
    for sx in (-1, 1):
        for sy in (-1, 1):
            column(sx * 1.75, sy * 1.75, .52, 3.9, .24)
    for s in (-1, 1):
        span('Balken', -2.1, s * 1.75 - .2, 3.9, 2.1, s * 1.75 + .2, 4.25, WALL, .02)
        span('Balken', s * 1.75 - .2, -2.1, 3.9, s * 1.75 + .2, 2.1, 4.25, WALL, .02)
    hip(0, 0, 4.25, 3.0, 1.25, 1.1)
    span('Aufsatz', -1.0, -1.0, 5.2, 1.0, 1.0, 5.95, WALL, .03)
    for s in (-1, 1):
        span('Zeichen', -.5, min(s * 1.0, s * 1.03), 5.55, .5, max(s * 1.0, s * 1.03), 5.8, SIGN)
    hip(0, 0, 5.95, 1.75, 1.15)
    rod('Joch', (-1.75, 0, 4.05), (1.75, 0, 4.05), .13, DARK, 8)
    lathe('Glocke', 0, 0, [(.0, 3.6), (.34, 3.56), (.55, 3.3), (.62, 2.7), (.72, 2.3), (.9, 2.05), (.82, 2.05), (.6, 2.4)], BRONZE, 18)
    rod('Kloeppel', (0, 0, 3.2), (0, 0, 1.85), .07, DARK, 6)
    light('licht_laterne', (0, -1.9, 2.6))
    finish('glockenhaus', limit=14000)


def kleines():
    w.start()                                              # the lantern of the ways
    box('Fuss', (0, 0, .1), (.8, .8, .34), DARK, .04)
    cyl('Saeule', 0, 0, .25, 1.05, .19, PALE, .15, 8)
    box('Tisch', (0, 0, 1.12), (.72, .72, .16), PALE, .03)
    for sx in (-1, 1):
        for sy in (-1, 1):
            box('Holm', (sx * .22, sy * .22, 1.42), (.1, .1, .46), PALE)
    box('Licht', (0, 0, 1.42), (.36, .36, .42), SIGN)
    hip(0, 0, 1.66, .56, .42, .06)
    light('licht_laterne', (0, 0, 1.45))
    finish('steinlaterne', block=True, limit=4000)
    for name, seed, k in (('grasbueschel_a', 1, 4), ('grasbueschel_b', 2, 2)):
        w.start()
        r = Random(seed)
        for i in range(k):
            tuft(r.uniform(-.5, .5), r.uniform(-.35, .35), 0, r.uniform(.6, 1.0), seed * 10 + i)
        finish(name, block=False)


PARTS = [terrassenwand, terrassenwand_speier, treppe, tempelmauer, tempeltor, wandelgang, zisternengitter, zisternenbruch, vogelbrunnen, vogelkoloss, glockenhaus, kleines]


def main():
    materials()
    for p in PARTS:
        if ONLY and p.__name__ not in ONLY:
            continue
        p()
        print('GEBAUT', p.__name__)


if __name__ == '__main__':
    main()
