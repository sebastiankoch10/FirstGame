---
tags: [handoff, status]
updated: 2026-12-05
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 05.12.2026** · Einbau der Reaktionsbögen von Codex. Codex baut Paket 2/3 der 3D-Welt und den Reaktionsnachtrag.

## Stand
- **Reaktionen mit Codex-Formen (05.12.):** 99 Sprites `spr_tech_rx_*` (`import_techniques.py`). Ein Abschluss zündet zuerst am Körper (Zündbogen in der Zustandsfarbe), auf dessen Zündbild startet die Form, Schaden/Name/Ton/Licht kommen auf ihrem Trefferbild. Dauerformen mit Aufbau, Schleife, Vergehen; Ferne hinter dem Körper. Dunkle Massen mit Materialrampen (`style_material`). Ersatzbilder (Kreise, Dreiecke, Kettenstriche, Bursts) entfernt; Feuersturm, Gletscher, Erdung, Seelenfrost unverändert. Ablauf: [[Zauber & Passiva]], Farben: [[Techniken & Farben]] 5.3, Begründung: [[DECISIONS]].
- Prüfszene `record_scene.py techrx` (alle Reaktionen über den echten Auslöser, beschriftete Bilder).
- **3D-Welt (Nutzer 05.12.):** Level 2 „Versunkener Schrein“ wird echtes 3D. Fertig bei Claude: Grundriss, Kamerabild aus Blender, OBJ-Wandler (`tests/tools/world3d/`). Codex: Stilprobe Paket 1 (`FirstGame_ArtPack/world3d/level2/README.md`), Look vom Nutzer mit „passt“ entschieden (05.12.), Paket 2/3 laufen. Testraum `world3d_basic` von Codex auf Nutzerauftrag gelöscht.
- Altmodus, Haki und Filter-Probe sind raus (Commit 9b437ca12). Keine Balancing-Zahlen, keine Review-Einträge, keine persönliche Freigabe.

## Tests (05.12., Stufe 3)
- PASS: anchors, static, regression 627, feature 1160, boss 235, level 48, visual 30, world 100; Aufnahme `techrx` PASS (alle Reaktionen, Namen lesbar, Dampf durchscheinend).
- docs FAIL vor dem Aufräumen nur durch den unversionierten Testraum von Codex (danach gelöscht, siehe unten).

## Offen (Information; nächste Arbeit entscheidet der Nutzer)
- Reaktionen: Einzelpunkte in [[Bugs & Ideen]] („Offen nach Reaktionen“); Gewitterwolken-Schlag kommt senkrecht am Ziel, nicht aus der Wolke; Auftrag an Codex: `FirstGame_ArtPack/vfx/AUFTRAG_CODEX_REAKTIONEN_NACHTRAG_2026-12.md`.
- 3D (Nutzer 05.12.): Ziel ist Level 2 ganz in 3D. Stilprobe mit „passt“ entschieden, Codex baut Paket 2/3; Renderer und Kamera im echten Level baut Claude (Stufe 1 als Nächstes, [[Welt 3D]]).
- 3D-Unterbau im Spiel: [[Welt 3D]] „Probleme“.
- `tests/reports/` mit 113 alten Dateien (42 MB); Spiel verkleinern (eigener Auftrag).
- GameMaker: beim Öffnen „Neu laden“ wählen.
- Fremde unversionierte Ordner (`.cache/`, Audio, Boss-Entwürfe, `preview-tools`, Codex-3D-Dateien) unverändert lassen.
