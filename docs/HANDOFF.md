---
tags: [handoff, status]
updated: 2026-12-08
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 08.12.2026** · Burg Nebelgrat als Level 4 (Akt 2, Level 1) fertig gebaut, Teile 1–4: Grundriss, Licht, Räume ohne Dach, Level 4; 36 prozedurale Materialien; Bausatz aus 60 Teilen in Blender; Ausgestaltung mit 406 Plätzen und Einbau ([[Visuelles Leitbild & Animation]] 4.3, Roadmap K50 **TESTED**, nicht abgenommen). Ausnahme des Nutzers nur für diese Burg: Claude baut auch Modelle und Texturen.

## Stand
- **Akt 1** (Nutzer 06.12.): Wald → Tempel → Versunkener Tempel, alle in `RoomWorld3D` ([[Welt 3D]]); der 2D-Wald bleibt bis zur Abnahme hinter `global.forest_2d`.
- **Akt 2 beginnt mit Burg Nebelgrat** (`w3_key` `nebelgrat`, [[Level & Welten]]). Werkzeuge in `FirstGame_ArtPack/world3d/nebelgrat/quellen/`: `build_grundriss.py`, `materialien_nebelgrat.py`, `build_bausatz_nebelgrat.py` (Blender), `ausgestalten_nebelgrat.py` (Platzierung, Bodenkarten), danach `tests/tools/world3d/build_kit.py --world nebelgrat` nach `datafiles/world3d/nebelgrat/`.
- **Licht der Burg** (`w3_light_profile`): kühles Tageslicht, Sonne aus Südost; die Räume ohne Dach bekommen weniger Sonne und Himmel und ein schwaches warmes Grundlicht (`inner_col`). Torrahmen, Birken, Brunnen, Tortürme und die Wand der Wachstube blenden um den Helden aus.
- **Hydra** ist Endboss von Level 3. Hydra A von Codex ist geliefert, der Einbau ist zurückgestellt (Nutzer 08.12.).
- **Balancing:** nichts geändert. Die Burg nutzt vorerst Gegner und Bosse von Akt 1.

## Tests (08.12., Nebelgrat Teil 4)
- **Stufe 3 PASS:** docs, effects, anchors, static, regression 628, feature 1201, boss 287, level 46, world 230. Im ersten Lauf ist `world` an einer eigenen Prüfung gescheitert (sie verlangte noch das graue Tormodell). Die Prüfung wurde auf die Fallgitter des Bausatzes umgestellt, danach `world` PASS.
- **Prüfer `qa`:** keine Code-Fehler; Hinweis zu Fundort-Teilen übernommen.
- **`visual-qa`:** Befunde zu verdeckten Gegnern, Brunnen vor einem Fundort, dunklen Räumen, einem Lichtleck in Türen, Klippen und Wegkanten behoben, in einer neuen Tour selbst gesichtet (ohne zweite Prüfung). Kleinere Befunde stehen in [[Bugs & Ideen]].
- **NOT RUN:** Bossaufnahme in der Burg, `perf`.

## Offen (Information)
- **Spieltest 08.12.** (Diktat beim Spielen): [[Bugs & Ideen]] Punkte 27–37, gesammelt, nichts umgesetzt. Für die Ausführung braucht es einen Plan; dort gehören auch die Kollisionen mit [[Klassen]] (Samurai, Morgenstern) und [[Progression & Builds]] hinein.
- **Nebelgrat:** eigene Gegner und Bosse für Akt 2, Musik, Silhouette verdeckter Gegner in 3D-Leveln (Idee), persönliche Abnahme ([[Bugs & Ideen]] „Burg Nebelgrat“).
- **Hydra:** [[Bugs & Ideen]] „Hydra Teil 1–3“: Kampf nicht gespielt, kleinere Sichtbefunde, Halle bleibt nach verlorenem Leben geschlossen.
- **Oberfläche:** GUI bei 1080p um 1,5 gestreckt (Paket F (1)).
- **Balancing:** Empfehlungen, nicht geändert (Samurai −29 %; Bosse × 6, Paket C).
- **Wartet auf Codex:** Gegner des Versunkenen Tempels, Ausholpose, Aufstehen der Wächter, Waldböden, Video zur Ladung.
- **Aufräumen bei geschlossener IDE:** Samurai-Sprites `attack1–3`, Tafeln `spr_fx_atk_samurai_hit1–9`.
- **Persönliche Abnahme:** 3D-Level, Talentfenster, schwere Hiebe, Wächter, Marker und Minimap, Schrift, Hydra, Burg Nebelgrat.
- **GameMaker:** „Neu laden“ wählen. `ObjectSpawner/Step_0.gml` (Leerzeile der IDE) bleibt uncommittet; Commits sind lokal. Fremde unversionierte Ordner nicht anfassen.
