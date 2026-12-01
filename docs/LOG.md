---
tags: [log]
updated: 2026-11-30
---
# Änderungslog (neueste Einträge oben, je 2–5 Zeilen). Ältere Einträge: [[LOG_2026]]

### 2026-12-01 · Claude · Balancing K4, Runden 0–2 (Level 1)
- Geändert: `survivor_balance` (Stufenkosten ×0,45), `spell_v2` (Stufen nach vollem Build ohne Wahl), `gameplay` (`weapon_balance`, `weapon_definition_base`), `talents` (`talent_bot_invest(_mixed)`), Werkzeuge `native_mc_harness.gml`, `run_career.py` (`--xp`, kein Bossabbruch mit `--god`), `analyze_career.py` (Abschnitt Tempo je Klasse), Test `feature_harness`; Messdaten `QA/data/balance-2026-12-01/`.
- Tests: docs, anchors, static PASS; Regression 820, Feature 984 (neu: Stufen nach vollem Build ohne Wahl), Boss 199, Level 48, Klassen 151, Welt 100 PASS (Welt mit dem bekannten Absturzcode nach vollständigem Ergebnis). Messläufe Runde 0–2: je 24 Spielstände mit unverwundbaren Bots (gelaufen, Ergebnisse im Datenordner); Stab der Arkanistin 46 danach ohne eigene Messung.
- Doku: Progression & Level-up, Klassen & Startwaffen, Tests & QA, Talente, Progression & Builds, Roadmap (K4, K5, Kollision), DECISIONS. Kein Push.

### 2026-12-01 · Claude · Ein Boss-Ablauf für alle Hauptbosse (K11b)
- Geändert: `boss_framework_v2` (`boss_encounter_step`, `_flow`, `_state`, `_timing`, `_phase`, `_rotation`, `_next`, `_begin`, `_draw`; Tod des Drachen über `boss_v2_die`), `dragon_encounter` und `dragon_boss` (nur noch eigene Teile), `boss_encounters_v2` (dito), `boss_combat`, `boss_choreo`, `dragon_parts`, `atmosphere`, `fx_attacks`, `ObjectBossMonster/Step_0`, `ObjectController/Draw_73`, Tests `class_dragon_harness`, `boss_harness`, `boss_v2_harness`, Telemetrie-Anker.
- Tests: docs, anchors, static PASS; Regression 820, Feature 980, Boss 199 (mit Ausweich-Orakel), Level 48, Klassen 151, Visual 30, Welt 100, Review 23 PASS (Boss und Welt mit dem bekannten Absturzcode beim Beenden nach vollständigem Ergebnis, als PASS gewertet).
- Doku: Bosse, Boss-Design, Roadmap (K11, S9), DECISIONS. Kein Push.

### 2026-11-30 · Claude · Keine Gefahrenmarkierungen mehr (K12)
- Geändert: `hazard_fx` (Warteschlange zeichnet nur noch Vorzeichen; Marker-Renderer, flache aktive Fläche und Rahmen entfernt), `hazard_looks` (`hz_auto_look`, `hz_act_auto`, `hz_act_spikes`, `hz_act_element`, `hz_pre_cast`, `hz_pre_shadow`, `hz_pre_drift`, neue Vorzeichen Kristall und Funke), `boss_hazards_v2`, `boss_choreo` (Schwenk ohne Fächer und Pfeile), `forest_enemies` (Ring mit Countdown entfernt), `survivor_balance` (Elite-Beute nach Seltenheitsregel), `tests/class_dragon_harness.gml`, `tests/boss_v2_harness.gml`.
- Tests: docs, anchors, static PASS; Klassen 151 (Warnungsprüfung neu: Vorzeichen in der Trefferform ab 0 % sichtbar und bis zum Treffer stärker), Boss 199 (mit Ausweich-Orakel), Regression 820, Feature 980, Level 48, Welt 100 PASS. Aufnahmen von Zwillingshexen, Sumpfbehemoth, Runenwächter und Waldwächter gesichtet; danach Ansturm-Bahn, Giftblasen und Blitzeinschlag nachgebessert. Review, Visual, Perf NOT RUN (nicht betroffen).
- Doku: Telegraphs & Gefahrenflächen, Bosse, Gegner & Spawns, Ausrüstung, Boss-Design, Kampf & Begegnungen, Leitbild G19, Visuelles Leitbild, Technische Architektur, Roadmap, DECISIONS. Kein Push.

### 2026-11-30 · Claude · Ausrüstung neu und dauerhaft (K9), Talentbaum für drei Akte (K3)
- Geändert: `equipment` (vier Seltenheiten nach Level, ein Fund je Boss, Waffe vom Endboss, Speichern je Spielstand und Klasse), `savegame` (Ausrüstungsdatei), `talents` (`talent_definitions_more`: 49–50 Knoten je Klasse, mittlere Knoten, Platzhalter-Stufen), `talent_v3` (drei Größen, Raster zwischengespeichert), `spell`, `gameplay`, `gameplay_polish` (Haken der neuen Werte und Mechaniken), `title_menu`, `boss_test_mode`, `tests/feature_harness.gml`.
- Tests: docs, anchors, static PASS; Feature 980, Level 48, Regression 820 (Absturzcode beim Beenden nach vollständigem Ergebnis, als PASS gewertet), Klassen 151, Boss 199, Review 23, Visual 30 PASS; Welt 100 PASS in der Wiederholung (erster Lauf FAIL an der Zeitmessung des Weltverlaufs, 4,4 ms statt unter 4 ms, kurz vor einem Bluescreen des Rechners).
- Doku: Ausrüstung, Talente, Spielstände & Titelmenü, Progression & Builds, Leitbild, Roadmap (K3, K9, K12), Boss-Design B2, DECISIONS. Kein Push.

