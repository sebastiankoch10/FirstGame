---
tags: [log]
updated: 2026-12-08
---
# Änderungslog (neueste Einträge oben, je 2–5 Zeilen). Ältere Einträge: [[LOG_2026]]

### 2026-12-08 · Claude · Burg Nebelgrat Teil 3: Bausatz in Blender
- 60 Teile, 15 578 Dreiecke: Mauer- und Brüstungsmodule, Pfeiler, Türbogen, Torrahmen, Fallgitter, Bergfried, Turm, Ring- und Wehrmauer, Fels, Klippe, Nebelmeer, Laternen, Banner, Bodenbeläge, alle gewählten Ausstattungsgruppen, fünf Fundorte; dazu eine Feuerschale und eine Wandlaterne. Lichtmarker heißen wie beim Tempel (`licht_feuer|kerze|laterne`).
- Neu: `nebelgrat/quellen/build_bausatz_nebelgrat.py`, `vorschau_bausatz_nebelgrat.py`, `nebelgrat/bausatz/`. [[Welt 3D]] (Werkzeuge), [[DECISIONS]]. `build_kit.py --world nebelgrat --dry` PASS.

### 2026-12-08 · Claude · Burg Nebelgrat Teil 2: Materialien
- 36 Materialien der Burg prozedural (1024 Texel, nahtlos): Böden, Schiefer, Holz, Metall, Stoff mit dem Bergzeichen, Pflanzen, Glut und Fenster mit Leuchttextur, sechs Bodenbeläge mit Alpha; jedes einzeln gesichtet.
- Neu: `FirstGame_ArtPack/world3d/nebelgrat/quellen/materialien_nebelgrat.py`, `nebelgrat/materialien/`. [[Welt 3D]] (Werkzeuge). Keine Spieldateien, keine Tests nötig.

### 2026-12-08 · Claude · Burg Nebelgrat Teil 1: Grundriss, Graumodell, Licht, Level 4
- Burg aus den Auswahltafeln von Codex als Level 4 (Akt 2, Level 1): Grundriss mit vier Räumen ohne Dach, Oberer Hof als Bossplatz mit fünf Toren, Abgrund; Taglicht (`w3_light_profile`), Innenräume in der Schattenkarte (Blau, `u_inner`), Figurenschatten nach der Sonne.
- Geändert: `build_grundriss.py`, `write_world_data.py`, `art_paths.py`, `w3_worlds`, `level_worlds`, `guardians`, `world_progression`, `world3d`, `sh_w3_world`, `world_harness` (Fall `castle`), `record_scene.py`, `effect_exceptions.json`; neu `FirstGame_ArtPack/world3d/nebelgrat/grundriss/`.
- Stufe 3 PASS (world 225), `qa` mit drei behobenen Befunden. [[Visuelles Leitbild & Animation]] 4.3, [[DECISIONS]], Roadmap K50, [[Welt 3D]], [[Level & Welten]], [[Tests & QA]], [[Gegner & Spawns]].

### 2026-12-08 · Claude · Hydra A gesichtet, Einbau zurückgestellt
- Lieferung von Codex vom 07.12. vollständig: Elementköpfe in sieben Farben, Leuchtbögen, `koepfe.json`, Schwanzschleife aus 24 Bildern. Auf Wunsch des Nutzers nicht eingebaut, nur notiert.
- Geändert: `docs/Bugs & Ideen.md`, `docs/DECISIONS.md`, `docs/Design/Boss-Design.md` (E4), `docs/HANDOFF.md`. Kein Code, keine Tests nötig.

### 2026-12-08 · Claude · Hydra Teil 3: geschriebener Kampf, Endboss von Level 3, Ausweich-Orakel
- Ablauf in drei Phasen mit Kopf-Fall und Nachwachsen, Kombinationen, Zwischenphase „Sturmflut“, schrumpfender Arena und Enrage „Ertrinkender Saal“ (`hydra_timeline` über `dragon_ultimate`). Arena-Regel: Der erste Treffer schließt die Halle, Treffer von außen zählen nicht, die Strömung zieht hinein. Die Hydra ist Endboss von Level 3. Köpfe unter Wasser liegen im Becken und werden an der Wasserlinie geschnitten.
- Geändert: `hydra_attacks`, `hydra_boss`, `dragon_ultimate`, `boss_framework_v2`, `run_lives`, `level_worlds`; Tests `boss_harness` (Lauf `hydra`), `world_harness`, `scene_harness` (`dragonult --boss hydra`); `write_boss_catalog.py` (Hydra im [[Bosskatalog]]).
- Stufe 3 PASS (boss 287 mit 52 im Lauf `hydra`; feature erst nach Neulauf, wackelnde Prüfung eingetragen). `qa` und `visual-qa`; ihre Befunde sind behoben oder eingetragen. [[Boss-Design]] E4, [[DECISIONS]], [[Bosse]], [[Level & Welten]], [[Tests & QA]], [[Spielablauf & Zustände]], [[Bugs & Ideen]], LOG archiviert.

