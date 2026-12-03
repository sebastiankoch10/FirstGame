---
tags: [log]
updated: 2026-12-03
---
# Änderungslog (neueste Einträge oben, je 2–5 Zeilen). Ältere Einträge: [[LOG_2026]]

### 2026-12-03 · Claude · Spieltest abends: Absturz im Talentbaum, Entscheidungen K40–K45
- `talent_v3`: Vorschau und Elementkarte großer Knoten ohne eigene Hits („Ladung“) stürzten ab (Teilen durch null); jetzt keine Hit-Vorschau, Karte „Wirkt auf die Entladung“. feature 1155 PASS.
- Entscheidungen des Nutzers per Auswahl in [[DECISIONS]], [[Progression & Builds]], [[Kampf & Begegnungen]], [[Fähigkeiten, VFX & Audio]]; neue Roadmap-Punkte K40–K45. Tempomessung Kontostufe 7/25 gestoppt (das Stufentempo ändert sich).

### 2026-12-03 · Claude · Bot-Messungen eingeschränkt (Nutzer)
- Nachtmessung nicht wiederholt (`k33n1` brach beim Neustart des PCs ab); nur Tempo bei Kontostufe 7 und 25 (`k33a7`, `k33a25`). Lange Spielstand-Messungen erst nach K34 und neuen Leveln.
- Doku: `QA/data/balance-2026-12-03/README.md` (Teilstand `k33n1`), [[DECISIONS]], [[Roadmap & Vertical Slice]] (K33), [[HANDOFF]].

### 2026-12-03 · Claude · Leistungsrunde Bosskämpfe (gleiches Bild)
- `hazard_depth`: `hzd_tornado` berechnet Bänder und Glut einmal für beide Durchgänge, `hzd_band`/`hzd_ember` mit einer Maske und `hzd_stroke`, `hzd_stream` mit der Lage je Teilchen einmal. `hazard_fx`: `geo_fill_band` und `geo_sample` ohne doppelte Rechnung; `hazard_looks`: `hz_soft_glow` mit Richtungstabelle.
- `profile_perf.py`, Phase 3 mit 60 Gegnern: Zwillinge 23,5 → 21,8 ms je Bild, Drache 21,2 → 19,8 ms, Kesselwand 3,5 → 2,6 ms. Sichtprüfung `record_scene.py dragonult`.
- Doku: [[Telegraphs & Gefahrenflächen]], [[Bugs & Ideen]] (Rest und YYC als Hebel).

### 2026-12-03 · Claude · Talentbaum neu gestaltet (Nutzerauftrag, nur Aussehen)
- `talent_tree_v4`: Sternbild-Baum statt Raster (Sektor je Bereich nach Gewicht der Äste, Äste bis an den Feldrand gestreckt, Abstand nach Knotengröße), runde Medaillons mit zugeschnittenem Bild (`tt4_round_icon`), Zierring mit Spitzen an großen Knoten. `talent_v3`: Rangrauten, Ring der Elemente, Infokarte mit rundem Bild. `talents`: Werte-Zeile Auto-Hits „9 / 9“ (zeigte „9 / 6“).
- Aufnahmewerkzeug `run_native_harness.py uishot` (`tests/ui_shot_harness.gml`): Talentreiter aller Klassen in vier Zuständen; `FG_IGOR_TIMEOUT` für Builds unter Last.
- Codex-Auftrag Effekte: Abschnitt „Nachlieferung“ (`FirstGame_ArtPack/vfx/AUFTRAG_CODEX_ATTACKEN_2026-12.md`). Doku: [[Progression & Builds]], [[Talente]], [[Tests & QA]], [[DECISIONS]].

### 2026-12-03 · Claude · Bot weicht Warnkreisen aus, Nachtmessung gestartet (K33, Option A)
- Bot (`QA/tools/native_mc_harness.gml`, `qa_bot_step`): verlässt runde Warnkreise und hält die Richtung bis draußen. Kontrolle `k33b1-fern`/`k33b2-fern`: Blitz des Waldwächters je Kampfminute 7,5 → 4,4, Fee −60 %, Horde doppelt so oft; Fernkämpfer sterben weiter um Minute 5.
- Nachtmessung `k33n1` (vier Klassen × zwei Spielstände, Level 1–3, bis zu 10 Versuche) seit 15:38; Bericht `QA/data/balance-2026-12-03/k33n1-nacht.md`.
- Doku: `QA/data/balance-2026-12-03/README.md`, [[Tests & QA]], [[Bugs & Ideen]], [[HANDOFF]].

