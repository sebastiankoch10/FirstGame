---
tags: [log]
updated: 2026-12-10
---
# Änderungslog (neueste Einträge oben, je 2–5 Zeilen). Ältere Einträge: [[LOG_2026]]

### 2026-12-10 · Claude · Paket A, Nachtrag nach der Sichtprüfung (K51)
- Treffer-Blinken des Helden als rote Silhouette über der Figur (ohne den weißen Treffer-Blitz), Todesanzeige mit deutschen Namen der Gefahren und einer zweiten Zeile, wenn sie für die Endkarte zu lang ist (`hurt_hazard_name`: Boss und Angriff des Drachen, Eliten, Waldfee, Irrwisch), „% der Lebenspunkte“, dunkleres Rot der Endkarte.
- Dateien: `scripts/fx_character`, `gameplay`, `boss_hazards_v2`, `savegame`, `objects/ObjectPlayer/Draw_0.gml`, `tests/feature_harness.gml`, `tests/ui_shot_harness.gml` (längste Todeszeile), `tests/tools/vfx/effect_exceptions.json`.
- Tests: Stufe 3 PASS im Lauf vom 10.12. (gemeinsam mit dem Entfernen des 2D-Walds, Zahlen dort); Aufnahmen `uishot` und Horde im 3D-Wald, `visual-qa`: Blinken deckungsgleich, kein weißer Blitz, Todeszeilen lesbar; die eingebackene Bodenlinie mancher Posen färbt sich mit ([[Bugs & Ideen]]).

### 2026-12-09 · Claude · Spieltest 09.12. abends, Paket A (K51)
- Rotes Blinken und wichtiger Trefferton am Helden, Lebensleiste der Gegner bleibt, keine gelbe Eigenschaftszeile über Eliten („R“), dritte Ladung der Samurai nur aus Combo-Hit 6, Untergrenzen für Gegnerschaden (7 / 10 / 25 / 20 %) und Gedränge 12,5 % je 0,5 s, Bosse × 0,7 (`BOSS_HP_FACTOR` 4,2), Start mit 72 statt 48 Gegnern. Tod in Minute 13–14: Ursache nicht gefunden, dafür eine Todesanzeige (`hurt_log_add`, `hurt_lethal_text`); die Gewitterwolke stellt der Nutzer zurück.
- Dateien: `scripts/gameplay`, `boss_combat`, `boss_hazards_v2`, `foe_heavy`, `dragon_ultimate`, `hydra_attacks`, `world_progression`, `atmosphere`, `survivor_balance`, `combo_charges`, `audio_manager`, `hud`, `run_lives`, `savegame`, `reset_round`, `ObjectPlayer` Create/Draw, Telemetrie (`QA/tools/telemetry_injections.py`, `qa_telemetry.gml`), Harnesses; Doku: [[Kampf & Begegnungen]], [[DECISIONS]], [[Bugs & Ideen]], Roadmap K51, Systemnotizen.
- Tests: Stufe 3 PASS (regression 628, feature 1234, boss 287, level 46, visual 30, world 230, docs, effects, anchors, static); `qa` (vier Fehler behoben), `visual-qa` (Befunde in [[Bugs & Ideen]], Korrekturen folgen im Nachtrag).

### 2026-12-09 · Claude · Nachtrag zum Spieltest 09.12. abends
- Punkte 52–57 in [[Bugs & Ideen]]: Reaktionen bleiben im Baukasten, Lebensleiste der Gegner bleibt nach dem ersten Schaden, dritte Ladung der Samurai nur aus Combo-Hit 6, Gegner und Bosse (Balancing, Zahlen nach OK), Formen aus Techniken statt Sprites. Kanon: [[Progression & Builds]], [[Fähigkeiten, VFX & Audio]], [[Kampf & Begegnungen]] 8, [[Klassen]] 3. Kein Code.

### 2026-12-09 · Claude · Spieltest 09.12. abends gesammelt, Entscheidungen im Kanon
- Punkte 39–51 in [[Bugs & Ideen]] (Gewitterwolke, Grundgeschoss, Kugelhagel, Trefferblinken und Ton, Tod ohne erkennbare Ursache, „R“ über Rare-Gegnern, Elemente, Formen und Elementkugeln, schlichte Auto-Hits, neues HUD).
- Kanon: [[Progression & Builds]] „Formen und Elementkugeln“ und Elemente je Level, [[Kampf & Begegnungen]] 7 „Geschosse und Schussmuster“ und 9, [[Fähigkeiten, VFX & Audio]] „Auto-Hits aller Klassen schlicht“, [[Klassen]] 2 und 3, [[DECISIONS]]. Kein Code geändert; Umsetzung erst nach einem Plan.

