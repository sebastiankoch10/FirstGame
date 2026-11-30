---
tags: [handoff, status]
updated: 2026-11-30
agent: Claude
---
# Übergabe (wird nach jeder Aufgabe überschrieben, max. ~40 Zeilen)

**Zuletzt dran:** Claude, 2026-11-30: Spielstand-Simulation (K1) gebaut, Level 1 vermessen, dann auf Wunsch des Nutzers **pausiert**. Bot-Balancing erst nach dem Gesamtplan des Spiels ([[DECISIONS]]). **Alles lokal committet, nichts gepusht.**

## Stand
- **Spiel:** unverändert seit dem Gesamtauftrag vom 29.11. (Tempel-Wellen, Endstufen der Zauber, Talentbedienung, HUD G, sechs Waldgegner, Icons, Partikelwolken). Einzelheiten: [[LOG]], [[Roadmap & Vertical Slice]] 6.
- **Bots und Simulation (30.11.):** `QA/tools/native_mc_harness.gml` spielt den heutigen Stand (vier Klassen, Zone ab Minute 25, Tempel, Endboss, Level-Ende, Körpertreffer, Bossfokus, Zielbuild aus dem Pool). `QA/tools/run_career.py` spielt ganze Spielstände Lauf für Lauf, `analyze_career.py` wertet aus ([[Tests & QA]], Abschnitt „Spielstand-Simulation“).
- **Messung Level 1:** Berichte, Befehle und Seeds in `QA/data/career-2026-11-30/`. Kurz: Kein Bot schafft Level 1. Nahkampf scheitert an Zwillingshexen und Drache, Fernkampf am Miniboss der Minute 5 und an Fee/Irrwisch. Baum und Ausrüstung sind nach drei Versuchen voll, die heutige Talentregel bringt keinen Fortschritt. Unter Volllast nur 1,2-fache Echtzeit.
- **Kampagne, Gamepad:** nur als Soll in [[Leitbild]] und [[Progression & Builds]]. Pausiert ist das Bot-Balancing (K1, K4, K5); K2 und K3 warten auf den Gesamtplan; das Gamepad (K6) ist unabhängig davon, Beginn entscheidet der Nutzer.
- **Tests 30.11.:** docs, anchors, compile PASS. Spielcode nicht geändert; übrige Suiten NOT RUN (Endstand 29.11.: alle PASS, siehe [[LOG]]).

## Offen (nur zur Information, nicht ungefragt abarbeiten)
- **Gesamtplan des Spiels** erarbeitet der Nutzer (Vorschlag des Agenten nur auf Wunsch). Fragen dazu: [[Roadmap & Vertical Slice]], „Offene Fragen“.
- **Lichttropfen der Lichtungen entfernen** (Nutzer: „ja regen zurück“), mit dem Nutzer, sobald GameMaker geschlossen ist (`atmos_flora_draw`, Blüten bleiben).
- Fragen aus dem Auftrag vom 29.11. (Icon-Varianten, neue Gegner, Bossmusik, Marker): [[Roadmap & Vertical Slice]] 6.
- Nicht von Claude: `.cache/` und die Ordner von Codex im ArtPack (`audio/`, `bosses/*_2026-11`, `preview-tools/`) liegen unversioniert im Projekt; dort nichts überschreiben oder löschen.

## Bekannte Bugs / Risiken
- **GameMaker schreibt alte Fassungen zurück:** Ressourcen nur bei geschlossener IDE ändern; beim Öffnen „Neu laden“ wählen.
- Die Bereinigung (`clean_test_artifacts.py`) schont seit 30.11. Simulationen: Ordner `career`, die neuesten sechs bleiben, nichts mit Dateien jünger als drei Stunden wird gelöscht.
- Telemetrie: Schlangenspucke ohne Quelle, Fee/Irrwisch als `ObjectSpawner` ([[Bugs & Ideen]]).
- Sporadischer Absturzcode 0xC0000005 beim Beenden der Testprogramme: Suite wiederholen ([[Bugs & Ideen]]).
- GML: `pi`, `depth`, `x`, `y`, `id`, `all` sind vergeben. Python mit vielen Anführungszeichen als Datei schreiben, nicht als Heredoc.
