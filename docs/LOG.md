---
tags: [log]
updated: 2026-12-18
---
# Änderungslog (neueste Einträge oben, je 2–5 Zeilen). Ältere Einträge: [[LOG_2026]]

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

### 2026-12-16 · Claude · Messszene der Fähigkeiten (Teil 1 des Balancing-Auftrags)
- Jede Fähigkeit allein in einer festen Bot-Szene messen: Wald, echter Spawner, ein dauerhafter Elitegegner, Rang 1 und 9; Schaden an Horde und Elite, Kontrolle, Heilung; Faktoren je Fähigkeit nach `tests/tools/spell_balance.json` ([[Tests & QA]] „Messung der Fähigkeiten“).
- Dateien: `QA/tools/native_mc_harness.gml` (`qa_bench_*`), `QA/tools/qa_telemetry.gml` (`elite_damage`), `QA/tools/run_spell_bench.py`, `QA/tools/analyze_spell_bench.py`, Doku.
- Tests: zusammen mit Teil 2 in einer sauberen Kopie ohne Codex' offene Änderungen (nächster Eintrag).

### 2026-12-16 · Claude · Balancing der Fähigkeiten nach dem Spieltest
- Nutzer: kürzere Abklingzeiten, auf Rang 9 etwa ein halbes Bild, weiter rollende Kette, Welle und Fächer, einmalige Treffer stärker, Gegner unverändert. `TUNE` im Katalog-Bauer: Abklingzeiten meist halbiert (Sonnenurteil 16 → 7 s), einmalige Treffer ×1,5, Flächen auf Rang 9 270–320 px, Fächer 480 px, Kette mit mehr und längeren Sprüngen, Welle bis 648 px. Bosse nehmen je Sekunde so viel wie vorher (`boss`, `spell_boss_factor`).
- Dateien: `tests/tools/build_spell_v2_catalog.py`, `scripts/spell_v2_catalog`, `FirstGame_ArtPack/vfx/spell_v2/catalog.json`, `scripts/spell_v2` (`spell_boss_factor`), `tests/feature_harness.gml` (Bosstest; die Regelprüfungen der Formen rechnen mit Reichweite, Radius und Sprüngen von Rang 1 wie vor dem Balancing, `ft_own_pin`); Doku [[Progression & Builds]], [[Zauber & Passiva]], [[Tests & QA]].
- Tests: in einer sauberen Kopie ohne Codex' offene Änderungen Kompilieren PASS; Stufe 2 (Plan des Runners): docs, effects, anchors, regression 628 PASS, feature erst FAIL (13 Regelprüfungen der Formen standen auf festen Abständen der alten Werte), mit `ft_own_pin` PASS 1517; Prüfer `qa` ohne Fehler.

### 2026-12-15 · Claude · Reaktionen als Grundmechanik: Zauber zünden sich gegenseitig
- Nach dem Spieltest (Nutzer): Ein Zaubertreffer auf dem Zustand eines anderen Elements zündet die Reaktion des Paars (`rx_mark` mit dem Schaden des Treffers, je Gegner höchstens alle 1,5 s); das Elementfenster nennt Zauber und Combo-Hit, `rx_owned` zählt Paare aus zwei Zaubern. Ursache des Ausfalls im Spiel: Die Erstattung des Netzes nahm Samurai und Schwertmeister die großen Knoten und damit das Element der Abschlüsse, die Meldung dazu löschte der Hinweis zu Taste T sofort (behoben).
- Dateien: `scripts/reactions`, `scripts/spell` (eine Zeile), `scripts/menu_v3`, `scripts/talents`, `tests/feature_harness.gml`, `tests/boss_harness.gml` (der Hydra-Saaltest leert auch wartende Reaktionen); Doku [[Progression & Builds]], [[Zauber & Passiva]], [[Talente]].
- Tests: in einer sauberen Kopie ohne Codex' offene Änderungen Kompilieren PASS; Stufe 3: docs, effects, anchors, static, regression 628, feature 1517, level 46, world 175 PASS; boss erst FAIL (Hydra-Saal: eine wartende Reaktion traf die Hydra von außen, der Test leert sie jetzt), Wiederholung PASS 423; Prüfer `qa` ohne Fehler.

