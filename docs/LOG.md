---
tags: [log]
updated: 2026-12-25
---
# Änderungslog (neueste Einträge oben, je 2–5 Zeilen). Ältere Einträge: [[LOG_2026]]

### 25.12.2026 · Claude · Tempelskorpion fertig und im Spiel
Späher der goldenen Stadt statt des Skelettspähers, Filme per Klick bestätigt („Passt so“), Zahlen unverändert. Neuer Weg für Tiere mit vielen Beinen: Skizze je Richtung, Bild-KI malt darauf weiter, Glieder per Skript bewegt ([[Bild-KI]]).
Tests: `run.py import` PASS, Godot-Logik 2236 PASS, 0 FAIL; `vault_check.py` PASS; `visual-qa` einmal: Kontrast, lose Krümel PASS; Stand und Größe, Laufen UNKLAR; Ausholen und Reichweite des Stichs, spitze Lappen am Schwanzansatz FAIL (offen, weil der Nutzer genau diese Fassung bestätigt hat); Lasttest NOT RUN.
Dateien: `tests/tools/bildki/` (`kriecher.py`, `glieder.py`, `male.py`, `wesen.py`), `tests/tools/godot/import_assets.py`, `godot/scripts/view/world_view.gd`, `godot/assets/figures/temple_scorpion.*`, `FirstGame_ArtPack/gegner_2026-12/temple_scorpion.*`.

### 25.12.2026 · Claude · Die Samurai läuft ruhig
Nutzer: „Ich hasse es, dass die Samurai so dumm springt … Das muss irgendwie ruhiger sein“, Vergleich mit Path of Exile. Ursache: Der Kopf sprang zwischen zwei der acht Laufbilder um bis zu 26 Bildpunkte (jetzt höchstens 1), und sie stand fast immer auf demselben Bein. Jetzt bleibt der Oberkörper je Richtung ein vorhandenes Bild und gleitet, die Beine sind ein gerechneter Schritt in 24 Stufen, Haar und Umhang wehen leise, das Neigen ist halb so stark, beim Anhalten gleiten Kopf und Brust an ihren Platz ([[Visuelles Leitbild & Animation]] 4.7, [[Godot-Fassung]] `living_hero.gd`). Tempo und Steuerung unverändert.
Tests: Godot-Logik 2242 PASS, 0 FAIL (in fünf Teilen gleichzeitig, der Skriptfehler-Punkt zählt je Teil), `vault_check.py` PASS; `visual-qa` fand Mängel an Mantelsaum, Umhangkante und Anhalten, behoben und von Claude an Einzelbildern nachgeprüft; `qa` nicht nötig (unter 150 Zeilen GDScript, keine Kerndatei); Lasttest NOT RUN. Filme `lauf_vergleich.mp4`, `lauf_hieb.mp4`, vom Nutzer per Klick bestätigt („Passt so“).
Dateien: neu `tests/tools/godot/samurai_run.py`; geändert `build_living.py`, `living_hero.gd`, `world_view.gd`, `figure_living.gdshaderinc`, `living_tests.gd`, Beinbilder der Samurai, Doku.

### 25.12.2026 · Claude · Probe: Die zweite Kugel färbt den Ladungshieb
Nutzer (Klick): „Ladungshieb färben“. Die Hiebe werfen weiter den Zauber, der Ladungshieb wirft ihn abwechselnd mit seiner Fassung im Element der zweiten Kugel (Feuerball, Eisblume, Feuerball), im Finale fliegt die zweite Fassung. Nur im Testraum; dort sind die Elementarbehältnisse jetzt immer gefüllt ([[Progression & Builds]] „Probe: ein Zauber je Hieb“).
Tests: Godot-Logik 2236 PASS, 0 FAIL (davon 16 neu); `vault_check.py` PASS; `qa`: zwei Fehler behoben; `visual-qa`: zwei Elemente in Rundum und Finale PASS, im Fächer UNKLAR; Gegner im Finale FAIL (Schwertkreise, wie im Spiel), offene Punkte in [[Bugs & Ideen]]; Lasttest NOT RUN.
Dateien: `packs.gd`, `abilities.gd`, `reactions.gd`, `forms/form.gd` (`godot/scripts/sim/`), `packs_strip.gd`, `hud.gd`, `screens.gd`, `pause_menu.gd`, `test_menu.gd` (`godot/scripts/ui/`), `damage_meter.gd`, `fx_abilities.gd`, `fx_bodies.gd`, `packs_tests.gd`, Doku.

