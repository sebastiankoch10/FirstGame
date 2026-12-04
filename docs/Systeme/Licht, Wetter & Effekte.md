---
tags: [system, effekte]
updated: 2026-12-04
---
# Licht, Wetter & Effekte

## Zweck
Verstärkbares Weltlicht, Wetter, Atmosphäre je Level, Kampf-Feedback, Zauber- und Angriffspartikel. Seit 26.11. abends Grafik-Overhaul auf HD-2D-Maßstab ([[Visuelles Leitbild & Animation]] 7).

## Wichtige Dateien
- **K46-Grafikquellen (Codex, 04.12.):** `tests/tools/vfx/prepare_technique_book.py` bereitet Imagegen-Vorlagen offline als Graustufen-PNGs mit Ebenen, Varianten, Kontaktbögen und WebP auf; Quelle über `TECHNIQUE_BOOK_2026_12` in `tests/tools/assets/art_paths.py`. `--build --preview` erzeugt, `--check` prüft 512er-Zellen, 2-px-Raster, Alpha, Kachelränder und eine Loop-Heuristik. Kein GameMaker-Import; Verzeichnis und Grenzen: `FirstGame_ArtPack/vfx/stil_2026-12/README.md`, Referenzen in [[Techniken & Farben]]. Farbige Figuren: [[Charaktergrafik]].
- `scripts/atmosphere`:
  - Lichtoberfläche in halber Auflösung, `light_pulse`, `atmosphere_source` (Budget 72 Quellen)
  - Seit 26.11. abends **verstärkbar**: Die Lichtkarte wirkt doppelt (`2 · Licht · Welt`), jede Quelle schreibt halbe Stärke (`LIGHT_SCALE`). Die Umgebung kommt aus `fx_level_profile().ambient_k`. Licht kann jetzt bis aufs Doppelte aufhellen.
  - Boss-Navigation und Notfall-Teleport
- **Grafik-Overhaul (26.11. abends):**
  - `scripts/fx_particles`: gemeinsames Pixel-Partikelsystem (`fxp_add`, `fxp_step`, `fxp_draw(FXP_LIT|FXP_EMIT)`). Pool 420 / 1.000 / 1.800, Farbverläufe `fxp_ramp`, Formen Pixel, Speed-Line, Splitter, Glut, Rauch, Kernblitz. Bausteine `fxp_impact`, `fxp_trail`, `fxp_aura`, `fxp_gather`, `fxp_flame_line`; Bodenmale `fxp_decal`, `fxp_decals_glow`.
  - `scripts/atmos_fx`: Schwebeteilchen je Level (`atmos_profile`, `atmos_step`, `atmos_draw`), Lichtstrahlen (`atmos_shafts`, Lichtfleck über `atmos_lights`, Dunst über `atmos_haze_draw`), Glühwürmchen mit eigenem kleinen Licht.
  - `scripts/fx_attacks`: Angriffsdekor auf der Weltebene unter der Gefahrenfläche (`fx_fire_beams`, `fx_attacks_step`, `fx_attacks_draw`, `fx_attacks_lights`). Bisher nur der Drachen-Feueratem.
  - `scripts/fx_world` (seit 27.11.): Welt-Feedback auf den Pixelpartikeln. `fx_hit` (aus `apply_attack_damage`), `fx_enemy_death` (aus `ObjectMonster` Step, Aussehen nach Status: Glut, Splitter, Funken), Münzen (`fx_pickup_glint` zentral aus `fx_world_step`, `fx_pickup_trail`, `fx_pickup_burst`), Pickups (Truhe, Magnetkugel, Beute; Licht über `fx_world_lights`), `fx_levelup` (aus `progression_try_level`, spielt nach der Wahl), Startwaffen (`fx_projectile_trail`, `fx_sword_swing`, `fx_class_effect_particles`) und `fx_sway_draw` (Pflanzen wiegen pixelgenau in Streifen statt per Drehung; Niedrig ohne Wiegen). Budgets je Bild, Gedränge-Entlastung `fx_crowd_k` ab etwa 60 Gegnern.
  - Partikelfarben seit 27.11. aus Tabellen (`fxp_lut`, 32 Stufen je Element) statt Mischung je Partikel und Bild.
  - Nachbearbeitung und Ebenen: [[Rendering & Pixelraster]] (`scripts/render_fx`).
