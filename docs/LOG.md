---
tags: [log]
updated: 2026-12-25
---
# Änderungslog (neueste Einträge oben, je 2–5 Zeilen). Ältere Einträge: [[LOG_2026]]

### 25.12.2026 · Claude · Goldener Stadtwächter fertig und im Spiel
Dritte Wüstenfigur, Bewegungen per Klick bestätigt, Gold auf Wunsch dunkler; Elite-Wache der goldenen Stadt statt der Schreinwächterin, Zahlen unverändert. Angriff aus dem Standbild gedreht ([[Bild-KI]]). Offenes: [[Bugs & Ideen]].
Tests: `run.py import` PASS, Godot-Logik 2075 PASS, 0 FAIL; `vault_check.py` PASS; `visual-qa` einmal: Boden, Größe zur Heldin, Kontrast, Freistellen, Ausholen und Schlag PASS, Schulter schräg vorn und seitlich FAIL (Lücke), behoben und von Claude an den Bildern nachgeprüft; die Beinfarbe von hinten FAIL (leicht, offen); die behobene Schulter im Spiel und Laufen der übrigen Richtungen im Spiel NOT RUN; Lasttest NOT RUN.
Dateien: `tests/tools/bildki/wesen.py`, `laufen.py`, `tests/tools/godot/import_assets.py`, `godot/scripts/view/world_view.gd`, `godot/assets/figures/golden_guard.*`, `FirstGame_ArtPack/gegner_2026-12/golden_guard.*`.

### 25.12.2026 · Claude · Grafik ohne neue Figuren: Relief, Feuer und Rauch, Leuchtspuren, Luft und Spiegelung
Auftrag „alles benutzen, alles verbessern, nur kostenlos“. Alle sechs Welten haben Relief und Glanz (Teil 1). Feuer, Rauch, Staub und Explosionen der Zauber, Bosse und Fackeln sind bewegte Bildfolgen aus Blender, dazu Leuchtspuren hinter Geschossen und Klingen (Teil 2). Dünner Bodennebel mit Licht darin, Spiegelungen in Glas und Wasser, feinere Bodenbilder auf Entfernung (Teil 3; Nebel und Spiegelung nur auf „Hoch“). Verworfen: Kontaktschatten und die Spiegelung der Engine ([[DECISIONS]]).
Tests: Godot-Logik 2075 PASS, 0 FAIL; `run.py import` und `vault_check.py` PASS; `qa` ohne belegte Fehler; `visual-qa`: Heldin, Gefahren, Boden PASS, Spiegelbilder unter Feuerbällen FAIL, behoben und von Claude am Bild nachgeprüft, Bosse NOT RUN; Lasttest FAIL wie davor (Arkanistin im Wald 44 Bilder je Sekunde, alter Stand 43 bis 45; Wüste aus Glas 62 statt 65), nebenbei liefen andere Chats. Abnahme offen.
Dateien: `fx_matter.gd`, `fx_trail.gd`, `fx_bodies.gd`, `fx_shapes.gd`, `fx_abilities.gd`, `fx_kit.gd`, `fx.gd` (`godot/scripts/fx/`), `air_view.gd`, `boss_view.gd`, `stage_builder.gd`, `world_view.gd`, `world_answer.gd` (`godot/scripts/view/`), Shader, `project.godot`, `tests/tools/vfx/`, `tests/tools/world3d/relief.py`, `import_assets.py`, `build_fx_textures.py`

### 25.12.2026 · Claude · Lebendige Samurai (nur sie)
Aus ihren fertigen Bildern gerechnet, nichts neu gemalt: Beine laufen unter dem Hieb weiter, sie atmet, Haar und Umhang schwingen, sie lehnt sich in den Lauf, Licht folgt ihrer Form, sie wirft einen echten Schatten ([[Visuelles Leitbild & Animation]] 4.7). Nebenbei behoben: blaue Füße der Samurai auf trockenem Boden. Film am 25.12. vom Nutzer bestätigt („Passt so“).
Tests: `run.py import` PASS, Godot-Logik 2088 PASS, 0 FAIL, `vault_check.py` PASS; `qa` einmal (zwei kleine Fehler behoben: Pause, Laufen gegen eine Wand); `visual-qa` einmal: Bewegung, Gesicht, Atmen, Größe PASS, Naht an der Hüfte, Schatten und Helligkeit FAIL, alle drei behoben und von Claude nachgemessen (2560 Paare aus Hieb und Laufbild ohne lose Teile, Umhang im Mittel 0,99 bis 1,04 so hell wie vorher); Lasttest NOT RUN.
Dateien: `living_hero.gd` (neu), `world_view.gd`, `figure_batch.gd`, `figure_pages.gd`, `main.gd`, Shader `figure_living*`, `figure_shadow`, `figure_ghost*`, `figure.gdshaderinc`, `tests/tools/godot/build_living.py` (neu), `living_tests.gd` (neu), `godot/assets/figures/samurai_*`.

### 25.12.2026 · Claude · Spielfenster nur noch auf dem Laptop
Aufnahmen, Filme und Lasttest öffnen ihr Fenster auf dem Laptop statt kurz auf dem Samsung (Nutzer, für alle Chats; Regel in `AGENTS.md` „Starten und Testen“). Mit echten Fenstern gemessen: 0 Pixel auf dem Samsung, auch mit dem echten Spiel.
Tests: `vault_check.py` PASS; Godot-Logik NOT RUN (kein GDScript geändert). Dateien: `tests/tools/godot/screens.py` (neu), `run.py`.

