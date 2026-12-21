---
tags: [log]
updated: 2026-12-21
---
# Änderungslog (neueste Einträge oben, je 2–5 Zeilen). Ältere Einträge: [[LOG_2026]]

### 2026-12-21 · Claude · K81 Godot: Skelette in Bildschirmauflösung
- Nutzer: „die anderen Skelettmobs [sehen] auch ok aus, mach die einfach auch hd bildschirmauflösend“. `tests/tools/godot/import_assets.py` (`board_frames`, `_resized`, `_bled`) schneidet Späher und Wache aus den gemalten Tafeln in doppelter Größe; `godot/assets/figures/skeleton_scout.*`, `skeleton_guard.*` neu, `skeleton_warrior.*` gelöscht (ungenutzt); `godot/scripts/view/world_view.gd` (ganze Horde gemalt, `HORDE_BLADE` statt `HORDE_PAINTED`), `fx.gd`, `figure_batch.gd`.
- [[DECISIONS]], [[Kampf & Begegnungen]] „Normale Gegner der Godot-Fassung“, [[Godot-Fassung]], [[Bugs & Ideen]] (Heldin einzige Pixelfigur), [[HANDOFF]].
- Tests: Godot-Logik 263 PASS, Import PASS, `docs` PASS; eine Aufnahme aus Minute 7 selbst durchgesehen (Größe wie vorher, Kanten sauber); `visual-qa` einmal für beide Figurenänderungen des Tages: Skelette ohne Pixelraster, Kanten sauber, Stand und Größe plausibel (PASS); die dunklen Wachen heben sich im dunklen Wasserhof im Gedränge nur mäßig ab (Risiko, notiert); Samurai in allen 140 Ausschnitten die normale Figur (PASS; das gemeldete Rot ist ihr Trefferblinken). Bewegung und ganzer Lauf NOT RUN.

### 2026-12-21 · Claude · K81 Godot: Samurai schlägt alle neun Hiebe mit ihrer normalen Figur
- Nutzer: beim aufgeladenen neunten Hieb „kommt da eine ganz andere Samurai … der normale Sprite soll einfach wie vorher die Drehung machen“. Die Tafeln `combo4` bis `combo10` (Codex 19.12.) sind aus dem Bestand; `godot/scripts/view/world_view.gd` zeigt für jeden Hieb `hit<Bild>` ihrer Figur, `tests/tools/godot/import_assets.py` übernimmt `hit4`, `hit6` bis `hit9`, `godot/assets/figures/samurai.*` neu, `figure_batch.gd` (Kommentar).
- Regel für alle Klassen in [[Klassen]] 2 „Angriffe zeigen die eigene Figur“, [[DECISIONS]], [[Godot-Fassung]], [[Bugs & Ideen]] (Vorlage GameMaker zeigt die Tafeln noch), [[HANDOFF]].
- Tests: Godot-Logik 263 PASS, Import PASS; `docs` PASS; Aufnahme der Hiebe 4 bis 9 im Hintergrund selbst durchgesehen (überall die normale Figur); `visual-qa` und ganzer Lauf NOT RUN.