### 2026-12-15 · Codex · K68 · 120 Spielerfähigkeiten in 3D
- Alle 15 Formen und `spell_v2` rufen die Rezepte in `form_skill3d` auf. `gameplay_polish` und `spell_variants` kennzeichnen den Kettenblitz. `sh_skill3d`, `datafiles/skill3d`, `FirstGame.yyp` und `tests/tools/art/build_skill3d.py` liefern 24 Körper und die Fließtextur.
- `tests/scene_harness.gml`, `tests/tools/record_scene.py` und `tests/perf_harness.gml` für die drei Bewegungsabläufe, die sechs Bildausgaben und den Vergleich bei 150 Gegnern. Gestaltung und Prüfweg in [[Techniken & Farben]], [[Zauber & Passiva]] und [[Tests & QA]].
- Stufe 3 PASS nach Wiederholung von `anchors`. Gesamtaufnahme PASS mit 120/120. Lasttest FAIL in beiden Szenarien bei 150 Gegnern, Messwerte in [[Bugs & Ideen]] K68.

### 2026-12-15 · Claude · Gegner ohne Existenzprüfungen, ferne Gegner seltener (Teil 2 des Auftrags)
- `ObjectMonster` legt die Felder an, die vorher je Bild per `variable_instance_exists` gesucht wurden; außerhalb der Zeichenfläche rechnet ein einfacher Läufer jedes zweite Bild mit doppeltem Schritt (`enemy_step_k`). Messung im direkten Vergleich (gleiche Sitzung): je Gegner und Bild etwa 1–2 µs weniger (`enemy_reaction_step` 1,7 → 1,2 µs, `ObjectMonster` Draw 15,2 → 14,5 µs), bei 190 Gegnern 0,2–0,5 ms je Bild, kleiner als die Laufschwankung; in `horde` und `rare_salvo` stehen alle Gegner in der Zeichenfläche, dort greift die Fern-Regel nicht (rechnerisch spart ein ferner Läufer etwa 16 µs je Bild). `rare_salvo` bleibt FAIL (95 % ≤ 43,7 ms, vorher 45,4 ms; Grenze 33,4 ms).
- Geändert: `ObjectMonster` (Create, Step, Draw), `gameplay`, `combat_feedback`, `level_worlds`, `world3d` (`w3_nav_dir` mit `_k`), `spell` (Einmal-Treffer prüft den Wert), `telemetry_injections.py` (Anker `enemy_pursue(_k=1)`), `boss_harness`, `visual_harness`, `feature_harness` (Prüfung der fernen Läufer); Doku: Gegner & Spawns, Welt 3D, DECISIONS, Bugs & Ideen.
- Tests (saubere Kopie): Kompilieren PASS; Stufe 3 PASS: docs, effects, anchors, static, regression 628, feature 1516, boss 423, level 46, visual 42, world 175; Prüfer `qa` ohne offenen Befund (die neue Prüfung „ferne Läufer“ fand den Fehler in `w3_nav_dir`, behoben).

### 2026-12-15 · Claude · Fenster je Auto-Hit (Teil 1 des Auftrags)
- Shift auf Auto-Hit 7, 8 oder 9 erklärt jetzt genau diesen Hit, in jeder Klasse (vorher Hit 6). Regen, Novae, Folge, Abschluss-Hits und Makellos stehen mit den Zahlen der Angriffe im Fenster.
- Geändert: `talents` (`talent_hit_detail`), `feature_harness`; Doku: Talente, Bugs & Ideen (Punkt 10 erledigt).
- Tests (saubere Kopie): docs, effects, anchors PASS; feature PASS mit 1512 Prüfungen im zweiten Lauf (der erste brach nach 333 Prüfungen ohne Fehlermeldung und ohne Absturzeintrag ab).

### 2026-12-15 · Claude · Talentnetz (Teil 3 des Auftrags)
- Der Talentbaum ist je Klasse ein Netz wie in Path of Exile 2: ein Punkt je Knoten, lernbar neben einem erlernten Knoten, große Knoten in fester Reihenfolge, einmalige Erstattung alter Spielstände. Lage und Linien erzeugt `tests/tools/ui/talent_net.py`.
- Geändert: `talents`, `talent_v3`, `talent_tree_v4`, `talent_net_data` (neu, erzeugt), `review_center`, `feature_harness`, `level_harness`, `ui_shot_harness`, `native_mc_harness`, `vault_check.py`, `ide_folders.py`; Doku: Talente, Progression & Builds, UI, Review-Center, Tests & QA, Roadmap K69, DECISIONS, Bugs & Ideen.
- Tests (saubere Kopie ohne fremde Änderungen): Kompilieren und Stufe 2 PASS: docs, effects, anchors, static, regression 628, feature 1508, level 46, review 23; boss, visual, world NOT RUN (nicht im Stufe-2-Plan der Änderung).