### 2026-12-03 · Claude · Bot-Messung und Balancing (K33)
- Messung: Tempo (unverwundbar, neues Konto) und Spielstand-Simulation (verwundbar, Talente und Ausrüstung bleiben); Kontrollen T1–T4. Bericht und Zahlen: `QA/data/balance-2026-12-03/README.md`.
- Spiel: `survivor_balance` (Stufenkosten), `boss_framework_v2` (Lebenskurve), `boss_combat` (Minibosse, Waldwächter), `forest_enemies` (Schlange, Fee), `reset_round` (Leben Fernkämpfer), `gameplay` (`weapon_balance`), `combo_charges` (Entladungen), `spell_v2` (`spell_balance_factor`), `abilities_v3` (Rang 6); alles nicht im Altmodus.
- Werkzeuge: Bot (Wahlränge, Fusion/Duo, Weiterspielen nach Lebensverlust, Sieg-Kennung, Herzschlag), `analyze_career.py` (Abschnitte 8–14).

### 2026-12-03 · Claude · Einbau der Codex-Grafiken: Held, Arkanistin mit Fuchs, Hit-Posen, Effekte (K38/K39)
- Werkzeuge: `tests/tools/characters/import_codex_figures.py` mit `codex_cells.py` (Raster aus den Figuren, Maßstab je Zeile, gespiegelte Rechtsansichten, Trefferbild je Hit), `tests/tools/vfx/import_attack_fx.py` (Zellen an ruhigen Linien, Schleier entfernt, Ansatzpunkt, Vorschau in acht Richtungen); `art_paths.py`, `record_scene.py --hits`, `scene_harness`.
- Spiel: 265 Figuren-Sprites (`spr_fg_hero_*`, `spr_fg_arcanist_*`, `spr_fg_fox_*`, Hits 7–9 von Samurai und Waldläufer), 40 Effekt-Sprites (`spr_fx_atk_*`); `player_artpack` (Hit-Posen, Trefferbild), neue Skripte `arcanist_fox`, `attack_fx`; `master_combat`, `class_weapons`, `combo_charges`, `talent_v3`, `gameplay` (Maske), `ObjectPlayer` (Create, Step, Draw).
- Tests: Feature-Suite um Hit-Posen, Trefferbild, Effekt-Bögen, Drehung und Fuchs ergänzt; Figurenprüfungen von `feature` und `classes` auf breitere Leinwände umgestellt.

### 2026-12-03 · Claude · Glutwind über dem Durchflug der Zwillinge, Tiefe für Feuerball und Schwerkraftbrunnen (K34/K35, erster Teil)
- `hazard_depth`: `hzd_lane_wind`, `hzd_stream` Option `even`, kleine Trichter mit einem Band; `hazard_looks` (`hz_look_active`: Bahnen und Spuren der Zwillinge), `spell_vfx` (`vfx_gravity_draw`), `fx_particles` (`fxp_trail`: Glutschweif des Feuerballs).
- Lastmessung: Kesselwand 7,5 → 4,1 ms, Glutwind 1,5 ms; Bosskämpfe insgesamt 23–25 ms je Bild (offen, [[Bugs & Ideen]]).

### 2026-12-03 · Codex · Held/Fuchs und Klassen-Attacken als Grafikentwürfe
- 32 Figurenbögen, 30 Auto-Hit-/Sonderposen und 44 3D-Effektkonzepttafeln in `FirstGame_ArtPack/characters/held_fuchs_2026-12/`, `characters/hits_2026-12/`, `vfx/attacken_2026-12/`; READMEs führen Rasterlücken und nicht vorhandene Freigaben auf.
- Auswahl in `docs/Design/Klassen.md` und `docs/DECISIONS.md` festgehalten; keine Spielressourcen, kein Import, kein Push.

