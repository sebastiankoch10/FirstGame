"""Kit and placement of Codex for a 3D world as game files (05./06.12.2026, docs/Systeme/Welt 3D.md).

Reads FirstGame_ArtPack/world3d/<folder>/platzierung.json of a world (folder: art_paths.WORLD3D_DIRS; every instance
of the level: piece, position in metres, rotation about Z, scale per axis, role) and converts each piece it uses,
bausatz/<piece>/<piece>.obj, into vertex buffers with the origin at the piece's own foot (convert_obj.py, game units,
up = -z). Writes, for the world key (level_def().w3_key),

  datafiles/world3d/<key>/<piece>__<material>.vbuf
  datafiles/world3d/<key>/tex_<name>.png          colour and glow textures, the pictures of the net of light
  datafiles/world3d/<key>/kit.json                pieces, places, lights, flame points

and registers the files as Included Files in FirstGame.yyp (GameMaker closed when the list of files changes). The
game loads them in w3_room_start (scripts/world3d) and draws every instance with its own matrix; collision stays with
the floor plan (write_world_data.py). kit.json:

  pieces  [{name, parts:[{file, texture, glow, decal, vertices}], size}]   decal 1: blended over the floor
  place   flat, 9 numbers per instance: piece index, x, y, z (game units, z = -height), rotation in degrees (as in
          Blender, counter-clockwise from above), scale x, y, z, flags (1: hides figures, part of the depth pass)
  lights  flat, 4 numbers per light: kind (0 fire bowl, 1 candles, 2 lantern, 3 blue coral, 4 violet blossom), x, y,
          height over the ground plane
  flames  flat, 4 numbers per flame point: kind (0 bowl, 1 candle, 2 lantern), x, y, height
  stone   texture of the built base (floor under the slabs, base of the hall); '' without one
  net     the pictures of the net of light under the water, a loop; empty without water

The wings of the gates come closed with their hinge; the game shows them open (the way to the boss stays free):
turned by WING_OPEN degrees about the hinge into the hall.

  python tests/tools/world3d/build_kit.py [--world KEY]            write the kit of the worlds the game ships (KITS)
  python tests/tools/world3d/build_kit.py [--world KEY] --check    exit 1 when the game files differ from the sources
  python tests/tools/world3d/build_kit.py --world KEY --dry        convert a delivery in memory and report what the
                                                                   builder reads, skips and misses; writes nothing
                                                                   (also for a world that is not in the game yet)
"""
from __future__ import annotations

import collections
import hashlib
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

# Worlds whose kit the game ships, by key, with what the builder adds beside the placed pieces (paths under the
# world's folder): stone = texture of the built base, net = pictures of the net of light under the water. A world
# joins this table with its integration (forest and temple: roadmap K48, K49); until then only --dry reads it.
KITS = {'schrein': {'stone': 'materialien/kalkstein/kalkstein_farbe.png', 'net': 'materialien/kaustik/kaustik_*.png'}}
M, MID = 48.0, 2048.0
WING_OPEN = 95.0
OCCLUDER = ('struktur', 'tor', 'torfluegel', 'anbau')   # roles that can hide a figure
FLAME = {'licht_feuer': 0, 'licht_kerze': 1, 'licht_laterne': 2}
# what the builder knows of a delivery (--dry lists everything else): roles of the placed pieces, kinds of light
# markers, keys of an instance and of the plan. The other plan keys repeat the floor plan and are not read here.
ROLES = OCCLUDER + ('boden', 'flachdekor', 'belag', 'schwelle')
MARKERS = tuple(FLAME) + ('licht_koralle', 'licht_bluete')
ENTRY_KEYS = ('teil', 'position_m', 'drehung_z_grad', 'skalierung', 'rolle', 'drehpunkt_m', 'grundriss_id', 'sichtbar_vorschau', 'zustand')
PLAN_KEYS = ('teile', 'version', 'level', 'einheit', 'achsen', 'grundriss', 'grundriss_sha256', 'modellbasis', 'sichtbare_dreiecke_fensterprobe_max',
             'wasser', 'spawnzonen', 'start', 'bossarena', 'tore')


def rel(key: str) -> str:
    return f'datafiles/world3d/{key}'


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


