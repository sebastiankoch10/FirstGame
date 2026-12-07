"""The hydra of the sunken temple (user 07.12.2026: "ohne Codex, mach alles selbst"; docs/Design/Boss-Design.md E4).

The figure is pixel art from an own Blender model: the model is built by this script, rendered with banded (toon)
light from the view of the game at four times the size, then reduced to pixels (majority of each 4 x 4 block), one
shared palette, a dark outline and no single specks. Necks extend like the dragon's (springs along a curve), but
the game draws each one as a lit tube straight into the pixel layer, with the bands, colours and outline of the sprites.

  python tests/tools/bosses/build_hydra.py            # render (Blender), pixel, import (then "Neu laden" in GameMaker)
  python tests/tools/bosses/build_hydra.py render     # only the Blender renders (to the work folder)
  python tests/tools/bosses/build_hydra.py pixel      # renders -> pixel sheets in the ArtPack (art_paths.HYDRA)
  python tests/tools/bosses/build_hydra.py import     # pixel sheets -> sprites and scripts/hydra_data
  python tests/tools/bosses/build_hydra.py --check    # pixel sheets and project agree

Parts (1 art pixel = 1 world pixel, ART_PX pixels per metre like the figures):
  spr_hydra_body_idle (4), spr_hydra_body_dive (6), spr_hydra_body_death (6)  back above the water, origin = the
      point of the body on the water surface
  necks: no sprites; the game draws each neck as a tube in the pixel layer (scripts/hydra, shader sh_hydra_neck) with
      the colour ramps, light and ink of hydra_parts_data() (bands x albedo, mapped to the shared palette)
  spr_hydra_head_closed|open, spr_hydra_glow_closed|open   head in 32 directions (frame = direction / 11.25, 0 = east,
      8 = north); the glow (eyes, throat) is white and tinted with the element of the head in the game
"""
from __future__ import annotations

import json
import math
import os
import subprocess
import sys
from pathlib import Path

ART_PX = 50          # art pixels per metre (a figure of 1.67 m is about 90 px)
SS = 4               # supersampling of the renders
CAM_DOWN = 35.0      # the camera looks this far below the horizon (3/4 view like the figures)
HEAD_STEPS = 32      # like the dragon (Boss-Design E4): the head turns in 11.25 degree steps
# toon light: the lit luminance (white diffuse under the suns) picks one of five bands; every material has its own
# five designed colours (dark -> light, with a hue shift: violet shadows, warm lights), the seams of the plates a
# darker set. The neck shader in the game uses the same numbers (written into hydra_parts_data), so neck and sprites match.
BAND_EDGES = [0.10, 0.30, 0.55, 0.85]
SUNS = [((48, 0, -38), 1.0, (1.0, 0.96, 0.9)), ((-50, 0, -35), 0.45, (0.55, 0.8, 1.0))]   # key upper left front, rim behind right
AMBIENT = 0.6 * 0.06
RAMPS = {
    'scale':      ['#161a2e', '#1f3446', '#285456', '#3a7866', '#5fa07c'],
    'scale_seam': ['#0f1222', '#161f30', '#1c3640', '#26524c', '#3b7560'],
    'belly':      ['#263235', '#46564f', '#75806a', '#a8a888', '#d2cca2'],
    'belly_seam': ['#1c2528', '#344038', '#56604f', '#7e826a', '#a4a282'],
    'bone':       ['#2e2830', '#5c5050', '#958672', '#c9bc9a', '#eee6c8'],
    'tooth':      ['#4a4446', '#807868', '#b8ae94', '#e2dabc', '#fbf6e2'],
    'throat':     ['#160810', '#2c0e1a', '#481626', '#661f30', '#88303e'],
    'barnacle':   ['#232a2a', '#38413c', '#525c4c', '#737c62', '#959b7c'],
}
EYE = '#fff1b0'
INK = '#0a0c18'      # outline of sprites and necks
# Pure green IDs separate all scaly surfaces from the horns, teeth and glow
# in the optional art-only A-head render. The shared import keeps RAMPS.
HEAD_A_SKIN = ('#001800', '#003000', '#006400', '#009800', '#00d000')
HEAD_A_SEAM = ('#000c00', '#002300', '#004b00', '#007e00', '#00b400')


def hex_rgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))


try:
    import bpy  # noqa: F401
    IN_BLENDER = True
except ImportError:
    IN_BLENDER = False