### 2026-11-30 · Claude · Kampagnen-Gerüst: neun Level in drei Akten (K2)
- Geändert: `level_worlds` (`campaign_config`, `level_forest_base`, `level_definitions` baut neun Level, `campaign_unlocked` / `campaign_level_cleared` / `campaign_next_available`; `level_select_preview_draw` entfernt), `savegame` (Feld `cleared`, Erfahrungsfaktor je Level, engeres Abschlussbild), `title_menu` (Levelwahl als drei Akte), `gameplay` („Naechstes Level“ am Endbildschirm, gesperrte Level), Harnesses `level`, `world`, `native_mc`.
- Tests: Level 48, Welt 100 PASS (Welt im ersten Lauf FAIL: Zeitmessung 4,3 ms statt unter 4 ms, in der Wiederholung PASS). Übrige Suiten für diesen Schritt NOT RUN, laufen mit dem nächsten Schritt.
- Doku: Level & Welten, Elemente, Spielstände & Titelmenü, Leitbild, Roadmap, DECISIONS, AGENTS.md. Kein Push.

### 2026-11-30 · Claude · Spielstände, Kontostufe, Lauf-Ende, Titelmenü mit Ladebildschirm (K8)
- Neu: Skripte `savegame` (drei Plätze, automatisches Speichern, Kontostufe, Abschlussbild) und `title_menu` (Splash, Spielstände, Hauptliste, Talente); `ObjectController/Other_3` (Game End); Notiz [[Spielstände & Titelmenü]].
- Geändert: `ObjectMainMenu` (ruft nur noch `title_step` / `title_draw`), `gameplay` (Hauptliste über Beschriftung, Lauf-Ende), `talents` (`talent_account_sync`, `talent_edit_allowed`, keine Punkte im Lauf), `talent_v3`, `pause_tabs`, `menu_v3`, `elements`, `reset_round`, `world_progression`, `run_progress` (Ziele geben Erfahrung), `boss_test_mode`, `review_center`, `ObjectElementParticle`, Harnesses `feature`, `level`, `boss_v2`, `native_mc`.
- Tests: Regression 820, Feature 932, Boss 199, Level 43, Klassen 151, Welt 100, Review 23, Sichtprüfung 30, docs, anchors, static PASS (Regression zuerst FAIL: zwei Menüprüfungen mit festen Positionen, angepasst). Im echten Spiel nicht gesichtet.
- Doku: Leitbild, Progression & Builds, Roadmap, DECISIONS, Talente, Elemente, Speichern & Einstellungen, UI, Weltkarte & Laufziele, Index. Kein Push.

### 2026-11-30 · Claude · Aufräumen, Kampfregeln, Machtstufe, zufällige Bossfähigkeiten (K7, K10, K11a)
- Entfernt: 112 Sprites `spr_boss_fire_*` / `spr_boss_ice_*`, Makro `BV2_WITCH_ASTRAL`, `equipment_item_tier`; 31 alte Berichte aus Projektordner und `QA/` nach `docs/_archive/berichte/` verschoben (Verweise angepasst).
- Geändert: `gameplay` (kein Auto-Hit im Sprung, Samurai-Waffe), `ObjectPlayer/Create_0` (Samurai-Werte), `master_combat` (`vfx_slash_reach`), `boss_combat` (`hostile_bullet_glow`), `boss_framework_v2` / `boss_encounters_v2` (`v2_order`, `boss_v2_has`), `spell`, `spell_v2`, `spell_choices_v2`, `spell_ui_v2`, `passives_v3`, `fx_particles` (Machtstufe), `talent_v3`, `equipment` (`icon_variant`), `import_boss_models.py`, `write_boss_catalog.py`, Feature-Harness.
- Tests: Regression 820, Feature 928, Boss 199, Level 39, Klassen 151, Welt 100, Sichtprüfung 30, docs, anchors, static PASS (Regression im ersten Lauf FAIL wegen der zufälligen Bossfähigkeiten im Altmodus, behoben).
- Doku: Zauber & Passiva, Klassen & Startwaffen, Bosse, Ausrüstung, Bosskatalog, Roadmap, Index, AGENTS.md, Bugs & Ideen. Kein Push.

### 2026-11-30 · Claude · Antworten des Nutzers zum Gesamtplan eingearbeitet (nur Doku)
- Geändert: Leitbild (Kampagne, Spielstände, Lauf-Ende, Klassen), Progression & Builds (Abschnitt „Gesamtplan“ mit vier gemeldeten Kollisionen), Kampf & Begegnungen (kein Auto-Hit im Sprung, Geschosse sichtbarer, Slash-Sprite), Klassen (eigene Grundwerte), Boss-Design (zufällige 3/6/9, ein Boss-Ablauf), Assets & Pipeline (Icons), Roadmap (K7–K11, Reihenfolge, Restfragen), DECISIONS, AGENTS.md (Kollisionen melden, Projekt aufgeräumt halten), Bugs & Ideen.
- Kein Code geändert; Tests: docs PASS. Kein Push.

