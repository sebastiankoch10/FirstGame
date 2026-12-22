---
tags: [log]
updated: 2026-12-22
---
# Änderungslog (neueste Einträge oben, je 2–5 Zeilen). Ältere Einträge: [[LOG_2026]]

### 2026-12-22 · Claude · K81 Paket 6 Teil 3c: Buffs
- Neu: `godot/scripts/ui/buffs.gd`, `godot/tests/buff_tests.gd`, `godot/assets/ui/buff_glyph_0…4.png`.
- Geändert: `ui/hud.gd`, `ui/pause_menu.gd` („Wirkt auf dich“), `tests/run_tests.gd`, `tests/tools/godot/import_assets.py` (Zeichen der Buffs); Doku: Godot-Fassung, Roadmap, Technische Architektur, Bugs & Ideen, DECISIONS, HANDOFF.
- Godot-Logik 1672 PASS, 0 FAIL; `visual-qa` siehe Godot-Fassung; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 6 Teil 3b: Schadensmesser
- Neu: `godot/scripts/sim/run_stats.gd`, `godot/scripts/ui/damage_meter.gd`, `godot/tests/meter_tests.gd`.
- Geändert: `sim/sim.gd`, `sim/horde.gd` (Quelle je Treffer und Brand), `sim/forms/form.gd`, `sim/forms/form_geschoss.gd`, `sim/reactions.gd`, `sim/arcane.gd`, `sim/weapon_elements.gd`, `sim/abilities.gd`, `core/settings.gd` (Taste M), `ui/pause_menu.gd` (Status, Streifen im Reiter Zauber), `ui/hud.gd`, `ui/screens.gd` (Lauf-Ende), `main.gd`, `tests/run_tests.gd`; Doku: Godot-Fassung, Roadmap, Technische Architektur, Bugs & Ideen, DECISIONS, HANDOFF.
- Godot-Logik 1665 PASS, 0 FAIL; `visual-qa` siehe Godot-Fassung; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 6 Teil 3a: Pause mit Reitern
- Neu: `godot/scripts/ui/pause_menu.gd`, `godot/tests/pause_tests.gd`.
- Geändert: `ui/screens.gd` (Pause über `PauseMenu`, alte Karte entfernt), `ui/gear_window.gd`, `ui/talent_window.gd` (`framed`), `ui/ui.gd` (`Ui.figure` aus dem Titel), `ui/title_menu.gd`, `ui/hud.gd` (Testhilfen), `sim/sim.gd`, `sim/hero.gd`, `sim/horde.gd` (Testhilfen), `main.gd`, `tests/run_tests.gd`; Doku: Godot-Fassung, Roadmap, Technische Architektur, Bugs & Ideen, DECISIONS, HANDOFF.
- Godot-Logik 1654 PASS, 0 FAIL; `visual-qa` alle fünf Reiter PASS (Kleinigkeiten in Bugs & Ideen); GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 6 Teil 2: Einstellungen
- Neu: `godot/scripts/core/settings.gd`, `godot/tests/settings_tests.gd`.
- Geändert: `title.gd`, `ui/title_menu.gd` (Einstellungen in der Hauptliste, Liste der Vorlage), `main.gd`, `view/sfx.gd`, `view/camera_rig.gd`, `view/world_view.gd`, `fx/fx_kit.gd`, `ui/overlay.gd`, `tests/run_tests.gd`; Doku: Godot-Fassung, Speichern & Einstellungen, Roadmap, Technische Architektur, Bugs & Ideen, DECISIONS, HANDOFF.
- Godot-Logik 1642 PASS, 0 FAIL; `visual-qa` ohne Befund zum Beheben; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 6 Teil 1: Spielstände und Titelmenü
- Neu: `godot/scripts/core/saves.gd`, `godot/scripts/title.gd`, `godot/scenes/title.tscn`, `godot/scripts/ui/title_menu.gd`, `godot/tests/saves_tests.gd`, `godot/assets/ui/lv_*.png`.
- Geändert: `project.godot` (erste Szene der Titel), `main.gd` (Spielstände, Lauf aus dem Titel, zurück, nächstes Level), `screens.gd`, `ui.gd`, `talent_window.gd`, `sim/account.gd`, `sim/sim.gd`, `sim/campaign.gd`, `run_tests.gd`, `tests/tools/godot/run.py` (`previews`).
- Godot-Logik 1619 PASS, 0 FAIL; `visual-qa` mit kleinen Befunden, einer behoben; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 5 Teil 6: Wetter und Luft
- Neu: `godot/scripts/fx/atmos.gd`, `godot/scripts/view/atmos_view.gd`, `godot/shaders/atmos_mote.gdshader`, `godot/tests/atmos_tests.gd`.
- Geändert: `world_view.gd` (`atmos`), `main.gd` (Luft steht mit dem Spiel), `run_tests.gd`.
- Godot-Tests 1595 PASS, 0 FAIL, Import PASS; `visual-qa` mit Befunden (Glühwürmchen zu groß, ihr Licht bei Tag zu stark), behoben; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 5 Teil 5: Erzeugte Karten und Etagen
- Neu: `godot/scripts/sim/map_gen.gd`, `godot/scripts/sim/map_events.gd`, `godot/tests/gen_tests.gd`; `kit` in den vier `godot/assets/world/*/stage.json` (`tests/tools/godot/import_assets.py world`).
- Geändert: `units.gd` (`U.size`), `world_map.gd` (`from_data`, `remove_circles`), `sim.gd` (Etagen), `places.gd`, `elements.gd`, `pickups.gd`, `progress.gd`, `bosses.gd`, `population.gd`, `horde.gd`, `nav.gd`, `course.gd`, `shots.gd`, `bot.gd`; Bild: `world_view.gd`, `stage_builder.gd`, `shaders/ground.gdshader`, `fx.gd`, `fx_kit.gd`; Oberfläche: `hud.gd`, `overlay.gd`, `screens.gd`, `map_land.gd`, `map_window.gd`; `main.gd`, `run_tests.gd`, `map_tests.gd` (`U.size`).
- Godot-Tests 1586 PASS, 0 FAIL, Import PASS; `visual-qa` mit Befunden (Band über der Bossfähigkeit, Rand der Karte), behoben; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 5 Teil 4: Karte und Minikarte
- Neu: `godot/scripts/sim/map_markers.gd`, `godot/scripts/ui/map_land.gd`, `godot/scripts/ui/map_window.gd`, `godot/tests/map_tests.gd`; Rahmen, Marker und Wächtersymbole `godot/assets/ui/mapframe_*`, `marker*`, `guardian_map*`.
- Geändert: `sim.gd` (Summen, Marker), `horde.gd`, `hero.gd`, `forms/form.gd`, `reactions.gd`, `weapon_elements.gd` (Summen), `world_map.gd` (`plan_circles`), `hud.gd` (Minikarte, Tastenzeile), `overlay.gd` (Marker, Pfeile), `screens.gd` (Tab), `ui.gd` (`pix`), `main.gd` (`map_at`, `reveal`, `marks`), `run_tests.gd`, `tests/tools/godot/import_assets.py`.
- Godot-Tests 1545 PASS, 0 FAIL, Import PASS; `visual-qa` mit Befunden (Laufstatistik über dem Land, Tastenzeile in der Lebenskugel), behoben; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 5 Teil 3: Fundorte und Laufziele
- Neu: `godot/scripts/sim/places.gd` (Fundorte und Laufziele nach `run_progress`), `godot/tests/places_tests.gd`; Wächterinnen `godot/assets/figures/guardian_wald|schrein.*`, Zeichen `godot/assets/ui/guardian_sign_*`, Fundort-Stücke je Welt (`godot/assets/world/*/parts/fundort_*`, `sites` in `stage.json`).
- Geändert: `horde.gd` (Elite-Wache: Ruhe, Wecken, Posten, Hieb), `population.gd`, `hero.gd` (Segen), `pickups.gd` (Fund ohne Zählung), `world_map.gd` (`add_circles`, `blocked_wide`), `sim.gd`, `main.gd` (`noplaces`), `stage_builder.gd`, `world_view.gd`, `overlay.gd` (Marken, Zeichen), `hud.gd`, `fx.gd`, `run_tests.gd`, `tests/tools/godot/import_assets.py`.
- Godot-Tests 1527 PASS, 0 FAIL, Import PASS; `visual-qa` mit Befunden (Platte über der Heldin, dünner Ring, Zeichen und Balken der Wache), behoben; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 5 Teil 2: Weltverlauf
- Neu: `godot/scripts/sim/course.gd` (Weltverlauf nach `dwp_*`), `godot/shaders/mist.gdshader` (Nebel aus weichen Schichten), `godot/tests/course_tests.gd`.
- Geändert: `sim.gd` (`course`, `run_seed`, `level_done`), `bosses.gd` (Bossplatz erst im schließenden Level, Saaltexte je Welt im Takt der Vorlage), `population.gd` (Wellen), `bot.gd`, `world_map.gd` (Tore, `add_box`), `nav.gd` (`refresh`), `stage_builder.gd` und `world_view.gd` (Flügel, Verschlüsse, Nebel, Siegel), `hud.gd` (Band, roter Rand, Phasentitel darunter), `overlay.gd` (Pfeil), `screens.gd` (Titel der Abschlusskarte), `main.gd` (Uhr des Torzugs, `goto=`), `tests/tools/godot/import_assets.py` und `godot/assets/world/schrein/stage.json` (geschlossene Lage der Flügel), `mini_tests.gd`, `run_tests.gd`.
- Godot-Tests 1480 PASS, 0 FAIL, Import PASS; `visual-qa` mit Befunden (Phasentitel, Pfeil), behoben; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 5 Teil 1: Vier Welten und Kampagne
- Neu: `godot/scripts/sim/campaign.gd` (neun Level der Vorlage), `godot/shaders/ground.gdshader` (Boden aus Lagen), `godot/shaders/fade_part.gdshader` (Lichtung der Kronen), `godot/tests/world_tests.gd`; erzeugt `godot/assets/world/wald|tempel|nebelgrat/`, `godot/assets/figures/skeleton_warrior.*`.
- Geändert: `sim.gd`, `bosses.gd`, `boss_mini.gd`, `horde.gd`, `progress.gd`, `element_bank.gd`, `gear.gd`, `world_map.gd` (Wasserraster, `surface_h`), `bot.gd` (Runde je Welt), `stage_builder.gd`, `world_view.gd` (Licht je Welt, Horde je Welt), `main.gd` (`campaign=`, `world=`), `fx.gd`, `fx_abilities.gd`, `fx_kit.gd`, `water.gdshader`, `project.godot` (globale Shaderwerte), `tests/tools/godot/import_assets.py` (alle vier Welten), die Tests.
- Godot-Tests 1447 PASS, 0 FAIL, Import PASS; `visual-qa` mit Befunden, die treppigen Ufer behoben, der Rest aus der Vorlage; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 4 Teil 5: Elementarkonto und Elemente der Waffe
- Neu: `godot/scripts/sim/element_bank.gd` (Konto, Fassungen, große Partikel), `godot/scripts/sim/weapon_elements.gd` (Glutkern, Frostkern, Sturmkern, Archetypen), `godot/tests/bank_tests.gd`.
- Geändert: `sim.gd`, `progress.gd`, `talents.gd`, `horde.gd`, `bosses.gd`, `heavy.gd`, `arcane.gd` (Entladungen mit Element), `reactions.gd` (Abschlüsse, Gabe), `abilities.gd` (Gabe eine von acht Stufen), `main.gd`, `world_view.gd`, `shaders/fx_orb.gdshader`, `ui.gd`, `screens.gd`, `hud.gd`, `talent_window.gd`, `fx.gd`, `run_tests.gd`; Doku: Godot-Fassung, DECISIONS, Roadmap, Technische Architektur, Progression & Builds, Bugs & Ideen.
- Godot-Tests 1407 PASS, 0 FAIL, Import PASS, docs PASS; `visual-qa` mit Befunden, die drei aus dieser Änderung behoben; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 4 Teil 4: Talentnetz
- Neu: `godot/scripts/sim/talents.gd` (Netz nach K80, Klassenbaum, Wege, Planen, Summe der Werte, Bots, Voreinstellungen), `godot/scripts/ui/talent_window.gd` (Fenster `T`), `godot/data/talent_net.json` mit Werkzeug `tests/tools/godot/talent_net.py`, `godot/tests/talent_tests.gd`, Symbole `godot/assets/ui/tal_*.png` (`import_assets.py ui`).
- Geändert: `sim.gd`, `hero.gd`, `heavy.gd`, `arcane.gd` (Ladungen, Arkane Welle, Sternenstrahl), `horde.gd`, `forms/form.gd`, `reactions.gd`, `pickups.gd`, `abilities.gd`, `progress.gd`, `hud.gd`, `fx.gd`, `screens.gd`, `gear_window.gd` (Taste `C`), `main.gd` (`user://talents_<klasse>.json`, Optionen), Tests; Doku: Godot-Fassung, DECISIONS, Roadmap, Progression & Builds, Technische Architektur, Bugs & Ideen, HANDOFF; LOG gekürzt (zwei Einträge ins Archiv).
- Godot-Tests 1342 PASS, 0 FAIL, Import PASS, `talent_net.py --check` PASS; `visual-qa` mit Befunden, die vier lesbaren behoben; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 4 Teil 3: Kontostufe
- Neu: `godot/scripts/sim/account.gd` (Kontostufe nach `scripts/savegame`: Erfahrung der Partikel mal 1,6, 1500 + 400 je Stufe, ein Talentpunkt je Stufe, Lauf zählt einmal), `godot/tests/account_tests.gd`.
- Geändert: `sim.gd` (`LEVEL_XP`, `account`, `end_run` bei Sieg und letztem Tod), `progress.gd`, `hud.gd` und `fx.gd` (Meldung, Klang), `screens.gd` (Kontostufe auf der Abschlusskarte, Karte wächst mit den Zeilen), `main.gd` (`user://account.json`, Boss-Test ohne Konto, `account_xp=`, `end_at=`); Doku: Godot-Fassung, DECISIONS, Roadmap, Technische Architektur, Bugs & Ideen, HANDOFF.
- Godot-Tests 1277 PASS, 0 FAIL, Import PASS; `visual-qa` ohne Befund zum neuen Block; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 4 Teil 2: Ausrüstung; Modellregel geändert
- Neu: `godot/scripts/sim/gear.gd` (Ausrüstung nach `scripts/equipment` der Vorlage: Plätze, Rucksack 99, Funde der Bosse, Aufheben, Änderungen `tx_*`, Tooltip, Aufbewahrung), `view/gear_view.gd` (Funde am Boden), `ui/gear_window.gd` (Charakterfenster `T`), `tests/gear_tests.gd`; Symbole `eqi_*`, `eq_icons_*` über `import_assets.py`.
- Geändert: `hero.gd`, `sim.gd` (`refresh_stats`), `ability_data.gd`, `forms/form.gd` (`tune`), `form_kette.gd`, `fields.gd`, `abilities.gd`, `reactions.gd`, `heavy.gd`, `arcane.gd`, `bosses.gd`, `main.gd` (Aufbewahrung je Klasse, F9, `loot=`, `drops=`, `gear_at=`), `screens.gd`, `hud.gd`, `fx.gd`, `world_view.gd`, `run_tests.gd`; Doku: Godot-Fassung, Technische Architektur 8, Roadmap, DECISIONS, Bugs & Ideen, AGENTS (keine Halte mehr).
- Modellregel des Nutzers (21.12. abends): alles auf Opus 5.5, kein Fable-Test, keine STOPP-Zeile, kein Halt; Fragen in Bugs & Ideen und HANDOFF.
- Godot-Tests 1252 PASS, 0 FAIL, Import PASS; `visual-qa` gelaufen, nachgebessert (Säule nach Seltenheit, Blitz halb so stark); GameMaker-Suiten NOT RUN.

