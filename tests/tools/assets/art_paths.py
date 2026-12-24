"""Central path table for the source art under FirstGame_ArtPack (docs/Design/Assets & Pipeline.md, section 4).

Every tool reads its source folders only from here, so a later move (git mv, step 3 of the migration plan)
changes this file alone. Usage from any tool:

    sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'assets')); import art_paths as AP
    frames = AP.DRAGON_BOSS / 'frames'

`python tests/tools/assets/art_paths.py --check` lists every constant with its existence and reports code
references to the art folder outside this table (comments and docstrings excluded).
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
ART = ROOT / 'FirstGame_ArtPack'
HERO_STUDY_3D = ART / 'characters' / 'sternengaertnerin_3d_2026-12'
FIGURE_STANDARD = ART / 'figuren_standard_2026-12'  # the reference for every figure (user 23.12.2026)
SKELETONS_PAINTED = ART / 'skelette_2026-12'  # chosen skeleton looks (user 23.12.2026)
HEROES_PAINTED = ART / 'helden_2026-12'   # Samurai, Arkanistin and fox in the figure standard, looks chosen by the user (23.12.2026); bildki/helden.py
ENEMIES_PAINTED = ART / 'gegner_2026-12'   # enemies in the figure standard, looks chosen by the user (24.12.2026); bildki/helden.py, wesen.py
FIGURE_CHOICES = ART / 'auswahl_2026-12' / 'gewaehlt'   # the picture of every look the user chose on 24.12.2026; bildki/wesen.py
SAMURAI_COMBOS = ART / 'characters' / 'samurai_combos_2026-12'
UI_REACTIONS = ART / 'ui' / 'symbole_reaktionen'
PROBE_TEMPEL = ART / 'probe_tempel_2026-12'  # painted sprites for K66, no game import
PIXEL_UMSTELLUNG = ART / 'pixel_umstellung_2026-12'  # K67, native resolution, no game import

# references and legacy (read-only)
REFERENCES = ART / 'references'
LEGACY = ART / '_legacy'
# characters
# (swordsman_v3, character_layers and base_neutral fed the figures removed on 29.11.2026; the folders stay as originals)
CLASS_OVERHAUL = ART / 'characters' / 'class_overhaul'                 # class effects (import_class_effects.py)
CHARACTER_DESIGNS_2026_11 = ART / 'characters' / 'entwuerfe_2026-11'   # player figures (Codex); characters/import_character_models.py
SAMURAI_DRAFTS_2026_11 = ART / 'characters' / 'samurai_animation_drafts_2026-11'   # fourth class (Codex, 29.11.2026); characters/import_samurai.py
HERO_FOX_2026_12 = ART / 'characters' / 'held_fuchs_2026-12'   # hero with morning star, Arkanistin, fox (Codex, 03.12.2026); characters/import_codex_figures.py
AUTO_HIT_POSES_2026_12 = ART / 'characters' / 'hits_2026-12'   # auto-hit poses of all classes (Codex, 03.12.2026); characters/import_codex_figures.py
CHARACTER_ALTERNATES_DESIGNS = ART / 'characters' / 'alternativen_2026-12-10'  # chosen alternate appearances
CHARACTER_ALTERNATES_ANIMATION = ART / 'characters' / 'alternativen_animation_2026-12-13'  # directed animation delivery, not imported
# enemies and bosses
MASTER_WORLD = ART / 'environment' / 'master_world'                  # forest world incl. skeleton frames
GUARDIANS = ART / 'enemies' / 'waechter_2026-12'   # guardians of the map places, forest and temples (Codex, 07.12.2026); enemies/import_guardians.py
FOREST_ENEMIES_2026_11 = ART / 'enemies' / 'forest_enemies_2026-11'   # six forest enemies and their effects (Codex, 29.11.2026); enemies/import_forest_enemies.py
DRAGON_BOSS = ART / 'bosses' / 'dragon_boss'                    # originals: never modify
DRAGON_PAINTED = ART / 'bosses' / 'drache_2026-12'                # Aschenfluegel in the figure standard, look chosen by the user (23.12.2026); bildki/drache.py
CHOR_PAINTED = ART / 'bosses' / 'chor_2026-12'                    # Der Chor in the figure standard, faces chosen by the user (24.12.2026); bildki/chor.py
BOSS_V2 = ART / 'bosses' / 'boss_v2'
GODOT_FIGURES = ART / 'bosses' / 'figuren_godot_2026-12'   # finished poses of Seidenkoenigin, Glasheilige, Aschebraut and the golem of the minibosses; godot/import_assets.py
BOSS_COURT = ART / 'bosses' / 'court_2026-12'
BOSS_SELECTION = ART / 'bosses' / 'selection_concepts_2026-12-14'   # 15 boss concepts (14.12.2026); bildki/vorschlaege.py
BOSS_DESIGNS_2026_11 = ART / 'bosses' / 'directional_2026-11'        # boss figures (Codex, 29.11.2026); bosses/import_boss_models.py
BOSS_ATLAS_DRAFTS_2026_11 = ART / 'bosses' / 'full_action_atlas_drafts_2026-11'   # Mireheart and astral witches (Codex, 29.11.2026); bosses/import_boss_models.py
HYDRA = ART / 'bosses' / 'hydra_2026-12'   # hydra of the sunken temple (agent, user 07.12.2026: without Codex); bosses/build_hydra.py
# live source of the miniboss models (golem, dragon), magnet orb and coin; the knight v2 sheets inside are unused.
# Kept whole (import_atmosphere_art.py reads it as one); the dragon_boss sources reference ../atmosphere_v2/frames.
ATMOSPHERE_V2 = ART / 'bosses' / 'atmosphere_v2'
# user interface
UI_ICONS_2026_11 = ART / 'ui' / 'icons_2026-11'   # icon sheets for abilities, talents and equipment (Codex, 29.11.2026); ui/import_icons.py
UI_PARTICLE = ART / 'ui' / 'elementarpartikel'   # neutral elemental pearl for the talent window (Codex, 06.12.2026); ui/import_ui_symbols.py
UI_MARKER = ART / 'ui' / 'marker'   # map marker in a grey ramp, 24 and 12 px, four setting frames (Codex, 07.12.2026); ui/import_ui_symbols.py
UI_FONT = ART / 'ui' / 'schrift'   # Pixel Operator (CC0), the type of the menus and the HUD (07.12.2026); ui/import_ui_fonts.py
UI_CONCEPTS_K75 = ART / 'ui' / 'konzepte_k75_2026-12-18'   # concept pictures of the new UI, three versions (agent, user 18.12.2026); ui/k75_concepts/build.py
UI_CONCEPTS_K78 = ART / 'ui' / 'konzepte_k78_2026-12-20'   # concept pictures of K78: buffs and debuffs, effects of fine pixels, symbols (agent, user 20.12.2026); ui/k78_concepts
SAMURAI_HEAVY_POSES = ART / 'characters' / 'hits_2026-12' / 'samurai_schwer'   # heavy hits 1-9 of the Samurai (Codex, 06.12.2026)
SAMURAI_CUT = ART / 'vfx' / 'stil_2026-12' / 'schnitt' / 'samurai' / 'c'        # Druckkamm, the band of her hits; vfx/import_samurai_heavy.py
# effects and environment
SPELL_V2 = ART / 'vfx' / 'spell_v2'
SPELL_CATALOG = SPELL_V2 / 'catalog.json'
GODOT_ABILITY_SHEETS = ART / 'vfx' / 'godot_faehigkeiten_2026-12-21'   # contact sheets of the abilities from Godot (K81 package 2); godot/record_abilities.py
TECHNIQUE_BOOK_2026_12 = ART / 'vfx' / 'stil_2026-12'   # grayscale source sheets; vfx/prepare_technique_book.py, imported by vfx/import_techniques.py
ABILITY_CONCEPTS_2026_12 = ART / 'vfx' / 'faehigkeiten_konzepte_2026-12'   # concept boards of the forms, three ideas per ability (agent, user 12.12.2026); art/ability_concepts/build.py
ENVIRONMENT = ART / 'environment' / 'environment'
# 3D world (05.12.2026): Codex models in Blender, Claude lays out the floor plan; world3d/build_grundriss.py
WORLD3D = ART / 'world3d'
# one source folder per world, by world key (06.12.2026). The folders keep their first names, Codex works in them:
# level1 = forest (level 1), tempel = temple (level 2), level2 = sunken temple (level 3 since the order of 06.12.2026).
# Game files (datafiles/world3d/<key>) and tools go by the key.
WORLD3D_DIRS = {'wald': WORLD3D / 'level1', 'tempel': WORLD3D / 'tempel', 'schrein': WORLD3D / 'level2', 'nebelgrat': WORLD3D / 'nebelgrat',
                'goldstadt': WORLD3D / 'goldstadt', 'glaswueste': WORLD3D / 'glaswueste'}


def level_dir(name: str) -> Path:
    """Generated level art folder (level_forest; the swamp and ashfrost folders were deleted on 02.12.2026)."""
    return ART / 'environment' / name


def _code_refs():
    """Code lines (not comments or docstrings) outside this table that name the art folder."""
    hits = []
    files = list((ROOT / 'tests').rglob('*.py')) + list((ROOT / 'QA' / 'tools').glob('*.py')) + list((ROOT / 'Audio').rglob('*.py'))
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


def _ps1_missing():
    """PowerShell tools cannot import this table, so they keep literal paths. Every literal FirstGame_ArtPack path in a
    .ps1 must exist (for a path continued by a variable or format placeholder: its static directory). Catches tools left
    behind by a folder move (26.11.: the prepare_*.ps1 still pointed at the pre-migration folders)."""
    checked, missing = 0, []
    files = list((ROOT / 'tests').rglob('*.ps1')) + list((ROOT / 'QA' / 'tools').glob('*.ps1')) + list((ROOT / 'Audio').rglob('*.ps1'))
    for f in files:
        if '_legacy' in f.parts:
            continue
        for n, line in enumerate(f.read_text(encoding='utf-8-sig', errors='replace').splitlines(), 1):
            for m in re.finditer(r"""FirstGame_ArtPack/([^'"+$\s{)]*)(.?)""", line.split('#', 1)[0]):
                rel, nxt = m.group(1), m.group(2)
                target = ART / rel
                if nxt in '+${' and nxt and not rel.endswith('/'):
                    target = target.parent        # dynamic continuation: only the static directory must exist
                checked += 1
                if not target.exists():
                    missing.append(f'{f.relative_to(ROOT).as_posix()}:{n} FirstGame_ArtPack/{rel}')
    return checked, missing


if __name__ == '__main__' and '--check' in sys.argv:
    for k, v in sorted(globals().items()):
        if k.isupper() and isinstance(v, Path) and k != 'ROOT':
            print(f'{k:18} {"ok " if v.exists() else "FEHLT"} {v.relative_to(ROOT).as_posix()}')
    refs = _code_refs()
    print(f'Code-Verweise ausserhalb der Tabelle: {len(refs)}')
    for r in refs:
        print('  ' + r)
    checked, missing = _ps1_missing()
    print(f'PowerShell-Pfade: {checked} geprueft, {len(missing)} fehlen')
    for r in missing:
        print('  FEHLT ' + r)
    sys.exit(1 if refs or missing else 0)
