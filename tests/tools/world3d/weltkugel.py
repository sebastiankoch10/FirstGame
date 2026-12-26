"""The world map of the level choice (user 26.12.2026): a small round world the heroine walks on, so that the next level
only just comes up behind its curve. This tool lays it out; WorldGlobe (godot/scripts/view/world_globe.gd) builds it from
the kit parts of the levels themselves.

    python tests/tools/world3d/weltkugel.py      godot/assets/world/karte/: hoehe.png, normale.png, boden_0..3.png,
                                                 karte.json (then run.py import)

The world is a band round a ball of radius R: u runs along the way (metres), v across it. Every level has 36 degrees.
hoehe.png   height above the ball, 16 bits in red and green, HLOW..HLOW+HSPAN metres
boden_k.png weights of the twelve grounds (GROUNDS), three per picture
karte.json  places, stops, way, parts [u, v, height, turn, size] by "world/part", lights, floating things
"""
import json
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage as nd
from scipy.interpolate import CubicSpline

ROOT = Path(__file__).resolve().parents[3]
OUT = ROOT / "godot" / "assets" / "world" / "karte"
R = 44.0
AROUND = 2 * np.pi * R
STEP = AROUND / 10                       # from level to level
HALF = 32.0                              # the band reaches this far to both sides
NU, NV = 2560, 592
HLOW, HSPAN = -6.0, 24.0
K = 0.6                                  # the houses, trees and distances of a place: a world seen from far above
SEA = 0.0                                # the level of the water
GROUNDS = ["wald_gras", "wald_erde", "wald_stein", "tempel_pflaster", "insel_sand", "insel_pflaster", "burg_stein", "burg_heide",
           "glas_sand", "glas_schwarz", "gold_sand", "gold_pflaster"]
G = {n: i for i, n in enumerate(GROUNDS)}
rng = np.random.default_rng(26)

U = (np.arange(NU) + 0.5) / NU * AROUND
V = (np.arange(NV) + 0.5) / NV * 2 * HALF - HALF
UU, VV = np.meshgrid(U, V)
DU, DV = AROUND / NU, 2 * HALF / NV


def noise(size, seed):
    r = np.random.default_rng(seed)
    g = nd.gaussian_filter(r.normal(size=(NV, NU)), (size / DV, size / DU), mode=("reflect", "wrap"))
    return g / g.std()


def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def ring_d(u, c):
    """How far along the way, over the seam as well."""
    return (u - c + AROUND / 2) % AROUND - AROUND / 2


# ---------------------------------------------------------------- the way
LEVEL_V = [0.0, 2.0, -1.0, 2.5, -2.0, 0.5, -1.0, 1.5, 0.0]
BULGE = [5.5, -5.5, 5.0, -6.0, 5.5, -5.0, 5.0, -5.0]
STOP_AT = 0.47                           # a Zwischenlevel lies in the land of its level, just before the next begins
knots = [(-STEP * 0.4, 2.0)]
for i in range(9):
    knots.append((i * STEP, LEVEL_V[i]))
    if i < 8:
        knots.append(((i + STOP_AT) * STEP, BULGE[i]))
knots.append((8.4 * STEP, -2.0))
way = CubicSpline(*np.array(knots).T, bc_type="natural")
END = 8.0 * STEP
pu = np.arange(-0.0, END + 0.01, 0.1)
pv = way(pu)
mask = np.ones((NV, NU), bool)
for a, b in zip(pu, pv):
    mask[int(np.clip((b + HALF) / DV, 0, NV - 1)), int(a / DU) % NU] = False
