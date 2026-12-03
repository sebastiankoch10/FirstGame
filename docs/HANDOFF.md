---
tags: [handoff, status]
updated: 2026-12-03
agent: Claude
---
# Übergabe (wird nach jeder Aufgabe überschrieben, max. ~40 Zeilen)

**Zuletzt dran:** Claude, 03.12.2026 nachmittags: Bot weicht Warnkreisen aus, Nachtmessung `k33n1` läuft (Auftrag „Option A“); davor Bot-Messung und Balancing T1–T4 (K33) und Einbau der Codex-Grafiken (K38/K39). **Alles lokal committet, nichts gepusht.** GameMaker war offen: beim Öffnen „Neu laden“ wählen.

## Stand
- **Codex-Grafiken:** Held mit Morgenstern und Arkanistin mit Fuchs im Spiel, Hit-Posen 1–9, Effekt-Bögen mit Element-Zeilen in jede Richtung ([[Charaktergrafik]], [[Klassen & Startwaffen]]).
- **Bot-Messung und T1–T4** (Nutzerfreigabe 03.12., [[DECISIONS]]): Stufenkosten, Bossleben ab Minute 15, Waldwächter, Schlange und Fee, Leben und Auto-Hits der Fernkämpfer, Entladungen, sechs Fähigkeiten; der Altmodus der alten Suiten behält alles. Bericht: `QA/data/balance-2026-12-03/README.md`.
- **Bot-Ausweichregel (nur QA):** Der Bot verlässt runde Warnkreise und hält die Richtung. Blitz des Waldwächters je Kampfminute 7,5 → 4,4, Fee −60 %, aber doppelt so viele Berührungen der Horde; Fernkämpfer sterben weiter um Minute 5 (Messgrenze, [[Tests & QA]]).
- **Nachtmessung `k33n1` läuft seit 03.12. 15:38** als eigener Prozess (vier Klassen × zwei Spielstände, Level 1–3, bis zu 10 Versuche, 6 parallel). Bericht entsteht am Ende automatisch: `QA/data/balance-2026-12-03/k33n1-nacht.md`; Fortschritt `%LOCALAPPDATA%\FirstGame-Tests\k33n1.log` (`END` am Schluss). Abbrechen: Prozesse `FirstGameNativeMC` und den Python-Prozess von `run_career.py` beenden.

## Tests (03.12.)
- Vormittags (Grafik): alle Suiten PASS (feature 1155, regression 841, classes 151, boss 199, level 48, world 100, visual 30, docs, static, anchors).
- Balancing T1–T4: regression 841, feature 1155, boss 199, level 48, classes 151, world 100, docs, static, anchors PASS; visual nach T4 NOT RUN. Bot-Änderung am Nachmittag betrifft nur den QA-Harness (kein Spielcode); geprüft über die Kontrollrunden `k33b1`/`k33b2`.

## Offen (nur zur Information; was als Nächstes kommt, entscheidet der Nutzer)
- **Nachtmessung auswerten:** Bericht `k33n1-nacht.md` lesen, Befunde in den README des Ordners übernehmen; Anpassungen nur bei deutlichen Ausreißern (Freigabe 03.12.).
- **Spieltest:** neue Figuren und Effekte; Balancing T1–T4 im eigenen Spiel (besonders Fernkämpfer bis Minute 5 und Bosskämpfe ab Minute 15).
- **Bots:** ohne belastbare Aussage für Minute 0–6 der Fernkämpfer; Kontostufe 7 und 25 nicht gemessen.
- **Hänger:** ein Bot-Lauf hing über eine Stunde (Schwertmeister, Seed 990000), Nachspiel lief durch; beobachten.
- **Von Codex neu:** vier Effekt-Bögen, Posen Arkanistin 5/9/Drehen/Landen, Fuchs je Hit, Hits 1–6 von Waldläufer und Samurai ([[Bugs & Ideen]]).
- **Aus dem Auftrag 02.12.:** K34/K35 Rest, K37 Oberfläche; alte Sprites `swordsman`/`mage` entfernen nach Sichtung; Leistung der Bosskämpfe (23–25 ms).

## Bekannte Bugs / Risiken
- **GameMaker schreibt alte Fassungen zurück:** beim Öffnen „Neu laden“.
- Absturzcode 0xC0000005 der Testprogramme (Tonsystem, Ursache offen, [[Bugs & Ideen]]).
- Nicht von Claude: `.cache/` und Codex-Ordner im ArtPack liegen unversioniert; dort nichts überschreiben oder löschen.
