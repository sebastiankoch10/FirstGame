---
tags: [log]
updated: 2026-12-14
---
# Änderungslog (neueste Einträge oben, je 2–5 Zeilen). Ältere Einträge: [[LOG_2026]]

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

### 2026-12-12 · Claude · K62: Auswahl des Nutzers eingetragen, Bauplan vorgelegt
- Der Nutzer hat 101 von 102 Zeilen gewählt (offen: Strahl + Blitz). Die Tabellen in [[Formen & Elemente]] 3 und 4 zeigen je Zeile nur noch die gewählte Fähigkeit mit Beschreibung und Stand; Abschnitt 6 nennt die Folgen (Glutspur, Sturmtotem, Seelenernte, Bebenschritt werden ersetzt), Abschnitt 7 den Bauplan (OK offen).
- Auf Wunsch des Nutzers: Fläche + Feuer neu entworfen (Flächenbrand, Bogen 07) und der Sandwurm macht Schaden rundum (Bogen 10).
- Nachtrag am selben Tag: Der Nutzer hat den Bauplan freigegeben („ok außer bei 5“: keine Zeile „Form · Element“ auf der Karte) und will die 13 Figuren vom Agenten, nicht von Codex. Strahl + Blitz ist C Blitzschneise nach Empfehlung. Eingetragen in [[Formen & Elemente]] 7 und [[DECISIONS]].
- Tests: docs PASS. Nichts gebaut, kein GML geändert.
- Dateien: `tests/tools/art/ability_concepts/` (neu `choice.py`; `f_flaeche.py`, `f_beschwoerung.py`), `FirstGame_ArtPack/vfx/faehigkeiten_konzepte_2026-12/` (Bögen 07 und 10, `auswahl.html`); Doku Formen & Elemente, Progression & Builds, Roadmap, Zauber & Passiva, Bugs & Ideen, DECISIONS.

### 2026-12-12 · Claude · K62: Konzeptbögen der fünf passiven Formen
- Zweiter Teil desselben Auftrags: Aura, Schild, Begleiter, Schritt und Wall mit je drei Vorschlägen je Element (31 Zeilen, 93 Vorschläge), neun gebaute Fähigkeiten zum Vergleich; der Bebenschritt steht auch beim Schritt zur Wahl. Zusammen 15 Bögen, 102 Zeilen, 306 Vorschläge; `auswahl.html` deckt alle ab. Drei weitere Namen umbenannt (Komet, Rückenwind, Sturmauge sind vergeben).
- Tests: docs PASS. Nichts gebaut, kein GML geändert.
- Dateien: `tests/tools/art/ability_concepts/` (`kit.py` Begleiterskizzen und Helfer, `build.py`, neu `f_aura.py`, `f_schild.py`, `f_begleiter.py`, `f_schritt.py`, `f_wall.py`), `FirstGame_ArtPack/vfx/faehigkeiten_konzepte_2026-12/` (Bögen 11–15, `auswahl.html`); Doku Formen & Elemente 4, Roadmap, Assets & Pipeline, Bugs & Ideen, DECISIONS.

### 2026-12-12 · Claude · K62: Konzeptbögen der zehn aktiven Formen, drei Vorschläge je Fähigkeit
- Auftrag des Nutzers: zu allem drei Konzeptbilder, zuerst die Grundformen; jede Form und jede Kombination mit einem Element wird eine eigenständige Fähigkeit mit Fantasienamen, die Elemente behalten ihr Thema, unterscheiden sich aber stark (kein „Feuerblitz“ als Kopie des Kettenblitzes). Neuer Grundsatz in [[Formen & Elemente]] 1, ersetzt „Faden und Handschrift“ ([[DECISIONS]]).
- Zehn Bögen (Geschoss bis Beschwörung): 71 Zeilen mit je drei Vorschlägen A, B, C (213 Vorschläge mit Namen und Beschreibung), neun gebaute Fähigkeiten zum Vergleich; Sturmtotem, Seelenernte und Bebenschritt als „bleibt wie heute“ mit zur Wahl. Auswahlseite `auswahl.html` zum Anklicken. Neun Namen umbenannt, weil sie im Spiel vergeben sind. Nichts gebaut, kein GML geändert.
- Tests: docs PASS; Build-Suiten nicht nötig (nur Werkzeug, Bilder, Doku). Offen: Auswahl des Nutzers, passive Formen.
- Dateien: `tests/tools/art/ability_concepts/` (neu: `kit.py`, `board.py`, `page.py`, `build.py`, zehn `f_<form>.py`), `tests/tools/assets/art_paths.py`, `FirstGame_ArtPack/vfx/faehigkeiten_konzepte_2026-12/`; Doku Formen & Elemente, Progression & Builds, Roadmap, Assets & Pipeline, Zauber & Passiva, Bugs & Ideen, DECISIONS.

