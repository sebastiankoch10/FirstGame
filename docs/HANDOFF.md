---
tags: [handoff, status]
updated: 2026-11-27
agent: Claude
---
# Übergabe (wird nach jeder Aufgabe überschrieben, max. ~40 Zeilen)

**Zuletzt dran:** Claude, 2026-11-27. Auftrag „Prototyp Dynamic World Progression“ (nur Level 1, Wald) mit Ergänzung des Nutzers: drei Hauptbosse (Minute 10, 20, 30), ab Minute 25 Übergang zum Tempel, nach dem Endboss endet das Level. **Umgesetzt, lokal committet, laut Auftrag nicht gepusht.**

## Stand
- **Weltverlauf des Walds** (`scripts/world_progression`, Soll in [[Kampf & Begegnungen]] 10, Ist in [[Level & Welten]]):
  - Offene Phase unverändert bis Minute 25. Dann schließt sich der Wald als schrumpfendes Tal um den Weg zum Tempelhof; Dickicht entsteht nur außerhalb des Bildes.
  - Dornenfront mit angekündigten Ausbrüchen (gemeinsame `bv2`-Gefahr `env_thorns`), Pfeil und Feuerschalen zum Bogentor.
  - Tempelhof im selben Raum (Ruinen-Bausatz `tests/tools/levels/forest_ruin.py`, Texturgruppe `Level_Ruin`). Endboss erwacht ab Minute 30 beim Betreten; danach Abschluss-Bildschirm „Wald bezwungen“.
- **Boss-Zeitplan:** je Level in `level_definitions` (`boss_times`); Wald 60/180/600/1200/1800 s, der letzte Slot gehört dem Weltverlauf. Sumpf und Aschenfrost unverändert.
- **Ausprobieren:** Hauptmenü → Testmodus → Freie Szene → Level Wald, Spielminute 25 (Übergang sofort) oder 30 (Endboss freigeschaltet). Im Test F11 = Minute 25, F12 = Minute 30.
- **Tests 27.11.:** neue Suite `world` 74 Prüfungen PASS; Regression 811, Feature 219, Boss 190, Level 180, Klassen 151, Visual 77, docs, anchors, static PASS. visual-qa: eine Runde, Fairness-Befunde umgesetzt und in Aufnahmen kontrolliert.

## Offen (nur zur Information, nicht ungefragt abarbeiten)
- **Entscheidung des Nutzers:** Fähigkeiten der drei Wald-Bosse folgen der Spielminute (6, 9, 9); Vorschlag 3, 6, 9 nach Begegnung.
- Kein Spieltest in Echtzeit; Tempo des Tals, Dornenschaden (6 %) und Front sind ungetestete Designwerte. Bosse wurden im Hof nur gestartet, nicht ausgekämpft.
- Sumpf und Aschenfrost ohne Weltverlauf; abschnittsweise Generierung und eigenes Ruinen-Level nicht umgesetzt; Bot-Simulationen kennen den Übergang nicht.
- Bausatz nicht künstlerisch abgenommen; gemischte Maßstäbe (Bogen 1,9-fach) und gerade Pflasterkanten laut visual-qa ([[Bugs & Ideen]]).
- Aus früheren Aufträgen: übrige Bosse mit Markerwarnungen, Drachen-Restpunkte, Münz-Stresstest, neue Figurengrafik BLOCKED.

## Bekannte Bugs / Risiken
- **Fremde Änderungen:** `objects/ObjectCoin/*` (3 Dateien) sind uncommittet und nicht von Claude; nicht angefasst, nicht mitcommittet. Die Testläufe liefen mit ihnen.
- GML: Ein `//`-Kommentar in einer Einzeilen-Anweisung schluckt den Rest der Zeile; lokale Variablen nicht doppelt benennen (`v` in `dwp_cells_step`, Absturz am 27.11.). Nach jeder Änderung `compile_check.py`.
- `record_scene` nie parallel starten; der Cleaner behält nur 6 Szenen-Läufe.