### 2026-12-21 · Claude · K81 Paket 4 Teil 1: Arkanistin mit Fuchs
- Neu: `godot/scripts/sim/arcane.gd` (neun Zauber nach `class_weapon_auto_step` und `class_effects_step` der Vorlage, Folge, Freischalten nach Stufe 5/10 bis zum Talentnetz), `fox.gd` (Fuchs nur im Bild), `godot/scripts/view/figure_pages.gd` (Figur auf mehreren Atlanten), `godot/tests/mage_tests.gd`; Figuren `arcanist_a`–`_f`, `fox_a`, `fox_b` (BPTC) und Klänge `w_mage_*`.
- Geändert: `hero.gd` (Klassen), `sim.gd` (`set_class`), `heavy.gd`, `horde.gd` (Taumeln nur beim Schluss einer Folge), `main.gd` (`class=mage`), `world_view.gd`, `figure_batch.gd`, `figure_ghost.gdshader` (Linie gleich breit), `fx.gd`, `fx_abilities.gd`, `hud.gd`, `run_tests.gd`, `tests/tools/godot/import_assets.py`; Doku: Godot-Fassung, Technische Architektur 8, Roadmap, DECISIONS, Bugs & Ideen, HANDOFF.
- Godot-Tests 1183 PASS, 0 FAIL, Import PASS; `visual-qa` gelaufen (Rest in [[Bugs & Ideen]] „K81 Godot, Arkanistin“); GameMaker-Suiten NOT RUN.

