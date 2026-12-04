---
tags: [system, gegner]
updated: 2026-12-04
---
# Gegner & Spawns

## Zweck
Normale Gegner, Bevölkerungssteuerung und Tod (Elementarpartikel, Ausrüstungs-Drop).

## Wichtige Dateien
- `objects/ObjectMonster`: Tod, Brennen, Schritt. `Room1` nutzt `master_skeleton`, die anderen Level `lvl_kind`.
- `scripts/master_skeleton`: die Skelettfamilie des Walds (Krieger, Späher, Wache).
  - Seit 26.11. wird das Sprite nur neu gesucht, wenn Aktion oder Richtung wechseln (vorher Textsuche je Bild), und `player_visual_direction` nutzt ein statisches Richtungs-Array.
  - Vorbereitet für neue Grafik in Pixeldichte 1:1: `master_skeleton_prefix` nutzt Rollen-Sets `spr_master_skeleton_<rolle>_*`, sobald sie existieren, und zeichnet sie unskaliert (`skeleton_baked` → `monster_art_div`, auch für Überreste). Anforderungen in [[Assets & Pipeline]] 7.5.
- **Trefferstopp** (seit 26.11., `hit_reaction` und `enemy_hitstop_begin`/`_end` in `scripts/combat_feedback`): Bei physischen Treffern der Grundwaffe (nicht Arkanistin, nicht Bosse) friert das Gegnerbild `HITSTOP_FRAMES` = 2 Bilder ein und zittert 1 px. Das ist rein visuell; Position, Stun und Rückstoß laufen weiter. Nach jedem Trefferstopp folgt eine Sperre von 0,1 s.
- `scripts/level_worlds`: Bewegungsidentität je Art (`enemy_motion_profile`) und `monster_art_div` (Skelette mit eigenen Rollensätzen 1:1). Die Gegnerarten von Sumpf und Ruinen sind seit 29.11. entfernt, ihr Generator `enemies.py` seit 02.12.
- `scripts/survivor_balance`: `population_profile` und `population_step`, Zielanzahl über die Zeit. Seit 02.12. (Nutzer: „viel mehr Monster“) 24 → 100 (Minute 5) → 260 (Minute 30) statt 18 → 60 → 150 (seit 03.12. früh doppelt, siehe „Horde und Fundstücke“); Obergrenze `runtime_cap` 300 statt 180, sie sinkt bei langsamen Bildern von selbst. Die Wellen am Tempel rechnen weiter mit dem Bestand vom 01.12. (`population_profile_tuned`), der Altmodus auch (Bestand und Obergrenze 180).
  - **Eliten im Takt mit Eigenschaften (seit 02.12., Nutzer: „mehr Elite-Gegner, die interessanter werden“):** `elite_try_make` macht ab Minute 2 im Abstand von 55 s (Anfang) bis 40 s (Minute 30) den nächsten neuen Gegner zur Elite (`elite_gap`, Uhr je Lauf `global.elite_next`, kein Zufall). Jede trägt eine Eigenschaft, ab Minute 15 zwei (`elite_traits_for`, feste Reihenfolge): Schnell (×1,6 Tempo), Schild (Hülle fängt ein Drittel des Lebens ab, `elite_shield_take` in `apply_attack_damage`), Rufer (alle 6 s drei Skelette, höchstens zwölf), Frostspur (angekündigte Eisflecken über `bv2_zone` „elite_frost“), Wächter (normale Gegner im Umkreis 170 px nehmen halben Schaden, `elite_guard_factor`; Liste `elite_guards_refresh` je Bevölkerungsschritt). Bild: `elite_traits_draw` (Schildhülle, Kreis und Bänder des Wächters, Namen über dem Kopf). `elite_make` / `elite_force(e, Eigenschaften)`. Der Altmodus behält jeden 60. Gegner ab Minute 3 ohne Eigenschaften.
  - **Körperaura der Eliten (seit 04.12., K46 zweite Lieferung):** `elite_aura_draw` (`scripts/survivor_balance`, aus `ObjectMonster` Draw) legt die Körperaura von Codex um jede Elite: ferne Ebene hinter, Kern und Nähe vor der Figur; niedrige Form für die Schlange, sonst aufrecht; Farbe nach der ersten Eigenschaft (Frost Eis, Schild Stahl, Schnell Blitz, Rufer Arkan, Wächter Erde), Stufe 6 bei zwei Eigenschaften. Skelettkrieger und -wache schlagen mit dem kleinen Schlagbogen von Codex (`master_skeleton`, Stahl, Wache eine Stufe größer und weiter mit Bodenschlag).
  - **Elitegegner** (seit 25.11., `elite_*`): ~~`population_spawn_enemy` macht ab Minute 3 jeden 60. Gegner zur Elite~~ (nur noch Altmodus) (mehr Leben, Schaden und Größe, goldener Umriss `elite_outline_draw`). Abwechselnd mit Sprungangriff oder Giftlache beim Tod, beide über die gemeinsamen Bossgefahren `bv2_*` (Warnung und Countdown wie bei Bossen, [[Bosse]]). Beim Tod 10 % Chance auf Ausrüstung ([[Ausrüstung]]). Werte in `elite_config`.
