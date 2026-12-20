---
tags: [system, godot, technik]
updated: 2026-12-20
---
# Godot-Fassung

## Zweck
Seit 20.12.2026 (K81) entsteht das Spiel in Godot 4.8 neu, im Ordner `godot/` neben dem GameMaker-Projekt (Vorlage). Soll und Plan: [[Roadmap & Vertical Slice]] „K81 Alles nach Godot: Plan“ (freigegeben, sieben Pakete), Technik: [[Technische Architektur]] 8, Effekte: [[Fähigkeiten, VFX & Audio]] 3 „Wucht ohne Fülle“.
**Stand 20.12.: Paket 1 (ein ganzer Lauf).** Der ganze Versunkene Tempel (Wasserhof rundum, Saal mit vier Toren), die klassische Samurai vollständig (neun Hiebe in drei Folgen, Ladungen, Konter, Schwertkreise, Rolle, Sprung mit Sturzhieb), alle Gegnerarten und Wellen der 30 Minuten (Skelettkrieger, Späher, Wächter, Fee, Schlange, Irrlicht, Elite; Ringe, Mauern, Rudel, Schwärme, Elitegegner mit Schild und Sprung, schwere Hiebe, Geschossmuster, Gefahrenflächen), Erfahrung und Stufenaufstieg (Angebot bis Paket 2 nur der Feuerball, Rang 1 bis 9), HUD und Fenster im Aussehen von K75, Schadenszahlen, drei Leben, Lauf-Ende (Sieg bei 30:00 oder Niederlage mit dem dritten Tod), Fundstücke (Heiltrank, Bombe, Magnet). Effekte in Fassung A „Glutkern“. Nicht abgenommen.
**Nicht in Paket 1** (kommt mit den späteren Paketen): Bosse und Minibosse, Weltverlauf mit Toren, Wächtern und Laufzielen, Elementkugeln und Reaktionen, weitere Fähigkeiten, Talente, Ausrüstung, Truhe, Minikarte, Titelmenü. Ohne Bosse strömt die Horde alle 30 Minuten.

## Starten
- Spielen: `godot/Spiel starten.cmd` (oder Godot öffnen und `godot/project.godot` laden). Tasten: WASD, Pfeile oder gehaltene linke Maustaste laufen, Strg Rolle, Leertaste Sprung (im Sprung der Sturzhieb), Esc Pause, `F` eigene Effekte an und aus. In Fenstern: Maus oder Pfeile, `1` bis `3`, Eingabe.
- Werkzeug: `python tests/tools/godot/run.py import | test | shot | record | frames | sheet` (Bilder und Filme nach `%LOCALAPPDATA%\FirstGame-Tests\godot`, nie in den Projektordner). `compare.py` legt dieselben Schritte mehrerer Aufnahmen nebeneinander.
- **Aufnahmen stören nicht (Nutzer 20.12.):** `shot`, `record` und `frames` laufen in einem Fenster außerhalb des sichtbaren Bereichs, das den Fokus nicht nimmt; `--front` zeigt es stattdessen im Vollbild. Dafür legt `run.py` für die Dauer des Laufs `godot/override.cfg` an (nicht versioniert) und löscht sie danach; bleibt sie nach einem Abbruch liegen, räumen `Spiel starten.cmd` und das Spiel selbst sie weg. `test` läuft ganz ohne Fenster.
- Optionen des Spiels nach `--`: `demo` (sie spielt von selbst, jeder Lauf gleich; `wait` lässt Fenster offen), `seed=N`, `time=Sekunden`, `level=N`, `rank=N`, `at=x,y`, `speed=N`, `nodeath`, `nofx`, `mute`, `nohud`, `nonumbers`, `perf` (Bilder je Sekunde), Aufnahme-Optionen in `godot/scripts/main.gd`.