### 2026-12-21 · Claude · K81 Paket 3 Teil 13: Bossplatz und Boss-Testmodus
- Bossplatz: Miniboss der Minute 25 wartet im Saal und erscheint 2,5 s nach ihrem Eintritt, der Endboss erwacht dort ab Minute 30; `time=` lässt frühere Bossplätze als besiegt gelten. Boss-Testmodus: Testcharakter der Minute, Tasten F1–F7 und F10–F12, Testblock oben links, Körperkreise (`bodies`).
- Geändert: `bosses.gd`, `boss_def.gd`, `boss_mini.gd`, `sim.gd`, `hero.gd`, `main.gd`, `hud.gd`, `overlay.gd`, `fx.gd`, `boss_tests.gd`, `mini_tests.gd`; Doku: Godot-Fassung, Technische Architektur 8, Roadmap, DECISIONS, Bugs & Ideen, HANDOFF.
- `visual-qa` gelaufen, nachgebessert (Testblock deckend und heller); Rest in [[Bugs & Ideen]]. Godot-Tests siehe HANDOFF; GameMaker-Suiten NOT RUN.

### 2026-12-21 · Claude · K81 Paket 3 Teil 12: Minibosse
- Neu: `godot/scripts/sim/bosses/boss_mini.gd` (gemeinsamer Rahmen: Reihenfolge im Kreis, Phasenwechsel bei halbem Leben, Gehen, Einholung aus der Ferne), `boss_sentinel.gd` (Waldwächter, Minute 5), `boss_warden.gd` (Runenwächter, Minute 15), `boss_thornkeeper.gd` (Dornenhüter, Minute 25), `godot/tests/mini_tests.gd`, Figuren `godot/assets/figures/sentinel.*`, `warden.*`, `thornkeeper.*` (feiner Golem der Vorlage in der Palette jedes Minibosses).
- Geändert: `bosses.gd` (im Zeitplan, Leben über `BossDef.life`), `boss_def.gd`, `shots.gd` (`drop_own`), `boss_view.gd` (Körper Blitz, Wurf, Bahn; heller Warnrand der Dornen), `fx.gd` (Licht und Klang der Minibosse; Freigabe der Maskenprozession spielte das Feuer des Drachen), `import_assets.py`, `run_tests.gd`, `boss_tests.gd`, `behemoth_tests.gd`; Doku: Godot-Fassung, Technische Architektur 8, Roadmap, DECISIONS, Bugs & Ideen, HANDOFF.
- `visual-qa` gelaufen, nachgebessert (Bahn des Sturmlaufs füllt sich, Warnung des Dornenkäfigs mit Rand, Ziel des Feuerwurfs warm gefüllt); Rest in [[Bugs & Ideen]]. Godot-Tests siehe HANDOFF, Import PASS; GameMaker-Suiten NOT RUN.