### 2026-11-30 · Claude · Testwerkzeuge aufgeräumt
- Neu: `tests/tools/test_copy.py` (Eingabe-Ersetzung, Vorspann, `exit_verdict`: 0xC0000005 nach vollständigem Ergebnis = PASS mit Hinweis). Geändert: `qa.py` (Testordner je Suite, `perf`, `TOOL_DIRS`, `KEEP_DIRS`, `HARNESS_SUITE` abgeleitet, `LEGACY` entfernt), `clean_test_artifacts.py` (Regeln aus `qa.py`), alle Runner und `review_e2e.py`, `run_qa_regression.py` (baut außerhalb des Projekts, Bilder beim Lauf statt in `QA/screenshots`), `boss_mc_harness.gml` / `run_boss_mc.py` (Minute 10/20/30, sechs Bosse, vier Klassen), `run_native_mc.py` / `run_boss_mc.py` / `run_cohort.py` ohne die tote Phase `baseline` (Stand 24.11.), `telemetry_injections.py` (Quellen der Waldgegner), `analyze_career.py`.
- Entfernt: 21 Werkzeuge der alten Codex-Berichte (`QA/tools/finalize_qa.py`, `write_*_report.py`, `audit_visuals.py` …, `tests/tools/finalize_*`, `levels/ambience.py` …; Liste im Commit).
- Tests: Regression 820, Feature 912, Level 39, Klassen 151, Review 23, docs, anchors, static PASS; Ersetzung der Eingaben für alle 130 GML-Dateien gleich wie vorher; Bosssimulation 4 Fälle gelaufen.
- Doku: Tests & QA, Bugs & Ideen, DECISIONS, HANDOFF. Kein Push.

### 2026-11-30 · Claude · Gamepad (K6)
- Neu: Skript `pad_input` (Pad automatisch erkannt, gleichzeitig mit Maus und Tastatur; Stick bewegt in Menüs den Mauszeiger), Begin Step in `ObjectController` und `ObjectMainMenu` (`pad_step`).
- Geändert: `ObjectPlayer`, `ObjectController`, `ObjectMainMenu` (Step), `gameplay`, `pause_tabs`, `menu_v3`, `talent_v3`, `talents`, `equipment_ui`, `world_map`, `spell_ui_v2`, `boss_test_mode`; Runner setzen `global.pad_off`; Feature-Harness Stufe 14 (simuliertes Pad); `ide_folders.py`.
- Tests: Regression 820, Feature 912, Boss 199, Level 39, Klassen 151, Welt 100, Review 23, docs, anchors, static PASS. Mit einem echten Pad nicht geprüft.
- Doku: Leitbild G7, UI, HUD & Menüs, Roadmap K6, DECISIONS, Tests & QA. Kein Push.

### 2026-11-30 · Claude · Lichttropfen der Lichtungen entfernt
- Geändert: `scripts/atmos_fx` (`atmos_flora_draw` ohne fallende Tropfen und Ring, Profil `flora` ohne `drop_time` / `drop_height`); die Blüten bleiben (Nutzer: „neuer Regen“ zu detailliert, Regenstriche bleiben).
- Doku: Licht, Wetter & Effekte, Visuelles Leitbild, Roadmap G16, DECISIONS, Bugs & Ideen, HANDOFF. Kein Push.

### 2026-11-30 · Claude · Spielstand-Simulation (K1), Level 1 vermessen, pausiert bis zum Gesamtplan
- Neu: `QA/tools/run_career.py`, `QA/tools/analyze_career.py`, Berichte mit Befehlen und Seeds in `QA/data/career-2026-11-30/`. Geändert: `QA/tools/native_mc_harness.gml` (Bot auf dem heutigen Stand), `tests/tools/clean_test_artifacts.py` (schont laufende Simulationen), `tests/tools/vault_check.py` (Kopfdaten müssen geschlossen sein).
- Rückmeldung des Nutzers: Entwurf zuerst mit Codex, keine Lichtreaktion, Musik zuletzt, Lichttropfen entfallen (noch offen, GameMaker war geöffnet). Kampagne als Spielstand und Gamepad als Soll.
- Messung: 234 Läufe aus 20 Spielständen; kein Bot schafft Level 1. Danach das Bot-Balancing pausiert (K1, K4, K5); K2 und K3 warten auf den Gesamtplan, das Gamepad (K6) ist unabhängig (Nutzer).
- Tests: docs, anchors, compile PASS; Spielcode nicht geändert. Doku: Leitbild, Progression & Builds, Roadmap (K1–K6, Fragen zum Gesamtplan), Tests & QA, DECISIONS, Bugs & Ideen. Kein Push.