## Dateien und Funktionen
- **Spiellogik ohne Bild** (`godot/scripts/sim/`, reine Klassen, 60 Schritte je Sekunde, dieselben Welteinheiten und Zahlen wie in GameMaker, mit festem Startwert wiederholbar):
  - `sim.gd` (`Sim`): ein Lauf; `step(eingabe)`, Ereignisliste (`emit`, `take_events`), `state_hash` für den Vergleich zweier Läufe; Kurzstopp, Leben (drei, Fenster „Leben verloren“), Lauf-Ende bei 30:00. `prof` misst auf Wunsch die Teile eines Schritts.
  - `hero.gd` (`Hero`): Werte und Wachstum je Stufe, Laufen, Rolle (perfektes Ausweichen), Sprung, Rutschen, Schaden mit Schutzzeit und Obergrenze je Zeitfenster.
  - `heavy.gd` (`Heavy`): schwere Hiebe der Samurai aus `scripts/samurai_heavy`: Tabelle der neun Hiebe, Formen, Ausholen, Kurzstopp, Taumeln, Ladungen, Konter, Schwertkreise des Finales, Sturzhieb. Combo 2 ab Stufe 5, Finale ab Stufe 10, bis das Talentnetz steht.
  - `horde.gd` (`Horde`): alle Gegner als Liste von Feldern (kein Objekt je Gegner): sieben Arten, Verfolgen mit Abstandhalten über ein Zellraster, Angriff, Brennen, schwere Hiebe der Gegner, Elite (Schild, Sprung, Ruf), Feen, Schlangen und Irrlichter mit ihren Angriffen. Gegner außerhalb des Bildes rechnen jeden zweiten Schritt; auf freiem Boden entfällt der Wandtest.
  - `population.gd` (`Population`): Größe der Horde je Minute (72 bis 260, höchstens 300), stetiger Zustrom vom Bildrand, Ereignisse (Ring, Mauer, Rudel alle 90 s, Schwarm alle 150 s), Elite-Takt.
  - `nav.gd` (`Nav`): Weg der Horde um die Wände (Schrittfeld zur Heldin, in Scheiben gerechnet).
  - `shots.gd` (`Shots`): feindliche Geschosse in zehn benannten Mustern; `zones.gd` (`Zones`): runde Gefahrenflächen mit Warnzeit.
  - `fireball.gd` (`Fireball`): Katalogeintrag 101, Ränge 1 bis 9 (Schaden, Abklingzeit, Radius, Brennen; ab Rang 6 große Explosion), Zielwahl auf die dichteste Gruppe.
  - `progress.gd` (`Progress`): Erfahrungspartikel, Kosten je Stufe (gestreckte Kurve der Vorlage), Angebot und Wahl, Magnet; `pickups.gd` (`Pickups`): Heiltrank, Bombe, Magnet nach `scripts/run_pickups`.
  - `world_map.gd` (`WorldMap`): Spielfeld, Saal, Wasserhöhe, blockierende Kreise und Kästen aus dem Grundriss mit Zellindex, Tore.
  - `bot.gd` (`Bot`): spielt von selbst (Runde durch Hof und Saal, weicht schweren Hieben aus, beantwortet Fenster) für Aufnahmen, Messungen und den Test des ganzen Laufs. Sie spielt schwach und ist kein Maß für die Schwierigkeit.
- **Maße** (`godot/scripts/core/units.gd`, `U`): Umrechnung Spielkoordinaten ↔ Godot (48 Einheiten je Meter, y nach Süden), Winkel wie in GameMaker, Kamera (28°, 52°, 1083 Einheiten), Bildausschnitt.
- **Darstellung** (`godot/scripts/view/`):
  - `world_view.gd`: Umgebung (Nacht, Mond, Glühen), Figuren, Kontaktschatten, Wellen im Wasser, Auflösen Gefallener, feindliche Geschosse, Gefahrenflächen am Boden, Erfahrungspartikel und Fundstücke.
  - `stage_builder.gd`: baut die Welt aus `stage.json` (je Bauteil ein Netz, die Plätze nach Abschnitten des Bodens gebündelt, damit nur Sichtbares gezeichnet wird), Lichter an den Markern, Wasserfläche.
  - `figure_batch.gd` und `shaders/figure.gdshader`: Pixelfiguren als Tafeln parallel zum Bild, jeder Kunstpixel gleich groß (2 Bildpunkte bei 1080 Zeilen), ungefiltert; Licht fällt auf die ganze Figur; Trefferblitz (die dunklen Pixel der Figur bleiben eine Stufe dunkler, damit ihre Form lesbar bleibt), Umriss der Elite, Auflösen, Waten im Wasser.
  - `camera_rig.gd`: Kamera der GameMaker-Fassung, Wackeln wie K76 (Trauma², höchstens 10 Einheiten).
  - `sfx.gd`: spielt die übernommenen Aufnahmen (K63), 70 ms Sperre je Klang.