# ------------------------------------------------------------------------------------------------ Blender side
def blender_main(out_dir, form_a=False):
    import bpy
    from mathutils import Vector, Matrix, Euler
    from bpy_extras.object_utils import world_to_camera_view

    out = Path(out_dir)
    out.mkdir(parents=True, exist_ok=True)
    sc = bpy.context.scene
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    sc.render.engine = 'BLENDER_EEVEE'
    sc.render.film_transparent = True
    sc.render.image_settings.file_format = 'PNG'
    sc.render.image_settings.color_mode = 'RGBA'
    sc.view_settings.view_transform = 'Standard'
    try:
        sc.eevee.taa_render_samples = 1
    except Exception:
        pass
    try:
        sc.render.filter_size = 0.0
    except Exception:
        pass
    world = bpy.data.worlds.new('w')
    sc.world = world
    world.use_nodes = True
    world.node_tree.nodes['Background'].inputs[0].default_value = (AMBIENT, AMBIENT, AMBIENT, 1)
    world.node_tree.nodes['Background'].inputs[1].default_value = 1.0

    # ---- light: moon key from the upper left front, cool rim from behind right
    def sun(name, rot, energy, col):
        l = bpy.data.lights.new(name, 'SUN')
        l.energy = energy * math.pi   # a white diffuse surface facing a sun of strength E shows E / pi: lum = strength x cos
        l.color = col
        o = bpy.data.objects.new(name, l)
        sc.collection.objects.link(o)
        o.rotation_euler = Euler([math.radians(a) for a in rot])
        return o
    for k, (rot, energy, col) in enumerate(SUNS):
        sun('sun%d' % k, rot, energy, col)

    # ---- camera: orthographic, looking north and CAM_DOWN below the horizon
    cam_data = bpy.data.cameras.new('cam')
    cam_data.type = 'ORTHO'
    cam = bpy.data.objects.new('cam', cam_data)
    sc.collection.objects.link(cam)
    sc.camera = cam
    cam.rotation_euler = Euler((math.radians(90 - CAM_DOWN), 0, 0))
    view = Vector((0, math.cos(math.radians(CAM_DOWN)), -math.sin(math.radians(CAM_DOWN))))

    def frame(center, size_m):
        """Square render of size_m metres round a world point."""
        cam_data.ortho_scale = size_m
        cam.location = Vector(center) - view * 40
        px = int(round(size_m * ART_PX)) * SS
        sc.render.resolution_x = px
        sc.render.resolution_y = px
        sc.render.resolution_percentage = 100
        bpy.context.view_layer.update()

    def pixel_of(p):
        """World point -> pixel of the final (reduced) image, origin top left."""
        bpy.context.view_layer.update()
        v = world_to_camera_view(sc, cam, Vector(p))
        n = sc.render.resolution_x / SS
        return [round(v.x * n, 2), round((1 - v.y) * n, 2)]

    def render(name):
        sc.render.filepath = str(out / (name + '.png'))
        bpy.ops.render.render(write_still=True)

    # ---- banded materials: lit white diffuse -> luminance -> one of five designed colours (plates: a darker set)
    def lin(h):
        c = [v / 255.0 for v in hex_rgb(h)]
        return tuple(v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4 for v in c)

    def band_ramp(N, colours):
        r = N.new('ShaderNodeValToRGB')
        r.color_ramp.interpolation = 'CONSTANT'
        el = r.color_ramp.elements
        el[0].position, el[1].position = 0.0, BAND_EDGES[0]
        el[0].color = (*lin(colours[0]), 1)
        el[1].color = (*lin(colours[1]), 1)
        for pos, h in zip(BAND_EDGES[1:], colours[2:]):
            e = el.new(pos)
            e.color = (*lin(h), 1)
        return r

    ramps = RAMPS if not form_a else {**RAMPS, 'scale': HEAD_A_SKIN, 'scale_seam': HEAD_A_SEAM}

    def toon(name, ramp=None, seam=None, cell=0.0, bump=0.0, emit=None):
        m = bpy.data.materials.new(name)
        m.use_nodes = True
        nt = m.node_tree
        N, L = nt.nodes, nt.links
        for n in list(N):
            N.remove(n)
        outn = N.new('ShaderNodeOutputMaterial')
        e = N.new('ShaderNodeEmission')
        e.inputs[1].default_value = 1.0
        L.new(e.outputs[0], outn.inputs[0])
        if emit is not None:
            e.inputs[0].default_value = (*lin(emit), 1)
            return m
        tc = N.new('ShaderNodeTexCoord')
        diff = N.new('ShaderNodeBsdfDiffuse')
        diff.inputs[0].default_value = (1, 1, 1, 1)
        s2r = N.new('ShaderNodeShaderToRGB')
        L.new(diff.outputs[0], s2r.inputs[0])
        base = band_ramp(N, ramps[ramp])
        L.new(s2r.outputs[0], base.inputs[0])
        col = base.outputs[0]
        if cell > 0:
            if bump > 0:
                f1 = N.new('ShaderNodeTexVoronoi')
                f1.inputs['Scale'].default_value = cell
                L.new(tc.outputs['Object'], f1.inputs['Vector'])
                bmp = N.new('ShaderNodeBump')
                bmp.invert = True
                bmp.inputs['Strength'].default_value = bump
                bmp.inputs['Distance'].default_value = 0.6
                L.new(f1.outputs['Distance'], bmp.inputs['Height'])
                L.new(bmp.outputs['Normal'], diff.inputs['Normal'])
            if seam:
                vor = N.new('ShaderNodeTexVoronoi')
                vor.feature = 'DISTANCE_TO_EDGE'
                vor.inputs['Scale'].default_value = cell
                L.new(tc.outputs['Object'], vor.inputs['Vector'])
                cut = N.new('ShaderNodeMath')
                cut.operation = 'LESS_THAN'
                cut.inputs[1].default_value = 0.045
                L.new(vor.outputs['Distance'], cut.inputs[0])
                dark = band_ramp(N, ramps[seam])
                L.new(s2r.outputs[0], dark.inputs[0])
                mix = N.new('ShaderNodeMix')
                mix.data_type = 'RGBA'
                L.new(cut.outputs[0], mix.inputs[0])
                L.new(col, mix.inputs[6])
                L.new(dark.outputs[0], mix.inputs[7])
                col = mix.outputs[2]
        L.new(col, e.inputs[0])
        return m

    M = {
        'scale': toon('scale', 'scale', 'scale_seam', cell=4.6, bump=0.45),     # plates on back, coils and neck stub
        'scale_fine': toon('scale_fine', 'scale', 'scale_seam', cell=5.5, bump=0.25),
        'belly': toon('belly', 'belly', 'belly_seam', cell=7, bump=0.15),
        'bone': toon('bone', 'bone'),
        'tooth': toon('tooth', 'tooth'),
        'throat': toon('throat', 'throat'),
        'barnacle': toon('barnacle', 'barnacle', cell=14, bump=0.4),
        'eye': toon('eye', emit=EYE),
    }
    holdout = bpy.data.materials.new('holdout')
    holdout.use_nodes = True
    hn = holdout.node_tree
    for n in list(hn.nodes):
        hn.nodes.remove(n)
    ho = hn.nodes.new('ShaderNodeHoldout')
    hn.links.new(ho.outputs[0], hn.nodes.new('ShaderNodeOutputMaterial').inputs[0])
    white = toon('white', emit='#ffffff')

    def link(o, coll=None):
        (coll or sc.collection).objects.link(o)
        return o

    def chain(name, pts, radii, mat, subdiv=2, parent=None, scale=(1, 1, 1)):
        """A skin-modifier tube through the points with a radius per point."""
        me = bpy.data.meshes.new(name)
        me.from_pydata([tuple(p) for p in pts], [(i, i + 1) for i in range(len(pts) - 1)], [])
        o = link(bpy.data.objects.new(name, me))
        mod = o.modifiers.new('skin', 'SKIN')
        sv = me.skin_vertices[0].data
        for i, r in enumerate(radii):
            sv[i].radius = (r, r) if not isinstance(r, (tuple, list)) else tuple(r)
        sv[0].use_root = True
        o.modifiers.new('sub', 'SUBSURF').levels = subdiv
        o.data.materials.append(mat)
        o.scale = scale
        if parent:
            o.parent = parent
        return o

    def ball(name, loc, r, mat, parent=None, scale=(1, 1, 1)):
        bpy.ops.mesh.primitive_uv_sphere_add(radius=r, location=loc, segments=24, ring_count=16)
        o = bpy.context.active_object
        o.name = name
        o.scale = scale
        o.data.materials.append(mat)
        bpy.ops.object.shade_smooth()
        if parent:
            o.parent = parent
        return o

    def cone(name, base, tip, r, mat, parent=None):
        """A spike from base to tip (a skin chain that ends sharp)."""
        mid = [(base[i] * 0.45 + tip[i] * 0.55) for i in range(3)]
        return chain(name, [base, mid, tip], [r, r * 0.55, 0.004], mat, subdiv=1, parent=parent)

    def fin(name, base, tip, r, mat, parent=None, thin=0.38):
        """A flat spike from base to tip, thin across the body (y), wide along it."""
        rel = [tip[i] - base[i] for i in range(3)]
        o = cone(name, (0, 0, 0), rel, r, mat)
        o.location = base
        o.scale = (1, thin, 1)
        if parent:
            o.parent = parent
        return o

    def clear_except(keep):
        for o in list(bpy.data.objects):
            if o.type in ('MESH', 'EMPTY') and o not in keep:
                bpy.data.objects.remove(o, do_unlink=True)

    data = {'art_px': ART_PX, 'cam_down': CAM_DOWN}

    # ================================================================ head (points east = +X, pivot = neck joint)
    def build_head(open_mouth):
        root = link(bpy.data.objects.new('head_root', None))
        parts = [root]
        skull_radii = [0.25, 0.29, 0.25, 0.19, 0.155, 0.115]
        jaw_radii = [0.17, 0.15, 0.11, 0.07]
        if form_a:
            skull_radii = [0.25, 0.31, 0.29, 0.235, 0.185, 0.133]
            jaw_radii = [0.20, 0.18, 0.145, 0.09]
        sk = chain('skull', [(-0.42, 0, 0.02), (-0.18, 0, 0.10), (0.10, 0, 0.10), (0.38, 0, 0.04), (0.62, 0, -0.01), (0.84, 0, -0.04)],
                   skull_radii, M['scale_fine'], parent=root, scale=(1, 1.3, 0.8))
        parts.append(sk)
        jaw_root = link(bpy.data.objects.new('jaw_root', None))
        jaw_root.parent = root
        jaw_root.location = (-0.22, 0, -0.08)
        parts.append(jaw_root)
        jaw = chain('jaw', [(0, 0, -0.02), (0.35, 0, -0.08), (0.66, 0, -0.08), (0.92, 0, -0.05)],
                    jaw_radii, M['scale_fine'], parent=jaw_root, scale=(1, 1.1, 0.62))
        parts.append(jaw)
        if open_mouth:
            jaw_root.rotation_euler = (0, math.radians(34), 0)
        # throat between the jaws (glows in the colour of the element)
        thr = ball('throat', (0.30, 0, -0.13), 0.15, M['throat'], parent=root, scale=(2.3, 0.85, 0.55))
        parts.append(thr)
        for side in (-1, 1):
            # upper teeth along the jaw line, lower teeth ride with the jaw
            for k in range(5):
                x = 0.22 + k * 0.13
                parts.append(cone('tu%d%d' % (side, k), (x, side * (0.10 - k * 0.008), -0.07), (x + 0.02, side * (0.10 - k * 0.008), -0.17 + k * 0.006), 0.03, M['tooth'], parent=root))
                parts.append(cone('tl%d%d' % (side, k), (0.26 + k * 0.13, side * (0.085 - k * 0.008), -0.02), (0.27 + k * 0.13, side * (0.085 - k * 0.008), 0.07), 0.026, M['tooth'], parent=jaw_root))
            eye_y = 0.259 if form_a else 0.20
            brow_offset = 0.048 if form_a else 0
            parts.append(ball('eye%d' % side, (0.20, side * eye_y, 0.12), 0.068, M['eye'], parent=root))
            parts.append(chain('brow%d' % side, [(0.02, side * (0.15 + brow_offset), 0.17), (0.22, side * (0.18 + brow_offset), 0.18), (0.38, side * (0.13 + brow_offset), 0.12)], [0.07, 0.06, 0.025], M['scale_fine'], subdiv=1, parent=root))
            parts.append(ball('nostril%d' % side, (0.80, side * 0.075, 0.05), 0.03, M['throat'], parent=root))
            parts.append(chain('horn%d' % side, [(-0.14, side * 0.15, 0.20), (-0.42, side * 0.27, 0.36), (-0.70, side * 0.31, 0.40), (-0.90, side * 0.27, 0.31)],
                               [0.075, 0.055, 0.032, 0.008], M['bone'], parent=root))
            for k, (dy, dz) in enumerate(((0.36, 0.10), (0.44, -0.04), (0.38, -0.18))):
                parts.append(cone('cheek%d%d' % (side, k), (-0.24, side * 0.20, -0.02 + dz * 0.2), (-0.60, side * dy, dz), 0.045, M['bone'], parent=root))
        for k in range(3):
            x = -0.30 + k * 0.16
            parts.append(cone('crest%d' % k, (x, 0, 0.27 - k * 0.01), (x - 0.13, 0, 0.42 - k * 0.04), 0.04, M['bone'], parent=root))
        neck = chain('neckstub', [(-0.38, 0, 0.0), (-0.58, 0, -0.10), (-0.66, 0, -0.14)], [0.23, 0.24, 0.24], M['scale'], parent=root)
        parts.append(neck)
        return root, parts

    PIVOT = Vector((-0.64, 0, -0.13))      # where the neck meets the head (head origin)
    MOUTH_CLOSED = Vector((0.80, 0, -0.08))
    MOUTH_OPEN = Vector((0.55, 0, -0.30))
    HEAD_PITCH = 6.0
    HEAD_SIZE = 1.45
    data['head'] = {}
    data['neck_radius_px'] = round(0.24 * HEAD_SIZE * ART_PX, 1)   # the neck stub of the head, where the tube joins
    for open_mouth in (False, True):
        tag = 'open' if open_mouth else 'closed'
        clear_except([cam])
        root, parts = build_head(open_mouth)
        pitch = Matrix.Rotation(math.radians(-HEAD_PITCH), 4, 'Y')   # snout down
        frames = []
        for i in range(HEAD_STEPS):
            yaw = math.radians(i * 360 / HEAD_STEPS)
            rot = Matrix.Rotation(yaw, 4, 'Z') @ pitch @ Matrix.Scale(HEAD_SIZE, 4)
            # the pivot stays at the world origin: root = R * S * (x - pivot)
            root.matrix_world = rot @ Matrix.Translation(-PIVOT)
            frame((0, 0, 0.2), 5.0)
            p0 = pixel_of((0, 0, 0))
            m = rot @ ((MOUTH_OPEN if open_mouth else MOUTH_CLOSED) - PIVOT)
            frames.append({'origin': p0, 'mouth': pixel_of(m), 'mouth3d': [round(m.x, 3), round(m.y, 3), round(m.z, 3)]})
            render('head_%s_%02d' % (tag, i))
            # glow: eyes and throat white, all else holds out (hidden behind the head stays hidden)
            saved = {}
            for o in parts:
                if o.type == 'MESH':
                    saved[o] = list(o.data.materials)
                    o.data.materials.clear()
                    o.data.materials.append(white if o.name.startswith(('eye', 'throat')) else holdout)
            render('glow_%s_%02d' % (tag, i))
            for o, mats in saved.items():
                o.data.materials.clear()
                for mt in mats:
                    o.data.materials.append(mt)
        data['head'][tag] = frames

    if form_a:
        (out / 'renders.json').write_text(json.dumps(data, indent=1), encoding='utf-8')
        print('HYDRA A HEAD RENDERS DONE', out)
        return

    # ================================================================ body: back, spines and a tail coil above the water
    clear_except([cam])
    body_root = link(bpy.data.objects.new('body_root', None))
    hump = chain('hump', [(-2.6, 0.5, -0.9), (-1.4, 0.3, 0.15), (0.0, 0.25, 0.45), (1.4, 0.3, 0.15), (2.6, 0.5, -0.9)],
                 [0.8, 1.25, 1.4, 1.25, 0.8], M['scale'], parent=body_root, scale=(1, 0.9, 0.8))
    chest = chain('chest', [(-1.6, -0.55, -0.7), (0.0, -0.8, -0.3), (1.6, -0.55, -0.7)], [0.75, 1.0, 0.75], M['scale'], parent=body_root)
    for k in range(7):
        t = (k - 3) / 3.0
        x = t * 2.0
        z = 1.48 * (1 - (x / 2.7) ** 2) - 0.12   # just under the ridge of the back
        h = 0.85 - 0.4 * abs(t)
        fin('fin%d' % k, (x, 0.25, z), (x + 0.38, 0.4, z + h), 0.3 - 0.1 * abs(t), M['bone'], parent=body_root)
    for k, (x, y, z, r) in enumerate(((-1.2, -0.85, 0.3, 0.15), (-0.85, -0.95, 0.1, 0.11), (1.1, -0.9, 0.25, 0.14), (1.45, -0.65, 0.45, 0.1), (0.35, -1.05, 0.2, 0.12))):
        ball('barn%d' % k, (x, y, z), r, M['barnacle'], parent=body_root, scale=(1, 1, 0.7))
    # coils of the body break the water in front left and right, the tail curls up behind them on the right
    for side, (x0, y0) in ((-1, (-3.3, -0.4)), (1, (2.9, -0.9))):
        chain('coil%d' % side, [(x0 - 0.5 * side, y0 + 0.5, -0.7), (x0 - 0.35 * side, y0, 0.45), (x0 + 0.2 * side, y0 - 0.45, 0.55), (x0 + 0.55 * side, y0 - 0.75, -0.6)],
              [0.42, 0.5, 0.46, 0.4], M['scale'], parent=body_root)
        for k in range(3):
            t = k / 2.0
            fin('coilfin%d%d' % (side, k), (x0 - 0.35 * side + 0.5 * side * t, y0 - 0.4 * t + 0.05, 0.85 - 0.1 * t), (x0 - 0.15 * side + 0.5 * side * t, y0 - 0.4 * t + 0.1, 1.25 - 0.15 * t), 0.12, M['bone'], parent=body_root)
    tail = chain('tail', [(3.0, 0.6, -0.5), (3.6, 0.2, 0.35), (3.95, -0.25, 0.5), (4.05, -0.7, 0.15), (3.85, -1.0, -0.4)],
                 [0.45, 0.36, 0.27, 0.18, 0.1], M['scale'], parent=body_root)
    for k in range(3):
        t = k / 2.0
        fin('tailfin%d' % k, (3.55 + 0.4 * t, 0.15 - 0.4 * t, 0.7 - 0.12 * t * t), (3.75 + 0.4 * t, 0.2 - 0.4 * t, 1.05 - 0.25 * t), 0.09, M['bone'], parent=body_root)
    # the water surface holds out everything below it
    bpy.ops.mesh.primitive_plane_add(size=40, location=(0, 0, 0))
    water = bpy.context.active_object
    water.data.materials.append(holdout)
    BODY_VIEW = 9.6
    data['body'] = {}
    poses = {
        'idle': [(0.0, 0.0), (0.05, 0.0), (0.08, 0.0), (0.04, 0.0)],
        'dive': [(-0.25 * (k + 1), 0.0) for k in range(6)],
        'death': [(-0.22 * (k + 1), 4.0 * (k + 1)) for k in range(6)],
    }
    for pose, steps in poses.items():
        out_frames = []
        for k, (dz, roll) in enumerate(steps):
            body_root.matrix_world = Matrix.Translation((0, 0, dz)) @ Matrix.Rotation(math.radians(roll), 4, 'Y')
            frame((0.3, -0.2, 0.6), BODY_VIEW)
            out_frames.append({'origin': pixel_of((0, 0, 0))})
            render('body_%s_%d' % (pose, k))
        data['body'][pose] = out_frames
    (out / 'renders.json').write_text(json.dumps(data, indent=1), encoding='utf-8')
    print('HYDRA RENDERS DONE', out)