### 2026-12-08 · Claude · Hydra Teil 2: Arena und acht Mechaniken als 3D-Körper
- Halbkreis-Arena mit steigender Flut, acht Mechaniken (Kopfreihe, Ringwelle, Geysir, Kreuzatem, Schachbrett auf den Fliesen, Schwerer Biss, Nebel, Steigende Flut) als 3D-Körper mit eigenem Shader und 18 Tönen; Spritzer an der Wasserlinie, Ausbrüche decken ihre Trefferfläche.
- Neu: `scripts/hydra_attacks`, `scripts/hydra_fx`, `shaders/sh_hydra_fx`, `sounds/sfx_fg_hydra_*`, `Audio/Bosses/hydra_*.wav`, `Audio/Sources/compose_hydra.py`. Geändert: `hydra_boss`, `boss_framework_v2`, `boss_hazards_v2`, `hazard_looks`, `fx_attacks`, `world3d`, `audio_manager`, `run_lives`, `sh_hydra_neck`, `tests/world_harness.gml`.
- Stufe 3 PASS (world 210 Prüfungen mit Fall `hydra`), Aufnahmen je Mechanik PASS; `qa` und dreimal `visual-qa`. [[Boss-Design]] E4, [[DECISIONS]], [[Bosse]], [[Bugs & Ideen]] nachgezogen.

### 2026-12-07 · Codex · Hydra A mit sieben voll eingefärbten Elementköpfen
- Variante A in Blender umgesetzt und mit je 32 offenen und geschlossenen Drehstufen pro Element exportiert. Drei Töne auf allen Schuppen, gemeinsame Leuchtbögen und alte Ansatzpunkte. Quelle in `tests/tools/bosses/build_hydra.py`, Ausgabe unter `formstudien/elementkoepfe/`.
- Format, Paletten, Anker und Glühmasken PASS. Einbau und Laufzeit NOT RUN. [[Boss-Design]] E4 und [[DECISIONS]] aktualisiert.

### 2026-12-07 · Codex · Nebelgrat-Böden gewählt, Hydra A mit Kopffarben und Schwanzschleife
- Nebelgrat behält E1, E2, E4, F1, G1 und G4. Hydra-Studien A–C, Wahl A, fünf Kopffarben und Schwanz in 24 Bildern, zwei Tafeln, WebP und Blender-Quelle in `FirstGame_ArtPack/bosses/hydra_2026-12/formstudien/`.
- Auswahlabgleich, Sichtprüfung und Schwanzschleife PASS. Kopf-Ummodellierung, Bodenmaterialien und Spieleinbau NOT RUN. [[Boss-Design]] E4 und [[DECISIONS]] aktualisiert.

### 2026-12-07 · Codex · Nebelgrat, Ausstattung gewählt und Böden zur Auswahl
- Die zwölf ausgeschlossenen Ausstattungsentwürfe und die 24 gewählten Gruppen im Auswahlkatalog erfasst. Eine Materialtafel zeigt zwölf Böden in `FirstGame_ArtPack/world3d/nebelgrat/auswahl/boeden_efg.png`.
- Bildtafeln und Kürzel PASS. Kacheln, 3D-Bau und Einbau NOT RUN. [[Visuelles Leitbild & Animation]] 4.3, [[DECISIONS]] und HANDOFF nachgezogen.

### 2026-12-07 · Codex · Burg Nebelgrat, Ausstattung zur Auswahl
- Vier ImageGen-Tafeln mit 36 Gruppen für Außenhof, Wache, Wohnräume und Versorgung in `FirstGame_ArtPack/world3d/nebelgrat/auswahl/`. Richtwert 64 platzierbare Bausteine einschließlich 24 Gruppen nach Wahl des Nutzers.
- Motive und Kürzel visuell PASS, 3D-Bau und Einbau NOT RUN. Stilrichtung B und begehbare Übergänge in [[Visuelles Leitbild & Animation]] 4.3 und [[DECISIONS]].

