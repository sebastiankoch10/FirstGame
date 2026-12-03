---
tags: [system, telegraph, vfx, bosse]
updated: 2026-12-03
---
# Telegraphs & Gefahrenflächen

## Zweck
Ein gemeinsamer Renderer für alle gegnerischen Warnungen und Gefahrenflächen (Bosse, Minibosse, Eliten, Waldgegner, Levelgefahren), seit 26.11. (Phase 2A/2B). **Seit 30.11. ohne Gefahrenmarkierungen:** Jede Attacke kündigt sich mit ihren eigenen Elementen in klein an und zeigt ihre Fläche durch ihr eigenes Bild; Geometrie, Uhr und Treffertest sind unverändert. Regeln (Soll): [[Kampf & Begegnungen]] 5.0, [[Boss-Design]] B2, Leitbild G15 und G19.

## Wichtige Dateien
- `scripts/attack_telegraph`: Geometrie `telegraph_make` und Treffertest `telegraph_contains` (Kreis, Ring mit Lücke, Kegel, Linie bzw. Rechteck, Schachbrett `checker`). Gezeichnet wird hier nichts mehr.
- `scripts/hazard_looks` (seit 27.11.): je Gefahrenart Ankündigung (`hz_look_warning`), aktive Darstellung (`hz_look_active`) und Zündung (`hz_look_activate`, Partikel `hz_look_impact_fx`); wachsende Ringe `hz_ring_at`; `bv2_clear_enc`, `bv2_cadence`.
- `scripts/hazard_depth` (seit 02.12., Nutzer: „wenn ich sage, dass ich was 3D will, mit mehr Ebenen, meine ich sowas“): Tiefeneffekte des Drachen, jeweils aus ferner Lage (klein, dunkel), Glutkern und naher Lage (groß, hell, Nachzieh-Spuren); die Trefferformen bleiben gleich. `hzd_tornado` (Feuertornado: vier Flammenbänder, kreisende Glut, Krone, neigt sich), Magmaeruption (`hzd_spawn` in `hz_look_activate`, `hzd_draw` in `ObjectController` Draw End: steht während der Wirkung, hebt danach 1,1 s ab, `HZD_LIFT`; Teppich darunter ausgedünnt, `hzd_ground_density`, `hz_act_fire_sea(..., _dens)`), wandernde Tornados des Feuerwirbels in Phase 1 (Gefahr `dragon_twister`, `hzd_twister_warning`, `hzd_twister_active`), Erdwelle des Bodeneinschlags (`hzd_earth_wave`: rollender Erdwall mit Schichten, Schatten, Brocken, Spray; ersetzt `hz_act_shock`), fliegender Flammenatem (`hzd_breath` über Feuerbogen und geteiltem Atem, Teppich darunter auf 20 %). Bausteine mit Farbe und Muster: `hzd_palette` (fire, wind, void, earth), `hzd_tornado(..., _flames)`, `hzd_stream` (Optionen n, lift, speed, size, cross, flames). Weitere Bilder: `hzd_ring_flow` (Feuerringe), `hzd_meteor_trail` (in `hz_meteor_rock`, nur Geometrie mit Kennung `dragon`), `hzd_cell_embers` (brennende Felder des Schachbretts), `hzd_bullet_fx` (Wind als Wirbel, Void mit Schweif; aufgerufen in `scripts/boss_combat`), `hzd_slam_warning` (Ankündigung des Bodeneinschlags ohne Kreis). Seit 02.12. abends (Nutzer: Glutwind „bei so gut wie allen Attacken“): `hzd_lane_wind` legt den Glutwind über eine Bahn (Ströme in Flugrichtung, Stücke von 240 px an der Welt verankert, nur Stücke im Bild; `_calm` für die brennende Spur danach); genutzt für Durchflug und Spur der Zwillinge (`twins_strafe_*`, `twins_trail_*` in `hz_look_active`). `hzd_stream` hat die Option `even` (Farbe je Teilchen statt weißem Ursprung, ein- und ausblendend), damit Ströme aneinander anschließen. Kleine Trichter (Radius unter 30: Kesselwand, Schwerkraftbrunnen) zeichnen ein Band statt drei (Leistung, Messung unten). Die Gefahrenart `dragon_wall` (Labyrinth) ist entfernt. Über der Figur durchscheinend, hinter dem Drachen verdeckt (`hzd_alpha`, `global.hzd_mask_boss`). Filme: `record_scene.py dragonfilm`.
- `telegraph_draw` (`scripts/hazard_fx`) übernimmt seit 02.12. die Kennung `dragon` der Geometrie in die Warteschlange; vorher ging sie verloren, und die Vorzeichen des Drachen zeigten trotz B3b Tönung und Rissnetz.
  - **Vorzeichen für alle (seit 30.11.):** Nennt eine Gefahr keinen eigenen Look, wählt `hz_auto_look` ihn aus Element und Form: Bahn eines Körpers (Erde oder physisch) `rush` (`hz_pre_rush`: treibende Staubwolken, vorauslaufende Schlieren, hüpfende Steinchen, Staub an den Seiten; keine Tönung), Bahn eines Strahls `lane` (das Element läuft die Bahn entlang), Erde `quake` (Risse, hüpfende Steinchen), physisch `dust`, Ring `swirl` (das Element kreist im Band), sonst nach Element `flames` (Feuer, Arkan, Licht: Glutpunkte), `frost` (Eiskristalle wachsen), `sparks` (Funken springen, Knistern), `ooze` (Giftblasen schwellen an und platzen). Eigene Looks: `thorns` (Dornenhüter, Umwelt), `shadow` (wachsender Schatten mit Staub: Wurf des Waldwächters, Sprung der Elite), `hz_pre_cast` (Geschossfächer und -ring der Minibosse: Energie sammelt sich am Boss, kurze Strahlen zeigen die Richtungen; keine Fläche am Boden). Ein Schwenk zeigt seinen Startbereich, Glut treibt über den Fächer (`hz_pre_drift`). Neue Vorzeichen-Elemente in `hz_pre_sprout`: `crystal`, `spark`, `blob`. Messung 02.12. abends (`profile_perf.py`, Szene Zwillinge Phase 3): Kesselwand 7,5 → 4,1 ms je Bild durch die kleinen Trichter, Glutwind der Bahnen 1,5 ms. Leistungszähler `global.hz_last` (Suite `perf`) zählt seit 30.11. die gezeichneten Elemente von Vorzeichen und aktiven Bildern (Obergrenzen `hz_pre_cap`, `hz_act_cap`); vorher zählte er nur die Partikel des entfernten Marker-Renderers.
  - **Aktive Darstellung für alle (seit 30.11.):** `hz_act_auto` wählt nach Element: Feuer, Arkan, Licht `hz_act_fire` (Flammenteppich in der Farbe des Elements), Eis und Erde `hz_act_spikes` (Splitter schießen hoch), Blitz und Gift `hz_act_element` (Knistern bzw. brodelnde Blasen über dunklem Grund). Der Rand entsteht aus den Elementen entlang der Grenze, nie aus einer Linie.
  - Drache (Pilot seit 27.11.): `hz_dragon_look` wählt den Look, `telegraph_draw(g,col,el,look,extra)` reiht ihn in dieselbe Reihenfolge ein, `hz_pre_render` zeichnet ihn (`hz_pre_field`, `hz_crack_net`, `hz_pre_swirl`, `hz_pre_lane`, `hz_pre_meteor`, `hz_pre_heat`); Licht `hz_pre_lights`; Budget je Bild 500/900/1.400 Elemente, spätere Mechaniken aus einem eigenen Anteil (30 %). Aktive Darstellung der Drachenattacken: `hz_dragon_active` mit `hz_act_fire` (Flammenteppich, `hz_act_flame`, `hz_glow_radial`), `hz_act_magma` (Kruste, `hz_crack_net`), `hz_act_shock` (Staubwand), `hz_act_swipe` (Biss, Schweif); Budget `hz_act_budget` (300/550/800 je Bild), Stichprobe nur im sichtbaren Teil (`hz_vis_g`). Fallender Fels `hz_meteor_rock`. Elemente auf dem Drachenkörper und auf der Spielerfigur entfallen (`hz_boss_rect`, je Bild). `bv2_hazards_draw(_pass)` zeichnet in zwei Durchgängen: Ankündigungen (1) vor `telegraph_flush`, aktive Flächen (2) danach, also über allen Ankündigungen. Licht der Ankündigung und der aktiven Fläche: `hz_pre_lights`. Lodernde Partikel aktiver Feuerflächen und Staub hinter dem Bodenschlag: `fx_hazard_flames_step` in `scripts/fx_attacks`. Umweltgefahr `env_thorns` des Wald-Weltverlaufs (seit 27.11.): Ankündigung als Look `thorns` (aufgewühlte Erde, dunkles Rissnetz, wachsende Dornen), aktiv `hz_act_thorns` (Stacheln über dem Trefferkreis), Zündung mit Staub. Fällt eine Art nicht darunter, zeichnet der allgemeine Renderer in `hazard_fx`.
