---
tags: [handoff, status]
updated: 2026-12-02
agent: Claude
---
# Übergabe (wird nach jeder Aufgabe überschrieben, max. ~40 Zeilen)

**Zuletzt dran:** Claude, 02.12.2026, Testraum (K29) und drei Restpunkte (volle QA, Talentvorschau, Aufräumen Sumpf/Aschenfrost). Davor: Antworten des Nutzers K22–K28. **Alles lokal committet, nichts gepusht.**

## Stand
- **Neu 02.12. (zuletzt):**
  - **Testraum** (Testmenü → Modus „Testraum“, [[Boss-Testmodus]]): Wald mit stillstehender Zeit, Trainingspuppe (stirbt nie, Schaden je Sekunde, Gesamt, größter Treffer), Menü auf P (Controller: View) mit Stufe ±, Talentpunkten ohne Grenze, allen 6 + 6 Fähigkeiten auf Rang 0–9, Ausrüstung, Spielminute, Monster (acht Arten, 1/5/20) und allen sechs Bossen. Feature-Suite prüft ihn (21 Prüfungen).
  - Talentvorschau wählt die Ecke, die Karte und Elementring frei lässt; Hinweise in der Karte brechen um (lief vorher über den Rand).
  - Aufgeräumt: Generatoren von Sumpf und Aschenfrost (`build_level.py` u. a.) und die Klänge `amb_fg_swamp` / `amb_fg_ruins` entfernt (Quellen bleiben in `Audio/Ambience/`). Die Layout-Skripte waren schon am 29.11. gelöscht; die Übergabe war veraltet.
- Früher am 02.12.: Zoom und Controller im Talentbaum (K22, K23), Drachen-Testlauf (K24), 3D-Effekte des Drachen (K25–K27), Drache als Ultimate-Kampf (K28, [[Boss-Design]] E2).
- **Kampfdauer des Drachen (60-s-Messung, Schwertmeister, unverwundbar):** Minute 15 ohne Talente etwa 250 s; Minute 30 ohne Talente etwa 230 s; 25 Talentpunkte etwa 90 s; alle Talente etwa 53 s. Keine Ausrüstung.

## Tests (02.12., Endstand)
- docs, regression 829, feature 1068: PASS auf dem Endstand.
- anchors, static, boss 199, level 48, classes 151, visual 30, world 100: PASS auf dem Stand vor zwei reinen Zeichenänderungen (Talentkarte, Testmenü), die diese Suiten nicht berühren.

## Offen (nur zur Information; was als Nächstes kommt, entscheidet der Nutzer)
- **Entscheidungen nötig:** Auto-Hit-Anteil (a oder b, [[Roadmap & Vertical Slice]] „Offene Fragen“); Drachenattacken auf 10–20 s verlängern? ([[Bugs & Ideen]]).
- **Sichten und abnehmen:** Testraum im eigenen Spiel; Ultimate-Kampf des Drachen; Erdwelle, Flammenatem, Tornados (Erdwelle am wenigsten ausgereift); alles vom 01.12.; Zoom und Controller mit echtem Pad.
- **Generierte Kunst der entfernten Level** liegt noch im ArtPack (`environment/level_swamp`, `environment/level_ashfrost`, `enemies/level_enemies`, zusammen 245 Dateien). Nicht gelöscht (Regel: keine Originalassets löschen); entfernen nur auf Wunsch.
- **Balancing beobachten, keine Zahlen gedreht:** Talente stärken fast nur die Auto-Hits; Testmodus „Bosskampf“ rechnet mit der alten Stufenkurve; Erfahrung nach Rang 6 stellt der Nutzer ein.
- Weiter offen von früher: Schwierigkeit von Level 1 im eigenen Spiel, K4 über alle neun Level, Regel gegen Wegtanken.

## Bekannte Bugs / Risiken
- **GameMaker schreibt alte Fassungen zurück:** Beim Öffnen „Neu laden“ wählen (diesmal neue Ressource `scripts/test_room`, zwei entfernte Klänge).
- Sporadischer Absturzcode 0xC0000005 beim Beenden der Testprogramme, nach vollständigem Ergebnis als PASS gewertet.
- Die IDE meldet in `scripts/gameplay` und `scripts/talent_v3` Parse-Fehler bei Array-Literalen (Fehlalarm, kompiliert).
- Nicht von Claude: `.cache/` und Codex-Ordner im ArtPack liegen unversioniert; dort nichts überschreiben oder löschen.
