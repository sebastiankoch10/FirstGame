"""The necks of the Chor (godot/scripts/sim/bosses/boss_hydra.gd, BEND): for every place of a head relative to its collar
(screen pixels at 1080 lines: outward to its own side, downward) the two inner control points of the cubic that bend its
neck least, so none folds over itself (user order Der Chor, 24.12.2026). Neighbours are pulled together: a neck never
jumps. Prints the table for the game.
  python tests/tools/bildki/chor_hals.py"""
import numpy as np
from scipy.optimize import minimize
from concurrent.futures import ProcessPoolExecutor
E = np.array([-580, -400, -270, -170, -85, 0, 85, 170, 270, 400, 600.]); G = np.array([-480, -330, -220, -130, -60, 0, 50, 110, 190, 290, 420.])
T = np.linspace(0, 1, 41)[:, None]; HW = (30 - 9 * T[1:-1, 0] ** .7); IN = 49.0
def curve(p, e, g):
    a = np.array([0, IN]); z = np.array([e, g]); b = np.array([p[0], IN - p[1]]); c = z + (p[2], p[3])
    return a * (1 - T) ** 3 + 3 * b * (1 - T) ** 2 * T + 3 * c * (1 - T) * T * T + z * T ** 3
def cost(p, e, g, near):
    S = curve(p, e, g); d = np.diff(S, axis=0); l = np.sqrt((d ** 2).sum(1)) + 1e-6
    ang = np.abs(np.arctan2(d[1:, 0] * d[:-1, 1] - d[1:, 1] * d[:-1, 0], (d[1:] * d[:-1]).sum(1)))
    q = HW * ang / ((l[1:] + l[:-1]) / 2)
    h = (((S[1:-1] - (e, g)) / (40, 56)) ** 2).sum(1); vis = 1 / (1 + np.exp(-(h - 1) * 4))
    b = q * vis; bend = (np.maximum(0, b - .35) ** 2).sum() * 2.0 + np.maximum(0, b - .8).max() * 8
    P = np.linalg.norm([e, g - IN]) + 150
    long = .5 * l.sum() / P
    out = 0.0
    out += 6 * max(0, abs(p[0]) / max(p[1], 1) - .7) ** 2 + 4 * max(0, (95 - p[1]) / 95) ** 2     # leaves its collar upright
    if g < -40:                                                                                   # a raised head is carried from below: a swan's neck
        w = min(1, (-g - 40) / 100); r = min(abs(e), 420)
        out += w * 3 * (((p[2] - .10 * np.clip(e, -420, 420)) / 90) ** 2 + ((p[3] - (70 + .42 * r)) / 90) ** 2 + ((p[1] - (130 + .30 * r)) / 90) ** 2 + (p[0] / 90) ** 2)
    far = np.abs(S[:, 0]) >= 58                                                                   # it leaves over the rim of its collar, not through it
    if far.any():
        n = int(np.argmax(far)); w = (58 - abs(S[n - 1, 0])) / max(1e-6, abs(S[n, 0]) - abs(S[n - 1, 0])); y = S[n - 1, 1] + w * (S[n, 1] - S[n - 1, 1])
        if n < 28: out += 7 * max(0, (y + 38) / 45) ** 2
    w = np.clip((abs(e) - 170) / 130, 0, 1)                                                       # it ends behind the head and does not come out beyond it
    out += w * 8 * max(0, ((S[:, 0] * np.sign(e)).max() - abs(e) - 22) / 40) ** 2
    top = max(0, -S[:, 1].min() - max(150, -g + 20)); out += (top / 120) ** 2                      # not high over the faces behind
    return bend + long + out + near[1] * (((p - near[0]) / 110) ** 2).sum()
def start(e, g):
    if g < -40: return np.array([0, 120., 0, min(120, -g * .5)])
    return np.array([-20., 200, 160 + max(0, -e) * .3, -20.])
def solve(a):
    e, g, p0, near = a; best = None
    for s in p0:
        r = minimize(cost, s, args=(e, g, near), method="Nelder-Mead", options={"maxiter": 900, "xatol": .5, "fatol": 1e-4, "initial_simplex": np.array([s] + [s + d for d in np.eye(4) * 45])})
        if best is None or r.fun < best.fun: best = r
    return best.x
if __name__ == "__main__":
    F = np.array([[start(e, g) for e in E] for g in G])
    with ProcessPoolExecutor(6) as ex:
        for sweep in range(7):
            jobs = []
            for i, g in enumerate(G):
                for j, e in enumerate(E):
                    nb = [F[a, b] for a, b in ((i - 1, j), (i + 1, j), (i, j - 1), (i, j + 1)) if 0 <= a < len(G) and 0 <= b < len(E)]
                    near = (np.mean(nb, 0), 0.0 if sweep == 0 else .25)
                    jobs.append((e, g, [F[i, j]] + ([near[0]] if sweep else [np.array([60., 200, 260, 0]), np.array([0., 160, 40, -160])]), near))
            N = np.array(list(ex.map(solve, jobs, chunksize=6))).reshape(F.shape); print(sweep, "%.1f" % np.abs(N - F).mean(), flush=True); F = N if sweep == 0 else F * .3 + N * .7
    print("const BEND_X := %s" % [float(e) for e in E])
    print("const BEND_Y := %s" % [float(g) for g in G])
    print("const BEND := [\n%s]" % ",\n".join("\t[" + ", ".join("[%d, %d, %d, %d]" % tuple(np.round(p).astype(int)) for p in row) + "]" for row in F))
