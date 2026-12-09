---
tags: [handoff, status]
updated: 2026-12-08
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 08.12.2026** · Spieltest 08.12., Paket D: Held mit Morgenstern neu entworfen ([[Klassen]] Abschnitt 3), Auftrag an Codex geschrieben, nur Doku. Davor Paket E: Der Held läuft nicht mehr durch normale Gegner (Rolle, Sprung und Slide gehen hindurch, Bosse sperren nicht), Gegner bleiben an seinem Körper stehen; Taumeln nur bei schweren Treffern, Eliten durch Treffer nie ([[Kampf & Begegnungen]] 9). Davor Paket A und Burg Nebelgrat (Level 4, Roadmap K50 **TESTED**, nicht abgenommen).

## Stand
- **Akt 1** (Nutzer 06.12.): Wald → Tempel → Versunkener Tempel, alle in `RoomWorld3D` ([[Welt 3D]]); der 2D-Wald bleibt bis zur Abnahme hinter `global.forest_2d`.
- **Akt 2 beginnt mit Burg Nebelgrat** (`w3_key` `nebelgrat`, [[Level & Welten]]). Werkzeuge in `FirstGame_ArtPack/world3d/nebelgrat/quellen/`: `build_grundriss.py`, `materialien_nebelgrat.py`, `build_bausatz_nebelgrat.py` (Blender), `ausgestalten_nebelgrat.py` (Platzierung, Bodenkarten), danach `tests/tools/world3d/build_kit.py --world nebelgrat` nach `datafiles/world3d/nebelgrat/`.
- **Licht der Burg** (`w3_light_profile`): kühles Tageslicht, Sonne aus Südost; die Räume ohne Dach bekommen weniger Sonne und Himmel und ein schwaches warmes Grundlicht (`inner_col`). Torrahmen, Birken, Brunnen, Tortürme und die Wand der Wachstube blenden um den Helden aus.
- **Hydra** ist Endboss von Level 3. Hydra A von Codex ist geliefert, der Einbau ist zurückgestellt (Nutzer 08.12.).
- **Balancing:** nichts geändert. Die Burg nutzt vorerst Gegner und Bosse von Akt 1.

## Tests (08.12., Paket E)
- **Stufe 3 PASS** (09.12., fünfter Lauf): docs, effects, anchors, static, regression 628, feature 1219, boss 287, level 46, world 230. Davor stürzte `feature` dreimal an derselben Stelle ab (0xC0000005, älterer Laufzeitfehler, siehe [[Bugs & Ideen]] „Absturzcode“); eine überflüssige Zeile in `enemy_pursue` hat ihn ausgelöst und ist entfernt. `world` scheiterte einmal an einer Zeitmessung (4,3 statt 4 ms), danach PASS.
- **Prüfer `qa`:** fand, dass der zweite Zwilling (technisch ein normaler Gegner) sperrte, eine schwache Prüfung des Stehenbleibens und die Ausnahme beim perfekten Ausweichen; alles behoben bzw. als Ausnahme in [[DECISIONS]] festgehalten.
- **NOT RUN:** `perf`, Simulationen; Spielgefühl der Einkesselung nur vom Nutzer prüfbar.

## Offen (Information)
- **Spieltest 08.12.** ([[Bugs & Ideen]] 28–35): Plan vom Nutzer abgenickt (08.12.). Fertig: A (Reaktion frisst den Zustand, Sturmtotem, Sprung der Eliten), E (Gegner sperren den Weg, Taumeln), D (Morgenstern entworfen, Bau nach Lieferung von Codex). Als Nächstes in dieser Reihenfolge: B (Oberfläche Elemente/Reaktionen/Fusion, „Combo-Hit“, Symbole bei Codex bestellen), C (Samurai: drei Combos mit Ladungen, erste Werte freigegeben: Combo 1 je Hieb 1,0 s Schaden 40, Combo 2 drei Schnitte in 0,5 s je ×0,6 Kreis 120 px, Finale zwei Hiebe, 2 s Aufladen, Rundumschnitt ×4 Radius 170, 5 s Schwertkreise alle 0,5 s bis 400 px ×1,5; ein Treffer setzt nur die laufende Combo zurück, das Finale ist geschützt).
- **Absturz 0xC0000005 der Testprogramme:** Ursache offen, nicht der Ton; kann bei jeder Codeänderung wieder auftauchen ([[Bugs & Ideen]]).
- **Perfektes Ausweichen:** öffnet weiter auch Eliten und Wächter (Auslegung des Agenten, [[DECISIONS]] „Paket E“); der Nutzer kann das kippen.
- **Nebelgrat:** eigene Gegner und Bosse für Akt 2, Musik, Silhouette verdeckter Gegner in 3D-Leveln (Idee), persönliche Abnahme ([[Bugs & Ideen]] „Burg Nebelgrat“).
- **Hydra:** [[Bugs & Ideen]] „Hydra Teil 1–3“: Kampf nicht gespielt, kleinere Sichtbefunde, Halle bleibt nach verlorenem Leben geschlossen.
- **Oberfläche:** GUI bei 1080p um 1,5 gestreckt (Paket F (1)).
- **Balancing:** Empfehlungen, nicht geändert (Samurai −29 %; Bosse × 6, Paket C).
- **Wartet auf Codex:** Morgenstern mit Kette (Auftrag 08.12.), Gegner des Versunkenen Tempels, Ausholpose, Aufstehen der Wächter, Waldböden, Video zur Ladung.
- **Aufräumen bei geschlossener IDE:** Samurai-Sprites `attack1–3`, Tafeln `spr_fx_atk_samurai_hit1–9`.
- **Persönliche Abnahme:** 3D-Level, Talentfenster, schwere Hiebe, Wächter, Marker und Minimap, Schrift, Hydra, Burg Nebelgrat.
- **GameMaker:** „Neu laden“ wählen. `ObjectSpawner/Step_0.gml` (Leerzeile der IDE) bleibt uncommittet; Commits sind lokal. Fremde unversionierte Ordner nicht anfassen.