if IN_BLENDER:
    argv = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
    blender_main(argv[0], form_a='--form-a' in argv[1:])
    raise SystemExit(0)


# ------------------------------------------------------------------------------------------------ Python side
import numpy as np  # noqa: E402
from PIL import Image  # noqa: E402

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'assets'))
sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'levels'))
import art_paths  # noqa: E402

BLENDER = Path(r'C:\Program Files\Blender Foundation\Blender 5.3\blender.exe')
WORK = Path(os.environ.get('LOCALAPPDATA', str(ROOT))) / 'FirstGame-Tests' / 'hydra_render'
PIXEL = art_paths.HYDRA / 'pixel'
PALETTE_SIZE = 64      # the designed ramps have 56 colours at most


def run_render():
    WORK.mkdir(parents=True, exist_ok=True)
    for f in WORK.glob('*.png'):      # renders of older versions of the model must not reach the palette
        f.unlink()
    r = subprocess.run([str(BLENDER), '-b', '--factory-startup', '-P', str(Path(__file__).resolve()), '--', str(WORK)],
                       capture_output=True, text=True, encoding='utf-8', errors='replace')
    tail = '\n'.join((r.stdout + r.stderr).splitlines()[-12:])
    if 'HYDRA RENDERS DONE' not in r.stdout:
        raise SystemExit('blender failed:\n' + tail)
    print('renders in', WORK)


