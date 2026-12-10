---
tags: [handoff, status]
updated: 2026-12-10
agent: Codex
---
# Übergabe

**Zuletzt dran: Codex, 10.12.2026** · Auswahl aller 17 Drachenkonzepte dokumentiert ([[Boss-Design]] E2a); noch nicht eingebaut. Parallel läuft Claudes K58-Umsetzung mit fremden uncommitteten Änderungen.

## Als Nächstes ([[Roadmap & Vertical Slice]] K58–K62, je ein Commit, ohne Rückfragen)
- **Soll:** [[Progression & Builds]] „Elementarbehältnisse, Elementarkonto und Fusion“, [[Technische Architektur]] 6 (mindestens 30 FPS), [[DECISIONS]] 10.12. abends; Wünsche im Wortlaut: [[Bugs & Ideen]] 58–67 (offen noch 62, 64–67).
1. **K58** Fusion wieder nur aus zwei aktiven auf Rang 9, Fusionskarte wie vor K54 (alter Code: `git show cea2dae90~1:scripts/reactions/reactions.gml`, `spell_choices_v2`, `spell`, `spell_autocast`; `rx_offers`, `rx_take`, `rx_fused_step`, `spell_fused_partner`). Mit den Formen: `fm_els` muss auch den Partner in `global.rx.fused` finden; eine fusionierte Fähigkeit nimmt kein Element aus dem Ziehmenü.
2. **K59** Ring der Elemente an fertigen großen Knoten (500 Partikel aus dem Konto, dauerhaft, umschaltbar, Vorschau; Code vor K54). Das Konto selbst gibt es seit K57.
3. **K60** Talente jederzeit. 4. **K61** Leistung (perf-Suite, Szenario Rare-Salve, Rares etwa halb so viele Geschosse, `BP_CAP` 300, gebündelt zeichnen). 5. **K62** Designentwurf „Formen mit Identität“. Nicht jetzt: YYC-Compiler.

## Parallel: Codex (10.12., `85dad23c4`)
- Drachen-Effekte: 17 Tafeln A/B/C als Konzeptauswahl für echte 3D-Körper wie bei der Hydra (`FirstGame_ArtPack/bosses/dragon_3d_concepts_2026-12-10/`, Soll [[Boss-Design]] E2a). **Auswahl erfolgt:** siehe [[Boss-Design]] E2a. **Offen:** Einbau und Laufzeitprüfung; nicht Teil von K56–K62. Doku-Prüfung über den Stufen-Runner, kein Gameplay-Code geändert.

## Stand
- **K56:** Ladepunkte der Samurai von links, Partikel-Testknöpfe.
- **K57:** Stufenaufstieg wieder drei Karten. Unten rechts der Bogen mit allen sieben Behältnissen und der Kontosumme (Konzept „B Bogen“). Ein Klick auf ein volles (Pad X) öffnet das Ziehmenü über dem pausierten Spiel (Konzept „B Über dem Spiel“, `scripts/element_drag`). Ein Element je Fähigkeit, ein neues ersetzt das alte. Alle Elemente je Level (80/20), Eliten werfen drei große Partikel eines fremden Elements ab, Elementarkonto im Spielstand.
- **Bis K58** gibt es keine Fusion, **bis K59** bekommen große Knoten im Spiel kein Element.
- **Welt:** nur 3D (`RoomMenu`, `RoomWorld3D`); Akt 1 Wald → Tempel → Versunkener Tempel ([[Level & Welten]]).
- **Balancing:** neue Werte ungetestet (Behältnisse 60 und ×1,8, 80/20, Elite 3 × 6); bestehende Zahlen unverändert.

## Tests (10.12. abends, K57)
- **Stufe 3:** docs, effects, anchors, static PASS; regression 628 PASS (Absturz 0xC0000005 beim Beenden nach vollem Ergebnis, bekannt); feature 1245 PASS; boss 287, level 46, world 165 PASS.
- **Prüfer `qa`:** drei Befunde behoben (alte HUD-Prüfung, Konto lud beim Laufstart nicht neu, Pad A). **`visual-qa`:** Rot, Element am Zeiger, Linie unter den Plätzen, Kontozahl ab 10 000 und Abzeichen behoben; Rest in [[Bugs & Ideen]] K57.
- **Simulationen:** NOT RUN. `qa.py` mit umgeleiteter Ausgabe nur mit `PYTHONIOENCODING=utf-8` ([[Bugs & Ideen]]).

## Offen (Information)
- **K57:** nicht abgenommen, Werte ungetestet ([[Bugs & Ideen]] K57).
- **K52–K55:** nicht abgenommen ([[Bugs & Ideen]]). Der alte Schwertmeister `spr_fg_swordsman_*` liegt noch im Projekt.
- **Wartet auf Codex:** Samurai-Combos, Symbole der Reaktionen, Morgenstern, Gegner des Versunkenen Tempels, Waldböden.
- **GameMaker:** Beim Öffnen „Neu laden“ wählen. `ObjectSpawner/Step_0.gml` und die IDE-Sortierung in `FirstGame.yyp` bleiben uncommittet. Kein Push.
