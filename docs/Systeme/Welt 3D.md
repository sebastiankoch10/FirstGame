---
tags: [system, welt3d, blender, grundriss]
updated: 2026-12-25
---
# Welt 3D

## Zweck
Quellen und Werkzeuge der 3D-Welten: Grundrisse, Bausätze, Materialien, Ausgestaltung. Wie das Spiel sie zeichnet, steht in [[Godot-Fassung]]; wie Welten aussehen sollen, in [[Visuelles Leitbild & Animation]] 4.3a.

## Ablauf
Grundriss → Materialien und Bausatz (Blender) → Ausgestaltung (`platzierung.json`) → `python tests/tools/godot/import_assets.py world=<welt>` schreibt `godot/assets/world/<welt>/` mit `stage.json` → `run.py import`.

## Quellen (`FirstGame_ArtPack/world3d/`)
| Ordner | Welt |
|---|---|
| `level1` | Verzauberter Wald (`wald`) |
| `tempel` | Tempel (`tempel`) |
| `level2` | Versunkener Tempel (`schrein`) |
| `nebelgrat` | Burg Nebelgrat (`nebelgrat`) |
| `glaswueste` | Die Wüste aus Glas (`glaswueste`) |
| `goldstadt` | Die goldene Stadt (`goldstadt`) |

Je Welt: `grundriss/`, `materialien/`, `bausatz/`, `platzierung.json`, Bodenkarten, `quellen/` (die Skripte). Formate und Ansichten: `level1/README.md`, `tempel/README.md`.

