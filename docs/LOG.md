---
tags: [log]
updated: 2026-12-18
---
# Änderungslog (neueste Einträge oben, je 2–5 Zeilen). Ältere Einträge: [[LOG_2026]]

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

### 2026-12-18 · Claude · K70 Kampf und Anzeige
- Berührungen normaler Gegner zusammen höchstens 30 % des Lebens je 0,5 s (vorher 12,5 %); der Sprung schützt nicht mehr, nur Rolle und Rutschbeginn.
- Schadensmesser (`scripts/damage_meter`): klein im HUD (Taste M), groß im Reiter Status und im Abschlussbild; Schaden, DPS, Heilung; Waffe, Entladungen, Reaktionen und Fusionen je eine Zeile. Die Fusion zeigt ihren Schaden auch im Reiter Fähigkeiten.
- Waldgeschosse Blutrot statt Grün (`style_colors` Rampe 8, `bp_family` 8).
- Dateien: `gameplay`, `atmosphere`, `damage_meter`, `run_spell_stats`, `reactions`, `hud`, `menu_v3`, `pause_tabs`, `spell_ui_v2`, `savegame`, `style_colors`, `bullet_patterns`, `tests/feature_harness.gml`, Doku.

### 2026-12-17 · Claude · Testregel: Gesamtlauf höchstens einmal am Tag
- Nutzer: je Auftrag nur Kompilieren, schnelle Prüfungen und betroffene Suiten, danach pushen; der Gesamtlauf aller Suiten höchstens einmal am Tag.
- Dateien: `AGENTS.md`, [[DECISIONS]], [[HANDOFF]].

### 2026-12-17 · Claude · Bossfolge: jeder Boss nur einmal je Level
- Neun Level, neun verschiedene Endbosse (Behemoth Level 8, Hexen Level 9 statt dreimal Drache); Minute 10 und 20 wechseln je Level, kein Boss doppelt. `court_for_level` entfernt, Folge als `bosses` in `campaign_config`; Level-Suite prüft die Regel, [[Bosskatalog]] mit Tabelle je Level.
- Dateien: `scripts/level_worlds`, `scripts/boss_court`, `scripts/boss_framework_v2` (Kommentar), `tests/level_harness.gml`, `tests/tools/write_boss_catalog.py`, [[Bosskatalog]], [[Bosse]], [[Boss-Design]], [[Level & Welten]], [[DECISIONS]], [[HANDOFF]].

### 2026-12-17 · Claude · Push am Ende jedes Auftrags
- Nutzer: Push am Ende jedes Auftrags, wenn alle gelaufenen Tests bestanden sind; erster Push seit 05.12. (169 Commits auf `entwicklung`).
- Dateien: `AGENTS.md`, `.claude/agents/qa.md`, `.codex/agents/qa.toml`, [[DECISIONS]], [[HANDOFF]].

### 2026-12-17 · Claude · Alle sieben Elemente fallen wieder
- Korrektur des Nutzers zu Teil 2: K57 gilt wieder (eigene etwa 80 %, übrige etwa 20 %, Eliten fremd). Nur die Hauptelemente jedes Levels und die Elemente seiner Bosse müssen reagieren; die Level-Suite prüft nur sie. Neue Hauptelemente bleiben.
- Dateien: `scripts/elements`, `scripts/level_worlds` (Kommentar), `tests/level_harness.gml`, `tests/feature_harness.gml`, [[Progression & Builds]], [[Elemente]], [[Level & Welten]], [[DECISIONS]], [[HANDOFF]].

### 2026-12-17 · Claude · Samurai: drei Schwertkreise statt zehn
- Das Finale der Samurai legt nach dem Rundumschnitt drei Schwertkreise in gut einer Sekunde statt zehn in 5 s; Schaden je Kreis unverändert. Texte im Talentfenster und in der Hitliste angepasst.
- Dateien: `scripts/samurai_heavy`, `scripts/talents`, `scripts/class_weapons`, `tests/feature_harness.gml`, [[Klassen]], [[Progression & Builds]], [[Klassen & Startwaffen]], [[DECISIONS]].

