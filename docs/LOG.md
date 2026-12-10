---
tags: [log]
updated: 2026-12-10
---
# Änderungslog (neueste Einträge oben, je 2–5 Zeilen). Ältere Einträge: [[LOG_2026]]

### 2026-12-10 · Codex · Drachen-Konzepte gewählt
- Auswahl des Nutzers für alle 17 Tafeln in [[Boss-Design]] E2a festgehalten; Zwischenfassungen im Chat als Dubletten erklärt. Galerie und Prompts markieren die gewählten Varianten; Einbau steht aus.
- Dateien: `docs/Design/Boss-Design.md`, `docs/DECISIONS.md`, `docs/Bugs & Ideen.md`, `docs/HANDOFF.md`, ArtPack-Galerie und `prompts.json`.

### 2026-12-10 · Codex · Drachen-Effekte: 3D-Konzeptauswahl
- 17 Tafeln mit je drei Entwürfen aus wiederverwendbaren Grundtechniken; Vorbereitung, Wirkung und Abklingen. Bildgenerierung: eingebautes Imagegen, vollständige Prompts bei den Tafeln im ArtPack. Auswahl und Einbau stehen aus; keine GML- oder Balancing-Änderung.
- Dateien: `FirstGame_ArtPack/bosses/dragon_3d_concepts_2026-12-10/`, [[Boss-Design]] E2a, [[Leitbild]] G8, [[Visuelles Leitbild & Animation]] 8.4, [[DECISIONS]], [[Bugs & Ideen]], [[HANDOFF]].

### 2026-12-10 · Claude · K57 Behältnisse im Bogen, Ziehmenü, 80/20, Elite-Abwurf, Konto
- Stufenaufstieg wieder nur drei Karten (Kugelschritt, `element_orb_options`, `element_orb_take`, Kugelkarten entfernt). Bogen unten rechts mit allen sieben Behältnissen und Kontosumme (`hud_orbs*`, `hud_click_hit`); Ziehmenü über dem pausierten Spiel (neu `scripts/element_drag`, `edrag_*`), ein Element je Fähigkeit mit Tausch (`fm_give`, `fm_preview`, `fm_entry_set`).
- Alle Elemente je Level (80/20, `element_roll`), Eliten: drei große Partikel eines fremden Elements (`element_elite_drop`). Elementarkonto im Spielstand aus K59 vorgezogen (`element_load`/`element_save`, Kontokarte im Titelmenü).
- Dateien: `scripts/elements`, `scripts/element_drag`, `scripts/hud`, `scripts/forms`, `scripts/savegame`, `scripts/title_menu`, `scripts/spell_ui_v2`, `scripts/spell_choices_v2`, `scripts/spell`, `scripts/survivor_balance`, `scripts/gameplay`, `scripts/run_lives`, `scripts/world_progression`, `scripts/talents`, `scripts/gameplay_polish`, `ObjectController`/`ObjectPlayer` Step, Tests (`feature_harness`, `ui_shot_harness`, `QA/tools/native_mc_harness`); Doku [[Progression & Builds]], [[DECISIONS]], Roadmap, [[Bugs & Ideen]], Systemnotizen.

### 2026-12-10 · Claude · K56 Ladepunkte der Samurai, Partikel-Testknöpfe
- Ladepunkte: ein Punkt je Ladung, von links gefüllt; vor dem Finale nur noch einer (Kollision mit „drei vor dem Finale“, [[DECISIONS]]). `hud_combo_draw`.
- Sieben Partikel-Knöpfe unter den Testknöpfen (`hud_particle_rects`, `hud_test_particles`, je 100 Partikel wie aufgesammelt über das neue `element_gain`); Aussparung der Markierungen erweitert (`map_marker_screen`).
- Aufnahmewerkzeug `uishot`: Lauf-HUD über der Welt (`hud-run.png`, `hud-run-world.png`) als Grundlage der Konzeptbilder für K57. Konzeptbilder K57 gezeigt, gewählt: Bogen, Ziehmenü über dem Spiel.
- Dateien: `scripts/hud`, `scripts/elements`, `scripts/map_markers`, `tests/feature_harness.gml`, `tests/ui_shot_harness.gml`; Doku [[Klassen]], [[Progression & Builds]], [[UI, HUD & Menüs]], [[Elemente]], [[Weltkarte & Laufziele]], [[Tests & QA]], Roadmap, [[Bugs & Ideen]].

### 2026-12-10 · Claude · Spieltest 10.12. abends: gesammelt, Plan abgenickt
- Diktat des Nutzers als Punkte 58–67 in [[Bugs & Ideen]]; Plan mit Antworten des Nutzers: Partikel, Elementarbehältnis (im Lauf) und Elementarkonto (dauerhaft) getrennt, Ziehmenü statt Kugelschritt, Stufenaufstieg und Fusion wie vor K54, alle Elemente je Level (80/20), Talente jederzeit, Pflicht 30 FPS, Formen mit Identität als Entwurf.
- Doku: [[Progression & Builds]] (neuer Abschnitt, Ersetztes markiert), [[Technische Architektur]] 6, [[DECISIONS]], Roadmap K56–K62, [[Bugs & Ideen]], HANDOFF. Kein Code.

