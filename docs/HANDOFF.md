---
tags: [handoff, status]
updated: 2026-12-03
agent: Claude
---
# Übergabe (wird nach jeder Aufgabe überschrieben, max. ~40 Zeilen)

**Zuletzt dran:** Claude, 03.12.2026 abends: K45 (Rucksack 99, Fusions-Icon und -Karte, „Gabe“ statt Duo-Karte), davor K40. **Alles lokal committet, nichts gepusht.** GameMaker war offen: beim Öffnen „Neu laden“ wählen (Skripte geändert).

## Stand
- **K45 umgesetzt** ([[Ausrüstung]], [[Zauber & Passiva]], [[UI, HUD & Menüs]]):
  - Rucksack 99 Plätze, 6–10 Spalten nach Kartenbreite (bei 1280 acht), Scrollen mit Mausrad, rechtem Stick oder Ziehen an den Rand, Bildlaufleiste.
  - Fusion: zusammengesetztes Icon (beide Hälften, goldene Naht, Elementrauten), eigene Karte im Level-up und im Zauber-Reiter (Herkunft, beide Fähigkeiten mit Element, Reaktion), Tooltip über der Zeile.
  - Gabe (vorher Duo-Karte): höchstens eine je Lauf, eine von acht Stufen, Reaktion ×1,25 (vorher ×1,5), belegt keinen Platz.
- **K40 umgesetzt:** Waffen-Hits nur mit den Codex-Bögen; Stahl ohne Element, sonst das Element des Knotens (`weapon_fx_color`); schwarzer Ring durch `fx_shock` behoben.
- **Aufnahmen:** `run_native_harness.py uishot` nimmt jetzt auch die Fusion auf (Level-up, Zauber-Reiter, Tooltip). `record_scene.py combat --element2` für den Knoten Hit 4–6.

## Tests (03.12. abends)
- K45: docs, anchors, static, regression 841, boss 199, level 48, classes 151, world 100 PASS (Stufe 3); feature danach 1161 PASS, docs PASS. Sichtprüfung der Fusion (`uishot`) und des Rucksacks (Feature-Bilder). visual, review NOT RUN (nicht betroffen).
- K40: regression 841, classes 151, feature 1155, docs, anchors PASS.

## Offen (nur zur Information; was als Nächstes kommt, entscheidet der Nutzer)
- **K41–K44** (Nutzer 03.12. abends): Tempo und Gegner, seltene Gegner und Eliten mit Frostnova-Mechanik, Glossar mit Dev-Fenster, Farbkonzept in drei Fassungen samt Blitzfarbe (Nutzer „gelb“, Spiel blauweiß, Codex-Bögen lila).
- **Fusionspartner verliert die Rang-9-Stufe** (seit K36, [[Bugs & Ideen]]): Einzeiler in `spell_awake`, wartet auf Freigabe.
- **Spieltest:** neuer Talentbaum, neue Figuren und Effekte, Balancing T1–T4, K40, K45 (künstlerische Abnahme des Fusions-Icons).
- **K37 Rest:** Testmenü und Titelmenü im alten Stil, Übersicht der Paare im Pausemenü, HUD, Testraum.
- **K34/K35 Rest:** Minibosse als geschriebene Kämpfe, übrige Attacken in 3D, Länge der Drachenattacken.
- **Leistung:** Bosskämpfe über 16,7 ms; YYC wäre der große Hebel (Entscheidung des Nutzers, braucht Visual Studio).
- Dünne Bewegungslinien an der Klinge der Samurai bleiben ([[Bugs & Ideen]]).

## Bekannte Bugs / Risiken
- **GameMaker schreibt alte Fassungen zurück:** beim Öffnen „Neu laden“.
- Absturzcode 0xC0000005 der Testprogramme (Tonsystem, Ursache offen, [[Bugs & Ideen]]).
- Nicht von Claude: `.cache/` und Codex-Ordner im ArtPack liegen unversioniert; dort nichts überschreiben oder löschen.