### 2026-12-17 · Claude · Nur Elemente, die miteinander reagieren
- Tempel Licht/Blitz, Burg Nebelgrat Erde/Eis, Akt 3 Level 1 Licht/Feuer; fremde Partikel und Eliten nur noch mit Elementen, die mit allen des Levels reagieren (je so selten wie vorher). Neue Prüfung der Level-Suite für alle neun Level.
- Dateien: `scripts/level_worlds`, `scripts/elements`, `tests/level_harness.gml`, `tests/feature_harness.gml`, [[Progression & Builds]], [[Elemente]], [[Level & Welten]], [[DECISIONS]].

### 2026-12-17 · Claude · Bosse mit 30 % weniger Leben
- `BOSS_HP_FACTOR` 4,2 → 2,94: alle Haupt- und Minibosse haben 30 % weniger Leben (Nutzer, ohne Messung). Wächter der Kartenorte bleiben.
- Dateien: `scripts/boss_combat`, `tests/boss_v2_harness.gml`, [[Bosse]], [[Boss-Design]], [[DECISIONS]].

### 2026-12-17 · Claude · Arbeitsablauf: Agenten, Tests nach Risiko, Tokens
- Vom Nutzer abgenickt: Tests nach Risiko (alle Suiten nur am Ende eines Auftrags), Prüfer einmal je Auftrag, ein Auftrag je Sitzung, Claude und Codex nie gleichzeitig an denselben Dateien, Dauerregeln nur mit OK des Nutzers. Die Regel „nur ein Testlauf gleichzeitig“ ist aufgehoben.
- Dateien: `AGENTS.md`, [[DECISIONS]], [[Bugs & Ideen]], [[HANDOFF]]. Tests: keine (nur Doku).

### 2026-12-17 · Claude · Druckwelle, Hitzeflimmern, Farbumschlag und Farbversatz im 3D-Level
- Die vier Nachbearbeitungen des 2D-Walds wirken wieder: `fx_post_build` rechnet sie je Bild in Bildschirmkoordinaten (Ring flach auf dem Boden), `sh_w3_post` verschiebt und färbt die 3D-Welt, `fx_post_layer` mit dem neuen Shader `sh_fx_layer` die Pixelebene (Figuren, Effekte). Stärken wie im 2D-Wald, Versätze auf ganze Kunstpixel gerundet.
- Dateien: `scripts/render_fx`, `scripts/world3d`, `objects/ObjectController/Draw_73`, `shaders/sh_w3_post`, `shaders/sh_fx_layer`, `FirstGame.yyp`, `tests/feature_harness.gml`, `tests/visual_harness.gml`, `tests/tools/vfx/effect_exceptions.json`, [[Rendering & Pixelraster]], [[Welt 3D]], [[Technische Architektur]], [[DECISIONS]], [[Bugs & Ideen]].
- Tests: docs, effects, anchors, static, regression 628 PASS; visual 43 PASS (vor der Rundung des Farbversatzes); feature, boss, level, world NOT RUN (abgebrochen auf Wunsch des Nutzers). Prüfer `qa` ohne Befund, `visual-qa` ein Befund (Farbversatz weichte die Welt auf, behoben).