- `scripts/gameplay`: `enemy_pursue` (Verfolgung, Trennung, Schweben).
  - **Leistung (02.12., für die dichtere Horde):** Gegner außerhalb des Bilds werden nicht gezeichnet (`enemy_cull_step` im Controller, `global.enemy_cull`, `enemy_on_screen`); die Trennung rechnet im Bild jedes zweite und außerhalb jedes vierte Bild (`separation_phase`, gespeicherter Schub `sep_x`/`sep_y`); die erste Szenerieprüfung läuft nur nach einem Rückstoß; ohne Rückstoß rechnet `enemy_reaction_step` nichts; in `enemy_draw` Schatten, Kunstmaßstab und Tönung ohne Funktionsaufrufe, Statuspartikel nur mit Status; Eliten-Zeichnung nur für Eliten. Messung (Perf-Suite, `FG_PERF_HORDE`, Magierin mit Rang-9-Build, Gegner dicht um die Figur): 257 Gegner 25,9 ms → 294 Gegner 20,6 ms je Bild; 150 Gegner etwa 74 Bilder/s ohne Grenze. Grenze für 60 Bilder etwa 250 Gegner. Verhalten unverändert bis auf die gestaffelte Trennung.
  - Leistung (26.11.): Die Trennung nutzt eine gemeinsame Nachbarliste (`global.enemy_neighbors`, je Abfrage geleert) statt einer neuen `ds_list` pro Gegner und Bild. Der größte Posten war die Szenerie-Kollision (`scenery_resolve`, zweimal je Gegner), jetzt mit Zellindex ([[Spieler & Bewegung]]). Messung mit 148 Gegnern: unbegrenzt 64–66 → 73–75 FPS, P95 der Bildzeit 19,5 → 17,0 ms. Verhalten unverändert.
- Objekte: `ObjectSpawner`, `ObjectSkeletonRemains`.

- **Bewegungsidentität** (seit 26.11., Schalter `#macro ENEMY_MOTION_ENABLED`): `enemy_motion_profile` und `enemy_motion_offset` (`scripts/level_worlds`), ganzpixelige Versätze je Art mit Ausholen und Vorstoß. Wird in `enemy_draw` und `elite_outline_draw` angewendet (`motion_dx`, `motion_dy`).

- **Wald-Skelette (seit 26.11.):** Bewegungsprofile je Rolle (`forest_warrior` steif-ruckig, `forest_scout` schnell und vorgebeugt, `forest_guard` schwer), Ausholen und Vorstoß im Schlagfenster 0,20–0,36 s, Klappern mit Rückstoß bei Treffern, kurzes Knochenrasseln im Stand. Die Laufanimation läuft je Rolle mit 13, 10 bzw. 7,5 Bildern/s (`master_skeleton_step`). Verhalten und Werte unverändert.

