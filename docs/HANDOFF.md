---
tags: [handoff, status]
updated: 2026-11-29
agent: Claude
---
# Übergabe (wird nach jeder Aufgabe überschrieben, max. ~40 Zeilen)

**Zuletzt dran:** Claude, 2026-11-29. Drei Aufträge des Tages: (1) Spielerfiguren von Codex, (2) Boss-Figuren von Codex, Drache grün, (3) Menü von Codex mit Auto-Hit-Pfad, Zauber-Spezialisierung, Fundorten, Zielen und Weltkarte. **Alles lokal committet, nichts gepusht** (Vorgabe des Nutzers vom 28.11.).

## Stand
- **Menü (Stil von Codex, `FirstGame_ArtPack/ui/menu_style_tests_2026-11/`):** Escape öffnet die Reiter Status, Ausrüstung, Zauber, Talente, Optionen mit Knopfleiste unten; T öffnet den Reiter Talente, Tab die Weltkarte ([[UI, HUD & Menüs]], [[Weltkarte & Laufziele]]).
- **Auto-Hit-Pfad (Nutzerentscheidung „Hit 1 frei, 2–4 kaufen“):** je 1 Talentpunkt, nacheinander; Glied 4 öffnet den Elementarknoten. „Arkanes Wissen“ aus den Entwürfen gibt es nicht ([[Talente]], [[Klassen & Startwaffen]]).
- **Zauber-Spezialisierung:** gelernte Zauber nehmen ein gefundenes Element an (300 Partikel, Platzhalter) ([[Zauber & Passiva]]).
- **Fundorte und Ziele je Run:** 2 Truhen, 1 Ruine, 1 Elitewächter, Nebel, 2 optionale Ziele mit Talentpunkt; nicht in Review, Bosstest und Testkopien.
- **Testmodus „Run ab Minute X“** gab es schon (Startminute 24 voreingestellt); Fundorte und Ziele laufen dort mit.
- **Tests 29.11. (nach dem Menü-Umbau):** Feature 600, Regression 820, Boss 199, Klassen 151, Sichtprüfung 23, Welt 89, Review 23, docs, anchors, static PASS; Level 201 PASS in der Wiederholung (erster Lauf 2 FAIL am Konstrukt, [[Bugs & Ideen]]). Kein Spieltest in Echtzeit durch den Agenten; `perf` und Simulationen NOT RUN.

## Offen (nur zur Information, nicht ungefragt abarbeiten)
- **Menü:** Fragen in [[Roadmap & Vertical Slice]] 6 (eine oder mehrere Spezialisierungen je Zauber, eigene Talentvorschau, Ringplatz, Fundorte je Level, schwächerer Start mit einem Glied). Titelmenü und Level-up-Auswahl im alten Stil. Entdecken der Orte und Zielbelohnung nicht automatisch getestet; Kette mit weniger Gliedern im Spiel nicht gesichtet.
- **Boss-Figuren:** Behemoth gröber als die Welt (2 × 2 Pixel); Minibosse ohne eigene Figur ([[Bugs & Ideen]]).
- **Spielfiguren:** Ausweichstufen nur im ArtPack; kein Waffenleuchten für die neuen Figuren. Künstlerische Abnahme durch den Nutzer.
- **Entscheidungen des Nutzers** (Roadmap 6): abgeschaltete 12 + 18 Fähigkeiten; alte Berichte; Waffenfortschritt; Karte „Build vollständig“; Fähigkeiten der Bosse bei fester Reihenfolge, Berührung im Sprung, Ruckeln am Run-Start.
- **Balancing (Ü10):** alle Zahlen der Aufträge vom 28. und 29.11. sind ungetestete Design- bzw. Platzhalterwerte.
- Nicht von Claude: `FirstGame_ArtPack/audio/` (Musikentwurf, 289 MB) und `.cache/` liegen unversioniert im Projekt.

## Bekannte Bugs / Risiken
- **GameMaker schreibt alte Fassungen zurück:** Ressourcen nur bei geschlossener IDE ändern. Nach diesem Auftrag beim Öffnen „Neu laden“ wählen, nicht speichern. Zeigt `git status` alte Ordner oder Skripte (`spell_pause_draw`, `talent_map_pan`), mit `git checkout -- .` zurücksetzen.
- GML: `pi`, `depth`, `x`, `y`, `id` sind vergeben (auch nicht als `var`); ein `//` in einer Einzeilen-Anweisung schluckt den Rest. Nach jeder Änderung `compile_check.py`.
- Telemetrie-Anker (`QA/tools/telemetry_injections.py`) nach Änderungen an `run_spell_stats` prüfen (Suite `anchors`).
- Python in Heredocs: `\1` wird zum Steuerzeichen; Skripte als Datei schreiben. `qa.py` mit umgeleiteter Ausgabe braucht `PYTHONIOENCODING=utf-8`.
