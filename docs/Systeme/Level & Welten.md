---
tags: [system, level]
updated: 2026-12-14
---
# Level & Welten

## Zweck
Vier Welten, alle echtes 3D im Raum `RoomWorld3D` ([[Welt 3D]]): der Wald (Level 1, seit 06.12. mit Bausatz und Ausgestaltung von Codex; der handgebaute 2D-Wald in `Room1` ist seit 09.12. entfernt, siehe „2D-Wald entfernt“), der Tempel (Level 2, seit 06.12. mit Bausatz und Ausgestaltung von Codex) der Versunkene Tempel (Level 3; 05.–06.12. Level 2 „Versunkener Schrein“) und seit 08.12. Burg Nebelgrat (Level 4, erstes Level von Akt 2, mit Bausatz und Ausgestaltung von Claude). Sumpf und Aschenfrost-Ruinen sind auf Nutzerauftrag aus dem Spiel entfernt (Räume, Layouts und 391 Sprites gelöscht; Git-Historie).

## Wichtige Dateien
- `scripts/level_worlds`: Leveldefinitionen (Schwierigkeit, Wetter, Musik, Boss-Gewichte), Gegnerpools.
- **Kampagne (seit 30.11.):** `campaign_config` hält je Level Lebens- und Schadensfaktor der Gegner und Bosse, den Faktor der Kontoerfahrung und die Elemente ihrer Partikel: seit 10.12. im ersten Akt alle sieben, je Level zwei oder drei (Wald Feuer 40 / Blitz 35 / Wind 25, Tempel Erde 55 / Licht 45, Versunkener Tempel Eis 55 / Dunkelheit 45); Akt 2 und 3 behalten ihre zwei. `level_definitions` baut daraus neun Level in drei Akten; bis die Level der Geschichte entstehen, sind alle der Wald (`level_forest_base`, seit 06.12. der 3D-Wald) mit eigenen Faktoren (erste Werte: Leben ×1 bis ×9,5, Schaden ×1 bis ×2,85, Erfahrung ×1 bis ×4,7).
  - Freischaltung: `campaign_unlocked` (Level n+1 nach dem Endboss von Level n, Stand im Spielstand `cleared`; Testkopien, Testmodus und Review dürfen überall hinein, seit 05.12. auch jeder Entwicklungs-Build mit Testwerkzeugen, `boss_test_enabled`: Die Levelwahl zeigt solche Level mit „Test“ statt „Frei“), `campaign_level_cleared` (aus `savegame_run_end("victory")`; ein Sieg in einem Level, das dem Spielstand voraus ist, zählt nicht für die Kampagne), `campaign_next_available` (der Endbildschirm bietet „Naechstes Level“). Die Levelwahl zeigt je Level den Namen seiner Welt (`world_name`: „Verzauberter Wald“, „Tempel“, „Versunkener Tempel“, „Burg Nebelgrat“) und dessen Vorschaubild (`preview`; Tempel und Versunkener Tempel haben noch keines und zeigen deshalb keins, der Wald zeigt noch das Bild des 2D-Walds).
  - Levelwahl im Titel: `title_levels_step` / `title_levels_draw` in `scripts/title_menu` (drei Akte nebeneinander, Zustand Frei / Geschafft / Gesperrt, Faktoren und Elemente je Level) ([[Spielstände & Titelmenü]]).
  - Levelindex: 0 = Wald, 1 = Tempel, 2 = Versunkener Tempel (Levelfolge des Nutzers vom 06.12.), 3 = Burg Nebelgrat (Nutzer 08.12.): alle `room_name "RoomWorld3D"` und `world "w3"`, die Welt wählt `w3_key` (`"wald"`, `"tempel"`, `"schrein"`, `"nebelgrat"`); führt „Naechstes Level“ in denselben Raum, startet `level_enter` ihn neu. `progression "dwp"` (Weltverlauf mit festem Bossplatz aus den Weltdaten: Lichtung, Hof, Saal; `dwp_prepare_fixed`, nichts wird gebaut, kein Dickicht wächst, allein der Nebel schließt das Level; Texte je Welt in `dwp_text`; Nebelgrat: Ziel „Oberer Hof“, Abschluss „NEBELGRAT BEZWUNGEN“, Wächter der Fundorte wie in den Tempeln, `guardian_level_kind`), Wetterprofil ohne Regen und Nebel (`weather`); Gegner und erste zwei Hauptbosse wie im Wald; die Faktoren hängen am Levelindex (`campaign_config`, unverändert: Der Versunkene Tempel läuft mit den Werten von Level 3). Die übrigen fünf Level sind weiter der Wald (3D); Nebelgrat läuft mit den Faktoren von Level 4 und mit den Gegnern des Waldes und der Glasheiligen als Endboss. `level_actor_room()` nennt den Raum, in dem die Regeln der Figuren gelten (Skelette, weiche Schatten): `RoomWorld3D`. `music` / `music_late` die Musik ([[Audio]]).
  - Gegnerarten tragen `scale` und optional `baked` (in Zielgröße gerenderte Grafik); `monster_art_div()` rechnet beim Zeichnen um, siehe [[Gegner & Spawns]].
