"""IDE resource tree for FirstGame (virtual GameMaker folders, no file moves).

The GameMaker resource tree is only a view: every .yy names its parent folder, every folder is
listed in FirstGame.yyp. Code references resources by name, so sorting is safe for builds.

  python tests/tools/assets/ide_folders.py --check   # report misfiled resources, change nothing
  python tests/tools/assets/ide_folders.py --apply   # sort sprites and scripts, add folders, drop empty sprite folders

Importers call folder_for(kind, name) (see tests/tools/levels/gm_project.py) so new resources land
in the right folder. Rules are ordered; first match wins; unmatched resources keep their folder.
Folder names are ASCII on purpose (the IDE and some tools mangle umlauts).
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]

SPRITE_RULES = [
    (r'^spr_fg_hero_', 'Sprites/Charaktere/Held'),                     # tests/tools/characters/import_codex_figures.py (03.12.2026)
    (r'^spr_fg_arcanist_', 'Sprites/Charaktere/Arkanistin'),            # tests/tools/characters/import_codex_figures.py (03.12.2026)
    (r'^spr_fg_fox_', 'Sprites/Charaktere/Arkanistin/Fuchs'),           # her fox, same importer; the old set spr_fg_mage_ is gone (10.12.2026)
    (r'^spr_fg_samurai_', 'Sprites/Charaktere/Samurai'),               # tests/tools/characters/import_samurai.py (29.11.2026)
    (r'^spr_fg_ranger_', 'Sprites/Charaktere/Waldlaeufer'),
    (r'^spr_alt_(hero|flail)_', 'Sprites/Charaktere/Held/Neue_Optik'),   # tests/tools/characters/import_alternates.py (K65, 14.12.2026)
    (r'^spr_alt_arcanist_', 'Sprites/Charaktere/Arkanistin/Neue_Optik'),
    (r'^spr_alt_fox_', 'Sprites/Charaktere/Arkanistin/Fuchs/Neue_Optik'),
    (r'^spr_alt_samurai_', 'Sprites/Charaktere/Samurai/Neue_Optik'),
    (r'^spr_alt_ranger_', 'Sprites/Charaktere/Waldlaeufer/Neue_Optik'),
    (r'^spr_probe_', 'Sprites/Probe_Tempel'),                          # tests/tools/art/import_temple_art.py (K66, 14.12.2026)
    (r'^(spr_item_icons_|spr_eq_icons|spr_eqi_)', 'Sprites/Ausruestung/Icons'),
    (r'^spr_master_skeleton_', 'Sprites/Gegner/Wald_Skelette'),
    (r'^spr_en_guardian_', 'Sprites/Gegner/Waechter'),                # guardians of the map places: tests/tools/enemies/import_guardians.py (07.12.2026)
    (r'^spr_ui_guardian_', 'Sprites/UI/Waechter'),                    # their sign and map symbols, same tool
    (r'^spr_en_', 'Sprites/Gegner/Wald'),                               # fairy, snake, wisp: tests/tools/enemies/import_forest_enemies.py (29.11.2026)
    (r'^spr_fx_en_', 'Sprites/Effekte/Gegner'),
    # ArtPack 0.1 monster strips still in use: boss species (boar, golem, plant, dragon) and the default look of boss
    # minions outside the forest (slime). The other eleven species went with the fallback rooms on 28.11.2026.
    (r'^spr_fg_(slime|boar|plant|golem|dragon)_', 'Sprites/Gegner/ArtPack_0_1_Streifen'),
    (r'^(spr_fg_dragonboss|spr_fg_dragonextra|spr_fg_boss_dragon|spr_drg_)', 'Sprites/Bosse/Drache'),
    (r'^spr_boss_(fire|ice|astralfire|astralice)_', 'Sprites/Bosse/Zwillingshexen'),        # bosses/import_boss_models.py (29.11.2026)
    (r'^spr_boss_mireheart_', 'Sprites/Bosse/Sumpfbehemoth'),            # the toad-like Mireheart, the behemoth's figure since 29.11.2026
    (r'^spr_boss_court_', 'Sprites/Bosse'),
    (r'^spr_hydra_', 'Sprites/Bosse/Hydra'),                         # tests/tools/bosses/build_hydra.py (07.12.2026)
    (r'^spr_font_', 'Sprites/UI/Schrift'),
    (r'^spr_bv2_(twins|fire|ice)', 'Sprites/Bosse/Zwillingshexen'),
    (r'^spr_bv2_(behemoth|swamp|brood)', 'Sprites/Bosse/Sumpfbehemoth'),
    (r'^(spr_fg_boss_|spr_mini_)', 'Sprites/Bosse/Minibosse'),
    (r'^spr_tech_', 'Sprites/Effekte/Techniken'),                   # technique book of Codex: tests/tools/vfx/import_techniques.py (04.12.2026)
    (r'^spr_heavy_', 'Sprites/Effekte/Schwere_Hiebe'),              # Druckkamm of the Samurai: tests/tools/vfx/import_samurai_heavy.py (07.12.2026)
    (r'^spr_form_', 'Sprites/Charaktere/Begleiter'),                # companion figures of the technique book, same tool (04.12.2026)
    (r'^(spr_v2_fx|spr_fg_firebolt|spr_fg_icebolt)', 'Sprites/Effekte'),
    (r'^(spr_master_)', 'Sprites/Welt/Wald'),
    (r'^spr_lv_sw_', 'Sprites/Welt/Sumpf'),
    (r'^spr_lv_af_', 'Sprites/Welt/Aschenfrost'),
    (r'^(spr_lv_forest|spr_fg_environment)', 'Sprites/Welt/Allgemein'),
    (r'^(icon_v2_|icon_fg_|icon_ab_|icon_form_|icon_fusion$)', 'Sprites/UI/Zauber_Icons'),
    (r'^spr_uk_', 'Sprites/UI/Oberflaeche'),                          # drawn pieces of the interface: tests/tools/ui/ui_kit_assets.py (K75, 18.12.2026)
    (r'^spr_buff_', 'Sprites/UI/Oberflaeche'),                        # signs of the buff bar for states without a symbol of their own (K78, 20.12.2026)
    (r'^spr_ui_', 'Sprites/UI/Symbole'),                               # small UI symbols of Codex: tests/tools/ui/import_ui_symbols.py (06.12.2026)
    (r'^icon_tal_', 'Sprites/UI/Talent_Icons'),                       # tests/tools/ui/import_icons.py (29.11.2026)
    (r'^(spr_fg_chest|spr_fg_magnet|spr_elem_)', 'Sprites/Beute'),
]

SCRIPT_RULES = [
    (r'^(gameplay|gameplay_polish|reset_round|player_artpack|apply_passives|hud|pause_tabs|menu_v3|world_map|pad_input|savegame|run_resume|title_menu|settings_list|hud_cues|buffs|run_progress|map_markers|ui_type|ui_kit|run_pickups|run_lives|progression_audit|render_pipeline|render_fx|fx_character|damage_meter)$', 'Skripte/Kern_und_Spieler'),
    (r'^(player_looks|fine_layer|alt_figures|alt_flail|step_sync)$', 'Skripte/Kern_und_Spieler'),   # new looks of the figures and their sharp layer (K65), steps on the ground (K77)
    (r'^painted_(art|anchors)$', 'Skripte/Kern_und_Spieler'),   # painted art in the game (K67)
    (r'^(review_center|review_registry_data|test_room)$', 'Skripte/Entwicklung_Review'),
    (r'^(hazard_fx|fx_attacks|hazard_looks|hazard_depth|dragon_ultimate)$', 'Skripte/Kampf_und_Klassen'),
    (r'^(master_combat|class_weapons|combat_feedback|game_feel|attack_telegraph|attack_timeline|hit_bands|arcanist_fox|samurai_heavy|heavy_tips|foe_heavy)$', 'Skripte/Kampf_und_Klassen'),
    (r'^(spell|spell_v2|spell_v2_catalog|spell_vfx|spell_world_v2|spell_choices_v2|spell_ui_v2|cast_spell|get_spell_data|spell_autocast|run_spell_stats|handle_chest_selection|passives_v3|spell_variants|abilities_v3|combo_charges|reactions|forms|form_\w+|wesen\w*)$',
     'Skripte/Zauber'),
    (r'^(boss_|boss3d$|dragon_|dragon3d$|hydra_)', 'Skripte/Bosse'),
    (r'^(master_skeleton|survivor_balance|forest_enemies|guardians|bullet_patterns)$', 'Skripte/Gegner'),
    (r'^(level_|master_world|world_progression|map_events|atmosphere|weather|atmos_fx|fx_particles|fx_world|fx_spells|style_|technique_fx|world3d|w3_)', 'Skripte/Welt_und_Atmosphaere'),
    (r'^(talents|elements|element_drag|weapon_elements|equipment|equipment_ui|talent_v3|talent_tree_v4|talent_net_data|spell_spec|element_choice)$', 'Skripte/Fortschritt_und_Ausruestung'),
    (r'^audio_manager$', 'Skripte/Audio'),
]

SHADER_RULES = [(r'^sh_', 'Shader')]
FONT_RULES = [(r'^fnt_', 'Schriftarten')]   # tests/tools/ui/import_ui_fonts.py (07.12.2026)

RULES = {'sprites': SPRITE_RULES, 'scripts': SCRIPT_RULES, 'shaders': SHADER_RULES, 'fonts': FONT_RULES}
# Two .yy dialects exist in the project ("parent":{"name":"x","path":"y",} and "parent": {"name": "x", "path": "y"}).
PARENT_RE = re.compile(r'("parent":\s*\{\s*"name":\s*")([^"]*)(",\s*"path":\s*")([^"]*)("\s*,?\s*\})')


def folder_for(kind: str, name: str) -> str | None:
    """Target IDE folder path (without 'folders/' and '.yy') or None if no rule matches."""
    for pattern, folder in RULES.get(kind, []):
        if re.match(pattern, name):
            return folder
    return None


def folder_entry(path: str) -> dict:
    name = path.rsplit('/', 1)[-1]
    return {'$GMFolder': '', '%Name': name, 'folderPath': f'folders/{path}.yy', 'name': name,
            'resourceType': 'GMFolder', 'resourceVersion': '2.0'}


def ensure_folders(yyp: dict, path: str) -> int:
    """Add path and all its ancestors to yyp['Folders']; returns the number added."""
    have = {f['folderPath'] for f in yyp['Folders']}
    parts = path.split('/'); added = 0
    for i in range(1, len(parts) + 1):
        sub = '/'.join(parts[:i])
        if f'folders/{sub}.yy' not in have:
            yyp['Folders'].append(folder_entry(sub)); have.add(f'folders/{sub}.yy'); added += 1
    return added


def set_parent_text(text: str, folder: str) -> str:
    name = folder.rsplit('/', 1)[-1]
    return PARENT_RE.sub(lambda m: f'{m.group(1)}{name}{m.group(3)}folders/{folder}.yy{m.group(5)}', text, count=1)


def current_parent(text: str) -> str | None:
    m = PARENT_RE.search(text)
    return m.group(4)[len('folders/'):-len('.yy')] if m else None


def main(argv):
    apply = '--apply' in argv
    sys.path.insert(0, str(Path.home() / 'AppData/Local/pipx/pipx/venvs/gms-mcp/Lib/site-packages'))
    from gms_helpers.gm_json import dumps, loads  # noqa: E402
    yyp_path = ROOT / 'FirstGame.yyp'
    yyp = loads(yyp_path.read_text(encoding='utf-8-sig'))
    moved = {}; unmatched = []; total = 0
    for kind in ('sprites', 'scripts'):
        for d in sorted((ROOT / kind).iterdir()):
            yy = d / f'{d.name}.yy'
            if not yy.is_file():
                continue
            total += 1
            target = folder_for(kind, d.name)
            if target is None:
                unmatched.append(f'{kind}/{d.name}'); continue
            text = yy.read_text(encoding='utf-8-sig')
            if current_parent(text) == target:
                continue
            moved[target] = moved.get(target, 0) + 1
            if apply:
                ensure_folders(yyp, target)
                new = set_parent_text(text, target)
                if new == text:
                    raise RuntimeError(f'parent block not found in {yy}')
                yy.write_text(new, encoding='utf-8')
    dropped = []
    if apply:
        # Drop sprite/script folders that no resource and no subfolder uses any more.
        used = set()
        for kind in ('sprites', 'scripts', 'objects', 'sounds', 'rooms', 'tilesets', 'fonts', 'shaders', 'paths', 'sequences', 'animcurves', 'notes', 'extensions', 'timelines', 'particles'):
            base = ROOT / kind
            if not base.is_dir():
                continue
            for d in base.iterdir():
                yy = d / f'{d.name}.yy'
                if yy.is_file():
                    p = current_parent(yy.read_text(encoding='utf-8-sig'))
                    while p:
                        used.add(p); p = p.rsplit('/', 1)[0] if '/' in p else None
        keep = []
        for f in yyp['Folders']:
            path = f['folderPath'][len('folders/'):-len('.yy')]
            if '/' in path and path.split('/')[0] in ('Sprites', 'Skripte') and path not in used:
                dropped.append(path); continue
            keep.append(f)
        yyp['Folders'] = sorted(keep, key=lambda f: f['folderPath'].lower())
        yyp_path.write_text(dumps(yyp), encoding='utf-8')
    print(f'{total} sprites+scripts; {"moved" if apply else "would move"} {sum(moved.values())}; unmatched {len(unmatched)}')
    for k in sorted(moved):
        print(f'  {moved[k]:5d} -> {k}')
    if unmatched:
        print('unmatched (left where they are):', ', '.join(unmatched[:40]))
    if dropped:
        print('dropped empty folders:', ', '.join(dropped))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
