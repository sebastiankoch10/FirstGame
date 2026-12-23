---
tags: [log]
updated: 2026-12-23
---
# Änderungslog (neueste Einträge oben, je 2–5 Zeilen). Ältere Einträge: [[LOG_2026]]

### 23.12.2026 · Claude · Geschichte als Vorschlag
Hintergrundgeschichte, Rollen und Groll aller Bosse, zwei neue versteckte Bosse, zwei Enden und alle Sätze des Spiels ausgearbeitet; nichts eingebaut, nichts bestätigt. `docs/Design/Geschichte & Welt.md`, Index, Bugs & Ideen, HANDOFF.

### 23.12.2026 · Claude · 16 Wesen als 2D-Figuren
Beschworene Wesen und Begleiter erscheinen als Figuren statt als Lichtkörper (Nutzer: erste Vorschläge so einbauen). `tests/tools/godot/creatures2d/`, `godot/assets/figures/creatures.*`, `fx_bodies.gd`, `fx_abilities.gd`; `wesen.*` und sein Import entfernt. Dazu R23/R24: Meteor, Finsternis, Lebensbalken, Geschosse der Arkanistin.

### 23.12.2026 · Claude · Neuer Figurenstandard
Der Nutzer nimmt die Tafel der Bild-KI als Standard. Abgelegt in `FirstGame_ArtPack/figuren_standard_2026-12/`, Werkzeuge in `tests/tools/bildki/`, neue Notiz `docs/Systeme/Bild-KI.md`; Regel in `Visuelles Leitbild & Animation` 4.7, `AGENTS.md`, Roadmap. Neue Skelette als Vorschläge gemalt (`C:\BildKI\bilder\skelette1`), Wahl offen; Freistellen repariert.

### 23.12.2026 · Claude · Lokale Bild-KI eingerichtet
Auf Wunsch des Nutzers ComfyUI mit FLUX.2 klein 4B in `C:\BildKI` (außerhalb des Repos); drei Testfiguren mit den Skeletten als Vorlage, Urteil offen. Nichts im Spiel geändert.

### 23.12.2026 · Claude · Samurai-Stilprobe beendet, Arcade gelöscht
Einstellung „Samurai-Stil“ ausgebaut (`settings.gd`, `ui.gd`, `world_view.gd`, `settings_tests.gd`, `import_assets.py`, `art_paths.py`), Arcade samt Quellen gelöscht, Diorama nur noch im ArtPack.

### 23.12.2026 · Claude · Figurenregel: 2D für immer, Grundregel als Entwurf
Nach dem Gespräch mit dem Nutzer: Regel und offene Fragen in `docs/Design/Visuelles Leitbild & Animation.md` 4.7, dazu DECISIONS, Bugs & Ideen, HANDOFF. Die Proben (Konzeptfiguren, 3D-Skelett) sind verworfen, nicht committet, nichts im Spiel geändert.
Nachtrag: Punkte 2–8 vom Nutzer bestätigt, Punkt 1 in Merkmale gefasst und bestätigt; `AGENTS.md` nachgezogen.

### 23.12.2026 · Claude · R13 bis R20: die gemeldeten offenen Punkte
Restbefunde der Bosse, Zahlenvergleich (618 gleich, 1 gewollt anders), Bot mit Abstand, lebende Talentvorschau, Waldfee/Waldschlange/Irrwisch ab Level 5, Gamepad mit nachgestellten Eingaben; R16 gestrichen, R18 nicht gebaut, R19 „Heute“ bleibt. `godot/scripts`, `godot/tests`, `tests/tools/godot`, Doku.

### 23.12.2026 · Claude · K84 Samurai-Stilprobe eingebaut
Pause → Optionen (und Titel → Einstellungen) → „Samurai-Stil (Probe)“: Heute, Arcade, Diorama; Regeln und Trefferflächen gleich. `godot/scripts/view/world_view.gd`, `ui/ui.gd`, `core/settings.gd`, `tests/settings_tests.gd`, `tests/tools/godot/import_assets.py` (`samurai_styles`), `tests/tools/assets/art_paths.py`, `godot/assets/figures/samurai_arcade_*`, `samurai_diorama_*`.

### 23.12.2026 · Claude · Dauerauftrag: Arkanistin 85 Leben
`godot/scripts/sim/hero.gd`, `godot/tests/mage_tests.gd`, `godot/tests/bench.gd`, `tests/tools/godot/balance.py` (`--extra`), Doku.

### 23.12.2026 · Claude · Dauerauftrag: Kante an der Kesselwand des Behemoths (am Bild nicht geprüft)
`godot/scripts/view/boss_view.gd`, `docs/Bugs & Ideen.md`.

### 23.12.2026 · Claude · Dauerauftrag: Minibosse mit Umriss in Runenfarbe
`godot/scripts/view/boss_view.gd`, `docs/Bugs & Ideen.md`.

