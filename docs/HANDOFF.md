---
tags: [handoff, status]
updated: 2026-12-07
agent: Codex
---
# Übergabe

**Zuletzt dran: Codex, 07.12.2026** · Hydra A mit sieben voll eingefärbten Elementköpfen in je 32 Richtungen, Leuchtmasken und der Schwanzschleife in `FirstGame_ArtPack/bosses/hydra_2026-12/formstudien/`. Nebelgrat: 24 Requisitengruppen und sechs Böden gewählt. Laufender Hydra-Einbau und die Pakete A–F stehen unten und in [[LOG]].

## Stand
- **Akt 1** (Nutzer 06.12.): Wald → Tempel → Versunkener Tempel, alle drei in `RoomWorld3D` ([[Welt 3D]]). Der 2D-Wald bleibt bis zur Abnahme hinter `global.forest_2d`.
- **Hydra** ([[Boss-Design]] E4, [[Bosse]] „Hydra“): eigener Boss ohne Codex, alle Attacken später echte 3D-Körper, keine Bodenmarkierungen. Teil 1 umgesetzt: Blender-Modell → Pixel (Körper, Köpfe in 32 Stufen, Leuchten; `tests/tools/bosses/build_hydra.py`), Hälse als beleuchtete Röhren (`sh_hydra_neck`), Becken am Boss-Punkt der Halle, feste Kamera, Trefferformen, ein gezeigter Biss ohne Treffer. Start: Testmodus „Bosskampf“ → Hydra (wechselt in Level 3) oder Testraum im Versunkenen Tempel.
- **Balancing:** Hydra 9.200 Leben (× 6), Schaden nach dem Maß des Drachen als erste Werte (Plan abgenommen); sonst nichts geändert.

## Nächster Auftrag: Hydra Teil 2 (neue Sitzung „Hydra, Teil 2“)
- Arena (Halbkreis vor dem Becken, Rand aus tiefem Wasser) und die Mechaniken aus E4 als 3D-Körper mit Tönen; danach Teil 3: geschriebener Kampf, Endboss von Level 3, Boss-Suite mit Ausweich-Orakel, Aufnahme.

## Tests (07.12., Hydra Teil 1)
- Stufe 3 PASS: regression 628, feature 1201, boss 235, level 46, visual 30, world 204 (mit Fall `hydra`) Prüfungen; static, effects, anchors, docs PASS (docs nach Nachtrag der IDE-Ordner erneut gelaufen, danach Kompilierung ok). Aufnahme `record_scene.py boss --boss hydra` PASS, 0 Ausnahmen.
- Prüfer `qa` vor dem Commit (Katalogtest und Effektregel nachgezogen); `visual-qa` zweimal (Befunde behoben, Nachprüfung PASS).
- NOT RUN: `perf`, Leistung der Hälse; Lebensleiste der Hydra nicht im Bild geprüft; Testraum mit der Hydra nur im Code geprüft.

## Offen (Information)

- **Nebelgrat:** Grundriss, 3D-Bausatz, fertige Bodenmaterialien, Platzierung und Einbau stehen aus. [[Visuelles Leitbild & Animation]] 4.3.
- **Hydra-Figur:** Kopfbögen Form A für sieben Elemente sowie Schwanzschleife (24 Bilder, Blender und Atlas) geliefert. Einbau der Elementköpfe, Körperbilder ohne eingebrannten Schwanz und Einbau der fortlaufenden Bewegung stehen aus. [[Boss-Design]] E4.
- **Hydra:** Held kann ins Becken laufen, Truhe kann im Becken liegen, Schadenszahlen am Körper, flaches Becken, Biss als Platzhalter ([[Bugs & Ideen]] „Hydra Teil 1“).
- **Oberfläche:** Bei 1080p streckt GameMaker die GUI um 1,5 mit Punktabtastung ([[Bugs & Ideen]] Paket F (1)).
- **Empfehlung Balancing (nicht geändert):** Samurai über die Zeit etwa −29 %; mit Bossen × 6 schaffte kein Bot das Levelende in 45 Minuten ([[Bugs & Ideen]] Paket C).
- **Wartet auf Codex:** Stilprobe der Gegner des Versunkenen Tempels, Ausholpose für den schweren Schlag, Aufstehen der Wächter, Waldböden mit gestreckten Rändern, Video zur Ladung.
- **Aufräumen bei geschlossener IDE:** ungenutzte Samurai-Sprites `attack1–3` und Tafeln `spr_fx_atk_samurai_hit1–9`.
- Persönliche Abnahme: 3D-Level, Talentfenster, schwere Hiebe, Wächter, Marker und Minimap, neue Schrift, Hydra-Figur.
- GameMaker: beim Öffnen „Neu laden“ wählen (neue Skripte, Shader und Sprites der Hydra). `ObjectSpawner/Step_0.gml` (Leerzeile der IDE) ist nicht committet. Commits sind lokal (nicht gepusht).
- Fremde unversionierte Ordner (`.cache/`, `FirstGame_ArtPack/audio/`, Boss-Entwürfe, `preview-tools`) unverändert lassen.