### 25.12.2026 · Claude · Weltregel WR5: der Wald neu, mit Höhe und Schlucht
Baustein Höhe fürs Auge (Höhenfeld unter Figuren, Teilen und Effekten; der Kampf rechnet flach). Wald: Hügel, Schlucht mit leuchtendem Bach, Stammbrücken, hohle Stämme, Kronendach, drei Wahrzeichen, Wandel bis zum Morgen. Alle Pflanzen, Rinde, Stein und Boden neu gemalt statt grober Pixel, helleres Mondlicht. Eigene Ideen: Lichtkarpfen, begehbare hohle Stämme, Lichter aus der Schlucht.
Tests: Godot-Logik 2121 PASS, 0 FAIL; `vault_check.py` PASS; `visual-qa` und Lasttest NOT RUN (kommen am Ende des Auftrags). Abnahme offen.
Dateien: `map_relief.gd`, `map_forest.gd`, `map_gen.gd`, `world_map.gd` (`godot/scripts/sim/`), `depth_view.gd`, `stage_builder.gd`, `world_view.gd`, `world_change.gd`, `world_answer.gd` (`godot/scripts/view/`), Shader, `import_assets.py`, `build_kit.py`, `FirstGame_ArtPack/world3d/level1/`, `relief_tests.gd`

### 25.12.2026 · Claude · Krokodilbrecher fertig und im Spiel
Zweite Wüstenfigur in allen Richtungen und Bewegungen gemalt, Film per Klick bestätigt; Wächter der goldenen Stadt, Zahlen unverändert. Werkzeug um Schnitt- und Beinschalter erweitert ([[Bild-KI]]). Schwächen: [[Bugs & Ideen]].
Tests: `run.py import` PASS, Godot-Logik nach dem Zusammenführen mit WR6 2053 PASS, 0 FAIL; `vault_check.py` PASS; `visual-qa` einmal: Boden, Größe, Kontrast, Ausholen und Schlag, Lauf im Spiel PASS, Freistellen schräg von vorn FAIL (Loch zwischen Bein und Schwanz, Zeichen am Knie), behoben und von Claude am Bild nachgeprüft, schräg von vorn im Spiel NOT RUN; Lasttest NOT RUN.
Dateien: `tests/tools/bildki/wesen.py`, `laufen.py`, `tests/tools/godot/import_assets.py`, `godot/scripts/view/world_view.gd`, `godot/assets/figures/crocodile_breaker.*`, `FirstGame_ArtPack/gegner_2026-12/crocodile_breaker.*`.

### 25.12.2026 · Claude · Weltregel WR6: Wandel und Antwort in beiden Wüstenleveln
Goldene Stadt: Abendsonne, Abendrot, Mondnacht, die Stadt unten leuchtet auf; Fußspuren, Staub, wackelnde Palmen. Wüste aus Glas: Gewitter und Glut wachsen, Glas glimmt unter Schritten und leuchtet bei Einschlägen. Je drei Wahrzeichen mit Ausblick. Eigene Ideen: Lichter aus der Tiefe, Sonnenuhr und gestürzter Koloss, der Schwimmer zieht unter der Heldin durch. Keine Zahl des Kampfs geändert.
Tests: Godot-Logik 2098 PASS, 0 FAIL; `vault_check.py` PASS; `visual-qa` goldene Stadt und Wahrzeichen PASS; Fußspuren, Schwimmer und Wandel im Glas FAIL, behoben und von Claude am Bild nachgeprüft; Lasttest NOT RUN. Abnahme offen.
Dateien: `world_change.gd`, `world_answer.gd`, `storm_view.gd`, `stage_builder.gd`, `world_view.gd` (`godot/scripts/view/`), `map_gen.gd`, `map_glass.gd`, `main.gd`, Shader der beiden Welten, `godot/project.godot`, `godot/tests/change_tests.gd`

### 25.12.2026 · Claude · Horde: Späher wieder schnell
Nutzer zum Film: „überall halbes Tempo, aber nur von der Horde, also diese Skelettspäher können schneller sein, die schweren großen Skelette, mehr Leben als normaler und langsamer“; per Klick: Späher altes Tempo (etwa 150 je Sekunde), Wache bleibt (165 Leben, schon langsamer). `FOOT_PACE` je Rolle: Krieger 0,5, Späher 1,0, Wache 0,5; Fassung B entfällt. Messwerte: [[Kampf & Begegnungen]] „Halbes Tempo und Trupps“.
Tests: Godot-Logik 2035 PASS, 0 FAIL; `vault_check.py` PASS; `visual-qa` einmal: Tempo der Späher, Lauftakt der Krieger, Stapeln (gegen Standbilder des alten Stands), Zittern PASS, Lauftakt der Wache nicht messbar, Raster im Trupp teilweise FAIL; Lasttest NOT RUN.
Dateien: `godot/scripts/sim/horde.gd`, `godot/tests/run_tests.gd`, `docs/Design/Kampf & Begegnungen.md`, `docs/Systeme/Godot-Fassung.md`, `docs/DECISIONS.md`, `docs/Bugs & Ideen.md`.

