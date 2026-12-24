"""Overview of the kit of the golden city: every piece of bausatz/ in a grid, seen from the game's camera (pitch 52 degrees,
vertical field 28 degrees), daylight from the south-east, rendered with EEVEE. Pictures, no game resources.

  blender -b --factory-startup -P vorschau_bausatz_goldstadt.py -- OUT.png [piece ...]
"""
import math
import sys
from pathlib import Path

import bpy
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
argv = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
out = argv[0] if argv else str(ROOT / 'bausatz' / 'uebersicht.png')
names = argv[1:] or sorted(p.name for p in (ROOT / 'bausatz').iterdir() if (p / f'{p.name}.obj').is_file())

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.render.engine = 'BLENDER_EEVEE'
scene.render.resolution_x, scene.render.resolution_y = 1920, 1080
scene.view_settings.view_transform = 'Standard'
world = bpy.data.worlds.new('Himmel')
world.use_nodes = True
world.node_tree.nodes['Background'].inputs[0].default_value = (.62, .7, .78, 1)
world.node_tree.nodes['Background'].inputs[1].default_value = .7
scene.world = world

cols = math.ceil(math.sqrt(len(names) * 16 / 9))
cell = float(__import__("os").environ.get("ZELLE", "7"))
objs = []
for i, n in enumerate(names):
    before = set(bpy.data.objects)
    bpy.ops.wm.obj_import(filepath=str(ROOT / 'bausatz' / n / f'{n}.obj'), forward_axis='Y', up_axis='Z')
    new = [o for o in bpy.data.objects if o not in before]
    big = max(max(o.dimensions) for o in new)
    k = min(1.0, (cell * .8) / max(big, .01))
    x, y = (i % cols) * cell, -(i // cols) * cell
    for o in new:
        o.location = (x, y, 0)
        o.scale = (k, k, k)
        for slot in o.material_slots:   # cut out what carries alpha (leaves, grass, decals)
            m = slot.material
            if m and m.use_nodes:
                tex = next((nd for nd in m.node_tree.nodes if nd.type == 'TEX_IMAGE'), None)
                bs = m.node_tree.nodes.get('Principled BSDF')
                if tex and bs and tex.image and tex.image.channels == 4:
                    m.node_tree.links.new(tex.outputs['Alpha'], bs.inputs['Alpha'])
                    if hasattr(m, 'surface_render_method'):
                        m.surface_render_method = 'DITHERED'
    objs += new
    txt = bpy.data.curves.new(n, 'FONT')
    txt.body = n
    txt.size = .55
    t = bpy.data.objects.new(n + '_name', txt)
    t.location = (x - cell * .45, y - cell * .48, .02)
    scene.collection.objects.link(t)

ground = bpy.data.meshes.new('Boden')
w, h = cols * cell, math.ceil(len(names) / cols) * cell
ground.from_pydata([(-cell / 2, cell / 2, 0), (w - cell / 2, cell / 2, 0), (w - cell / 2, -h + cell / 2, 0), (-cell / 2, -h + cell / 2, 0)], [], [(0, 1, 2, 3)])
g = bpy.data.objects.new('Boden', ground)
scene.collection.objects.link(g)
gm = bpy.data.materials.new('Bodenfarbe')
gm.use_nodes = True
gm.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (.36, .37, .4, 1)
g.data.materials.append(gm)

sun = bpy.data.objects.new('Sonne', bpy.data.lights.new('Sonne', 'SUN'))
sun.data.energy = 3.2
sun.rotation_euler = (math.radians(40), 0, math.radians(35))
scene.collection.objects.link(sun)

cam = bpy.data.objects.new('Kamera', bpy.data.cameras.new('Kamera'))
cam.data.sensor_fit = 'VERTICAL'
cam.data.angle = math.radians(28)
scene.collection.objects.link(cam)
scene.camera = cam
centre = Vector(((cols - 1) * cell / 2, -(math.ceil(len(names) / cols) - 1) * cell / 2, 0))
pitch = math.radians(52)
dist = max(w / 16 * 9, h) / (2 * math.tan(math.radians(14))) * 1.12
cam.location = centre + Vector((0, -math.cos(pitch) * dist, math.sin(pitch) * dist))
cam.rotation_euler = (math.radians(90 - 52), 0, 0)
scene.render.filepath = out
bpy.ops.render.render(write_still=True)
print('VORSCHAU', out, len(names), 'Teile')
