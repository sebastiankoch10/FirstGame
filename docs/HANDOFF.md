---
tags: [handoff, status]
updated: 2026-12-11
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 11.12.2026** · Spieltest-Plan K56–K62: K56 bis K59 sind committet, als Nächstes K60. Codex hat parallel die Drachen-Konzepte und die alternativen Spielfiguren festgehalten (committet, Abschnitt unten).

## Als Nächstes ([[Roadmap & Vertical Slice]] K60–K62, je ein Commit, ohne Rückfragen)
- **Soll:** [[Progression & Builds]] „Elementarbehältnisse, Elementarkonto und Fusion“, [[Technische Architektur]] 6 (mindestens 30 FPS), [[DECISIONS]] 10.12. abends; Wünsche im Wortlaut: [[Bugs & Ideen]] 58–67 (offen noch 64, 65, 67).
1. **K60** Talente jederzeit verteilen und zurücksetzen, auch im Lauf: `talent_edit_allowed()` in `scripts/talents`; Hinweise „nur im Titelmenü“ in `talent_v3` (`tv3_note`, Fenster) und `title_menu`; Prüfungen „im Lauf nur Übersicht“ in `feature_harness` umdrehen. Damit kauft man auch Ring-Versionen im Lauf.
2. **K61** Leistung (perf-Suite, Szenario Rare-Salve, Rares etwa halb so viele Geschosse, `BP_CAP` 300, gebündelt zeichnen). 3. **K62** Designentwurf „Formen mit Identität“. Nicht jetzt: YYC-Compiler.

## Parallel: Codex (10.12., committet bis `36f922102`)
- **Alternative Spielfiguren:** zwölf Entwürfe, gewählt Held C, Arkanistin mit Fuchs A, Waldläufer C, Samurai C ([[Klassen]] 2 „Zweites wählbares Aussehen“, `FirstGame_ArtPack/characters/alternativen_2026-12-10/`). Offen: Animationen, Einbau, Auswahl vor dem Lauf; keine Abnahme im Spiel.
- **Drachen-Effekte:** alle 17 Varianten gewählt ([[Boss-Design]] E2a, `2904f1e99`); Einbau offen, eigener Auftrag.

## Stand
- **K57:** Stufenaufstieg mit drei Karten, Bogen mit sieben Behältnissen und Kontosumme, Ziehmenü über dem pausierten Spiel, ein Element je Fähigkeit, 80/20, Elite-Abwurf, Elementarkonto im Spielstand.
- **K58:** Fusion nur aus zwei aktiven Fähigkeiten auf Rang 9; der Partner wirkt in `global.rx.fused` weiter. Eine Fusion nimmt kein Element.
- **K59:** Ring der Elemente an fertigen großen Knoten: sieben Kugeln mit Symbolen, je Version 500 Partikel aus dem Konto, dauerhaft (`owned`/`active` im Spielstand), umschaltbar; nicht gefundene Elemente als „?“, Meldung „Neues Element entdeckt“. Bis K60 nur im Titelmenü kaufbar.
- **Welt:** nur 3D; Akt 1 Wald → Tempel → Versunkener Tempel ([[Level & Welten]]).
- **Balancing:** neue Werte ungetestet (Behältnisse 60 und ×1,8, 80/20, Elite 3 × 6, Ring 500 wie vor K54); bestehende Zahlen unverändert.

## Tests (11.12., K59)
- **Stufe 3:** docs, effects, anchors, static PASS; regression 628 PASS; feature 1303 FAIL im ersten Lauf (nur die Rutsch-Prüfung des Schwertkämpfers, „counted 10“, ohne Bezug zu K59), im zweiten Lauf PASS; boss 287, level 46 PASS; world 165 PASS (im zweiten Lauf, der erste wurde vom Sitzungsende abgebrochen).
- **Prüfer `qa`:** keine Codefehler; Systemnotiz Elemente nachgezogen. **`visual-qa`:** gleiche Kristalle, schwache Markierung von erworben/aktiv, Speichen über dem Knoten, Kontrast des Hinweises: behoben; Rest in [[Bugs & Ideen]] K59. Dazu selbst gefunden: Absturz der Trefferdetails ab Element 3 (behoben, mit Prüfung).
- **Simulationen:** NOT RUN. `qa.py` mit umgeleiteter Ausgabe nur mit `PYTHONIOENCODING=utf-8`.

## Offen (Information)
- **K52–K59:** nicht abgenommen, Werte ungetestet ([[Bugs & Ideen]]). Fusionskarte: Soll letzter Platz, Ist gemischt (schon vor K54).
- **Wartet auf Codex:** Samurai-Combos, Symbole der Reaktionen (auch das kleine Blitzzeichen), Morgenstern, Gegner des Versunkenen Tempels, Waldböden.
- **GameMaker:** Beim Öffnen „Neu laden“ wählen. `ObjectSpawner/Step_0.gml` und die IDE-Sortierung in `FirstGame.yyp` bleiben uncommittet. Kein Push.
