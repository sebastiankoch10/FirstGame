---
tags: [handoff, status]
updated: 2026-12-06
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 06.12.2026** · Nachtrag zur Levelfolge: Das echte Spiel ruft beim Start `randomize()` auf; ein Fehler im Testcode der Welt-Suite ist behoben. Am selben Tag davor: Levelfolge im Spiel umgestellt (Wald 1, Tempel 2 als Rohbau, Versunkener Tempel 3), der Zugang zum Bossplatz wechselt in den 3D-Leveln je Lauf. Davor Codex: Wald-Bausatz und Ausgestaltung abgelegt (bei diesem Commit noch nicht von Codex committet).

## Stand
- **Entscheidungen des Nutzers (06.12., [[Leitbild]] „Kampagne und Laufkurve“, [[Kampf & Begegnungen]] 10, [[DECISIONS]]):** Akt 1 ist ein Weg aus drei 3D-Leveln: Wald → Tempel → Versunkener Tempel. Ab Minute 25 führt jedes Level zum Übergang ins nächste, und der Zugang zum Bossplatz ist je Lauf ein anderer. Der Wald wird nicht 1:1 nachgebaut („kreative Freiheit“).
- **Im Spiel (06.12.):**
  - Level 2 ist der **Tempel**: bis zur Lieferung seines Bausatzes ein Rohbau aus dem Grundriss (graue Körper, trocken). Level 3 ist der **Versunkene Tempel** (bisher Level 2 „Versunkener Schrein“). Beide laufen im Raum `RoomShrine`; die Welt wählt `w3_key` ([[Level & Welten]], [[Welt 3D]]).
  - Ab Minute 25 bleibt ein Tor des Bossplatzes offen (erst die Seite, dann das Tor gewürfelt). Die anderen stehen zu, sobald sie außerhalb des Bildes liegen. Meldung, Pfeil, Entfernung und Karte führen um den Bossplatz zum offenen Tor.
  - Der Wald ist weiter 2D und nimmt das nächstgelegene Tor.
  - Zufall: Das echte Projekt ruft beim Programmstart `randomize()` auf (Nutzer 06.12., [[DECISIONS]]); vorher begann jede Sitzung mit derselben Zufallsfolge. Testkopien und Simulationen behalten die feste Folge.
- **Grundrisse:** `FirstGame_ArtPack/world3d/level1/grundriss/` und `tempel/grundriss/` (`tests/tools/world3d/build_grundriss.py`, Prüfung PASS). Spieldaten je Welt: `tests/tools/world3d/write_world_data.py`.
- **Lieferungen von Codex:**
  - Wald: Stilprobe, Bausatz mit 86 Teilen, Ausgestaltung mit `platzierung.json` und drei Gelände-Karten unter `FirstGame_ArtPack/world3d/level1/` (Angaben von Codex: Export und Format PASS, Import/Laufzeit NOT RUN). Einbau nicht begonnen. `boss_schaustueck` erwartet das Außentor aus dem Tempel-Bausatz.
  - Tempel-Stilprobe unter `FirstGame_ArtPack/world3d/tempel/README.md`; der Look des Haupthofs wartet auf das Urteil des Nutzers.
  - Restposten geliefert (Uralter Golem, Nordblitze, Partikelsymbol, fünf Fundorte, schräge Bodenplatte), Einbau/Laufzeit NOT RUN ([[LOG]]).
- **Teil B (Effekte):** umgesetzt; 89 Einträge „Einbau offen“ ([[Effekt-Bestand]]).
- Balancing-Zahlen unverändert. Die Faktoren hängen am Levelindex: Der Versunkene Tempel läuft als Level 3 mit den Werten von Level 3. Keine Review-Einträge, keine persönliche Freigabe.

## Claudes Teil für die 3D-Level (Roadmap K48 und K49)
1. Grundrisse Wald und Tempel: erledigt.
2. Levelfolge im Spiel, Spieldaten je Welt, Zufallszugang: erledigt (06.12.).
3. Offen: Ressourcen und Werkzeuge nach Welt benennen und Bausatz-Bauer je Welt (dafür muss GameMaker geschlossen sein); Einbau des Wald-Bausatzes (Kronen ausblenden, Bodenmischung und flaches Wasser nach Karte, neue Lichtarten, Verschlussteile); Übergänge nach dem Endboss; Leistungsmessung ([[Bugs & Ideen]] „Drei 3D-Level“).
- **Offen beim Nutzer:** sperrende Stämme; 2D-Wald nach der Abnahme entfernen; Reihenfolge gegenüber dem Einbau der Effekte.

## Tests (06.12.)
- Stufe 3, PASS: `docs`, `effects`, `anchors`, `static`, `regression` 627, `feature` 1171, `boss` 235, `level` 48, `world` 170. Laufzeitprobe für `randomize()` in einer Testkopie PASS. NOT RUN: `visual`, `review`, `perf`, Simulationen, Aufnahmen.
- Die Welt-Suite endete im ersten Lauf mit FAIL (Fall `shrine`): Der Läufer des Tests stand vor einem Fundort-Teil, dessen Lage aus der Uhr kam. Im Testcode behoben (fester Seed, Läufer weicht aus), zweiter Lauf PASS ([[Tests & QA]]).

## Offen (Information; nächste Arbeit entscheidet der Nutzer)
- **Einbau der Effekt-Lieferungen von Codex** (eigener Auftrag): 89 Einträge „Einbau offen“ ([[Bugs & Ideen]]).
- Die 13 Wünsche aus dem Spieltest ([[Bugs & Ideen]], erster Abschnitt); Bossleben ×10 braucht einen ausdrücklichen Auftrag.
- Persönliche Abnahme: Zufallszugang, Tempel-Rohbau, Versunkener Tempel; [[Welt 3D]] „Probleme“.
- GameMaker: beim Öffnen „Neu laden“ wählen. `ObjectSpawner/Step_0.gml` (Leerzeile der IDE) ist nicht committet. Die Commits seit Teil A sind lokal (nicht gepusht).
- Fremde unversionierte Ordner (`.cache/`, `FirstGame_ArtPack/audio/`, Boss-Entwürfe, `preview-tools`) unverändert lassen.
