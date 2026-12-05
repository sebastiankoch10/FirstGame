"""World of the 3D level 2 from the kit and the placement of Codex as game files (05.12.2026, docs/Systeme/Welt 3D.md).

Reads FirstGame_ArtPack/world3d/level2/platzierung.json (every instance of the level: piece, position in metres,
rotation about Z, scale per axis, role) and converts each piece it uses, bausatz/<piece>/<piece>.obj, into vertex
buffers with the origin at the piece's own foot (convert_obj.py, game units, up = -z). Writes

  datafiles/world3d/level2/<piece>__<material>.vbuf
  datafiles/world3d/level2/tex_<name>.png          colour and glow textures, the 16 pictures of the net of light
  datafiles/world3d/level2/kit.json                pieces, places, lights, flame points

and registers the files as Included Files in FirstGame.yyp (GameMaker closed). The game loads them in w3_room_start
(scripts/world3d) and draws every instance with its own matrix; collision stays with the floor plan
(write_level2_data.py). kit.json:

  pieces  [{name, parts:[{file, texture, glow, decal, vertices}], size}]   decal 1: blended over the floor
  place   flat, 9 numbers per instance: piece index, x, y, z (game units, z = -height), rotation in degrees (as in
          Blender, counter-clockwise from above), scale x, y, z, flags (1: hides figures, part of the depth pass)
  lights  flat, 4 numbers per light: kind (0 fire bowl, 1 candles, 2 lantern, 3 blue coral, 4 violet blossom), x, y,
          height over the ground plane
  flames  flat, 4 numbers per flame point: kind (0 bowl, 1 candle, 2 lantern), x, y, height
  stone   texture of the built base (floor under the slabs, base of the hall)
  net     the pictures of the net of light under the water, a loop

The wings of the four gates come closed with their hinge; the game shows them open (the way to the boss stays free):
turned by WING_OPEN degrees about the hinge into the hall.

  python tests/tools/world3d/build_level2_kit.py [--check]
"""
from __future__ import annotations

import io
import json
import math
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'assets'))
sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'levels'))
sys.path.insert(0, str(Path(__file__).resolve().parent))
import art_paths as AP  # noqa: E402
import convert_obj as CO  # noqa: E402

BASE = AP.WORLD3D_LEVEL2
SRC = BASE / 'bausatz'
REL = 'datafiles/world3d/level2'
OUT = ROOT / REL
M, MID = 48.0, 2048.0
WING_OPEN = 95.0
OCCLUDER = ('struktur', 'tor', 'torfluegel', 'anbau')   # roles that can hide a figure
FLAME = {'licht_feuer': 0, 'licht_kerze': 1, 'licht_laterne': 2}


def light_kind(piece: str) -> int:
    if piece.startswith('koralle'):
        return 3
    if piece.startswith('bluete'):
        return 4
    return {'feuerschale': 0, 'wandlaterne': 2}.get(piece, 1)


def rot(v, deg):
    c, s = math.cos(math.radians(deg)), math.sin(math.radians(deg))
    return v[0] * c - v[1] * s, v[0] * s + v[1] * c


def open_wing(t: dict) -> tuple[list[float], float]:
    """Position and rotation of a gate wing turned about its hinge: the side that brings its free edge nearer to the
    middle of the hall (the wings stand at the level of the hall and swing inward)."""
    pos, r, p = t['position_m'], t['drehung_z_grad'], t['drehpunkt_m']
    h = rot(p, r)
    hinge = (pos[0] + h[0], pos[1] + h[1])
    best = None
    for phi in (WING_OPEN, -WING_OPEN):
        q = rot(p, r + phi)
        free = (hinge[0] - 2 * q[0], hinge[1] - 2 * q[1])
        d = math.hypot(*free)
        if best is None or d < best[0]:
            best = (d, [hinge[0] - q[0], hinge[1] - q[1], pos[2]], r + phi)
    return best[1], best[2]


def png_rgb(path: Path) -> bytes:
    from PIL import Image
    out = io.BytesIO()
    Image.open(path).convert('RGB').save(out, 'PNG', optimize=False, compress_level=9)
    return out.getvalue()


def has_alpha(path: Path) -> bool:
    from PIL import Image
    im = Image.open(path)
    return im.mode in ('RGBA', 'LA') and im.getchannel('A').getextrema()[0] < 250