### 2026-12-21 · Claude · K81 Godot Paket 2 Teil 1: sechs Musterfähigkeiten, Halt
- Unterbau Ablauf × Element plus eigene Regel: `godot/scripts/sim/ability_data.gd`, `abilities.gd`, `forms/form.gd` und sechs Formen (`form_geschoss`, `form_kette`, `form_nova`, `form_begleiter`, `form_aura`, `form_schild`); `fireball.gd` entfällt. Zahlen per Werkzeug aus der Vorlage (`tests/tools/godot/build_abilities.py` → `godot/data/abilities.json`, `godot/tests/abilities_reference.json`). Angeschlossen in `sim.gd`, `progress.gd`, `hero.gd` (Schild fängt ab), `horde.gd` (Verlangsamen, Schock, Einfrieren).
- Bild und Ton: `godot/scripts/fx/fx_abilities.gd` (neu), `fx.gd`, `fx_kit.gd` (`bolt`, `wash`, Bodenmal mit Muster), Shader `fx_bolt`, `fx_wash`, `fx_shell`, `fx_sprite`, `world_view.gd` (Zustandsfarben); Oberfläche `hud.gd`, `screens.gd`, `overlay.gd`, `ui.gd` (drei aktive und drei passive Plätze, Karten, Symbole nach Form und Element). Bestand: `import_assets.py` (Symbole `icon_form_*`, Wesen, Klänge; `icon_101_*` gelöscht), `build_fx_textures.py` (Reif, Kristall), `tests/tools/assets/art_paths.py`.
- Aufnahmen: `tests/tools/godot/record_abilities.py`, elf Bögen in `FirstGame_ArtPack/vfx/godot_faehigkeiten_2026-12-21/`, Film `%LOCALAPPDATA%\FirstGame-Tests\godot\p2_alle_sechs.mp4`; dafür `main.gd` (`build=`, `frames_on=` …), `godot/tests/demo_events.gd`. Ältere Einträge dieses Logs nach [[LOG_2026]] verschoben.
- [[DECISIONS]], [[Godot-Fassung]], [[Roadmap & Vertical Slice]] K81 Paket 2, [[Bugs & Ideen]] „offen nach Paket 2 Teil 1“, [[HANDOFF]].
- Tests: Godot-Logik 263 PASS (neu `godot/tests/ability_tests.gd`: Werte aller Ränge gegen die Vorlage, Build, Angebot, Zustände, sechs Formen), Import PASS, ganzer Lauf von 30 Minuten 7 PASS, `docs` PASS; `visual-qa` einmal (Elemente unterscheidbar PASS; Frostnova Rang 6 zu flächig, Fackel der Glutmotte zu hell: beide danach gedämpft, nicht erneut geprüft; Bodenlicht schneidet an Mauern hart ab: offen). GameMaker-Suiten und Messung der fünf Regeln NOT RUN.

### 2026-12-21 · Claude · K81 Godot: Horde nur noch Laubpavian und Skelette
- Nutzer: „bei den normalen Gegnern … nur die Skelette und diese Paviane … alte hässliche Sprites, alle raus“. Fee, Schlange, Irrwisch und Elite-Irrwisch aus Logik, Bild, Effekten und Bestand entfernt (`godot/scripts/sim/horde.gd`, `shots.gd`, `godot/scripts/fx/fx.gd`, `godot/assets/figures/` 12 Dateien gelöscht); der gemalte Laubpavian neu als Krieger (`tests/tools/godot/import_assets.py`, `godot/assets/figures/baboon.*`, `godot/scripts/view/world_view.gd`, `figure_batch.gd`), gefiltert mit weichem Rand (`godot/shaders/figure.gdshaderinc`, `figure_painted.gdshader`, `figure_painted_edge.gdshader`; `figure.gdshader` und `figure_ghost.gdshader` spiegeln jetzt um den Fußpunkt).
- [[DECISIONS]], [[Kampf & Begegnungen]] „Normale Gegner der Godot-Fassung“, [[Godot-Fassung]], [[Bugs & Ideen]], [[HANDOFF]]. Parallel lief die Sitzung „K81 Paket 2“ im selben Verzeichnis; committet sind nur die eigenen Änderungen.
- Tests: Godot-Logik 184 PASS, Import PASS, ganzer Lauf von 30 Minuten 7 PASS (Höchststand 300 Gegner, 300 Geschosse); `docs` FAIL mit einem Fehler in `tests/tools/godot/build_abilities.py` (offene Datei der Sitzung Paket 2, kein Fehler aus diesem Auftrag); `visual-qa` einmal (keine alten Gegner, Kanten sauber, Verdeckung stimmig; Kontaktschatten des Pavians auf dunklem Boden schwach, Umriss der Elite im Gedränge dünn).

### 2026-12-21 · Claude · K81 Godot: verdeckte Heldin als Schattenriss
- Nutzer: „Schattenriss nehmen“. `godot/shaders/figure_ghost.gdshader`: Fassung C statt B (eine blassblaue Fläche mit heller Linie statt ihrer eigenen Farben); Vergleichsbogen neu beschriftet (`FirstGame_ArtPack/vfx/godot_muster_2026-12-20/heldin_verdeckt.png`).
- [[DECISIONS]] (B ersetzt), [[Kampf & Begegnungen]] 8, [[Godot-Fassung]], [[Bugs & Ideen]], [[HANDOFF]].
- Tests: Godot-Logik 184 PASS, Import PASS, `docs` PASS; `visual-qa` einmal (Heldin zu finden, Geschosse lesbar, Linie ohne Lücken: PASS; Versatz zum sichtbaren Teil aus dem Einzelbild nicht belegbar, die Tafel liegt nach Bauart deckungsgleich).

