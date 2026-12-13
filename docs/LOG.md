---
tags: [log]
updated: 2026-12-13
---
# Änderungslog (neueste Einträge oben, je 2–5 Zeilen). Ältere Einträge: [[LOG_2026]]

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

### 2026-12-10 abends · Claude · K58 Fusion wie vor K54
- Fusion wieder nur aus zwei aktiven Fähigkeiten auf Rang 9: Fusionskarte, Icon aus zwei Hälften, Herkunft; der Partner wirkt in `global.rx.fused` weiter und kommt nicht wieder ins Angebot. Eine Fusion nimmt kein Element; das Ziehmenü zeigt sie gesperrt (auch: Plaketten nicht mehr abgedunkelt, Kartentext in voller Breite, Tooltip mit Schatten).
- Tests: zehn Feature-Prüfungen, Aufnahmen `levelup-fusion`, `spells-fusion*`, `elements-drag-fusion`; Stufe 3 PASS, `qa` und `visual-qa` gelaufen.
- Dateien: `scripts/{spell,spell_v2,forms,reactions,spell_autocast,spell_choices_v2,spell_ui_v2,menu_v3,element_drag}`, `ObjectController/Step_0`, `QA/tools/native_mc_harness.gml`, `tests/{feature,ui_shot}_harness.gml`, `effect_exceptions.json`, Doku.

### 2026-12-10 · Codex · Alternative Spielfiguren gewählt
- Nutzerauswahl: Held C, Arkanistin mit Fuchs A, Waldläufer C, Samurai C; verbindlich in [[Klassen]] 2. Die jeweilige Darstellung gilt für die späteren Zusatzoptiken, keine globale Stilumstellung. Galerie und Prompts markieren die Auswahl; Animationen und Einbau stehen aus.
- Dateien: ArtPack `characters/alternativen_2026-12-10/index.html` und `prompts.json`, [[Klassen]], [[Visuelles Leitbild & Animation]], [[Leitbild]], [[Charaktergrafik]], [[DECISIONS]], [[Bugs & Ideen]], [[HANDOFF]].

### 2026-12-10 · Codex · Alternative Spielfiguren: zwölf Stilentwürfe
- Drei eigenständige Alternativen je Klasse (Arkanistin mit Fuchs): moderne Pixel-Art, grafisch gezeichnet, malerisch-körperhaft; Größen- und Angriffsstudien, Galerie und vollständige Imagegen-Prompts im ArtPack. Konzeptwahl, Animationen und kosmetische Auswahl vor dem Run stehen aus.
- Dateien: `FirstGame_ArtPack/characters/alternativen_2026-12-10/`, [[Klassen]], [[Visuelles Leitbild & Animation]], [[Leitbild]], [[Assets & Pipeline]], [[Charaktergrafik]], [[DECISIONS]], [[Bugs & Ideen]], [[HANDOFF]].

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
