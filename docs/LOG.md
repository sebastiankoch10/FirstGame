---
tags: [log]
updated: 2026-12-07
---
# Änderungslog (neueste Einträge oben, je 2–5 Zeilen). Ältere Einträge: [[LOG_2026]]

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

### 2026-12-06 · Codex · Wald-Bausatz (Paket 2)
- `FirstGame_ArtPack/world3d/level1/bausatz/`, `materialien/` und `quellen/` um 68 Teile für den bestätigten Mondpilz-Look erweitert. Darunter drei Zugangsverschlüsse, eine Variante für die Südseite, und fünf Fundorte. Export, Format und Kontaktbogen PASS, Einbau/Laufzeit NOT RUN.

### 2026-12-06 · Codex · Fünf Fundorte des versunkenen Tempels
- Neue Teile `FirstGame_ArtPack/world3d/level2/bausatz/fundort_*/` mit jeweils freier Mitte und einem Licht-Marker. Quelle und Vorschau unter `level2/nachtraege/`. OBJ/MTL und Format PASS, Import/Laufzeit NOT RUN.
- Zugehörige Restposten: Golem `13fc59844`, Nordblitze `7c13b1bb8`, Partikelsymbol `4b056d0da`, Plattennormale `323fee9d1`.

### 2026-12-06 · Codex · Schiefe Bodenplatte
- FirstGame_ArtPack/world3d/level2/bausatz/bodenplatte_schief · Zwei Normalen im exportierten OBJ korrigiert, Geometrie und Raster gleich. Export PASS, Einbau und Laufzeit NOT RUN.

### 2026-12-06 · Codex · Elementarpartikel
- FirstGame_ArtPack/ui/elementarpartikel · Zwei separat gezeichnete Symbolgrößen mit ruhiger Schleife. Format PASS, Einbau und Laufzeit NOT RUN.

### 2026-12-06 · Codex · Nordblitze
- FirstGame_ArtPack/vfx/stil_2026-12/reaktionen/gewitterwolke_schlag_nord · Sieben Nordvarianten mit eigenen Wolkenpunkten. Format PASS, Einbau und Laufzeit NOT RUN.

### 2026-12-06 · Codex · Urgolem
- FirstGame_ArtPack/vfx/stil_2026-12/formen/urgolem · 96 Bilder in acht Richtungen, Wurfanker in Spalte 2. Format PASS, Einbau und Laufzeit NOT RUN.

### 2026-12-06 · Claude · Grundrisse Wald und Tempel, Zugang zum Bossplatz wechselt je Lauf
- Nutzer: Der Zugang zum Bossplatz ist je Lauf ein anderer (jedes Level, ab Minute 25); Levelfolge im Spiel Wald 1, Tempel 2, Versunkener Tempel 3. Kanon [[Kampf & Begegnungen]] 10, [[DECISIONS]]. Im Spiel noch nicht umgesetzt (Teil 2 desselben Auftrags).
- Ein Werkzeug für alle Grundrisse: `tests/tools/world3d/build_grundriss.py` (ersetzt `build_grundriss_level2.py`; der Grundriss des Versunkenen Tempels kommt unverändert heraus), Ordner je Welt in `tests/tools/assets/art_paths.py`. Neu: `FirstGame_ArtPack/world3d/level1/grundriss/` (74 Elemente, die sieben Schauplätze von Codex) und `tempel/grundriss/` (67 Elemente, die sechs Orte von Codex), je fünf Zugänge zum Bossplatz. Prüfung der Grundrisse PASS.
- Aufträge an Codex ergänzt (Wald dritte, Tempel zweite Fassung): fünf verschiedene Zugänge, Verschlussteile, Regeln für Bäume. [[Welt 3D]] nachgezogen. Suite `docs` PASS.

### 2026-12-06 · Codex · Tempel-Stilprobe und Wald-Stilrichtung
- `FirstGame_ArtPack/world3d/tempel/`: Haupthof mit Bodensiegel, offenem Säulengang, zwei Feuern, Waldteilen und sechs geplanten Orten. Export und Format PASS, GameMaker-Import und Laufzeit NOT RUN.
- Der Nutzer bestätigte die Wald-Stilrichtung. Tempel-Paket 2 wartet auf das Urteil zur eigenen Stilprobe.

### 2026-12-06 · Codex · Verzauberter Wald, Stilprobe
- `FirstGame_ArtPack/world3d/level1/`: frei komponierte Mondpilzruine, 18 Teile, vier Bodenkacheln und zwei Eevee-Vorschauen mit und ohne ausgewählte Krone. Die README nennt sieben Schauplätze einschließlich Bosslichtung am Tempeltor.
- Export und Format PASS. GameMaker-Import und Laufzeit NOT RUN. Paket 2 wartet auf das Urteil zur Stilprobe.

