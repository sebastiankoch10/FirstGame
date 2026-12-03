---
tags: [handoff, status]
updated: 2026-12-03
agent: Claude
---
# Übergabe (wird nach jeder Aufgabe überschrieben, max. ~40 Zeilen)

**Zuletzt dran:** Claude, 03.12.2026 abends: K40 (Waffen-Hits nur mit den Codex-Bögen, Stahl oder Element des Knotens), Fehler im Stoßeffekt behoben. **Alles lokal committet, nichts gepusht.** GameMaker war offen: beim Öffnen „Neu laden“ wählen (Samurai-Bilder und Skripte geändert).

## Stand
- **K40 umgesetzt** ([[Klassen & Startwaffen]], [[Charaktergrafik]]): Die Samurai-Posen haben keine gemalten Schlagbögen mehr (`tests/tools/characters/smear_strip.py` im Import). Unter einem Codex-Bogen zeichnet das Spiel keine Schlagspur an der Reichweite, keine Funken und Tempolinien. Licht, Druckwelle und Entladung der Waffenklassen: Stahl ohne Element, sonst das Element des Knotens, dem der Hit gehört (`weapon_fx_color`). Arkanistin unverändert.
- **Fehler behoben:** `fx_shock` bekam an sieben Stellen eine Farbe als Stärke und zeichnete dadurch einen schwarzen Ring (Entladungen, Reaktionen, Fähigkeiten).
- **Aufnahme:** `record_scene.py combat --class Samurai --hits 6 --element 0 --element2 2` (neu: `--element2` für den Knoten Hit 4–6).
- **Talentbaum, Leistungsrunde, Bot-Messungen:** Stand wie zuvor (Sternbild-Baum; Bosskämpfe 21,8 / 19,8 ms; lange Bot-Messungen erst nach K34 und neuen Leveln).

## Tests (03.12. abends)
- K40: regression 841, classes 151, feature 1155, docs, anchors PASS; Sichtprüfung der Samurai in drei Aufnahmen. boss, world, level, visual NOT RUN (nicht betroffen laut `qa.py --plan`).

## Offen (nur zur Information; was als Nächstes kommt, entscheidet der Nutzer)
- **Blitzfarbe:** Nutzer nennt Blitz „gelb“, das Spiel zeichnet ihn blauweiß, die Blitz-Reihe der Codex-Bögen ist lila → mit dem Farbkonzept K44 entscheiden.
- **K41–K45** (Nutzer 03.12. abends): Tempo und Gegner, seltene Gegner und Eliten, Glossar, Farbkonzept (drei Fassungen), Rucksack 99, Fusion-Icon, „Gabe“.
- **Spieltest:** neuer Talentbaum, neue Figuren und Effekte, Balancing T1–T4, K40.
- **K37 Rest:** Level-up-Auswahl, Testmenü und Titelmenü im alten Stil, Übersicht der Paare im Pausemenü, HUD, Testraum.
- **K34/K35 Rest:** Minibosse als geschriebene Kämpfe, übrige Attacken in 3D, Länge der Drachenattacken.
- **Leistung:** Bosskämpfe über 16,7 ms; YYC wäre der große Hebel (Entscheidung des Nutzers, braucht Visual Studio).
- Dünne Bewegungslinien an der Klinge der Samurai (Hit 8, Fächer nach oben) bleiben ([[Bugs & Ideen]]); neue Codex-Bögen laut Auftrag.

## Bekannte Bugs / Risiken
- **GameMaker schreibt alte Fassungen zurück:** beim Öffnen „Neu laden“.
- Absturzcode 0xC0000005 der Testprogramme (Tonsystem, Ursache offen, [[Bugs & Ideen]]).
- Nicht von Claude: `.cache/` und Codex-Ordner im ArtPack liegen unversioniert; dort nichts überschreiben oder löschen.