### 2026-12-15 · Claude · K67 Nachtrag · Gemalte Fundstücke in jedem Level
- Truhe, Magnetkugel, Trank und Bombe sind gemalt, mit Glanz oder Lunte. Die Elementwolken zeigen gemalte Lichtpunkte, jeder vierte weiß. Acht Sprites `spr_probe_*` sind zurück, die Anker stehen im generierten Skript `painted_anchors`.
- Geändert: `painted_art`, `painted_anchors` (neu), `world3d`, `run_pickups`, `elements`, `ObjectMagnetOrb`, `import_temple_art.py`, `ide_folders.py`, `effect_exceptions.json`; Doku in sieben Notizen.
- Tests: in einer sauberen Kopie ohne fremde Änderungen. Kompilieren und Stufe 3 PASS; nach dem Umbau auf Stapel `regression`, `feature`, `level`, `visual`, `world` PASS. Leistung im Wald: `horde` p95 28,2 ms PASS, `rare_salvo` 38,3 ms FAIL (vor K67 38,8 ms). Aufnahmen mit allen Fundstücken im Wald und im Tempel PASS.

### 2026-12-15 · Claude · K67 Teil 3 · Probelevel abgebaut
- „Tempel (Probe)“ ist entfernt (Level 10, Spalte der Levelwahl, `probe_on`, Fähigkeitenpool, weiche Schwarmpunkte, gemalte Fundstücke, Sperren). Was im Spiel bleibt, liegt in `scripts/painted_art` (vorher `probe_level`). Gelöscht sind `scripts/probe_art` und acht Sprites `spr_probe_*`; der Importer heißt `import_temple_art.py`.
- Geändert: `level_worlds`, `title_menu`, `spell`, `forms`, `elements`, `element_drag`, `forest_enemies`, `guardians`, `equipment`, `survivor_balance`, `run_pickups`, `world3d`, `gameplay`, `player_artpack`, `boss_test_mode`, `boss_court`, `boss_court_draw`, `master_skeleton`, `combat_feedback`, `render_fx`, `ObjectMagnetOrb`, `ObjectMonster`, Tests (`level_harness`, `scene_harness`, `perf_harness`, `test_room`), `ide_folders.py`, `effect_exceptions.json`; 15 Notizen.
- Tests: Stufe 3 PASS; Prüfer `qa` und `visual-qa` ohne Fehler. Leistung: `horde` PASS im Wald und im Tempel, `rare_salvo` FAIL in beiden (schon vor K67). Mipmaps je Zeichnung umzuschalten bremste den Tempel auf Sekunden je Bild; die Änderung ist zurückgenommen ([[Rendering & Pixelraster]]).

### 2026-12-15 · Claude · K67 Teil 2 · Laubpavian und gemalte Hofbosse im Spiel
- Der Laubpavian ist die Horde des Tempels (Level 2, `horde_art`, `level_horde_art`). Seidenkönigin, Glasheilige und Aschebraut zeigen in jedem Kampf ihre gemalten Bilder (`court_painted`).
- Geändert: `level_worlds`, `master_skeleton`, `gameplay` (`enemy_draw`), `boss_court`, `boss_court_draw`, `probe_level`. Doku: [[Gegner & Spawns]], [[Bosse]].
- Tests: Kompilieren PASS; Aufnahmen „Arkanistin im Tempel“ und „Seidenkönigin“ PASS. Die Suiten laufen nach Teil 3 als Stufe 3.