### 2026-12-07 · Claude · Hydra Teil 1: die Figur
- Eigenes Blender-Modell → Pixel (Körper, 32 Kopfstufen offen und geschlossen, Leuchten), Hälse als beleuchtete Röhren mit eigenem Shader in Bändern, Farben und Umriss der Sprites; Becken am Boss-Punkt der Halle, feste Kamera, Trefferformen, gezeigter Biss ohne Treffer; Testraum und Testmodus ([[Boss-Design]] E4, [[Bosse]], [[DECISIONS]]).
- Neu: `scripts/hydra_boss`, `scripts/hydra_data`, `shaders/sh_hydra_neck`, `spr_hydra_*`, `tests/tools/bosses/build_hydra.py`, Quelle `FirstGame_ArtPack/bosses/hydra_2026-12/`. Geändert: `boss_combat`, `boss_framework_v2`, `boss_test_mode`, `test_room`, `world3d`, `atmosphere`, `art_paths.py`, `world_harness` (Fall `hydra`), `scene_harness`, `boss_v2_harness` (Katalogtest ohne `order_only`), `effect_exceptions.json`, `ide_folders.py` (Ordner Bosse/Hydra).

### 2026-12-07 · Claude · Hydra: Plan abgenommen (noch kein Code)
- Eigener Boss ohne Codex als Endboss des Versunkenen Tempels: Hälse nach der Technik des Drachen, alle Attacken echte 3D-Körper, enge Arena, Abläufe wie FF14 und PoE2 ([[Boss-Design]] E4, [[DECISIONS]]). Ausnahmen in [[Leitbild]] G8 und [[Visuelles Leitbild & Animation]] 8.4 vermerkt.

### 2026-12-07 · Claude · Menüdurchgang: eine Pixelschrift in drei Größen (Paket F)
- Alle Menüs, Hinweise und das HUD zeichnen Pixel Operator (CC0) 1:1 statt der eingebauten Schrift in rund 30 krummen Maßstäben: klein 7 px, normal und fett 9 px, Titel 18 px; Bänder und Knöpfe fett ([[Visuelles Leitbild & Animation]] „Schrift“, [[DECISIONS]]). Raster und Kartenstil offen ([[Bugs & Ideen]] Paket F).
- Neu: `scripts/ui_type`, `fonts/fnt_ui_*`, `tests/tools/ui/import_ui_fonts.py`, Quelle `FirstGame_ArtPack/ui/schrift/`. Geändert: Textaufrufe in 19 Skripten, Heldenkarte, Level-up-Karten, Überschrift des Titelmenüs, die Kopierlisten der Testkopien (`fonts/`), `qa.py`, `resources.py`, `usage_audit.py`, `ide_folders.py`, `art_paths.py`, `feature_harness`.
- Stufe 3 PASS: `docs`, `effects`, `anchors`, `static`, `regression` 628, `feature` 1201, `boss` 235, `level` 46, `world` 191, `review` 23. `qa` ohne Code-Fehler, `visual-qa` zweimal; Befunde behoben oder in [[Bugs & Ideen]] (Paket F).

### 2026-12-07 · Claude · Gegner des Versunkenen Tempels: Auswahl und Auftrag an Codex (Paket E: 20)
- Sieben eigene Figuren für den Versunkenen Tempel, je in der Rolle einer Waldfigur (Werte und Verhalten gleich, der Einbau tauscht nur die Figuren); die ungenutzten Sätze im Projekt verworfen ([[Kampf & Begegnungen]] 7, [[DECISIONS]]).
- Neu: `FirstGame_ArtPack/enemies/AUFTRAG_CODEX_GEGNER_VERSUNKENER_TEMPEL_2026-12.md` (erst Stilprobe, dann Urteil des Nutzers). Geändert: [[Bugs & Ideen]] (20 wartet auf Codex, alte Vermerke „nur auf Wunsch“ angepasst). Kein Spielcode; `docs` PASS.

