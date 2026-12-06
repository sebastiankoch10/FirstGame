---
tags: [system, level]
updated: 2026-12-06
---
# Level & Welten

## Zweck
Drei Welten: der Wald (Level 1, `Room1`, handgebauter Master-Wald, 2D) und zwei echte 3D-Welten im Raum `RoomWorld3D` ([[Welt 3D]]): der Tempel (Level 2, seit 06.12. als Rohbau aus seinem Grundriss, die Grafik folgt) und der Versunkene Tempel (Level 3; 05.–06.12. Level 2 „Versunkener Schrein“). Sumpf und Aschenfrost-Ruinen sind auf Nutzerauftrag aus dem Spiel entfernt (Räume, Layouts und 391 Sprites gelöscht; Git-Historie).

## Wichtige Dateien
- `scripts/level_worlds`: Leveldefinitionen (Schwierigkeit, Wetter, Musik, Boss-Gewichte), Gegnerpools.
- **Kampagne (seit 30.11.):** `campaign_config` hält je Level Lebens- und Schadensfaktor der Gegner und Bosse, den Faktor der Kontoerfahrung und höchstens zwei Elemente (je Akt drei). `level_definitions` baut daraus neun Level in drei Akten; bis die Level der Geschichte entstehen, sind alle der Wald (`level_forest_base`, `Room1`) mit eigenen Faktoren (erste Werte: Leben ×1 bis ×9,5, Schaden ×1 bis ×2,85, Erfahrung ×1 bis ×4,7).
  - Freischaltung: `campaign_unlocked` (Level n+1 nach dem Endboss von Level n, Stand im Spielstand `cleared`; Testkopien, Testmodus und Review dürfen überall hinein, seit 05.12. auch jeder Entwicklungs-Build mit Testwerkzeugen, `boss_test_enabled`: Die Levelwahl zeigt solche Level mit „Test“ statt „Frei“), `campaign_level_cleared` (aus `savegame_run_end("victory")`; ein Sieg in einem Level, das dem Spielstand voraus ist, zählt nicht für die Kampagne), `campaign_next_available` (der Endbildschirm bietet „Naechstes Level“). Die Levelwahl zeigt je Level den Namen seiner Welt (`world_name`: „Verzauberter Wald“, „Tempel“, „Versunkener Tempel“) und dessen Vorschaubild (`preview`; die beiden 3D-Level haben noch keines und zeigen deshalb keins).
  - Levelwahl im Titel: `title_levels_step` / `title_levels_draw` in `scripts/title_menu` (drei Akte nebeneinander, Zustand Frei / Geschafft / Gesperrt, Faktoren und Elemente je Level) ([[Spielstände & Titelmenü]]).
  - Levelindex: 0 = Wald (`Room1`, eigener Renderer `master_world`). Index 1 = Tempel, Index 2 = Versunkener Tempel (Levelfolge des Nutzers vom 06.12.): beide `room_name "RoomWorld3D"` und `world "w3"`, die Welt wählt `w3_key` (`"tempel"`, `"schrein"`); führt „Naechstes Level“ in denselben Raum, startet `level_enter` ihn neu. `progression "dwp"` (derselbe Weltverlauf wie im Wald mit dem trockenen Saal als festem Bossplatz: `dwp_prepare_fixed`, nichts wird gebaut, kein Dickicht wächst, allein der Nebel schließt das Level; Texte je Level in `dwp_text`), eigenes Wetterprofil ohne Regen und Nebel; Gegner und Bosse wie im Wald; die Faktoren hängen am Levelindex (`campaign_config`, unverändert: Der Versunkene Tempel läuft mit den Werten von Level 3). Die übrigen sechs Level sind weiter der Wald. `level_actor_room()` nennt die Räume, in denen die Waldregeln der Figuren gelten (Skelette, weiche Schatten): Wald und der Raum der 3D-Level. `poi_kit` nennt die Kulissenteile für Ruinen der Fundorte, `music` / `music_late` die Musik ([[Audio]]).
  - Gegnerarten tragen `scale` und optional `baked` (in Zielgröße gerenderte Grafik); `monster_art_div()` rechnet beim Zeichnen um, siehe [[Gegner & Spawns]].
