"""Kit and placement of Codex for a 3D world as game files (05.–07.12.2026, docs/Systeme/Welt 3D.md).

Reads FirstGame_ArtPack/world3d/<folder>/platzierung.json of a world (folder: art_paths.WORLD3D_DIRS; every instance
of the level: piece, position in metres, rotation about Z, scale per axis, role) and converts each piece it uses,
bausatz/<piece>/<piece>.obj, into vertex buffers with the origin at the piece's own foot (convert_obj.py, game units,
up = -z). A piece written "<folder>/<piece>" comes from the kit of another world (the temple uses trees of the forest).
Writes, for the world key (level_def().w3_key),

  datafiles/world3d/<key>/<piece>__<material>.vbuf
  datafiles/world3d/<key>/tex_<name>.png          colour and glow textures, the pictures of the net of light, the
                                                  atlas and the map of the ground, the water mask
  datafiles/world3d/<key>/water_grid.bin          where the shallow water is, one byte per cell (rings, splashes)
  datafiles/world3d/<key>/kit.json                pieces, places, lights, flame points and what the world adds

and registers the files as Included Files in FirstGame.yyp (GameMaker closed when the list of files changes). The
game loads them in w3_room_start (scripts/world3d) and draws every instance with its own matrix; collision stays with
the floor plan (write_world_data.py). kit.json:

  pieces  [{name, parts:[{file, texture, glow, decal, vertices}], size, marks, solid}]   decal 1: blended over the floor,
          2: cut out by its alpha (foliage);
          marks [[light kind, flame kind or -1, x, y, height]] in piece units (for pieces set while a run goes on);
          solid: radius that blocks feet when the game sets the piece itself (0: walkable); islands (pieces of the
          places only): [[x, y, radius]] round what stands taller than ISLAND_H, the middle left free
  place   flat, 9 numbers per instance: piece index, x, y, z (game units, z = -height), rotation in degrees (as in
          Blender, counter-clockwise from above), scale x, y, z, flags (1: hides figures, part of the depth pass;
          2: fades around the hero, crowns of trees and overhangs)
  lights  flat, 4 numbers per light: kind (0 fire, 1 candles, 2 lantern, 3 blue coral, 4 violet blossom, 5 glowing
          plant), x, y, height over the ground plane
  flames  flat, 4 numbers per flame point: kind (0 bowl, 1 candle, 2 lantern), x, y, height
  stone   texture of the built base (floor under the slabs, base of the hall); '' without one
  net     the pictures of the net of light under the water, a loop; empty without water
  ground  the floor of a world without slabs: atlas of its materials (base first, in a grid of `cols` columns), map of
          their cover (red, green, blue: layers 1-3; alpha: 1 - layer 4), size of a tile and of its gutter in texels,
          units a tile repeats over
  water   the shallow water of a world with a water map: mask (texture over the level), grid (water_grid.bin)
  deep    water below the floor (the stair of the descent): [x0, y0, x1, y1, depth of the surface]
  holes   openings in the ground: [[x0, y0, x1, y1]]
  gates   closures of the ways into the boss place: [[gate index, piece index, x, y, rotation]]
  sites   the piece of each kind of place of a run (ruin, altar, spring, shrine, camp)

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
# world's folder): stone = texture of the built base, net = pictures of the net of light under the water, ground =
# base material and the layers over it (map, channel, material; README of the delivery), sites = pieces of the places of
# a run where the placement names none. A world joins this table with its integration; until then only --dry reads it.
KITS = {
    'schrein': {'stone': 'materialien/kalkstein/kalkstein_farbe.png', 'net': 'materialien/kaustik/kaustik_*.png',
                'sites': {'ruine': 'fundort_ruine', 'altar': 'fundort_altar', 'quelle': 'fundort_quelle', 'schrein': 'fundort_schrein', 'lager': 'fundort_lager'}},
    'tempel': {'net': '../level2/materialien/kaustik/kaustik_*.png',
               'ground': {'base': 'materialien/hofpflaster/hofpflaster_farbe.png',
                          'layers': [('bodenkarte.png', 'R', 'materialien/hallenfliesen/hallenfliesen_farbe.png'),
                                     ('bodenkarte.png', 'G', 'materialien/nassstein/nassstein_farbe.png'),
                                     ('bodenkarte.png', 'B', '../level1/materialien/waldboden_erde/waldboden_erde_farbe.png')]}},
    'wald': {'net': '../level2/materialien/kaustik/kaustik_*.png',
             'sites': {'ruine': 'fundort_ruine', 'altar': 'fundort_altar', 'quelle': 'fundort_quelle', 'schrein': 'fundort_schrein', 'lager': 'fundort_lager'},
             'ground': {'base': 'materialien/waldboden_erde/waldboden_erde_farbe.png',
                        'layers': [('bodenkarte.png', 'R', 'materialien/waldboden_moos/waldboden_moos_farbe.png'),
                                   ('bodenkarte.png', 'G', 'materialien/waldboden_laub/waldboden_laub_farbe.png'),
                                   ('bodenkarte.png', 'B', 'materialien/weg_platten/weg_platten_farbe.png'),
                                   ('bodenkarte_2.png', 'R', 'materialien/bosslichtung_boden/bosslichtung_boden_farbe.png')]}},
    # the castle Claude built (08.12.2026): slate slabs, cobbles on the ways, the great blocks of the upper court, tiles in
    # the rooms, turf at the feet of walls; no water, the sites come from the placement
    'nebelgrat': {'ground': {'base': 'materialien/boden_schieferplatten/boden_schieferplatten_farbe.png',
                             'layers': [('bodenkarte.png', 'R', 'materialien/boden_kopfstein/boden_kopfstein_farbe.png'),
                                        ('bodenkarte.png', 'G', 'materialien/boden_quader/boden_quader_farbe.png'),
                                        ('bodenkarte.png', 'B', 'materialien/boden_fliesen/boden_fliesen_farbe.png'),
                                        ('bodenkarte_2.png', 'R', 'materialien/boden_grasnarbe/boden_grasnarbe_farbe.png')]}},
}
# worlds whose kit is prepared but not in the GameMaker game: --dry reads them like KITS; the Godot import reads their ground
PENDING: dict[str, dict] = {
    # the desert level of the Godot version (24.12.2026, GameMaker does not get it): paving of the city, over it the sand
    # of the rim, the great slabs of bridges and ways, the starry ceiling that is the floor inside the pyramid
    'goldstadt': {'ground': {'base': 'materialien/boden_pflaster/boden_pflaster_farbe.png',
                             'layers': [('bodenkarte.png', 'R', 'materialien/boden_sand/boden_sand_farbe.png'),
                                        ('bodenkarte.png', 'G', 'materialien/boden_block/boden_block_farbe.png'),
                                        ('bodenkarte.png', 'B', 'materialien/boden_decke/boden_decke_farbe.png')]}},
    # the desert of glass (24.12.2026): three of its pictures are data for the glass ground of the Godot version
    # (glass_ground.gdshader), the maps say where sand lies, where the glass is clear and where it glows
    'glaswueste': {'ground': {'shader': 'glass', 'base': 'materialien/glas_platten/glas_platten_farbe.png',
                              'layers': [('bodenkarte.png', 'R', 'materialien/boden_sand/boden_sand_farbe.png'),
                                         ('bodenkarte.png', 'G', 'materialien/glas_adern/glas_adern_farbe.png'),
                                         ('bodenkarte.png', 'B', 'materialien/glas_tiefe/glas_tiefe_farbe.png')]}},
}
M, MID, SIZE = 48.0, 2048.0, 4096
WING_OPEN = 95.0
OCCLUDER = ('struktur', 'tor', 'torfluegel', 'anbau', 'occluder', 'stamm', 'beweglich', 'insel')   # roles that can hide a figure (insel: statues, pillars, bowls)
FADE = ('krone', 'ueberhang')   # roles that fade around the hero instead (crowns of trees, arcades, frames of gates)
FLAME = {'licht_feuer': 0, 'licht_kerze': 1, 'licht_laterne': 2}
LIGHT = {'licht_feuer': 0, 'licht_kerze': 1, 'licht_laterne': 2, 'licht_koralle': 3, 'licht_bluete': 4, 'licht_pflanze': 5}
SITE_KIND = {'ruine': 'ruin', 'altar': 'altar', 'quelle': 'spring', 'schrein': 'shrine', 'lager': 'camp'}
GROUND_TILE_M, GUTTER, WATER_CELL, ATLAS_MAX = 8.0, 4, 16, 4096
ISLAND_H, ISLAND_CELL, ISLAND_FREE, ISLAND_R = .45 * 48, 12.0, 52.0, 30.0   # taller blocks; grid; free middle; largest circle   # a ground material (1024 texels) repeats every 8 m (128 texels a metre)
# what the builder knows of a delivery (--dry lists everything else): roles of the placed pieces, keys of an instance
# and of the plan. The other plan keys repeat the floor plan and are not read here.
ROLES = OCCLUDER + FADE + ('boden', 'flachdekor', 'belag', 'schwelle', 'insel', 'kulisse', 'wanddekor')
ENTRY_KEYS = ('teil', 'position_m', 'drehung_z_grad', 'skalierung', 'rolle', 'drehpunkt_m', 'grundriss_id', 'grundriss_ids', 'sichtbar_vorschau', 'zustand',
              'baum_id', 'ausblendbar', 'platz_id', 'wasserpass', 'tor_id')
PLAN_KEYS = ('teile', 'version', 'level', 'einheit', 'achsen', 'grundriss', 'grundriss_sha256', 'modellbasis', 'sichtbare_dreiecke_fensterprobe_max',
             'wasser', 'spawnzonen', 'start', 'bossarena', 'tore', 'torverschluesse', 'bodenkarten', 'wasserkarte', 'bodenoeffnungen', 'abstieg',
             'fundort_teile', 'reservierte_teile')


def rel(key: str) -> str:
    return f'datafiles/world3d/{key}'


def gx(x: float) -> float:
    return round(MID + x * M, 2)


def gy(y: float) -> float:
    return round(MID - y * M, 2)


def source(base: Path, teil: str) -> tuple[str, Path]:
    """Name in the game and folder of a piece: "<folder>/<piece>" is the piece of another world's kit."""
    if '/' in teil:
        folder, name = teil.split('/', 1)
        return name, base.parent / folder / 'bausatz' / name
    return teil, base / 'bausatz' / teil


