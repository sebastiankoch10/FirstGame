---
tags: [handoff, status]
updated: 2026-12-04
agent: Claude
---
# Übergabe (wird nach jeder Aufgabe überschrieben, max. ~40 Zeilen)

**Zuletzt dran:** Claude, 04.12.2026: K46 Rest („mach den rest fertig“): Technikbuch von Codex auf allen Bossen, Begleitern und Rang 9. Davor Block 1–4 und Block 0 (Fassung B).

## Stand
- **Regelwerk** in [[Visuelles Leitbild & Animation]] 8; Nachschlagewerk mit Bewertung „heute“ und Bildern vom 04.12.: [[Techniken & Farben]]. Farben: Fassung B „Sternlicht“ (`scripts/style_colors`).
- **Im Spiel** (`scripts/technique_fx`, Import `python tests/tools/vfx/import_techniques.py [--check|--report]`, 78 Sprites; Details [[Licht, Wetter & Effekte]]):
  - Einschlag, Fall, Lichtsäule, Aura mit Bruch, Wirbel (Block 2–4); neu: Flug (Frostlanze, Seelen, alle Bossgeschosse, Wurfkugel), Kette an jedem Ziel, Fläche für bleibende Bossflächen, Einschlag für jeden kurzen Bossschlag, Fall vor Meteor/Eisregen der Zwillinge, Staubkranz, Beschwörung und Vergehen aller Begleiter, Haki-Kranz über jeder eigenen Technik auf Rang 9.
  - Drache: Zündung der drei Strahldurchgänge ohne Blitz am Maul (der Kopf überstrahlte deshalb). Dornen Erde statt Feuer. Elementfarben aus der Tabelle; feste Farben nur noch für Material, Oberfläche, Lesbarkeit, Klassenfarben und Ersatzzeichnungen (DECISIONS).
  - Bleiben wie bisher: Feuerball-Flug, Feuerstrahl, Gravitationsbrunnen, Kettenblitz-Form (Nutzer 04.12.); Welle/Ring und Schlagbögen (Codex arbeitet sie aus).
- **Aufnahmen:** `record_scene.py techbook --passives 9`, `techboss`, `techfoe --boss behemoth|twins --minute N`, `techmini`; Zustand je Bild in `dragon/shots.json`.

## Tests (04.12.)
- Aufnahmen techbook, techboss, techfoe (Behemoth, Zwillinge), techmini PASS; `import_techniques.py --check` 0 Befunde. `qa.py` Stufe 3 PASS: regression 841, feature 1165, boss 199, level 48, classes 151, visual 30, world 100, docs, anchors, static.

## Offen (nur zur Information; was als Nächstes kommt, entscheidet der Nutzer)
- **Wartet auf Codex:** Welle/Ring (Feuerringe, Flügelsturm, Sumpfwelle, Brut-Ring, Feuer-Eis-Ring, Duale Nova, Bodenriss, Glutspur, Klingenwirbel), Schlagbögen, Ritter und Klon, Körperaura der Eliten ([[Bugs & Ideen]]).
- **15 Bausteine** (Bodenmal, Krater, Rauch, Verästelung u. a.) noch nicht eingebaut: Zusammensetzen je Attacke nach [[Techniken & Farben]] 5, eigener Block.
- Schwach laut Technikbuch: Kettenblitz Rang 6 (Wolke) und Rang 9 (Haki sehr dicht), Feuerbogen, Magmafläche, Meteor ohne Körper, Verfallsblüte blass, Giftflächen als Kristalle; Waldgegner nicht neu aufgenommen.
- **Vorschläge zum Technikbuch:** Baustein „Nachbild“; eigene Rampe für Wind; Haki beim Kettenblitz nur am ersten und letzten Ziel.
- **K42** (nach K46), **K43** Glossar; Klassenunterschied im Tempo; Warnungen im Test aus; alter Name „Schwertmeister“ in Dokumenten; Fusionspartner verliert Rang 9; Spieltest K40, K41, K45; K37-, K34/K35-Rest; Leistung der Bosskämpfe.

## Bekannte Bugs / Risiken
- **GameMaker schreibt alte Fassungen zurück:** beim Öffnen „Neu laden“ (seit 04.12. 17 neue Sprites `spr_tech_*` in der Projektdatei).
- Absturzcode 0xC0000005 der Testprogramme (Tonsystem, Ursache offen, [[Bugs & Ideen]]).
- Andere lokale Codex-Ordner und `.cache/` nicht überschreiben oder löschen.
