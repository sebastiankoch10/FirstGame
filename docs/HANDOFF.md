---
tags: [handoff, status]
updated: 2026-12-06
agent: Codex
---
# Übergabe

**Zuletzt dran: Codex, 06.12.2026** · Samurai-Schritt A, Kartenmarker und zwei Wächter-Stilproben geliefert. Schnittwahl, Samurai-Schritt B und die vollständigen Wächter warten auf den Nutzer. Tempel-Bausatz und Ausgestaltung liegen ebenfalls als Quellen für den Einbau vor.

## Stand
- **Entscheidungen des Nutzers (06.12., [[Leitbild]] „Kampagne und Laufkurve“, [[Kampf & Begegnungen]] 10, [[DECISIONS]]):** Akt 1 ist ein Weg aus drei 3D-Leveln: Wald → Tempel → Versunkener Tempel. Ab Minute 25 führt jedes Level zum Übergang ins nächste, und der Zugang zum Bossplatz ist je Lauf ein anderer. Der Wald wird nicht 1:1 nachgebaut („kreative Freiheit“).
- **Im Spiel (06.12.):**
  - Level 2 ist der **Tempel**. Bis zum Einbau des gelieferten Bausatzes läuft er als Rohbau aus dem Grundriss (graue Körper, trocken). Level 3 ist der **Versunkene Tempel**. Beide laufen im Raum `RoomWorld3D` mit Auswahl durch `w3_key` ([[Level & Welten]], [[Welt 3D]]).
  - Ab Minute 25 bleibt ein Tor des Bossplatzes offen (erst die Seite, dann das Tor gewürfelt). Die anderen stehen zu, sobald sie außerhalb des Bildes liegen. Meldung, Pfeil, Entfernung und Karte führen um den Bossplatz zum offenen Tor. Der Wald ist weiter 2D und nimmt das nächstgelegene Tor.
  - Zufall: Das echte Projekt ruft beim Programmstart `randomize()` auf (Nutzer 06.12., [[DECISIONS]]). Testkopien und Simulationen behalten die feste Folge.
- **Namen und Werkzeuge der 3D-Welt (06.12., [[DECISIONS]], [[Welt 3D]]):** Raum `RoomWorld3D` (bisher `RoomShrine`), Skript `w3_worlds` (bisher `w3_level2`), Included Files unter `datafiles/world3d/<Schlüssel>/` (im Spiel bisher nur `schrein/`, vorher `level2/`). Bausatz: `tests/tools/world3d/build_kit.py --world KEY` (`--check` prüft, `--dry` wandelt eine Lieferung nur zur Probe um); Spieldaten: `write_world_data.py`; Grundrisse: `build_grundriss.py`. Die Suite `docs` meldet FAIL, wenn eine dieser erzeugten Dateien nicht zu ihrer Quelle passt. Die Quellordner `FirstGame_ArtPack/world3d/level1/` (Wald) und `level2/` (Versunkener Tempel) heißen noch wie früher, solange Codex darin arbeitet.
- **Bausatz des Versunkenen Tempels neu gebaut:** Die korrigierten OBJ-Normalen der schiefen Bodenplatte sind eingebaut (Claude, 06.12.). Die fünf gestalteten Fundorte liegen als Quellen vor.
- **Lieferungen von Codex:**
  - Wald: 86 Bausatzteile, 878 feste Platzierungen, fünf Zugangsverschlüsse und drei Gelände-Karten unter `FirstGame_ArtPack/world3d/level1/`. Am reservierten `boss_schaustueck` das gelieferte Außentor mit beiden geschlossenen Flügeln aus `tempel/bausatz/` einsetzen. Flügelpositionen und Scharnierpunkte stehen im Tempel-README und `tor_aussen.json`.
  - Tempel: 61 Bausatzteile, 398 feste Platzierungen, fünf Hallenzugänge und sieben Blender-Bilder unter `FirstGame_ArtPack/world3d/tempel/`. `platzierung.json` führt die Verschlüsse, die Bodenöffnung, das Wasser am Treppenfuß und die Fundortteile. Export, Format und direkte OBJ-Umwandlung PASS. Bausatz-Probelauf FAIL, da das Spielwerkzeug die vier Referenzen auf wiederverwendete Waldteile noch nicht auflöst. Einbau und Laufzeit NOT RUN.
  - Restposten geliefert (Uralter Golem, Nordblitze, Partikelsymbol, fünf Fundorte), Einbau/Laufzeit NOT RUN ([[LOG]]).
