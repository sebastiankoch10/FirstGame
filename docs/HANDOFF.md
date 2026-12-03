---
tags: [handoff, status]
updated: 2026-12-03
agent: Claude
---
# Übergabe (wird nach jeder Aufgabe überschrieben, max. ~40 Zeilen)

**Zuletzt dran:** Claude, 03.12.2026 vormittags, Einbau der Codex-Grafiken (Roadmap K38/K39); davor Codex, 03.12. 00:29 (Bildlieferung, Commit `178df618`). **Alles lokal committet, nichts gepusht.** GameMaker war offen: beim Öffnen „Neu laden“ wählen (305 neue Sprites, neue Skripte `arcanist_fox`, `attack_fx`).

## Stand
- **Figuren:** Schwertmeister ist jetzt der Held mit Morgenstern (`hero`), die Arkanistin die Figur mit Fuchs (`arcanist`), beide in acht Richtungen aus den Bögen von Codex ([[Charaktergrafik]]). Der Fuchs ist Begleiter (nur Darstellung) und spielt in jedem Hit mit (`scripts/arcanist_fox`).
- **Hit-Posen:** eigene Bögen für Hits 1–9 (Held, Arkanistin) bzw. 7–9 (Samurai, Waldläufer); das Trefferbild jedes Bogens liegt genau auf dem Treffer (`player_hit_contact`, `player_attack_frame`).
- **Effekte:** alle Codex-Bögen mit transparentem Hintergrund als Sprites mit Element-Zeilen; das Spiel dreht sie in jede Angriffsrichtung (`scripts/attack_fx`, [[Klassen & Startwaffen]]). Sie ersetzen die Platzhalter `hit_*`; Entladungen zeigen ihren Bogen über der gezeichneten Form.
- **Werkzeuge:** `tests/tools/characters/import_codex_figures.py` (mit `codex_cells.py`), `tests/tools/vfx/import_attack_fx.py`; beide mit `--check` (0 Befunde) und `--sheet`. `record_scene.py combat --hits 9` filmt alle neun Hits.
- **Entscheidungen** ([[DECISIONS]] 03.12.): Maßstab je Zeile, gespiegelte Rechtsansichten für links, Drehung zur Laufzeit statt acht Zeilen, gemalte Effekte als Kunstpixel 2 × 2 (Kanon 7.3/Q1; Kollision gemeldet).

## Tests (03.12.)
- PASS: docs, anchors, static, regression 841, feature 1155, classes 151, level 48, boss 199, world 100, visual 30 (visual und static nach den letzten Testanpassungen erneut). `import_codex_figures.py --check` und `import_attack_fx.py --check`: 0 Befunde.
- Aufnahmen geprüft (`record_scene.py combat --hits 9`): Held, Arkanistin mit Fuchs, Samurai, Waldläufer; Effekte auf 2 × 2-Kunstpixeln beim Helden.

## Offen (nur zur Information; was als Nächstes kommt, entscheidet der Nutzer)
- **Von Codex neu:** Effekte Arkanistin 9, Waldläufer 4 und Entladung, Samurai Makellos (kein transparenter Hintergrund bzw. ganzes Bild); Posen Arkanistin Hit 5 und 9 (Entwurf 2), Drehen und Landen; Fuchs-Posen je Hit; Hits 1–6 von Waldläufer und Samurai im Spielaussehen; Entladung/Makellos als Posenbögen; Begleiter und Klone als Figuren ([[Bugs & Ideen]]).
- **Sichten und entscheiden:** neue Figuren und Effekte im eigenen Spiel; gemalte Effekte im Pixelbild (2 × 2 oder weich); danach alte Sprites `swordsman`/`mage` entfernen.
- **Aus dem Auftrag 02.12.:** K33 Bot-Messung und Stärke, K34/K35 Rest (übrige Boss- und Zauberattacken in Tiefe), K37 Oberfläche.
- **Leistung der Bosskämpfe:** 23–25 ms je Bild (Posten in [[Bugs & Ideen]]).

## Bekannte Bugs / Risiken
- **GameMaker schreibt alte Fassungen zurück:** beim Öffnen „Neu laden“.
- Absturzcode 0xC0000005 der Testprogramme (Tonsystem, Ursache offen, [[Bugs & Ideen]]).
- Größe der Codex-Effekte von Auge gesetzt; Bodenriss des Helden und Schnitte der Samurai können Gegner überdecken (G5).
- Nicht von Claude: `.cache/` und Codex-Ordner im ArtPack liegen unversioniert; dort nichts überschreiben oder löschen.
