"""Blender script: render an OBJ of the 3D world from the game camera (docs/Systeme/Welt 3D.md, 05.12.2026).

  "C:\\Program Files\\Blender Foundation\\Blender 5.3\\blender.exe" -b -P tests/tools/world3d/preview_camera.py -- \
      <file.obj> <out.png> [player_x player_y]

Camera: vertical field of view 28 deg, 52 deg below the horizon, 22.6 m from the player (17.8 m up, 13.9 m south).
A flat dummy of 1.67 m stands at the player. Workbench render with the material colours of the OBJ (greybox check);
the look itself comes from Codex' Eevee previews and the game.
"""
import math
import sys

import bpy

argv = sys.argv[sys.argv.index('--') + 1:]
obj_path, out_path = argv[0], argv[1]
px, py = (float(argv[2]), float(argv[3])) if len(argv) >= 4 else (0.0, 0.0)
PITCH, DIST, FOV = 52.0, 22.6, 28.0

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.wm.obj_import(filepath=obj_path, forward_axis='Y', up_axis='Z')
# figure dummy: 0.6 x 0.1 x 1.67 m
bpy.ops.mesh.primitive_cube_add(size=1, location=(px, py, 1.67 / 2))
dummy = bpy.context.active_object
dummy.scale = (0.6, 0.1, 1.67)
mat = bpy.data.materials.new('figur'); mat.diffuse_color = (0.9, 0.2, 0.6, 1); dummy.data.materials.append(mat)

cam_data = bpy.data.cameras.new('spielkamera')
cam_data.sensor_fit = 'VERTICAL'
cam_data.angle_y = math.radians(FOV)
cam = bpy.data.objects.new('spielkamera', cam_data)
bpy.context.scene.collection.objects.link(cam)
cam.location = (px, py - DIST * math.cos(math.radians(PITCH)), DIST * math.sin(math.radians(PITCH)) + 0.8)
cam.rotation_euler = (math.radians(90 - PITCH), 0, 0)
scene = bpy.context.scene
scene.camera = cam
scene.render.engine = 'BLENDER_WORKBENCH'
scene.display.shading.light = 'STUDIO'
scene.display.shading.color_type = 'MATERIAL'
scene.display.shading.show_shadows = True
scene.render.resolution_x, scene.render.resolution_y = 1280, 720
scene.render.filepath = out_path
bpy.ops.render.render(write_still=True)
print('PREVIEW', out_path)
