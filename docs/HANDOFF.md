---
tags: [handoff, status]
updated: 2026-12-07
agent: Codex
---
# Übergabe

**Zuletzt dran: Codex, 07.12.2026** · Beide Waldmusik-Schleifen jetzt im 4/4-Takt bei 112 BPM mit Kick und Synthbass. Die vorhandenen Dateinamen bleiben die Einbauquelle ([[Audio]]). Dateiformat, Kick-Raster, Schleifen und Überblendung PASS. Wiedergabe im Spiel NOT RUN.

## Stand
- **Entscheidungen des Nutzers (06.12., [[Leitbild]] „Kampagne und Laufkurve“, [[Kampf & Begegnungen]] 10, [[DECISIONS]]):** Akt 1 ist ein Weg aus drei 3D-Leveln: Wald → Tempel → Versunkener Tempel. Ab Minute 25 führt jedes Level zum Übergang ins nächste; der Zugang zum Bossplatz ist je Lauf ein anderer.
- **Im Spiel (06.12.):** alle drei Level in `RoomWorld3D` mit den Bausätzen von Codex (`wald`, `tempel`, `schrein`):
  - **Wald:** Boden aus fünf Materialien nach zwei Karten, Bach, sperrende Stämme, ausblendende Kronen, Außentor am Bossplatz, Verschlüsse in den Pfaden, Zufallszugang, Fundorte. Kein Wetter (Nebel und Regen sind noch 2D).
  - **Tempel:** Boden nach Karte, Becken, Kronen und Säulengänge blenden aus, Verschlüsse, Abstieg mit Siegel. **Versunkener Tempel** wie bisher.
  - **2D-Wald** bleibt bis zur Abnahme durch den Nutzer: Schalter `global.forest_2d` (`level_forest_2d()`); die älteren Suiten und Simulationen prüfen ihn weiter, `record_scene.py --forest2d` nimmt ihn auf ([[Level & Welten]]).
- **Werkzeuge:** `tests/tools/world3d/build_kit.py` (`KITS`: `wald`, `tempel`, `schrein`; Bodenatlas jetzt als Raster, höchstens 4096 Texel je Seite), `write_world_data.py`. Die Suite `docs` meldet FAIL, wenn eine erzeugte Datei nicht zu ihrer Quelle passt.
- **Lieferungen von Codex mit offenem Einbau:** Samurai-Posen Hits 1–9 und „Druckkamm“ (18), Wächter für Schrein und Wald (26), Kartenmarker (22), Partikelsymbol (15), Nordblitze, Waldmusik (`Audio/Music/wald_2026-12/`, [[Audio]]), Teil B Effekte (89 Einträge, [[Effekt-Bestand]]).
- **Balancing-Zahlen unverändert.** Die Urteile des Nutzers (Bosse Leben × 6, Eliten bis 20 s, Samurai 96 / 56) werden in den Paketen umgesetzt.

## Nächste Teile dieses Auftrags (Spieltest 14–26, [[Bugs & Ideen]] zweiter Abschnitt)
1. **Talentfenster und UI** (14, 15, 16, 17, 21): Beschreibung als feste Tafel rechts mit dem Video darunter; Kontostufe, Erfahrung bis zum nächsten Punkt und Partikel je Element unten; Text für „Ladung“ und „Klingentanz“; im Lauf erklären, dass Talente im Titelmenü gewählt werden; keine Reaktionsnamen; „Auslösungen“ aus der Laufstatistik.
2. **Hit-Folge und Samurai** (18, 19), 3. **Bosse, Eliten, Wächter** (24, 25, 26), 4. **Marker und Minimap** (22, 23), 5. **Gegner im Versunkenen Tempel** (20). Punkte 1–13 (05.12.) gehören nicht zu diesem Auftrag.

## Tests (06.12., Teil 2)
- Stufe 3 PASS: `docs`, `effects`, `anchors`, `static`, `regression` 627, `feature` 1171, `boss` 235, `level` 46 (jetzt der 3D-Wald), `visual` 30, `world` 190. `regression` und `feature` im zweiten Lauf; im ersten lief der Build in eine Zeitüberschreitung bzw. `feature` brach nach 307 Prüfungen ohne Fehler ab (bekannter Absturz im Tonsystem).
- Aufnahmen PASS: Wald `walk --level 0`, `w3gates --level 0 --full`, Tempel `walk --level 1`.
- Prüfer `qa`: Diff passt, keine Code-Befunde; eine verklebte Zeile in [[Welt 3D]] behoben. `visual-qa`: Befunde in [[Welt 3D]] „Probleme“ (Lücke am rechten Ende des Nordostpfads, offener Pfad unbeleuchtet, Kachelwiederholung, große unscharfe Kronen im unteren Drittel).
- NOT RUN: `review`, `perf`, Simulationen; Held unter einer Krone und Flügel des Außentors nicht im Bild geprüft.

## Offen (Information; nächste Arbeit entscheidet der Nutzer)
- **Wartet auf Codex:** Die fünf Waldböden haben an allen Rändern gestreckte Streifen und sind dasselbe Grundbild; im Spiel sichtbare Nähte ([[Bugs & Ideen]]).
- Übergang nach dem Endboss (Siegel, Abstieg) und Wetter im 3D-Wald ([[Bugs & Ideen]] „Drei 3D-Level“).
- Persönliche Abnahme: Wald und Tempel in 3D, Fundorte, Zufallszugang, Versunkener Tempel; danach den 2D-Wald entfernen.
- GameMaker: beim Öffnen „Neu laden“ wählen. `ObjectSpawner/Step_0.gml` (Leerzeile der IDE) ist nicht committet. Commits sind lokal (nicht gepusht).
- Fremde unversionierte Ordner (`.cache/`, `FirstGame_ArtPack/audio/`, Boss-Entwürfe, `preview-tools`) unverändert lassen.
