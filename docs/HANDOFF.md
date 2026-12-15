---
tags: [handoff, status]
updated: 2026-12-15
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 15.12.2026** · K67 ist umgesetzt (drei Commits), nicht abgenommen. Kein Push.

## Für Codex: neuer Auftrag des Nutzers (15.12.2026)
- **Lies und führe aus:** `FirstGame_ArtPack/AUFTRAG_CODEX_FAEHIGKEITEN_3D_2026-12.md`. Darin: die Fähigkeiten der Ausgabe 01 mit 3D-Bausteinen aus Blender, einer kleinen Shader-Familie und Rezepten aus Daten bauen, statt Sprite-Folgen. Zuerst eine Probe mit zwei bis drei Fähigkeiten, Aufnahme und Messwerte dem Nutzer zeigen. Codex bindet selbst ein.
- Den Wortlaut hat der Nutzer Claude gegeben, weil er gerade keinen Zugriff auf Codex hatte. Claude hat ihn nur abgelegt, ohne inhaltliche Änderung. Die Kollisionen trägt Codex laut Auftrag selbst in [[DECISIONS]] ein.
- **Für den Einbau wichtig (K67):**
  - Die Weltebene ist 1920×1080 groß (`APP_W`, `APP_H`, 2 Bildpixel je Einheit, `APP_K`). Pixel-Sprites werden ungefiltert gezeichnet. Gemalte Bilder laufen über `paint_begin`/`paint_end`, Rundungen über `px_snap` ([[Rendering & Pixelraster]]).
  - Mipmaps nie je Zeichnung umschalten. Sonst lädt GameMaker die Texturseite bei jeder Zeichnung neu (gemessen 15.12.).
  - Glühen und Unschärfe laufen schon in Viertel- und Achtelgröße (`fx_post_world`).
- **Parallelarbeit:** Fremde, nicht committete Änderungen in `git status` nicht mitcommitten. Testläufe nie gleichzeitig mit Claude starten; der PC startete unter paralleler Last zweimal neu.

## K67: Stand
- Soll: [[Visuelles Leitbild & Animation]] 4.5. Plan und Ergebnis: [[Roadmap & Vertical Slice]] K67.
- **Teil 1:** Jedes Level zeichnet in 1920×1080. Das 960×540-Raster und die scharfe Ebene aus K65 sind gelöscht.
- **Teil 2:** Der Laubpavian ist die Horde des Tempels (Level 2). Die Hofbosse zeigen in jedem Kampf ihre gemalten Bilder.
- **Teil 3:** Das Probelevel ist abgebaut. Was im Spiel bleibt, steht in `scripts/painted_art`. Der Import läuft über `tests/tools/art/import_temple_art.py`.
- **Nachtrag (Nutzer „wieso? mach das“):** Truhe, Magnetkugel, Trank, Bombe und die Lichtpunkte der Elementwolken sind in jedem Level gemalt. Die Lichtpunkte werden als texturierte Stapel gezeichnet; einzeln kosteten sie rund 9 ms je Bild.
- **Tests:** Stufe 3 PASS, für den Nachtrag in einer sauberen Kopie ohne Codex' Änderungen. Leistung: `horde` PASS (Wald 28,2 ms, Tempel 28,4 ms). `rare_salvo` ist FAIL (Wald 38,3 ms mit den Lichtpunkten, Grenze 33,4 ms); vor K67 lag der Wert schon bei 38,8 ms.

## Offen (Information)
- K67: Abnahme durch den Nutzer. Die Paviane wirken weicher als die Pixelfiguren. `rare_salvo` ist über der Grenze. `qa.py` speichert Leistungsläufe zwischen, ohne die Variablen `FG_PERF_*` zu beachten. Alles in [[Bugs & Ideen]] K67.
- Boss-Attacken werden 3D, in einem eigenen Auftrag ([[Boss-Design]] E3). Bis dahin bleiben sie Pixel.
- Die Hörprobe der Waldmusik steht aus. Unversioniert liegt `FirstGame_ArtPack/audio/level1_music_concept_2026-11/`; löschen nur nach Rückfrage.
- Fremde Änderungen bleiben erhalten: Projektdatei (IDE-Sortierung), Spawner, Berichte und `QA/data`.
- GameMaker-IDE: Nach dem Öffnen bei geänderten Dateien „Neu laden“ wählen. Skripte wurden gelöscht und umbenannt.
