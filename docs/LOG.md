---
tags: [log]
updated: 2026-12-19
---
# Änderungslog (neueste Einträge oben, je 2–5 Zeilen). Ältere Einträge: [[LOG_2026]]

### 2026-12-19 · Claude · K77 Schritte am Boden und feinere Arkanistin
- Nur klassische Samurai und neue Arkanistin mit Fuchs: Geh- und Laufbilder folgen dem zurückgelegten Weg, stehen am Körper statt an den Füßen, Gangart nach Tempo (`scripts/step_sync` erzeugt von `tests/tools/characters/step_sync.py`, `player_looks`, `ObjectPlayer` Step, `alt_flail`, `arcanist_fox`, `player_artpack`). → [[Charaktergrafik]]
- Arkanistin A und Fuchs fein aus ihren Quellbildern wie die Optiken C (`import_alternates.py --actors arcanist,fox`, `alternate_delivery.py`, 200 Sprites, Texturgruppe mit Mipmaps). `record_scene.py --classic`, Feature-Test.
- [[Visuelles Leitbild & Animation]] 2a/4.4/4.5/5.2, [[Klassen]], [[DECISIONS]], [[Roadmap & Vertical Slice]] K77, [[Spieler & Bewegung]], [[Tests & QA]], [[Bugs & Ideen]], [[HANDOFF]].

### 2026-12-19 · Codex · Sternengärtnerin mit Fuchs in 3D
- Eine bewegliche Studie des K65-Skins A mit drehbarer Vorschau, Fußansicht, Film und GLB unter `characters/sternengaertnerin_3d_2026-12`. → [[Charaktergrafik]]
- `tests/tools/characters/heldenprobe/`, `art_paths.py`, [[Visuelles Leitbild & Animation]], [[DECISIONS]], [[HANDOFF]].

### 2026-12-19 · Claude · K76 Paket 6: Neu würfeln
- Im Stufenaufstieg neue Karten nach denselben Regeln, 3 Mal je Lauf; Taste R (dort frei), Y am Pad oder Knopf unten rechts mit Restzahl; nicht bei der Truhe und nicht in der Wahl eines Wahlrangs (`spell_choices_v2`, `spell_ui_v2`, `pad_input`, `reset_round`, `ObjectController` Step, `feature_harness`). → [[Progression & Level-up]]
- Nach der Sichtprüfung: der Trefferbogen am Bildrand ist schmaler (`hud_cues`). Abschluss K76: Prüfer `qa` und `visual-qa`, Leistungsmessung Horde.

### 2026-12-19 · Claude · K76 Paket 5: Schadenszahlen und Gegnerleisten
- Schadenszahlen im GUI in einer eigenen Zahlenschrift des Baukastens mit Umriss (`UKF_NUM`), Waffe weiß, Zauber in ihrer Elementfarbe, Krits bernstein und größer, kurzes Anschwellen; Einstellung „Schadenszahlen: Alle / Zusammengefasst / Aus“ (Standard Zusammengefasst). Gegnerleisten schmal, dunkel gerahmt, rot (Elite violett) mit goldener Spur des eben verlorenen Lebens.
- `combat_feedback`, `ui_kit`, `game_feel`, `settings_list`, `gameplay` (`enemy_draw`), `spell`, `hud`, `ObjectMonster` Create, `feature_harness`. → [[Licht, Wetter & Effekte]], [[Gegner & Spawns]], [[Spielgefühl]]

### 2026-12-19 · Claude · K76 Paket 4: Lesbarkeit
- Eine Kennzeichnung für Benutzbares (Lichtring, nah Name und Aktion auf dunkler Plakette): Truhe, Arena, Wellenkreis, Fundort, Elementkugel, Ausrüstung, Weg nach unten. Pfeile am Bildrand nur für den offenen Weg nach unten und das Bosstor (Pfeil an der Figur entfernt). Roter Bogen am Rand zur Richtung eines Treffers, unter 30 % Leben roter pulsierender Rand mit Herzschlag.
- `scripts/hud_cues` neu; `hud`, `map_events`, `world_progression`, `map_markers`, `elements`, `gameplay`, `boss_combat`, `foe_heavy`, `ObjectController` Step und Draw_73, `feature_harness`, `effect_exceptions.json`. → [[Spielgefühl]]

