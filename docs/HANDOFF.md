---
tags: [handoff, status]
updated: 2026-12-13
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 13.12.2026** · K62 „Fähigkeiten“: **Pakete Fläche und Nova sind gebaut** (2 von 15). Nicht abgenommen, erste Werte ungetestet. Der Bau läuft in derselben Sitzung weiter.

## Als Nächstes
- **Paket Beschwörung**, danach Geschoss, Fächer, Strahl, Kette, Regen, Wirbel, Welle, dann Aura, Schild, Begleiter, Schritt, Wall. Regeln: [[Formen & Elemente]] 7. Ohne Rückfragen, je Paket ein Commit mit Tests, `qa`, Aufnahme und Doku.
- **Weniger Verbrauch (Nutzer 13.12.):** kein `visual-qa` mehr für K62, `qa` einmal je Paket auf dem günstigeren Modell; Schritte bündeln, wenige Bilder ansehen ([[DECISIONS]]).
- **Muster für jedes Paket:** `scripts/form_nova` (Werte, Wurf, Schritt, Text, Bild), die Einträge `OWN` in `tests/tools/build_spell_v2_catalog.py`, Feature-Suite Stufe 22, Aufnahme `record_scene.py ownsheet --ability <Form> --spell-level 1` und `9`. Beschrieben in [[Zauber & Passiva]] „Eigene Fähigkeiten der Formen“.
- **Im Spiel ansehen:** Fläche (Dornenfeld, Flächenbrand, Winterkreis, Spannungsfeld, Windkäfig, Treibsand, Abgrund) und Nova (Klingenkranz, Feuerrad, Blitzkäfig, Sturmkarussell, Dreibeben, Strahlenkranz, Seelenring).
- **Code aufräumen (später, Nutzer 12.12.):** nur tote Funktionen und Ressourcen; nach dem Bau von K62.

## Stand
- **Nova:** je Element eine eigene Fähigkeit (640, 642–646; Eis bleibt Frostnova 104; ohne Element heißt die Form Klingenkranz 405). Alle teilen den Rahmen der Form: einmal der Schaden der Form an jeden im Kreis, jede verteilt ihn nach ihrem Ablauf.
- **Für alle Formen neu:** Im 3D-Bodengang sind Bodenpixel 1,5 × 2 groß (Linien reißen nicht mehr in Striche); Zeichen über Gegnern stehen über `fm_head_y` frei vom Lebensbalken.
- **Halb fertig, nicht im Repo:** Beschwörung liegt fertig gebaut in einer zweiten Arbeitskopie (`%LOCALAPPDATA%\FirstGame-Worktree`, Feature-Suite dort PASS); Geschoss, Fächer, Strahl, Kette und Regen sind als Entwürfe geschrieben, noch nie übersetzt. Die Arbeitskopie wird am Ende des Baus entfernt.
- **Noch zu ersetzen:** Sturmtotem → Donnerluchs, Seelenernte → Nachtraben (beide im Paket Beschwörung), Bebenschritt entfällt (Pakete Welle und Schritt).
- **Werkzeuge:** Die Projektkopie der Tests läuft über `copy_tree` (unter einer Minute); jede Aufnahme hat ihre eigene Harness-Datei; `ownsheet` nimmt je Fähigkeit vier Bilder auf ([[Tests & QA]]).

## Tests (13.12.)
- **Stufe 3:** docs, effects, anchors, static PASS; regression 628, feature 1334 (davon 12 neue zur Nova), boss 287, level 46, world 169, visual 30 PASS.
- **Aufnahmen** `ownsheet --ability 405` Rang 1 und Rang 9: PASS, keine Ausnahmen. `qa` und `visual-qa` je einmal; den letzten Stand der Bilder hat nur der Agent angesehen, die letzte Änderung an `fm_head_y` ist nicht neu aufgenommen.
- **perf, Simulationen:** NOT RUN.

## Offen (Information)
- **Fläche und Nova ([[Bugs & Ideen]] 64):** erste Werte ungetestet; aufrechte Teile liegen immer über Figuren und Lebensbalken; ab Rang 6 sind Felder und Kreise sehr groß; Leistung vieler Effekte nicht gemessen.
- **K62 allgemein:** die sechs fehlenden Reaktionen und eigene Wahlränge sind nicht Teil des Baus; Karte: nur der Name.
- **Drache 3D:** nicht abgenommen. **Welt 3D:** weicher dunkler Streifen jenseits des Südrands.
- **Wartet auf Codex (nicht K62):** Samurai-Combos, Symbole der Reaktionen, Morgenstern, Gegner des Versunkenen Tempels, Waldböden.
- **GameMaker:** Beim Öffnen „Neu laden“ wählen. `ObjectSpawner/Step_0.gml` und die IDE-Sortierung in `FirstGame.yyp` bleiben uncommittet. Kein Push.
