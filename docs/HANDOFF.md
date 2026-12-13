---
tags: [handoff, status]
updated: 2026-12-13
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 13.12.2026** · K62 „Fähigkeiten“: **Pakete Fläche, Nova, Beschwörung und Geschoss sind gebaut** (4 von 15). Nicht abgenommen, erste Werte ungetestet. Der Bau läuft in derselben Sitzung weiter.

## Als Nächstes
- **Paket Fächer**, danach Strahl, Kette, Regen, Wirbel, Welle, Aura, Schild, Begleiter, Schritt, Wall. Regeln: [[Formen & Elemente]] 7. Ohne Rückfragen, je Paket ein Commit mit Tests, `qa`, Aufnahme und Doku.
- **Weniger Verbrauch (Nutzer 13.12.):** kein `visual-qa` mehr für K62, `qa` einmal je Paket auf dem günstigeren Modell; Schritte bündeln, wenige Bilder ansehen ([[DECISIONS]]).
- **Muster für jedes Paket:** `scripts/form_nova` (Werte, Wurf, Schritt, Text, Bild), die Einträge `OWN` in `tests/tools/build_spell_v2_catalog.py`, Feature-Suite Stufe 22, Aufnahme `record_scene.py ownsheet --ability <Form> --spell-level 1` und `9`. Beschrieben in [[Zauber & Passiva]] „Eigene Fähigkeiten der Formen“.
- **Im Spiel ansehen (neu):** Geschoss (Spürklinge, Eisblume, Donnerkeil, Rammwind, Walzstein, Pilgerlicht, Seelenfresser).
- **Code aufräumen (später, Nutzer 12.12.):** nur tote Funktionen und Ressourcen; nach dem Bau von K62.

## Stand
- **Geschoss:** sieben eigene Fähigkeiten (Spürklinge 401 ohne Element, 601–606 je Element; Feuer bleibt der Feuerball 101). Der Rammwind trägt einen Gegner mit, der Walzstein rollt durch die Reihe, der Seelenfresser verschlingt schwache Gegner und heilt.
- **Halb fertig, nicht im Repo:** Fächer, Strahl, Kette, Regen sind in der zweiten Arbeitskopie fertig gebaut und geprüft; Wirbel, Welle, Aura, Schild, Begleiter, Schritt, Wall sind als Entwurf geschrieben. Die zweite Arbeitskopie (`%LOCALAPPDATA%\FirstGame-Worktree`) wird am Ende des Baus entfernt.
- **Noch zu ersetzen:** Bebenschritt entfällt im Paket Welle (die Lawine ersetzt ihn).

## Tests (13.12.)
- **Stufe 3:** docs, effects, anchors, static PASS; regression 628, feature 1367 (davon 14 neue zu Geschoss), boss 287, level 46, world 169, visual 30 PASS.
- **Aufnahme** `ownsheet --ability 401` Rang 1: PASS, keine Ausnahmen; vom Agenten angesehen. Rang 9: NOT RUN. `qa` einmal (günstigeres Modell): kein Befund im Code.
- **perf, Simulationen:** NOT RUN. `visual-qa`: nicht gelaufen (Entscheidung des Nutzers 13.12.); die Bilder hat nur der Agent angesehen.

## Offen (Information)
- **Gebaute Pakete ([[Bugs & Ideen]] 64):** erste Werte ungetestet; aufrechte Teile liegen immer über Figuren und Lebensbalken; ab Rang 6 sind Felder und Kreise sehr groß; Leistung vieler Effekte nicht gemessen.
- **Geschoss:** an Wänden und Säulen enden Rammwind und Walzstein früher; der Seelenfresser wurde neu gezeichnet (zwei Kiefer mit Zähnen), weil die erste Fassung einer bekannten Spielfigur glich.
- **K62 allgemein:** die sechs fehlenden Reaktionen und eigene Wahlränge sind nicht Teil des Baus; Karte: nur der Name.
- **Drache 3D:** nicht abgenommen. **Welt 3D:** weicher dunkler Streifen jenseits des Südrands.
- **Wartet auf Codex (nicht K62):** Samurai-Combos, Symbole der Reaktionen, Morgenstern, Gegner des Versunkenen Tempels, Waldböden.
- **GameMaker:** Beim Öffnen „Neu laden“ wählen. `ObjectSpawner/Step_0.gml` und die IDE-Sortierung in `FirstGame.yyp` bleiben uncommittet. Kein Push.
