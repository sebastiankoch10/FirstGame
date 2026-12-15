---
tags: [handoff, status]
updated: 2026-12-15
agent: Codex
---
# Übergabe

**Zuletzt dran: Codex, 15.12.2026** · Fähigkeiten, Ausgabe 01. Kein Push.

- 20 einzelne Bildentwürfe mit Galerie und Änderungsmarkierung in [[Formen & Elemente]] 1. Keine Änderung am Spiel. Nächste Ausgabe mit 20 weiteren Fähigkeiten und den vom Nutzer genannten Neuentwürfen aus Ausgabe 01.
- Claude arbeitet parallel an K67. Der bestätigte Plan folgt.

## Als Nächstes: K67 umsetzen (Plan bestätigt, ohne weitere Rückfrage)
- Soll: [[Visuelles Leitbild & Animation]] 4.5, Abschnitt „Festgelegt am 15.12.“. Plan: [[Roadmap & Vertical Slice]] K67. Gründe: [[DECISIONS]] 15.12.
- **Teil 1, Zeichenweg:** Die Technik der Probe gilt in jedem Level. Der Code dazu steht in `scripts/probe_level` (`probe_app_w/h`, `probe_texfilter`), in `render_pipeline` und in `render_fx`.
  - Die Zeichenfläche ist 1920×1080 und wird auf 1440p und 4K hochgerechnet.
  - Gelöscht werden das 960×540-Raster, das Einrasten der Kamera auf Weltpixel (`ObjectPlayer` Step) und die scharfe Ebene `scripts/fine_layer` aus K65.
  - Pixel-Sprites bleiben knackig (ungefiltert), gemalte Bilder werden gefiltert (Optiken C, `spr_probe_*`).
  - Zauberpartikel bleiben Pixelquadrate. Schadenszahlen nutzen die glatte Schrift.
  - Aufnahmen laufen in 1920×1080; das behebt [[Bugs & Ideen]] K66 (4).
  - Die Ausrüstung bleibt unverändert, sie wird separat neu gestaltet.
- **Teil 2, Inhalte der Probe:** Der Laubpavian wird die Horde des Tempels (Level 2). Die drei Hofbosse bekommen ihre Bilder aus der Probe in ihren Kämpfen.
- **Teil 3, Aufräumen:** Probelevel (Level-Index 9) und seine Sonderwege löschen. Dazu gehören die weichen Punkte, die Sperre der Arkanistin, der Pool aus sechs Fähigkeiten und `level_harness`, der zehn Level erwartet.
- Danach Stufe 3 und eine Leistungsmessung (`FG_PERF_SCN=horde,rare_salvo`). Wird es zu langsam, laufen Glühen und Unschärfe in halber Auflösung.
- Größere Umbauten am Rendering folgen [[Technische Architektur]]; R2 ist als bisherige Darstellung markiert.

## Stand
- **K66:** Der Tempel (Probe) ist eingebaut. Stufe 3 und die Leistungsmessung waren PASS ([[Level & Welten]]).
- **K65:** Die gemalten Optiken C sind in jedem Level, je Klasse wählbar ([[Charaktergrafik]]).
- **Boss-Attacken** werden 3D und kommen vom Nutzer ([[Boss-Design]] E3). Bis dahin bleiben sie unverändert.
- Der Pixel-Probebogen von Codex wird nicht eingebaut; der Auftrag zur Umzeichnung ist aufgehoben.

## Offen (Information)
- K64 bis K67 in [[Bugs & Ideen]]. Die Hörprobe der Waldmusik steht aus (rund 5 dB leiser).
- Unversioniert liegt `FirstGame_ArtPack/audio/level1_music_concept_2026-11/` (alte Musikentwürfe). Löschen nur nach Rückfrage.
- Testläufe nur einzeln, weil der PC unter paralleler Last neu startete.
- Fremde Änderungen bleiben erhalten: Projektdatei (IDE-Sortierung), Spawner, Berichte und `QA/data`. Kein Push.