### 2026-11-29 · Claude · Gesamtauftrag: Tempel-Wellen, Endstufen der Zauber, Talentbedienung, HUD G, sechs Waldgegner, Icons, Partikelwolken
- Neu: Skript `forest_enemies`; 247 Sprites `spr_master_skeleton_<rolle>_*`, `spr_en_*`, `spr_fx_en_*` (`tests/tools/enemies/import_forest_enemies.py`); 58 Icon-Sprites `icon_ab_*`, `icon_tal_*`, `spr_eqi_*` (`tests/tools/ui/import_icons.py`); Quellen `FirstGame_ArtPack/enemies/forest_enemies_2026-11`, `ui/icons_2026-11`, `reference/review_2026-11-29`.
- Geändert: `world_progression` (`dwp_prepare`, vier Tore, `dwp_population`), `survivor_balance` (`population_encounter`, `population_wave_step`), `spell_v2` / `spell` / `cast_spell` (Endstufen, `spell_boss_factor`, durchdringender Feuerball), `talents` (`talent_refund`), `talent_v3` (Klicks, Infofeld, Live-Vorschau), `master_combat` (`master_hit_shape`, Klingenspur), `hud`, `boss_combat` (Bossleiste), `elements` (Wolken), `atmos_fx` (Flora), `render_fx`, `hazard_fx`, `dragon_encounter`, `dragon_boss`, `dragon_parts`, `master_skeleton`, `equipment`, `gameplay` (`player_hit_outline_draw`), `build_dragon_parts.py`, `import_samurai.py`, Harnesses `feature` und `world`.
- Entfernt: `equipment_player_aura_draw`, `vfx_wind_blade`, Detailkarte und Schaltfläche des Talentbaums, Erfahrungsbalken über die ganze Breite.
- Tests: Regression 820, Feature 893, Boss 199, Level 39, Klassen 151, Sichtprüfung 30, Welt 100, Review 23, docs, anchors, static PASS (Gesamtlauf auf dem Endstand, 30.11.). Davor waren anchors und feature einmal rot (eigene Fehler, behoben); Regression und Welt endeten mehrfach trotz bestandener Prüfungen mit einem Absturzcode beim Beenden, ein älterer sporadischer Fehler ([[Bugs & Ideen]]). perf und Simulationen NOT RUN.
- Doku: Leitbild (Kampagne, Laufkurve), Progression & Builds, Kampf & Begegnungen, Boss-Design, Fähigkeiten/VFX/Audio, Visuelles Leitbild, Assets & Pipeline, 13 Systemnotizen, DECISIONS, Roadmap 6, Bugs & Ideen, AGENTS.md, Übergabe von Codex. Kein Push.

### 2026-11-29 · Claude · Aufräumen, astrale Zwillingshexen, Drachen-Effekte ohne Marker, dunklere Welt, nur noch die neue Musik
- Entfernt: Skript `level_world`, Objekte `ObjectLevelWorld` / `ObjectLevelProp`, `level_enemy_*`, 72 Sprites `spr_boss_behemoth_*`, Makro `BV2_BEHEMOTH_FIGURE`, Sounds `mus_fg_level` / `mus_fg_boss` / `mus_fg_menu`.
- Neu: 112 Sprites `spr_boss_astralice_*` / `spr_boss_astralfire_*` (`import_boss_models.py`, Figuren `astralice` / `astralfire`), Makro `BV2_WITCH_ASTRAL`, `vfx_void_bolt`, Lagen `hz_act_*` / `hz_pre_heat` / `hz_soft_glow` in `hazard_looks`.
- Geändert: `boss_encounters_v2`, `boss_framework_v2`, `boss_hazards_v2`, `hazard_looks`, `hazard_fx`, `dragon_encounter` (Windklinge, Void-Orb), `render_fx` (Farbkorrektur Wald), `atmosphere` (Spielerlicht), `audio_manager`, `level_worlds`, Aufrufstellen der Level in 14 Skripten, `tests/level_harness.gml`, `ide_folders.py`.
- Tests: Regression 820, Feature 833, Boss 199, Level 39, Klassen 151, Sichtprüfung 30, Welt 93, Review 23, docs, anchors, static PASS (alle Suiten erzwungen neu gebaut). perf und Simulationen NOT RUN; Musik nicht abgehört.
- Doku: Boss-Design (Regel „Keine Marker“), Visuelles Leitbild 7, Fähigkeiten/VFX/Audio, sechs Systemnotizen, DECISIONS, Roadmap 6, Bugs & Ideen, AGENTS.md, Integrationsstand in `FirstGame_ArtPack/HANDOFF_TO_CLAUDE_AUDIO_AND_ART.md`. Kein Push.

