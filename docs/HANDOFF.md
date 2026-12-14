---
tags: [handoff, status]
updated: 2026-12-14
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 14.12.2026** · K65, neue Figuren in jedem Level. Danach folgt K66, der Einbau des Tempels (Probe).

## Stand
- **K65 (Claude):** Die gemalten Aussehen C erscheinen in jedem Level. Je Klasse ist das Aussehen wählbar, das neue ist voreingestellt ([[Spielstände & Titelmenü]]). Gemalte Figuren laufen auf einer eigenen scharfen Ebene in Ausgabeauflösung, nie im alten 960×540-Raster ([[Rendering & Pixelraster]], [[Charaktergrafik]]). Arkanistin A und Fuchs bleiben Pixelbilder im Raster. Der Morgenstern hängt mit Kettenphysik an der Hand (reines Aussehen). Import: `tests/tools/characters/import_alternates.py` mit 533 Sprites.
- **Waldmusik (Claude):** „Mondpilzpfad“, ab Minute 25 „Das Tor im Nebel“. Die Hörprobe steht aus; die Musik ist rund 5 dB leiser als vorher ([[Audio]]).
- **K66 (Codex):** Alle fünf Grafiklieferungen für den Tempel liegen bereit. Kleinteile, Laubpavian (Entwurf 02), Seidenkönigin, Glasheilige und Aschebraut sind in der [Vorschau](../FirstGame_ArtPack/probe_tempel_2026-12/vorschau.html) und den [Lieferdaten](../FirstGame_ArtPack/probe_tempel_2026-12/lieferung.json) zu finden. Claude baut ein. Plan: [[Roadmap & Vertical Slice]] K66.

## Übergabe für den Einbau (K66)
- `FirstGame_ArtPack/probe_tempel_2026-12/README.md` erläutert die Zuordnung:
  - Maßstab 0,5.
  - Monster haben fünf gezeichnete Richtungen; die rechte Seite wird gespiegelt. Der Schlagkontakt liegt in Bild 04.
  - Jeder Boss hat vier Hauptposen, vier Übergänge, vier Teile und vier Effektstücke mit je drei Ebenen.
  - Zeiten und Trefferflächen bleiben beim Spiel.
- Die Lieferung prüft `python tests/tools/art/temple_delivery.py --check-export`.

## Prüfstand
- **K65:**
  - Kompilieren PASS. `visual` PASS mit 41 Prüfungen.
  - Kampfaufnahme mit dem Schwertkämpfer PASS: 150 Bilder, 5 Ketten.
  - Prüfer `qa`: keine belegbaren Fehler.
  - Stufe 3 PASS (alle Suiten).
  - `visual-qa`: kein harter Befund. Zwei unklare Punkte zu Schatten und Licht stehen in [[Bugs & Ideen]].
  - Persönliche Abnahme offen.
- **K66-Lieferung:** Formatprüfung PASS mit 438 RGBA-Bildern in 63 Folgen. Spieltests NOT RUN.

## Offen (Information)
- K65: die Punkte (1) bis (6) in [[Bugs & Ideen]]. Den Morgenstern als eigene Spielweise gibt es noch nicht (Punkt 34).
- Der Rechner startete unter paralleler Testlast zweimal neu. Testläufe nur einzeln.
- Fremde Änderungen an Projektdatei (IDE-Sortierung), Spawner, Berichten und `QA/data` bleiben erhalten. Kein Push.