### 25.12.2026 · Claude · GameMaker entfernen, Teil 5b: Regeln und Prüfer auf Godot
`AGENTS.md`, `CLAUDE.md`, `README.md`, Prüfer `qa` und `visual-qa` (Claude und Codex), `.gitignore`, `.gitattributes`, `.claude/settings.json` ohne GameMaker und Review-Center (Nutzer, Klick). Der Prüfer `qa` prüft GDScript mit derselben Grenze von etwa 150 Zeilen. `vault_check.py` PASS.

### 25.12.2026 · Claude · GameMaker entfernen, Teil 2, 4 und 5a: alles gelöscht, Notizen auf Godot
Projekt, `QA/`, `Assets/`, alte Tests und Werkzeuge (33.360 Dateien, Teil 2) und 9.460 Dateien alter Quellgrafik (1,37 GB, Teil 4) gelöscht; Doku-Prüfung `tests/tools/vault_check.py` neu für Godot. 25 Systemnotizen und 108 Backlog-Punkte entfernt, die nur GameMaker betrafen; Welt 3D, Karten & Etagen, Tests & QA, Audio, Assets & Pipeline, Technische Architektur, Qualitätsstandard, Index auf Godot umgeschrieben. Dazu die freigegebenen Reste außerhalb von Git gelöscht (alte Builds, Testbuilds, Spielstände), ohne `QA/.venv` (noch in Gebrauch). Prüfungen: `run.py import` PASS, Godot-Tests 2035 PASS, 0 FAIL, `vault_check.py` PASS.

### 25.12.2026 · Claude · GameMaker entfernen, Teil 3 (Godot): Review-Center entfernt
Titel, Pause und Startoptionen ohne Review-Center (Nutzer 24.12., per Klick). Godot-Tests 2035 PASS. Dateien: `godot/scripts/main.gd`, `title.gd`, `ui/pause_menu.gd`, `ui/screens.gd`, `ui/title_menu.gd`; gelöscht `core/review.gd`, `ui/review_center.gd`, `data/review_registry.json`, `tests/review_tests.gd`.

### 25.12.2026 · Claude · Horde: halbes Tempo und Trupps
Nutzer (24.12.): Fußvolk zu schnell („vielleicht echt wirklich nur halb so schnell“), und man findet keine Lücken. In Godot läuft das Fußvolk halb so schnell (Eliten, Wächter, Bosse wie bisher); der Zustrom kommt als Trupps von einer wandernden Front, Trupps halten Gassen, Ring, Wand und Schwarm bestehen aus Trupps. Menge je Sekunde, Leben, Schaden unverändert. Gemessen, Folgen und Fassung B: [[Kampf & Begegnungen]] „Halbes Tempo und Trupps“; offen: [[Bugs & Ideen]].
Tests: Godot-Logik 2055 PASS, 0 FAIL (zwölf neue Prüfungen `test_troops`; im Arbeitsordner lagen offene Änderungen anderer Chats); `qa.py --suites docs,static` PASS; `visual-qa` einmal: Trupps, offene Seite, Lauftakt PASS, Stapeln im Gedränge FAIL (danach nachgebessert, nur selbst nachgesehen); Lasttest NOT RUN.
Dateien: `godot/scripts/sim/horde.gd`, `population.gd`, `godot/scripts/view/world_view.gd`, `godot/tests/run_tests.gd`, `docs/Design/Kampf & Begegnungen.md`, `docs/Systeme/Godot-Fassung.md`, `docs/Begriffe.md`, `docs/DECISIONS.md`, `docs/Bugs & Ideen.md`.

### 25.12.2026 · Claude · K85 Kugeln und Hits
Nutzer (Plan per Klick freigegeben): Die Hits der Waffe lösen die bereiten aktiven Fähigkeiten aus; aktive Fähigkeiten haben zwei Sockel für Elementkugeln, passive einen, der Auto-Hit einen (zweite Kugel: Reaktion der beiden oder +25 % Schaden); Ziehmenü mit Waffe und Sockeln, Edelsteine im HUD, zweite Kugel im Pausenmenü. Nach der Bildprüfung nachgebessert: Formen warten bei Gegnern in Waffenreichweite immer auf den Hit, stärkeres Aufblitzen an der Waffe, schmaleres Ziehmenü.
Tests: Godot-Logik 2055 PASS, 0 FAIL (im Arbeitsordner lagen offene Änderungen anderer Chats), Suite `hit` 55 PASS; `qa.py --suites docs,static,effects` PASS; `visual-qa` einmal: HUD, Pausenmenü PASS, Ziehmenü, Film, Zahlenschreibweise FAIL, die ersten beiden behoben und von Claude an Einzelbildern nachgeprüft. Bots, Gamepad NOT RUN. Abnahme: Film und Menübild per Klick bestätigt (Nutzer 25.12., „Passt so“; gilt für das Gezeigte).
Dateien: `godot/scripts/sim/abilities.gd`, `form.gd`, `reactions.gd`, `elements.gd`, `sim.gd`, `heavy.gd`, `arcane.gd`, `run_save.gd`, `bot.gd`, `godot/scripts/ui/screens.gd`, `hud.gd`, `ui.gd`, `pause_menu.gd`, `godot/scripts/fx/fx.gd`, `fx_abilities.gd`, `godot/scripts/main.gd`, `godot/tests/hit_tests.gd`, `docs/Design/Progression & Builds.md`, `docs/Design/Roadmap & Vertical Slice.md`, `docs/DECISIONS.md`, `docs/Begriffe.md`, `docs/Systeme/Godot-Fassung.md`, `docs/Bugs & Ideen.md`, `docs/HANDOFF.md`

