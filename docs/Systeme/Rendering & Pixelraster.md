---
tags: [system, darstellung]
updated: 2026-12-05
---
# Rendering & Pixelraster

## Zweck
Jedes Grafikpixel erscheint gleich groß: Die Welt wird in eine 960×540-Fläche gezeichnet und danach als Ganzes ins Fenster skaliert. Entscheidung: [[Technische Architektur]] R2, Variante B.

## Wichtige Dateien
- `scripts/render_pipeline`:
  - `render_init`: App-Surface von Hand ausgeben, GUI 1280×720, Fenstergröße bzw. gespeicherte Anzeige (`Grafik/vollbild` 0 Fenster, 1 Vollbild, 2 Vollbild im Fenstermodus).
  - `render_display_mode`, `render_display_label`, `render_set_display_mode` (seit 04.12.): randloses Vollbild über `window_enable_borderless_fullscreen`; ein Wechsel im Vollbild verlässt es kurz und kehrt zurück. `render_set_fullscreen` bleibt als Hülle für ältere Menüs.
  - `render_room_start`: Viewport 0 und App-Surface auf `VIEW_W`×`VIEW_H` in jedem Raum.
  - `render_present` (Post-Draw): ganzzahlig mit Nearest, sonst sharp-bilinear über eine Zwischenfläche; Letterbox.
  - `render_window_default`, `render_set_fullscreen` (speichert `[Grafik] vollbild` in `firstgame_settings.ini`).
  - `global.render_info`: Skalierung, Modus und Zielrechteck der letzten Ausgabe.
- Objekt `ObjectRender` (persistent): Create, Raumstart, Post-Draw. Das Hauptmenü legt es an.
- `objects/ObjectPlayer/Step_0.gml`: Kamera auf ganzen Weltpixeln.
- **Seit 26.11. abends** `scripts/render_fx` mit den Shadern `sh_fx_bright`, `sh_fx_blur` und `sh_fx_composite`. Details: [[Technische Architektur]] R4.
  - `fx_post_world()` läuft in `ObjectController` Draw End zwischen der Weltebene und der Lesbarkeitsebene.
  - Er bearbeitet nur die Weltebene: Glühen, Hitzeflimmern (`fx_heat_line`), Druckwellen (`fx_shock`), Farbversatz (`fx_aberration`), Tiefenunschärfe am oberen und unteren Rand, Farbgebung je Level (`fx_level_profile`), Farbumschlag (`fx_scene_tint`) und Vignette.
  - Schutzmaske `keep` (halbe Auflösung): Gegner und Bosse werden nicht unscharf und kaum abgedunkelt.
  - Qualität über `fx_quality_flags` (ab 110 Gegnern ohne Tiefenunschärfe und weites Glühen), Lichtblitze über `fx_flash_k`; Messwert `global.fx.metrics`.
