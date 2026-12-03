---
tags: [handoff, status]
updated: 2026-12-03
agent: Claude
---
# Übergabe (wird nach jeder Aufgabe überschrieben, max. ~40 Zeilen)

**Zuletzt dran:** Claude, 03.12.2026 abends: Talentbaum neu gestaltet (Nutzerauftrag), erste Leistungsrunde der Bosskämpfe, Tempomessung Kontostufe 7/25 nach dem Neustart des PCs (17:28) neu gestartet, Nachtmessung gestrichen (Nutzer). **Alles lokal committet, nichts gepusht.** GameMaker war offen: beim Öffnen „Neu laden“ wählen.

## Stand
- **Talentbaum** ([[Talente]], [[Progression & Builds]]): Sternbild-Baum mit Sektoren je Bereich und Ästen bis an den Feldrand, runde Medaillons mit zugeschnittenem Bild, Zierring an großen Knoten; Funktion unverändert. Aufnahmen aller Klassen: `python tests/tools/run_native_harness.py uishot`.
- **Leistung Bosskämpfe** ([[Telegraphs & Gefahrenflächen]]): gleiches Bild, weniger Rechnung; Zwillinge 23,5 → 21,8 ms, Drache 21,2 → 19,8 ms je Bild (Phase 3, 60 Gegner). Rest und YYC als Hebel: [[Bugs & Ideen]].
- **Codex-Auftrag Effekte:** Abschnitt „Nachlieferung“ in `FirstGame_ArtPack/vfx/AUFTRAG_CODEX_ATTACKEN_2026-12.md` (unbrauchbare und fehlende Bögen).
- **Bot-Messungen gestoppt (03.12. abends):** Nachtmessung gestrichen (Nutzer), Tempomessung Kontostufe 7/25 abgebrochen, weil sich das Stufentempo ändert (K41). Lange Spielstand-Messungen erst nach K34 und neuen Leveln ([[DECISIONS]]).
- **Spieltest 03.12. abends:** Absturz in der Vorschau des Knotens „Ladung“ behoben; Entscheidungen des Nutzers als Roadmap K40–K45 eingeplant.

## Tests (03.12. abends)
- Talentbaum: feature 1155 PASS, docs PASS.
- Leistungsrunde: regression 841, boss 199, classes 151, docs, anchors PASS; Sichtprüfung `record_scene.py dragonult`. world, level, visual NOT RUN (nicht betroffen laut `qa.py --plan`).

## Offen (nur zur Information; was als Nächstes kommt, entscheidet der Nutzer)
- **K40–K45** (Nutzer 03.12. abends): Waffenfarben und Samurai, Tempo und Gegner, seltene Gegner und Eliten, Glossar, Farbkonzept (drei Fassungen), Rucksack 99, Fusion-Icon, „Gabe“.
- **Spieltest:** neuer Talentbaum, neue Figuren und Effekte, Balancing T1–T4.
- **K37 Rest:** Level-up-Auswahl, Testmenü und Titelmenü im alten Stil, Übersicht der Paare im Pausemenü, HUD, Testraum.
- **K34/K35 Rest:** Minibosse als geschriebene Kämpfe, übrige Attacken in 3D, Länge der Drachenattacken.
- **Leistung:** Bosskämpfe weiter über 16,7 ms; YYC wäre der große Hebel (Entscheidung des Nutzers, braucht Visual Studio).
- **Hänger** eines Bot-Laufs (03.12.) beobachten; neue Codex-Bögen laut Auftrag.

## Bekannte Bugs / Risiken
- **GameMaker schreibt alte Fassungen zurück:** beim Öffnen „Neu laden“.
- Absturzcode 0xC0000005 der Testprogramme (Tonsystem, Ursache offen, [[Bugs & Ideen]]).
- Nicht von Claude: `.cache/` und Codex-Ordner im ArtPack liegen unversioniert; dort nichts überschreiben oder löschen.
