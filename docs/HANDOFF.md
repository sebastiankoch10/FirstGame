---
tags: [handoff, status]
updated: 2026-11-28
agent: Claude
---
# Übergabe (wird nach jeder Aufgabe überschrieben, max. ~40 Zeilen)

**Zuletzt dran:** Claude, 2026-11-28. Zweiter Auftrag des Tages: „Überarbeitung nach dem ersten Spieltest“ (Status je Schritt: [[Roadmap & Vertical Slice]] 6, Tabelle S1–S11). Davor am selben Tag: Gameplay-Überarbeitung Ü1–Ü9. **Alles lokal committet, nichts gepusht** (Vorgabe des Nutzers).

## Stand
- **Fähigkeiten:** 6 aktive und 6 passive im Angebot, je 3 Plätze. **Alle drei aktiven lösen automatisch aus** (das Wirken per Taste ist wieder entfernt, [[Zauber & Passiva]]).
- **Treffer:** keine Trefferhöhen mehr. Flächen am Boden prüfen die Füße, fliegende Geschosse den sichtbaren Körper. Schutz geben nur die Ausweichrolle und die ersten 0,16 s eines Slides; der Sprung schützt vor keiner Attacke ([[Kampf & Begegnungen]] 2).
- **Bosse:** Im Wald fest Minute 10 Sumpfbehemoth, 20 Zwillingshexen, 30 Drache als Endboss; Sumpf und Aschenfrost zufällig. Alle drei im selben Aufbau: [[Bosskatalog]] (aus dem Code erzeugt).
- **Attacken:** Warnung blass, Wirkung kräftig ([[Boss-Design]] B3); Spiralpartikel um Strahlen; Feuerbogen 1,3 s Warnung. Drache: Meteor-Schachbrett mit Brand. Hexen: Durchflug durch das Brett (A4).
- **Menü:** Escape öffnet ein Menü mit Aktionsspalte links und Reitern Übersicht / Talente / Ausrüstung; die Talentkarte lässt sich ziehen; T öffnet den Talent-Reiter ([[UI, HUD & Menüs]]).
- **HUD:** dauerhafte Lebensanzeige unten rechts neben der Minimap, mit Schilden.
- **Testmodus:** neuer Modus „Run ab Minute X“ (Regler 0–29): normaler Run ab dieser Zeit, Figur so stark wie nach X Minuten ([[Boss-Testmodus]]).
- **Tests 28.11. (Endstand):** Regression 820 und Klassen 151 (beide Altmodus), Feature 501, Boss 199, Level 201, Welt 89, Review 23, docs, anchors, static PASS. Sichtprüfung: Aufnahmen und Bildschirmfotos nur selbst gesichtet; die Runde des Prüf-Agenten wurde abgebrochen (NOT RUN).
- **Leistung:** Horde (150 Gegner) 17,3 ms, Drachenkampf 18,5 ms je Bild; Budget für 60 Bilder: 16,7 ms. Stabil 60 Bilder in der Horde ist nicht nachgewiesen.

## Offen (nur zur Information, nicht ungefragt abarbeiten)
- **Entscheidungen des Nutzers** ([[Roadmap & Vertical Slice]] 6, „Offene Fragen“): Fähigkeiten der Bosse bei fester Reihenfolge (Behemoth zeigt im Wald nur 1–3, Hexen 1–6); Berührung normaler Gegner im Sprung; Ursache des Ruckelns am Run-Start; Titelmenü und Level-up-Auswahl im neuen Stil.
- **Ü10 Balancing:** Alle Zahlen beider Aufträge sind ungetestete Designwerte, kein Spieltest in Echtzeit durch den Agenten. `regression` und `classes` prüfen weiter das alte Fähigkeitensystem (Altmodus).
- Bots (`QA/tools/native_mc_harness.gml`) weichen Bossflächen jetzt nur noch mit der Rolle aus; ihre Zahlen sind mit früheren Läufen nicht vergleichbar.
- Drache: eigener Ablauf in `dragon_encounter` (Daten und Doku angeglichen, Abläufe nicht zusammengelegt).
- Begleiter und Minibosse mit Zwischengrafik; keine eigenen Klänge für Elemente, Passiva und die neuen Bossabläufe.

## Bekannte Bugs / Risiken
- **GameMaker schreibt alte Fassungen zurück (zweimal am 28.11.):** Ist ein Objekt in der IDE geöffnet, während Agenten seine Event-Dateien ändern, speichert die IDE beim Schließen ihren alten Stand (`objects/ObjectCoin/*`, Absturz „ObjectCoin.element not set“). Erkennen: `git status` zeigt Event-Dateien, die bytegleich mit einem alten Commit sind. Beheben: `git checkout -- <Dateien>`, in GameMaker „Neu laden“.
- GML: Instanz-IDs sind Referenzen (`id mod 6` bricht ab); `pi` und `depth` sind vergeben, keine Variablennamen; ein `//` in einer Einzeilen-Anweisung schluckt den Rest. Nach jeder Änderung `compile_check.py`.
- Bash-Heredocs mit Apostrophen im Python-Text brechen ab: solche Skripte als Datei schreiben. `qa.py` mit umgeleiteter Ausgabe braucht `PYTHONIOENCODING=utf-8`. `record_scene` nie parallel starten.
