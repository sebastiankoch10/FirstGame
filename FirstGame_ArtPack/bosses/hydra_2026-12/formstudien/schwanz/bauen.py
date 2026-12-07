"""Rebuild the Hydra's original right-hand tail as a continuous Blender loop."""

import math
import sys
from pathlib import Path

import bpy
from mathutils import Vector


COUNT = 24
FPS = 12
RINGS = 33
SIDES = 12
WIDTH, HEIGHT = 160, 128
ART_PX = 50
CENTRE = Vector((3.57, -.14, .16))
ANCHORS = [(3.0, .6, -.5), (3.6, .2, .35), (3.95, -.25, .5), (4.05, -.7, .15), (3.85, -1.0, -.4)]
RADII = [.45, .36, .27, .18, .10]
GREEN = ["161a2e", "1f3446", "285456", "3a7866", "5fa07c"]
BONE = ["2e2830", "5c5050", "958672", "c9bc9a", "eee6c8"]


def linear_rgb(value):
    channels = [int(value[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(((v + .055) / 1.055) ** 2.4 if v > .04045 else v / 12.92 for v in channels) + (1,)


def toon(name, colours, scales=False):
    material = bpy.data.materials.new(name)
    material.use_nodes = True
    nodes = material.node_tree.nodes
    links = material.node_tree.links
    nodes.clear()
    output = nodes.new("ShaderNodeOutputMaterial")
    diffuse = nodes.new("ShaderNodeBsdfDiffuse")
    light = nodes.new("ShaderNodeShaderToRGB")
    links.new(diffuse.outputs[0], light.inputs[0])
    bands = nodes.new("ShaderNodeValToRGB")
    bands.color_ramp.interpolation = "CONSTANT"
    bands.color_ramp.elements.remove(bands.color_ramp.elements[1])
    bands.color_ramp.elements[0].color = linear_rgb(colours[0])
    for stop, colour in zip((.1, .30, .55, .85), colours[1:]):
        bands.color_ramp.elements.new(stop).color = linear_rgb(colour)
    ambient = nodes.new("ShaderNodeMath")
    ambient.operation = "ADD"
    ambient.inputs[1].default_value = .29
    links.new(light.outputs[0], ambient.inputs[0])
    links.new(ambient.outputs[0], bands.inputs[0])
    tint = bands.outputs[0]
    if scales:
        coordinates = nodes.new("ShaderNodeTexCoord")
        voronoi = nodes.new("ShaderNodeTexVoronoi")
        voronoi.feature = "DISTANCE_TO_EDGE"
        voronoi.inputs["Scale"].default_value = 10.5
        links.new(coordinates.outputs["Generated"], voronoi.inputs["Vector"])
        lines = nodes.new("ShaderNodeValToRGB")
        lines.color_ramp.elements[0].position = .017
        lines.color_ramp.elements[0].color = (.33, .39, .40, 1)
        lines.color_ramp.elements[1].position = .072
        links.new(voronoi.outputs["Distance"], lines.inputs[0])
        multiply = nodes.new("ShaderNodeMixRGB")
        multiply.blend_type = "MULTIPLY"
        multiply.inputs[0].default_value = .73
        links.new(tint, multiply.inputs[1])
        links.new(lines.outputs[0], multiply.inputs[2])
        tint = multiply.outputs[0]
    emission = nodes.new("ShaderNodeEmission")
    links.new(tint, emission.inputs[0])
    links.new(emission.outputs[0], output.inputs[0])
    return material


def interpolate(points, t):
    segment = min(int(t * (len(points) - 1)), len(points) - 2)
    u = t * (len(points) - 1) - segment
    a = points[max(0, segment - 1)]
    b, c = points[segment:segment + 2]
    d = points[min(len(points) - 1, segment + 2)]
    return .5 * (
        2 * b + (c - a) * u + (2 * a - 5 * b + 4 * c - d) * u ** 2
        + (-a + 3 * b - 3 * c + d) * u ** 3
    )


def pose(frame):
    phase = 2 * math.pi * (frame % COUNT) / COUNT
    path = []
    for i, position in enumerate(ANCHORS):
        t = i / (len(ANCHORS) - 1)
        push = phase - 3.15 * t
        motion = Vector((
            .30 * t ** 1.5 * math.sin(push),
            .49 * t ** 1.3 * math.sin(push + .87),
            (.38 * t + .12 * math.sin(math.pi * t)) * math.sin(push - .78),
        ))
        path.append(Vector(position) + motion)

    vertices = []
    for ring in range(RINGS):
        t = ring / (RINGS - 1)
        centre = interpolate(path, t)
        tangent = (interpolate(path, min(1, t + .012)) - interpolate(path, max(0, t - .012))).normalized()
        side = tangent.cross(Vector((0, 0, 1))).normalized()
        up = side.cross(tangent).normalized()
        radius = interpolate(RADII, t)
        for i in range(SIDES):
            angle = 2 * math.pi * i / SIDES
            vertices.append(centre + radius * (math.cos(angle) * up + math.sin(angle) * side))

    for t, height in ((.23, .36), (.40, .28), (.58, .20)):
        base = interpolate(path, t) + Vector((0, 0, interpolate(RADII, t) * .85))
        along = (interpolate(path, t + .03) - interpolate(path, t - .03)).normalized()
        across = along.cross(Vector((0, 0, 1))).normalized()
        vertices.extend((
            base - .105 * along, base + .105 * along,
            base + .040 * across, base - .040 * across,
            base + .17 * along + Vector((0, 0, height)),
        ))
    return vertices


def topology():
    faces = []
    for ring in range(RINGS - 1):
        for i in range(SIDES):
            j = (i + 1) % SIDES
            faces.append((ring * SIDES + i, ring * SIDES + j, (ring + 1) * SIDES + j, (ring + 1) * SIDES + i))
    faces.extend((tuple(reversed(range(SIDES))), tuple(range((RINGS - 1) * SIDES, RINGS * SIDES))))
    for i in range(3):
        a = RINGS * SIDES + 5 * i
        faces.extend(tuple(a + index for index in triangle) for triangle in ((0, 2, 4), (2, 1, 4), (1, 3, 4), (3, 0, 4), (0, 3, 1, 2)))
    return faces


def configure():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.fps = FPS
    scene.render.resolution_x = WIDTH * 2
    scene.render.resolution_y = HEIGHT * 2
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    scene.render.film_transparent = True
    bpy.context.preferences.filepaths.save_version = 0
    scene.view_settings.view_transform = "Standard"
    scene.frame_start, scene.frame_end = 0, COUNT - 1
    camera = bpy.data.objects.new("Schwanzkamera", bpy.data.cameras.new("Schwanzkamera"))
    scene.collection.objects.link(camera)
    camera.data.type = "ORTHO"
    camera.data.ortho_scale = WIDTH / ART_PX
    camera.location = CENTRE + 6 * Vector((0, -math.cos(math.radians(35)), math.sin(math.radians(35))))
    camera.rotation_euler = (CENTRE - camera.location).to_track_quat("-Z", "Y").to_euler()
    scene.camera = camera
    for name, degrees, strength, colour in (
        ("Hauptlicht", (48, 0, -38), 1.0, (1.0, .96, .9)),
        ("Gegenlicht", (-50, 0, -35), .45, (.55, .8, 1.0)),
    ):
        light = bpy.data.objects.new(name, bpy.data.lights.new(name, type="SUN"))
        scene.collection.objects.link(light)
        light.rotation_euler = tuple(math.radians(angle) for angle in degrees)
        light.data.energy = strength
        light.data.color = colour
    return scene


def build_tail(scene):
    mesh = bpy.data.meshes.new("Schwanz mit drei vorhandenen Stacheln")
    mesh.from_pydata(pose(0), [], topology())
    mesh.update()
    tail = bpy.data.objects.new("Hydra_A_Schwanz", mesh)
    scene.collection.objects.link(tail)
    tail.data.materials.append(toon("Schuppengrün", GREEN, scales=True))
    tail.data.materials.append(toon("Knochen", BONE))
    skin_faces = (RINGS - 1) * SIDES + 2
    for polygon in mesh.polygons:
        polygon.use_smooth = polygon.index < skin_faces
        polygon.material_index = int(polygon.index >= skin_faces)
    tail.shape_key_add(name="Grundform")
    keys = tail.data.shape_keys
    keys.use_relative = False
    for index in range(1, COUNT + 1):
        key = tail.shape_key_add(name=f"Schwimmen {index % COUNT:02d}")
        key.interpolation = "KEY_LINEAR"
        for vertex, position in zip(key.data, pose(index)):
            vertex.co = position
    for index in (0, COUNT):
        keys.eval_time = keys.key_blocks[index].frame
        keys.keyframe_insert(data_path="eval_time", frame=index)
    for curve in keys.animation_data.action.layers[0].strips[0].channelbag(
        keys.animation_data.action_slot
    ).fcurves:
        for key in curve.keyframe_points:
            key.interpolation = "LINEAR"
        curve.modifiers.new("CYCLES")
    return tail


def main(folder):
    folder.mkdir(parents=True, exist_ok=True)
    scene = configure()
    tail = build_tail(scene)
    assert max((a - b).length for a, b in zip(pose(0), pose(COUNT))) < 1e-8
    for index in range(COUNT):
        root = sum(pose(index)[:SIDES], Vector()) / SIDES
        assert (root - Vector(ANCHORS[0])).length < 1e-6
    bpy.ops.mesh.primitive_plane_add(size=24)
    cutoff = bpy.context.object
    cutoff.name = "Wasserlinie Z 0"
    material = bpy.data.materials.new("Wasserfläche blendet Schwanz darunter aus")
    material.use_nodes = True
    nodes = material.node_tree.nodes
    holdout = nodes.new("ShaderNodeHoldout")
    material.node_tree.links.new(holdout.outputs[0], nodes.get("Material Output").inputs[0])
    cutoff.data.materials.append(material)
    scene.frame_set(0)
    tail.select_set(True)
    cutoff.select_set(False)
    bpy.context.view_layer.objects.active = tail
    scene.render.filepath = "//sichtbar_"
    bpy.ops.wm.save_as_mainfile(filepath=str(folder / "schwanz.blend"))
    for index in range(COUNT):
        scene.frame_set(index)
        scene.render.filepath = str(folder / f"sichtbar_{index:02}.png")
        bpy.ops.render.render(write_still=True)
        if index % 4 == 0:
            cutoff.hide_render = True
            scene.render.filepath = str(folder / f"kurve_{index:02}.png")
            bpy.ops.render.render(write_still=True)
            cutoff.hide_render = False


if __name__ == "__main__":
    main(Path(sys.argv[sys.argv.index("--") + 1]).resolve())
