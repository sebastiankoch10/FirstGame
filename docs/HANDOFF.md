---
tags: [handoff, status]
updated: 2026-12-07
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 07.12.2026** · Pakete A (Talentfenster), B (schwere Hiebe und Schläge) und C (Bosse × 6, Eliten etwa 20 s, Wächter der Kartenorte) sind fertig. Der Nutzer hat für die Nacht freie Hand gegeben: D–F folgen ohne Rückfragen ([[DECISIONS]] 07.12. „Kampfgefühl“).

## Stand
- **Akt 1** (Nutzer 06.12.): Wald → Tempel → Versunkener Tempel, alle drei in `RoomWorld3D` mit den Bausätzen von Codex ([[Welt 3D]]). Der 2D-Wald bleibt bis zur Abnahme hinter `global.forest_2d` ([[Level & Welten]]).
- **Samurai (07.12.):** ein schwerer Hieb je Auto-Angriff, 96 / 56, Abschlüsse und Konter ([[Klassen]] 3). Kein Rückstoß durch Treffer in allen Klassen. Schwerer Schlag der Eliten, Skelettwachen und Wächter ([[Kampf & Begegnungen]] 7).
- **Paket C (07.12.):** Leben aller Bosse × 6 (`BOSS_HP_FACTOR`). Eliten leben bei der Stärke des Spielers etwa 20 s: gemessene Schadenskurve je Minute (`elite_life`, `QA/data/elite-life-2026-12-07/`). Wächter der Kartenorte mit den Figuren von Codex (`scripts/guardians`): ruhende Gruppe mit Zeichen, Schaden weckt alle, Aufstehen, Gehen, schlichter und schwerer Schlag, Leine 900 px, Todesstreifen, Kartenzeichen.
- **Balancing:** freigegeben und umgesetzt Samurai 96 / 56, Bosse × 6, Eliten etwa 20 s. Erste Werte des Agenten: Wächter-Abstände 90 / 100 / 110 px, Tempo 0,82, Aufstehen 0,9 s.

## Nächste Teile (Nacht 07.12., je Paket ein Commit)
1. **D** Marker und Minimap (22, 23; Lieferung `FirstGame_ArtPack/ui/marker/`). 2. **E** Gegner im Versunkenen Tempel (20). 3. **F** Menüdurchgang.

## Tests (07.12., Paket C)
- Stufe 3 PASS: `docs`, `effects`, `anchors`, `static`, `regression` 628, `feature` 1194, `boss` 235, `level` 46, `visual` 30, `world` 190.
- Aufnahmen `record_scene.py guardian --level 0` und `--level 1` PASS, selbst gesehen; `qa` und `visual-qa` gelaufen, Befunde behoben oder in [[Bugs & Ideen]] (Paket C, 1–7).
- Messung Eliten: 8 Bot-Läufe (Stufe 4, auf Auftrag „Kurve, gemessen“); Kontrollrunde mit den neuen Werten NOT RUN.
- NOT RUN: `review`, `perf`; Weckton nicht angehört.

## Offen (Information)
- **Empfehlung Balancing (nicht geändert):** Schaden der Samurai über die Zeit etwa −29 %; gleich wäre etwa 79 je Hieb ([[Bugs & Ideen]]).
- **Nebenbefund:** Mit Bossen × 6 schaffte kein Bot das Levelende in 45 Minuten ([[Bugs & Ideen]] Paket C).
- **Ältere Fehler, nicht behoben:** Code im Kommentar in `elite_make` und `forest_enemy_setup`; `spr_fx_en_quake` falsch zugeschnitten ([[Bugs & Ideen]]).
- **Wartet auf Codex:** Ausholpose für den schweren Schlag (auch Wächter), Aufstehen der Wächter, Waldböden mit gestreckten Rändern, Video zur Ladung.
- **Aufräumen bei geschlossener IDE:** ungenutzte Samurai-Sprites `attack1–3` und Tafeln `spr_fx_atk_samurai_hit1–9`.
- Persönliche Abnahme: 3D-Level, Talentfenster, schwere Hiebe und Klänge, Wächter.
- GameMaker: beim Öffnen „Neu laden“ wählen (neue Sprites und Skripte). `ObjectSpawner/Step_0.gml` (Leerzeile der IDE) ist nicht committet. Commits sind lokal (nicht gepusht).
- Fremde unversionierte Ordner (`.cache/`, `FirstGame_ArtPack/audio/`, Boss-Entwürfe, `preview-tools`) unverändert lassen.
