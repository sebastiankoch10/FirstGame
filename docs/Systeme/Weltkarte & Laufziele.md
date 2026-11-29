---
tags: [system, ui, welt, progression]
updated: 2026-11-29
---
# Weltkarte & Laufziele

## Zweck
Fundorte je Run (Truhen, Ruinen, Elitewächter), Nebel der Karte, optionale Ziele mit Talentpunkt als Belohnung, Laufstatistik und die Weltkarte auf Tab (seit 29.11., Menü von Codex). Soll und Platzhalterwerte: [[Progression & Builds]], Abschnitt „Auto-Hit-Pfad, Zauber-Spezialisierung, Fundorte und Ziele“.

## Wichtige Dateien
- `scripts/run_progress/run_progress.gml`:
  - `run_progress_config` (alle Platzhalterwerte), `run_progress_enabled` (aus in Review-Szenarien, isolierten Bosstests und umbenannten Testkopien; an im normalen Run und im Testmodus „Run ab Minute X“)
  - Zustand je Run: `run_progress_reset` (aus `reset_round`), `run_progress`, `run_totals` (Zauber- und Autoschaden, Auto-Hits, Auslösungen, Heilung, erlittene Treffer, Partikel)
  - Zähler: `run_progress_damage` (aus `run_stats_damage`), Heilung und Auslösungen aus `scripts/run_spell_stats`, Partikel aus `element_collect`, Treffer aus `gameplay`
  - Platzierung aus einem eigenen Startwert, ohne den globalen Zufall zu berühren (`run_progress_rand`, `run_progress_place`, `run_progress_spot_free`; Raster `RP_CELL` 160 px)
  - Ziele: `run_progress_pick_goals`, `run_progress_goal_value`
  - Ablauf: `run_progress_step` (aus `ObjectController` Step): Nebel lichten, Orte entdecken (Truhe legt `ObjectChest`, Wächter `run_progress_spawn_guard` über `elite_force` in `survivor_balance`, Ruine erkunden, `run_progress_ruin_reward`), Ziele prüfen und mit `talent_grant` belohnen
  - Welt: `run_progress_world_draw` (Ruine am Boden, aus `ObjectController` Draw)
- `scripts/world_map/world_map.gml`: `world_map_active/open/close/step` (Tab öffnet und schließt, Esc und Knopf schließen, pausiert; Aufruf am Anfang von `ObjectController` Step), `world_map_layout`, `world_map_point`, `world_map_surface` (gecachtes Gelände), `world_map_goal` (Tempelhof des Weltverlaufs oder aktiver Boss), `world_map_icon`, `world_map_draw` (aus `ui_modal_draw`)
- Statusseite mit Laufübersicht und Zielen: `mv3_status_draw` in `scripts/menu_v3` ([[UI, HUD & Menüs]]).

## Abhängigkeiten
[[Level & Welten]] (Weltverlauf des Walds) · [[Gegner & Spawns]] (Elitegruppen) · [[Ausrüstung]] (Truhen) · [[Talente]] (Punkte) · [[Elemente]] · [[UI, HUD & Menüs]] · [[Spielablauf & Zustände]]

## Bekannte Probleme
- Alle Zahlen sind Platzhalter (29.11.); Fundorte sind in allen drei Leveln gleich aufgebaut, Ruinen haben noch keine eigene Grafik außer der gezeichneten Bodenmarke.
- Fundorte und Ziele laufen nicht in Testkopien; die Suite `feature` schaltet sie für ihre Prüfungen gezielt ein.