### 2026-12-07 · Claude · Marker und Minimap (Paket D: 22, 23)
- Bis zu fünf Marker je Lauf und Level in fünf Farben: Linksklick setzt, Rechtsklick entfernt, auf der Weltkarte und der Minimap; im Lauf steht der Marker an seinem Platz oder ein Pfeil zeigt vom Bildrand dorthin. Minimap als Weltkarte im Kleinen (Nebel, Orte, Ziel, Beute, Sichtfeld, Marker); ein Klick auf sie lässt den Helden nicht laufen ([[Weltkarte & Laufziele]], [[UI, HUD & Menüs]]).
- Neu: `scripts/map_markers`, Sprites `spr_ui_marker`, `spr_ui_marker_mini`, `spr_ui_marker_set` (gefärbt beim Import, `tests/tools/ui/import_ui_symbols.py`). Geändert: `world_map`, `gameplay_polish`, `hud`, `equipment`, `ObjectPlayer/Step_0`, `tests/feature_harness.gml` (Stufe 21), `tests/world_harness.gml`, `art_paths.py`, `ide_folders.py`, `effect_exceptions.json`; Legende „Waechter“ (Nachtrag zu C).
- Stufe 3 PASS: `docs`, `effects`, `anchors`, `static`, `regression` 628, `feature` 1201, `boss` 235; nach der Korrektur von `world_map_surface` (die Spaltenschleife der Becken überschrieb den Cache `c`, die Minimap ließ die 3D-Level abstürzen) `level` 46 und `world` 191 neu gelaufen. Befunde von `qa` und `visual-qa` behoben oder in [[Bugs & Ideen]] (Paket D, 1–5).

### 2026-12-07 · Claude · Bosse × 6, Eliten etwa 20 s, Wächter der Kartenorte (Paket C: 24–26)
- Leben aller Bosse × 6 (`BOSS_HP_FACTOR`). Eliten leben bei der Stärke des Spielers etwa 20 s: Schadenskurve je Minute aus 8 Bot-Läufen, auf den Spieltest skaliert (`elite_life`, `QA/data/elite-life-2026-12-07/`); ersetzt × 3 / × 5 / Stufe und `guard_hp_mult`. Wächter der Kartenorte mit den Figuren von Codex: ruhende Gruppe mit Zeichen, Schaden an einem weckt alle, Aufstehen, Gehen, Schlag mit acht Bildern, schwerer Schlag, Leine, Todesstreifen, Kartenzeichen.
- Neu: `scripts/guardians`, 74 Sprites `spr_en_guardian_*` und `spr_ui_guardian_*` (`tests/tools/enemies/import_guardians.py`), `tests/tools/enemies/elite_life_fit.py`. Geändert: `boss_combat`, `boss_framework_v2`, `survivor_balance`, `run_progress`, `gameplay` (`player_contact` mit Reichweite), `master_skeleton`, `foe_heavy`, `fx_world`, `world_map`, `ObjectMonster` (Create, Step, Draw), `QA/tools` (Telemetrie der Eliten), Harnesses `feature`, `boss_v2`, `scene`, `record_scene.py` (Szene `guardian`), `art_paths.py`, `ide_folders.py`.
- Stufe 3 PASS (`regression` 628, `feature` 1194, `boss` 235, `level` 46, `visual` 30, `world` 190). Aufnahmen `guardian` im Wald und Tempel PASS; Befunde von `qa` und `visual-qa` behoben oder in [[Bugs & Ideen]] (Paket C, 1–7).

### 2026-12-07 · Claude · Schwerer Hieb der Samurai und schwerer Schlag der Gegner (Paket B: 18, 19)
- Samurai: ein schwerer Hieb je Auto-Angriff, Folge 1 bis höchster Hit, dann 1, ein eingesteckter Treffer setzt auf 1; Posen und Band „Druckkamm“ von Codex (Shader nimmt den Abstand aus der Eckpunkt-Position), 96 / 56, Stillstand und Taumeln, drei Tonschichten, Element-Mantel; Abschlüsse 3/6/9 und der Konter zünden Markierungen und geben Ladung, Hit 9 Makellos. Kein Rückstoß durch Treffer mehr (alle Klassen). Eliten, Skelettwachen und Wächter der Kartenorte holen zu einem schweren Schlag aus (Rand, Aufblitzen über dem Kopf, Warnton); Ausweichen im letzten Moment lässt sie taumeln und gibt den Konter. Nach `qa` und `visual-qa`: Rüstung beim Ausholen, Einfrieren bricht ab, kein eigener Rand mehr (Kollision mit [[Kampf & Begegnungen]] 8), eigene Hiebe gedämpft, solange ein Gegner ausholt.
- Neu: `scripts/samurai_heavy`, `foe_heavy`, `heavy_tips`, `shaders/sh_heavy_band`, Sprites `spr_heavy_*`, `spr_fg_samurai_hit1–9_*`, Klänge `sfx_fg_heavy_*` (`Audio/Sources/compose_samurai_heavy.py`), `tests/tools/vfx/import_samurai_heavy.py`. Geändert: `class_weapons`, `gameplay`, `talents`, `talent_v3`, `combat_feedback`, `combo_charges`, `attack_timeline`, `master_combat`, `player_artpack`, `spell_variants`, `survivor_balance`, `boss_combat`, `audio_manager`, `test_room`, `ObjectMonster`, `ObjectController` (Draw, Draw_73), `record_scene.py` (Szene `heavy`), `effect_exceptions.json`, Harnesses `feature` und `scene`.
- Stufe 3 PASS (`regression` 627, `feature` 1181, `boss` 235, `level` 46, `visual` 30, `world` 190). Aufnahme `heavy` PASS (zwei Schläge, ein Treffer, ein perfektes Ausweichen). Offenes in [[Bugs & Ideen]] (Paket B, Punkte 1–9).

