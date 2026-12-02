---
tags: [handoff, status]
updated: 2026-12-02
agent: Claude
---
# Übergabe (wird nach jeder Aufgabe überschrieben, max. ~40 Zeilen)

**Zuletzt dran:** Claude, 02.12.2026, Antworten des Nutzers auf die Fragen vom 01.12. (Roadmap K22–K28). Davor: Claude, Aufträge nach dem zweiten eigenen Spielen (K13–K21). **Alles lokal committet, nichts gepusht.**

## Stand
- **Neu 02.12.:**
  - Zoom im Talentfenster: Mausrad bzw. RT / LT um den Zeiger, bis dreifach, Ziehen verschiebt (K22).
  - Controller mit eigenem Zeiger, bewegt die Maus nicht mehr; im Talentbaum springen Stick und Steuerkreuz von Talent zu Talent (K23). Nur mit simuliertem Pad geprüft.
  - Drachen-Testlauf `record_scene.py dragonsheet`: 14 Attackenformen in je vier Momenten, vier Kampfmessungen (K24). Der Bodeneinschlag (und die Ankündigung des Feuerwirbels in Phase 1) zeigte noch eine flache Bodenfläche; entfernt. Ebenso zeigten alle Ankündigungen des Drachen noch Tönung und Risse (Kennung ging in `telegraph_draw` verloren); behoben.
  - 3D-Effekte nach dem gewählten Feuertornado (K25, K26, `scripts/hazard_depth`): Magmaeruption mit Tornado, Bodeneinschlag als Erdwelle, fliegender Flammenatem, Feuerwirbel Phase 1 als drei wandernde Tornados (ersetzt den Ring der Phase 1). Danach (K27): Schachbrett zurück, Feuerringe als Kreis-Labyrinth, Bodeneinschlag ohne Warnkreis, Bausteine auf Feuerringe, Meteore, Flügelsturm, Void. Filme beim Nutzer (`record_scene.py dragonfilm`). Andere Bosse nur auf Wunsch.
  - Drache als Ultimate-Kampf (K28, `scripts/dragon_ultimate`, [[Boss-Design]] E2): geschriebener Ablauf, Kombinationen, Kessel, Zwischenphase, Enrage; Zeitraffer beim Nutzer. Erste Fassung, Zeiten erste Werte; Schwierigkeit nicht gemessen.
- **Kampfdauer des Drachen (60-s-Messung, Schwertmeister, unverwundbar):** Aufnahme-Szene (Minute 15, keine Talente) etwa 250 s; Minute 30 ohne Talente etwa 230 s; mit 25 Talentpunkten etwa 90 s; mit allen Talenten (Standard im Testmenü) etwa 53 s. Keine Ausrüstung in allen vier.
- Früher: K13–K21 getestet (01.–02.12.); Bot-Messung des Anfangs `QA/data/balance-2026-12-01/h1r0-start.md`.

## Offen (nur zur Information; was als Nächstes kommt, entscheidet der Nutzer)
- **Entscheidungen nötig:** Auto-Hit-Anteil (a oder b, mit den Drachenzahlen neu erklärt, [[Roadmap & Vertical Slice]] „Offene Fragen“); Drachenattacken auf 10–20 s verlängern? (mehrere sind 2–9 s, [[Bugs & Ideen]]).
- **Sichten und abnehmen:** der Ultimate-Kampf des Drachen im eigenen Spiel (Kessel, Kombinationen, Enrage); Erdwelle, Flammenatem und Tornados (erste Fassung, die Erdwelle ist am wenigsten ausgereift); alles vom 01.12.; Zoom und Controller mit echtem Pad.
- **Balancing beobachten, keine Zahlen gedreht:** Talente stärken fast nur die Auto-Hits (Anteil am Drachen 6–8 % ohne, 61–62 % mit Talenten); Testmodus „Bosskampf“ rechnet mit der alten Stufenkurve; Erfahrung nach Rang 6 stellt der Nutzer ein.
- Weiter offen von früher: Schwierigkeit von Level 1 im eigenen Spiel, K4 über alle neun Level, Regel gegen Wegtanken.
- Aufräumen: `scripts/level_layout_swamp` und `level_layout_ashfrost` gehören zu entfernten Levels.

## Bekannte Bugs / Risiken
- **GameMaker schreibt alte Fassungen zurück:** Beim Öffnen „Neu laden“ wählen.
- Sporadischer Absturzcode 0xC0000005 beim Beenden der Testprogramme, nach vollständigem Ergebnis als PASS gewertet.
- Die IDE meldet in `scripts/gameplay` und `scripts/talent_v3` Parse-Fehler bei Array-Literalen (Fehlalarm, kompiliert).
- Nicht von Claude: `.cache/` und Codex-Ordner im ArtPack liegen unversioniert; dort nichts überschreiben oder löschen.