### 2026-12-19 · Claude · K76 Paket 3 entfällt
- Nutzer: keine Kamera-Vorausschau, die Kamera bleibt fest auf der Figur; das Wackeln aus Paket 2 bleibt. Soll, DECISIONS, Roadmap und HANDOFF angepasst, kein Code (`docs/Design/Kampf & Begegnungen.md`, `docs/DECISIONS.md`, `docs/Design/Roadmap & Vertical Slice.md`).

### 2026-12-19 · Claude · K76 Paket 2: Treffergefühl
- Trefferpause für alle Klassen, für Krits und schwere Zaubertreffer länger, Zucken in Schlagrichtung ohne Rückstoß; Kurzstopp bis 60 ms bei Elite, Boss und schwerem Treffer am Spieler; ein Bildschirmwackeln mit Obergrenze und Einstellung; besiegte Gegner kippen weg; Töne für Krit, Kill und Elite, steigende Tonhöhe beim Aufsammeln (`game_feel` neu, `combat_feedback`, `audio_manager`, `gameplay`, `spell`, `boss_combat`, `world3d`, Steps der Weltobjekte).
- Eine Einstellungsliste für Titel, Pause und Optionen (`settings_list` neu, `gameplay`, `menu_v3`, `title_menu`). Tests in `feature_harness`, `visual_harness`; `world_harness` hebt den Kurzstopp nach einem Bosstod im Test auf. → [[Spielgefühl]], [[Speichern & Einstellungen]]

### 2026-12-19 · Claude · K76 Paket 1: Ausweichen reagiert sofort
- Eingabepuffer 0,15 s für Rolle und Sprung, die Rolle bricht Lande- und Slide-Erholung ab, Bogen der Bereitschaft unter dem Helden mit Aufleuchten und leisem Ton (`gameplay_polish` `movement_step`, `move_ready_draw`; `hud`, `gameplay`).
- Fünf neue Aufnahmen für K76 (`roll_ready`, `k_crit`, `k_kill`, `k_elite`, `heartbeat`; `Audio/Sources/recorded_picks.py`, `sounds/sfx_rec_*`). Prüfungen in `tests/feature_harness.gml`. Build-Zeitlimit von `QA/tools/run_qa_regression.py` wie bei den anderen Runnern (900 s statt 180 s). → [[Spieler & Bewegung]], [[Audio]], [[Tests & QA]]

### 2026-12-19 · Codex · Einbau der Fähigkeiten abgeschlossen und an Claude übergeben
- 95 Sprites für sechs Reaktionen samt Fusionen, Symbole, Samurai und Wegpfeil in `FirstGame.yyp`. Zeichenwege in `reactions`, `menu_v3`, `spell_ui_v2`, `hud`, `map_markers`, `player_looks`, `samurai_heavy` und `talent_v3`. Quellen und Import im ArtPack, `tests/tools/art` und `tests/tools/vfx`.
- Aufnahmen in `scene_harness`, `record_scene.py` und `run_native_harness.py`. → [[Zauber & Passiva]], [[Tests & QA]], [[HANDOFF]]

### 2026-12-19 · Codex · K68 Feuerball aus der Rückmeldung vom 15.12. abgeschlossen
- Durchschlag der Gegnerreihe ab Rang 1. Gemeinsamer Kontaktradius für Flug und Zielsuche behebt den Fehler beim Spielende. `feature` und `review` PASS.
- Dateien `cast_spell`, `combat_feedback`, `spell`, `spell_v2`, `spell_variants`, Katalog und Generator, `tests/feature_harness.gml`, [[Formen & Elemente]], [[Zauber & Passiva]], [[Tests & QA]].