def light_kind(piece: str, arts: list[str]) -> int:
    """Kind of light of a piece: its name where the sunken temple decides (corals blue, blossoms violet, though both
    carry coral markers), else the kind of its markers."""
    if piece.startswith('koralle'):
        return 3
    if piece.startswith('bluete'):
        return 4
    if piece.startswith('feuerschale'):
        return 0
    if 'laterne' in piece:
        return 2
    for art in ('licht_feuer', 'licht_laterne', 'licht_koralle', 'licht_bluete', 'licht_pflanze'):
        if art in arts:
            return LIGHT[art]
    return 1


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


def png_bytes(im) -> bytes:
    out = io.BytesIO()
    im.save(out, 'PNG', optimize=False, compress_level=9)
    return out.getvalue()


def has_alpha(path: Path) -> bool:
    from PIL import Image
    im = Image.open(path)
    return im.mode in ('RGBA', 'LA') and im.getchannel('A').getextrema()[0] < 250


def ground_files(base: Path, cfg: dict) -> tuple[dict[str, bytes], dict]:
    """Atlas of the ground materials (base first, each tile with a gutter of its own wrapped texels, so the game can
    repeat a tile inside the atlas without seams) and the map of their cover over the level. The tiles lie in a grid of
    `cols` columns, row by row, so that no side of the atlas passes ATLAS_MAX, a texture size every GPU takes (a
    column of five tiles was 5160 texels high, 06.12.2026)."""
    import numpy as np
    from PIL import Image
    mats = [cfg['base']] + [layer[2] for layer in cfg['layers']]
    tiles = [np.asarray(Image.open((base / m).resolve()).convert('RGB')) for m in mats]
    size = tiles[0].shape[0]
    assert all(t.shape[:2] == (size, size) for t in tiles), 'ground materials of different size'
    cell = size + 2 * GUTTER
    cols = math.ceil(math.sqrt(len(tiles)))
    rows = math.ceil(len(tiles) / cols)
    assert cols * cell <= ATLAS_MAX and rows * cell <= ATLAS_MAX, 'ground atlas larger than ATLAS_MAX'
    atlas = np.zeros((rows * cell, cols * cell, 3), np.uint8)
    for i, t in enumerate(tiles):
        r, c = divmod(i, cols)
        atlas[r * cell:(r + 1) * cell, c * cell:(c + 1) * cell] = np.pad(t, ((GUTTER, GUTTER), (GUTTER, GUTTER), (0, 0)), mode='wrap')
    maps: dict[str, object] = {}
    chans = []
    for name, ch, _ in cfg['layers']:
        if name not in maps:
            maps[name] = Image.open(base / name).convert('RGB')
        chans.append(np.asarray(maps[name].getchannel(ch)))
    side = chans[0].shape
    while len(chans) < 3:
        chans.append(np.zeros(side, np.uint8))
    # the fourth layer is kept as 1 - cover in alpha: an opaque map where it is absent (a full cover of the last layer
    # decides the colour alone, so nothing is lost if alpha ever darkens the other channels)
    alpha = 255 - chans[3] if len(chans) > 3 else np.full(side, 255, np.uint8)
    gmap = np.dstack(chans[:3] + [alpha]).astype(np.uint8)
    files = {'tex_ground_atlas.png': png_bytes(Image.fromarray(atlas)), 'tex_ground_map.png': png_bytes(Image.fromarray(gmap, 'RGBA'))}
    info = {'atlas': 'tex_ground_atlas.png', 'map': 'tex_ground_map.png', 'layers': len(cfg['layers']), 'size': size, 'gutter': GUTTER,
            'tile': round(GROUND_TILE_M * M, 2), 'w': atlas.shape[1], 'h': atlas.shape[0], 'cols': cols}
    return files, info