def reduce_block(rgba):
    """4x4 blocks -> one pixel: opaque if at least half the block is, colour = the most common opaque colour."""
    h, w = rgba.shape[0] // SS, rgba.shape[1] // SS
    a = rgba[:h * SS, :w * SS]
    blocks = a.reshape(h, SS, w, SS, 4).transpose(0, 2, 1, 3, 4).reshape(h, w, SS * SS, 4)
    opaque = blocks[:, :, :, 3] > 127
    keep = opaque.sum(axis=2) >= (SS * SS) // 2
    key = (blocks[:, :, :, 0].astype(np.int64) << 16) | (blocks[:, :, :, 1].astype(np.int64) << 8) | blocks[:, :, :, 2]
    key = np.where(opaque, key, -1)
    outp = np.zeros((h, w, 4), np.uint8)
    for y in range(h):
        for x in range(w):
            if not keep[y, x]:
                continue
            k = key[y, x]
            k = k[k >= 0]
            vals, cnt = np.unique(k, return_counts=True)
            c = int(vals[cnt.argmax()])
            outp[y, x] = ((c >> 16) & 255, (c >> 8) & 255, c & 255, 255)
    return outp


def drop_specks(a):
    """No single pixels: an opaque pixel without an opaque 4-neighbour goes."""
    op = a[:, :, 3] > 0
    n = np.zeros_like(op, dtype=np.int32)
    n[1:] += op[:-1]
    n[:-1] += op[1:]
    n[:, 1:] += op[:, :-1]
    n[:, :-1] += op[:, 1:]
    a[(op) & (n == 0), 3] = 0
    return a


