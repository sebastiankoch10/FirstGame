---
tags: [handoff, status]
updated: 2026-11-28
agent: Claude
---
# Übergabe (wird nach jeder Aufgabe überschrieben, max. ~40 Zeilen)

**Zuletzt dran:** Claude, 2026-11-28. Auftrag „Große Gameplay-, Progression-, Welt- und Kampfsystem-Überarbeitung“. Plan und Status je Schritt: [[Roadmap & Vertical Slice]] Abschnitt 6 (Ü1–Ü10). **Ü1–Ü6, Bewegungstalente (Ü8) und Elementarkugeln (Ü9) umgesetzt und lokal committet; laut Auftrag nicht gepusht.** Ü7 (drei aktive Fähigkeiten per Taste, neue Passiva, Begleiter) und Ü10 (Balancing, Bots) sind nicht begonnen.

## Stand
- **Boss-Zeitplan, alle Level:** Minibosse Minute 5/15/25 (Waldwächter, Runenwächter, Dornenhüter; eigene Angriffssätze und abgeleitete Modelle), Hauptbosse Minute 10/20/30 mit 3/6/9 Fähigkeiten nach Begegnung ([[Bosse]]). Wald: Der Übergang beginnt mit dem Tod des Minibosses der Minute 25.
- **Bossattacken:** Ursprung am Körper (`bv2_anchor`: Drachenstrahl am Maul, Giftatem), gezielt gekürzte Vorläufe und Pausen, dichterer Feuerstrahl ([[Boss-Design]] H3).
- **Elementarpartikel statt Münzen** ([[Elemente]]): Erfahrung wie bisher plus dauerhafter Bestand je Element; Gegner zerfallen nach Körpertyp, Bosse in große Partikel; Bestand im HUD.
- **Große Talentknoten** ([[Talente]]): je Klasse ein Waffenkern mit Elementarversionen (Glut, Frost, Sturm), einmal mit Partikeln erworben, frei wechselbar; sie verändern den Auto-Hit. Elementarkugeln und zwei Bewegungstalente im Charaktermenü.
- **Ausprobieren:** Hauptmenü → Testmodus → Freie Szene (startet mit 5.000 Partikeln je Element): Taste T, großer Knoten unten rechts im Klassenbaum, Kugel darunter anklicken. Boss-Testmodus: Minute 30 = alle neun Fähigkeiten; alle drei Minibosse wählbar.
- **Tests 28.11.:** Regression 811, Feature 354, Boss 199, Level 198, Klassen 151, Welt 75, docs, anchors, static PASS. Visual-Suite und `perf` nicht gelaufen; keine visual-qa-Runde (Aufnahmen nur selbst gesichtet).

## Offen (nur zur Information, nicht ungefragt abarbeiten)
- **Entscheidungen des Nutzers für Ü7:** Umfang des Pools aktiver Fähigkeiten, Tastenbelegung, Zahl der Passiv-Plätze, Verbleib der 18 Werte-Passiva, Level-up-Takt bei weniger Wahlen ([[Progression & Builds]] „Offene Fragen“).
- Alle neuen Zahlen sind ungetestete Designwerte: Leben der Minibosse, gekürzte Boss-Zeiten, Kosten 500 je Version, Bossmengen, Werte der drei Kerne, Bewegungstalente.
- Kein Spieltest in Echtzeit. Die Kämpfe der Minibosse sind nur über Zeitplan und Spawn geprüft.
- Bot-Simulationen kennen weder Zeitplan-Stufen (Minute 15 hat dort jetzt 3 Fähigkeiten) noch das Elementarsystem ([[Bugs & Ideen]]).
- Aus früheren Aufträgen: übrige Bosse mit Markerwarnungen, eigene Miniboss-Grafik, neue Figurengrafik BLOCKED.

## Bekannte Bugs / Risiken
- GML: Instanz-IDs sind Referenzen, keine Zahlen (`id mod 6` bricht zur Laufzeit ab, 28.11.). Ein `//`-Kommentar in einer Einzeilen-Anweisung schluckt den Rest der Zeile; lokale Variablen nicht doppelt benennen. Nach jeder Änderung `compile_check.py`.
- `qa.py` mit umgeleiteter Ausgabe braucht `PYTHONIOENCODING=utf-8` (sonst Absturz bei Umlauten im Ergebnistext).
- `record_scene` nie parallel starten; der Cleaner behält nur 6 Szenen-Läufe.
