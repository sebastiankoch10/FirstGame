---
tags: [log]
updated: 2026-12-23
---
# Änderungslog (neueste Einträge oben, je 2–5 Zeilen). Ältere Einträge: [[LOG_2026]]

### 23.12.2026 · Claude · Geschichte eingebaut (Godot)
Seltene Sätze im Lauf, Seite „Chronik“, neue Bossnamen, die Frage nach Level 9 mit zwei Enden. Neu: `sim/story.gd`, `sim/finale.gd`, `ui/chronicle.gd`, `ui/tale_end.gd`, `data/story.json`, `tests/story_tests.gd`, `tests/tools/godot/build_story.py`, Klänge `st_knock`, `st_bell`, Schrift Alegreya Italic, Notiz [[Geschichte im Spiel]]. Behoben: Ein nach dem Fall des Endbosses verlassener Lauf geht jetzt zu Ende (`course.gd`).
Godot-Tests 1932 PASS, 0 FAIL; `visual-qa` mit Befunden, der lesbare Hinweis bei der Frage ist behoben, der Rest steht in [[Bugs & Ideen]]; GameMaker-Suiten NOT RUN.

### 23.12.2026 · Claude · Geschichte als Vorschlag
Hintergrundgeschichte, Rollen und Groll aller Bosse, zwei neue versteckte Bosse, zwei Enden und alle Sätze des Spiels ausgearbeitet; nichts eingebaut, nichts bestätigt. `docs/Design/Geschichte & Welt.md`, Index, Bugs & Ideen, HANDOFF.

### 23.12.2026 · Claude · 16 Wesen als 2D-Figuren
Beschworene Wesen und Begleiter erscheinen als Figuren statt als Lichtkörper (Nutzer: erste Vorschläge so einbauen). `tests/tools/godot/creatures2d/`, `godot/assets/figures/creatures.*`, `fx_bodies.gd`, `fx_abilities.gd`; `wesen.*` und sein Import entfernt. Dazu R23/R24: Meteor, Finsternis, Lebensbalken, Geschosse der Arkanistin.

### 23.12.2026 · Claude · Skelett-Krieger in allen Haltungen
Probe: die 64 alten Spielbilder als Haltung neu gemalt (`tests/tools/bildki/nachmalen.py`, `atlas.py`, `freistellen.py`), Ergebnis in `FirstGame_ArtPack/skelette_2026-12/`. Noch nicht im Spiel.

### 23.12.2026 · Claude · Skelette gewählt
Nutzer: Krieger B, Späher B, Wache A. Abgelegt in `FirstGame_ArtPack/skelette_2026-12/` (`art_paths.py`), Regel 4.7, Roadmap, DECISIONS.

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