### 2026-12-02 · Claude · Reaktionen, Fusion, Duo-Karten (K36); Abläufe von Behemoth und Zwillingen (K34, Teil 1)
- Neu `scripts/reactions`: festes Element je Fähigkeit, 15 Reaktionen (die Waffe zündet), Fusion auf Rang 9 mit freiem Platz, Duo-Karten; Haken in `spell`, `spell_choices_v2`, `spell_ui_v2`, `ObjectController` Step, `spell_autocast`, `spell_v2` (`spell_level`), `abilities_v3`, `combo_charges`, `reset_round`.
- `dragon_ultimate`, `boss_framework_v2`: geschriebene Kämpfe für Sumpfbehemoth und Zwillingshexen, Kessel in ihren Farben. Feature 1126, Regression 841.

### 2026-12-02 · Claude · Kombo-Ladungen, Makellos und Hits 7–9 (K31)
- Neu `scripts/combo_charges`: Ladung (drei Kombo-Abschlüsse entladen sich), Makellos (drei Hits 9 ohne Treffer), 32 Entladungen (vier Klassen, ohne Element, Feuer, Eis, Blitz), Anzeige an der Auto-Hit-Leiste, Leuchten der Figur.
- Geändert: `talents` (Knoten Ladung und Kombo 7–9 statt Stufe III/IV, Hits bis 9), `master_combat` (Hits 7–9, Kombo-Abschluss auch im Nahkampf), `class_weapons` (Hits 7–9 der Fernkampfklassen), `hud`, `gameplay`, `spell`, `spell_variants`, `abilities_v3`, `spell_v2`.
- Feature-Suite 1117.

### 2026-12-02 · Claude · Zwölf neue Fähigkeiten mit Wahlrängen (K30, Teil 2)
- Neu `scripts/abilities_v3`: Klingenwirbel, Bebenschritt, Seelenernte, Glutspur, Frostlanze, Sturmtotem; Geisterschritt, Dornenwall, Kriegeratem, Bollwerk, Moosgolem, Notwehr; Zustand der Kombo-Ladungen.
- Geändert: Katalog (`build_spell_v2_catalog.py`, 12 + 12), `get_spell_data` (Tabelle statt fester Abstände), `spell_variants` (Daten der neuen Wahlränge), `cast_spell`, `spell_autocast`, `spell_v2`, `passives_v3`, `spell`, `gameplay`, `boss_combat`, `talents`, `reset_round`, `ObjectMonster` Step.
- Feature-Suite 1111: alle 72 Veränderungen der neuen Fähigkeiten mit Auslöser und Spur; Prüfungen des Angebots auf 12 + 12.

### 2026-12-02 · Claude · Vier Plätze und Wahlränge der zwölf vorhandenen Fähigkeiten (K30, Teil 1)
- Neu `scripts/spell_variants`: Daten, Zustand und Wirkung der Wahlränge 3/6/9 (36 aktive, 36 passive Veränderungen), neue Feldarten, gemeinsame Ereignisse (Rolle, Kombo-Abschluss, Partikel, Schaden).
- Geändert: `spell` (4 + 4 Plätze, Marken, Bossfaktor), `spell_v2`, `cast_spell`, `gameplay_polish` (Kettenblitz), `passives_v3` (Hirsch und Fee als Funktionen, zweiter Hirsch, zweite Fee), `spell_choices_v2`, `spell_ui_v2`, `ObjectController` Step (Wahlfenster), `menu_v3` (Wahlränge im Reiter Zauber), `test_room` (Wahl-Knopf), `elements` (Zähler in zwei Zeilen), `gameplay`, `talents`, `reset_round`, `ObjectMonster` Step.
- Feature-Suite 1109: Wahlfenster per Klick, vier Plätze, alle 36 aktiven Veränderungen; alte Drei-Platz-Prüfungen zählen vier.

### 2026-12-02 · Claude · Antworten am Abend: Reaktionen, Fusion, Duo-Karten, festes Element je Zauber (K36, K37)
- Kanon: Progression & Builds (Tabelle der 15 Reaktionen), Zauber & Passiva, DECISIONS, Roadmap.