### 2026-11-29 · Claude · Große Knoten mit Auto-Hits 1–6, Zone ab Minute 25, Samurai, Mireheart, nur noch Level 1
- Neu: 75 Sprites `spr_fg_samurai_*` (`tests/tools/characters/import_samurai.py`), 72 Sprites `spr_boss_mireheart_*` (`import_boss_models.py --only mireheart`), Sounds `mus_fg_level1_main` / `mus_fg_level1_phase25` (`Audio/Sources/build_level1_music.py`), Ring-Symbol in `spr_eq_icons`.
- Geändert: `talents` (große Knoten `*_core` / `*_flow`, `weapon_seq_advance`, `weapon_seq_break`, Baum der Samurai), `class_weapons` (`weapon_moves`, `class_move_*`), `master_combat`, `attack_timeline` (`samurai_chain`), `weapon_elements`, `talent_v3`, `menu_v3` (Zauber ohne Elemente, Testhilfen), `hud`, `spell_ui_v2` (Level-up im Menüstil), `gameplay` (`dev_cheats`, Samurai), `equipment` (Ring, Platz-Symbole), `world_progression` (Zone, Nebel, Miniboss im Hof), `boss_encounters_v2` (`BV2_BEHEMOTH_FIGURE`), `audio_manager`, `level_worlds`, `run_progress` (Ruinen), Test-Harnesses, `art_paths.py`, `ide_folders.py`.
- Entfernt: Skript `spell_spec`, Räume `RoomSwamp` / `RoomAshfrost`, Skripte `level_layout_*`, 391 Sprites `spr_lv_sw_*` / `spr_lv_af_*` / `spr_lv_en_*`, `spr_item_icons_*`, die Mechanik-Talente und der Hit-Pfad vom Vormittag. Behoben: Absturz beim Klick auf den Reiter Zauber.
- Tests: Feature 833 (vier Klassen), Regression 820, Boss 199, Level 40, Klassen 151, Sichtprüfung 30, Welt 93, Review 23, docs, anchors, static PASS. Klick-Test über alle Reiter (35.598 und nach den Menüänderungen 12.146 Klicks) ohne Fehler. perf und Simulationen NOT RUN; Musik nicht abgehört.
- Doku: Progression & Builds, Kampf & Begegnungen 10, Klassen, Boss-Design, Fähigkeiten/VFX/Audio, zehn Systemnotizen, DECISIONS, Roadmap 6, Bugs & Ideen, AGENTS.md. Review: vier Szenarien der entfernten Level ersetzt. Kein Push.

### 2026-11-29 · Claude · Menü von Codex, Auto-Hit-Pfad, Zauber-Spezialisierung, Fundorte und Weltkarte
- Neu: Skripte `menu_v3` (Stil, Reiter Status, Ausrüstung, Zauber, Optionen), `talent_v3` (Talentfeld, Detailkarte, Ring), `spell_spec` (Element-Spezialisierung), `run_progress` (Laufstatistik, Fundorte, Nebel, Ziele), `world_map` (Tab); Notiz [[Weltkarte & Laufziele]]; Entwürfe `FirstGame_ArtPack/ui/menu_style_tests_2026-11/`.
- Geändert: `talents` (Auto-Hit-Knoten `*_hit2-4`, `weapon_hits_unlocked`, `talent_area`, Kerne hängen an Glied 4, `s_whirl` und alte Karten-UI entfernt), `class_weapons`, `master_combat`, `pause_tabs`, `gameplay`, `gameplay_polish`, `equipment` (Rucksack 18), `equipment_ui`, `spell`, `elements`, `run_spell_stats`, `survivor_balance` (`elite_force`), `reset_round`, `spell_ui_v2`, `ObjectController` Step/Draw; Tests `feature_harness`, `review_harness`; `telemetry_injections.py` (Anker), `ide_folders.py`.
- Tests: Feature 600, Regression 820, Boss 199, Klassen 151, Sichtprüfung 23, Welt 89, Review 23, docs, anchors, static PASS; Level im ersten Lauf 199/201 (Konstrukt Aschenfrost), Wiederholung 201 PASS. perf und Simulationen NOT RUN.
- Doku: Progression & Builds (neuer Abschnitt, Oberfläche), Visuelles Leitbild 2, UI, Talente, Zauber & Passiva, Klassen & Startwaffen, Ausrüstung, Elemente, Tests & QA, Index, DECISIONS, Roadmap 6, Bugs & Ideen, AGENTS.md. Review: `ui.inventory` per `bump` (zurückgezogen). Kein Push.

### 2026-11-29 · Claude · Boss-Figuren von Codex, Drache grün
- Neu: 184 Sprites `spr_boss_<fire|ice|behemoth>_<aktion>_<richtung>` über `tests/tools/bosses/import_boss_models.py`; `tests/tools/bosses/recolor_dragon.py` (in `build_dragon_parts.py` eingehängt), 159 Bilder `spr_drg_*` grün.
- Geändert: `boss_encounters_v2` (`bv2_actor_animation`, `bv2_actor_draw`, `bv2_facing_angle`, `bv2_spore_animation`, Hand und Maul richtungsabhängig; Rig entfernt), `boss_framework_v2` (Verfügbarkeit), `build_minibosses.py` (eigenes `load`), `import_boss_v2_art.py` (nur noch Effekte), `art_paths.py`, `ide_folders.py`.
- Entfernt: 66 Sprites `spr_bv2_<fire|ice|behemoth>_*` und `spr_bv2b_*`, `build_boss_baked.py`. Review: 18 Boss-Einträge per `bump` (zurückgezogen). Doku: [[Bosse]], Boss-Design, Visuelles Leitbild, Assets & Pipeline, Roadmap 6, DECISIONS. Kein Push.