### 23.12.2026 · Claude · Dauerauftrag: Brut des Behemoths mit Rand und warmen Augen (am Bild nicht geprüft)
`godot/scripts/view/boss_view.gd`, `docs/Bugs & Ideen.md`.

### 23.12.2026 · Claude · Dauerauftrag: nur der nächste Fund zeigt sein Namensschild
`godot/scripts/ui/overlay.gd`, `docs/Bugs & Ideen.md`.

### 23.12.2026 · Claude · Dauerauftrag: keine Fehlermeldung mehr beim Beenden
`godot/scripts/view/music.gd`, `docs/Bugs & Ideen.md`.

### 23.12.2026 · Claude · Dauerauftrag: Kontrolle bremst Minibosse
`godot/scripts/sim/horde.gd` (`pace_share`), `bosses/boss_mini.gd`, `godot/tests/mini_tests.gd`, `docs/Bugs & Ideen.md`.

### 23.12.2026 · Claude · Dauerauftrag: Kristalle je Element auf der Abschlusskarte
`godot/scripts/ui/screens.gd`, `docs/Bugs & Ideen.md`, `docs/Systeme/Godot-Fassung.md`.

### 23.12.2026 · Claude · Dauerauftrag: Flammen an Feuerschalen und Kerzen
`godot/scripts/view/stage_builder.gd` (`flames`, Baustein `boss_flame`), `docs/Bugs & Ideen.md`.

### 23.12.2026 · Claude · Dauerauftrag Schritt 4, Teil 8: Boss-Kamera
`godot/scripts/view/boss_view.gd` (`focus`): die Kamera rückt nach Norden, soweit der Kopf eines Bosses sonst unter der Bossleiste läge (höchstens 135 Einheiten). Behebt die Meldungen zu Drache, Grabastronom, Glasheiliger, Seidenkönigin, Behemoth und Minibossen.

### 23.12.2026 · Claude · Dauerauftrag Schritt 4, Teil 7: Bodenlicht an Mauern
`godot/shaders/floor_fade.gdshaderinc` (neu), `fx_wash.gdshader`, `project.godot`, `godot/scripts/view/world_view.gd` (`_floor_map`). Flaches Licht läuft vor Mauern und Kanten weich aus. Godot-Tests 1841 PASS.

### 23.12.2026 · Claude · Dauerauftrag Schritt 4, Teil 6: Zwillingshexen in Bildschirmauflösung
`tests/tools/godot/figures3d/witch.py` (neu), `guardian.py` (Konturfarbe), `import_assets.py`, `boss_view.gd`, `godot/assets/figures/astral*`. Damit sind alle fünf genannten Figuren neu.

### 23.12.2026 · Claude · Dauerauftrag Schritt 4, Teil 5: Level 4 bis 9
Oberes Ende der Levelfaktoren gedämpft (`godot/scripts/sim/sim.gd`, `horde.gd`), gemessen mit `balance.py runs --gear` und `talents -1`. Godot-Tests 1841 PASS.

### 23.12.2026 · Claude · Dauerauftrag Schritt 4, Teil 4: Behemoth in Bildschirmauflösung, Treffer-Blitz
`tests/tools/godot/figures3d/behemoth.py` (neu), `guardian.py` (Renderteil gemeinsam), `import_assets.py`, `godot/scripts/view/boss_view.gd` (Treffer-Blitz aller Bosse 0,3→0,1 und 0,45→0,16; Lichtdeckel Behemoth), `godot/assets/figures/behemoth.*`.

### 23.12.2026 · Claude · Dauerauftrag Schritt 4, Teil 3: Wächter in Bildschirmauflösung
`tests/tools/godot/figures3d/guardian.py` (neu), `import_assets.py` (`model`), `godot/scripts/view/world_view.gd`, `main.gd` (`guard=1`), `godot/assets/figures/guardian_*`. Godot-Tests 1841 PASS. Behemoth und Hexen folgen.

### 23.12.2026 · Claude · Dauerauftrag Schritt 4, Teil 2: Grabastronom und Maskenprozession in Bildschirmauflösung
Figuren und Teile aus den 1254er Tafeln des Hofs in doppelter Größe geschnitten (`tests/tools/godot/import_assets.py`, `godot/scripts/view/boss_view.gd`, `godot/assets/figures/grave*`, `masks*`). Godot-Tests 1841 PASS. Behemoth, Hexen, Wachen folgen.

### 22.12.2026 · Claude · K83 B2 Bossangriffe (Godot)
Jeder Hauptboss bringt zusätzlich Einschlagsalven (Bild der Bombe), fünf wechselnde Flächenmuster und Wesen am Rand, die aufladen und quer schießen. Flammen und Schleier gedämpft. `godot/scripts/sim/bosses/boss_onslaught.gd` (neu), `bosses.gd`, `view/boss_view.gd`, `fx/fx.gd`, Shader.

