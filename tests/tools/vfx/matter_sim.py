"""Fire, smoke and dust of the effects, step 1: Blender computes them (25.12.2026, user: moving fire and smoke in all spells).

  blender -b --factory-startup -P tests/tools/vfx/matter_sim.py -- NAME OUT_DIR

Runs one gas simulation of SIMS (Mantaflow, part of Blender) and writes its density and its flame per frame as
OUT_DIR/NAME.npz (float16, axes x y z, z up). matter_sheet.py makes the picture sequences of the game from that.
"""
import math
import random
import shutil
import sys
from pathlib import Path

import bpy
import numpy as np
import openvdb

# size: metres of the domain; first, count: the frames that are kept
SIMS = {
    # a fire that stands and licks; it repeats (matter_sheet lays its end over its beginning)
    "flame": {"size": (2.2, 2.2, 4.4), "res": 128, "first": 40, "count": 84, "domain": {"vorticity": .06, "beta": 2.2, "alpha": .4,
              "burning_rate": .34, "flame_smoke": .2, "flame_vorticity": .45, "flame_max_temp": 2.6, "use_dissolve_smoke": True, "dissolve_speed": 12, "time_scale": 1.5},
              "wind": .5},
    # a broad fire: many tongues that grow out of one bed and pull at each other (walls, wheels, burning ground); it repeats
    "blaze": {"size": (4.6, 1.9, 3.2), "res": 144, "first": 40, "count": 84, "domain": {"vorticity": .10, "beta": 1.9, "alpha": .4,
              "burning_rate": .42, "flame_smoke": .2, "flame_vorticity": .6, "flame_max_temp": 2.6, "use_dissolve_smoke": True, "dissolve_speed": 12, "time_scale": 1.6},
              "wind": .8},
    # a ball of fire that bursts from the ground, cools and goes up in smoke
    "burst": {"size": (5.0, 5.0, 4.4), "res": 104, "first": 1, "count": 64, "domain": {"vorticity": .16, "beta": .8, "alpha": .1,
              "burning_rate": .55, "flame_smoke": 1.8, "flame_vorticity": .8, "flame_max_temp": 3.2, "use_dissolve_smoke": True, "dissolve_speed": 46, "time_scale": 1.9},
              "wind": 1.2},
    # one puff that swells, rolls and thins out
    "puff": {"size": (4.0, 4.0, 4.0), "res": 88, "first": 2, "count": 64, "domain": {"vorticity": .22, "beta": .7, "alpha": .1,
             "use_dissolve_smoke": True, "dissolve_speed": 54, "time_scale": 2.0}, "wind": 1.0},
    # a cloud that stays and rolls in itself; it repeats
    "cloud": {"size": (4.0, 4.0, 3.2), "res": 96, "first": 60, "count": 84, "domain": {"vorticity": .20, "beta": .12, "alpha": .0,
              "use_dissolve_smoke": True, "dissolve_speed": 26, "time_scale": 1.3}, "wind": 1.4},
    # dust that runs outward over the ground from a blow
    "dust": {"size": (6.4, 6.4, 2.4), "res": 144, "first": 2, "count": 64, "domain": {"vorticity": .24, "beta": .10, "alpha": .0,
             "use_dissolve_smoke": True, "dissolve_speed": 52, "time_scale": 1.6}, "wind": .9},
}


def ball(r, at, name="ball"):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=3, radius=r, location=at)
    o = bpy.context.object
    o.name = name
    return o


def flow(o, kind, on_until=None, **kw):
    o.modifiers.new("Fluid", "FLUID")
    o.modifiers["Fluid"].fluid_type = "FLOW"
    f = o.modifiers["Fluid"].flow_settings
    f.flow_type = kind
    f.flow_behavior = "INFLOW"
    f.surface_distance = 1.0
    for k, v in kw.items():
        setattr(f, k, v)
    if on_until is not None:                    # a load, not a stream
        f.use_inflow = True
        f.keyframe_insert("use_inflow", frame=1)
        f.use_inflow = False
        f.keyframe_insert("use_inflow", frame=on_until)
    return f


