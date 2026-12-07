---
tags: [handoff, status]
updated: 2026-12-07
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 07.12.2026** · Paket A der Spieltest-Wünsche ist fertig (Talentfenster, 14–17, 21). Der Nutzer hat für die Nacht freie Hand gegeben: Pakete B–F folgen ohne Rückfragen ([[DECISIONS]] 07.12. „Kampfgefühl“). Codex hat die Waldmusik auf 112 BPM mit Kick und Synthbass gebracht ([[Audio]], Wiedergabe im Spiel NOT RUN).

## Stand
- **Akt 1** (Nutzer 06.12.): Wald → Tempel → Versunkener Tempel, alle drei in `RoomWorld3D` mit den Bausätzen von Codex ([[Welt 3D]]). Der 2D-Wald bleibt bis zur Abnahme hinter `global.forest_2d` ([[Level & Welten]]).
- **Talentfenster (07.12.):** Beschreibung im festen Fenster am Feldrand, Video darunter, Ring am gezeigten Knoten; Leiste mit Talentpunkten, Erfahrung bis zum nächsten Punkt und Partikeln je Element (Perle von Codex, `spr_ui_particle`). Im Lauf nur Übersicht, das Fenster sagt das. Keine Reaktionsnamen, keine „Auslösungen“ in den Laufstatistiken ([[Talente]]).
- **Balancing-Zahlen unverändert.** Freigegeben, aber noch nicht umgesetzt: Bosse Leben × 6, Eliten bis 20 s, Samurai Abklingzeit 96 / Schaden 56.

## Nächste Teile (Nacht 07.12., je Paket ein Commit, [[DECISIONS]] 07.12.)
1. **B, schwerer Hieb der Samurai** (18, 19): Posen Hits 1–9 und Band „Druckkamm“ von Codex, 96 / 56, Hit-Folge 1 bis höchster Hit, dann 1; kein Rückstoß in allen Klassen; Stillstand und Taumeln beim Treffer; Ton in drei Schichten; Gegner mit sichtbarem schweren Schlag und belohntem Ausweichen im letzten Moment; Elemente als Mantel über dem Hieb; Zauber markieren, Abschluss zündet (Ladung und Makellos darin). Nur die Samurai, die anderen Klassen bleiben sonst unberührt.
2. **C** Bosse × 6, Eliten bis 20 s, Wächter (24–26). 3. **D** Marker und Minimap (22, 23). 4. **E** Gegner im Versunkenen Tempel (20). 5. **F** Menüdurchgang.
- Fehlende Töne und Formen macht der Agent für diesen Auftrag selbst; kostenlose Werkzeuge sind erlaubt (ffmpeg, scipy, soundfile, pedalboard).

## Tests (07.12., Paket A)
- Stufe 3 PASS: `docs`, `effects`, `anchors`, `static`, `regression` 627, `feature` 1175, `boss` 235, `level` 46, `visual` 30, `world` 190.
- Aufnahmen `uishot` aller Klassen (Fenster rechts und links, volle Leiste mit sieben Elementen) selbst gesehen. `qa`: ein Befund (Ringtasten bei gewähltem Element), vier Doku-Stellen; `visual-qa`: Markierung des Knotens, Deckkraft, Kontrast; alles behoben. Ältere Befunde in [[Bugs & Ideen]].
- NOT RUN: `review`, `perf`, Simulationen; Weltkarte ohne „Auslösungen“ nicht aufgenommen.

## Offen (Information)
- **Wartet auf Codex:** Waldböden mit gestreckten Rändern ([[Bugs & Ideen]]). Video zur Ladung (Punkt 9).
- Übergang nach dem Endboss, Wetter im 3D-Wald ([[Bugs & Ideen]] „Drei 3D-Level“).
- Persönliche Abnahme: 3D-Level, Talentfenster.
- GameMaker: beim Öffnen „Neu laden“ wählen. `ObjectSpawner/Step_0.gml` (Leerzeile der IDE) ist nicht committet. Commits sind lokal (nicht gepusht).
- Fremde unversionierte Ordner (`.cache/`, `FirstGame_ArtPack/audio/`, Boss-Entwürfe, `preview-tools`) unverändert lassen.