### 23.12.2026 · Claude · Dauerauftrag Schritt 4, Teil 1 (Godot)
- Schadenszahlen weichen Nachbarn aus, Elite-Balken und Eigenschaften größer, Siegeszug 2 % statt 4 %, fünf Effektregeln neu gemessen. `ui/overlay.gd`, `data/talent_net.json`, `tests/tools/godot/talent_net.py`.

### 23.12.2026 · Claude · K83 B4/B5 nachgeprüft (Godot)
- Alle übrigen Fähigkeiten als Kontaktbögen angesehen und Schwaches ersetzt (Lunte mit Zündschnur-Ton und Einschlägen, Feuerball, Schwalben, Blitzschneise, Schnittwind, Blitzkäfig, Lawine, Raben, Windspiel, Himmelsauge, Motte, Hermelin, Katze u. a.); Gegnerkugeln ohne weißen Kern. `godot/scripts/fx/`, `view/world_view.gd`, `Audio/Sources/build_godot_sfx.py`.

### 23.12.2026 · Claude · K83 B3 Fähigkeiten an der Form erkennbar (Godot)
- Eigene 3D-Körper je Form und Element (`godot/scripts/fx/fx_shapes.gd`, `fx_bodies.gd`, zwei Shader), Linien nur noch bei Blitz und Spiegelstrahl, keine weißen Kugeln am Boden, Donnerschritt wackelt kaum noch. Godot-Tests 1841 PASS; Stichproben als Kontaktbögen angesehen, nicht abgenommen.

### 22.12.2026 · Claude · K84 (Samurai-Stilprobe Arcade/Diorama) ans Ende des Dauerauftrags eingetragen
- docs: Roadmap, DECISIONS, Bugs & Ideen, HANDOFF. Noch nichts gebaut.

### 22.12.2026 · Claude · K83 B1 Licht und Kontrast (Godot)
Alles Leuchtende schwächer, Wald und Burg dunkler mit mehr Kontrast, Licht auf Figuren gedeckelt (Seidenkönigin wieder erkennbar), Lichter und Glanzpunkte addieren sich nicht. `godot/shaders/`, `godot/scripts/fx/fx_kit.gd`, `godot/scripts/view/`. Tests 1839 PASS.

### 2026-12-22 · Claude · K82 Fähigkeiten, Bosse, Heilung (Godot)
- Faktoren je Fähigkeit und Rang (`ability_tune.json`), Haltregel, Karussell neu, Heilung als sechste passive Form (`form_heilung.gd`, sieben neue Symbole), Bossleben je Boss und Stufe (2 bis 3 min), Eliten; Messwerkzeug `balance.py`, `godot/tests/bench.gd`. Godot-Tests 1839 PASS. [[Roadmap & Vertical Slice]], [[Godot-Fassung]], [[Boss-Design]], [[DECISIONS]]

### 2026-12-22 · Codex · Zwei animierte Samurai für Claude Code
- `FirstGame_ArtPack/characters/samurai_stilvergleich_2026-12/` mit `arcade/`, `diorama/`, `quelle/`, Tempelaufnahmen, `animation.html`, `index.html` und `README.md`. Je 24 Aktionen in acht Richtungen. [[Visuelles Leitbild & Animation]], [[Roadmap & Vertical Slice]], [[DECISIONS]], [[Bugs & Ideen]], [[HANDOFF]].
- Godot-Render, Import, Figurenlader und Abgleich mit der Vorschau PASS. Nach visueller Zweitprüfung Zopf bei der Rolle und Klingenrücken nachgearbeitet. Spielintegration und Spieltest NOT RUN.

### 2026-12-22 · Codex · Samurai im Tempel vergleichen
- `FirstGame_ArtPack/characters/samurai_stilvergleich_2026-12/` mit fünf Stilproben und heutiger Referenz in `index.html`. Godot-Aufnahmen von 100 bis 164 px und Browseransicht mit Trefferpunkten PASS. [[Visuelles Leitbild & Animation]] 4.6, [[DECISIONS]], [[HANDOFF]].