# distance to the way over the seam: the picture is doubled along u
wide = np.concatenate([mask[:, NU // 2:], mask, mask[:, :NU // 2]], 1)
off = nd.distance_transform_edt(wide, sampling=(DV, DU))[:, NU - NU // 2:NU - NU // 2 + NU].astype(float)


def spot(u, v):
    return np.hypot(ring_d(UU, u), VV - v)


LEVELS = [(i * STEP, float(way(i * STEP))) for i in range(9)]
STOPS = [((i + STOP_AT) * STEP, float(way((i + STOP_AT) * STEP))) for i in range(6)]   # behind the first six levels (Campaign.INTERS)

# ---------------------------------------------------------------- the lands: a weight for each of ten
warp = noise(3.5, 1) * 1.6 + noise(1.2, 2) * 0.5
land = np.zeros((10, NV, NU))
for i in range(10):
    d = np.abs(ring_d(UU + warp, i * STEP + 2.6))
    land[i] = 1 - smooth(STEP / 2 - 1.6, STEP / 2 + 1.6, d)
land /= np.maximum(land.sum(0), 1e-6)

hills = noise(4.5, 3) * 0.6 + noise(1.8, 4) * 0.22
fine = noise(0.6, 5) * 0.06
away = smooth(1.5, 9.0, off)
far = smooth(7.0, 20.0, off)
ridge = 1 - np.abs(noise(3.0, 6)) * 0.8                      # sharp crests
h = np.zeros((10, NV, NU))
h[0] = 1.1 + away * (0.5 + hills) + far * 2.4                 # forest: soft hills, higher outside
h[1] = 1.6 + away * (0.7 + hills * 0.8) + far * 3.0
isle = np.maximum(1 - smooth(2.6, 5.4, spot(LEVELS[2][0] + 3.2, LEVELS[2][1] - 3.0)), 1 - smooth(1.6, 3.2, spot(*LEVELS[2])))
isle = np.maximum(isle, 1 - smooth(2.6, 4.6, spot(*STOPS[2])))
h[2] = -1.9 + 2.5 * isle + 0.2 * hills + 2.6 * smooth(1.35, 2.2, noise(1.7, 8)) * smooth(2.5, 5.0, off)      # sea with an island and shoals
h[3] = 3.6 + away * (ridge * 1.5 - 1.6) + 0.6 * far * ridge - 2.2 * smooth(5, 12, off) + 5.5 * smooth(11, 20, off) * np.clip(ridge, 0, 1)
h[4] = 1.3 + away * (hills * 0.7 + 0.25 * np.sin(UU * 1.1 + noise(4, 9) * 1.4)) + far * 1.6
canyon = smooth(9.5, 13.0, off + noise(1.6, 10) * 0.8)
h[5] = 0.5 + canyon * (4.6 + ridge * 1.2) + away * 0.25 * hills                      # the city lies in its rift
for i in (6, 7, 8):
    h[i] = 1.4 + away * (0.4 + hills * 0.9) + far * (2.0 + 1.6 * ridge)
h[9] = 0.8 + (hills + ridge * 2.0) * 1.2
H = (h * land).sum(0) + fine

# the way itself: even, a dam over the water; even places for the levels and the stops
line = np.interp(UU[0], pu, nd.gaussian_filter1d(np.array([H[int(np.clip((b + HALF) / DV, 0, NV - 1)), int(a / DU) % NU] for a, b in zip(pu, pv)]), 14))
line = np.maximum(line, SEA + 0.28)
on_way = (1 - smooth(0.7, 1.9, off)) * ((U <= END + 2)[None, :])
H = H * (1 - on_way) + line[None, :] * on_way
for u, v in LEVELS + STOPS:
    k = 1 - smooth(1.7, 3.2, spot(u, v))
    H = H * (1 - k) + max(float(np.interp(u, U, line)), SEA + 0.35) * k


def height(u, v):
    return float(H[int(np.clip((v + HALF) / DV, 0, NV - 1)), int((u % AROUND) / DU) % NU])


# ---------------------------------------------------------------- the grounds
gu, gv = np.gradient(H, DU, axis=1), np.gradient(H, DV, axis=0)
steep = smooth(0.45, 0.95, np.hypot(gu, gv))
W = np.zeros((12, NV, NU))
patch = smooth(-0.3, 1.0, noise(1.5, 12))
trod = (1 - smooth(0.34, 0.78, off + noise(0.35, 13) * 0.16)) * ((U <= END + 1)[None, :])
place = np.zeros_like(H)
for u, v in LEVELS:
    place = np.maximum(place, 1 - smooth(1.15, 1.6, spot(u, v) + noise(0.35, 14) * 0.1))
stop = np.zeros_like(H)
for u, v in STOPS:
    stop = np.maximum(stop, 1 - smooth(1.5, 2.1, spot(u, v) + noise(0.35, 14) * 0.15))


def lay(k, *rows):
    """rows: [ground, weight 0..1], each over the one before."""
    left = np.zeros((12, NV, NU))
    for g, w in rows:
        left *= 1 - w
        left[G[g]] += w
    W[:] += left * land[k]


one = np.ones_like(H)
way_or = np.maximum(trod, np.maximum(place, stop))
lay(0, ["wald_gras", one], ["wald_erde", patch * 0.55], ["wald_erde", steep], ["wald_erde", np.maximum(trod, stop)], ["wald_stein", place])
lay(1, ["wald_gras", one], ["tempel_pflaster", smooth(0.2, 0.9, noise(2.2, 15)) * (1 - far)], ["tempel_pflaster", steep], ["tempel_pflaster", way_or])
lay(2, ["insel_sand", one], ["wald_gras", smooth(0.7, 1.2, H) * 0.8], ["insel_pflaster", way_or])
lay(3, ["burg_heide", one], ["burg_stein", np.maximum(steep, patch * 0.4)], ["burg_stein", way_or])
lay(4, ["glas_sand", one], ["glas_schwarz", smooth(0.35, 0.7, noise(2.8, 16) + 0.5 * smooth(3, 8, off))], ["glas_sand", trod], ["glas_schwarz", place])
lay(5, ["gold_sand", one], ["gold_pflaster", (1 - smooth(7.0, 10.0, off)) * smooth(-0.8, 0.1, noise(1.8, 17))], ["gold_pflaster", way_or])
for i in (6, 7, 8):
    lay(i, ["wald_erde", one], ["wald_gras", patch * 0.35], ["burg_stein", steep], ["wald_stein", place], ["burg_heide", np.maximum(trod, stop) * (1 - place)])
lay(9, ["burg_heide", one], ["burg_stein", np.maximum(steep, patch * 0.6)])
W /= np.maximum(W.sum(0), 1e-6)

# ---------------------------------------------------------------- the parts
parts, lights, floating, taken = {}, [], [], []
CROWN = {"wald/eiche": 2.39, "wald/ahorn": 2.31, "wald/ahorn_b": 2.58, "wald/urbaum": 2.31, "wald/urbaum_b": 2.55, "wald/kiefer_a": 1.75,
         "wald/kiefer_b": 1.81, "wald/urbaum_riese": 7.47, "glaswueste/blitzbaum_a": 1.9, "glaswueste/blitzbaum_b": 1.9,
         "glaswueste/blitzbaum_c": 1.9, "glaswueste/grosser_blitzbaum": 1.9}


def off_at(u, v):
    return float(off[int(np.clip((v + HALF) / DV, 0, NV - 1)), int((u % AROUND) / DU) % NU])


def add(part, u, v, turn=0.0, size=1.0, sink=0.0, room=0.0, at=None):
    """A part on the ground; room: nothing else is strewn this near."""
    z = (height(u, v) if at is None else at) - sink * K
    parts.setdefault(part, []).append([round(u, 2), round(v, 2), round(z, 2), round(turn % 360, 1), round(size * K, 3)])
    if room > 0:
        taken.append((u, v, room * K))


def tree(kind, u, v, size, turn=None, room=0.8):
    turn = rng.uniform(0, 360) if turn is None else turn
    add(f"{kind}_stamm", u, v, turn, size, 0.06, room)
    add(f"{kind}_krone", u, v, turn, size, 0.06 - CROWN[kind] * size)


def light(u, v, up, col, energy, reach):
    lights.append([round(u, 2), round(v, 2), round(height(u, v) + up * K, 2), col, energy, round(reach * K * 1.15, 1)])


def free(u, v, room, path):
    if off_at(u, v) < path or abs(v) > HALF - 1:
        return False
    return all(np.hypot(ring_d(u, a), v - b) > room + r for a, b, r in taken)


def strew(k, n, kinds, size, room, path=2.4, reach=30.0, sink=0.05, lo=None, hi=None):
    """n parts over land k where there is room; kinds: names, trees get their crown."""
    done = tries = 0
    room, path = room * K, path * K
    while done < n and tries < n * 40:
        tries += 1
        u, v = (k + 0.09 + rng.uniform(-0.54, 0.54)) * STEP, rng.uniform(-reach, reach)
        iu, iv = int((u % AROUND) / DU) % NU, int(np.clip((v + HALF) / DV, 0, NV - 1))
        if land[k][iv, iu] < 0.6 or not free(u, v, room, path):
            continue
        z = H[iv, iu]
        if (lo is not None and z < lo) or (hi is not None and z > hi):
            continue
        kind = kinds[rng.integers(len(kinds))]
        s = rng.uniform(*size)
        if kind in CROWN:
            tree(kind, u, v, s, room=room)
        else:
            add(kind, u, v, rng.uniform(0, 360), s, sink, room)
        done += 1


def at(i, along, across):
    """A spot near level i: metres ahead along the way, metres to the right."""
    return i * STEP + along * K, LEVELS[i][1] + across * K


# the Zwischenlevel: one place each, as their chat lays them out (Lichtung, Hof, Insel, Turm, Krater, Sonnenscheibe)
def about(i, r, a):
    """r metres from stop i, a degrees from straight on."""
    return STOPS[i][0] + np.cos(np.radians(a)) * r * K, STOPS[i][1] + np.sin(np.radians(a)) * r * K


for u, v in STOPS:
    taken.append((u, v, 2.7))
for a in range(0, 360, 40):
    x, y = about(0, 4.6, a + 10)
    if off_at(x, y) > 0.9:
        tree("wald/kiefer_a" if a % 80 else "wald/urbaum_b", x, y, 0.8)
add("wald/hohler_stamm", *about(0, 7.4, 62), 30, 0.62, 0.0, 3.0)
add("wald/mondpilze", *about(0, 3.0, 120), 0, 0.8, 0.03)
add("wald/mondpilze", *about(0, 3.0, -100), 90, 0.7, 0.03)
light(*about(0, 2.0, 90), 1.4, [0.4, 0.95, 0.85], 1.6, 6.0)
add("tempel/vogelbrunnen", *about(1, 6.6, -60), 0, 0.62, 0.1, 2.8)
for a in range(0, 360, 45):
    x, y = about(1, 3.6, a + 22)
    if off_at(x, y) > 0.8:
        add("tempel/saeule_ganz" if a % 90 else "tempel/saeule_bruch", x, y, a, 0.62, 0.05)
light(*about(1, 2.0, 90), 1.4, [0.3, 0.9, 0.8], 1.4, 5.5)
for a, k in ((50, "a"), (130, "b"), (-60, "a"), (-130, "b")):
    add(f"schrein/korallenbaum_{k}", *about(2, 4.4, a), a, 0.6, 0.2, 1.4)
for a in (75, 105, -85, -110):
    add("schrein/saeule_bruch_hoch" if a % 2 else "schrein/saeule", *about(2, 3.5, a), a, 0.55, 0.05)
light(*about(2, 2.0, 90), 1.4, [0.95, 0.5, 0.85], 1.2, 5.5)
add("nebelgrat/nadelturm", *about(3, 7.5, 64), 0, 0.62, 0.3, 4.4)
for a in (30, 100, 150, -40, -100, -150):
    add("nebelgrat/wehrmauer", *about(3, 4.0, a), 90 - a, 0.5, 0.05)
light(*about(3, 3.0, 60), 2.0, [1.0, 0.62, 0.3], 1.8, 6.0)
for a in range(0, 360, 24):
    x, y = about(4, 4.4, a)
    if off_at(x, y) > 0.8:
        add("glaswueste/stachel_2" if a % 48 else "glaswueste/stachel_1", x, y, a + 90, 0.72, 0.1)
light(*about(4, 1.5, 90), 1.0, [1.0, 0.4, 0.14], 1.6, 5.0)
add("goldstadt/bodensonne", *STOPS[5], 0, 0.62, -0.05)
for a in (45, 135, -45, -135):
    add("goldstadt/obelisk", *about(5, 4.4, a), 0, 0.72, 0.0)
light(*about(5, 1.5, 0), 1.6, [1.0, 0.75, 0.35], 1.6, 6.0)
for u, v in LEVELS:
    taken.append((u, v, 1.7))

# 1 the enchanted forest: a giant tree, glowing mushrooms, thick wood
u, v = at(0, 7.0, -5.2)
tree("wald/urbaum_riese", u, v, 0.8, 30, 2.6)
for a, b, s, k in ((2.4, 3.6, 0.6, "riesenpilz_a"), (4.4, 5.6, 0.75, "riesenpilz_b"), (-1.0, -3.6, 0.6, "riesenpilz_b"), (9.5, -2.4, 0.7, "riesenpilz_b"),
                   (1.4, -3.9, 0.9, "mondpilze"), (3.4, 2.6, 0.8, "mondpilze"), (7.0, 6.4, 0.9, "mondpilze"), (-2.6, 3.2, 0.8, "mondpilze")):
    add(f"wald/{k}", *at(0, a, b), rng.uniform(0, 360), s, 0.03, 1.0)
light(*at(0, 2.6, 3.4), 1.5, [0.35, 0.8, 0.95], 1.3, 5.5)
light(*at(0, -0.6, -3.6), 1.2, [0.4, 0.8, 0.95], 1.0, 4.5)
light(*at(0, 7.0, -4.2), 2.4, [1.0, 0.78, 0.45], 1.8, 7.0)
strew(0, 270, ["wald/eiche", "wald/ahorn_b", "wald/urbaum", "wald/kiefer_a", "wald/kiefer_b", "wald/urbaum_b"], (0.62, 0.95), 0.85, 3.6)
strew(0, 60, ["wald/farn_gross", "wald/krautbueschel", "wald/fels", "wald/mondblueten"], (0.7, 1.1), 0.3, 1.5, 9)

# 2 the temple in the wood: bell house, a colonnade, walls with ivy
add("tempel/glockenhaus", *at(1, 7.2, -4.6), 14, 0.82, 0.1, 4.0)
add("tempel/vogelkoloss", *at(1, 5.4, 5.6), -24, 0.6, 0.0, 3.0)
for a in (-3.4, 3.0):
    for b in (-2.5, 2.5):
        add("tempel/torwaechter", *at(1, a, b), 0, 0.72, 0.0, 0.7)
for a, b, t in ((11.0, -8.5, 10), (7.5, -10.5, 80), (11.5, -3.5, -8), (3.0, -9.5, 90), (9.5, 9.0, -20), (5.5, 10.5, -70)):
    add("tempel/tempelmauer_bruch" if (a * 2) % 2 else "tempel/tempelmauer_a", *at(1, a, b), t, 0.72, 0.1, 1.8)
for a, b in ((1.0, -5.4), (3.6, -5.8), (0.6, 5.0), (-2.0, -5.6), (-2.6, 5.4), (9.0, 3.4), (12.0, 1.2)):
    add("tempel/saeule_ganz" if rng.random() < 0.6 else "tempel/saeule_bruch", *at(1, a, b), rng.uniform(0, 360), 0.75, 0.05, 0.9)
light(*at(1, 6.6, -3.4), 2.6, [0.3, 0.9, 0.85], 3.0, 7.0)
light(*at(1, 4.6, 4.2), 1.6, [1.0, 0.6, 0.28], 2.4, 6.0)
strew(1, 170, ["wald/ahorn_b", "wald/ahorn", "wald/eiche", "wald/kiefer_b"], (0.6, 0.9), 0.95, 3.0)
strew(1, 22, ["wald/farn_gross", "tempel/truemmer", "wald/fels"], (0.6, 0.9), 0.4, 1.7, 9)

# 3 the sunken temple: an island in a turquoise sea, houses under water, the stone hand
add("schrein/rundtempel", *at(2, 6.0, -4.8), 8, 0.78, 0.1, 4.4)
add("schrein/lampenturm", *at(2, 3.0, 8.0), 20, 0.7, -0.0, 2.6, at=-0.5)
add("schrein/steinhand", *at(2, 12.5, 5.5), -20, 0.62, 0, 2.8, at=-0.7)
for a, b, t, k in ((-4.0, -8.0, 30, "a"), (-7.5, 5.5, -40, "b"), (2.0, -13.0, 70, "b"), (10.5, 11.5, 15, "a"), (14.0, -9.0, -30, "a"), (-9.0, -4.8, 100, "b")):
    add(f"schrein/haus_versunken_{k}", *at(2, a, b), t, 0.62, 0, 2.4, at=-1.1)
for a, b, k in ((-2.5, 5.5, "a"), (8.0, 3.5, "b"), (-6.0, -4.0, "b"), (1.0, -8.2, "a"), (12.0, -4.0, "a")):
    add(f"schrein/korallenbaum_{k}", *at(2, a, b), rng.uniform(0, 360), 0.55, 0, 1.4, at=-0.8)
add("schrein/boot", *at(2, 0.6, 3.6), 60, 0.8, 0, 1.4, at=-0.12)
add("schrein/saeulenreihe_versunken", *at(2, 9.0, -9.5), 40, 0.7, 0, 2.4, at=-1.2)
strew(2, 60, ["schrein/fels_gross", "schrein/schilfgruppe", "schrein/geroell"], (0.4, 0.85), 0.9, 1.9, 26, 0.25)
strew(2, 30, ["wald/ahorn_b", "wald/eiche"], (0.5, 0.7), 0.9, 2.2, 26, 0.05, 0.25)
strew(2, 26, ["schrein/seerosen"], (0.7, 1.0), 0.8, 1.6, 9, 0.0, None, -0.4)
light(*at(2, 4.6, -4.0), 2.4, [1.0, 0.72, 0.36], 1.6, 6.0)
light(*at(2, 3.0, 7.0), 4.6, [1.0, 0.7, 0.34], 3.0, 8.0)
light(*at(2, -1.0, -3.0), 1.0, [0.25, 0.85, 0.85], 0.6, 5.0)

# 4 the castle on its misty ridge
add("nebelgrat/bergfried", *at(3, 8.4, -4.6), 6, 0.72, 0.15, 5.4)
add("nebelgrat/turm", *at(3, 3.6, -7.0), 0, 0.8, 0.1, 1.8)
add("nebelgrat/turm", *at(3, 4.6, 5.4), 0, 0.72, 0.1, 1.8)
for a, b, t in ((3.8, -4.6, 4), (4.2, 3.2, -4), (7.0, 6.4, 84), (9.6, 6.4, 92)):
    add("nebelgrat/ringmauer", *at(3, a, b), t, 0.62, 0.15, 1.5)
add("nebelgrat/leuchtfeuer", *at(3, -3.6, 5.6), 0, 0.55, 0.1, 2.4)
for a, b, s, k in ((-6.0, -9.0, 0.62, "a"), (3.0, 12.0, 0.7, "b"), (12.0, 11.0, 0.8, "a"), (10.5, -13.0, 0.85, "b"), (-9.0, 9.5, 0.5, "b"), (0.0, -14.0, 0.8, "a"), (-3, 16, 0.8, "a")):
    add(f"nebelgrat/felsnadel_{k}", *at(3, a, b), rng.uniform(0, 360), s, 1.6, 3.0)
strew(3, 40, ["nebelgrat/fels_nord_1", "nebelgrat/fels_nord_2"], (0.35, 0.8), 2.4, 4.6, 30, 0.6)
strew(3, 9, ["nebelgrat/felsnadel_a", "nebelgrat/felsnadel_b"], (0.6, 1.1), 4.0, 9.0, 30, 1.8)
strew(3, 80, ["nebelgrat/a1_windbirken"], (0.55, 0.85), 1.1, 2.4, 28)
light(*at(3, -3.4, 5.0), 3.2, [1.0, 0.55, 0.22], 4.0, 8.0)
light(*at(3, 5.6, -3.4), 2.4, [1.0, 0.66, 0.34], 3.0, 7.0)

# 5 the desert of glass: spikes round the way, the great tree of lightning
u, v = at(4, 8.0, -4.6)
add("glaswueste/grosser_blitzbaum_stamm", u, v, 20, 0.85, 0.05, 4.4)
add("glaswueste/grosser_blitzbaum_krone", u, v, 20, 0.85, 0.05 - 3.1 * 0.85)
add("glaswueste/welle_gross", *at(4, 5.0, 7.5), 70, 0.6, 0.1, 3.6)
add("glaswueste/turm_geschmolzen", *at(4, -4.0, 6.0), 0, 0.75, 0.1, 2.4)
add("glaswueste/blitztor", *at(4, 12.0, 4.5), -14, 0.6, 0.0, 2.6)
strew(4, 230, ["glaswueste/stachel_1", "glaswueste/stachel_2", "glaswueste/stachel_3", "glaswueste/stachelreihe_hoch"], (0.5, 1.15), 0.95, 2.6, 30, 0.1)
for _ in range(22):
    strew(4, 1, ["glaswueste/blitzbaum_a", "glaswueste/blitzbaum_b", "glaswueste/blitzbaum_c"], (0.7, 1.1), 1.2, 2.6, 26)
strew(4, 26, ["glaswueste/kristalle_1", "glaswueste/splitter_1", "glaswueste/scholle_1"], (0.7, 1.1), 0.5, 1.6, 10)
light(*at(4, 7.0, -3.6), 3.0, [0.62, 0.42, 1.0], 5.0, 10.0)
light(*at(4, 0.0, 3.4), 0.8, [0.6, 0.45, 1.0], 1.6, 5.0)

# 6 the golden city in its rift, the pyramid on its head above it
for a, b, t, k, s in ((3.2, -4.6, 0, "haus_kuppel", 0.7), (3.4, 4.4, 0, "haus_hoch", 0.7)):
    add(f"goldstadt/{k}", *at(5, a, b), t, s, 0.05, 1.9)
for a, b in ((-2.6, -2.7), (-2.6, 2.7), (2.4, -2.7), (2.4, 2.7)):
    add("goldstadt/obelisk" if a > 0 else "goldstadt/schakalstatue", *at(5, a, b), 0, 0.5, 0.0, 0.8)
strew(5, 150, ["goldstadt/haus_breit", "goldstadt/haus_hoch", "goldstadt/haus_klein", "goldstadt/haus_kuppel"], (0.52, 0.74), 1.75, 2.9, 9.6, 0.06)
strew(5, 50, ["goldstadt/palme_1", "goldstadt/palme_2", "goldstadt/obelisk"], (0.5, 0.7), 0.7, 1.8, 10.0)
strew(5, 34, ["goldstadt/felswand_1", "goldstadt/felswand_2"], (0.5, 0.95), 2.6, 19.0, 30, 0.8)
u, v = at(5, 13.0, 0.6)                    # the kit part hangs with its point down already
floating.append({"part": "goldstadt/pyramidenspitze", "at": [round(u, 2), round(v, 2), 2.0], "size": 0.72})
for a, b in ((4.0, 0.0), (9.0, -4.0), (9.0, 5.0), (-1.0, 5.0), (-3.0, -5.0)):
    light(*at(5, a, b), 1.8, [1.0, 0.66, 0.3], 1.5, 6.5)
light(*at(5, 13.0, 0.6), 2.0, [0.45, 0.8, 1.0], 2.6, 8.0)

# 7 to 9: lands without a world of their own yet, a black wood under the storm; each with a sign of its own
u, v = at(6, 7.5, -4.6)
tree("wald/urbaum_riese", u, v, 0.95, 200, 3.0)
add("wald/waechter_gefallen", *at(6, 4.0, 4.8), 40, 0.8, 0.05, 2.2)
for a in range(9):
    t = np.radians(a * 40)
    x, y = at(7, 7.5 + np.cos(t) * 3.4, -4.4 + np.sin(t) * 3.4)
    add("wald/stehender_stein", x, y, np.degrees(t), 1.7, 0.1, 0.9)
add("wald/fundort_altar", *at(7, 7.5, -4.4), 0, 0.9, 0.0, 1.6)
add("wald/tor_aussen", *at(8, 6.5, 0.0), 0, 0.9, 0.05, 4.0)
add("wald/waechter_kopf", *at(8, 2.4, -4.6), 30, 1.0, 0.1, 1.8)
for i in (6, 7, 8):
    strew(i, 170, ["wald/kiefer_a", "wald/kiefer_b", "wald/kiefer_a", "wald/urbaum"], (0.75, 1.15), 0.95, 3.6)
    strew(i, 34, ["wald/fels", "wald/wurzelbogen", "wald/hohler_stamm"], (0.6, 0.9), 0.9, 2.0, 24)
light(*at(6, 6.8, -3.6), 2.6, [0.55, 0.4, 1.0], 2.6, 7.5)
light(*at(7, 7.0, -4.0), 1.8, [0.95, 0.35, 0.25], 3.4, 7.5)
light(*at(8, 6.0, 0.0), 2.6, [0.9, 0.3, 0.42], 3.8, 8.5)

# the wild land between the last level and the first: rocks in the mist
strew(9, 16, ["nebelgrat/felsnadel_a", "nebelgrat/felsnadel_b"], (0.6, 1.2), 3.6, 3.0, 30, 1.6)
strew(9, 110, ["wald/kiefer_a", "wald/kiefer_b"], (0.8, 1.2), 1.0, 1.0)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    q = ((H - HLOW) / HSPAN * 65535).clip(0, 65535).astype(np.uint16)
    Image.fromarray(np.dstack([q >> 8, q & 255, q * 0]).astype(np.uint8), "RGB").save(OUT / "hoehe.png", optimize=True)
    n = np.dstack([-np.gradient(H, DV, axis=0), -np.gradient(H, DU, axis=1), np.ones_like(H)])      # across, along, up
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    Image.fromarray(((n * 0.5 + 0.5) * 255).round().astype(np.uint8), "RGB").save(OUT / "normale.png", optimize=True)
    for k in range(4):
        a = (W[k * 3:k * 3 + 3] * 255).round().astype(np.uint8).transpose(1, 2, 0)[::2, ::2]
        Image.fromarray(a, "RGB").save(OUT / f"boden_{k}.png", optimize=True)
    # how deep the water is at its shore, and how near the way runs
    Image.fromarray(np.dstack([((SEA - H) / 2.0 * 255).clip(0, 255), (off / 8.0 * 255).clip(0, 255), H * 0]).astype(np.uint8)[::2, ::2], "RGB").save(OUT / "ufer.png", optimize=True)   # red: depth of the water, green: distance of the way
    line_pts = [[round(float(a), 2), round(float(b), 2), round(height(a, b), 2)] for a, b in zip(pu[::4], pv[::4])]
    doc = {"radius": R, "around": round(AROUND, 3), "half": HALF, "low": HLOW, "span": HSPAN, "sea": SEA, "grounds": GROUNDS, "way": line_pts, "way_step": 0.4,
           "levels": [[round(a, 2), round(b, 2), round(height(a, b), 2)] for a, b in LEVELS],
           "stops": [[round(a, 2), round(b, 2), round(height(a, b), 2)] for a, b in STOPS],
           "parts": parts, "lights": lights, "floating": floating}
    (OUT / "karte.json").write_text(json.dumps(doc, separators=(",", ":")), encoding="utf-8")
    print("Teile", len(parts), "Plaetze", sum(map(len, parts.values())), "Lichter", len(lights), "Hoehe", round(float(H.min()), 1), round(float(H.max()), 1))


if __name__ == "__main__":
    main()