def sources(name, rng):
    if name == "flame":
        # a bed of embers and four small fires that wander on it, so no two tongues are alike
        flow(ball(.24, (0, 0, .16)), "FIRE", fuel_amount=1.2, temperature=1.8)
        for i in range(4):
            a = i * math.tau / 4
            o = ball(.12, (math.cos(a) * .22, math.sin(a) * .22, .2))
            flow(o, "FIRE", fuel_amount=1.4, temperature=2.0)
            for fr in range(1, 130, 4):
                q = rng.uniform(.10, .34)
                o.location = (math.cos(a + rng.uniform(-.6, .6)) * q, math.sin(a + rng.uniform(-.6, .6)) * q, .2)
                o.keyframe_insert("location", frame=fr)
    elif name == "blaze":
        # a row of fires of uneven strength that wander along the bed; the ends are weak, so two of them run into each other
        for i in range(11):
            u = (i + .5) / 11 * 2 - 1
            r = (.24 - .10 * u * u) * rng.uniform(.75, 1.2)
            o = ball(r, (u * 1.6, 0, .14))
            flow(o, "FIRE", fuel_amount=rng.uniform(.9, 1.6) * (1.0 - .45 * u * u), temperature=2.0)
            for fr in range(1, 130, 5):
                o.location = (u * 1.6 + rng.uniform(-.2, .2), rng.uniform(-.24, .24), .14)
                o.keyframe_insert("location", frame=fr)
    elif name == "burst":
        for i in range(11):
            a, q = rng.random() * math.tau, rng.uniform(.05, .52)
            o = ball(rng.uniform(.18, .36), (math.cos(a) * q, math.sin(a) * q, rng.uniform(.25, .65)))
            flow(o, "BOTH", 4 + i % 3, fuel_amount=1.6, density=.6, temperature=2.0, use_initial_velocity=True, velocity_normal=rng.uniform(4.0, 7.5),
                 velocity_coord=(math.cos(a) * 5.0, math.sin(a) * 5.0, 3.2))
    elif name == "puff":
        for i in range(7):
            a, q = rng.random() * math.tau, rng.uniform(.0, .32)
            o = ball(rng.uniform(.22, .38), (math.cos(a) * q, math.sin(a) * q, rng.uniform(.75, 1.15)))
            flow(o, "SMOKE", 5, density=1.0, temperature=1.0, use_initial_velocity=True, velocity_normal=rng.uniform(3.0, 5.0),
                 velocity_coord=(math.cos(a) * 2.0, math.sin(a) * 2.0, .8))
    elif name == "cloud":
        for i in range(9):
            a = i * math.tau * .382
            q = .82 * math.sqrt((i + .5) / 9)
            o = ball(rng.uniform(.30, .46), (math.cos(a) * q * 1.25, math.sin(a) * q, 1.35 + rng.uniform(-.12, .2)))
            flow(o, "SMOKE", density=.9, temperature=.8)
            for fr in range(1, 160, 9):
                o.location = (math.cos(a) * q * 1.25 + rng.uniform(-.2, .2), math.sin(a) * q + rng.uniform(-.2, .2), 1.35 + rng.uniform(-.2, .24))
                o.keyframe_insert("location", frame=fr)
    elif name == "dust":
        for i in range(22):
            a = i * math.tau / 22 + rng.uniform(-.09, .09)
            v = rng.uniform(4.2, 7.0)
            o = ball(rng.uniform(.13, .24), (math.cos(a) * .55, math.sin(a) * .55, .2))
            flow(o, "SMOKE", 5 + i % 4, density=1.0, temperature=.5, use_initial_velocity=True, velocity_normal=.5,
                 velocity_coord=(math.cos(a) * v, math.sin(a) * v, rng.uniform(.5, 1.5)))


def main():
    name, out = sys.argv[sys.argv.index("--") + 1:][:2]
    D = SIMS[name]
    out = Path(out)
    cache = out / ("cache_" + name)
    shutil.rmtree(cache, ignore_errors=True)
    cache.mkdir(parents=True)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    last = D["first"] + D["count"] - 1
    sc.frame_start, sc.frame_end = 1, last
    sc.render.fps = 24
    rng = random.Random(7)
    sources(name, rng)
    bpy.ops.object.effector_add(type="TURBULENCE", location=(0, 0, 1))
    w = bpy.context.object.field
    w.strength, w.size, w.flow, w.seed = D["wind"], .7, .3, 3
    sx, sy, sz = D["size"]
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0, sz / 2))
    dom = bpy.context.object
    dom.scale = (sx, sy, sz)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    dom.modifiers.new("Fluid", "FLUID")
    dom.modifiers["Fluid"].fluid_type = "DOMAIN"
    s = dom.modifiers["Fluid"].domain_settings
    s.domain_type = "GAS"
    s.resolution_max = D["res"]
    s.cache_type = "ALL"
    s.cache_directory = str(cache)
    s.cache_frame_start, s.cache_frame_end = 1, last
    s.cache_data_format = "OPENVDB"
    s.use_noise = False
    for side in ("left", "right", "front", "back", "top"):
        setattr(s, "use_collision_border_" + side, False)
    s.use_collision_border_bottom = True
    for k, v in D["domain"].items():
        setattr(s, k, v)
    bpy.context.view_layer.objects.active = dom
    dom.select_set(True)
    print("BAKE", name, bpy.ops.fluid.bake_all())
    dim = None
    dens, fire = [], []
    for fr in range(D["first"], last + 1):
        f = sorted((cache / "data").glob(f"*_{fr:04d}.vdb"))
        got = {g.name: g for g in openvdb.readAll(str(f[0]))[0]} if f else {}
        if dim is None:
            dim = [round(D["res"] * v / max(sx, sy, sz)) for v in (sx, sy, sz)]
            print("GRIDS", sorted(got), dim)
        for key, lst in (("density", dens), ("flame", fire)):
            a = np.zeros(dim, np.float32)
            if key in got:
                got[key].copyToArray(a)
            lst.append(a.astype(np.float16))
    np.savez_compressed(out / f"{name}.npz", density=np.stack(dens), flame=np.stack(fire), size=np.array(D["size"]))
    print("DONE", name, np.stack(dens).max(), np.stack(fire).max())
    shutil.rmtree(cache, ignore_errors=True)


main()
