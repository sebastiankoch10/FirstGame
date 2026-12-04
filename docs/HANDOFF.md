---
tags: [handoff, status]
updated: 2026-12-04
agent: Claude
---
# Übergabe (wird nach jeder Aufgabe überschrieben, max. ~40 Zeilen)

**Zuletzt dran:** Claude, 04.12.2026: K46 Technikbuch als Nachschlagewerk [[Techniken & Farben]] (Grundtechniken, Bausteine, Farben, Attacke → Techniken, Bilder aus dem Spiel), Farbwahl an Techniken als ein Vergleichsbild, Regeln nachgezogen (4 + 4 Plätze, Seltenheit, Octopath als Qualitätsrichtung). Davor Codex, 04.12.: Technikbuch-Auftrag übernommen, zwei Flug-Formatversuche FAIL. **Halt: Wahl der Fassung A/B/C durch den Nutzer.** GameMaker: bei externen Änderungen „Neu laden“ wählen.

## Stand
- **Regelwerk** in [[Visuelles Leitbild & Animation]] 8; Technikbuch (Namen, Format, Stufen 1/6/9) dort und im Auftrag an Codex; das Nachschlagewerk mit Bewertung „heute“ je Technik und allen Attacken ist [[Techniken & Farben]] (ersetzt die Tabelle in 8.9).
- **Technische Grundlage** ([[Licht, Wetter & Effekte]]): zentrale Farben `scripts/style_colors` mit drei Fassungen (`global.style_version_id`, bis zur Wahl B), Seite des Zeichendurchgangs (`style_side_set`), Nachfärben der Codex-Bögen über `sh_fx_ramp`, weiches Licht.
- **Farbwahl:** `FirstGame_ArtPack/vfx/stil_2026-12/tafeln/K46_Farbwahl_Techniken.jpg` (Aufnahmen `record_scene.py styleplate --element 2 --element2 2 --hits 6` und `styleboss`): Rampen und Akzente, dazu Flug, Einschlag, Kette, Welle/Ring, Sog, Schlagbogen und Strahl feindlich in A/B/C nebeneinander. Die drei Tafeln vom 03.12. sind gelöscht (Git-Historie).
- **Codex:** Auftrag `FirstGame_ArtPack/vfx/AUFTRAG_CODEX_STILREGELWERK_2026-12.md`. Seit dem 04.12. vormittags produziert Codex die Serie mit Python-Aufbereitung (`tests/tools/vfx/prepare_technique_book.py`, `prepare_technique_figures.py`; Ordner `vfx/stil_2026-12/techniken|bausteine|formen/`), Stand beim Commit von Claude unversioniert und nicht von Claude geprüft; kein Einbau. In [[Techniken & Farben]] steht bis zur Lieferung „Referenz von Codex: ausstehend“.

## Nach der Wahl (ohne weiteren Halt)
- `global.style_version_id` auf die Wahl setzen, die anderen Fassungen entfernen, 8.2, [[Techniken & Farben]] 4 und DECISIONS eintragen.
- Block 1 Licht und Grundlagen, dann Block 2–5: schwache Effekte aus Techniken neu zusammensetzen (Liste in [[Bugs & Ideen]]); Formen nur mit Codex-Bögen, sonst bleibt die bisherige Darstellung. Nach jedem Block Aufnahmen, Prüfliste 3a, `qa.py`, Commit, HANDOFF.

## Tests (04.12.)
- Aufnahmen `techbook`, `techboss`, `styleplate`, `styleboss` PASS. `qa.py` Stufe 2: docs, anchors PASS, regression 841 PASS, feature 1165 PASS.
- Codex, 04.12.: docs PASS; Flug-Formatversuche FAIL; Einbau NOT RUN.

## Offen (nur zur Information; was als Nächstes kommt, entscheidet der Nutzer)
- **Vorschläge zum Technikbuch:** Baustein „Nachbild“; eigene Rampe für Wind (teilt heute Grün mit dem Gift) ([[Bugs & Ideen]]).
- **Nicht aufgenommen:** neue Fähigkeiten, Passiva außer drei, Reaktionen, Behemoth, Zwillinge, Minibosse, Gegner („nicht geprüft“ in [[Techniken & Farben]] 5).
- **K42** (nach K46), **K43** Glossar; Klassenunterschied im Tempo; Warnungen im Test aus; alter Name „Schwertmeister“ in Dokumenten; Fusionspartner verliert Rang 9; Spieltest K40, K41, K45; K37-, K34/K35-Rest; Leistung der Bosskämpfe.

## Bekannte Bugs / Risiken
- **GameMaker schreibt alte Fassungen zurück:** beim Öffnen „Neu laden“.
- Absturzcode 0xC0000005 der Testprogramme (Tonsystem, Ursache offen, [[Bugs & Ideen]]).
- Nicht von Claude: `.cache/` und Codex-Ordner im ArtPack (darunter `vfx/stil_2026-12/techniken/`) liegen unversioniert; dort nichts überschreiben oder löschen.
