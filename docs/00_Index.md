---
tags: [index, start]
updated: 2026-12-24
---
# FirstGame – Startseite

Pixel-Art-Action-RPG im Run-Format: 30-Minuten-Runs, Klassen, Level, Talente, Ausrüstung, Bosse. Seit 20.12.2026 wird das ganze Spiel nach Godot 4.8 übertragen ([[Godot-Fassung]], Plan: [[Roadmap & Vertical Slice]] K81); das GameMaker-Projekt ist die Vorlage, die Systemnotizen unten beschreiben sie.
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
| Art Direction, Terranigma-Referenz, Pixelraster, Animation | [[Visuelles Leitbild & Animation]] |
| Fähigkeiten-Inszenierung, VFX, visuelle Progression, Ton | [[Fähigkeiten, VFX & Audio]] |
| Technikbuch: Grundtechniken, Bausteine, Farben, Attacke → Techniken (Nachschlagewerk) | [[Techniken & Farben]] |
| Ist-Architektur, Technikvergleich, Zielarchitektur, Budgets | [[Technische Architektur]] |
| Asset-Bestand, Struktur, Namen, Arbeitsablauf | [[Assets & Pipeline]] |
| Statusskala, Abnahme, Review | [[Qualitätsstandard]] |
| Reihenfolge und Vertical Slice | [[Roadmap & Vertical Slice]] |

Momentaufnahme des ganzen Kanons als ein Text: [[Designphilosophie_2026-11-25]] in `_export/` (nicht verbindlich, erzeugt mit `python tests/tools/export_design.py`).

## Übergabe zwischen Claude Code und Codex
- [[HANDOFF]]: aktueller Stand, wird nach jeder Aufgabe überschrieben. **Hier anfangen.**
- [[LOG]]: Änderungslog, neueste Einträge oben.
- [[DECISIONS]]: Architektur- und Designentscheidungen.
- [[Bugs & Ideen]]: gesammelte Auffälligkeiten, nichts davon behoben.
- [[Begriffe]]: die Wörter des Projekts in einfachen Sätzen (seit 24.12.; nur Wörter, keine Regeln).
- [[SETUP_REPORT]]: wie diese Struktur und die Hooks eingerichtet wurden.
- `ai-activity.log` wird automatisch vom Stop-Hook geschrieben (Textdatei, keine Notiz).

## Spielsysteme (Ist-Zustand, beschreibend)
**Ablauf und Spieler**
- [[Spielablauf & Zustände]]
- [[Spieler & Bewegung]]
- [[Spielgefühl]] (seit 19.12.: Kurzstopp, Bildschirmwackeln, Wegkippen besiegter Gegner, K76)
- [[Klassen & Startwaffen]]

**Fortschritt im Run**
- [[Zauber & Passiva]]
- [[Progression & Level-up]]
- [[Talente]]
- [[Elemente]]
- [[Ausrüstung]]
- [[Charaktergrafik]]

**Welt und Gegner**
- [[Level & Welten]]
- [[Geschichte im Spiel]] (seit 23.12., Godot: seltene Sätze, Chronik, Bossnamen, zwei Enden)
- [[Weltkarte & Laufziele]] (Fundorte, optionale Ziele, Laufstatistik, Karte auf Tab)
- [[Karten & Etagen]] (seit 18.12.: erzeugte Karten je Lauf, Arenen, Wellenkreise, Weg zur nächsten Etage)
- [[Gegner & Spawns]]
- [[Kugelhagel]] (Grundgeschoss, Schussmuster, Feuer des Fußvolks, Trefferkern)
- [[Bosse]]
- [[Bosskatalog]] (aus dem Code erzeugt: alle Bosse im selben Aufbau)
- [[Boss-Testmodus]]

**Darstellung, Ton, Daten**
- [[Rendering & Pixelraster]]
- [[Welt 3D]] (seit 05.12.: echte 3D-Welt je Level; im Spiel der Tempel und der Versunkene Tempel; im Aufbau)
- [[Licht, Wetter & Effekte]]
- [[Effekt-Bestand]] (seit 06.12.: woraus jeder Effekt heute besteht und was auf Codex wartet)
- [[Telegraphs & Gefahrenflächen]]
- [[UI, HUD & Menüs]]
- [[Spielstände & Titelmenü]] (drei Spielstände, Kontostufe, Lauf-Ende, Titelmenü mit Ladebildschirm)
- [[Audio]]
- [[Speichern & Einstellungen]]

**Qualität und Entwicklung**
- [[Godot-Fassung]] (seit 20.12.: das Spiel in Godot 4.8, Ordner `godot/`; Stand je Paket in [[Roadmap & Vertical Slice]] K81)
- [[Tests & QA]]
- [[Bild-KI]] (seit 23.12.: Figuren malen, lokal)
- [[Review-Center]] (To-do-Liste im Hauptmenü, persönliche Freigaben)

## Archiv und Export im Vault (nicht verbindlich)
- **Alte Berichte aus der Codex-Zeit** (bis 30.11. im Projektordner und in `QA/`, seitdem in `_archive/berichte/`; Werte und Regeln können überholt sein, es gelten `docs/Design/` und der Code):
  - aus dem Projektordner: [[ATMOSPHERE_REPORT]], [[BOSS_CATALOG]], [[BOSS_IMPLEMENTATION_REPORT]], [[BOSS_V2_REPORT]], [[CLASS_DRAGON_REPORT]], [[COMBAT_REPORT]], [[DEVELOPMENT_PROGRESS]], [[DRAGON_REPORT]], [[GAMEPLAY_REPORT]], [[LEVEL_EXPANSION_PROGRESS]], [[MASTER_WORLD_REPORT]], [[SPELL_CATALOG]], [[SPELL_V2_REPORT]], [[SURVIVOR_REPORT]], [[SWORDSMAN_REPORT]], [[TODO]]
  - aus `QA/`: [[QA_ABILITY_BALANCE]], [[QA_BALANCE_CHANGES]], [[QA_BEFORE_AFTER]], [[QA_BOSS_BALANCE]], [[QA_BUG_REPORT]], [[QA_CLASS_BALANCE]], [[QA_CURRENT_STATUS]], [[QA_PROJECT_INVENTORY]], [[QA_QA_SUMMARY]], [[QA_README]], [[QA_SIMULATION_REPORT]], [[QA_SIMULATOR_FIDELITY]], [[QA_TEST_PROGRESS]], [[QA_V3_SIMULATION_REPORT]], [[QA_VISUAL_AUDIT]]
- [[CLAUDE_2026-11-24]]: frühere `CLAUDE.md` (Ordner `_archive/`)
- [[LOG_2026]]: ältere Einträge des Änderungslogs bis 24.11. (Ordner `_archive/`)
- [[Designphilosophie_2026-11-25]]: Export des Design-Kanons (Ordner `_export/`)