### 2026-12-20 · Claude · K81 Godot: verdeckte Heldin scheint durch
- Nutzer: „Umriss bauen“. Neu `godot/shaders/figure_ghost.gdshader`, zweite Tafel der Heldin in `world_view.gd`, `figure_batch.gd`: Wo Gegner oder Wände sie verdecken, scheint ihre Gestalt durch, mit heller Linie; Geschosse und Effekte bleiben darüber.
- Drei Fassungen verglichen (`FirstGame_ArtPack/vfx/godot_muster_2026-12-20/heldin_verdeckt.png`), gebaut ist B „Gestalt und Linie“ ([[DECISIONS]], [[Kampf & Begegnungen]] 8, [[Godot-Fassung]], [[Bugs & Ideen]]).
- Tests: Godot-Logik 184 PASS, Import PASS, `docs` PASS; `visual-qa` einmal (kein klarer Fehler, zwei Beobachtungen in [[Bugs & Ideen]]). Unverdeckt ändert sich kein Bildpunkt (Vergleich zweier Aufnahmen), kein Flimmern in einer Folge von 24 Schritten.

### 2026-12-20 · Claude · K81 Godot Paket 1: ein ganzer Lauf
- Effekte auf Fassung A „Glutkern“ festgelegt, B und C samt Tasten `1` `2` `3` entfernt (eigener Commit); gebogene Luft nur bei großen Treffern ([[DECISIONS]], [[Fähigkeiten, VFX & Audio]] 3).
- `godot/`: ganzer Versunkener Tempel (`import_assets.py`, `stage_builder.gd`, `world_map.gd`, `nav.gd`), Samurai vollständig (`hero.gd`, `heavy.gd`), alle Gegnerarten und Wellen (`horde.gd`, `population.gd`, `shots.gd`, `zones.gd`), Erfahrung, Stufen, Fundstücke (`progress.gd`, `pickups.gd`), HUD und Fenster (`scripts/ui/`), Effekte (`fx.gd`, `fx_kit.gd`, neue Shader), selbst spielender Lauf (`bot.gd` statt `demo.gd`), `main.gd`, `sim.gd`.
- Aufnahmen laufen im Hintergrund ohne Fokus (`tests/tools/godot/run.py`, Nutzer: Tests sollen den PC nicht blockieren). Horde beschleunigt (Raster ohne Listen, kein Wandtest auf freiem Boden).
- Tests: Godot-Logik 184 PASS, Import PASS, `docs` PASS, ganzer Lauf von 30 Minuten (`run_tests.gd -- long`) 7 PASS; `visual-qa` einmal, Trefferblitz nachgebessert, Rest in [[Bugs & Ideen]]. Messung der fünf Regeln und Lasttest NOT RUN. [[Godot-Fassung]], [[Roadmap & Vertical Slice]], [[HANDOFF]].

### 2026-12-20 · Claude · K81 Plan „Alles nach Godot“ freigegeben
- Nutzer: „Plan freigeben“. [[Roadmap & Vertical Slice]]: Vorschlag wird Plan (sieben Pakete, Stand je Paket), der Plan des Ausschnitts ist ersetzt, K79 und K80 sind Teil von K81. [[DECISIONS]], [[Fähigkeiten, VFX & Audio]] 3 (gewählte Fassung A).
- `AGENTS.md`: Godot als Hauptweg, GameMaker als Vorlage (Tech-Stack, Lieferung, Arbeitsteilung, Tests); [[00_Index]], [[Godot-Fassung]], [[Bugs & Ideen]].
- `godot/Ausschnitt starten.cmd` heißt jetzt `godot/Spiel starten.cmd`; Projektname und Kommentare ohne „Ausschnitt“.
- Tests: Godot-Logik 34 PASS, Import PASS, `docs` PASS. Kein Spielcode geändert.

