"""The Zwillingshexen at the resolution of the screen (figure rule of 21.12.2026): the fire witch and the ice witch as
spirits of flowing locks after the pixel sprites of the template, with their actions and picture counts. Every picture
is built anew, so hair and flame move.

    blender -b -P tests/tools/godot/figures3d/witch.py -- OUT_DIR [--kind astralfire] [--only fly] [--dirs down]

Cells of 560 x 480 with the foot on (280, 420), drawn at half the size in the game.
"""
import math
import random
import sys
from pathlib import Path

import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
import guardian as G  # noqa: E402

CELL, FOOT = (560, 480), 420
FRAMES = {"fly": 4, "fast": 4, "charge": 2, "cast": 2, "hurt": 2, "phase": 3, "death": 3}

G.RAMPS.update({
    "f_deep": ((104, 14, 30), (150, 24, 36), (190, 40, 40), (222, 66, 48)),
    "f_mid": ((184, 40, 36), (226, 72, 40), (248, 112, 40), (255, 150, 52)),
    "f_hot": ((246, 110, 34), (255, 158, 42), (255, 200, 66), (255, 232, 118)),
    "f_core": ((255, 186, 60), (255, 220, 100), (255, 242, 160), (255, 252, 220)),
    "i_deep": ((28, 56, 132), (40, 86, 170), (58, 118, 200), (84, 148, 222)),
    "i_mid": ((62, 120, 204), (92, 156, 226), (124, 190, 242), (158, 214, 252)),
    "i_hot": ((128, 190, 242), (166, 216, 252), (200, 236, 255), (226, 246, 255)),
    "i_core": ((196, 230, 255), (222, 242, 255), (240, 250, 255), (255, 255, 255)),
})
KINDS = {"astralfire": ("f", (78, 8, 26)), "astralice": ("i", (22, 36, 96))}


def lock(parts, root, start, sweep, length, radius, mat, wave, phase, outline=0.016):
    """One lock of hair: from start along sweep, swaying in an S that runs down it."""
    s = Vector(sweep).normalized()
    u = s.orthogonal().normalized()
    v = s.cross(u)
    pts = []
    n = 9
    for i in range(n):
        t = i / (n - 1)
        w = wave * t * math.sin(phase + t * 8.5)
        w2 = wave * 0.8 * t * math.cos(phase * 0.9 + t * 7.0)
        pts.append(Vector(start) + s * length * t + u * w + v * w2)
    ob = G.tube(root, [tuple(p) for p in pts], radius, mat, taper=0.03, outline=outline)
    parts.append(ob)


def witch(parts, root, kind, p):
    """p: phase of the waves, lean, arms (raise, spread, reach), flare of the hair, stream to the back, orb, shrink."""
    k, _ = KINDS[kind]
    rnd = random.Random(11 if k == "f" else 23)
    deep, mid, hot, core = (G.material(f"{k}_{n}") for n in ("deep", "mid", "hot", "core"))
    ph, flare, stream = p["phase"], p["flare"], p["stream"]
    lean = p["lean"]
    z = p["z"]
    head = Vector((0, -0.28 - lean * 0.5, 2.35 + z - lean * 0.25))
    chest = Vector((0, -0.2 - lean * 0.25, 1.75 + z - lean * 0.1))
    hip = Vector((0, -0.02, 1.15 + z))
    # the mantle of locks: behind the body, from the crown, falling wide and trailing to the back
    # one full mass under the tongues
    parts.append(G.ball(root, tuple(head + Vector((0, 0.34, -0.3))), (0.95 * flare, 0.62, 1.15), mid, sub=3, outline=0.02))
    for i in range(34):
        a = math.tau * i / 34 + rnd.uniform(-0.1, 0.1)
        ring = i % 3
        side = math.sin(a)
        up = math.cos(a)
        start = head + Vector((side * 0.16, 0.14 + 0.06 * ring, up * 0.14))
        sweep = (side * (0.85 * flare + 0.1 * ring), 0.34 + stream, -0.78 + up * (0.62 * flare) - stream * 0.1)
        ln = (1.35 + 0.55 * rnd.random() - 0.12 * ring) * (1.0 + 0.18 * stream)
        mat = deep if ring == 2 else (mid if ring == 1 else (deep if i % 2 else mid))
        lock(parts, root, start, sweep, ln, 0.23 + 0.05 * rnd.random(), mat, 0.17, ph + side * 2.2 + ring * 0.7, outline=0.018 if ring == 2 else 0.0)
    # brighter strands over them
    for i in range(11):
        side = (i - 5.0) / 5.0
        start = head + Vector((side * 0.12, -0.02 + abs(side) * 0.1, 0.12 - abs(side) * 0.06))
        sweep = (side * 0.8 * flare, 0.3 + stream, -0.75 - (1.0 - abs(side)) * 0.2)
        lock(parts, root, start, sweep, (0.9 + 0.55 * rnd.random()) * (1.0 + 0.15 * stream), 0.085, hot, 0.15, ph + side * 2.2 + 1.1, outline=0)
    # her crown of hair: it frames the face and falls over the shoulders
    for i in range(13):
        a = math.pi * (i / 12.0) - math.pi / 2.0
        side, up = math.sin(a), math.cos(a)
        start = head + Vector((side * 0.12, 0.02, up * 0.19))
        lock(parts, root, start, (side * 0.75 * flare, 0.2 + stream, 0.18 * up - 0.75 * abs(side)), 0.62 + 0.2 * rnd.random(), 0.085,
             mid if i % 2 else hot, 0.12, ph + side * 2.0, outline=0.0)
    # body: shoulders, waist and a tail instead of legs
    for at, size, mat in (((chest.x, chest.y, chest.z), (0.46, 0.34, 0.52), hot), ((hip.x, hip.y, hip.z + 0.14), (0.3, 0.26, 0.44), hot),
                          ((hip.x, hip.y + 0.02, hip.z - 0.08), (0.46, 0.36, 0.4), hot)):
        parts.append(G.ball(root, at, size, mat, sub=3, outline=0.016))
    parts.append(G.tube(root, [tuple(chest), tuple((chest + hip) / 2 + Vector((0, -0.03, 0))), tuple(hip)], 0.11, hot, taper=0.95, outline=0))
    for i, (dx, ln) in enumerate(((-0.12, 1.1), (0.0, 1.34), (0.12, 1.0), (-0.05, 0.86), (0.07, 0.9))):
        lock(parts, root, hip + Vector((dx, 0, -0.06)), (dx * 1.3, 0.22 + stream * 0.8, -1.0), ln, 0.15 - 0.01 * i,
             hot if i < 3 else core, 0.14, ph + i * 2.1)
    # head and face
    parts.append(G.ball(root, tuple(head), (0.36, 0.34, 0.42), core, sub=3, outline=0.016))
    for x in (-0.07, 0.07):
        parts.append(G.ball(root, (x, head.y - 0.17, head.z + 0.01), (0.055, 0.03, 0.03), deep, sub=1, outline=0))
    parts.append(G.tube(root, [tuple(head + Vector((0, -0.04, -0.18))), tuple(chest + Vector((0, -0.04, 0.2)))], 0.065, core, taper=1.1, outline=0))
    # arms with long hands
    raise_, spread, reach = p["raise"], p["spread"], p["reach"]
    for x in (-1, 1):
        sh = chest + Vector((x * 0.24, 0, 0.14))
        el = sh + Vector((x * (0.24 + 0.24 * spread), -0.1 - 0.3 * reach, -0.3 + 0.5 * raise_))
        hand = el + Vector((x * (0.1 + 0.36 * spread), -0.14 - 0.34 * reach, -0.22 + 0.55 * raise_))
        parts.append(G.tube(root, [tuple(sh), tuple(el), tuple(hand)], 0.098, hot, taper=0.6, outline=0.016))
        d = (hand - el).normalized()
        for f in range(4):
            side = Vector((0, 0, 1)).cross(d).normalized() * (f - 1.5) * 0.055
            tip = hand + d * (0.2 + 0.03 * (1 - abs(f - 1.5))) + side * 1.8
            parts.append(G.tube(root, [tuple(hand), tuple(hand + d * 0.1 + side), tuple(tip)], 0.032, core, taper=0.2, outline=0.01))
    if p["orb"] > 0:
        at = chest + Vector((0, -0.62, -0.04))
        parts.append(G.ball(root, tuple(at), (p["orb"],) * 3, core, sub=3, outline=0.02))
        for i in range(7):
            a = math.tau * i / 7 + ph
            lock(parts, root, at, (math.cos(a), -0.2, math.sin(a)), p["orb"] * 1.5, 0.045, hot, 0.07, ph + i, outline=0)


