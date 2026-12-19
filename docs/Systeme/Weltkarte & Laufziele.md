---
tags: [system, ui, welt, progression]
updated: 2026-12-19
---
# Weltkarte & Laufziele

## Zweck
Fundorte je Run (Truhen, Ruinen, Elitewächter), Nebel der Karte, optionale Ziele mit Erfahrung des Spielstands als Belohnung (seit 30.11., vorher ein Talentpunkt), Laufstatistik und die Weltkarte auf Tab (seit 29.11., Menü von Codex). Soll und Platzhalterwerte: [[Progression & Builds]], Abschnitt „Große Knoten, Auto-Hits 1–6, Fundorte und Ziele“.

## Wichtige Dateien
- `scripts/run_progress/run_progress.gml`:
  - `run_progress_config` (alle Platzhalterwerte), `run_progress_enabled` (aus in Review-Szenarien, isolierten Bosstests und umbenannten Testkopien; an im normalen Run und im Testmodus „Run ab Minute X“)
  - Zustand je Run: `run_progress_reset` (aus `reset_round`), `run_progress`, `run_totals` (Zauber- und Autoschaden, Auto-Hits, Auslösungen, Heilung, erlittene Treffer, Partikel)
  - Zähler: `run_progress_damage` (aus `run_stats_damage`), Heilung und Auslösungen aus `scripts/run_spell_stats`, Partikel aus `element_collect`, Treffer aus `gameplay`
  - Platzierung aus einem eigenen Startwert, ohne den globalen Zufall zu berühren (`run_progress_rand`, `run_progress_place`, `run_progress_spot_free`; Raster `RP_CELL` 160 px)
  - Ziele: `run_progress_pick_goals`, `run_progress_goal_value`
  - Ablauf: `run_progress_step` (aus `ObjectController` Step): Nebel lichten, Orte entdecken (Truhe legt `ObjectChest`, Wächter `run_progress_spawn_guard` über `elite_force` in `survivor_balance` und seit 07.12. `guardian_make` in `scripts/guardians` (ruhende Gruppe, [[Gegner & Spawns]]), Ruine erkunden, `run_progress_ruin_reward`), Ziele prüfen und mit `talent_grant` belohnen
  - Welt: `run_progress_world_draw` (Ruine am Boden, aus `ObjectController` Draw)
  - 3D-Level (seit 05.12.): `run_progress_spot_free` hält Abstand zu Wänden, Säulen und Saal; `run_progress_w3_build` stellt je Ort das Fundort-Stück von Codex auf (seit 06.12., `run_progress_w3_sites`: Licht und Flammen an seinen Markern, Sperrinseln aus dem Modell, freie Mitte; ein Bausatz ohne Fundort-Teile baut die Orte aus Teilen des Levels; einmal je geladenem Level, `w3_kit_add`), die Karte zeigt im Tempel die Becken der Wasserkarte, `run_progress_world_draw` zeichnet dort nur den Ring des Erkundens ([[Welt 3D]])