- **Teil B (Effekte):** umgesetzt; 89 Einträge „Einbau offen“ ([[Effekt-Bestand]]).
- Balancing-Zahlen unverändert. Die Faktoren hängen am Levelindex: Der Versunkene Tempel läuft als Level 3 mit den Werten von Level 3. Keine Review-Einträge, keine persönliche Freigabe.

## Claudes Teil für die 3D-Level (Roadmap K48 und K49)
1. Grundrisse Wald und Tempel; Levelfolge im Spiel, Spieldaten je Welt, Zufallszugang; Namen und Bausatz-Bauer je Welt: erledigt (06.12.).
2. Offen: Einbau von Wald und Tempel einschließlich weltübergreifender Teile, Kronen, Bodenmischung, flachem Wasser und Verschlüssen. Übergänge nach dem Endboss, Bodenöffnung und Wasser am Abstieg, Leistungsmessung und ArtPack-Quellordner ([[Bugs & Ideen]] „Drei 3D-Level“).
- **Offen beim Nutzer:** sperrende Stämme; 2D-Wald nach der Abnahme entfernen; Reihenfolge gegenüber dem Einbau der Effekte.

## Tests (06.12.)
- Stufe 3, PASS: `docs`, `effects`, `anchors`, `static`, `regression` 627, `feature` 1171, `boss` 235, `level` 48, `world` 170. Aufnahme `w3tour` PASS; `visual-qa` ohne Befund zur Änderung (UI in der Aufnahme nicht beurteilbar). NOT RUN: `visual`, `review`, `perf`, Simulationen.
- Ein Lauf von `world` davor endete mit FAIL in einer Zeitmessung des Wald-Falls `load` (4361 µs, Grenze 4000 µs), während nebenher die Prüfer rechneten; ohne Nebenlast 2117 µs ([[Bugs & Ideen]]).
- Codex, Tempel-Lieferung: `vault_check.py` meldet die bekannte Byteabweichung bei `tex_kaustik_07.png` im versunkenen Tempel. Die dekodierten Pixel waren im Vergleich identisch.

## Offen (Information; nächste Arbeit entscheidet der Nutzer)
- **Einbau der Effekt-Lieferungen von Codex** (eigener Auftrag): 89 Einträge „Einbau offen“ ([[Bugs & Ideen]]).
- **Spieltest 06.12., Grafik:** Posen 1–3 unter `FirstGame_ArtPack/characters/hits_2026-12/samurai_schwer/`, drei Schnittfassungen unter `vfx/stil_2026-12/schnitt/samurai/`, Marker unter `ui/marker/` und Wächtertafeln für Schrein und Wald unter `enemies/waechter_2026-12/`. Format PASS, Import/Laufzeit NOT RUN. Marker kann Claude einbauen. Schnittwahl, Schritt B und die vollständigen Wächter warten auf den Nutzer ([[Bugs & Ideen]] 18, 22, 23, 26). Weitere Urteile und Zahlen aus dem Spieltest in [[DECISIONS]].
- Persönliche Abnahme: Zufallszugang, Tempel-Rohbau, Versunkener Tempel; [[Welt 3D]] „Probleme“.
- GameMaker: beim Öffnen „Neu laden“ wählen (Raum und Skript sind umbenannt). `ObjectSpawner/Step_0.gml` (Leerzeile der IDE) ist nicht committet. Die Commits seit Teil A sind lokal (nicht gepusht).
- Fremde unversionierte Ordner (`.cache/`, `FirstGame_ArtPack/audio/`, Boss-Entwürfe, `preview-tools`) unverändert lassen.
