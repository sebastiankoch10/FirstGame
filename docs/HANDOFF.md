---
tags: [handoff, status]
updated: 2026-11-30
agent: Claude
---
# Übergabe (wird nach jeder Aufgabe überschrieben, max. ~40 Zeilen)

**Zuletzt dran:** Claude, 2026-11-30, vier Aufträge: Spielstand-Simulation (K1, danach pausiert), **Gamepad (K6)**, **Aufräumen der Testwerkzeuge**, **Antworten des Nutzers zum Gesamtplan eingearbeitet** (nur Doku). **Alles lokal committet, nichts gepusht.**

## Stand
- **Spiel:** Stand des Gesamtauftrags vom 29.11.; am 30.11. die Lichttropfen der Lichtungen entfernt (Blüten bleiben) und das Gamepad eingebaut.
- **Gamepad:** automatisch erkannt, gleichzeitig mit Maus und Tastatur (`scripts/pad_input`). Im Lauf Stick/Steuerkreuz, A Sprung, B/RB Rolle, Start Pause, View Karte, Y Talente; in Menüs bewegt der Stick den Mauszeiger, A klickt, X Rechtsklick, B zurück, LB/RB Reiter. Belegung und Regeln: [[UI, HUD & Menüs]]. Geprüft mit einem simulierten Pad (Feature-Suite), **nicht mit einem echten Pad**.
- **Testwerkzeuge:** gemeinsame Runner-Teile in `tests/tools/test_copy.py` (Eingabe-Ersetzung, Vorspann, Ausgangscode-Regel: 0xC0000005 nach vollständigem Ergebnis = PASS mit Hinweis); Testordner nur noch in `qa.py` (`dir`, `TOOL_DIRS`, `KEEP_DIRS`), das Aufräumwerkzeug leitet sich davon ab; Regression baut außerhalb des Projekts und schreibt keine versionierten Bilder mehr; Bosssimulation mit Hauptbossen in Minute 10/20/30 und allen sechs Bossen; eigene Telemetrie-Quelle für Spucke, Fee und Irrwisch; 21 tote Werkzeuge entfernt ([[Tests & QA]]).
- **Bot-Balancing pausiert** (K1, K4, K5) bis zum Gesamtplan des Nutzers; Messung Level 1 in `QA/data/career-2026-11-30/`. K2 und K3 warten auf den Gesamtplan.
- **Tests 30.11.:** Gamepad: Regression 820, Feature 912, Boss 199, Level 39, Klassen 151, Welt 100, Review 23, docs, anchors, static PASS. Werkzeuge: Regression 820, Feature 912, Level 39, Klassen 151, Review 23, docs, anchors, static PASS; Bosssimulation 4 Fälle (Drache, Minute 10, vier Klassen, Fähigkeiten 1–3) gelaufen, Minute 20/30 NOT RUN; `perf`, `boss`, `world`, `visual` nach dem Werkzeugumbau NOT RUN (Runner-Kern mit Feature und Review geprüft).

## Offen (nur zur Information, nicht ungefragt abarbeiten)
- **Gesamtplan:** Antworten vom 30.11. abends stehen in [[Progression & Builds]] „Gesamtplan“ (mit gemeldeten Kollisionen) und [[DECISIONS]]. Umsetzung als Schritte K7–K11 mit empfohlener Reihenfolge in [[Roadmap & Vertical Slice]]; Beginn entscheidet der Nutzer. Restfragen dort unter „Offene Fragen“.
- Gamepad mit echtem Gerät ausprobieren (F5, Pad einstecken). Ohne Pad bedienbar bleiben Review-Center, Testhilfen-Knopf an der Minimap, Talente zurücksetzen (R).
- Fragen aus dem Auftrag vom 29.11. (Icon-Varianten, neue Gegner, Bossmusik, Marker): [[Roadmap & Vertical Slice]] 6.
- `QA/tools/ability_bench_harness.gml` misst noch Fähigkeiten des Altmodus ([[Bugs & Ideen]]).
- Nicht von Claude: `.cache/` und die Ordner von Codex im ArtPack (`audio/`, `bosses/*_2026-11`, `preview-tools/`) liegen unversioniert im Projekt; dort nichts überschreiben oder löschen.

## Bekannte Bugs / Risiken
- **GameMaker schreibt alte Fassungen zurück:** Ressourcen nur bei geschlossener IDE ändern; beim Öffnen „Neu laden“ wählen. Am 30.11. wurde die IDE mit Zustimmung des Nutzers ohne Speichern beendet; nach diesem Auftrag sind Skripte, zwei Objekte (neuer Begin Step) und `FirstGame.yyp` geändert.
- Sporadischer Absturzcode 0xC0000005 beim Beenden der Testprogramme: Ursache offen, wird nach vollständigem Ergebnis als PASS mit Hinweis gewertet ([[Bugs & Ideen]]).
- Am 30.11. beim Aufräumen den geschützten Ordner `FirstGame-Tests\overhaul` gelöscht (Vorher-Nachher-Aufnahmen vom 27./28.11., Vorschaubilder der Kunstwerkzeuge); Vorschauen entstehen auf Abruf neu.
- GML: `pi`, `depth`, `x`, `y`, `id`, `all` sind vergeben; Skriptnamen nicht als lokale Variablen nutzen (z. B. `pad_input`). Python mit vielen Anführungszeichen als Datei schreiben, nicht als Heredoc.
