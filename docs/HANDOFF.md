---
tags: [handoff, status]
updated: 2026-12-03
agent: Claude
---
# Übergabe (wird nach jeder Aufgabe überschrieben, max. ~40 Zeilen)

**Zuletzt dran:** Claude, 03.12.2026 nachmittags: Bot-Messung und Balancing (K33); vormittags Einbau der Codex-Grafiken (K38/K39, Commit `c115ea14`). **Alles lokal committet, nichts gepusht.** GameMaker war offen: beim Öffnen „Neu laden“ wählen.

## Stand
- **Codex-Grafiken (vormittags):** Held mit Morgenstern und Arkanistin mit Fuchs im Spiel, Hit-Posen 1–9, Effekt-Bögen mit Element-Zeilen in jede Richtung ([[Charaktergrafik]], [[Klassen & Startwaffen]]).
- **Bot-Messung (nachmittags):** Tempo mit unverwundbaren Bots (Stufe 92–120 bei Minute 30, Bosse ab Minute 15 in 2–67 s, Fähigkeiten 45–82 % des Schadens, Auto-Hits 1–4 %) und Spielstand-Simulation (Schwertmeister schafft Level 1 im ersten Versuch, Arkanistin und Waldläufer sterben nach 3–7 Minuten). Bericht: `QA/data/balance-2026-12-03/README.md`.
- **Einstellung T1–T4** (Nutzerfreigabe 03.12., [[DECISIONS]]): Stufenkosten, Bossleben ab Minute 15, Waldwächter, Schlange und Fee, Leben und Auto-Hits der Fernkämpfer, Entladungen, sechs Fähigkeiten; der Altmodus der alten Suiten behält alles.
- **Werkzeuge:** Bot wählt Wahlränge, Fusion und Duo, spielt nach Lebensverlust weiter, meldet Siege richtig; `analyze_career.py` mit Statistik je Zauber, Heilung, Kombinationen, Wahlrängen, erstem Sieg, Talenten.

## Tests (03.12.)
- Vormittags (Grafik): alle Suiten PASS (feature 1155, regression 841, classes 151, boss 199, level 48, world 100, visual 30, docs, static, anchors).
- Balancing: siehe Bericht dieser Sitzung (Testlauf nach T4).

## Offen (nur zur Information; was als Nächstes kommt, entscheidet der Nutzer)
- **Spieltest:** neue Figuren und Effekte; Balancing T1–T4 im eigenen Spiel (besonders Fernkämpfer bis Minute 5 und Bosskämpfe ab Minute 15).
- **Bots:** weichen dem Blitz des Waldwächters kaum aus (Fernkämpfer ohne Aussage für Minute 0–6); lange Spielstand-Messung über Nacht; Kontostufe 7 und 25 nicht gemessen.
- **Hänger:** ein Bot-Lauf hing über eine Stunde (Schwertmeister, Seed 990000), Nachspiel lief durch; beobachten.
- **Von Codex neu:** vier Effekt-Bögen, Posen Arkanistin 5/9/Drehen/Landen, Fuchs je Hit, Hits 1–6 von Waldläufer und Samurai ([[Bugs & Ideen]]).
- **Aus dem Auftrag 02.12.:** K34/K35 Rest, K37 Oberfläche; alte Sprites `swordsman`/`mage` entfernen nach Sichtung; Leistung der Bosskämpfe (23–25 ms).

## Bekannte Bugs / Risiken
- **GameMaker schreibt alte Fassungen zurück:** beim Öffnen „Neu laden“.
- Absturzcode 0xC0000005 der Testprogramme (Tonsystem, Ursache offen, [[Bugs & Ideen]]).
- Nicht von Claude: `.cache/` und Codex-Ordner im ArtPack liegen unversioniert; dort nichts überschreiben oder löschen.
