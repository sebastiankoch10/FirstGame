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
- **Tempomessung Kontostufe 7 und 25 seit 03.12. 18:53** als eigener Prozess (`k33a7`, danach `k33a25`; unverwundbar, je Level 1). Fortschritt `%LOCALAPPDATA%\FirstGame-Tests\k33r.log` (`END` am Schluss); Berichte entstehen automatisch: `QA/data/balance-2026-12-03/k33-konto7.md`, `k33-konto25.md`. Abbrechen: Prozesse `FirstGameNativeMC`, `run_career.py` und das Skript `k33_account2.sh` beenden.
- **Keine Nachtmessung mehr (Nutzer 03.12. abends):** Lange Spielstand-Messungen erst nach K34 und neuen Leveln ([[DECISIONS]]). Teilstand des abgebrochenen `k33n1` im README des Messordners.

## Tests (03.12. abends)
- Talentbaum: feature 1155 PASS, docs PASS.
- Leistungsrunde: regression 841, boss 199, classes 151, docs, anchors PASS; Sichtprüfung `record_scene.py dragonult`. world, level, visual NOT RUN (nicht betroffen laut `qa.py --plan`).

## Offen (nur zur Information; was als Nächstes kommt, entscheidet der Nutzer)
- **Tempomessung auswerten:** die zwei Berichte in `QA/data/balance-2026-12-03/README.md` übernehmen; Anpassungen nur bei deutlichen Ausreißern (Freigabe 03.12.).
- **Spieltest:** neuer Talentbaum, neue Figuren und Effekte, Balancing T1–T4.
- **K37 Rest:** Level-up-Auswahl, Testmenü und Titelmenü im alten Stil, Übersicht der Paare im Pausemenü, HUD, Testraum.
- **K34/K35 Rest:** Minibosse als geschriebene Kämpfe, übrige Attacken in 3D, Länge der Drachenattacken.
- **Leistung:** Bosskämpfe weiter über 16,7 ms; YYC wäre der große Hebel (Entscheidung des Nutzers, braucht Visual Studio).
- **Hänger** eines Bot-Laufs (03.12.) beobachten; neue Codex-Bögen laut Auftrag.

## Bekannte Bugs / Risiken
- **GameMaker schreibt alte Fassungen zurück:** beim Öffnen „Neu laden“.
- Absturzcode 0xC0000005 der Testprogramme (Tonsystem, Ursache offen, [[Bugs & Ideen]]).
- Nicht von Claude: `.cache/` und Codex-Ordner im ArtPack liegen unversioniert; dort nichts überschreiben oder löschen.
