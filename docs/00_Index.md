---
tags: [index, start]
updated: 2026-12-26
---
# FirstGame – Startseite

Action-RPG im Run-Format in Godot 4.8: 30-Minuten-Runs, Klassen, Level, Talente, Ausrüstung, Bosse. Was es im Spiel gibt und wie es gebaut ist, steht je System in einer eigenen Notiz (unten „Spielsysteme“; Übersicht: [[Godot-Fassung]]). Die Fassung in GameMaker ist seit 25.12.2026 entfernt.
Die Arbeitsregeln für KI-Agenten stehen in `AGENTS.md` im Projektordner, außerhalb dieses Vaults. Dort steht auch, wie der Vault gepflegt wird (Abschnitte „Schreiben“ und „Grundsätze der Doku“).

## Design-Kanon (verbindlich, Soll)
**Einstieg und Vorrangregeln:** [[Leitbild]]

| Fachgebiet | Dokument |
|---|---|
| Kampf, räumliche Entscheidungen, Warnungen, Gegner, Lesbarkeit | [[Kampf & Begegnungen]] |
| Hauptbosse | [[Boss-Design]] |
| Geschichte, Rollen der Bosse, Sätze im Spiel (Richtung bestätigt; verrät alles) | [[Geschichte & Welt]] |
| Klassen | [[Klassen]] |
| Level-ups, Zauber, Talente, Ausrüstung | [[Progression & Builds]] |
| Formen × Elemente: Handschriften, Fassungen mit Namen, Reaktionen (Katalog) | [[Formen & Elemente]] |
| Art Direction, Weltregel, Figuren, Animation | [[Visuelles Leitbild & Animation]] |
| Fähigkeiten-Inszenierung, VFX, visuelle Progression, Ton | [[Fähigkeiten, VFX & Audio]] |
| Technikbuch: Grundtechniken, Bausteine, Farben, Attacke → Techniken (Nachschlagewerk) | [[Techniken & Farben]] |
| Aufbau in Godot, Leistungsziele | [[Technische Architektur]] |
| Asset-Bestand, Struktur, Namen, Arbeitsablauf | [[Assets & Pipeline]] |
| Statusskala, Abnahme | [[Qualitätsstandard]] |
| Reihenfolge und Vertical Slice | [[Roadmap & Vertical Slice]] |

Momentaufnahme des ganzen Kanons als ein Text: [[Designphilosophie_2026-11-25]] in `_export/` (nicht verbindlich, erzeugt mit `python tests/tools/export_design.py`).

## Übergabe zwischen Claude Code und Codex
- [[HANDOFF]]: aktueller Stand, höchstens 6000 Zeichen, je Chat ein kurzer Absatz. **Hier anfangen.**
- [[LOG]]: Änderungslog, neueste Einträge oben.
- [[DECISIONS]]: Architektur- und Designentscheidungen.
- [[Bugs & Ideen]]: gesammelte Auffälligkeiten, nichts davon behoben.
- [[Begriffe]]: die Wörter des Projekts in einfachen Sätzen (seit 24.12.; nur Wörter, keine Regeln).
- [[SETUP_REPORT]]: wie diese Struktur und die Hooks eingerichtet wurden.
- `ai-activity.log` wird automatisch vom Stop-Hook geschrieben (Textdatei, keine Notiz).

