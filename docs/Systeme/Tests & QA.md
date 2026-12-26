---
tags: [system, qa]
updated: 2026-12-26
---
# Tests & QA

## Zweck
Prüfungen des Spiels, der Werkzeuge und der Doku. Ergebnisse immer als PASS / FAIL / BLOCKED / NOT RUN. Wann was läuft, steht in `AGENTS.md`; Statusskala und Kriterien in [[Qualitätsstandard]].

## Spiel
- `python tests/tools/godot/run.py test`: Spiellogik ohne Fenster (`godot/tests/run_tests.gd` und je System eine Datei `*_tests.gd`), eine Zeile PASS oder FAIL je Prüfung. `only=<name>` startet nur eine Datei (etwa `only=behemoth`; der Normalfall je Auftrag), `long` den ganzen Lauf dazu.
- `run.py import`: neue Dateien unter `godot/assets/` übernehmen. `run.py shot`, `record`, `frames`: Bilder und Filme nach `%LOCALAPPDATA%\FirstGame-Tests\godot`, nie in den Projektordner.
- `run.py perf`: Lasttest mit 150 Gegnern (PASS ab 60 Bildern je Sekunde und 95 % der Bilder in höchstens 1/60 s); nur auf freiem Rechner aussagekräftig, die Bremse des Temperatur-Wächters verfälscht ihn auch. `--only mage` nimmt einen der drei Läufe (gut für kurze Messungen auf einem warmen Rechner), `--parts` nennt, was jeder Teil des Bilds kostet, `--boss twins` misst stattdessen einen Bosskampf (40 s, der Bot spielt).
- `tests/tools/godot/rules.py`: misst die fünf Regeln der Effekte. `compare.py`: legt dieselben Schritte mehrerer Aufnahmen nebeneinander. `balance.py`: Bot-Messungen, nur auf Auftrag. `record_abilities.py`: Aufnahmen aller Fähigkeiten.

## Doku und erzeugte Daten
`python tests/tools/vault_check.py` (Sekunden): Frontmatter und Links jeder Notiz, jede Notiz im Index, Länge der Übergabe (höchstens 6000 Zeichen); dazu die Prüfungen der Werkzeuge: Quellgrafik-Pfade (`art_paths.py`), Grundrisse, Talentnetz, Sätze der Geschichte, Teile der Oberfläche, Klänge und Musik.

## Prüfer
`qa` (Code) und `visual-qa` (Bilder) unter `.claude/agents/` und `.codex/agents/`: nur lesend, wann sie laufen, steht in `AGENTS.md`.

## Bekannt
- Die alten Suiten, Bots und Simulationen der GameMaker-Fassung sind seit 25.12.2026 entfernt ([[DECISIONS]]); ihre Berichte liegen in `docs/_archive/berichte/`.
- Lasttest im Wald zuletzt PASS (25.12.); Zahlen in [[Godot-Fassung]], Offenes in [[Bugs & Ideen]].
