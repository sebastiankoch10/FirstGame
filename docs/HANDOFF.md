---
tags: [handoff, status]
updated: 2026-12-06
agent: Codex
---
# Übergabe

**Zuletzt dran: Codex, 06.12.2026** · Samurai-Schritt B nach Wahl C und beide vollständigen Wächter geliefert. Zuvor hat Claude den Tempel (Level 2) mit Bausatz und Ausgestaltung eingebaut. Wald in 3D und die Spieltest-Wünsche stehen im laufenden Einbauplan.

## Stand
- **Entscheidungen des Nutzers (06.12., [[Leitbild]] „Kampagne und Laufkurve“, [[Kampf & Begegnungen]] 10, [[DECISIONS]]):** Akt 1 ist ein Weg aus drei 3D-Leveln: Wald → Tempel → Versunkener Tempel. Ab Minute 25 führt jedes Level zum Übergang ins nächste; der Zugang zum Bossplatz ist je Lauf ein anderer. Der Wald wird nicht 1:1 nachgebaut.
- **Im Spiel (06.12.):**
  - Level 2 **Tempel** mit der Welt von Codex ([[Welt 3D]]): Boden aus Hofpflaster, Hallenfliesen, nassem Stein und Gartenerde nach Karte; Becken mit flachem Wasser; Kronen, Säulengänge und Torrahmen blenden um den Helden aus und verdecken nie eine Figur; Statuen und Säulen verdecken wie Mauern; Verschlüsse von Codex in den geschlossenen Toren; der Abstieg mit Wasser am Fuß und geschlossenem Siegel.
  - Level 3 **Versunkener Tempel**. In beiden 3D-Leveln stehen die Fundorte eines Laufs als Entwürfe von Codex (Sperrinseln aus dem Modell, Mitte frei).
  - Level 1 **Wald** ist noch 2D und nimmt das nächstgelegene Tor.
  - Zufall: Das echte Projekt ruft `randomize()` auf; Testkopien und Simulationen behalten die feste Folge.
- **Werkzeuge der 3D-Welt:** `tests/tools/world3d/build_kit.py` (Tabelle `KITS`: `tempel`, `schrein`; `PENDING`: `wald`, nur `--dry`), `write_world_data.py`, `build_grundriss.py`. Die Suite `docs` meldet FAIL, wenn eine erzeugte Datei nicht zu ihrer Quelle passt.
- **Spieltest-Grafik von Codex, Einbau offen:** `FirstGame_ArtPack/characters/hits_2026-12/samurai_schwer/` enthält alle neun Posenbögen. Der Nutzer wählte C „Druckkamm“, Profile und Zuordnung je Hit unter `vfx/stil_2026-12/schnitt/samurai/c/`. Die Klingenpunkte müssen aus den Posen abgelesen werden. Schrein- und Waldwächter unter `enemies/waechter_2026-12/` mit je 228 Animationsbildern und Kontakt in Bild 5. Kartenmarker unter `ui/marker/`. Format und Sichtprüfung PASS, Einbau/Laufzeit NOT RUN. Siehe [[Bugs & Ideen]] 18, 22, 23, 26.
- **Weitere Lieferungen mit offenem Einbau:** Wald (878 Plätze, Verschlüsse, Geländekarten, Außentor), Nordblitze und Partikelsymbol. Teil B (Effekte): 89 Einträge „Einbau offen“ ([[Effekt-Bestand]]).
- **Balancing-Zahlen unverändert.** Die Urteile des Nutzers (Bosse Leben × 6, Eliten bis 20 s, Samurai 96 / 56) sind noch nicht umgesetzt.

## Nächste Teile dieses Auftrags
1. **Teil 2: Wald in 3D** (Roadmap K48): Wald in `KITS` und in den Spieldaten, Level 1 auf `RoomWorld3D`, sperrende Stämme, Außentor am Bossplatz; der 2D-Wald bleibt bis zur Abnahme durch den Nutzer.
2. **Danach:** die Spieltest-Wünsche 14–26 in Paketen ([[Bugs & Ideen]], zweiter Abschnitt, mit den Urteilen des Nutzers).

## Tests (06.12., Teil 1)
- Stufe 3 PASS: `docs`, `effects`, `anchors`, `static`, `regression` 627, `feature` 1171, `boss` 235, `level` 48, `world` 173.
- Aufnahmen PASS: Tempel (Start, Becken, Ahorn und Säulengang, Tore nach Minute 25), Versunkener Tempel `w3tour`; nach den Befunden selbst nachgesehen: Statue verdeckt den Helden (mit Silhouette), Lichtung in der Ahornkrone (volle Auflösung).
- Prüfer `qa`: drei Befunde (Wassermaske wiederholt sich außerhalb des Raums, Sperrinseln über 30 Einheiten, Lichtung falsch interpoliert), behoben. `visual-qa`: Statue verdeckte den Helden nicht, Ring über dem Beckenrand, behoben; Rest offen ([[Bugs & Ideen]]).
- NOT RUN: `visual`, `review`, `perf`, Simulationen; Fundorte im Tempel nicht aufgenommen.

## Offen (Information; nächste Arbeit entscheidet der Nutzer)
- Übergang nach dem Endboss (Siegel öffnet sich, Abstieg in den Versunkenen Tempel) und Quellordner im ArtPack umbenennen ([[Bugs & Ideen]] „Drei 3D-Level“).
- Persönliche Abnahme: Tempel mit Bausatz, Fundorte, Zufallszugang, Versunkener Tempel; [[Welt 3D]] „Probleme“.
- GameMaker: beim Öffnen „Neu laden“ wählen. `ObjectSpawner/Step_0.gml` (Leerzeile der IDE) ist nicht committet. Die Commits seit Teil A sind lokal (nicht gepusht).
- Fremde unversionierte Ordner (`.cache/`, `FirstGame_ArtPack/audio/`, Boss-Entwürfe, `preview-tools`) unverändert lassen.
