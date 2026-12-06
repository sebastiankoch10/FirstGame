---
tags: [log]
updated: 2026-12-06
---
# Änderungslog (neueste Einträge oben, je 2–5 Zeilen). Ältere Einträge: [[LOG_2026]]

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

### 2026-12-05 · Claude · Level 2 „Versunkener Schrein“ läuft in 3D (Stufe 1 und 2)
- Neu: `scripts/world3d` (Kamera, Renderer, Kollision, zwei Ebenen), `scripts/w3_level2` (Spieldaten aus dem Grundriss), Shader `sh_w3_world`, Raum `RoomShrine`, `datafiles/world3d/level2/` (Bausatz von Codex), `ObjectController` Draw Begin; Werkzeuge `tests/tools/world3d/write_level2_data.py`, `build_level2_kit.py`, `setup_level2_resources.py`.
- Einordnung der Zeichnungen: Figuren, Codex-Bögen und Texte aufrecht am Fußpunkt, Flächen und Warnungen am Boden (`technique_fx`, `reactions`, `combat_feedback`, `attack_fx`, `spell_v2`, `forest_enemies`, `equipment`, `spell_world_v2`); `level_worlds` (Level 2 → `RoomShrine`), `render_pipeline` (`w3_present`).
- Tests: Runner und `qa.py` nehmen `datafiles/` mit; Feature prüft die Kamerarechnung; Aufnahme `record_scene.py --level 1`, `--at`, `--full`, `w3tour`. Stufe 3 PASS: docs, anchors, static, regression 627, feature 1165, boss 235, level 48, visual 30, world 100. Doku: [[Welt 3D]], [[Level & Welten]], [[Rendering & Pixelraster]], [[Tests & QA]], [[DECISIONS]], AGENTS.md.

### 2026-12-05 · Claude · Reaktionsbögen von Codex eingebaut
- Import `import_techniques.py` (99 `spr_tech_rx_*`); `scripts/reactions`: `rx_ignite` → Zündbogen am Körper → Form auf dem Zündbild (`rx_react`) → `rx_fire` auf dem Trefferbild; Felder mit Aufbau (`RX_HOLD_IO`), Formen am Körper (`rx_body_*`, Ferne in `ObjectMonster` Draw), Wolkenschläge (`rx_strike`), Seelenflammen-Sprung, Heilfunken.
- `technique_fx`: Bögen mit vier Spalten, Element je Ebene; `style_colors`: Materialrampen `style_material`, `style_ramp_any`; Namen der Reaktionen in der Lesbarkeitsebene (`Draw_73`); Prisma-Strahlen in Licht (Fehler).
- Tests: Feature prüft Zündung → Form → Schaden, Bögen, Felder, Körperformen; Aufnahme `record_scene.py techrx` (neu). Doku: [[Zauber & Passiva]], [[Techniken & Farben]], [[Licht, Wetter & Effekte]], [[Tests & QA]], [[DECISIONS]], [[Bugs & Ideen]].

### 2026-12-05 · Codex · 3D-Stilprobe und Elementreaktionen
- Paket 1 „Versunkener Schrein“: neun Blender-Teile mit OBJ/MTL, UVs, Material-/Leuchttexturen, Markern, Biegegewichten und zwei Eevee-Bildern (`FirstGame_ArtPack/world3d/level2/README.md`); Bausatzausbau wartet auf die Look-Entscheidung des Nutzers.
- Alle zwölf Reaktionsgruppen geliefert (`FirstGame_ArtPack/vfx/stil_2026-12/reaktionen/README.md`): 15 Ordner/81 Ebenen-PNGs, sieben Zündzeilen, Schleifen mit Aufbau/Vergehen, kein Haki. PASS: docs, Export-, Format-, Größen-, Loopheuristik- und unabhängige technische Sicht-/Werkzeugprüfung. Import/Laufzeit NOT RUN; kein Spielcode, keine Ressourcen, kein Push.

