---
tags: [handoff, status]
updated: 2026-12-14
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 14.12.2026** · K66: Der Tempel (Probe) ist eingebaut und ausgewertet. K67 ist bestätigt, der Auftrag an Codex liegt vor (`FirstGame_ArtPack/AUFTRAG_CODEX_PIXEL_UMSTELLUNG_2026-12.md`); der Einbau wartet auf Codex. Kein Push.

## Stand
- **Entscheidung nach der Probe (Nutzer 14.12. abends):** Das ganze Spiel bekommt die Machart der Arkanistin A: Pixel-Art mit fester Palette je Figur und harten Kanten, in ihrer Pixelgröße. Der gemalte Stil wird nicht übernommen, die neuen Gegner und Bosse schon. Soll: [[Visuelles Leitbild & Animation]] 4.5. Plan bestätigt, alle Empfehlungen angenommen: [[Roadmap & Vertical Slice]] K67. Codex setzt die gemalten Bilder um, Claude baut danach ein und räumt die Probe ab.
- **K66 (Claude):** Das neue Probelevel „Tempel (Probe)“ steht als vierte Spalte im Kampagnenmenü. Es hat den Level-Index 9 und ist ein Klon von Level 2 mit gleichen Werten. Soll: [[Roadmap & Vertical Slice]] K66 und [[Visuelles Leitbild & Animation]] 4.4. Ist: [[Level & Welten]] „Tempel (Probe) · K66“.
  - Die Welt wird in 1920×1080 gezeichnet und überall gefiltert. Die gemalten Bilder von Codex erscheinen im Maßstab 0,5 ([[Rendering & Pixelraster]]). Die scharfe Ebene aus K65 ist in der Probe aus.
  - Gegner ist nur der Laubpavian mit acht Bildern Schlag. Bosse: Seidenkönigin, Glasheilige und Aschebraut mit gemalten Posen, Übergängen, Teilen und Effekten in drei Ebenen ([[Bosse]]).
  - Fähigkeiten: Geschoss, Strahl, Nova, Aura, Schild und Wall als weiche Punkte. Elemente und Reaktionen gibt es dort nicht ([[Zauber & Passiva]], [[Elemente]]). Schadenszahlen sind weich.
  - Die Arkanistin ist in der Probe gesperrt; im Testmenü startet stattdessen der Schwertkämpfer. Abgeschaltet sind Waldrollen, Wächter, Ausrüstung am Boden und Elite-Auren.
  - Import: `tests/tools/art/import_probe_temple.py` (58 Sprites, Schrift, `scripts/probe_art`, Texturgruppe `Probe_Tempel`). Logik: `scripts/probe_level`.
- **Boss-Attacken immer 3D (Nutzer 14.12.):** Siehe [[Boss-Design]] E3. Die Pixel-Gefahren der Hofbosse bleiben in der Probe bis zur 3D-Fassung unverändert, ohne Umbau.
- **K65:** Gemalte Figuren gibt es in jedem Level, je Klasse wählbar ([[Charaktergrafik]]). Abnahme offen.
- **Waldmusik:** Sie ist eingebaut und rund 5 dB leiser als vorher. Die Hörprobe steht aus ([[Audio]]).

## Prüfstand K66
- Stufe 3 PASS: docs, effects, anchors, static, regression 628, feature 1492, boss 423, level 46, visual 41 und world 175 Prüfungen. Bei world gab es den bekannten Absturz 0xC0000005 beim Beenden.
- Leistung in der Probe PASS: `horde` p95 24,0 ms, `rare_salvo` p95 31,9 ms bei einer Grenze von 33,4 ms ([[Tests & QA]]).
- Aufnahmen PASS: Kampf mit dem Schwertkämpfer und alle drei Hofbosse in Level 9.
- Prüfer `qa`: keine belegbaren Fehler. Sein Hinweis zum Testmenü ist behoben.
- `visual-qa`: Die gemalten Figuren sind weich. Die Pixelreste und drei unklare Punkte stehen in [[Bugs & Ideen]] K66 (2) und (7).
- Persönliche Abnahme: offen (nur der Nutzer).

## Offen (Information)
- K66 (1) bis (8) und K65 (1) bis (6) stehen in [[Bugs & Ideen]].
- Unversioniert liegt `FirstGame_ArtPack/audio/level1_music_concept_2026-11/` (alte Musikentwürfe). Löschen nur nach Rückfrage.
- Testläufe nur einzeln, weil der PC unter paralleler Last neu startete.
- Fremde Änderungen bleiben erhalten: Projektdatei (IDE-Sortierung), Spawner, Berichte und `QA/data`. Kein Push.
