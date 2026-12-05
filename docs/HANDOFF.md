---
tags: [handoff, status]
updated: 2026-12-05
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 05.12.2026** · HD-2D-Probe (Nutzerauftrag „nur ausprobieren, noch keine Umstellung“); am 05.12. vom Nutzer abgelehnt. Davor: Paket nach dem Spieltest vom 04.12. abends ([[LOG]]).

## Stand
- **HD-2D-Probe gebaut, nichts umgestellt.** Schalter „Darstellung: Pixel / HD-2D-Probe“ in den Optionen (Zeile 8) und im Testmenü des Testraums (Taste P); Standard Pixel, nicht gespeichert ([[Rendering & Pixelraster]]).
  - In der Probe bleiben Welt und Figuren 960×540 (wie heute skaliert). In Ausgabeauflösung laufen: Glühen, weiches Licht aus der Lichtfläche, Nebel, Farbgebung, Tiefenunschärfe oben und unten sowie Einschlag (Feuerball), Frostnova, Kettenblitz und Klingenwirbel (Codex-Bogen, nur in der Probe).
  - Die Lesbarkeitsebene liegt scharf obenauf. Trefferflächen, Werte und Timing sind unverändert.
- **Messung** (Perf-Suite mit `FG_PERF_HD2D=1`, mittlere Bildzeit): Horde 250 Pixel 25,2 ms, Probe 1080p 26,7 ms, 1440p 27,0 ms; Behemoth 20,1 / 20,6 / 21,4 ms. 60 Bilder/s hält der Testrechner mit 250 Gegnern schon im Pixelmodus nicht.
- **Skalierung:** 1080p ganzzahlig (2×), 1440p 2,67× sharp-bilinear (Welt und Lesbarkeitsebene wie heute), im Fenster auf 1080p-Desktops 1280×720 (1,33×).
- Visuelles Leitbild 4.2 und „eine Pixelgröße“ gelten unverändert. Keine Balancing-Zahlen, keine Review-Einträge, keine persönliche Freigabe.

## Tests (04.12. spät, Stufe 3)
- **PASS:** anchors, static, regression (841; Absturz 0xC0000005 beim Beenden, bekannt), boss (199), level (48), classes (151), visual (30), world (100; Absturz beim Beenden, bekannt).
- Erster Lauf FAIL durch die Probe selbst: docs (neues Skript ohne IDE-Ordnerregel), feature („sieben Einstellungen“, jetzt acht). Beides behoben; Wiederholung PASS: docs, static, feature (1165, mit dem Endstand inkl. Freigabe der Probe-Flächen beim Ausschalten).
- Aufnahmen `record_scene.py hd2d` (Wald, `--boss behemoth`): PASS, keine Ausnahmen; Bilder an den Nutzer geschickt und gelöscht.
- NOT RUN: Simulationen (Stufe 4 nur auf Auftrag); Schalter im laufenden Spiel von Hand (nur über Szene und Messung geprüft).

## Offen (Information; nächste Arbeit entscheidet der Nutzer)
- **Nutzer 05.12.:** Filter-Probe abgelehnt („sieht eher scheiße aus“); gemeint war eine echte 3D-Welt. Später als eigener Auftrag: ein Level in 3D ([[DECISIONS]] 05.12., [[Roadmap & Vertical Slice]] Zeile 14). Filter-Probe beim nächsten Mal wieder ausbauen (Nutzer 05.12.).
- **Spiel zu groß (Nutzer 05.12.):** 18–19 GB, „muss viel, viel kleiner werden“; Projektordner 4,7 GB (Git 2,9 GB), Rest außerhalb ([[Bugs & Ideen]] oberste Zeile).
- Ältere offene Punkte unverändert: Gegnerwerte ohne Simulation, Widerspruch Klingenwirbel (fester Kreis gegen geschleuderte Klingen) und Front des Flügelsturms, Hirschgeist, Einschlag Feuerball Rang 6 hell ([[Bugs & Ideen]]).
- GameMaker: beim Öffnen „Neu laden“ wählen (neues Skript, vier Shader, drei Sprites, Projektdatei). Tonsystem-Absturz 0xC0000005 bleibt offen.
- Fremde unversionierte Grafik-, Audio- und Vorschauordner sowie `.cache/` unverändert lassen.
