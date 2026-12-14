---
tags: [system, darstellung]
updated: 2026-12-14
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
  - **3D-Level (seit 05.12., [[Welt 3D]]):** zwei Ebenen. `render_present` ruft zuerst `w3_present` (die 3D-Welt in voller Ausgabeauflösung) und legt dann die App-Surface mit Figuren und Effekten darüber (960×540, durchsichtiger Hintergrund, vormultipliziert `bm_one, bm_inv_src_alpha`). Die Pixelebene bleibt im Raster; die Welt ist bewusst feiner.
- **Scharfe Zeichenebene (seit 14.12., K65, `scripts/fine_layer`):** Die gemalten Optiken der Spielfiguren ([[Charaktergrafik]]) kommen nie in die 960×540-Fläche.
  - `fine_draw` (ObjectController Draw End, direkt nach `atmosphere_draw`) zeichnet Nachbilder, Morgenstern und Körper in eine Fläche in Ausgabegröße (höchstens 3840 breit, `render_out_rect`).
  - Kamera, Tiefe von Wänden und Säulen (wie `w3_layer_begin`) und Lichtkarte sind dieselben wie in der Pixelebene. Danach folgt die helle Silhouette hinter Wänden (`fine_behind`).
  - `fine_present` legt die Fläche in `render_present` und `w3_capture` vormultipliziert über die Pixelebene. Außerhalb der 3D-Welt speichert `fine_capture` beide Ebenen für Aufnahmen (`scene_harness`, `boss_harness`). Die Figur liegt damit immer vor Gegnern und Effekten der Pixelebene.
  - In der Pixelebene bleibt von ihr nur, was um sie liegt: Schatten, Ring, Hüllen, Fuchs und Lebensbalken. `global.fine_pass` lässt `w3_blendmode` die Deckung im Alpha behalten.
- Objekt `ObjectRender` (persistent): Create, Raumstart, Post-Draw. Das Hauptmenü legt es an.
- `objects/ObjectPlayer/Step_0.gml`: Kamera auf ganzen Weltpixeln.
- **Seit 26.11. abends** `scripts/render_fx` mit den Shadern `sh_fx_bright`, `sh_fx_blur` und `sh_fx_composite`. Details: [[Technische Architektur]] R4.
  - `fx_post_world()` läuft in `ObjectController` Draw End zwischen der Weltebene und der Lesbarkeitsebene.
  - Er bearbeitet nur die Weltebene: Glühen, Hitzeflimmern (`fx_heat_line`), Druckwellen (`fx_shock`), Farbversatz (`fx_aberration`), Tiefenunschärfe am oberen und unteren Rand, Farbgebung je Level (`fx_level_profile`), Farbumschlag (`fx_scene_tint`) und Vignette.
  - Schutzmaske `keep` (halbe Auflösung): Gegner und Bosse werden nicht unscharf und kaum abgedunkelt.
  - Qualität über `fx_quality_flags` (ab 110 Gegnern ohne Tiefenunschärfe und weites Glühen), Lichtblitze über `fx_flash_k`; Messwert `global.fx.metrics`.
- **HD-2D-Probe (04.–05.12.):** vom Nutzer abgelehnt und am 05.12. ausgebaut (`scripts/render_hd2d`, Shader `sh_hd_*`, Schalter in Optionen und Testraum, Aufnahme `hd2d`, Perf-Modus `FG_PERF_HD2D`; Code in der Git-Historie, Commit `4d36bfc4b`). Nachfolger ist die echte 3D-Welt ab Level 2 ([[Welt 3D]]).

- **Tempel (Probe) · K66:** Ohne Pixelraster. Die Anwendungsfläche ist 1920×1080 groß und wird weich auf das Fenster gelegt. Jede Weltzeichnung wird gefiltert. Ausführlich in [[Level & Welten]] „Tempel (Probe)“.

## Abhängigkeiten
[[Licht, Wetter & Effekte]] (Lichtfläche bleibt eigene, gefilterte Fläche) · [[UI, HUD & Menüs]] (GUI-Raum 1280×720) · [[Speichern & Einstellungen]] · [[Tests & QA]] (Aufnahmen sind 960×540)

- **Seit 27.11.:** `render_present` setzt die Bildfläche jedes Bild auf 960×540 zurück, falls GameMaker sie nach einer Fenstergrößen-Änderung im laufenden Raum ans Fenster angepasst hat (gefunden in Recorder-Aufnahmen: Welt 4:3 gestreckt in 1280×720). Die Level-Suite prüft das Raster in allen drei Leveln.

## Bekannte Probleme
- Ohne kompilierte Shader entfällt die Nachbearbeitung (Meldung `FX_POST disabled`). Auf Rechnern ohne Shader-Unterstützung sieht das Spiel dann wie vor dem Overhaul aus, nur mit verstärkbarem Licht.
- Vektorprimitive (Linien, Kreise) liegen jetzt ebenfalls im Weltraster, also gröber als vorher. Für Effekte ist das gewollt; dünne Warnlinien prüfen.
- **Große Primitive (gemessen 10.12.):** Von einem `draw_primitive_begin` … `draw_primitive_end` zeichnet der Runner nur etwa die ersten 1000 Ecken, der Rest fehlt ohne Meldung (halbe Ringe, Flächen nur als oberste Reihe, Strahl als Stummel). Viele tausend Ecken in einem Primitiv ließen ihn außerdem beim Beenden abstürzen (29.11.). Pixelstapel deshalb in Pakete von höchstens 480 Ecken teilen wie `fm_q` (`scripts/forms`) und die Elementwolke (`scripts/elements`).
- Schrift im Weltraum (Schadenszahlen, „MAGNET“) ist die Standardschrift im Weltraster und wirkt blockig. Besser: Pixel-Schrift oder Zahlen auf der GUI-Ebene.
