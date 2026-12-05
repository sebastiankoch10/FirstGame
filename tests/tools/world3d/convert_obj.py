"""Convert an OBJ of the 3D world into ready vertex buffers for the game (docs/Systeme/Welt 3D.md, 05.12.2026).

  python tests/tools/world3d/convert_obj.py <file.obj> <out_dir> [--name NAME] [--check]

One buffer per material (one texture per draw call), triangle list, 36 bytes per vertex in the order of the game's
vertex format: position 3 x f32, normal 3 x f32, colour 4 x u8 (RGBA), texture coordinate 2 x f32.
The colour is the tint (white with a texture, else Kd of the material). Its alpha carries the bend weight of plants and
banners for the sway in the vertex shader: 255 = fixed, 0 = moves fully (Codex paints the weight into the red of the
vertex colour, "v x y z r g b").
Coordinates leave in game units: 1 m = 48, origin of the level in the middle of a 4096 room,
  gx = 2048 + x*48,  gy = 2048 - y*48,  gz = -z*48   (up is -z, like the depth of 2D drawing in GameMaker).
(x, -y, -z) is a rotation, so the winding of the triangles stays. V of the texture coordinate flips (OBJ counts from
below, GameMaker from above). A manifest <name>.json lists the buffers, their material, texture (path relative to the OBJ) and colour.
--check converts into memory and compares with the files already in out_dir (exit 1 on difference).
"""
import argparse
import json
import pathlib
import struct
import sys

M, ORIGIN = 48.0, 2048.0
FMT = struct.Struct('<3f3f4B2f')


def read_mtl(path):
    mats, cur = {}, None
    if not path.exists():
        return mats
    for line in path.read_text(encoding='utf-8').splitlines():
        p = line.split()
        if not p:
            continue
        if p[0] == 'newmtl':
            cur = mats.setdefault(p[1], {'kd': (1.0, 1.0, 1.0), 'texture': None, 'glow': None})
        elif cur is not None and p[0] == 'Kd':
            cur['kd'] = tuple(float(c) for c in p[1:4])
        elif cur is not None and p[0] == 'map_Kd':
            cur['texture'] = ' '.join(p[1:]).replace(chr(92), '/')  # relative to the OBJ (shared materials: ../../materialien/...)
        elif cur is not None and p[0] == 'map_Ke':
            cur['glow'] = ' '.join(p[1:]).replace(chr(92), '/')     # light of its own (corals, blossoms)
    return mats


def game_pos(v):
    return ORIGIN + v[0] * M, ORIGIN - v[1] * M, -v[2] * M


def convert(obj_path):
    obj_path = pathlib.Path(obj_path)
    vs, vns, vts, mats, groups, mat, bend = [], [], [], {}, {}, 'standard', []
    for line in obj_path.read_text(encoding='utf-8').splitlines():
        p = line.split()
        if not p:
            continue
        if p[0] == 'v':
            vs.append(tuple(float(c) for c in p[1:4]))
            bend.append(min(1.0, max(0.0, float(p[4]))) if len(p) >= 7 else 0.0)
        elif p[0] == 'vn':
            vns.append(tuple(float(c) for c in p[1:4]))
        elif p[0] == 'vt':
            vts.append((float(p[1]), float(p[2]) if len(p) > 2 else 0.0))
        elif p[0] == 'mtllib':
            mats.update(read_mtl(obj_path.parent / ' '.join(p[1:])))
        elif p[0] == 'usemtl':
            mat = p[1]
        elif p[0] == 'f':
            corners = []
            for c in p[1:]:
                ix = (c.split('/') + ['', ''])[:3]
                idx = lambda s, n: (int(s) - 1 if int(s) > 0 else n + int(s)) if s else None
                corners.append((idx(ix[0], len(vs)), idx(ix[1], len(vts)), idx(ix[2], len(vns))))
            tri = groups.setdefault(mat, [])
            for k in range(1, len(corners) - 1):  # fan
                tri.append((corners[0], corners[k], corners[k + 1]))
    out = {}
    for name, tris in groups.items():
        m = mats.get(name, {'kd': (1.0, 1.0, 1.0), 'texture': None, 'glow': None})
        col = (255, 255, 255) if m['texture'] else tuple(round(min(1, max(0, c)) * 255) for c in m['kd'])
        buf = bytearray()
        for t in tris:
            pts = [vs[c[0]] for c in t]
            # face normal for corners without one (greybox)
            a = [pts[1][i] - pts[0][i] for i in range(3)]
            b = [pts[2][i] - pts[0][i] for i in range(3)]
            fn = (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])
            ln = sum(c * c for c in fn) ** .5 or 1.0
            fn = tuple(c / ln for c in fn)
            for c in t:
                n = vns[c[2]] if c[2] is not None else fn
                uv = vts[c[1]] if c[1] is not None else (0.0, 0.0)
                buf += FMT.pack(*game_pos(vs[c[0]]), n[0], -n[1], -n[2], *col, 255 - round(bend[c[0]] * 255), uv[0], 1.0 - uv[1])
        out[name] = {'bytes': bytes(buf), 'vertices': len(tris) * 3, 'texture': m['texture'], 'glow': m.get('glow'), 'colour': list(col)}
    xs = [game_pos(v) for v in vs]
    bounds = [[min(p[i] for p in xs) for i in range(3)], [max(p[i] for p in xs) for i in range(3)]] if xs else []
    return out, bounds


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('obj')
    ap.add_argument('out_dir')
    ap.add_argument('--name')
    ap.add_argument('--check', action='store_true')
    a = ap.parse_args()
    name = a.name or pathlib.Path(a.obj).stem
    out, bounds = convert(a.obj)
    out_dir = pathlib.Path(a.out_dir)
    manifest = {'format': 'pos3f_nrm3f_rgba8_uv2f', 'stride': FMT.size, 'units': 'game (1 m = 48, up = -z)',
                'source': pathlib.Path(a.obj).name, 'bounds': [[round(c, 2) for c in b] for b in bounds],
                'parts': [{'file': f'{name}__{m}.vbuf', 'material': m, 'texture': d['texture'], 'colour': d['colour'],
                           'vertices': d['vertices']} for m, d in sorted(out.items())]}
    text = json.dumps(manifest, indent=1, ensure_ascii=False) + '\n'
    files = {f'{name}.json': text.encode('utf-8')}
    files.update({f'{name}__{m}.vbuf': d['bytes'] for m, d in out.items()})
    if a.check:
        bad = [f for f, data in files.items() if not (out_dir / f).exists() or (out_dir / f).read_bytes() != data]
        print('CHECK', 'PASS' if not bad else 'FAIL ' + ', '.join(bad))
        sys.exit(1 if bad else 0)
    out_dir.mkdir(parents=True, exist_ok=True)
    for old in out_dir.glob(f'{name}__*.vbuf'):
        if old.name not in files:
            old.unlink()
    for f, data in files.items():
        (out_dir / f).write_bytes(data)
    tris = sum(d['vertices'] for d in out.values()) // 3
    print(f'{name}: {len(out)} buffers, {tris} triangles, {sum(len(d["bytes"]) for d in out.values())} bytes -> {out_dir}')


if __name__ == '__main__':
    main()
