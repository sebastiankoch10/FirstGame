---
tags: [handoff, status]
updated: 2026-12-04
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 04.12.2026** · K46 Technikbuch, zweite Codex-Lieferung im Spiel.

## Stand
- Zweite Lieferung von Codex (`d64239e22`, `FirstGame_ArtPack/vfx/stil_2026-12/`) importiert: 11 Bögen und die Figur Eisgeist, 38 neue Sprites in `FirstGame.yyp` (`tests/tools/vfx/import_techniques.py`, zusammen 116).
- Im Spiel: **Ringband** (Feuerringe des Drachen, Feuer-Eis-Ring der Zwillinge, Giftring der Sumpfbrut), **Nova-Ring** (Novas der Zwillinge, Erdung, Notwehr), **Bodenwelle** (Frostnova, Gletscher, Riss von Bebenschritt), **Front** (Sumpfwelle), **kleine Schlagbögen** (Skelette, Hirschgeist), **Körperaura** (Eliten), **Eisgeist** (Seelenfrost). Einzelheiten in [[Licht, Wetter & Effekte]], Bilder in [[Techniken & Farben]].
- Neue Hilfen in `scripts/technique_fx`: `tech_band_ring`, `tech_crest_ring|line|burst`, `tech_front_draw`; Graue Figuren über die Rampe (`tech_form_draw(..., _el)`); `tech_fx_add` mit Verzögerung.
- Szenen `techbook` und `techfoe` zeigen die neuen Einträge (`tests/scene_harness.gml`).
- Keine persönliche Freigabe, keine Zahlen am Balancing.

## Tests (04.12., Stufe 3, alle Suiten)
- **PASS:** docs, anchors, static, regression (841), feature (1165), boss (199), level (48), classes (151), visual (30), world (100; Absturz 0xC0000005 beim Beenden nach vollständigem Ergebnis, bekannter sporadischer Fehler). GESAMT PASS.
- Aufnahmen `techbook`, `techfoe` (Zwillinge, Behemoth), `techboss`: PASS, keine Ausnahmen.

## Offen (Information; nächste Arbeit entscheidet der Nutzer)
- **Zurückgestellt auf Wunsch des Nutzers (04.12. abends):** Begleiter mit Abstand und eigenem Herumlaufen, Totem fest an der Stelle des Helden, Feuerball ohne kreisende Pixel und mit kleinerem Leuchten, Tornado-Fuß in der Farbe des Trichters. Befunde in [[Bugs & Ideen]] (oberste Zeile).
- **Widerspruch, wartet auf Entscheidung:** Klingenwirbel (Codex: fester Klingenkreis, Fähigkeit: drei geschleuderte Klingen; Vorschlag: eine Klinge in acht Drehphasen) und Front für den Flügelsturm (Einzelgeschosse statt Front). Bisherige Darstellung bleibt.
- **Grenzen des Ringbands:** Seitenansicht, an den Seiten Lücke, kleine Stufen an den Bögen; Idee für Codex: gebogene Bandstücke je Radiusklasse. Körperaura neben dem goldenen Elite-Umriss schwer zu trennen.
- Weiter offen: 15 Bausteine zu Attacken zusammensetzen, Strahl, Glutspur, Nachbild, ältere Codex-Bogenlücken, schwache Effekte laut Technikbuch ([[Bugs & Ideen]], [[Roadmap & Vertical Slice]]).
- GameMaker: Beim Öffnen „Neu laden“ wählen (Projektdatei mit 38 neuen Sprites). Bekannter Tonsystem-Absturz 0xC0000005 bleibt offen.
- Fremde unversionierte Grafik-, Audio- und Vorschauordner sowie `.cache/` unverändert lassen.