- `scripts/hazard_fx`:
  - **Geometrie-Helfer:** `geo_fill`, `geo_fill_band` (Füllung vom Ursprung aus), `geo_sample` (gleichmäßige Punkte in der Form), `geo_area`, `geo_checker_cells` (nur sichtbare Zellen, einmal je Bild zwischengespeichert).
  - **Warnungen:**
    - `telegraph_draw` stellt sie in eine Warteschlange.
    - `telegraph_flush` am Ende von `ObjectController/Draw_73` zeichnet sie sortiert nach Zeit bis zum Einschlag, immer als Vorzeichen (`hz_pre_render`).
    - Spätere Mechaniken erscheinen gedämpft.
  - **Aktive Flächen:** `hz_act_auto` in `scripts/hazard_looks`; `hz_crackle` (Blitz).
  - **Entfernt am 30.11. (Nutzerentscheidung, keine Gefahrenmarkierungen):** der Marker-Renderer `tg_render` mit getönter Fläche, Füll-Countdown und Fokus-Umriss (`tg_scaled`, `telegraph_paint`, `telegraph_flash`, `geo_edge`, `hz_edge_width`, `HZ_WARN_K`), die flache aktive Fläche `hz_area_draw` mit `hz_particles`, der Rahmen jeder aktiven Fläche (`hz_power_under`, `hz_power_over`), der Fächer mit Pfeilen bei Schwenks, der Ring mit Countdown der Waldgegner (`forest_warning_draw`) und der Schalter `HZ_PRE_ENABLED`.
  - **Seit 28.11.: Warnung blass, Wirkung kräftig.** `HZ_PRE_K` (0,82) dämpft die Vorzeichen in `hz_pre_render` (keine Flammen vor der Zündung). Strahlen: `vfx_beam_orbit` (Spiralstränge um den Strahl, hintere Hälfte vor dem Strahlkörper gezeichnet, vordere danach). Aufsteigende Elementpartikel jeder aktiven Fläche: `fx_hazard_flames_step` (`scripts/fx_attacks`, jetzt für alle Bosse).
  - **Strahlen und Aufladung:** `vfx_beam_stream` (Strahlen) und `vfx_charge` (Energie sammeln).
  - **Element:** `hz_element_of` (Element aus Gefahrenart oder Farbe; seit 30.11. Erde für alles mit `slam`, `charge`, `emerge`, Arkan für `dual`).
  - **Budget:** höchstens 1100 Partikel je Bild (`global.hz_budget`), Effektqualität skaliert.