- **Tod seit 28.11.:** Der Gegner hinterlässt einen Elementarpartikel und zerfällt in dessen Element (`fx_enemy_death(id, Element)` in `scripts/fx_world`). Drei Körpertypen (`fx_death_style`): Knochen, Rüstung und Stein zerbrechen in fallende Pixel; weiche Körper (Kriecher, Pilz) platzen zu einer Wolke; Geister entladen sich in Streifen. Details: [[Elemente]].

## Sechs Waldgegner und Wellen am Tempel (seit 29.11., sechster Auftrag)
- **Neue Figuren der Skelette:** Rollen-Sets `spr_master_skeleton_<warrior|scout|guard>_<idle|walk|attack|hurt|death>_<Richtung>` in Pixeldichte 1:1 (Krieger 92 px, Späher 76 px, Wache 110 px); `master_skeleton_prefix` nimmt sie automatisch. Zwei Laufposen, deshalb langsamerer Lauftakt.
- **`scripts/forest_enemies`:** Waldfee, Waldschlange, Wald-Irrwisch und Elite-Irrwisch als weitere Rollen derselben Pipeline (`forest_role`). `forest_enemy_config` (Anteil, Startsekunde, Werte), `forest_enemy_roll`, `forest_enemy_setup`, `forest_enemy_step` (Angriff mit Ausholpose; die Fläche kündigt sich seit 30.11. durch Lichtpunkte in der Farbe des Gegners an, [[Telegraphs & Gefahrenflächen]]), `forest_fx_add` / `forest_fx_draw` (Angriffsbilder `spr_fx_en_*`), `forest_bullet_draw` (Giftspucke).
  - Fee: bleibt ab 215 px stehen, Blätterwirbel (Radius 50, Warnung 0,95 s) unter dem Spieler. Schlange: beißt wie ein Skelett, spuckt aus 120–280 px. Irrwisch: Entladung um sich (Radius 66), Elite Radius 116.
  - Anteile an neuen Gegnern: Schlange 7 % ab 2:30, Fee 5 % ab 4:00, Irrwisch 5 % ab 5:30, Elite-Irrwisch 0,6 % ab 10:00. Nicht im Altmodus.
- **Angriffsbilder der Skelette:** Hieb, Stich und Bodenstoß erscheinen beim Schlag als eigenes Bild (`master_skeleton_step`).
- **Wellen statt Nachschub** (`scripts/survivor_balance`): `population_encounter()` (Regel eines Levels, im Wald `dwp_population`) und `population_wave_step` (Obergrenze, Welle erst bei einem Drittel, Pause, Abstand zur Linie Spieler–Boss). Schalter für Tests: `global.population_encounter_off`.
- **Import:** `python tests/tools/enemies/import_forest_enemies.py [--check|--report|--sheet PNG]`, Quelle `FirstGame_ArtPack/enemies/forest_enemies_2026-11/`.


