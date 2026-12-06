---
tags: [handoff, status]
updated: 2026-12-06
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 06.12.2026** · Die 3D-Welt heißt im Projekt jetzt nach der Welt statt nach der Levelnummer (Raum `RoomWorld3D`, Skript `w3_worlds`, `datafiles/world3d/schrein/`), der Bausatz-Bauer arbeitet je Welt. Am selben Tag davor: `randomize()` beim Spielstart; Levelfolge im Spiel (Wald 1, Tempel 2 als Rohbau, Versunkener Tempel 3), der Zugang zum Bossplatz wechselt in den 3D-Leveln je Lauf. Codex: Wald-Bausatz und Ausgestaltung liegen unfertig und nicht committet im Arbeitsordner.

## Stand
- **Entscheidungen des Nutzers (06.12., [[Leitbild]] „Kampagne und Laufkurve“, [[Kampf & Begegnungen]] 10, [[DECISIONS]]):** Akt 1 ist ein Weg aus drei 3D-Leveln: Wald → Tempel → Versunkener Tempel. Ab Minute 25 führt jedes Level zum Übergang ins nächste, und der Zugang zum Bossplatz ist je Lauf ein anderer. Der Wald wird nicht 1:1 nachgebaut („kreative Freiheit“).
- **Im Spiel (06.12.):**
  - Level 2 ist der **Tempel**: bis zur Lieferung seines Bausatzes ein Rohbau aus dem Grundriss (graue Körper, trocken). Level 3 ist der **Versunkene Tempel**. Beide laufen im Raum `RoomWorld3D`; die Welt wählt `w3_key` ([[Level & Welten]], [[Welt 3D]]).
  - Ab Minute 25 bleibt ein Tor des Bossplatzes offen (erst die Seite, dann das Tor gewürfelt). Die anderen stehen zu, sobald sie außerhalb des Bildes liegen. Meldung, Pfeil, Entfernung und Karte führen um den Bossplatz zum offenen Tor. Der Wald ist weiter 2D und nimmt das nächstgelegene Tor.
  - Zufall: Das echte Projekt ruft beim Programmstart `randomize()` auf (Nutzer 06.12., [[DECISIONS]]). Testkopien und Simulationen behalten die feste Folge.
- **Namen und Werkzeuge der 3D-Welt (06.12., [[DECISIONS]], [[Welt 3D]]):** Raum `RoomWorld3D` (bisher `RoomShrine`), Skript `w3_worlds` (bisher `w3_level2`), Included Files unter `datafiles/world3d/<Schlüssel>/` (im Spiel bisher nur `schrein/`, vorher `level2/`). Bausatz: `tests/tools/world3d/build_kit.py --world KEY` (`--check` prüft, `--dry` wandelt eine Lieferung nur zur Probe um); Spieldaten: `write_world_data.py`; Grundrisse: `build_grundriss.py`. Die Suite `docs` meldet FAIL, wenn eine dieser erzeugten Dateien nicht zu ihrer Quelle passt. Die Quellordner `FirstGame_ArtPack/world3d/level1/` (Wald) und `level2/` (Versunkener Tempel) heißen noch wie früher, solange Codex darin arbeitet.
- **Bausatz des Versunkenen Tempels neu gebaut:** Nur die schiefe Bodenplatte ändert sich (von Codex korrigierte Normalen zweier flächenloser Dreiecke, ohne sichtbare Wirkung). Die Zeile „Restposten … Einbau offen“ in [[Bugs & Ideen]] ist eine nicht committete Zeile von Codex und nennt diese Normalen noch als offen.
- **Lieferungen von Codex:**
  - Wald: Stilprobe, Bausatz, Ausgestaltung mit `platzierung.json` und Gelände-Karten unter `FirstGame_ArtPack/world3d/level1/` (unfertig, Einbau nicht begonnen). Probelauf des Bauers auf diesem Stand (`--world wald --dry`): 52 Teile wandeln vollständig um, 878 Plätze; dem Bauer fehlen noch Regeln für die Rollen `stamm`, `krone`, `insel`, `ueberhang`, den Marker `licht_pflanze` und vier Abschnitte des Plans ([[Bugs & Ideen]] „Drei 3D-Level“ (2)). `boss_schaustueck` erwartet das Außentor aus dem Tempel-Bausatz.
  - Tempel-Stilprobe unter `FirstGame_ArtPack/world3d/tempel/README.md`; der Look des Haupthofs wartet auf das Urteil des Nutzers.
  - Restposten geliefert (Uralter Golem, Nordblitze, Partikelsymbol, fünf Fundorte), Einbau/Laufzeit NOT RUN ([[LOG]]).
- **Teil B (Effekte):** umgesetzt; 89 Einträge „Einbau offen“ ([[Effekt-Bestand]]).
- Balancing-Zahlen unverändert. Die Faktoren hängen am Levelindex: Der Versunkene Tempel läuft als Level 3 mit den Werten von Level 3. Keine Review-Einträge, keine persönliche Freigabe.

## Claudes Teil für die 3D-Level (Roadmap K48 und K49)
1. Grundrisse Wald und Tempel; Levelfolge im Spiel, Spieldaten je Welt, Zufallszugang; Namen und Bausatz-Bauer je Welt: erledigt (06.12.).
2. Offen: Einbau des Wald-Bausatzes (Rollen und Abschnitte oben, Kronen ausblenden, Bodenmischung und flaches Wasser nach Karte, neue Lichtarten, Verschlussteile); Übergänge nach dem Endboss; Leistungsmessung; Quellordner im ArtPack umbenennen ([[Bugs & Ideen]] „Drei 3D-Level“).
- **Offen beim Nutzer:** sperrende Stämme; 2D-Wald nach der Abnahme entfernen; Reihenfolge gegenüber dem Einbau der Effekte.

## Tests (06.12.)
- Stufe 3, PASS: `docs`, `effects`, `anchors`, `static`, `regression` 627, `feature` 1171, `boss` 235, `level` 48, `world` 170. Aufnahme `w3tour` PASS; `visual-qa` ohne Befund zur Änderung (UI in der Aufnahme nicht beurteilbar). NOT RUN: `visual`, `review`, `perf`, Simulationen.
- Ein Lauf von `world` davor endete mit FAIL in einer Zeitmessung des Wald-Falls `load` (4361 µs, Grenze 4000 µs), während nebenher die Prüfer rechneten; ohne Nebenlast 2117 µs ([[Bugs & Ideen]]).

## Offen (Information; nächste Arbeit entscheidet der Nutzer)
- **Einbau der Effekt-Lieferungen von Codex** (eigener Auftrag): 89 Einträge „Einbau offen“ ([[Bugs & Ideen]]).
- Die 13 Wünsche aus dem Spieltest ([[Bugs & Ideen]], erster Abschnitt); Bossleben ×10 braucht einen ausdrücklichen Auftrag.
- Persönliche Abnahme: Zufallszugang, Tempel-Rohbau, Versunkener Tempel; [[Welt 3D]] „Probleme“.
- GameMaker: beim Öffnen „Neu laden“ wählen (Raum und Skript sind umbenannt). `ObjectSpawner/Step_0.gml` (Leerzeile der IDE) ist nicht committet. Die Commits seit Teil A sind lokal (nicht gepusht).
- Fremde unversionierte Ordner (`.cache/`, `FirstGame_ArtPack/audio/`, Boss-Entwürfe, `preview-tools`) und die Wald-Lieferung von Codex unverändert lassen.