- `scripts/master_world`: nur noch der gemeinsame Kontaktschatten `master_shadow_draw` (der Renderer des 2D-Walds ist seit 09.12. entfernt).
- Räume: `RoomMenu`, `RoomWorld3D` (nur Controller, Overlay, Spieler, Spawner; die Welt baut `w3_room_start`). Fehlt der Raum eines Levels, führt `level_room` nach `RoomWorld3D`.
- **2D-Wald entfernt (Nutzer 09.12.):** `Room1`, `ObjectMasterWorld`, `ObjectMasterScenery`, `ObjectGroundFx`, die Kulissen des 2D-Walds (22 Sprites `spr_master_*`, `spr_dwp_*`, `spr_ruin_*`, Texturgruppe `Level_Ruin`, Werkzeug `forest_ruin.py`), Dickicht, Tal, gebauter Tempelhof, `forest_thin`, die leuchtende Flora und Regen, Blätter und Schleier des Wetters sind gelöscht (Git-Historie bis 09.12.). Der Bosstest, alle Suiten, die UI-Aufnahmen und die Simulationen laufen im 3D-Level; `record_scene.py --forest2d` entfällt.
- Doku: `docs/_archive/berichte/LEVEL_EXPANSION_PROGRESS.md`. Test: `tests/level_harness.gml`.