## Spielsysteme (Ist-Zustand, beschreibend)
Nur die eine passende Notiz lesen.
- [[Godot-Fassung]]: Übersicht, welche Notiz wofür da ist, Herkunft und Kern (`Sim.step`)
- [[Starten & Testmodus]]: Spiel starten, alle Optionen hinter `--`, Aufnahmen, Testmodus, Testraum
- [[Heldin & Klassen]]: Samurai, Arkanistin mit Fuchs, Hiebe, Element der Waffe, die Heldin im Bild
- [[Zauber & Runen]]: Zauber, Runen, Schutzzauber, Reaktionen, Balancing der Zauber
- [[Fortschritt & Ausrüstung]]: Erfahrung, Kontostufe, Talente, Elementarkonto, Ausrüstung
- [[Horde & Packs]]: normale Gegner, Trupps, Eliten, blaue und gelbe Packs
- [[Bosse]]: gemeinsamer Ablauf, Gefahrenflächen, Geschosse, Boss-Testmodus
- [[Bosskatalog]]: jeder Boss für sich
- [[Bosse im Bild]]: Figuren, Angriffe und Klang der Bosse
- [[Welten]]: Kampagne, sechs Welten, Licht, Wetter, Höhe und Tiefe, Wandel
- [[Karten & Etagen]]: erzeugte Karten je Lauf, Arenen, Wellenkreise, Fundorte, Laufziele, Verlauf (Sprung in die Bosshalle, Portal zur nächsten Etage)
- [[Oberfläche]]: HUD, Fenster, Pause, Schadensmesser, Buffs, Karte und Minikarte, Gamepad
- [[Titel & Spielstände]]: Titelmenü, Spielstände, Lauf fortsetzen, Einstellungen
- [[Effekte]]: Licht, Feuer, Leuchtspuren, Zauber im Bild, Kamera
- [[Geschichte im Spiel]]: seltene Sätze, Chronik, Bossnamen, zwei Enden
- [[Audio]]: Musik, Klänge, Quellen und Lizenzen
- [[Welt 3D]]: Quellen und Werkzeuge der 3D-Welten (Grundriss, Blender, Bausatz)
- [[Bild-KI]]: Figuren malen, lokal
- [[Werkzeuge]]: Grafik übernehmen, Symbole und Zahlen der Fähigkeiten erzeugen
- [[Tests & QA]]: Testreihen, Prüfungen, Lasttest, Messungen, Prüfer

## Archiv und Export im Vault (nicht verbindlich)
- **Alte Berichte aus der Codex-Zeit** (bis 30.11. im Projektordner und in `QA/`, seitdem in `_archive/berichte/`; Werte und Regeln können überholt sein, es gelten `docs/Design/` und der Code):
  - aus dem Projektordner: [[ATMOSPHERE_REPORT]], [[BOSS_CATALOG]], [[BOSS_IMPLEMENTATION_REPORT]], [[BOSS_V2_REPORT]], [[CLASS_DRAGON_REPORT]], [[COMBAT_REPORT]], [[DEVELOPMENT_PROGRESS]], [[DRAGON_REPORT]], [[GAMEPLAY_REPORT]], [[LEVEL_EXPANSION_PROGRESS]], [[MASTER_WORLD_REPORT]], [[SPELL_CATALOG]], [[SPELL_V2_REPORT]], [[SURVIVOR_REPORT]], [[SWORDSMAN_REPORT]], [[TODO]]
  - aus `QA/`: [[QA_ABILITY_BALANCE]], [[QA_BALANCE_CHANGES]], [[QA_BEFORE_AFTER]], [[QA_BOSS_BALANCE]], [[QA_BUG_REPORT]], [[QA_CLASS_BALANCE]], [[QA_CURRENT_STATUS]], [[QA_PROJECT_INVENTORY]], [[QA_QA_SUMMARY]], [[QA_README]], [[QA_SIMULATION_REPORT]], [[QA_SIMULATOR_FIDELITY]], [[QA_TEST_PROGRESS]], [[QA_V3_SIMULATION_REPORT]], [[QA_VISUAL_AUDIT]]
- [[CLAUDE_2026-11-24]]: frühere `CLAUDE.md` (Ordner `_archive/`)
- [[LOG_2026]]: ältere Einträge des Änderungslogs bis 24.11. (Ordner `_archive/`)
- [[Designphilosophie_2026-11-25]]: Export des Design-Kanons (Ordner `_export/`)