def outline(a, col):
    """A one-pixel dark edge round the figure (inside the silhouette, so the size does not grow)."""
    op = a[:, :, 3] > 0
    edge = op.copy()
    inner = op.copy()
    inner[1:] &= op[:-1]
    inner[:-1] &= op[1:]
    inner[:, 1:] &= op[:, :-1]
    inner[:, :-1] &= op[:, 1:]
    edge &= ~inner
    a[edge, 0:3] = col
    return a


def load_reduced(name):
    im = np.asarray(Image.open(WORK / (name + '.png')).convert('RGBA'))
    return reduce_block(im.copy())


def run_pixel():
    meta = json.loads((WORK / 'renders.json').read_text(encoding='utf-8'))
    names = [p.stem for p in sorted(WORK.glob('*.png'))]
    reduced = {n: load_reduced(n) for n in names}
    # one shared palette for every colour part (the glow stays pure white)
    colour = [n for n in names if not n.startswith('glow_')]
    sample = np.concatenate([reduced[n][reduced[n][:, :, 3] > 0][:, :3] for n in colour if (reduced[n][:, :, 3] > 0).any()])
    uniq = np.unique(sample.astype(np.uint8), axis=0)
    if len(uniq) <= PALETTE_SIZE:      # the designed band colours come through as they are
        pal = uniq
    else:
        pal_img = Image.fromarray(sample.reshape(-1, 1, 3).astype(np.uint8)).quantize(PALETTE_SIZE, method=Image.Quantize.MEDIANCUT)
        pal = np.array(pal_img.getpalette()[:PALETTE_SIZE * 3], np.uint8).reshape(-1, 3)
    print('palette: %d colours (%d in the renders)' % (len(pal), len(uniq)))
    ink = np.array(hex_rgb(INK), np.uint8)
    PIXEL.mkdir(parents=True, exist_ok=True)
    for f in PIXEL.glob('*.png'):
        f.unlink()
    for n in names:
        a = reduced[n]
        if not n.startswith('glow_'):
            op = a[:, :, 3] > 0
            if op.any():
                px = a[op][:, :3].astype(np.int32)
                d = ((px[:, None, :] - pal[None, :, :].astype(np.int32)) ** 2).sum(axis=2)
                a[op, :3] = pal[d.argmin(axis=1)]
            a = drop_specks(a)
            a = outline(a, ink)
        else:
            op = a[:, :, 3] > 0
            a[op, :3] = 255
            a = drop_specks(a)
        Image.fromarray(a, 'RGBA').save(PIXEL / (n + '.png'))
    meta['ink'] = [int(v) for v in ink]
    meta['ramps'] = neck_ramps(pal)
    (PIXEL / 'hydra.json').write_text(json.dumps(meta, indent=1), encoding='utf-8')
    print('pixel sheets:', len(names), 'in', PIXEL)


