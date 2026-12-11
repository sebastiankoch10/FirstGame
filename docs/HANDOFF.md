---
tags: [handoff, status]
updated: 2026-12-12
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 11./12.12.2026** · Drachenattacken als 3D-Körper nach den Konzepten von Codex eingebaut (Auftrag „binde diese ein und ersetze die Alten damit“). Zwei Commits: Einbau mit Abschalten der alten Bilder, danach Löschen des alten 2D-Codes des Drachen.

## Als Nächstes (entscheidet der Nutzer)
- **Drache im Spiel ansehen:** alle 17 Attacken sind 3D-Körper ([[Boss-Design]] E2a, [[Bosse]] „Drache als 3D-Körper“); künstlerisch nicht abgenommen. Offene Optik: [[Bugs & Ideen]] „Drache 3D“. Aufnahme: `record_scene.py dragonfilm [--ability 1–4]`.
- **Spieltest** von K56–K61 ([[Roadmap & Vertical Slice]]); Soll: [[Progression & Builds]] „Elementarbehältnisse, Elementarkonto und Fusion“.
- **K62 lesen:** [[Formen & Elemente]] Abschnitt 6 (Kollisionen) und 7 (Reihenfolge); Bau als eigener Auftrag.
- **Leistung:** 30 FPS fehlen in drei perf-Szenarien ([[Bugs & Ideen]] K61); nächste Hebel YYC-Compiler oder seltenere Schritte ferner Gegner.

## Stand
- **Drache 3D (11.12.):** `scripts/boss3d` (Einheitsnetze, Matrizen, `b3d_put`, Shader `sh_boss3d`; die Hydra nutzt dieselben Netze) und `scripts/dragon3d` (je Attacke ein Körper: Vorläufer über die ganze Warnzeit, Wirkung, Abklingen zu Glut). Geschosse als Körper mit leuchtender Hülle, brennender Boden als niedrige 3D-Flammen, Held bleibt sichtbar (Ausdünnen im Shader). Schaden, Trefferformen und Zeiten unverändert. Codex' alte Pixel-Lieferungen für den Drachen entfallen.
- **K57–K60:** Stufenaufstieg mit Elementarbehältnissen und Elementarkonto, Fusion aus zwei aktiven auf Rang 9, Ring der Elemente, Talente jederzeit.
- **K61:** Rares halb so viele Geschosse, höchstens 300, gebündelt gezeichnet; Raster für den Kollisionstest.
- **K62:** Entwurf „Formen mit Identität“ in [[Formen & Elemente]]; nichts gebaut.
- **Welt:** nur 3D; Akt 1 Wald → Tempel → Versunkener Tempel ([[Level & Welten]]).
- **Balancing:** neue Werte ungetestet (Behältnisse 60 und ×1,8, 80/20, Elite 3 × 6, Ring 500); bestehende Zahlen unverändert, auch beim Drachen.

## Tests (11./12.12., Drache 3D)
- **Stufe 3:** docs, effects, anchors, static PASS; regression 628, feature 1303, boss 287 (mit Ausweich-Orakel), level 46, visual 30, world 169 PASS.
- **perf `dragon_adds`** (3D-Level): 18,5/23,5 ms (Mittel/p95) PASS, vorher 21,6/33,1. Übrige perf-Szenarien nicht neu gemessen (Stand K61: drei FAIL).
- **Aufnahme `dragonfilm`** (18 Einträge, alle Attacken): PASS ohne Ausnahmen.
- **Prüfer `qa`:** Reste alter Bilder im 3D-Level (Strahl, Ladekreise, Pixelflammen, Windböe), Flackern der Geschosse, Lücke vor dem Abklingen: behoben. **`visual-qa`:** spielrelevante Befunde behoben (zweiter Strahl, Vorläufer zeigen die Trefferfläche, Zellen des Schachbretts gefüllt, Wirbel nicht zu groß, Abklingen sieht sicher aus, Held sichtbar, Schweif und Biss lesbar); Optik offen ([[Bugs & Ideen]]). Nach den Korrekturen nicht erneut geprüft, nur neu aufgenommen.
- **Löschen des alten 2D-Codes (zweiter Commit, 12.12.):** Kompilieren PASS; docs, effects, anchors, static PASS. Build-Suiten bewusst nicht erneut (reines Aufräumen, abgeschaltete Pfade).
- **Simulationen:** NOT RUN. `qa.py` mit umgeleiteter Ausgabe nur mit `PYTHONIOENCODING=utf-8`.

## Offen (Information)
- **Drache 3D:** nicht abgenommen; Landung mit Erdwelle und Brodeln im Himmelsbrand nicht aufgenommen.
- **K52–K61:** nicht abgenommen, Werte ungetestet ([[Bugs & Ideen]]).
- **Wartet auf Codex:** Samurai-Combos, Symbole der Reaktionen, Morgenstern, Gegner des Versunkenen Tempels, Waldböden. Alternative Spielfiguren (Codex 10.12.): Einbau offen ([[Klassen]] 2).
- **GameMaker:** Beim Öffnen „Neu laden“ wählen. `ObjectSpawner/Step_0.gml` und die IDE-Sortierung in `FirstGame.yyp` bleiben uncommittet. Kein Push.