### 2026-12-05 · Claude · 3D-Welt gestartet, Altmodus und Haki raus, Tests überarbeitet
- 3D-Welt für Level 2 (Nutzer): Kanon ([[Leitbild]] G8, [[Visuelles Leitbild & Animation]] 4.3, [[Technische Architektur]] R5, Roadmap K47, [[DECISIONS]]), Codex-Aufträge `FirstGame_ArtPack/world3d/AUFTRAG_CODEX_WELT3D_LEVEL2_2026-12.md` und Reaktionen, Grundriss und Werkzeuge `tests/tools/world3d/` (`build_grundriss_level2.py`, `preview_camera.py`, `convert_obj.py`), neue Notiz [[Welt 3D]]. Im Spiel noch nichts 3D.
- Altmodus komplett raus: alte 18 + 18 Fähigkeiten aus `spell`, `spell_v2`, `cast_spell`, `spell_vfx`, `fx_spells`, `apply_passives`, `gameplay`, `class_weapons` (alte 4-/12-Schritt-Abfolge), `talents`, `spell_ui_v2`, `spell_choices_v2` u. a.; Katalog 12 + 12 (`build_spell_v2_catalog.py`); Suite `classes`, Ability-Bench, Copilot-Agent und 35 alte Berichte gelöscht; Geometrie-Prüfungen in die Boss-Suite (`units`).
- Haki raus (Rang 9 nicht stärker, Technikbögen zeigen Stufe 6), Filter-Probe im Code entfernt; Agenten `.claude/agents/*`, `.codex/agents/*`, `tests/tools/qa.py`, Telemetrie-Anker (`class_move_release`). Ressourcen-Entfernung wartet auf geschlossenes GameMaker ([[Bugs & Ideen]]).

### 2026-12-05 · Claude · Reaktionen: Abschluss zündet, Zustand am ganzen Körper, Linienfenster, Testhilfen
- Nur Hit 3, 6, 9 mit Element zünden (Stempel für Geschosse und späte Flächen), Zündmoment (Aufblitzen, Anschwellen, kleiner Funkenstoß), Reaktionsnamen in Großbuchstaben (vorher nur der erste Buchstabe sichtbar): `scripts/reactions`, `spell` (Quelle an `rx_weapon_hit`), `class_weapons`.
- Ganzkörper-Zustand, Eis hellblau mit angehaltenem Bild, Blitz zuckt: `gameplay` (`enemy_draw`), `ObjectMonster` Create, Puppe in `test_room`.
- Fenster der Verbindungslinien im Zauber-Reiter (`menu_v3`), Spawn-Anzahl in Zehnern (`test_room`), Knopf „Stufenaufstieg (Test)“ über den Testhilfen (`hud`).
- Tests: Feature-Stufe 19 erweitert; Szene `combat --learn` und Reaktionszahl im Ergebnis (`record_scene.py`, `scene_harness.gml`). Doku: Progression & Builds, Fähigkeiten VFX & Audio, Kampf & Begegnungen, DECISIONS, Zauber & Passiva, Gegner & Spawns, UI HUD & Menüs, Boss-Testmodus, Bugs & Ideen.

### 2026-12-05 · Claude · Urteil zur HD-2D-Probe
- Nutzer: Filter-Probe abgelehnt, gemeint war eine 3D-Welt; später ein Level in 3D. Eingetragen: [[DECISIONS]], [[Roadmap & Vertical Slice]] Zeile 14, [[Bugs & Ideen]], [[Rendering & Pixelraster]], HANDOFF. Code unverändert.