### 2026-12-07 · Claude · Talentfenster nach dem Spieltest (Paket A: 14–17, 21)
- Beschreibung eines Knotens im festen Fenster am Feldrand (Text oben, Video darunter, weicht nach links aus; Ring am Knoten), Text und Elementarversionen mit Vorrat für große Knoten, Hinweis im Lauf statt „Klick: Element waehlen“; Leiste mit Talentpunkten, Erfahrung bis zum nächsten Punkt und Partikeln je Element hinter der Perle von Codex. Keine Reaktionsnamen mehr, „Auslösungen“ aus beiden Laufstatistiken.
- `scripts/talent_v3`, `reactions`, `world_map`, `menu_v3`, `abilities_v3`, `objects/ObjectController/Draw_73`, `sprites/spr_ui_particle` (neu), `tests/tools/ui/import_ui_symbols.py` (neu), `art_paths.py`, `ide_folders.py`, `tests/feature_harness.gml`, `tests/ui_shot_harness.gml`.
- Stufe 3 PASS (`regression` 627, `feature` 1175, `boss` 235, `level` 46, `visual` 30, `world` 190). `qa` und `visual-qa`: Befunde behoben, ältere in [[Bugs & Ideen]].

### 2026-12-07 · Codex · Waldmusik mit klarem Takt und Bass
- „Mondpilzpfad“ und „Das Tor im Nebel“ auf 112 BPM im 4/4-Takt umgestellt. Die akustischen Stimmen bleiben, Kick und Synthbass ergänzen sie. Exporte in `Audio/Music/wald_2026-12/`, Quelle in `Audio/Sources/compose_wald_music.py`.
- Dekodierung, Kick-Raster, Schleifen und Übergang PASS, Spielwiedergabe NOT RUN. [[Audio]], [[Fähigkeiten, VFX & Audio]] und [[DECISIONS]] aktualisiert.

### 2026-12-06 · Claude · Wald in 3D im Spiel (Übergabe von Codex, Teil 2)
- Level 1 (und die Waldlevel 4–9) zeigen den 3D-Wald von Codex: Boden aus fünf Materialien nach zwei Karten, Bach, sperrende Stämme, ausblendende Kronen, Außentor am Bossplatz, Verschlüsse in den Pfaden, Zufallszugang, Fundorte. Der 2D-Wald bleibt bis zur Abnahme (`global.forest_2d`), die älteren Suiten prüfen ihn weiter. Bodenatlas als Raster (höchstens 4096 Texel je Seite).
- `scripts/level_worlds`, `weather`, `world_progression`, `world3d`, `w3_worlds` (erzeugt), `shaders/sh_w3_world`, `datafiles/world3d/wald/` (neu), `tempel/` (Atlas), `FirstGame.yyp`, `tests/tools/world3d/build_kit.py`, `write_world_data.py`, `record_scene.py`, `qa.py`, Harnesses (`world`, `scene`, `boss_v2`, `feature`, `ui_shot`, `visual`, `native_mc`, `quick_start`).
- Stufe 3 PASS (`regression` 627, `feature` 1171 im zweiten Lauf: im ersten Build-Zeitüberschreitung bzw. Abbruch ohne Fehler; `boss` 235, `level` 46, `visual` 30, `world` 190). Aufnahmen Wald und Tempel PASS. Gestreckte Ränder der Waldböden warten auf Codex ([[Bugs & Ideen]]).