- **Weltverlauf der 3D-Level** (seit 27.11., seit 09.12. nur noch 3D), `scripts/world_progression` (Präfix `dwp_`), Soll in [[Kampf & Begegnungen]] 10:
  - **Zustand:** `global.dwp` (Phase `open` → `closing` → `arena` → `boss` → `cleared` → `done`).
  - **Bossplatz:** `dwp_prepare` (vom Start an) setzt Seed und ruft `dwp_prepare_fixed`: Bossplatz und Tore aus `w3_level()`, bis Minute 25 alle offen, `dwp_gate_use` merkt das nächste.
  - **Beginn bei 25:00 sofort** (`dwp_step` → `dwp_begin`), sobald kein Boss lebt. Der Nebel ist ein Kreis um den Bossplatz (`zone_r`, `zone_max`, `zone_min`, `zone_layers`), der je Schritt um 128 px (`DWP_CELL`) schrumpft und nach 55 s (`DWP_CLOSE_SECONDS`) vor dem Platz steht (`dwp_overgrown`); darin zehrt er (`dwp_mist_step`: Schonfrist 1,2 s, alle 0,5 s 3 % des maximalen Lebens). Das Bild des Nebels zeichnet die 3D-Welt (`w3_step`, `w3_pix_mist` in [[Welt 3D]]).
  - **Zugang je Lauf (seit 06.12., Soll in [[Kampf & Begegnungen]] 10):** `dwp_begin` würfelt mit `dwp_gate_draw` aus dem Seed des Laufs erst die Seite, dann das Tor (`s.gate_open`); im echten Projekt (`game_project_name=="FirstGame"`) geht zusätzlich die Uhr in den Seed ein, auch im Testmodus; Testkopien, Simulationen und `global.dwp_seed_override` bleiben wiederholbar. `dwp_gates_step` (alle 0,1 s) schließt jedes andere Tor, sobald es außerhalb des Bildes liegt (`dwp_gate_visible`, `w3_gate_close` in [[Welt 3D]]), und setzt Gegner aus der Öffnung davor. `dwp_route` führt Pfeil und Entfernung um den Bossplatz herum (Ecken mit `DWP_ROUTE_MARGIN`; das Schaustück im Norden gilt als Wand, `front` der Weltdaten); `dwp_gate_name` nennt das Tor (im Wald heißen die Zugänge Pfade: „Suedpfad“, „Westpfad“ …; Wort aus `dwp_text("gate")`). Der Pfeil (`dwp_world_hint_draw`) verschwindet, sobald die Öffnung des offenen Tores im Bild ist, und liegt nach Norden weiter vor der Figur. Der Nebel endet so weit außen, dass dieser Weg frei bleibt (`zone_min`).
  - **Miniboss im Bossplatz:** `dwp_owns_slot` gilt für die Plätze 4 und 5; `dwp_spawn_mini` setzt den Miniboss der Minute 25 in den Platz, 2,5 s nachdem der Spieler ihn betreten hat; der Endboss wartet, bis er besiegt ist.
  - **Hinweise:** `dwp_hud_draw` (Restzeit, Entfernung zum Tor, Warnung im Nebel), `dwp_world_hint_draw` (Pfeil an der Figur), `dwp_lights` (Leuchten des Platzes, aus `w3_lights`).
  - **Endboss und Ende:** `dwp_spawn_boss` (ab `DWP_T_BOSS` 1800 s im Platz), `dwp_on_boss_defeated` (aus `boss_reward_once`), `dwp_level_complete` (Abschluss über den Game-Over-Pfad mit `global.level_complete`).
  - **Gegnerdruck:** `dwp_population()` liefert die Regel (`DWP_POP_CLOSING` 0,5, `DWP_POP_COURT` 0,4, `DWP_POP_FIGHT` 0,25, `DWP_WAVE_PAUSE` 6 s, `DWP_WAVE_CLEAR` 220 px); Ausführung in [[Gegner & Spawns]]. Die Minimap zeigt den Bossplatz und seit 07.12. das Ziel (`world_map_goal`) wie die Weltkarte.
  - **Schalter:** `progression:"dwp"` in der Leveldefinition (`level_definitions`); der Zeitplan ist seit 28.11. für alle Level gleich ([[Bosse]]); aus in Einzelboss-Tests, im Review-Center und mit `global.dwp_disabled`. Zeitraffer für Tests: `global.dwp_time_scale`, fester Seed: `global.dwp_seed_override`.

- **Elemente je Level (seit 28.11.):** Feld `elements` in `level_definitions` gewichtet, welche Elementarpartikel Gegner hinterlassen ([[Elemente]]).

## Tempel (Probe) · K66 (seit 14.12.2026)
Soll: [[Visuelles Leitbild & Animation]] 4.4, Plan [[Roadmap & Vertical Slice]] K66. Skript `probe_level`.
- **Eintrag:** Level 10 in `level_definitions` (Index `PROBE_LEVEL` 9, `probe:true`), eine Kopie von Level 2: Tempel, Faktoren, Elemente Erde und Licht. Hauptbosse `boss_order` Seidenkönigin, Glasheilige, Aschebraut. Die Kampagne zählt weiter neun Level (`campaign_level_count`). Die Probe ist immer offen und schaltet nichts frei. In der Levelwahl steht sie in einer vierten Spalte „Probe“ ([[Spielstände & Titelmenü]]), im Testmodus über die Levelwahl.
- **Darstellung:** `probe_on()` gilt in `RoomWorld3D` mit gewählter Probe. Die Zeichenebene der Welt ist dort 1920×1080 groß statt 960×540 (`render_room_start`, `render_present`, `fx_post_world`). Jede Weltzeichnung wird gefiltert (Makro `gpu_set_texfilter` → `probe_texfilter`, wie `w3_blendmode`). Die gemalten Bilder erscheinen im Maßstab `PROBE_K` 0,5, auf Full HD also 1:1. Die scharfe Ebene aus K65 ist in der Probe aus: Die Spielfigur zeichnet sich dort selbst in die große Ebene ([[Rendering & Pixelraster]]).
- **Inhalt aus der Lieferung von Codex** (`tests/tools/art/import_probe_temple.py`, Sprites `spr_probe_*` in der Texturgruppe `Probe_Tempel`):
  - Laubpavian in allen Rollen (`master_skeleton_prefix`, `art_px` 2,8, Schlag in acht Bildern über `probe_attack_frame`, Kontakt in Bild 4).
  - Truhe, Magnetkugel, Trank und Bombe mit Reflex und Glut, Lichtpunkte der Elementwolken.
  - Seidenkönigin, Glasheilige und Aschebraut: Posen mit Übergängen, Teile, Effektstücke in drei Ebenen (`probe_court_*`).