### 2026-12-20 · Claude · K81 Godot: Paket 0 (Bühne und Muster), Auftrag auf das ganze Spiel erweitert
- Neu `godot/`: Projekt, Spiellogik ohne Bild (`scripts/sim/`: Samurai mit Laufen, Rolle, Combo 1; Skelettkrieger als Liste; Feuerball Rang 1), Darstellung (`scripts/view/`: Südtor des Versunkenen Tempels mit Licht, Wasser, Pixelfiguren), Effekte in drei Fassungen A „Glutkern“, B „Druckwelle“, C „Feuerblüte“ (`scripts/fx/`, `shaders/`).
- Neu `tests/tools/godot/`: `import_assets.py` (Figuren, Welt, Klänge aus dem Bestand), `build_fx_textures.py`, `run.py` (Import, Tests, Bilder, Filme), `compare.py`. Neue Notiz [[Godot-Fassung]].
- Nutzer abends: Wechsel endgültig, das ganze Spiel wird übertragen (mit den besprochenen Änderungen). Plan als Vorschlag in [[Roadmap & Vertical Slice]] K81, wartet auf Freigabe; [[DECISIONS]].
- Tests: Godot-Logik 34 PASS (`run.py test`), Import PASS, `docs` PASS; Prüfer `visual-qa` einmal mit den drei Vergleichsbögen (`FirstGame_ArtPack/vfx/godot_muster_2026-12-20/`), vier Befunde nachgebessert. Messung der fünf Regeln und Lasttest NOT RUN. GameMaker unverändert, dort keine Suite gelaufen.

### 2026-12-20 · Claude · K78 Anzeige und Effekte (Teile 1, 2, 3, 5)
- Grüne Heilzahlen (`scripts/combat_feedback`, `reset_round`) und Buff-Leiste nach Fassung A (`scripts/buffs`, `spr_buff_glyph`, `hud`, `menu_v3`).
- Effekte nach Fassung A „Nur feine Pixel“: 3D-Körper der Fähigkeiten aus (`S3D_BODIES` in `form_skill3d`), Pixelbilder zurück (`form_geschoss`, `form_faecher`, `form_kette`, `form_schild`, `passives_v3`, `spell_v2`, `spell_variants`, `ObjectPlayer` Draw); neu aus feinen Pixeln: Feuerstern, Sturmwolke, Gewitterwolke mit Blitz, Sonnenfeuer, Zündung der Reaktionen, Windkäfig (`form_regen` `fm_cloud_px`, `forms` `fm_burst_px`, `reactions`, `form_flaeche`).
- Ruckeln: Elementwolken per Shader (`sh_cloud_points`, `elements`), 1,0 statt 4,7 ms je Bild; Schadensmesser rechnet viermal je Sekunde (`damage_meter`). Aufnahme einer Horde mit festem Build: `record_scene.py --build/--fuse/--patch/--swap` (`scene_harness`, `run_native_harness`).
- Tests: Kompilieren, docs, static, effects, anchors, regression (628), visual (43), level (54) PASS; feature PASS (1649) in der Wiederholung nach einem nativen Absturz; boss, world, perf NOT RUN. Symbole (Teil 4): Konzeptbild, Stilwahl offen. Offenes → [[Bugs & Ideen]] K78.

### 2026-12-20 · Claude · Plan K78–K80 festgehalten, eigenständige Fassung
- Plan nach dem Spieltest abgenickt: K78 Anzeige und Effekte, K79 Bosse wie in FFXIV, K80 Talentbaum wie in Path of Exile 2; Soll in [[Boss-Design]] E5, [[Kampf & Begegnungen]] 9 und Begegnungen, [[Fähigkeiten, VFX & Audio]] 3, [[Progression & Builds]], [[Roadmap & Vertical Slice]] K78–K80, [[DECISIONS]], Ideen in [[Bugs & Ideen]].
- Eigenständige Fassung ohne GameMaker gebaut; `tests/tools/build_production.py` wartet jetzt bis 20 Minuten auf Igor (vorher 120 s, zu kurz).

### 2026-12-19 · Claude · Absturz beim Sternenstoß, Messung des Ruckelns
- `spell_second_target` prüft, ob das erste Ziel noch lebt: Der Sternenstoß der Arkanistin löst verzögert aus, starb das Ziel bis dahin, stürzte das Spiel ab (`scripts/spell_variants`). Kommentar in `scripts/player_looks` an K77 angepasst.
- Leistung gemessen: K77 ändert die Bildzeit nicht; größte Posten im Profil der Horde in [[Bugs & Ideen]] K61 (5).

