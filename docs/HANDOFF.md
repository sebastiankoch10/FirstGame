---
tags: [handoff, status]
updated: 2026-12-07
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 07.12.2026** · Pakete A (Talentfenster) und B (schwerer Hieb der Samurai, schwerer Schlag der Gegner) sind fertig. Der Nutzer hat für die Nacht freie Hand gegeben: C–F folgen ohne Rückfragen ([[DECISIONS]] 07.12. „Kampfgefühl“).

## Stand
- **Akt 1** (Nutzer 06.12.): Wald → Tempel → Versunkener Tempel, alle drei in `RoomWorld3D` mit den Bausätzen von Codex ([[Welt 3D]]). Der 2D-Wald bleibt bis zur Abnahme hinter `global.forest_2d` ([[Level & Welten]]).
- **Samurai (07.12.):** ein schwerer Hieb je Auto-Angriff, Folge 1 bis höchster Hit, dann 1, Treffer setzt auf 1; Band „Druckkamm“ und Posen von Codex, 96 / 56; Abschlüsse und Konter zünden Markierungen, geben Ladung, Hit 9 Makellos ([[Klassen]] 3, [[Klassen & Startwaffen]]).
- **Kein Rückstoß durch Treffer** in allen Klassen; nur Fähigkeiten, deren Text es sagt.
- **Schwerer Schlag der Gegner** (Eliten, Skelettwachen, Wächter der Kartenorte): Ausholen mit Rand, Aufblitzen und Warnton; Ausweichen im letzten Moment lässt sie taumeln und gibt der Samurai den Konter ([[Kampf & Begegnungen]] 7, `scripts/foe_heavy`).
- **Balancing:** freigegeben und umgesetzt Samurai 96 / 56. Freigegeben, noch nicht umgesetzt: Bosse Leben × 6, Eliten bis 20 s (Paket C).

## Nächste Teile (Nacht 07.12., je Paket ein Commit)
1. **C** Bosse × 6, Eliten bis 20 s (Faktor leitet der Agent ab), Wächter der Kartenorte mit den Figuren von Codex (`FirstGame_ArtPack/enemies/waechter_2026-12/`; 24–26).
2. **D** Marker und Minimap (22, 23). 3. **E** Gegner im Versunkenen Tempel (20). 4. **F** Menüdurchgang.

## Tests (07.12., Paket B)
- Stufe 3 PASS: `docs`, `effects`, `anchors`, `static`, `regression` 627, `feature` 1181, `boss` 235, `level` 46, `visual` 30, `world` 190.
- Aufnahme `record_scene.py heavy --class Samurai --hits 9 --element 0 --element2 2` PASS, selbst gesehen. `qa` und `visual-qa`: Befunde behoben oder in [[Bugs & Ideen]] (Paket B, Punkte 1–9).
- NOT RUN: `review`, `perf`, Simulationen; Klänge nicht angehört; schwerer Schlag im 3D-Level nicht aufgenommen.

## Offen (Information)
- **Empfehlung Balancing (nicht geändert):** Schaden der Samurai über die Zeit etwa −29 %; gleich wäre etwa 79 je Hieb ([[Bugs & Ideen]]).
- **Älterer Fehler, nicht behoben:** `elite_make` und `forest_enemy_setup` haben Code im Kommentar (Eliten ohne ×1,25 Schaden und ×1,2 Größe) ([[Bugs & Ideen]]).
- **Wartet auf Codex:** Ausholpose für den schweren Schlag; Waldböden mit gestreckten Rändern; Video zur Ladung.
- **Aufräumen bei geschlossener IDE:** ungenutzte Samurai-Sprites `attack1–3` und Tafeln `spr_fx_atk_samurai_hit1–9`.
- Persönliche Abnahme: 3D-Level, Talentfenster, schwere Hiebe und Klänge.
- GameMaker: beim Öffnen „Neu laden“ wählen. `ObjectSpawner/Step_0.gml` (Leerzeile der IDE) ist nicht committet. Commits sind lokal (nicht gepusht).
- Fremde unversionierte Ordner (`.cache/`, `FirstGame_ArtPack/audio/`, Boss-Entwürfe, `preview-tools`) unverändert lassen.
