---
tags: [handoff, status]
updated: 2026-12-13
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 13.12.2026** · K62 „Fähigkeiten“: **Pakete Fläche, Nova, Beschwörung, Geschoss, Fächer, Strahl, Kette, Regen, Wirbel, Welle, Aura, Schild und Begleiter sind gebaut** (13 von 15). Nicht abgenommen, erste Werte ungetestet. Der Bau läuft in derselben Sitzung weiter.

## Als Nächstes
- **Paket Schritt**, danach Wall. Regeln: [[Formen & Elemente]] 7. Ohne Rückfragen, je Paket ein Commit mit Tests, `qa`, Aufnahme und Doku.
- **Weniger Verbrauch (Nutzer 13.12.):** kein `visual-qa` mehr für K62, `qa` einmal je Paket auf dem günstigeren Modell; Schritte bündeln, wenige Bilder ansehen ([[DECISIONS]]).
- **Muster für jedes Paket:** `scripts/form_nova` (Werte, Wurf, Schritt, Text, Bild), die Einträge `OWN` in `tests/tools/build_spell_v2_catalog.py`, Feature-Suite Stufe 22, Aufnahme `record_scene.py ownsheet --ability <Form> --spell-level 1` und `9`. Beschrieben in [[Zauber & Passiva]] „Eigene Fähigkeiten der Formen“.
- **Im Spiel ansehen (neu):** Begleiter (Eisenhund, Glutmotte, Schneehermelin, Blitzwiesel, Schattenkatze).
- **Code aufräumen (später, Nutzer 12.12.):** nur tote Funktionen und Ressourcen; nach dem Bau von K62.

## Stand
- **Begleiter:** fünf eigene Tiere (Eisenhund 503 ohne Element, 720–722, 726; Wind, Erde und Licht bleiben). Figuren des Agenten als Tonkarten (`tests/tools/art/wesen`). Der frühere Lichtpunkt, der schoss, entfällt.
- **Halb fertig, nicht im Repo:** Schritt, Wall sind in der zweiten Arbeitskopie fertig gebaut und geprüft; kein weiterer Entwurf. Die zweite Arbeitskopie (`%LOCALAPPDATA%\FirstGame-Worktree`) wird am Ende des Baus entfernt.
- **Noch zu ersetzen:** nichts mehr; der Bebenschritt ist mit dem Paket Welle entfallen.

## Tests (13.12.)
- **Stufe 3 (Endstand aller 15 Pakete, ein Lauf):** docs, effects, anchors, static PASS; regression 628, feature 1492 (davon 8 neue zu Begleiter), boss 287, level 46, world 169, visual 30 PASS.
- **Dieser Zwischenstand (Paket Begleiter):** im Projektordner Kompilieren PASS und `docs`; in der zweiten Arbeitskopie feature PASS (1472 Prüfungen), effects und anchors PASS, dazu die Aufnahme. Stufe 3 für den Zwischenstand: NOT RUN; nach zwei unerwarteten Neustarts des PCs gibt es einen einzigen Gesamtlauf über den Endstand in einer sauberen Kopie neben dem Projekt ([[DECISIONS]] 13.12.). Die Angleichung nach `qa` (kein Fluch auf Bosse) kam nach diesem Lauf; sie ist kompiliert und mit dem Endstand geprüft.
- **Aufnahme** `ownsheet --ability 503` Rang 1: PASS, keine Ausnahmen; vom Agenten angesehen. Rang 9: NOT RUN. `qa` einmal (günstigeres Modell): kein Befund im Code; eine Anmerkung (der Fluch der Schattenkatze traf auch Bosse), angeglichen.
- **perf, Simulationen:** NOT RUN. `visual-qa`: nicht gelaufen (Entscheidung des Nutzers 13.12.); die Bilder hat nur der Agent angesehen.

## Offen (Information)
- **Gebaute Pakete ([[Bugs & Ideen]] 64):** erste Werte ungetestet; aufrechte Teile liegen immer über Figuren und Lebensbalken; ab Rang 6 sind Felder und Kreise sehr groß; Leistung vieler Effekte nicht gemessen.
- **K62 allgemein:** die sechs fehlenden Reaktionen und eigene Wahlränge sind nicht Teil des Baus; Karte: nur der Name.
- **Drache 3D:** nicht abgenommen. **Welt 3D:** weicher dunkler Streifen jenseits des Südrands.
- **Wartet auf Codex (nicht K62):** Samurai-Combos, Symbole der Reaktionen, Morgenstern, Gegner des Versunkenen Tempels, Waldböden.
- **GameMaker:** Beim Öffnen „Neu laden“ wählen. `ObjectSpawner/Step_0.gml` und die IDE-Sortierung in `FirstGame.yyp` bleiben uncommittet. Kein Push.