### 2026-12-12 · Claude · Drache 3D: offene Optikpunkte behoben, harte Kante der Welt
- Auftrag „Bearbeite alle offenen Punkte“ (Liste aus [[Bugs & Ideen]] „Drache 3D“): feines Ballnetz für Feuerball, Einschlag und Wolken; Staub- und Rauchwände fransen oben aus; Ringbänder 2 Einheiten über dem Boden mit Glutbett (vorher z-Fighting); Kessel aus vier geflochtenen Feuerbändern; Front des Feuerbogens als überrollende Wand; brennender Boden aus schmalen, einzeln flackernden Zungen, Felder des Schachbretts gefüllt (ohne Reihen); Pole der feinen Kugel seitlich; Felsen größer und glühender; Flügelsturm mit leuchtenden Windsträhnen. Landung und Himmelsbrand im Flug aufgenommen.
- Harte Helligkeitskante der Welt: Ursache war die Grundfläche des südlichen Randblocks im Mondschatten über offenem Boden; der Mondschatten entsteht jetzt nur aus den abgewandten Kanten. Ein weicher Streifen jenseits des Südrands bleibt offen ([[Bugs & Ideen]]).
- Tests: Stufe 3 PASS (regression 628, feature 1303, boss 287, level 46, visual 30, world 169; docs, effects, anchors, static); Aufnahmen `dragonfilm` PASS; Prüfer `qa` und `visual-qa` (Befunde behoben oder in [[Bugs & Ideen]]).
- Dateien: `scripts/boss3d`, `scripts/dragon3d`, `shaders/sh_boss3d` (vsh, fsh), `scripts/world3d` (`w3_shade_build`), `tests/scene_harness.gml`; Doku Bosse, Welt 3D, Tests & QA, Bugs & Ideen.

### 2026-12-12 · Claude · Drache: alter 2D-Code gelöscht
- Zweiter Teil des Auftrags: alle Pixelbilder des Drachen, die seit 11.12. abgeschaltet waren, sind gelöscht (Flächen und Warnungen in `hazard_looks`, Tiefenbilder in `hazard_depth` samt `hzd_draw`, `dragon_encounter_draw` und die Bilder in `dragon_encounter`, `vfx_fire_tongue`/`vfx_fire_strip`, Drachenzweige in `boss_choreo`, `fx_attacks`, `fx_world`, Kennung `dragon` der Geometrie); Liste in [[Bosse]] „Drache als 3D-Körper“. Spielverhalten unverändert.
- Tests: Kompilieren PASS; docs, effects, anchors, static PASS (Aufräumen, Build-Suiten nicht erneut). Prüfer `qa`: zwei Doku-Zeilen, eine übrige Kennung und ein toter Staubzweig in `fx_attacks` nachgezogen.
- Dateien: `scripts/hazard_depth`, `hazard_looks`, `boss_choreo`, `boss_framework_v2`, `boss_hazards_v2`, `hazard_fx`, `dragon_encounter`, `dragon_boss`, `fx_world`, `fx_attacks`, `dragon_ultimate`, `objects/ObjectController/Draw_73.gml`, `tests/scene_harness.gml`, `tests/tools/vfx/effect_exceptions.json`; Doku Bosse, Telegraphs, Licht/Wetter/Effekte, Effekt-Bestand, Boss-Design, Fähigkeiten/VFX.

### 2026-12-11 · Claude · Drache als 3D-Körper (Konzepte von Codex eingebaut)
- Alle 17 Attacken des Drachen sind in jedem 3D-Level 3D-Körper nach der Konzeptauswahl ([[Boss-Design]] E2a): gemeinsame Schicht `scripts/boss3d` mit Shader `sh_boss3d` (die Hydra nutzt ihre Netze mit), Körper in `scripts/dragon3d`. Vorläufer über die ganze Warnzeit, Abklingen zu Glut, der Held bleibt sichtbar. Die alten Bilder sind im 3D-Level abgeschaltet; ihr Code wird im nächsten Commit gelöscht.
- Tests: Stufe 3 PASS (docs, effects, anchors, static; regression 628, feature 1303, boss 287 mit Ausweich-Orakel, level 46, visual 30, world 169); perf `dragon_adds` 18,5/23,5 ms (Mittel/p95) PASS; Aufnahme `dragonfilm` (18 Einträge) PASS; Befunde von `qa` und `visual-qa` behoben (Reste alter Bilder, Flackern der Geschosse, Lücke vor dem Abklingen, Trefferflächen im Vorläufer, Zellen des Schachbretts).
- Dateien: `scripts/boss3d`, `scripts/dragon3d`, `shaders/sh_boss3d` (neu); `hydra_fx`, `world3d`, `hazard_looks`, `fx_attacks`, `dragon_encounter`, `dragon_ultimate`, `bullet_patterns`, `fx_world`, `tests/scene_harness.gml`, `tests/tools/assets/ide_folders.py`, `FirstGame.yyp`; Doku Boss-Design, Bosse, Licht/Wetter/Effekte, Welt 3D, Telegraphs, Kugelhagel, Effekt-Bestand, Tests & QA, DECISIONS, Bugs & Ideen.

