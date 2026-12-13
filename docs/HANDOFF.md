---
tags: [handoff, status]
updated: 2026-12-13
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 13.12.2026** · K62 „Fähigkeiten“: **Pakete Fläche, Nova und Beschwörung sind gebaut** (3 von 15). Nicht abgenommen, erste Werte ungetestet. Der Bau läuft in derselben Sitzung weiter.

## Als Nächstes
- **Paket Geschoss**, danach Fächer, Strahl, Kette, Regen, Wirbel, Welle, Aura, Schild, Begleiter, Schritt, Wall. Regeln: [[Formen & Elemente]] 7. Ohne Rückfragen, je Paket ein Commit mit Tests, `qa`, Aufnahme und Doku.
- **Weniger Verbrauch (Nutzer 13.12.):** kein `visual-qa` mehr für K62, `qa` einmal je Paket auf dem günstigeren Modell; Schritte bündeln, wenige Bilder ansehen ([[DECISIONS]]).
- **Muster für jedes Paket:** `scripts/form_nova` (Werte, Wurf, Schritt, Text, Bild), die Einträge `OWN` in `tests/tools/build_spell_v2_catalog.py`, Feature-Suite Stufe 22, Aufnahme `record_scene.py ownsheet --ability <Form> --spell-level 1` und `9`. Beschrieben in [[Zauber & Passiva]] „Eigene Fähigkeiten der Formen“.
- **Im Spiel ansehen (neu):** Beschwörung (Eisenwächter, Lavakröte, Winterwölfe, Donnerluchs, Sturmfalke, Sandwurm, Lichtkranich, Nachtraben).
- **Code aufräumen (später, Nutzer 12.12.):** nur tote Funktionen und Ressourcen; nach dem Bau von K62.

## Stand
- **Beschwörung:** je Element ein eigenes Wesen (690–696; ohne Element der Eisenwächter 410). Ein Wesen bleibt acht Sekunden, ab Rang 6 erscheinen zwei. Die Figuren zeichnet der Agent als Tonkarten (`tests/tools/art/wesen`), das Spiel färbt sie.
- **Gelöscht:** Sturmtotem 124 und Seelenernte 121 samt Wahlrängen, Tests und Grafik (ersetzt durch Donnerluchs und Nachtraben).
- **Werkzeuge:** `FG_TEST_COPY=2` lässt Tests aus einer zweiten Arbeitskopie neben dem Hauptprojekt laufen; `collect_captures` verträgt das seit 13.12. ([[Tests & QA]]).
- **Halb fertig, nicht im Repo:** Geschoss ist dort fertig gebaut und geprüft, Fächer in Arbeit; Strahl, Kette, Regen, Wirbel und Welle sind als Entwürfe geschrieben, noch nie übersetzt. Die zweite Arbeitskopie (`%LOCALAPPDATA%\FirstGame-Worktree`) wird am Ende des Baus entfernt.
- **Noch zu ersetzen:** Bebenschritt entfällt im Paket Welle (die Lawine ersetzt ihn).

## Tests (13.12.)
- **Stufe 3:** docs, effects, anchors, static PASS; regression 628, feature 1353 (davon 19 neue zur Beschwörung), boss 287, level 46, world 169, visual 30 PASS.
- **Feature-Suite:** im vollen Lauf einmal FAIL durch einen Absturz des Testwerkzeugs (kein Prüfungsfehler; Ursache behoben), danach allein wiederholt: PASS.
- **Aufnahmen** `ownsheet --ability 410` Rang 1 und Rang 9: PASS, keine Ausnahmen; Rang 1 angesehen. `qa` einmal (günstigeres Modell): kein schwerer Befund, ein kleiner behoben (getragene Elite wird jetzt gehoben gezeichnet).
- **perf, Simulationen:** NOT RUN. `visual-qa`: nicht gelaufen (Entscheidung des Nutzers 13.12.); die Bilder hat nur der Agent angesehen.

## Offen (Information)
- **Gebaute Pakete ([[Bugs & Ideen]] 64):** erste Werte ungetestet; aufrechte Teile liegen immer über Figuren und Lebensbalken; ab Rang 6 sind Felder und Kreise sehr groß; Leistung vieler Effekte nicht gemessen.
- **Beschwörung:** in dichten Gruppen stehen Kranich und Wächter teils hinter Gegnern; der Übungsgegner wird von Wölfen eingefroren und vom Wurm geworfen, Falke und Verschlingen sparen ihn aus.
- **K62 allgemein:** die sechs fehlenden Reaktionen und eigene Wahlränge sind nicht Teil des Baus; Karte: nur der Name.
- **Drache 3D:** nicht abgenommen. **Welt 3D:** weicher dunkler Streifen jenseits des Südrands.
- **Wartet auf Codex (nicht K62):** Samurai-Combos, Symbole der Reaktionen, Morgenstern, Gegner des Versunkenen Tempels, Waldböden.
- **GameMaker:** Beim Öffnen „Neu laden“ wählen. `ObjectSpawner/Step_0.gml` und die IDE-Sortierung in `FirstGame.yyp` bleiben uncommittet. Kein Push.
