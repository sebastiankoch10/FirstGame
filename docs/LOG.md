---
tags: [log]
updated: 2026-12-04
---
# Änderungslog (neueste Einträge oben, je 2–5 Zeilen). Ältere Einträge: [[LOG_2026]]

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

### 2026-12-02 · Claude · Reaktionen, Fusion, Duo-Karten (K36); Abläufe von Behemoth und Zwillingen (K34, Teil 1)
- Neu `scripts/reactions`: festes Element je Fähigkeit, 15 Reaktionen (die Waffe zündet), Fusion auf Rang 9 mit freiem Platz, Duo-Karten; Haken in `spell`, `spell_choices_v2`, `spell_ui_v2`, `ObjectController` Step, `spell_autocast`, `spell_v2` (`spell_level`), `abilities_v3`, `combo_charges`, `reset_round`.
- `dragon_ultimate`, `boss_framework_v2`: geschriebene Kämpfe für Sumpfbehemoth und Zwillingshexen, Kessel in ihren Farben. Feature 1126, Regression 841.

### 2026-12-02 · Claude · Kombo-Ladungen, Makellos und Hits 7–9 (K31)
- Neu `scripts/combo_charges`: Ladung (drei Kombo-Abschlüsse entladen sich), Makellos (drei Hits 9 ohne Treffer), 32 Entladungen (vier Klassen, ohne Element, Feuer, Eis, Blitz), Anzeige an der Auto-Hit-Leiste, Leuchten der Figur.
- Geändert: `talents` (Knoten Ladung und Kombo 7–9 statt Stufe III/IV, Hits bis 9), `master_combat` (Hits 7–9, Kombo-Abschluss auch im Nahkampf), `class_weapons` (Hits 7–9 der Fernkampfklassen), `hud`, `gameplay`, `spell`, `spell_variants`, `abilities_v3`, `spell_v2`.
- Feature-Suite 1117.

### 2026-12-02 · Claude · Zwölf neue Fähigkeiten mit Wahlrängen (K30, Teil 2)
- Neu `scripts/abilities_v3`: Klingenwirbel, Bebenschritt, Seelenernte, Glutspur, Frostlanze, Sturmtotem; Geisterschritt, Dornenwall, Kriegeratem, Bollwerk, Moosgolem, Notwehr; Zustand der Kombo-Ladungen.
- Geändert: Katalog (`build_spell_v2_catalog.py`, 12 + 12), `get_spell_data` (Tabelle statt fester Abstände), `spell_variants` (Daten der neuen Wahlränge), `cast_spell`, `spell_autocast`, `spell_v2`, `passives_v3`, `spell`, `gameplay`, `boss_combat`, `talents`, `reset_round`, `ObjectMonster` Step.
- Feature-Suite 1111: alle 72 Veränderungen der neuen Fähigkeiten mit Auslöser und Spur; Prüfungen des Angebots auf 12 + 12.

### 2026-12-02 · Claude · Vier Plätze und Wahlränge der zwölf vorhandenen Fähigkeiten (K30, Teil 1)
- Neu `scripts/spell_variants`: Daten, Zustand und Wirkung der Wahlränge 3/6/9 (36 aktive, 36 passive Veränderungen), neue Feldarten, gemeinsame Ereignisse (Rolle, Kombo-Abschluss, Partikel, Schaden).
- Geändert: `spell` (4 + 4 Plätze, Marken, Bossfaktor), `spell_v2`, `cast_spell`, `gameplay_polish` (Kettenblitz), `passives_v3` (Hirsch und Fee als Funktionen, zweiter Hirsch, zweite Fee), `spell_choices_v2`, `spell_ui_v2`, `ObjectController` Step (Wahlfenster), `menu_v3` (Wahlränge im Reiter Zauber), `test_room` (Wahl-Knopf), `elements` (Zähler in zwei Zeilen), `gameplay`, `talents`, `reset_round`, `ObjectMonster` Step.
- Feature-Suite 1109: Wahlfenster per Klick, vier Plätze, alle 36 aktiven Veränderungen; alte Drei-Platz-Prüfungen zählen vier.

### 2026-12-02 · Claude · Antworten am Abend: Reaktionen, Fusion, Duo-Karten, festes Element je Zauber (K36, K37)
- Kanon: Progression & Builds (Tabelle der 15 Reaktionen), Zauber & Passiva, DECISIONS, Roadmap.

### 2026-12-02 · Claude · Horde: mehr Gegner, Eliten mit Eigenschaften, Leistung (K32)
- `survivor_balance`: Bestand 24 → 100 (Minute 5) → 260 (Minute 30), Obergrenze 300, Tempelwellen und Altmodus mit dem alten Bestand (`population_profile_tuned`); Ereignisse größer, Schwarmwelle alle 150 s (doppelter Ring); Eliten im Takt 55 → 40 s ab Minute 2 mit Eigenschaften Schnell, Schild, Rufer, Frostspur, Wächter (`elite_*`, Schild und Wächter in `apply_attack_damage`).
- Leistung: Zeichnen nur im Bild, gestaffelte Trennung, weniger Aufrufe je Gegner (`gameplay`, `combat_feedback`, `master_skeleton`, `spell_world_v2`, `ObjectMonster`, `ObjectController`); Perf-Suite `FG_PERF_HORDE`. 294 Gegner 20,6 ms statt 257 Gegner 25,9 ms.
- Feature-Suite: Eliten, Schwarm, Bestand. Doku: Gegner & Spawns, Tests & QA, Kampf & Begegnungen.