def water_files(base: Path, name: str) -> tuple[dict[str, bytes], dict]:
    """Mask of the shallow water (white: water) as a texture over the level, and a coarse grid of it for the game's
    effects (one byte per cell of WATER_CELL units: 1 where most of the cell is water)."""
    import numpy as np
    from PIL import Image
    im = Image.open(base / name).convert('L')
    cols = SIZE // WATER_CELL
    small = np.asarray(im.resize((cols, cols), Image.Resampling.BOX))
    grid = (small >= 128).astype(np.uint8)
    files = {'tex_water_mask.png': png_bytes(im.convert('RGB')), 'water_grid.bin': grid.tobytes()}
    return files, {'mask': 'tex_water_mask.png', 'grid': 'water_grid.bin', 'cols': cols, 'rows': cols, 'cell': WATER_CELL}


def islands(parts: dict) -> list[list[float]]:
    """Collision islands of a piece of a place (Codex leaves them to the integration): the footprint of everything
    taller than ISLAND_H on a grid, outside the free middle where the hero stands to explore the place (an arch over
    the middle blocks only at its feet), covered by circles of at most ISLAND_R."""
    cells = set()
    for d in parts.values():
        b = d['bytes']
        for o in range(0, len(b), CO.FMT.size):
            x, y, z = CO.FMT.unpack_from(b, o)[:3]
            if z < -ISLAND_H:
                c = (math.floor(x / ISLAND_CELL), math.floor(y / ISLAND_CELL))
                if math.hypot((c[0] + .5) * ISLAND_CELL, (c[1] + .5) * ISLAND_CELL) > ISLAND_FREE + ISLAND_CELL:
                    cells.add(c)
    pts = sorted(((cx + .5) * ISLAND_CELL, (cy + .5) * ISLAND_CELL) for cx, cy in cells)
    out = []
    while pts:
        seed, reach = pts[0], ISLAND_R
        while True:   # the cells near the seed, fewer until their circle fits ISLAND_R
            group = [p for p in pts if math.hypot(p[0] - seed[0], p[1] - seed[1]) <= reach]
            cx, cy = sum(p[0] for p in group) / len(group), sum(p[1] for p in group) / len(group)
            r = max(math.hypot(p[0] - cx, p[1] - cy) for p in group) + ISLAND_CELL * .5
            if r <= ISLAND_R or reach < ISLAND_CELL:
                break
            reach *= .75
        pts = [p for p in pts if p not in group]
        r = min(r, ISLAND_R, math.hypot(cx, cy) - ISLAND_FREE)
        if r >= 8:
            out.append([round(cx, 1), round(cy, 1), round(r, 1)])
    return out