- **Aus in der Probe:**
  - Waldrollen, Wächter, Ausrüstung am Boden, Elite-Auren, die Schlagbilder der Skelette.
  - Das Elementarbehältnis, damit gibt es keine Reaktionen.
  - Die Arkanistin ist nicht wählbar.
- **Fähigkeiten:** Der Pool ist auf `probe_pool` begrenzt: Geschoss, Strahl, Nova, Aura, Schild und Wall ([[Zauber & Passiva]]). Ihre Schwärme zeichnen weiche Punkte (`probe_pb`, `probe_q`, `probe_run`) statt Rasterquadrate.
- **Schadenszahlen:** `world_text` mit der glatten Schrift `spr_probe_font` (Aileron, CC0).

## Aufgeräumt
- **02.12.:** Die Erzeugungswerkzeuge der entfernten Level (`build_level.py`, `swamp*.py`, `ashfrost*.py`, `worldgen.py`, `props_common.py`, `build_enemies.py`, `enemies.py`) und die ungenutzten Umgebungsklänge `amb_fg_swamp`, `amb_fg_ruins` sind gelöscht (Git-Historie; die Klangquellen liegen weiter in `Audio/Ambience/`). Die Layout-Skripte waren schon am 29.11. entfernt. Auf Nutzerwunsch sind am 02.12. auch die erzeugten Grafiken gelöscht (`FirstGame_ArtPack/environment/level_swamp`, `level_ashfrost`, `enemies/level_enemies`, 245 Dateien).
- **09.12.:** der 2D-Wald (oben „2D-Wald entfernt“).

## Abhängigkeiten
[[Gegner & Spawns]] · [[Licht, Wetter & Effekte]] · [[Audio]] · [[Spieler & Bewegung]] · [[Rendering & Pixelraster]]

**Endkämpfe (14.12.).** In `level_definitions` bestimmt `court_for_level(i)` den dritten Platz von `boss_order` für die Level 2 und 4 bis 7. Der Versunkene Tempel behält die Hydra. Die ersten beiden Hauptbosse bleiben überall Sumpfbehemoth und Zwillingshexen. Übersicht in [[Bosskatalog]].

**Seit 29.11.:** Auch der Laufzeitcode der entfernten Level ist gelöscht: Skript `level_world`, Objekte `ObjectLevelWorld` und `ObjectLevelProp`, die Gegnerarten (`level_enemy_*`, `lvl_*`-Variablen) und alle Aufrufstellen. Gegner des Walds sind die Skelette (`master_skeleton`); `enemy_motion_profile` kennt nur noch ihre drei Rollen.

## Bekannte Probleme
- **Weltverlauf:** Bot-Simulationen (`QA/tools/run_cohort.py`) erreichen den Endboss nicht; seit 09.12. laufen sie im 3D-Level, dort noch nicht gelaufen (Stufe 4 nur auf Auftrag).
- **Entfernt am 28.11. (Nutzerauftrag Aufräumen):** die Rückfallräume `RoomCrypt` und `RoomRuins`, ihr Objekt `ObjectEnvironmentDecoration`, das Tileset `Grass`, der gemischte Gegnerpool des ersten Prototyps (`population_spawn_enemy_base` erzeugt im Wald nur noch Skelette) und die Werkzeuge der frühen Migration (`finish_art_migration.py`, `normalize_art_resources.py` u. a.). Von den Gegnerstreifen aus ArtPack 0.1 bleiben `slime` (Standardbild der Boss-Begleiter außerhalb des Walds) und die Bossarten `golem`, `boar`, `plant`, `dragon`.
