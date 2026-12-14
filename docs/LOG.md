---
tags: [log]
updated: 2026-12-14
---
# Änderungslog (neueste Einträge oben, je 2–5 Zeilen). Ältere Einträge: [[LOG_2026]]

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

### 2026-12-14 · Claude · Neuer Grafikstandard: Wahl des Nutzers, Probelevel K66
- Nach dem Schärfe-Vergleich wählt der Nutzer den gemalten Standard in Bildschirmauflösung für alles, zuerst erprobt in einem neuen Level. K65 ruht und geht darin auf. Der Plan für K66 folgt in einer neuen Sitzung.
- Dateien: `docs/Design/Leitbild.md` (G8), `docs/DECISIONS.md`, `docs/Design/Roadmap & Vertical Slice.md` (K65, K66), `docs/LOG.md`.

### 2026-12-14 · Claude · Prüfer nur auf dem günstigen Modell, K65 Antworten
- Nutzer: kein Prüfer läuft mehr auf einem teuren Modell; `model: sonnet` fest in beiden Claude-Prüfern, Regel in AGENTS.md. K65: Optiken zusätzlich wählbar; Schärfe und Morgenstern noch offen (Vergleichsbild gezeigt).
- Dateien: `AGENTS.md`, `.claude/agents/qa.md`, `.claude/agents/visual-qa.md`, `docs/Design/Roadmap & Vertical Slice.md`, `docs/LOG.md`.

### 2026-12-14 · Claude · K65 neue Optiken der Spielfiguren: Plan
- Auftrag des Nutzers und Plan für den Einbau der Lieferung vom 13.12. (4250 Bilder) als K65 eingetragen; wartet auf das OK. Übergabe: Abschnitt der Seidenkönigin wiederhergestellt (vom K63-Commit versehentlich mit älterem Stand überschrieben).
- Dateien: `docs/Design/Roadmap & Vertical Slice.md`, `docs/HANDOFF.md`, `docs/LOG.md`.

### 2026-12-14 · Codex · Bauplan für die Seidenkönigin
- Bild 02, neun Angriffe und vier Phasen für den Tempel vorgeschlagen. Beim Kronensprung kann die Königin selbst einen Durchgang ins Netz reißen. Die Entscheidung über den Einbau steht aus.
- Dateien: `docs/Design/Boss-Design.md`, `docs/Design/Roadmap & Vertical Slice.md` (K64), `docs/HANDOFF.md`, `docs/LOG.md`.

### 2026-12-14 · Claude · K63 Klänge aus echten Aufnahmen gebaut
- 186 Klänge in 91 Bausteinen aus den Sonniss GDC Bundles (einzeln geladen, Quellenbuch); Formfähigkeiten klingen nach Form und Element, Treffer nach Element, Wesen mit Tierstimme; 115 alte 8-Bit-Klänge, ihre WAVs und sechs Skripte entfernt. Stufe 3 GESAMT PASS; Hörabnahme offen.
- Dateien: `scripts/audio_manager`, `scripts/forms`, `scripts/form_*` (13), `scripts/boss_framework_v2`, `scripts/samurai_heavy` (Kommentar), `tests/boss_v2_harness.gml`, `tests/tools/audit_boss_v2_assets.py`, `tests/tools/import_boss_v2_art.py`, `Audio/Sources/{sonniss,recorded_slots,recorded_picks,build_recorded_sfx,listen_page}.py`, `Audio/Recorded/sources.json`, `Audio/README.md`, `Audio/manifest.json`, `sounds/sfx_rec_*` (neu), `sounds/sfx_fg_*` (entfernt), `FirstGame.yyp`, Doku (Audio, Bosse, Fähigkeiten VFX & Audio, Boss-Design, Roadmap, DECISIONS, Bugs & Ideen, HANDOFF).

### 2026-12-14 · Codex · Bossauswahl und Ideensammlung
- Alle 15 Ideen in [[Boss-Design]] erhalten; Auswahl und Reihenfolge 02 → 04 → 14 → 07 → 11 festgehalten. Kein Bau begonnen.
- Dateien: `docs/Design/Boss-Design.md`, `docs/DECISIONS.md`, `docs/HANDOFF.md`, `docs/LOG.md`.

