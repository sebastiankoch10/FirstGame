---
tags: [handoff, status]
updated: 2026-12-12
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 12.12.2026** · Auftrag „Bearbeite alle offenen Punkte“ (Liste „Drache 3D“ in [[Bugs & Ideen]]): alle Optikpunkte der `visual-qa` vom 11.12. behoben, die harte Helligkeitskante der Welt beseitigt, Landung und Himmelsbrand im Flug aufgenommen.

## Als Nächstes (entscheidet der Nutzer)
- **K62 bauen (vom Nutzer für den nächsten Auftrag angekündigt, 12.12.):** jede Form × jedes Element als eigene Fähigkeit nach [[Formen & Elemente]]. Für jede noch nicht gebaute Kombination zuerst **drei Konzeptbilder**, der Nutzer wählt eins, dann Bau.
- **Code aufräumen (später, Nutzer 12.12.):** nur tote Funktionen und Ressourcen entfernen (`usage_audit.py`); kein Umsortieren, kein Teilen großer Dateien.
- **Drache im Spiel ansehen:** 17 Attacken als 3D-Körper, künstlerisch nicht abgenommen; Aufnahme `record_scene.py dragonfilm [--ability 1–4]`.
- **Spieltest** K56–K61 ([[Roadmap & Vertical Slice]]).

## Stand
- **Drache 3D (11./12.12.):** `scripts/boss3d` (Netze, `b3d_put`, Shader `sh_boss3d`) und `scripts/dragon3d` (je Attacke ein Körper). Neu am 12.12.: feines Ballnetz mit seitlichen Polen, Staub franst oben aus, Ringbänder mit Glutbett über dem Boden, Kessel als Geflecht, Feuerbogen als überrollende Wand, brennender Boden aus flackernden Zungen, Schachbrettfelder gefüllt, Flügelsturm leuchtend ([[Bosse]] „Optik“). Schaden, Trefferformen und Zeiten unverändert.
- **Welt 3D:** Mondschatten nur aus den abgewandten Kanten der Blöcke, die Grundfläche bleibt hell (behebt die harte Kante am Südrand des Waldes, [[Welt 3D]]).
- **K57–K61:** Elementarbehältnisse und -konto, Fusion, Ring der Elemente, Talente jederzeit, Leistung (Rares, Raster).
- **Balancing:** unverändert; neue Werte von K57–K60 ungetestet.

## Tests (12.12.)
- **Stufe 3:** docs, effects, anchors, static PASS; regression 628, feature 1303, boss 287, level 46, visual 30, world 169 PASS.
- **Aufnahmen `dragonfilm`:** voll (19 Einträge) PASS; Gruppe 2 und 3 auf dem Endstand neu PASS; Landung PASS.
- **Prüfer `qa`:** fehlende Hüllenrampe an den Ringwänden behoben. **`visual-qa`:** harte Kante weg, Ringe, Kessel, Bogenfront, Felsen, Flügelsturm bestätigt; Zeltspitze der Kugel und Nagelbrett der Felder danach behoben (nur neu aufgenommen, nicht erneut geprüft). Weitere Befunde offen ([[Bugs & Ideen]]).
- **perf, Simulationen:** NOT RUN.

## Offen (Information)
- **Drache 3D:** nicht abgenommen; Treffer der Void-Kugel nur Licht (K52 (7)); Befunde der `visual-qa` vom 12.12. (Lücken im Feuerwirbel, Verdeckung durch Bäume, Schweif, Erdwelle, Abklingen des Feuerbogens u. a.) in [[Bugs & Ideen]].
- **Welt 3D:** weicher dunkler Streifen jenseits des Südrands, Ursache offen ([[Bugs & Ideen]]).
- **Wartet auf Codex:** Samurai-Combos, Symbole der Reaktionen, Morgenstern, Gegner des Versunkenen Tempels, Waldböden; Tiere von K62.
- **GameMaker:** Beim Öffnen „Neu laden“ wählen. `ObjectSpawner/Step_0.gml` und die IDE-Sortierung in `FirstGame.yyp` bleiben uncommittet. Kein Push.