### 2026-12-17 · Claude · Offene Punkte, Teil 4: wackelnde Prüfungen, erledigte Einträge
- Kartenprüfungen der Suite `feature` (08., 10., 13.12.): `run_progress_place` prüfte Abstände an der ungerundeten Stelle und speicherte die gerundete, der Test prüfte die Ruine 6 px höher; jetzt prüfen Spiel und Test dieselbe Stelle. Rutsch-Prüfung (11.12.): Ein Rutsch, den ein Hindernis im ersten Schritt beendet, zählt seine Schutzbilder jetzt mit. Ob die Prüfungen nicht mehr wackeln, zeigen erst weitere Läufe; findet ein Ort in 500 Versuchen keine Stelle, fehlt er weiterhin (dann schlägt „twelve places“ zu Recht fehl).
- Aus [[Bugs & Ideen]] entfernt: die drei wackelnden Prüfungen, der Fall `load` der Welt-Suite (gibt es nicht mehr) und die Zeile „Klasse | Leben“ der Pause über den Statuszeilen (das Pausenmenü zeichnet sie nicht mehr).
- Dateien: `scripts/run_progress`, `tests/feature_harness.gml`, [[Weltkarte & Laufziele]], [[Bugs & Ideen]].
- Tests (saubere Kopie ohne Codex' offene Änderungen): docs, effects, anchors PASS; regression 628, feature 1532, world 175 PASS (world mit dem bekannten Absturzcode 0xC0000005 beim Beenden nach vollständigem Ergebnis).

### 2026-12-17 · Claude · Offene Punkte, Teil 3: alter Klassenname
- „Schwertmeister“ heißt in der Doku, wo sie den heutigen Stand beschreibt, „Held“ (Tabellen der Hits, Entladungen und Talente in [[Progression & Builds]], Systemnotizen, Code-Kommentare); Leitbild und [[Klassen]] nennen die Figur `hero` statt `swordsman`. Datierte Geschichte (25.11.–03.12.) und Messungen von damals behalten den alten Namen.
- Dateien: [[Leitbild]], [[Klassen]], [[Progression & Builds]], [[Fähigkeiten, VFX & Audio]], [[Boss-Testmodus]], [[Charaktergrafik]], [[Klassen & Startwaffen]], [[Spieler & Bewegung]], [[Talente]], [[Bugs & Ideen]]; Kommentare in `scripts/master_combat`, `scripts/talents`, `objects/ObjectPlayer/Create_0.gml`.
- Tests: Kompilieren PASS; docs und anchors PASS.

### 2026-12-17 · Claude · Offene Punkte, Teil 2: Aufräumen
- Nach dem Auftrag vom 12.12. (nur Totes): 11 tote Funktionen (u. a. `fx_post_world`, `atmos_haze_draw`, `w3_flat`, `weapon_element_vfx`), die Shader `sh_fx_bright` und `sh_fx_composite` und die 75 alten Sprites `spr_fg_swordsman_*` entfernt; `fx_step` leert die Hitzeliste, die seit dem 3D-Wald niemand mehr leerte. Es bleiben fünf tote Funktionen, deren letzten Aufruf erst Codex' offene K68-Arbeit entfernt (Prüfer `qa`: `vfx_pillar_draw` ist im versionierten `spell_v2` noch aufgerufen), und `bc_closing_waves` (Baustein aus [[Boss-Design]] A3).
- Dateien: 12 Skripte, `ObjectController` Draw End, `ObjectMonster` Draw (Kommentar), `FirstGame.yyp`, `tests/tools/characters/import_character_models.py`, `tests/tools/assets/ide_folders.py`, `tests/tools/vfx/effect_exceptions.json`, Doku (Systemnotizen, [[Technische Architektur]], [[Bugs & Ideen]]).
- Tests (saubere Kopie ohne Codex' offene Änderungen): Kompilieren PASS; Suiten docs, effects, anchors und static PASS.

### 2026-12-17 · Claude · Offene Punkte, Teil 1: Werkzeuge
- Nutzer: „erledige alles was noch offen ist“. `tests/tools/qa.py` schreibt mit umgeleiteter Ausgabe UTF-8 (brach vorher an Zeichen außerhalb von cp1252 ab); `QA/tools/analyze_career.py` liest die Art jeder Fähigkeit aus dem Live-Katalog (Formen und eigene Fähigkeiten 400–799 zählten als „sonstige“, Abschnitt 10 als passiv).
- Dateien: `tests/tools/qa.py`, `QA/tools/analyze_career.py`, Doku ([[Tests & QA]], [[Bugs & Ideen]]).
- Tests: docs PASS; `analyze_career.py` an einem vorhandenen Spielstand-Lauf, `qa.py --plan` umgeleitet in eine Datei, beides ohne Fehler.

### 2026-12-17 · Claude · Testraum mit Liste aller 120 Fähigkeiten
- Nutzer: Liste aller 120 Fähigkeiten im Testraum mit Nummer, Symbol und Name; Klick auf Platz 1, Ziehen auf Platz 1–3, Rang 1–9, A/B, „Plätze leeren“. Steht links, solange das Spiel läuft (Taste L), und ersetzt die Spalte „Fähigkeiten“ im Testmenü ([[Boss-Testmodus]] „Testraum“).
- Dateien: `scripts/test_room` (`troom_book`, `troom_list_*`), `scripts/hud` (zeichnen, Klicks), `tests/feature_harness.gml` (17 Prüfungen zur Liste), `tests/tools/vault_check.py` (Bildnummern), Doku.
- Tests: in einer sauberen Kopie ohne Codex' offene Änderungen Kompilieren PASS; Stufe 2 (Plan des Runners: docs, effects, anchors, regression 628, feature 1532 mit 17 neuen Prüfungen zur Liste) PASS, im ersten Lauf und nach den Bildkorrekturen; Prüfer `qa` ohne Fehler; `visual-qa` an zwei Aufnahmen (Punkte der Kopfzeile zu hoch, Ziele beim Ziehen zu schwach), beides behoben.

### 2026-12-16 · Claude · Fähigkeiten gemessen angeglichen (Teil 2 des Balancing-Auftrags)
- Nutzer: alle Zauber mit Bots messen, gleich stark, Nutzen kostet Schaden, kurze Abklingzeiten. Mit der Messszene (Teil 1) fünf Runden der 80 aktiven, drei der 40 passiven; Faktoren in `tests/tools/spell_balance.json` (`dmg`, `r9` → `hi_k`, `pv` → `pv_k`), `CD_SECONDS` im Katalog-Bauer.
- Ergebnis: Rang 1: 58 von 80 aktiven zwischen 0,8 und 1,25 des Bezugs (vorher 20), Rang 9: 59 im Band oder gesättigt (vorher 12); Passive 24 von 60 im Band ihrer Form (vorher 14); die stärksten blieben gleich stark. Zehn Fähigkeiten bleiben trotz ×6 unter der Hälfte (Mechanik, [[Bugs & Ideen]]). Gegenprobe mit Spielstand-Bots, je 8 Läufe in Level 1, alt gegen neu: normale Bots sterben in beiden Ständen am Beschuss (Minute 1–9); unverwundbare kommen mit den neuen Werten weiter (Minute 30 Stufe 36–49 statt 34–44, 3 statt 2 Siege, 4–6 statt 2–4 Bosse), der größte Anteil einer einzelnen Fähigkeit am Schaden sinkt von 36–46 % auf 17–24 %.
- Dateien: `tests/tools/build_spell_v2_catalog.py`, `tests/tools/spell_balance.json`, `scripts/spell_v2`, `scripts/forms`, `scripts/passives_v3`, `scripts/spell_v2_catalog`, `FirstGame_ArtPack/vfx/spell_v2/catalog.json`, `tests/feature_harness.gml` (Bosstest mit `hi_k`, `ft_own_pin` auch für `pv_k`, `ft_pv_k_check`), Doku.
- Tests: in einer sauberen Kopie ohne Codex' offene Änderungen Kompilieren PASS; Stufe 2 (Plan des Runners) erst docs FAIL (Kunstpfad in den neuen Werkzeugen, jetzt über `art_paths`) und feature FAIL (Bosstest ohne `hi_k`, acht Regelprüfungen der Passiven mit `pv_k`), danach docs, effects, anchors, regression 628, feature 1518 PASS; zusätzlich boss 423 PASS; Prüfer `qa` ohne Fehler. Messung: fünf Runden der aktiven, drei der passiven; Gegenprobe 2×24 normale und 2×8 unverwundbare Spielstand-Läufe.
