---
tags: [handoff, status]
updated: 2026-12-06
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 06.12.2026** · Aufträge an Codex geschrieben (Level 1 in 3D, Restposten), Entscheidung des Nutzers im Kanon. Davor am selben Tag: Teil B „Ein Aussehen für alle Effekte“ (Commit `1c5f03ef8`).

## Stand
- **Neu (Nutzer 06.12.):** Level 1 „Verzauberter Wald“ wird eine 3D-Welt wie Level 2 und sieht aus wie der heutige Pixelwald ([[Visuelles Leitbild & Animation]] 4.3, [[DECISIONS]], Roadmap K48). **Im Spiel ist dazu nichts geändert**, der Wald ist weiter 2D.
- **Aufträge an Codex (offen):**
  - `FirstGame_ArtPack/world3d/AUFTRAG_CODEX_WELT3D_LEVEL1_2026-12.md`: Stilprobe (danach Halt, der Nutzer entscheidet über den Look), Bausatz, Ausgestaltung über Claudes Grundriss; Nachträge zu Level 2 (Fundorte, `bodenplatte_schief`). Referenzbilder des heutigen Waldes: `FirstGame_ArtPack/world3d/level1/referenz/`.
  - `FirstGame_ArtPack/vfx/AUFTRAG_CODEX_RESTPOSTEN_2026-12.md`: Figur Uralter Golem, Blitze der Gewitterwolke nach Norden, Symbol der Elementarpartikel.
- **Teil B (Effekte):** Regel umgesetzt (eine Pixelgröße, Formen nur von Codex, nichts skaliert), Suite `effects` mit Ausnahmeliste (84 „bleibt“, 0 „wartet auf Codex“, 89 „Einbau offen“), jeder Effekt mit Status in [[Effekt-Bestand]].
- Balancing-Zahlen unverändert. Keine Review-Einträge, keine persönliche Freigabe.

## Plan für Level 1 in 3D (liegt dem Nutzer vor, noch nicht abgenickt)
1. Grundriss Level 1 aus dem heutigen Wald (Wege, fünf Ruinenplätze, Baumgruppen aus `layout.json`), damit Codex Paket 3 beginnen kann.
2. 3D-Werkzeuge und Laufzeit von „Level 2“ auf „je Level“ umstellen (`w3_level2`, `build_level2_kit.py`, `datafiles/world3d/level2/`).
3. Neue Technik für den Wald: Kronen ausblenden, Laub mit hartem Alpha, Bodenmischung nach Karte, Schatten der Kronen.
4. Weltverlauf, Wetter, Fundorte und Karte im 3D-Wald; Tests, Aufnahmen, Leistungsmessung.
- **Offene Entscheidungen des Nutzers:** fester Tempelhof statt Platzwahl je Lauf; sperrende Stämme (heute sperren Bäume nicht); 2D-Wald nach der Abnahme entfernen (Level 3–9 sind heute ebenfalls der Wald); Reihenfolge gegenüber dem Einbau der Effekte.

## Tests (06.12.)
- Teil B, Stufe 3: PASS `docs`, `effects`, `anchors`, `static`, `regression` 627, `feature` 1171, `boss` 235, `level` 48, `visual` 30, `world` 142. NOT RUN: `review`, `perf`, Simulationen.
- Dieser Auftrag (nur Doku und Aufträge): `docs` PASS; kein Build nötig.

## Offen (Information; nächste Arbeit entscheidet der Nutzer)
- **Einbau der Lieferungen von Codex** (eigener Auftrag): 89 Einträge „Einbau offen“ ([[Bugs & Ideen]]). Vorschlag für die Ringe der Bosse steht dort (füllen mit `flammenteppich` und `kristallsprung`, kein Ringstück).
- **Abweichung in Teil B ([[DECISIONS]] 06.12., Punkt 12):** Wirbelsäule des Sonnenurteils, Streifen des Sternenfalls und `spr_v2_fx_0..5` bleiben bis zum Einbau der Bögen.
- Die 13 Wünsche aus dem Spieltest ([[Bugs & Ideen]], erster Abschnitt); Bossleben ×10 braucht einen ausdrücklichen Auftrag.
- Nicht bestellt, nur auf Wunsch des Nutzers: eigene Gegner und Bosse des Schreins; gemalte Auto-Hit-Tafeln als Pixelbögen neu.
- Persönliche Abnahme von Level 2; [[Welt 3D]] „Probleme“; `tests/reports/` mit alten Dateien.
- GameMaker: beim Öffnen „Neu laden“ wählen. `ObjectSpawner/Step_0.gml` (Leerzeile der IDE) ist nicht committet. Die Commits seit Teil A sind lokal (nicht gepusht).
- Fremde unversionierte Ordner (`.cache/`, `FirstGame_ArtPack/audio/`, Boss-Entwürfe, `preview-tools`) unverändert lassen.
