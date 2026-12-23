"""The two guardians of the guard places at the resolution of the screen (figure rule of 21.12.2026): jointed models
after Codex' boards (FirstGame_ArtPack/enemies/waechter_2026-12), rendered in hard colour steps with a dark contour.

    blender -b -P tests/tools/godot/figures3d/guardian.py -- OUT_DIR [--kind schrein] [--only walk] [--dirs down]

Writes OUT_DIR/<kind>/<action>_<dir>_<k>.png, cells of 576 x 576 with the feet on (288, 464): twice the cells of the
template (their foot line 18 px higher for the toes toward the camera), drawn at half the size in the game. tests/tools/godot/import_assets.py packs the atlas from them.
"""
import math
import random
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Matrix, Vector

CELL, FOOT = 576, 464
PPU = 100.0                       # image pixels per unit: the standing figure is 3.3 units (328 px) on the screen
ELEV = math.radians(30.0)         # the camera over the ground
FRAMES = {"idle": 5, "awaken": 7, "walk": 8, "attack": 8, "hurt": 3, "death": 8}
DIRS = {"down": 0, "down_left": -45, "left": -90, "up_left": -135, "up": 180, "up_right": 135, "right": 90, "down_right": 45}
ONLY_DOWN = ("idle", "awaken")
LIGHT = Vector((-0.45, -0.6, 0.66)).normalized()      # from the upper left, in front

# four steps of each material: shadow, dark, middle, light
RAMPS = {
    "stone": ((38, 31, 36), (78, 66, 62), (127, 112, 95), (176, 161, 134)),
    "stone2": ((28, 23, 28), (55, 47, 48), (90, 79, 70), (128, 115, 98)),
    "bronze": ((34, 18, 18), (70, 40, 30), (112, 70, 42), (164, 114, 66)),
    "teal": ((9, 24, 30), (16, 44, 48), (29, 74, 72), (52, 108, 98)),
    "coral": ((72, 32, 30), (132, 70, 56), (184, 116, 86), (228, 168, 126)),
    "void": ((8, 6, 10), (12, 10, 14), (16, 14, 20), (22, 20, 26)),
    "glow": ((60, 190, 180), (110, 236, 220), (180, 255, 240), (235, 255, 250)),
    "rock": ((17, 14, 16), (33, 28, 26), (52, 44, 36), (76, 66, 50)),
    "root": ((24, 13, 12), (50, 29, 21), (82, 50, 30), (128, 86, 48)),
    "root2": ((18, 11, 11), (36, 22, 18), (60, 39, 26), (94, 66, 41)),
    "moss": ((18, 28, 16), (38, 56, 26), (66, 88, 36), (108, 128, 52)),
    "leaf": ((62, 24, 14), (124, 52, 24), (184, 90, 32), (232, 142, 56)),
    "amber": ((150, 70, 14), (220, 122, 24), (255, 178, 52), (255, 230, 140)),
}
FLAT = ("void", "glow", "amber")


def lin(c):
    return tuple(((v / 255.0) / 12.92) if v / 255.0 <= 0.04045 else (((v / 255.0) + 0.055) / 1.055) ** 2.4 for v in c)


def material(name, grain=0.0, scale=4.0):
    """Emission in four hard steps by the angle to the light, broken up by a noise (grain) as hand-set clusters."""
    key = f"{name}_{grain}_{scale}"
    if key in bpy.data.materials:
        return bpy.data.materials[key]
    m = bpy.data.materials.new(key)
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    emit = nt.nodes.new("ShaderNodeEmission")
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.interpolation = "CONSTANT"
    cols = RAMPS[name]
    stops = (0.0, 0.3, 0.52, 0.78)
    el = ramp.color_ramp.elements
    while len(el) < 4:
        el.new(0.5)
    for i in range(4):
        el[i].position = stops[i]
        el[i].color = (*lin(cols[i]), 1.0)
    geo = nt.nodes.new("ShaderNodeNewGeometry")
    dot = nt.nodes.new("ShaderNodeVectorMath")
    dot.operation = "DOT_PRODUCT"
    dot.inputs[1].default_value = LIGHT
    nt.links.new(geo.outputs["Normal"], dot.inputs[0])
    half = nt.nodes.new("ShaderNodeMath")
    half.operation = "MULTIPLY_ADD"
    half.inputs[1].default_value = 0.5
    half.inputs[2].default_value = 0.5
    nt.links.new(dot.outputs["Value"], half.inputs[0])
    val = half.outputs[0]
    if grain > 0.0:
        tc = nt.nodes.new("ShaderNodeTexCoord")
        noise = nt.nodes.new("ShaderNodeTexNoise")
        noise.inputs["Scale"].default_value = scale
        noise.inputs["Detail"].default_value = 3.0
        nt.links.new(tc.outputs["Object"], noise.inputs["Vector"])
        g = nt.nodes.new("ShaderNodeMath")
        g.operation = "MULTIPLY_ADD"
        g.inputs[1].default_value = grain * 3.0
        g.inputs[2].default_value = -grain * 1.5
        nt.links.new(noise.outputs["Fac"], g.inputs[0])
        add = nt.nodes.new("ShaderNodeMath")
        nt.links.new(val, add.inputs[0])
        nt.links.new(g.outputs[0], add.inputs[1])
        val = add.outputs[0]
    if name in FLAT:
        ramp.color_ramp.elements[0].color = (*lin(cols[2]), 1.0)
    nt.links.new(val, ramp.inputs["Fac"])
    nt.links.new(ramp.outputs["Color"], emit.inputs["Color"])
    nt.links.new(emit.outputs[0], out.inputs["Surface"])
    return m


