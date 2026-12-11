---
tags: [handoff, status]
updated: 2026-12-11
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 11.12.2026** · Spieltest-Plan K56–K62 ist fertig, alles committet. Codex hat parallel die Drachen-Konzepte und die alternativen Spielfiguren festgehalten (committet, Abschnitt unten).

## Als Nächstes (entscheidet der Nutzer)
- **Spieltest** von K56–K61 ([[Roadmap & Vertical Slice]]); Soll: [[Progression & Builds]] „Elementarbehältnisse, Elementarkonto und Fusion“.
- **K62 lesen:** [[Formen & Elemente]], besonders Abschnitt 6 (Kollisionen: Hirschgeist und Moosgolem zur Beschwörung, Sturmtotem → Donnerluchs, Seelenernte → Nachtraben, Bebenschritt passiv, Licht heilt nur in schützenden Formen). Bau als eigener Auftrag, Reihenfolge dort in Abschnitt 7.
- **Leistung:** 30 FPS fehlen in drei perf-Szenarien ([[Bugs & Ideen]] K61); nächste Hebel YYC-Compiler oder seltenere Schritte ferner Gegner.

## Parallel: Codex (10.12., committet bis `36f922102`)
- **Alternative Spielfiguren:** zwölf Entwürfe, gewählt Held C, Arkanistin mit Fuchs A, Waldläufer C, Samurai C ([[Klassen]] 2 „Zweites wählbares Aussehen“, `FirstGame_ArtPack/characters/alternativen_2026-12-10/`). Offen: Animationen, Einbau, Auswahl vor dem Lauf; keine Abnahme im Spiel.
- **Drachen-Effekte:** alle 17 Varianten gewählt ([[Boss-Design]] E2a, `2904f1e99`); Einbau offen, eigener Auftrag.

## Stand
- **K57:** Stufenaufstieg mit drei Karten, Bogen mit sieben Behältnissen und Kontosumme, Ziehmenü über dem pausierten Spiel, ein Element je Fähigkeit, 80/20, Elite-Abwurf, Elementarkonto im Spielstand.
- **K58:** Fusion nur aus zwei aktiven Fähigkeiten auf Rang 9; der Partner wirkt in `global.rx.fused` weiter. Eine Fusion nimmt kein Element.
- **K59:** Ring der Elemente an fertigen großen Knoten: sieben Kugeln mit Symbolen, je Version 500 Partikel aus dem Konto, dauerhaft (`owned`/`active` im Spielstand), umschaltbar; nicht gefundene Elemente als „?“, Meldung „Neues Element entdeckt“.
- **K60:** Talente jederzeit, auch im Lauf (Pause, T); steigt das Konto im Lauf auf, ist der Punkt sofort da (Meldung, Hinweis unten links). Die Übersicht ohne Skillen ist entfernt.
- **K61:** Rares etwa halb so viele Geschosse, höchstens 300, gebündelt gezeichnet; Raster für den Kollisionstest, Sortierung der Figuren. `horde` 41 → 26 ms, `rare_salvo` 44 → 33 ms; 30 FPS halten nur `horde` und `dragon_adds` (perf-Suite FAIL, offen in [[Bugs & Ideen]] K61).
- **K62:** Entwurf „Formen mit Identität“ in [[Formen & Elemente]]: Handschrift je Element, 105 Fassungen mit Namen, sechs neue Reaktionen; nichts gebaut.
- **Welt:** nur 3D; Akt 1 Wald → Tempel → Versunkener Tempel ([[Level & Welten]]).
- **Balancing:** neue Werte ungetestet (Behältnisse 60 und ×1,8, 80/20, Elite 3 × 6, Ring 500 wie vor K54); bestehende Zahlen unverändert.

## Tests (11.12., K61)
- **Stufe 3:** docs, effects, anchors, static PASS; regression 628, feature 1303 (neu: Rare-Muster und Obergrenze), boss 287, level 46, world 169 (neu: Raster gleich voller Suche an drei Levelstarts und nach den Toren) PASS. K60 und K59 davor ebenso PASS (K59 mit zweitem Lauf, [[Bugs & Ideen]] „Wackelnde Prüfung“).
- **perf-Suite: FAIL** (p95 über 33,4 ms in drei Szenarien): `horde` 26,3/31,6 ms (Mittel/p95) PASS, `dragon_adds` 21,6/33,1 PASS, `twins_adds` 26,9/43,5, `horde_coins` 34,2/41,5, `rare_salvo` 32,9/43,3 FAIL ([[Bugs & Ideen]] K61).
- **Prüfer `qa`:** keine Codefehler. **`visual-qa`:** Stapelreihenfolge der gebündelten Geschosse und Lücke im ausgedünnten Ring behoben (Ring bleibt ganz, kommt halb so oft); Blitz- und Arkan-Geschosse ähnlich: [[Bugs & Ideen]] K61; Aufnahmen von Blume und Spirale NOT RUN.
- **K62:** nur Doku, Suite docs PASS; keine Build-Suiten nötig.
- **Simulationen:** NOT RUN. `qa.py` mit umgeleiteter Ausgabe nur mit `PYTHONIOENCODING=utf-8`.

## Offen (Information)
- **K52–K61:** nicht abgenommen, Werte ungetestet ([[Bugs & Ideen]]). Fusionskarte: Soll letzter Platz, Ist gemischt (schon vor K54).
- **Wartet auf Codex:** Samurai-Combos, Symbole der Reaktionen (auch das kleine Blitzzeichen), Morgenstern, Gegner des Versunkenen Tempels, Waldböden.
- **GameMaker:** Beim Öffnen „Neu laden“ wählen. `ObjectSpawner/Step_0.gml` und die IDE-Sortierung in `FirstGame.yyp` bleiben uncommittet. Kein Push.