## Werkzeuge
  - Grundrisse aller Welten: `python tests/tools/world3d/build_grundriss.py [--world wald|tempel|schrein|nebelgrat|goldstadt] [--check]` schreibt `FirstGame_ArtPack/world3d/<Ordner>/grundriss/` (Ordner je Welt in `art_paths.WORLD3D_DIRS`: `level1` Wald, `tempel` Tempel, `level2` Versunkener Tempel, `nebelgrat` Burg, `goldstadt` die goldene Stadt, die es nur in Godot gibt: [[Godot-Fassung]] „Die goldene Stadt“) und prüft Start, Spawns, Boss, die Gassen aller Zugänge und die Erreichbarkeit für eine 2 m breite Figur. Wald und Tempel tragen zusätzlich `plaetze`, `wege` und `wasserflaechen` und je fünf Zugänge zum Bossplatz. Nebelgrat (08.12.) trägt dazu `raeume`, `tueren`, `ausstattung` (jede gewählte Gruppe der Auswahltafeln mit Ort, Drehung und Sperrfläche) und `abgrund` (Nebeltal im Osten und Süden).
  - Burg Nebelgrat (Ausnahme des Nutzers, Claude baut selbst, 08.12.): `python FirstGame_ArtPack/world3d/nebelgrat/quellen/materialien_nebelgrat.py` erzeugt die 36 Materialien unter `nebelgrat/materialien/` prozedural (numpy, scipy, PIL; 1024 Texel, nahtlos): fünf Böden (Schieferplatten, Kopfstein, Quader, Fliesen, Grasnarbe), Schiefer für Mauern, Quader, Fels und Dach, Esche und dunkles Holz, Eisen, Messing, Indigostoff und das Banner mit dem Bergzeichen, Birke, Wacholder, Gras, Kleinkram, Glut und Fenster mit Leuchttextur, sechs Bodenbeläge mit Alpha. Den Bausatz baut `blender -b --factory-startup -P FirstGame_ArtPack/world3d/nebelgrat/quellen/build_bausatz_nebelgrat.py [-- --only KEY ...]` mit der Werkbank des Versunkenen Tempels: 60 Teile unter `nebelgrat/bausatz/` (Mauer- und Brüstungsmodule, Pfeiler, Türbogen, Torrahmen, Fallgitter, Bergfried, Turm, Ringmauer, Wehrmauer, Fels, Klippe, Nebelmeer, Laternen, Banner, Bodenbeläge, die gewählten Ausstattungsgruppen der Tafeln, fünf Fundorte mit freier Mitte); Vorderseite −Y, Wandseite +Y. Übersicht: `vorschau_bausatz_nebelgrat.py -- OUT.png [Teil ...]` (Raster aus der Spielkamera). Die Ausgestaltung schreibt `python FirstGame_ArtPack/world3d/nebelgrat/quellen/ausgestalten_nebelgrat.py [--vorschau OUT.png]` aus Grundriss und Bausatz: `platzierung.json` (Mauern aus Modulen auf Länge und Höhe gestreckt, Tore, Türbögen, Rand mit Fels, Ring- und Wehrmauer, Klippen in drei Stufen und Nebelmeer unter dem Abgrund, Laternen und Banner, Ausstattung mit der Rückseite zur nächsten Wand, Bodenbeläge und Gras an Mauerfüßen), `bodenkarte.png` (Kopfstein, Quader des Oberen Hofs, Fliesen der Räume) und `bodenkarte_2.png` (Grasnarbe); sie bricht ab, wenn etwas Verdeckendes auf freiem Boden stünde. Um den Helden blenden aus: Torrahmen, Birken und Ziehbrunnen (`krone`/`ueberhang`), die Tortürme und die Wand der Wachstube zum Westhof.
  - **Relief und Glanz (25.12.):** `python tests/tools/world3d/relief.py [WELT ...] [--only NAME ...]` schreibt neben jedes `_farbe.png` ein `_relief.png`: Rot und Grün die Richtung der Oberfläche, Blau die Rauheit, Alpha die Höhe. Die Höhe kommt aus `<material>_hoehe.png`, aus den Material-Skripten von Burg und Wüsten oder sonst aus dem gemalten Bild (Dunkles liegt tiefer). `import_assets.py` übernimmt es; Licht streift dann über Fugen und Risse, nasser Stein glänzt, Bodenlagen gehen nach ihrer Höhe ineinander über. Reliefs von Poly Haven waren nicht nötig: Sie passen nicht zu den gemalten Fugen.
  - **Flächen je Material (25.12.):** `import_assets.py` schreibt jedes Bauteil so, dass jedes Material nur einmal vorkommt (`_one_surface_each`). Godot macht aus jedem Wechsel des Materials eine eigene Oberfläche, und jede wird einzeln gezeichnet: Eine Eichenkrone hatte 72 Oberflächen für zwei Materialien. Die Quellen im Bausatz bleiben, wie Blender sie schreibt. So importiert: Wald (Oberflächen des Bausatzes 1 825 auf 138, gezeichnete Gruppen im Lasttest 4 872 auf rund 800), Tempel, Versunkener Tempel und Burg (geprüft von `world_tests.gd`, `SORTED_WORLDS`). Die goldene Stadt folgt mit ihrem nächsten Import (1 087 Oberflächen, nötig sind 231). Die Wüste aus Glas bleibt absichtlich geteilt: Ihre Glasstücke werden einzeln nach der Entfernung sortiert.
  - Tabellen der Bausätze: `tests/tools/world3d/build_kit.py` (`KITS`, `source`, `light_kind`, `has_alpha`), gelesen von `import_assets.py`.
  - Kamerabild eines Modells: `blender -b -P tests/tools/world3d/preview_camera.py -- <obj> <png> [x y]`.
  - OBJ lesen: `tests/tools/world3d/convert_obj.py` (das Rot der Eckfarbe ist das Biegegewicht, `map_Ke` die Leuchttextur).
  - Blender 5.3: `C:\Program Files\Blender Foundation\Blender 5.3\blender.exe`, per Skript mit `-b -P`.

## Festlegungen
- **Maßstab:** 1 m = 48 Welteinheiten; eine Figur ist 80 Einheiten (1,67 m) hoch. Blender: Z oben, −Y = Süden = zur Kamera.
- **Kamera:** perspektivisch, vertikal 28°, Neigung 52° unter der Waagrechten, Abstand 22,6 m (1083 Einheiten).
- **Modelle:** OBJ mit Texturen `_farbe`, `_leuchten`, `_relief` (etwa 96 Texel je Meter), Licht-Marker als Empties `licht_<art>`, je Teil eine `<teil>.json`.
- **Ausgestaltung:** `platzierung.json` hält den Stand des Grundrisses per SHA-256; `teile` die festen Plätze, `torverschluesse` die Verschlüsse der Zugänge.
- **Referenzbilder** des Nutzers (Dragon Quest III HD-2D) nur lokal unter `FirstGame_ArtPack/reference/dragonquest/` (gitignored), nur als Inspiration.

## Probleme
- Die Kamera verkürzt aufrechte Höhen auf etwa 62 %, die Figuren nicht: Fundorte und niedrige Teile wirken klein.
- Sperrinseln der Fundorte sind aus dem Modell abgeleitet, nicht von Hand gesetzt.
