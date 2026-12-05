---
tags: [handoff, status]
updated: 2026-12-05
agent: Codex
---
# Übergabe

**Zuletzt dran: Codex, 05.12.2026** · 3D-Stilprobe Paket 1 und Reaktionsgrafiken; Claudes paralleler Stand bleibt unten erhalten.

## Codex-Lieferung 05.12.
- 3D-Paket 1 bereit: `FirstGame_ArtPack/world3d/level2/README.md` (neun Teile, zwei Eevee-Bilder). **Look-Entscheidung des Nutzers vor Paket 2/3**, keine künstlerische Abnahme.
- Reaktionsquellen bereit: `FirstGame_ArtPack/vfx/stil_2026-12/reaktionen/README.md` (alle zwölf Gruppen, 15 Ordner/81 Ebenen-PNGs, Zündung in sieben Elementen; kein Haki). Bestehende Bögen unverändert.
- **PASS:** docs, Export/Format/Maß/Loopheuristik und unabhängige technische Sicht-/Werkzeugprüfung. **NOT RUN:** Import/Laufzeit, Licht-/Treffer-/Tonsynchronität; Einbau bei Claude. Fremde laufende Änderungen unverändert erhalten.

## Stand
- **3D-Welt (Nutzer 05.12.):** Die Welt von Level 2 „Versunkener Schrein“ wird echtes 3D; Figuren, Effekte und UI bleiben Pixel. Kanon: [[Leitbild]] G8, [[Visuelles Leitbild & Animation]] 4.3, [[Technische Architektur]] R5, Roadmap K47. Notiz: [[Welt 3D]].
  - Fertig: Grundriss Level 2 (`tests/tools/world3d/build_grundriss_level2.py`, Ablage `FirstGame_ArtPack/world3d/level2/grundriss/`), Kamerabild aus Blender (`preview_camera.py`), Modellwandler OBJ → Vertex-Puffer (`convert_obj.py`, an allen 9 Bauteilen von Codex erprobt).
  - **Im Spiel noch nichts 3D.** Renderer, Kamera, Billboards und Einbau stehen aus; neue Skripte erst bei geschlossenem GameMaker.
  - Codex liefert gerade (unversioniert, Codex committet selbst): `world3d/level2/stilprobe|bausatz|materialien|quellen` und Zündbilder der Reaktionen `vfx/stil_2026-12/reaktionen/`.
- **Altmodus komplett raus:** alte 18 + 18 Fähigkeiten, ihr Code, die festen 4-/12-Schritt-Abfolgen von Arkanistin und Waldläufer (alte Pfeile), Suite `classes`, Ability-Bench, Copilot-Agent. Katalog 12 + 12. Testfenster laufen unsichtbar (`FG_TEST_SHOW=1`).
- **Haki raus:** Rang 9 ist nicht stärker als Rang 8; Technikbögen zeigen auf Rang 9 die Stufe 6. Idee „Haki-Blitze als Bossattacke“ in [[Bugs & Ideen]].
- **Filter-Probe, Haki-Ring, alte Klingenwirbel-Bögen, ObjectIceball und fünf alte Icons** sind samt Ressourcen entfernt (GameMaker war geschlossen).
- Keine Balancing-Zahlen, keine Review-Einträge, keine persönliche Freigabe.

## Tests (05.12., Stufe 3)
- **PASS:** docs, Telemetrie-Anker, statische Prüfung, regression 627, feature 1159, boss 235, level 48, visual 30, world 100. Keine Simulationen (Stufe 4 nur auf Auftrag).

## Offen (Information; nächste Arbeit entscheidet der Nutzer)
- 3D-Unterbau im Spiel (Renderer, Kamera, Boden- gegen aufrechte Zeichnungen, Maus und Spawnrand im Trapez): [[Welt 3D]] „Probleme“.
- Einbau der Codex-Lieferungen (Bausatz, Zündbögen) nach Abschluss durch Codex.
- `tests/reports/` mit 113 alten Dateien (42 MB); Spiel verkleinern (Nutzer, eigener Auftrag). Weitere Punkte: [[Bugs & Ideen]] oberste Zeilen.
- GameMaker: beim Öffnen „Neu laden“ wählen. `FirstGame.yyp` enthält auch die Umsortierung der IDE (mit committet).
- Fremde unversionierte Grafik-, Audio- und Vorschauordner sowie `.cache/` unverändert lassen.