- `scripts/weather`: Nebel, Regen und Wind je Level.
- `scripts/spell_vfx`: begrenzter Partikelpool (420), Spuren, Feld-Emitter, dauerhafte Zauberlichter.
  - Pixel-Bausteine `vfx_pixel_ring|shard|streak`, `vfx_px`, Elementpaletten `vfx_palette` (dunkler Rand, Körper, heller Kern).
  - Seit 25.11. zusammengesetzte Effekte je Zauber, aufgerufen aus `spell_v2_draw`: `vfx_lance_draw`, `vfx_orbit_draw`, `vfx_glaive_draw`, `vfx_gravity_draw`, `vfx_pillar_draw` (Donnersiegel, Sonnenurteil), `vfx_ember_field_draw`. Band über `vfx_field_band`.
  - Projektile über `vfx_projectile_draw` (aus `projectile_draw`), Flächeneffekte aus `effect_add(..., style)` über `vfx_area_effect_draw` (Stile `nova`, `heal`, `fire`, seit 04.12. `icewave`: `vfx_ice_wave_draw` zeichnet die Bodenwelle `hzd_earth_wave` aus `scripts/hazard_depth` mit Eisfarben und kleinerer Höhe; `fire` ohne Scheibe und Punktring, nur Licht und Partikel). Irrlicht `vfx_wisp_draw`, Prismensamen `vfx_seed_draw`. Hilfen `vfx_pixel_line`, `vfx_glow_line`, `vfx_glow_disc`.
- `scripts/combat_feedback`: Schadenszahlen (seit 25.11. Pixelschrift `world_font()` aus `spr_font_world`, erzeugt mit `tests/tools/art/build_pixel_font.py`), Einschläge, Trefferreaktion.
- Drachenfeuer als Pixel-Komposite in `scripts/dragon_boss`: `vfx_fire_tongue` (Strahl, Schwenk), `vfx_fire_cone` (Feuerbogen, füllt genau den Sektor).
- Übrige Drachen-Effekte über `dragon_fx_sprite` (`scripts/dragon_encounter`) als Pixel-Komposite: `vfx_meteor`, `vfx_eruption` (Einschlag, Magma), `vfx_wind_blade`, `vfx_void_orb`, `vfx_fire_bolt`, `vfx_vortex`. Klassen-Projektile über `class_fx_sprite`: `vfx_arcane_bolt`, `vfx_arrow_shot`, `vfx_dust_puff`.
- Hexen- und Sumpf-Effekte über `bv2_fx` (`scripts/boss_hazards_v2`): `vfx_element_orb` (Geschosse, Perlen), `vfx_element_burst` (Flächen; Feuer, Eis, Säure, Erde). Die Hexen-Projektile sind ebenfalls Pixel-Kugeln. Gemalte Effekt-Sheets werden nirgends mehr skaliert gezeichnet.
- `vfx_pixel_line` zeichnet seit 25.11. ein einzelnes Linien-Primitiv (im Weltraster pixelgenau).
- **Effektqualität** `vfx_quality` (0 Niedrig, 1 Mittel, 2 Hoch; `vfx_quality_cycle`, gespeichert in `firstgame_settings.ini`, siehe [[Speichern & Einstellungen]]): steuert Partikelanteil, Poolgröße und Glühen. `vfx_secondary_motion` (Haare, Umhang, Boss-Rigs) ab Mittel.
- **Intensitätsbänder** in `scripts/gameplay_polish`: `vfx_band` teilt Zauberstufen in 1–3, 4–6, 7–9; `vfx_band_alpha` (0,55 / 0,8 / 1) wirkt nur auf Deckkraft und Glühen. `global.vfx_band_override` erzwingt ein Band für Vorschauen und Tests. Dort auch der Kettenblitz (`chain_segment_add`) und `vfx_hash` (deterministischer Zufall ohne globalen RNG).
- `scripts/attack_telegraph`: Warnflächen mit Countdown (zusammen mit [[Bosse]]).

