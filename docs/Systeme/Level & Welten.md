---
tags: [system, level]
updated: 2026-11-28
---
# Level & Welten

## Zweck
Drei Welten: Wald (`Room1`, handgebauter Master-Wald), Verfluchter Sumpf, Aschenfrost-Ruinen (je 4096², prozedural vorberechnet).

## Wichtige Dateien
- `scripts/level_worlds`: Leveldefinitionen (Schwierigkeit, Wetter, Musik, Boss-Gewichte), Gegnerpools, Levelauswahl mit Vorschau.
  - Levelindex: 0 = Wald (`Room1`, eigener Renderer `master_world`), 1 = `RoomSwamp`, 2 = `RoomAshfrost`.
  - Gegnerarten tragen `scale` und optional `baked` (in Zielgröße gerenderte Grafik); `monster_art_div()` rechnet beim Zeichnen um, siehe [[Gegner & Spawns]].
- `scripts/level_world`: Laufzeit (Bodenchunks, Requisiten, Kollisionsraster, Umweltgefahren, Lichter, Minimap).
- `scripts/level_layout_swamp` und `scripts/level_layout_ashfrost`: generierte Daten, **nicht von Hand ändern**. Erzeugt mit `tests/tools/levels/build_level.py`.
- `scripts/master_world`: der Wald. Objekte: `ObjectMasterWorld`, `ObjectMasterScenery`, `ObjectLevelWorld`, `ObjectLevelProp`.
- Räume: `Room1`, `RoomSwamp`, `RoomAshfrost`. Fehlt der Raum eines Levels, führt `level_room` in den Wald.
- Doku: `LEVEL_EXPANSION_PROGRESS.md`. Test: `tests/level_harness.gml`.

- **Weltverlauf des Walds (Dynamic World Progression, Prototyp seit 27.11.)**, `scripts/world_progression` (Präfix `dwp_`), Soll in [[Kampf & Begegnungen]] 10:
  - **Zustand:** `global.dwp` (Phase `open` → `closing` → `arena` → `boss` → `cleared` → `done`), Zellraster 32 × 32 zu 128 px (0 frei, 1 Dickicht, 2 Hofboden, 3 Hofrand).
  - **Ablauf:** `dwp_step` (aus `boss_world_step`) startet ab `DWP_T_TRANSITION` (1500 s), sobald kein Boss lebt, mit `dwp_begin`: Seed, Raster, Platzwahl `dwp_pick_site`, Hofbau `dwp_build_court`, Wegschmuck `dwp_dress_way`.
  - **Schließender Wald:** `dwp_cells_step` (72 Zellen je 0,1 s) blockiert Zellen außerhalb des Tals, nur wenn sie nicht im Bild sind (`dwp_cell_visible`); `dwp_dress_near` stellt Dickicht nur in einem Ring von fünf Zellen um das Bild auf.
  - **Dornen:** `dwp_thorns_step` und `dwp_thorn_at` legen `bv2`-Gefahren der Art `env_thorns` an (Besitzer `ObjectMasterWorld`, eigene Uhr `v2_clock`); `dwp_overgrown` sagt, wo der Boden überwuchert ist.
  - **Kollision:** `dwp_point_blocked`, aufgerufen aus `scenery_point_blocked`. **Erreichbarkeit:** `dwp_reachable` (Flutfüllung, alle 3 s; Notöffnung `DWP_CARVE`, in den Tests nie ausgelöst).
  - **Endboss und Ende:** `dwp_spawn_boss` (ab `DWP_T_BOSS` 1800 s im Hof), `dwp_on_boss_defeated` (aus `boss_reward_once`), `dwp_level_complete` (Abschluss über den Game-Over-Pfad mit `global.level_complete`).
  - **Zeichnen:** `dwp_ground_draw` (Hofboden, Wurzeln; aus `master_world_ground`), `dwp_lights`, `dwp_world_hint_draw` (Pfeil zum Tor), `dwp_hud_draw` (Meldungen, Countdown).
  - **Requisiten:** `ObjectMasterScenery` kennt die Arten 16–20 (Dickicht 0/1, Stamm, Wurzeln, Siegel); Säule, Bogen und Mauer (8–10) werden seit 27.11. wie Bäume durchscheinend, wenn die Figur dahinter steht (`master_scenery_draw`); Werkzeug und Sprites in [[Assets & Pipeline]] 3b.
  - **Beginn (seit 28.11.):** ab Minute 25, sobald der Miniboss dieser Minute gefallen ist (`dwp_gate_ready`); die Freie Szene des Testmodus wartet nicht.
  - **Schalter:** `progression:"dwp"` in der Walddefinition (`level_definitions`); der Zeitplan ist seit 28.11. für alle Level gleich ([[Bosse]]); aus in Einzelboss-Tests, im Review-Center und mit `global.dwp_disabled`. Zeitraffer für Tests: `global.dwp_time_scale`, fester Seed: `global.dwp_seed_override`.

- **Elemente je Level (seit 28.11.):** Feld `elements` in `level_definitions` gewichtet, welche Elementarpartikel Gegner hinterlassen ([[Elemente]]).

## Abhängigkeiten
[[Gegner & Spawns]] · [[Licht, Wetter & Effekte]] · [[Audio]] · [[Spieler & Bewegung]] · [[Rendering & Pixelraster]]

- **Pflanzen wiegen seit 27.11. pixelgenau** (`fx_sway_draw` aus `level_prop_draw` und `master_scenery_draw`): waagerechte Streifen um ganze Pixel verschoben, Fuß fest, statt das Sprite zu drehen; Schatten der Requisiten als weiches Sprite (`fx_soft_shadow`).

**Seit 28.11.:** Der Wald hat feste Hauptbosse (`boss_order:["behemoth","twins","storm_warden"]` in `level_definitions`); Sumpf und Aschenfrost ziehen weiter zufällig nach `boss_weights`.

## Bekannte Probleme
- **Weltverlauf (Prototyp):** Der Wald ist ein fester Raum von 4.096 px; der Weg zum Tor ist deshalb nur etwa 700–1.200 px lang, die fünf Minuten des Übergangs entstehen über die Zeit. Werte für Tempo und Dornenschaden sind ungetestete Designwerte. Bot-Simulationen (`QA/tools/run_cohort.py`) kennen den Übergang nicht und erreichen den Endboss nicht.
- Die Layoutdaten sind generiert: Änderungen nur über `build_level.py`, sonst gehen sie beim nächsten Erzeugen verloren.
- **Entfernt am 28.11. (Nutzerauftrag Aufräumen):** die Rückfallräume `RoomCrypt` und `RoomRuins`, ihr Objekt `ObjectEnvironmentDecoration`, das Tileset `Grass`, der gemischte Gegnerpool des ersten Prototyps (`population_spawn_enemy_base` erzeugt im Wald nur noch Skelette) und die Werkzeuge der frühen Migration (`finish_art_migration.py`, `normalize_art_resources.py` u. a.). Von den Gegnerstreifen aus ArtPack 0.1 bleiben `slime` (Standardbild der Boss-Begleiter außerhalb des Walds) und die Bossarten `golem`, `boar`, `plant`, `dragon`.