def build(key: str, notes: list[str] | None = None) -> dict[str, bytes]:
    """The game files of a world, by name. notes (--dry): collects what is missing instead of stopping at it."""
    base, cfg = AP.WORLD3D_DIRS[key], KITS.get(key) or PENDING.get(key, {})
    CO.ORIGIN = 0.0  # piece-local coordinates: the game moves a piece to its place with a matrix
    plan = json.loads((base / 'platzierung.json').read_text(encoding='utf-8'))
    sites_src = plan.get('fundort_teile') or cfg.get('sites') or {}
    reserved = []   # pieces the placement reserves a place for (the outer gate of the temple in the forest)
    for r in plan.get('reservierte_teile', []):
        src = r.get('vorgesehene_quelle', '')
        parts = src.split('/')
        if len(parts) >= 3 and parts[1] == 'bausatz':
            reserved.append((f'{parts[0]}/{parts[2]}', r))
    extra = [c['teil'] for c in plan.get('torverschluesse', [])] + list(sites_src.values()) + [n for n, _ in reserved]
    for n, _ in reserved:   # wings of a reserved gate, from its description
        name, folder = source(base, n)
        info = folder / f'{name}.json'
        if info.is_file():
            extra += [n.rsplit('/', 1)[0] + '/' + w['teil'] if '/' in n else w['teil'] for w in json.loads(info.read_text(encoding='utf-8')).get('fluegel', [])]
    teile = sorted({t['teil'] for t in plan['teile']} | set(extra))
    files: dict[str, bytes] = {}

    def miss(text: str):
        if notes is None:
            raise FileNotFoundError(text)
        notes.append('FEHLT ' + text)

    def put(name: str, data: bytes, origin: str):
        if files.get(name, data) != data:
            text = f'zwei verschiedene Dateien heissen {name} (zweite: {origin})'
            if notes is None:
                raise ValueError(text)
            notes.append('FEHLER ' + text)
        files[name] = data

    def texture(obj: Path, path: str | None) -> str:
        if not path:
            return ''
        src = (obj.parent / path).resolve()
        tex = f'tex_{src.stem}.png'
        if not src.is_file():
            miss(f'Textur {path} von {obj.name}')
            return ''
        put(tex, src.read_bytes(), str(src.relative_to(ROOT)))
        return tex

    pieces, marks, usable, names = [], {}, [], {}
    for teil in teile:
        name, folder = source(base, teil)
        obj = folder / f'{name}.obj'
        if not obj.is_file():
            miss(f'{obj.relative_to(base.parent).as_posix()}')
            continue
        if name in names.values():
            miss(f'zwei Teile heissen {name}')
            continue
        parts, bounds = CO.convert(obj)
        out = []
        for mat, d in sorted(parts.items()):
            tex_ok = bool(d['texture']) and (obj.parent / d['texture']).resolve().is_file()
            # alpha in the texture: a decal flat on the floor is blended (1), anything taller is cut out (2: leaves,
            # ferns, vines; alpha test, it writes depth and never hides a figure)
            decal = (1 if bounds[1][2] - bounds[0][2] < 8 else 2) if tex_ok and has_alpha((obj.parent / d['texture']).resolve()) else 0
            fn = f'{name}__{mat}.vbuf'
            put(fn, d['bytes'], str(obj.relative_to(ROOT)))
            out.append({'file': fn, 'texture': texture(obj, d['texture']), 'glow': texture(obj, d['glow']), 'decal': decal, 'vertices': d['vertices']})
        out.sort(key=lambda p: (p['decal'], p['file']))
        size = [round(bounds[1][i] - bounds[0][i], 1) for i in range(3)]
        info = folder / f'{name}.json'
        desc = json.loads(info.read_text(encoding='utf-8')) if info.is_file() else {}
        if not info.is_file():
            miss(f'{info.relative_to(base.parent).as_posix()}')
        marks[teil] = desc.get('licht_marker', [])
        arts = [mk['art'] for mk in marks[teil]]
        lk = light_kind(name, arts)
        local = [[lk, FLAME.get(mk['art'], -1), round(mk['position_m'][0] * M, 1), round(-mk['position_m'][1] * M, 1), round(mk['position_m'][2] * M, 1)]
                 for mk in marks[teil]]
        solid = round(min(size[0], size[1]) * .4, 1) if desc.get('blockiert') else 0
        pieces.append({'name': name, 'parts': out, 'size': size, 'marks': local, 'solid': solid})
        if teil in sites_src.values():
            pieces[-1]['islands'] = islands(parts)
        names[teil] = name
        usable.append(teil)

    place, lights, flames = [], [], []

    def add(teil: str, pos, r, sc, role):
        i = usable.index(teil)
        flag = (1 if role in OCCLUDER else 0) | (2 if role in FADE else 0)
        place.extend([i, gx(pos[0]), gy(pos[1]), round(-pos[2] * M, 2), round(r % 360, 3), round(sc[0], 6), round(sc[1], 6), round(sc[2], 6), flag])
        pts = []
        for mk in marks[teil]:
            m = mk['position_m']
            q = rot((m[0] * sc[0], m[1] * sc[1]), r)
            p = [round(MID + (pos[0] + q[0]) * M, 1), round(MID - (pos[1] + q[1]) * M, 1), round((pos[2] + m[2] * sc[2]) * M, 1)]
            pts.append(p)
            if mk['art'] in FLAME:
                flames.extend([FLAME[mk['art']]] + p)
        if pts:
            lights.extend([light_kind(names[teil], [mk['art'] for mk in marks[teil]])] + [round(sum(p[i] for p in pts) / len(pts), 1) for i in range(3)])

    for t in sorted((t for t in plan['teile'] if t['teil'] in usable), key=lambda t: usable.index(t['teil'])):
        pos, r = list(t['position_m']), t['drehung_z_grad']
        if t['rolle'] == 'torfluegel':
            pos, r = open_wing(t)
        add(t['teil'], pos, r, t['skalierung'], t['rolle'])
    for n, res in reserved:   # a reserved gate stands closed, its wings at their places in the frame
        if n not in usable:
            continue
        p0 = res['position_m']
        add(n, p0, 0, [1, 1, 1], 'tor')
        name, folder = source(base, n)
        for w in json.loads((folder / f'{name}.json').read_text(encoding='utf-8')).get('fluegel', []):
            wn = n.rsplit('/', 1)[0] + '/' + w['teil'] if '/' in n else w['teil']
            if wn in usable:
                add(wn, [p0[0] + w['position_m'][0], p0[1] + w['position_m'][1], p0[2] + w['position_m'][2]], 0, [1, 1, 1], 'tor')

    gates = []
    if plan.get('torverschluesse'):
        ids = [t['id'] for t in json.loads((base / plan.get('grundriss', 'grundriss/grundriss.json')).read_text(encoding='utf-8-sig'))['tore']]
        for c in plan['torverschluesse']:
            if c['teil'] in usable and c['tor_id'] in ids:
                gates.append([ids.index(c['tor_id']), usable.index(c['teil']), gx(c['position_m'][0]), gy(c['position_m'][1]), round(c['drehung_z_grad'] % 360, 3)])
            else:
                miss(f'Verschluss {c["teil"]} fuer {c["tor_id"]}')
    sites = {SITE_KIND[k]: names[v] for k, v in sorted(sites_src.items()) if k in SITE_KIND and v in names}

    stone, net, ground, water = '', [], None, None
    if cfg.get('stone'):
        src = base / cfg['stone']
        stone = f'tex_{src.stem}.png'
        put(stone, src.read_bytes(), str(src))
    if cfg.get('net'):
        folder, pattern = (base / cfg['net']).resolve().parent, Path(cfg['net']).name
        for src in sorted(folder.glob(pattern)):
            put(f'tex_{src.stem}.png', png_rgb(src), str(src))
            net.append(f'tex_{src.stem}.png')
    if cfg.get('ground'):
        gf, ground = ground_files(base, cfg['ground'])
        for f, d in gf.items():
            put(f, d, 'ground')
    if plan.get('wasserkarte') and (base / plan['wasserkarte']).is_file():
        wf, water = water_files(base, plan['wasserkarte'])
        for f, d in wf.items():
            put(f, d, 'water')
    holes = [[gx(h['rechteck'][0]), gy(h['rechteck'][3]), gx(h['rechteck'][2]), gy(h['rechteck'][1])] for h in plan.get('bodenoeffnungen', [])]
    deep = []
    if plan.get('abstieg', {}).get('wasser_rechteck_m'):
        a = plan['abstieg']
        r = a['wasser_rechteck_m']
        deep = [gx(r[0]), gy(r[3]), gx(r[2]), gy(r[1]), round(-a['wasser_z_m'] * M, 2)]
    kit = {'format': 'pos3f_nrm3f_rgba8_uv2f', 'stride': CO.FMT.size, 'pieces': pieces, 'place': place, 'lights': lights, 'flames': flames,
           'stone': stone, 'net': net, 'gates': gates, 'sites': sites, 'holes': holes, 'deep': deep}
    if ground:
        kit['ground'] = ground
    if water:
        kit['water'] = water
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
    extra = ', '.join(k for k in ('ground', 'water') if k in kit)
    return (f'{len(files)} Dateien, {mb:.1f} MB: {len(kit["pieces"])} Teile ({tris} Dreiecke), {len(kit["place"]) // 9} Plaetze, '
            f'{len(kit["lights"]) // 4} Lichter, {len(kit["flames"]) // 4} Flammenpunkte, {len(kit["net"])} Netzbilder, {len(kit["gates"])} Torverschluesse, '
            f'{len(kit["sites"])} Fundort-Teile' + (f', {extra}' if extra else ''))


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
    print(f'  Dreiecke aller Plaetze zusammen: {sum(tri.get(source(base, n)[0], 0) * c for n, c in use.items())}')
    plan_file = base / plan.get('grundriss', 'grundriss/grundriss.json')
    # the hash was taken from the file as it lay on the disk: accept it for either line ending (Git stores the file with LF)
    raw = plan_file.read_bytes().replace(b'\r\n', b'\n') if plan_file.is_file() else b''
    if plan.get('grundriss_sha256') and plan_file.is_file() and plan['grundriss_sha256'] not in (hashlib.sha256(b).hexdigest() for b in (raw, raw.replace(b'\n', b'\r\n'))):
        notes.append('FEHLER grundriss_sha256 passt nicht zum Grundriss auf der Platte (Platzierung auf altem Grundriss gebaut?)')
    built = {pc['name'] for pc in kit['pieces']}
    unplaced = sorted(p.name for p in (base / 'bausatz').iterdir() if p.is_dir() and p.name not in built)

    def count(items):
        return ', '.join(f'{k} x{n}' for k, n in sorted(collections.Counter(items).items()))

    roles = [t['rolle'] for t in plan['teile'] if t['rolle'] not in ROLES]
    entry = [k for t in plan['teile'] for k in t if k not in ENTRY_KEYS]
    top = [k for k in plan if k not in PLAN_KEYS]
    if key not in KITS:
        notes.append(f'HINWEIS {key} ist nicht im Spiel (Tabelle KITS)' + ('' if key in PENDING else ': Boden, Netz und Fundorte nur nach der Platzierung'))
    for title, text in (('Rollen ohne Regel im Bauer (werden wie Dekor gezeichnet)', count(roles)),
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