- **Seit 26.11. (Phase 2A):**
  - Gegnerwarnungen und Gefahrenflächen zeichnet [[Telegraphs & Gefahrenflächen]] (`scripts/hazard_fx`).
  - `light_flash` (starker kurzer Lichtblitz, Glanz, Anhebung der Umgebung; Einstellung `blitze`; Glanzstärke als optionaler Parameter, eigene Zauber 0,25–0,3) neben `light_pulse`.
  - Aufladelicht am Drachenmaul in `atmosphere_draw`.

- **Elementarpartikel und Zerfall (seit 28.11., `scripts/fx_world`):** `fx_enemy_death(_e, Element)` mit drei Körpertypen (`fx_death_style`) und Glut, die sich am Partikel sammelt; `fx_boss_dissolve` (große Entladung, Fragmente, aufsteigende Glut in den Elementen des Bosses); Glitzern, Magnetspur und Aufsammelfunken in der Farbe des Elements. Budgets wie bisher (`fxp_n`, Obergrenze je Bild). [[Elemente]]

- **Dunkler und kontrastreicher (seit 29.11., Nutzerauftrag):** `fx_level_profile` (`scripts/render_fx`, nur noch Wald und neutral): Schwarzwert `lift` .003/.006/.013 (vorher .008/.014/.026), `contrast` 1,2 (1,06), `sat` 1,14, Vignette .31 (.26), Leuchten `bloom` ab .64 mit Stärke 1,36 (ab .7 mit 1,1), Umgebungslicht `ambient_k` .8 (.94). Das Licht um die Spielfigur ist weiter und heller (Radius 210, Stärke .72 statt 180 / .60, `atmosphere_draw`). Wetter- und Stimmungsprofile von Sumpf und Aschenfrost sind entfernt (`weather`, `atmos_fx`, `fx_character`).

## Seit 29.11. (sechster Auftrag)
- Farbkorrektur Wald (`fx_level_profile`, `scripts/render_fx`): Helligkeit wie vor der Abdunklung (Schatten .008/.014/.026, Umgebungslicht .94), Kontrast 1,10, Leuchten 1,24.
- Leuchtende Flora (`scripts/atmos_fx`): `atmos_profile().flora`, `atmos_flora_glow` (Vegetationszustand aus dem Wetter), `atmos_flora_draw` (Blüten aus dem Raster-Hash, ohne gespeicherten Zustand; die fallenden Lichttropfen sind seit 30.11. entfernt, Nutzer).

