---
tags: [handoff, status]
updated: 2026-12-08
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 08.12.2026** · Hydra Teil 2: Arena mit Flut und die acht Mechaniken als 3D-Körper mit Tönen ([[Boss-Design]] E4, [[Bosse]] „Hydra“). Davor Codex (07.12.): Hydra A mit sieben Elementköpfen und Schwanzschleife (ArtPack, noch nicht eingebaut), Nebelgrat-Auswahl.

## Stand
- **Akt 1** (Nutzer 06.12.): Wald → Tempel → Versunkener Tempel, alle drei in `RoomWorld3D` ([[Welt 3D]]). Der 2D-Wald bleibt bis zur Abnahme hinter `global.forest_2d`.
- **Hydra** (eigener Boss ohne Codex, Figur als Pixel, Attacken als echte 3D-Körper, keine Bodenmarkierungen):
  - Teil 1: Figur (Blender → Pixel), Hälse als beleuchtete Röhren, Becken, feste Kamera, Trefferformen.
  - Teil 2: Halbkreis-Arena vor dem Becken; betritt der Held sie, steigt ringsum die Flut (Waten 26 px, Berührung schadet). Acht Mechaniken in `scripts/hydra_attacks`: Kopfreihe (Eis, Blitz, Dunkelheit), Ringwelle, Geysir, Kreuzatem, Schachbrett der Tiefe (auf den Fliesen der Halle), Schwerer Biss (perfektes Ausweichen betäubt den Kopf), Nebel der Dunkelheit, Steigende Flut. Körper in `scripts/hydra_fx` mit Shader `sh_hydra_fx` (voll aufgelöst, Weltlicht, Tiefe). 18 Töne (`Audio/Sources/compose_hydra.py`).
  - Der Ablauf spielt die acht Mechaniken bisher nur der Reihe nach.
  - Start: Testmodus „Bosskampf“ → Hydra (wechselt in Level 3) oder Testraum im Versunkenen Tempel.
- **Balancing:** Hydra 9.200 Leben (× 6), Schaden der Mechaniken nach dem Maß des Drachen als erste Werte (Plan abgenommen); sonst nichts geändert.

## Nächster Auftrag: Hydra Teil 3 (neue Sitzung „Hydra, Teil 3“)
- Geschriebener Kampf (Phasen, Kombinationen, Zwischenphase „Sturmflut“, Enrage), Endboss von Level 3, Boss-Suite mit Ausweich-Orakel, Aufnahme. Dabei die Arena-Regel klären ([[Bugs & Ideen]] „Hydra Teil 2“ (8)).

## Tests (08.12., Hydra Teil 2)
- Stufe 3 PASS: regression 628, feature 1201, boss 235, level 46, visual 30, world 210 Prüfungen (mit Fall `hydra`); docs, effects, anchors, static PASS. regression und world je einmal mit Absturzcode 0xC0000005 beim Beenden nach vollständigem Ergebnis (bekannter sporadischer Fehler, als PASS gewertet). world lief nach einem behobenen Fehler im eigenen Testfall einzeln neu, die übrigen Suiten aus demselben Code (Cache).
- Aufnahmen je Mechanik (`record_scene.py boss --boss hydra --ability 1…8`, zuletzt 08.12.): PASS, 0 Ausnahmen.
- Prüfer `qa` vor dem Commit (Befunde behoben oder als offen eingetragen). `visual-qa` dreimal: Die erste Prüfung fand drei schwere Befunde (Nebel-Vorwarnung, Felder des Schachbretts, Pausenbild der Aufnahme), behoben bzw. eingetragen. Die zweite fand zwei mittlere (Eis kleiner als die Trefferfläche, abtauchende Köpfe ohne Spritzer). Die dritte bestätigt Eis, Dunkelheit und Spritzer; die Blitzausläufer reichten noch nicht bis zum Rand, danach behoben und in einer Nachaufnahme selbst gesichtet (ohne vierte Prüfung); den Spritzer danach vergrößert, ebenfalls ohne erneute Prüfung.
- NOT RUN: `perf` (Flut wird beim Steigen jedes Bild neu gebaut, bis zu 160 Körper), Hörabnahme der Töne, echte Rolle beim Biss.

## Offen (Information)
- **Hydra:** [[Bugs & Ideen]] „Hydra Teil 1“ und „Hydra Teil 2“ (Arena von außen angreifbar, Schaden der Mechaniken nicht spielerisch geprüft, Silhouette hinter Wasserkörpern, Lesbarkeit der Fontänen, kleinere Befunde der Sichtprüfung).
- **Hydra-Figur (Codex):** Kopfbögen Form A in sieben Elementfarben und Schwanzschleife geliefert (`FirstGame_ArtPack/bosses/hydra_2026-12/formstudien/`); Einbau der Elementköpfe, Körperbilder ohne eingebrannten Schwanz und fortlaufende Bewegung stehen aus. [[Boss-Design]] E4.
- **Nebelgrat:** Grundriss, 3D-Bausatz, fertige Bodenmaterialien, Platzierung und Einbau stehen aus. [[Visuelles Leitbild & Animation]] 4.3.
- **Oberfläche:** Bei 1080p streckt GameMaker die GUI um 1,5 mit Punktabtastung ([[Bugs & Ideen]] Paket F (1)).
- **Empfehlung Balancing (nicht geändert):** Samurai über die Zeit etwa −29 %; mit Bossen × 6 schaffte kein Bot das Levelende in 45 Minuten ([[Bugs & Ideen]] Paket C).
- **Wartet auf Codex:** Stilprobe der Gegner des Versunkenen Tempels, Ausholpose für den schweren Schlag, Aufstehen der Wächter, Waldböden mit gestreckten Rändern, Video zur Ladung.
- **Aufräumen bei geschlossener IDE:** ungenutzte Samurai-Sprites `attack1–3` und Tafeln `spr_fx_atk_samurai_hit1–9`.
- Persönliche Abnahme: 3D-Level, Talentfenster, schwere Hiebe, Wächter, Marker und Minimap, neue Schrift, Hydra-Figur, Hydra-Attacken und -Töne.
- GameMaker: beim Öffnen „Neu laden“ wählen (neue Skripte, Shader und Töne der Hydra). `ObjectSpawner/Step_0.gml` (Leerzeile der IDE) ist nicht committet. Commits sind lokal (nicht gepusht).
- Fremde unversionierte Ordner (`.cache/`, `FirstGame_ArtPack/audio/`, Boss-Entwürfe, `preview-tools`) unverändert lassen.