### 2026-12-06 · Codex · Waldmusik in E-Moll
- „Mondpilzpfad“ und „Das Tor im Nebel“ als Ogg-Schleifen, Renderquelle und Instrumentenliste unter `Audio/`. Gesampelte Harfe, Klarinette, Flöte und Celli; das zweite Stück führt ab Minute 25 dasselbe Motiv weiter.
- Audioformat, Pegel, Schleifen und 2,5-s-Überblendung PASS. Einbau und Hörabnahme NOT RUN. [[Audio]], [[Fähigkeiten, VFX & Audio]] 5 und [[DECISIONS]] aktualisiert.

### 2026-12-06 · Codex · Wächter für Schrein und Wald animiert
- Nach „wächter passen“ je 228 Animationsbilder in `FirstGame_ArtPack/enemies/waechter_2026-12/`. Ruhe und Erwachen frontal, Laufen, Angriff, Treffer und Tod in acht Richtungen. Angriffskontakt Bild 5.
- Format und Schluss-Sichtprüfung PASS. Einbau, Verhalten und Laufzeit NOT RUN. Übergabe, Lieferdaten und Vorschaubilder aktualisiert.

### 2026-12-06 · Claude · Tempel-Bausatz im Spiel (Übergabe von Codex, Teil 1)
- Level 2 zeigt die Welt von Codex statt des Rohbaus: Boden nach Karte, Becken, ausblendende Kronen und Säulengänge, Laub ausgeschnitten, Verschlüsse in den Toren, Abstieg mit Wasser; die Fundorte von Codex in beiden 3D-Leveln (Sperrinseln aus dem Modell). Für den Wald vorbereitet: `PENDING` im Bauer, Lichtart 5, vierte Bodenschicht. [[DECISIONS]].
- `scripts/world3d`, `w3_pixfx`, `run_progress`, `world_map`, `w3_worlds` (erzeugt), `shaders/sh_w3_world`, `sh_w3_water`, `tests/tools/world3d/build_kit.py`, `write_world_data.py`, `tests/world_harness.gml`, `tests/tools/vfx/effect_exceptions.json`, `datafiles/world3d/tempel/` (neu), `datafiles/world3d/schrein/`, `FirstGame.yyp`.
- Stufe 3 PASS (`regression` 627, `feature` 1171, `boss` 235, `level` 48, `world` 173), Aufnahmen PASS; Befunde von `qa` und `visual-qa` behoben, der Rest steht in [[Bugs & Ideen]].

### 2026-12-06 · Codex · Schwere Samurai-Hiebe, Schritt B
- Nutzer wählte C „Druckkamm“. `FirstGame_ArtPack/characters/hits_2026-12/samurai_schwer/` ergänzt die Hits 4–9. Die neun speziellen Bandformen und zwei Bildfolgen liegen unter `vfx/stil_2026-12/schnitt/samurai/c/`.
- Format PASS. Einbau, Laufzeit und Trefferabgleich NOT RUN. Siehe [[DECISIONS]].

### 2026-12-06 · Codex · Wächter-Stilproben für Schrein und Wald
- `FirstGame_ArtPack/enemies/waechter_2026-12/` enthält je eine Ruhe- und Ausholpose, Größenvergleich, sechs Zeichenbilder und zwei Kartensymbole. Beide Wächter stehen in der Ruhepose 164 px hoch.
- Format und Schluss-Sichtprüfung PASS, Import/Laufzeit NOT RUN. Vollständige Wächter und Samurai-Schritt B warten auf den Nutzer. Siehe [[HANDOFF]] und [[Bugs & Ideen]].

### 2026-12-06 · Codex · Kartenmarker für Weltkarte und Minimap
- `FirstGame_ArtPack/ui/marker/` enthält das 24-px-Symbol, seine eigens gezeichnete 12-px-Fassung sowie vier Setzbilder. Format PASS, Import/Laufzeit NOT RUN.

### 2026-12-06 · Codex · Schwere Samurai-Hiebe, Schritt A
- `FirstGame_ArtPack/characters/hits_2026-12/samurai_schwer/` enthält 192 Posen der Hits 1–3. Stahlkante, Rissfahne und Druckkamm mit Profilen, Verläufen, Einzelbildern und vollständigen Phasentafeln unter `vfx/stil_2026-12/schnitt/samurai/`.
- Format PASS, Import/Laufzeit NOT RUN. Wahl der Schnittfassung und Schritt B (Hits 4–9 und zusätzliche Bandformen) warten auf den Nutzer.