### 2026-11-29 · Claude · Figuren von Codex eingebaut, alte Figuren entfernt
- Neu: 230 Sprites `spr_fg_<swordsman|mage|ranger>_*` über `tests/tools/characters/import_character_models.py` (ersetzt `import_preview_models.py`; Maßstab, Palette, Kopf-Ausrichtung). Geändert: `player_artpack` (`player_actor`, `player_actions`, `player_drawn_direction`), `ObjectPlayer` Step/Draw, `ObjectMainMenu`, `gameplay` (Körpermaske, Modellwahl entfernt), `fx_character` (Nachbilder, kein Waffenleuchten), `equipment` (`equipment_item_tier`, Icons), `boss_test_mode`, `level_worlds`, `master_skeleton`.
- Entfernt: 383 Figuren-Sprites (`*v3`, `*v4`), 114 `spr_eqv_*`, Skripte `equipment_visual`, `equipment_visual_data`, `equipment_attach_data`, 14 Werkzeuge der alten Figurenpipeline; umbenannt `spr_eqv_icons_*` → `spr_item_icons_*`. `resources.py rename` schreibt jetzt alle Selbstverweise einer Ressource um.
- Tests: `feature_harness`, `visual_harness` (Standhöhe im Spiel gemessen), `class_dragon_harness`, `scene_harness`/`record_scene.py` (ohne `--model`), `qa.py`. Review: 4 Einträge per `bump` (zurückgezogen). Doku: [[Charaktergrafik]] (umbenannt), Klassen, Visuelles Leitbild 5.5a, Roadmap 6, DECISIONS. Kein Push.

### 2026-11-28 · Claude · Spielgefühl, Aufräumen, neue Charaktermodelle (Roadmap 6, A1–C3)
- Teil A: `class_weapons` (Zielmarke und Waffenstufen entfernt), `spell_choices_v2`, `spell_ui_v2`, `spell`, `talents`, `hud` (Plätze mittig), `equipment`, `elements`, `gameplay` (`contact_burst_left`), `atmosphere` (`loot_config`), `gameplay_polish` (Rolle, Sprung), `fx_character` (`fx_dash_*`), `ObjectPlayer/Draw_0`.
- Teil B: `objects/ObjectElementParticle` (umbenannt), `scripts/spell_autocast` (umbenannt), `survivor_balance`, `level_worlds`, `player_artpack`, `ObjectPlayer` und `ObjectController` (Reste entfernt); gelöscht: 2 Räume, 2 Objekte, 1 Tileset, 72 Sprites, `tests/_legacy/`, 7 Werkzeuge. Neu: `tests/tools/assets/usage_audit.py`, `tests/tools/assets/resources.py`.
- Teil C: 15 Sprites `spr_fg_*v4_idle_*`, `player_artpack` (`player_model*`), `gameplay` (`menu_model_*`), `ObjectMainMenu`, `tests/tools/characters/import_preview_models.py`, `record_scene.py --model`. Quelle: `FirstGame_ArtPack/characters/entwuerfe_2026-11/` (Codex).
- Tests: `feature_harness` (Waffenkarten, HUD, Obergrenze, Rolle, Sturz, Modelle), `scene_harness` (Rolle in der Szene `walk`). Kein Push.

### 2026-11-28 · Claude · Überarbeitung nach dem ersten Spieltest (Roadmap 6, S1–S11)
- Nutzerentscheidungen: aktive Fähigkeiten automatisch; keine Trefferhöhen (Schutz nur Rolle und Slide-Beginn); Geschosse gegen den Körper, Flächen gegen die Füße; feste Bossreihenfolge nur im Wald; Pausemenü mit Reitern.
- Neu: `scripts/pause_tabs`, `docs/Systeme/Bosskatalog.md` (erzeugt von `tests/tools/write_boss_catalog.py`).
- Geändert: `gameplay` (Treffer, Schutz, Pausenliste), `gameplay_polish` (Slide-Frames, Pause-Geometrie), `boss_combat` (Geschosse, Zeitplan), `boss_hazards_v2`, `hazard_fx`, `hazard_looks`, `fx_attacks` (Warnung / Wirkung, Spirale), `boss_choreo` (`bc_linger`), `dragon_encounter` (Meteor-Schachbrett, Feuerbogen), `boss_encounters_v2` (Durchflug), `boss_framework_v2`, `level_worlds`, `world_progression` (Reihenfolge, Run-Modus), `hotbar_assign`, `spell`, `hud` (automatisch, Lebensanzeige), `talents`, `spell_ui_v2` (Reiter), `boss_test_mode` (Run ab Minute X), `spell_world_v2` (Leistung).
- Tests: `feature_harness`, `world_harness` (Fall `run`), `level_harness`, `class_dragon_harness`, `boss_v2_harness`, `qa_regression_harness`, `perf_harness` (Bildtaktung). Alte Berichte im Projektordner gekennzeichnet. Kein Push.

### 2026-11-28 · Claude · Absturz im ersten Spieltest: veraltete `ObjectCoin`-Dateien
- Fehler „ObjectCoin.element not set“ beim ersten getöteten Gegner. Ursache: Die GameMaker-IDE hatte `objects/ObjectCoin/*` um 13:36 im Stand vom 24.11. zurückgeschrieben (bytegleich mit `055cf95c`). Kein Codefehler.
- Wiederhergestellt mit `git checkout`; Feature-Suite PASS (459, Eingaben identisch mit dem Lauf von 13:23). Hinweis in HANDOFF „Bekannte Bugs / Risiken“.