### 2026-12-06 · Claude · Drei Level als Weg: Wald-Auftrag geändert, Auftrag Tempel neu
- Nutzer: Wald → Tempel (neues Level 2) → Versunkener Tempel (bisher Level 2); ab Minute 25 zum Übergang ins nächste Level; Wald mit kreativer Freiheit, ohne Tempelhof. Kanon ([[Leitbild]], [[Kampf & Begegnungen]] 10, [[Visuelles Leitbild & Animation]] 4.3, [[Progression & Builds]]), [[DECISIONS]], Roadmap K48/K49, [[Welt 3D]], [[Bugs & Ideen]].
- Geändert: `FirstGame_ArtPack/world3d/AUFTRAG_CODEX_WELT3D_LEVEL1_2026-12.md` (zweite Fassung). Neu: `FirstGame_ArtPack/world3d/AUFTRAG_CODEX_WELT3D_TEMPEL_2026-12.md`.
- Kein Spielcode geändert, die Levelfolge im Spiel ist nicht umgestellt. Suite `docs` PASS.

### 2026-12-06 · Claude · Aufträge an Codex: Level 1 in 3D und Restposten
- Nutzer: Level 1 wird 3D wie Level 2 und sieht aus wie der heutige Pixelwald. Kanon ([[Visuelles Leitbild & Animation]] 4.3), [[DECISIONS]], Roadmap K48, [[Welt 3D]], [[Bugs & Ideen]].
- Neu: `FirstGame_ArtPack/world3d/AUFTRAG_CODEX_WELT3D_LEVEL1_2026-12.md`, `FirstGame_ArtPack/vfx/AUFTRAG_CODEX_RESTPOSTEN_2026-12.md`, Referenzbilder `FirstGame_ArtPack/world3d/level1/referenz/` (Aufnahme `record_scene.py world`).
- Kein Spielcode geändert. Suite `docs` PASS; Einbau nicht begonnen, der Plan liegt dem Nutzer vor.

### 2026-12-06 · Claude · Teil B: ein Aussehen für alle Effekte (Gruppe a, Prüfung, Aufräumen)
- Regel im Kanon ([[Visuelles Leitbild & Animation]] 8.3/8.4, [[Leitbild]], [[Fähigkeiten, VFX & Audio]], [[Techniken & Farben]], [[DECISIONS]]): eine Pixelgröße, Formen nur von Codex, nichts auf einen Radius skaliert. Umsetzung in `scripts/technique_fx` (`tech_fill`, Gruppen statt Faktor, Ringband ohne Risse), `attack_fx`, `class_weapons`, `spell_v2`, `spell_vfx`, `hazard_looks`, `forest_enemies`, `passives_v3` und 13 weiteren Skripten; Auto-Hit- und Gegnertafeln neu importiert (Faktor 1), 37 alte Sprites und tote Funktionen entfernt, `FirstGame.yyp` neu geschrieben.
- Neu: `tests/tools/vfx/effect_rules.py` mit `effect_exceptions.json` (Suite `effects` in `tests/tools/qa.py`), Checkliste E1–E5 in `.claude/agents/visual-qa.md` und `.codex/agents/visual-qa.toml`, [[Effekt-Bestand]], Auftrag an Codex (geliefert 06.12., Einbau offen).
- Tests Stufe 3: PASS `docs`, `effects`, `anchors`, `static`, `regression` 627, `feature` 1171, `boss` 235, `level` 48, `visual` 30, `world` 142; `perf`, `review`, Simulationen NOT RUN. Aufnahmen vorher und nachher (acht Szenen), `visual-qa` einmal; Befunde in [[Bugs & Ideen]].

### 2026-12-06 · Codex · Effektformen im Raum

- Drei Pakete unter `FirstGame_ArtPack/vfx/stil_2026-12/raum/` und `FirstGame_ArtPack/vfx/attacken_2026-12/nachtrag/`. Bossformen, Einzelklinge, Seele, Pfeil, zwölf Teilchen und vier 4×6-Auto-Hit-Tafeln.
- Format und technische Sichtprüfung PASS. GameMaker-Import und Laufzeit NOT RUN. Manifeste und Kontaktbögen stehen in der ArtPack-Übersicht.