def neck_ramps(pal):
    """Band colours of the neck materials, as the sprites get them (the nearest palette colour of the design)."""
    def near(c):
        d = ((pal.astype(np.int32) - np.array(c, np.int32)[None, :]) ** 2).sum(axis=1)
        return [int(v) for v in pal[d.argmin()]]
    return {tag: [near(hex_rgb(h)) for h in RAMPS[tag]] for tag in ('scale', 'scale_seam', 'belly', 'belly_seam', 'bone')}


def light_dirs():
    """The suns in game axes (x east, y south, z down), pointing to the light, times strength x luminance."""
    out = []
    for rot, energy, col in SUNS:
        ax, ay, az = (math.radians(a) for a in rot)
        # Blender sun shines along its local -Z: Rz * Ry * Rx * (0, 0, -1)
        d = (0.0, math.sin(ax), -math.cos(ax))
        d = (d[0] * math.cos(ay) + d[2] * math.sin(ay), d[1], -d[0] * math.sin(ay) + d[2] * math.cos(ay))
        d = (d[0] * math.cos(az) - d[1] * math.sin(az), d[0] * math.sin(az) + d[1] * math.cos(az), d[2])
        lum = 0.2126 * col[0] + 0.7152 * col[1] + 0.0722 * col[2]
        # to the light, Blender (x east, y north, z up) -> game (x east, y south, z down)
        out.append([round(-d[0], 4), round(d[1], 4), round(d[2], 4), round(energy * lum, 4)])
    return out


