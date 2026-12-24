"""Kit of the desert level "Die Wüste aus Glas" in Blender 5.3 (Claude, 24.12.2026).

A thunderstorm has burnt a desert to glass: frozen waves with curled crests, rows of spikes, branched trees of glass made
by lightning, holes with molten glass, dark half molten ruins, iron rods that once caught the lightning. Materials:
materialien_glaswueste.py. The workbench is the one of the castle.

  blender -b --factory-startup -P FirstGame_ArtPack/world3d/glaswueste/quellen/build_bausatz_glaswueste.py -- [--only GROUP ...]

Writes bausatz/<piece>/<piece>.obj, .mtl and .json (origin: the piece's foot at its modelled (0, 0); axes: Z up, -Y south,
+X east). The materials glas_* carry their own UVs: u runs round the body, v from the foot (0) to the thin edge or tip
(1); the game lets light through where the glass is thin (godot/shaders/glass_part.gdshader). Light markers: licht_feuer
(bowls of molten glass with flames), licht_laterne (lightning caught in glass), licht_koralle (the glow of molten glass
from below, without flames), licht_pflanze (turquoise crystals), licht_bluete (the violet trees).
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

BLACK, WAVE, VIOLET, CLEAR = 'glas_schwarz', 'glas_welle', 'glas_violett', 'glas_klar'
WALL, ROCK, MELT, IRON, LAVA, SAND, WOOD, CLOTH = 'mauer_dunkel', 'fels_dunkel', 'schmelz', 'eisen', 'glut', 'boden_sand', 'holz_dunkel', 'tuch_violett'
DRIFT, STRIKE, GLOWCRACK = 'decal_sand', 'decal_einschlag', 'decal_glutriss'
GLOW = {MELT, LAVA, STRIKE, GLOWCRACK}
CUT = {DRIFT, STRIKE, GLOWCRACK}
ALL = [BLACK, WAVE, VIOLET, CLEAR, WALL, ROCK, MELT, IRON, LAVA, SAND, WOOD, CLOTH, DRIFT, STRIKE, GLOWCRACK]


def materials():
    for name in ALL:
        m = kit.material(name, (.5, .5, .5), image=Path('materialien') / name / f'{name}_farbe.png', emission=1.0 if name in GLOW else 0)
        if name in CUT:
            tree = m.node_tree
            tex = next(n for n in tree.nodes if n.type == 'TEX_IMAGE' and n.image.filepath.endswith('_farbe.png'))
            tree.links.new(tex.outputs['Alpha'], tree.nodes['Principled BSDF'].inputs['Alpha'])


def start():
    kit.start_part()


def smoothstep(a, b, x):
    t = min(1, max(0, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)


# ------------------------------------------------------------------ glass bodies with their own UVs
def with_uv(name, verts, faces, uv, mat, smooth):
    ob = mesh(name, verts, faces, mat)
    layer = ob.data.uv_layers.active.data
    for loop in ob.data.loops:
        layer[loop.index].uv = uv[loop.vertex_index]
    if smooth:
        for p in ob.data.polygons:
            p.use_smooth = True
    return ob


def skin(name, rings, mat, vs, closed=True, smooth=False, us=1.0):
    """A body over rings of the same number of points (its foot first); u runs round it (us repeats), v per ring."""
    n = len(rings[0])
    cols = n + 1 if closed else n
    verts, uv = [], []
    for ring, v in zip(rings, vs):
        for k in range(cols):
            verts.append(tuple(ring[k % n]))
            uv.append((k / (cols - 1) * us, v))
    faces = []
    for j in range(len(rings) - 1):
        for k in range(cols - 1):
            a, b = j * cols + k, (j + 1) * cols + k
            if (Vector(verts[b]) - Vector(verts[b + 1])).length < 1e-5:
                faces.append((a, a + 1, b))
            elif (Vector(verts[a]) - Vector(verts[a + 1])).length < 1e-5:
                faces.append((a, b + 1, b))
            else:
                faces.append((a, a + 1, b + 1, b))
    return with_uv(name, verts, faces, uv, mat, smooth)


def ring_at(c, d, r, n, turn=0.0, squash=1.0):
    """n points of radius r round c in the plane across the direction d."""
    d = Vector(d).normalized()
    a = d.cross(Vector((0, 1, 0)))
    if a.length < .1:
        a = d.cross(Vector((1, 0, 0)))
    a.normalize()
    b = d.cross(a).normalized()
    return [tuple(Vector(c) + (a * math.cos(turn + k * math.tau / n) + b * math.sin(turn + k * math.tau / n) * squash) * r) for k in range(n)]


def spike(x, y, h, r, lean=(0.0, 0.0), n=5, mat=BLACK, turn=0.0, z=0.0, bend=0.0, v0=0.0, squash=.8):
    """A sharp shard of glass that grows out of the ground: broad foot, a facet edge in the middle, a long tip."""
    foot, tip = Vector((x, y, z)), Vector((x + lean[0], y + lean[1], z + h))
    d = tip - foot
    mid1, mid2 = foot + d * .22, foot + d * .62 + Vector((bend, bend * .4, 0))
    rings = [ring_at(foot, (0, 0, 1), r, n, turn, squash), ring_at(mid1, d, r * .96, n, turn + .16, squash),
             ring_at(mid2, d, r * .5, n, turn + .3, squash), [tuple(tip)] * n]
    return skin('Glasspitze', rings, mat, [v0, v0 + (1 - v0) * .22, v0 + (1 - v0) * .64, 1.0])


def horn(pts, radii, mat=BLACK, n=6, v0=0.0, v1=1.0, smooth=True, us=1.0):
    """A bent spike along points; the last radius may be 0."""
    P = [Vector(p) for p in pts]
    rings = []
    for i, (p, r) in enumerate(zip(P, radii)):
        d = P[min(i + 1, len(P) - 1)] - P[max(0, i - 1)]
        rings.append([tuple(p)] * n if r <= 0 else ring_at(p, d, r, n, .2))
    return skin('Glashorn', rings, mat, [v0 + (v1 - v0) * i / (len(P) - 1) for i in range(len(P))], smooth=smooth, us=us)


def plate(x, y, z, r, seed, tilt=(0, 0), thick=.1, mat=BLACK, n=6, squash=1.0):
    """A broken plate of glass: an uneven polygon, its edge thin and light."""
    rng = Random(seed)
    a0 = rng.random() * 6
    out = []
    for k in range(n):
        a = a0 + k * math.tau / n + rng.uniform(-.25, .25)
        q = r * rng.uniform(.72, 1.1)
        out.append((math.cos(a) * q, math.sin(a) * q * squash))
    tx, ty = math.radians(tilt[0]), math.radians(tilt[1])

    def at(px, py, dz):
        return (x + px, y + py, z + dz + py * math.tan(tx) + px * math.tan(ty))
    rings = [[at(px * .96, py * .96, 0) for px, py in out], [at(px, py, thick) for px, py in out], [at(px * .9, py * .9, thick * 1.25) for px, py in out], [at(0, 0, thick * 1.3)] * n]
    return skin('Glasplatte', rings, mat, [.2, 1.0, .5, .15])


def splinters(x, y, r, n, seed, h=(.2, .6), mat=BLACK, keep=0.0):
    rng = Random(seed)
    for _ in range(n):
        a, q = rng.random() * math.tau, keep + (r - keep) * math.sqrt(rng.random())
        hh = rng.uniform(*h)
        px, py = x + math.cos(a) * q, y + math.sin(a) * q
        spike(px, py, hh, hh * rng.uniform(.16, .26), (math.cos(a) * hh * rng.uniform(.1, .5), math.sin(a) * hh * rng.uniform(.1, .5)), 4, mat, rng.random() * 3)


def dune(x, y, rx, ry, h, seed, name='Duene'):
    ob = blob(name, (x, y, 0), 1.0, SAND, 3, (rx, ry, h))
    rng = Random(seed)
    k1, k2 = rng.random() * 6, rng.random() * 6
    for v in ob.data.vertices:
        z = max(0.0, v.co.z)
        lee = .5 + .5 * math.sin(v.co.x / max(rx, .1) * 2.2 + k1)
        v.co.z = z * (.8 + .25 * lee + .08 * math.sin(v.co.y * 3 + k2))
    for p in ob.data.polygons:
        p.use_smooth = True
    return ob


def flat_card(name, mat, a, b, z=.02):
    return card(name, [(-a, -b, z), (a, -b, z), (a, b, z), (-a, b, z)], mat)


# ------------------------------------------------------------------ the frozen sea
# The outline of a breaker in its own height, as one sees it from the side: q (its way is -), z, v (0 at the ground, 1 at
# the tip). OUTER runs from the foot of its back over the crest into the hook, INNER from the hook through the hollow to
# the front foot. Each point of OUTER has its partner in INNER, the band between them is the glass.
OUTER = [(1.02, -.04, 0.0), (.80, .11, .08), (.63, .30, .18), (.47, .53, .29), (.26, .76, .41), (.0, .925, .53), (-.27, .995, .64), (-.53, .945, .74), (-.72, .79, .83), (-.79, .59, .90), (-.72, .41, .95), (-.56, .33, .98), (-.41, .40, 1.0)]
INNER = [(-.56, -.04, 0.0), (-.20, .06, .08), (.03, .20, .18), (.15, .42, .29), (.10, .62, .41), (-.06, .765, .53), (-.26, .82, .64), (-.44, .785, .74), (-.565, .68, .83), (-.60, .565, .90), (-.565, .46, .95), (-.50, .42, .98), (-.41, .40, 1.0)]


def _fine(row, parts=2):
    """The outline with points between its points (Catmull-Rom), so that a curl is round."""
    out = []
    for i in range(len(row) - 1):
        p0, p1, p2, p3 = row[max(0, i - 1)], row[i], row[i + 1], row[min(len(row) - 1, i + 2)]
        for j in range(parts):
            t = j / parts
            out.append(tuple(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3) for a, b, c, d in zip(p0, p1, p2, p3)))
    return out + [row[-1]]


OUTER, INNER = _fine(OUTER), _fine(INNER)
LEAN = .62                     # a breaker leans back, away from the camera, so that its curl is seen from above too


def breaker(at, high, seed, wide, roll=(0, -1), deep=(1, 0), ridges=9, spray=4):
    """One breaker: a single body of glass, broad where it rises from the ground (wide: along deep) and drawn together to
    a claw over its hollow. The ridges of its flow run from the foot to the tip and shine (u in steps of a half). roll:
    the way it breaks (x, y), deep: away from the camera."""
    rng = Random(seed)
    m = ridges * 2                                          # points round the body: ridge, furrow, ridge ...
    f1, f2, f3 = rng.random() * 6, rng.random() * 6, rng.uniform(-.10, .10)
    furrow = [rng.uniform(.70, .88) for _ in range(ridges)]
    push = [rng.uniform(-.16, .16) for _ in range(ridges)]
    rings, vs, spine = [], [], []
    for i, ((qo, zo, v), (qi, zi, _)) in enumerate(zip(OUTER, INNER)):
        cq, cz = (qo + qi) / 2, (zo + zi) / 2
        eq, ez = qo - qi, zo - zi                           # from the hollow to the back
        h = math.hypot(eq, ez) / 2
        eq, ez = (eq / (2 * h), ez / (2 * h)) if h > 1e-4 else (0.0, 1.0)
        w_ = wide * .5 * ((1 - v) ** 1.5 * .93 + .07) * (1 - smoothstep(.80, 1.0, v))
        mid = (LEAN * max(0.0, cz) + .035 * math.sin(v * 6 + f1) + f3 * v) * high
        ring = []
        for k in range(m):
            phi = math.tau * (k + (push[k // 2] if k % 2 == 0 else 0.0)) / m
            r = 1.0 if k % 2 == 0 else furrow[k // 2]
            r += .05 * math.sin(v * 9 + k + f2) * (1 - v)
            across, along = math.cos(phi) * r, math.sin(phi) * r
            bend = -.55 * along * along * h                 # its flanks reach forward round the hollow
            q = cq + eq * (across * h + bend)
            z = cz + ez * (across * h + bend)
            d = mid + along * w_
            z = max(z, -.05)
            ring.append((at[0] - roll[0] * q * high + deep[0] * d, at[1] - roll[1] * q * high + deep[1] * d, z * high))
        rings.append(ring if i < len(OUTER) - 1 else [tuple(sum(c) / m for c in zip(*ring))] * m)
        vs.append(v)
        spine.append(((qo, zo), (eq, ez), w_, mid))
    skin('Glaswelle', rings, WAVE, vs, smooth=True, us=ridges / 2)
    def world(q, z, d):
        return (at[0] - roll[0] * q * high + deep[0] * d, at[1] - roll[1] * q * high + deep[1] * d, z * high)
    for _ in range(spray):                                   # spray that froze on its back and its flanks
        i = rng.randrange(5, len(OUTER) - 8)
        (qo, zo), (eq, ez), w_, mid = spine[i]
        (q2, z2), _, _, mid2 = spine[i + 2]
        side = rng.choice((-1, 0, 1, 1))
        ll = high * rng.uniform(.12, .26) * (1.0 if side else .8)
        tq, tz = q2 - qo, z2 - zo
        k = math.hypot(tq, tz) or 1
        tq, tz = tq / k, tz / k
        a0 = (qo - eq * (.10 if side else .02), zo - ez * (.10 if side else .02), mid + side * w_ * .72)
        lq, out = ll / high, side * ll
        horn([world(*a0), world(a0[0] + (eq * .55 + tq * .3) * lq, a0[1] + (ez * .55 + tz * .3) * lq, a0[2] + out * .45),
              world(a0[0] + (eq * .75 + tq * 1.0) * lq, a0[1] + (ez * .75 + tz * 1.0) * lq, a0[2] + out * .7)],
             [ll * .19, ll * .11, 0], WAVE, 4, .62, 1.0, smooth=False)


def shards(points, high, rng):
    for x, y in points:
        h = high * rng.uniform(.14, .36)
        spike(x, y, h, .045 * high + .07, (rng.uniform(-.3, .3) * h, rng.uniform(-.3, .3) * h), 5, BLACK, rng.random())


def breakers(name, items, note, seed, limit=5200, shard=5, reach=(3.0, 2.0)):
    """Breakers along X, all rolling toward -Y: a wall or an edge of the frozen sea that runs north and south. The game
    turns the piece by 90 degrees (they roll east) or mirrors it (west); +X then lies in the north. items: place x, y,
    height, width of the foot, turn of its way in degrees."""
    start()
    rng = Random(seed)
    for i, (x, y, high, wide, turn) in enumerate(items):
        a = math.radians(turn)
        breaker((x, y), high, seed * 31 + i, wide, roll=(math.sin(a), -math.cos(a)), ridges=9 if high > 1.6 else 6, spray=5 if high > 1.6 else 1)
    shards([(rng.uniform(-.5, .5) * reach[0] * 2, rng.choice((-.8, 1)) * reach[1] * rng.uniform(.9, 1.1)) for _ in range(shard)], max(i[2] for i in items), rng)
    finish(name, limit=limit, ground=False, note=note)


def surf(name, items, seed, note):
    """A low row of small breakers that run along X behind one another; one looks over it."""
    start()
    rng = Random(seed)
    for i, (x, y, high, wide, turn) in enumerate(items):
        a = math.radians(turn)
        breaker((x, y), high, seed * 31 + i, wide, roll=(math.cos(a), math.sin(a)), deep=(0, 1), ridges=7, spray=2)
    shards([(rng.uniform(-2.9, 2.9), rng.choice((-.6, .8)) * rng.uniform(.8, 1.2)) for _ in range(6)], 1.2, rng)
    finish(name, limit=5200, ground=False, note=note)


def waves():
    breakers('welle_1', [(-1.55, .1, 2.7, 3.3, 6), (1.5, -.25, 2.15, 3.0, -9), (-2.75, -.55, 1.05, 1.5, 22), (.15, -.95, 1.15, 1.5, -14), (2.75, .75, 1.3, 1.6, 10)],
             'Erstarrte Brecher, 6 m lang (entlang X), 2,7 m hoch: breiter Fuß, die Fließrippen laufen in einer Kralle zusammen; sie schlagen nach Süden (-Y) über, das Spiel dreht das Teil um 90 Grad.', 501)
    breakers('welle_2', [(-1.2, .0, 3.1, 3.8, -5), (1.9, .25, 2.4, 2.8, 12), (-2.7, .65, 1.5, 1.6, 0), (.6, -1.15, 1.25, 1.6, 18), (2.7, -.8, .95, 1.3, -16)],
             'Größere Brecher, 6 m lang, 3,1 m hoch.', 502)
    breakers('welle_3', [(-.1, .1, 2.6, 2.9, 4), (.95, -.55, 1.15, 1.4, -20), (-1.05, -.5, .85, 1.2, 24)], 'Einzelner Brecher, 2,6 m hoch, mit zwei kleinen am Fuß: für den offenen Boden.', 503, shard=3, reach=(1.3, 1.5))
    breakers('welle_gross', [(-.4, .3, 6.6, 7.0, 3), (2.6, -.9, 3.6, 3.6, -14), (-2.7, -1.6, 2.6, 2.8, 16), (.9, -2.9, 1.7, 2.0, -6)],
             'Riesiger Brecher, 6,6 m hoch, mit kleineren am Fuß: Rand des Levels und Nordseite des Kraters.', 504, reach=(2.6, 4.4))
    surf('welle_flach_1', [(-1.9, .1, 1.35, 1.7, 5), (.15, -.1, 1.15, 1.5, -8), (2.0, .1, 1.3, 1.7, 3), (-.7, .5, .7, 1.0, 14)], 505,
         'Niedrige Brandung, 6 m lang (entlang X), 1,3 m hoch: kleine Brecher, die nach Osten laufen (man sieht darüber).')
    surf('welle_flach_2', [(-2.2, .0, 1.05, 1.4, -6), (-.75, .15, 1.2, 1.5, 9), (.8, -.1, .95, 1.4, -4), (2.2, .1, 1.15, 1.5, 7)], 506,
         'Niedrige Brandung, 6 m lang, 1,2 m hoch, vier kleine Brecher.')


# ------------------------------------------------------------------ spikes
def cluster(name, items, note, lit=None, splint=0, seed=0, limit=900, crack=False):
    start()
    for x, y, h, r, lean in items:
        spike(x, y, h, r, lean, turn=x * 3 + y)
    if splint:
        splinters(0, 0, 1.6, splint, seed, (.2, .55))
    if crack:
        flat_card('Glutriss', GLOWCRACK, 1.9, 1.9)
    if lit:
        light(*lit)
    finish(name, limit=limit, ground=False, note=note)


def spikes():
    cluster('stachel_1', [(0, 0, 5.4, .62, (.35, .3)), (.55, -.2, 2.2, .34, (.5, -.25)), (-.5, .1, 1.7, .3, (-.45, .1)), (.05, -.6, 1.1, .24, (.05, -.35))],
            'Hohe Glasspitze mit drei kleinen am Fuß, 5,4 m.', splint=5, seed=512)
    cluster('stachel_2', [(-.7, .2, 4.2, .5, (-.55, .3)), (.5, .3, 3.5, .46, (.6, .35)), (0, -.35, 2.6, .4, (.1, -.5)), (-1.1, -.4, 1.6, .28, (-.6, -.2)),
                          (1.1, -.2, 1.9, .3, (.7, -.1)), (.1, .8, 2.9, .4, (0, .6))], 'Bündel aus sechs Glasspitzen, 4,2 m.', splint=6, seed=513)
    cluster('stachel_3', [(-.4, 0, 2.9, .44, (-.7, -.1)), (.4, .1, 2.3, .4, (.8, .2)), (0, -.4, 1.5, .3, (.15, -.7))],
            'Kleineres Bündel, 2,9 m, glüht am Fuß.', splint=5, seed=514, crack=True, lit=('licht_koralle', (0, -.9, .5)))
    # rows for walls: high ones run north-south, low ones east-west
    for name, hi, lo, seed in (('stachelreihe_hoch', 3.8, 1.8, 515), ('stachelreihe_flach', 1.25, .55, 516)):
        start()
        rng = Random(seed)
        n = 9
        for i in range(n):
            x = -2 + (i + .5) * 4 / n
            h = rng.uniform(lo, hi)
            spike(x + rng.uniform(-.12, .12), rng.uniform(-.3, .3), h, .16 + h * .07, (rng.uniform(-.2, .2) * h * .7, rng.uniform(-.18, .18) * h), 5, BLACK, rng.random() * 3)
        for i in range(8):
            x = rng.uniform(-2, 2)
            sy = rng.choice((-1, 1))
            h = rng.uniform(.3, .8) * (1 if hi > 2 else .7)
            spike(x, sy * rng.uniform(.45, .8), h, h * .22, (rng.uniform(-.1, .1), sy * h * .5), 4, BLACK, rng.random() * 3)
        finish(name, limit=900, ground=False, note=f'Reihe aus Glasspitzen, 4 m lang (entlang X), bis {hi} m hoch.')
    # the crown of the crater: long spikes that point outward (+Y)
    for name, hi, low in (('kranz_hoch', 4.4, False), ('kranz_flach', 1.2, True)):
        start()
        rng = Random(517 if low else 518)
        span('Kranzfels', -2, -.35, -.05, 2, .55, .42 if low else .75, ROCK, wear=.12)
        n = 6
        for i in range(n):
            x = -2 + (i + .5) * 4 / n
            h = hi * rng.uniform(.72, 1.0)
            spike(x, .1, h, .3 if low else .36, (rng.uniform(-.1, .1), h * (.42 if low else .5)), 5, BLACK, rng.random() * 3, z=.1)
            if not low:
                spike(x + .3, -.3, h * .32, .2, (rng.uniform(-.1, .1), -.12), 5, BLACK, rng.random() * 3, z=.1)
        for i in range(3):
            box('Schmelzrand', (-1.4 + i * 1.4, -.42, .2), (1.25, .24, .3 if low else .5), MELT, wear=.05, rot=(rng.uniform(-6, 6), 0, rng.uniform(-6, 6)))
        if not low:
            light('licht_koralle', (0, -.9, .6))
        finish(name, limit=900, ground=False, note=f'Kranz des Kraters und der Arenen, 4 m lang (entlang X): dunkler Fels mit Glut, Spitzen nach außen (+Y), {hi} m hoch.')
    start()                                                   # corner of the crater: the fan opens to the south
    rng = Random(519)
    for i in range(9):
        a = math.radians(90 + (i - 4) * 24 + rng.uniform(-6, 6))
        q = rng.uniform(.3, 1.4)
        h = rng.uniform(2.4, 5.2)
        spike(math.cos(a) * q, math.sin(a) * q * .7, h, .4, (math.cos(a) * h * .34, math.sin(a) * h * .3), 5, BLACK, rng.random() * 3)
    blob('Eckfels', (0, .2, 0), 1.0, ROCK, 2, (2.1, 1.6, .9))
    light('licht_koralle', (0, -1.7, .7))
    finish('kranz_ecke', limit=1100, ground=False, note='Ecke des Kraters: Fels und ein Fächer hoher Spitzen, 4,2 x 3,2 m, bis 5,2 m hoch.')


# ------------------------------------------------------------------ trees that lightning made
def limb(p0, d, length, r, rng, depth, tips, mat=VIOLET, v0=0.0):
    """A branch that kinks like lightning and forks; ends are collected for the crystals."""
    p, pts, rad = Vector(p0), [Vector(p0)], [r]
    d = Vector(d).normalized()
    n = 3 if depth else 2
    for i in range(n):
        d = (d + Vector((rng.uniform(-.45, .45), rng.uniform(-.45, .45), rng.uniform(-.08, .3)))).normalized()
        p = p + d * length / n
        pts.append(p.copy())
        rad.append(r * (1 - (i + 1) / n * .55))
        if depth > 0 and i < n - 1 and rng.random() < .85:
            side = Vector((rng.uniform(-1, 1), rng.uniform(-1, 1), rng.uniform(.1, .7))).normalized()
            limb(p, (d * .6 + side).normalized(), length * .62, rad[-1] * .72, rng, depth - 1, tips, mat, min(.9, v0 + .3))
    if depth > 0:
        for _ in range(2):
            side = Vector((rng.uniform(-1, 1), rng.uniform(-1, 1), rng.uniform(.0, .5))).normalized()
            limb(p, (d + side * .8).normalized(), length * .55, rad[-1] * .8, rng, depth - 1, tips, mat, min(.9, v0 + .4))
    else:
        rad[-1] = 0
        tips.append((p.copy(), d.copy()))
    horn(pts, rad, mat, 5, v0, min(1.0, v0 + .45), smooth=False)


def burst(c, d, s, rng, mat=CLEAR, n=5):
    """A star of crystals at the end of a branch."""
    for _ in range(n):
        q = (Vector((rng.uniform(-1, 1), rng.uniform(-1, 1), rng.uniform(-.35, .9))) + Vector(d) * .6).normalized()
        long = s * rng.uniform(.6, 1.25)
        horn([Vector(c), Vector(c) + q * long * .35, Vector(c) + q * long], [s * .09, s * .13, 0], mat, 4, .35, 1.0, smooth=False)


def tree(name, high, reach, seed, limbs=5, note=''):
    """A fulgurite tree in two pieces: the trunk with its splash of glass at the foot (up to 1.9 m), and the crown."""
    rng = Random(seed)
    start()
    lean = Vector((0, 0, 1.9))
    horn([(0, 0, -.05), (.1, .04, .6), (-.05, .08, 1.3), lean], [.46, .3, .25, .23], VIOLET, 6, 0, .3, smooth=False)
    for i in range(7):                                        # the glass that splashed up where the lightning went in
        a = i * math.tau / 7 + rng.uniform(-.2, .2)
        h = rng.uniform(.45, 1.15)
        spike(math.cos(a) * .42, math.sin(a) * .42, h, .15, (math.cos(a) * h * .8, math.sin(a) * h * .8), 4, CLEAR if i % 2 else VIOLET, rng.random() * 3)
    flat_card('Einschlag', STRIKE, 2.0, 2.0)
    light('licht_bluete', (0, -.7, 1.0))
    finish(f'{name}_stamm', limit=700, ground=False, note=note + ' Stamm bis 1,9 m.')
    start()
    tips = []
    for i in range(limbs):
        a = i * math.tau / limbs + rng.uniform(-.3, .3)
        limb((0, 0, -.06), (math.cos(a) * reach, math.sin(a) * reach, high * rng.uniform(.6, 1.0)), (high + reach) * .44, .19, rng, 1, tips)
    limb((0, 0, 0), (.05, .1, 1), high * .75, .2, rng, 1, tips)
    for c, d in tips:
        burst(c, d, rng.uniform(.38, .62), rng, CLEAR if rng.random() < .6 else VIOLET, 4)
    finish(f'{name}_krone', limit=3600, ground=False, block=False, note=note + ' Krone, Fuß bei 1,9 m.')


def trees():
    tree('blitzbaum_a', 3.2, 1.5, 521, note='Glasbaum, den ein Blitz gemacht hat, 5 m.')
    tree('blitzbaum_b', 2.6, 1.9, 526, 6, note='Breiter Glasbaum, 4,4 m.')
    tree('blitzbaum_c', 3.8, 1.1, 527, 4, note='Schlanker Glasbaum, 5,6 m.')


def giant():
    """The great tree in the middle of the map: every lightning of the storm looks for it."""
    rng = Random(531)
    start()
    for i in range(6):                                        # several trunks twisted round each other
        a = i * math.tau / 6
        pts = [(math.cos(a + t * 1.3) * (1.35 - t * .85), math.sin(a + t * 1.3) * (1.35 - t * .85), t * 3.6) for t in (0, .2, .45, .75, 1)]
        horn(pts, [.5, .4, .34, .3, .26], VIOLET, 6, 0, .35, smooth=False)
    for i in range(15):
        a = i * math.tau / 15 + rng.uniform(-.1, .1)
        h = rng.uniform(.8, 2.4)
        spike(math.cos(a) * 1.6, math.sin(a) * 1.6, h, .27, (math.cos(a) * h * .75, math.sin(a) * h * .75), 5, CLEAR if i % 3 == 0 else VIOLET, rng.random() * 3)
    flat_card('Einschlag', STRIKE, 5.4, 5.4)
    light('licht_bluete', (0, -1.8, 1.6))
    light('licht_bluete', (0, 1.6, 3.0))
    finish('grosser_blitzbaum_stamm', limit=1200, ground=False, note='Der große Blitzbaum in der Mitte der Karte: Stamm aus sechs verdrehten Glasröhren, Kranz aus Spitzen, eingebrannter Stern im Boden; 3,6 m.')
    start()
    tips = []
    for i in range(9):
        a = i * math.tau / 9 + rng.uniform(-.15, .15)
        limb((math.cos(a) * .3, math.sin(a) * .3, -.1), (math.cos(a) * 3.0, math.sin(a) * 3.0, rng.uniform(1.4, 3.6)), 3.1, .26, rng, 1, tips)
    limb((0, 0, 0), (0, .1, 1), 3.4, .3, rng, 1, tips)
    for c, d in tips:
        burst(c, d, rng.uniform(.5, .85), rng, CLEAR if rng.random() < .55 else VIOLET, 5)
    finish('grosser_blitzbaum_krone', limit=6500, ground=False, block=False, note='Krone des großen Blitzbaums, Fuß bei 3,6 m, 8 m breit.')


# ------------------------------------------------------------------ crystals, plates, splinters
def crystals():
    for name, seed, k in (('kristalle_1', 541, 1.0), ('kristalle_2', 542, 1.45)):
        start()
        rng = Random(seed)
        for i in range(11):
            a = i * 2.4
            q = .1 + .5 * (i / 11) ** .7 * k
            h = k * rng.uniform(.6, 1.3) * (1.25 - .5 * i / 11)
            spike(math.cos(a) * q, math.sin(a) * q, h, .13 * k, (math.cos(a) * h * .55, math.sin(a) * h * .55), 6, CLEAR, rng.random() * 3, squash=1.0)
        light('licht_pflanze', (0, -.5 * k, .7 * k))
        finish(name, limit=700, ground=False, note=f'Druse aus klaren Kristallen, leuchtet türkis, {1.3 * k:.1f} m.')
    for name, seed, n in (('scholle_1', 543, 5), ('scholle_2', 544, 7)):
        start()
        rng = Random(seed)
        for i in range(n):                                    # plates the molten glass pushed up
            a = i * math.tau / n + rng.uniform(-.3, .3)
            q = rng.uniform(.5, 1.1)
            k = rng.uniform(16, 34)
            plate(math.cos(a) * q, math.sin(a) * q, .3, rng.uniform(.6, .95), seed * 10 + i, (-math.sin(a) * k, -math.cos(a) * k), .12)
        flat_card('Glutriss', GLOWCRACK, 1.7, 1.7, .03)
        light('licht_koralle', (0, 0, .5))
        finish(name, limit=500, ground=False, note='Aufgebrochene Glasschollen, dazwischen glüht es; 3 m breit, unter 1 m hoch.')
    for name, seed in (('splitter_1', 545), ('splitter_2', 546), ('splitter_3', 547)):
        start()
        splinters(0, 0, .55, 7, seed, (.12, .42), CLEAR if seed == 546 else BLACK)
        finish(name, limit=300, ground=False, block=False, note='Glassplitter im Boden, unter 0,45 m, begehbar.')


# ------------------------------------------------------------------ molten glass
def hole(name, r, seed, note, isles=0, limit=1500):
    """A hole in the ground: its glass broke away, a rim of tilted plates, walls down to molten glass 1.2 m below."""
    start()
    rng = Random(seed)
    n = 26
    wob = [1 + .1 * math.sin(k * math.tau / n * 3 + seed) + rng.uniform(-.05, .05) for k in range(n)]

    def loop(q, z):
        return [(math.cos(k * math.tau / n) * r * wob[k] * q, math.sin(k * math.tau / n) * r * wob[k] * q, z) for k in range(n)]
    skin('Lochwand', [loop(.99, -1.35), loop(1.02, -.5), loop(1.04, .03), loop(1.16, .1), loop(1.34, .015)], BLACK, [0, .35, 1.0, .7, .1], us=4)
    disc('Schmelze', 0, 0, -1.2, r * 1.1, LAVA, n)
    m = max(9, int(r * 5))
    for i in range(m):
        a = i * math.tau / m + rng.uniform(-.12, .12)
        s = rng.uniform(.34, .62)
        q = r * 1.1 + s * .35
        k = rng.uniform(4, 20)
        plate(math.cos(a) * q, math.sin(a) * q, .05, s, seed * 20 + i, (-math.sin(a) * k, -math.cos(a) * k), .09)
    for i in range(isles):
        a = rng.random() * math.tau
        q = rng.uniform(.2, .62) * r
        h = rng.uniform(1.4, 2.5)
        spike(math.cos(a) * q, math.sin(a) * q, h, .3, (rng.uniform(-.3, .3), rng.uniform(-.2, .3)), 5, BLACK, rng.random() * 3, z=-1.25)
    light('licht_koralle', (0, 0, .5))
    if r > 3:
        light('licht_koralle', (-r * .5, r * .3, .3))
        light('licht_koralle', (r * .5, -r * .3, .3))
    finish(name, limit=limit, ground=False, note=note, loch_m=round(r, 2))


def molten():
    hole('glutloch_klein', 1.25, 551, 'Loch im Glas, darunter flüssiges Glas; 2,5 m weit.')
    hole('glutloch', 2.1, 552, 'Loch im Glas, 4,2 m weit, darunter flüssiges Glas.', 1)
    hole('glutsee', 3.9, 553, 'See aus flüssigem Glas, 7,8 m weit, Glasspitzen stehen darin.', 6, 2200)
    start()                                                   # bowl of the ways and arenas
    for k in range(3):
        a = math.radians(90 + k * 120)
        horn([(math.cos(a) * .62, math.sin(a) * .62, 0), (math.cos(a) * .4, math.sin(a) * .4, .5), (math.cos(a) * .5, math.sin(a) * .5, 1.15)], [.1, .07, .05], IRON, 5)
    cyl('Schale', 0, 0, .7, 1.05, .28, IRON, r1=.66, n=12, top=False)
    disc('Schmelze', 0, 0, .98, .58, LAVA, 12)
    light('licht_feuer', (0, 0, 1.0))
    finish('glutschale', note='Eiserne Schale mit flüssigem Glas, 1,15 m; Feuerlicht.')
    start()
    flat_card('Glutriss', GLOWCRACK, 1.8, 1.8)
    finish('glutriss', ground=False, block=False, note='Glühender Riss im Glas, 3,6 m (Decal).')


# ------------------------------------------------------------------ ruins, burnt and half molten
def drips(x0, x1, y, z, rng, n=6, long=(.4, 1.3)):
    """Stone and glass that ran down a wall face to the south and set again."""
    for i in range(n):
        x = x0 + (i + rng.uniform(.2, .8)) * (x1 - x0) / n
        run = min(rng.uniform(*long), max(.2, z - .1))
        horn([(x, y + .05, z + .1), (x, y - .07, z - run * .5), (x + rng.uniform(-.05, .05), y - .04, z - run)], [.16, .12, 0], BLACK, 5, .3, 1.0)


def wall_part(x0, x1, heights, seed, thick=.42, y=0.0):
    rng = Random(seed)
    n = len(heights)
    for i, h in enumerate(heights):
        a, b = x0 + i * (x1 - x0) / n, x0 + (i + 1) * (x1 - x0) / n
        span('Mauer', a, y - thick, 0, b, y + thick, h, WALL, wear=.05)
        if h > .8:
            box('Schmelzkrone', ((a + b) / 2, y, h + .02), ((b - a) * 1.04, thick * 2.15, .22), MELT, wear=.08, rot=(rng.uniform(-5, 5), rng.uniform(-9, 9), 0))
            drips(a, b, y - thick, h - .1, rng, 2, (.3, .9))


def ruins():
    start()
    wall_part(-2, 2, (2.6, 2.2, 1.5, .8), 561)
    box('Sturzblock', (1.2, -1.1, .25), (.9, .6, .5), WALL, wear=.05, rot=(0, 7, 28))
    spike(-1.6, -.9, 1.1, .2, (-.2, -.2), 5, BLACK)
    finish('ruine_mauer_1', limit=1700, note='Rest einer verbrannten Mauer, 4 m lang (entlang X), bis 2,6 m hoch, oben geschmolzen.')
    start()
    wall_part(-2, 2, (1.0, 1.9, 2.3, 1.4), 562)
    span('Quermauer', -2.0, .4, 0, -1.2, 2.6, 1.6, WALL, wear=.05)
    box('Schmelzkrone', (-1.6, 1.5, 1.62), (.9, 2.3, .2), MELT, wear=.07, rot=(4, 0, 0))
    splinters(.6, 1.6, 1.0, 5, 563, (.3, .8))
    finish('ruine_mauer_2', limit=1700, note='Ecke einer verbrannten Ruine, 4 x 3 m, bis 2,3 m hoch.')
    start()                                                   # the half molten tower
    rng = Random(564)
    n, r0 = 12, 2.0
    levels = [(0, 1.0, 0), (1.2, .97, .02), (2.6, .93, .06), (4.0, .9, .16), (5.2, .84, .34)]
    rings = [[(math.cos(k * math.tau / n) * r0 * q + lean, math.sin(k * math.tau / n) * r0 * q, z + (0 if z < 5 else rng.uniform(-1.4, .7))) for k in range(n)] for z, q, lean in levels]
    skin('Turm', rings, WALL, [0, .55, 1.2, 1.85, 2.4], us=6)
    inner = [[(math.cos(k * math.tau / n) * r0 * q * .78 + lean, math.sin(k * math.tau / n) * r0 * q * .78, rings[i][k][2]) for k in range(n)] for i, (z, q, lean) in enumerate(levels)]
    skin('Turminnen', list(reversed(inner)), MELT, [2.4, 1.85, 1.2, .55, 0], us=5)
    skin('Schmelzrand', [rings[4], inner[4]], MELT, [0, .3], us=5)
    disc('Turmglut', .1, 0, 2.2, r0 * .8, LAVA, n)
    for k in range(9):                                        # glass that ran down its sides
        a = math.radians(200 + k * 17.5)
        z = rng.uniform(3.4, 4.6)
        c, s = math.cos(a), math.sin(a)
        run = rng.uniform(1.3, 3.2)
        horn([(c * r0 * .9 + .15, s * r0 * .9, z), (c * r0 * 1.0 + .06, s * r0 * 1.0, z - run * .5), (c * r0 * 1.03, s * r0 * 1.03, max(.1, z - run))], [.24, .17, .05], BLACK, 5, .3, 1.0)
    box('Tuerloch', (0, -r0 * .97, .95), (1.0, .3, 1.9), ROCK)
    box('Tuersturz', (0, -r0 * 1.0, 2.0), (1.5, .4, .3), WALL, wear=.04)
    for k in range(5):
        a = rng.uniform(math.pi, math.tau)
        box('Sturzblock', (math.cos(a) * 2.8, math.sin(a) * 2.6, .2), (rng.uniform(.5, .9), .5, .45), WALL, wear=.05, rot=(rng.uniform(-9, 9), 5, rng.uniform(0, 90)))
    light('licht_koralle', (0, -.6, 5.4))
    light('licht_koralle', (0, -1.1, .9))
    finish('turm_geschmolzen', limit=2400, note='Halb geschmolzener Turm, 4,4 m weit, 5,9 m hoch: oben offen, innen glüht es, Glas läuft an ihm herab.')
    start()                                                   # an arch, one side ran down
    span('Bogenpfeiler', -2.2, -.45, 0, -1.3, .45, 3.0, WALL, wear=.05)
    span('Bogenpfeiler', 1.3, -.45, 0, 2.2, .45, 2.2, WALL, wear=.05)
    nn = 9
    for i in range(nn - 2):
        am = math.pi * (1 - (i + .5) / nn)
        box('Bogenstein', (math.cos(am) * 1.72, 0, 3.0 + math.sin(am) * 1.5), (.62, .86, .62), WALL, wear=.05, rot=(0, -math.degrees(am) + 90, 0))
    drips(-1.2, .8, -.42, 4.1, Random(566), 5, (.4, 1.1))
    box('Schmelzkrone', (1.75, 0, 2.2), (1.1, 1.05, .3), MELT, wear=.08, rot=(0, 8, 0))
    finish('ruine_bogen', limit=1700, note='Rest eines Bogens, 4,4 m breit, 4,8 m hoch; ein Ende ist abgebrochen und geschmolzen.')
    for name, h, seed in (('saeule_dunkel', 4.4, 567), ('saeule_stumpf', 1.7, 568)):
        start()
        rng = Random(seed)
        span('Saeulenfuss', -.75, -.75, 0, .75, .75, .36, WALL, wear=.05)
        cyl('Saeulenschaft', 0, 0, .36, h, .54, WALL, r1=.48, n=11)
        for z in (1.4, 2.5, 3.6):
            if z < h:
                cyl('Trommelfuge', 0, 0, z - .03, z + .03, .56, MELT, n=11)
        for k in range(6):
            a = k * math.tau / 6 + rng.uniform(-.2, .2)
            run = rng.uniform(.5, 1.4)
            horn([(math.cos(a) * .42, math.sin(a) * .42, h + .06), (math.cos(a) * .58, math.sin(a) * .58, h - run * .4), (math.cos(a) * .6, math.sin(a) * .6, max(.4, h - run))], [.2, .13, 0], BLACK, 5, .4, 1.0)
        blob('Schmelzkopf', (0, 0, h), 1.0, MELT, 1, (.56, .56, .3))
        finish(name, limit=900, note=f'Dunkle Säule, der Kopf geschmolzen, {h} m.')


def rods():
    """The old lightning rods: men once stood here and caught the storm."""
    start()
    cyl('Steinfuss', 0, 0, 0, .5, .8, WALL, r1=.62, n=8)
    rod('Mast', (0, 0, .4), (.18, .1, 6.0), .11, IRON, 7, .05)
    for z, q in ((2.6, .9), (4.0, .7), (5.2, .5)):
        for k in range(3):
            a = k * math.tau / 3 + z
            horn([(z * .03, z * .016, z), (math.cos(a) * q * .7 + z * .03, math.sin(a) * q * .7, z + .1), (math.cos(a) * q + z * .03, math.sin(a) * q, z + .5)], [.05, .04, 0], IRON, 5)
    for k in range(3):                                        # chains to the ground
        a = math.radians(30 + k * 120)
        p0, p1 = Vector((.12, .06, 4.1)), Vector((math.cos(a) * 2.3, math.sin(a) * 2.3, .05))
        at = [p0.lerp(p1, i / 9) + Vector((0, 0, -.5 * math.sin(math.pi * i / 9))) for i in range(10)]
        for i in range(9):
            rod('Kettenglied', tuple(at[i].lerp(at[i + 1], .06)), tuple(at[i].lerp(at[i + 1], .94)), .055 if i % 2 else .035, IRON, 4)
        spike(p1.x, p1.y, .5, .16, (math.cos(a) * .2, math.sin(a) * .2), 4, BLACK)
    spike(.5, -.5, 1.0, .2, (.3, -.3), 5, VIOLET)
    spike(-.5, -.4, .8, .18, (-.3, -.2), 5, CLEAR)
    light('licht_bluete', (0, -.6, .9))
    finish('blitzfaenger', limit=1100, note='Alter eiserner Blitzfänger mit Dornen und Ketten auf Steinfuß, 6 m; am Fuß Glas.')
    start()
    rod('Mast', (-2.6, .3, .5), (2.4, -.3, .18), .11, IRON, 7, .06)
    for x, s in ((-1.4, 1), (0, -1), (1.3, 1)):
        horn([(x, .1, .4), (x + .2, .1 + s * .5, .6), (x + .3, .1 + s * .85, .95)], [.05, .04, 0], IRON, 5)
    cyl('Steinfuss', -2.7, .3, 0, .6, .7, WALL, r1=.55, n=8)
    splinters(0, 0, 2.2, 8, 571, (.2, .7))
    finish('blitzfaenger_liegend', limit=700, note='Umgestürzter Blitzfänger, 5,4 m lang (entlang X), unter 1 m hoch.')
    start()                                                   # the lamp of the ways: lightning caught in glass
    cyl('Laternenfuss', 0, 0, 0, .3, .34, WALL, r1=.26, n=8)
    rod('Laternenstab', (0, 0, .2), (0, 0, 2.2), .07, IRON, 6, .05)
    for k in range(4):
        a = k * math.tau / 4 + .4
        horn([(0, 0, 2.05), (math.cos(a) * .32, math.sin(a) * .32, 2.3), (math.cos(a) * .3, math.sin(a) * .3, 2.75), (math.cos(a) * .08, math.sin(a) * .08, 3.1)], [.045, .04, .035, 0], IRON, 5)
    for k in range(6):
        a = k * math.tau / 6
        q = Vector((math.cos(a), math.sin(a), .4 if k % 2 else -.2)).normalized()
        c = Vector((0, 0, 2.52))
        horn([c, c + q * .16, c + q * .3], [.1, .09, 0], CLEAR, 4, .7, 1.0, smooth=False)
    light('licht_laterne', (0, 0, 2.5))
    finish('blitzlaterne', limit=700, note='Laterne der Wege: ein Eisenkäfig mit Kristallen, in denen ein Blitz gefangen ist; 3,1 m.')


# ------------------------------------------------------------------ sand
def dunes():
    start()
    dune(0, 0, 3.6, 2.2, .95, 581)
    dune(1.9, -.7, 2.0, 1.3, .6, 582)
    finish('duene_1', block=False, limit=2700, note='Flache Düne, 7 x 4,4 m, unter 1 m; begehbar.')
    start()
    dune(0, 0, 3.4, 2.4, 1.2, 583)
    rng = Random(584)
    for i in range(7):                                        # glass grows out of the sand
        a = rng.uniform(0, math.tau)
        q = rng.uniform(.6, 2.6)
        h = rng.uniform(.9, 2.6)
        spike(math.cos(a) * q, math.sin(a) * q * .6, h, .2 + h * .06, (math.cos(a) * h * .4, math.sin(a) * h * .25), 5, WAVE if i % 2 else BLACK, rng.random() * 3)
    finish('duene_glas', limit=1800, note='Düne, aus der Glasspitzen wachsen, 6,8 x 4,8 m, bis 2,6 m.')
    start()
    flat_card('Sandwehe', DRIFT, 2.0, 1.55)
    finish('sandwehe', ground=False, block=False, note='Sandverwehung flach auf dem Glas, 4 x 3,1 m (Decal).')
    start()
    flat_card('Einschlag', STRIKE, 1.7, 1.7)
    finish('einschlag', ground=False, block=False, note='Eingebrannter Stern eines Blitzes, 3,4 m (Decal), glimmt.')
    start()


# ------------------------------------------------------------------ gates and what closes them
def gates():
    start()                                                   # the opening between two zones: two tusks of glass lean together over 8 m
    for sx in (-1, 1):
        horn([(sx * 4.3, .1, -.1), (sx * 4.5, .1, 1.6), (sx * 3.8, .1, 3.4), (sx * 2.2, .05, 4.9), (sx * .25, 0, 5.4)], [.75, .62, .46, .3, 0], WAVE, 8, 0, 1.0, smooth=False, us=4.0)
        for i, (dx, dy, h) in enumerate(((.5, -.7, 1.7), (-.35, .8, 1.3), (.9, .4, 2.3), (-.2, -.9, .8))):
            spike(sx * (4.3 + dx), dy, h, .16 + h * .08, (sx * dx * .5, dy * .5), 5, BLACK, i)
        light('licht_pflanze', (sx * 3.9, -.9, 1.3))
    finish('wellentor', limit=900, ground=False, block=False, note='Durchgang zwischen zwei Gebieten: zwei Stoßzähne aus Glas neigen sich über 8 m zueinander, 5,4 m hoch.')
    start()                                                   # the same where the line runs north and south: the way runs east and west
    horn([(0, 4.3, -.1), (.05, 4.55, 1.7), (.1, 3.9, 3.5), (.1, 2.5, 4.8), (0, .9, 5.2)], [.78, .64, .47, .3, 0], WAVE, 8, 0, 1.0, smooth=False, us=4.0)
    horn([(.25, 4.9, -.1), (.35, 5.0, 1.1), (.4, 4.3, 2.3), (.35, 3.3, 2.9)], [.5, .4, .26, 0], WAVE, 6, 0, 1.0, smooth=False, us=3.0)
    horn([(0, -4.3, -.1), (0, -4.4, .5), (.05, -4.0, 1.0), (.1, -3.4, 1.15)], [.6, .5, .3, 0], WAVE, 8, 0, 1.0, smooth=False, us=4.0)
    for i, (dx, dy, h) in enumerate(((.7, 4.6, 1.7), (-.8, 4.0, 1.3), (-.5, 5.0, 2.3), (.9, 3.9, .8), (.6, -4.5, .8), (-.7, -4.1, .6), (-.2, -4.9, 1.0))):
        spike(dx, dy, h, .16 + h * .08, (dx * .4, (dy - math.copysign(4.3, dy)) * .5), 5, BLACK, i)
    light('licht_pflanze', (.9, 3.4, 1.3))
    light('licht_pflanze', (-.9, -3.6, .7))
    finish('wellentor_seite', limit=900, ground=False, block=False, note='Durchgang in einer Linie, die nach Norden und Süden läuft (der Weg führt nach Osten und Westen): im Norden ein Stoßzahn, der sich 5,2 m hoch über den Weg neigt, im Süden ein niedriger Stumpf, über den man sieht.')
    start()                                                   # posts of gates and arena doors
    rng = Random(591)
    spike(0, 0, 4.0, .52, (0, .15), 6, BLACK, .3)
    for i in range(5):
        a = i * math.tau / 5
        h = rng.uniform(.9, 1.7)
        spike(math.cos(a) * .4, math.sin(a) * .4, h, .2, (math.cos(a) * h * .35, math.sin(a) * h * .35), 5, CLEAR if i % 2 else BLACK, i)
    cyl('Eisenring', 0, .03, 1.7, 1.95, .5, IRON, r1=.47, n=9)
    light('licht_pflanze', (0, -.7, 1.0))
    finish('torstachel', limit=500, ground=False, note='Pfosten an Toren und Arenen: eine Glasspitze mit Eisenring, 4 m.')
    start()                                                   # shut: a wall of glass that grew up in the gate
    rng = Random(592)
    for i in range(11):
        h = rng.uniform(2.6, 3.9)
        spike(-2.7 + i * .54, rng.uniform(-.1, .1), h, .36, (rng.uniform(-.25, .25), rng.uniform(-.1, .1)), 5, CLEAR if i % 3 == 1 else WAVE, rng.random() * 3)
    light('licht_pflanze', (0, -.7, 1.4))
    finish('glaswand', limit=700, ground=False, note='Was ein Tor verschließt: eine Wand aus Glasspitzen, 5,8 m breit, bis 3,9 m.')
    start()
    rng = Random(593)
    for i in range(12):
        h = rng.uniform(.7, 1.15)
        spike(-2.75 + i * .5, rng.uniform(-.12, .12), h, .24, (rng.uniform(-.15, .15), rng.uniform(-.12, .12)), 5, CLEAR if i % 3 == 1 else WAVE, rng.random() * 3)
    light('licht_pflanze', (0, -.6, .8))
    finish('glasschwelle', limit=700, ground=False, note='Was das Südtor verschließt: niedrige Glasspitzen, 5,8 m breit, unter 1,2 m (man sieht darüber).')
    start()                                                   # the way down: an arch of two lightning trees
    rng = Random(594)
    for sx in (-1, 1):
        horn([(sx * 2.6, 0, -.05), (sx * 2.75, .05, 1.2), (sx * 2.4, 0, 2.6), (sx * 1.5, 0, 3.7), (sx * .1, 0, 4.2)], [.42, .34, .28, .22, .12], VIOLET, 6, 0, .8, smooth=False)
        tips = []
        limb((sx * 2.4, 0, 2.6), (sx * 1.0, .2, .8), 1.4, .14, rng, 1, tips)
        limb((sx * 1.5, 0, 3.7), (sx * .3, .1, 1.2), 1.3, .13, rng, 1, tips)
        for c, d in tips:
            burst(c, d, .4, rng, CLEAR, 4)
        for i in range(5):
            a = i * math.tau / 5
            spike(sx * 2.6 + math.cos(a) * .4, math.sin(a) * .4, rng.uniform(.5, 1.2), .15, (math.cos(a) * .4, math.sin(a) * .4), 4, VIOLET, i)
        light('licht_bluete', (sx * 2.2, -.6, 1.6))
    flat_card('Einschlag', STRIKE, 2.4, 2.4)
    finish('blitztor', limit=3000, ground=False, block=False, note='Der Weg nach unten: ein Bogen aus zwei Blitzbäumen über einem eingebrannten Stern, 5,8 m breit.')


# ------------------------------------------------------------------ the places of a run, the middle stays free
def sites():
    start()
    for x, y, h in ((-2.0, 1.7, 2.4), (2.2, 1.3, 1.4)):
        cyl('Saeulenstumpf', x, y, 0, h, .46, WALL, r1=.42, n=9)
        blob('Schmelzkopf', (x, y, h), 1.0, MELT, 1, (.48, .48, .24))
    span('Mauerecke', .5, 2.1, 0, 2.5, 2.7, 1.6, WALL, wear=.05)
    box('Schmelzkrone', (1.5, 2.4, 1.62), (2.1, .7, .2), MELT, wear=.06, rot=(0, 5, 0))
    spike(-2.3, -1.2, 1.2, .24, (-.4, -.1), 5, BLACK)
    spike(2.4, -.9, .9, .2, (.3, -.1), 5, BLACK)
    box('Sturzblock', (1.6, -1.9, .24), (.9, .6, .48), WALL, wear=.05, rot=(0, 6, 30))
    finish('fundort_ruine', limit=1500, note='Fundort Ruine: zwei geschmolzene Säulenstümpfe, eine Mauerecke; die Mitte frei.')
    start()
    span('Altarstufe', -1.6, 1.3, 0, 1.6, 2.7, .25, WALL, wear=.04)
    box('Altar', (0, 2.05, .7), (2.1, .95, .95), ROCK, wear=.08)
    plate(0, 2.05, 1.16, 1.35, 601, (0, 0), .14, CLEAR, 7, .6)
    for sx in (-1, 1):
        spike(sx * 2.2, 2.0, 2.7, .32, (sx * .35, .1), 6, BLACK)
        spike(sx * 1.8, 1.4, 1.0, .18, (sx * .2, -.2), 5, CLEAR)
    spike(0, 2.1, 1.0, .16, (0, 0), 6, CLEAR, z=1.25)
    light('licht_pflanze', (0, 1.3, 1.5))
    finish('fundort_altar', limit=1200, ground=False, note='Fundort Altar: Felsblock mit Glasplatte und Kristall im Norden, zwei Glasspitzen; die Mitte frei.')
    start()
    for i in range(12):
        a = i * math.tau / 12
        plate(math.cos(a) * 1.0, 1.7 + math.sin(a) * .9, .06, .42, 610 + i, (-math.sin(a) * 16, -math.cos(a) * 16), .12, WAVE)
    disc('Schmelze', 0, 1.7, .1, .92, LAVA, 16)
    for sx in (-1, 1):
        horn([(sx * 1.5, 2.2, 0), (sx * 1.6, 2.3, 1.1), (sx * .9, 2.2, 2.1), (sx * .2, 1.9, 2.3)], [.34, .26, .17, 0], WAVE, 6)
    light('licht_koralle', (0, 1.4, .8))
    finish('fundort_quelle', limit=1500, ground=False, note='Fundort Quelle: ein Quell aus flüssigem Glas zwischen zwei gebogenen Glaszähnen; die Mitte frei.')
    start()
    span('Schreinsockel', -.9, 1.6, 0, .9, 2.9, .55, WALL, wear=.05)
    for x, y, h, r in ((0, 2.3, 2.3, .3), (-.4, 2.3, 1.6, .22), (.42, 2.25, 1.8, .24), (.05, 1.95, 1.0, .18)):
        spike(x, y, h, r, (x * .6, .1), 6, VIOLET, x, z=.5)
    for sx in (-1, 1):
        cyl('Schalenfuss', sx * 2.0, 2.1, 0, .7, .24, IRON, r1=.12, n=7)
        cyl('Schale', sx * 2.0, 2.1, .7, .98, .18, IRON, r1=.48, n=10, top=False)
        disc('Schmelze', sx * 2.0, 2.1, .93, .42, LAVA, 10)
        light('licht_feuer', (sx * 2.0, 2.1, .95))
    finish('fundort_schrein', limit=1200, ground=False, note='Fundort Schrein: violette Kristalle auf einem Sockel im Norden, zwei Schalen mit flüssigem Glas; die Mitte frei.')
    start()
    for sx in (-1, 1):
        rod('Zeltstange', (sx * 1.9, 1.5, 0), (sx * 1.9, 1.5, 1.9), .05, WOOD, 5)
        rod('Zeltstange', (sx * 1.9, 3.0, 0), (sx * 1.9, 3.0, 2.4), .05, WOOD, 5)
    card('Zelttuch', [(-2.1, 1.4, 1.9), (2.1, 1.4, 1.9), (2.1, 3.1, 2.4), (-2.1, 3.1, 2.4)], CLOTH)
    card('Zelttuch', [(2.1, 1.4, 1.9), (-2.1, 1.4, 1.9), (-2.1, 3.1, 2.4), (2.1, 3.1, 2.4)], CLOTH)
    span('Lagerdecke', -1.3, 1.9, 0, .3, 2.8, .08, CLOTH)
    box('Lagerkiste', (1.2, 2.4, .3), (.9, .6, .6), WOOD, wear=.04, rot=(0, 0, 12))
    rod('Lehnstab', (1.9, 1.5, 0), (1.5, 2.0, 1.7), .04, IRON, 5)
    for k in range(7):
        a = k * math.tau / 7
        box('Feuerstein', (-2.4 + math.cos(a) * .42, .2 + math.sin(a) * .42, .1), (.26, .2, .22), ROCK, rot=(0, 0, math.degrees(a)))
    disc('Schmelze', -2.4, .2, .06, .34, LAVA, 8)
    light('licht_feuer', (-2.4, .2, .2))
    finish('fundort_lager', limit=1200, note='Fundort Lager: ein Zeltdach im Norden, Decke, Kiste, eine Feuerstelle über der Glut; die Mitte frei.')


JOBS = [('wellen', waves), ('stacheln', spikes), ('baeume', trees), ('riese', giant), ('kristalle', crystals), ('glut', molten), ('ruinen', ruins),
        ('faenger', rods), ('duenen', dunes), ('tore', gates), ('fundorte', sites)]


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