### 2026-12-15 · Claude · K67 Teil 1 · Zeichenfläche 1920×1080 in jedem Level
- Jedes Level zeichnet Figuren und Effekte in 1920×1080 (`APP_W`, `APP_H`, `APP_K` in `gameplay`). Das 960×540-Raster, das Einrasten der Kamera auf Weltpixel und die scharfe Ebene `scripts/fine_layer` aus K65 sind gelöscht. Pixel-Sprites bleiben ungefiltert, gemalte Bilder laufen über `paint_begin`/`paint_end`, Rundungen auf ganze Bildpixel über `px_snap`. Schadenszahlen nutzen überall die glatte Schrift.
- Geändert: `render_pipeline`, `world3d`, `player_looks`, `player_artpack`, `combat_feedback`, `ObjectPlayer` Draw und Step, `ObjectController/Draw_73` und acht Zeichenstellen mit `px_snap`. Tests: `boss_harness`, `scene_harness`, `visual_harness`, `level_harness`. Doku: [[Rendering & Pixelraster]], [[Charaktergrafik]], [[Spieler & Bewegung]], [[Bugs & Ideen]].
- Tests: Kompilieren PASS, `visual` 42 und `level` 46 Prüfungen PASS. Aufnahmen mit Held und Arkanistin im Tempel PASS, durchgehend 1920×1080.

### 2026-12-15 · Codex · Fähigkeiten, Ausgabe 01
- 20 einzelne Kampfszenen mit Bildquellen und lokaler Galerie in `FirstGame_ArtPack/vfx/faehigkeiten_2026-12/ausgabe_01/`. Alle 15 Formen vertreten. Keine Spieländerung.
- Bildrichtung und Rückmeldung in [[Formen & Elemente]], [[Fähigkeiten, VFX & Audio]], [[Assets & Pipeline]], [[DECISIONS]], [[Bugs & Ideen]] und [[HANDOFF]] nachgezogen.

### 2026-12-15 · Claude · K67 · Plan zur Bildschirmauflösung bestätigt
- Der Nutzer will alles in Bildschirmauflösung und das alte Pixelraster gelöscht. Plan mit drei Teilen bestätigt: Zeichenweg, Inhalte der Probe, Abbau der Probe. Pixel-Sprites bleiben knackig, Partikel bleiben Pixelquadrate.
- Doku: [[Visuelles Leitbild & Animation]] 4.5, [[Roadmap & Vertical Slice]] K67, [[DECISIONS]], HANDOFF.

### 2026-12-15 · Codex · K67 · Ausrüstung ausgeklammert
- Abgrenzung für die separate Neugestaltung in [[Visuelles Leitbild & Animation]], [[Roadmap & Vertical Slice]], [[DECISIONS]] und [[HANDOFF]] festgehalten.

### 2026-12-15 · Codex · K67 · Bildschirmauflösung mit bestehenden Sprites
- Nutzerpräzisierung in [[Leitbild]], [[Visuelles Leitbild & Animation]], [[Technische Architektur]], [[Qualitätsstandard]], [[Roadmap & Vertical Slice]] und [[DECISIONS]]. Stand in [[Charaktergrafik]], [[Bugs & Ideen]] und [[HANDOFF]].
- `FirstGame_ArtPack/AUFTRAG_CODEX_PIXEL_UMSTELLUNG_2026-12.md` und `pixel_umstellung_2026-12/README.md` als überholt gekennzeichnet. Keine Änderung am Spiel.

### 2026-12-15 · Codex · K67 · Probebogen
- `FirstGame_ArtPack/pixel_umstellung_2026-12/` enthält Vergleichsbögen in 1× und 4×, Posenwechsel, acht Pixelbilder, Quellen und Lieferdaten. Stilentscheidung offen.
- `tests/tools/assets/art_paths.py`, `tests/tools/art/pixel_delivery.py`, `pixel_sheet.ps1`, `PixelExport.cs`, [[Charaktergrafik]], [[Licht, Wetter & Effekte]], [[Tests & QA]], [[HANDOFF]], [[Bugs & Ideen]]. Einträge vom 13.12. in [[LOG_2026]] verschoben.

### 2026-12-14 · Claude · K67 · Stilentscheidung nach der Probe, Plan
- Nach dem Spielen der Probe wählt der Nutzer die Machart der Arkanistin A (Pixel-Art) für das ganze Spiel. Übernommen werden die neuen Gegner und Bosse der Probe.
- Doku: [[Leitbild]] G8, [[Visuelles Leitbild & Animation]] 4.4 und neu 4.5, [[Roadmap & Vertical Slice]] K66 und K67 (Plan), [[DECISIONS]], [[Bugs & Ideen]] K66 (1), HANDOFF.
- Der Nutzer hat den Plan bestätigt und alle Empfehlungen angenommen. Der Auftrag an Codex steht in `FirstGame_ArtPack/AUFTRAG_CODEX_PIXEL_UMSTELLUNG_2026-12.md`: Machart der Arkanistin, 1 Bildpixel je Einheit, 128 bzw. 64 Farben, harte Kanten, mit einem Probebogen vorab.

