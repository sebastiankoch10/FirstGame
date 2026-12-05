---
tags: [system, darstellung, welt3d]
updated: 2026-12-05
---
# Welt 3D

## Zweck
Die Welt eines Levels als echtes 3D, Figuren, Gegner, Bosse, Effekte und UI bleiben Pixel (Nutzer 05.12.2026). Zuerst Level 2 „Versunkener Schrein“ (Arbeitstitel), der Wald bleibt 2D. Soll: [[Visuelles Leitbild & Animation]] 4.3, Architektur: [[Technische Architektur]] R5, Entscheidung: [[DECISIONS]] 05.12.

## Stand (05.12.2026)
- **Noch nicht im Spiel.** Renderer, Kamera, Modell-Lader und Grundriss baut Claude; die Modelle liefert Codex.
- **Fertig (Werkzeuge, 05.12.):**
  - Grundriss Level 2: `python tests/tools/world3d/build_grundriss_level2.py [--check]` schreibt `FirstGame_ArtPack/world3d/level2/grundriss/` (`grundriss.json` mit begehbarer Fläche, Wänden, Säulen, Toren, Spawnzonen und Bossarena; Graumodell `grundriss.obj`; `draufsicht.png`) und prüft Start, Spawns, Boss, Torgassen und Erreichbarkeit in 2-m-Schritten.
  - Kamerabild: `blender -b -P tests/tools/world3d/preview_camera.py -- <obj> <png> [x y]` rendert ein OBJ aus der Spielkamera mit einer Figurenattrappe von 1,67 m.
  - Modellwandler: `python tests/tools/world3d/convert_obj.py <obj> <ziel> [--check]` schreibt je Material einen Vertex-Puffer (`.vbuf`, 36 Byte je Ecke: Position, Normale, Farbe, UV) in Spieleinheiten (oben = −z) und ein Manifest `<name>.json`.
- **Auftrag an Codex:** `FirstGame_ArtPack/world3d/AUFTRAG_CODEX_WELT3D_LEVEL2_2026-12.md` (Paket 1 Stilprobe, Paket 2 Bausatz, Paket 3 Ausgestaltung über Claudes Grundriss). Ablage der Lieferungen: `FirstGame_ArtPack/world3d/level2/`.
- **Werkzeug:** Blender 5.3 (`C:\Program Files\Blender Foundation\Blender 5.3\blender.exe`, per Skript mit `-b -P`).
- **Referenzbilder** des Nutzers (Dragon Quest III HD-2D) nur lokal unter `FirstGame_ArtPack/reference/dragonquest/` (gitignored), nur als Inspiration.

## Festlegungen
- **Maßstab:** 1 m = 48 Welteinheiten; eine Figur ist 80 Einheiten (1,67 m) hoch. Blender: Z oben, −Y = Süden = zur Kamera.
- **Kamera:** perspektivisch, vertikal 28°, Neigung 52° unter der Waagrechten, Abstand 22,6 m (1083 Einheiten). Sichtbarer Boden etwa 286 Einheiten südlich und 426 nördlich der Figur.
- **Figuren:** Billboards mit Abstandsausgleich (ein Artpixel überall gleich groß, [[Leitbild]] G8), Tiefe aus dem Fußpunkt.
- **Modelle:** OBJ mit Texturen `_farbe`, `_leuchten`, `_normal` (etwa 96 Texel je Meter), Licht-Marker als Empties `licht_<art>`, je Teil eine `<teil>.json`.
- **Zwei Ebenen (Agent, 05.12.):** Die 3D-Welt wird in voller Ausgabeauflösung gezeichnet (scharf, [[Visuelles Leitbild & Animation]] 4.3). Die Pixel-Ebene bleibt die bisherige Fläche von 960×540 mit derselben Kamera (View- und Projektionsmatrix), hat aber einen durchsichtigen Hintergrund und bekommt vorher die Tiefe der Weltgeometrie (Tiefen-Vordurchgang in 960×540). So verdecken Säulen und Wände die Figuren über den Tiefentest, ohne dass die Pixel-Ebene umgebaut wird; die Kanten der Verdeckung liegen im Pixelraster. `render_present` legt die Pixel-Ebene über die Welt. Bodenzeichnungen gehen durch die Perspektive auf z = 0, aufrechte Bilder durch einen Billboard-Shader am Fußpunkt (konstante Pixelgröße).
- **Stufen des Einbaus:** 1. Entwicklungsraum mit Grundriss bzw. Bausatz, Kamera, Licht-Grundlage, Spieler und Gegner als Billboards mit Verdeckung, Maus über Sichtstrahl, Warnflächen am Boden. 2. Alle Zeichnungen eingeordnet (Boden oder aufrecht), Partikel, Schadenszahlen, Sichtfläche und Spawnrand im Trapez. 3. Level 2 spielbar mit Codex' Ausgestaltung, Wasser, Nebel, Tiefenunschärfe, Punktlichtern und Leistungsmessung.

## Abhängigkeiten
- [[Rendering & Pixelraster]] (Ausgabe), [[Licht, Wetter & Effekte]] (Licht und Nachbearbeitung), [[Level & Welten]] (Level-Definition), [[Tests & QA]] (Testkopien müssen `datafiles/` übernehmen).

## Probleme
- Mausrichtung, Spawn-Rand und Sichtrechteck rechnen bisher mit einem Rechteck; in der Perspektive ist die sichtbare Fläche ein Trapez.
- **Zeichnen in der Perspektive:** Was heute in 2D gezeichnet wird, muss getrennt werden in Bodenzeichnungen (Warnflächen, Felder, Schatten: liegen auf z = 0) und aufrechte Bilder (Figuren, Geschosse, Säulen und Fälle von Effekten: Billboard am Fußpunkt). Höhen stecken heute oft im y-Wert (`y − h`); am Fußpunkt verankert bleiben sie richtig. Plan: Der Renderer ruft die Draw-Events der Weltobjekte selbst auf und setzt je Instanz den Fußpunkt; zentrale Zeichenschleifen (Zauberfelder, Technik-Effekte, Partikel) setzen ihn je Eintrag.