### 2026-12-19 · Claude · K76 Spielgefühl geplant
- Plan vom Nutzer abgenickt: Ausweichen mit Puffer und Vorrang, Treffergefühl, Kamera mit Vorausschau, einheitliche Kennzeichnung, Schadenszahlen und Gegnerleisten neu, Neu würfeln; Tasten bleiben. Umsetzung in einer neuen Sitzung nach Codex' Commit.
- Dateien [[Kampf & Begegnungen]], [[Progression & Builds]], [[Roadmap & Vertical Slice]], [[DECISIONS]], [[Bugs & Ideen]], `docs/HANDOFF.md`.

### 2026-12-19 · Claude · K73 Nachtrag · Weg nach unten auffindbar
- Der offene Bogen zur nächsten Etage war im Spiel nicht zu finden (sah aus wie Kulisse, kein Hinweis). Jetzt: violettes Licht im Bogen, Pfeil am Bildrand mit „ABSTIEG“, Schrift „WEG NACH UNTEN“ auf dunkler Plakette, Ring beim Hineinstellen; Meldung nennt den Pfeil.
- Dateien `scripts/map_events`, [[Karten & Etagen]], [[Bugs & Ideen]] (Vorschläge zum Spielgefühl).

### 2026-12-18 · Claude · Absturz beim Zeichnen des Samurai behoben
- Codex' offener Einbau der Kombo-Posen las in `player_body_draw` die Step-Lokalen `visual_action` und `visual_moving` („not set before reading it“). `Step_0` legt Aktion und Eingabe jetzt als `visual_action_now` / `input_moving` ab (vorbelegt in `player_artpack`); Codex' Zeilen in `player_looks` lesen diese (dort noch nicht committet).
- Dateien `objects/ObjectPlayer/Step_0.gml`, `scripts/player_artpack`, `scripts/player_looks` (Codex' offene Zeilen), [[Charaktergrafik]].

### 2026-12-18 · Claude · K75 Nachtrag · Einbruch der Bildrate ab dem ersten Kampf behoben
- `uk_fill` (Füllung von Erfahrungs- und Bossleiste) schaltete die Mipmaps je Zeichnung aus und ein; der Runner entpackte dadurch zweimal je Bild die Texturseite `UI` (Horde: 630 ms je Bild, 1,6 FPS). Füllstreifen `spr_uk_fill` jetzt in `Default` ohne Mipmaps, kein Umschalten mehr: 32 ms je Bild, 33 statt 2405 `Texture flushed`.
- Dateien `scripts/ui_kit`, `sprites/spr_uk_fill`, `tests/tools/ui/ui_kit_sprites.py`, [[Rendering & Pixelraster]], [[UI, HUD & Menüs]].

### 2026-12-18 · Claude · K75 Aufräumen · Abschluss der Oberfläche
- Ungenutzte alte Fläche `talent_frame_panel` entfernt; Reste in Codex-Dateien (`spell_ui_panel`, `spell_ui_layout`, `spell_variant_detail_draw`) warten auf dessen Commit. Befunde von visual-qa, die älter sind, in [[Bugs & Ideen]] K75.
- Regressionstest klickt die erste Karte des neuen Stufenaufstiegs (`spell_choice_rect`) statt der alten Lage.
- Dateien `scripts/talents`, `QA/tools/qa_regression_harness.gml`, [[Bugs & Ideen]], [[Roadmap & Vertical Slice]], `docs/HANDOFF.md`.

### 2026-12-18 · Claude · K75 Paket 5 · Weltkarte, Testmodus, Review-Center nach Konzept C
- Weltkarte über dem weichgezeichneten Spiel mit dunkler Kartenfläche und dunklem Nebel; Testmodus und Review-Center vor dem Szenenbild des Titels; Testraum-Menü, Schadensbox und Fähigkeitenliste in den Flächen von C. `mv3_panel` statt `spell_ui_panel`.
- Dateien `world_map`, `boss_test_mode`, `test_room`, `review_center`, [[Weltkarte & Laufziele]], [[Boss-Testmodus]], [[Review-Center]], [[UI, HUD & Menüs]], [[Tests & QA]], [[Roadmap & Vertical Slice]].

### 2026-12-18 · Claude · K75 Paket 4 · Pause und Laufende nach Konzept C
- Pause mit fünf Reitern, Laufende, Kugelwahl, Ziehmenü und Talente im Titel nach Konzept C; dahinter das Spiel weichgezeichnet (`uk_backdrop_wanted` erweitert). Bausteine `mv3_*` zeichnen dunkle Flächen, neu `mv3_panel`; die alte Schriftleiter `ui_type` nimmt im GUI die Schnitte des Baukastens.
- Zahlen der Menüs mit Dezimalkomma, Schadensbalken dunkler, Ziehmenü über der Elementkugel. Aufnahmen `pause-*`, `edrag`, `echoice`, `runend`, `map`, Titel `talents`, `testmode`, `review` in `uik75`.
- Dateien `menu_v3`, `pause_tabs`, `ui_type`, `ui_kit`, `gameplay` (`round_menu_draw`), `element_choice`, `element_drag`, `equipment_ui`, `savegame`, `talent_v3`, `talent_tree_v4`, `damage_meter`, `spell_ui_v2`, `title_menu`, `ui_k75_harness.gml`, [[UI, HUD & Menüs]], [[Technische Architektur]], [[Elemente]], [[Spielstände & Titelmenü]], [[Tests & QA]], [[Roadmap & Vertical Slice]], [[DECISIONS]].

### 2026-12-18 · Claude · K75 Paket 3 · Titel nach Konzept C
- Titelmenü, Spielstände, Klassen- und Levelwahl, Einstellungen, Bestätigung, Abspann und Startbild nach Konzept C neu gezeichnet: Szenenbild `spr_uk_title` mit langsamer Fahrt, Menü links mit Bernsteinmarke, Karten und Tastenhinweise aus dem Baukasten, Maus über `uk_in`.
- Baukasten: `uk_hints_w`, `uk_num` (Dezimalkomma), `uk_elem_col` (Farbe je Element, ersetzt `spell_choice_col`/`spell_choice_num`). Bilder der Oberfläche über `PICTURES` in `ui_kit_sprites.py`.
- Dateien `title_menu`, `ui_kit`, `spell_ui_v2`, `ui_k75_harness.gml`, `tests/tools/ui/ui_kit_sprites.py`, `ui_kit_assets.py`, `sprites/spr_uk_title`, `FirstGame.yyp`, [[Spielstände & Titelmenü]], [[UI, HUD & Menüs]], [[Assets & Pipeline]], [[Tests & QA]], [[Roadmap & Vertical Slice]], [[DECISIONS]].

### 2026-12-18 · Claude · K75 Paket 2 · Stufenaufstieg nach Konzept C
- Stufenaufstieg, Truhe, Wahlrang und Fusion als Karten nach Konzept C: Symbol im Elementrahmen, neun Rangstufen, Text in passender Größe, Werte alt → neu, Wahl-Knopf, Leiste „Dein Build“. Wahl per Zahl, Pfeilen, Maus und Pad.
- Dahinter das Spielbild weichgezeichnet und abgedunkelt (`uk_backdrop_*` in `render_present`), Symbole mit runder Maske (`uk_mask_*`). Schriften und Teile der Oberfläche laden beim Laufstart vor (erster Stufenaufstieg hakte sonst rund 300 ms).
- Dateien `spell_ui_v2`, `ui_kit`, `render_pipeline`, `form_choices`, `ObjectController` Step und Draw GUI, `feature_harness.gml`, [[Spielablauf & Zustände]], `ui_k75_harness.gml`, [[UI, HUD & Menüs]], [[Technische Architektur]], [[Tests & QA]], [[Roadmap & Vertical Slice]], [[Bugs & Ideen]], [[DECISIONS]], [[HANDOFF]].

### 2026-12-18 · Claude · K75 Paket 1 · Baukasten und HUD nach Konzept B
- Wahl des Nutzers: HUD nach Konzept B, alle Menüs nach C. Baukasten der Oberfläche: Formen-Shader `sh_ui_shape`, neun SDF-Schriften unter OFL, 13 Teile `spr_uk_*` aus HTML gerendert, Bausteine für Text, Karten, Chips, Tasten, Balken.
- HUD neu gebaut: Lebens- und Elementkugel, Steinplatte mit Fähigkeiten und Erfahrung, Bossleiste, Zeit, Minimap im Steinrahmen, Meldungen, Schadensmesser, Leben, Combo, Talenthinweis. Igor mit `/pf=` in allen Runnern, Aufnahme-Suite `uik75`.
- Dateien `ui_kit`, `hud`, `gameplay_polish`, `map_markers`, `map_events`, `equipment`, `dragon_ultimate`, `world_progression`, `damage_meter`, `run_lives`, `combo_charges`, `talents`, `element_drag`, `boss_combat`, `sh_ui_shape`, `spr_uk_*`, `datafiles/fonts`, `tests/tools/ui/`, Runner, `effect_exceptions.json`, `feature_harness.gml`, `ui_k75_harness.gml`, [[UI, HUD & Menüs]], [[Visuelles Leitbild & Animation]], [[Technische Architektur]], [[Assets & Pipeline]], [[Tests & QA]], [[Karten & Etagen]], [[Effekt-Bestand]], [[Roadmap & Vertical Slice]], [[Bugs & Ideen]], [[DECISIONS]], [[HANDOFF]].

### 2026-12-18 · Codex · Gestaltung 6/6 · Übergabe
- Acht Samurai-Folgen, 37 Effektdateien und Wegweiser geliefert. Fünf Waldböden und beide betroffenen Atlanten erneuert. Gegner auf Nutzerwunsch zurückgestellt.
- Kompilierung, docs und effects im Nachlauf, anchors, static, regression 628, feature 1.581 und visual 43 PASS. Lasttest FAIL. Fehlender Hintergrund in Teilen der Aufnahme → [[Bugs & Ideen]].
- Dateien `characters/samurai_combos_2026-12`, `ui/marker/wegweiser_24.png`, `world3d`, `build_combo_art.py`, `build_forest_floors.py`, `art_paths.py`, `effect_exceptions.json`, [[Charaktergrafik]], [[Welt 3D]], [[Effekt-Bestand]], [[Bugs & Ideen]], [[HANDOFF]].

### 2026-12-18 · Codex · Gestaltung 5/6 · Ränge
- Wahlränge 3/6/9 und Fusionsränge 1–9 über das Material beider Partner, ohne weitere Körper oder Treffer.
- Schlussaufnahme 120/120, mit Symbolen und Shader 242 Prüfungen PASS. Kontrast und Schilde nachgezogen, Fusionsatlas in den Zauberordner eingeordnet und animierte Vorschau der sechs Reaktionen.
- Dateien `form_skill3d.gml`, `sh_skill3d`, `scene_harness.gml`, `icon_fusion.yy`, `ide_folders.py`, `build_k72.py`, `reaktionen/k72_vorschau.gif`, [[Techniken & Farben]], [[Zauber & Passiva]], [[Tests & QA]], [[Effekt-Bestand]], [[DECISIONS]], [[HANDOFF]].

### 2026-12-18 · Codex · Gestaltung 4/6 · Eigene Symbole
- 120 individuelle Motive und 21 Tafeln mit je 90 Fusionen, auf Bildgleichheit und Seitenindex geprüft.
- Dateien `icon_form_*`, `icon_fusion`, `FirstGame.yyp`, `spell.gml`, `build_skill_icons.py`, `build_form_icons.py`, `effect_exceptions.json`, [[Zauber & Passiva]], [[Progression & Builds]], [[HANDOFF]].

### 2026-12-18 · Codex · Gestaltung 3/6 · Kartensymbole
- 21 Reaktionen, elf Wirkungen, Fusion, Combo-Hit, zweiter Seelenbrand und kleiner Blitz. Format PASS.
- Dateien `ui/symbole_reaktionen/`, `build_rx_symbols.py`, `art_paths.py`, [[Bugs & Ideen]], [[HANDOFF]].

### 2026-12-18 · Codex · Gestaltung 2/6 · Reaktionen
- Sechs dreilagige Reaktionen und Fusionsanläufe mit Treffermoment in Spalte 3. Format PASS.
- Dateien `tests/tools/art/build_k72.py`, `vfx/stil_2026-12/reaktionen`, `effect_exceptions.json`, [[Effekt-Bestand]], [[Bugs & Ideen]], [[HANDOFF]].

### 2026-12-18 · Codex · Gestaltung 1/6 · K68
- 38 Fassungen überarbeitet, gemeinsame Bodenflächen, offene Schilde und weich auslaufende Schatten. Spielwerte bleiben unberührt.
- Dateien `form_*`, `forms`, `wesen`, `passives_v3`, `ObjectPlayer`, `combat_feedback`, `spell_v2`, `spell_variants`, `technique_fx`, `sh_skill3d`, `scene_harness.gml`, `record_scene.py`, Design- und Systemnotizen, [[HANDOFF]].

### 2026-12-18 · Claude · K75 Oberfläche neu: Konzeptbilder
- Neun Konzeptbilder (1920 × 1080) auf echten Spielszenen, je Kampf mit Boss, Hauptmenü und Stufenaufstieg: A dunkles Pixel-Metall (auf dem Raster der Welt), B Dark Fantasy (Stein, Bronze, Goldlinien; Lebens- und Elementkugel als Paar), C modern und schlicht (Lebensbalken, Erfahrung am Bildrand). Auswahlseite `auswahl.html`; wartet auf die Wahl des Nutzers.
- Werkzeug `tests/tools/ui/k75_concepts/build.py` (Seiten `a.html`, `b.html`, `c.html`, Inhalte `data.js`; rendert mit Chrome ohne Fenster; die freien Schriften liegen nur im Arbeitsordner).
- Dateien: `FirstGame_ArtPack/ui/konzepte_k75_2026-12-18/`, `tests/tools/ui/k75_concepts/`, `tests/tools/assets/art_paths.py`, Roadmap K75, [[Assets & Pipeline]], [[Bugs & Ideen]], [[HANDOFF]].

### 2026-12-18 · Claude · Auftrag an Codex weitergegeben
- Auftrag des Nutzers „Offene Gestaltung Fähigkeiten, Reaktionen, Symbole“ (sechs Pakete) als `FirstGame_ArtPack/AUFTRAG_CODEX_OFFENE_GESTALTUNG_2026-12-18.md` abgelegt, Verweis in [[HANDOFF]]; neu darin: eigenes Symbol je Fähigkeit und je Fusion ([[DECISIONS]]).

### 2026-12-18 · Claude · K75 Oberfläche neu: Plan beantwortet
- Nutzer: „komplett neue UI“ wie ein gutes modernes Spiel (Path of Exile 2 als Maßstab). Antworten: Oberfläche darf ohne Pixelraster sein, Claude gestaltet, Umfang alle Bildschirme außer Schadenszahlen und Fähigkeitssymbolen. Beginnt in neuer Sitzung mit drei Versionen als Konzeptbildern.
- Dateien: `AGENTS.md` (Projektbeschreibung, Ausnahme Oberfläche), Roadmap K75, [[Visuelles Leitbild & Animation]], [[DECISIONS]], [[HANDOFF]].

### 2026-12-18 · Claude · K74 Musik und Fortsetzen
- Alle Musik neu: acht Stücke von Kevin MacLeod unter CC BY 4.0 (Titel, je Welt eines, zwei Bossthemen im Wechsel, Endboss), gebaut mit `Audio/Sources/build_music.py`, Namensnennung im Titel unter „Musik und Lizenzen“. Die Waldmusik von Codex und die Musik vom November samt Werkzeugen sind entfernt.
- Gespeicherter Lauf je Spielstand (`scripts/run_resume`): Titel und Alt+F4 halten den Lauf fest, „Spiel fortsetzen“ steht über „Neues Spiel“, das vor dem Verwerfen nachfragt; Tod, Sieg und Neustart löschen ihn.
- Dateien: `run_resume`, `savegame`, `gameplay`, `title_menu`, `audio_manager`, `level_worlds`, `boss_combat`, `world_progression`, `ObjectController` (Create, Step, Game End), `sounds/mus_fg_*`, `tests/level_harness.gml`, die Teststarts in `world`, `feature`, `scene`, `visual`, `ui_shot` und `boss_v2` (verwerfen vorher einen gespeicherten Lauf), `ide_folders.py`, Doku ([[Audio]], [[Spielstände & Titelmenü]]).

### 2026-12-18 · Claude · K73 Karten, Etagen und Ereignisse
- Im echten Spiel setzt jeder Lauf seine Karte aus dem Bausatz der Welt zusammen (`scripts/w3_gen`): 3 × 3 Zonen mit Wänden, Öffnungen, Wegen und Lichtungen, oben der Bossplatz des Grundrisses; Raum `RoomWorld3D` 6912.
- Ereignisse (`scripts/map_events`): Arena mit Miniboss ohne Horde, Wellenkreis, Weg nach unten zur nächsten Etage (+20 % je Etage); Kugeln zur Wahl, Ausrüstung selten aus Arenen; Ziele, Karte und Minimap kennen sie.
- Dateien: `w3_gen`, `map_events`, `world3d`, `world_map`, `map_markers`, `gameplay_polish`, `run_progress`, `survivor_balance`, `elements`, `reset_round`, `world_progression`, `ObjectController` Draw GUI, `RoomWorld3D`, `tests/world_harness.gml`, `tests/feature_harness.gml` (Minimap-Prüfung auf die Landfläche), Doku ([[Karten & Etagen]], [[Elemente]], [[UI, HUD & Menüs]]).

### 2026-12-18 · Claude · K72 Reaktionen, Fusionen, Wahlränge
- Alle 21 Elementpaare reagieren; neu nach dem Entwurf vom 11.12.: Sandhose, Lichtschwingen, Spuk, Bergkristall, Erdgrab, Finsternis (`reactions`), einfach animiert, Auftrag an Codex für die Überarbeitung.
- Wahlränge 3, 6, 9 je Form (zwei Veränderungen, gelten für alle Fähigkeiten der Form; die 20 eigenen bleiben) und je Fusion; Fusionen steigen von Rang 1 bis 9 (`form_choices`). Testraum: Knopf Fusion, A/B auch für Fusionen.
- Dateien: `reactions`, `form_choices`, `abilities_v3`, `spell_variants`, `spell_v2`, `spell`, `forms`, `spell_choices_v2`, `spell_ui_v2`, `test_room`, `ObjectController` Step, Tests, Doku.

### 2026-12-18 · Claude · K71 Elemente und Ausrüstung
- Partikel fallen in allen sieben Elementen gleich oft und geben nur Erfahrung und Konto; Elementarbehältnisse füllen sich nur noch über Kugeln (Aufladungen `orb_n`). Jeder Boss lässt eine Kugel mit zufälligem Element fallen; Ereignisse bieten eine aus drei (`scripts/element_choice`, Aufruf mit K73).
- Ausrüstung: Endboss sicher, Bosse in Minute 10 und 20 zu 25 %, Gegner und Eliten nie; nur noch Eigenschaften, die den Build verändern (Abklingzeit, Elementschaden, Reaktionen, Fläche, Dauer, +1 Geschoss einer Form, Abschluss, Heilung). Alte Stücke fallen beim Laden weg.
- Dateien: `elements`, `element_choice`, `equipment`, `spell`, `spell_variants`, `spell_v2`, `forms`, `run_spell_stats`, `talents`, `gameplay_polish`, `hud`, `survivor_balance`, `test_room` (Ausrüstung ab leert auch die Werte), `ObjectController`/`ObjectMonster` Step, Tests, Doku.