### 2026-12-21 · Claude · K81 Paket 3 Teil 11: Maskenprozession
- Neu: `godot/scripts/sim/bosses/boss_masks.gd` (leerer Mantel mit drei Masken, Trauerzug, Goldurteil, Klageschrei, Totenlied, Thronsaal, Echo, Klageband, Richterspruch, Dreiklang, vier Phasen, Totenmesse), `godot/tests/masks_tests.gd`, Figuren `godot/assets/figures/masks.*`, `masks_parts.*` (Pixelbilder der Vorlage, Zwischenfigur).
- Geändert: `bosses.gd` (in `DEFS`, nicht im Tempel), `shots.gd` (`FAM_DIRGE`), `boss_view.gd` (Masken über dem Mantel nach der führenden Stimme, Farbreihen Trauer und Maskengold, fallende Masken ohne Drehung, gefüllter Zielkreis `fill`, Farbe und Stärke der Säume `hem`), `world_view.gd`, `fx.gd`, `import_assets.py`, `run_tests.gd`, `ash_tests.gd`; Doku: Godot-Fassung, Technische Architektur 8, Roadmap, DECISIONS, Bugs & Ideen, HANDOFF.
- `visual-qa` gelaufen, nachgebessert (Tränen mit gefülltem Zielkreis, kräftigere rosa Säume der Klageringe, eigene karminrote Geschosse). Godot-Tests siehe HANDOFF, Import PASS; GameMaker-Suiten NOT RUN.

