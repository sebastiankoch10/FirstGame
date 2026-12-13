---
tags: [handoff, status]
updated: 2026-12-13
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 13.12.2026** · K62 „Fähigkeiten“: **Pakete Fläche, Nova, Beschwörung, Geschoss und Fächer sind gebaut** (5 von 15). Nicht abgenommen, erste Werte ungetestet. Der Bau läuft in derselben Sitzung weiter.

## Als Nächstes
- **Paket Strahl**, danach Kette, Regen, Wirbel, Welle, Aura, Schild, Begleiter, Schritt, Wall. Regeln: [[Formen & Elemente]] 7. Ohne Rückfragen, je Paket ein Commit mit Tests, `qa`, Aufnahme und Doku.
- **Weniger Verbrauch (Nutzer 13.12.):** kein `visual-qa` mehr für K62, `qa` einmal je Paket auf dem günstigeren Modell; Schritte bündeln, wenige Bilder ansehen ([[DECISIONS]]).
- **Muster für jedes Paket:** `scripts/form_nova` (Werte, Wurf, Schritt, Text, Bild), die Einträge `OWN` in `tests/tools/build_spell_v2_catalog.py`, Feature-Suite Stufe 22, Aufnahme `record_scene.py ownsheet --ability <Form> --spell-level 1` und `9`. Beschrieben in [[Zauber & Passiva]] „Eigene Fähigkeiten der Formen“.
- **Im Spiel ansehen (neu):** Fächer (Klingenfächer, Glutodem, Kristallfächer, Blitzschere, Schwalbenflug, Geröllwurf, Sternensaat, Nachtkrallen).
- **Code aufräumen (später, Nutzer 12.12.):** nur tote Funktionen und Ressourcen; nach dem Bau von K62.

## Stand
- **Fächer:** acht eigene Fähigkeiten (Klingenfächer 402 ohne Element, 610–616 je Element). Der Klingenfächer wirft vier Messer statt fünf (Rahmen der Form).
- **Halb fertig, nicht im Repo:** Strahl, Kette, Regen, Wirbel, Welle sind in der zweiten Arbeitskopie fertig gebaut und geprüft; Aura, Schild, Begleiter, Schritt, Wall sind als Entwurf geschrieben. Die zweite Arbeitskopie (`%LOCALAPPDATA%\FirstGame-Worktree`) wird am Ende des Baus entfernt.
- **Noch zu ersetzen:** Bebenschritt entfällt im Paket Welle (die Lawine ersetzt ihn).

## Tests (13.12.)
- **Stufe 3:** docs, effects, anchors, static PASS; regression 628, feature 1383 (davon 16 neue zu Fächer), boss 287, level 46, world 169, visual 30 PASS.
- **Wo gelaufen:** Stufe 3 in einer sauberen Kopie genau dieses Stands neben dem Projekt ([[DECISIONS]] 13.12.); im Projektordner selbst Kompilieren PASS und `docs`. Ein Gesamtlauf im Projektordner folgt nach dem letzten Paket.
- **Aufnahme** `ownsheet --ability 402` Rang 1: PASS, keine Ausnahmen; vom Agenten angesehen. Rang 9: NOT RUN. `qa` einmal (günstigeres Modell): ein Befund (der Schwalbenflug hielt an Bossen an, die Tabelle sagt „durch alle Gegner“), behoben.
- **perf, Simulationen:** NOT RUN. `visual-qa`: nicht gelaufen (Entscheidung des Nutzers 13.12.); die Bilder hat nur der Agent angesehen.

## Offen (Information)
- **Gebaute Pakete ([[Bugs & Ideen]] 64):** erste Werte ungetestet; aufrechte Teile liegen immer über Figuren und Lebensbalken; ab Rang 6 sind Felder und Kreise sehr groß; Leistung vieler Effekte nicht gemessen.
- **Fächer:** der Klingenfächer wirft vier Messer, der Bogen zeigt fünf (Rahmen der Form, [[DECISIONS]]).
- **K62 allgemein:** die sechs fehlenden Reaktionen und eigene Wahlränge sind nicht Teil des Baus; Karte: nur der Name.
- **Drache 3D:** nicht abgenommen. **Welt 3D:** weicher dunkler Streifen jenseits des Südrands.
- **Wartet auf Codex (nicht K62):** Samurai-Combos, Symbole der Reaktionen, Morgenstern, Gegner des Versunkenen Tempels, Waldböden.
- **GameMaker:** Beim Öffnen „Neu laden“ wählen. `ObjectSpawner/Step_0.gml` und die IDE-Sortierung in `FirstGame.yyp` bleiben uncommittet. Kein Push.