### 2026-12-14 · Codex · 15 Bosskonzepte zur Auswahl
- 15 einzelne, nummerierte Konzeptbilder mit dem eingebauten Imagegen-Werkzeug erzeugt; noch keine Auswahl und kein Einbau.
- Dateien: `FirstGame_ArtPack/bosses/selection_concepts_2026-12-14/*.png`, `docs/HANDOFF.md`, `docs/LOG.md`. Tests: NOT RUN (reine Konzeptauswahl).

### 2026-12-14 · Claude · K63 Klänge aus echten Aufnahmen: Auftrag und Plan eingetragen
- Auftrag des Nutzers vom 14.12. und der vorgelegte Plan stehen in [[Roadmap & Vertical Slice]] K63; nichts gebaut, nichts heruntergeladen. Dazu der Nachtrag Blitzschneise (Tabelle in [[Formen & Elemente]]).
- Dateien: `docs/Design/Roadmap & Vertical Slice.md`, `docs/HANDOFF.md`, `docs/LOG.md`.

### 2026-12-13 · Claude · K62 Paket Wall: sieben eigene Fähigkeiten
- Wall hat je Element eine eigene Fähigkeit: Vergeltung (ohne), Stichflamme, Eisigel, Racheblitz, Hebewind, Sühne, Seelenpfand; Erde bleibt der Dornenwall. Eigene IDs 740–743, 745, 746, erste Werte ungetestet; Verhalten und Zahlen in [[Zauber & Passiva]].
- Neu `scripts/form_wall`; `forms`, Katalogwerkzeug, Feature-Suite (`ft_wall_checks`), Aufnahme `ownsheet --ability 505`.
- Tests: siehe [[HANDOFF]].

### 2026-12-13 · Claude · K62 Paket Schritt: sieben eigene Fähigkeiten auf der Rolle
- Schritt hat je Element eine eigene Fähigkeit: Riposte (ohne), Glutrolle, Frostbild, Kurzschluss, Luftsprung, Felskugel, Dreigestirn; Dunkelheit bleibt der Geisterschritt. Eigene IDs 730–735, erste Werte ungetestet; Verhalten und Zahlen in [[Zauber & Passiva]].
- Neu `scripts/form_schritt`; `forms`, `abilities_v3` (knappes Ausweichen), `spell` (Faktor der Riposte auf den Waffenhieb), Katalogwerkzeug, Feature-Suite (`ft_schritt_checks`), Aufnahme `ownsheet --ability 504`.
- Tests: siehe [[HANDOFF]].

### 2026-12-13 · Claude · K62 Paket Begleiter: fünf eigene Tiere
- Begleiter hat eigene Fähigkeiten: Eisenhund (ohne), Glutmotte, Schneehermelin, Blitzwiesel, Schattenkatze; Wind, Erde und Licht bleiben Hirschgeist, Moosgolem und Lichtfee. Eigene IDs 720–722, 726, erste Werte ungetestet; Verhalten und Zahlen in [[Zauber & Passiva]].
- Neu `scripts/form_begleiter`, fünf Figuren in `tests/tools/art/wesen/figs.py` (`scripts/wesen_figuren` neu erzeugt); `forms`, Katalogwerkzeug, Feature-Suite (`ft_begleiter_checks`), Aufnahme `ownsheet --ability 503`.
- Tests: siehe [[HANDOFF]].

### 2026-12-13 · Claude · K62 Paket Schild: vier eigene Fähigkeiten und die Eisenhülle
- Schild hat eigene Fähigkeiten: Eisenhülle (ohne), Flammenschild, Blitzableiter, Gegenwind, Schattenzwilling; Eis, Erde und Licht bleiben Splitterschild, Bollwerk und Lebensschild. Eigene IDs 710, 712, 713, 716, erste Werte ungetestet; Verhalten und Zahlen in [[Zauber & Passiva]].
- Neu `scripts/form_schild`; `forms` (Hülle, Absender eines Treffers `fm_hit_by`), `gameplay`, `foe_heavy`, `abilities_v3` (je eine Zeile für den Absender), Katalogwerkzeug, Feature-Suite (`ft_schild_checks`), Aufnahme `ownsheet --ability 502`.
- Tests: siehe [[HANDOFF]].

