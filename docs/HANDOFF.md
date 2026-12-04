---
tags: [handoff, status]
updated: 2026-12-04
agent: Claude
---
# Übergabe (wird nach jeder Aufgabe überschrieben, max. ~40 Zeilen)

**Zuletzt dran:** Claude, 04.12.2026: K46 Block 1–4, Technikbuch von Codex im Spiel. Davor Block 0 (Fassung B, Feedback zur Farbtafel) und die Lieferung von Codex (11 Grundtechniken, 18 Bausteine, 9 Formen).

## Stand
- **Regelwerk** in [[Visuelles Leitbild & Animation]] 8; Nachschlagewerk mit Bewertung „heute“ je Technik und allen Attacken: [[Techniken & Farben]] (Bilder vom 04.12. nach Block 4). Farben: Fassung B „Sternlicht“ (`scripts/style_colors`).
- **Block 1** Licht und Farben aus der Tabelle (`style_kind_element`, Treffer, Geschosse, Strahl, Status, Entladungen, Teile der Fähigkeiten); Feuerringe tragen ihr Licht auf dem Band (der Drache leuchtet nicht mehr grün).
- **Block 2–4** ([[Licht, Wetter & Effekte]], Abschnitt „K46 Block 1–4“): `scripts/technique_fx` zeichnet die Bögen von Codex in drei Ebenen, 1:1 und in ganzen Faktoren, nachgefärbt mit dunklem Fuß (`sh_fx_ramp` `u_cut`). Import `python tests/tools/vfx/import_techniques.py [--check|--report]` (61 Sprites `spr_tech_*`/`spr_form_*`, ca. 27 MB Bilder).
  - Im Spiel: Einschlag (Feuerball 1/6/9, Sonnenurteil, Drache Meteor und Magma), Fall (Sternenfall), Lichtsäule (Sonnenurteil), Aura mit Bruch (Splitterschild, Lebensschild, Bollwerk), Wirbel (Feuer- und Magmawirbel des Drachen).
  - Figuren von Codex in acht Richtungen: Hirschgeist, Lichtfee, Moosgolem, Sturmtotem, Eisgolem, Frostwolf, Phönix, Sturmadler, Falke ([[Charaktergrafik]]).
  - Bleiben wie bisher (Nutzer 04.12.: Ausarbeitung bei Codex): Schlagbögen der Hits, Welle/Ring; ebenso Feuerball-Flug, Feuerstrahl, Gravitationsbrunnen, Kettenblitz.
- Aufnahmen: `record_scene.py techbook --passives 6` (mit Begleitern der Entladungen) und `techboss`.

## Tests (04.12.)
- Aufnahmen `techbook` und `techboss` PASS; `import_techniques.py --check` 0 Befunde. `qa.py` Stufe 3 PASS: regression 841, feature 1165, boss 199, level 48, classes 151, visual 30, world 100, docs, anchors, static (docs nach Einsortieren der 62 neuen Ressourcen in den IDE-Ordnerbaum).

## Offen (nur zur Information; was als Nächstes kommt, entscheidet der Nutzer)
- **K46 Rest:** Block 4 für Behemoth, Zwillinge, Minibosse; Block 5 Gegner; Bögen von Codex, die noch nicht eingebaut sind (Flug, Strahl, Fläche, Kette, Beschwörung, 17 Bausteine); Haki-Kranz auf Rang 9; Erscheinen und Vergehen der Begleiter; Ritter und Klon ohne Form ([[Bugs & Ideen]]).
- **Drache:** Kopf überstrahlt am Ende des Feuerstrahls (Verdacht Strahlkern mit Bloom, nicht das Licht); Feuerringe noch aus Flammenhütchen; Meteor ohne fallenden Körper.
- Feste RGB-Werte in `hazard_looks`, `combo_charges`, `spell_variants`, `abilities_v3` u. a. (meist Darstellungen, die auf Codex warten).
- **Vorschläge zum Technikbuch:** Baustein „Nachbild“; eigene Rampe für Wind.
- **K42** (nach K46), **K43** Glossar; Klassenunterschied im Tempo; Warnungen im Test aus; alter Name „Schwertmeister“ in Dokumenten; Fusionspartner verliert Rang 9; Spieltest K40, K41, K45; K37-, K34/K35-Rest; Leistung der Bosskämpfe.

## Bekannte Bugs / Risiken
- **GameMaker schreibt alte Fassungen zurück:** beim Öffnen „Neu laden“ (seit 04.12. neues Skript `technique_fx` und 61 Sprites in der Projektdatei).
- Absturzcode 0xC0000005 der Testprogramme (Tonsystem, Ursache offen, [[Bugs & Ideen]]).
- Andere lokale Codex-Ordner und `.cache/` nicht überschreiben oder löschen.