CONTOUR = [(18, 12, 18)]          # the colour of the line round every part (the spirits take one of their own hue)


def contour_material():
    key = "contour_%d_%d_%d" % CONTOUR[0]
    if key in bpy.data.materials:
        return bpy.data.materials[key]
    m = bpy.data.materials.new(key)
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    emit = nt.nodes.new("ShaderNodeEmission")
    emit.inputs["Color"].default_value = (*lin(CONTOUR[0]), 1.0)
    nt.links.new(emit.outputs[0], out.inputs["Surface"])
    m.use_backface_culling = True
    return m


def link(ob, parent, loc=(0, 0, 0), rot=(0, 0, 0)):
    bpy.context.scene.collection.objects.link(ob)
    ob.parent = parent
    ob.location = loc
    ob.rotation_euler = tuple(math.radians(a) for a in rot)
    return ob


def contour(ob, width=0.022):
    ob.data.materials.append(contour_material())
    mod = ob.modifiers.new("contour", "SOLIDIFY")
    mod.thickness = -width
    mod.offset = 1.0
    mod.use_flip_normals = True
    mod.material_offset = 1
    mod.use_rim = False


def mesh(bm, mat, parent, loc, rot, outline, smooth=False):
    me = bpy.data.meshes.new("m")
    bm.to_mesh(me)
    bm.free()
    for p in me.polygons:
        p.use_smooth = smooth
    me.materials.append(mat)
    ob = bpy.data.objects.new("o", me)
    link(ob, parent, loc, rot)
    if outline:
        contour(ob, outline)
    return ob


def rock(parent, loc, size, mat, rot=(0, 0, 0), bevel=0.3, rough=0.0, seed=1, outline=0.022, top=1.0):
    """A dressed block: a box with cut edges, narrower at the top by `top`, its faces a little uneven."""
    rnd = random.Random(seed)
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts:
        k = top if v.co.z > 0 else 1.0
        v.co = Vector((v.co.x * size[0] * k, v.co.y * size[1] * k, v.co.z * size[2]))
    if bevel > 0:
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=bevel * min(size), segments=2, affect="EDGES", profile=0.6)
    if rough > 0:
        bmesh.ops.subdivide_edges(bm, edges=list(bm.edges), cuts=1, use_grid_fill=True)
        for v in bm.verts:
            v.co += Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-1, 1))) * rough
    return mesh(bm, mat, parent, loc, rot, outline)


def ball(parent, loc, size, mat, rot=(0, 0, 0), rough=0.0, seed=1, outline=0.022, sub=3, smooth=True):
    rnd = random.Random(seed)
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=0.5)
    for v in bm.verts:
        v.co = Vector((v.co.x * size[0], v.co.y * size[1], v.co.z * size[2]))
        if rough > 0:
            v.co += Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-1, 1))) * rough
    return mesh(bm, mat, parent, loc, rot, outline, smooth)


def cone(parent, loc, r1, r2, h, mat, rot=(0, 0, 0), seg=10, outline=0.022):
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=seg, radius1=r1, radius2=r2, depth=h)
    return mesh(bm, mat, parent, loc, rot, outline)