### 2026-12-13 · Claude · K62 Paket Aura: sechs eigene Fähigkeiten und der Stahlkreis
- Aura hat je Element eine eigene Fähigkeit: Stahlkreis (ohne), Funkenflug, Elmsfeuer, Windspiel, Grenzsteine, Himmelsauge, Totenkranz; Eis bleibt der Frosthauch. Eigene IDs 700, 702–706, erste Werte ungetestet; Verhalten und Zahlen in [[Zauber & Passiva]].
- Neu `scripts/form_aura`; `forms` (`fm_pv_on`, `fm_pv_key_text`), `passives_v3` (eigene IDs der passiven Formen), Aufnahme trägt passive Formen statt sie zu wirken (`scene_harness`), Katalogwerkzeug, Feature-Suite (`ft_aura_checks`), Aufnahme `ownsheet --ability 501`.
- Tests: siehe [[HANDOFF]].

### 2026-12-13 · Claude · K62 Paket Welle: acht eigene Fähigkeiten, Bebenschritt gelöscht
- Welle hat je Element eine eigene Fähigkeit: Doppelwoge (ohne), Flammenwoge, Erstarrte Woge, Donnerschritt, Mitreißer, Lawine, Gnadenwoge, Geisterritt. Eigene IDs 680–686, erste Werte ungetestet; Verhalten und Zahlen in [[Zauber & Passiva]].
- Gelöscht: Bebenschritt 120 samt Wahlrängen, Tests und Aufnahmen (`abilities_v3`, `spell_v2`, `spell_variants`, `elements`, Katalogwerkzeug, `record_scene.py`, drei Harnesses); Riss des Bollwerks und Felswurf des Moosgolems bleiben.
- Neu `scripts/form_welle`; `forms`, Katalogwerkzeug, Feature-Suite (`ft_welle_checks`), Aufnahme `ownsheet --ability 409`.
- Tests: siehe [[HANDOFF]].

### 2026-12-13 · Claude · K62 Paket Wirbel: sechs eigene Fähigkeiten
- Wirbel hat eigene Fähigkeiten: Klingenkreisel (ohne), Feuerteufel, Splitterrose, Dynamo, Felsenmonde, Sternenreigen; Wind bleibt der Klingenwirbel, Dunkelheit der Gravitationsbrunnen. Eigene IDs 670–672, 674, 675, erste Werte ungetestet; Verhalten und Zahlen in [[Zauber & Passiva]].
- Neu `scripts/form_wirbel`; `forms` (Wurf, Schritt, Bild, Text der Form), Katalogwerkzeug, Feature-Suite (`ft_wirbel_checks`), Aufnahme `ownsheet --ability 408`.
- Tests: siehe [[HANDOFF]].

### 2026-12-13 · Claude · K62 Paket Regen: sieben eigene Fähigkeiten
- Regen hat je Element eine eigene Fähigkeit: Klingenregen (ohne), Feuerstern, Hagelschlag, Sturmwolke, Schrägregen, Geröllhalde, Neumond; Licht bleibt der Sternenfall. Eigene IDs 650–654, 656, Rahmen der Form, erste Werte ungetestet; Verhalten und Zahlen in [[Zauber & Passiva]].
- Neu `scripts/form_regen`; `forms` (Wurf, Schritt, Bild, Text der Form), Katalogwerkzeug, Feature-Suite (`ft_regen_checks`), Aufnahme `ownsheet --ability 406`.
- Tests: siehe [[HANDOFF]].

### 2026-12-13 · Claude · K62 Paket Kette: sieben eigene Fähigkeiten
- Kette hat je Element eine eigene Fähigkeit: Sprungklinge (ohne), Lunte, Kältebrücke, Böenwurf, Prellstein, Sternzeichen, Schicksalsband; Blitz bleibt der Kettenblitz. Eigene IDs 630, 631, 633–636, Rahmen der Form, erste Werte ungetestet; Verhalten und Zahlen in [[Zauber & Passiva]].
- Neu `scripts/form_kette`; `forms` (Wurf, Bild, Text der Form), Katalogwerkzeug, Feature-Suite (`ft_kette_checks`), Aufnahme `ownsheet --ability 404`.
- Tests: siehe [[HANDOFF]].

