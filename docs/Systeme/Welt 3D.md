---
tags: [system, darstellung, welt3d]
updated: 2026-12-05
---
# Welt 3D

## Zweck
Die Welt eines Levels als echtes 3D, Figuren, Gegner, Bosse, Effekte und UI bleiben Pixel (Nutzer 05.12.2026). Zuerst Level 2 „Versunkener Schrein“ (Arbeitstitel), der Wald bleibt 2D. Soll: [[Visuelles Leitbild & Animation]] 4.3, Architektur: [[Technische Architektur]] R5, Entscheidung: [[DECISIONS]] 05.12.

## Stand (05.12.2026)
- **Im Spiel (05.12.):** Level 2 der Kampagne ist der „Versunkene Schrein“ in 3D (Raum `RoomShrine`). Stufe 1 und 2 des Einbaus stehen (siehe „Festlegungen“). Die Welt besteht aus dem Grundriss (Boden, Wände, Rand, Sockel, Saal) mit Codex' Kalkstein und aus den Bausatzteilen der Stilprobe (Säule, Säulenstumpf, Bogen, Fels, Feuerschale) an den Plätzen des Grundrisses. Codex hat Bausatz und Ausgestaltung als Grafikquellen geliefert. Der Einbau dieser Lieferung steht aus. Gegner sind die des Waldes, die Zahlen der Kampagne unverändert. Der Wald bleibt 2D.
- **Codex-Pakete 2 und 3 (05.12.):** 65 Teile mit OBJ/MTL, Blender-Quellen, 16 Kaustikbildern und 2337 Platzierungen über dem unveränderten Grundriss. Einstieg: `FirstGame_ArtPack/world3d/level2/README.md`. `platzierung.json` enthält den Grundriss-Hash, vier Torrahmen und getrennte Flügel mit Drehpunkten. Keine Kollision geliefert. Export, Fußabdrücke und Platzierung technisch geprüft.
- **Neue Pixelquellen (05.12.):** `FirstGame_ArtPack/vfx/stil_2026-12/welt_level2/README.md`. Schalen- und Kerzenflammen am Licht-Marker, kreisförmige Wasserringe in Draufsicht für die Wasserfläche und drei Nebelschwaden mit Aufbau. Ansatz und Zeilen in den jeweiligen Manifesten. Einbau durch Claude ausstehend.
- **Wichtige Dateien:**
  - `scripts/world3d` (Präfix `w3_`):
    - Kamera: `w3_basis`, `w3_view_matrix`, `w3_project`, `w3_unproject`, `w3_mouse`, `w3_camera_follow`.
    - Einordnung von Zeichnungen: `w3_up` (aufrecht am Fußpunkt), `w3_ground` (flach auf dem Boden, Bodenhöhe unter dem Punkt), `w3_fx_up`/`w3_fx_end` (Effekt-Durchgang), `w3_keep`/`w3_back`, `w3_flat` (gedrehtes Bodenbild).
    - Welt: `w3_room_start`, `w3_kit_load`, `w3_box`, `w3_cylinder`, `w3_world_submit`, `w3_free`; Kollision `w3_blocked`.
    - Pixel-Ebene: `w3_layer_begin`, `w3_draw_instances`, `w3_effects_begin`, `w3_layer_end`; Ausgabe `w3_present`; Bild für Aufnahmen `w3_capture`.
  - `scripts/w3_level2` (erzeugt): Wände, Säulen, Bausatzteile mit Platz, Saal, Tore, Spawnzonen und Start in Spieleinheiten. Quelle ist der Grundriss; neu schreiben mit `python tests/tools/world3d/write_level2_data.py [--check]`.
  - `datafiles/world3d/level2/` (Included Files): Bausatzteile als `.vbuf`, Texturen `tex_*.png`, `kit.json`. Erzeugen mit `python tests/tools/world3d/build_level2_kit.py [--check]` (trägt die Dateien auch in `FirstGame.yyp` ein). Fehlen sie, baut das Spiel das Graumodell.
  - Shader `sh_w3_world`: Mondlicht, Himmels- und Wasserlicht, Feuerschalen als Punktlichter, Nebel in der Ferne.
  - `objects/ObjectController`: Create (`w3_room_start`), Draw Begin (`w3_layer_begin`), Draw (`w3_draw_instances`), Draw End (`w3_effects_begin`, `w3_layer_end`). `scripts/render_pipeline` `render_present` ruft `w3_present`.
  - Ressourcen anlegen: `python tests/tools/world3d/setup_level2_resources.py` (Skripte, Shader, Raum, Draw-Begin-Event; GameMaker geschlossen).