- `scripts/level_world`: Laufzeit (Bodenchunks, Requisiten, Kollisionsraster, Umweltgefahren, Lichter, Minimap).
- `scripts/master_world`: der Wald. Objekte: `ObjectMasterWorld`, `ObjectMasterScenery`, `ObjectLevelWorld`, `ObjectLevelProp`.
- Räume: `RoomMenu`, `Room1`, `RoomWorld3D` (nur Controller, Overlay, Spieler, Spawner; die Welt baut `w3_room_start`). Fehlt der Raum eines Levels, führt `level_room` in den Wald.
- Doku: `docs/_archive/berichte/LEVEL_EXPANSION_PROGRESS.md`. Test: `tests/level_harness.gml`.

- **Weltverlauf des Walds (Dynamic World Progression, Prototyp seit 27.11.)**, `scripts/world_progression` (Präfix `dwp_`), Soll in [[Kampf & Begegnungen]] 10:
  - **Zustand:** `global.dwp` (Phase `open` → `closing` → `arena` → `boss` → `cleared` → `done`), Zellraster 32 × 32 zu 128 px (0 frei, 1 Dickicht, 2 Hofboden, 3 Hofrand).
  - **Ablauf:** `dwp_step` (aus `boss_world_step`) startet ab `DWP_T_TRANSITION` (1500 s), sobald kein Boss lebt, mit `dwp_begin`: Seed, Raster, Platzwahl `dwp_pick_site`, Hofbau `dwp_build_court`, Wegschmuck `dwp_dress_way`.
  - **Schließender Wald:** `dwp_cells_step` (72 Zellen je 0,1 s) blockiert Zellen außerhalb des Tals, nur wenn sie nicht im Bild sind (`dwp_cell_visible`); `dwp_dress_near` stellt Dickicht nur in einem Ring von fünf Zellen um das Bild auf.
  - **Zone seit 29.11., Nebel seit 01.12. von außen:** Beginn bei 25:00 sofort (`dwp_step`). Das Tal des Dickichts schließt in 20 s (`DWP_THICKET_SECONDS`), die Front erreicht nach 4 s Vorlauf in 55 s das Tor (`DWP_CLOSE_SECONDS`). Der Nebel ist ein Kreis um den Hof (`zone_r`, `zone_max`, `zone_min`, `zone_layers` in `dwp_begin`), der je Schritt um eine Zelle schrumpft und nach 55 s eine Zelle vor dem Hof steht (`dwp_overgrown`); darin zehrt der Nebel (`dwp_mist_step`: Schonfrist 1,2 s, alle 0,5 s 3 % des maximalen Lebens; `dwp_mist_draw` aus `ObjectController` Draw_73). Die Dornenausbrüche (`dwp_thorns_step`, `dwp_thorn_at`) sind entfernt.
  - **Miniboss im Hof:** `dwp_owns_slot` gilt für die Plätze 4 und 5; `dwp_spawn_mini` setzt den Miniboss der Minute 25 in den Tempelhof, 2,5 s nachdem der Spieler ihn betreten hat; der Endboss wartet, bis er besiegt ist.
  - **Hinweise:** `dwp_hud_draw` (Restzeit, Entfernung zum Tempel, Warnung im Nebel), `dwp_world_hint_draw` (Pfeil an der Figur).
  - **Kollision:** `dwp_point_blocked`, aufgerufen aus `scenery_point_blocked`. **Erreichbarkeit:** `dwp_reachable` (Flutfüllung, alle 3 s; Notöffnung `DWP_CARVE`, in den Tests nie ausgelöst).
  - **Endboss und Ende:** `dwp_spawn_boss` (ab `DWP_T_BOSS` 1800 s im Hof), `dwp_on_boss_defeated` (aus `boss_reward_once`), `dwp_level_complete` (Abschluss über den Game-Over-Pfad mit `global.level_complete`).
  - **Zeichnen:** `dwp_ground_draw` (Hofboden, Wurzeln; aus `master_world_ground`), `dwp_lights`, `dwp_world_hint_draw` (Pfeil zum Tor), `dwp_hud_draw` (Meldungen, Countdown).
  - **Requisiten:** `ObjectMasterScenery` kennt die Arten 16–20 (Dickicht 0/1, Stamm, Wurzeln, Siegel); Säule, Bogen und Mauer (8–10) werden seit 27.11. wie Bäume durchscheinend, wenn die Figur dahinter steht (`master_scenery_draw`); Werkzeug und Sprites in [[Assets & Pipeline]] 3b.
  - **Beginn (seit 28.11.):** ab Minute 25, sobald der Miniboss dieser Minute gefallen ist (`dwp_gate_ready`); die Freie Szene des Testmodus wartet nicht.
  - **3D-Level, Zugang je Lauf (seit 06.12., Soll in [[Kampf & Begegnungen]] 10):** `dwp_prepare_fixed` übernimmt Bossplatz und Tore aus `w3_level()`; bis Minute 25 sind alle offen. `dwp_begin` würfelt mit `dwp_gate_draw` aus dem Seed des Laufs erst die Seite, dann das Tor (`s.gate_open`); im echten Projekt (`game_project_name=="FirstGame"`) geht zusätzlich die Uhr in den Seed ein, auch im Testmodus, dessen Läufe mit dem Seed aus dem Menü sonst immer dasselbe Tor öffneten; Testkopien, Simulationen und `global.dwp_seed_override` bleiben wiederholbar. `dwp_gates_step` (alle 0,1 s) schließt jedes andere Tor, sobald es außerhalb des Bildes liegt (`dwp_gate_visible`, `w3_gate_close` in [[Welt 3D]]), und setzt Gegner aus der Öffnung davor. `dwp_route` führt Pfeil und Entfernung um den Bossplatz herum (Ecken mit `DWP_ROUTE_MARGIN`; das Schaustück im Norden gilt als Wand, `front` der Weltdaten); `dwp_gate_name` nennt das Tor. Der Pfeil (`dwp_world_hint_draw`) verschwindet, sobald die Öffnung des offenen Tores im Bild ist, und liegt nach Norden weiter vor der Figur, damit er ihren Kopf nicht verdeckt. Der Nebel endet so weit außen, dass dieser Weg frei bleibt (`zone_min`). Der 2D-Wald nimmt weiter das nächste Tor (`dwp_gate_use`).
  - **Schalter:** `progression:"dwp"` in der Walddefinition (`level_definitions`); der Zeitplan ist seit 28.11. für alle Level gleich ([[Bosse]]); aus in Einzelboss-Tests, im Review-Center und mit `global.dwp_disabled`. Zeitraffer für Tests: `global.dwp_time_scale`, fester Seed: `global.dwp_seed_override`.