### 2026-12-13 · Claude · K62 Paket Strahl: sieben eigene Fähigkeiten
- Strahl hat je Element eine eigene Fähigkeit: Stahllanze (ohne), Flammenpeitsche, Blitzschneise, Schnittwind, Erdspalte, Spiegelstrahl, Schnitter; Eis bleibt die Frostlanze. Eigene IDs 620, 622–626, Rahmen der Form, erste Werte ungetestet; Verhalten und Zahlen in [[Zauber & Passiva]].
- Neu `scripts/form_strahl`; `forms` (Wurf, Bild, Text der Form), Katalogwerkzeug, Feature-Suite (`ft_strahl_checks`), Aufnahme `ownsheet --ability 403`.
- Tests: siehe [[HANDOFF]].

### 2026-12-13 · Claude · K62 Paket Fächer: acht eigene Fähigkeiten
- Fächer hat je Element eine eigene Fähigkeit: Klingenfächer (ohne), Glutodem, Kristallfächer, Blitzschere, Schwalbenflug, Geröllwurf, Sternensaat, Nachtkrallen. Eigene IDs 610–616, Rahmen der Form, erste Werte ungetestet; Verhalten und Zahlen in [[Zauber & Passiva]].
- Neu `scripts/form_faecher`; `forms` (Wurf, Schritt, Bild, Text der Form), Katalogwerkzeug, Feature-Suite (`ft_faecher_checks`), Aufnahme `ownsheet --ability 402`.
- Tests: siehe [[HANDOFF]].

### 2026-12-13 · Claude · K62 Paket Geschoss: sieben eigene Fähigkeiten
- Geschoss hat je Element eine eigene Fähigkeit: Spürklinge (ohne), Eisblume, Donnerkeil, Rammwind, Walzstein, Pilgerlicht, Seelenfresser; Feuer bleibt der Feuerball. Eigene IDs 601–606, Rahmen der Form, erste Werte ungetestet; Verhalten und Zahlen in [[Zauber & Passiva]].
- Neu `scripts/form_geschoss`; `forms` (Wurf, Schritt, Bild, Text der Form), Katalogwerkzeug, Feature-Suite (`ft_geschoss_checks`, `ft_free_lane`), Aufnahme `ownsheet --ability 401`.
- Tests: siehe [[HANDOFF]].

### 2026-12-13 · Claude · K62 Paket Beschwörung: acht Wesen, Sturmtotem und Seelenernte gelöscht
- Beschwörung hat je Element ein eigenes Wesen: Eisenwächter (ohne), Lavakröte, Winterwölfe, Donnerluchs, Sturmfalke, Sandwurm, Lichtkranich, Nachtraben. Eigene IDs 690–696, Rahmen der Form, erste Werte ungetestet; Verhalten und Zahlen in [[Zauber & Passiva]].
- Neu `scripts/form_beschwoerung`, `scripts/wesen`, `scripts/wesen_figuren` (Tonkarten, erzeugt von `tests/tools/art/wesen/build.py` aus `figs.py`); `forms`, Lockruf des Wächters (`fm_lure_goal`), `ObjectMonster` Create/Draw (`fm_lift`), Katalogwerkzeug, Feature-Suite (`ft_wesen_checks`, Stufe 17 ohne die gelöschten), Aufnahme `ownsheet --ability 410`.
- Gelöscht: Sturmtotem 124, Seelenernte 121 (`abilities_v3`, `spell_variants`, `elements`, `spell_v2`), Sprites `icon_v2_112`, `icon_v2_117`, `spr_form_sturmtotem_*`. Werkzeug: `FG_TEST_COPY` für Tests aus einer zweiten Arbeitskopie; `collect_captures` (`tests/tools/run_native_harness.py`) stürzte neben einem zweiten Lauf ab und verschob die versionierten QA-Bilder der zweiten Arbeitskopie, beides behoben.
- Tests: siehe [[HANDOFF]].