### 2026-12-21 · Claude · K81 Paket 3 Teil 10: Aschebraut
- Neu: `godot/scripts/sim/bosses/boss_ash.gd` (Tanzschritte mit Ascheschleppe auf dem Weg des Hofrahmens, Pirouette, Rosenwurf, Schleppe, Kohleregen, Glutkuss, Flammenband, vier Phasen, Aschenhochzeit), `godot/tests/ash_tests.gd`, Figuren `godot/assets/figures/ash.*`, `ash_parts.*` (gemalte Posen und Teile des Bestands).
- Geändert: `bosses.gd` (in `DEFS`, nicht im Tempel), `shots.gd` (`FAM_ROSE`), `boss_view.gd` (Schleier und kreisende Rosen, Tanzbilder, Schleppe `_cinder` mit Rändern, entzündete Rose, Säume ihrer Ringe, Farbreihe Asche), `world_view.gd`, `fx.gd`, `import_assets.py`, `run_tests.gd`, `grave_tests.gd`; Doku: Godot-Fassung, Technische Architektur 8, Roadmap, DECISIONS, Bugs & Ideen, HANDOFF.
- `visual-qa` gelaufen, nachgebessert (Breite der Bahnen und Lücke der Ringe sichtbar, Farben näher am Feuer, kleinerer Glutkern der Rosen). Godot-Tests siehe HANDOFF, Import PASS; GameMaker-Suiten NOT RUN.