### 2026-12-11 · Claude · K62 Formen mit Identität (Entwurf)
- Neues Designdokument [[Formen & Elemente]]: Faden je Form, Handschrift je Element (in allen Formen gleich), 105 Fassungen mit eigenem Namen und einer Eigenheit, sechs neue Reaktionen (Sandhose, Lichtschwingen, Spuk, Bergkristall, Erdgrab, Finsternis), Kollisionen mit Empfehlung, Reihenfolge des Baus. Nichts gebaut.
- Dateien: `docs/Design/Formen & Elemente.md` (neu), Verweise in Progression & Builds, Leitbild 8, Index, Roadmap K62, Zauber & Passiva; DECISIONS, Bugs & Ideen 64.

### 2026-12-11 · Claude · K61 Leistung
- Gemessen (neues perf-Szenario `rare_salvo`, Profil): die Geschosse waren nur ein kleiner Teil, ein Drittel der Bildzeit kostete der Kollisionstest der 3D-Welt. Umgesetzt: Rares mit etwa halb so vielen Geschossen, `BP_CAP` 300, Geschosse gebündelt gezeichnet (gleiches Bild), Raster für `w3_blocked`, Sortierung der Figuren über Zahlenschlüssel.
- Ergebnis: `horde` 41 → 26 ms, `rare_salvo` 44 → 33 ms im Mittel; 30 FPS halten `horde` und `dragon_adds`, die perf-Suite prüft das jetzt und meldet FAIL für `rare_salvo`, `horde_coins`, `twins_adds`. Der Ring der Irrwische bleibt ganz und kommt halb so oft (visual-qa).
- Dateien: `scripts/{bullet_patterns,forest_enemies,world3d}`, `tests/{perf,world,feature}_harness.gml`, Doku (älteste LOG-Einträge ins Archiv).

### 2026-12-11 · Claude · K60 Talente jederzeit
- Talente verteilt und setzt man jetzt überall zurück, auch im Lauf über die Pause (T); Elementversionen kauft man dort ebenso. Die Übersicht ohne Skillen ist entfernt (`talent_edit_allowed`, Testschalter `talent_edit_override`). Steigt das Konto im Lauf auf, ist der Punkt sofort da (Meldung, Hinweis unten links im HUD).
- Tests: Feature prüft Lernen im Lauf und die sofortige Gutschrift; Aufnahme `hud-run` mit Hinweis.
- Dateien: `scripts/{talents,talent_v3,savegame,pause_tabs,title_menu}`, `tests/{feature,level,ui_shot}_harness.gml`, Doku (auch [[Leitbild]]).

### 2026-12-11 · Claude · K59 Ring der Elemente
- Fertige große Knoten bekommen wieder ihren Ring: sieben Kugeln mit den Element-Symbolen, eine Version kostet 500 Partikel aus dem Elementarkonto, bleibt dauerhaft und ist umschaltbar (Code von vor K54 zurück; `node_els`, `talent_big_give` und die Knoten-Fusion entfallen). Erworbene Versionen tragen einen Goldring, die aktive dazu einen weißen; noch nicht gefundene Elemente stehen als „?“. Das Konto merkt sich gefundene Elemente, der erste Partikel meldet „Neues Element entdeckt“.
- Auch: Absturz bei Trefferdetails der Versionen ab Element 3 behoben (`weapon_element_text`); K58-Nachtrag: Bot-Zusammenfassung zählt `fused` wieder, `analyze_career` ohne K54-Zählung.
- Tests: Ring-, Kauf-, Umschalt- und Speicherprüfungen in `feature_harness`, Aufnahmen `talents-ring-*`; Stufe 3 PASS, `qa` und `visual-qa` gelaufen.
- Dateien: `scripts/{elements,talents,talent_v3,weapon_elements,pause_tabs,title_menu,reactions}`, `tests/{feature,scene,ui_shot}_harness.gml`, `QA/tools/{native_mc_harness.gml,analyze_career.py}`, Doku.
