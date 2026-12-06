---
tags: [handoff, status]
updated: 2026-12-06
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 06.12.2026** · Grundrisse für Wald und Tempel liegen; der Zugang zum Bossplatz wechselt je Lauf (Kanon und Aufträge an Codex ergänzt). Davor Codex: Wald- und Tempel-Stilproben mit Schauplatzlisten; die Richtung der Mondpilzruine ist vom Nutzer bestätigt.

## Stand
- **Entscheidung des Nutzers (06.12., [[Leitbild]] „Kampagne und Laufkurve“, [[DECISIONS]]):** Akt 1 ist ein Weg aus drei 3D-Leveln: Wald → Tempel (neu) → Versunkener Tempel (bisher Level 2, „Versunkener Schrein“). Ab Minute 25 führt jedes Level zum Übergang ins nächste. Der Wald wird nicht 1:1 nachgebaut („kreative Freiheit“), er hat keinen Tempelhof mehr.
- **Entscheidung des Nutzers (06.12., [[Kampf & Begegnungen]] 10):** Der Zugang zum Bossplatz wechselt je Lauf, in jedem Level ab Minute 25. Jeder Bossplatz hat fünf Zugänge; einer bleibt offen. Levelfolge im Spiel: Wald 1, Tempel 2, Versunkener Tempel 3.
- **Grundrisse:** `FirstGame_ArtPack/world3d/level1/grundriss/` und `tempel/grundriss/` (Werkzeug `tests/tools/world3d/build_grundriss.py`, Prüfung PASS), gebaut nach den Schauplatzlisten von Codex.
- **Im Spiel ist dazu nichts geändert:** Der Wald ist 2D, der Versunkene Tempel ist weiter Level 2.
- **Aufträge an Codex (offen):**
  - Wald-Stilprobe unter `FirstGame_ArtPack/world3d/level1/README.md`. Eevee/Export PASS (18 Teile), Import/Laufzeit NOT RUN. Nutzer zur Lookrichtung: „Ja, in diesem Look weiterbauen“.
  - Tempel-Stilprobe unter `FirstGame_ArtPack/world3d/tempel/README.md`. Eevee/Export PASS (8 neue Teile), Import/Laufzeit NOT RUN. Der Look des Haupthofs wartet auf das Urteil des Nutzers.
  - **Restposten geliefert:** Uralter Golem, sieben Nordblitze, Elementarpartikelsymbol, fünf Schrein-Fundorte und die korrigierte schräge Bodenplatte. Quellen und Commit-IDs im [[LOG]]. Einbau/Laufzeit NOT RUN.
- Nach jeder Stilprobe hält Codex an; **der Nutzer entscheidet über den Look**.
- **Teil B (Effekte):** umgesetzt; Suite `effects` mit Ausnahmeliste (84 „bleibt“, 0 „wartet auf Codex“, 89 „Einbau offen“), [[Effekt-Bestand]].
- Balancing-Zahlen unverändert. Keine Review-Einträge, keine persönliche Freigabe.

## Claudes Teil für die 3D-Level (Roadmap K48 und K49)
1. Grundrisse Wald und Tempel: erledigt (06.12.).
2. 3D-Werkzeuge und Laufzeit von „Level 2“ auf „je Welt“ umstellen (Ordner, `w3_level2`, `build_level2_kit.py`), Teile über Welten hinweg verwenden.
3. Neue Technik: Kronen ausblenden, Laub mit hartem Alpha, Bodenmischung nach Karte, flaches Wasser nach Karte, neue Lichtarten.
4. Levelfolge im Spiel umstellen, Übergänge nach dem Endboss, Weltverlauf, Wetter, Fundorte, Karte; Tests, Aufnahmen, Leistungsmessung.
- **Noch offen beim Nutzer:** sperrende Stämme (heute sperren Bäume nicht); 2D-Wald nach der Abnahme entfernen; Reihenfolge gegenüber dem Einbau der Effekte.

## Tests (06.12.)
- Teil B, Stufe 3: PASS `docs`, `effects`, `anchors`, `static`, `regression` 627, `feature` 1171, `boss` 235, `level` 48, `visual` 30, `world` 142. NOT RUN: `review`, `perf`, Simulationen.
- Aufträge und Doku: `docs` PASS; kein Build nötig.

## Offen (Information; nächste Arbeit entscheidet der Nutzer)
- **Einbau der Effekt-Lieferungen von Codex** (eigener Auftrag): 89 Einträge „Einbau offen“ ([[Bugs & Ideen]]).
- **Abweichung in Teil B ([[DECISIONS]] 06.12., Punkt 12):** Wirbelsäule des Sonnenurteils, Streifen des Sternenfalls und `spr_v2_fx_0..5` bleiben bis zum Einbau der Bögen.
- Die 13 Wünsche aus dem Spieltest ([[Bugs & Ideen]], erster Abschnitt); Bossleben ×10 braucht einen ausdrücklichen Auftrag.
- Persönliche Abnahme des Versunkenen Tempels; [[Welt 3D]] „Probleme“; `tests/reports/` mit alten Dateien.
- GameMaker: beim Öffnen „Neu laden“ wählen. `ObjectSpawner/Step_0.gml` (Leerzeile der IDE) ist nicht committet. Die Commits seit Teil A sind lokal (nicht gepusht).
- Fremde unversionierte Ordner (`.cache/`, `FirstGame_ArtPack/audio/`, Boss-Entwürfe, `preview-tools`) unverändert lassen.