### 2026-12-09 · Claude · Tiefe der schweren Hiebe der Samurai, Kuppel über den Beinen
- Neues Objekt `ObjectGroundFx` (Tiefe 80000) zeichnet im 2D-Level Einschläge, Reif und das Leuchten der Ladungen unter allen Figuren; im 3D-Level zeichnet `w3_draw_instances` dasselbe nach den Schatten (`scripts/render_fx` `ground_fx_draw`, `scripts/world3d`, `objects/ObjectController`). Die Wellen verdecken keine Figur mehr: Maske aus dem Bild vor den Effekten (`scripts/samurai_heavy` `heavy_mask_take`, `shaders/sh_heavy_band`).
- Die helle Kuppel über ihren Beinen war das Leuchten der Ladungen (in Hüfthöhe über der Figur); es liegt jetzt flach an ihren Füßen (`scripts/combo_charges`, `scripts/spell_vfx` `vfx_glow_disc`, `scripts/abilities_v3`). Ausnahmeliste der Effektregeln nachgezogen (`tests/tools/vfx/effect_exceptions.json`).
- Doku: [[Klassen & Startwaffen]], [[Welt 3D]], [[DECISIONS]], [[Bugs & Ideen]].

### 2026-12-09 · Claude · Oberfläche nach Paket B: Linien, Namen, Tipps
- Elementfenster: Linien mit dunklem Rand und Hälften in den Farben beider Elemente, Namen der Elemente auf einem eigenen Feld, der Tipp eines Paares über die volle Breite mit zweifarbigem Band; der Tipp der Fusion steht rechts neben der Liste und nicht mehr über der gewählten Zeile (`scripts/menu_v3`).
- Test: `tests/ui_shot_harness.gml` (neue Aufnahme `spells-line-hover`). Doku: [[UI, HUD & Menüs]], [[Bugs & Ideen]].

### 2026-12-09 · Claude · Alte Grafik der Samurai entfernt
- 25 Sprites entfernt: Angriffsposen `spr_fg_samurai_attack1–3` (5 Richtungen je Pose) und die Tafeln `spr_fx_atk_samurai_hit1–9` und `_dis`; ihre Auto-Hits zeichnen keine Tafel und keinen gezeichneten Schwung mehr, ihre schweren Hiebe zeichnen das Band (`scripts/attack_fx`, `scripts/master_combat`, `scripts/talents`, `scripts/talent_v3`, `FirstGame.yyp`).
- Werkzeuge lesen die alten Bögen nicht mehr: `tests/tools/characters/import_samurai.py`, `tests/tools/vfx/import_attack_fx.py`. Test: `tests/feature_harness.gml`. Doku: [[Charaktergrafik]], [[Effekt-Bestand]], [[Talente]], [[Klassen & Startwaffen]], [[Techniken & Farben]], [[Bugs & Ideen]].

### 2026-12-09 · Claude · Schadenszahlen lesbar
- Jede neue Zahl eines Gegners steht eine Zeile über der obersten im Stapel, abwechselnd leicht links und rechts, und beginnt über der Lebensleiste; ist der Stapel voll, zählt sie zur obersten derselben Quelle dazu (`scripts/combat_feedback`). Vorher las sich zweimal 22 als „222“.
- Test: `tests/feature_harness.gml` (Stapel). Doku: [[Licht, Wetter & Effekte]], [[Bugs & Ideen]].

### 2026-12-09 · Claude · Spieltest 08.12., Paket C: Drei Combos der Samurai
- Combo 1 (40 je Hieb in 1 s), Combo 2 ab zwei Ladungen (drei Schnitte rundum), Finale mit drei Ladungen (Aufladen, Rundumschnitt, 5 s Schwertkreise); Treffer setzen nur die laufende Combo zurück (`scripts/samurai_heavy`, `scripts/talents`, `scripts/combo_charges`, `scripts/gameplay`, `scripts/class_weapons`, `scripts/hud`, `scripts/talent_v3`, `scripts/attack_fx`). Entladung und Makellos der Samurai entfernt.
- Nach visual-qa: Schwertkreise bleiben rundum voll bis zum Radius und beginnen außerhalb ihres Körpers, das Aufladen blitzt schneller und sein Licht wächst sichtbar (`scripts/samurai_heavy`).
- Auftrag an Codex: `FirstGame_ArtPack/characters/AUFTRAG_CODEX_SAMURAI_COMBOS_2026-12.md`. Tests: `tests/feature_harness.gml` (Folge, Ladungen, Combo 2, Finale). Kanon: [[Klassen]], [[Progression & Builds]], [[DECISIONS]]; [[Klassen & Startwaffen]], [[Talente]], [[Effekt-Bestand]], [[UI, HUD & Menüs]], [[Bugs & Ideen]].

### 2026-12-09 · Claude · Spieltest 08.12., Paket B: Lesbar wie eine Sammelkarte
- Reaktionen als Gleichung mit kurzer Zeile im Elementfenster und an den Linien (`scripts/menu_v3`, `scripts/reactions`), „Combo-Hit“ in allen Texten (`scripts/talents`, `scripts/spell`, `scripts/spell_variants`, `scripts/abilities_v3`, Katalog neu erzeugt), Fusion entschlackt (`scripts/spell_ui_v2`).
- Symbole bei Codex bestellt: `FirstGame_ArtPack/ui/AUFTRAG_CODEX_SYMBOLE_REAKTIONEN_2026-12.md`. Tests: `tests/feature_harness.gml`, `tests/tools/build_spell_v2_catalog.py`. Kanon: [[Progression & Builds]], [[DECISIONS]]; [[UI, HUD & Menüs]], [[Zauber & Passiva]], [[Bugs & Ideen]].