- **Nutzer:**
  - `bv2_hazards_draw` (`scripts/boss_hazards_v2`).
  - `bc_hazard_telegraph` und `bc_hazard_active_draw` (`scripts/boss_choreo`).
  - `dragon_encounter_draw`, Minibosse (`scripts/boss_combat`), Levelgefahren (`scripts/level_world`).
- **Anker (seit 28.11.):** `bv2_anchor(h, Instanz, Teil)` und `bv2_anchor_update` (`scripts/boss_hazards_v2`). Der Ursprung einer Gefahr folgt dem Körper: `"body"` hält den Versatz zum Besitzer, `"dragon_mouth"` setzt ihn auf das Feuermaul des aktuellen Strahlwinkels. Warnung, Bild und Treffertest lesen dieselbe Geometrie und wandern gemeinsam. Genutzt vom Drachen-Schwenkstrahl und vom Giftatem des Behemoth ([[Boss-Design]] H3).
- **Spielerseite:** keine Warnungen und seit 28.11. keine Zielmarken am Boden ([[Kampf & Begegnungen]] 7).
- **Licht:** `light_flash` (`scripts/atmosphere`) am Schadensereignis, siehe [[Licht, Wetter & Effekte]].
- **Mechaniken aus Phase 2B** (`scripts/boss_choreo`):
  - `bc_field_checker` mit `bc_field_parity`: spielfeldweites Schachbrett als eine Gefahr.
  - `bc_closing_waves`: kontrahierende Ringe.
  - `bc_pressure`, `bc_recovery`, `bc_dragon_far_pick`: Druck nach Entfernung.
  - Treffertest bewegter Ringe mit überstrichenem Band (`sweep_prev` in `bv2_hazard_hit`).

