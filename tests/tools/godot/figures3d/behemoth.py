"""The Sumpfbehemoth Mireheart at the resolution of the screen (figure rule of 21.12.2026): a jointed model after the
pixel sprites of the template (a toad-faced beast under a shell of leaves, mushrooms on its back, the mire heart in its
breast), with the actions and picture counts of those sprites.

    blender -b -P tests/tools/godot/figures3d/behemoth.py -- OUT_DIR [--only walk] [--dirs down]

Cells of 800 x 780 with the line of the front paws on (400, 540), drawn at half the size in the game.
"""
import math
import random
import sys
from pathlib import Path

import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
import guardian as G  # noqa: E402

CELL, FOOT = (800, 780), 540
FRAMES = {"idle": 1, "walk": 4, "spore_charge": 2, "spore": 2, "slam_charge": 2, "slam": 2, "hurt": 1, "phase": 1, "death": 2}
SHIFT = 1.15                      # the body stands behind its position: its front paws on the foot line

G.RAMPS.update({
    "hide": ((42, 24, 30), (76, 47, 47), (116, 80, 68), (162, 122, 100)),
    "hide2": ((30, 19, 24), (56, 36, 38), (88, 60, 54), (126, 92, 78)),
    "shell_a": ((40, 28, 18), (72, 54, 28), (112, 88, 44), (158, 130, 68)),
    "shell_b": ((46, 24, 22), (86, 46, 36), (134, 76, 54), (182, 116, 78)),
    "shell_c": ((28, 26, 16), (52, 50, 26), (84, 82, 38), (124, 120, 56)),
    "cap": ((110, 40, 66), (170, 72, 100), (222, 118, 138), (250, 180, 184)),
    "stem": ((96, 76, 70), (150, 126, 108), (206, 184, 156), (242, 228, 200)),
    "bone": ((80, 62, 50), (140, 116, 90), (202, 178, 138), (244, 228, 188)),
    "heart": ((130, 28, 82), (184, 48, 112), (230, 92, 152), (255, 170, 208)),
    "rune": ((90, 130, 60), (140, 184, 86), (190, 226, 120), (232, 250, 178)),
    "eye": ((150, 60, 20), (230, 120, 30), (255, 180, 60), (255, 236, 150)),
    "mouth": ((24, 8, 12), (52, 16, 24), (90, 30, 40), (130, 52, 60)),
})
G.FLAT = G.FLAT + ("heart", "rune", "eye")


def leaf(parent, at, out, down, length, width, mat):
    """One leaf of the shell: a pointed blade lying on the body, its tip hanging down and out."""
    import bmesh
    n = Vector(out).normalized()
    d = Vector(down)
    d = (d - n * d.dot(n)).normalized()
    side = n.cross(d).normalized()
    p0 = Vector(at)
    pts = [p0 - d * length * 0.1, p0 + d * length * 0.22 + side * width * 0.5, p0 + d * length * 0.62 + side * width * 0.42,
           p0 + d * length + n * length * 0.12, p0 + d * length * 0.62 - side * width * 0.42, p0 + d * length * 0.22 - side * width * 0.5]
    mid = p0 + d * length * 0.45 + n * length * 0.16
    bm = bmesh.new()
    vs = [bm.verts.new(p) for p in pts]
    c = bm.verts.new(mid)
    for i in range(len(vs)):
        bm.faces.new((vs[i], vs[(i + 1) % len(vs)], c))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.normal_update()
    if sum((f.normal.dot(n) for f in bm.faces)) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    G.mesh(bm, mat, parent, (0, 0, 0), (0, 0, 0), 0.0)
    rib = [tuple(p0 + n * 0.02), tuple(mid + n * 0.015), tuple(pts[3])]
    G.tube(parent, rib, 0.016, G.material("shell_b"), taper=0.3, outline=0)
    edge = [tuple(pts[i] - n * 0.012) for i in (0, 1, 2, 3, 4, 5, 0)]
    G.tube(parent, edge, 0.014, G.material("void"), taper=1.0, outline=0)