def plan():
    meta = json.loads((PIXEL / 'hydra.json').read_text(encoding='utf-8'))
    out = []

    def frames(prefix, n):
        return [Image.open(PIXEL / ('%s%s.png' % (prefix, ('_%02d' % i) if n > 1 else ''))).convert('RGBA') for i in range(n)]

    def org(o):
        return (int(round(o[0])), int(round(o[1])))
    for pose in ('idle', 'dive', 'death'):
        fr = [Image.open(PIXEL / ('body_%s_%d.png' % (pose, k))).convert('RGBA') for k in range(len(meta['body'][pose]))]
        out.append(('spr_hydra_body_' + pose, fr, org(meta['body'][pose][0]['origin'])))
    for tag in ('closed', 'open'):
        out.append(('spr_hydra_head_' + tag, frames('head_' + tag, HEAD_STEPS), org(meta['head'][tag][0]['origin'])))
        out.append(('spr_hydra_glow_' + tag, frames('glow_' + tag, HEAD_STEPS), org(meta['head'][tag][0]['origin'])))
    return out, meta


def data_gml(meta):
    """scripts/hydra_data: mouth offsets of the head frames (art px from the neck joint) and the sizes of the parts."""
    def mouths(tag):
        fr = meta['head'][tag]
        return '[' + ','.join('[%g,%g]' % (round(f['mouth'][0] - f['origin'][0], 1), round(f['mouth'][1] - f['origin'][1], 1)) for f in fr) + ']'

    def mouth3d(tag):
        return '[' + ','.join('[%g,%g,%g]' % tuple(round(v * ART_PX, 1) for v in f['mouth3d']) for f in meta['head'][tag]) + ']'
    def ramp(tag):
        return '[' + ','.join('%d,%d,%d' % tuple(c) for c in meta['ramps'][tag]) + ']'
    lines = [
        '/// Generated by tests/tools/bosses/build_hydra.py - do not edit by hand.',
        '/// Hydra parts (art px, ART_PX = %d per metre): mouth of every head frame relative to the neck joint (screen,' % ART_PX,
        '/// and in art px from the joint: x east, y north, z up); neck light (to the light in game axes x east, y south,',
        '/// z down, and strength), band edges, colour ramps per band (r,g,b flat) and the ink of the outline.',
        'function hydra_parts_data() {',
        '    static d={steps:%d,art_px:%d,neck_radius:%g,' % (HEAD_STEPS, ART_PX, meta['neck_radius_px']),
        '        mouth_closed:%s,' % mouths('closed'),
        '        mouth_open:%s,' % mouths('open'),
        '        mouth3d_closed:%s,' % mouth3d('closed'),
        '        mouth3d_open:%s,' % mouth3d('open'),
        '        suns:%s,ambient:%g,' % ('[' + ','.join('%g,%g,%g,%g' % tuple(v) for v in light_dirs()) + ']', AMBIENT),
        '        bands:[%s],' % ','.join('%g' % e for e in BAND_EDGES),
        '        ramp_scale:%s,ramp_scale_seam:%s,' % (ramp('scale'), ramp('scale_seam')),
        '        ramp_belly:%s,ramp_belly_seam:%s,' % (ramp('belly'), ramp('belly_seam')),
        '        ramp_bone:%s,' % ramp('bone'),
        '        ink:[%d,%d,%d]};' % tuple(meta['ink']),
        '    return d;',
        '}',
    ]
    return '\n'.join(lines) + '\n'   # gm_project.script writes text mode (CRLF on Windows)


