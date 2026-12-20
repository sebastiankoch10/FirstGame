---
tags: [system, godot, technik]
updated: 2026-12-20
---
# Godot-Fassung

## Zweck
Seit 20.12.2026 (K81) entsteht das Spiel in Godot 4.8 neu, im Ordner `godot/` neben dem GameMaker-Projekt (Vorlage). Soll und Plan: [[Roadmap & Vertical Slice]] „K81 Alles nach Godot: Plan“ (freigegeben, sieben Pakete), Technik: [[Technische Architektur]] 8, Effekte: [[Fähigkeiten, VFX & Audio]] 3 „Wucht ohne Fülle“.
**Stand 20.12.: Paket 0 (Bühne und Muster).** Ein Stück des Versunkenen Tempels (Südtor: Wasserhof, Tor mit zwei Feuerschalen, Teil des trockenen Saals), die klassische Samurai mit Laufen, Rolle und Combo 1 (Schnitt, Stich, Fächer), 30 Skelettkrieger, der Feuerball auf Rang 1, drei Fassungen der Effekte zur Wahl. Nicht abgenommen.

## Starten
- Spielen: `godot/Spiel starten.cmd` (oder Godot öffnen und `godot/project.godot` laden). Tasten: WASD oder gehaltene linke Maustaste laufen, Strg Rolle, `1` `2` `3` Fassung der Effekte, `4` 30 oder 150 Gegner, `F` eigene Effekte an und aus, Esc Ende.
- Werkzeug: `python tests/tools/godot/run.py import | test | shot | record | frames | sheet` (Bilder und Filme nach `%LOCALAPPDATA%\FirstGame-Tests\godot`, nie in den Projektordner). `compare.py` legt dieselben Schritte der drei Fassungen nebeneinander.
- Optionen des Spiels nach `--`: `fassung=A|B|C`, `demo` (sie spielt von selbst, jeder Lauf gleich), `nofx`, `seed=N`, `enemies=N`, `at=x,y`, `mute`, `nohud`, Aufnahme-Optionen in `godot/scripts/main.gd`.

## Dateien und Funktionen
- **Spiellogik ohne Bild** (`godot/scripts/sim/`, reine Klassen, 60 Schritte je Sekunde, dieselben Welteinheiten und Zahlen wie in GameMaker, mit festem Startwert wiederholbar):
  - `sim.gd` (`Sim`): ein Lauf; `step(eingabe)`, Ereignisliste (`emit`, `take_events`), `state_hash` für den Vergleich zweier Läufe.
  - `hero.gd` (`Hero`): Laufen 3,4 Einheiten je Schritt, Rolle (0,16 s, 510 Einheiten je Sekunde, Abklingzeit 1,1 s), Treffer mit Schutzzeit.
  - `heavy.gd` (`Heavy`): schwere Hiebe der Samurai aus `scripts/samurai_heavy` (Tabelle, Form, Ausholen, Sichel- und Stichtest, Kurzstopp, Taumeln). Paket 0: Combo 1.
  - `horde.gd` (`Horde`): alle Gegner als Liste von Feldern (kein Objekt je Gegner), Verfolgen mit Abstandhalten über ein Zellraster, Angriff, Brennen, Nachschub außerhalb des Bildes.
  - `fireball.gd` (`Fireball`): Katalogeintrag 101 auf Rang 1 (Schaden 129, 90 Schritte Abklingzeit, 11 Einheiten je Schritt, Radius 72, durchschlägt, explodiert am Ende der Reihe oder am Hindernis), Zielwahl auf die dichteste Gruppe.
  - `world_map.gd` (`WorldMap`): Spielfeld, Saal, Wasserhöhe, blockierende Kreise und Kästen aus dem Grundriss, Tor als Wegpunkt.
  - `demo.gd` (`Demo`): feste Runde durch Hof und Saal für Aufnahmen und Messungen.
- **Maße** (`godot/scripts/core/units.gd`, `U`): Umrechnung Spielkoordinaten ↔ Godot (48 Einheiten je Meter, y nach Süden), Winkel wie in GameMaker, Kamera (28°, 52°, 1083 Einheiten).
- **Darstellung** (`godot/scripts/view/`):
  - `world_view.gd`: Umgebung (Nacht, Mond, Glühen), Figuren, Kontaktschatten, Wellen im Wasser, Auflösen Gefallener.
  - `stage_builder.gd`: baut die Welt aus `stage.json` (je Bauteil ein Netz, alle Plätze in einem Zug), Lichter an den Markern, Wasserfläche.
  - `figure_batch.gd` und `shaders/figure.gdshader`: Pixelfiguren als Tafeln parallel zum Bild, jeder Kunstpixel gleich groß (2 Bildpunkte bei 1080 Zeilen), ungefiltert; Licht fällt auf die ganze Figur; Trefferblitz, Auflösen, Waten im Wasser.
  - `camera_rig.gd`: Kamera der GameMaker-Fassung, Wackeln wie K76 (Trauma², höchstens 10 Einheiten).
  - `sfx.gd`: spielt die übernommenen Aufnahmen (K63), 70 ms Sperre je Klang.