### 24.12.2026 · Claude · Levelwahl: jedes Level betretbar
Nutzer: alle Level im normalen Spiel betreten können, auch wenn sie weiter „gesperrt“ heißen. Die Levelwahl der Godot-Fassung startet jetzt auch ein gesperrtes Level; Marke und gedämpfte Karte bleiben, die Zeile im Kasten sagt, dass Betreten geht und der Fortschritt erst zählt, wenn es frei ist. Vorlage GameMaker unverändert. Nachtrag: Der Nutzer hat das Bild der Levelwahl bestätigt („Passt so“).
Tests: Godot-Logik 2039 PASS, 0 FAIL (neu: eine Prüfung in `saves_tests`); `visual-qa` Levelwahl: Text passt, lesbar, keine Überlappung PASS; `qa.py --suites docs,static` PASS. GameMaker-Suiten NOT RUN (Vorlage unverändert).
Dateien: `godot/scripts/ui/title_menu.gd`, `godot/tests/saves_tests.gd`, `docs/Design/Leitbild.md`, `docs/Systeme/Godot-Fassung.md`, `docs/DECISIONS.md`, `docs/Bugs & Ideen.md`, `docs/HANDOFF.md`

### 24.12.2026 · Claude · Weltregel WR4: Kamera mit Ausblick
Nutzer: alles bauen, was von der Weltregel noch nicht gebaut ist, ohne Rückfragen (Reihenfolge in [[Roadmap & Vertical Slice]] „Weltregel“). Schritt 1: Die Kamera tritt an einem Ausblick (bisher die Wahrzeichen der beiden Wüstenlevel) zurück und neigt sich zu ihm, nur solange wenige Gegner nah sind; beim Auftritt eines Bosses zieht sie kurz auf. Alles, was nach dem Bildrand rechnet (Horde am Rand, Tore, Beute), rechnet mit dem größeren Bild; die Schatten reichen so weit wie das Bild.
Tests: Godot-Logik 1989 PASS, 0 FAIL (neu: `vista`, 6 Prüfungen); `run.py import` PASS; `qa.py --suites docs` PASS; Filme `wr4_ausblick.mp4`, `wr4_boss.mp4` im Chat, Abnahme offen. Lasttest NOT RUN.
Dateien: `godot/scripts/view/vista.gd`, `godot/scripts/view/camera_rig.gd`, `godot/scripts/core/units.gd`, `godot/scripts/main.gd`, `godot/scripts/view/world_view.gd`, `godot/scripts/sim/map_gen.gd`, `godot/scripts/sim/map_glass.gd`, `godot/tests/vista_tests.gd`, `godot/tests/run_tests.gd`, `docs/Design/Roadmap & Vertical Slice.md`, `docs/Design/Visuelles Leitbild & Animation.md`, `docs/Systeme/Godot-Fassung.md`, `docs/Begriffe.md`, `docs/DECISIONS.md`, `docs/Bugs & Ideen.md`

### 24.12.2026 · Claude · Fertige Zauber im Stufenaufstieg (Godot)
Nutzer: Die Auswahl war auf die 15 Formen gedeckelt, an die 120 Fähigkeiten kam man kaum heran. Aus drei Wegen gewählt: Neue Karten sind fertige Fähigkeiten mit einem Hauptelement des Levels oder ohne Element, Elementkugeln schmieden nur noch um; die Karte nennt, mit welcher eigenen Fähigkeit das Element reagiert. Zahlen unverändert, Auto-Hit unberührt (der Vorschlag „Zauber am Combo-Hit“ ist verworfen). Offen: Tauschkarte ([[Bugs & Ideen]]). Nachtrag: Der Nutzer hat das Bild des Stufenaufstiegs per Klick bestätigt („Passt so“; gilt für das Gezeigte).
Dateien: `godot/scripts/sim/abilities.gd`, `godot/scripts/sim/sim.gd`, `godot/scripts/ui/screens.gd`, `godot/tests/ability_tests.gd`, `docs/Design/Progression & Builds.md`, `docs/Begriffe.md`, `docs/Systeme/Godot-Fassung.md`, `docs/DECISIONS.md`, `docs/Bugs & Ideen.md`, `docs/HANDOFF.md`.

### 24.12.2026 · Claude · Erstes eigenes Lied: Wüste aus Glas
Nutzer: Lied für die Wüste aus Glas, dunkel und elektronisch, ohne Gesang; von den ersten Fassungen gefiel A, „nimm A und arbeite Fassungen davon aus“. Gewählt per Klick: A6 (A als Grundlage neu gespielt mit Oberstimme, gestrafft, 1:51). Werkzeug: `--grundlage`, `schneiden`, Schnitt auf die Musik, Pegel in zwei Durchgängen. Im Spiel: Welt `glaswueste` spielt ihr Stück, Titel „Musik und Lizenzen“ nennt „Eigene Musik“.
Nachtrag (Nutzer): nicht gewählte Fassungen gelöscht (11 Stücke und die Doppel im Ausgabeordner der Bild-KI); das Werkzeug räumt das Doppel jetzt selbst weg. Tests: Godot-Logik 1976 PASS, 0 FAIL; `run.py import` PASS; `qa.py --suites docs` PASS; `visual-qa` Lizenzseite PASS. Nicht gehört von Claude (nur gemessen); Lasttest und GameMaker-Suiten NOT RUN.
Dateien: `tests/tools/musik/lied.py`, `godot/assets/music/glaswueste.ogg`, `Audio/Music/ki/glaswueste.json`, `godot/scripts/view/music.gd`, `godot/scripts/ui/title_menu.gd`, `godot/tests/music_tests.gd`, `docs/Systeme/Audio.md`, `docs/Systeme/Godot-Fassung.md`, `docs/Begriffe.md`, `docs/Design/` (Fähigkeiten VFX & Audio, Roadmap), `docs/DECISIONS.md`, `docs/Bugs & Ideen.md`, `docs/HANDOFF.md`.

