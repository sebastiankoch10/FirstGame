---
tags: [system, darstellung]
updated: 2026-12-18
---
# Rendering & Pixelraster

## Zweck
**Seit 15.12.2026 (K67, [[Visuelles Leitbild & Animation]] 4.5):** Die Ebene der Figuren und Effekte wird in jedem Level in eine Fläche von 1920×1080 gezeichnet (`APP_W`×`APP_H`, 2 Bildpixel je Welteinheit, `APP_K`). Die Kamera umfasst weiter 960×540 Welteinheiten. Danach wird die Fläche als Ganzes ins Fenster skaliert. Pixel-Sprites bleiben ungefiltert und knackig, gemalte Bilder werden zwischen `paint_begin` und `paint_end` gefiltert. Das 960×540-Raster ([[Technische Architektur]] R2, Variante B) und die scharfe Ebene aus K65 sind gelöscht.

## Wichtige Dateien
- `scripts/render_pipeline`:
  - `render_init`: App-Surface von Hand ausgeben, GUI 1280×720, Fenstergröße bzw. gespeicherte Anzeige (`Grafik/vollbild` 0 Fenster, 1 Vollbild, 2 Vollbild im Fenstermodus).
  - `render_display_mode`, `render_display_label`, `render_set_display_mode` (seit 04.12.): randloses Vollbild über `window_enable_borderless_fullscreen`; ein Wechsel im Vollbild verlässt es kurz und kehrt zurück. `render_set_fullscreen` bleibt als Hülle für ältere Menüs.
  - `render_room_start`: Viewport 0 und App-Surface auf `APP_W`×`APP_H` in jedem Raum.
  - `render_present` (Post-Draw): Fläche zu Fenster ganzzahlig mit Nearest (Full HD 1:1, 4K 2:1), sonst sharp-bilinear über eine Zwischenfläche (1440p), kleiner gefiltert; Letterbox.
  - `paint_begin` / `paint_end`: Filter und Mipmaps für gemalte Bilder (Optiken C, Laubpavian, Hofbosse, glatte Schrift). `px_snap`: Weltkoordinate auf ganze Bildpixel der Fläche (Kamera und Pixel-Sprites, die früher auf ganze Weltpixel gerundet wurden). `render_capture`: Aufnahme außerhalb der 3D-Welt.
  - `render_window_default`, `render_set_fullscreen` (speichert `[Grafik] vollbild` in `firstgame_settings.ini`).
  - `global.render_info`: Skalierung, Modus und Zielrechteck der letzten Ausgabe.
  - **3D-Level (seit 05.12., [[Welt 3D]]):** zwei Ebenen. `render_present` ruft zuerst `w3_present` (die 3D-Welt in voller Ausgabeauflösung) und legt dann die App-Surface mit Figuren und Effekten darüber (1920×1080, durchsichtiger Hintergrund, vormultipliziert `bm_one, bm_inv_src_alpha`).
- **Scharfe Zeichenebene (K65, 14.12.):** am 15.12. gelöscht (K67). Die gemalten Optiken zeichnet `ObjectPlayer` Draw jetzt gefiltert in dieselbe Fläche wie alles andere; damit liegt die Figur richtig zwischen Gegnern und Effekten.
- Objekt `ObjectRender` (persistent): Create, Raumstart, Post-Draw. Das Hauptmenü legt es an.
- `objects/ObjectPlayer/Step_0.gml`: Kamera auf ganzen Bildpixeln der Fläche (`px_snap`).
- **Nachbearbeitung:** Die des 2D-Levels (`fx_post_world`, Shader `sh_fx_bright`, `sh_fx_composite`, seit 26.11.) lief nur ohne 3D-Welt und ist seit 17.12. entfernt. `scripts/render_fx` hält noch `fx_surface`, `fx_pass` und `fx_blur` (Shader `sh_fx_blur`) für die 3D-Welt und die schweren Hiebe, dazu `fx_quality_flags`, `fx_flash_k` und `fx_level_profile` (genutzt wird nur noch `ambient_k`). Details: [[Technische Architektur]] R4.
  - Im 3D-Level bearbeitet `w3_present` (Shader `sh_w3_post`) die 3D-Fläche: Tiefenunschärfe, Vignette und seit 17.12. Druckwellen (`fx_shock`), Hitzeflimmern (`fx_heat_line`), Farbumschlag (`fx_scene_tint`) und Farbversatz (`fx_aberration`).
  - Dieselben vier bekommt die Pixelebene mit Figuren und Effekten: `fx_post_build` rechnet sie je Bild mit `w3_project` in Bildschirmkoordinaten (Ring auf dem Boden nach der Kameraneigung gestaucht, Hitzemaske in halber Größe), `fx_post_layer` (`ObjectController` Draw End, vor der Lesbarkeitsebene) kopiert die Ebene und schreibt sie durch `sh_fx_layer` zurück, nur in Bildern mit aktivem Effekt; `fx_post_set` gibt beiden Shadern dieselben Werte. Verschoben wird um ganze Bildpunkte der Pixelebene. Warnungen und Gefahren bleiben unverzerrt. `fx_step` leert die Hitzeliste in jedem Schritt.
  - Qualität über `fx_quality_flags` (ab 110 Gegnern ohne Tiefenunschärfe und weites Glühen), Lichtblitze über `fx_flash_k`.
