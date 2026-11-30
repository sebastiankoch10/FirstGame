---
tags: [system, telegraph, vfx, bosse]
updated: 2026-11-29
---
# Telegraphs & Gefahrenflächen

## Zweck
Ein gemeinsamer Renderer für alle gegnerischen Warnungen und Gefahrenflächen (Bosse, Minibosse, Eliten, Levelgefahren), seit 26.11. (Phase 2A/2B). Regeln (Soll): [[Kampf & Begegnungen]] 5.3–5.9, Leitbild G15.

## Wichtige Dateien
- `scripts/attack_telegraph`: Geometrie `telegraph_make` und Treffertest `telegraph_contains` (Kreis, Ring mit Lücke, Kegel, Linie bzw. Rechteck, Schachbrett `checker`). Gezeichnet wird hier nichts mehr.
- `scripts/hazard_looks` (seit 27.11.): je Gefahrenart Ankündigung (`hz_look_warning`), aktive Darstellung (`hz_look_active`) und Zündung (`hz_look_activate`, Partikel `hz_look_impact_fx`); wachsende Ringe `hz_ring_at`; `bv2_clear_enc`, `bv2_cadence`.
  - Vorzeichen statt Marker (Pilot Drache, `HZ_PRE_ENABLED`): `hz_dragon_look` wählt den Look, `telegraph_draw(g,col,el,look,extra)` reiht ihn in dieselbe Reihenfolge ein, `hz_pre_render` zeichnet ihn (`hz_pre_field`, `hz_crack_net`, `hz_pre_swirl`, `hz_pre_lane`, `hz_pre_meteor`, `hz_pre_heat`); Licht `hz_pre_lights`; Budget je Bild 500/900/1.400 Elemente, spätere Mechaniken aus einem eigenen Anteil (30 %). Aktive Darstellung der Drachenattacken: `hz_dragon_active` mit `hz_act_fire` (Flammenteppich, `hz_act_flame`, `hz_glow_radial`), `hz_act_magma` (Kruste, `hz_crack_net`), `hz_act_shock` (Staubwand), `hz_act_swipe` (Biss, Schweif); Budget `hz_act_budget` (300/550/800 je Bild), Stichprobe nur im sichtbaren Teil (`hz_vis_g`). Fallender Fels `hz_meteor_rock`. Elemente auf dem Drachenkörper und auf der Spielerfigur entfallen (`hz_boss_rect`, je Bild). `bv2_hazards_draw(_pass)` zeichnet in zwei Durchgängen: Ankündigungen (1) vor `telegraph_flush`, aktive Flächen (2) danach, also über allen Ankündigungen. Licht der Ankündigung und der aktiven Fläche: `hz_pre_lights`. Lodernde Partikel aktiver Feuerflächen und Staub hinter dem Bodenschlag: `fx_hazard_flames_step` in `scripts/fx_attacks`. Umweltgefahr `env_thorns` des Wald-Weltverlaufs (seit 27.11.): Ankündigung als Look `thorns` (aufgewühlte Erde, dunkles Rissnetz, wachsende Dornen), aktiv `hz_act_thorns` (Stacheln über dem Trefferkreis), Zündung mit Staub. Fällt eine Art nicht darunter, zeichnet der allgemeine Renderer in `hazard_fx`.
- `scripts/hazard_fx`:
  - **Geometrie-Helfer:** `geo_fill`, `geo_fill_band` (Füllung vom Ursprung aus), `geo_edge` (1 oder 2 px), `geo_sample` (gleichmäßige Punkte in der Form), `geo_area`, `geo_checker_cells` (nur sichtbare Zellen, einmal je Bild zwischengespeichert).
  - **Warnungen:**
    - `telegraph_draw` stellt sie in eine Warteschlange.
    - `telegraph_flush` am Ende von `ObjectController/Draw_73` zeichnet sie sortiert nach Zeit bis zum Einschlag (`tg_render`): getönte Gesamtfläche, Füll-Countdown, Fokus-Umriss, Rand und innere Partikel.
    - Spätere Mechaniken erscheinen nur als Umriss.
  - **Aktive Flächen:** `hz_area_draw` (Grundfläche, Randband, Elementpartikel, Abklingen); `hz_particles` und `hz_crackle` (Blitz).
  - **Seit 28.11. (Nutzerauftrag nach dem ersten Spieltest): Warnung blass, Wirkung kräftig.** `HZ_WARN_K` (0,8) dämpft Füllung und Partikel jeder Markerwarnung in `tg_render`, `HZ_PRE_K` (0,82) die Vorzeichen in `hz_pre_render` (keine Flammen vor der Zündung, feine Kontur). Jede aktive Fläche bekommt in `bv2_hazards_draw` eine kräftige Basis unter ihrem Bild (`hz_power_under`: gesättigte Füllung, pulsierendes Leuchten, Zündblitz) und einen Abschluss darüber (`hz_power_over`: heller Rand genau auf der Treffergrenze, wirbelnde pulsierende Partikel, Budget je Bild). Strahlen: `vfx_beam_orbit` (Spiralstränge um den Strahl, hintere Hälfte vor dem Strahlkörper gezeichnet, vordere danach). Aufsteigende Elementpartikel jeder aktiven Fläche: `fx_hazard_flames_step` (`scripts/fx_attacks`, jetzt für alle Bosse). Randstärke aller Warnungen einheitlich 1 px (`hz_edge_width`), weil es keine Trefferhöhen mehr gibt.
  - **Strahlen und Aufladung:** `vfx_beam_stream` (Strahlen) und `vfx_charge` (Energie sammeln).
  - **Element und Rand:** `hz_element_of` (Element aus Gefahrenart oder Farbe), `hz_edge_width` (2 px bei Höhe `all`).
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

- **Drache ohne Marker (seit 29.11.):** `bv2_hazards_draw` rahmt `dragon_*`-Gefahren nicht mehr (`hz_power_under` / `hz_power_over` entfallen für sie), `hz_pre_render` zeichnet keine Randlinie der Warnung mehr. Die Fläche liest sich aus dem Bild der Attacke (Flammensaum, Glutbett, Wärmeschleier), Details in [[Bosse]]. Für Hexen, Behemoth und Minibosse gilt weiter die Darstellung vom 28.11.

## Seit 29.11. (sechster Auftrag)
- Feuerstrahl (`vfx_beam_fire_hd`, `scripts/hazard_fx`): keine Randlinien, Grundfläche öffnet sich vom Maul, gerichtetes Licht statt Scheibe.
- Warnungen der Waldgegner: `forest_warning_draw` über `hz_look_warning`; die Wirkung ist ihr Effektbild, die Fläche ist `plain` (kein Sockel, kein Rand).

## Abhängigkeiten
[[Bosse]] · [[Licht, Wetter & Effekte]] · [[Klassen & Startwaffen]] · [[Level & Welten]] · [[Review-Center]] (Szenarien `tg.*`, `boss.*`) · [[Tests & QA]]

## Bekannte Probleme
- Die älteren Drachenangriffe (Bullets, Wirbel-Sprite, Meteore) haben eigene Einschlagseffekte; die Fläche liegt jetzt darunter (`hz_area_draw`).
- `tests/class_dragon_harness.gml` muss nach `telegraph_draw` `telegraph_flush()` aufrufen, um Pixel lesen zu können.
- Aufnahmen: `record_scene.py boss --boss-hp 0.7` startet in Bossphase 2 (Schachbrett, Ringe).
