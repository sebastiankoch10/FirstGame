---
tags: [handoff, status]
updated: 2026-12-10
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 10.12.2026 (nachmittags)** · Rest des Spieltests 09.12. abends, ohne Codex (Nutzer: „kein codex, für diesen auftrag machst du das“; gefragt wird nur bei Konzeptbildern). Committet: Teil 1 (Elemente je Level, Eliten), K53 Kugelhagel, K55 HUD, K52 Auto-Hits als Band, danach auf Hinweis des Nutzers die alte Arkanistin entfernt (`spr_fg_mage_*`, Ordner `Arkanistin` und `Arkanistin/Fuchs` getrennt). Die Konzeptbilder zu K52–K55 hat der Nutzer nach Empfehlung entschieden ([[DECISIONS]] 10.12.).

## Stand
- **Welt:** nur 3D (`RoomMenu`, `RoomWorld3D`); Akt 1 Wald → Tempel → Versunkener Tempel ([[Level & Welten]]).
- **K52 Auto-Hits als Band ([[Klassen & Startwaffen]]):**
  - Held, Arkanistin und Waldläuferin zeigen ihre Hits, Geschossschweife und Entladungen als schmale Bänder der Samurai-Technik (`scripts/hit_bands`).
  - Farbe: Stahl ohne Element, sonst das Element des Hits. Das gilt auch für Licht und Trefferfunken.
  - Der Stern der Arkanistin fliegt sichtbar; der Pfeilregen fällt mit einem Ring auf dem Radius der Fläche.
  - Die 30 Tafeln von Codex (`spr_fx_atk_*`) und `scripts/attack_fx` sind entfernt.
- **K53** Kugelhagel ([[Kugelhagel]]) und **K55** HUD ([[UI, HUD & Menüs]]) sind fertig; die Elementkugeln werden erst mit K54 ausgegeben. Balancing: keine neuen Zahlen.

## Tests (10.12., K52)
- **Stufe 3 PASS:** docs, effects, anchors, static, regression 628, feature 1266, boss 287 (0xC0000005 beim Beenden, bekannt), level 46, visual 30, world 165.
- **Aufnahmen:** PASS für Held, Arkanistin (Feuer, 10 s) und Waldläuferin (Eis).
- **Prüfer:**
  - `qa`: Ein Fehler (`class_fx_burst` in `boss_combat` mit alter Signatur) und zwei veraltete Notizen sind behoben.
  - `visual-qa`: Behoben sind der fast ständige Ring, das Netz aus Regenringen sowie die lila Funken und Partikel der Arkanistin. Der Rest ist offen.
- **Aufräumen Arkanistin:** docs, effects, anchors, static PASS, Kompilieren PASS; die Build-Suiten sind bewusst NOT RUN, weil nur Unbenutztes entfernt wurde.
- **Simulationen:** NOT RUN.

## Als Nächstes
1. **K54 Formen und Elementkugeln:** Technik „Kern mit Schwarm“, 10 aktive und 5 passive Formen. Das ist der größte Teil und bekommt einen eigenen Plan.

## Offen (Information)
- **K52:** nicht abgenommen. Offen sind Bogen am Rand des Sektors, Stern (Start, Form, Höhe), Zerfall in Striche sowie Stahl und Eis nah beieinander ([[Bugs & Ideen]]).
- **K55:** Pixelgrößen der Symbole, Menüs weiter ×1,5. **K53:** Werte ungetestet. Der alte Schwertmeister `spr_fg_swordsman_*` (75 Sprites) ist noch unbenutzt im Projekt.
- **Wartet auf Codex** (gilt nicht für diesen Auftrag): Samurai-Combos, Symbole der Reaktionen, Morgenstern, Gegner des Versunkenen Tempels, Waldböden.
- **GameMaker:**
  - Beim Öffnen „Neu laden“ wählen.
  - `ObjectSpawner/Step_0.gml` und die Sortierung der IDE in `FirstGame.yyp` bleiben uncommittet.
  - Commits sind lokal, kein Push.