## Seit 03.12. (K46, Stilregelwerk: Licht und Farben)
- **Zentrale Farben** `scripts/style_colors` ([[Visuelles Leitbild & Animation]] 8.2): je Element eine Rampe Kern, Licht, Körper, Schatten (`style_base`, `style_ramp` mit Zwischenspeicher), Akzent eigen und feindlich (`style_accent`; eigen: Lichtton 30 % zum eigenen Akzent, feindlich: Schatten 55 % zum feindlichen Akzent), Klassenfarben nur für Oberfläche, Begleiter und Auren (`style_class_color`). Fassung B „Sternlicht“ (Nutzer 04.12.; Blitz blauweiß, Akzente Türkisweiß und Magenta); A und C sind entfernt. Elemente 0 Stahl, 1 Feuer, 2 Eis, 3 Blitz, 4 Arkan, 5 Erde, 6 Natur/Gift, 7 Licht.
  - Nutzer der Tabelle: `vfx_palette` (`style_pal3`), `fxp_ramp` und `fxp_lut` (`style_particle_ramp`, je Seite zehn Tabellen), `hzd_palette` und `bv2_element_color` (feindlich), `spell_element_color`, `weapon_fx_color` (Stahl); seit 04.12. auch der Kettenblitz (`chain_visual_draw` in `scripts/gameplay_polish`, Rampe Blitz je Seite) und sein Licht (`atmosphere`, Kettenstücke und geschockte Gegner), seit 04.12. auch das Licht der Geschosse (`atmosphere`, Feuerball, Eis, Blitz) und die Eiswelle der Frostnova.
  - **Seite des Durchgangs:** `style_side`/`style_side_set` (`global.style_side_id`, 0 eigen, 1 feindlich). Feindlich zeichnen die Durchgänge in `ObjectController` Draw_73 von `bv2_hazards_draw(1)` bis `dult_arena_draw`, dazu `fx_attacks_draw` und der Drachenkörper (`boss_large_draw`); danach wieder eigen. `vfx_palette` und neue Teilchen nehmen die Seite des Durchgangs; Teilchen, die feindliche Attacken im Step erzeugen, sind noch eigen gefärbt (Block 4). Der tiefste Ton des Feuerstrahls (`vfx_beam_fire_hd`) kommt aus dem Schatten der Feuer-Rampe.
  - `sh_fx_ramp` (`style_ramp_begin`/`style_ramp_end`): färbt die Element-Zeilen der Codex-Bögen über die Rampe ihres Elements nach (Verlauf nach Helligkeit, Grenzen 0,35 und 0,7, Deckkraft bleibt), eingebaut in `attack_fx_draw`; die neutrale Zeile behält die Farben von Codex. Seit 04.12. auch das alte gemalte Burst-Bild `spr_v2_fx_*` (`spell_fx_draw` in `scripts/spell_v2`), aber nur für Blitz und Arkan (deren Töne sich mit K46 geändert haben); die übrigen behalten ihren gemalten Verlauf, bis die Technikbögen von Codex sie ersetzen.
- **Weiches Licht** (8.5) in `scripts/atmosphere`: Die Lichtkarte speichert halbe Werte (`LIGHT_STORE` .5, zusätzlich zu `LIGHT_SCALE`), `sh_fx_light` verdoppelt beim Zusammensetzen und biegt über 0,7 weich gegen 1 ab (kein harter Kappungsrand). Lichtsprite mit weichem Abfall (1−d²)², Radius höchstens `LIGHT_RADIUS_MAX` 320. `light_merge`: Licht gleicher Farbe innerhalb des halben Radius erneuert das vorhandene statt sich zu stapeln (in `light_pulse` und `light_flash`). `spell_impact_light` (`scripts/spell_v2`) höchstens 220 px, Stärke 0,45–0,6.
  - Behebt die Scheibe mit Kante am Bosskörper (gestapelte Einschlaglichter, Nutzer-Screenshot 03.12.).

## Abhängigkeiten
[[Zauber & Passiva]] · [[Bosse]] · [[Level & Welten]] · [[Klassen & Startwaffen]] · [[Rendering & Pixelraster]] · [[Speichern & Einstellungen]]

## Bekannte Probleme
- **Noch feste Farben außerhalb der Tabelle** (Stand 04.12.): viele Lichtquellen und einzelne Effekte (z. B. `combat_feedback`, `combo_charges`, Teile von `abilities_v3` und `atmosphere`) setzen noch eigene RGB-Werte; Aufräumen in K46 Block 1.
- **Farben seit K46** (Fassung B, 04.12.): die zentralen Farben verschieben einzelne Töne gegenüber dem Stand vor K46 leicht.
- Seit 26.11. (Nutzerentscheidung) nutzen rein visuelle Zufallswerte einen eigenen Generator: `vfx_random`, `vfx_random_range`, `vfx_irandom` und `vfx_choose` (xorshift32 in `scripts/spell_vfx`). Das betrifft Zauberpartikel, Wetter, Umgebungspartikel und Lichtpulse in `level_world` sowie Trefferfunken. Effekte, Effektqualität und Bildrate verschieben damit die Zufallsfolge des Spiels nicht mehr. Bot-Ergebnisse von davor sind einmalig nicht direkt vergleichbar.