### 2026-12-13 · Claude · K62 Paket Nova: sieben eigene Fähigkeiten
- Nova hat je Element eine eigene Fähigkeit: Klingenkranz (ohne), Feuerrad, Blitzkäfig, Sturmkarussell, Dreibeben, Strahlenkranz, Seelenring; Frostnova bleibt für Eis. Eigene IDs 640, 642–646, Rahmen der Form, erste Werte ungetestet; Verhalten und Zahlen in [[Zauber & Passiva]].
- Neu `scripts/form_nova`; `forms` (Bodenpixel im 3D-Bodengang 1,5 × 2, `fm_head_y` für Zeichen über dem Kopf), Katalogwerkzeug, Feature-Suite Stufe 22 (`ft_nova_checks`), Aufnahme `ownsheet` (Bildzahl folgt der Zahl der Fähigkeiten). Werkzeuge: Projektkopie der Tests über `copy_tree` (robocopy, unter einer Minute), eigene Harness-Datei je Aufnahme.
- Stufe 3: docs, effects, anchors, static PASS; regression 628, feature 1334, boss 287, level 46, world 169, visual 30 PASS. `qa` und `visual-qa` je einmal; Befunde behoben oder in [[Bugs & Ideen]] 64.
- Ab dem nächsten Paket ohne `visual-qa` und mit `qa` auf dem günstigeren Modell (Nutzer 13.12., Verbrauch; [[DECISIONS]]).

### 2026-12-13 · Codex · Alternative Figuren: vollständige Spritequellen und technischer Export
- C/A/C/C mit Fuchs: 106 Figurenfolgen, fünf Ansichten/acht Phasen; 4.250 Einzelbilder samt separater Morgensternteile. Gegenphasen, volle Drehungen, Zielrichtungen und Matten nach technischer Sichtprüfung nachgezeichnet; keine alten Standbilder als Ersatz.
- Neu `characters/alternativen_animation_2026-12-13` und `tests/tools/characters/alternate_delivery.py`; `assets/art_paths.py`, Klassen, Pipeline, Charaktergrafik und Übergabe nachgezogen. Kein GameMaker-Einbau, kein Balancing geändert.
- Quellen-/Exportformat und Python-Syntax PASS; technische Zweitprüfung der Korrekturen PASS. Doku-Suite PASS (Stufen-Runner). Hand-/Bodenanker, Streifenkalibrierung, Trefferzeitpunkte und Laufzeit bleiben ausdrücklich offen für den Einbau; keine persönliche Freigabe.

### 2026-12-13 · Claude · K62 Paket Fläche: sieben eigene Fähigkeiten, Glutspur gelöscht
- Fläche hat je Element eine eigene Fähigkeit: Dornenfeld (ohne), Flächenbrand, Winterkreis, Spannungsfeld, Windkäfig, Treibsand, Abgrund; Sonnenurteil bleibt für Licht. Eigene IDs 660–666, Rahmen der Form, erste Werte ungetestet; Verhalten und Zahlen in [[Zauber & Passiva]] „Formen und Fassungen“, Festlegungen in [[Formen & Elemente]] und [[DECISIONS]].
- Glutspur 122 gelöscht (Code, Wahlränge, Balancefaktor, Katalog, Tests, Symbol `icon_v2_107`). Neue Aufnahme `record_scene.py ownsheet`, Feature-Suite Stufe 22.
- Kollision beim Bau: Die gewählten Bilder zeigen Rand und gefüllten Boden, ältere Regeln verbieten beides; entschieden für die Bilder, nur für diese Fähigkeiten ([[DECISIONS]] 13.12.).
- Tests: Stufe 3 am 13.12.: docs, effects, anchors, static PASS; regression 628, feature 1322, boss 287, level 46, world 169, visual 30 PASS. Aufnahmen `ownsheet` Rang 1 und Rang 9 PASS. Prüfer: `qa` einmal (ein Befund am Code: der Windkäfig traf die zweite Zwillingshexe nie, behoben; drei Stellen der Doku, behoben), `visual-qa` mit den Aufnahmen beider Ränge (Befunde umgesetzt oder in [[Bugs & Ideen]] 64); den dritten Durchgang der Bilder hat nur der Agent angesehen.
- Dateien: neu `scripts/form_flaeche`; `scripts/forms`, `cast_spell`, `spell`, `get_spell_data`, `spell_v2`, `spell_v2_catalog`, `abilities_v3`, `spell_variants`, `elements`, `objects/ObjectMonster/Step_0.gml`, `FirstGame.yyp`; `tests/tools/build_spell_v2_catalog.py`, `record_scene.py`, `assets/ide_folders.py`, `tests/feature_harness.gml`, `boss_v2_harness.gml`, `scene_harness.gml`, `tests/tools/vfx/effect_exceptions.json`; entfernt `sprites/icon_v2_107`; Doku.