### 2026-12-22 · Claude · K81: Symbole der Talente und der Ausrüstung neu
- Stil „Leuchtlinien“: `tests/tools/godot/icons/motifs_items.py`, `build_icons.py`; `godot/assets/ui/tal_*`, `eqi_*` ersetzt, `eq_icons_*` entfernt; `gear_window.gd`, `gear_view.gd`, `buffs.gd`, `talent_window.gd` (Mindestgröße der großen Knoten); `import_assets.py` ohne diese Bilder; Tests in `ability_tests.gd`, `buff_tests.gd`.
- Godot-Tests 1825 PASS, 0 FAIL; Import und Doku PASS; `visual-qa`: Größe im Netz FAIL, behoben und selbst geprüft, sonst PASS; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81: Fusion ist ein Zauber aus beiden
- `sim/reactions.gd` (`joint_step`, `order`, `around`, `joint_cooldown`, `joint_times`), `sim/abilities.gd` (`cast_at`, `full`), `sim/forms/form.gd` (`place`, `goal`, `follow`), Fächer, Strahl, Welle; beide Symbole und Rang der Fusion in HUD, Pause, Schadensmesser (`Ui.ability_icons`); Fusionsränge erst mit vollem Build; Tests in `reaction_tests.gd`.
- Godot-Tests 1824 PASS, 0 FAIL; Doku PASS; Messung gemeinsam gegen getrennt im Mittel 1,13 (96 Paare) ([[Godot-Fassung]]); GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81: Fusionen verständlicher dargestellt
- Name aus beiden Zaubern überall (`Reactions.name_of`), Text mit dem, was die Fusion bringt, Reaktion klein als „Zuendet: …“: `sim/reactions.gd`, `sim/run_stats.gd`, `sim/test_room.gd`, `ui/screens.gd`, `ui/pause_menu.gd`, `ui/damage_meter.gd`, `ui/hud.gd`, `ui/ui.gd` (`fit_size`), Bild-Option `fuse=N` in `main.gd`; Tests in `reaction_tests.gd`, `meter_tests.gd`.
- Godot-Tests 1810 PASS, 0 FAIL; Doku PASS; `visual-qa` viermal PASS, danach Reaktionszeile größer und Meldung einheitlich „Fusion: A + B, Rang N“; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81: Pause, „Elemente und Reaktionen“ nur mit aktiven Zaubern
- `godot/scripts/ui/pause_menu.gd` (`owned`, `reaction_rows`, `line_at`, `_element_window`): Kreis und Linien nur aus aktiven Zaubern, Waffe nur mit goldenem Ring und eigenem Abschnitt, Passive entfallen, Zeilen rücken bei Bedarf zusammen; `godot/tests/pause_tests.gd` mit zehn neuen Prüfungen.
- Godot-Tests 1800 PASS, 0 FAIL; Doku PASS; `visual-qa` (fünf Bilder, mit und ohne Waffenelement) viermal PASS, Schrift der Waffenreaktionen danach einen Punkt größer; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81: Alle 123 Symbole der Fähigkeiten neu
- Stil A „Leuchtlinien“ (Nutzer), ein eigenes Motiv je Fähigkeit, passive im Ring: neues Werkzeug `tests/tools/godot/icons/` (`build_icons.py`, `parts.py`, `motifs_active.py`, `motifs_passive.py`), Bilder `godot/assets/ui/icon_ab_*.png`; die 120 Formsymbole `icon_form_*` entfernt.
- `Ui.ability_icon(id)` statt Form und Element (`ui.gd`, `hud.gd`, `screens.gd`, `pause_menu.gd`, `buffs.gd`, `damage_meter.gd`, `test_room_ui.gd`), weiches Verkleinern; `import_assets.py` ohne Formsymbole; ein neuer Test.
- Godot-Tests 1790 PASS, 0 FAIL; Import, Doku, Statik PASS; `visual-qa`: aktiv/passiv PASS, Lesbarkeit FAIL (Erde nah an Licht, Eis an Blitz, runde Steine gleich); nachgebessert und selbst an neuen Bildern geprüft; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81: Film der zehn aktiven Grundformen
- Aufnahme-Optionen für Filme einer Fähigkeit vor einer Gruppe in `godot/scripts/main.gd`: `pack=N`, `pack_dx=`, `pack_refill`, `nolevelup`, `stop_on=`, `stop_n=`, `stop_after=`, `roll_every=`; beschrieben in `docs/Systeme/Godot-Fassung.md`.
- Film der Formen 401 bis 410 (ohne Element, Rang 1, je dreimal in 16 Skelette) dem Nutzer geschickt, nur außerhalb des Projekts.
- Godot-Tests 1789 PASS, 0 FAIL; Doku-Prüfung PASS; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 7 Teil 6: Aufräumen
- Vier Funktionen ohne Aufrufer entfernt: `sim/horde.gd` (`has_trait`), `sim/talents.gd` (`open_hits`), `sim/world_map.gd` (`line_free`, `_seg_box`), `sim/bosses/boss_dragon.gd` (`mouth_height`).
- Überholte Punkte gestrichen: `docs/Bugs & Ideen.md` (K81-Einträge nach Paket 1 und 2, Karte, Fundorte, Talentnetz, Kontostufe), `docs/Systeme/Godot-Fassung.md` („Noch nicht gebaut“), Roadmap Zeile 7 gebaut. Neu offen: Schriften des HUD (Barlow statt Alegreya Sans).
- Godot-Tests 1789 PASS, 0 FAIL; Doku PASS; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 7 Teil 5: Feinschliff
- Symbole der Fähigkeiten ohne Form wie in der Vorlage: `tests/tools/godot/import_assets.py` (`icon_ab_301/309/312.png`), `ui/ui.gd` (`ability_icon` mit Nummer), Aufrufer in `buffs`, `damage_meter`, `hud`, `pause_menu`, `screens`, `test_room_ui`.
- Keine Meldungen mehr beim Start und Beenden: `ui/title_menu.gd` (Maus erst im Baum, Reiter als Kind ab Anfang), `title.gd` (Welt und Kamera erst beim Aufbau, Ton und Menü frei), `view/world_view.gd` (Fuchs nur für die Arkanistin), `main.gd` (Testraum-Oberfläche nur mit `room=`).
- `godot/tests/run_tests.gd`: `suite`, Parse- und Skriptfehler zählen als FAIL statt Hängen oder stillem PASS (Gegenprobe mit zwei kaputten Dateien).
- Godot-Tests 1789 PASS, 0 FAIL; Import PASS; `visual-qa` PASS; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 7 Teil 4: Vergleich der Zahlen mit GameMaker
- Neu: `tests/tools/godot/compare_numbers.py` (Strukturen der Vorlage, Klassen, Startwaffen, Skelettrollen, Bosse gegen die Konstanten der Godot-Fassung).
- Ergebnis PASS: 347 Zahlen gleich, keine anders; 31 nur als Literal, 10 erklärt, 59 bewusst weggelassen; Gegenprobe greift. `abilities.json` neu erzeugt unverändert, Talentnetz PASS.
- Godot-Code unverändert; Godot-Tests NOT RUN (nicht nötig), GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 7 Teil 3: Messung der fünf Regeln
- Neu: `tests/tools/godot/rules.py` (15 Feuerformen und Horde gegen die fünf Regeln), `godot/tests/rules_tests.gd`.
- Geändert: `fx/fx.gd` (Proben `fx_probe`, `own`, `mine`), `fx/fx_kit.gd` und `fx/fx_abilities.gd` (Protokoll der Bausteine), `view/camera_rig.gd` (`kicks`), `view/sfx.gd` (`calls`), `main.gd` (`noweapon`, `fx_probe`, `events_log`), `tests/run_tests.gd`.
- Viele Abweichungen gemessen, gemeldet, nicht behoben ([[Bugs & Ideen]]); Godot-Logik 1788 PASS, 0 FAIL; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 7 Teil 2: Lasttest
- Neu: `godot/scripts/core/load_test.gd` (Option `load=N`), `godot/tests/load_tests.gd`, `run.py perf`.
- Geändert: `view/world_view.gd` (Mondschatten eine Karte bis 36 m statt vier Stufen bis 70 m), `main.gd`, `tests/run_tests.gd`, `tests/tools/godot/run.py`.
- Lasttest 150 Gegner PASS (69 / 74 / 78 Bilder je Sekunde, vorher 48 bis 52); Godot-Logik 1785 PASS, 0 FAIL; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 7 Teil 1: Musik und Lizenzen
- Neu: `godot/scripts/view/music.gd`, `godot/tests/music_tests.gd`, `godot/assets/music/*.ogg` (acht Stücke, `import_assets.py music`).
- Geändert: `ui/title_menu.gd` (Eintrag und Seite „Musik und Lizenzen“, Auswahl nach Eingabe), `title.gd`, `main.gd` (`_music`), `sim/bosses.gd` (`fights`), `tests/run_tests.gd`, `tests/tools/godot/import_assets.py`.
- Godot-Logik 1783 PASS, 0 FAIL; `visual-qa` PASS; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 6 Teil 6: Review-Center
- Neu: `godot/scripts/core/review.gd`, `godot/scripts/ui/review_center.gd`, `godot/tests/review_tests.gd`, `godot/data/review_registry.json` (erzeugt).
- Geändert: `ui/pause_menu.gd` (Reiter Review, Urteilsdialog), `ui/screens.gd`, `ui/title_menu.gd`, `title.gd`, `main.gd` (`review=`), `tests/run_tests.gd`, `tests/resume_tests.gd`, `tests/tools/review/review.py` (Godot-Daten bei `build`).
- Godot-Logik 1773 PASS, 0 FAIL; `visual-qa` (Dialog FAIL, behoben); GameMaker-Suiten und `review_e2e` NOT RUN.