def tube(parent, points, radius, mat, taper=0.6, outline=0.018):
    """A root or a twig along points, thinner towards its end."""
    cu = bpy.data.curves.new("c", "CURVE")
    cu.dimensions = "3D"
    cu.bevel_depth = radius
    cu.bevel_resolution = 2
    cu.use_fill_caps = True
    sp = cu.splines.new("BEZIER")
    sp.bezier_points.add(len(points) - 1)
    for i, (p, bp) in enumerate(zip(points, sp.bezier_points)):
        bp.co = p
        bp.handle_left_type = bp.handle_right_type = "AUTO"
        bp.radius = 1.0 - (1.0 - taper) * i / max(1, len(points) - 1)
    tmp = bpy.data.objects.new("t", cu)
    bpy.context.scene.collection.objects.link(tmp)
    me = bpy.data.meshes.new_from_object(tmp.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    bpy.data.objects.remove(tmp)
    me.materials.clear()
    me.materials.append(mat)
    for p in me.polygons:
        p.use_smooth = True
    ob = bpy.data.objects.new("o", me)
    link(ob, parent)
    if outline:
        contour(ob, outline)
    return ob


def joint(name, parent, loc):
    e = bpy.data.objects.new(name, None)
    link(e, parent, loc)
    return e


# ---------------------------------------------------------------- the skeleton both share
def skeleton(J):
    """Joints of a squat giant: long arms to the knees, short legs. It faces -y."""
    J["root"] = joint("root", None, (0, 0, 0))
    J["hips"] = joint("hips", J["root"], (0, 0, 1.05))
    J["torso"] = joint("torso", J["hips"], (0, 0, 0.15))
    J["head"] = joint("head", J["torso"], (0, -0.12, 1.3))
    for s, x in (("l", -1.0), ("r", 1.0)):
        J["sh_" + s] = joint("sh", J["torso"], (x * 0.82, 0, 0.98))
        J["el_" + s] = joint("el", J["sh_" + s], (x * 0.18, 0, -0.68))
        J["hand_" + s] = joint("hand", J["el_" + s], (x * 0.03, 0, -0.62))
        J["hip_" + s] = joint("hip", J["hips"], (x * 0.36, 0, 0.0))
        J["knee_" + s] = joint("knee", J["hip_" + s], (x * 0.08, 0, -0.5))
        J["foot_" + s] = joint("foot", J["knee_" + s], (x * 0.02, 0, -0.45))


# ---------------------------------------------------------------- the gate guardian of the sunken temple
def build_schrein(J, E):
    skeleton(J)
    S, S2 = material("stone", 0.26, 3.6), material("stone2", 0.24, 3.6)
    Br, Te = material("bronze", 0.08, 5.0), material("teal", 0.1, 4.0)
    Co, Vo = material("coral", 0.1, 6.0), material("void")
    hips, torso, head = J["hips"], J["torso"], J["head"]
    # belt and loincloth
    rock(hips, (0, 0, 0.02), (0.92, 0.66, 0.34), S2, bevel=0.22, top=1.05)
    cone(hips, (0, 0, 0.16), 0.55, 0.55, 0.12, Br, seg=12)
    ball(hips, (0, -0.37, 0.16), (0.2, 0.1, 0.2), Br)
    for k, (x, ln) in enumerate(((-0.14, 0.78), (0.02, 0.9), (0.17, 0.66))):
        rock(hips, (x, -0.36, 0.1 - ln / 2), (0.19, 0.06, ln), Te, bevel=0.1, top=1.15, seed=k)
    # chest: a waist of dark stone, over it the great breastplate with the gate
    rock(torso, (0, 0, 0.28), (0.82, 0.6, 0.5), S2, bevel=0.25, top=1.2)
    rock(torso, (0, -0.02, 0.86), (1.3, 0.86, 0.86), S, bevel=0.3, top=1.08)
    for x in (-0.3, 0.3):                                   # the frame of the gate
        rock(torso, (x, -0.46, 0.74), (0.11, 0.1, 0.5), S, bevel=0.2)
    for i in range(7):                                      # its arch
        a = math.pi * i / 6.0
        rock(torso, (-0.3 * math.cos(a), -0.46, 0.96 + 0.27 * math.sin(a)), (0.13, 0.1, 0.13), S, rot=(0, math.degrees(a) - 90, 0), bevel=0.2, outline=0.016)
    rock(torso, (0, -0.44, 0.76), (0.48, 0.03, 0.54), Te, bevel=0.0, outline=0)
    for x in (-0.12, 0.0, 0.12):                            # the bars in the gate
        rock(torso, (x, -0.47, 0.76), (0.04, 0.03, 0.54), Vo, bevel=0.0, outline=0)
    rock(torso, (0, -0.47, 0.5), (0.74, 0.1, 0.11), Br, bevel=0.2)
    for pts in (((-0.62, -0.42, 1.2), (-0.44, -0.47, 1.05), (-0.5, -0.45, 0.9)), ((0.34, -0.46, 1.24), (0.44, -0.46, 1.08), (0.4, -0.47, 0.98), (0.48, -0.44, 0.82))):
        tube(torso, pts, 0.014, Vo, taper=0.3, outline=0)
    for x in (-0.54, 0.54):                                 # bronze bands and rivets
        rock(torso, (x, -0.4, 0.86), (0.1, 0.16, 0.8), Br, rot=(0, -x * 14, 0), bevel=0.2)
        for z in (0.6, 0.9, 1.14):
            ball(torso, (x * 0.98, -0.49, z), (0.07, 0.05, 0.07), Br, sub=2, outline=0.01)
    cone(torso, (0, 0, 1.3), 0.48, 0.36, 0.16, Br, seg=12)
    # the cloak on his back
    for k, (x, ln, tilt) in enumerate(((-0.38, 1.3, 4), (-0.12, 1.62, 1), (0.14, 1.48, -1), (0.4, 1.18, -4))):
        rock(torso, (x, 0.5 + 0.02 * k, 1.22 - ln / 2), (0.34, 0.07, ln), Te, rot=(7, tilt, 0), bevel=0.06, top=0.8, rough=0.015, seed=k + 5)
    ball(torso, (0, 0.34, 1.2), (0.95, 0.42, 0.34), Te, rough=0.02, seed=4)
    # head: a tall pointed helm, a dark visor, two eyes that light when he wakes
    ball(head, (0, 0, 0.14), (0.62, 0.62, 0.56), S, sub=3)
    cone(head, (0, 0, 0.42), 0.33, 0.17, 0.44, S, seg=10)
    ball(head, (0, 0, 0.62), (0.36, 0.36, 0.34), S, sub=2)
    cone(head, (0, 0, 0.24), 0.37, 0.34, 0.1, Br, seg=8)
    rock(head, (0, -0.27, 0.5), (0.09, 0.14, 0.5), Te, rot=(24, 0, 0), bevel=0.2)
    rock(head, (0, -0.29, 0.06), (0.4, 0.14, 0.24), Vo, bevel=0.4)
    for x in (-0.09, 0.09):
        E.append(ball(head, (x, -0.37, 0.09), (0.085, 0.05, 0.06), material("glow"), sub=2, outline=0))
    for s, x in (("l", -1.0), ("r", 1.0)):
        sh, el, hand = J["sh_" + s], J["el_" + s], J["hand_" + s]
        ball(sh, (x * 0.04, 0, 0.1), (0.72, 0.72, 0.6), S, seed=3)          # pauldron
        cone(sh, (x * 0.05, 0, -0.1), 0.37, 0.34, 0.09, Br, seg=12)
        rock(sh, (x * 0.09, 0, -0.34), (0.32, 0.34, 0.54), S2, rot=(0, -x * 15, 0), bevel=0.3)
        for k, pts in enumerate((((x * 0.02, 0.0, 0.34), (x * 0.1, -0.02, 0.56), (x * 0.06, -0.03, 0.74)),
                                 ((x * 0.09, -0.02, 0.53), (x * 0.24, -0.04, 0.6), (x * 0.3, -0.05, 0.72)),
                                 ((x * 0.2, 0.08, 0.3), (x * 0.38, 0.08, 0.42), (x * 0.4, 0.1, 0.56)))):
            tube(sh, pts, 0.045, Co, taper=0.55)
        rock(el, (0, 0, -0.26), (0.46, 0.5, 0.58), S, bevel=0.3, top=0.82)    # forearm, heavier at the wrist
        cone(el, (0, 0, -0.5), 0.29, 0.29, 0.11, Br, seg=10)
        ball(el, (0, 0, 0.02), (0.3, 0.3, 0.3), S2)
        rock(hand, (0, -0.02, -0.1), (0.4, 0.42, 0.3), S, bevel=0.35)
        for k in range(3):
            rock(hand, ((k - 1) * 0.13, -0.12, -0.27), (0.11, 0.18, 0.2), S2, rot=(18, 0, 0), bevel=0.3, outline=0.016)
        # legs
        rock(J["hip_" + s], (x * 0.04, 0, -0.24), (0.38, 0.42, 0.5), S2, rot=(0, -x * 8, 0), bevel=0.3)
        ball(J["knee_" + s], (0, -0.14, 0.02), (0.3, 0.26, 0.3), Br)
        rock(J["knee_" + s], (x * 0.01, 0, -0.24), (0.42, 0.46, 0.48), S, bevel=0.3, top=0.85)
        cone(J["knee_" + s], (x * 0.01, 0, -0.34), 0.27, 0.27, 0.08, Te, seg=10)
        rock(J["foot_" + s], (x * 0.01, -0.1, -0.02), (0.46, 0.62, 0.22), S, bevel=0.35)
        for k in range(3):
            ball(J["foot_" + s], ((k - 1) * 0.14, -0.42, -0.04), (0.15, 0.2, 0.15), S2, sub=2, outline=0.016)
    # the stone bolt in his left hand (the screen's right): a long block with two bronze clamps
    bolt = joint("bolt", J["hand_r"], (0.14, -0.06, -0.14))
    rock(bolt, (0, 0, 0), (0.44, 0.4, 0.98), S, bevel=0.12, seed=9)
    rock(bolt, (0, -0.205, 0), (0.2, 0.03, 0.74), Te, bevel=0.0, outline=0)
    for z in (-0.3, 0.3):
        rock(bolt, (0, 0, z), (0.52, 0.48, 0.13), Br, bevel=0.2)


# ---------------------------------------------------------------- the root guardian of the forest
def build_wald(J, E):
    skeleton(J)
    rnd = random.Random(7)
    Rk, R1, R2 = material("rock", 0.16, 4.0), material("root", 0.12, 9.0), material("root2", 0.12, 9.0)
    Mo, Le, Am = material("moss", 0.2, 8.0), material("leaf", 0.15, 7.0), material("amber")

    def braid(parent, a, b, r, turns, n, rad=0.055, phase=0.0):
        """n roots winding round the limb from a to b."""
        a, b = Vector(a), Vector(b)
        d = b - a
        u = d.orthogonal().normalized()
        v = d.normalized().cross(u)
        for k in range(n):
            pts = []
            for i in range(8):
                t = i / 7.0
                ang = phase + k * math.tau / n + (turns * 0.45 if k % 3 else -turns * 0.55) * math.tau * t + rnd.uniform(-0.35, 0.35)
                rr = r * (1.0 + 0.3 * rnd.uniform(-1, 1))
                pts.append(a + d * t + (u * math.cos(ang) + v * math.sin(ang)) * rr)
            tube(parent, pts, rad * rnd.uniform(0.6, 1.55), R1 if k % 2 == 0 else R2, taper=0.55, outline=0.016)

    def leaves(parent, loc, spread, n, mat, size=0.17):
        for i in range(n):
            p = Vector(loc) + Vector((rnd.uniform(-1, 1) * spread[0], rnd.uniform(-1, 1) * spread[1], rnd.uniform(-1, 1) * spread[2]))
            ball(parent, p, (size, size * 0.62, size * 0.3), mat, rot=(rnd.uniform(-35, 35), rnd.uniform(-35, 35), rnd.uniform(0, 360)),
                 sub=1, outline=0.012, smooth=False)

    hips, torso, head = J["hips"], J["torso"], J["head"]
    ball(hips, (0, 0, 0.04), (0.86, 0.66, 0.52), Rk, rough=0.035, seed=2, smooth=False)
    braid(hips, (-0.36, 0, 0.1), (0.36, 0, 0.1), 0.34, 1.0, 4)
    ball(torso, (0, 0, 0.28), (0.74, 0.62, 0.62), Rk, rough=0.035, seed=3, smooth=False)
    ball(torso, (0, 0, 0.86), (1.34, 0.9, 0.98), Rk, rough=0.05, seed=4, smooth=False)
    braid(torso, (0, 0.02, -0.04), (0, 0, 1.34), 0.5, 0.9, 7, rad=0.07)
    braid(torso, (-0.66, 0, 0.92), (0.66, 0, 1.0), 0.44, 0.8, 4, rad=0.06, phase=0.6)
    # the eye of amber in the breast, held by a ring of root
    E.append(ball(torso, (0, -0.55, 0.82), (0.26, 0.14, 0.28), Am, sub=3, outline=0))
    rock(torso, (0, -0.625, 0.82), (0.045, 0.02, 0.2), material("void"), bevel=0.3, outline=0)
    ring = [(0.19 * math.cos(a * math.tau / 10), -0.55, 0.82 + 0.2 * math.sin(a * math.tau / 10)) for a in range(11)]
    tube(torso, ring, 0.06, R1, taper=0.9)
    for x in (-1, 1):
        tube(torso, [(x * 0.2, -0.52, 0.82), (x * 0.4, -0.52, 0.62), (x * 0.3, -0.46, 0.3), (x * 0.45, -0.3, 0.05)], 0.07, R2, taper=0.5)
    leaves(torso, (0, 0.34, 1.18), (0.66, 0.2, 0.22), 46, Mo)
    leaves(torso, (0, 0.44, 0.74), (0.55, 0.14, 0.3), 30, Mo)
    # head: a knot of roots, a broken branch like antlers on one side, autumn leaves at its tips
    ball(head, (0, 0, 0.12), (0.62, 0.62, 0.52), Rk, rough=0.03, seed=8, smooth=False)
    braid(head, (-0.3, 0, 0.14), (0.3, 0, 0.18), 0.28, 1.2, 5, rad=0.055)
    tube(head, [(0, -0.3, 0.34), (0.06, -0.4, 0.04), (-0.02, -0.52, -0.3), (0.1, -0.58, -0.62)], 0.09, R1, taper=0.35)
    tube(head, [(0.14, 0.02, 0.3), (0.34, 0.02, 0.62), (0.42, 0.0, 0.98), (0.34, 0.0, 1.2)], 0.11, R1, taper=0.35)
    tube(head, [(0.34, 0.02, 0.62), (0.6, 0.0, 0.76), (0.78, -0.02, 1.0)], 0.07, R2, taper=0.35)
    tube(head, [(-0.16, 0.04, 0.3), (-0.34, 0.04, 0.5), (-0.5, 0.02, 0.56)], 0.07, R2, taper=0.4)
    leaves(head, (0.78, -0.02, 1.02), (0.14, 0.1, 0.1), 11, Le, 0.14)
    leaves(head, (-0.52, 0.02, 0.6), (0.12, 0.1, 0.08), 7, Le, 0.13)
    E.append(ball(head, (-0.1, -0.31, 0.12), (0.09, 0.05, 0.05), Am, sub=2, outline=0))
    for s, x in (("l", -1.0), ("r", 1.0)):
        sh, el, hand = J["sh_" + s], J["el_" + s], J["hand_" + s]
        big = 1.18 if s == "r" else 1.0                                      # one arm heavier than the other
        ball(sh, (x * 0.04, 0, 0.06), (0.62 * big, 0.62, 0.56), Rk, rough=0.04, seed=11, smooth=False)
        braid(sh, (x * -0.18, 0, 0.2), (x * 0.2, 0, -0.04), 0.3 * big, 0.9, 4)
        leaves(sh, (x * 0.1, 0.02, 0.32), (0.26, 0.24, 0.08), 20, Mo)
        leaves(sh, (x * 0.2, 0.05, 0.36), (0.18, 0.2, 0.08), 8, Le, 0.15)
        braid(sh, (0, 0, 0), (x * 0.18, 0, -0.68), 0.14 * big, 1.3, 4, rad=0.085)
        ball(el, (0, 0, -0.34), (0.46 * big, 0.46 * big, 0.56), Rk, rough=0.035, seed=12, smooth=False)
        braid(el, (0, 0, 0.04), (x * 0.03, 0, -0.68), 0.23 * big, 1.1, 5, rad=0.07 * big, phase=1.0)
        ball(hand, (0, -0.02, -0.1), (0.38 * big, 0.4 * big, 0.32), Rk, rough=0.03, seed=13, smooth=False)
        for k in range(4):
            fx = (k - 1.5) * 0.11 * big
            tube(hand, [(fx, -0.02, -0.06), (fx * 1.5, -0.22, -0.2), (fx * 1.6, -0.3, -0.42 * big), (fx * 1.3, -0.24, -0.54 * big)],
                 0.066 * big, R1 if k % 2 == 0 else R2, taper=0.3)
        braid(J["hip_" + s], (0, 0, 0.06), (x * 0.08, 0, -0.52), 0.21, 1.0, 5, rad=0.08)
        ball(J["knee_" + s], (x * 0.01, 0, -0.2), (0.4, 0.44, 0.52), Rk, rough=0.03, seed=14, smooth=False)
        braid(J["knee_" + s], (0, 0, 0.02), (x * 0.02, 0, -0.45), 0.21, 0.9, 5, rad=0.065)
        ball(J["foot_" + s], (x * 0.01, -0.08, 0.0), (0.5, 0.56, 0.26), Rk, rough=0.025, seed=15, smooth=False)
        for k in range(3):
            tx = (k - 1) * 0.15
            tube(J["foot_" + s], [(tx * 0.5, -0.05, 0.08), (tx, -0.32, 0.0), (tx * 1.35, -0.52, -0.06)], 0.075, R1, taper=0.35)


# ---------------------------------------------------------------- poses
def ease(t):
    return t * t * (3.0 - 2.0 * t)


def mix(a, b, t):
    return {k: tuple(a.get(k, (0, 0, 0))[i] + (b.get(k, (0, 0, 0))[i] - a.get(k, (0, 0, 0))[i]) * t for i in range(3)) for k in set(a) | set(b)}


# A pose: joint -> (rotation x, y, z in degrees); "drop" -> (0, 0, height of the hips below standing).
# x turns forward (-) and back (+) a hanging limb; y spreads it to the side.
STAND = {"torso": (-4, 0, 0), "sh_l": (0, 6, 0), "sh_r": (0, -6, 0), "el_l": (-14, 0, 0), "el_r": (-14, 0, 0)}
REST = {"drop": (0, 0, 0.34), "torso": (22, 0, 0), "head": (30, 0, 0), "sh_l": (-30, 10, 0), "sh_r": (-30, -10, 0),
        "el_l": (-30, 0, 0), "el_r": (-30, 0, 0), "hip_l": (-48, 8, 0), "hip_r": (-48, -8, 0), "knee_l": (84, 0, 0), "knee_r": (84, 0, 0),
        "foot_l": (-36, 0, 0), "foot_r": (-36, 0, 0)}
# his blow: the arm with the bolt (right joint) goes up and back, then comes down across him
WIND = {"torso": (-10, 8, -16), "head": (6, 0, 10), "sh_r": (20, -138, 0), "el_r": (-38, 0, 0), "sh_l": (-42, 22, 0),
        "el_l": (-40, 0, 0), "hip_l": (-24, 6, 0), "knee_l": (30, 0, 0), "hip_r": (16, -8, 0), "knee_r": (14, 0, 0), "drop": (0, 0, 0.1)}
SLAM = {"torso": (34, -6, 26), "head": (-14, 0, -12), "sh_r": (-52, -8, 30), "el_r": (-8, 0, 0), "sh_l": (26, 26, 0),
        "el_l": (-22, 0, 0), "hip_l": (-36, 6, 0), "knee_l": (44, 0, 0), "hip_r": (22, -8, 0), "knee_r": (16, 0, 0), "drop": (0, 0, 0.22)}


def pose(action, k):
    n = FRAMES[action]
    if action == "idle":
        p = dict(REST)
        p["torso"] = (22 + 1.8 * math.sin(k / n * math.tau), 0, 0)
        return p
    if action == "awaken":
        return mix(REST, STAND, ease(k / (n - 1)))
    if action == "walk":
        a = k / n * math.tau
        s, c = math.sin(a), math.cos(a)
        return {"drop": (0, 0, 0.09 * abs(c)), "torso": (4, 4 * s, 7 * s), "head": (-2, 0, -5 * s),
                "hip_l": (30 * s, 3, 0), "hip_r": (-30 * s, -3, 0), "knee_l": (44 * max(0, -c), 0, 0), "knee_r": (44 * max(0, c), 0, 0),
                "foot_l": (-20 * max(0, -c), 0, 0), "foot_r": (-20 * max(0, c), 0, 0),
                "sh_l": (-26 * s, 10, 0), "sh_r": (26 * s, -10, 0), "el_l": (-22 - 10 * s, 0, 0), "el_r": (-22 + 10 * s, 0, 0)}
    if action == "attack":                 # stand, three pictures of winding up, the blow, two of holding, back
        keys = [mix(STAND, WIND, 0.3), mix(STAND, WIND, 0.75), WIND, mix(WIND, STAND, -0.06), SLAM, mix(SLAM, STAND, -0.05),
                mix(SLAM, STAND, 0.3), mix(SLAM, STAND, 0.8)]
        return keys[k]
    if action == "hurt":
        f = (0.55, 1.0, 0.45)[k]
        return mix(STAND, {"torso": (-22, 0, 8), "head": (-22, 0, 0), "sh_l": (20, 26, 0), "sh_r": (20, -26, 0), "drop": (0, 0, 0.06)}, f)
    t = k / (n - 1)                       # death: to his knees, then the whole of him forward onto the ground
    knees = {"drop": (0, 0, 0.56), "torso": (16, 0, 0), "head": (30, 0, 0), "sh_l": (-12, 30, 0), "sh_r": (-12, -30, 0),
             "hip_l": (-20, 14, 0), "hip_r": (-20, -14, 0), "knee_l": (104, 0, 0), "knee_r": (104, 0, 0)}
    down = dict(knees)
    down.update({"drop": (0, 0, 0.82), "torso": (74, 0, 0), "head": (20, 0, 24), "sh_l": (-52, 62, 0), "sh_r": (-58, -58, 0),
                 "el_l": (-20, 0, 0), "el_r": (-10, 0, 0)})
    return mix(STAND, knees, ease(min(1.0, t * 2.0))) if t < 0.5 else mix(knees, down, ease((t - 0.5) * 2.0))


BASE = {}


def apply(J, p):
    for name, ob in J.items():
        if name == "root":
            continue
        r = p.get(name, (0, 0, 0))
        ob.rotation_euler = tuple(math.radians(a) for a in r)
    d = p.get("drop", (0, 0, 0))[2]
    J["hips"].location = Vector(BASE["hips"]) - Vector((0, 0, d))


# ---------------------------------------------------------------- scene and render
def scene_setup(cell=None, foot=None):
    cw, ch = cell or (CELL, CELL)
    foot = FOOT if foot is None else foot
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_EEVEE"
    sc.render.resolution_x, sc.render.resolution_y = cw, ch
    sc.render.film_transparent = True
    sc.render.filter_size = 0.01
    sc.eevee.taa_render_samples = 1
    sc.view_settings.view_transform = "Standard"
    sc.render.image_settings.file_format = "PNG"
    sc.render.image_settings.color_mode = "RGBA"
    cam = bpy.data.cameras.new("cam")
    cam.type = "ORTHO"
    cam.ortho_scale = max(cw, ch) / PPU
    ob = bpy.data.objects.new("cam", cam)
    sc.collection.objects.link(ob)
    # the world origin (between the feet) lands on the foot pixel of the cell
    up = Vector((0, math.sin(ELEV), math.cos(ELEV)))
    fwd = Vector((0, math.cos(ELEV), -math.sin(ELEV)))
    centre = up * ((foot - ch / 2) / PPU)
    ob.location = centre - fwd * 20.0
    ob.rotation_euler = (math.radians(90) - ELEV, 0, 0)
    sc.camera = ob


def arguments():
    argv = sys.argv[sys.argv.index("--") + 1:]
    return Path(argv[0]), {argv[i][2:]: argv[i + 1] for i in range(1, len(argv) - 1, 2)}


def render(out, opt, kind, build, pose_of, frames, cell, foot, only_down=(), dark=None):
    """Every picture of a jointed model: build(J, E) makes it, pose_of(J, action, k) sets one picture, dark(action, k, n)
    says when the things in E are out."""
    scene_setup(cell, foot)
    J, eyes = {}, []
    build(J, eyes)
    (out / kind).mkdir(parents=True, exist_ok=True)
    for action, n in frames.items():
        if "only" in opt and action not in opt["only"].split(","):
            continue
        for d, ang in DIRS.items():
            if action in only_down and d != "down":
                continue
            if "dirs" in opt and d not in opt["dirs"].split(","):
                continue
            J["root"].rotation_euler = (0, 0, math.radians(ang))
            for k in range(n):
                if "frames" in opt and str(k) not in opt["frames"].split(","):
                    continue
                pose_of(J, action, k)
                for e in eyes:
                    e.hide_render = bool(dark and dark(action, k, n))
                bpy.context.scene.render.filepath = str(out / kind / f"{action}_{d}_{k}.png")
                bpy.ops.render.render(write_still=True)


def main():
    out, opt = arguments()

    def pose_of(J, action, k):
        if "hips" not in BASE:
            BASE["hips"] = tuple(J["hips"].location)
        apply(J, pose(action, k))

    def dark(action, k, n):                # his eyes are dark while he rests
        return action == "idle" or (action == "awaken" and k < n - 3) or (action == "death" and k > n - 3)

    for kind in opt.get("kind", "schrein,wald").split(","):
        BASE.clear()
        render(out, opt, kind, {"schrein": build_schrein, "wald": build_wald}[kind], pose_of, FRAMES, (CELL, CELL), FOOT,
               ONLY_DOWN, dark)


if __name__ == "__main__":
    main()