- **Effekte** (`godot/scripts/fx/`): `fx_kit.gd` hält die Bausteine in festen Vorräten (Lichtblitz, leuchtender Kern, Partikelladung, Bodenmal, Klingenbahn, gebogene Luft über dem fertigen Bild); `fx.gd` legt fest, was bei welchem Ereignis in welcher Fassung erscheint. Shader in `godot/shaders/` (`fx_add`, `fx_mix`, `fx_glow`, `fx_arc`, `bend`, `water`, `blob`).
  - **Drei Fassungen:** A „Glutkern“ (weißglühender Kern, flache Funken, Glut; Risse glühen im Stein, Wasser dampft), B „Druckwelle“ (die Luft biegt sich, Staub und Splitter fliegen flach, Wasser spritzt), C „Feuerblüte“ (kurze Flamme, die zu Glut zusammenfällt).
  - Weniger bei Masse: ab dem vierten gleichen Effekt in einer Drittelsekunde halbe Partikel und kein eigenes Licht (`crowd`).
- **Übernahme aus dem Bestand** (`tests/tools/godot/`): `import_assets.py` schreibt Figuren als Atlas mit Beschreibung (`godot/assets/figures/`), die Bauteile, Texturen und Plätze eines Stücks Welt (`godot/assets/world/schrein/`, `stage.json`; Torflügel stehen offen) und die Klänge (`godot/assets/sfx/`); `build_fx_textures.py` rechnet die weichen Partikelbilder (`godot/assets/fx/`). Die Dateien unter `godot/assets/` sind erzeugt.
- **Tests** (`godot/tests/run_tests.gd`, ohne Fenster): Maße, Laufen und Rolle, Wände und Tor, Hiebe (Zeitpunkt, Schaden 43, Folge), Feuerball (Schaden 129, Flug, Radius, Brennen), Horde, Wiederholbarkeit. `godot/tests/demo_events.gd` listet die Ereignisse des selbst spielenden Laufs.

## Abhängigkeiten
- Zahlen und Abläufe stammen aus [[Klassen & Startwaffen]], [[Zauber & Passiva]], [[Gegner & Spawns]], [[Spielgefühl]]; Welt aus [[Welt 3D]] (`FirstGame_ArtPack/world3d/level2/`), Figuren aus [[Charaktergrafik]], Klänge aus [[Audio]].

## Probleme und Offenes
- Gewählt ist Fassung A als Grundsprache, die gebogene Luft aus B nur bei großen Treffern, C entfällt (Nutzer 20.12. abends, [[Fähigkeiten, VFX & Audio]] 3). Im Code stehen noch alle drei Fassungen mit ihren Tasten; das Festlegen auf A gehört zu Paket 1. Künstlerisch abgenommen ist das Muster nicht.
- Messung der fünf Regeln (Fläche der eigenen Effekte, Dauer des Höhepunkts) und Lasttest mit 150 Gegnern: NOT RUN.
- Schadenszahlen, Lebensanzeige und der Tod der Heldin fehlen (ihr Leben fällt nicht unter 1).
- Der Feuerball explodiert oft am Bildrand, weil er wie in GameMaker bis ans Ende der Reihe fliegt.
- Prüfer `visual-qa` (20.12., drei Vergleichsbögen): kantige Flamme und hart endende Klingenbahn in Fassung C, feiner Ring im Wasser in Fassung B, zu langer weißer Trefferblitz; alle vier nachgebessert und neu aufgenommen. Offen aus seinem Bericht: Im hellsten Augenblick eines Einschlags (etwa 0,1 s) ist die Heldin zwischen den Gegnern kaum zu finden; die glühenden Risse sind als Stern sehr gleichmäßig (ein Bild für alle Einschläge).
- Beim Beenden eines Aufnahmelaufs meldet Godot „ObjectDB instances leaked“ (rund 10 Objekte, 5 Ressourcen). Tritt nur beim Beenden auf, Ursache nicht untersucht.