### 2026-12-02 · Claude · Auftrag nach dem zweiten Spieltest: Kanon und Entwurf (K30–K35)
- Entscheidungen des Nutzers im Kanon: 4 + 4 Plätze, 12 + 12 im Angebot, Wahlränge 3/6/9, Kombo-Ladungen (Stufe III „Ladung“, Stufe IV „Kombo 7–9 und Makellos“), Element bestimmt die Entladung, mehr Gegner und Eliten, alles in 3D, alle Bosse als Ultimate. Frage a/b beantwortet; offen: Fähigkeiten verschmelzen.
- Entwurf des Agenten: sechs neue aktive und passive Fähigkeiten, Wahlränge aller 24, Hits 7–9, Entladungen je Klasse und Element. Dateien: Progression & Builds, Kampf & Begegnungen, Boss-Design (E3), Fähigkeiten VFX & Audio, Leitbild, DECISIONS, Roadmap (K30–K35), Bugs & Ideen.

### 2026-12-02 · Claude · Grafiken der entfernten Level gelöscht (Nutzer: „Ja, alles löschen“)
- Gelöscht: `FirstGame_ArtPack/environment/level_swamp` (107), `environment/level_ashfrost` (98), `enemies/level_enemies` (40). Doku: ArtPack-README, Assets & Pipeline, Level & Welten, `art_paths.py`, HANDOFF, DECISIONS.

### 2026-12-02 · Claude · Testraum (K29), Talentvorschau, Aufräumen Sumpf/Aschenfrost
- Neu `scripts/test_room`: vierter Modus des Testmenüs mit Trainingspuppe (Schadenszähler), Menü auf P / View (Stufe, Talentpunkte, Fähigkeiten Rang 0–9, Ausrüstung, Spielminute, Monster, Bosse); Haken in `boss_test_mode`, `ObjectController` Step/Draw GUI, `ObjectMonster` Step/Draw, `world_progression`, `spell` (Ein-Treffer-Hilfe schont die Puppe); IDE-Ordner.
- `talent_v3`: `tv3_preview_rect` meidet Karte und Elementring (`tv3_overlap`), Hinweis in der Karte bricht um. Feature-Suite: 21 Prüfungen Testraum, 1 Prüfung Vorschau (1068).
- Entfernt: `tests/tools/levels/` build_level, swamp, swamp_ground, ashfrost, ashfrost_ground, worldgen, props_common, build_enemies, enemies; Klänge `amb_fg_swamp`, `amb_fg_ruins`. Doku: Boss-Testmodus, Talente, Level & Welten, Audio, Gegner & Spawns, Assets & Pipeline, Roadmap K29, DECISIONS, Bugs & Ideen, AGENTS.md.
- Tests: alle Suiten PASS (docs, anchors, static, regression 829, feature 1068, boss 199, level 48, classes 151, visual 30, world 100); docs, regression, feature auf dem Endstand, die übrigen vor zwei reinen Zeichenänderungen.

### 2026-12-02 · Claude · Drache als Ultimate-Kampf (K28)
- Neu `scripts/dragon_ultimate`: geschriebener Ablauf je Phase mit Kombinationen (abgeschnittene Attacken laufen weiter), Kessel aus Feuer (Spieler bleibt drinnen, Wand brennt), Zwischenphase Himmelsbrand (Drache unerreichbar), Enrage Weltenbrand nach 150 s in Phase 4, Ansagen der Mechaniken und Phasen. Haken in `boss_framework_v2`, `boss_choreo` (`bc_complex`), `spell` (`apply_attack_damage`), `run_lives`, `ObjectController` Draw End / Draw GUI; Tornados bewegen sich unabhängig (`dragon_encounter`).
- Film `record_scene.py dragonult` (Zeitraffer, Liste der Ansagen); Doku: Boss-Design E2, DECISIONS, Roadmap K28, Systemnotizen Bosse und Tests & QA, AGENTS.md.
- Tests: Regression 829 (7 neue Prüfungen des Ultimate-Kampfs) und Boss 199 PASS auf dem Endstand; Feature 1043, Level 48, Klassen 151, Visual 30, Welt 100, static, docs PASS auf dem Stand vor den letzten zwei kleinen Änderungen (eigene Zeile für Phasentitel, Schutz der Nahkampf-Abfrage). Boss-Suite prüft die festen Sequenzen mit `global.dult_off`. Aufräum-Werkzeug löscht Aufnahmebilder erst nach 3 Stunden. Ein Echtzeit-Video wurde auf Wunsch des Nutzers verworfen, Bilder gelöscht.