### 2026-12-04 · Claude · HD-2D-Probe (nur Versuch, Entscheidung offen)
- Neu: `scripts/render_hd2d`, Shader `sh_hd_ramp|dof|fog|read`, Sprites `spr_tech_klingenwirbel_f|k|n` (`import_techniques.py`); Haken in `render_pipeline`, `render_fx`, `ObjectController` Draw End, `style_colors` (`style_ramp_set`), `technique_fx`, `gameplay_polish`, `abilities_v3`, `fx_character`; Schalter in `menu_v3` (Optionen) und `test_room` (Testmenü).
- Messung und Bilder: `tests/perf_harness.gml` (`FG_PERF_HD2D=1`), Szene `hd2d` in `tests/scene_harness.gml` und `tests/tools/record_scene.py` (Welt steht für ein Bildpaar still).
- Doku: [[Rendering & Pixelraster]], [[Tests & QA]], [[UI, HUD & Menüs]], [[Boss-Testmodus]], [[Licht, Wetter & Effekte]], [[Roadmap & Vertical Slice]] Zeile 14, [[Bugs & Ideen]].

### 2026-12-04 · Claude · Spieltest abends: 3 + 3 Plätze, zähere Horde, Begleiter, feinere Effekte, Elementfenster
- Spiel: `spell` (3 + 3), `survivor_balance`/`gameplay`/`forest_enemies`/`boss_combat` (Tempo, Nachschub, Abstand, ×5 Leben, +6 % je Stufe), `spell_variants`/`abilities_v3`/`arcanist_fox` (`companion_spot`, Totem fest, Klingen, Wirbelsturm), `technique_fx`/`atmosphere`/`spell_vfx`/`spell_v2`/`fx_particles` u. a. (eine Pixelgröße, `light_own`, keine Ringe).
- UI: `menu_v3` (Elementfenster, halbe Beschreibung, Anzeige, Upgrade-Pfeil), `spell_ui_v2` (Fusion, Wahlränge), `hud`, `elements`, `reactions` (`rx_owned`), `equipment_ui`, `render_pipeline`; Hirschgeist 2/3 (`import_techniques.py`).
- Doku: Leitbild, Progression & Builds, Kampf & Begegnungen, Fähigkeiten/VFX, Techniken & Farben, Klassen, DECISIONS, acht Systemnotizen, [[Bugs & Ideen]]; LOG-Einträge vom 02.12. ins Archiv.
- QA Stufe 3: alle Suiten PASS (feature nach Anpassung der Prüfungen auf drei Plätze).

### 2026-12-04 · Claude · K46 zweite Codex-Lieferung im Spiel
- Import: 11 Bögen und Figur Eisgeist (`tests/tools/vfx/import_techniques.py`, 116 Sprites). Neue Hilfen in `scripts/technique_fx`: `tech_band_ring`, `tech_crest_ring|line|burst`, `tech_front_draw`, Ramp für graue Figuren; `tech_anchor` als Tabelle, `tech_fx_add` mit Verzögerung.
- Einbau: Ringband (Feuerringe, Feuer-Eis-Ring, Giftring der Sumpfbrut; `hz_band_ring` in `hazard_looks`, `boss_choreo`), Nova-Ring (Zwillinge, Erdung, Notwehr), Bodenwelle (Frostnova `spell_vfx`/`cast_spell`, Gletscher `reactions`, Bebenschritt `abilities_v3`), Front (Sumpfwelle), Schlagbögen (`master_skeleton`, Hirschgeist `spell_variants`), Körperaura (`elite_aura_draw`, `ObjectMonster` Draw), Eisgeist (`combo_charges`).
- Nicht eingebaut (Widerspruch): Klingenwirbel, Front für den Flügelsturm. Szene `techbook` und `techfoe` erweitert (`tests/scene_harness.gml`). Doku: [[Techniken & Farben]], [[Licht, Wetter & Effekte]], [[Charaktergrafik]], [[Gegner & Spawns]], [[Telegraphs & Gefahrenflächen]], [[Tests & QA]], [[DECISIONS]], [[Bugs & Ideen]], Roadmap K46.
- QA Stufe 3: alle Suiten PASS (regression 841, feature 1165, boss 199, level 48, classes 151, visual 30, world 100). Vier neue Nutzerwünsche (Begleiter, Totem, Feuerball, Tornado) auf Wunsch zurückgestellt, Befunde in [[Bugs & Ideen]].

