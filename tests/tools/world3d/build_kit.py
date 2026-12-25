"""Tables and helpers of the kits of the 3D worlds, read by tests/tools/godot/import_assets.py (import_world).

KITS and PENDING name for every world what lies under its placement (FirstGame_ArtPack/world3d/<folder>/platzierung.json):
the ground materials and their maps, and the pieces of the places of a run where the placement names none. The functions
find a piece's source, the kind of its light, whether a texture has an alpha, and the islands of a piece that block feet.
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
sys.path.insert(0, str(Path(__file__).resolve().parent))
import art_paths as AP  # noqa: E402
import convert_obj as CO  # noqa: E402

# Worlds whose kit the game ships, by key, with what the builder adds beside the placed pieces (paths under the
# world's folder): stone = texture of the built base, net = pictures of the net of light under the water, ground =
# base material and the layers over it (map, channel, material; README of the delivery), sites = pieces of the places of
# a run where the placement names none. A world joins this table with its integration; until then only --dry reads it.
KITS = {
    'schrein': {'stone': 'materialien/kalkstein/kalkstein_farbe.png', 'net': 'materialien/kaustik/kaustik_*.png', 'cliff': 'materialien/riffstein/riffstein_farbe.png',
                'ground': {'base': 'materialien/inselsand/inselsand_farbe.png',
                           'layers': [('bodenkarte.png', 'R', 'materialien/inselpflaster/inselpflaster_farbe.png'),
                                      ('bodenkarte.png', 'G', 'materialien/inselgras/inselgras_farbe.png'),
                                      ('bodenkarte.png', 'B', 'materialien/muschelkies/muschelkies_farbe.png')]},
                'sites': {'ruine': 'fundort_ruine', 'altar': 'fundort_altar', 'quelle': 'fundort_quelle', 'schrein': 'fundort_schrein', 'lager': 'fundort_lager'}},
    'tempel': {'net': '../level2/materialien/kaustik/kaustik_*.png', 'cliff': 'materialien/tempelquader/tempelquader_farbe.png',
               'ground': {'base': 'materialien/hofpflaster/hofpflaster_farbe.png',
                          'layers': [('bodenkarte.png', 'R', 'materialien/hallenfliesen/hallenfliesen_farbe.png'),
                                     ('bodenkarte.png', 'G', 'materialien/nassstein/nassstein_farbe.png'),
                                     ('bodenkarte.png', 'B', '../level1/materialien/waldboden_erde/waldboden_erde_farbe.png')]}},
    'wald': {'net': '../level2/materialien/kaustik/kaustik_*.png', 'cliff': 'materialien/fels_schlucht/fels_schlucht_farbe.png',
             'sites': {'ruine': 'fundort_ruine', 'altar': 'fundort_altar', 'quelle': 'fundort_quelle', 'schrein': 'fundort_schrein', 'lager': 'fundort_lager'},
             'ground': {'base': 'materialien/waldboden_erde/waldboden_erde_farbe.png',
                        'layers': [('bodenkarte.png', 'R', 'materialien/waldboden_moos/waldboden_moos_farbe.png'),
                                   ('bodenkarte.png', 'G', 'materialien/waldboden_laub/waldboden_laub_farbe.png'),
                                   ('bodenkarte.png', 'B', 'materialien/weg_platten/weg_platten_farbe.png'),
                                   ('bodenkarte_2.png', 'R', 'materialien/bosslichtung_boden/bosslichtung_boden_farbe.png')]}},
    # the castle Claude built (08.12.2026): slate slabs, cobbles on the ways, the great blocks of the upper court, tiles in
    # the rooms, turf at the feet of walls; no water, the sites come from the placement
    'nebelgrat': {'cliff': 'materialien/schiefer_fels/schiefer_fels_farbe.png', 'ground': {'base': 'materialien/boden_schieferplatten/boden_schieferplatten_farbe.png',
                             'layers': [('bodenkarte.png', 'R', 'materialien/boden_kopfstein/boden_kopfstein_farbe.png'),
                                        ('bodenkarte.png', 'G', 'materialien/boden_quader/boden_quader_farbe.png'),
                                        ('bodenkarte.png', 'B', 'materialien/boden_fliesen/boden_fliesen_farbe.png'),
                                        ('bodenkarte_2.png', 'R', 'materialien/boden_grasnarbe/boden_grasnarbe_farbe.png')]}},
}
# the worlds of the desert (24.12.2026)
PENDING: dict[str, dict] = {
    # the desert level of the Godot version (24.12.2026): paving of the city, over it the sand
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
FLAME = {'licht_feuer': 0, 'licht_kerze': 1, 'licht_laterne': 2}
LIGHT = {'licht_feuer': 0, 'licht_kerze': 1, 'licht_laterne': 2, 'licht_koralle': 3, 'licht_bluete': 4, 'licht_pflanze': 5}
SITE_KIND = {'ruine': 'ruin', 'altar': 'altar', 'quelle': 'spring', 'schrein': 'shrine', 'lager': 'camp'}
GROUND_TILE_M, GUTTER, WATER_CELL, ATLAS_MAX = 8.0, 4, 16, 4096
ISLAND_H, ISLAND_CELL, ISLAND_FREE, ISLAND_R = .45 * 48, 12.0, 52.0, 30.0   # taller blocks; grid; free middle; largest circle   # a ground material (1024 texels) repeats every 8 m (128 texels a metre)
# what the builder knows of a delivery (--dry lists everything else): roles of the placed pieces, keys of an instance
# and of the plan. The other plan keys repeat the floor plan and are not read here.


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


def has_alpha(path: Path) -> bool:
    from PIL import Image
    im = Image.open(path)
    return im.mode in ('RGBA', 'LA') and im.getchannel('A').getextrema()[0] < 250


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