### 2026-12-08 · Claude · Spieltest 08.12., Paket D: Held mit Morgenstern neu entworfen
- Entwurf in [[Klassen]] Abschnitt 3 „Held mit Morgenstern, neu“: Kugel an einer Kette mit Gewicht, bleibt liegen und wird geschleift, drei Combos mit eigenen Ladungen, Element auf Kugel und Schleifspur. Nur Doku, kein Code.
- Auftrag an Codex: `FirstGame_ArtPack/characters/AUFTRAG_CODEX_MORGENSTERN_KETTE_2026-12.md`. [[DECISIONS]] „Paket D“, [[Bugs & Ideen]] 34 (wartet auf Codex).

### 2026-12-08 · Claude · Spieltest 08.12., Paket E: Gegner sperren den Weg, Taumeln nur bei schweren Treffern
- Der Held läuft nicht mehr durch normale Gegner (`horde_block` in `scripts/gameplay`, aufgerufen aus `scripts/gameplay_polish`); Rolle, Sprung und Slide gehen hindurch, Bosse samt zweitem Zwilling sperren nicht. Gegner bleiben am Körper des Helden stehen (`enemy_pursue`).
- Taumeln nur bei schweren Treffern (`hit_is_heavy` in `scripts/combat_feedback`), Eliten durch Treffer nie (`scripts/samurai_heavy`); das perfekte Ausweichen öffnet sie weiter (`scripts/foe_heavy`, nur Kommentar).
- Tests: `tests/feature_harness.gml` (Sperren, Gleiten, Rolle, Heranlaufen mit Berührung, Taumeln); Stufe 3 PASS im fünften Lauf. Der Absturz 0xC0000005 der Testprogramme ist nicht nur ein Tonfehler (Befunde in [[Bugs & Ideen]]). Kanon: [[Kampf & Begegnungen]] 9, [[DECISIONS]]; [[Gegner & Spawns]], [[Spieler & Bewegung]], [[Bugs & Ideen]].

### 2026-12-08 · Claude · Spieltest 08.12., Paket A: Reaktion, Sturmtotem, Sprung der Eliten
- Die Reaktion beendet den ganzen Zustand samt Färbung (`scripts/reactions` `rx_spend`, `rx_frozen_look`; `scripts/gameplay`). Sturmtotem „Zwei Pfähle“: ein Pfahl je Auslösen, der ältere bleibt (`scripts/abilities_v3`). Sprung der Eliten mit Ausholen, Bahn und voller Warnfläche (`scripts/survivor_balance`, `scripts/hazard_looks`).
- Tests: `tests/feature_harness.gml` (drei neue Prüfungen). Stufe 3 PASS: regression 628, boss 287, level 46, world 230, feature 1207 (nach einer Korrektur der eigenen Totem-Prüfung). Kanon: [[Progression & Builds]], [[Kampf & Begegnungen]], [[DECISIONS]]; [[Zauber & Passiva]], [[Gegner & Spawns]].

### 2026-12-08 · Claude · Dritter Spieltest des Nutzers gesammelt
- Diktat beim Spielen als Punkte 27–37 in [[Bugs & Ideen]]: Reaktion frisst den Zustand, Reaktionen als Schlüsselwörter, Oberfläche wie Sammelkarten, „Combo-Hit“, Fusion entschlacken, Samurai-Combo neu, Morgenstern neu, gefährlichere Gegner (mit Vorschlägen), Sturmtotem, Ansturm der Wächter. Nichts umgesetzt; Ausführung erst nach einem Plan.

### 2026-12-08 · Claude · Burg Nebelgrat Teil 4: Ausgestaltung und Einbau
- Burg aus dem Bausatz gesetzt: `nebelgrat/quellen/ausgestalten_nebelgrat.py` schreibt `platzierung.json` (406 Plätze: Mauern aus Modulen, Tore mit Fallgittern, Räume mit Laternen und Bannern, Ausstattung, Klippen in drei Stufen, Gras und Bodenbeläge) und die Bodenkarten; `build_kit.py --world nebelgrat` schreibt `datafiles/world3d/nebelgrat/` (266 Dateien, 17 MB).
- Licht: warmes Grundlicht der Räume (`inner_col`, `u_inner_col` in `shaders/sh_w3_world`), Raumlicht bis an die Außenseite der Wände (`scripts/world3d`); Schieferplatten halb so groß (`materialien_nebelgrat.py`).
- Tests: `tests/world_harness.gml` (Fall `castle`: Bausatz, Ausblenden, Lichter, Fallgitter), `tests/scene_harness.gml`, `tests/tools/record_scene.py` (`w3tour --level 3`). Stufe 3 PASS (regression 628, feature 1201, boss 287, level 46, world 230). `qa` und `visual-qa` gelaufen, Befunde behoben oder in [[Bugs & Ideen]].
- Doku: [[Welt 3D]], [[Level & Welten]], [[Tests & QA]], [[Visuelles Leitbild & Animation]] 4.3, [[DECISIONS]], Roadmap K50.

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
