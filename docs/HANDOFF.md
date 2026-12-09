---
tags: [handoff, status]
updated: 2026-12-09
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 09.12.2026** · Spieltest 08.12., Paket C: drei Combos der Samurai mit Ladungen (Combo 1, Combo 2 rundum, Finale mit Schwertkreisen; [[Klassen]] Abschnitt 3 Samurai), Entladung und Makellos der Samurai entfernt. Davor Paket B (Sammelkarte), Paket D (Morgenstern entworfen) und Paket E: Der Held läuft nicht mehr durch normale Gegner (Rolle, Sprung und Slide gehen hindurch, Bosse sperren nicht), Gegner bleiben an seinem Körper stehen; Taumeln nur bei schweren Treffern, Eliten durch Treffer nie ([[Kampf & Begegnungen]] 9). Davor Paket A und Burg Nebelgrat (Level 4, Roadmap K50 **TESTED**, nicht abgenommen).

## Stand
- **Akt 1** (Nutzer 06.12.): Wald → Tempel → Versunkener Tempel, alle in `RoomWorld3D` ([[Welt 3D]]); der 2D-Wald bleibt bis zur Abnahme hinter `global.forest_2d`.
- **Akt 2 beginnt mit Burg Nebelgrat** (`w3_key` `nebelgrat`, [[Level & Welten]]). Werkzeuge in `FirstGame_ArtPack/world3d/nebelgrat/quellen/`: `build_grundriss.py`, `materialien_nebelgrat.py`, `build_bausatz_nebelgrat.py` (Blender), `ausgestalten_nebelgrat.py` (Platzierung, Bodenkarten), danach `tests/tools/world3d/build_kit.py --world nebelgrat` nach `datafiles/world3d/nebelgrat/`.
- **Licht der Burg** (`w3_light_profile`): kühles Tageslicht, Sonne aus Südost; die Räume ohne Dach bekommen weniger Sonne und Himmel und ein schwaches warmes Grundlicht (`inner_col`). Torrahmen, Birken, Brunnen, Tortürme und die Wand der Wachstube blenden um den Helden aus.
- **Hydra** ist Endboss von Level 3. Hydra A von Codex ist geliefert, der Einbau ist zurückgestellt (Nutzer 08.12.).
- **Balancing:** nichts geändert. Die Burg nutzt vorerst Gegner und Bosse von Akt 1.

## Tests (09.12., Paket C)
- **Stufe 3 PASS:** docs, effects, anchors, static, regression 628, feature 1225 (neue Prüfungen: Folge, Ladungen, Combo 2 rundum, Finale mit Schwertkreisen), boss 287, level 46, world 230.
- **Prüfer `qa`:** keine Programmierfehler. Werte ohne Freigabe und Lesarten stehen in [[Bugs & Ideen]] „Drei Combos der Samurai, offen“ und [[DECISIONS]] „Paket C“ (h).
- **`visual-qa`:** Schwertkreise zerfielen ab etwa 250 px zu Punkten wie eine Warnung der Gegner, ihre Rückseite verblasste, das Aufladen war kaum sichtbar; behoben (Kreise rundum voll bis zum Radius und erst außerhalb ihres Körpers, Licht am Boden beim Aufladen +12 bis +20 % statt +6 %, neue Aufnahme PASS). Übrige Befunde sind älter als Paket C oder Platzhalter ([[Bugs & Ideen]] „Drei Combos der Samurai, offen“ (7)).
- **Davor (09.12.):** E Stufe 3 PASS im fünften Lauf (Absturz 0xC0000005 der Testprogramme, siehe [[Bugs & Ideen]]), D nur Doku, B Stufe 3 PASS mit `qa` und `visual-qa`.

## Offen (Information)
- **Spieltest 08.12.** ([[Bugs & Ideen]]): alle Pakete des Plans fertig (A, E, D, B, C). Offen: 29 (Symbole) und 34 (Morgenstern) warten auf Codex; „Drei Combos der Samurai, offen“: zwei schnelle Hiebe des Finales je ×1 zur Freigabe, Knoten „Ladung“ wirkt erst mit dem Finale.
- **Absturz 0xC0000005 der Testprogramme:** Ursache offen, nicht der Ton; kann bei jeder Codeänderung wieder auftauchen ([[Bugs & Ideen]]).
- **Perfektes Ausweichen:** öffnet weiter auch Eliten und Wächter (Auslegung des Agenten, [[DECISIONS]] „Paket E“); der Nutzer kann das kippen.
- **Nebelgrat:** eigene Gegner und Bosse für Akt 2, Musik, Silhouette verdeckter Gegner in 3D-Leveln (Idee), persönliche Abnahme ([[Bugs & Ideen]] „Burg Nebelgrat“).
- **Hydra:** [[Bugs & Ideen]] „Hydra Teil 1–3“: Kampf nicht gespielt, kleinere Sichtbefunde, Halle bleibt nach verlorenem Leben geschlossen.
- **Oberfläche:** GUI bei 1080p um 1,5 gestreckt (Paket F (1)).
- **Balancing:** Empfehlungen, nicht geändert (Bosse × 6, Paket C).
- **Wartet auf Codex:** Samurai-Combos (Posen, Leuchten, Schwertkreis, Ladepunkt), Symbole der Reaktionen, Fusion und Combo-Hit (Auftrag 08.12.), Morgenstern mit Kette (Auftrag 08.12.), Gegner des Versunkenen Tempels, Ausholpose, Aufstehen der Wächter, Waldböden, Video zur Ladung.
- **Aufräumen bei geschlossener IDE:** Samurai-Sprites `attack1–3`, Tafeln `spr_fx_atk_samurai_hit1–9` und `spr_fx_atk_samurai_dis`.
- **Persönliche Abnahme:** 3D-Level, Talentfenster, schwere Hiebe, Wächter, Marker und Minimap, Schrift, Hydra, Burg Nebelgrat.
- **GameMaker:** „Neu laden“ wählen. `ObjectSpawner/Step_0.gml` (Leerzeile der IDE) bleibt uncommittet; Commits sind lokal. Fremde unversionierte Ordner nicht anfassen.