- **Oberfläche** (`godot/scripts/ui/`, Aussehen von K75, [[UI, HUD & Menüs]]): `ui.gd` (Farben, Schriften, Grundformen), `hud.gd` (Steinplatte mit Fähigkeit, Erfahrungslinie mit Stufe, Hiebe der Combo mit Ladungen, Lebenskugel mit Leben, Zeit, Meldungen), `overlay.gd` (Schadenszahlen, Lebensbalken getroffener Gegner und der Elite, Bogen der Rolle), `screens.gd` (Stufenaufstieg mit Karten, „Leben verloren“, Lauf-Ende mit Statistik, Pause).
- **Effekte** (`godot/scripts/fx/`): `fx_kit.gd` hält die Bausteine in festen Vorräten (Lichtblitz, leuchtender Kern, Partikelladung, Bodenmal, Klingenbahn, Ring, gebogene Luft über dem fertigen Bild); `fx.gd` legt fest, was bei welchem Ereignis erscheint. Shader in `godot/shaders/` (`fx_add`, `fx_mix`, `fx_glow`, `fx_arc`, `fx_ring`, `fx_orb`, `fx_area`, `bend`, `water`, `blob`).
  - **Eine Sprache: Fassung A „Glutkern“** (weißglühender Kern, flache Funken, Glut; Risse glühen im Stein, Wasser dampft). Gegnerische Angriffe sind in derselben Sprache gebaut, in den Farben der Gegner.
  - **Gebogene Luft nur bei großen Treffern:** der Hieb, der eine Folge schließt (Hiebe 3 und 6), das Finale (Hieb 9) und seine Schwertkreise, die große Explosion des Feuerballs ab Rang 6, die Landung eines Elite-Sprungs, ein schwerer Hieb, der die Heldin trifft (ab einem Fünftel ihres Lebens), die Bombe.
  - Weniger bei Masse: ab dem vierten gleichen Effekt in einer Drittelsekunde halbe Partikel und kein eigenes Licht (`crowd`).
- **Übernahme aus dem Bestand** (`tests/tools/godot/`): `import_assets.py` schreibt Figuren als Atlas mit Beschreibung (`godot/assets/figures/`), die Bauteile, Texturen und Plätze des ganzen Tempels (`godot/assets/world/schrein/`, `stage.json`; Torflügel stehen offen), die Klänge (`godot/assets/sfx/`), Symbole, Flächen und Schriften der Oberfläche (`godot/assets/ui/`, `godot/assets/fonts/`); `build_fx_textures.py` rechnet die weichen Partikelbilder (`godot/assets/fx/`). Die Dateien unter `godot/assets/` sind erzeugt.
- **Tests** (`godot/tests/run_tests.gd`, ohne Fenster): Maße, Karte, Laufen, Rolle und Sprung, Schaden und Leben, die neun Hiebe mit Ladungen und Konter, Feuerball, Erfahrung und Stufen, Zustrom und Ereignisse, Hiebe der Gegner, Gefahrenflächen, Geschosse, Elite, Fundstücke, Lauf-Ende, selbst spielender Lauf, Wiederholbarkeit. Mit `-- long` zusätzlich der ganze Lauf von 30 Minuten (etwa 10 Minuten Rechenzeit, nur auf Anlass). `godot/tests/demo_events.gd` listet die Ereignisse des selbst spielenden Laufs.

## Abhängigkeiten
- Zahlen und Abläufe stammen aus [[Klassen & Startwaffen]], [[Zauber & Passiva]], [[Gegner & Spawns]], [[Spielgefühl]], [[Progression & Level-up]]; Welt aus [[Welt 3D]] (`FirstGame_ArtPack/world3d/level2/`), Figuren aus [[Charaktergrafik]], Klänge aus [[Audio]], Oberfläche aus [[UI, HUD & Menüs]].

## Probleme und Offenes
- Paket 1 ist technisch geprüft, nicht abgenommen; die Liste des Offenen steht in [[Bugs & Ideen]] „K81 Godot, offen nach Paket 1“.
- Prüfer `visual-qa` (20.12., Kontaktbogen eines Kampfes und vier Standbilder): Gegnerarten, Elite, Pixelraster und Fenster in Ordnung. Nachgebessert: Eine getroffene Gruppe verschmolz zu einem weißen Fleck (Trefferblitz behält jetzt die Form der Figur). Geklärt, kein Fehler: die dunklen Streifen im Saal sind der Teppich des Bausatzes, der schwarze schräge Fleck ist der Schatten einer Säule im Licht der Feuerschale, grüne und rosa Kugeln sind beide feindliche Geschosse (Erfahrung ist golden), Gefahrenflächen sind geschlossene Scheiben mit Rand (eigenes Bild nachgereicht). Offen aus seinem Bericht: Heldin in der dichten Horde kaum zu finden, überlappende Schadenszahlen benachbarter Gegner, kleiner Balken der Elite.
- Messung der fünf Regeln (Fläche der eigenen Effekte, Dauer des Höhepunkts) und förmlicher Lasttest: NOT RUN (Paket 7). Eine einzelne Messung am 20.12. (Minute 25, bis 290 Gegner und 286 Geschosse, 1080 Zeilen, Fenster im Hintergrund): 134 bis 144 Bilder je Sekunde.
- Die Kosten je Stufe folgen der gestreckten Kurve der Vorlage samt ihrer Eigenheit (Stufe 12 kostet 139, Stufe 24 kostet 192, etwa die Hälfte ihrer Nachbarn); unverändert übernommen.
- Beim Beenden eines Aufnahmelaufs meldet Godot „ObjectDB instances leaked“. Tritt nur beim Beenden auf, Ursache nicht untersucht.