- **Elemente je Level (seit 28.11.):** Feld `elements` in `level_definitions` gewichtet, welche Elementarpartikel Gegner hinterlassen ([[Elemente]]).

## Tempel ab Minute 5 (seit 29.11., sechster Auftrag)
- `dwp_prepare()` baut den Hof bei `DWP_T_TEMPLE` (300 s) außerhalb der Sicht: Saat, Raster, Standort (meidet die Fundorte des Laufs), vier Tore (`s.gates`), `s.built`. `dwp_begin()` startet ab 25:00 nur noch das Schließen und wählt mit `dwp_gate_use` das nächste Tor.
- `dwp_population()` liefert die Gegnerregel (`DWP_POP_CLOSING` 0,5, `DWP_POP_COURT` 0,4, `DWP_POP_FIGHT` 0,25, `DWP_WAVE_PAUSE` 6 s, `DWP_WAVE_CLEAR` 220 px); Ausführung in [[Gegner & Spawns]].
- Die Minimap markiert den Tempel, sobald er steht; die Weltkarte zeigt ihn wie bisher über `world_map_goal`.


## Dünnerer Wald (seit 01.12.2026)
- `forest_thin` (`scripts/world_progression`, einmal je Lauf aus `dwp_step`, Feld `thinned` in `global.dwp`): je Quadrat von `FOREST_THIN_CELL` (224 px) bleiben `FOREST_THIN_KEEP` (2) Bäume, nach Lage ausgewählt; Anzahl in `global.forest_thinned`. Bäume sperren keine Wege.
- **Aufgeräumt 02.12.:** Die Erzeugungswerkzeuge der entfernten Level (`build_level.py`, `swamp*.py`, `ashfrost*.py`, `worldgen.py`, `props_common.py`, `build_enemies.py`, `enemies.py`) und die ungenutzten Umgebungsklänge `amb_fg_swamp`, `amb_fg_ruins` sind gelöscht (Git-Historie; die Klangquellen liegen weiter in `Audio/Ambience/`). Die Layout-Skripte waren schon am 29.11. entfernt. Auf Nutzerwunsch sind am 02.12. auch die erzeugten Grafiken gelöscht (`FirstGame_ArtPack/environment/level_swamp`, `level_ashfrost`, `enemies/level_enemies`, 245 Dateien).