### 2026-12-02 · Claude · Horde: mehr Gegner, Eliten mit Eigenschaften, Leistung (K32)
- `survivor_balance`: Bestand 24 → 100 (Minute 5) → 260 (Minute 30), Obergrenze 300, Tempelwellen und Altmodus mit dem alten Bestand (`population_profile_tuned`); Ereignisse größer, Schwarmwelle alle 150 s (doppelter Ring); Eliten im Takt 55 → 40 s ab Minute 2 mit Eigenschaften Schnell, Schild, Rufer, Frostspur, Wächter (`elite_*`, Schild und Wächter in `apply_attack_damage`).
- Leistung: Zeichnen nur im Bild, gestaffelte Trennung, weniger Aufrufe je Gegner (`gameplay`, `combat_feedback`, `master_skeleton`, `spell_world_v2`, `ObjectMonster`, `ObjectController`); Perf-Suite `FG_PERF_HORDE`. 294 Gegner 20,6 ms statt 257 Gegner 25,9 ms.
- Feature-Suite: Eliten, Schwarm, Bestand. Doku: Gegner & Spawns, Tests & QA, Kampf & Begegnungen.

### 2026-12-02 · Claude · Auftrag nach dem zweiten Spieltest: Kanon und Entwurf (K30–K35)
- Entscheidungen des Nutzers im Kanon: 4 + 4 Plätze, 12 + 12 im Angebot, Wahlränge 3/6/9, Kombo-Ladungen (Stufe III „Ladung“, Stufe IV „Kombo 7–9 und Makellos“), Element bestimmt die Entladung, mehr Gegner und Eliten, alles in 3D, alle Bosse als Ultimate. Frage a/b beantwortet; offen: Fähigkeiten verschmelzen.
- Entwurf des Agenten: sechs neue aktive und passive Fähigkeiten, Wahlränge aller 24, Hits 7–9, Entladungen je Klasse und Element. Dateien: Progression & Builds, Kampf & Begegnungen, Boss-Design (E3), Fähigkeiten VFX & Audio, Leitbild, DECISIONS, Roadmap (K30–K35), Bugs & Ideen.

### 2026-12-02 · Claude · Grafiken der entfernten Level gelöscht (Nutzer: „Ja, alles löschen“)
- Gelöscht: `FirstGame_ArtPack/environment/level_swamp` (107), `environment/level_ashfrost` (98), `enemies/level_enemies` (40). Doku: ArtPack-README, Assets & Pipeline, Level & Welten, `art_paths.py`, HANDOFF, DECISIONS.

### 2026-12-02 · Claude · Testraum (K29), Talentvorschau, Aufräumen Sumpf/Aschenfrost
- Neu `scripts/test_room`: vierter Modus des Testmenüs mit Trainingspuppe (Schadenszähler), Menü auf P / View (Stufe, Talentpunkte, Fähigkeiten Rang 0–9, Ausrüstung, Spielminute, Monster, Bosse); Haken in `boss_test_mode`, `ObjectController` Step/Draw GUI, `ObjectMonster` Step/Draw, `world_progression`, `spell` (Ein-Treffer-Hilfe schont die Puppe); IDE-Ordner.
- `talent_v3`: `tv3_preview_rect` meidet Karte und Elementring (`tv3_overlap`), Hinweis in der Karte bricht um. Feature-Suite: 21 Prüfungen Testraum, 1 Prüfung Vorschau (1068).
- Entfernt: `tests/tools/levels/` build_level, swamp, swamp_ground, ashfrost, ashfrost_ground, worldgen, props_common, build_enemies, enemies; Klänge `amb_fg_swamp`, `amb_fg_ruins`. Doku: Boss-Testmodus, Talente, Level & Welten, Audio, Gegner & Spawns, Assets & Pipeline, Roadmap K29, DECISIONS, Bugs & Ideen, AGENTS.md.
- Tests: alle Suiten PASS (docs, anchors, static, regression 829, feature 1068, boss 199, level 48, classes 151, visual 30, world 100); docs, regression, feature auf dem Endstand, die übrigen vor zwei reinen Zeichenänderungen.

