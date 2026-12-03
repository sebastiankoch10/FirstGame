---
tags: [handoff, status]
updated: 2026-12-03
agent: Claude
---
# Übergabe (wird nach jeder Aufgabe überschrieben, max. ~40 Zeilen)

**Zuletzt dran:** Claude, 03.12.2026 spätabends: K41 (Tempo und Gegner), Gefahrenwarnungen als Test aus, alte Effekte weichen den Codex-Bögen, Klasse `Sword` heißt im Spiel „Held“. **Alles lokal committet, nichts gepusht.** GameMaker war offen: beim Öffnen „Neu laden“ wählen (Skripte geändert).

## Stand
- **K41 umgesetzt** ([[Progression & Level-up]], [[Gegner & Spawns]]): Stufen 1–3 billig (3/10/16 Partikel), 4–6 Übergang, danach die normale Kurve. Fußvolk mit vollem Leben, Gegner ×1,1 schneller. Feste Grundmenge im Bild (48–260 je Phase), Nachschub bis 12 je Schub unter 60 % im Bild, Zuschlag nach Tötungstempo (höchstens 50 % der Grundmenge, nicht im Bosskampf).
- **Messung K41** (Level 1, unverwundbar, je Klasse ein Lauf): Ränge in Minute 3/10/20/30: Waldläufer 8/42/72/72, Held 5/35/72/72, Arkanistin 5/16/51/65, Samurai 3/12/33/57. Das Mittel trifft das Ziel, die Klassen liegen weit auseinander ([[Bugs & Ideen]]).
- **Gefahrenwarnungen aus (Test des Nutzers):** `global.hazard_warnings_shown=false` in `hazard_fx`; Zeitpunkte und Treffer unverändert, die Kugel des Lobs bleibt sichtbar. Wieder an: den Wert auf `true` setzen.
- **Alte Effekte weichen neuen:** Wo ein Codex-Bogen eine Attacke zeigt, entfallen Zauberkreis, Druckring, Funken, Felder und großes Licht derselben Attacke (Flag `board`, [[Klassen & Startwaffen]]). Schaden, Geschosse und der Flug des Sterns bleiben.
- **Name „Held“** in Charakterwahl, Pausemenü, Review-Center und `analyze_career.py`; Klassenschlüssel `Sword` bleibt.

## Tests (03.12. spätabends)
- docs, anchors, static, regression 841, feature 1165, boss 199, level 48, classes 151, visual 30, world 100 PASS (Stufe 3; boss mit dem bekannten Absturzcode beim Beenden nach vollständigem Ergebnis). Danach docs PASS. Messung K41 ausgewertet (`analyze_career.py`).
- **Kreis am Behemoth (Nutzer-Screenshot):** Licht der Feuerball-Einschläge am Bosskörper (`spell_impact_light`, Radius bis 2× Explosion), mehrere Blitze gestapelt und an der Lichtkarte gekappt → Scheibe mit Kante. Behebung in K46 Block 1 (weiches Licht, Obergrenzen, kein Stapeln).

## Offen (nur zur Information; was als Nächstes kommt, entscheidet der Nutzer)
- **K46** (Nutzer 03.12. nachts, vor K42): Stilregelwerk und komplette Überarbeitung aller Effekte; Codex zeichnet das Gestaltete, Claude baut Technik und Einbau. Einziger Halt: Wahl der Fassung.
- **K42** (nach K46): seltene Gegner mit Eigenschaften, stärkere Eliten, Frostnova.
- **K43, K44:** Glossar mit Dev-Fenster; Farbkonzept in drei Fassungen samt Blitzfarbe.
- **Klassenunterschied im Tempo** (Balancing, Empfehlung: erst drei Läufe je Klasse).
- **Warnungen:** Entscheidung des Nutzers nach dem Test, wo es sie braucht.
- **Alter Name „Schwertmeister“** in mehreren Designdokumenten und Tabellen ([[Bugs & Ideen]]).
- **Fusionspartner verliert die Rang-9-Stufe** (seit K36): Einzeiler in `spell_awake`, wartet auf Freigabe.
- **Spieltest:** Talentbaum, Figuren und Effekte, K40, K41, K45.
- **K37 Rest** (Testmenü, Titelmenü, Paare im Pausemenü, HUD, Testraum), **K34/K35 Rest** (Minibosse, Attacken in 3D, Länge der Drachenattacken).
- **Leistung:** Bosskämpfe über 16,7 ms; YYC wäre der große Hebel (braucht Visual Studio).

## Bekannte Bugs / Risiken
- **GameMaker schreibt alte Fassungen zurück:** beim Öffnen „Neu laden“.
- Absturzcode 0xC0000005 der Testprogramme (Tonsystem, Ursache offen, [[Bugs & Ideen]]).
- Nicht von Claude: `.cache/` und Codex-Ordner im ArtPack liegen unversioniert; dort nichts überschreiben oder löschen.