def run_import():
    import gm_project
    items, meta = plan()
    proj = gm_project.Project()
    for name, fr, origin in items:
        proj.sprite(name, fr, origin, texgroup='Default')
    proj.script('hydra_data', data_gml(meta))
    proj.save()
    print('imported %d sprites (%d new in the project file)' % (len(items), len(proj.added)))


def run_check():
    items, meta = plan()
    bad = 0
    for name, fr, origin in items:
        d = ROOT / 'sprites' / name
        if not (d / (name + '.yy')).is_file() or len(list(d.glob('*.png'))) != len(fr):
            print('FINDING %s: missing or frame count differs' % name)
            bad += 1
    gml = ROOT / 'scripts' / 'hydra_data' / 'hydra_data.gml'
    if not gml.is_file() or gml.read_text(encoding='utf-8') != data_gml(meta):
        print('FINDING scripts/hydra_data differs from the pixel sheets')
        bad += 1
    print('check: %d findings' % bad)
    return 1 if bad else 0


def main():
    args = [a for a in sys.argv[1:]]
    if '--check' in args:
        raise SystemExit(run_check())
    steps = args or ['render', 'pixel', 'import']
    if 'render' in steps:
        run_render()
    if 'pixel' in steps:
        run_pixel()
    if 'import' in steps:
        run_import()


if __name__ == '__main__':
    main()
