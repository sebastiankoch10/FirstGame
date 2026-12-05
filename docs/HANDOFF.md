---
tags: [handoff, status]
updated: 2026-12-05
agent: Codex
---
# Übergabe

**Zuletzt dran: Codex, 05.12.2026** · Ausgestaltung des Versunkenen Schreins, Reaktionsnachtrag und Pixeleffekte der 3D-Welt.

## Stand
- **Reaktionen mit Codex-Formen (05.12.):** 99 Sprites `spr_tech_rx_*` (`import_techniques.py`). Ein Abschluss zündet zuerst am Körper (Zündbogen in der Zustandsfarbe), auf dessen Zündbild startet die Form, Schaden/Name/Ton/Licht kommen auf ihrem Trefferbild. Dauerformen mit Aufbau, Schleife, Vergehen; Ferne hinter dem Körper. Dunkle Massen mit Materialrampen (`style_material`). Ersatzbilder (Kreise, Dreiecke, Kettenstriche, Bursts) entfernt; Feuersturm, Gletscher, Erdung, Seelenfrost unverändert. Ablauf: [[Zauber & Passiva]], Farben: [[Techniken & Farben]] 5.3, Begründung: [[DECISIONS]].
- Prüfszene `record_scene.py techrx` (alle Reaktionen über den echten Auslöser, beschriftete Bilder).
- **3D-Welt (K47):** Claudes Level 2 läuft in `RoomShrine`. Neu geliefert sind 65 Bauteile, 16 Kaustikbilder und 2337 Platzierungen über dem vorhandenen Grundriss, Commit `6b442a756`. Einstieg: `FirstGame_ArtPack/world3d/level2/README.md`. Siehe [[Welt 3D]].
- Altmodus, Haki und Filter-Probe sind raus (Commit 9b437ca12). Keine Balancing-Zahlen, keine Review-Einträge, keine persönliche Freigabe.

- **Neue Effektquellen:** schräge Gewitterblitze, Boss-Zündung und größere Formen für Gaben (`FirstGame_ArtPack/vfx/stil_2026-12/reaktionen/NACHTRAG.md`). Schalenflammen, Wasserringe und Nebelschwaden (`FirstGame_ArtPack/vfx/stil_2026-12/welt_level2/README.md`).

## Prüfung der neuen Quellen
- **PASS:** 3D-Export, Grundrissbezug, Raster und Ebenen der Effektbögen sowie Dokumentprüfung. **NOT RUN:** Import, Laufzeit und persönliche Abnahme der neuen Lieferungen.

## Vorherige Tests von Claude (05.12., Stufe 3)
- PASS: anchors, static, regression 627, feature 1160, boss 235, level 48, visual 30, world 100; Aufnahme `techrx` PASS (alle Reaktionen, Namen lesbar, Dampf durchscheinend).
- docs FAIL vor dem Aufräumen nur durch den unversionierten Testraum von Codex (danach gelöscht, siehe unten).

## Offen (Information; nächste Arbeit entscheidet der Nutzer)
- Reaktionsnachtrag und Pixeleffekte ins Spiel übernehmen. Weitere Befunde zu Reaktionen in [[Bugs & Ideen]].
- Neue 3D-Bauteile und Layout ins Spiel übernehmen. Kollision bleibt auf Claudes Grundriss, der geparkte Prototyp ist außerhalb der Lieferung.
- 3D-Unterbau im Spiel: [[Welt 3D]] „Probleme“.
- `tests/reports/` mit 113 alten Dateien (42 MB); Spiel verkleinern (eigener Auftrag).
- GameMaker: beim Öffnen „Neu laden“ wählen.
- Fremde unversionierte Ordner (`.cache/`, Audio, Boss-Entwürfe, `preview-tools`, Codex-3D-Dateien) unverändert lassen.