### 2026-12-04 · Codex · K46 zweite Grafiklieferung
- Neue Quellen: vier Welle/Ring-Familien, kleine Skelett-/Hirschgeistbögen, Klingenwirbel, Eisgeist und Körperaura (`FirstGame_ArtPack/vfx/stil_2026-12/`); Prompts, drei Ebenen, Kontakt/WebP, Grautreppe und Raster. Kein Import oder Spielcode.
- Offline-Werkzeuge: `prepare_technique_delivery2.py`, gezielte Erweiterungen `prepare_technique_book.py`; Soll/Quellen in [[Techniken & Farben]], Systemnotizen [[Licht, Wetter & Effekte]]/[[Charaktergrafik]], HANDOFF, DECISIONS und [[Bugs & Ideen]]. PASS: Format global37/neu8, docs, technische Sicht-/Werkzeugprüfung; Laufzeit NOT RUN.

### 2026-12-04 · Claude · K46 Rest: Technikbuch auf allen Bossen, Begleitern und Rang 9
- Neu eingebaut: Flug (`tech_flug_draw`: Frostlanze, Seelen, alle Bossgeschosse, Wurfkugel), Kette an jedem Ziel, Fläche für bleibende Bossflächen (`hz_act_field`), Einschlag für kurze Bossschläge (`hz_tech_activate`), Fall vor Meteor/Eisregen (`hz_tech_pre`), Beschwörung/Vergehen aller Begleiter (`tech_summon`), Haki-Kranz auf Rang 9 (Rampe `100+el`, `tech_anchor`), Staubkranz (`scripts/technique_fx`, `hazard_looks`, `boss_hazards_v2`, `boss_combat`, `abilities_v3`, `spell_variants`, `combo_charges`, `gameplay_polish`, `style_colors`; Import 78 Sprites).
- Drachenkopf überstrahlt: Ursache die Zündung der drei Strahldurchgänge (allgemeiner Blitz am Maul), jetzt weicher Puls vor dem Maul (`hazard_looks`); belegt mit `dragon/shots.json` (Zustand je Bild, `tests/scene_harness.gml`, `record_scene.py`).
- Elementfarben aus der Tabelle (`combo_charges`, `spell_variants`, `abilities_v3`, `boss_combat`, `fx_attacks`), Dornen Erde statt Feuer (`hazard_fx`). Neue Szenen `techfoe`, `techmini`; Doku: [[Techniken & Farben]], [[Licht, Wetter & Effekte]], [[Tests & QA]], DECISIONS, Bugs & Ideen, Roadmap.

### 2026-12-04 · Claude · K46 Block 1–4: Technikbuch von Codex im Spiel
- Block 1 Licht und Farben aus der Tabelle: `style_kind_element`, Treffer und Geschosse (`scripts/combat_feedback`), Kettentreffer Blitz (`gameplay_polish`, `spell_variants`), Licht von Aufladung, Strahl, Status und Void (`scripts/atmosphere`), Feuerringe mit Licht auf dem Band (`scripts/hazard_looks`, behebt den grünen Drachen), `combo_charges`, `abilities_v3`; Burst-Zeitablauf (`scripts/spell_v2`).
- Block 2–4: neues Skript `scripts/technique_fx`, Import `tests/tools/vfx/import_techniques.py` (61 Sprites `spr_tech_*`/`spr_form_*`), dunkler Fuß im `sh_fx_ramp` (`style_ramp_begin(..., true)`). Einschlag (Feuerball, Sonnenurteil, Drache Meteor und Magma), Fall (Sternenfall), Lichtsäule (Sonnenurteil), Aura mit Bruch (`scripts/passives_v3`, `ObjectPlayer` Draw), Wirbel (`scripts/hazard_depth`), neun Figuren (`spell_variants`, `abilities_v3`, `combo_charges`); Ebenen in `ObjectController` Draw_73, Step.
- Doku: [[Licht, Wetter & Effekte]], [[Charaktergrafik]], [[Techniken & Farben]] (Bewertungen, 12 Bilder neu), [[DECISIONS]] (4 Zeilen), [[Tests & QA]], [[Bugs & Ideen]], Roadmap K46, AGENTS.md (Werkzeug), `art_paths.py`; Szene `techbook` mit Begleitern (`tests/scene_harness.gml`).
- Tests: `qa.py` Stufe 3 PASS (regression 841, feature 1165, boss 199, level 48, classes 151, visual 30, world 100, docs, anchors, static); IDE-Ordner für `spr_tech_*`, `spr_form_*`, `technique_fx` (`tests/tools/assets/ide_folders.py`).

