---
tags: [handoff, status]
updated: 2026-12-15
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 15.12.2026** · Auftrag in drei Teilen (Nutzer: „mach einfach, fang mit dem talenten“) fertig: Teil 3 Talentnetz, Teil 1 Fenster je Auto-Hit, Teil 2 Gegnerzustand und ferne Gegner, je ein Commit. Kein Push.

## Für Codex: Auftrag K68 (15.12.2026)
- Auftrag: `FirstGame_ArtPack/AUFTRAG_CODEX_FAEHIGKEITEN_3D_2026-12.md` (Fähigkeiten der Ausgabe 01 mit 3D-Bausteinen, zuerst eine Probe mit Aufnahme und Messwerten für den Nutzer).
- Codex' Arbeit daran liegt nicht committet im Arbeitsordner (`form_skill3d`, `sh_skill3d`, `datafiles/skill3d`, `build_skill3d.py`, Änderungen an `form_kette`, `form_geschoss`, `form_faecher`, Harnesses, Doku). Claude hat davon nichts committet.
- Für den Einbau (K67): Weltebene 1920×1080 (`APP_W`, `APP_H`, `APP_K`); gemalte Bilder über `paint_begin`/`paint_end`; Mipmaps nie je Zeichnung umschalten ([[Rendering & Pixelraster]]).
- Testläufe nie gleichzeitig mit Claude starten; der PC startete unter paralleler Last zweimal neu.

## Talentnetz (Teil 3, 15.12.)
- Je Klasse ein Netz wie in Path of Exile 2: ein Talentpunkt je Knoten, lernbar am Kompass oder neben einem erlernten Knoten, große Knoten in fester Reihenfolge, verlernen nur ohne abgeschnittene Knoten. Die großen Knoten kosten auf dem günstigsten Weg so viele Klassenpunkte wie vorher (3, 8, 11, 15).
- Alte Spielstände bekommen ihre Talentpunkte einmal zurück (Meldung im Spiel); gekaufte Elementversionen bleiben.
- Lage und Linien: `tests/tools/ui/talent_net.py` erzeugt `scripts/talent_net_data` (`--check` läuft in der Suite `docs`, `--preview DIR` malt je Klasse ein Bild). Regeln: [[Talente]] „Talentnetz“; Soll: [[Progression & Builds]] „Talentbaum“; Plan und Ergebnis: [[Roadmap & Vertical Slice]] K69.
- Tests: in einer sauberen Kopie ohne Codex' Änderungen Kompilieren und Stufe 2 PASS (docs, effects, anchors, static, regression 628, feature 1508, level 46, review 23); boss, visual, world NOT RUN (nicht im Plan der Stufe 2). Aufnahme des Talentreiters aller Klassen mit `visual-qa` geprüft: Klassenname und Beschriftungen wurden von Knoten und Linien gekreuzt (behoben, Schilder); offene Befunde in [[Bugs & Ideen]] „Talentnetz“. Nicht abgenommen: Lage und Linien sind eine erste Fassung des Agenten.

## Fenster je Auto-Hit (Teil 1) und Gegner (Teil 2), 15.12.
- Shift auf Auto-Hit 7, 8 oder 9 erklärt jetzt genau diesen Hit in jeder Klasse (vorher Hit 6); Regen, Novae, Folge, Abschluss-Hits und Makellos mit den Zahlen der Angriffe ([[Talente]]). Tests: docs, effects, anchors, feature PASS (1512, zweiter Lauf; der erste brach ohne Meldung ab).
- Teil 2: `ObjectMonster` legt seine Felder in Create an, Step, Draw und die Gegnerhelfer lesen sie direkt statt je Bild mit `variable_instance_exists`. Außerhalb der Zeichenfläche rechnet ein einfacher Läufer jedes zweite Bild mit doppeltem Schritt (`enemy_step_k`; Ausnahmen und Regeln: [[Gegner & Spawns]]).
- Messung im direkten Vergleich: 0,2–0,5 ms je Bild bei 190 Gegnern, kleiner als die Laufschwankung. In `horde` und `rare_salvo` stehen alle Gegner in der Zeichenfläche, dort greift die Fern-Regel nicht. `rare_salvo` bleibt FAIL (95 % ≤ 43,7 ms, Grenze 33,4).
- Tests Teil 2 (saubere Kopie): Kompilieren PASS; Stufe 3 PASS: docs, effects, anchors, static, regression 628, feature 1516, boss 423, level 46, visual 42, world 175; Prüfer `qa` ohne offenen Befund (die neue Prüfung „ferne Läufer“ fand den Fehler in `w3_nav_dir`, behoben).

## K67: Stand
- Jedes Level zeichnet in 1920×1080, der Laubpavian ist die Horde des Tempels, Hofbosse, Fundstücke und Lichtpunkte sind gemalt. Nicht abgenommen. `rare_salvo` ist FAIL (Wald 38,3 ms, Grenze 33,4 ms; vor K67 38,8 ms). Details: [[Roadmap & Vertical Slice]] K67.

## Offen (Information)
- Leistung: `rare_salvo` über der Grenze; größter Hebel bleibt YYC (laut Nutzer später), danach die Gegner im Bild ([[Bugs & Ideen]] K61).
- Talentnetz: Abnahme durch den Nutzer. „Fortschritt zu schnell“ ([[Bugs & Ideen]] 7) löst das Netz nicht. `req` in `talent_definitions` wird nicht mehr gelesen.
- K67: Abnahme; die Paviane wirken weicher als die Pixelfiguren; `rare_salvo` über der Grenze ([[Bugs & Ideen]] K67).
- Boss-Attacken werden 3D, in einem eigenen Auftrag ([[Boss-Design]] E3).
- Die Hörprobe der Waldmusik steht aus. Unversioniert liegt `FirstGame_ArtPack/audio/level1_music_concept_2026-11/`; löschen nur nach Rückfrage.
- Fremde Änderungen bleiben erhalten: Projektdatei (IDE-Sortierung), Spawner, Berichte, `QA/data` und Codex' K68.
- GameMaker-IDE: Nach dem Öffnen bei geänderten Dateien „Neu laden“ wählen. Neu ist das Skript `talent_net_data`.