### 2026-12-06 · Claude · Zweiter Spieltest: Urteile des Nutzers, Auftrag an Codex
- Urteile zum Plan in [[DECISIONS]] und an den Punkten 18, 21, 22, 24, 25, 26 in [[Bugs & Ideen]] (Bosse Leben × 6, Eliten bis 20 s, Samurai 96 / 56, Schnitt als 3D-Band, nur „Auslösungen“ aus der Statistik).
- Neu: `FirstGame_ArtPack/AUFTRAG_CODEX_SAMURAI_WAECHTER_MARKER_2026-12.md` (schwere Hiebe der Samurai mit Bausteinen für das Band, Wächter der Kartenorte, Marker). Nichts umgesetzt, nur Doku; `docs` PASS.

### 2026-12-06 · Codex · Tempel-Ausgestaltung (Paket 3)
- Über Claudes Grundriss 398 feste Platzierungen, zwei Gelände-Karten und sieben Ansichten in `FirstGame_ArtPack/world3d/tempel/`. Bodenöffnung, Siegelriegel, tieferes Wasser und bewegliche Zugänge in der Platzierungsdatei. Wald-Außentor mit Position und Scharnieren im Tempel-README.
- Export, Blender-Vorschau und direkte OBJ-Umwandlung PASS. Bausatz-Probelauf FAIL, da das Werkzeug vier Waldmodelle im Tempel-Ordner sucht. Einbau/Laufzeit NOT RUN.

### 2026-12-06 · Claude · Zweiter Spieltest des Nutzers gesammelt
- 13 diktierte Wünsche als Punkte 14 bis 26 in [[Bugs & Ideen]] (Talentfenster, Reaktionstexte, Auto-Hits und Samurai, Hit-Folge, Gegner im Versunkenen Tempel, Marker und Minimap, Bosse und Eliten). Nichts umgesetzt; der Plan mit Fragen und Kollisionen liegt beim Nutzer. Keine Tests nötig (nur Doku, `docs` PASS).

### 2026-12-06 · Codex · Tempel-Bausatz (Paket 2)
- 53 Neuteile im bestätigten Tempel-Look unter `FirstGame_ArtPack/world3d/tempel/`. Dazu das Wald-Außentor mit zwei Flügeln, der Abstieg mit beweglichem Siegel, fünf Hallenzugänge und drei Verschlussvarianten. Export und Format PASS, Einbau/Laufzeit NOT RUN.

### 2026-12-06 · Codex · Wald-Ausgestaltung (Paket 3)
- 878 feste Platzierungen, fünf Zugangsverschlüsse, drei Geländekarten, sieben Standortbilder und Blender-Quelle unter `FirstGame_ArtPack/world3d/level1/`. Das Außentor aus dem Tempel-Bausatz bleibt als Stelle reserviert.
- Export, Blender-Ansichten und Umwandlungsprobe PASS, Einbau/Laufzeit NOT RUN. Übergabe, Systemnotiz, Roadmap und offene Punkte aktualisiert.

### 2026-12-06 · Claude · 3D-Welt: Namen und Werkzeuge je Welt
- Umbenannt: Raum `RoomShrine` → `RoomWorld3D`, Skript `w3_level2` → `w3_worlds`, `datafiles/world3d/level2/` → `datafiles/world3d/schrein/` (102 Included Files, `FirstGame.yyp`); Verweise in `scripts/level_worlds`, `scripts/world3d` (`w3_kit_load` liest den Ordner über den Schlüssel), `scripts/spell_world_v2`, `scripts/w3_pixfx`, `tests/world_harness.gml`.
- Werkzeuge: `tests/tools/world3d/build_kit.py` (bisher `build_level2_kit.py`; je Welt, `--check`, `--dry`), `setup_resources.py` (bisher `setup_level2_resources.py`), `write_world_data.py` (ohne `dir`), `build_grundriss.py --check` (auch: Datei auf der Platte aktuell), `tests/tools/assets/art_paths.py`, `tests/tools/vault_check.py` (Prüfung 7), `tests/tools/qa.py` (Regel „Welt 3D“).
- Bausatz des Versunkenen Tempels neu gebaut: Nur `bodenplatte_schief__stein.vbuf` ändert sich (die von Codex korrigierten Normalen zweier flächenloser Dreiecke, 42 Byte, ohne sichtbare Wirkung). Nach dem Befund des Prüfers: Regel „Welt 3D“ steht im Runner vor der allgemeinen Shader-Regel; `--dry` meldet eine fehlende Platzierung und eine unbekannte Welt ohne Abbruch und vergleicht den Grundriss-Hash unabhängig vom Zeilenende. Notizen [[Welt 3D]], [[Level & Welten]], [[Tests & QA]], [[DECISIONS]], [[Bugs & Ideen]].
- Tests: Stufe 3 PASS (`docs`, `effects`, `anchors`, `static`, `regression` 627, `feature` 1171, `boss` 235, `level` 48, `world` 170). Davor ein Lauf von `static` und `world` allein: `world` FAIL in einer Zeitmessung des Wald-Falls `load` (schlechtestes Bild 4361 µs, Grenze 4000 µs), während nebenher die beiden Prüfer rechneten; im vollen Lauf ohne Nebenlast 2117 µs. Aufnahme `w3tour` PASS, `visual-qa` ohne Befund zur Änderung. NOT RUN: `visual`, `review`, `perf`, Simulationen.

