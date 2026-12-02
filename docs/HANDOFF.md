---
tags: [handoff, status]
updated: 2026-12-02
agent: Claude
---
# Übergabe (wird nach jeder Aufgabe überschrieben, max. ~40 Zeilen)

**Zuletzt dran:** Claude, 01.–02.12.2026, Aufträge nach dem zweiten eigenen Spielen des Nutzers (Roadmap K13–K21) und Talentbaum-Übergabe von Codex. Davor: Codex (Talentbaum-Konzept). **Alles lokal committet, nichts gepusht.**

## Stand
- **Neu, Suiten PASS (Einzelheiten im LOG):**
  - Horde mit Zustrom und Ereignissen, schneller Anfang, Fundstücke (K13); drei Leben (K14); Angriffe in der Rolle, Boss zuerst als Ziel, Neustart im Test (K15); Testhilfen (K16).
  - Talentfenster mit Werte-Spalte und Shift-Details, Sternenkarten-Baum, Talentbaum-Editor (K17); HUD (K18).
  - Rang 6 / Haki 9, Sonnenurteil, Splitterschild, Effekt je Auto-Hit (K19); Nebel von außen (K20).
  - Zwölf Orte zum Erkunden, dünnerer Wald, Drache nach den fünf Bildern, 30 neue 8-Bit-Klänge (K21).
- **Bot-Messung des Anfangs:** Stufe 74–84 bei Minute 30 (Ziel 60–90), 9–12 bei Minute 2 (`QA/data/balance-2026-12-01/h1r0-start.md`).
- **Talentpunkte (Schätzung):** ein voller Lauf in Level 1 etwa 7 Punkte; Ende Akt 1 etwa 25, Akt 2 etwa 50, Akt 3 etwa 70–75 (Voreinstellungen 25/50/75).
- Früher: K2, K3, K7–K12 getestet; K4 Runden 0–2 und Spielstand-Simulation Akt 1 (`QA/data/balance-2026-12-01/`).

## Offen (nur zur Information; was als Nächstes kommt, entscheidet der Nutzer)
- **Entscheidungen nötig:** Auto-Hit-Anteil (a oder b, [[Roadmap & Vertical Slice]] „Offene Fragen“); Controller im Talentbaum: wo genau klappt es nicht?
- **Sichten und abnehmen:** alles vom 01.12. ist erste Fassung des Agenten (Sternenbaum, Editor, Effekte, Klänge, Drache, Orte, Grafik von Trank und Bombe).
- **Kollision gemeldet:** Werte-Spalte (Nutzerwunsch) gegen „Baum füllt die ganze Fläche“ (Konzept): Spalte einklappbar, Standard offen.
- **Balancing beobachten, keine Zahlen gedreht:**
  - Bossfokus und Haki ×1,5 auf Rang 9 könnten Bosse mit vollem Build deutlich schneller fallen lassen (Aufnahmen: In der Testszene mit dem Build von Minute 30 fällt der Drache in wenigen Sekunden; ob das neu ist, ist nicht gemessen).
  - Die längeren Drachenattacken bringen mehr Treffer je Attacke.
  - Die Erfahrung nach dem großen Sprung auf Rang 6 stellt der Nutzer nach eigenem Testen ein.
- Weiter offen von früher: Schwierigkeit von Level 1 im eigenen Spiel, K4 über alle neun Level, Regel gegen Wegtanken.
- Aufräumen: `scripts/level_layout_swamp` und `level_layout_ashfrost` gehören zu entfernten Levels.

## Bekannte Bugs / Risiken
- **GameMaker schreibt alte Fassungen zurück:** Beim Öffnen „Neu laden“ wählen; neu sind `run_lives`, `run_pickups`, `talent_tree_v4`, `ObjectRunPickup` und sechs Klänge.
- Sporadischer Absturzcode 0xC0000005 beim Beenden der Testprogramme, nach vollständigem Ergebnis als PASS gewertet.
- Die IDE meldet in `scripts/gameplay` einen Parse-Fehler bei `default: { … }` (Fehlalarm, kompiliert).
- Nicht von Claude: `.cache/` und Codex-Ordner im ArtPack liegen unversioniert; dort nichts überschreiben oder löschen.