### 2026-12-05 · Claude · Teil A: Arbeitsstruktur gestrafft (nur Doku und Agenten-Dateien)
- `AGENTS.md` neu gefasst (253 → 116 Zeilen, 34,6 → 16,7 KB): nur dauerhafte Regeln; neu „ein Auftrag, ein Commit“, „Plan abnicken, dann ohne Rückfragen“, „immer vorher fragen“ (mit Push), „Vor dem Commit“. `CLAUDE.md` gekürzt.
- `.claude/agents/qa.md` und `.codex/agents/qa.toml`: Prüfer vor dem Commit statt Suiten-Starter. Doku: [[Review-Center]] (Regeln im Einzelnen), [[Tests & QA]], [[00_Index]], [[DECISIONS]], [[Bugs & Ideen]] (Spieltest-Wünsche präzisiert, Regelkarte später). docs-Suite PASS.

### 2026-12-05 · Claude · Jedes Level zum Testen wählbar (Entwicklungs-Builds)
- `scripts/level_worlds` (`campaign_unlocked` mit `boss_test_enabled`, `campaign_level_cleared`: kein Fortschritt vor dem Stand des Spielstands), `scripts/title_menu` (Levelwahl zeigt „Test“). Doku: [[Level & Welten]], [[DECISIONS]], AGENTS.md. Kompilieren PASS; Suiten NOT RUN (Nutzer: kleine Änderung, nicht groß testen).
- Levelwahl zeigt Level 2 als „Versunkener Schrein“ statt als Wald (`world_name` in `level_definitions`, `title_levels_draw`); ohne Vorschaubild, bis es eines gibt.

### 2026-12-05 · Claude · Level 2 vollständig in 3D: Welt von Codex, Pixeleffekte, Verlauf, Fundorte, Reaktionsnachtrag
- Welt und Licht: `scripts/world3d` (Plätze je Matrix, Lichter, Mondschatten, Wegfeld, `w3_kit_add`, `w3_hero_behind`), Shader `sh_w3_world`, `sh_w3_water`, `sh_w3_post`, `datafiles/world3d/level2/` (102 Dateien), `scripts/w3_level2`; Werkzeuge `build_level2_kit.py`, `convert_obj.py`, `write_level2_data.py`, `setup_level2_resources.py`.
- Pixeleffekte: neu `scripts/w3_pixfx` (Flammen, Wasserringe, Nebelbänke), Materialrampen `water` und `mist` in `style_colors`; `ObjectController` Draw End und Step. Verlauf: `world_progression`, `level_worlds`, `boss_combat`, `atmosphere`, `weather`, `gameplay`, `master_world`, `fx_character`, `ObjectMonster` Create.
- Fundorte, Ziele, Karte, Gamepad im 3D-Level: `run_progress` (`run_progress_w3_build`), `world_map`, `pad_input`. Reaktionsnachtrag: `reactions` (`rx_strike` mit schrägen Bögen, große Zündung, Gabenformen), `technique_fx`, `ObjectBossMonster` Create und Draw, `import_techniques.py` (291 Sprites, 77 neu).
- Tests: `tests/world_harness.gml` (Fall `shrine` erweitert), `tests/feature_harness.gml` (Bögen, Blitzwahl, Gabe), `tests/scene_harness.gml` und `record_scene.py` (`techrx` mit fünf neuen Blöcken, `w3tour` mit Wand und Fundorten), `qa.py`. Wegfeld der Horde: Gegner bleiben darauf, bis die Linie zum Helden frei ist (`w3_nav_dir`, `ObjectMonster` Create). QA Stufe 3: PASS docs, anchors, static, regression 627, feature 1171, boss 235, level 48, visual 30, world 142.
- Doku: [[Welt 3D]], [[Weltkarte & Laufziele]], [[Zauber & Passiva]], [[Techniken & Farben]], [[Licht, Wetter & Effekte]], [[Level & Welten]], [[Gegner & Spawns]], [[Kampf & Begegnungen]], [[Tests & QA]], [[DECISIONS]], [[Bugs & Ideen]], Roadmap K47, AGENTS.md; ältere Einträge (03.12.) nach [[LOG_2026]].

### 2026-12-05 · Codex · Reaktionsnachtrag und Pixeleffekte für Level 2
- Acht neue Grafikordner unter `FirstGame_ArtPack/vfx/stil_2026-12/`: Wolkenblitze mit je zwei Ansätzen, Zündung in Bossgröße, drei Gabenformen sowie Flammen, Ringe und Schwaden. Format und technische Sichtprüfung PASS. Einbau und Laufzeitprüfung NOT RUN.

### 2026-12-05 · Codex · K47 Bausatz und Ausgestaltung
- 65 Bauteile, 16 Kaustikbilder, 2337 Platzierungen über 56 Ankern des bestehenden Grundrisses sowie Blender-Quellen und vier Ansichten in `FirstGame_ArtPack/world3d/level2/`. Export und Platzierung PASS. Einbau und Laufzeitprüfung NOT RUN. Siehe [[Welt 3D]].