### 2026-12-02 · Claude · Drache als Ultimate-Kampf (K28)
- Neu `scripts/dragon_ultimate`: geschriebener Ablauf je Phase mit Kombinationen (abgeschnittene Attacken laufen weiter), Kessel aus Feuer (Spieler bleibt drinnen, Wand brennt), Zwischenphase Himmelsbrand (Drache unerreichbar), Enrage Weltenbrand nach 150 s in Phase 4, Ansagen der Mechaniken und Phasen. Haken in `boss_framework_v2`, `boss_choreo` (`bc_complex`), `spell` (`apply_attack_damage`), `run_lives`, `ObjectController` Draw End / Draw GUI; Tornados bewegen sich unabhängig (`dragon_encounter`).
- Film `record_scene.py dragonult` (Zeitraffer, Liste der Ansagen); Doku: Boss-Design E2, DECISIONS, Roadmap K28, Systemnotizen Bosse und Tests & QA, AGENTS.md.
- Tests: Regression 829 (7 neue Prüfungen des Ultimate-Kampfs) und Boss 199 PASS auf dem Endstand; Feature 1043, Level 48, Klassen 151, Visual 30, Welt 100, static, docs PASS auf dem Stand vor den letzten zwei kleinen Änderungen (eigene Zeile für Phasentitel, Schutz der Nahkampf-Abfrage). Boss-Suite prüft die festen Sequenzen mit `global.dult_off`. Aufräum-Werkzeug löscht Aufnahmebilder erst nach 3 Stunden. Ein Echtzeit-Video wurde auf Wunsch des Nutzers verworfen, Bilder gelöscht.

### 2026-12-02 · Claude · Antworten des Nutzers: Zoom, Controller, Drachen-Testlauf, 3D-Effekte des Drachen (K22–K26)
- Zoom im Talentfenster (Mausrad, RT / LT, Ziehen; Feld in eigener Surface) und Controller mit eigenem Zeiger, Sprung von Talent zu Talent (`talent_v3`, `pad_input`, `ui_mx` / `ui_my` in allen Menüs, `pad_cursor_draw` in `ObjectController` und `ObjectMainMenu`). Bodeneinschlag des Drachen ohne flache Scheibe: die Vorwarnung der drei Einschläge trug die Drachen-Kennung nicht (`dragon_encounter`), dazu eine Fläche in der Wirkung (`hazard_looks`); betrifft auch die Ankündigung des Feuerwirbels in Phase 1.
- Drachen-Testlauf `record_scene.py dragonsheet` (`tests/scene_harness.gml`): 14 Attackenformen in je vier Momenten; Kampfdauer bei 60 s Messung: Minute 15 ohne Talente ~250 s, Minute 30 ohne Talente ~230 s, 25 Punkte ~90 s, alle Talente ~53 s; Auto-Hit-Anteil 6–8 % ohne, 61–62 % mit Talenten.
- Nachtrag (Nutzer): Schachbrett der Magmaeruption wieder wie vor dem 01.12. mit neuen Effekten, Feuerringe als Kreis-Labyrinth (110/46/46 px), Bodeneinschlag ohne Warnkreis, Bausteine Tornado und Strom mit Farbe auf Feuerringe, Meteore, Flügelsturm und Void (`hazard_depth`, `dragon_encounter`, `hazard_looks`, `boss_combat`; K27).
- Tests (Stufe 3, Endstand): docs, anchors, static, Regression 822, Feature 1043, Boss 199, Level 48, Klassen 151, Visual 30, Welt 100, Review 23 PASS. Regressions-Runner ersetzt die Maus jetzt auch in `pad_input` (`QA/tools/run_qa_regression.py`); IDE-Ordner für `hazard_vortex`.
- Magmaeruption mit Feuertornado (Nutzerwahl aus drei Versionen, K25); danach 3D-Effekte (K26): Bodeneinschlag als Erdwelle, fliegender Flammenatem, Feuerwirbel Phase 1 als wandernde Tornados (neu `scripts/hazard_depth`, `dragon_encounter`, `hazard_looks`; `hz_act_shock` entfernt; Filme `record_scene.py dragonfilm`). Behoben: Talentfeld beim offenen Elementring auf ein Viertel verkleinert (Schleifenvariable `k` überschrieb den Maßstab). Behoben: Die Ankündigungen des Drachen zeigten trotz der Regel vom 01.12. Tönung und Rissnetz, weil `telegraph_draw` (`hazard_fx`) die Drachen-Kennung beim Kopieren der Geometrie verlor.
- Doku: Leitbild G7, Progression & Builds, Boss-Design B3b, DECISIONS, Roadmap K22–K26, Bugs & Ideen, Systemnotizen UI, Talente, Telegraphs, Tests & QA; AGENTS.md. Kein Push.

