---
tags: [handoff, status]
updated: 2026-12-10
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 10.12.2026 (abends)** · K54 Formen und Elementkugeln ist committet (Stufe 3 PASS). Danach hat der Nutzer gespielt und diktiert; der Plan dazu ist abgenickt und steht im Kanon. **Die Umsetzung läuft in einer neuen Sitzung.**

## Als Nächstes: Spieltest 10.12. abends ([[Roadmap & Vertical Slice]] K56–K62, je ein Commit)
- **Soll:** [[Progression & Builds]] „Elementarbehältnisse, Elementarkonto und Fusion“, [[Technische Architektur]] 6 (mindestens 30 FPS), [[DECISIONS]] 10.12. abends; Wünsche im Wortlaut: [[Bugs & Ideen]] 58–67.
- **Auftrag des Nutzers (10.12. abends):** alles umsetzen, ohne Rückfragen außer bei den Konzeptbildern. **Die Konzeptbilder für K57 zuerst zeigen** (je drei Fassungen auf einer echten HUD-Aufnahme, z. B. `run_native_harness.py uishot`); der Nutzer ist ab dem Start der Sitzung etwa 4 Stunden dafür erreichbar. Während er wählt, K56 bauen.
- **Reihenfolge:**
  1. K56 Ladepunkte der Samurai (von links, einer je Ladung; heute zählen beide Gruppen dieselbe Ladung in `hud_combo_draw`) und Partikel-Knöpfe im Testmenü.
  2. K57 Stufenaufstieg wieder drei Karten; Elementarbehältnisse im Kreis mit Ziehmenü; alle Elemente je Level (80/20), Eliten mit fremdem Element. **Vorher drei Konzeptbilder** (Kreis, Ziehmenü); gefragt wird nur dort.
  3. K58 Fusion wieder nur aus zwei aktiven auf Rang 9 (Fusionskarte wie vor K54).
  4. K59 Elementarkonto je Element und Ring an großen Knoten zurück (Code vor K54 im Git: Commit vor `cea2dae90`).
  5. K60 Talente jederzeit.
  6. K61 Leistung: messen (perf-Suite, Szenario Rare-Salve), Rares etwa halb so viele Geschosse, `BP_CAP` 300, gebündelt zeichnen.
  7. K62 Designentwurf „Formen mit Identität“ (alle Formen × 7 Elemente, Fantasienamen); nur Entwurf.
- **Nicht jetzt:** YYC-Compiler (Nutzer: später).

## Stand
- **Welt:** nur 3D (`RoomMenu`, `RoomWorld3D`); Akt 1 Wald → Tempel → Versunkener Tempel ([[Level & Welten]]).
- **K54 im Code:**
  - Formen als einzige Angebote, Fassungen über das erste Element.
  - Kugelschritt nach dem Stufenaufstieg, Fusion über die zweite Kugel, Knoten nur im Lauf. Diese drei Teile ersetzt K57–K59.
- **Balancing:** Werte der Formen und Kugeln ungetestet; bestehende Zahlen unverändert.

## Tests (10.12., K54)
- **Stufe 3 PASS:** docs, effects, anchors, static, regression 628, feature 1239, boss 287, level 46, visual 30, world 165.
- **Prüfer:** `qa` und `visual-qa`: Befunde behoben, Rest in [[Bugs & Ideen]] K54 (9), (10).
- **Simulationen:** NOT RUN.

## Offen (Information)
- **K54:** Fläche und Aura wie im Konzeptbild, laut visual-qa nah an Warnmarkern ([[DECISIONS]] K54 (i)); Fassungen mit alten Bildern, Klänge vorläufig.
- **K52, K53, K55:** nicht abgenommen ([[Bugs & Ideen]]). Der alte Schwertmeister `spr_fg_swordsman_*` liegt noch im Projekt.
- **Wartet auf Codex:** Samurai-Combos, Symbole der Reaktionen, Morgenstern, Gegner des Versunkenen Tempels, Waldböden.
- **GameMaker:** Beim Öffnen „Neu laden“ wählen. `ObjectSpawner/Step_0.gml` und die IDE-Sortierung in `FirstGame.yyp` bleiben uncommittet. Kein Push.
