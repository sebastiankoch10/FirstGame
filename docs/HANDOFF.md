---
tags: [handoff, status]
updated: 2026-12-10
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 10.12.2026 (abends)** · Spieltest-Plan K56–K62: K56, K57 und K58 sind committet, als Nächstes K59. Codex hat parallel die Drachen-Konzepte und die alternativen Spielfiguren festgehalten (committet, Abschnitt unten).

## Als Nächstes ([[Roadmap & Vertical Slice]] K59–K62, je ein Commit, ohne Rückfragen)
- **Soll:** [[Progression & Builds]] „Elementarbehältnisse, Elementarkonto und Fusion“, [[Technische Architektur]] 6 (mindestens 30 FPS), [[DECISIONS]] 10.12. abends; Wünsche im Wortlaut: [[Bugs & Ideen]] 58–67 (offen noch 62, 64, 65, 67).
1. **K59** Ring der Elemente an fertigen großen Knoten (500 Partikel aus dem Konto, dauerhaft, umschaltbar, Vorschau). Alter Code `git show cea2dae90~1:…`: `scripts/talent_v3` (Ring `tv3_radial_*`, Fenster, Vorrat in der Kopfzeile; der K54-Diff lässt sich umgekehrt sauber anwenden), `scripts/talents` (`talent_big_buy`, `talent_big_owned`, `talent_big_set_active`; Kriegeratem und Notwehr bleiben), `scripts/elements` (`owned`/`active` in `element_write`/`element_load`), `pause_tabs`, `title_menu`, Prüfungen in `feature_harness` und `scene_harness`. `node_els`, `talent_big_give` und die Knoten-Fusion (`rx_fused_pair` in `weapon_element_hit`) fallen weg.
2. **K60** Talente jederzeit. 3. **K61** Leistung (perf-Suite, Szenario Rare-Salve, Rares etwa halb so viele Geschosse, `BP_CAP` 300, gebündelt zeichnen). 4. **K62** Designentwurf „Formen mit Identität“. Nicht jetzt: YYC-Compiler.

## Parallel: Codex (10.12., committet bis `36f922102`)
- **Alternative Spielfiguren:** zwölf Entwürfe, gewählt Held C, Arkanistin mit Fuchs A, Waldläufer C, Samurai C ([[Klassen]] 2 „Zweites wählbares Aussehen“, `FirstGame_ArtPack/characters/alternativen_2026-12-10/`). Offen: Animationen, Einbau, Auswahl vor dem Lauf; keine Abnahme im Spiel.
- **Drachen-Effekte:** alle 17 Varianten gewählt ([[Boss-Design]] E2a, `2904f1e99`); Einbau offen, eigener Auftrag.

## Stand
- **K57:** Stufenaufstieg mit drei Karten, Bogen mit sieben Behältnissen und Kontosumme, Ziehmenü über dem pausierten Spiel, ein Element je Fähigkeit, 80/20, Elite-Abwurf, Elementarkonto im Spielstand.
- **K58:** Fusion wie vor K54 nur aus zwei aktiven Fähigkeiten auf Rang 9 (Fusionskarte, Icon aus zwei Hälften, Herkunft). Der Partner wirkt in `global.rx.fused` weiter, seine Form kommt nicht wieder ins Angebot. Eine Fusion nimmt kein Element; das Ziehmenü zeigt sie gesperrt (roter Rahmen, beide Plaketten, roter Satz).
- **Bis K59** bekommen große Knoten kein Element. **Welt:** nur 3D; Akt 1 Wald → Tempel → Versunkener Tempel ([[Level & Welten]]).
- **Balancing:** neue Werte ungetestet (Behältnisse 60 und ×1,8, 80/20, Elite 3 × 6); bestehende Zahlen unverändert.

## Tests (10.12. abends, K58)
- **Stufe 3:** docs, effects, anchors, static PASS; regression 628 PASS (Absturz 0xC0000005 beim Beenden nach vollem Ergebnis, bekannt); feature 1255 PASS; boss 287, level 46, world 165 PASS.
- **Prüfer `qa`:** Form des Partners kam wieder ins Angebot (behoben, mit Prüfung); Notwehr beschleunigt jetzt auch den Partner. **`visual-qa`:** Abdunklung schnitt die Plaketten, Sperre unklar, Umbruch der Karte zu früh (auch K57), Tooltip ohne Schatten: behoben; Rest in [[Bugs & Ideen]] K58.
- **Simulationen:** NOT RUN. `qa.py` mit umgeleiteter Ausgabe nur mit `PYTHONIOENCODING=utf-8`.

## Offen (Information)
- **K52–K58:** nicht abgenommen, Werte ungetestet ([[Bugs & Ideen]]). Fusionskarte: Soll letzter Platz, Ist gemischt (schon vor K54).
- **Wartet auf Codex:** Samurai-Combos, Symbole der Reaktionen (auch das kleine Blitzzeichen), Morgenstern, Gegner des Versunkenen Tempels, Waldböden.
- **GameMaker:** Beim Öffnen „Neu laden“ wählen. `ObjectSpawner/Step_0.gml` und die IDE-Sortierung in `FirstGame.yyp` bleiben uncommittet. Kein Push.