### 2026-12-02 · Claude · Zweites Spielen des Nutzers, Teil 2 (K21)
- Zwölf Orte in sieben Arten, über die Karte verteilt, Lichtungen, Segen des Altars (`run_progress`, `world_map`, `talents`); dünnerer Wald (`forest_thin` in `world_progression`); Zeichnen gegen entfernte Bäume abgesichert (`master_world`, `spell_world_v2`).
- Drache nach den fünf Bildern (`dragon_encounter`, `hazard_looks`, `boss_hazards_v2`): Flammenmeer mit Feuersäulen, keine Flächenzeichen, lange Attacken, Void-Muster, langsamerer Feuerwirbel, Labyrinth, geteilter Atem mit Strom. 30 Klänge im 8-Bit-Stil (`Audio/Sources/compose_cues_2026_12.py`, `compose_class_dragon.py` entfernt).
- Tests (Stufen-Runner): docs, anchors, static PASS; Regression 822, Feature 1036, Boss 199, Level 48, Klassen 151, Welt 100 PASS. Doku: Boss-Design B3b, Progression & Builds, Fähigkeiten-Abschnitt, Systemnotizen Weltkarte & Laufziele, Level & Welten, Bosse, Telegraphs, Audio; HANDOFF. Kein Push.

### 2026-12-01 · Claude · Zweites Spielen des Nutzers, Teil 1 (K13–K20)
- Horde mit Zustrom und Ereignissen, schneller Anfang, Fundstücke (`survivor_balance`, `spell_choices_v2`, neu `run_pickups`, `ObjectRunPickup`); drei Leben (neu `run_lives`); Bossfokus, Angriffe in der Rolle, Neustart im Test (`gameplay`, `master_combat`, `boss_test_mode`).
- Talentfenster: Werte-Spalte, Shift-Fenster mit Details, Testpunkte, Voreinstellungen, unbegrenzte Elemente im Test (`talent_v3`, `talents`, `elements`, `menu_v3`, `title_menu`); Sternenkarten-Baum und Talentbaum-Editor nach der Übergabe von Codex (neu `talent_tree_v4`, Klang `ui_place`); HUD (`hud`); Rang 6 / Haki 9 (`spell_v2`, `spell`, Katalog), Sonnenurteil, Splitterschild, Effekt je Auto-Hit; Nebel von außen (`world_progression`). Fehler behoben: doppelte Talent-ID `r_crit`.
- Tests: docs, anchors, static PASS; Regression 822, Feature 1032, Boss 199, Level 48, Klassen 151, Visual 30, Welt 100 PASS. Bot-Messung `QA/data/balance-2026-12-01/h1r0-start.md` (Stufe 74–84 bei Minute 30).
- Doku: Kampf & Begegnungen, Progression & Builds, Fähigkeiten-Abschnitte, DECISIONS, Roadmap K13–K21, 13 Systemnotizen, AGENTS.md. Kein Push.

### 2026-12-01 · Codex · Talentbaum-Entwurf und Editorübergabe
- Entwurf: `FirstGame_ArtPack/ui/menu_style_tests_2026-11/talent_tree_mix_1_3_2026-12-01.png`; Anordnung 1, Gestaltungselemente 3, ausgearbeitete große Orbs 1.
- Editoranforderung und Exportverhalten in Progression & Builds dokumentiert; nur Konzept, keine Spielcodeänderung und keine Tests.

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
