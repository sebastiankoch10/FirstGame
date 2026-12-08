"""Kit of the castle Nebelgrat in Blender 5.3 (Claude, 08.12.2026; the user's exception: Claude models this world).

Every piece follows a group of the selection boards of Codex (auswahl/, README.md) or the floor plan
(grundriss/grundriss.json): architecture of blue-grey slate, ash wood, browned iron, aged brass, indigo cloth. The
textures come from materialien_nebelgrat.py. The workbench of the sunken temple (level2/quellen/build_stilprobe.py:
materials, axis projected UVs at 96 texels a metre, blocks, tubes, light markers) is shared; finish() here writes a
piece like its finish_part, and also allows pieces below the floor (cliffs, the sea of mist), flat decals and a sway
weight per object (cloth sways, its frame does not).

  blender -b --factory-startup -P FirstGame_ArtPack/world3d/nebelgrat/quellen/build_bausatz_nebelgrat.py -- [--only NAME ...]

Writes bausatz/<piece>/<piece>.obj, .mtl and .json (origin: the piece's own foot at its modelled (0, 0); axes: Z up,
-Y south, +X east). Light markers: licht_feuer (fire, flame of a bowl), licht_kerze, licht_laterne.
"""
import importlib.util
import json
import math
import sys
from pathlib import Path
from random import Random

import bmesh
import bpy
from mathutils import Euler, Vector

ROOT = Path(__file__).resolve().parents[1]
SPEC = importlib.util.spec_from_file_location('werkbank', ROOT.parent / 'level2/quellen/build_stilprobe.py')
kit = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(kit)
kit.BASE = ROOT
RNG = Random(81208)
(ROOT / 'bausatz').mkdir(exist_ok=True)

WALL, QUADER, ROOF, ROCK = 'schiefer_mauer', 'schiefer_quader', 'schiefer_dach', 'schiefer_fels'
WOOD, PLANK, DARK, IRON, BRASS = 'esche_holz', 'esche_bretter', 'holz_dunkel', 'eisen', 'messing'
CLOTH, BANNER = 'indigo_stoff', 'indigo_banner'
CUT = {'birke_laub', 'wacholder', 'gras_buschel', 'decal_moos', 'decal_risse', 'decal_stroh', 'decal_laub', 'decal_russ', 'decal_splitt'}
GLOW = {'glut', 'fenster'}
ALL = [WALL, QUADER, ROOF, ROCK, WOOD, PLANK, DARK, IRON, BRASS, CLOTH, BANNER, 'birke_rinde', 'stroh', 'leinen', 'wasser',
       'buecher', 'keramik', 'seil', 'kerze', 'nebelmeer', 'boden_quader'] + sorted(CUT) + sorted(GLOW)
DONE = []


# ------------------------------------------------------------------ workbench additions
def materials():
    for name in ALL:
        m = kit.material(name, (.5, .5, .5), image=Path('materialien') / name / f'{name}_farbe.png', emission=1.0 if name in GLOW else 0)
        if name in CUT:
            tree = m.node_tree
            tex = next(n for n in tree.nodes if n.type == 'TEX_IMAGE')
            tree.links.new(tex.outputs['Alpha'], tree.nodes['Principled BSDF'].inputs['Alpha'])


def start():
    kit.start_part()


def mesh(name, verts, faces, mat):
    return kit.mesh_obj(name, verts, faces, mat)


def box(name, c, s, mat, wear=0.0, rot=(0, 0, 0)):
    """A block of size s around c, turned by rot (degrees about X, Y, Z)."""
    R = Euler(tuple(math.radians(a) for a in rot)).to_matrix()
    a, b, h = s[0] / 2, s[1] / 2, s[2] / 2
    v = [tuple(Vector(c) + R @ Vector((sx * a, sy * b, sz * h))) for sz in (-1, 1) for sy in (-1, 1) for sx in (-1, 1)]
    f = [(0, 2, 3, 1), (4, 5, 7, 6), (0, 1, 5, 4), (2, 6, 7, 3), (0, 4, 6, 2), (1, 3, 7, 5)]
    ob = mesh(name, v, f, mat)
    if wear:
        kit.bevel(ob, wear)
    return ob


def span(name, x0, y0, z0, x1, y1, z1, mat, wear=0.0):
    return box(name, ((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), (x1 - x0, y1 - y0, z1 - z0), mat, wear)


def cyl(name, x, y, z0, z1, r0, mat, r1=None, n=10, top=True):
    r1 = r0 if r1 is None else r1
    if r1 <= 0:
        v = [(x + r0 * math.cos(k * math.tau / n), y + r0 * math.sin(k * math.tau / n), z0) for k in range(n)] + [(x, y, z1)]
        f = [tuple(reversed(range(n)))] + [(k, (k + 1) % n, n) for k in range(n)]
        return mesh(name, v, f, mat)
    v = [(x + r * math.cos(k * math.tau / n), y + r * math.sin(k * math.tau / n), z) for z, r in ((z0, r0), (z1, r1)) for k in range(n)]
    f = [tuple(reversed(range(n)))] + ([tuple(range(n, 2 * n))] if top else []) + [(k, (k + 1) % n, (k + 1) % n + n, k + n) for k in range(n)]
    return mesh(name, v, f, mat)


def rod(name, p0, p1, r, mat, n=6, r1=None):
    return kit.tube(name, [p0, p1], [r, r if r1 is None else r1], mat, n=n)


def card(name, pts, mat, uvs=((0, 0), (1, 0), (1, 1), (0, 1))):
    ob = mesh(name, pts, [(0, 1, 2, 3)], mat)
    uv = ob.data.uv_layers.active.data
    for loop in ob.data.loops:
        uv[loop.index].uv = uvs[loop.vertex_index]
    return ob


def blob(name, c, r, mat, sub=1, squash=(1, 1, 1)):
    """A low icosphere: crowns of leaves (cut out by the alpha of the leaves), coils of rope, sacks, stones."""
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=r)
    v = [(c[0] + p.co.x * squash[0], c[1] + p.co.y * squash[1], c[2] + p.co.z * squash[2]) for p in bm.verts]
    f = [tuple(p.index for p in face.verts) for face in bm.faces]
    bm.free()
    return mesh(name, v, f, mat)


def rock(name, c, s, seed, mat=ROCK, sub=1):
    """A slate boulder: an icosphere flattened, its points pushed about, cut flat at the foot."""
    rng = Random(seed)
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=1)
    v = []
    for p in bm.verts:
        k = .78 + .3 * rng.random()
        z = p.co.z * s[2] * k
        v.append((c[0] + p.co.x * s[0] * k, c[1] + p.co.y * s[1] * k, c[2] + max(-.04, z)))
    f = [tuple(p.index for p in face.verts) for face in bm.faces]
    bm.free()
    return mesh(name, v, f, mat)


def ring_wall(name, x, y, z0, z1, r_out, r_in, mat, n=16):
    """A round wall (the well): outer and inner face, a flat top."""
    v = []
    for z in (z0, z1):
        for r in (r_out, r_in):
            v += [(x + r * math.cos(k * math.tau / n), y + r * math.sin(k * math.tau / n), z) for k in range(n)]
    o0, i0, o1, i1 = 0, n, 2 * n, 3 * n
    f = []
    for k in range(n):
        k1 = (k + 1) % n
        f += [(o0 + k, o0 + k1, o1 + k1, o1 + k), (i0 + k1, i0 + k, i1 + k, i1 + k1), (o1 + k, o1 + k1, i1 + k1, i1 + k)]
    return mesh(name, v, f, mat)


def disc(name, x, y, z, r, mat, n=16):
    v = [(x + r * math.cos(k * math.tau / n), y + r * math.sin(k * math.tau / n), z) for k in range(n)]
    return mesh(name, v, [tuple(range(n))], mat)


def quad_uv(ob, u0, v0, u1, v1, axis='xz'):
    """Planar UVs over the bounding box of an object (banners, books, windows: one picture over the face)."""
    me = ob.data
    ia, ib = {'xz': (0, 2), 'yz': (1, 2), 'xy': (0, 1)}[axis]
    cs = [v.co for v in me.vertices]
    amin, amax = min(c[ia] for c in cs), max(c[ia] for c in cs)
    bmin, bmax = min(c[ib] for c in cs), max(c[ib] for c in cs)
    uv = me.uv_layers.active.data
    for loop in me.loops:
        c = me.vertices[loop.vertex_index].co
        uv[loop.index].uv = (u0 + (u1 - u0) * (c[ia] - amin) / max(1e-6, amax - amin), v0 + (v1 - v0) * (c[ib] - bmin) / max(1e-6, bmax - bmin))
    return ob


def light(kind, loc):
    """A light marker of the kind licht_feuer, licht_kerze or licht_laterne (the workbench adds the prefix itself)."""
    return kit.marker(kind.removeprefix('licht_'), loc)