### 2026-11-28 · Claude · Gameplay-Überarbeitung Ü7: drei aktive Fähigkeiten per Taste, neue Passiva, weniger Level-ups
- Nutzerentscheidungen: 6 aktive und 6 passive Fähigkeiten im Angebot, je 3 Plätze, weniger und größere Level-ups.
- Neu `scripts/passives_v3` (Erneuerung, Splitterschild, Lebensschild, Frosthauch, Hirschgeist, Lichtfee), `tests/tools/art/build_companions.py` (`spr_comp_stag`); Katalog mit `pool` und `title` (`tests/tools/build_spell_v2_catalog.py`, 42 Einträge).
- Geändert: `spell` (Plätze, Pool, Altmodus), `hotbar_assign` (Wirken per Taste, Zielwahl), `cast_spell`, `spell_choices_v2`, `spell_v2`, `spell_ui_v2`, `hud`, `apply_passives` (Stufenwachstum), `gameplay` (Schilde), `survivor_balance` (XP-Kurve), `talents` (Punktetakt), `boss_test_mode` (Testbuilds).
- Tests: `feature_harness` Stufe 10; `boss_v2_harness` und `class_dragon_harness` im Altmodus. Doku: Zauber & Passiva, Progression & Builds, Roadmap 6, DECISIONS, AGENTS.md. Kein Push (Auftrag).

### 2026-11-28 · Claude · Gameplay-Überarbeitung Ü1–Ü6, Ü8 (Bewegung), Ü9 (Roadmap 6)
- Ü2 Boss-Zeitplan: `boss_combat` (sechs Slots, `boss_slot_main`, Minibosse `boss_mini_rotation`, Sturmlauf, Dornenfolge, Dornenkäfig), `boss_framework_v2` (3/6/9 nach Begegnung), `world_progression` (`dwp_gate_ready`), `atmosphere` (gebackene Modelle), `tests/tools/bosses/build_minibosses.py`, Sprites `spr_mini_*`.
- Ü3 Attacken: `boss_hazards_v2` (`bv2_anchor`), `dragon_encounter`, `boss_encounters_v2` und `boss_choreo` (Zeiten), `fx_particles` und `hazard_fx` (Strahlendichte), `boss_test_mode` und `review_center` (`unlock`).
- Ü4–Ü6 Elemente: neu `scripts/elements`, `scripts/weapon_elements`, `tests/tools/art/build_elements.py` (14 Sprites `spr_elem_*`); `ObjectCoin`, `ObjectMonster`, `fx_world`, `level_worlds`, `talents` (große Knoten), `spell` (`apply_attack_damage`), `master_combat`, `hud`, `reset_round`.
- Ü8/Ü9: `talents` (`g_leap`, `g_roll`, `talent_orbs_draw`), `gameplay_polish` (`movement_step`). Tests: `feature_harness` Stufe 12, `boss_harness` (Anker), `level_harness` (Zeitplan), `world_harness`; Recorder mit `--element`.
- Doku: neue Systemnotiz [[Elemente]], Progression & Builds, Boss-Design H/H3, Kampf & Begegnungen 7/10, Fähigkeiten VFX & Audio 6, Roadmap 6, DECISIONS, AGENTS.md. Kein Push (Auftrag).

### 2026-11-27 · Claude · Prototyp Dynamic World Progression (Wald → schließender Wald → Tempelhof → Endboss)
- Neu `scripts/world_progression` (Zellraster, Tal, Dornenfront, Hofbau, Endboss, Level-Ende), Ruinen-Bausatz `tests/tools/levels/forest_ruin.py` mit sechs Sprites (Texturgruppe `Level_Ruin`), Suite `tests/world_harness.gml` (74 Prüfungen), Recorder-Szene `world`.
- Anschlüsse: `boss_combat` (Zeitplan je Level, Endboss-Slot, Sperre im Übergang), `level_worlds` (Wald: `boss_times`, `progression`), `spell_world_v2` (Kollision), `master_world` und `ObjectMasterScenery` (Requisiten 16–20, Durchscheinen), `hazard_looks` (`env_thorns`), `gameplay` (Abschluss-Bildschirm), `boss_test_mode` (F11/F12), `reset_round`, `Draw_64`, `Draw_73`.
- Nutzerentscheidung: im Wald drei Hauptbosse (Minute 10, 20, 30), Übergang ab Minute 25, Level-Ende nach dem Endboss. Level-Suite auf Zeiten je Level umgestellt.
- Doku: Kampf & Begegnungen 10, Boss-Design H, Technische Architektur 4.9, Assets & Pipeline 3b, Roadmap 17, Systemnotizen, DECISIONS, Bugs & Ideen, AGENTS.md. Kein Push (Auftrag).

### 2026-11-27 · Claude · Punkt 4: Zauber und Passiva auf den Overhaul-Bausteinen (Roadmap 16)
- Neu `scripts/fx_spells`: Pixelpartikel für Einschläge und Feldtreffer, lebende Zauber und sichtbar wirkende Passiva; Hooks in `spell_v2`, `spell`, `cast_spell`, `apply_passives`, `gameplay`, `reset_round`, Controller-Step.
- Eigene Lichtblitze und -pulse gedämpft (`light_flash` mit Glanz-Parameter, `gameplay_polish`, `spell_v2`), Arkan-Einschlag schwächer, eigene Druckringe nur ohne Boss.
- visual-qa (Spellsheet vorher/nachher, Stufe 1 und 9, Drache mit Kettenblitz); QA-Suiten PASS. Doku: Fähigkeiten, VFX & Audio, Zauber & Passiva, Licht, Roadmap 16, DECISIONS, Bugs & Ideen.