## Abhängigkeiten
[[Gegner & Spawns]] · [[Licht, Wetter & Effekte]] · [[Audio]] · [[Spieler & Bewegung]] · [[Rendering & Pixelraster]]

- **Pflanzen wiegen seit 27.11. pixelgenau** (`fx_sway_draw` aus `level_prop_draw` und `master_scenery_draw`): waagerechte Streifen um ganze Pixel verschoben, Fuß fest, statt das Sprite zu drehen; Schatten der Requisiten als weiches Sprite (`fx_soft_shadow`).

**Seit 28.11.:** Der Wald hat feste Hauptbosse (`boss_order:["behemoth","twins","storm_warden"]` in `level_definitions`); Sumpf und Aschenfrost ziehen weiter zufällig nach `boss_weights`.

**Seit 29.11.:** Auch der Laufzeitcode der entfernten Level ist gelöscht: Skript `level_world`, Objekte `ObjectLevelWorld` und `ObjectLevelProp`, die Gegnerarten (`level_enemy_*`, `lvl_*`-Variablen) und alle Aufrufstellen; `level_world_room()` ist `room==Room1`. Gegner des Walds sind die Skelette (`master_skeleton`); `enemy_motion_profile` kennt nur noch ihre drei Rollen.

## Bekannte Probleme
- **Weltverlauf (Prototyp):** Der Wald ist ein fester Raum von 4.096 px; der Weg zum Tor ist deshalb nur etwa 700–1.200 px lang, die fünf Minuten des Übergangs entstehen über die Zeit. Werte für Tempo und Dornenschaden sind ungetestete Designwerte. Bot-Simulationen (`QA/tools/run_cohort.py`) kennen den Übergang nicht und erreichen den Endboss nicht.
- **Entfernt am 28.11. (Nutzerauftrag Aufräumen):** die Rückfallräume `RoomCrypt` und `RoomRuins`, ihr Objekt `ObjectEnvironmentDecoration`, das Tileset `Grass`, der gemischte Gegnerpool des ersten Prototyps (`population_spawn_enemy_base` erzeugt im Wald nur noch Skelette) und die Werkzeuge der frühen Migration (`finish_art_migration.py`, `normalize_art_resources.py` u. a.). Von den Gegnerstreifen aus ArtPack 0.1 bleiben `slime` (Standardbild der Boss-Begleiter außerhalb des Walds) und die Bossarten `golem`, `boar`, `plant`, `dragon`.