### 2026-12-19 · Claude · K77 Schritte am Boden und feinere Arkanistin
- Nur klassische Samurai und neue Arkanistin mit Fuchs: Geh- und Laufbilder folgen dem zurückgelegten Weg, stehen am Körper statt an den Füßen, Gangart nach Tempo (`scripts/step_sync` erzeugt von `tests/tools/characters/step_sync.py`, `player_looks`, `ObjectPlayer` Step, `alt_flail`, `arcanist_fox`, `player_artpack`). → [[Charaktergrafik]]
- Arkanistin A und Fuchs fein aus ihren Quellbildern wie die Optiken C (`import_alternates.py --actors arcanist,fox`, `alternate_delivery.py`, 200 Sprites, Texturgruppe mit Mipmaps). `record_scene.py --classic`, Feature-Test.
- [[Visuelles Leitbild & Animation]] 2a/4.4/4.5/5.2, [[Klassen]], [[DECISIONS]], [[Roadmap & Vertical Slice]] K77, [[Spieler & Bewegung]], [[Tests & QA]], [[Bugs & Ideen]], [[HANDOFF]].

### 2026-12-19 · Codex · Sternengärtnerin mit Fuchs in 3D
- Eine bewegliche Studie des K65-Skins A mit drehbarer Vorschau, Fußansicht, Film und GLB unter `characters/sternengaertnerin_3d_2026-12`. → [[Charaktergrafik]]
- `tests/tools/characters/heldenprobe/`, `art_paths.py`, [[Visuelles Leitbild & Animation]], [[DECISIONS]], [[HANDOFF]].

### 2026-12-19 · Claude · K76 Paket 6: Neu würfeln
- Im Stufenaufstieg neue Karten nach denselben Regeln, 3 Mal je Lauf; Taste R (dort frei), Y am Pad oder Knopf unten rechts mit Restzahl; nicht bei der Truhe und nicht in der Wahl eines Wahlrangs (`spell_choices_v2`, `spell_ui_v2`, `pad_input`, `reset_round`, `ObjectController` Step, `feature_harness`). → [[Progression & Level-up]]
- Nach der Sichtprüfung: der Trefferbogen am Bildrand ist schmaler (`hud_cues`). Abschluss K76: Prüfer `qa` und `visual-qa`, Leistungsmessung Horde.

### 2026-12-19 · Claude · K76 Paket 5: Schadenszahlen und Gegnerleisten
- Schadenszahlen im GUI in einer eigenen Zahlenschrift des Baukastens mit Umriss (`UKF_NUM`), Waffe weiß, Zauber in ihrer Elementfarbe, Krits bernstein und größer, kurzes Anschwellen; Einstellung „Schadenszahlen: Alle / Zusammengefasst / Aus“ (Standard Zusammengefasst). Gegnerleisten schmal, dunkel gerahmt, rot (Elite violett) mit goldener Spur des eben verlorenen Lebens.
- `combat_feedback`, `ui_kit`, `game_feel`, `settings_list`, `gameplay` (`enemy_draw`), `spell`, `hud`, `ObjectMonster` Create, `feature_harness`. → [[Licht, Wetter & Effekte]], [[Gegner & Spawns]], [[Spielgefühl]]

### 2026-12-19 · Claude · K76 Paket 4: Lesbarkeit
- Eine Kennzeichnung für Benutzbares (Lichtring, nah Name und Aktion auf dunkler Plakette): Truhe, Arena, Wellenkreis, Fundort, Elementkugel, Ausrüstung, Weg nach unten. Pfeile am Bildrand nur für den offenen Weg nach unten und das Bosstor (Pfeil an der Figur entfernt). Roter Bogen am Rand zur Richtung eines Treffers, unter 30 % Leben roter pulsierender Rand mit Herzschlag.
- `scripts/hud_cues` neu; `hud`, `map_events`, `world_progression`, `map_markers`, `elements`, `gameplay`, `boss_combat`, `foe_heavy`, `ObjectController` Step und Draw_73, `feature_harness`, `effect_exceptions.json`. → [[Spielgefühl]]

### 2026-12-19 · Claude · K76 Paket 3 entfällt
- Nutzer: keine Kamera-Vorausschau, die Kamera bleibt fest auf der Figur; das Wackeln aus Paket 2 bleibt. Soll, DECISIONS, Roadmap und HANDOFF angepasst, kein Code (`docs/Design/Kampf & Begegnungen.md`, `docs/DECISIONS.md`, `docs/Design/Roadmap & Vertical Slice.md`).