- **Ablauf je Bild:** Draw Begin leert die Pixel-Ebene durchsichtig, schreibt die Tiefe der Welt hinein und versteckt die Weltfiguren. Im Draw-Event zeichnet der Controller jede Figur als Bild an ihrem Fußpunkt (fern zuerst, Tiefentest gegen Wände und Säulen), danach liegt das kühle Umgebungslicht auf den Figuren. In Draw End liegt alles am Boden, was nicht selbst einen Fußpunkt setzt, und wird nie verdeckt. Nach dem Bild zeichnet `w3_present` die Welt in voller Auflösung und legt die Pixel-Ebene darüber.
- **Einordnung der Zeichnungen (Stufe 2):**
  - **Aufrecht** (ein Bild am Fußpunkt, pixelgenau): Figuren und Geschosse (Instanzen), alle Bögen von Codex (`tech_fx_draw`, `tech_loop_draw`, `tech_form_draw`, Ringband, Kämme und Fronten je Stück an ihrem Platz auf dem Kreis), Reaktionsformen (`rx_sheet_draw`; Wolke und Seelenflamme über ihrem Bodenpunkt), Schadenszahlen, Reaktionsnamen, Treffer-Funken, Miniboss-Marker, Magnet-Hinweis, Ausrüstungs-Funde, Effekte der Waldgegner, Einschlagbilder der Zauber. Codex' Bögen tragen ihre Schrägsicht schon im Bild; flach gelegt würden sie doppelt gestaucht.
  - **Boden** (flach, in der Perspektive): Warnflächen und Gefahren der Bosse, Zauberfelder, Kreise und Linien, Partikel, Ketten und Strahlen zwischen zwei Punkten (ihre Endpunkte stimmen nur am Boden), Richtungspfeil zum Boss, gedrehte Bodenbilder der Auto-Hits (`attack_fx_draw`, ohne die 2D-Stauchung; die Kamera staucht um 0,79, die 2D-Regel um 0,8).
  - Zeichnungen im Draw-Event einer Figur bleiben in deren Bildebene (Schatten, Lebensleiste, Aura, Posen-Effekte).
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
- **Zwei Ebenen (Agent, 05.12.):** Die 3D-Welt wird in voller Ausgabeauflösung gezeichnet (scharf, [[Visuelles Leitbild & Animation]] 4.3). Die Pixel-Ebene bleibt die bisherige Fläche von 960×540 mit derselben Kamera (View- und Projektionsmatrix), hat aber einen durchsichtigen Hintergrund und bekommt vorher die Tiefe der Weltgeometrie (Tiefen-Vordurchgang in 960×540). So verdecken Säulen und Wände die Figuren über den Tiefentest, ohne dass die Pixel-Ebene umgebaut wird; die Kanten der Verdeckung liegen im Pixelraster. `render_present` legt die Pixel-Ebene über die Welt. Bodenzeichnungen gehen durch die Perspektive auf den Boden, aufrechte Bilder über die Weltmatrix an ihren Fußpunkt (konstante Pixelgröße, mit jedem Shader).
- **Stufen des Einbaus:** 1. Entwicklungsraum mit Grundriss bzw. Bausatz, Kamera, Licht-Grundlage, Spieler und Gegner als Billboards mit Verdeckung, Maus über Sichtstrahl, Warnflächen am Boden. 2. Alle Zeichnungen eingeordnet (Boden oder aufrecht), Partikel, Schadenszahlen, Sichtfläche und Spawnrand im Trapez. 3. Level 2 spielbar mit Codex' Ausgestaltung, Wasser, Nebel, Tiefenunschärfe, Punktlichtern und Leistungsmessung.

## Abhängigkeiten
- [[Rendering & Pixelraster]] (Ausgabe), [[Licht, Wetter & Effekte]] (Licht und Nachbearbeitung), [[Level & Welten]] (Level-Definition), [[Tests & QA]] (Testkopien müssen `datafiles/` übernehmen).

## Probleme
- **Sichtfläche:** Die logische 2D-Sicht (Spawnrand, Sichtprüfung der Zielwahl, Partikel-Grenzen) ist das umschließende Rechteck des sichtbaren Trapezes. Gegner in den unteren Ecken des Rechtecks gelten als sichtbar, obwohl sie knapp außerhalb des Bildes stehen.
- **Zwei Bodenhöhen:** Der Saal liegt 0,3 m höher. Bodenzeichnungen ohne eigenen Punkt nehmen die Höhe unter dem Spieler; eine Fläche über die Saalkante hinweg liegt auf einer Seite etwa 9 Pixel falsch.
- **Durchscheinendes auf der Pixel-Ebene:** GameMaker mischt Alpha mit den Faktoren der Farbe. Halbdurchsichtige Schatten und Rauch lassen die Welt darunter zu hell (Schatten unter Figuren sind kaum zu sehen).
- **Licht:** Die Figuren bekommen nur das kühle Umgebungslicht; Effektlichter (Zauber, Treffer) und die 2D-Nachbearbeitung wirken im 3D-Level nicht.
- **Noch am Boden statt aufrecht:** aus Formen gezeichnete Säulen und Blitze einzelner Zauber und Bossattacken (sie zeigen nach Norden und sind 21 % kürzer); Partikel sind flach (bei 1–2 Pixeln nicht zu sehen).
- **Bosse im 3D-Level** sind nicht aufgenommen und nicht geprüft (Positionen im Saal, Warnflächen über die Saalkante, Drache aus Teilen mit eigener Zeichenfläche).
- Weltkarte (Tab) zeigt für Level 2 noch die Waldkarte.
- Texturen ohne Mipmaps (`sprite_add`); in der Ferne kann der Kalkstein flimmern.
- Wasser, Tiefenunschärfe, Flammen der Feuerschalen und die Ausgestaltung fehlen (Stufe 3).