- `scripts/world_map/world_map.gml`: `world_map_active/open/close/step` (Tab öffnet und schließt, Esc und Knopf schließen, pausiert; Aufruf am Anfang von `ObjectController` Step), `world_map_layout`, `world_map_point`, `world_map_surface` (gecachtes Gelände: Wald aus der Kulisse, 3D-Level aus dem Grundriss mit Wasser oder trockenem Grund, Wänden, Säulen, Bossplatz und geschlossenen Toren; der Cache gilt je Welt und Zahl der geschlossenen Tore), `world_map_goal` (Bossplatz des Weltverlaufs mit dem Namen aus `dwp_text`, sonst der aktive Boss), `world_map_icon`, `world_map_draw` (aus `ui_modal_draw`; seit 18.12.2026 K75 Paket 5 nach Konzept C: dunkler Rahmen über dem weichgezeichneten Spiel, Name mit Bernsteinbalken, dunkle Kartenfläche und dunkler Nebel über Unerkundetem; Laufstatistik unten rechts ohne die Auslösungen seit 06.12., Nutzer: Spieltest 21; gezählt werden sie weiter, Tests und Telemetrie lesen sie)
- `scripts/map_markers/map_markers.gml` (seit 07.12., Spieltest 22 und 23): `map_markers` (Liste je Lauf und Level, `global.map_marker_state`), `map_marker_add` (bis `MAP_MARKER_MAX` 5, erste freie Farbe, der älteste weicht), `map_marker_remove_near`, `map_marker_colors`, `map_marker_draw` (Setzbilder, dann Standbild; klein auf der Minimap), `map_marker_gui` (Weltpunkt → GUI, im 3D-Level über `w3_project`), `map_marker_screen` (freier Teil des Bildes; seit 10.12. mit der Aussparung `hole` um Minimap und Knöpfe oben rechts, seit K56 bis unter die Partikel-Testknöpfe, dort steht kein Marker und endet jeder Pfeil), `map_marker_edge` (Rand oder Aussparung), `map_marker_arrow` (seit 19.12. dreht und färbt es `spr_uk_way` mit der Spitze am Bildrand), `map_marker_hud_draw` (aus `hud_draw` nach den HUD-Durchgängen, auf der GUI). Sprites `spr_ui_marker` (je Farbe ein Bild), `spr_ui_marker_mini`, `spr_ui_marker_set` (vier Bilder je Farbe), Import `tests/tools/ui/import_ui_symbols.py`.
- Weltkarte und Marker: `world_map_step` setzt mit Linksklick (Pad A) auf dem Gelände einen Marker und entfernt mit Rechtsklick (Pad X) den nächsten im Umkreis von 14 px; `world_map_on_land` schließt Legende und Laufstatistik aus (Rechtecke in `world_map_layout`). Legende mit „Marker“ und „Waechter“, Bedienhinweis oben links.
- Erzeugte Karten (seit 18.12., [[Karten & Etagen]]): Raster, Bereiche und Karte über `map_land_w/h` (6912 statt 4096); die Orte liegen auf den Lichtungen des Generators (`run_progress_place_gen`, sieben Arten in der Zahl `gen_counts`); neue Ziele „Bezwinge eine Arena“ und „Halte einen Wellenkreis“, wenn die Karte sie hat; Zähl-Ziele zählen ab Beginn der Etage (`base`). Karte und Minimap zeichnen die Wege und die Ereignisse (`mev_map_icons`); Zeichen und Marker gelten je Etage.
- Statusseite mit Laufübersicht und Zielen: `mv3_status_draw` in `scripts/menu_v3` ([[UI, HUD & Menüs]]).


## Zwölf Orte (seit 01.12.2026)
- `run_progress_config`: `chests`, `ruins`, `guards` je 2, `altars` 2, `springs` 1, `shrines` 1, `camps` 2, `regions` 4 × 3, `gap` 420, `clearing` 150, Segen (`altar_seconds`, `altar_haste`, `altar_move`), `shrine_particles`.
- `run_progress_place` mischt die Arten mit dem eigenen Zufall des Laufs und setzt je Bereich einen Ort (nach 250 Versuchen irgendwo frei; geprüft wird seit 17.12. die gerundete Stelle, die auch gespeichert wird). `run_progress_explore_kind`: Ruine, Altar, Quelle, Schrein und Lager werden durch Hineinstellen erkundet; `run_progress_explored` gibt die Belohnung, `run_progress_build_ruin` baut alle aus dem Baukasten und lichtet Bäume im Umkreis von 150 px.
- Segen: `global.run_blessing_until`, gelesen in `talent_equipment_apply`. Bild der neuen Orte (immer sichtbar, Platzhalter) in `run_progress_world_draw`, Kartensymbole in `world_map_icon`. Neues Ziel „explore“.

## Abhängigkeiten
[[Level & Welten]] (Weltverlauf) · [[Welt 3D]] (Orte und Karte in den 3D-Leveln) · [[Gegner & Spawns]] (Elitegruppen) · [[Ausrüstung]] (Truhen) · [[Talente]] (Punkte) · [[Elemente]] · [[UI, HUD & Menüs]] · [[Spielablauf & Zustände]]

## Bekannte Probleme
- Alle Zahlen sind Platzhalter (29.11.). Die Ruinen sind Platzhalter aus vorhandenen Waldteilen (Nutzer 29.11.: Grafik nur als Prototyp, die endgültige entsteht mit Codex); Truhen nutzen die vorhandene Truhe. Wächter sind seit 07.12. die Figuren von Codex (Wurzelwächter im Wald, Schreinwächter in den Tempeln); auf der Karte steht ihr Zeichen `spr_ui_guardian_map16_<Art>` (Ersatz ohne Sprite: das alte gezeichnete Symbol).
- Fundorte und Ziele laufen nicht in Testkopien; die Suiten `feature` und `world` (Fall `shrine`) schalten sie für ihre Prüfungen gezielt ein.
- 3D-Level (seit 06.12. auch der Wald): Die Orte sind die Fundort-Entwürfe von Codex aus dem Bausatz der Welt ([[Welt 3D]]), die Karte ein Grundriss in Flächenfarben. Fundorte, Ziele und Karte gelten in den Räumen eines Laufs (`level_actor_room`).