def build(J, E):
    rnd = random.Random(5)
    Hi, Hi2 = G.material("hide", 0.18, 5.0), G.material("hide2", 0.18, 5.0)
    Bo, Ca, St = G.material("bone", 0.06, 6.0), G.material("cap", 0.1, 7.0), G.material("stem")
    shells = [G.material("shell_a", 0.16, 6.0), G.material("shell_b", 0.16, 6.0), G.material("shell_c", 0.16, 6.0)]
    J["root"] = G.joint("root", None, (0, 0, 0))
    J["body"] = G.joint("body", J["root"], (0, SHIFT, 1.32))
    J["back"] = G.joint("back", J["body"], (0, 0.2, 0.35))
    J["head"] = G.joint("head", J["body"], (0, -1.5, 0.42))
    J["head"].scale = (1.18, 1.14, 1.14)
    J["jaw"] = G.joint("jaw", J["head"], (0, -0.1, -0.28))
    body, back, head, jaw = J["body"], J["back"], J["head"], J["jaw"]
    G.ball(body, (0, 0.1, 0.05), (3.0, 3.1, 2.1), Hi, rough=0.03, seed=2, sub=4, outline=0.03)
    G.ball(body, (0, -0.95, -0.2), (2.0, 1.4, 1.5), Hi, sub=3, outline=0.03)
    # folds of the belly and the mire heart in the breast
    for k, z in enumerate((-0.62, -0.82)):
        G.tube(body, [(-0.75, -1.25, z + 0.18), (-0.3, -1.66 + k * 0.08, z), (0.3, -1.66 + k * 0.08, z), (0.75, -1.25, z + 0.18)], 0.07, Hi2, taper=1.0)
    for x, z, sx, sz, rot in ((-0.2, -0.48, 0.44, 0.56, -28), (0.2, -0.48, 0.44, 0.56, 28), (0.0, -0.76, 0.32, 0.4, 0)):
        E.append(G.ball(body, (x, -1.72, z), (sx, 0.24, sz), G.material("heart"), rot=(0, rot, 0), sub=3, outline=0))
    for pts in (((-0.3, -1.66, -0.2), (-0.55, -1.56, 0.0), (-0.72, -1.44, -0.08)), ((0.3, -1.66, -0.3), (0.56, -1.55, -0.2), (0.74, -1.4, -0.34)),
                ((0, -1.7, -0.7), (-0.12, -1.66, -0.92), (0.02, -1.6, -1.02))):
        E.append(G.tube(body, pts, 0.028, G.material("heart"), taper=0.3, outline=0))
    # head: broad, flat, with heavy brows, small eyes, a wide lower lip with two tusks
    G.ball(head, (0, -0.12, 0.08), (1.6, 1.15, 0.92), Hi, sub=4, outline=0.03)
    G.ball(head, (0, -0.5, -0.02), (1.5, 0.72, 0.5), Hi, sub=3)
    G.ball(jaw, (0, -0.3, -0.06), (1.46, 0.98, 0.42), Hi2, sub=3)
    G.ball(jaw, (0, -0.32, 0.08), (1.2, 0.8, 0.2), G.material("mouth"), sub=3, outline=0)
    for x in (-1, 1):
        G.ball(head, (x * 0.44, -0.52, 0.34), (0.56, 0.4, 0.28), Hi2, rot=(0, x * 16, 0), sub=3)
        E.append(G.ball(head, (x * 0.38, -0.71, 0.24), (0.17, 0.08, 0.1), G.material("eye"), sub=2, outline=0.012))
        G.ball(head, (x * 0.13, -0.82, 0.14), (0.09, 0.07, 0.07), G.material("void"), sub=2, outline=0)
        G.tube(jaw, [(x * 0.56, -0.6, 0.02), (x * 0.66, -0.74, 0.28), (x * 0.56, -0.74, 0.58)], 0.11, Bo, taper=0.15)
        for k in range(3):
            G.cone(jaw, (x * (0.14 + 0.13 * k), -0.74, 0.16), 0.05, 0.0, 0.16, Bo, seg=6, outline=0.01)
        G.tube(head, [(x * 0.62, -0.62, -0.12), (x * 0.74, -0.5, -0.34), (x * 0.7, -0.42, -0.62)], 0.03, G.material("shell_c"), taper=0.4, outline=0)
    # legs: two heavy forelegs out to the sides, two haunches behind; toes with pale claws
    for s, x in (("fl", -1), ("fr", 1), ("bl", -1), ("br", 1)):
        front = s[0] == "f"
        hip = J["hip_" + s] = G.joint("hip", body, (x * (1.14 if front else 1.22), -0.85 if front else 0.9, -0.1 if front else -0.3))
        knee = J["knee_" + s] = G.joint("knee", hip, (x * 0.24, -0.1 if front else -0.05, -0.44 if front else -0.32))
        G.ball(hip, (x * 0.1, 0, -0.16), (1.02 if front else 1.14, 1.0 if front else 1.2, 1.16), Hi, sub=3)
        G.ball(knee, (x * 0.02, -0.06, -0.3), (0.82, 0.86, 0.94), Hi, sub=3)
        for k in range(2):
            G.tube(knee, [(x * -0.34, -0.3, -0.16 - 0.26 * k), (0, -0.48, -0.26 - 0.26 * k), (x * 0.36, -0.3, -0.16 - 0.26 * k)], 0.035, Hi2, taper=1.0, outline=0)
        foot = G.ball(knee, (x * 0.04, -0.3, -0.66), (0.96, 1.06, 0.42), Hi2, sub=3)
        for k in range(4):
            tx = x * 0.04 + (k - 1.5) * 0.23
            G.ball(knee, (tx, -0.78, -0.72), (0.24, 0.36, 0.24), Hi, sub=2, outline=0.016)
            G.tube(knee, [(tx, -0.92, -0.7), (tx, -1.06, -0.74), (tx, -1.1, -0.84)], 0.06, Bo, taper=0.1, outline=0.012)
        if front:                                          # the pale rune of the mire on each shoulder
            for pts in (((-0.18, 0.14), (0.02, -0.16), (0.2, 0.1)), ((0.02, -0.16), (0.04, -0.38), (0.18, -0.5)), ((0.02, -0.16), (-0.18, -0.32))):
                line = []
                for px, pz in pts:
                    yy = -0.5 * math.sqrt(max(0.05, 1.0 - (px / 0.51) ** 2 - (pz / 0.58) ** 2)) - 0.02
                    line.append((x * 0.1 + px, yy, -0.16 + pz))
                E.append(G.tube(hip, line, 0.024, G.material("rune"), taper=0.8, outline=0))
    # the shell: rows of leaves over a dome, from the crown down to the flanks; open in front for the head
    dome = G.ball(back, (0, 0.15, 0.3), (2.75, 2.7, 1.95), G.material("shell_c", 0.2, 4.0), rough=0.03, seed=9, sub=4, outline=0.03)
    centre = Vector((0, 0.15, 0.3))
    half = Vector((1.42, 1.4, 1.02))
    rows = ((18, 9, 0.95, 0.62), (36, 14, 1.0, 0.64), (56, 18, 1.04, 0.66), (76, 20, 1.02, 0.6), (96, 20, 0.8, 0.52))
    k = 0
    for row, (tilt, count, length, width) in enumerate(rows):
        for i in range(count):
            a = math.tau * (i + 0.5 * (row % 2)) / count + rnd.uniform(-0.08, 0.08)
            t = math.radians(tilt + rnd.uniform(-5, 5))
            dirv = Vector((math.sin(t) * math.sin(a), -math.sin(t) * math.cos(a), math.cos(t)))
            if dirv.y < -0.45 and tilt > 40:                 # the face stays free
                continue
            at = centre + Vector((dirv.x * half.x, dirv.y * half.y, dirv.z * half.z))
            normal = Vector((dirv.x / half.x, dirv.y / half.y, dirv.z / half.z))
            leaf(back, at, normal, (dirv.x * 0.6, dirv.y * 0.6, -1.0), length * rnd.uniform(0.85, 1.15), width, shells[(k + row) % 3])
            k += 1
    for x, y, z, r in ((-0.85, -0.2, 0.95, 1.0), (-0.45, 0.55, 1.16, 0.8), (0.1, -0.35, 1.3, 0.9), (0.62, 0.2, 1.18, 1.15),
                       (1.05, 0.55, 0.8, 0.8), (-1.12, 0.6, 0.66, 0.7), (0.3, 0.9, 1.0, 0.75), (-0.2, 0.05, 1.38, 0.6), (1.2, -0.3, 0.66, 0.65)):
        for j in range(3):
            mx, my = x + (j - 1) * 0.17 * r, y + rnd.uniform(-0.1, 0.1)
            h = (0.3 - 0.07 * abs(j - 1)) * r
            G.tube(back, [(mx, my, z - 0.06), (mx + 0.02 * (j - 1), my, z + h)], 0.035 * r, St, taper=0.8, outline=0.012)
            G.ball(back, (mx + 0.03 * (j - 1), my, z + h + 0.03), (0.24 * r, 0.24 * r, 0.13 * r), Ca, sub=2, outline=0.014, smooth=False)


