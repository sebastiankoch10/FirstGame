---
tags: [handoff, status]
updated: 2026-12-09
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 09.12.2026 (abends)** · Spieltest 09.12. abends gesammelt und die Entscheidungen des Nutzers in den Kanon geschrieben (Formen und Elementkugeln, Elemente je Level, Kugelhagel, schlichte Auto-Hits, neues HUD). Davor vier Teile: (1) Schadenszahlen stapeln sich lesbar über der Lebensleiste ([[Licht, Wetter & Effekte]]). (2) Alte Grafik der Samurai entfernt: Angriffsposen `attack1–3` und die zehn Tafeln `spr_fx_atk_samurai_*`, ihre Auto-Hits zeichnen keine Tafel mehr ([[Charaktergrafik]], [[Effekt-Bestand]]). (3) Elementfenster: Linien in beiden Elementfarben, lesbare Namen, Tipps über die volle Breite, Tipp der Fusion neben der Liste ([[UI, HUD & Menüs]]). (4) Tiefe der schweren Hiebe: Boden-Effekte liegen unter allen Figuren (`ObjectGroundFx` im 2D-Level, `w3_draw_instances` im 3D-Level), Wellen verdecken keine Figur; die helle Kuppel über ihren Beinen war das Leuchten der Ladungen und liegt jetzt flach an den Füßen ([[Klassen & Startwaffen]], [[Welt 3D]]).

## Stand
- **Akt 1** (Nutzer 06.12.): Wald → Tempel → Versunkener Tempel, alle in `RoomWorld3D` ([[Welt 3D]]); der 2D-Wald bleibt bis zur Abnahme hinter `global.forest_2d`.
- **Akt 2 beginnt mit Burg Nebelgrat** (`w3_key` `nebelgrat`, [[Level & Welten]]), Werkzeuge in `FirstGame_ArtPack/world3d/nebelgrat/quellen/`, danach `tests/tools/world3d/build_kit.py --world nebelgrat`.
- **Zeichenreihenfolge im 2D-Level:** Boden 100000, flache Teile 90000, `ObjectGroundFx` 80000 (Effekte am Boden), Figuren nach `-y`, `ObjectController` -10000, Draw End für Effekte in der Welt.
- **Hydra** ist Endboss von Level 3. Hydra A von Codex ist geliefert, der Einbau ist zurückgestellt (Nutzer 08.12.).
- **Balancing:** nichts geändert.

## Tests (09.12. abends)
- **Stufe 3:** regression 628, feature 1229 (neu: Stapel der Schadenszahlen, Auto-Hits der Samurai ohne Tafel), boss 287, level 46, visual 30, world 230, docs, anchors, static PASS. `effects` war FAIL (zwei neue Zeichenaufrufe fehlten in der Ausnahmeliste: Maske der Wellen, flache Ellipse des Leuchtens), nachgetragen, danach PASS (ohne Build).
- **Aufnahmen:** schwere Hiebe im 3D- und 2D-Level und `uishot` (Elementfenster) PASS.
- **Prüfer `qa`:** ein Fehler gefunden (Suite `feature` wäre für die Samurai durchgefallen), behoben; die Maske der Wellen im 3D-Level zählt in den ersten zwei Bildern frische Bodenbilder mit ([[Bugs & Ideen]]).
- **`visual-qa`:** Namen der Elemente unlesbar, Tipp zu schmal, Leuchten über der Maske; behoben. Offen und Lesarten: [[Bugs & Ideen]] „Tiefe der schweren Hiebe, Sichtprüfung 09.12. abends“ und „Oberfläche nach Paket B, offen“.

## Als Nächstes
- **Spieltest 09.12. abends:** gesammelt ([[Bugs & Ideen]] 39–57, mit dem Nachtrag), Entscheidungen im Kanon ([[DECISIONS]] 09.12. abends). Ein Plan zur Umsetzung liegt dem Nutzer zum Abnicken vor; ohne OK nichts davon bauen.

## Offen (Information)
- **Lesart Wände:** Im 2D-Level verdecken Wände Schwertkreise und Wellen (Kanon [[Visuelles Leitbild & Animation]] 8.4); der Nutzer kann das kippen.
- **Spieltest 08.12.** ([[Bugs & Ideen]]): 29 (Symbole) und 34 (Morgenstern) warten auf Codex; „Drei Combos der Samurai, offen“: zwei schnelle Hiebe des Finales je ×1 zur Freigabe.
- **Absturz 0xC0000005 der Testprogramme:** Ursache offen ([[Bugs & Ideen]]).
- **Perfektes Ausweichen** öffnet weiter Eliten und Wächter ([[DECISIONS]] „Paket E“); der Nutzer kann das kippen.
- **Nebelgrat, Hydra, Oberfläche bei 1080p:** [[Bugs & Ideen]] „Burg Nebelgrat“, „Hydra Teil 1–3“, „Paket F“ (1).
- **Wartet auf Codex:** Samurai-Combos (Posen, Leuchten, Schwertkreis, Ladepunkt), Symbole der Reaktionen, Fusion und Combo-Hit, Morgenstern mit Kette, Gegner des Versunkenen Tempels, Ausholpose, Aufstehen der Wächter, Waldböden, Video zur Ladung.
- **Persönliche Abnahme:** 3D-Level, Talentfenster, schwere Hiebe, Wächter, Marker und Minimap, Schrift, Hydra, Burg Nebelgrat.
- **GameMaker:** „Neu laden“ wählen (25 Sprites entfernt, neues Objekt `ObjectGroundFx`). `ObjectSpawner/Step_0.gml` (Leerzeile der IDE) bleibt uncommittet; Commits sind lokal. Fremde unversionierte Ordner nicht anfassen.