### 2026-12-22 · Claude · K81 Paket 6 Teil 5b: Testraum
- Neu: `godot/scripts/sim/test_room.gd`, `godot/scripts/ui/test_room_ui.gd`, `godot/scripts/view/dummy_view.gd`, `godot/tests/room_tests.gd`.
- Geändert: `sim/horde.gd` (`F_DUMMY`, `spawn_kind`), `sim/bosses.gd` (`remove_all`, Sekunde der Stärke), `sim/sim.gd` (`room`), `main.gd` (`room=`, Bild-Optionen, `protect`), `ui/hud.gd`, `ui/test_menu.gd` (Modus Testraum), `view/world_view.gd`, `tests/testmode_tests.gd`, `tests/run_tests.gd`.
- Zwischenauftrag: Film des Drachenkampfs (`record`, `boss=dragon stage=3 demo protect`, 2:00) verkleinert geschickt und gelöscht.
- Godot-Logik 1753 PASS, 0 FAIL; `visual-qa` (Liste FAIL, behoben); GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 6 Teil 5a: Testmodus
- Neu: `godot/scripts/ui/test_menu.gd`, `godot/tests/testmode_tests.gd`.
- Geändert: `ui/title_menu.gd` (Eintrag und Bildschirm „Testmodus“, Regler, Karte), `title.gd` (`start_test`, `test_set=`), `main.gd` (Optionen des Tests), `sim/bosses.gd` (`test_equip` mit Minute und Zufallsbuild, `difficulty`), `sim/talents.gd` (`preset` ohne Verteilen), `ui/hud.gd`, `tests/resume_tests.gd`, `tests/run_tests.gd`; Doku: Godot-Fassung, Boss-Testmodus, Spielstände & Titelmenü, Roadmap, TA 8, Bugs & Ideen, DECISIONS, HANDOFF.
- Godot-Logik 1717 PASS, 0 FAIL; `visual-qa` alle PASS; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 6 Teil 4: Lauf fortsetzen
- Neu: `godot/scripts/sim/run_save.gd`, `godot/tests/resume_tests.gd`.
- Geändert: `main.gd` (Lauf behalten, alle 20 s schreiben, löschen am Ende), `title.gd`, `ui/title_menu.gd` („Spiel fortsetzen“, Rückfrage), `core/saves.gd`, `sim/places.gd`, `sim/map_events.gd`, `ui/hud.gd`, `tests/run_tests.gd`; Doku: Godot-Fassung, Spielstände & Titelmenü, Speichern & Einstellungen, Karten & Etagen, Roadmap, Technische Architektur, Bugs & Ideen, DECISIONS, HANDOFF.
- Godot-Logik 1694 PASS, 0 FAIL; `visual-qa` alle PASS; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 6 Teil 3c: Buffs
- Neu: `godot/scripts/ui/buffs.gd`, `godot/tests/buff_tests.gd`, `godot/assets/ui/buff_glyph_0…4.png`.
- Geändert: `ui/hud.gd`, `ui/pause_menu.gd` („Wirkt auf dich“), `tests/run_tests.gd`, `tests/tools/godot/import_assets.py` (Zeichen der Buffs); Doku: Godot-Fassung, Roadmap, Technische Architektur, Bugs & Ideen, DECISIONS, HANDOFF.
- Godot-Logik 1672 PASS, 0 FAIL; `visual-qa` siehe Godot-Fassung; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 6 Teil 3b: Schadensmesser
- Neu: `godot/scripts/sim/run_stats.gd`, `godot/scripts/ui/damage_meter.gd`, `godot/tests/meter_tests.gd`.
- Geändert: `sim/sim.gd`, `sim/horde.gd` (Quelle je Treffer und Brand), `sim/forms/form.gd`, `sim/forms/form_geschoss.gd`, `sim/reactions.gd`, `sim/arcane.gd`, `sim/weapon_elements.gd`, `sim/abilities.gd`, `core/settings.gd` (Taste M), `ui/pause_menu.gd` (Status, Streifen im Reiter Zauber), `ui/hud.gd`, `ui/screens.gd` (Lauf-Ende), `main.gd`, `tests/run_tests.gd`; Doku: Godot-Fassung, Roadmap, Technische Architektur, Bugs & Ideen, DECISIONS, HANDOFF.
- Godot-Logik 1665 PASS, 0 FAIL; `visual-qa` siehe Godot-Fassung; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 6 Teil 3a: Pause mit Reitern
- Neu: `godot/scripts/ui/pause_menu.gd`, `godot/tests/pause_tests.gd`.
- Geändert: `ui/screens.gd` (Pause über `PauseMenu`, alte Karte entfernt), `ui/gear_window.gd`, `ui/talent_window.gd` (`framed`), `ui/ui.gd` (`Ui.figure` aus dem Titel), `ui/title_menu.gd`, `ui/hud.gd` (Testhilfen), `sim/sim.gd`, `sim/hero.gd`, `sim/horde.gd` (Testhilfen), `main.gd`, `tests/run_tests.gd`; Doku: Godot-Fassung, Roadmap, Technische Architektur, Bugs & Ideen, DECISIONS, HANDOFF.
- Godot-Logik 1654 PASS, 0 FAIL; `visual-qa` alle fünf Reiter PASS (Kleinigkeiten in Bugs & Ideen); GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 6 Teil 2: Einstellungen
- Neu: `godot/scripts/core/settings.gd`, `godot/tests/settings_tests.gd`.
- Geändert: `title.gd`, `ui/title_menu.gd` (Einstellungen in der Hauptliste, Liste der Vorlage), `main.gd`, `view/sfx.gd`, `view/camera_rig.gd`, `view/world_view.gd`, `fx/fx_kit.gd`, `ui/overlay.gd`, `tests/run_tests.gd`; Doku: Godot-Fassung, Speichern & Einstellungen, Roadmap, Technische Architektur, Bugs & Ideen, DECISIONS, HANDOFF.
- Godot-Logik 1642 PASS, 0 FAIL; `visual-qa` ohne Befund zum Beheben; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 6 Teil 1: Spielstände und Titelmenü
- Neu: `godot/scripts/core/saves.gd`, `godot/scripts/title.gd`, `godot/scenes/title.tscn`, `godot/scripts/ui/title_menu.gd`, `godot/tests/saves_tests.gd`, `godot/assets/ui/lv_*.png`.
- Geändert: `project.godot` (erste Szene der Titel), `main.gd` (Spielstände, Lauf aus dem Titel, zurück, nächstes Level), `screens.gd`, `ui.gd`, `talent_window.gd`, `sim/account.gd`, `sim/sim.gd`, `sim/campaign.gd`, `run_tests.gd`, `tests/tools/godot/run.py` (`previews`).
- Godot-Logik 1619 PASS, 0 FAIL; `visual-qa` mit kleinen Befunden, einer behoben; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 5 Teil 6: Wetter und Luft
- Neu: `godot/scripts/fx/atmos.gd`, `godot/scripts/view/atmos_view.gd`, `godot/shaders/atmos_mote.gdshader`, `godot/tests/atmos_tests.gd`.
- Geändert: `world_view.gd` (`atmos`), `main.gd` (Luft steht mit dem Spiel), `run_tests.gd`.
- Godot-Tests 1595 PASS, 0 FAIL, Import PASS; `visual-qa` mit Befunden (Glühwürmchen zu groß, ihr Licht bei Tag zu stark), behoben; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 5 Teil 5: Erzeugte Karten und Etagen
- Neu: `godot/scripts/sim/map_gen.gd`, `godot/scripts/sim/map_events.gd`, `godot/tests/gen_tests.gd`; `kit` in den vier `godot/assets/world/*/stage.json` (`tests/tools/godot/import_assets.py world`).
- Geändert: `units.gd` (`U.size`), `world_map.gd` (`from_data`, `remove_circles`), `sim.gd` (Etagen), `places.gd`, `elements.gd`, `pickups.gd`, `progress.gd`, `bosses.gd`, `population.gd`, `horde.gd`, `nav.gd`, `course.gd`, `shots.gd`, `bot.gd`; Bild: `world_view.gd`, `stage_builder.gd`, `shaders/ground.gdshader`, `fx.gd`, `fx_kit.gd`; Oberfläche: `hud.gd`, `overlay.gd`, `screens.gd`, `map_land.gd`, `map_window.gd`; `main.gd`, `run_tests.gd`, `map_tests.gd` (`U.size`).
- Godot-Tests 1586 PASS, 0 FAIL, Import PASS; `visual-qa` mit Befunden (Band über der Bossfähigkeit, Rand der Karte), behoben; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 5 Teil 4: Karte und Minikarte
- Neu: `godot/scripts/sim/map_markers.gd`, `godot/scripts/ui/map_land.gd`, `godot/scripts/ui/map_window.gd`, `godot/tests/map_tests.gd`; Rahmen, Marker und Wächtersymbole `godot/assets/ui/mapframe_*`, `marker*`, `guardian_map*`.
- Geändert: `sim.gd` (Summen, Marker), `horde.gd`, `hero.gd`, `forms/form.gd`, `reactions.gd`, `weapon_elements.gd` (Summen), `world_map.gd` (`plan_circles`), `hud.gd` (Minikarte, Tastenzeile), `overlay.gd` (Marker, Pfeile), `screens.gd` (Tab), `ui.gd` (`pix`), `main.gd` (`map_at`, `reveal`, `marks`), `run_tests.gd`, `tests/tools/godot/import_assets.py`.
- Godot-Tests 1545 PASS, 0 FAIL, Import PASS; `visual-qa` mit Befunden (Laufstatistik über dem Land, Tastenzeile in der Lebenskugel), behoben; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 5 Teil 3: Fundorte und Laufziele
- Neu: `godot/scripts/sim/places.gd` (Fundorte und Laufziele nach `run_progress`), `godot/tests/places_tests.gd`; Wächterinnen `godot/assets/figures/guardian_wald|schrein.*`, Zeichen `godot/assets/ui/guardian_sign_*`, Fundort-Stücke je Welt (`godot/assets/world/*/parts/fundort_*`, `sites` in `stage.json`).
- Geändert: `horde.gd` (Elite-Wache: Ruhe, Wecken, Posten, Hieb), `population.gd`, `hero.gd` (Segen), `pickups.gd` (Fund ohne Zählung), `world_map.gd` (`add_circles`, `blocked_wide`), `sim.gd`, `main.gd` (`noplaces`), `stage_builder.gd`, `world_view.gd`, `overlay.gd` (Marken, Zeichen), `hud.gd`, `fx.gd`, `run_tests.gd`, `tests/tools/godot/import_assets.py`.
- Godot-Tests 1527 PASS, 0 FAIL, Import PASS; `visual-qa` mit Befunden (Platte über der Heldin, dünner Ring, Zeichen und Balken der Wache), behoben; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 5 Teil 2: Weltverlauf
- Neu: `godot/scripts/sim/course.gd` (Weltverlauf nach `dwp_*`), `godot/shaders/mist.gdshader` (Nebel aus weichen Schichten), `godot/tests/course_tests.gd`.
- Geändert: `sim.gd` (`course`, `run_seed`, `level_done`), `bosses.gd` (Bossplatz erst im schließenden Level, Saaltexte je Welt im Takt der Vorlage), `population.gd` (Wellen), `bot.gd`, `world_map.gd` (Tore, `add_box`), `nav.gd` (`refresh`), `stage_builder.gd` und `world_view.gd` (Flügel, Verschlüsse, Nebel, Siegel), `hud.gd` (Band, roter Rand, Phasentitel darunter), `overlay.gd` (Pfeil), `screens.gd` (Titel der Abschlusskarte), `main.gd` (Uhr des Torzugs, `goto=`), `tests/tools/godot/import_assets.py` und `godot/assets/world/schrein/stage.json` (geschlossene Lage der Flügel), `mini_tests.gd`, `run_tests.gd`.
- Godot-Tests 1480 PASS, 0 FAIL, Import PASS; `visual-qa` mit Befunden (Phasentitel, Pfeil), behoben; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 5 Teil 1: Vier Welten und Kampagne
- Neu: `godot/scripts/sim/campaign.gd` (neun Level der Vorlage), `godot/shaders/ground.gdshader` (Boden aus Lagen), `godot/shaders/fade_part.gdshader` (Lichtung der Kronen), `godot/tests/world_tests.gd`; erzeugt `godot/assets/world/wald|tempel|nebelgrat/`, `godot/assets/figures/skeleton_warrior.*`.
- Geändert: `sim.gd`, `bosses.gd`, `boss_mini.gd`, `horde.gd`, `progress.gd`, `element_bank.gd`, `gear.gd`, `world_map.gd` (Wasserraster, `surface_h`), `bot.gd` (Runde je Welt), `stage_builder.gd`, `world_view.gd` (Licht je Welt, Horde je Welt), `main.gd` (`campaign=`, `world=`), `fx.gd`, `fx_abilities.gd`, `fx_kit.gd`, `water.gdshader`, `project.godot` (globale Shaderwerte), `tests/tools/godot/import_assets.py` (alle vier Welten), die Tests.
- Godot-Tests 1447 PASS, 0 FAIL, Import PASS; `visual-qa` mit Befunden, die treppigen Ufer behoben, der Rest aus der Vorlage; GameMaker-Suiten NOT RUN.

### 2026-12-22 · Claude · K81 Paket 4 Teil 5: Elementarkonto und Elemente der Waffe
- Neu: `godot/scripts/sim/element_bank.gd` (Konto, Fassungen, große Partikel), `godot/scripts/sim/weapon_elements.gd` (Glutkern, Frostkern, Sturmkern, Archetypen), `godot/tests/bank_tests.gd`.
- Geändert: `sim.gd`, `progress.gd`, `talents.gd`, `horde.gd`, `bosses.gd`, `heavy.gd`, `arcane.gd` (Entladungen mit Element), `reactions.gd` (Abschlüsse, Gabe), `abilities.gd` (Gabe eine von acht Stufen), `main.gd`, `world_view.gd`, `shaders/fx_orb.gdshader`, `ui.gd`, `screens.gd`, `hud.gd`, `talent_window.gd`, `fx.gd`, `run_tests.gd`; Doku: Godot-Fassung, DECISIONS, Roadmap, Technische Architektur, Progression & Builds, Bugs & Ideen.
- Godot-Tests 1407 PASS, 0 FAIL, Import PASS, docs PASS; `visual-qa` mit Befunden, die drei aus dieser Änderung behoben; GameMaker-Suiten NOT RUN.