### 2026-12-21 · Claude · K81 Paket 3 Teil 9: Grabastronom
- Neu: `godot/scripts/sim/bosses/boss_grave.gd` (Steinmonde auf Bahnen, Polachse, Krater, Finsternis, neun Angriffe, vier Phasen, Ewige Nacht), `godot/tests/grave_tests.gd`, Figuren `godot/assets/figures/grave.*`, `grave_parts.*` (Pixelbilder der Vorlage, Zwischenfigur).
- Geändert: `bosses.gd` (in `DEFS`, nicht im Tempel), `hazards.gd` (`path_point`), `shots.gd` (`FAM_STAR`), `boss_view.gd` (Himmelsrund und Sterne, Pixelfigur ohne Zwischenbilder, Mond, fallender Stein, Band und Säume eines Rings, Finsternis, gemalte Geschosse als Tabelle, eigene Säume der Lichtstrahlen), `world_view.gd`, `fx.gd` (Farbe, Größe, Licht und Klang der Sterne), `run_tests.gd`, `glass_tests.gd`, `tests/tools/godot/import_assets.py`.
- `visual-qa` gelaufen, nachgebessert (Stein nicht skaliert, Kraterfläche gefüllt, Säume und Lückenkanten der Ringe, Polachse in Gold, Sterne sichtbar, Mondschatten und Weg). Godot 1012 PASS, 0 FAIL; Import PASS; GameMaker-Suiten NOT RUN.

### 2026-12-21 · Claude · K81 Paket 3 Teil 8: Glasheilige
- Neu: `godot/scripts/sim/bosses/boss_glass.gd` (neun Angriffe aus Licht und Glas, vier Phasen, Glasgericht), `godot/tests/glass_tests.gd`, Figuren `godot/assets/figures/glass.*`, `glass_parts.*`.
- Geändert: `bosses.gd` (Heilige in `DEFS`, nicht im Tempel), `boss_court.gd` (`shot_family`), `shots.gd` (`FAM_GLASS`), `boss_view.gd` (Schweben, Rosenfenster und Flügel, `_trace`, Lichtstrahl, Spiegel, Scherbe, gemalte Scherben auf den Geschossen), `world_view.gd`, `fx.gd`, `run_tests.gd`, `tests/tools/godot/import_assets.py`; Doku Godot-Fassung, Technische Architektur 8, Roadmap, DECISIONS, Bugs & Ideen.
- `visual-qa` gelaufen, nachgebessert (Strahlen auf Bodenhöhe, Trefferbreite in der Warnung, Lichtschacht, Scherbenringe, Scherben statt Kugeln). Godot 981 PASS, 0 FAIL; Import PASS; GameMaker-Suiten NOT RUN.