- **HD-2D-Probe (04.–05.12.):** vom Nutzer abgelehnt und am 05.12. ausgebaut (`scripts/render_hd2d`, Shader `sh_hd_*`, Schalter in Optionen und Testraum, Aufnahme `hd2d`, Perf-Modus `FG_PERF_HD2D`; Code in der Git-Historie, Commit `4d36bfc4b`). Nachfolger ist die echte 3D-Welt ab Level 2 ([[Welt 3D]]).

- **Tempel (Probe) · K66 (14.12.2026):** Versuch ohne Pixelraster, jede Weltzeichnung gefiltert. Seine Fläche von 1920×1080 gilt seit K67 überall; die Probe selbst ist am 15.12. abgebaut ([[Level & Welten]] „Aufgeräumt“).

## Abhängigkeiten
[[Licht, Wetter & Effekte]] (Lichtfläche bleibt eigene, gefilterte Fläche) · [[UI, HUD & Menüs]] (GUI-Raum 1280×720) · [[Speichern & Einstellungen]] · [[Tests & QA]] (Aufnahmen sind 1920×1080)

- **Seit 27.11.:** `render_present` setzt die Bildfläche jedes Bild auf 960×540 zurück, falls GameMaker sie nach einer Fenstergrößen-Änderung im laufenden Raum ans Fenster angepasst hat (gefunden in Recorder-Aufnahmen: Welt 4:3 gestreckt in 1280×720). Die Level-Suite prüft das Raster in allen drei Leveln.

## Bekannte Probleme
- **Mipmaps nie je Zeichnung umschalten (gemessen 15.12., K67):** Ein zusätzliches `gpu_set_tex_mip_enable(mip_off)` für die Paviane innerhalb von `paint_begin` ließ den Runner die Texturseite der Gruppe `Probe_Tempel` bei jeder Zeichnung neu entpacken und verwerfen (rund 1500 Mal, Bilder von 3 bis 11 s). Mipmaps schaltet nur `paint_begin`/`paint_end` (und für die Oberfläche `uk_begin`/`uk_end`). Derselbe Fehler am 18.12. (K75): `uk_fill` schaltete für die Füllung der Erfahrungs- und Bossleiste die Mipmaps aus und wieder ein und entpackte so zweimal je Bild die Seite der Gruppe `UI`, ab dem ersten Erfahrungspunkt rund 630 ms je Bild (Horde: 2405 `Texture flushed`, danach 33 und 32 ms). Die Füllstreifen `spr_uk_fill` liegen seitdem in `Default` ohne Mipmaps. Nach Änderungen an Filter oder Texturen im Leistungslog die Zeilen `Texture flushed` zählen (normal rund 30).
- **Viele kleine Bilder als Stapel (gemessen 15.12., K67):** Die Lichtpunkte der Elementwolken einzeln mit `draw_sprite_ext` zu zeichnen (bis 1500 je Bild) hob `horde` im Wald von p95 27,9 auf 36,7 ms. Als texturierte Dreiecksstapel (`paint_point_add`) sind es p95 28,2 ms (PASS).
- Ohne kompilierte Shader entfällt die Nachbearbeitung (Meldung `FX_POST disabled`). Auf Rechnern ohne Shader-Unterstützung sieht das Spiel dann wie vor dem Overhaul aus, nur mit verstärkbarem Licht.
- Vektorprimitive (Linien, Kreise) sind seit K67 doppelt so fein wie die Pixel der Sprites; dünne Linien wirken dadurch zarter. Im Spiel prüfen.
- **Große Primitive (gemessen 10.12.):** Von einem `draw_primitive_begin` … `draw_primitive_end` zeichnet der Runner nur etwa die ersten 1000 Ecken, der Rest fehlt ohne Meldung (halbe Ringe, Flächen nur als oberste Reihe, Strahl als Stummel). Viele tausend Ecken in einem Primitiv ließen ihn außerdem beim Beenden abstürzen (29.11.). Pixelstapel deshalb in Pakete von höchstens 480 Ecken teilen wie `fm_q` (`scripts/forms`) und die Elementwolke (`scripts/elements`).
- Schrift im Weltraum (Schadenszahlen, „MAGNET“) nutzt seit K67 die glatte Schrift `spr_probe_font` (`world_text`).