### 2026-12-14 · Claude · K66 · Tempel (Probe) eingebaut
- Neues Probelevel (Index 9, Klon von Level 2) im neuen Grafikstandard: Welt in 1920×1080, alles gefiltert, gemalte Lieferung von Codex im Maßstab 0,5. Es gibt dort den Laubpavian, die drei Hofbosse mit gemalten Posen und Effekten, sechs Fähigkeiten als weiche Punkte und weiche Schadenszahlen. Die Arkanistin, Elemente, Waldrollen, Wächter und Ausrüstung am Boden sind dort aus.
- Geänderte Dateien:
  - neu: `scripts/probe_level`, `scripts/probe_art`, 58 `spr_probe_*`, `tests/tools/art/import_probe_temple.py`;
  - geändert: `render_pipeline`, `render_fx`, `world3d`, `level_worlds`, `gameplay`, `title_menu`, `master_skeleton`, `forms`, `boss_court`, `boss_court_draw`, `player_looks`, `player_artpack`, `combat_feedback`, `spell`, `element_drag`, `boss_test_mode`, `test_room` und weitere Einhängepunkte (Liste in [[Level & Welten]]);
  - Tests und Werkzeuge: `level_harness`, `scene_harness`, `perf_harness` (`FG_PERF_LEVEL`), `ide_folders.py`, `effect_exceptions.json`.
- Tests: Stufe 3 PASS (regression 628, feature 1492, boss 423, level 46, visual 41, world 175 Prüfungen), Leistung in der Probe PASS (p95 höchstens 31,9 ms), Aufnahmen PASS, `qa` ohne Befund. Die Funde von `visual-qa` stehen in [[Bugs & Ideen]] K66.
- Nutzerentscheidung: Boss-Attacken sind immer 3D ([[Boss-Design]] E3). Die Pixel-Gefahren der Hofbosse bleiben bis dahin unverändert.

### 2026-12-14 · Claude · K65 · Neue Figuren in jedem Level
- Die gemalten Aussehen C erscheinen in jedem Level und sind je Klasse wählbar; das neue ist voreingestellt. Sie liegen auf einer eigenen scharfen Ebene (`fine_layer`), nicht im 960×540-Raster. Der Morgenstern pendelt an einer Kette (`alt_flail`).
- Importiert hat `tests/tools/characters/import_alternates.py` 533 Sprites `spr_alt_*` und `scripts/alt_figures`.
- Geänderte Dateien:
  - neu: `scripts/player_looks`, `fine_layer`, `alt_flail`;
  - geändert: `render_pipeline`, `world3d`, `player_artpack`, `fx_character`, `abilities_v3`, `arcanist_fox`, `menu_v3`, `title_menu`, `ObjectPlayer`, `ObjectController/Draw_73`, `tests/visual_harness.gml`;
  - Doku: [[Leitbild]] G8, [[Visuelles Leitbild & Animation]] 4.4, [[Charaktergrafik]], [[Rendering & Pixelraster]], [[Welt 3D]], [[Spieler & Bewegung]], [[Spielstände & Titelmenü]].
- Aufnahmen außerhalb der 3D-Welt (`scene_harness`, `boss_harness`) speichern die scharfe Figur jetzt mit (`fine_capture`). Die Effektregeln führen die neuen Figurfunktionen als Ausnahme „bleibt“.
- Tests Stufe 3 PASS: regression 628, feature 1492, boss 423, level 46, visual 41 und world 175 Prüfungen, docs, static, anchors; effects PASS nach den neuen Ausnahmen. Kampfaufnahme PASS, `visual-qa` ohne harten Befund (Punkt 6 in [[Bugs & Ideen]]).

### 2026-12-14 · Claude · Waldmusik von Codex eingebaut
- `mus_fg_level1_main` ist jetzt „Mondpilzpfad“ (137,1 s) und `mus_fg_level1_phase25` „Das Tor im Nebel“ (68,6 s), unverändert aus `Audio/Music/wald_2026-12/`. Die Dauer steht in der `.yy`.
- Die Prototypen vom 29.11. und das Werkzeug `Audio/Sources/build_level1_music.py` sind entfernt, ebenso der Pfad in `art_paths.py`. Hörprobe offen.
- `sounds/mus_fg_level1_*`, `Audio/README.md`, [[Audio]], [[DECISIONS]], [[Bugs & Ideen]], [[HANDOFF]].