### 2026-12-21 · Claude · K81 Paket 3 Teil 7: Seidenkönigin
- Neu: `godot/scripts/sim/bosses/boss_court.gd` (Rahmen der fünf Hofbosse), `boss_silk.gd` (Kokons an vier Ankern, neun Angriffe, vier Phasen, Wut nach 150 s), `godot/shaders/fx_strand.gdshader` (Stränge), `godot/tests/silk_tests.gd`, Figuren `godot/assets/figures/silk.*`, `silk_parts.*`, Klänge `w_bow_shot`, `w_sword_swing`, `w_arrow_hit`, `w_crossbow`.
- Geändert: `hazards.gd` (`orbit`, `slide`, `tear`, `cue`), `shots.gd` (`bend`, `FAM_PEARL`), `bosses.gd` (Königin in `DEFS`, Minute 20), `boss_view.gd` (`_court`, Schicht `strands`, Faden, Stich, Ballen, Schleier), `fx.gd` (`_court_impact`, `FAM_COL` für alle acht Familien), `world_view.gd`, `import_assets.py`, Tests `boss_tests.gd`, `behemoth_tests.gd`, `run_tests.gd`.
- `visual-qa` gelaufen, nachgebessert. Godot-Tests 949 PASS, 0 FAIL; Import PASS; `docs` PASS.

### 2026-12-21 · Claude · K81 Paket 3 Teil 6: Zwillingshexen
- Neu: `godot/scripts/sim/bosses/boss_twins.gd` (zwei Hexen mit einem Leben, Formationen, neun Angriffe, vier Phasen), `godot/tests/twins_tests.gd`, Figuren `godot/assets/figures/astralfire.*`, `astralice.*`.
- Geändert: `boss_def.gd` (`intro`, `stripes`, `quarters`), `boss_behemoth.gd` (Streifen aus dem Rahmen, Eintritt 1,7 s), `bosses.gd` (Hexen in `DEFS`, Eintritt je Boss), `shots.gd` (Familien Feuer und Eis), `boss_view.gd` (Hexen, Frost, Feuer-und-Eis, Verbindungsstrahl, Kesselwand), `world_view.gd`, `fx.gd`, `run_tests.gd`, `tests/tools/godot/import_assets.py`; Doku.
- `visual-qa` gelaufen, nachgebessert (Eis heller, Bahnen und Streifen mit Kante). Godot-Tests 907 PASS, 0 FAIL; Import PASS.

### 2026-12-21 · Claude · K81 Paket 3 Teil 5: Sumpfbehemoth
- Neu: `godot/scripts/sim/bosses/boss_behemoth.gd` (neun Angriffe, Brut, vier Phasen, Laufen mit Druck), `godot/tests/behemoth_tests.gd`, Figur `godot/assets/figures/behemoth.*` und Klänge `swamp_*` (über `tests/tools/godot/import_assets.py`).
- Geändert: `horde.gd` (Brut `F_MINION`), `shots.gd` (geworfenes Geschoss mit Einschlag), `bosses.gd`, `boss_def.gd`, `boss_dragon.gd`, `sim.gd` (Neustart fegt keinen Boss mehr), `population.gd`, `boss_view.gd`, `world_view.gd`, `fx.gd`, `boss_tests.gd`, `run_tests.gd` und `run.py` (`test only=NAME`).
- `visual-qa` gelaufen, nachgebessert (Stampfer, Schlammwelle, Kesselwand). Godot-Tests 871 PASS, 0 FAIL; Import PASS.

### 2026-12-21 · Claude · K81 Paket 3 Teil 4: Hydra
- Neu: `godot/scripts/sim/bosses/boss_hydra.gd` (Becken, Arena, Hälse, acht Angriffe, drei Phasen, Sturmflut, eigene Kampfuhr), `godot/scripts/view/hydra_view.gd`, Shader `figure_cut`, `figure_glow`, `hydra_neck(_ink)`, `hydra_neck.gdshaderinc`, `hydra_water`, `godot/tests/hydra_tests.gd`, Bilder `godot/assets/figures/hydra*`, Klänge `godot/assets/sfx/hydra_*`.
- Geändert: `bosses.gd` und `boss_def.gd` (Haken für eigenen Ort, Schutz, Kampfuhr, Truhe; Trefferpunkt am nächsten Körperteil; Hydra in `DEFS`), `horde.gd`, `world_map.gd`, `boss_view.gd`, `main.gd` (Kamera), `fx.gd`, `figure.gdshaderinc`, `fx_bolt.gdshader` (`hot`), `boss_tests.gd`, `run_tests.gd`, `tests/tools/godot/import_assets.py` (`hydra`, Bossplatz), `stage.json`, `slots.json`.
- `visual-qa` gelaufen, nachgebessert (Bodenwarnung, Atem, Welle, Kopfreihe). Godot-Tests 832 PASS, 0 FAIL. Ältere LOG-Einträge ins Archiv.