# A pose: joint -> (rotation in degrees), "lift" the body's height against standing, "shift" forward(-)/back(+),
# "heart" the size of the mire heart, "swell" of the shell.
def pose_table(action, k):
    if action == "idle":
        return {}
    if action == "walk":
        a = k / 4.0 * math.tau + math.pi / 4.0
        s, c = math.sin(a), math.cos(a)
        return {"lift": 0.08 * abs(c), "body": (0, 4 * s, 3 * s), "head": (3 * abs(c), -3 * s, 0),
                "hip_fl": (24 * s, 0, 0), "hip_fr": (-24 * s, 0, 0), "hip_bl": (-18 * s, 0, 0), "hip_br": (18 * s, 0, 0),
                "knee_fl": (26 * max(0, -c), 0, 0), "knee_fr": (26 * max(0, c), 0, 0)}
    if action == "spore_charge":                  # it swells, head low, the heart grows
        f = (0.55, 1.0)[k]
        return {"lift": 0.05 * f, "body": (-4 * f, 0, 0), "head": (12 * f, 0, 0), "back": (6 * f, 0, 0), "swell": 1.0 + 0.1 * f, "heart": 1.0 + 0.45 * f}
    if action == "spore":                         # it shudders the spores out of its back
        f = (1.0, 0.5)[k]
        return {"lift": -0.14 * f, "body": (8 * f, 0, 4 if k == 0 else -4), "head": (-18 * f, 0, 0), "jaw": (30 * f, 0, 0),
                "back": (-8 * f, 0, 0), "swell": 1.0 + 0.16 * f, "heart": 1.0 + 0.6 * f}
    if action == "slam_charge":                   # it rears up, the forelegs raised
        f = (0.6, 1.0)[k]
        return {"lift": 0.5 * f, "shift": 0.3 * f, "body": (-30 * f, 0, 0), "head": (-6 * f, 0, 0), "jaw": (22 * f, 0, 0),
                "hip_fl": (-70 * f, 18 * f, 0), "hip_fr": (-70 * f, -18 * f, 0), "knee_fl": (30 * f, 0, 0), "knee_fr": (30 * f, 0, 0),
                "hip_bl": (30 * f, 0, 0), "hip_br": (30 * f, 0, 0), "heart": 1.0 + 0.3 * f}
    if action == "slam":                          # and falls with its whole weight
        f = (1.0, 0.65)[k]
        return {"lift": -0.3 * f, "shift": -0.25 * f, "body": (13 * f, 0, 0), "head": (8 * f, 0, 0), "jaw": (12 * f, 0, 0),
                "hip_fl": (-14 * f, 24 * f, 0), "hip_fr": (-14 * f, -24 * f, 0), "hip_bl": (-12 * f, 8 * f, 0), "hip_br": (-12 * f, -8 * f, 0), "swell": 1.0 + 0.05 * f}
    if action == "hurt":
        return {"body": (-9, 0, 6), "head": (-20, 0, -8), "jaw": (18, 0, 0), "shift": 0.18}
    if action == "phase":                         # it roars, the head raised, the heart bared
        return {"lift": 0.22, "body": (-16, 0, 0), "head": (-24, 0, 0), "jaw": (48, 0, 0), "back": (-6, 0, 0), "heart": 1.55, "swell": 1.1,
                "hip_fl": (14, 14, 0), "hip_fr": (14, -14, 0)}
    f = (0.55, 1.0)[k]                            # death: the legs give way, it sinks on its belly
    return {"lift": -0.6 * f, "body": (5 * f, 7 * f, 0), "head": (24 * f, 0, 14 * f), "jaw": (26 * f, 0, 0), "back": (4 * f, 6 * f, 0),
            "hip_fl": (-34 * f, 40 * f, 0), "hip_fr": (-30 * f, -38 * f, 0), "hip_bl": (20 * f, 34 * f, 0), "hip_br": (24 * f, -34 * f, 0), "swell": 1.0 - 0.06 * f}


BASE = {}


def pose_of(E):
    def apply(J, action, k):
        p = pose_table(action, k)
        if not BASE:
            BASE["body"] = Vector(J["body"].location)
            BASE["heart"] = [(o, o.scale.copy()) for o in E if o.data.materials[0].name.startswith("heart") and o.type == "MESH"]
        for name, ob in J.items():
            if name != "root":
                ob.rotation_euler = tuple(math.radians(a) for a in p.get(name, (0, 0, 0)))
        J["body"].location = BASE["body"] + Vector((0, p.get("shift", 0.0), p.get("lift", 0.0)))
        w = p.get("swell", 1.0)
        J["back"].scale = (w, w, w)
        h = p.get("heart", 1.0)
        for o, s0 in BASE["heart"]:
            if max(o.dimensions) > 0 and o.location.length > 0:
                o.scale = s0 * h
    return apply


def main():
    out, opt = G.arguments()
    E_hold = []

    def builder(J, E):
        build(J, E)
        E_hold.extend(E)

    G.render(out, opt, "behemoth", builder, pose_of(E_hold), FRAMES, CELL, FOOT,
             dark=lambda action, k, n: action == "death" and k == n - 1)


if __name__ == "__main__":
    main()