### 2026-12-04 · Claude · K46 Block 0: Fassung B, Feedback zur Farbtafel
- Fassung B „Sternlicht“ gewählt; A und C samt Umschalter entfernt (`scripts/style_colors`, `fxp_lut` in `scripts/fx_particles`), Aufnahme `techplate` statt `styleplate`/`styleboss` (`tests/scene_harness.gml`, `tests/tools/record_scene.py`).
- Feedback: kleineres Leuchten des Flugs (`scripts/spell_vfx`, `scripts/atmosphere`); Feuerball-Explosion kompakt und bewegt, ohne Scheibe (`scripts/spell`, `scripts/spell_v2`, `scripts/gameplay`); Kettenblitz vom Helden, ein Burst je Ziel, gedämpft (`scripts/gameplay_polish`); Frostnova als Eiswelle (`vfx_ice_wave_draw`, `hzd_earth_wave` mit Palette, `scripts/cast_spell`, `scripts/hazard_depth`); Schlagbögen von Held und Samurai 0,4 und 85 % (`scripts/attack_fx`).
- Doku: [[Techniken & Farben]] (Regeln 2.1/2.2/2.6/2.8/2.10, Bewertungen, Farben nur B, Bilder erneuert, `tech_schlagbogen_held_b.webp` gelöscht), [[Visuelles Leitbild & Animation]] 8.2, [[DECISIONS]], [[Licht, Wetter & Effekte]], [[Tests & QA]], [[Bugs & Ideen]], [[Roadmap & Vertical Slice]] K46.
- Tests: `qa.py` Stufe 3 PASS (regression 841, feature 1165, boss 199, level 48, classes 151, visual 30, world 100, docs, anchors, static).

### 2026-12-04 · Codex · K46 Grafikpaket mit Python-Aufbereitung
- 11 Grundtechniken, 18 Bausteine, 9 Figuren unter `FirstGame_ArtPack/vfx/stil_2026-12/` mit Ebenen, Rang-/Variantenbögen, Quellen/Prompts, 38 READMEs und Vorschauen; frühere Flug-Fehlversuche entfernt. [[Techniken & Farben]] verlinkt die neuen Referenzen; [[HANDOFF]], [[Bugs & Ideen]], [[Licht, Wetter & Effekte]], [[Charaktergrafik]], [[DECISIONS]].
- Offline-Werkzeuge `prepare_technique_book.py`, `prepare_technique_figures.py`, Quellpfad in `art_paths.py`. Formatchecks PASS (29 Effektordner, 9 Figuren); technische Sichtbefunde korrigiert. Kein Einbau, keine Spielwerte/-ressourcen, keine künstlerische Abnahme und kein Push.