### 24.12.2026 · Claude · Begriffsliste angelegt
Nutzer (angeklickt nach der Durchsicht von vier Repos aus einem Video; installiert wurde keines): eine Notiz mit den Wörtern des Projekts in einfachen Sätzen, dazu die alten Wörter und ihre heutigen. Nur beschreibend. Nachtrag am selben Tag (Nutzer, angeklickt): Die Liste ersetzt das Glossar in Leitbild 7 (dort ein Verweis), `AGENTS.md` bekommt die Zeile „Wörter des Nutzers“. Tests: `qa.py --suites docs` PASS.
Dateien: `docs/Begriffe.md` (neu), `docs/00_Index.md`, `docs/Design/Leitbild.md`, `AGENTS.md`, `docs/DECISIONS.md`, `docs/Bugs & Ideen.md`, `docs/HANDOFF.md`.

### 24.12.2026 · Claude · Regeln durchgesehen und bereinigt, Weltregel, Musikwerkzeug
Nutzer: alle Regeln auf Kollisionen und Bremsen für gute Grafik durchsehen, Musik mit einem kostenlosen Werkzeug. Angeklickt und eingearbeitet: kein Codex, kein Pixel-Art-Spiel mehr, Abnahme per Klick, Prüfer auf Godot umgestellt mit Kriterien für Welten; Weltregel nach der goldenen Stadt mit vier gefallenen Grenzen und eigenen Ideen (gebaut ist davon nichts, Schritte WR1 bis WR7). Musik: ACE-Step 1.5 (MIT) in der Bild-KI, `tests/tools/musik/lied.py`, Probestück von 40 s in 26 s; Suno nicht (kostenlos nur privat).
Tests: `qa.py --suites docs` PASS; Musikmodell Prüfsumme PASS, Probestück PASS (nicht gehört). Godot-Tests NOT RUN (kein Spielcode geändert).
Dateien: `AGENTS.md`, `.claude/agents/visual-qa.md`, `.codex/agents/visual-qa.toml`, `docs/Design/` (Leitbild, Visuelles Leitbild, Qualitätsstandard, Fähigkeiten VFX & Audio, Techniken & Farben, Roadmap), `docs/Systeme/Audio.md`, `Bild-KI.md`, `docs/DECISIONS.md`, `tests/tools/musik/lied.py`.

### 24.12.2026 · Claude · Schakalwache fertig und im Spiel
Erste Wüstenfigur in allen Richtungen und Bewegungen (75 Bilder): Standbilder aus dem gewählten Bild, Laufbeine gemalt und in der Farbe an den Stand angeglichen, Ausholen aus dem zerlegten Standbild (Waffe in 12 von 12 Bildern richtig, vorher 0 von 6 und 2 von 8), Hieb gemalt, Treffer und Sterben gerechnet. Nutzer nach dem ersten Film: nur „Angriff mit Ausholen“ besser, nach dem zweiten: „Passt so“. Im Spiel der Krieger der goldenen Stadt, Späher und Wächter bleiben dort Skelette. Dazu der Wunsch des Nutzers „für die Zukunft etwas mehr Studio Ghibli“ (nichts Bestehendes überarbeiten, der Wurzelwächter bleibt). Godot-Tests 1975 PASS, 0 FAIL; `run.py import` PASS; `qa.py --suites docs,static,effects` PASS; `visual-qa` einmal (Laufbeine anders als im Stand, in [[Bugs & Ideen]]). Lasttest und GameMaker-Suiten NOT RUN.
Dateien: `tests/tools/bildki/wesen.py`, `tests/tools/bildki/laufen.py`, `tests/tools/godot/import_assets.py`, `godot/scripts/view/world_view.gd`, `godot/assets/figures/jackal_guard.*`, `FirstGame_ArtPack/gegner_2026-12/jackal_guard.*`, `FirstGame_ArtPack/auswahl_2026-12/gewaehlt/glas_*.png` und `stadt_*.png`, `docs/Systeme/Bild-KI.md`, `docs/Systeme/Godot-Fassung.md`, `docs/Design/Visuelles Leitbild & Animation.md`, `docs/DECISIONS.md`, `docs/Bugs & Ideen.md`, `docs/HANDOFF.md`, `docs/_archive/LOG_2026.md`.