### 2026-12-10 · Claude · K54 Formen und Elementkugeln
- Neues Skript `scripts/forms` (`fm_`): 10 aktive Formen (401–410) und 5 passive (501–505) sind die einzigen Angebote; die bisherigen Fähigkeiten sind Fassungen (Katalog `pool:false`, `form`, `form_el`). Erstes Element → Fassung oder Archetyp, zweites → Fusion (nur mit Reaktion). Technik „Kern mit Schwarm“, Bodenteile im Bodenpass unter den Figuren, Pixelpakete zu 480 Ecken; 15 Symbole `icon_form_*` (`tests/tools/art/build_form_icons.py`).
- Elementkugeln: nach der Karte des Stufenaufstiegs je volle Kugel ein Schritt „Wohin geht X?“ (`element_orb_options`/`_take`, `ObjectController` Step, Karten in `spell_ui_v2`); Ziel Eintrag oder großer Knoten (nur im Lauf, zweites Element = Fusion bei Waffentreffern, `rx_fused_pair`). Entfernt: dauerhafter Vorrat, Elementdatei, Ring im Talentbaum, Teststock, Fusionskarte auf Rang 9. Kriegeratem und Notwehr als mittlere Talentknoten.
- Tests und Werkzeuge: `feature_harness`, `boss_v2_harness`, `level_harness`, `world_harness`, `scene_harness` (Szene `formsheet`), `ui_shot_harness`, `record_scene.py`, `native_mc_harness`, `analyze_career.py`, Effektregeln (Status „Technik (Claude)“).
- Doku: [[Zauber & Passiva]], [[Elemente]], [[Talente]], [[Progression & Level-up]], [[UI, HUD & Menüs]], [[Spielstände & Titelmenü]], [[Speichern & Einstellungen]], [[Rendering & Pixelraster]], [[Welt 3D]], [[Effekt-Bestand]], [[Tests & QA]], [[Progression & Builds]], [[Visuelles Leitbild & Animation]], [[DECISIONS]], [[Bugs & Ideen]], Roadmap.

### 2026-12-10 · Claude · Alte Arkanistin entfernt, Ordner der Arkanistin und des Fuchses getrennt
- Hinweis des Nutzers: im Ressourcenbaum lagen alte und neue Arkanistin und der Fuchs durcheinander. Im Spiel war nur die neue Figur zu sehen (`player_actor` → `arcanist`).
- Entfernt: 80 Sprites `spr_fg_mage_*` (Mädchen mit Zopf, Import vom 29.11.), toter Zweig `mage` in `scripts/player_artpack`, Eintrag `mage` in `import_character_models.py`. Ordner: `Sprites/Charaktere/Arkanistin` (Figur) und `Arkanistin/Fuchs` (`ide_folders.py`).
- Doku: [[Charaktergrafik]], [[Assets & Pipeline]], [[Bugs & Ideen]].

### 2026-12-10 · Claude · K52 Auto-Hits als Band wie die Samurai
- Neues Skript `scripts/hit_bands`: Auto-Hits, Klassen-Hits, Geschossschweife und Entladungen aller Klassen sind schmale Bänder der Samurai-Technik (`sh_heavy_band`, 10 px Bogen, 6 px Ring, `cpp` Spalten je Pixel); Stahl ohne Element, sonst die Elementrampe.
- Sterne der Arkanistin fliegen sichtbar im Bogen (`class_effects_draw`), Pfeilregen fällt als Bänder mit Pfeilspitze; nur Wellen mit `dmg` treffen. Samurai-Werkzeug erweitert (`w`, `cpp`, `wait`, stehende Bänder `up`, `clear`). Trefferfunken (`fx_hit_element`) und Lichter der Klasseneffekte (`spell_vfx`) in Waffenfarbe; nach visual-qa kürzere Druckwelle, ein Ring je Pfeilregen.
- Entfernt: `scripts/attack_fx`, 30 Sprites `spr_fx_atk_*`, `import_attack_fx.py`, `fx_sword_swing`, `fx_class_effect_particles`, `style_board_element`, die Ordnergruppe „Attacken“.
- Doku: [[Klassen & Startwaffen]], [[Effekt-Bestand]], [[Licht, Wetter & Effekte]], [[Welt 3D]], [[Techniken & Farben]], [[Tests & QA]], [[DECISIONS]], [[Bugs & Ideen]], Roadmap.

