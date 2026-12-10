---
tags: [handoff, status]
updated: 2026-12-10
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 10.12.2026 (tagsüber)** · Rest des Spieltests 09.12. abends, ohne Codex (Nutzer: „kein codex, für diesen auftrag machst du das“; gefragt wird nur bei Konzeptbildern). Teil 1 ist committet: Elemente je Level und Eliten mit Aufschlag. Die Konzeptbilder zu K52–K55 hat der Nutzer entschieden, jeweils nach Empfehlung ([[DECISIONS]] 10.12.).

## Stand
- **Welt:** nur 3D (`RoomMenu`, `RoomWorld3D`); Akt 1 Wald → Tempel → Versunkener Tempel ([[Level & Welten]]).
- **Elemente je Level:**
  - Wald: Feuer, Blitz, Wind.
  - Tempel: Erde, Licht.
  - Versunkener Tempel: Eis, Dunkelheit.
- **Eliten** treffen wieder mit ×1,25 und sind ×1,2 groß; die Rare-Gegner des Waldes treffen mit ihrem eigenen Schaden.
- **Gewählt (10.12.):**
  - K53: Grundgeschoss „Perle“, Mischung nach Rang.
  - K52: Auto-Hits als Band wie die Samurai.
  - K55: HUD A, Leiste mit Kugeln auf dem Raster der Welt.
  - K54: Technik „Kern mit Schwarm“ und die Formenliste (10 aktive und 5 passive Formen).
- **Balancing:** keine neuen Zahlen. Die Eliten nutzen die festgelegten ×1,25 und ×1,2, die seit 04.12. hinter einem Kommentar standen.

## Tests (10.12., Teil 1)
- **Stufe 3 PASS:** docs, static, anchors, effects, regression 628, feature 1234, boss 287, level 46, world 165.
- **Simulationen:** NOT RUN.

## Als Nächstes (Reihenfolge des Agenten)
1. **K53 Kugelhagel:**
   - Code liegt vorbereitet im Scratchpad (`bullet_patterns.gml`, `b_apply.py`).
   - Neu dazu: Perle als Sprite und Feuer des Fußvolks.
2. **K55 HUD A**, scharf bei 1080p.
3. **K52 Auto-Hits als Band.**
4. **K54 Formen und Elementkugeln:** der größte Teil, eigener Plan im Auftrag.
- Die Konzeptbilder liegen im Scratchpad der Sitzung (`k52/`, `k53/`, `k54/`, `k55/`).

## Offen (Information)
- **Ruckler:** Das Schließen der Tore kostet etwa 21 ms in einem Bild ([[Bugs & Ideen]]).
- **Reste des 2D-Walds; Spieler im Gedränge verdeckt:** [[Bugs & Ideen]].
- **Wartet auf Codex** (gilt nicht für diesen Auftrag): Samurai-Combos, Symbole der Reaktionen, Morgenstern, Gegner des Versunkenen Tempels, Waldböden.
- **GameMaker:**
  - Beim Öffnen „Neu laden“ wählen.
  - `ObjectSpawner/Step_0.gml` (Leerzeile der IDE) und die Sortierung der IDE in `FirstGame.yyp` bleiben uncommittet.
  - Commits sind lokal, kein Push.