def build() -> dict[str, bytes]:
    CO.ORIGIN = 0.0  # piece-local coordinates: the game moves a piece to its place with a matrix
    plan = json.loads((BASE / 'platzierung.json').read_text(encoding='utf-8'))
    names = sorted({t['teil'] for t in plan['teile']})
    files: dict[str, bytes] = {}

    def texture(obj: Path, rel: str | None) -> str:
        if not rel:
            return ''
        src = (obj.parent / rel).resolve()
        tex = f'tex_{src.stem}.png'
        files[tex] = src.read_bytes()
        return tex

    pieces, markers = [], {}
    for name in names:
        obj = SRC / name / f'{name}.obj'
        parts, bounds = CO.convert(obj)
        out = []
        for mat, d in sorted(parts.items()):
            decal = 1 if d['texture'] and has_alpha((obj.parent / d['texture']).resolve()) else 0
            fn = f'{name}__{mat}.vbuf'
            files[fn] = d['bytes']
            out.append({'file': fn, 'texture': texture(obj, d['texture']), 'glow': texture(obj, d['glow']), 'decal': decal, 'vertices': d['vertices']})
        out.sort(key=lambda p: (p['decal'], p['file']))
        pieces.append({'name': name, 'parts': out, 'size': [round(bounds[1][i] - bounds[0][i], 1) for i in range(3)]})
        markers[name] = json.loads((SRC / name / f'{name}.json').read_text(encoding='utf-8')).get('licht_marker', [])

    place, lights, flames = [], [], []
    for t in sorted(plan['teile'], key=lambda t: names.index(t['teil'])):
        pos, r, sc = list(t['position_m']), t['drehung_z_grad'], t['skalierung']
        if t['rolle'] == 'torfluegel':
            pos, r = open_wing(t)
        place += [names.index(t['teil']), round(MID + pos[0] * M, 2), round(MID - pos[1] * M, 2), round(-pos[2] * M, 2), round(r % 360, 3),
                  round(sc[0], 6), round(sc[1], 6), round(sc[2], 6), 1 if t['rolle'] in OCCLUDER else 0]
        pts = []
        for mk in markers[t['teil']]:
            m = mk['position_m']
            q = rot((m[0] * sc[0], m[1] * sc[1]), r)
            p = [round(MID + (pos[0] + q[0]) * M, 1), round(MID - (pos[1] + q[1]) * M, 1), round((pos[2] + m[2] * sc[2]) * M, 1)]
            pts.append(p)
            if mk['art'] in FLAME:
                flames += [FLAME[mk['art']]] + p
        if pts:
            lights += [light_kind(t['teil'])] + [round(sum(p[i] for p in pts) / len(pts), 1) for i in range(3)]

    files['tex_kalkstein_farbe.png'] = (BASE / 'materialien' / 'kalkstein' / 'kalkstein_farbe.png').read_bytes()
    net = []
    for src in sorted((BASE / 'materialien' / 'kaustik').glob('kaustik_*.png')):
        files[f'tex_{src.stem}.png'] = png_rgb(src)
        net.append(f'tex_{src.stem}.png')
    kit = {'format': 'pos3f_nrm3f_rgba8_uv2f', 'stride': CO.FMT.size, 'pieces': pieces, 'place': place, 'lights': lights, 'flames': flames,
           'stone': 'tex_kalkstein_farbe.png', 'net': net}
    files['kit.json'] = (json.dumps(kit, ensure_ascii=False, separators=(',', ':')) + '\n').encode('utf-8')
    return files


def register(names: list[str]) -> int:
    import gm_project as G
    yyp = G.read('FirstGame.yyp')
    inc = [f for f in yyp.get('IncludedFiles', []) if f.get('filePath') != REL]
    tmpl = {'$GMIncludedFile': '', '%Name': '', 'CopyToMask': -1, 'filePath': REL, 'name': '', 'resourceType': 'GMIncludedFile', 'resourceVersion': '2.0'}
    for n in sorted(names):
        e = dict(tmpl); e['%Name'] = e['name'] = n
        inc.append(e)
    changed = inc != yyp.get('IncludedFiles', [])
    yyp['IncludedFiles'] = inc
    if changed:
        G.write('FirstGame.yyp', yyp)
    return len(names)


def main() -> int:
    files = build()
    if '--check' in sys.argv:
        bad = [f for f, data in files.items() if not (OUT / f).exists() or (OUT / f).read_bytes() != data]
        extra = [p.name for p in OUT.glob('*') if p.name not in files] if OUT.exists() else []
        print('kit aktuell' if not bad and not extra else f'kit VERALTET: {bad + extra}')
        return 0 if not bad and not extra else 1
    if OUT.exists():
        shutil.rmtree(OUT)
    OUT.mkdir(parents=True)
    for f, data in files.items():
        (OUT / f).write_bytes(data)
    n = register(list(files))
    kit = json.loads(files['kit.json'])
    mb = sum(len(d) for d in files.values()) / 1e6
    tris = sum(p['vertices'] for pc in kit['pieces'] for p in pc['parts']) // 3
    print(f'{n} Dateien, {mb:.1f} MB nach {REL}: {len(kit["pieces"])} Teile ({tris} Dreiecke), {len(kit["place"]) // 9} Plaetze, '
          f'{len(kit["lights"]) // 4} Lichter, {len(kit["flames"]) // 4} Flammenpunkte, {len(kit["net"])} Netzbilder')
    return 0


if __name__ == '__main__':
    sys.exit(main())