def finish(name, block=True, note='', limit=4000, ground=True, sway=None, **extra):
    """Write the piece. ground: the lowest point sits on z = 0 (False: the piece reaches below the floor, the modelled
    z = 0 stays the floor). sway: objects whose name starts with one of these words get a bend weight by height (the
    game sways them in the wind); everything else stays still."""
    objects, markers = list(kit.CURRENT), list(kit.MARKERS)
    if ground:
        floor = min(v.co.z for ob in objects for v in ob.data.vertices)
        for ob in objects:
            for v in ob.data.vertices:
                v.co.z -= floor
        for mk in markers:
            mk.location.z -= floor
    top = max(v.co.z for ob in objects for v in ob.data.vertices)
    for ob in objects:
        ob.location = (0, 0, 0)
        tri = ob.modifiers.new('Export triangles', 'TRIANGULATE')
        bpy.context.view_layer.objects.active = ob
        bpy.ops.object.modifier_apply(modifier=tri.name)
        if sway:
            col = ob.data.color_attributes.new(name='biegung', type='BYTE_COLOR', domain='POINT')
            moves = any(ob.name.startswith(w) for w in sway)
            base = min(v.co.z for v in ob.data.vertices) if moves else 0
            for v in ob.data.vertices:
                w = max(0.0, min(1.0, (v.co.z - base) / max(.001, top - base))) ** 1.3 if moves else 0.0
                col.data[v.index].color = (w, 0, 0, 1)
    verts = [v.co for ob in objects for v in ob.data.vertices]
    mins = [min(v[j] for v in verts) for j in range(3)]
    maxs = [max(v[j] for v in verts) for j in range(3)]
    tris = sum(len(ob.data.polygons) for ob in objects)
    if not 2 <= tris <= limit:
        raise ValueError(f'{name}: triangle budget {tris} (limit {limit})')
    folder = ROOT / 'bausatz' / name
    folder.mkdir(parents=True, exist_ok=True)
    bpy.ops.object.select_all(action='DESELECT')
    for ob in objects:
        ob.select_set(True)
    bpy.context.view_layer.objects.active = objects[0]
    bpy.ops.wm.obj_export(filepath=str(folder / f'{name}.obj'), forward_axis='Y', up_axis='Z', export_triangulated_mesh=True,
                          export_normals=True, export_uv=True, export_materials=True, export_selected_objects=True,
                          apply_modifiers=True, export_colors=bool(sway), path_mode='RELATIVE')
    used = sorted({m.name for ob in objects for m in ob.data.materials})
    textures = sorted({str(Path(bpy.path.abspath(n.image.filepath)).resolve().relative_to(ROOT)).replace('\\', '/')
                       for mn in used for n in kit.MATERIALS[mn].node_tree.nodes if n.type == 'TEX_IMAGE'})
    data = dict(name=name, masse_m=[round(maxs[i] - mins[i], 4) for i in range(3)], tiefster_punkt_m=round(mins[2], 4), dreiecke=tris,
                texturen=textures, materialien=used, licht_marker=[dict(art=mk.name.split('.')[0], position_m=[round(c, 4) for c in mk.location]) for mk in markers],
                schwingt=bool(sway), blockiert=block, ursprung_m=[0, 0, 0], achsen='Z oben, -Y Sueden, +X Osten', hinweis=note, **extra)
    (folder / f'{name}.json').write_text(json.dumps(data, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    coll = bpy.data.collections.new(name)
    bpy.context.scene.collection.children.link(coll)
    for ob in objects + markers:
        for old in list(ob.users_collection):
            old.objects.unlink(ob)
        coll.objects.link(ob)
        ob.hide_render = True
        ob.hide_set(True)
    DONE.append((name, tris))
    print(f'TEIL {name}: {tris} Dreiecke, {len(markers)} Lichtmarker')


# ------------------------------------------------------------------ shared details
def finial(x, y, z, s=.12):
    """Brass cap of a post: a small pyramid on a collar (every board puts them on posts)."""
    box('Messingkragen', (x, y, z + s * .25), (s * 1.5, s * 1.5, s * .5), BRASS)
    cyl('Messingspitze', x, y, z + s * .5, z + s * 1.9, s * .75, BRASS, r1=0, n=4)


def post(x, y, z0, z1, w, mat=WOOD, cap=True):
    box('Pfosten', (x, y, (z0 + z1) / 2), (w, w, z1 - z0), mat)
    if cap:
        finial(x, y, z1, w * .7)


def plate(x, y, z, w, h, axis='x'):
    """A brass corner plate on wood."""
    s = (w, .02, h) if axis == 'x' else (.02, w, h)
    box('Messingbeschlag', (x, y, z), s, BRASS)


def band(x0, x1, y, z, h=.05, d=.06):
    box('Eisenband', ((x0 + x1) / 2, y, z), (x1 - x0, d, h), IRON)


def lantern(x, y, z, s=1.0, hang=True):
    """An iron lantern with warm glass (the lit window texture) and its marker."""
    box('Laternenboden', (x, y, z + .02 * s), (.24 * s, .24 * s, .04 * s), IRON)
    box('Laternenglas', (x, y, z + .2 * s), (.2 * s, .2 * s, .32 * s), 'fenster')
    for dx in (-1, 1):
        for dy in (-1, 1):
            box('Laternenstab', (x + dx * .11 * s, y + dy * .11 * s, z + .2 * s), (.03 * s, .03 * s, .36 * s), IRON)
    cyl('Laternendach', x, y, z + .38 * s, z + .52 * s, .16 * s, IRON, r1=0, n=4)
    if hang:
        cyl('Laternenring', x, y, z + .52 * s, z + .6 * s, .03 * s, IRON, n=5)
    light('licht_laterne', (x, y, z + .2 * s))


def bucket(x, y, z=0, r=.2, h=.32, water=True):
    cyl('Eimer', x, y, z, z + h, r * .85, PLANK, r1=r, n=10, top=False)
    band(x - r, x + r, y - r * .9, z + h * .3, .03, .02)
    if water:
        disc('Wasser im Eimer', x, y, z + h * .8, r * .92, 'wasser', 10)


def barrel(x, y, z, r, h, lying=False, axis=0):
    """A barrel with iron hoops (standing; lying: along X)."""
    n = 12
    rings = [(0, .82), (.18, .95), (.5, 1.0), (.82, .95), (1, .82)]
    pts, radii = [], []
    for t, k in rings:
        pts.append((x, y, z + t * h) if not lying else (x - h / 2 + t * h, y, z + r))
        radii.append(r * k)
    kit.tube('Fass', pts, radii, PLANK if not lying else DARK, n=n)
    for t in (.12, .88):
        if not lying:
            cyl('Fassreif', x, y, z + t * h - .025, z + t * h + .025, r * .9 + .012, IRON, n=n, top=False)
        else:
            kit.tube('Fassreif', [(x - h / 2 + t * h - .025, y, z + r), (x - h / 2 + t * h + .025, y, z + r)], [r * .9 + .012] * 2, IRON, n=n)


def crate(x, y, z, s, rot=0, mat=PLANK):
    box('Kiste', (x, y, z + s[2] / 2), s, mat, rot=(0, 0, rot))
    a = math.radians(rot)
    for k in (-1, 1):
        ox, oy = math.cos(a) * k * s[0] * .45, math.sin(a) * k * s[0] * .45
        box('Kistenleiste', (x + ox, y + oy, z + s[2] / 2), (.06, s[1] + .02, s[2] + .02), DARK, rot=(0, 0, rot))


def stool(x, y, r=.2, h=.45):
    cyl('Hockersitz', x, y, h - .06, h, r, PLANK, n=10)
    for k in range(3):
        a = k * math.tau / 3 + .4
        rod('Hockerbein', (x + math.cos(a) * r * .6, y + math.sin(a) * r * .6, h - .06), (x + math.cos(a) * r * 1.0, y + math.sin(a) * r * 1.0, 0), .03, DARK, 5)


def cloth_drape(name, x, y, z, w, l, mat=CLOTH, axis='x', fold=.06):
    """A cloth hanging down over an edge: a strip of quads with a slight wave (sways with the wind if named so)."""
    rows = 5
    v = []
    for j in range(rows + 1):
        t = j / rows
        wav = fold * math.sin(t * 5.5)
        for u in (-w / 2, w / 2):
            v.append((x + u, y + wav, z - t * l) if axis == 'x' else (x + wav, y + u, z - t * l))
    f = [(2 * j, 2 * j + 1, 2 * j + 3, 2 * j + 2) for j in range(rows)]
    return mesh(name, v, f, mat)


def candle(x, y, z, h=.18):
    cyl('Kerze', x, y, z, z + h, .035, 'kerze', n=6)
    cyl('Kerzenflamme', x, y, z + h, z + h + .07, .02, 'fenster', r1=0, n=4)
    light('licht_kerze', (x, y, z + h + .04))


def grass(x, y, s=1.0, seed=0):
    """A tuft of grass: three crossed cards of the grass texture."""
    rng = Random(seed)
    for k in range(3):
        a = k * math.pi / 3 + rng.random() * .5
        dx, dy = math.cos(a) * .32 * s, math.sin(a) * .32 * s
        h = .42 * s * (0.8 + .4 * rng.random())
        card('Grasbueschel', [(x - dx, y - dy, 0), (x + dx, y + dy, 0), (x + dx, y + dy, h), (x - dx, y - dy, h)], 'gras_buschel')


# ------------------------------------------------------------------ architecture
def walls():
    """Wall modules from the floor plan: high walls of 3.4 m (scaled in height to 3.2-4.2 m), the low breastwalls
    of the rooms (1.1 m), piers for ends and corners."""
    for length in (1, 2, 4):
        start()
        L = float(length)
        span('Sockelschicht', -L / 2, -.55, 0, L / 2, .55, .45, QUADER)
        span('Mauerwerk', -L / 2, -.5, .45, L / 2, .5, 3.15, WALL)
        span('Mauerkrone', -L / 2, -.56, 3.15, L / 2, .56, 3.4, QUADER)
        finish(f'mauer_{length}m', note=f'Hohe Mauer, {length} m lang, 1 m dick, 3,4 m hoch; die Ausgestaltung skaliert die Hoehe auf die Mauer des Grundrisses (3,2-4,2 m).')
        start()
        span('Bruestung', -L / 2, -.5, 0, L / 2, .5, .95, WALL)
        span('Abdeckplatte', -L / 2, -.58, .95, L / 2, .58, 1.1, QUADER)
        finish(f'bruestung_{length}m', note=f'Niedrige Suedwand der Raeume (Bruestung bis 1,1 m), {length} m lang.')
    start()
    span('Pfeilersockel', -.7, -.7, 0, .7, .7, .5, QUADER, wear=.04)
    span('Pfeiler', -.62, -.62, .5, .62, .62, 3.4, QUADER, wear=.04)
    span('Pfeilerkappe', -.72, -.72, 3.4, .72, .72, 3.62, QUADER, wear=.03)
    finish('pfeiler', note='Pfeiler aus Quadern fuer Mauerenden, Ecken und Tuerwangen, 3,6 m.')


def door_arch():
    """D5: low slate arch with an open weathered wooden door, a flat threshold and a narrow wall lantern, as the frame of
    a 4 m door in a high wall (opening along X, wall along X, door leaf open against the wall)."""
    start()
    inner, outer, spring = 2.0, 2.7, 2.6
    for k in (-1, 1):   # the jambs stand on the wall ends beside the 4 m opening, they never narrow it
        x0, x1 = (inner, outer) if k > 0 else (-outer, -inner)
        span('Tuerwange', x0, -.6, 0, x1, .6, spring, QUADER, wear=.03)
    n = 9
    for i in range(n):
        a0, a1 = math.pi * i / n + .01, math.pi * (i + 1) / n - .01
        pts = [(r * math.cos(a), y, spring + .55 * r / inner * math.sin(a)) for y in (-.6, .6) for r, a in ((inner, a0), (outer, a0), (outer, a1), (inner, a1))]
        mesh('Bogenstein', pts, [(0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], QUADER)
    span('Bogenfuellung', -outer, -.5, 3.2, outer, .5, 3.4, WALL)
    span('Schwelle', -inner, -.62, 0, inner, .62, .06, QUADER)
    # the leaf (2 m) stands open, folded flat against the south face of the wall west of the opening: it never stands
    # in the way the floor plan leaves free
    box('Tuerblatt', (-3.0, -.7, 1.15), (2.0, .08, 2.3), PLANK)
    for z in (.4, 1.15, 1.9):
        box('Tuerband', (-3.0, -.76, z), (2.04, .03, .07), IRON)
    cyl('Tuerring', -3.7, -.78, 1.05, 1.1, .07, IRON, n=8)
    lantern(2.35, -.95, 1.9, .9)
    box('Laternenarm', (2.35, -.75, 2.42), (.04, .3, .04), IRON)
    finish('d5_tuerbogen', note='D5: Tuerbogen in einer hohen Wand (4 m Oeffnung entlang X), Tuer offen an der Wand, Schwelle, Wandlaterne.', limit=3000)


def boss_gate():
    """Frame of a gate of the upper court (6 m opening in a 3.6 m wall): two heavy piers and a lintel with a brass
    sign of the mountain; the iron portcullis waits above in its slot (closures: fallgitter_*)."""
    start()
    for k in (-1, 1):   # piers outside the 6 m opening, on the wall ends
        span('Torpfeiler', (3.0 if k > 0 else -4.6), -.8, 0, (4.6 if k > 0 else -3.0), .8, 4.4, QUADER, wear=.05)
        span('Pfeilerkappe', (2.9 if k > 0 else -4.7), -.9, 4.4, (4.7 if k > 0 else -2.9), .9, 4.65, QUADER, wear=.03)
        finial(k * 3.8, 0, 4.65, .22)
    span('Torsturz', -3.0, -.55, 3.7, 3.0, .55, 4.4, QUADER, wear=.03)
    span('Gitterschlitz', -2.9, -.08, 3.55, 2.9, .08, 3.7, IRON)
    for x in [i * .5 - 2.75 for i in range(12)]:
        cyl('Gitterspitze', x, 0, 3.25, 3.55, .05, IRON, r1=0, n=4)
    box('Wappenschild', (0, -.58, 4.05), (.9, .04, .55), BRASS)
    finish('torrahmen', note='Rahmen eines Tores des Oberen Hofs (6 m), Torsturz auf 3,7 m mit hochgezogenem Fallgitter. Rolle ueberhang (blendet um den Helden aus).')
    start()
    for k in (-1, 1):
        span('Torpfosten', (3.0 if k > 0 else -4.0), -.55, 0, (4.0 if k > 0 else -3.0), .55, 1.9, QUADER, wear=.04)
        finial(k * 3.5, 0, 1.9, .2)
    finish('torpfosten_sued', note='Pfosten des Suedtors des Oberen Hofs in der niedrigen Mauer (1,2 m), ohne Sturz.')


def portcullis(name, w, h, note, gaps=.42, bar=.07):
    start()
    n = int(w / gaps)
    for i in range(n + 1):
        x = -w / 2 + i * w / n
        box('Gitterstab', (x, 0, h / 2), (bar, bar, h), IRON)
    for z in [h * t for t in (.12, .45, .78, .98)]:
        box('Querriegel', (0, 0, z), (w, .1, .09), DARK if z < h * .9 else IRON)
    for x in (-w / 2, w / 2):
        box('Seitenschiene', (x, 0, h / 2), (.14, .14, h), IRON)
    finish(name, note=note)


def portcullises():
    portcullis('fallgitter', 6.0, 3.6, 'Fallgitter in einem geschlossenen Tor des Oberen Hofs (6 m x 3,6 m), Eisen und Holz.')
    portcullis('fallgitter_sued', 6.0, 2.2, 'Niedriges Fallgitter im Suedtor: durch die weiten Felder sieht man die Figur.', gaps=.6, bar=.06)
    start()
    for k in (-1, 1):
        span('Torturm', (2.6 if k > 0 else -4.2), -.8, 0, (4.2 if k > 0 else -2.6), .8, 2.2, QUADER, wear=.04)
        finial(k * 3.4, 0, 2.2, .24)
    n = 9
    for i in range(n + 1):
        x = -2.6 + i * 5.2 / n
        box('Gitterstab', (x, 0, .95), (.07, .07, 1.9), IRON)
    for z in (.3, 1.0, 1.75):
        box('Querriegel', (0, 0, z), (5.2, .1, .09), DARK)
    finish('aussentor', note='Aussentor im niedrigen Suedrand: zwei Pfosten und ein niedriges Fallgitter, durchsichtig, damit es den Helden am Start nicht verdeckt.')


def keep():
    """The keep north of the upper court (14 x 7.5 m on the plan, 9 m): massive tower with corner buttresses, slit
    windows lit warm, the great door under a banner of the mountain, crenellations and a low slate roof."""
    start()
    W, D, H = 14.0, 7.5, 9.0
    span('Bergfried Sockel', -W / 2, -D / 2, 0, W / 2, D / 2, .8, QUADER, wear=.05)
    span('Bergfried Mauer', -W / 2 + .2, -D / 2 + .2, .8, W / 2 - .2, D / 2 - .2, H, WALL)
    for sx in (-1, 1):
        for sy in (-1, 1):   # corner buttresses, 1.1 m, standing 0.2 m proud of both faces
            x0 = W / 2 - .9 if sx > 0 else -W / 2 - .2
            y0 = D / 2 - .9 if sy > 0 else -D / 2 - .2
            span('Eckstrebe', x0, y0, 0, x0 + 1.1, y0 + 1.1, H + .4, QUADER, wear=.05)
    span('Gesims', -W / 2 - .15, -D / 2 - .15, H - .35, W / 2 + .15, D / 2 + .15, H, QUADER)
    for i in range(11):
        x = -W / 2 + .4 + i * (W - .8) / 10
        span('Zinne', x - .35, -D / 2 - .1, H, x + .35, -D / 2 + .5, H + .9, QUADER)
    # low hip roof behind the battlement
    rh = 2.6
    v = [(-W / 2 + .7, -D / 2 + .9, H + .2), (W / 2 - .7, -D / 2 + .9, H + .2), (W / 2 - .7, D / 2 - .7, H + .2), (-W / 2 + .7, D / 2 - .7, H + .2),
         (-W / 2 + 3.5, 0, H + .2 + rh), (W / 2 - 3.5, 0, H + .2 + rh)]
    mesh('Bergfried Dach', v, [(0, 1, 5, 4), (1, 2, 5), (2, 3, 4, 5), (3, 0, 4)], ROOF)
    # great door: arch of dressed stone, dark wood with iron
    span('Torrahmen', -1.9, -D / 2 - .25, .8, 1.9, -D / 2 + .1, 4.6, QUADER, wear=.03)
    span('Tor', -1.4, -D / 2 - .3, .8, 1.4, -D / 2 - .2, 4.0, PLANK)
    for z in (1.4, 2.4, 3.4):
        span('Torband', -1.42, -D / 2 - .36, z, 1.42, -D / 2 - .3, z + .1, IRON)
    span('Stufe', -2.4, -D / 2 - 1.0, 0, 2.4, -D / 2, .4, QUADER, wear=.03)
    span('Stufe', -2.1, -D / 2 - .5, .4, 2.1, -D / 2, .8, QUADER, wear=.03)
    # banner of the mountain over the door
    b = card('Banner Bergfried', [(-1.1, -D / 2 - .32, 4.9), (1.1, -D / 2 - .32, 4.9), (1.1, -D / 2 - .32, 8.3), (-1.1, -D / 2 - .32, 8.3)], BANNER)
    box('Bannerstange', (0, -D / 2 - .36, 8.35), (2.6, .07, .07), BRASS)
    # slit windows, lit
    for x in (-4.8, -2.9, 2.9, 4.8):
        span('Fensterlaibung', x - .3, -D / 2 - .12, 5.2, x + .3, -D / 2 + .05, 7.0, QUADER)
        span('Fenster', x - .16, -D / 2 - .14, 5.4, x + .16, -D / 2 - .12, 6.8, 'fenster')
    for x in (-5.5, 5.5):
        span('Fensterlaibung', x - .3, -D / 2 - .12, 2.0, x + .3, -D / 2 + .05, 3.4, QUADER)
        span('Fenster', x - .16, -D / 2 - .14, 2.2, x + .16, -D / 2 - .12, 3.2, 'fenster')
    for x in (-3.1, 3.1):
        lantern(x, -D / 2 - .45, 3.2, 1.2)
        box('Laternenarm', (x, -D / 2 - .3, 3.85), (.05, .35, .05), IRON)
    finish('bergfried', note='Bergfried am Nordrand des Oberen Hofs (Grundriss 14 x 7,5 m, 9 m, mit Dach 11,8 m): Schaustueck des Bossplatzes.', limit=6000)


def tower():
    """Round tower of the gatehouse (r 1.5 m, 5 m) with a conical slate roof, arrow slits, a brass finial."""
    start()
    cyl('Turmsockel', 0, 0, 0, .6, 1.62, QUADER, n=16)
    cyl('Turm', 0, 0, .6, 5.0, 1.5, WALL, n=16)
    cyl('Turmgesims', 0, 0, 4.85, 5.1, 1.66, QUADER, n=16)
    cyl('Turmdach', 0, 0, 5.1, 7.9, 1.85, ROOF, r1=0, n=16)
    finial(0, 0, 7.85, .2)
    for a in (-90, -30, -150, 90):
        r = math.radians(a)
        x, y = math.cos(r) * 1.49, math.sin(r) * 1.49
        box('Schiessscharte', (x, y, 3.2), (.14, .14, .9), 'holz_dunkel', rot=(0, 0, a))
    finish('turm', note='Runder Torturm (r 1,5 m, Mauer 5 m, Dach bis 7,9 m).')


def outer_walls():
    """The rim of the castle: the high outer wall (6 m, crenellated) in the west and at the store, the parapet of the
    wall walk (1.4 m) over the valley in the east and south, the rock of the mountain (7 m) in the north."""
    start()
    span('Ringmauer', -2.0, -1.0, 0, 2.0, 1.0, 5.4, WALL)
    span('Ringmauersockel', -2.0, -1.1, 0, 2.0, 1.1, .6, QUADER)
    span('Wehrgang', -2.0, -1.15, 5.2, 2.0, 1.15, 5.4, QUADER)
    for x in (-1.4, 0.0, 1.4):
        span('Zinne', x - .38, .45, 5.4, x + .38, 1.15, 6.3, QUADER)
    finish('ringmauer', note='Hohe Ringmauer, 4 m lang (entlang X), 2 m dick, 6,3 m mit Zinnen auf der Feldseite (+Y).')
    start()
    span('Bruestungsmauer', -2.0, -.5, 0, 2.0, .5, 1.0, WALL)
    span('Abdeckung', -2.0, -.58, 1.0, 2.0, .58, 1.12, QUADER)
    for x in (-1.3, 0.0, 1.3):
        span('Zinne', x - .32, -.5, 1.12, x + .32, .5, 1.45, QUADER)
    finish('wehrmauer', note='Bruestung des Wehrgangs ueber dem Nebeltal, 4 m, 1,45 m mit niedrigen Zinnen.')
    for k, seed in ((1, 11), (2, 12)):
        start()
        rng = Random(seed)
        # a face of slate plates stepping back: blocks of rock, each a little turned
        for i in range(7):
            x = -4 + i * 8 / 6 + rng.uniform(-.3, .3)
            h = rng.uniform(5.5, 7.4)
            box('Felsplatte', (x, rng.uniform(-.4, .4), h / 2), (rng.uniform(1.8, 2.6), rng.uniform(2.6, 3.4), h), ROCK, rot=(rng.uniform(-6, 6), rng.uniform(-6, 6), rng.uniform(-14, 14)))
        for i in range(4):
            rock('Felsbrocken', (-3.5 + i * 2.3 + rng.uniform(-.4, .4), -1.6, 0), (rng.uniform(.6, 1.1), rng.uniform(.5, .8), rng.uniform(.4, .8)), seed * 10 + i)
        for i in range(5):
            grass(-3.6 + i * 1.8 + rng.uniform(-.3, .3), -1.9 + rng.uniform(-.2, .2), 1.1, seed * 20 + i)
        finish(f'fels_nord_{k}', note='Fels des Berges am Nordrand (8 m breit, bis 7,4 m), aus Schieferplatten, Brocken und Gras davor.', limit=3000)


def abyss():
    """What lies below the rim: a cliff of slate falling into the valley, and the sea of mist far below."""
    start()
    rng = Random(21)
    for i in range(6):
        x = -4 + i * 1.6 + rng.uniform(-.2, .2)
        top = rng.uniform(-.1, .05)
        h = rng.uniform(10, 16)
        box('Klippenplatte', (x, rng.uniform(.2, 1.4), top - h / 2), (rng.uniform(1.8, 2.6), rng.uniform(1.6, 2.4), h), ROCK,
            rot=(rng.uniform(-8, 8), rng.uniform(-5, 5), rng.uniform(-10, 10)))
    finish('klippe', ground=False, block=False, note='Klippe unter dem Rand: Schieferplatten von 0 bis -16 m, Feldseite +Y (ins Tal), 8 m breit.')
    start()
    plane = mesh('Nebelmeer', [(-60, -60, 0), (60, -60, 0), (60, 60, 0), (-60, 60, 0)], [(0, 1, 2, 3)], 'nebelmeer')
    uv = plane.data.uv_layers.active.data
    for loop in plane.data.loops:
        c = plane.data.vertices[loop.vertex_index].co
        uv[loop.index].uv = (c.x / 40, c.y / 40)
    for i in range(14):
        blob('Nebelballen', (RNG.uniform(-50, 50), RNG.uniform(-50, 50), RNG.uniform(.5, 2.5)), RNG.uniform(3, 6), 'nebelmeer', 1, (1.6, 1.2, .35))
    finish('nebelmeer', ground=False, block=False, note='Nebelmeer im Tal, 120 x 120 m, mit Nebelballen; die Ausgestaltung setzt es tief unter den Rand.', limit=3000)


def lantern_post():
    start()
    span('Pfahlfuss', -.25, -.25, 0, .25, .25, .3, QUADER)
    box('Pfahl', (0, 0, 1.3), (.16, .16, 2.0), DARK)
    box('Ausleger', (0, -.3, 2.25), (.08, .7, .08), IRON)
    lantern(0, -.6, 1.62, 1.0)
    rod('Kette', (0, -.6, 2.22), (0, -.6, 2.14), .015, IRON, 4)
    finish('laternenpfahl', note='Laternenpfahl des Wehrgangs (2,4 m), Laterne nach Sueden.')
    # a lantern on an iron arm for the inner faces of walls (gatehouse, rooms): its plate on the wall face (y = 0, the
    # wall behind on +Y), modelled at its height on the wall, so it does not sit on the floor
    start()
    box('Wandplatte', (0, .03, 2.6), (.24, .06, .42), IRON)
    box('Laternenarm', (0, -.24, 2.74), (.05, .5, .05), IRON)
    rod('Kette', (0, -.46, 2.72), (0, -.46, 2.62), .015, IRON, 4)
    lantern(0, -.46, 2.02, 1.0)
    finish('wandlaterne', ground=False, block=False, note='Wandlaterne an einem Eisenarm (Platte an der Wand, Wand auf +Y, Laterne auf 2 m); Laternenlicht.')


def wall_banner():
    start()
    box('Bannerstange', (0, -.1, 3.0), (1.3, .06, .06), BRASS)
    for k in (-1, 1):
        cyl('Stangenknauf', k * .68, -.1, 2.97, 3.03, .05, BRASS, n=6)
    b = cloth_drape('Banner', 0, -.14, 2.97, 1.1, 2.2, BANNER, fold=.04)
    quad_uv(b, 0, 0, 1, 1, 'xz')
    finish('wandbanner', block=False, sway=('Banner',), note='Banner der Burg an einer Wand (1,1 x 2,2 m), schwingt; Rueckseite an der Wand (+Y).')


def decals():
    for name, size in (('moos', 2.4), ('risse', 2.0), ('stroh', 2.2), ('laub', 2.4), ('russ', 2.0), ('splitt', 2.0)):
        start()
        s = size / 2
        card(f'Bodenbelag {name}', [(-s, -s, .012), (s, -s, .012), (s, s, .012), (-s, s, .012)], f'decal_{name}')
        finish(f'decal_{name}', block=False, ground=False, note=f'Flacher Bodenbelag ({name}), {size} m, wird ueber den Boden gemischt.')
    start()
    for i in range(5):
        grass(RNG.uniform(-.7, .7), RNG.uniform(-.5, .5), RNG.uniform(.8, 1.2), 90 + i)
    finish('grasbueschel', block=False, sway=('Grasbueschel',), note='Grasbueschel am Fuss von Mauern und Felsen (1,4 m Flaeche).')


# ------------------------------------------------------------------ A · courtyard
def a1_birches():
    """A1: two little wind-bent silver birches beside low slate boulders and tufted grass."""
    start()
    for k, (bx, by, h, lean) in enumerate(((-.6, .2, 4.6, .9), (.5, -.3, 3.6, .7))):
        pts = [(bx + lean * (t ** 1.6) * 1.2, by + .1 * t, t * h) for t in (0, .25, .5, .75, 1.0)]
        kit.tube('Birkenstamm', pts, [.16, .13, .1, .07, .04], 'birke_rinde', n=7)
        # two side branches bent east, then the crown in clumps along them
        for j, t in enumerate((.55, .78)):
            p0 = Vector(pts[2 if j == 0 else 3])
            p1 = p0 + Vector((.9 + .3 * j, (-1) ** j * .4, .5))
            kit.tube('Birkenast', [tuple(p0), tuple(p1)], [.05, .02], 'birke_rinde', n=5)
        top = Vector(pts[-1])
        for c in range(6):
            off = Vector((RNG.uniform(-.4, 1.4), RNG.uniform(-.6, .6), RNG.uniform(-1.4, .3)))
            blob('Birkenkrone', tuple(top + off), RNG.uniform(.55, .85), 'birke_laub', 1, (1.3, 1.0, .8))
    rock('Schieferbrocken', (.9, .5, 0), (.75, .55, .5), 31, QUADER)
    rock('Schieferbrocken', (1.5, -.2, 0), (.45, .4, .3), 32, QUADER)
    rock('Schieferbrocken', (-1.2, -.6, 0), (.4, .35, .25), 33, QUADER)
    for i in range(6):
        grass(RNG.uniform(-1.4, 1.6), RNG.uniform(-1.0, 1.0), RNG.uniform(.9, 1.3), 40 + i)
    finish('a1_windbirken', sway=('Birkenkrone', 'Birkenast', 'Grasbueschel'), note='A1: zwei windgebeugte Birken (bis 5 m) mit Schieferbrocken und Gras; Kronen schwingen.', limit=5000)


def a3_well():
    """A3: round grey masonry well with a peaked slate roof, wood crank and a hanging bucket."""
    start()
    ring_wall('Brunnenmauer', 0, 0, 0, .9, 1.15, .82, QUADER, 18)
    ring_wall('Brunnenkranz', 0, 0, .9, 1.02, 1.22, .78, QUADER, 18)
    disc('Brunnenwasser', 0, 0, .35, .82, 'wasser', 18)
    for k in (-1, 1):
        box('Brunnenpfosten', (k * 1.0, 0, 1.6), (.16, .16, 2.2), WOOD)
        rod('Strebe', (k * 1.0, -.08, 2.4), (k * .55, -.08, 2.72), .05, WOOD, 5)
    rod('Kurbelwelle', (-1.1, 0, 1.9), (1.25, 0, 1.9), .07, WOOD, 8)
    kit.tube('Seilwicklung', [(-.35, 0, 1.9), (.35, 0, 1.9)], [.13, .13], 'seil', n=10)
    rod('Kurbel', (1.25, 0, 1.9), (1.25, -.05, 1.62), .03, IRON, 5)
    rod('Kurbelgriff', (1.25, -.05, 1.62), (1.45, -.05, 1.62), .03, BRASS, 5)
    rod('Seil', (0, 0, 1.78), (0, 0, 1.25), .015, 'seil', 4)
    bucket(0, 0, .95, .17, .28, water=False)
    # peaked roof of slate over a ridge beam
    rv = [(-1.35, -1.0, 2.55), (1.35, -1.0, 2.55), (1.35, 0, 3.2), (-1.35, 0, 3.2), (-1.35, 1.0, 2.55), (1.35, 1.0, 2.55)]
    mesh('Brunnendach', rv, [(0, 1, 2, 3), (3, 2, 5, 4)], ROOF)
    rod('Firstbalken', (-1.4, 0, 3.22), (1.4, 0, 3.22), .06, WOOD, 5)
    box('Giebelzier', (0, -1.0, 2.75), (.25, .04, .3), BRASS)
    finish('a3_ziehbrunnen', note='A3: Ziehbrunnen aus grauem Mauerwerk mit Schieferdach, Kurbel und Eimer (Grundriss r 1,3 m, 3,2 m).', limit=3000)


def a4_trough():
    """A4: long shallow stone trough with two posts with brass caps and iron rings, two wooden buckets."""
    start()
    span('Trogwand', -1.3, -.5, 0, 1.3, -.32, .7, QUADER)
    span('Trogwand', -1.3, .32, 0, 1.3, .5, .7, QUADER)
    span('Trogwand', -1.3, -.32, 0, -1.12, .32, .7, QUADER)
    span('Trogwand', 1.12, -.32, 0, 1.3, .32, .7, QUADER)
    span('Trogboden', -1.12, -.32, 0, 1.12, .32, .2, QUADER)
    span('Trogwasser', -1.12, -.32, .55, 1.12, .32, .56, 'wasser')
    for k in (-1, 1):
        post(k * 1.5, 0, 0, 1.25, .2)
        cyl('Eisenring', k * 1.5, -.12, .9, .95, .1, IRON, n=8, top=False)
    bucket(.6, -.85, 0, .18, .3)
    bucket(1.0, -.7, 0, .16, .28)
    finish('a4_traenke', note='A4: Pferdetraenke aus Schiefer mit zwei Pfosten und zwei Eimern (2,8 x 1,2 m).')


def a5_brazier():
    """A5: squat wrought iron basket with warm glowing coals on three curled legs, two slate seats."""
    start()
    for k in range(3):
        a = k * math.tau / 3 + .3
        kit.tube('Korbbein', [(math.cos(a) * .42, math.sin(a) * .42, 0), (math.cos(a) * .3, math.sin(a) * .3, .3), (math.cos(a) * .28, math.sin(a) * .28, .55)], [.035, .03, .03], IRON, n=5)
    cyl('Korbboden', 0, 0, .52, .58, .3, IRON, n=12)
    for k in range(10):
        a = k * math.tau / 10
        rod('Korbstab', (math.cos(a) * .3, math.sin(a) * .3, .55), (math.cos(a) * .42, math.sin(a) * .42, 1.0), .022, IRON, 4)
    cyl('Korbreif', 0, 0, .72, .76, .36, IRON, n=12, top=False)
    cyl('Korbreif', 0, 0, .96, 1.0, .42, IRON, n=12, top=False)
    blob('Glut', (0, 0, .72), .3, 'glut', 1, (1, 1, .45))
    light('licht_feuer', (0, 0, .95))
    for k in (-1, 1):
        rock('Schiefersitz', (k * 1.05, -.25, 0), (.42, .3, .38), 50 + k, QUADER)
    finish('a5_feuerkorb', note='A5: Feuerkorb aus Schmiedeeisen mit Glut und zwei Schiefersitzen; Feuerlicht und Flamme.')
    # the two fire bowls on their sockets before the keep (floor plan: circles of r 0.5 m, 1.3 m): narrower than the
    # brazier with its seats, the light at the height of the embers
    start()
    cyl('Schalensockel', 0, 0, 0, .25, .5, QUADER, n=10)
    cyl('Schalensaeule', 0, 0, .25, .95, .34, QUADER, n=10)
    cyl('Schalenfuss', 0, 0, .95, 1.05, .3, IRON, n=10)
    cyl('Feuerschale', 0, 0, 1.05, 1.3, .3, IRON, n=12, r1=.5, top=False)
    blob('Glut', (0, 0, 1.24), .36, 'glut', 1, (1, 1, .4))
    for k in range(4):
        a = k * math.tau / 4 + .4
        box('Schalenspange', (math.cos(a) * .44, math.sin(a) * .44, 1.18), (.06, .06, .18), BRASS)
    light('licht_feuer', (0, 0, 1.4))
    finish('feuerschale_hof', note='Feuerschale auf einem Quadersockel (r 0,5 m, 1,3 m) vor dem Bergfried; Feuerlicht und Flamme.')


def a8_drying_rack():
    """A8: compact timber drying rack with two worn muted indigo cloaks swaying, boots at the foot."""
    start()
    for k in (-1, 1):
        rod('Bockbein', (k * 1.15, -.45, 0), (k * 1.05, 0, 1.75), .06, WOOD, 6)
        rod('Bockbein', (k * 1.15, .45, 0), (k * 1.05, 0, 1.75), .06, WOOD, 6)
        rod('Querholz', (k * 1.12, -.3, .5), (k * 1.12, .3, .5), .04, WOOD, 5)
        finial(k * 1.05, 0, 1.82, .1)
    rod('Stange', (-1.3, 0, 1.75), (1.3, 0, 1.75), .05, WOOD, 6)
    for x in (-.5, .45):
        c = cloth_drape('Umhang', x, 0, 1.72, .75, 1.1, CLOTH, fold=.08)
        cyl('Haken', x, 0, 1.72, 1.82, .04, BRASS, n=5)
    for x in (-.2, .05):
        box('Stiefel', (x, -.15, .18), (.14, .26, .36), 'holz_dunkel')
        box('Stiefelspitze', (x, -.3, .06), (.14, .14, .12), 'holz_dunkel')
    finish('a8_trockengestell', sway=('Umhang',), note='A8: Trockengestell mit zwei indigofarbenen Umhaengen (schwingen) und Stiefeln.')


def a9_rain_barrels():
    """A9: two rain barrels with an overflow pipe against a sliver of slate wall."""
    start()
    span('Mauerstueck', -.7, .3, 0, .7, .75, 2.0, WALL)
    span('Mauerkrone', -.75, .25, 2.0, .75, .8, 2.15, QUADER)
    barrel(-.35, -.15, .25, .38, .95)
    span('Fasssockel', -.75, -.55, 0, .05, .25, .25, QUADER)
    barrel(.4, -.3, 0, .33, .8)
    kit.tube('Fallrohr', [(-.35, .25, 2.05), (-.35, .2, 1.6), (-.35, -.1, 1.35)], [.06, .06, .06], BRASS, n=6)
    kit.tube('Ueberlauf', [(-.05, -.15, 1.05), (.25, -.2, 1.1), (.4, -.3, .9)], [.04, .04, .04], BRASS, n=5)
    for x, y, z in ((-.35, -.52, .45), (.4, -.62, .15)):
        box('Zapfhahn', (x, y, z), (.06, .1, .06), BRASS)
    disc('Regenwasser', .4, -.3, .78, .3, 'wasser', 12)
    finish('a9_regenfaesser', note='A9: zwei Regenfaesser mit Ueberlaufrohr an einem Mauerstueck (Mauer +Y).')


# ------------------------------------------------------------------ B · guard
def b1_spear_rack():
    """B1: rack of spears with a kite shield and a round shield leaning on it."""
    start()
    for k in (-1, 1):
        post(k * 1.0, .1, 0, 1.75, .14)
        box('Fuss', (k * 1.0, .1, .06), (.4, .5, .12), WOOD)
    for z in (.55, 1.25):
        box('Querlatte', (0, .1, z), (2.0, .1, .1), WOOD)
    for i in range(5):
        x = -.7 + i * .35
        rod('Speerschaft', (x, .1, .05), (x, .1, 2.05), .025, DARK, 5)
        cyl('Speerspitze', x, .1, 2.05, 2.35, .05, IRON, r1=0, n=4)
    mesh('Wappenschild', [(-.75, -.22, 1.0), (-.15, -.22, 1.0), (-.25, -.16, .45), (-.45, -.13, .1), (-.65, -.16, .45)], [(0, 1, 2, 3, 4)], CLOTH)
    box('Schildrand', (-.45, -.23, 1.0), (.62, .04, .05), BRASS)
    kit.tube('Rundschild', [(.45, -.22, .48), (.45, -.17, .48)], [.42, .42], WOOD, n=14)
    blob('Schildbuckel', (.45, -.25, .48), .09, BRASS, 1, (1, .6, 1))
    finish('b1_speerstaender', note='B1: Speerstaender mit fuenf Speeren, Wappen- und Rundschild (2,2 x 1 m, 2,35 m).')


def table(w, d, h, top=PLANK, legs=WOOD, cx=0, cy=0, thick=.1):
    span('Tischplatte', cx - w / 2, cy - d / 2, h - thick, cx + w / 2, cy + d / 2, h, top)
    for sx in (-1, 1):
        for sy in (-1, 1):
            box('Tischbein', (cx + sx * (w / 2 - .15), cy + sy * (d / 2 - .12), (h - thick) / 2), (.12, .12, h - thick), legs)
    for sy in (-1, 1):
        box('Zarge', (cx, cy + sy * (d / 2 - .12), h - thick - .06), (w - .3, .06, .1), legs)


def b2_weapon_bench():
    """B2: sturdy bench with sheathed swords, a whetstone, a cloth and a brass kettle."""
    start()
    table(2.4, .9, .85)
    for sx in (-1, 1):
        plate(sx * 1.2, -.45, .8, .12, .1)
    for i, (x, a) in enumerate(((-.3, 8), (.2, -6))):
        box('Schwertscheide', (x, -.05 + i * .2, .89), (1.3, .1, .06), DARK, rot=(0, 0, a))
        box('Parierstange', (x - .66, -.05 + i * .2, .9), (.06, .3, .05), BRASS, rot=(0, 0, a))
        box('Griff', (x - .78, -.05 + i * .2, .9), (.22, .05, .05), DARK, rot=(0, 0, a))
    box('Wetzstein', (.75, .2, .88), (.22, .08, .05), QUADER)
    c = cloth_drape('Tuch', -.5, -.47, .86, .5, .55, 'leinen', fold=.03)
    cyl('Kessel', .85, -.1, .85, 1.05, .14, BRASS, r1=.1, n=10)
    rod('Kesselschnabel', (.97, -.1, .95), (1.1, -.1, 1.04), .025, BRASS, 4)
    finish('b2_waffenbank', note='B2: Waffenbank mit zwei Schwertern, Wetzstein, Tuch und Messingkessel (2,6 x 1 m).')


def b3_armor():
    """B3: armour on a cross stand, a helmet on a pole with a plume, a stack of quilted blankets."""
    start()
    box('Standfuss', (0, 0, .06), (.7, .12, .12), WOOD)
    box('Standfuss', (0, 0, .06), (.12, .7, .12), WOOD)
    box('Staender', (0, 0, .7), (.1, .1, 1.3), WOOD)
    cyl('Brustpanzer', 0, 0, .9, 1.55, .26, IRON, r1=.32, n=10)
    blob('Schulterstueck', (-.36, 0, 1.5), .16, IRON, 1, (1.2, 1, .8))
    blob('Schulterstueck', (.36, 0, 1.5), .16, IRON, 1, (1.2, 1, .8))
    cyl('Halskragen', 0, 0, 1.55, 1.68, .14, IRON, n=8)
    span('Waffenrock', -.22, -.28, .45, .22, -.24, .95, CLOTH)
    box('Guertel', (0, -.27, .92), (.56, .05, .07), DARK)
    box('Wappen', (0, -.3, 1.25), (.18, .03, .18), BRASS)
    box('Helmstange', (.75, .15, .85), (.06, .06, 1.7), WOOD)
    blob('Helm', (.75, .15, 1.78), .17, IRON, 1, (1, 1, 1.15))
    card('Helmbusch', [(.75, .1, 1.92), (.75, .3, 1.92), (.78, .45, 1.6), (.75, .25, 1.65)], CLOTH)
    for i in range(4):
        span('Decke', .45, -.45 + i * .02, .08 + i * .13, 1.05, .05 + i * .02, .2 + i * .13, CLOTH)
    finish('b3_ruestung', note='B3: Ruestung auf dem Staender, Helm mit Busch, Deckenstapel (r 0,7 m, 1,9 m).')


def b4_dummy():
    """B4: straw training dummy on a cross stand in an indigo tunic, a straw target on an easel."""
    start()
    box('Kreuzfuss', (0, 0, .06), (.8, .12, .12), WOOD)
    box('Kreuzfuss', (0, 0, .06), (.12, .8, .12), WOOD)
    box('Pfahl', (0, 0, .7), (.1, .1, 1.3), WOOD)
    cyl('Strohkoerper', 0, 0, .7, 1.45, .2, 'stroh', r1=.24, n=10)
    blob('Strohkopf', (0, 0, 1.65), .16, 'stroh', 1, (1, 1, 1.2))
    rod('Strohbuendel', (-.62, 0, 1.38), (.62, 0, 1.38), .08, 'stroh', 7)
    span('Uebungsrock', -.25, -.25, .75, .25, -.2, 1.35, CLOTH)
    cyl('Strick', 0, 0, 1.05, 1.1, .22, 'seil', n=10, top=False)
    for k in (-1, 1):
        rod('Staffelbein', (1.05 + k * .3, .25, 0), (1.05, -.05, 1.15), .04, WOOD, 5)
    rod('Staffelbein', (1.05, .45, 0), (1.05, .1, 1.1), .04, WOOD, 5)
    t = kit.tube('Zielscheibe', [(1.05, -.12, .85), (1.05, -.05, .85)], [.42, .42], 'stroh', n=16)
    for r, m in ((.3, CLOTH), (.12, 'keramik')):
        disc('Zielring', 1.05, -.13, .85, r, m, 14)
    for o in kit.CURRENT[-2:]:
        for v in o.data.vertices:
            y, z = v.co.y, v.co.z
            v.co.y, v.co.z = -.13, .85 + (y + .13)  # turn the discs to face south
    finish('b4_uebungspuppe', note='B4: Strohpuppe im Waffenrock und Zielscheibe auf dem Gestell (r 0,9 m, 1,8 m).')


def b8_bow_rack():
    """B8: rack of bows, two leather quivers of arrows, a small iron-bound chest."""
    start()
    for k in (-1, 1):
        post(k * .75 - .35, .1, 0, 1.55, .12)
    for z in (.35, 1.35):
        box('Querlatte', (-.35, .1, z), (1.6, .1, .08), WOOD)
    for i in range(4):
        x = -.9 + i * .37
        pts = [(x + .12 * math.sin(t * math.pi), -.02, .2 + t * 1.45) for t in (0, .25, .5, .75, 1.0)]
        kit.tube('Bogen', pts, [.025, .03, .035, .03, .025], 'holz_dunkel', n=5)
        rod('Sehne', (x, -.02, .2), (x, -.02, 1.65), .006, 'leinen', 3)
    for x in (.75, 1.05):
        cyl('Koecher', x, .05, 0, .9, .13, 'holz_dunkel', r1=.15, n=8)
        for j in range(5):
            rod('Pfeil', (x + (j - 2) * .03, .05, .5), (x + (j - 2) * .05, .05 + (j % 2) * .04, 1.15), .012, WOOD, 3)
            box('Befiederung', (x + (j - 2) * .05, .05, 1.12), (.03, .05, .1), 'leinen')
    span('Truhe', .55, -.65, 0, 1.25, -.2, .45, PLANK)
    span('Truhendeckel', .53, -.67, .45, 1.27, -.18, .55, DARK)
    for x in (.62, 1.18):
        box('Truhenband', (x, -.43, .28), (.05, .5, .56), IRON)
    box('Schloss', (.9, -.69, .42), (.12, .03, .14), BRASS)
    finish('b8_bogenstaender', note='B8: Bogenstaender mit vier Boegen, zwei Koecher, beschlagene Truhe (2,6 x 1,2 m).')


def b9_winch():
    """B9: heavy rope winch of the gatehouse: dark timber frame with iron plates, drum of rope, gear and crank."""
    start()
    for k in (-1, 1):
        span('Rahmenbalken', k * .85 - .12, -.8, 0, k * .85 + .12, .8, .25, DARK)
        span('Bock', k * .85 - .1, -.12, .25, k * .85 + .1, .12, 1.35, DARK)
        rod('Strebe', (k * .85, -.7, .25), (k * .85, -.05, 1.15), .06, DARK, 5)
        rod('Strebe', (k * .85, .7, .25), (k * .85, .05, 1.15), .06, DARK, 5)
        finial(k * .85, 0, 1.35, .12)
        box('Eisenplatte', (k * .97, 0, 1.0), (.03, .3, .3), IRON)
    rod('Trommelachse', (-1.05, 0, 1.0), (1.05, 0, 1.0), .06, IRON, 8)
    kit.tube('Seiltrommel', [(-.65, 0, 1.0), (.65, 0, 1.0)], [.32, .32], 'seil', n=14)
    for x in (-.68, .68):
        kit.tube('Trommelscheibe', [(x - .03, 0, 1.0), (x + .03, 0, 1.0)], [.4, .4], DARK, n=14)
    kit.tube('Zahnrad', [(-1.12, 0, 1.0), (-1.04, 0, 1.0)], [.38, .38], IRON, n=16)
    rod('Kurbel', (1.05, 0, 1.0), (1.12, 0, .62), .04, IRON, 5)
    rod('Kurbelgriff', (1.12, 0, .62), (1.38, 0, .62), .045, WOOD, 6)
    finish('b9_seilwinde', note='B9: Seilwinde des Torhauses (2 x 1,8 m, 1,45 m).')


# ------------------------------------------------------------------ C · rooms
def c1_bunk():
    """C1: bunk bed with quilted indigo blankets, linen pillows, a ladder and a small chest at the foot.
    Long side along X (the plan turns it)."""
    start()
    for sx in (-1, 1):
        for sy in (-1, 1):
            post(sx * 1.05, sy * .5, 0, 1.85, .12)
    for z in (.35, 1.25):
        for sy in (-1, 1):
            box('Bettholm', (0, sy * .5, z), (2.1, .08, .14), WOOD)
        span('Liegeflaeche', -1.0, -.46, z + .06, 1.0, .46, z + .1, PLANK)
        span('Decke', -.55, -.48, z + .1, 1.0, .48, z + .24, CLOTH)
        span('Kissen', -.98, -.38, z + .1, -.6, .38, z + .26, 'leinen')
        box('Deckenstreifen', (.2, -.485, z + .2), (1.4, .02, .04), BRASS)
    for z in (.55, .85, 1.15, 1.45):
        box('Leitersprosse', (.75, -.62, z), (.36, .05, .05), WOOD)
    for k in (-1, 1):
        rod('Leiterholm', (.75 + k * .2, -.75, 0), (.75 + k * .2, -.52, 1.6), .03, WOOD, 4)
    span('Fusstruhe', -1.0, -.95, 0, -.45, -.6, .38, PLANK)
    span('Truhendeckel', -1.02, -.97, .38, -.43, -.58, .45, DARK)
    b = cloth_drape('Bettbanner', -1.12, -.2, 1.6, .5, .8, BANNER, axis='y', fold=.0)
    quad_uv(b, 0, 0, 1, 1, 'yz')
    finish('c1_etagenbett', note='C1: Etagenbett mit Decken, Kissen, Leiter und Truhe; lange Seite entlang X (2,4 x 1,2 m, 1,9 m).')


def c3_table():
    """C3: long trestle table with a bench, three bowls, a brass jug and an indigo runner."""
    start()
    span('Tischplatte', -1.6, -.45, .72, 1.6, .45, .82, PLANK)
    for k in (-1, 1):
        span('Bockfuss', k * 1.25 - .08, -.4, 0, k * 1.25 + .08, .4, .12, WOOD)
        span('Bockstuetze', k * 1.25 - .07, -.08, .12, k * 1.25 + .07, .08, .72, WOOD)
    span('Laengsholm', -1.2, -.05, .32, 1.2, .05, .42, WOOD)
    span('Sitzbank', -1.4, -.95, .38, 1.4, -.65, .46, PLANK)
    for x in (-1.1, 0, 1.1):
        span('Bankbein', x - .06, -.9, 0, x + .06, -.7, .38, WOOD)
    span('Tischlaeufer', -.3, -.46, .82, .3, .46, .83, CLOTH)
    c = cloth_drape('Laeuferende', 0, -.47, .83, .6, .25, CLOTH, fold=.0)
    for x in (-.9, -.45, .55):
        cyl('Schale', x, .05, .82, .9, .07, 'keramik', r1=.12, n=10, top=False)
    cyl('Krug', 1.1, .15, .82, 1.08, .09, BRASS, r1=.06, n=10)
    rod('Henkel', (1.19, .15, 1.0), (1.22, .15, .9), .02, BRASS, 4)
    finish('c3_esstisch', note='C3: langer Esstisch mit Bank, Schalen, Krug und Laeufer (3,4 x 2 m).')


def c4_desk():
    """C4: writing desk with a slanted top, drawers, map and scrolls, a candle, a stool. Front to -Y."""
    start()
    span('Pultkorpus', -.5, -.3, 0, .5, .35, .75, PLANK)
    for x in (-.25, .25):
        span('Schublade', x - .2, -.32, .45, x + .2, -.3, .62, DARK)
        box('Knauf', (x, -.34, .53), (.05, .03, .05), BRASS)
    mesh('Schreibflaeche', [(-.55, -.35, .8), (.55, -.35, .8), (.55, .38, 1.05), (-.55, .38, 1.05)], [(0, 1, 2, 3)], PLANK)
    span('Pultkante', -.55, .3, .75, .55, .4, 1.1, WOOD)
    card('Karte', [(-.35, -.25, .835), (.15, -.25, .835), (.15, .2, .99), (-.35, .2, .99)], 'leinen')
    for x in (.3, .38):
        rod('Schriftrolle', (x, -.2, .9), (x, .15, 1.0), .035, 'leinen', 6)
    candle(.42, .3, 1.1)
    cyl('Leuchter', .42, .3, 1.05, 1.1, .06, BRASS, n=6)
    b = cloth_drape('Pultbanner', -.56, 0, .74, .4, .5, BANNER, axis='y', fold=.0)
    quad_uv(b, 0, 0, 1, 1, 'yz')
    stool(0, -.7, .18, .45)
    finish('c4_schreibpult', note='C4: Schreibpult mit Karte, Rollen, Kerze und Hocker (Kerzenlicht).')


def c5_fireplace():
    """C5: slate fireplace with an arched opening, a warm fire on a grate, a banner over the mantel, fire irons and a
    bench before it. Back against the wall (+Y)."""
    start()
    span('Kaminsockel', -1.6, -.3, 0, 1.6, .75, .25, QUADER)
    for k in (-1, 1):
        span('Kaminwange', k * 1.05 - .5 if k > 0 else -1.55, -.25, .25, k * 1.05 + .5 if k > 0 else -.55, .75, 1.55, WALL)
    n = 7
    for i in range(n):
        a0, a1 = math.pi * i / n + .01, math.pi * (i + 1) / n - .01
        pts = [(r * math.cos(a), y, 1.15 + .4 * r / .55 * math.sin(a)) for y in (-.25, .75) for r, a in ((.55, a0), (1.0, a0), (1.0, a1), (.55, a1))]
        mesh('Kaminbogen', pts, [(0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], QUADER)
    span('Kaminsims', -1.7, -.4, 1.55, 1.7, .8, 1.75, QUADER)
    span('Kaminschacht', -1.2, -.1, 1.75, 1.2, .75, 2.6, WALL)
    span('Feuerraum', -.55, .3, .25, .55, .75, 1.3, 'holz_dunkel')
    for x in (-.3, -.1, .1, .3):
        rod('Rost', (x, -.05, .3), (x, .35, .3), .02, IRON, 4)
    for x, a in ((-.2, 20), (.15, -25), (0, 5)):
        box('Scheit', (x, .15, .38), (.5, .1, .1), WOOD, rot=(0, 0, a))
    blob('Glut', (0, .15, .35), .28, 'glut', 1, (1.3, .7, .5))
    for x in (-.15, .12):
        cyl('Flamme', x, .15, .35, .95, .14, 'glut', r1=0, n=5)
    light('licht_feuer', (0, .1, .7))
    b = cloth_drape('Kaminbanner', -.4, -.42, 1.72, .7, .6, BANNER, fold=.0)
    quad_uv(b, 0, .35, 1, 1, 'xz')
    cyl('Becher', -1.2, .2, 1.75, 1.88, .05, BRASS, n=8)
    for x, ln in ((1.5, .7), (1.62, .65)):
        rod('Kaminbesteck', (x, -.25, 0), (x, -.25, ln), .018, BRASS, 4)
    span('Bank', -.9, -1.25, .35, .9, -.95, .43, PLANK)
    for x in (-.7, .7):
        span('Bankbein', x - .06, -1.2, 0, x + .06, -1.0, .35, WOOD)
    finish('c5_kamin', note='C5: Kamin mit Feuer, Banner, Besteck und Bank (3,4 x 1,6 m, 2,6 m); Feuerlicht.', limit=3000)


def c7_bookshelf():
    """C7: tall bookshelf with brass-capped posts, books, a candle and rolled maps. Back against the wall (+Y)."""
    start()
    for k in (-1, 1):
        post(k * 1.0, 0, 0, 2.1, .14)
    span('Rueckwand', -1.0, .22, 0, 1.0, .3, 2.05, PLANK)
    for z in (.05, .7, 1.35, 2.0):
        span('Regalboden', -1.0, -.3, z, 1.0, .3, z + .06, PLANK)
    for z in (.11, .76, 1.41):
        b = span('Buecherreihe', -.92, -.18, z, .92, .2, z + .5, 'buecher')
        quad_uv(b, 0, (z * 3) % 1, 1, (z * 3) % 1 + .55, 'xz')
    for x in (-.6, .1):
        rod('Kartenrolle', (x, -.22, .16), (x + .4, -.22, .16), .05, 'leinen', 6)
    candle(.75, -.1, 1.41)
    cyl('Leuchter', .75, -.1, 1.41, 1.46, .06, BRASS, n=6)
    finish('c7_buecherregal', note='C7: Buecherregal mit Kerze (2,2 x 0,8 m, 2,2 m); Kerzenlicht.')


def c8_game_table():
    """C8: round table with a board game, brass cups, a dice bag, two stools."""
    start()
    cyl('Tischplatte', 0, 0, .68, .78, .62, PLANK, n=16)
    cyl('Tischfuss', 0, 0, .1, .68, .14, WOOD, n=8)
    for a in (0, 90, 180, 270):
        r = math.radians(a)
        box('Fussstrebe', (math.cos(r) * .25, math.sin(r) * .25, .06), (.5, .1, .12), WOOD, rot=(0, 0, a))
    span('Spielbrett', -.25, -.25, .78, .25, .25, .8, 'leinen')
    for i in range(6):
        cyl('Spielfigur', -.18 + (i % 3) * .18, -.1 + (i // 3) * .2, .8, .88, .025, 'holz_dunkel' if i < 3 else BRASS, n=5)
    for x, y in ((-.4, .2), (.42, -.15)):
        cyl('Becher', x, y, .78, .9, .045, BRASS, r1=.055, n=8)
    blob('Wuerfelbeutel', (.3, .35, .84), .08, 'leinen', 1, (1, 1, .8))
    stool(-.95, .1, .2, .45)
    stool(.95, -.05, .2, .45)
    finish('c8_spieltisch', note='C8: runder Spieltisch mit Brettspiel und zwei Hockern (r 1,2 m).')


# ------------------------------------------------------------------ D · supply
def d1_cart():
    """D1: two-wheeled supply cart loaded with crates and fastenings, its shafts on the ground (along X)."""
    start()
    span('Ladeflaeche', -.9, -.6, .55, .9, .6, .65, PLANK)
    for k in (-1, 1):
        span('Seitenbrett', -.9, k * .6 - .04, .65, .9, k * .6 + .04, .9, PLANK)
        kit.tube('Rad', [(0, k * .72 - .05, .55), (0, k * .72 + .05, .55)], [.55, .55], DARK, n=14)
        cyl('Nabe', 0, k * .8, .5, .6, .1, IRON, n=6)
        rod('Deichsel', (-.9, k * .45, .6), (-2.0, k * .35, .05), .05, WOOD, 5)
    rod('Achse', (0, -.85, .55), (0, .85, .55), .05, IRON, 6)
    crate(-.4, 0, .65, (.7, .55, .5), 4)
    crate(.35, -.15, .65, (.55, .5, .45), -6)
    crate(.3, .2, 1.1, (.45, .4, .35), 12)
    rod('Spanngurt', (-.4, -.6, .9), (-.4, .6, 1.15), .025, 'seil', 4)
    c = cloth_drape('Kartuch', -.2, -.62, .9, .5, .35, CLOTH, fold=.0)
    finish('d1_karren', note='D1: zweiraedriger Karren mit Kisten (3,8 x 2,2 m); Deichsel nach -X.')


def d2_woodpile():
    """D2: stack of cut timber between posts, a round chopping block with an axe."""
    start()
    for k in (-1, 1):
        post(k * .8, 0, 0, 1.35, .14, cap=False)
    span('Holzsockel', -.85, -.35, 0, .85, .35, .1, DARK)
    rows = 4
    for r in range(rows):
        for i in range(6 - (r % 2)):
            x = -.62 + i * .25 + (r % 2) * .12
            kit.tube('Scheit', [(x, -.33, .2 + r * .24), (x, .33, .2 + r * .24)], [.11, .11], WOOD, n=7)
    cyl('Hackklotz', 1.2, -.45, 0, .5, .28, WOOD, n=10)
    rod('Axtstiel', (1.15, -.5, .5), (1.4, -.6, .95), .03, WOOD, 5)
    box('Axtblatt', (1.18, -.5, .55), (.16, .03, .12), IRON, rot=(0, -20, 0))
    finish('d2_holzstapel', note='D2: Holzstapel zwischen Pfosten, Hackklotz mit Axt (Stapel entlang X).')


def d4_rope_posts():
    """D4: two posts with a beam, coils of rope on iron hooks, a small pulley."""
    start()
    for k in (-1, 1):
        post(k * 1.15, 0, 0, 1.85, .18)
    box('Querbalken', (0, 0, 1.62), (2.5, .14, .14), WOOD)
    for x, r in ((-.6, .3), (0, .24), (.55, .2)):
        rod('Haken', (x, 0, 1.55), (x, -.03, 1.45), .02, IRON, 4)
        kit.tube('Seilrolle', [(x, -.03, 1.4 - r), (x, .03, 1.4 - r)], [r, r], 'seil', n=12)
    cyl('Flaschenzugrad', .95, -.05, 1.2, 1.25, .12, WOOD, n=10)
    rod('Flaschenzugseil', (.95, -.05, 1.12), (.95, -.05, .4), .015, 'seil', 4)
    finish('d4_seilrollen', note='D4: Seilgestell mit Seilrollen und Flaschenzug (2,6 x 1 m, 1,9 m).')


def d6_stair_store():
    """D6: wedge-shaped storage nook under a short stone stair, crates below it. Like every piece against a wall its
    back is +Y: the stair runs along X and rises toward +X, the camera sees the steps from the side and the crates
    under the high end."""
    start()
    steps = 8
    for i in range(steps):
        span('Treppenstufe', -2.4 + i * .6, -1.2, i * .3, -2.4 + (i + 1) * .6 + .05, 1.2, (i + 1) * .3, QUADER)
    span('Treppenwange', -2.4, 1.2, 0, 2.45, 1.3, 2.45, WALL)
    span('Treppenpfeiler', 2.0, -1.2, 0, 2.45, 1.2, 2.4, QUADER)
    crate(1.45, -.5, 0, (.6, .7, .55), 5)
    crate(1.35, .35, 0, (.5, .55, .45), -8)
    crate(1.4, -.45, .55, (.45, .5, .35), 3)
    crate(.6, .4, 0, (.5, .6, .5), 12)
    blob('Sack', (.7, -.55, .25), .28, 'leinen', 1, (.9, 1, 1.1))
    cloth_drape('Kistentuch', 1.45, -.86, .56, .5, .3, CLOTH, fold=.0)
    finish('d6_treppenlager', note='D6: kurze Steintreppe (entlang X, steigt nach +X auf 2,4 m, Wand auf +Y) mit Kisten unter dem hohen Ende (5 x 2,6 m).')


def d8_chest_niche():
    """D8: opened iron-bound chest in a small low broken slate niche with a warm iron lantern beside it. Niche back +Y."""
    start()
    span('Nischenrueckwand', -.9, .3, 0, .9, .55, 1.35, WALL)
    for k in (-1, 1):
        span('Nischenwange', k * .8 - .12, -.3, 0, k * .8 + .12, .55, .9 + (.35 if k < 0 else .1), WALL)
    span('Truhe', -.45, -.25, 0, .45, .25, .45, PLANK)
    mesh('Truhendeckel offen', [(-.45, .25, .45), (.45, .25, .45), (.45, .4, .9), (-.45, .4, .9)], [(0, 1, 2, 3)], DARK)
    for x in (-.38, .38):
        box('Truhenband', (x, 0, .23), (.05, .52, .47), IRON)
    box('Schloss', (0, -.27, .38), (.1, .03, .12), BRASS)
    rod('Schriftrolle', (-.25, -.1, .48), (.05, .1, .5), .04, 'leinen', 6)
    blob('Messingkrug', (.2, -.05, .5), .09, BRASS, 1)
    lantern(-.65, -.45, 0, .9, hang=False)
    finish('d8_truhennische', note='D8: offene Truhe in einer niedrigen Schiefernische mit Laterne (Rueckwand +Y); Laternenlicht.')


# ------------------------------------------------------------------ places of a run (the hero stands in the middle)
def fund_sites():
    # ruin: a fallen corner of slate wall, rubble, a broken banner pole
    start()
    span('Mauerrest', -2.4, 1.2, 0, .2, 2.0, 2.2, WALL)
    span('Mauerrest', -2.4, -.8, 0, -1.6, 1.2, 1.4, WALL)
    for i in range(7):
        rock('Truemmerstein', (RNG.uniform(-2.2, 2.2), RNG.uniform(1.3, 2.2) if i % 2 else RNG.uniform(-2.2, -1.4), 0), (RNG.uniform(.2, .45),) * 2 + (RNG.uniform(.15, .3),), 70 + i, QUADER)
    rod('Bannerstange', (1.6, 1.5, 0), (1.9, 1.6, 2.1), .04, BRASS, 5)
    c = cloth_drape('Bannerfetzen', 1.75, 1.45, 2.0, .45, .8, CLOTH, fold=.05)
    for i in range(3):
        grass(RNG.uniform(-2, 2), RNG.uniform(1.4, 2.0), 1.0, 80 + i)
    finish('fundort_ruine', sway=('Bannerfetzen', 'Grasbueschel'), note='Fundort Ruine: eingestuerzte Mauerecke mit Truemmern; Mitte frei.')
    # altar: a slate altar with a brass bowl, candles and a banner, behind the middle
    start()
    span('Altarstufe', -1.3, 1.1, 0, 1.3, 2.1, .2, QUADER)
    span('Altar', -.9, 1.3, .2, .9, 1.9, 1.05, QUADER, wear=.03)
    cyl('Opferschale', 0, 1.6, 1.05, 1.2, .2, BRASS, r1=.3, n=12, top=False)
    blob('Glut', (0, 1.6, 1.12), .18, 'glut', 1, (1.2, 1.2, .4))
    light('licht_feuer', (0, 1.6, 1.3))
    for x in (-.7, .7):
        candle(x, 1.45, 1.05)
    for x in (-1.15, 1.15):
        post(x, 2.0, 0, 2.2, .1, BRASS)
    b = card('Altarbanner', [(-1.1, 2.02, .9), (1.1, 2.02, .9), (1.1, 2.02, 2.15), (-1.1, 2.02, 2.15)], BANNER)
    finish('fundort_altar', note='Fundort Altar: Schieferaltar mit Glutschale, Kerzen und Banner; Feuer- und Kerzenlicht; Mitte frei.')
    # spring: a stone basin fed by a spout from a pillar, water
    start()
    ring_wall('Beckenrand', 0, 2.15, 0, .55, .9, .7, QUADER, 16)
    disc('Quellwasser', 0, 2.15, .4, .7, 'wasser', 16)
    span('Quellpfeiler', -.35, 2.9, 0, .35, 3.3, 1.7, QUADER, wear=.03)
    rod('Speier', (0, 2.9, 1.2), (0, 2.6, 1.1), .06, BRASS, 6)
    card('Wasserstrahl', [(-.05, 2.57, 1.08), (.05, 2.57, 1.08), (.05, 2.4, .4), (-.05, 2.4, .4)], 'wasser')
    for i in range(3):
        grass(RNG.uniform(-1.2, 1.2), RNG.uniform(2.7, 3.2), 1.0, 90 + i)
    finish('fundort_quelle', note='Fundort Quelle: Steinbecken mit Messingspeier an einem Pfeiler; Mitte frei.')
    # shrine: a small slate wall shrine with the brass sign of the mountain and candles
    start()
    span('Schreinwand', -1.0, 1.6, 0, 1.0, 2.1, 2.3, WALL)
    span('Schreindach', -1.2, 1.4, 2.3, 1.2, 2.25, 2.45, QUADER)
    span('Nische', -.55, 1.55, .9, .55, 1.62, 1.9, 'holz_dunkel')
    v = [(-.4, 1.53, 1.1), (-.1, 1.53, 1.6), (.05, 1.53, 1.35), (.2, 1.53, 1.7), (.45, 1.53, 1.1)]
    mesh('Bergzeichen', v, [(0, 4, 3, 2, 1)], BRASS)
    span('Schreinsims', -.75, 1.35, .85, .75, 1.65, .95, QUADER)
    for x in (-.5, -.2, .25, .55):
        candle(x, 1.45, .95, .12 + .06 * (x > 0))
    finish('fundort_schrein', note='Fundort Schrein: Wandschrein mit dem Bergzeichen aus Messing und Kerzen; Kerzenlicht; Mitte frei.')
    # camp: bedroll, a ring of stones with a fire, a crate and a sack
    start()
    for k in range(8):
        a = k * math.tau / 8
        rock('Feuerstein', (1.6 + math.cos(a) * .45, 1.3 + math.sin(a) * .45, 0), (.14, .14, .1), 100 + k, QUADER, 1)
    blob('Lagerglut', (1.6, 1.3, .05), .3, 'glut', 1, (1, 1, .35))
    for a in (20, 80, 140):
        box('Lagerholz', (1.6, 1.3, .12), (.7, .09, .09), WOOD, rot=(0, -12, a))
    light('licht_feuer', (1.6, 1.3, .35))
    span('Schlafrolle', -2.1, .6, 0, -1.3, 2.4, .14, CLOTH)
    rod('Gerollte Decke', (-2.1, 2.3, .2), (-1.3, 2.3, .2), .14, 'leinen', 8)
    crate(-.2, 2.2, 0, (.6, .5, .45), 8)
    blob('Sack', (.55, 2.25, .28), .3, 'leinen', 1, (1, .9, 1.1))
    finish('fundort_lager', note='Fundort Lager: Schlafrolle, Feuerstelle, Kiste und Sack; Feuerlicht; Mitte frei.')


JOBS = [
    ('walls', walls), ('d5_tuerbogen', door_arch), ('torrahmen', boss_gate), ('fallgitter', portcullises), ('bergfried', keep),
    ('turm', tower), ('rand', outer_walls), ('abgrund', abyss), ('laternenpfahl', lantern_post), ('wandbanner', wall_banner),
    ('decals', decals), ('a1', a1_birches), ('a3', a3_well), ('a4', a4_trough), ('a5', a5_brazier), ('a8', a8_drying_rack),
    ('a9', a9_rain_barrels), ('b1', b1_spear_rack), ('b2', b2_weapon_bench), ('b3', b3_armor), ('b4', b4_dummy),
    ('b8', b8_bow_rack), ('b9', b9_winch), ('c1', c1_bunk), ('c3', c3_table), ('c4', c4_desk), ('c5', c5_fireplace),
    ('c7', c7_bookshelf), ('c8', c8_game_table), ('d1', d1_cart), ('d2', d2_woodpile), ('d4', d4_rope_posts),
    ('d6', d6_stair_store), ('d8', d8_chest_niche), ('fundorte', fund_sites),
]


def main():
    argv = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
    only = argv[argv.index('--only') + 1:] if '--only' in argv else None
    kit.reset()
    materials()
    for key, fn in JOBS:
        if only and key not in only:
            continue
        fn()
    total = sum(t for _, t in DONE)
    print(f'PASS BAUSATZ {len(DONE)} Teile, {total} Dreiecke')


if __name__ == '__main__':
    main()
