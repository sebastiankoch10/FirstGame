---
tags: [handoff, status]
updated: 2026-12-10
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 10.12.2026 (mittags)** · Rest des Spieltests 09.12. abends, ohne Codex (Nutzer: „kein codex, für diesen auftrag machst du das“; gefragt wird nur bei Konzeptbildern). Committet: Teil 1 (Elemente je Level, Eliten), K53 Kugelhagel, K55 HUD. Die Konzeptbilder zu K52–K55 hat der Nutzer entschieden, jeweils nach Empfehlung ([[DECISIONS]] 10.12.).

## Stand
- **Welt:** nur 3D (`RoomMenu`, `RoomWorld3D`); Akt 1 Wald → Tempel → Versunkener Tempel ([[Level & Welten]]).
- **K53 Kugelhagel ([[Kugelhagel]]):** ein Grundgeschoss „Perle“ für alle, Treffer nur am Kern, 0,5 s Schutzzeit, Fußvolk nach Budget.
- **K55 HUD nach Konzept A ([[UI, HUD & Menüs]]):**
  - Leiste unten mittig, Lebenskugel links, Elementkugeln rechts, Zeit oben, Karte oben rechts.
  - Gezeichnet auf dem Raster der Welt (960×540, bei 1080p 2×2 je Pixel), Symbole in 64 px. Menüs bleiben auf der GUI.
  - Die Elementkugeln füllen sich (vorläufige Werte); ausgegeben werden sie erst mit K54.
- **Noch offen aus der Wahl vom 10.12.:**
  - K52: Auto-Hits als Band wie die Samurai.
  - K54: Technik „Kern mit Schwarm“, Formenliste mit 10 aktiven und 5 passiven Formen.
- **Balancing:** keine neuen Zahlen. Die Werte des Kugelhagels und der Kugeln sind erste Schätzungen ([[Bugs & Ideen]]).

## Tests (10.12., K55)
- **Stufe 3 PASS:** docs, effects, anchors, static, regression 628, feature 1271, boss 287, level 46, world 165.
- **Prüfer:** `qa` und `visual-qa` sind gelaufen; ihre Befunde sind behoben oder offen notiert.
- **Bilder:** Die Feature-Suite speichert das HUD auch als 1080p-Bild (`hud-*-1080.png`).
- **Simulationen:** NOT RUN.

## Als Nächstes (Reihenfolge des Agenten)
1. **K52 Auto-Hits als Band** (Technik `heavy_band_mesh` / `sh_heavy_band` aus `scripts/samurai_heavy`; ersetzt die Bögen in `scripts/attack_fx`).
2. **K54 Formen und Elementkugeln:** der größte Teil, eigener Plan im Auftrag.
- Die Konzeptbilder liegen im Scratchpad der Sitzung (`k52/`, `k54/`).

## Offen (Information)
- **K55:**
  - gemischte Pixelgrößen der Symbole;
  - nicht im Bild geprüfte Zustände (volle Kugel, Schilde, lebender Boss mit Toasts);
  - Menüs weiter ×1,5 ([[Bugs & Ideen]]).
- **K53:** Werte ungetestet, kein eigener Geschosston, Bildzeit bei 600 Geschossen nicht gemessen.
- **Ruckler:** Das Schließen der Tore kostet etwa 21 ms in einem Bild. Reste des 2D-Walds: [[Bugs & Ideen]].
- **Wartet auf Codex** (gilt nicht für diesen Auftrag): Samurai-Combos, Symbole der Reaktionen, Morgenstern, Gegner des Versunkenen Tempels, Waldböden.
- **GameMaker:**
  - Beim Öffnen „Neu laden“ wählen.
  - `ObjectSpawner/Step_0.gml` (Leerzeile der IDE) und die Sortierung der IDE in `FirstGame.yyp` bleiben uncommittet.
  - Commits sind lokal, kein Push.