- **Drache ohne Marker (seit 29.11.):** `bv2_hazards_draw` rahmt `dragon_*`-Gefahren nicht mehr (`hz_power_under` / `hz_power_over` entfallen für sie), `hz_pre_render` zeichnet keine Randlinie der Warnung mehr. Die Fläche liest sich aus dem Bild der Attacke (Flammensaum, Glutbett, Wärmeschleier), Details in [[Bosse]]. Seit 30.11. gilt das für alle Gegner (siehe oben).

## Seit 29.11. (sechster Auftrag)
- Feuerstrahl (`vfx_beam_fire_hd`, `scripts/hazard_fx`): keine Randlinien, Grundfläche öffnet sich vom Maul, gerichtetes Licht statt Scheibe.
- Warnungen der Waldgegner (seit 30.11.): Lichtpunkte in ihrer Farbe sammeln sich im Trefferkreis (Look `flames` über `hz_look_warning`); die Wirkung ist ihr Effektbild (`plain`: keine aufsteigenden Partikel der Fläche).


## Drache ohne Flächenzeichen (seit 01.12.2026)
- `bv2_hazard` markiert die Geometrie des Drachen (`_g.dragon`); `hz_pre_render` zeichnet für sie keinen Wärmeschleier (`hz_pre_heat`), keine Tönung und kein Rissnetz mehr; Glut, Blasen, Felsen, Schatten und Kieselstaub bleiben. Die anderen Bosse sind unverändert.

## Abhängigkeiten
[[Bosse]] · [[Licht, Wetter & Effekte]] · [[Klassen & Startwaffen]] · [[Level & Welten]] · [[Review-Center]] (Szenarien `tg.*`, `boss.*`) · [[Tests & QA]]

## Bekannte Probleme
- Die Vorzeichen und aktiven Bilder von Zwillingshexen, Sumpfbehemoth, Minibossen, Elite- und Waldgegnern sind eine erste Fassung des Agenten aus den Bausteinen des Drachen (prozedural, ohne gezeichnete Effekte); eigene Effekte je Boss entwirft der Nutzer. Künstlerisch nicht abgenommen, im Spiel vom Nutzer nicht gesichtet.
- Lesbarkeit ohne Marker ist nur über Aufnahmen und die Ausweich-Orakel der Boss-Suite geprüft, nicht im Spieltest; die Vorlaufzeiten sind unverändert.
- `tests/class_dragon_harness.gml` muss nach `telegraph_draw` `telegraph_flush()` aufrufen, um Pixel lesen zu können.
- Aufnahmen: `record_scene.py boss --boss-hp 0.7` startet in Bossphase 2 (Schachbrett, Ringe).