- **HD-2D-Probe (seit 04.12., nur Versuch; am 05.12. vom Nutzer abgelehnt, Ausbau offen; [[Roadmap & Vertical Slice]] Zeile 14):** `scripts/render_hd2d` (Präfix `hd2d_`, Zustand `global.hd2d_state`) mit den Shadern `sh_hd_ramp`, `sh_hd_dof`, `sh_hd_fog`, `sh_hd_read`. Standard „Pixel“; nichts wird gespeichert.
  - Schalter: Optionen „Darstellung: Pixel / HD-2D-Probe“ (`mv3_option_rows`, Zeile 8) und Testmenü des Testraums (Taste P, Knopf `hd2d`); `hd2d_set` lehnt ab, wenn Shader fehlen.
  - Weltpass wie heute in 960×540, aber `fx_post_world` ohne Glühen, Tiefenunschärfe, Farbgebung, Farbumschlag und Vignette (Hitzeflimmern, Druckwellen und Farbversatz bleiben). Die Lesbarkeitsebene geht in eine eigene Fläche (`hd2d_read_begin` / `hd2d_read_end` in `ObjectController` Draw End).
  - Vier eigene Effekte in voller Ausgabeauflösung: Einschlag (Feuerball und jeder eigene Einschlag), Kette (Kettenblitz), Eiszacken der Frostnova (`welle_eis`) und Klingenwirbel (Codex-Bogen `spr_tech_klingenwirbel_f/k/n`, `hd2d_whirl_draw`, nur solange die Klingen kreisen). `tech_fx_draw` überspringt sie, `tech_crest_ring`, `chain_visual_draw` und `ab3_whirl_draw` reihen sich über `hd2d_defer` ein; im Pass gefiltert (`sh_hd_ramp`: Farbe durch Deckung geteilt, Kontur geglättet), ohne Rundung (`hd2d_px`), Linien × 0,6 (`hd2d_line_k`).
  - `render_present` → `hd2d_present` → `hd2d_compose` (Welt skaliert wie heute: ganzzahlig Nearest, sonst sharp-bilinear) → `hd2d_layers`: Effekte, Glühen aus dem fertigen Bild (1/4, 1/8), weiches Licht aus der Lichtfläche, Nebel (`sh_hd_fog`, Weltkoordinaten, zum Bildrand dichter), Farbgebung des Levels (`hd2d_grade`, `sh_fx_composite` ohne Glühen und Verzerrung), Tiefenunschärfe oben und unten (`sh_hd_dof`, Schutzmaske `keep`), zuletzt die Lesbarkeitsebene (`sh_hd_read`). Es gelten dieselben Qualitätsregeln (`fx_quality_flags`).
  - Weicher Schatten: `fx_soft_shadow` gefiltert und ohne Rundung, aber weiter im Weltbild (960×540).
  - Messung und Bilder: Perf-Suite mit `FG_PERF_HD2D=1`, Aufnahme `record_scene.py hd2d [--boss behemoth]` ([[Tests & QA]]). Kennzahl `global.hd2d_state.ms` (CPU-Zeit der Zusammensetzung).

## Abhängigkeiten
[[Licht, Wetter & Effekte]] (Lichtfläche bleibt eigene, gefilterte Fläche) · [[UI, HUD & Menüs]] (GUI-Raum 1280×720) · [[Speichern & Einstellungen]] · [[Tests & QA]] (Aufnahmen sind 960×540)

- **Seit 27.11.:** `render_present` setzt die Bildfläche jedes Bild auf 960×540 zurück, falls GameMaker sie nach einer Fenstergrößen-Änderung im laufenden Raum ans Fenster angepasst hat (gefunden in Recorder-Aufnahmen: Welt 4:3 gestreckt in 1280×720). Die Level-Suite prüft das Raster in allen drei Leveln.

## Bekannte Probleme
- Ohne kompilierte Shader entfällt die Nachbearbeitung (Meldung `FX_POST disabled`). Auf Rechnern ohne Shader-Unterstützung sieht das Spiel dann wie vor dem Overhaul aus, nur mit verstärkbarem Licht.
- Vektorprimitive (Linien, Kreise) liegen jetzt ebenfalls im Weltraster, also gröber als vorher. Für Effekte ist das gewollt; dünne Warnlinien prüfen.
- Schrift im Weltraum (Schadenszahlen, „MAGNET“) ist die Standardschrift im Weltraster und wirkt blockig. Besser: Pixel-Schrift oder Zahlen auf der GUI-Ebene.
- **Grenzen der HD-2D-Probe (04.12.):**
  - Die Codex-Bögen haben keine feineren Details als im Spiel (ein Kunstpixel = 2×2 Dateipixel); die Probe glättet nur Konturen und setzt Effekte zwischen die Pixel.
  - Die Lesbarkeitsebene liegt vorgemischt auf dem Bild; die Deckung durchscheinender Teile ist für eine Lage genau, bei Überlagerungen nur angenähert (Mischmodi im Ebenencode setzen den Alphakanal jedes Mal zurück).
  - Effekte in voller Auflösung liegen über allen Figuren (keine Tiefe zwischen Effekt und Figur); der Klingenwirbel zeigt zwei bzw. vier Klingen (Bogen) statt drei (Fähigkeit), geschleuderte Klingen bleiben im Weltraster.
  - Die ferne Lage der Bögen bekommt kein Weltlicht (nur 75 % Deckung). Schatten, Figuren und Welt bleiben im Raster.