### 24.12.2026 · Claude · Kein Entwicklungsbranch mehr: alles auf `main`
Nutzer: „keine Entwicklungsbranch mehr“. `main` (stand seit 18.10.2025) auf den Stand von `entwicklung` vorgespult, 591 Commits, kein Merge-Commit nötig; `entwicklung` auf GitHub und im Hauptordner entfernt, dort heißt der Branch jetzt `main`; der Arbeitsbranch `wueste` ist danach ebenfalls gelöscht (Nutzer, angeklickt). Regeln in `AGENTS.md` umgestellt. Godot-Tests auf diesem Stand 1975 PASS, 0 FAIL; `run.py import` PASS; `qa.py --suites docs` PASS.
Dateien: `AGENTS.md`, `docs/HANDOFF.md`, `docs/DECISIONS.md`, `docs/Design/Roadmap & Vertical Slice.md`, `docs/_archive/LOG_2026.md`.

### 24.12.2026 · Claude · Wüstenlevel: Aussehen bestätigt
Der Nutzer hat beide Filme mit „Passt so“ bestätigt (goldene Stadt Level 6, Wüste aus Glas Level 5); die Abnahme im Spiel bleibt offen. `wueste` ist in `entwicklung` aufgegangen (Zusammenführung 7ee404e4a, Godot-Tests dort 1967 PASS, 0 FAIL). Nur Doku, `qa.py --suites docs` PASS.
Dateien: `docs/HANDOFF.md`, `docs/Bugs & Ideen.md`, `docs/Design/Roadmap & Vertical Slice.md`, `docs/Systeme/Godot-Fassung.md`.

### 24.12.2026 · Claude · Boss Der Chor neu ausgearbeitet (Godot)
Nach dem gewählten Bild Chor A und vier Antworten des Nutzers: gemaltes Gewand in zwei Ebenen, gemalte Hälse, sieben eigene Gesichter mit vier Mündern, Schlafende sichtbar und nicht treffbar, der Siebte schreit erst beim Vernichtungsangriff, Stimmen aus echten Aufnahmen. Regeln, Zeiten und Schaden gleich; Halsansätze am Gewand, Kamera näher ([[DECISIONS]]). Die Halsbögen kommen aus einer gerechneten Tabelle, damit kein Hals über sich selbst knickt. Neu: `tests/tools/bildki/chor.py`, `chor_hals.py`, `FirstGame_ArtPack/bosses/chor_2026-12/`, `godot/assets/figures/chor*`, `godot/assets/sfx/chor_*`, Shader `chor_*`, `figure_cut_edge`. Geändert: `boss_hydra.gd`, `hydra_view.gd`, `boss_def.gd`, `overlay.gd`, `fx.gd`, `figure_batch.gd`, `build_godot_sfx.py`, `import_assets.py`, `hydra_tests.gd`. Entfernt: `hydra_body/head/glow`, Shader `hydra_neck*`.
Nachtrag: Beim Ausholen (Biss, Ringwelle, Kreuzatem, Nebel) bleiben die Gesichter unter der Lebensleiste. Godot-Tests 1975 PASS, 0 FAIL nach dem Zusammenführen mit den Wüstenleveln (neu: Hälse folgen ihrem Kopf ohne Sprung); `docs`, `static`, `effects` PASS; alle Attacken, Sturmflut, Vernichtungsangriff und Tod im Bild geprüft; Prüfer `visual-qa` 4 Punkte FAIL (Halsenden, Knicke, Tauchen, Augenlicht der Hinteren), alle behoben und selbst im Bild nachgeprüft, kein zweiter Prüferlauf; Stimmen nur gemessen, nicht gehört, Aussehen und Stimmen danach vom Nutzer bestätigt („Passt so“); Lasttest und GameMaker-Suiten NOT RUN.

### 24.12.2026 · Claude · Die Wüste aus Glas als Welt in Godot (Level 5)
Nach der gewählten Tafel: Gewitternacht über schwarzem Glas mit Glut darunter, Glaswellen, Stacheln, Blitzbäume, dunkle Ruinen, Blitze mit leisem Donner, Platz für den Glutwal unter dem Glas des Kraters. Neu: `FirstGame_ArtPack/world3d/glaswueste/` (18 Materialien, 58 Bauteile, Grundriss), `godot/scripts/sim/map_glass.gd`, `godot/scripts/view/storm_view.gd`, `godot/shaders/glass_*.gdshader`, `storm_sky.gdshaderinc`, `clear_round_her.gdshaderinc`; geändert `map_gen.gd`, `stage_builder.gd`, `world_view.gd`, `atmos.gd`, `campaign.gd`, `course.gd`, `main.gd`, `gen_tests.gd`, `run.py`, `art_paths.py`, `build_kit.py`, `build_grundriss.py`, `import_assets.py`. Gegner und Bosse sind Platzhalter.
Godot-Tests 1967 PASS, 0 FAIL; `run.py import` PASS; Wege der Horde auf acht Karten geprüft; Lasttest und GameMaker-Suiten NOT RUN. Branch `wueste`.

### 24.12.2026 · Claude · Goldene Stadt: „Mehr Tiefe“, jetzt Level 6
Nutzer: mehr und größere Blicke nach unten, weniger leeres Pflaster. Rund 30 % der Karte offen (vorher etwa halb so viel), Stadt in der Tiefe aus sechs neuen Vierteln, begehbare Bodenfenster aus Glas, Mosaike, Wasserbecken, Palmen, Beete; Sand als gerechnete Körner statt Stoffbahnen, keine Glühwürmchen, hellerer Dunst und Hallenboden. Kartenbau hält Durchgänge für die Horde frei. Level 6 der Kampagne, Zahlen unverändert. Geändert: `map_gen.gd`, `stage_builder.gd`, `sand_flow.gdshader`, `world_view.gd`, `atmos.gd`, `campaign.gd`, `run.py` (`previews [Welt]`), Bausatz und Materialien der `goldstadt`, `gen_tests.gd`, `run_tests.gd`.
Godot-Tests 1955 PASS, 0 FAIL; `run.py import` PASS; `docs` PASS; `visual-qa` einmal: zwei schwere Mängel (Sandvorhänge, Sandströme) und zwei kleinere behoben, danach nur selbst geprüft; Lasttest und GameMaker-Suiten NOT RUN. Branch `wueste`.