def build(key: str, notes: list[str] | None = None) -> dict[str, bytes]:
    """The game files of a world, by name. notes (--dry): collects what is missing instead of stopping at it."""
    base, cfg = AP.WORLD3D_DIRS[key], KITS.get(key, {})
    src_dir = base / 'bausatz'
    CO.ORIGIN = 0.0  # piece-local coordinates: the game moves a piece to its place with a matrix
    plan = json.loads((base / 'platzierung.json').read_text(encoding='utf-8'))
    names = sorted({t['teil'] for t in plan['teile']})
    files: dict[str, bytes] = {}

    def miss(text: str):
        if notes is None:
            raise FileNotFoundError(text)
        notes.append('FEHLT ' + text)

    def texture(obj: Path, path: str | None) -> str:
        if not path:
            return ''
        src = (obj.parent / path).resolve()
        tex = f'tex_{src.stem}.png'
        if not src.is_file():
            miss(f'Textur {path} von {obj.name}')
            return ''
        data = src.read_bytes()
        if notes is not None and files.get(tex, data) != data:
            notes.append(f'FEHLER zwei verschiedene Bilder heissen {tex} (zweites: {src.relative_to(base)})')
        files[tex] = data
        return tex

    pieces, markers, usable = [], {}, []
    for name in names:
        obj = src_dir / name / f'{name}.obj'
        if not obj.is_file():
            miss(f'bausatz/{name}/{name}.obj')
            continue
        parts, bounds = CO.convert(obj)
        out = []
        for mat, d in sorted(parts.items()):
            tex_ok = bool(d['texture']) and (obj.parent / d['texture']).resolve().is_file()
            decal = 1 if tex_ok and has_alpha((obj.parent / d['texture']).resolve()) else 0
            fn = f'{name}__{mat}.vbuf'
            files[fn] = d['bytes']
            out.append({'file': fn, 'texture': texture(obj, d['texture']), 'glow': texture(obj, d['glow']), 'decal': decal, 'vertices': d['vertices']})
        out.sort(key=lambda p: (p['decal'], p['file']))
        pieces.append({'name': name, 'parts': out, 'size': [round(bounds[1][i] - bounds[0][i], 1) for i in range(3)]})
        info = src_dir / name / f'{name}.json'
        if not info.is_file():
            miss(f'bausatz/{name}/{name}.json')
        markers[name] = json.loads(info.read_text(encoding='utf-8')).get('licht_marker', []) if info.is_file() else []
        usable.append(name)

    place, lights, flames = [], [], []
    for t in sorted((t for t in plan['teile'] if t['teil'] in usable), key=lambda t: usable.index(t['teil'])):
        pos, r, sc = list(t['position_m']), t['drehung_z_grad'], t['skalierung']
        if t['rolle'] == 'torfluegel':
            pos, r = open_wing(t)
        place += [usable.index(t['teil']), round(MID + pos[0] * M, 2), round(MID - pos[1] * M, 2), round(-pos[2] * M, 2), round(r % 360, 3),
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

    stone, net = '', []
    if cfg.get('stone'):
        src = base / cfg['stone']
        stone = f'tex_{src.stem}.png'
        files[stone] = src.read_bytes()
    if cfg.get('net'):
        folder, pattern = (base / cfg['net']).parent, Path(cfg['net']).name
        for src in sorted(folder.glob(pattern)):
            files[f'tex_{src.stem}.png'] = png_rgb(src)
            net.append(f'tex_{src.stem}.png')
    kit = {'format': 'pos3f_nrm3f_rgba8_uv2f', 'stride': CO.FMT.size, 'pieces': pieces, 'place': place, 'lights': lights, 'flames': flames,
           'stone': stone, 'net': net}
    files['kit.json'] = (json.dumps(kit, ensure_ascii=False, separators=(',', ':')) + '\n').encode('utf-8')
    return files


def register(key: str, names: list[str]) -> int:
    import gm_project as G
    yyp = G.read('FirstGame.yyp')
    inc = [f for f in yyp.get('IncludedFiles', []) if f.get('filePath') != rel(key)]
    tmpl = {'$GMIncludedFile': '', '%Name': '', 'CopyToMask': -1, 'filePath': rel(key), 'name': '', 'resourceType': 'GMIncludedFile', 'resourceVersion': '2.0'}
    for n in sorted(names):
        e = dict(tmpl); e['%Name'] = e['name'] = n
        inc.append(e)
    changed = inc != yyp.get('IncludedFiles', [])
    yyp['IncludedFiles'] = inc
    if changed:
        G.write('FirstGame.yyp', yyp)
    return len(names)


def summary(files: dict[str, bytes]) -> str:
    kit = json.loads(files['kit.json'])
    mb = sum(len(d) for d in files.values()) / 1e6
    tris = sum(p['vertices'] for pc in kit['pieces'] for p in pc['parts']) // 3
    return (f'{len(files)} Dateien, {mb:.1f} MB: {len(kit["pieces"])} Teile ({tris} Dreiecke), {len(kit["place"]) // 9} Plaetze, '
            f'{len(kit["lights"]) // 4} Lichter, {len(kit["flames"]) // 4} Flammenpunkte, {len(kit["net"])} Netzbilder')


def dry(key: str) -> int:
    """Report on a delivery: what converts, what the builder does not read yet, what is missing. Exit 1 on a defect."""
    base = AP.WORLD3D_DIRS[key]
    if not (base / 'platzierung.json').is_file():
        print(f'Bausatz {key} ({base.relative_to(ROOT).as_posix()}): FEHLT platzierung.json, noch keine Lieferung zum Umwandeln')
        print('  Ergebnis: FAIL (1 Befunde)')
        return 1
    plan = json.loads((base / 'platzierung.json').read_text(encoding='utf-8'))
    notes: list[str] = []
    files = build(key, notes)
    kit = json.loads(files['kit.json'])
    print(f'Bausatz {key} ({base.relative_to(ROOT).as_posix()}), Probelauf ohne Schreiben: ' + summary(files))
    tri = {pc['name']: sum(p['vertices'] for p in pc['parts']) // 3 for pc in kit['pieces']}
    use = collections.Counter(t['teil'] for t in plan['teile'])
    print(f'  Dreiecke aller Plaetze zusammen: {sum(tri.get(n, 0) * c for n, c in use.items())}')
    plan_file = base / plan.get('grundriss', 'grundriss/grundriss.json')
    # the hash was taken from the file as it lay on the disk: accept it for either line ending (Git stores the file with LF)
    raw = plan_file.read_bytes().replace(b'\r\n', b'\n') if plan_file.is_file() else b''
    if plan.get('grundriss_sha256') and plan_file.is_file() and plan['grundriss_sha256'] not in (hashlib.sha256(b).hexdigest() for b in (raw, raw.replace(b'\n', b'\r\n'))):
        notes.append('FEHLER grundriss_sha256 passt nicht zum Grundriss auf der Platte (Platzierung auf altem Grundriss gebaut?)')
    unplaced = sorted(p.name for p in (base / 'bausatz').iterdir() if p.is_dir() and p.name not in use)

    def count(items):
        return ', '.join(f'{k} x{n}' for k, n in sorted(collections.Counter(items).items()))

    roles = [t['rolle'] for t in plan['teile'] if t['rolle'] not in ROLES]
    marks = {}
    for n in use:
        info = base / 'bausatz' / n / f'{n}.json'
        marks[n] = [mk['art'] for mk in json.loads(info.read_text(encoding='utf-8')).get('licht_marker', [])] if info.is_file() else []
    kinds = [k for t in plan['teile'] for k in marks[t['teil']] if k not in MARKERS]
    entry = [k for t in plan['teile'] for k in t if k not in ENTRY_KEYS]
    top = [k for k in plan if k not in PLAN_KEYS]
    for title, text in (('Rollen ohne Regel im Bauer (werden wie Dekor gezeichnet)', count(roles)), ('Lichtmarker ohne Regel (zaehlen als Kerze)', count(kinds)),
                        ('Angaben je Platz, die der Bauer nicht liest', count(entry)), ('Abschnitte der Platzierung, die der Bauer nicht liest', ', '.join(top)),
                        (f'Teile im Bausatz ohne Platz ({len(unplaced)})', ', '.join(unplaced))):
        if text:
            print(f'  {title}: {text}')
    for n in notes:
        print('  ' + n)
    bad = [n for n in notes if n.startswith(('FEHLT', 'FEHLER'))]
    print(f'  Ergebnis: {"PASS (Umwandlung vollstaendig)" if not bad else f"FAIL ({len(bad)} Befunde)"}')
    return 1 if bad else 0


def main() -> int:
    args = sys.argv[1:]
    keys = [args[args.index('--world') + 1]] if '--world' in args else list(KITS)
    if '--dry' in args:
        strange = [k for k in keys if k not in AP.WORLD3D_DIRS]
        if strange:
            print(f'Unbekannte Welt: {", ".join(strange)} (bekannt: {", ".join(AP.WORLD3D_DIRS)})')
            return 2
        return max(dry(k) for k in keys)
    unknown = [k for k in keys if k not in KITS]
    if unknown:
        print(f'Kein Bausatz im Spiel fuer: {", ".join(unknown)} (Tabelle KITS; eine Lieferung prueft --dry)')
        return 2
    code = 0
    for key in keys:
        files, out = build(key), ROOT / rel(key)
        if '--check' in args:
            bad = [f for f, data in files.items() if not (out / f).exists() or (out / f).read_bytes() != data]
            extra = [p.name for p in out.glob('*') if p.name not in files] if out.exists() else []
            print(f'Bausatz {key} aktuell' if not bad and not extra
                  else f'Bausatz {key} VERALTET: {(bad + extra)[:12]} -> python tests/tools/world3d/build_kit.py --world {key}')
            code |= 1 if bad or extra else 0
            continue
        if out.exists():
            shutil.rmtree(out)
        out.mkdir(parents=True)
        for f, data in files.items():
            (out / f).write_bytes(data)
        register(key, list(files))
        print(f'{rel(key)}: ' + summary(files))
    return code


if __name__ == '__main__':
    sys.exit(main())
