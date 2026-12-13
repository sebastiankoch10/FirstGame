---
tags: [handoff, status]
updated: 2026-12-13
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 13.12.2026** · K62 „Fähigkeiten“: **Paket Fläche ist gebaut** (das erste von 15). Nicht abgenommen, erste Werte ungetestet.

## Als Nächstes
- **Paket Nova** in einer neuen Sitzung, danach Beschwörung, Geschoss, Fächer, Strahl, Kette, Regen, Wirbel, Welle, dann Aura, Schild, Begleiter, Schritt, Wall. Regeln: [[Formen & Elemente]] 7. Der Plan ist abgenickt: ohne Rückfragen arbeiten, je Paket ein Commit mit Tests, `qa`, `visual-qa` und Doku.
- **Muster für jedes Paket:** `scripts/form_flaeche` (Werte, Wurf, Schritt, Tod, Text, Bild), die Einträge `OWN` in `tests/tools/build_spell_v2_catalog.py`, Feature-Suite Stufe 22, Aufnahme `record_scene.py ownsheet --spell-level 1` und `9`. Beschrieben in [[Zauber & Passiva]] „Eigene Fähigkeiten der Formen“.
- **Vor Beschwörung und Begleiter:** Konzeptbilder der Figuren in Spielgröße zeigen, Bau nach dem OK.
- **Fläche im Spiel ansehen:** Dornenfeld, Flächenbrand, Winterkreis, Spannungsfeld, Windkäfig, Treibsand, Abgrund.
- **Code aufräumen (später, Nutzer 12.12.):** nur tote Funktionen und Ressourcen; nach dem Bau von K62.
- **Drache im Spiel ansehen** (17 Attacken als 3D-Körper, nicht abgenommen) und **Spieltest** K56–K61.

## Stand
- **Fläche:** je Element eine eigene Fähigkeit mit eigener ID (660–666; Licht bleibt Sonnenurteil 118; ohne Element heißt die Form Dornenfeld 407). Alle teilen den Rahmen der Form und geben ihn verschieden aus; Verhalten und Zahlen: [[Zauber & Passiva]].
- **Glutspur 122 ist gelöscht** (Code, Wahlränge, Balancefaktor, Katalog, Tests, Symbol `icon_v2_107`). Die übrigen 16 gebauten Fähigkeiten und alle anderen Zahlen sind unverändert.
- **Beim Bau entschieden ([[DECISIONS]] 12. und 13.12.):** ID-Schema der eigenen Fähigkeiten; Grenzen (Flächenbrand höchstens acht neue Feuer je Wurf, der Abgrund verschlingt nur schwache normale Gegner, Bosse werden nie festgehalten); Treibsand hält über die Position; **die gewählten Bilder gehen den älteren Regeln „nie Randlinien“ und „keine kreisenden Ringe“ vor**, nur für diese Fähigkeiten.
- **Abgelehnt bleibt** die Zeile „Form · Element“ auf der Karte: nur der Fantasiename, das Symbol zeigt Form und Element.
- **Figuren zeichnet der Agent** (13 für Beschwörung und Begleiter), kein Auftrag an Codex.
- **Noch zu ersetzen:** Sturmtotem → Donnerluchs, Seelenernte → Nachtraben (beide im Paket Beschwörung), Bebenschritt entfällt (Pakete Welle und Schritt).

## Tests (13.12.)
- **Stufe 3:** docs, effects, anchors, static PASS; regression 628, feature 1322 (davon 19 neue zur Fläche), boss 287, level 46, world 169, visual 30 PASS.
- **Aufnahmen** `ownsheet` Rang 1 und Rang 9: PASS, keine Ausnahmen. `qa` und `visual-qa` sind je einmal gelaufen; den letzten Durchgang der Bilder hat nur der Agent angesehen.
- **perf, Simulationen:** NOT RUN.

## Offen (Information)
- **Fläche ([[Bugs & Ideen]] 64):** erste Werte ungetestet; aufrechte Teile liegen immer über Figuren und Lebensbalken; ab Rang 6 sind die Felder sehr groß (der Windkäfig schließt den Helden oft mit ein); im Windkäfig drängen sich Gehaltene an einem Punkt; Leistung vieler Felder nicht gemessen.
- **K62 allgemein:** die sechs fehlenden Reaktionen und eigene Wahlränge sind nicht Teil des Baus; Karte: nur der Name, bis der Nutzer mehr will.
- **Feature-Suite:** Zwischen Stufe 19 und 20 liegt jetzt eine Sekunde ohne Gegner, weil ein schon ausgeholter Schlag des Helden sonst ruhende Wächter fällt ([[Tests & QA]]).
- **Drache 3D:** nicht abgenommen. **Welt 3D:** weicher dunkler Streifen jenseits des Südrands.
- **Wartet auf Codex (nicht K62):** Samurai-Combos, Symbole der Reaktionen, Morgenstern, Gegner des Versunkenen Tempels, Waldböden.
- **GameMaker:** Beim Öffnen „Neu laden“ wählen. `ObjectSpawner/Step_0.gml` und die IDE-Sortierung in `FirstGame.yyp` bleiben uncommittet. Kein Push.