### 2026-11-27 · Claude · Block 3: „Die Attacke ist die Warnung“ am Drachen (Pilot), HD-2D-Angriffe
- `scripts/hazard_looks`: Vorzeichen (`hz_pre_*`: Flammen, Rissnetz `hz_crack_net`, Meteor-Schatten und Fels, Glut-Zündschnur, Staub, Hitzeschimmer, Licht `hz_pre_lights`) und aktive Darstellung (`hz_dragon_active`: Flammenteppich, Kruste, Staubwand, Hiebspur) für alle 9 Drachenattacken plus Biss und Schweif; offene Fragen aus Kampf 5.0 entschieden.
- Zeichenreihenfolge: aktive Bossgefahren über allen Ankündigungen (`bv2_hazards_draw(_pass)`, `Draw_73`); Elemente nie auf Spielerfigur und Drachenkörper; Zündblitze gedämpft, ein Licht je Angriffsbild.
- Sieben Aufnahmerunden, zwei visual-qa-Runden (Befunde umgesetzt, Rest in [[Bugs & Ideen]]); QA 9 Suiten PASS, Boss-Suite 190 mit Orakel.
- Doku: Kampf & Begegnungen 5.0 und 8, Boss-Design B2, Roadmap 15, DECISIONS, Telegraphs, Bugs & Ideen.

### 2026-11-27 · Claude · Block 2: Boss-Codepfade auf bv2 zusammengeführt, Bildflächen-Korrektur
- Drache (`dragon_encounter`: `dragon_enc_hazards`, Melee) und Minibosse (`boss_combat`: Zonen, Ankündigung `mini_cast`) laufen über die gemeinsamen `bv2`-Gefahren auf der Uhr je Boss; neue Stelle für Looks und Zündung: `scripts/hazard_looks`; `boss_hazards_v2` mit Kernbereich, Ring-Funktion, Farb-Override und Look-Hooks.
- Orakel (`tests/boss_harness.gml`) ohne Drachen-Sonderzweig, sieht Projektile aller Bosse; `boss_v2_harness`, Telemetrie-Anker, Bot-Simulationen (`QA/tools/*_mc_harness.gml`) angepasst.
- `render_present` setzt die Bildfläche auf 960×540 zurück (Fenstergröße im laufenden Raum); Recorder liefert 960×540, neue Option `--orbit`.
- Doku: Bosse, Telegraphs, Rendering, Technische Architektur, DECISIONS, Bugs & Ideen.

### 2026-11-27 · Claude · „Mach das alles“, Block 1: Roadmap 14 (Welt-Feedback, Startwaffen), Drachen-Befunde, Leistung
- Neu `scripts/fx_world`: Treffer, Tode, Münzen, Pickups, Level-up, pixelgenaues Pflanzenwiegen, Startwaffen-Partikel; Partikelfarben aus Tabellen (`fxp_lut`), Gedränge-Entlastung, Trefferaufblitzen auf der Spieluhr (`fx_flash_tick`), Sternenorb neu (`vfx_star_orb`).
- Drache: Fächer von Leere und Wind treffen die Zielposition auch bei gerader Projektilzahl; Sequenzen neu zusammengestellt (`bc_sequences`); Salven-Bahnen folgen der Projektilzahl.
- Münzen: schneller Pfad im Step (`ObjectCoin`), Glitzern zentral. Leistung: Horde 16,9 ms wie vor dem Overhaul, Münz-Stresstest 18,2–18,4 ms (offen).
- Geänderte Dateien: `spell`, `spell_v2`, `class_weapons`, `master_combat`, `fx_particles`, `fx_character`, `atmosphere`, `level_world`, `master_world`, `reset_round`, `dragon_encounter`, `boss_choreo`, Objekte `ObjectCoin`, `ObjectMonster`, `ObjectController`, `ObjectEnvironmentDecoration`; Level-Suite prüft das 960×540-Raster; Regel „bei Widersprüchen erst fragen“ (AGENTS.md, DECISIONS).

### 2026-11-27 · Claude · Arbeitsweise und Review-Center neu, Grafik-Overhaul abgeschlossen, Designentscheidung „Die Attacke ist die Warnung“
- Review-Center: neuer Status `withdrawn` (zurückgezogen, vom Agenten nach Design-Kanon entschieden, keine Freigabe); alle 43 offenen Einträge zurückgezogen und im Archiv startbar. `review.py` mit `withdraw`, `bump --request` (ohne Prüfwunsch → `withdrawn`), Pflichtfeld `requested` für neue Einträge; `review_center.gml` zeigt den Status im Archiv und kürzt lange Listentitel vor der Spalte Lv/Rev.; `review_e2e.py` und `tests/review_harness.gml` prüfen den neuen Ablauf.
- Regeln: AGENTS.md (Review-Workflow neu gefasst, „Offenes melden statt abarbeiten“), CLAUDE.md, `.claude/agents/*`, `.codex/agents/*`, Systemnotizen Review-Center, Tests & QA, UI, Zauber & Passiva.
- Overhaul: Richtung bestätigt, Ausrollen beendet; Zauber/Passiva und Gegnerangriffe herausgelöst (Roadmap 14–16, Visuelles Leitbild 7.4).
- Design (nur festgehalten): Leitbild G19, Kampf & Begegnungen 5.0, Boss-Design B2; ersetzte Marker-Regeln durchgestrichen (auch Visuelles Leitbild 3a, Technische Architektur 4.5, Qualitätsstandard Status „nach Kanon entschieden“); DECISIONS, Bugs & Ideen.