### 25.12.2026 · Claude · Weltregel fertig: Welten abgenommen, Lied der goldenen Stadt
Filme aller Welten vom Nutzer per Klick abgenommen. Lied „Finding the Balance“ (Kevin MacLeod, CC BY 4.0) gewählt; neue Musik nur noch frei und von Menschen. Unter Dächern bleibt der Boden jetzt fest, Boote liegen im Wasser, keine alten Platten mehr im Sand.
Tests: Godot-Logik 2268 PASS, 0 FAIL; `run.py import`, `vault_check.py`, `build_music.py check` PASS; Lasttest der neuen Welten BLOCKED (andere Spiele liefen).
Dateien: `music.gd`, `title_menu.gd`, `music_tests.gd`, `build_music.py`, `goldstadt.ogg`, `clear_round_her.gdshaderinc`, `fade_part.gdshader`, `world_view.gd`, `map_isles.gd`, `map_gen.gd`

### 25.12.2026 · Claude · Probe: Leiste einfach, zweite Kugel gemessen
Nutzer zum Film: „sieht schon mal ganz gut aus“, die Leiste aber „doppelt gemoppelt“, eine zweite Kugel tue „gefühlt gar nix“. Die drei Zauber stehen nur noch auf ihren Plätzen, ein Zeichen zeigt die Form des Pakets. Zweite Kugel: im Versuch 28 bis 38 % weniger Schaden bei drei Elementen; Vorschlag und Frage beim Nutzer ([[Progression & Builds]] „Probe: ein Zauber je Hieb“).
Tests: Godot-Logik 2220 PASS, 0 FAIL (in vier Teilen gleichzeitig); `vault_check.py` PASS; Leiste im Film selbst angesehen; `qa`, `visual-qa` für diesen Nachtrag und Lasttest NOT RUN.
Dateien: `packs_strip.gd`, `hud.gd` (`godot/scripts/ui/`), Doku.

### 25.12.2026 · Claude · Probe im Testraum: ein Zauber je Hieb
Nutzer: „Probe bauen“. Jeder Hieb der Samurai wirft genau einen Zauber, der Hieb ist der Takt (keine eigenen Abklingzeiten), drei Treffer laden einen vierten Hieb mit Muster (Fächer, Echo, Rundum), das dritte Paket endet mit allen drei Zaubern auf einmal. Nur im Testraum (Zeile „Hiebe“ oder Taste H), das Spiel ist unverändert ([[Progression & Builds]] „Probe: ein Zauber je Hieb“, [[Godot-Fassung]]).
Tests: Godot-Logik 2220 PASS, 0 FAIL (davon 37 neu für die Probe); `vault_check.py` PASS; `qa` einmal (zwei Fehler behoben: ausgetauschter Zauber flog noch, Nachhall fehlte bei Zaubern rund um sie); `visual-qa` einmal: Leiste und Geschosse PASS, Licht an der Klinge und Lage der Leiste FAIL, beide behoben und von Claude am neuen Film nachgesehen, Rundum und Finale unklar, im neuen Film mit Zaubern ohne Verzögerung klar; Lasttest NOT RUN.
Dateien: neu `packs.gd`, `packs_strip.gd`, `packs_tests.gd`; geändert `heavy.gd`, `abilities.gd`, `horde.gd`, `forms/form*.gd`, `test_room.gd` (`godot/scripts/sim/`), `test_menu.gd`, `test_room_ui.gd`, `hud.gd` (`godot/scripts/ui/`), `fx_abilities.gd`, Tests, Doku.

### 25.12.2026 · Claude · Kamera nie auf den Boss
Nutzer: Die Kamera beim Boss ist „komplett schrecklich“, man sieht nicht, was von der anderen Seite kommt, „das muss wieder weg“. Entfernt: Zurückfahren beim Bossauftritt, Nachrücken zum Boss (bis 135 Einheiten), feste Kamera beim Chor. Sie bleibt auf der Heldin (`Vista.target`); Köpfe großer Bosse ragen dadurch oben aus dem Bild. Ausblicke an Wahrzeichen ohne Kampf bleiben. Nachtrag: beides vom Nutzer per Klick bestätigt („Passt so“).
Tests: Godot-Logik 2183 PASS, 1 FAIL (Tempo des Bot-Laufs, 114 s bei stark belastetem Rechner; allein wiederholt 7 PASS, 0 FAIL in unter 11 s); `vault_check.py` PASS; `visual-qa`: Heldin mittig, Abstand gleich, Warnungen ringsum PASS; ob unten am HUD etwas neu verdeckt ist, UNKLAR (keine Vorher-Aufnahme); Lasttest NOT RUN. Filme `kamera_chor.mp4`, `kamera_drache.mp4`, abgenommen.
Dateien: `vista.gd`, `camera_rig.gd`, `boss_view.gd`, `hydra_view.gd` (`godot/scripts/view/`), `godot/scripts/main.gd`, `godot/scripts/core/units.gd`, `godot/tests/vista_tests.gd`, Doku.