### 2026-12-14 · Codex · K66 · Aschebraut
- Die Aschebraut dreht sich aus der Arabeske über die Pirouette in die offene Haltung. Ein Schleierteil schwingt hinter der Figur und drei Glutrosen kreisen davor. Lieferung 5 in `FirstGame_ArtPack/probe_tempel_2026-12/`.
- `tests/tools/art/temple_*`, [[Tests & QA]], [[HANDOFF]], [[Bugs & Ideen]].

### 2026-12-14 · Codex · K66 · Glasheilige
- Die Glasheilige hebt die Arme, zeigt zur Seite und öffnet die Hände. Der Heiligenschein dreht sich hinter dem Kopf. Fünf Glasspitzen auf jeder Seite bilden den Fächer. Lieferung 4 in `FirstGame_ArtPack/probe_tempel_2026-12/`.
- `tests/tools/art/temple_*`, [[Tests & QA]], [[HANDOFF]], [[Bugs & Ideen]].

### 2026-12-14 · Codex · K66 · Seidenkönigin
- Die Seidenkönigin webt mit beiden Händen und streckt beim Auslösen die Arme nach vorne. Acht Beine bestehen aus jeweils zwei beweglichen Segmenten. Lieferung 3 in `FirstGame_ArtPack/probe_tempel_2026-12/`.
- `tests/tools/art/temple_*`, [[Tests & QA]], [[HANDOFF]], [[Bugs & Ideen]].

### 2026-12-14 · Codex · K66 · Laubpavian
- Gewählt ist 02 Laubpavian. Kleinteile und alle 200 Monsterbilder liegen vor. Lieferung 2 in `FirstGame_ArtPack/probe_tempel_2026-12/`.
- `tests/tools/art/temple_*`, [[Tests & QA]], [[HANDOFF]], [[Bugs & Ideen]], [[Assets & Pipeline]], [[DECISIONS]].

### 2026-12-14 · Codex · K66 · Kleinteile und Monsterbogen
- Gemalte Fundstücke, Elementlichter, achtphasige Reflexe, Glut und drei Monsterentwürfe. Lieferung 1 unter `FirstGame_ArtPack/probe_tempel_2026-12/`, Anleitung in [[Assets & Pipeline]].
- `tests/tools/assets/art_paths.py`, `tests/tools/art/temple_*`, [[Tests & QA]], [[Progression & Level-up]], [[Bugs & Ideen]], [[HANDOFF]]. Einträge vom 12.12. in [[LOG_2026]] verschoben.

### 2026-12-14 · Codex · K64 · Fünf neue Endbosse
- Seidenkönigin, Glasheilige, Grabastronom, Aschebraut und Maskenprozession in Kampagne und Bosstest. Angriffe und Phasen in [[Bosskatalog]] und [[Boss-Design]], Prüfstand in [[HANDOFF]].
- Spiel und Grafik in `scripts/boss_court*`, Bossablauf, Gefahren, Level, Testmenüs, Atmosphäre, `fx_attacks`, `FirstGame.yyp`, `sprites/spr_boss_court_*`, `FirstGame_ArtPack/bosses/court_2026-12/`. Werkzeuge in `tests/tools`, Tests in `boss_harness.gml` und `world_harness.gml`. Design, Systeme, Entscheidungen, offene Punkte und Übergabe nachgeführt. Einträge vom 11.12. in [[LOG_2026]] verschoben.

### 2026-12-14 · Claude · K66 Probelevel: Plan freigegeben, Auftrag an Codex
- Probe in einer eigenen Fassung des Tempels mit den drei gemalten Spielfiguren, je drei aktiven und passiven Fähigkeiten, einem neuen Hordenmonster und drei Bossen aus K64. Soll des neuen Standards in Visuelles Leitbild 4.4; Auftrag an Codex geschrieben.
- Dateien: `FirstGame_ArtPack/AUFTRAG_CODEX_PROBELEVEL_TEMPEL_2026-12.md`, `docs/Design/Visuelles Leitbild & Animation.md`, `docs/Design/Roadmap & Vertical Slice.md`, `docs/DECISIONS.md`, `docs/Bugs & Ideen.md`, `docs/HANDOFF.md`, `docs/LOG.md`.
