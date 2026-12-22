---
tags: [handoff, status]
updated: 2026-12-22
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 22.12.2026** · Branch `entwicklung` · Dauerauftrag des Nutzers läuft ([[Roadmap & Vertical Slice]] „Dauerauftrag“): ohne Halt und ohne Rückfragen, je Teil ein Commit und Push.

## Stand des Dauerauftrags
1. **K82 fertig gebaut, nicht abgenommen:** Fähigkeiten je Rang schwächer (`tests/tools/godot/ability_tune.json`, Grundformen ohne Element nur halb so stark), niemand wird dauerhaft festgehalten, Karussell stößt statt zu werfen, Heilung als sechste passive Form (301, 750–756, beim ersten Aufstieg im Angebot), Bosskämpfe 2 bis 3 Minuten (`Bosses.LIFE_K`), Eliten schwächer. Messverfahren: [[Godot-Fassung]] „Balancing der Godot-Fassung“.
2. **Als Nächstes K83** (Licht und Kontrast, Bossangriffe, Aussehen aller Fähigkeiten): zuerst kurzer Plan in der Roadmap, dann bauen.
3. **Ganz am Ende: K84 Samurai-Stilprobe** (Nutzer 22.12.). Codex hat Vergleichspakete Arcade und Diorama in `FirstGame_ArtPack/characters/samurai_stilvergleich_2026-12/` übergeben (`README.md` lesen).
4. Übriges aus „Offen“ und [[Bugs & Ideen]] „K81 Godot …“, inklusive Level 4 bis 9 und 24 Talentknoten.
5. Gesamtlauf, Aufnahmen, Bericht mit Abnahmeliste.

## Bisher gebaut in K81 (Godot, nichts abgenommen)
- Pakete 1 bis 7 ganz außer 2a (Samurai neu): Tempel, Horde, Formen und Elemente, Bosse, Arkanistin, Ausrüstung, Talente, Elementarkonto, vier Welten und neun Level, Titel, Spielstände, Pause, Testmodus, Review-Center, Musik. Einzelheiten: [[Godot-Fassung]] und Roadmap.
- Ausprobieren: `& "godot\Spiel starten.cmd" -- …` (PowerShell im Projektordner). Tests: `python tests/tools/godot/run.py test`.

## Tests
Godot-Logik 1839 PASS, 0 FAIL (22.12.). GameMaker-Suiten NOT RUN (nur Godot und Doku geändert).

## Push und fremde Änderungen
`objects/ObjectSpawner/Step_0.gml`, `QA/data`, `tests/reports`, `.cache`, untracked unter `FirstGame_ArtPack/` und `tests/tools/art/build_guardian_poses.py` sind fremd: nicht anfassen, nicht committen.

## Offen: Entscheidungen nur des Nutzers
- Abnahme im Spiel: alle K81-Pakete, K82 (Stärke der Fähigkeiten, Heilung, Karussell, Bosszeiten, Eliten), neue Symbole, Fusion als ein Zauber.
- Alles andere trifft Claude im Dauerauftrag selbst und begründet es in [[DECISIONS]].
