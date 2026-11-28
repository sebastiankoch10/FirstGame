---
tags: [handoff, status]
updated: 2026-11-28
agent: Claude
---
# Übergabe (wird nach jeder Aufgabe überschrieben, max. ~40 Zeilen)

**Zuletzt dran:** Claude, 2026-11-28. Dritter Auftrag des Tages: „Spielgefühl, Aufräumen, neue Charaktermodelle“ (Status je Schritt: [[Roadmap & Vertical Slice]] 6, Tabelle A1–C3). Davor am selben Tag: Gameplay-Überarbeitung Ü1–Ü9 und die Überarbeitung nach dem ersten Spieltest S1–S11. **Alles lokal committet, nichts gepusht** (Vorgabe des Nutzers).

## Stand
- **Spielgefühl (Teil A):** keine Zielmarken am Boden; keine Waffenstufen und keine Karten „Waffe verbessern“ (Waffe auf Grundwert); HUD mit sechs Plätzen mittig unten, ohne Beschriftung und ohne Ausrüstungsleiste; Berührungen normaler Gegner nehmen je 0,5 s höchstens 35 % des Lebens; Ausweichrolle 1,1 s Abklingzeit mit Nachbildern; Landepause 0,2 s; Sturz zwischen 20 % und 85 % des Sprungs ([[Kampf & Begegnungen]] 2).
- **Aufräumen (Teil B):** `ObjectCoin` heißt `ObjectElementParticle`, `global.coins` heißt `global.xp`, Skript `hotbar_assign` heißt `spell_autocast`. Gelöscht: `RoomCrypt`, `RoomRuins`, `ObjectEnvironmentDecoration`, `ObjectSpellHUD`, Tileset `Grass`, 72 Sprites, alter Gegnerpool, `tests/_legacy/`, 7 Werkzeuge, 15 tote Funktionen. Neue Werkzeuge: `tests/tools/assets/usage_audit.py` (findet Unbenutztes) und `resources.py` (entfernen, umbenennen).
- **Neue Figuren (Teil C):** In der Charakterauswahl je Klasse „Modell: Alt / Neu (Vorschau)“, Standard „Alt“. „Neu“ ist der Entwurf von Codex als **Standbild in acht Richtungen ohne Animation** ([[Spieler & Bewegung]]).
- **Sonst unverändert:** 6 aktive und 6 passive Fähigkeiten (je 3 Plätze, automatisch), keine Trefferhöhen, feste Bosse im Wald (10 Behemoth, 20 Hexen, 30 Drache), Pausemenü mit Reitern, Testmodus „Run ab Minute X“.
- **Tests 28.11. (Endstand):** Regression 820 und Klassen 151 (beide Altmodus), Feature 543, Boss 199, Level 201, Welt 89, Review 23, Sichtprüfung 77, docs, anchors, static PASS. Kein Spieltest in Echtzeit durch den Agenten; `perf` NOT RUN.

## Offen (nur zur Information, nicht ungefragt abarbeiten)
- **Neue Figuren:** Die Lieferung von Codex enthält alle Bewegungen nur mit Blick nach unten, mit größerem Kopf und in wechselndem Maßstab; sie sind nicht importiert. Anforderungen an die Nachlieferung: [[Klassen]], „Neue Charaktermodelle“. Vier oder acht Richtungen ist nicht entschieden.
- **Entscheidungen des Nutzers** ([[Roadmap & Vertical Slice]] 6, „Offene Fragen“): abgeschaltete 12 + 18 Fähigkeiten behalten oder löschen (hängt an den Suiten `regression` und `classes`); alte Berichte im Projektordner; Waffenfortschritt neu; Karte „Build vollständig“; aus dem zweiten Auftrag: Fähigkeiten der Bosse bei fester Reihenfolge, Berührung im Sprung, Ruckeln am Run-Start, Titelmenü und Level-up-Auswahl im neuen Stil.
- **Balancing (Ü10):** Alle Zahlen der drei Aufträge sind ungetestete Designwerte. Ohne Waffenstufen ist die Klassenwaffe schwächer als am Morgen.
- **Bosse:** eigener Auftrag des Nutzers steht aus; Bosscode beim Aufräumen bewusst nicht angefasst ([[Bugs & Ideen]]).
- Begleiter und Minibosse mit Zwischengrafik; keine eigenen Klänge für Elemente, Passiva und die neuen Bossabläufe.

## Bekannte Bugs / Risiken
- **GameMaker schreibt alte Fassungen zurück:** Ist ein Objekt in der IDE geöffnet, während Agenten seine Dateien ändern, speichert die IDE beim Schließen ihren alten Stand. Seit dem Aufräumen heißt das Partikel-Objekt anders: Zeigt `git status` wieder `objects/ObjectCoin/` oder alte Event-Dateien, mit `git checkout -- .` und `git clean -fd objects` zurücksetzen und in GameMaker „Neu laden“ wählen. Ressourcen nur bei geschlossener IDE entfernen oder umbenennen (`resources.py`).
- GML: Instanz-IDs sind Referenzen (`id mod 6` bricht ab); `pi` und `depth` sind vergeben, keine Variablennamen; ein `//` in einer Einzeilen-Anweisung schluckt den Rest. Nach jeder Änderung `compile_check.py`.
- Bash-Heredocs mit Apostrophen oder doppelten Rückstrichen im Python-Text gehen kaputt: solche Skripte als Datei schreiben. `qa.py` mit umgeleiteter Ausgabe braucht `PYTHONIOENCODING=utf-8`. `record_scene` nie parallel starten.
