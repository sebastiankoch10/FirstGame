---
tags: [handoff, status]
updated: 2026-12-10
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 10.12.2026 (abends)** · Rest des Spieltests 09.12. abends ohne Codex (Nutzer: „kein codex, für diesen auftrag machst du das“; gefragt nur bei Konzeptbildern). Committet: Teil 1, K53 Kugelhagel, K55 HUD, K52 Auto-Hits als Band, Aufräumen Arkanistin und als letzter Block **K54 Formen und Elementkugeln**. Damit ist der Spieltest 09.12. abends umgesetzt ([[Roadmap & Vertical Slice]] K51–K55).

## Stand
- **Welt:** nur 3D (`RoomMenu`, `RoomWorld3D`); Akt 1 Wald → Tempel → Versunkener Tempel ([[Level & Welten]]).
- **K54 ([[Zauber & Passiva]] „Formen und Fassungen“, [[Elemente]]):**
  - Angeboten werden nur 10 aktive und 5 passive Formen (`scripts/forms`); die bisherigen Fähigkeiten sind Fassungen.
  - Volle Elementkugel → Schritt „Wohin geht X?“ nach der Karte des Stufenaufstiegs: auf eine Form (erstes Element: Fassung oder Archetyp, zweites: Fusion) oder auf einen großen Talentknoten (nur im Lauf).
  - Kein dauerhafter Elementvorrat mehr; Kriegeratem und Notwehr sind mittlere Talentknoten.
  - Technik „Kern mit Schwarm“; Bodenteile liegen im 3D-Level unter den Figuren.
- **Balancing:** Alle Werte der Formen, Archetypen und Kugeln sind erste, ungetestete Designwerte; bestehende Zahlen unverändert.

## Tests (10.12., K54)
- **Stufe 3 PASS:** docs, effects, anchors, static, regression 628, feature 1239, boss 287, level 46, visual 30, world 165 (effects nach Eintrag von `forms.fm_q` in die Ausnahmeliste erneut gelaufen).
- **Aufnahmen:** Formbögen Feuer (Stufe 6) und Stahl (Stufe 1) nach allen Korrekturen, Dunkel und Eis davor; Strahl in der Nähe, Kugelschritt (UI-Shot): PASS.
- **Prüfer:**
  - `qa`: 2 Testfehler (`world_harness`, `native_mc_harness`), Text für Erde auf Knoten, Rest in `savegame` und 5 veraltete Notizen: behoben.
  - `visual-qa`: Bodenteile über Figuren, abgeschnittene Pixelstapel, Säule im Helden, Strahl zu kurz und löchrig, Wirbel als Lichtfleck, Schritt als Block, Begleiter zu klein, Stufenzeile und Textüberlauf im Kugelschritt: behoben. Rest in [[Bugs & Ideen]] (K54 (9), (10)).
- **Simulationen:** NOT RUN (Kugeltaktung mit Bots offen).

## Offen (Information)
- **K54:**
  - Werte ungetestet.
  - Reaktionen der sechs Paare aus Wind, Erde, Licht und Dunkelheit fehlen.
  - Fassungen noch mit alten Bildern; Klänge der Formen vorläufig.
  - Fläche und Aura wie im Konzeptbild: Lesen sie sich wie Warnmarker? Bitte im Spiel prüfen ([[DECISIONS]] K54 (i)).
  - Im Testraum fehlt die Elementwahl für Formen.
- **K52, K53, K55:** nicht abgenommen, offene Punkte in [[Bugs & Ideen]]. Der alte Schwertmeister `spr_fg_swordsman_*` liegt noch unbenutzt im Projekt.
- **Wartet auf Codex** (gilt nicht für diesen Auftrag): Samurai-Combos, Symbole der Reaktionen, Morgenstern, Gegner des Versunkenen Tempels, Waldböden.
- **GameMaker:** Beim Öffnen „Neu laden“ wählen. `ObjectSpawner/Step_0.gml` und die Sortierung der IDE in `FirstGame.yyp` bleiben uncommittet. Commits sind lokal, kein Push.
