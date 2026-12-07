---
tags: [handoff, status]
updated: 2026-12-07
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 07.12.2026** · Pakete A (Talentfenster), B (schwere Hiebe und Schläge), C (Bosse × 6, Eliten etwa 20 s, Wächter der Kartenorte), D (Marker und Minimap) und E (Gegner des Versunkenen Tempels, Auftrag an Codex) sind fertig. Der Nutzer hat für die Nacht freie Hand gegeben: F folgt ohne Rückfragen ([[DECISIONS]] 07.12. „Kampfgefühl“).

## Stand
- **Akt 1** (Nutzer 06.12.): Wald → Tempel → Versunkener Tempel, alle drei in `RoomWorld3D` mit den Bausätzen von Codex ([[Welt 3D]]). Der 2D-Wald bleibt bis zur Abnahme hinter `global.forest_2d` ([[Level & Welten]]).
- **Samurai (07.12.):** ein schwerer Hieb je Auto-Angriff, 96 / 56, Abschlüsse und Konter ([[Klassen]] 3). Kein Rückstoß durch Treffer in allen Klassen. Schwerer Schlag der Eliten, Skelettwachen und Wächter ([[Kampf & Begegnungen]] 7).
- **Paket C (07.12.):** Leben aller Bosse × 6 (`BOSS_HP_FACTOR`). Eliten leben bei der Stärke des Spielers etwa 20 s (`elite_life`, `QA/data/elite-life-2026-12-07/`). Wächter der Kartenorte mit den Figuren von Codex (`scripts/guardians`).
- **Paket D (07.12.):** bis zu fünf Marker je Lauf und Level, Links setzt, Rechts entfernt, auf der Weltkarte und der Minimap; Pfeil am Bildrand. Minimap als Weltkarte im Kleinen (`scripts/map_markers`, [[Weltkarte & Laufziele]]).
- **Paket E (07.12.):** sieben eigene Gegner für den Versunkenen Tempel, je in der Rolle einer Waldfigur ([[Kampf & Begegnungen]] 7). Auftrag an Codex `FirstGame_ArtPack/enemies/AUFTRAG_CODEX_GEGNER_VERSUNKENER_TEMPEL_2026-12.md`: erst Stilprobe, dann dein Urteil. Bis dahin Waldgegner.
- **Balancing:** freigegeben und umgesetzt Samurai 96 / 56, Bosse × 6, Eliten etwa 20 s. Erste Werte des Agenten: Wächter-Abstände 90 / 100 / 110 px, Tempo 0,82, Aufstehen 0,9 s.

## Nächste Teile (Nacht 07.12., je Paket ein Commit)
1. **F** Menüdurchgang.

## Tests (07.12., Paket D)
- Stufe 3 PASS: `docs`, `effects`, `anchors`, `static`, `regression` 628, `feature` 1201, `boss` 235. Nach der Korrektur in `world_map_surface` `level` 46 und `world` 191 neu gelaufen, PASS.
- `qa` und `visual-qa` gelaufen, Befunde behoben oder in [[Bugs & Ideen]] (Paket D, 1–5). Marker vor der 3D-Welt nur über die Projektion geprüft (Bild NOT RUN).
- NOT RUN: `review`, `perf`, `visual`; Weckton der Wächter nicht angehört; Kontrollrunde der Eliten.

## Offen (Information)
- **Empfehlung Balancing (nicht geändert):** Schaden der Samurai über die Zeit etwa −29 %; gleich wäre etwa 79 je Hieb ([[Bugs & Ideen]]).
- **Nebenbefund:** Mit Bossen × 6 schaffte kein Bot das Levelende in 45 Minuten ([[Bugs & Ideen]] Paket C).
- **Ältere Fehler, nicht behoben:** Code im Kommentar in `elite_make` und `forest_enemy_setup`; `spr_fx_en_quake` falsch zugeschnitten ([[Bugs & Ideen]]).
- **Wartet auf Codex:** Stilprobe der Gegner des Versunkenen Tempels, Ausholpose für den schweren Schlag (auch Wächter), Aufstehen der Wächter, Waldböden mit gestreckten Rändern, Video zur Ladung.
- **Aufräumen bei geschlossener IDE:** ungenutzte Samurai-Sprites `attack1–3` und Tafeln `spr_fx_atk_samurai_hit1–9`.
- Persönliche Abnahme: 3D-Level, Talentfenster, schwere Hiebe und Klänge, Wächter, Marker und Minimap.
- GameMaker: beim Öffnen „Neu laden“ wählen (neue Sprites und Skripte). `ObjectSpawner/Step_0.gml` (Leerzeile der IDE) ist nicht committet. Commits sind lokal (nicht gepusht).
- Fremde unversionierte Ordner (`.cache/`, `FirstGame_ArtPack/audio/`, Boss-Entwürfe, `preview-tools`) unverändert lassen.
