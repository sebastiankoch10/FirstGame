---
tags: [handoff, status]
updated: 2026-12-15
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 15.12.2026** · K67 läuft (Teil 1 und 2 committet, Teil 3 in Arbeit). Kein Push.

## Für Codex: neuer Auftrag des Nutzers (15.12.2026)
- **Lies und führe aus:** `FirstGame_ArtPack/AUFTRAG_CODEX_FAEHIGKEITEN_3D_2026-12.md`. Darin: die Fähigkeiten der Ausgabe 01 mit 3D-Bausteinen aus Blender, einer kleinen Shader-Familie und Rezepten aus Daten bauen, statt Sprite-Folgen. Zuerst eine Probe mit zwei bis drei Fähigkeiten, Aufnahme und Messwerte dem Nutzer zeigen. Codex bindet selbst ein.
- Den Wortlaut hat der Nutzer Claude gegeben, weil er gerade keinen Zugriff auf Codex hatte. Claude hat ihn nur abgelegt, ohne inhaltliche Änderung. Die Kollisionen trägt Codex laut Auftrag selbst in [[DECISIONS]] ein.
- **Parallelarbeit:**
  - Claude ändert gerade `render_pipeline`, `world3d`, `painted_art`, `level_worlds`, `title_menu`, `forms` und weitere Einhängepunkte der Probe; diese Dateien nicht gleichzeitig ändern.
  - Fremde, nicht committete Änderungen in `git status` gehören Claude: nicht überschreiben, nicht mitcommitten.
  - Testläufe nie gleichzeitig mit Claude: Vor einem Lauf prüfen, ob unter `%LOCALAPPDATA%\FirstGame-Tests\` gerade ein Lauf arbeitet. Der PC startete unter paralleler Last zweimal neu.

## K67 (Claude): Stand
- Soll: [[Visuelles Leitbild & Animation]] 4.5. Plan: [[Roadmap & Vertical Slice]] K67.
- **Teil 1 (committet):** Jedes Level zeichnet in 1920×1080 (`APP_W`, `APP_H`, `APP_K`). Das 960×540-Raster und die scharfe Ebene aus K65 sind gelöscht. Pixel-Sprites sind ungefiltert, gemalte Bilder laufen über `paint_begin`/`paint_end`, Rundungen über `px_snap` ([[Rendering & Pixelraster]]).
- **Teil 2 (committet):** Der Laubpavian ist die Horde des Tempels (Level 2), die Hofbosse zeigen ihre gemalten Bilder in jedem Kampf.
- **Teil 3 (in Arbeit):** Das Probelevel ist abgebaut. Was im Spiel bleibt, steht in `scripts/painted_art`. Das Importwerkzeug heißt jetzt `tests/tools/art/import_temple_art.py`. Es folgen Stufe 3 und die Leistungsmessung.

## Stand
- **K65:** Die gemalten Optiken C sind in jedem Level, je Klasse wählbar ([[Charaktergrafik]]).
- **Boss-Attacken** werden 3D, in einem eigenen Auftrag ([[Boss-Design]] E3). Bis dahin bleiben sie unverändert.

## Offen (Information)
- K64 bis K67 in [[Bugs & Ideen]]. Die Hörprobe der Waldmusik steht aus (rund 5 dB leiser).
- Unversioniert liegt `FirstGame_ArtPack/audio/level1_music_concept_2026-11/` (alte Musikentwürfe). Löschen nur nach Rückfrage.
- Fremde Änderungen bleiben erhalten: Projektdatei (IDE-Sortierung), Spawner, Berichte und `QA/data`. Kein Push.
