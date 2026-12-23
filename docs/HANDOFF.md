---
tags: [handoff, status]
updated: 2026-12-23
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 23.12.2026** · Branch `entwicklung` · Der Dauerauftrag ([[Roadmap & Vertical Slice]] „Dauerauftrag“) ist abgearbeitet. Nichts davon ist persönlich abgenommen.

## Zuletzt gearbeitet an
- K82 (Stärke der Fähigkeiten, Heilung, Bosszeiten), K83 (Licht, Bossangriffe, Körper der Fähigkeiten), offene K81-Punkte (Figuren der Bosse und Wächter, späte Level, Flammen, Abschlusskarte, Minibosse, Arkanistin 85 Leben), K84 (Samurai-Stilprobe).
- Zahlenänderungen: siehe [[DECISIONS]] 22./23.12. und [[Godot-Fassung]] „Balancing der Godot-Fassung“.

## Ausprobieren
- `& "godot\Spiel starten.cmd"` (PowerShell im Projektordner).
- Samurai-Stil: Pause oder Titel, Einstellungen, „Samurai-Stil (Probe)“.
- Abnahmefilme: `%LOCALAPPDATA%\FirstGame-Tests\godot\abnahme_*.mp4`.

## Halb fertig und Bugs
- Am laufenden Bild nicht geprüft: Rand und Augen der Behemoth-Brut, helle Kante der Kesselwand.
- Effektregel 5 verfehlt; Kleinigkeiten an Pause und Talentsuche: [[Bugs & Ideen]].
- Der Bot stirbt mit der Arkanistin deutlich öfter als mit der Samurai (Ursache offen).

## Tests
Godot-Logik 1843 PASS, 0 FAIL (23.12.). GameMaker-Suiten NOT RUN (nur Godot, Werkzeuge und Doku geändert).

## Push und fremde Änderungen
`objects/ObjectSpawner/Step_0.gml`, `QA/data`, `tests/reports`, `.cache`, untracked unter `FirstGame_ArtPack/` und `tests/tools/art/build_guardian_poses.py` sind fremd: nicht anfassen, nicht committen.

## Offen: Entscheidungen nur des Nutzers
- Abnahme im Spiel: alle K81-Pakete, K82, K83, neue Symbole, Fusion als ein Zauber, neue Boss- und Wächterfiguren.
- Samurai-Stil: Heute, Arcade oder Diorama (danach Ausarbeitung).
