"""Kit pieces of Codex for the 3D level 2 as game files (05.12.2026, docs/Systeme/Welt 3D.md).

Converts every piece under FirstGame_ArtPack/world3d/level2/bausatz/<piece>/<piece>.obj into vertex buffers with the
origin at the piece's own foot (convert_obj.py, game units, up = -z) and copies the colour textures:

  datafiles/world3d/level2/<piece>__<material>.vbuf
  datafiles/world3d/level2/tex_<name>.png
  datafiles/world3d/level2/kit.json      pieces -> parts (file, texture, colour), size in units

and registers the files as Included Files in FirstGame.yyp (GameMaker closed). The game loads them in w3_room_start
(scripts/world3d); the places come from the floor plan (write_level2_data.py).

  python tests/tools/world3d/build_level2_kit.py [--check]
"""
from __future__ import annotations

import json
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'assets'))
sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'levels'))
sys.path.insert(0, str(Path(__file__).resolve().parent))
import art_paths as AP  # noqa: E402
import convert_obj as CO  # noqa: E402

SRC = AP.WORLD3D_LEVEL2 / 'bausatz'
REL = 'datafiles/world3d/level2'
OUT = ROOT / REL
# pieces the game places from the floor plan today (decor of the style sample waits for Codex' package 3)
PIECES = ('saeule', 'saeule_bruch', 'bogen', 'fels_gross', 'fels_klein', 'feuerschale')


def build() -> dict[str, bytes]:
    CO.ORIGIN = 0.0  # piece-local coordinates: the game moves a piece to its place with a matrix
    files: dict[str, bytes] = {}
    kit = {'format': 'pos3f_nrm3f_rgba8_uv2f', 'stride': CO.FMT.size, 'pieces': {}}
    for name in PIECES:
        obj = SRC / name / f'{name}.obj'
        parts, bounds = CO.convert(obj)
        out = []
        for mat, d in sorted(parts.items()):
            tex = ''
            if d['texture']:
                src = (obj.parent / d['texture']).resolve()
                tex = f'tex_{src.stem}.png'
                files[tex] = src.read_bytes()
            fn = f'{name}__{mat}.vbuf'
            files[fn] = d['bytes']
            out.append({'file': fn, 'texture': tex, 'colour': d['colour'], 'vertices': d['vertices']})
        kit['pieces'][name] = {'parts': out, 'size': [round(bounds[1][i] - bounds[0][i], 1) for i in range(3)]}
    # the limestone also covers floor, walls and plinths built from the floor plan
    lime = AP.WORLD3D_LEVEL2 / 'materialien' / 'kalkstein' / 'kalkstein_farbe.png'
    files['tex_kalkstein_farbe.png'] = lime.read_bytes()
    kit['stone'] = 'tex_kalkstein_farbe.png'
    files['kit.json'] = (json.dumps(kit, indent=1, ensure_ascii=False) + '\n').encode('utf-8')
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
    mb = sum(len(d) for d in files.values()) / 1e6
    print(f'{n} Dateien, {mb:.1f} MB nach {REL}')
    return 0


if __name__ == '__main__':
    sys.exit(main())
