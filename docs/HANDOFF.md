---
tags: [handoff, status]
updated: 2026-12-08
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 08.12.2026** · Burg Nebelgrat als Level 4 (Akt 2, Level 1), Teile 1–2 von 4: Grundriss, Graumodell, Taglicht, Innenräume ohne Dach, Einbau als Level 4; 36 prozedurale Materialien (`nebelgrat/quellen/materialien_nebelgrat.py`) ([[Visuelles Leitbild & Animation]] 4.3, Roadmap K50). Ausnahme des Nutzers nur für diese Burg: Claude baut auch Modelle und Texturen. Teile 3–4 (Bausatz, Ausgestaltung) folgen in eigenen Commits.

## Stand
- **Akt 1** (Nutzer 06.12.): Wald → Tempel → Versunkener Tempel, alle in `RoomWorld3D` ([[Welt 3D]]); der 2D-Wald bleibt bis zur Abnahme hinter `global.forest_2d`.
- **Akt 2 beginnt mit Burg Nebelgrat** (`w3_key` `nebelgrat`, [[Level & Welten]]): Grundriss aus `build_grundriss.py --world nebelgrat` (85 m, vier Räume ohne Dach, Oberer Hof vor dem Bergfried als Bossplatz mit fünf Toren, Abgrund im Osten und Süden). Bis zum Bausatz steht das Graumodell.
- **Licht der Burg** (`w3_light_profile`): kühles Tageslicht, Sonne aus Südost, Schatten nach Nordwest; Innenräume als Blau der Schattenkarte (`u_inner`) bekommen weniger Sonne und Himmel. Figurenschatten folgen der Sonne der Welt.
- **Hydra** ist Endboss von Level 3 (Teile 1–3 fertig, [[Bosse]] „Hydra“). Hydra A von Codex ist geliefert, der Einbau ist zurückgestellt (Nutzer 08.12.).
- **Balancing:** nichts geändert. Die Burg nutzt vorerst Gegner und Bosse von Akt 1 (Wächter Art „schrein“).

## Tests (08.12., Nebelgrat Teil 1)
- **Stufe 3 PASS:** docs, effects (nach Anpassung der Ausnahme `w3_shade_build`, Neulauf PASS), anchors, static, regression 628, feature 1201, boss 287, level 46, world 225 (neuer Fall `castle`: Level 4, Taglicht, Räume in der Schattenkarte, jeder Raum erreichbar, fünf Tore, Zufallszugang ab Minute 25, Weg in den Oberen Hof, Endbild).
- **Prüfer `qa`:** drei Befunde (Doc-Kommentar, Figurenschatten gegen die Sonne, Roadmap-Stand) behoben.
- **NOT RUN:** `visual-qa` (das Graumodell ist Platzhalter; Sichtprüfung mit Teil 4), `perf`.

## Offen (Information)
- **Nebelgrat:** Teile 3–4 (Bausatz in Blender, Ausgestaltung und Einbau). Danach: eigene Gegner und Bosse für Akt 2, Musik, persönliche Abnahme.
- **Hydra:** [[Bugs & Ideen]] „Hydra Teil 1–3“: Kampf nicht gespielt, kleinere Sichtbefunde, Halle bleibt nach verlorenem Leben geschlossen.
- **Oberfläche:** GUI bei 1080p um 1,5 gestreckt (Paket F (1)).
- **Balancing:** Empfehlungen, nicht geändert (Samurai −29 %; Bosse × 6, Paket C).
- **Wartet auf Codex:** Gegner des Versunkenen Tempels, Ausholpose, Aufstehen der Wächter, Waldböden, Video zur Ladung.
- **Aufräumen bei geschlossener IDE:** Samurai-Sprites `attack1–3`, Tafeln `spr_fx_atk_samurai_hit1–9`.
- **Persönliche Abnahme:** 3D-Level, Talentfenster, schwere Hiebe, Wächter, Marker und Minimap, Schrift, Hydra, Burg Nebelgrat.
- **GameMaker:** „Neu laden“ wählen. `ObjectSpawner/Step_0.gml` (Leerzeile der IDE) bleibt uncommittet; Commits sind lokal. Fremde unversionierte Ordner nicht anfassen.
