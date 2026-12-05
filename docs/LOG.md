---
tags: [log]
updated: 2026-12-05
---
# Änderungslog (neueste Einträge oben, je 2–5 Zeilen). Ältere Einträge: [[LOG_2026]]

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

### 2026-12-03 · Claude · K41 Tempo und Gegner, Warnungen aus (Test), alte Effekte weichen, Klasse „Held“
- K41: Stufen 1–3 billig, 4–6 Übergang (`progression_config`); Fußvolk mit vollem Leben, Gegner ×1,1 (`global.horde_speed_k` in `enemy_pursue`, `reset_round`); Grundmenge 48–260, Nachschub bis 12, Zuschlag nach Tötungstempo (`population_profile`, `population_step`, `horde_kill_bonus` in `survivor_balance`). Messung `run_career.py --god` ausgewertet, Rangtabelle in `QA/tools/analyze_career.py`.
- Gefahrenwarnungen als Test aus (`global.hazard_warnings_shown` in `hazard_fx`, `boss_hazards_v2`; Kugel des Lobs bleibt: `hz_lob_ball` in `hazard_looks`); classes setzt sie für ihre Prüfungen an.
- Unter einem Codex-Bogen entfallen alte Darstellungen derselben Attacke (Flag `board`: `class_weapons`, `fx_world`, `master_combat`, `combo_charges`); der alte Zauberkreis der Arkanistin ist damit weg. Ton der Entladung wiederhergestellt (Fehler aus K40).
- Anzeigename „Held“ statt „Schwertmeister“ (`gameplay`, `review_center`, Auswertung), Doku: AGENTS, Leitbild, Klassen, Klassen & Startwaffen.
- Kreis am Behemoth untersucht (Aufnahme): gestapeltes Licht der Feuerball-Einschläge am Bosskörper; Behebung in K46.

### 2026-12-03 · Claude · K45 Rucksack 99, Fusions-Icon und -Karte, Gabe statt Duo-Karte
- Rucksack 99 Plätze mit Scrollen (Mausrad, rechter Stick, Ziehen an den Rand) und Bildlaufleiste, Spalten nach Kartenbreite (acht statt sechs): `equipment` (`equipment_panel_geometry`, `equipment_bag_rect` mit `vis`, `equipment_bag_scroll_step`), `menu_v3`, `equipment_ui`.
- Fusion: zusammengesetztes Icon (`spell_fusion_icon` in `spell`), eigene Karte in Level-up und Zauber-Reiter (`spell_fusion_detail_draw` in `spell_ui_v2`), Tooltip (`mv3_spells_fusion_tip`).
- Aufnahmen der Fusion im UI-Werkzeug (`tests/ui_shot_harness.gml`: Level-up, Zauber-Reiter, Tooltip); Einzel-Icons der Fusionskarte über `spell_ui_icon(...,true)`.
- Gabe (`reactions`, `spell_choices_v2`): höchstens eine je Lauf, eine von acht Stufen, Reaktion ×1,25 (vorher ×1,5). Feature-Prüfungen angepasst und ergänzt.

### 2026-12-03 · Claude · K40 Waffen-Hits: nur die Codex-Bögen, Stahl oder Element des Knotens
- Samurai: gemalte Schlagbögen und Fächerwirbel aus den Angriffsposen entfernt (`tests/tools/characters/smear_strip.py`, in `import_samurai.py` und `import_codex_figures.py`; 51 Bilder, nur Pixel entfernt).
- `master_combat`: unter einem Codex-Bogen keine Schlagspur an der Reichweite, keine Funken und Tempolinien; Licht, `sword_wave` (`class_weapons`) und Entladung in `weapon_fx_color` (`weapon_elements`: Stahl oder Element).
- Fehler behoben: `fx_shock` bekam an sieben Stellen eine Farbe als Stärke (schwarzer Ring bei Entladungen, Reaktionen, Fähigkeiten); jetzt Stärke 3 bzw. 2,5/3,5.
- `record_scene.py --element2` (Element des Knotens Hit 4–6). Tests: regression, classes, feature, docs, anchors (siehe HANDOFF).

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