### 24.12.2026 · Claude · Wüste: die goldene Stadt als Welt in Godot, Tafeln für beide Wüstenlevel
Zwei Wüstenlevel (Nutzer): „Die Pyramide über der goldenen Stadt“ (Welt `goldstadt`, gebaut) und „Die Wüste aus Glas“ (Tafeln; gewählt Glasskorpion, Blitzechse, Glutschürer, Der Glutwal; noch nicht gebaut). Neu: 23 Materialien, 62 Bauteile, Grundriss mit Bosshalle (`FirstGame_ArtPack/world3d/goldstadt/`), erzeugte Karte mit Klüften, Brücken, Höfen, Stadt in der Tiefe und Pyramidenspitze (`map_gen.gd`), Löcher im Boden, laufender Sand, Abendlicht (`stage_builder.gd`, `world_view.gd`, `ground.gdshader`, `sand_flow.gdshader`), `world=goldstadt` und `walk=` (`campaign.gd`, `main.gd`), Texte und Luft (`course.gd`, `atmos.gd`); Werkzeuge `build_grundriss.py`, `build_kit.py`, `import_assets.py`, `art_paths.py`, `bildki/wueste.py`. Keine Balancing-Zahl geändert.
Godot-Tests 1943 PASS, 0 FAIL; `run.py import` PASS; `docs` PASS; `visual-qa` einmal, drei Mängel behoben, Rest in [[Bugs & Ideen]]; Lasttest und GameMaker-Suiten NOT RUN. Branch `wueste`, noch nicht in `entwicklung` (siehe [[HANDOFF]]).

### 24.12.2026 · Claude · Laubpavian C und Schlange C im neuen Figurenstandard (Godot)
Laubpavian: 200 Bilder über die alten Haltungen neu gemalt (grau gemachte Haltungen, eigener Text je Blickrichtung und für liegende Bilder). Schlange: neues Werkzeug `wesen.py` für Figuren ohne alte Bilder, fünf Richtungen aus dem gewählten Bild, 115 Bilder; Stehen, Kriechen, Rückansichten und Sterben gerechnet. Keine Spielwerte geändert. Geändert: `tests/tools/bildki/helden.py`, `wesen.py` (neu), `male.py` (Sperre nennt ihren Prozess), `art_paths.py` (`ENEMIES_PAINTED`, `FIGURE_CHOICES`), `import_assets.py`, `FirstGame_ArtPack/gegner_2026-12/`, `godot/assets/figures/baboon.*`, `forest_snake.*`.
Godot-Tests 1943 PASS, 0 FAIL; `docs`, `static`, `effects` PASS; `visual-qa`: Freistellung und Stand PASS, Maske des Pavians uneinheitlich und Schlange im Wald schwer zu sehen als offen eingetragen ([[Bugs & Ideen]]); Lasttest und GameMaker-Suiten NOT RUN.

### 24.12.2026 · Claude · Samurai, Arkanistin und Fuchs im neuen Figurenstandard (Godot)
Alle 1720 Bilder mit der lokalen Bild-KI neu gemalt (gewählt jeweils A), vier Bilder je Blatt über die alten Haltungen; Bildzahlen, Größen und Zeiten wie vorher, keine Spielwerte geändert. Fuchs: helle Schwanzspitze auf jedem Bild, von hinten kein wechselnder Kragen mehr. Geändert: `godot/assets/figures/` (`samurai_1`, `samurai_2` statt `samurai`, `arcanist_*`, `fox_*`), `world_view.gd`, `ui.gd`, `import_assets.py`, `tests/tools/bildki/helden.py` (neu), `FirstGame_ArtPack/helden_2026-12/`.
Godot-Tests 1943 PASS, 0 FAIL; `docs`, `static`, `effects` PASS; `visual-qa` ohne FAIL (zwei Rückfragen zur Haarfarbe geprüft: Blinken nach einem Treffer); Lasttest und GameMaker-Suiten NOT RUN.

### 24.12.2026 · Claude · Drache schaut beim Geteilten Atem nach vorn (Godot)
Von mehreren Feuerkegeln zugleich folgt sein Kopf dem, zu dem er schaut, statt dem ersten in der Liste (Bildfehler vom 23.12., aufgefallen beim Film aller Attacken; Schaden und Zeiten unverändert). Geändert: `boss_dragon.gd` (`breath`), `dragon_tests.gd`.
Film aller 17 Attacken, jede zweimal: `%LOCALAPPDATA%\FirstGame-Tests\godot\abnahme_drache_attacken.mp4` (Zusatzangriffe und Skelette dafür ausgeblendet). Godot-Logik 1943 PASS, 0 FAIL; `docs`, `static`, `effects` PASS; GameMaker-Suiten und Lasttest NOT RUN.