def pose(action, k):
    n = FRAMES[action]
    p = {"phase": k / n * math.tau, "lean": 0.0, "raise": 0.0, "spread": 0.35, "reach": 0.2, "flare": 1.0, "stream": 0.0, "orb": 0.0,
         "z": 0.06 * math.sin(k / n * math.tau), "size": 1.0}
    if action == "fast":
        p.update(lean=0.55, stream=0.9, flare=0.62, spread=0.55, reach=-0.3, z=0.0)
    elif action == "charge":
        f = (0.6, 1.0)[k]
        p.update({"phase": k * 2.0, "raise": 0.25 * f, "spread": 0.0, "reach": 0.7 * f, "flare": 1.0 - 0.12 * f, "orb": 0.3 * f, "lean": -0.1 * f})
    elif action == "cast":
        f = (1.0, 0.75)[k]
        p.update({"phase": 1.3 + k * 2.0, "raise": 0.45 * f, "spread": 1.0 * f, "reach": 0.75 * f, "flare": 1.0 + 0.3 * f, "lean": 0.3 * f})
    elif action == "hurt":
        f = (1.0, 0.5)[k]
        p.update({"phase": k * 2.5, "lean": -0.55 * f, "raise": 0.5 * f, "spread": 0.8 * f, "reach": -0.3 * f, "flare": 1.0 - 0.25 * f, "z": -0.05})
    elif action == "phase":
        f = (0.45, 1.0, 0.75)[k]
        p.update({"phase": k * 2.1, "raise": 1.0 * f, "spread": 0.95 * f, "flare": 1.0 + 0.55 * f, "z": 0.2 * f, "reach": 0.1, "lean": -0.15 * f})
    elif action == "death":
        f = k / 2.0
        p.update({"phase": k * 1.7, "lean": -0.2 - 0.3 * f, "raise": 0.7 - 1.1 * f, "spread": 0.8, "flare": 0.85 - 0.55 * f, "z": -0.35 * f,
                  "size": 1.0 - 0.3 * f})
    return p


def main():
    out, opt = G.arguments()
    for kind in opt.get("kind", "astralfire,astralice").split(","):
        G.CONTOUR[0] = KINDS[kind][1]
        parts = []

        def build(J, E):
            J["root"] = G.joint("root", None, (0, 0, 0))

        def pose_of(J, action, k):
            for ob in parts:
                me = ob.data
                bpy.data.objects.remove(ob)
                bpy.data.meshes.remove(me)
            parts.clear()
            p = pose(action, k)
            J["root"].scale = (p["size"],) * 3
            witch(parts, J["root"], kind, p)

        G.render(out, opt, kind, build, pose_of, FRAMES, CELL, FOOT)


if __name__ == "__main__":
    main()
