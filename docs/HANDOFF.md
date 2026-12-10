---
tags: [handoff, status]
updated: 2026-12-10
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 10.12.2026 (tagsüber)** · Rest des Spieltests 09.12. abends, ohne Codex (Nutzer: „kein codex, für diesen auftrag machst du das“; gefragt wird nur bei Konzeptbildern). Committet: Teil 1 (Elemente je Level, Eliten) und K53 Kugelhagel. Die Konzeptbilder zu K52–K55 hat der Nutzer entschieden, jeweils nach Empfehlung ([[DECISIONS]] 10.12.).

## Stand
- **Welt:** nur 3D (`RoomMenu`, `RoomWorld3D`); Akt 1 Wald → Tempel → Versunkener Tempel ([[Level & Welten]]).
- **K53 Kugelhagel ([[Kugelhagel]]):**
  - Jedes feindliche Geschoss ist die „Perle“, auch bei Bossen und beim Drachen.
  - Alle fliegen in Kernhöhe und treffen nur den Kern; im Sprung zählt die Säule. Danach gilt eine Schutzzeit von 0,5 s.
  - Das Fußvolk feuert nach einem Budget, Eliten und Rare-Gegner schießen große Muster.
- **Gewählt (10.12.):**
  - K52: Auto-Hits als Band wie die Samurai.
  - K55: HUD A, Leiste mit Kugeln auf dem Raster der Welt.
  - K54: Technik „Kern mit Schwarm“, Formenliste mit 10 aktiven und 5 passiven Formen.
- **Balancing:** keine neuen Zahlen. Die Werte des Kugelhagels sind erste Designwerte ([[Bugs & Ideen]] K53).

## Tests (10.12., K53)
- **Stufe 3 PASS:** docs, effects, anchors, static, regression 628, feature 1262, boss 287, level 46, visual 30, world 165.
- **Prüfer:** `qa` und `visual-qa` sind gelaufen; ihre Befunde sind behoben oder offen notiert.
- **Simulationen:** NOT RUN.

## Als Nächstes (Reihenfolge des Agenten)
1. **K55 HUD A**, scharf bei 1080p. Die Entwürfe liegen im Scratchpad der Sitzung (`k55_*.gml`, `k55_apply.py`, `k55_tests.py`).
2. **K52 Auto-Hits als Band** (Technik `heavy_band_mesh` / `sh_heavy_band`).
3. **K54 Formen und Elementkugeln:** der größte Teil, eigener Plan im Auftrag.
- Die Konzeptbilder liegen im Scratchpad der Sitzung (`k52/`, `k53/`, `k54/`, `k55/`).

## Offen (Information)
- **K53:** Werte ungetestet, kein eigener Geschosston, Bildzeit bei 600 Geschossen nicht gemessen, Farbnähe der Familie Arkan ([[Bugs & Ideen]]).
- **Ruckler:** Das Schließen der Tore kostet etwa 21 ms in einem Bild.
- **Reste des 2D-Walds; Spieler im Gedränge verdeckt:** [[Bugs & Ideen]].
- **Wartet auf Codex** (gilt nicht für diesen Auftrag): Samurai-Combos, Symbole der Reaktionen, Morgenstern, Gegner des Versunkenen Tempels, Waldböden.
- **GameMaker:**
  - Beim Öffnen „Neu laden“ wählen.
  - `ObjectSpawner/Step_0.gml` (Leerzeile der IDE) und die Sortierung der IDE in `FirstGame.yyp` bleiben uncommittet.
  - Commits sind lokal, kein Push.