### 2026-12-19 · Claude · K76 Paket 2: Treffergefühl
- Trefferpause für alle Klassen, für Krits und schwere Zaubertreffer länger, Zucken in Schlagrichtung ohne Rückstoß; Kurzstopp bis 60 ms bei Elite, Boss und schwerem Treffer am Spieler; ein Bildschirmwackeln mit Obergrenze und Einstellung; besiegte Gegner kippen weg; Töne für Krit, Kill und Elite, steigende Tonhöhe beim Aufsammeln (`game_feel` neu, `combat_feedback`, `audio_manager`, `gameplay`, `spell`, `boss_combat`, `world3d`, Steps der Weltobjekte).
- Eine Einstellungsliste für Titel, Pause und Optionen (`settings_list` neu, `gameplay`, `menu_v3`, `title_menu`). Tests in `feature_harness`, `visual_harness`; `world_harness` hebt den Kurzstopp nach einem Bosstod im Test auf. → [[Spielgefühl]], [[Speichern & Einstellungen]]

### 2026-12-19 · Claude · K76 Paket 1: Ausweichen reagiert sofort
- Eingabepuffer 0,15 s für Rolle und Sprung, die Rolle bricht Lande- und Slide-Erholung ab, Bogen der Bereitschaft unter dem Helden mit Aufleuchten und leisem Ton (`gameplay_polish` `movement_step`, `move_ready_draw`; `hud`, `gameplay`).
- Fünf neue Aufnahmen für K76 (`roll_ready`, `k_crit`, `k_kill`, `k_elite`, `heartbeat`; `Audio/Sources/recorded_picks.py`, `sounds/sfx_rec_*`). Prüfungen in `tests/feature_harness.gml`. Build-Zeitlimit von `QA/tools/run_qa_regression.py` wie bei den anderen Runnern (900 s statt 180 s). → [[Spieler & Bewegung]], [[Audio]], [[Tests & QA]]

### 2026-12-19 · Codex · Einbau der Fähigkeiten abgeschlossen und an Claude übergeben
- 95 Sprites für sechs Reaktionen samt Fusionen, Symbole, Samurai und Wegpfeil in `FirstGame.yyp`. Zeichenwege in `reactions`, `menu_v3`, `spell_ui_v2`, `hud`, `map_markers`, `player_looks`, `samurai_heavy` und `talent_v3`. Quellen und Import im ArtPack, `tests/tools/art` und `tests/tools/vfx`.
- Aufnahmen in `scene_harness`, `record_scene.py` und `run_native_harness.py`. → [[Zauber & Passiva]], [[Tests & QA]], [[HANDOFF]]

### 2026-12-19 · Codex · K68 Feuerball aus der Rückmeldung vom 15.12. abgeschlossen
- Durchschlag der Gegnerreihe ab Rang 1. Gemeinsamer Kontaktradius für Flug und Zielsuche behebt den Fehler beim Spielende. `feature` und `review` PASS.
- Dateien `cast_spell`, `combat_feedback`, `spell`, `spell_v2`, `spell_variants`, Katalog und Generator, `tests/feature_harness.gml`, [[Formen & Elemente]], [[Zauber & Passiva]], [[Tests & QA]].

### 2026-12-19 · Claude · K76 Spielgefühl geplant
- Plan vom Nutzer abgenickt: Ausweichen mit Puffer und Vorrang, Treffergefühl, Kamera mit Vorausschau, einheitliche Kennzeichnung, Schadenszahlen und Gegnerleisten neu, Neu würfeln; Tasten bleiben. Umsetzung in einer neuen Sitzung nach Codex' Commit.
- Dateien [[Kampf & Begegnungen]], [[Progression & Builds]], [[Roadmap & Vertical Slice]], [[DECISIONS]], [[Bugs & Ideen]], `docs/HANDOFF.md`.

### 2026-12-19 · Claude · K73 Nachtrag · Weg nach unten auffindbar
- Der offene Bogen zur nächsten Etage war im Spiel nicht zu finden (sah aus wie Kulisse, kein Hinweis). Jetzt: violettes Licht im Bogen, Pfeil am Bildrand mit „ABSTIEG“, Schrift „WEG NACH UNTEN“ auf dunkler Plakette, Ring beim Hineinstellen; Meldung nennt den Pfeil.
- Dateien `scripts/map_events`, [[Karten & Etagen]], [[Bugs & Ideen]] (Vorschläge zum Spielgefühl).

