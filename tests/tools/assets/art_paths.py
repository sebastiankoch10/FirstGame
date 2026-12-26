"""Central path table for the source art under FirstGame_ArtPack (docs/Design/Assets & Pipeline.md, section 4).

Every tool reads its source folders only from here, so a later move changes this file alone. Usage from any tool:

    sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'assets')); import art_paths as AP
    pictures = AP.DRAGON_PAINTED / 'vorschlaege'

`python tests/tools/assets/art_paths.py --check` lists every constant, fails when a folder is missing and reports code
references to the art folder outside this table (comments and docstrings excluded).
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
ART = ROOT / 'FirstGame_ArtPack'
FIGURE_STANDARD = ART / 'figuren_standard_2026-12'  # the reference for every figure (user 23.12.2026)
SKELETONS_PAINTED = ART / 'skelette_2026-12'  # chosen skeleton looks (user 23.12.2026)
HEROES_PAINTED = ART / 'helden_2026-12'   # Samurai, Arkanistin and fox in the figure standard, looks chosen by the user (23.12.2026); bildki/helden.py
ENEMIES_PAINTED = ART / 'gegner_2026-12'   # enemies in the figure standard, looks chosen by the user (24.12.2026); bildki/helden.py, wesen.py
FIGURE_CHOICES = ART / 'auswahl_2026-12' / 'gewaehlt'   # the picture of every look the user chose on 24.12.2026; bildki/wesen.py

# interface
UI_METAL = ART / 'ui' / 'rahmen_2026-12'   # the painted metal frame and ring of windows, cards and globes (user 26.12.2026, "1 Gemalt"); ui/metal.py


# enemies and bosses
FOREST_ENEMIES_2026_11 = ART / 'enemies' / 'forest_enemies_2026-11'   # six forest enemies and their effects (Codex, 29.11.2026); enemies/import_forest_enemies.py
DRAGON_PAINTED = ART / 'bosses' / 'drache_2026-12'                # Aschenfluegel in the figure standard, look chosen by the user (23.12.2026); bildki/drache.py
RIVAL_PAINTED = ART / 'bosses' / 'rivale_2026-12'                 # the Erzrivale, look chosen by the user (26.12.2026); bildki/ritter.py
CHOR_PAINTED = ART / 'bosses' / 'chor_2026-12'                    # Der Chor in the figure standard, faces chosen by the user (24.12.2026); bildki/chor.py
GODOT_FIGURES = ART / 'bosses' / 'figuren_godot_2026-12'   # finished poses of Seidenkoenigin, Glasheilige, Aschebraut and the golem of the minibosses; godot/import_assets.py
BOSS_COURT = ART / 'bosses' / 'court_2026-12'
BOSS_SELECTION = ART / 'bosses' / 'selection_concepts_2026-12-14'   # 15 boss concepts (14.12.2026); bildki/vorschlaege.py
BOSS_DESIGNS_2026_11 = ART / 'bosses' / 'directional_2026-11'        # boss figures (Codex, 29.11.2026)
# effects and environment
GODOT_ABILITY_SHEETS = ART / 'vfx' / 'godot_faehigkeiten_2026-12-21'   # contact sheets of the abilities from Godot (K81 package 2); godot/record_abilities.py
# 3D world (05.12.2026): Codex models in Blender, Claude lays out the floor plan; world3d/build_grundriss.py
WORLD3D = ART / 'world3d'
# one source folder per world, by world key (06.12.2026). The folders keep their first names, Codex works in them:
# level1 = forest (level 1), tempel = temple (level 2), level2 = sunken temple (level 3 since the order of 06.12.2026).
# Game files (godot/assets/world/<key>) and tools go by the key.
WORLD3D_DIRS = {'wald': WORLD3D / 'level1', 'tempel': WORLD3D / 'tempel', 'schrein': WORLD3D / 'level2', 'nebelgrat': WORLD3D / 'nebelgrat',
                'goldstadt': WORLD3D / 'goldstadt', 'glaswueste': WORLD3D / 'glaswueste'}


def _code_refs():
    """Code lines (not comments or docstrings) outside this table that name the art folder."""
    hits = []
    files = list((ROOT / 'tests').rglob('*.py')) + list((ROOT / 'Audio').rglob('*.py'))
    for f in files:
        if f.resolve() == Path(__file__).resolve():
            continue
        text = f.read_text(encoding='utf-8', errors='replace')
        text = re.sub(r'(\'\'\'|""")[\s\S]*?\1', '', text)       # drop docstrings
        for n, line in enumerate(text.splitlines(), 1):
            code = line.split('#', 1)[0]
            if re.search(r"""(['"/])FirstGame_ArtPack(['"/])""", code) and 'lines=[' not in code:
                hits.append(f'{f.relative_to(ROOT).as_posix()}:{n}')
    return hits


if __name__ == '__main__' and '--check' in sys.argv:
    gone = 0
    for k, v in sorted(globals().items()):
        if k.isupper() and isinstance(v, Path) and k != 'ROOT':
            gone += not v.exists()
            print(f'{k:18} {"ok " if v.exists() else "FEHLT"} {v.relative_to(ROOT).as_posix()}')
    refs = _code_refs()
    print(f'Code-Verweise ausserhalb der Tabelle: {len(refs)}')
    for r in refs:
        print('  ' + r)
    sys.exit(1 if refs or gone else 0)