### 2026-12-06 · Claude · `randomize()` beim Spielstart
- Das echte Projekt ruft beim Programmstart `randomize()` auf: `scripts/title_menu` (Bedingung `game_project_name=="FirstGame"`). Testkopien und Simulationen behalten die feste Zufallsfolge.
- `scripts/world_progression` (`dwp_begin`): Das offene Tor der 3D-Level bekommt die Uhr im echten Projekt auch im Testmodus. [[DECISIONS]], [[Spielstände & Titelmenü]], [[Level & Welten]], [[Tests & QA]]; Zeile „Zufall je Spielstart“ aus [[Bugs & Ideen]] entfernt.
- Welt-Suite, Fehler im Testcode behoben (`tests/world_harness.gml`): Der erste Lauf endete mit FAIL im Fall `shrine` (der Läufer des Tests stand vor einem Fundort-Teil, Zeitgrenze). Die Fundorte des Falls kamen aus der Uhr; jetzt fester Seed `WP_PLACE_SEED`, und `wp_w3_dir` weicht nach sechs Bildern Stillstand seitlich aus. Diagnose in einer Testkopie über 300 Lagen: alter Läufer dreimal hängen geblieben, neuer keinmal.
- Tests: Stufe 3 PASS (`docs`, `effects`, `anchors`, `static`, `regression` 627, `feature` 1171, `boss` 235, `level` 48; `world` 170 im zweiten Lauf mit dem korrigierten Testcode). Laufzeitprobe in einer Testkopie PASS: vor `randomize()` liefern zwei Starts dieselbe Zufallszahl, danach verschiedene; der Projektname der Testkopie ist `FirstGameWorld`.

### 2026-12-06 · Claude · Levelfolge im Spiel, Zufallszugang zum Bossplatz
- Level 2 ist der Tempel (Rohbau aus dem Grundriss), Level 3 der Versunkene Tempel; beide im Raum `RoomShrine`, Daten je Welt: `scripts/w3_level2` (`w3_world_data`, erzeugt von `tests/tools/world3d/write_world_data.py`, bisher `write_level2_data.py`), `scripts/world3d` (`w3_level`, Tore `w3_gate_*`, trockene Welt), `scripts/level_worlds` (`w3_key`, `level_enter`), `scripts/gameplay`, `scripts/run_progress`, `scripts/w3_pixfx`, `objects/ObjectPlayer/Create_0.gml` (Start je Welt).
- Zugang je Lauf ab Minute 25 in den 3D-Leveln: `scripts/world_progression` (`dwp_gate_draw`, `dwp_gates_step`, `dwp_route`, Meldung, Pfeil, Entfernung), `scripts/world_map` (geschlossene Tore). Der 2D-Wald nimmt weiter das nächste Tor. Kanon [[Kampf & Begegnungen]] 10, [[DECISIONS]], [[Level & Welten]], [[Welt 3D]], [[Weltkarte & Laufziele]], [[Tests & QA]], Roadmap K47–K49, [[Bugs & Ideen]].
- Tests: `tests/world_harness.gml` (neuer Fall `temple`, Fall `shrine` erweitert), Aufnahme `w3gates` (`tests/scene_harness.gml`, `tests/tools/record_scene.py`). Stufe 3 PASS: `docs`, `effects`, `anchors`, `static`, `regression` 627, `feature` 1171, `boss` 235, `level` 48, `world` 170. Prüfer `qa` und `visual-qa` gelaufen, Befunde behoben oder in [[Bugs & Ideen]].