### 24.12.2026 · Claude · Auswahltafeln, erste Wahl des Nutzers, neue Richtung für die Levelorte
Tafeln für alle offenen Figuren, neue Gegner und Level 5 bis 9 gemalt (Commit aab69252d); der Nutzer hat gewählt ([[Visuelles Leitbild & Animation]] 4.7), die Originale liegen in `auswahl_2026-12/gewaehlt/`. Danach hat er die Orte der Level 5 bis 9 verworfen: erst spektakuläre Orte, dann die Geschichte ([[Roadmap & Vertical Slice]] „Levelorte“). Sechs Ideen für ein Wüstenlevel gemalt (`ort_wueste_A` bis `F.jpg`), die Wahl fehlt. Geändert: `tests/tools/bildki/vorschlaege.py` (`orte`, `ortstafeln`, zweite Runde), Designdokumente.
`docs`, `static`, `effects` PASS; Spiel unverändert, Godot-Tests dafür NOT RUN.

### 23.12.2026 · Claude · Drache Aschenflügel neu gemalt, acht Richtungen (Godot)
Entwurf B (grün mit Aschenflügeln, Nutzer „B, leg los“): fünf Ansichten mal acht Haltungen mit der [[Bild-KI]] gemalt, 14 Punkte je Bild; Bewegung, Glut und Feuerstart am Maul entstehen im Spiel. Schaden, Zeiten und Größen unverändert. Geändert: `dragon_figure.gd`, `figure_morph*` (neu), `boss_view.gd`, `boss_dragon.gd`, `bosses.gd`, `main.gd` (`boss_from`, `boss_dist`), `dragon_tests.gd`, `tests/tools/bildki/drache.py` (neu), `FirstGame_ArtPack/bosses/drache_2026-12/`.
Godot-Tests 1942 PASS, 0 FAIL; `docs`, `static`, `effects` PASS; `visual-qa` mit zwei FAIL (Kopf folgte dem Strahl nicht, Doppelbild beim Tod), beide behoben und selbst an neuen Aufnahmen geprüft; Lasttest und GameMaker-Suiten NOT RUN. Aussehen am 24.12. vom Nutzer nach dem Video bestätigt.

### 23.12.2026 · Claude · Skelette laufen mit acht Bildern je Richtung (Godot)
Krieger, Späher und Wache haben acht statt zwei Laufbilder in allen acht Richtungen: ein ruhiger Oberkörper je Richtung, die Beine je Schritt gemalt, alle Füße auf einer Linie. Vorschläge für Samurai, Arkanistin und Fuchs gemalt; der Nutzer hat jeweils A gewählt. Geändert: `godot/assets/figures/skeleton_*`, `tests/tools/bildki/` (neu `laufen.py`; `male.py` wartet auf eine kühle Grafikkarte), `FirstGame_ArtPack/skelette_2026-12/`, `helden_2026-12/`.
Godot-Tests 1933 PASS, 0 FAIL; `docs` PASS; `visual-qa` ohne FAIL; GameMaker-Suiten und Lasttest NOT RUN.

### 23.12.2026 · Claude · Kein Bildschirmwackeln durch eigene Angriffe (Godot)
Alle Wackelstöße der Waffe, Fähigkeiten, Reaktionen, Entladungen und erlegter Eliten entfernt. Geändert: `fx.gd`, `fx_abilities.gd`, `fx_bodies.gd`, `camera_rig.gd`, `rules_tests.gd`.
Godot-Tests 1933 PASS, 0 FAIL; Gewitterzelle vorher 134 Stöße in 30 s, jetzt 0. GameMaker-Suiten NOT RUN.

### 23.12.2026 · Claude · Heldin sichtbar, Boss-Optik, Notizen aufgeräumt (Godot)
Die Heldin steht vor ihren eigenen Effekten und wird vom Licht weniger gefärbt; ihr Schattenriss hat keine Sprenkel mehr. Glassplitter mittig, Totenlied karminrot, Goldbahn hinter ihren Beinen, scharfer Rand der Feuerringe, Brett des Drachen orange, Brut mit Rand und Bernsteinaugen, Kesselwand als durchgehende Linie. [[Bugs & Ideen]] von Erledigtem befreit. Geändert: `godot/shaders/` (neu `hero_front.gdshaderinc`, `fx_puff.gdshader`), `scripts/fx/`, `scripts/view/boss_view.gd`, `world_view.gd`, `figure_pages.gd`, `project.godot`.
Godot-Tests 1932 PASS, 0 FAIL; `visual-qa` ohne FAIL; Lasttest FAIL (vorher auch, Rechner belegt); GameMaker-Suiten NOT RUN.

### 23.12.2026 · Claude · Die drei Skelette neu gemalt im Spiel (Godot)
Krieger, Späher und Wache in acht Richtungen und allen Bewegungen nach dem neuen Figurenstandard mit der lokalen Bild-KI über die alten Haltungen gemalt und eingebaut. Geändert: `godot/assets/figures/skeleton_*`, `tests/tools/bildki/` (zweiter Durchgang für einzelne Fehler, Klingen beim Freistellen), `tests/tools/godot/import_assets.py` (`painted_frames`), `FirstGame_ArtPack/skelette_2026-12/` (Atlanten, alte Haltungen).
Godot-Tests 1932 PASS, 0 FAIL; GameMaker-Suiten NOT RUN.
