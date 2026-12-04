---
tags: [handoff, status]
updated: 2026-12-04
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 04.12.2026** · Paket nach dem Spieltest des Nutzers am 04.12. abends.

## Stand
- **Fähigkeiten:** je 3 aktive und 3 passive Plätze (`ACTIVE_SLOTS`, `PASSIVE_SLOTS`); Haki bleibt; Reaktionen weiter nur über den Auto-Hit ([[Progression & Builds]] „Spieltest 04.12. abends“).
- **Gegner (Werte vom Nutzer gewählt):** +35 % Tempo, sofortiger Nachschub mit Heranlaufen, 30 px Abstand; seltene Gegner und Eliten ×5 Leben, seltene, Eliten und Minibosse +6 % je Heldenstufe (`horde_config`, `tough_config`, [[Gegner & Spawns]]).
- **Begleiter und Totem:** Begleiter laufen über `companion_spot` mit Abstand zu wechselnden Plätzen (Hirschgeist 80–150 px, zwei Drittel so groß, neu importiert); Totems stehen an den Füßen des Helden und bewegen sich nie.
- **Feiner und leiser:** keine kreisenden Ringe an eigenen Flächen; eigene Effekte nie vergrößert (große Flächen aus mehreren Stücken, `tech_fx_add`); eigenes Licht und Leuchten halb (`light_own`, `vfx_glow_*`); Wirbelsturm und Lichtsäule niedriger, Klingen und Frostlanze feiner; Trefferflächen unverändert.
- **UI:** Zauber-Reiter mit halber Beschreibung und Elementfenster (Kreis, Reaktionslinien, Liste, Erklärung je Element), Elementzeichen an jeder Fähigkeit; HUD: Elementzeichen im Vorrat, wachsende Auto-Hit-Leiste, Hinweis mit Wahlrängen und beiden Fusionsteilen; grüner Pfeil an besserer Ausrüstung; Option „Anzeige“: Fenster, Vollbild, Vollbild im Fenstermodus ([[UI, HUD & Menüs]]).
- Keine persönliche Freigabe. Balancing-Zahlen nur die vom Nutzer gewählten.

## Tests (04.12. abends, Stufe 3)
- **PASS:** compile, docs, anchors, static, regression (841), feature (1165, zweiter Lauf nach Anpassung der Prüfungen auf drei Plätze), boss (199; Absturz 0xC0000005 beim Beenden nach vollständigem Ergebnis, bekannt), level (48), classes (151), visual (30), world (100).
- Aufnahme `techbook`: PASS, keine Ausnahmen (danach gelöscht).
- NOT RUN: Simulationen (Stufe 4 nur auf Auftrag); „Vollbild im Fenstermodus“ nicht automatisch prüfbar.

## Offen (Information; nächste Arbeit entscheidet der Nutzer)
- Neue Gegnerwerte ohne Simulation; Hirschgeist aus Neuabtastung (Codex könnte ihn scharf in der kleinen Größe zeichnen); „Großer Hirsch“ ohne eigenes Erkennungszeichen; Einschlag Feuerball Rang 6 im Schadensbild noch hell. Liste: [[Bugs & Ideen]] (oberste Zeile).
- **Widerspruch, wartet auf Entscheidung:** Klingenwirbel (Codex: fester Klingenkreis, Fähigkeit: geschleuderte Klingen) und Front für den Flügelsturm. Bisherige Darstellung bleibt (jetzt feiner).
- Grenzen des Ringbands, 15 Bausteine zu Attacken, Strahl, Glutspur, Nachbild, ältere Codex-Lücken ([[Bugs & Ideen]], [[Roadmap & Vertical Slice]]).
- GameMaker: beim Öffnen „Neu laden“ wählen (Sprites des Hirschgeists geändert). Tonsystem-Absturz 0xC0000005 bleibt offen.
- Fremde unversionierte Grafik-, Audio- und Vorschauordner sowie `.cache/` unverändert lassen.