### 2026-12-04 · Claude · K46 Technikbuch als Nachschlagewerk, Farbwahl an Techniken
- Neu: [[Techniken & Farben]] (11 Grundtechniken mit Ebenen, Phasen, Stufen 1/6/9, Bewertung „heute“; 18 Bausteine plus was das Spiel macht; Farbrampen aller Fassungen; Attacke → Techniken für 12 + 12 Fähigkeiten, 15 Reaktionen, Auto-Hits, Bosse, Gegner), Bilder `docs/Design/Bilder/Techniken/`; Index, AGENTS, [[Visuelles Leitbild & Animation]] 8.9 (Tabelle → Verweis), [[Fähigkeiten, VFX & Audio]] (Technikbuch statt je Fähigkeit).
- Regeln: 4 + 4 Plätze und 12 + 12 im Angebot (AGENTS, [[Progression & Builds]], [[Klassen]], [[UI, HUD & Menüs]], [[Zauber & Passiva]]), Octopath als Qualitätsrichtung (Leitbild G10, [[Assets & Pipeline]], 8), DECISIONS (4 Zeilen), [[Bugs & Ideen]] (schwache Effekte, Drache grün, Vorschläge), Roadmap K46.
- Aufnahmen: `record_scene.py techbook|techboss` neu, `styleplate` an Techniken (`sc_style_list`, `sc_style_spots`; `tests/scene_harness.gml`, `tests/tools/record_scene.py`, [[Tests & QA]]). Tafel `FirstGame_ArtPack/vfx/stil_2026-12/tafeln/K46_Farbwahl_Techniken.jpg` ersetzt `K46_Fassung_A|B|C.png`.
- Fehler aus der Grundlage vom 03.12. behoben (Tafel zeigte Blitz in allen Fassungen blau): Kettenblitz und sein Licht aus der Tabelle (`chain_visual_draw` in `scripts/gameplay_polish`, `scripts/atmosphere`), Burst-Bild für Blitz und Arkan über die Rampe (`spell_fx_draw` in `scripts/spell_v2`); [[Licht, Wetter & Effekte]].

### 2026-12-04 · Codex · K46 Technikbuch und gescheiterte Flug-Formatversuche
- Neuen Lieferauftrag übernommen (`FirstGame_ArtPack/vfx/AUFTRAG_CODEX_STILREGELWERK_2026-12.md`), Einzelattacken und Wartebedingung in [[Visuelles Leitbild & Animation]] 8, [[DECISIONS]], [[Bugs & Ideen]] und [[HANDOFF]] ersetzt. Zwei Imagegen-Entwürfe unter `vfx/stil_2026-12/techniken/flug/`, README mit Prompts und Messwerten: Format/Graustufen FAIL; Serienproduktion wartet auf Nutzerentscheidung zur Herstellungsmethode. Kein Spielcode, Import oder Push.

### 2026-12-04 · Claude · K46 Schritt 0–4: Stilregelwerk, Farbsystem in drei Fassungen, weiches Licht, Auftrag an Codex
- Regelwerk: [[Visuelles Leitbild & Animation]] 8 (Mängelverzeichnis M1–M20, Farbsystem, drei Ebenen, Tiefe, Licht, Zeitablauf, Rangmuster, Lesbarkeit, Vokabular); Leitbild G20, Fähigkeiten/VFX, Boss-Design B4, Qualitätsstandard 3a; AGENTS: Löschen erlaubt, Drache frei, Arbeitsteilung mit Codex.
- Technik: zentrale Farben `scripts/style_colors` (drei Fassungen, `global.style_version_id`), Shader `sh_fx_ramp` (Codex-Bögen nachfärben) und `sh_fx_light` (weiches Knie); Licht mit `LIGHT_STORE`, `LIGHT_RADIUS_MAX`, `light_merge`, weichem Abfall; Farben aus der Tabelle in `spell_vfx`, `fx_particles`, `hazard_depth`, `hazard_fx`, `boss_hazards_v2`, `spell_v2`, `weapon_elements`, `attack_fx`; feindliche Durchgänge mit `style_side_set(1)` (`ObjectController/Draw_73`, `boss_large_draw` in `atmosphere`).
- Tafeln: `record_scene.py styleplate|styleboss` (`tests/scene_harness.gml`, `tests/tools/record_scene.py`), Tafeln unter `FirstGame_ArtPack/vfx/stil_2026-12/tafeln/`. Auftrag an Codex: `FirstGame_ArtPack/vfx/AUFTRAG_CODEX_STILREGELWERK_2026-12.md`. Halt bis zur Wahl der Fassung.