### 25.12.2026 · Claude · Glutschürer fertig und im Spiel
Erste Figur der Wüste aus Glas, Filme per Klick bestätigt („Passt so“); Wächter der Horde statt des Skelettwächters, Zahlen unverändert. Neue Aufnahme-Option `pack_kind=0|1|2` (Gruppe aus einer Gegnerart). Offenes: [[Bugs & Ideen]].
Tests: `run.py import` PASS, Godot-Logik 2184 PASS, 0 FAIL; `vault_check.py` PASS; `visual-qa` einmal: Boden, Größe, Kontrast, Freistellen, Ausholen und Wurf PASS, Farbsprung an den Beinen zwischen Stehen und Laufen FAIL; die graue Haut ist danach an das Standbild angeglichen und von Claude an den Bildern nachgeprüft, der Unterschied Beinlinge gegen Wickel bleibt offen; Lasttest NOT RUN.
Dateien: `tests/tools/bildki/wesen.py`, `tests/tools/godot/import_assets.py`, `godot/scripts/view/world_view.gd`, `godot/scripts/main.gd`, `godot/assets/figures/ember_stoker.*`, `FirstGame_ArtPack/gegner_2026-12/ember_stoker.*`.

### 25.12.2026 · Claude · Wald ohne Äste und Hügel, alle Zauber im Pool
Nutzer: Äste oben im Wald „nerven brutal“, Höhen nur am Übergang ins nächste Quadrat, alle Zauber in den Pool. Kronendach samt drei Modellen entfernt, Riesenbaum auf normale Höhe gebracht; neun ebene Quadrate auf zwei Höhen mit Böschung und Rampe statt Hügeln; der Stufenaufstieg zieht aus allen 128 Fähigkeiten statt nur aus den Hauptelementen ([[DECISIONS]]). Film vom Wald per Klick abgenommen (Nutzer 25.12., „Passt so“): Wurzelbögen und hohle Stämme bleiben.
Tests: Godot-Logik 2113 PASS, 0 FAIL, mit den drei neuen Welten zusammengeführt 2184 PASS, 0 FAIL (neu: alle 128 im Pool, ebene Quadrate, nichts ragt bis an die Kamera); `run.py import` und `vault_check.py` PASS; `qa` einmal (eine Schwelle neben dem Bossfeld, behoben); `visual-qa` einmal: Äste, Durchgang, Karten PASS, Stufe nicht erkennbar (danach erhöht), Fleck auf der Heldin hinter ausgedünnten Stämmen FAIL (älter, offen in [[Bugs & Ideen]]); Lasttest und Bot-Messung NOT RUN.
Dateien: `map_forest.gd`, `map_gen.gd`, `map_relief.gd`, `abilities.gd`, `sim.gd` (`godot/scripts/sim/`), `ability_tests.gd`, `relief_tests.gd`, `godot/assets/world/wald/`, `FirstGame_ArtPack/world3d/level1/` (`kronendach_a` bis `c`, `build_tiefe_wald.py`), Doku.

### 25.12.2026 · Claude · Weltregel WR5: Versunkener Tempel und Burg Nebelgrat neu
Versunkener Tempel: acht Inseln um eine Lagune, Dämme, klares Wasser über der ertrunkenen Stadt, Nachmittag bis Mondnacht. Burg: Höfe in drei Stufen über einem Wolkenmeer, überdachte Brücken, offener Rand, Morgen bis Nordlicht. Je drei Wahrzeichen und drei eigene Ideen ([[Godot-Fassung]] „Höhe und Tiefe der Welten“). Der Bild-Import packt nur noch geänderte Bilder und bricht nicht mehr nach 15 Minuten ab.
Tests: Godot-Logik 2206 PASS, 0 FAIL (mit Samurai, Stadtwächter und Grafik 1 bis 3 zusammengeführt); `run.py import` PASS; `vault_check.py` PASS; `visual-qa` und Lasttest siehe [[HANDOFF]]. Filme per Klick abgenommen (Nutzer 25.12.).
Dateien: `map_isles.gd`, `map_ridge.gd`, `map_gen.gd`, `map_relief.gd`, `world_map.gd` (`godot/scripts/sim/`), `lantern_view.gd`, `cloud_view.gd`, `depth_view.gd`, `stage_builder.gd`, `world_view.gd`, `world_change.gd`, `world_answer.gd` (`godot/scripts/view/`), `sea_water.gdshader`, `lantern_drift.gdshader`, `cloud_sea.gdshader`, `import_assets.py`, `run.py`, `FirstGame_ArtPack/world3d/level2/`, `nebelgrat/`, `relief_tests.gd`