### 2026-12-21 · Claude · K81 Paket 3 Teil 3: Drache Aschenfluegel
- Neu: `godot/scripts/sim/bosses/boss_dragon.gd` (neun Fähigkeiten aus den Bausteinen, Nahkampf, Wellen, vier Drehbücher), `godot/scripts/view/boss_view.gd`, `shaders/boss_flame|boss_dust|boss_bed.gdshader`, `boss_matter.gdshaderinc`, `godot/tests/dragon_tests.gd` (28 Prüfungen), Figur `godot/assets/figures/dragon.*`, Klänge, `ui/bosscap.png`.
- Geändert: `bosses.gd` (Berührung, `interject`, Kessel ab sechs, `start_test`), `boss_def.gd`, `shots.gd` (`single`, Lebensdauer, Familien), `population.gd`, `world_view.gd`, `fx.gd`, `hud.gd` (Bossleiste, Phasentitel), `overlay.gd` (Namensleiste), `main.gd` (`boss=`), `tests/tools/godot/import_assets.py` (Posen des Drachen). `visual-qa` gelaufen, Befunde nachgebessert.

### 2026-12-21 · Claude · K81 Paket 3 Teil 2: Bossrahmen nach K79
- Neu: `godot/scripts/sim/bosses.gd`, `godot/scripts/sim/bosses/boss_def.gd`, `godot/tests/boss_tests.gd` (33 Prüfungen). Zeitplan, Skalierung, Drehbuch, Namensleiste, Kessel, Luft, Vernichtungsangriff, Neustart nach verlorenem Leben, Tod mit Truhe und Kugel.
- Geändert: `horde.gd` (`F_BOSS`, `body_r`, `max_r`), Treffertests der Formen und `heavy.gd`, `hero.gd` (`receive` mit `sure`), `hazards.gd` (Schachbrett, Nachbrennen, Schwenk), `sim.gd`, `population.gd` (`hold`), `elements.gd`, `run_tests.gd`.

### 2026-12-21 · Claude · K81 Paket 3 Teil 1: gemeinsame Gefahren-Bausteine
- `godot/scripts/sim/hazards.gd` (neu, ersetzt `zones.gd`): Kreis, Ring, Kegel, Linie, Kreuz, Fläche, Turm, Blick, Markierung, Rückstoß, eine Uhr je Besitzer, Wurzeln und Gift an der Heldin (`hero.gd`), Eliten nutzen die Bausteine (`horde.gd`, `bot.gd`, `sim.gd`).
- Bild: `world_view.gd`, `shaders/fx_area.gdshader` (Ring und Streifen dazu), `fx.gd` (`hz_on`). Tests: `godot/tests/hazard_tests.gd` (41 Prüfungen), `run_tests.gd`, `demo_events.gd`.

### 2026-12-21 · Claude · Samurai-Neuzeichnung zurückgestellt (Wahl C)
- Nutzer wählt C: Teil 2a wartet auf eine feine Vorlage der Hiebe, des Aufladens und der Kombo-Posen; bis dahin bleibt die Samurai ganz grob. Geändert: `docs/Design/Roadmap & Vertical Slice.md`, `docs/DECISIONS.md`, `docs/HANDOFF.md`, `docs/Bugs & Ideen.md`.

### 2026-12-21 · Claude · K81 Paket 2 Abschluss: visual-qa, Dampf und Splitter ruhiger
- `visual-qa` für Paket 2: bis zu 96 Dampffelder leuchteten als Eisfelder über dem halben Bild. Dampf jetzt graue Schwaden ohne Licht (`rx_steam`), Splitter kleines Splittern, „Weniger bei Masse“ für Reaktionen, Ränge einer Fusion nur mit Ton (`godot/scripts/fx/fx_abilities.gd`, `godot/scripts/sim/reactions.gd`).
- Doku: `Systeme/Godot-Fassung.md`, Bugs & Ideen (Hinweise des Prüfers), Roadmap, HANDOFF.