### 2026-12-10 · Claude · K55 HUD nach Konzept A auf dem Raster der Welt
- Neues Lauf-HUD (`scripts/hud`): Leiste mit drei aktiven und drei passiven Plätzen unten mittig, Erfahrung und Auto-Hit-Folge darüber, rote Lebenskugel links mit Leben und Stufe, Elementkugeln rechts, Zeit oben mittig, Minimap oben rechts mit Testknöpfen darunter.
- Das HUD wird in eine Fläche von 960×540 gezeichnet und wie die Welt ausgegeben (bei 1080p 2×2 je Pixel); Symbole in 64 px. Menüs bleiben auf der GUI.
- Elementkugeln (`scripts/elements` `element_orb_*`, vorläufige Werte), Herzen (`run_lives`), Ladungen (`combo_charges`), Minimap und Marker (`gameplay_polish`, `map_markers`, Aussparung oben rechts); Elementzähler entfernt. Tests: `feature_harness`, `qa_regression_harness`.
- Doku: [[UI, HUD & Menüs]], [[Elemente]], [[Weltkarte & Laufziele]], [[Progression & Builds]], [[Technische Architektur]], [[Tests & QA]], [[Effekt-Bestand]], [[DECISIONS]], [[Bugs & Ideen]], Roadmap.

### 2026-12-10 · Claude · K53 Kugelhagel: ein Geschoss für alle, Muster nach Rang
- Neues System [[Kugelhagel]] (`scripts/bullet_patterns`): Bibliothek benannter Schussmuster, Emitter mit Aufladen, Feuer des Fußvolks nach Budget; Rare-Gegner und Eliten schießen große Muster, die Schlange eine Salve statt der Spucke.
- Jedes feindliche Geschoss ist die „Perle“ (neue Sprites `spr_fx_en_shot`, `_glow`, `spr_fx_en_core`), auch bei Zwillingen, Sumpf und Drache. Alle fliegen in Kernhöhe und treffen nur den Kern (`player_core_hit`, Sprungsäule). Danach 0,5 s Schutzzeit. Hiebe zerschneiden Geschosse, eigene Effekte werden bei dichtem Beschuss leiser.
- Entfernt: `spr_fx_en_spit`, `forest_bullet_draw`, `hostile_bullet_glow/rim`, `hzd_bullet_fx`. Tests: feature (Muster, Kern, Sprung, Schnitte, Fußvolk), boss/regression auf den Kern umgestellt; Telemetrie und Simulationsbot auf den Kern.
- Doku: [[Kugelhagel]], [[Kampf & Begegnungen]], [[Leitbild]], [[Techniken & Farben]], [[Bosse]], [[Bosskatalog]], [[Gegner & Spawns]], [[Spieler & Bewegung]], [[Klassen & Startwaffen]], [[Effekt-Bestand]], [[DECISIONS]], [[Bugs & Ideen]].

### 2026-12-10 · Claude · Elemente je Level, Eliten wieder mit Aufschlag
- Auftrag des Nutzers: Rest des Spieltests 09.12. abends ohne Codex, gefragt wird nur bei Konzeptbildern ([[DECISIONS]] 10.12.).
- Elemente: Wald Feuer, Blitz, Wind; Tempel Erde, Licht; Versunkener Tempel Eis, Dunkelheit (`scripts/level_worlds`, Prüfung in `tests/level_harness.gml`).
- Eliten treffen wieder mit ×1,25 und sind ×1,2 groß (`scripts/survivor_balance` `elite_make`), Rare-Gegner des Waldes mit ihrem eigenen Schaden (`scripts/forest_enemies`).
- Doku: [[Gegner & Spawns]], [[Level & Welten]], [[Elemente]], [[Progression & Builds]], [[Kampf & Begegnungen]] 7, [[Bugs & Ideen]].

### 2026-12-10 · Claude · 2D-Wald entfernt (Nutzer 09.12.)
- Entfernt:
  - `Room1`, `ObjectMasterWorld`, `ObjectMasterScenery`, `ObjectGroundFx`;
  - 22 Kulissen-Sprites und die Texturgruppe `Level_Ruin`;
  - Wetter und Blüten des 2D-Walds, Szenerieraster und Verdeckung, der je Lauf gebaute Tempelhof.
- Der Einzelboss-Testmodus startet im 3D-Level; alle Suiten, Aufnahmen und Simulationen nutzen den 3D-Wald. [[Level & Welten]], [[DECISIONS]] 09.12.
- Dateien:
  - Skripte: `level_worlds`, `world_progression`, `spell_world_v2`, `run_progress`, `world_map`, `render_fx`, `atmosphere`, `atmos_fx`, `weather`, `master_world`, `master_skeleton`, `fx_world`, `boss_test_mode`;
  - `ObjectController` Create/Draw_73;
  - Harnesses, `QA/tools/run_qa_regression.py` (Maus im 3D-Level), `record_scene.py`, `gm_project.py`, `ide_folders.py`, `world3d/setup_resources.py`;
  - gelöscht: `quick_start.gml`, `rebuild_master_world.py`, `forest_ruin.py`, `preview_art_rooms.ps1`;
  - Doku.
- Tests: Stufe 3 PASS (docs, static, anchors, effects, regression 628, feature 1234, boss 287, level 46, visual 30, world 165, review 23). Prüfer `qa`: Doku-Lücken, Makroreste und drei verlorene allgemeine Prüfungen der Welt-Suite, behoben; teuerster Schritt des Weltverlaufs jetzt Messwert (etwa 21 ms beim Schließen der Tore). Der Nachtlauf brach beim Neustart durch ein Windows-Update ab.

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