### 2026-12-18 · Claude · Absturz beim Zeichnen des Samurai behoben
- Codex' offener Einbau der Kombo-Posen las in `player_body_draw` die Step-Lokalen `visual_action` und `visual_moving` („not set before reading it“). `Step_0` legt Aktion und Eingabe jetzt als `visual_action_now` / `input_moving` ab (vorbelegt in `player_artpack`); Codex' Zeilen in `player_looks` lesen diese (dort noch nicht committet).
- Dateien `objects/ObjectPlayer/Step_0.gml`, `scripts/player_artpack`, `scripts/player_looks` (Codex' offene Zeilen), [[Charaktergrafik]].

### 2026-12-18 · Claude · K75 Nachtrag · Einbruch der Bildrate ab dem ersten Kampf behoben
- `uk_fill` (Füllung von Erfahrungs- und Bossleiste) schaltete die Mipmaps je Zeichnung aus und ein; der Runner entpackte dadurch zweimal je Bild die Texturseite `UI` (Horde: 630 ms je Bild, 1,6 FPS). Füllstreifen `spr_uk_fill` jetzt in `Default` ohne Mipmaps, kein Umschalten mehr: 32 ms je Bild, 33 statt 2405 `Texture flushed`.
- Dateien `scripts/ui_kit`, `sprites/spr_uk_fill`, `tests/tools/ui/ui_kit_sprites.py`, [[Rendering & Pixelraster]], [[UI, HUD & Menüs]].

### 2026-12-18 · Claude · K75 Aufräumen · Abschluss der Oberfläche
- Ungenutzte alte Fläche `talent_frame_panel` entfernt; Reste in Codex-Dateien (`spell_ui_panel`, `spell_ui_layout`, `spell_variant_detail_draw`) warten auf dessen Commit. Befunde von visual-qa, die älter sind, in [[Bugs & Ideen]] K75.
- Regressionstest klickt die erste Karte des neuen Stufenaufstiegs (`spell_choice_rect`) statt der alten Lage.
- Dateien `scripts/talents`, `QA/tools/qa_regression_harness.gml`, [[Bugs & Ideen]], [[Roadmap & Vertical Slice]], `docs/HANDOFF.md`.

### 2026-12-18 · Claude · K75 Paket 5 · Weltkarte, Testmodus, Review-Center nach Konzept C
- Weltkarte über dem weichgezeichneten Spiel mit dunkler Kartenfläche und dunklem Nebel; Testmodus und Review-Center vor dem Szenenbild des Titels; Testraum-Menü, Schadensbox und Fähigkeitenliste in den Flächen von C. `mv3_panel` statt `spell_ui_panel`.
- Dateien `world_map`, `boss_test_mode`, `test_room`, `review_center`, [[Weltkarte & Laufziele]], [[Boss-Testmodus]], [[Review-Center]], [[UI, HUD & Menüs]], [[Tests & QA]], [[Roadmap & Vertical Slice]].

### 2026-12-18 · Claude · K75 Paket 4 · Pause und Laufende nach Konzept C
- Pause mit fünf Reitern, Laufende, Kugelwahl, Ziehmenü und Talente im Titel nach Konzept C; dahinter das Spiel weichgezeichnet (`uk_backdrop_wanted` erweitert). Bausteine `mv3_*` zeichnen dunkle Flächen, neu `mv3_panel`; die alte Schriftleiter `ui_type` nimmt im GUI die Schnitte des Baukastens.
- Zahlen der Menüs mit Dezimalkomma, Schadensbalken dunkler, Ziehmenü über der Elementkugel. Aufnahmen `pause-*`, `edrag`, `echoice`, `runend`, `map`, Titel `talents`, `testmode`, `review` in `uik75`.
- Dateien `menu_v3`, `pause_tabs`, `ui_type`, `ui_kit`, `gameplay` (`round_menu_draw`), `element_choice`, `element_drag`, `equipment_ui`, `savegame`, `talent_v3`, `talent_tree_v4`, `damage_meter`, `spell_ui_v2`, `title_menu`, `ui_k75_harness.gml`, [[UI, HUD & Menüs]], [[Technische Architektur]], [[Elemente]], [[Spielstände & Titelmenü]], [[Tests & QA]], [[Roadmap & Vertical Slice]], [[DECISIONS]].

### 2026-12-18 · Claude · K75 Paket 3 · Titel nach Konzept C
- Titelmenü, Spielstände, Klassen- und Levelwahl, Einstellungen, Bestätigung, Abspann und Startbild nach Konzept C neu gezeichnet: Szenenbild `spr_uk_title` mit langsamer Fahrt, Menü links mit Bernsteinmarke, Karten und Tastenhinweise aus dem Baukasten, Maus über `uk_in`.
- Baukasten: `uk_hints_w`, `uk_num` (Dezimalkomma), `uk_elem_col` (Farbe je Element, ersetzt `spell_choice_col`/`spell_choice_num`). Bilder der Oberfläche über `PICTURES` in `ui_kit_sprites.py`.
- Dateien `title_menu`, `ui_kit`, `spell_ui_v2`, `ui_k75_harness.gml`, `tests/tools/ui/ui_kit_sprites.py`, `ui_kit_assets.py`, `sprites/spr_uk_title`, `FirstGame.yyp`, [[Spielstände & Titelmenü]], [[UI, HUD & Menüs]], [[Assets & Pipeline]], [[Tests & QA]], [[Roadmap & Vertical Slice]], [[DECISIONS]].

### 2026-12-18 · Claude · K75 Paket 2 · Stufenaufstieg nach Konzept C
- Stufenaufstieg, Truhe, Wahlrang und Fusion als Karten nach Konzept C: Symbol im Elementrahmen, neun Rangstufen, Text in passender Größe, Werte alt → neu, Wahl-Knopf, Leiste „Dein Build“. Wahl per Zahl, Pfeilen, Maus und Pad.
- Dahinter das Spielbild weichgezeichnet und abgedunkelt (`uk_backdrop_*` in `render_present`), Symbole mit runder Maske (`uk_mask_*`). Schriften und Teile der Oberfläche laden beim Laufstart vor (erster Stufenaufstieg hakte sonst rund 300 ms).
- Dateien `spell_ui_v2`, `ui_kit`, `render_pipeline`, `form_choices`, `ObjectController` Step und Draw GUI, `feature_harness.gml`, [[Spielablauf & Zustände]], `ui_k75_harness.gml`, [[UI, HUD & Menüs]], [[Technische Architektur]], [[Tests & QA]], [[Roadmap & Vertical Slice]], [[Bugs & Ideen]], [[DECISIONS]], [[HANDOFF]].

### 2026-12-18 · Claude · K75 Paket 1 · Baukasten und HUD nach Konzept B
- Wahl des Nutzers: HUD nach Konzept B, alle Menüs nach C. Baukasten der Oberfläche: Formen-Shader `sh_ui_shape`, neun SDF-Schriften unter OFL, 13 Teile `spr_uk_*` aus HTML gerendert, Bausteine für Text, Karten, Chips, Tasten, Balken.
- HUD neu gebaut: Lebens- und Elementkugel, Steinplatte mit Fähigkeiten und Erfahrung, Bossleiste, Zeit, Minimap im Steinrahmen, Meldungen, Schadensmesser, Leben, Combo, Talenthinweis. Igor mit `/pf=` in allen Runnern, Aufnahme-Suite `uik75`.
- Dateien `ui_kit`, `hud`, `gameplay_polish`, `map_markers`, `map_events`, `equipment`, `dragon_ultimate`, `world_progression`, `damage_meter`, `run_lives`, `combo_charges`, `talents`, `element_drag`, `boss_combat`, `sh_ui_shape`, `spr_uk_*`, `datafiles/fonts`, `tests/tools/ui/`, Runner, `effect_exceptions.json`, `feature_harness.gml`, `ui_k75_harness.gml`, [[UI, HUD & Menüs]], [[Visuelles Leitbild & Animation]], [[Technische Architektur]], [[Assets & Pipeline]], [[Tests & QA]], [[Karten & Etagen]], [[Effekt-Bestand]], [[Roadmap & Vertical Slice]], [[Bugs & Ideen]], [[DECISIONS]], [[HANDOFF]].