### 25.12.2026 · Claude · Weltregel WR5: der Tempel neu, drei Terrassen über einer Zisterne
Drei Terrassen mit Treppen hinauf zum Boss, Stützmauern mit Fries und Vogelspeiern, Mauern und Tore unter türkisen Ziegeln, Wandelgänge, Zisterne unter Bodengittern und Einbrüchen, drei Wahrzeichen. Warmer Morgen statt Nacht; ein Regenschauer zieht durch den Run. Materialien der alten Teile vom Grafik-Chat (Grafik 1).
Tests: Godot-Logik zusammen mit den beiden nächsten Welten (Eintrag darüber); `vault_check.py` PASS; `visual-qa` und Lasttest siehe [[HANDOFF]]. Filme per Klick abgenommen (Nutzer 25.12.).
Dateien: `map_temple.gd`, `map_gen.gd`, `map_relief.gd` (`godot/scripts/sim/`), `rain_view.gd`, `depth_view.gd`, `stage_builder.gd`, `world_view.gd`, `world_change.gd`, `world_answer.gd` (`godot/scripts/view/`), `temple_water.gdshader`, `rain.gdshader`, `FirstGame_ArtPack/world3d/tempel/`, `relief_tests.gd`

### 25.12.2026 · Claude · Horde: am Anfang halb so viele Gegner
Nutzer: zu viele Monster, vor allem am Anfang; per Klick: Start 36 statt 72, bis Minute 30 auf 260. Nur die Grundmenge (`COUNTS`) geändert, Zahlen und Messung in [[Kampf & Begegnungen]] „Halbes Tempo und Trupps“.
Tests: Godot-Logik 2088 PASS, 0 FAIL (saubere Kopie des letzten Commits mit dieser Änderung, weil ein anderer Chat offene Änderungen am Wald im Ordner hatte); `vault_check.py` PASS; Lasttest und `visual-qa` NOT RUN (nur die Menge geändert).
Dateien: `godot/scripts/sim/population.gd`, `godot/tests/run_tests.gd`, `docs/Design/Kampf & Begegnungen.md`, `docs/Systeme/Godot-Fassung.md`, `docs/DECISIONS.md`, `docs/Bugs & Ideen.md`, `docs/HANDOFF.md`.

### 25.12.2026 · Claude · Goldener Stadtwächter fertig und im Spiel
Dritte Wüstenfigur, Bewegungen per Klick bestätigt, Gold auf Wunsch dunkler; Elite-Wache der goldenen Stadt statt der Schreinwächterin, Zahlen unverändert. Angriff aus dem Standbild gedreht ([[Bild-KI]]). Offenes: [[Bugs & Ideen]].
Tests: `run.py import` PASS, Godot-Logik 2075 PASS, 0 FAIL; `vault_check.py` PASS; `visual-qa` einmal: Boden, Größe zur Heldin, Kontrast, Freistellen, Ausholen und Schlag PASS, Schulter schräg vorn und seitlich FAIL (Lücke), behoben und von Claude an den Bildern nachgeprüft; die Beinfarbe von hinten FAIL (leicht, offen); die behobene Schulter im Spiel und Laufen der übrigen Richtungen im Spiel NOT RUN; Lasttest NOT RUN.
Dateien: `tests/tools/bildki/wesen.py`, `laufen.py`, `tests/tools/godot/import_assets.py`, `godot/scripts/view/world_view.gd`, `godot/assets/figures/golden_guard.*`, `FirstGame_ArtPack/gegner_2026-12/golden_guard.*`.

### 25.12.2026 · Claude · Grafik ohne neue Figuren: Relief, Feuer und Rauch, Leuchtspuren, Luft und Spiegelung
Auftrag „alles benutzen, alles verbessern, nur kostenlos“. Alle sechs Welten haben Relief und Glanz (Teil 1). Feuer, Rauch, Staub und Explosionen der Zauber, Bosse und Fackeln sind bewegte Bildfolgen aus Blender, dazu Leuchtspuren hinter Geschossen und Klingen (Teil 2). Dünner Bodennebel mit Licht darin, Spiegelungen in Glas und Wasser, feinere Bodenbilder auf Entfernung (Teil 3; Nebel und Spiegelung nur auf „Hoch“). Verworfen: Kontaktschatten und die Spiegelung der Engine ([[DECISIONS]]).
Tests: Godot-Logik 2075 PASS, 0 FAIL; `run.py import` und `vault_check.py` PASS; `qa` ohne belegte Fehler; `visual-qa`: Heldin, Gefahren, Boden PASS, Spiegelbilder unter Feuerbällen FAIL, behoben und von Claude am Bild nachgeprüft, Bosse NOT RUN; Lasttest FAIL wie davor (Arkanistin im Wald 44 Bilder je Sekunde, alter Stand 43 bis 45; Wüste aus Glas 62 statt 65), nebenbei liefen andere Chats. Film per Klick abgenommen, Hochladen trotz Lasttest erlaubt (Nutzer 25.12.).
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
