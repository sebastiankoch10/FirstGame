---
tags: [handoff, status]
updated: 2026-12-07
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 07.12.2026** · Alle Pakete der Nacht sind fertig und lokal committet: A (Talentfenster), B (schwere Hiebe und Schläge), C (Bosse × 6, Eliten etwa 20 s, Wächter der Kartenorte), D (Marker und Minimap), E (Gegner des Versunkenen Tempels, Auftrag an Codex), F (Menüdurchgang: eine Pixelschrift). Freie Hand des Nutzers: [[DECISIONS]] 07.12. „Kampfgefühl“.

## Stand
- **Akt 1** (Nutzer 06.12.): Wald → Tempel → Versunkener Tempel, alle drei in `RoomWorld3D` mit den Bausätzen von Codex ([[Welt 3D]]). Der 2D-Wald bleibt bis zur Abnahme hinter `global.forest_2d` ([[Level & Welten]]).
- **Samurai (07.12.):** ein schwerer Hieb je Auto-Angriff, 96 / 56, Abschlüsse und Konter ([[Klassen]] 3). Kein Rückstoß durch Treffer in allen Klassen. Schwerer Schlag der Eliten, Skelettwachen und Wächter ([[Kampf & Begegnungen]] 7).
- **Paket C:** Leben aller Bosse × 6 (`BOSS_HP_FACTOR`), Eliten leben etwa 20 s (`elite_life`), Wächter der Kartenorte (`scripts/guardians`).
- **Paket D:** bis zu fünf Marker je Lauf und Level, Pfeil am Bildrand, Minimap als Weltkarte im Kleinen (`scripts/map_markers`, [[Weltkarte & Laufziele]]).
- **Paket E:** sieben eigene Gegner für den Versunkenen Tempel bestellt (`FirstGame_ArtPack/enemies/AUFTRAG_CODEX_GEGNER_VERSUNKENER_TEMPEL_2026-12.md`), bis dahin Waldgegner.
- **Paket F:** Menüs, Hinweise und HUD in Pixel Operator (CC0), 1:1: klein 7 px, normal und fett 9 px, Titel 18 px (`scripts/ui_type`, `fonts/fnt_ui_*`, Import `tests/tools/ui/import_ui_fonts.py`, [[Visuelles Leitbild & Animation]] „Schrift“). Raster und Kartenstil der Menüs nicht angefasst.
- **Balancing:** freigegeben und umgesetzt Samurai 96 / 56, Bosse × 6, Eliten etwa 20 s. Erste Werte des Agenten: Wächter-Abstände 90 / 100 / 110 px, Tempo 0,82, Aufstehen 0,9 s.

## Nächster Auftrag: Hydra (Plan abgenommen 07.12.)
- Eigener Boss ohne Codex, Endboss des Versunkenen Tempels; alle Attacken echte 3D-Körper, keine Bodenmarkierungen ([[Boss-Design]] E4). Drei Teile, je ein Commit, ohne Rückfragen: 1 Figur (Blender-Modell → Pixel, Hälse und Köpfe, Testraum/Testmodus), 2 Arena und Mechaniken mit Effekten und Tönen, 3 Kampfablauf, Level 3, Tests, Aufnahme. Neue Sitzung: „Hydra, Teil 1“.

## Tests (07.12., Paket F)
- Stufe 3 PASS: `docs`, `effects`, `anchors`, `static`, `regression` 628, `feature` 1201, `boss` 235, `level` 46, `world` 191, `review` 23.
- `qa` ohne belegbaren Code-Fehler; `visual-qa` zweimal, Befunde behoben oder in [[Bugs & Ideen]] (Paket F, 1–10).
- NOT RUN: `perf`, `visual`; Testmodus und Review-Center mit der neuen Schrift nicht angesehen; Text in der Welt nicht im Bild; Weckton der Wächter nicht angehört; Kontrollrunde der Eliten.

## Offen (Information)
- **Oberfläche:** Bei 1080p streckt GameMaker die GUI um 1,5 mit Punktabtastung, Pixel der Schrift werden ungleich breit; Lösung wäre ein Umbau am Rendering ([[Bugs & Ideen]] Paket F (1)). Kontrast von Rot und Grün knapp.
- **Empfehlung Balancing (nicht geändert):** Schaden der Samurai über die Zeit etwa −29 %; gleich wäre etwa 79 je Hieb. Mit Bossen × 6 schaffte kein Bot das Levelende in 45 Minuten ([[Bugs & Ideen]] Paket C).
- **Ältere Fehler, nicht behoben:** Code im Kommentar in `elite_make` und `forest_enemy_setup`; `spr_fx_en_quake` falsch zugeschnitten ([[Bugs & Ideen]]).
- **Wartet auf Codex:** Stilprobe der Gegner des Versunkenen Tempels, Ausholpose für den schweren Schlag (auch Wächter), Aufstehen der Wächter, Waldböden mit gestreckten Rändern, Video zur Ladung.
- **Aufräumen bei geschlossener IDE:** ungenutzte Samurai-Sprites `attack1–3` und Tafeln `spr_fx_atk_samurai_hit1–9`.
- Persönliche Abnahme: 3D-Level, Talentfenster, schwere Hiebe und Klänge, Wächter, Marker und Minimap, neue Schrift.
- GameMaker: beim Öffnen „Neu laden“ wählen (neue Schriften, Skripte und Sprites). `ObjectSpawner/Step_0.gml` (Leerzeile der IDE) ist nicht committet. Commits sind lokal (nicht gepusht).
- Fremde unversionierte Ordner (`.cache/`, `FirstGame_ArtPack/audio/`, Boss-Entwürfe, `preview-tools`) unverändert lassen.