## Horde und Fundstücke (seit 01.12.2026, Nutzerauftrag nach dem ersten eigenen Spielen)
- **Zustrom:** `horde_inflow` (`scripts/survivor_balance`, aus `population_step`) bringt zusätzlich zum Mindestbestand ständig neue Gegner (Mindestbestand ÷ 12 je Sekunde, höchstens 12 je Schritt (bis 02.12. 8), Obergrenze `runtime_cap`); nicht im Bosskampf und nicht in der Begegnung am Tempel (`population_encounter`). Schalter `global.horde_inflow_off` für Tests.
- **Ereignisse:** `horde_event_step` / `horde_event_spawn` etwa alle 90 s (erstes bei 75 s): Ring mit Lücke außerhalb des Bilds, Wand von einer Seite, Pulk Späher; Größe wächst bis Minute 25 (seit 02.12. etwa 1,7-mal so groß). **Schwarmwelle** (seit 02.12.): alle 150 s ein doppelter Ring mit Lücke, 40 → 110 Gegner (`swarm_timer`, Art „swarm“). Werte in `horde_config`, Messwerte in `global.horde_metrics`.
- **Fußvolk zu Beginn (seit 03.12., K41):** Skelette haben von Anfang an ihr volles Leben (Nutzer: Fußvolk braucht 2–3 Auto-Hits); `horde_early_apply` (30 → 100 % Leben bis Minute 5, seit 01.12.) ist entfernt. `population_spawn_enemy(x, y, role)` kann eine Rolle erzwingen (Späher der Ereignisse).
- **Menge und Tempo seit 03.12. (K41, Nutzer: „man killt den Screen und wartet“):** `population_profile` doppelt so hoch bis Minute 5 (48 / 72 / 140 / 200), danach durch die gemessene Leistungsgrenze gedeckelt (240 bei Minute 10, 250 bei Minute 20, 260 bei Minute 30). Untergrenze im Bild: Fehlen sichtbare Gegner (`visible_floor`, 60 % des Bestands), füllt `population_step` die Lücke sofort vom Bildrand (bis 12 statt 6 je Schritt, ohne die frühere Grenze von 25 %). Nachschub nach Tötungstempo: `horde_kill_bonus` (Tötungen der letzten `kill_window` = 6 s, höchstens `kill_share` = halber Bestand, nicht im Bosskampf). Alle Gegner 10 % schneller (`horde_config().speed`, `global.horde_speed_k` in `enemy_pursue`). Altmodus und Tempelwellen unverändert.
- **Fundstücke:** `scripts/run_pickups` (`run_pickup_drop` aus dem Tod in `ObjectMonster` Step, `run_pickup_spawn`, `run_pickup_take`, eigener Zufall je Lauf) und das Objekt `ObjectRunPickup` (Trank und Bombe mit Platzhalter-Grafik `run_pickup_draw`). Magnet ist `ObjectMagnetOrb`, Truhe `ObjectChest`. Werte in `run_pickup_config`.

- **Seit 03.12. (K33):** Waldschlange ab Sekunde 210 (vorher 150), Warnung 0,7 s (0,55), Treffer 0,55 (0,9) des Gegnerschadens; Waldfee ab Sekunde 300 (240), Treffer 0,65 (1); zusammen die Hälfte des Schadens, den die Fernkämpfer früh erlitten (`QA/data/balance-2026-12-03/README.md`).

## Abhängigkeiten
[[Level & Welten]] · [[Progression & Level-up]] · [[Ausrüstung]] · [[Bosse]] (Brut, Zwillings-Akteur)

## Bekannte Probleme
- Asset-Namenskollision: Ein bloßes `master_skeleton` ist das Skript, nicht die Variable. Immer `self.master_skeleton` schreiben.
- Skelett-Gegner sind noch nicht in Pixeldichte 1:1; dafür braucht es neue Grafik ([[Roadmap & Vertical Slice]]).
- Die Elite-Werte sind neue, ungetestete Designwerte; die Eigenschaften vom 02.12. sind erste Fassungen ohne eigene Grafik (Namen in Weltschrift, Schildhülle als Ellipse).
- Welt-Suite: Der teuerste Schritt des Weltverlaufs (Dickicht und Nebel, `dwp_step`) liegt mit der dichteren Horde knapp an der Grenze von 4 ms (02.12.: einmal 4,5 ms, Wiederholung PASS).
- Mehr als etwa 250 Gegner drücken die Bildrate unter 60 (Messung 02.12.); bei langsamen Bildern senkt `runtime_cap` den Bestand. Größter Rest je Gegner: Trennung und Szenerieprüfung in `enemy_pursue`, `master_skeleton_step`, die Ankündigungen der Waldgegner (`telegraph_flush`).
