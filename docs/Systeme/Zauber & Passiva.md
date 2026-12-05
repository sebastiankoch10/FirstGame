---
tags: [system, zauber]
updated: 2026-12-05
---
# Zauber & Passiva

## Zweck
**Seit 02.12.:** 12 aktive und 12 passive Fähigkeiten im Angebot, Stufe 1–9, je 3 Plätze (seit 04.12. abends, `ACTIVE_SLOTS` / `PASSIVE_SLOTS` in `scripts/spell`; 02.–04.12. je 4), Wahlränge auf Rang 3, 6 und 9, Fusionen (Abschnitte unten). Aktive Fähigkeiten lösen automatisch aus, sobald sie bereit sind und ein Ziel haben (Nutzerentscheidung 28.11. nach dem ersten Spieltest; das Wirken per Taste vom selben Tag ist entfernt); die Klassenwaffe greift ebenfalls automatisch an. Die früheren Zauber und die 18 alten Werte-Passiva sind abgeschaltet, nicht gelöscht.

## Wichtige Dateien
- Daten: `scripts/spell_v2_catalog` (aus `FirstGame_ArtPack/vfx/spell_v2/catalog.json`), `scripts/get_spell_data`.
- `scripts/spell_v2`: Werte (`spell_v2_values`), Felder und Mechaniken (`spell_v2_step`), Zeichnung, `progression_try_level`.
- Farben seit 03.12. (K46): `spell_element_color` und `vfx_palette` holen die Töne aus `scripts/style_colors`; `spell_impact_light` mit Obergrenzen (höchstens 220 px, Stärke 0,45–0,6, [[Licht, Wetter & Effekte]]).
- `scripts/spell`: Projektile, `apply_attack_damage`, `learn_spell`. Nach den Kollisionsabfragen auf `ObjectBossMonster` prüft `boss_parts_collide` auch Kopf und Hals des Drachen ([[Bosse]]).
- `scripts/cast_spell` ist der ältere Castpfad für 101–106 mit den Objekten `ObjectFireball`, `ObjectIceball` und `ObjectLightningball` (Werte in `projectile_setup`, `scripts/combat_feedback`; Zeichnen über `projectile_draw`).
- `scripts/apply_passives`: setzt die Spielerwerte jeden Frame neu aus den Passiva und danach aus [[Talente]] und [[Ausrüstung]].
- `scripts/fx_spells` (seit 27.11.): Pixelpartikel der Zauber und Passiva (`fx_spell_burst` aus `spell_fx_burst`, `fx_spell_link` aus `spell_link`, `fx_spells_step` aus dem Controller-Step, `fx_heal_motes`, `fx_ward_flash` aus `player_receive_damage`, `fx_resonance_spark`); nur Darstellung, Budget je Bild.
- `scripts/spell_choices_v2`: Angebote und Voraussetzungen, z. B. Split Runes nur mit 101, 102 oder 105.
- Weitere: `scripts/spell_ui_v2` (Tooltips und Run-Statistiken), `scripts/spell_autocast` (bis 28.11. `hotbar_assign`; die Hotbar mit sechs Plätzen gibt es nicht mehr), `scripts/run_spell_stats`.
- Darstellung (seit 25.11.): alle 18 aktiven Zauber als zusammengesetzte Pixel-Effekte (`scripts/spell_vfx`, `spell_fx_core_draw` in `spell_v2`). Die Intensität folgt der Zauberstufe in drei Bändern (1–3, 4–6, 7–9; `vfx_band`), wirkt nur auf Deckkraft und Glühen, nie auf Trefferradien. Details: [[Licht, Wetter & Effekte]].

- **Seit 26.11. mehrphasig:** Donnersiegel und Sonnenurteil sammeln Energie am Zielpunkt (`vfx_charge` in `vfx_pillar_draw`) und lösen beim Schadensereignis Licht nach Band aus (`spell_v2_step`, Fall `seal`/`verdict`). Review: `spell.seal.l1|l5|l9`.

- Seit 26.11. ebenfalls mehrphasig, ohne Timing-Änderung: Steinstacheln, Sternenfall (Sammeln am nächsten Einschlagspunkt während der bestehenden Wartezeit) und Prismensamen; Licht am Schadensereignis über `spell_impact_light` (Band 0 Puls, 1–2 Blitz).

- **Grundstufe gegen Leitbild G17 geprüft (26.11.):**
  - Aufnahme: `record_scene.py spellsheet --spell-level 1 --level 0`, je Zauber 0,25 / 0,75 / 1,25 s nach dem Wirken.
  - Ergebnis: Keine Grundstufe ist zu dominant, keine Darstellung wurde zurückgenommen. Das ist eine technische Prüfung; das künstlerische Urteil macht der Nutzer.

  | Zauber | Stufe 1 |
  |---|---|
  | Feuerball, Eisball, Arkane Salve, Kreisklingen, Irrlicht, Glaive, Prismensamen | klein und kompakt (Projektil, Funken, Einschlag unter ~60 px) |
  | Frostnova | größte Fläche: weiche Scheibe ~200 px um die Figur (~7 % des Bilds), nach unter 0,75 s verblasst; vertretbar |
  | Heilpuls, Glutfeld | schwacher Ring bzw. warmer Fleck am Ziel, kompakt |
  | Steinstacheln | kleine Sammelfunken und Einschlag, sehr dezent |
  | Blitz, Durchbohrende Lanze, Donnersiegel, Sternenfall, Gravitationsbrunnen, Eisgefängnis, Sonnenurteil | zu den Messzeitpunkten kaum sichtbar (kurz oder sehr zurückhaltend). Eher zu wenig als zu viel; zur künstlerischen Beurteilung durch den Nutzer |

- **Grafik-Overhaul (26.11. abends, Schaustück):** Feuerball, Eisball und Kettenblitz nutzen die neuen Bausteine.
  - Spuren über `fxp_trail` in `spell_projectile_step`.
  - Einschläge über `fxp_impact` in `spell_projectile_hit` bzw. `chain_segment_add`. Im Endgame-Band kommen Farbumschlag (Feuerball) bzw. Farbversatz (Blitz) dazu.
  - Die übrigen 15 Zauber und die Passiva kommen als eigener Auftrag des Nutzers ([[Roadmap & Vertical Slice]] 16, seit 27.11.).

## Pool, Plätze, Tasten und neue Passiva (seit 28.11.)
- **Pool und Plätze** (`scripts/spell`): `ACTIVE_SLOTS` und `PASSIVE_SLOTS` (je 3), `spell_slot_limit`, `spell_in_pool` (Katalogfeld `pool`), `spell_title` (deutscher Anzeigename, Katalogfeld `title`; `name` bleibt der interne Schlüssel). `spell_choices_v2` bietet nur Pool-Fähigkeiten an.
  - Aktiv: Feuerball 101, Kettenblitz 103, Frostnova 104 (friert normale Gegner 0,8 s ein), Sternenfall 113, Gravitationsbrunnen 114, Sonnenurteil 118. Längere Abklingzeiten und mehr Wirkung je Einsatz (Werte in `tests/tools/build_spell_v2_catalog.py`, `POOL_ACTIVE`).
  - Passiv (IDs 301–306, `scripts/passives_v3`): Erneuerung, Splitterschild, Lebensschild, Frosthauch, Hirschgeist, Lichtfee.
- **Automatisches Wirken** (`scripts/spell_autocast`; Abklingzeiten: `spell_cooldowns_step`): `auto_spells_step` wirkt jeden bereiten Platz auf das Ziel von `auto_spell_target` (nächster Gegner, Feuerball: dichteste Gruppe; Frostnova, sobald ein Gegner in ihrem Radius steht). Ohne Ziel wird nichts gewirkt und keine Abklingzeit verbraucht. Tasten, Tastenbuchstaben im HUD und das rote Blinken gibt es nicht mehr.
  - `spell_autocast()`: Bots und automatische Suiten wirken weiter selbstständig (umbenannte Testbuilds, Altmodus); `global.spell_autocast_override` erzwingt eine der beiden Arten.
- **Neue Passiva** (`scripts/passives_v3`): `pv3_values` (Zahlen je Stufe), `pv3_values_text`, Zustand `pl.pv3` (`pv3_state`), `pv3_apply` (aus `apply_passives`), `pv3_step` (aus `spell_v2_step`), `pv3_absorb` und `pv3_after_damage` (aus `player_receive_damage`), `pv3_draw` (Controller `Draw_73`).

  | Passiv | Stufe 1 → 9 |
  |---|---|
  | Erneuerung | 0,4 → 2,0 Leben/s; dreifach nach 4 s ohne Schaden |
  | Splitterschild | fängt 16 → 64 Schaden ab, lädt nach 7 s ohne Treffer wieder auf; zerbricht er, Explosion im Radius 110 |
  | Lebensschild | fängt 10 → 42 Schaden ab, Aufladung nach 10 s; zerbricht er, Heilung 11 → 35 |
  | Frosthauch | Radius 92 → 140, verlangsamt um 21 → 45 % (Bosse 9 → 17 %), Frostpuls stößt normale Gegner alle 8,0 → 5,6 s zurück |
  | Hirschgeist | Begleiter, Sturmlauf alle 7,0 → 4,6 s durch die Gegner (Schaden, 1,5 s Verlangsamung) |
  | Lichtfee | Begleiterin, heilt alle 9,0 → 5,8 s 6 → 22 Leben; bei vollem Leben schießt sie |

- ~~**Keine Elemente an Zaubern (Nutzerentscheidung 29.11.):**~~ **Ersetzt am 02.12. abends:** jeder Zauber hat ein festes Element nach seinem Thema (für Reaktionen und Fusion, [[Progression & Builds]]); ein Wahlsystem gibt es weiter nicht. Frühere Fassung: Die am Vormittag gebaute Spezialisierung (`scripts/spell_spec`) ist am selben Tag wieder entfernt; Elemente gehören nur zu den großen Talentknoten ([[Talente]]).
- **Stufenwachstum** (`level_growth` in `scripts/apply_passives`): je Stufe +0,15 Power, +1,2 Leben, +0,3 % Waffentempo; ersetzt den Durchschnitt der alten Werte-Passiva und steht im Level-up-Bildschirm.
- **Altmodus** (`global.spell_legacy_mode`, `spell_legacy()`): 18 + 18 Fähigkeiten, je 6 automatische Plätze, alte XP-Kurve, kein Stufenwachstum. Nur für die alten Suiten `regression` und `classes` ([[Tests & QA]]).

## Vier Plätze und Wahlränge 3, 6, 9 (seit 02.12.2026, Nutzerauftrag; Design: [[Progression & Builds]] „Fähigkeiten, Wahlränge und Kombo-Ladungen“)
- **Plätze:** `ACTIVE_SLOTS` und `PASSIVE_SLOTS` sind 4 (vorher 3). HUD, Pausemenü und Testraum lesen `spell_slot_limit`.
- **`scripts/spell_variants`:** `spell_variant_defs(sid)` (je Rang 3, 6, 9 zwei Veränderungen: Schlüssel, Name, Text), Zustand je Lauf `global.spell_variant` (`spell_variant_reset` in `reset_round`, `spell_variant_set`, `spell_variant_pick`), `spell_var(sid, Schlüssel)` (wahr ab dem Rang, wenn diese Veränderung gilt; ohne Wahl gilt die erste, also das Verhalten vor dem 02.12.; nie im Altmodus), `spell_variant_title`, `spell_variant_summary`.
- **Wahlfenster:** `spell_choices_v2` gibt einer Karte auf Rang 2, 5 oder 8 die Liste `variants` (`spell_variant_options`); nimmt man sie, ersetzt `ObjectController` Step das Angebot durch die zwei Veränderungen (Kennzeichen „WAHLRANG“ und „WAHL“, Kopf „Wahlrang“, Detail `spell_variant_detail_draw`); erst die Wahl erhöht den Rang. Bots, Tests und Testraum steigen ohne Wahl auf (erste Veränderung).
- **Rang 6, zweite Veränderung:** ersetzt den großen Sprung (`spell_final_share` ist dann 0); Bosse nehmen auch davon keinen Mehrschaden (`spell_variant_boss_factor`).
- **Wirkung der aktiven (erste Fassung, Werte erste Werte):** Feuerball (`spell_fireball_variants` nach der Explosion, Zwillinge und Meteor in `cast_spell`), Kettenblitz (Gabelung und Leiter in `cast_chain_lightning(…, _variants)`, Gewitterzelle als Feld „cell“, Kugelblitz „orb“ und Himmelsschlag in `spell_lightning_after`), Frostnova (`spell_nova_variants`, Splitter beim Tod `spell_shatter` aus `ObjectMonster` Step, Permafrost „frost“, Eissäulen `global.spell_pillars` als Wände in `enemy_pursue`), Sternenfall/Gravitationsbrunnen/Sonnenurteil (`spell_variant_cast` in `spell_v2_cast`, Sternenregen im Fall „meteor“, Polarstern als „summon“ auf das stärkste Ziel, Ende des Brunnens `spell_gravity_end`, Zwillingsbrunnen mit Strahl, Markierung/Fluch `spell_mark_factor` in `apply_attack_damage`, Säulen und heiliger Boden `spell_verdict_variants`). Neue Feldarten: `spell_variant_field_step` / `spell_variant_field_draw` („cell“, „orb“, „frost“, „holy“, „vines“, „lightcircle“). Höchstens 96 Felder (vorher 48).
- **Wirkung der Passiva:** `pv3_values` ruft `spell_variant_pv3` (Werte), `spell_variant_absorb` (Überfluss- und Feenschild zuerst), `spell_variant_thorns`, `spell_variant_shield_break`, `spell_variant_pv3_step`; Hirsch und Fee laufen über `pv3_stag_step` / `pv3_fairy_step` (je ein zweiter bei Herde / Zweite Fee), gezeichnet von `pv3_stag_draw` / `pv3_fairy_draw`.
- **Gemeinsame Ereignisse** (auch für die neuen Fähigkeiten und Kombo-Ladungen): `spell_event_roll` (Beginn der Rolle, `movement_step`), `spell_event_combo` (Kombo-Abschluss, `weapon_seq_advance`), `spell_event_mote` (Partikel, `element_collect`), `spell_variant_damage_taken` (`player_receive_damage`); geschwächte Gegner (`weak_until`) treffen in `player_contact` mit 70 %.
- **Testraum:** Knopf mit drei Buchstaben je Fähigkeit (z. B. „ABA“) schaltet die acht Kombinationen durch (`troom_variant_cycle`).
- **Tests:** Feature-Suite, Stufe 16: Wahlfenster mit Mausklick, drei Plätze (seit 04.12.), alle 36 Veränderungen der aktiven mit Wurf, Treffer und eigener Spur.

## Reaktionen, Fusion, Gabe (seit 02.12.2026 abends, K36; „Gabe“ statt Duo-Karte seit 03.12.)
- **`scripts/reactions` (Präfix `rx_`):** `rx_spell_element` (festes Element je Fähigkeit), `rx_mark` (ein Zaubertreffer hinterlässt `rx_el` und `rx_until` am Gegner, aus `apply_attack_damage`), `rx_weapon_hit` (ein Auto-Hit mit Element `weapon_element` auf einen Zustand eines anderen Elements: `rx_fire`), `rx_pair` (15 Paare mit Namen und Text), Felder „cx_steam“, „cx_shard“, „cx_twist“, „cx_cloud“ (`rx_field_step` / `rx_field_draw`), Namen über dem Gegner (`rx_label`, `rx_draw`), `rx_on_death` (Seelenbrand, Seelenfrost).
- **Zündung nur durch den Abschluss (seit 05.12., Nutzer):** `rx_weapon_hit(_t,_dmg,_src)` (aus `apply_attack_damage`, jetzt mit Quelle) zündet nur bei Hit 3, 6, 9 (`rx_is_finisher`) mit dem Element ihres Knotens (`rx_hit_element(k)`). Welcher Hit landet, sagt `rx_hit_info`: der Stempel eines Geschosses (`rx_hit_stamp` in `class_weapon_projectile`), der Stempel einer verzögerten Fläche (`class_fx_add`; `class_effects_step` setzt beim Austeilen `global.rx_hit`), sonst `weapon_seq` und `weapon_element` des Spielers (Nahkampf). Der Moment des Zündens: `rx_trigger_fx` (Körper blitzt auf und schwillt 0,22 s an über `rx_pop`/`rx_pop_el`, kleiner `spell_fx_burst` im Zustandselement mit eigenem weichem Licht, Ton höchstens alle 0,08 s; Codex’ `aura_bruch` war zu groß, ist für die Heldin gezeichnet). Name über dem Gegner (`rx_label`, `rx_draw`): in Großbuchstaben, weil die Weltschrift nur Ziffern und Großbuchstaben kennt (bis 05.12. erschien nur der erste Buchstabe, z. B. „D“ von „Dampf!“); 0,12 s in doppelter Größe; gleiche Namen innerhalb von 90 px und 0,4 s erscheinen einmal.
- **Ganzkörper-Zustand (seit 05.12., Nutzer):** `enemy_draw` ([[Gegner & Spawns]]) zeichnet einen Gegner mit Zauberzustand durch `rx_status_shader_begin` (Verlauf `sh_fx_ramp` mit dunklem Fuß, eine Tonstufe heller; Erde und Dunkelheit ohne Anhebung), Eingefrorene (`rx_frozen`: `elem_frozen_until` oder Betäubung mit Frost) ganz in Eis mit angehaltenem Bild (`frz_img`). `rx_status_ramp`: Feuer, Wind und Licht eine Stufe heller, Eis, Blitz, Erde und Dunkelheit im eigenen Verlauf. `rx_status_pulse`: Blitz zuckt an und aus (ruhig bei reduzierten Lichtblitzen), Feuer atmet, Eis steht still. Felder `rx_el`, `rx_until`, `elem_frozen_until`, `rx_pop`, `rx_pop_el`, `frz_img` setzt `ObjectMonster` Create. Die Trainingspuppe (Formen ohne Textur) nutzt `rx_status_color`, die CPU-Fassung des Verlaufs.
- **Fenster einer Verbindungslinie (seit 05.12., Nutzer):** `rx_pair_sources(a,b)` liefert je Element die eigenen Zauber und Abschlüsse, die Zeile „Aktiv: …“, die eigene Fusion des Paars, zwei eigene Zauber, die fusionieren könnten, und ein Beispielpaar aus dem Pool; `rx_state_name` nennt den Zustand. Anzeige: [[UI, HUD & Menüs]].
- **`rx_owned()` (seit 04.12.):** eigene Elemente aus Zaubern und Auto-Hits (`talent_big_for_hit`) und die eigenen Reaktionspaare samt Fusionen, für das Elementfenster des Zauber-Reiters ([[UI, HUD & Menüs]]).
- **Fusion:** `rx_offers` bietet sie, sobald zwei aktive verschiedener Elemente auf Rang 9 stehen (immer die letzte Karte); `rx_take` gibt den Platz des zweiten frei, der als Partner in `global.rx.fused` weiter wirkt (`rx_fused_step` aus `auto_spells_step`, `spell_level` kennt ihn); Treffer der Fusion zünden ihre Reaktion selbst (`rx_fused_hit`, je Gegner höchstens alle 1,5 s). Seit 03.12. (Nutzer) zeigt die Fusion überall ein zusammengesetztes Icon (`spell_fusion_icon`: Mitte beider Icons links und rechts, goldene Naht, Elementzeichen; `spell_ui_icon` erkennt sie über `spell_fused_partner`) und eine eigene Karte mit Herkunft, Elementen und Reaktion (`spell_fusion_detail_draw` in Level-up und Zauber-Reiter, Text aus `spell_fusion_lines`; Tooltip beim Überfahren der Zeile: `mv3_spells_fusion_tip`).
- **Gabe (bis 03.12. „Duo-Karte“, intern Typ `duo`):** etwa eine von acht Stufen bietet, wenn möglich, eine Gabe zu einer Reaktion aus Zauberelement und Waffenelement; sie macht die Reaktion 1,25-mal so stark (`global.rx.duo`). Höchstens eine Gabe je Lauf (vorher eine von drei Stufen, beliebig viele, ×1,5).
- **Tests:** Feature-Suite Stufe 19 (Zustand und Zündung nur durch den Abschluss, Hit 2 lässt ihn stehen, gestempelter später Treffer, Ganzkörper-Zustand und Eis, Linie unter der Maus und ihre Quellen, Spawn-Anzahl in Zehnern, Stufenaufstieg zum Testen, keine Zündung zwischen Zaubern, alle 15 Paare, Fusion mit freiem Platz und eigenem Takt, keine zweite Fusion desselben Paars, Karte und Icon der Fusion, Gabe etwas stärker und nur einmal je Lauf).
- **Offen:** Übersicht aller Paare im Pausemenü (K37); Bilder der Reaktionen sind erste Fassungen.

## Zwölf neue Fähigkeiten (seit 02.12.2026, Nutzerauftrag „simpel, aber viel Kontext“)
- **Angebot:** 12 aktive und 12 passive (`tests/tools/build_spell_v2_catalog.py`, `POOL_ACTIVE`, `PASSIVE_V3`; Katalog 54 Einträge). `GetSpellData` sucht seit 02.12. über eine Tabelle von ID zu Position (vorher feste Abstände).
- **`scripts/abilities_v3` (Präfix `ab3_`):** aktiv Klingenwirbel 119 (kreisende Klingen, Kombo-Abschluss schleudert sie), Bebenschritt 120 (Rolle bricht den Boden auf), Seelenernte 121 (Tötungen geben Seelen, Schwarm auf das stärkste Ziel), Glutspur 122 (brennende Spur beim Laufen), Frostlanze 123 (Lanze zum stärksten Gegner, doppelt gegen Verlangsamte und Gefrorene), Sturmtotem 124 (Donnerpfahl); passiv Geisterschritt 307 (perfektes Ausweichen), Dornenwall 308, Kriegeratem 309, Bollwerk 310, Moosgolem 311 (Begleiter mit Leben, zieht Gegner auf sich), Notwehr 312. Je drei Wahlränge mit zwei Veränderungen (`spell_variant_defs`).
- **Ablauf:** `ab3_auto` (aus `auto_spells_step`) entscheidet, wann gewirkt wird; `ab3_cast` (aus `cast_spell`); `ab3_step` (aus `spell_v2_step`); Feldarten „flance“, „quake“, „fist“, „souls“, „twister“, „cursering“ (`ab3_field_step` / `ab3_field_draw`); `ab3_draw` (Klingen, Spur, Totems, Seelen); Passiva `ab3_pv_values`, `ab3_pv_step`, `ab3_pv_draw`. Rang 6 gibt den neuen Fähigkeiten +40 % gegen normale Gegner (`ab3_dmg`, Bosse ohne: `spell_variant_boss_factor`).
- **Neue Haken:** `spell_event_kill` (Tod im `ObjectMonster` Step), `spell_event_touch` und `spell_event_perfect_dodge` (`player_contact`, `player_receive_damage`), `spell_bullet_intercept` (`boss_hazards_step`), `spell_enemy_goal` (Nachbild, Golem, Flucht in `enemy_pursue`, nur wenn `global.ab3_goal_on`), `spell_move_factor` (`talent_equipment_apply`), `spell_player_damage_factor` und `ab3_overload` (`apply_attack_damage`), `ab3_cooldown_haste` (`spell_cooldowns_step`). Zustand der Kombo-Ladungen (`global.combo`, `combo_charge_add`) für Gegenschlag und Blut und Ehre.
- **Bilder mit Höhe (erste Fassungen des Agenten):** Windklingen mit Schatten, Wirbelsturm mit `hzd_tornado` (Windpalette), Riss mit aufsteigenden Steinen, fallende Steinfaust, Eislanze über ihrem Schatten, Feuerzungen der Spur, Totempfahl mit Leuchtkopf, Seelenschwarm, Golem aus Stein mit Moos. Symbole: Platzhalter aus dem alten Katalog bis zu den Entwürfen von Codex.
- **Seit 04.12. abends (Spieltest des Nutzers):** Begleiter laufen über `companion_spot` (`scripts/spell_variants`) zu wechselnden Plätzen in einem Ring um den Helden, nie vor ihm (Hirschgeist 80–150 px und immer wandernd, Fee 40–70 px, Moosgolem 50–90 px, Fuchs 36–64 px; neuer Platz alle 2,2–3,8 s im Stand). Totems stehen an den Füßen des Helden; der zweite Pfahl von „Zwei Pfähle“ wartet (`wait`), bis der Held 48 px weiter ist (höchstens 1,2 s). Kein Zonenring und keine kreisenden Pixel mehr an eigenen Flächen (`spell_v2`, `spell_vfx`, Varianten). Klingen kleiner mit Spur aus einem Pixel, Wirbelsturm 68 statt 110 px hoch. `spell_variant_lines` liefert die gewählten Wahlränge für den Hinweis im HUD. „Großer Hirsch“ wird nicht mehr 1,5-fach gezeichnet.
- **Tests:** Feature-Suite Stufe 17: alle 72 Veränderungen der zwölf neuen Fähigkeiten mit ihrem Auslöser (Wurf, Rolle, Tötungen, Laufen, Kombo-Abschluss, Treffer) und ihrer Spur.

## Großer Sprung auf Rang 6 (seit 01.12., vorher Endstufen der Ränge 7–9 vom 29.11.)
- Katalogfeld `final` je Pool-Zauber (`tests/tools/build_spell_v2_catalog.py`, `POOL_ACTIVE`): `area`, `range`, `damage` als Faktoren, `chain` und `hits` als Zusatz, `pierce`, seit 01.12. `splash` (Flächentreffer des Kettenblitzes an jedem Ziel, 60 %, nur normale Gegner, `cast_chain_lightning(…, _splash)` in `scripts/gameplay_polish`) und `spread` (Sternenfall auf die Gegner im ganzen Bild: `f.points`, `f.gap` in `spell_v2_cast` / `spell_v2_step`).
- `spell_final_share(d, Stufe)` (0 bis Rang 5, ab Rang 6 ganz), ausgewertet in `spell_v2_values` (Radius, Kettenziele, Sprungweite, Splitter, `pierce`, `splash`, `spread`). `vfx_band` gibt ab Rang 6 die stärkste Stufe.
- `spell_boss_factor(sid)` in `apply_attack_damage`: Bosse nehmen je Wirken den Schaden ohne den großen Sprung.
- Feuerball durchdringend: `spell_fireball_pierce_hit`, `spell_fireball_explode` (`scripts/spell`); Endpunkt ist das Ziel beim Wirken (`cast_spell`).
- Icons: `icon_ab_<id>` mit drei Bildern je Stufenband (`spell_ui_icon`).

## Haki-Stufe auf Rang 9 (seit 01.12.; vorher Karte „Erwachen“ des vollständigen Builds vom 30.11.)
- `spell_awake(sid)` ist wahr, sobald eine Fähigkeit Rang 9 hat (nie im Altmodus). Die Karten „Erwachen“ und `spell_awake_candidates` sind entfernt; ein vollständiger Build levelt ohne Wahl weiter (`progression_try_level`).
- Wirkung (erste Werte): aktive Fähigkeit ×1,5 Schaden (`SPELL_AWAKE_DAMAGE`, in `apply_attack_damage`, auch gegen Bosse), Passive wie drei weitere Stufen (`SPELL_AWAKE_LEVELS`, in `pv3_values`).
- Gemeinsames Zeichen: karmesinroter Rahmen mit kleinen Flammen auf dem Symbol (`spell_awake_mark` in `spell_ui_icon`, also in HUD, Karten und Menü) und karmesinrote Funken auf jedem Treffer (`spell_awake_fx`, Partikelrampe 9). Platzhalter-Optik.
- Die Wahlkarte nennt die Schritte „Großer Sprung“ (Rang 6) und „Haki“ (Rang 9) (`spell_ui_v2`).
- Icons: Die Tafeln von Codex enthalten je drei Entwürfe zur Auswahl; bis zur Wahl des Nutzers zeigt `icon_variant` überall den ersten.


## Optik seit 01.12.2026 (Nutzerauftrag, erste Fassung des Agenten)
- **Sonnenurteil als Wirbel:** `vfx_verdict_column` (`scripts/spell_vfx`): Lichtsäule mit Kern wie der Feuerstrahl des Drachen, drei sich windende Stränge, Funkenring am Boden; Teilchenstrom über `fxp_flame_line(…, _el)` aus `spell_v2_step`. Sichtbar 0,75 s nach dem Treffer (Feld 1,5 s).
- **Tiefe und Glutwind (seit 02.12. abends, K35 erster Teil):** Der Schwerkraftbrunnen hat in der Mitte einen drehenden Trichter (`hzd_tornado` in `vfx_gravity_draw`, Void-Farben, mit dem Rangband höher; Feuer bei der Sonne des Feuerballs). Der Feuerball zieht einen Glutschweif aus drei Lagen (`fxp_trail` in `scripts/fx_particles`: Glut als Kern, helle Schlieren nah, kleine schwache Funken fern; nicht im Altmodus).
- **Splitterschild als Barriere:** durchscheinende Kristallhülle um die Figur mit Kristallplatten, Glanzlicht und kreisenden Splittern, solange der Schild Ladung hat (`pv3_draw`, `scripts/passives_v3`). Seit 04.12. (K46) die Aura von Codex statt der Kristallhülle: `pv3_aura_draw(pl, hinten)` zeichnet die hintere Hälfte im Draw des Spielers vor dem Sprite, die vordere in `pv3_draw` (Splitterschild Eis, Lebensschild Licht, Bollwerk Stahl); beim Bruch der Bogen `aura_bruch` ([[Licht, Wetter & Effekte]]). Die Kristallhülle bleibt nur als Rückfall ohne Sprite.

- **Seit 03.12. (K33, Bot-Messung):** `spell_balance_factor` (`scripts/spell_v2`) setzt den Schaden einzelner Fähigkeiten nach der Messung: Feuerball, Sternenfall, Sonnenurteil, Gravitationsbrunnen ×0,8, Glutspur ×2,5, Bebenschritt ×2 (nicht im Altmodus); die neuen aktiven Fähigkeiten wachsen auf Rang 6 um ×1,7 statt ×1,4 (`ab3_dmg`); Entladungen ×0,6 (`combo_power`). Zahlen und Grund: `QA/data/balance-2026-12-03/README.md`.

## Abhängigkeiten
[[Progression & Level-up]] · [[Licht, Wetter & Effekte]] (`spell_vfx`) · [[UI, HUD & Menüs]] · [[Bosse]] · [[Klassen & Startwaffen]]

## Bekannte Probleme
- **Neue Fähigkeiten (02.12.):** Werte erste Werte ohne Simulation; Symbole Platzhalter; Seelenernte, Glutspur und Bebenschritt haben keine Abklingzeitanzeige im HUD (sie warten auf ihren Auslöser).
- **Wahlränge (02.12.):** Die Bilder der neuen Feldarten (Gewitterwolke, Kugelblitz, Frostboden, heiliger Boden, Ranken, Eissäulen, fallender Meteor) sind erste Fassungen des Agenten; die Passiva-Veränderungen sind nur als Smoke-Test geprüft; Werte ungeprüft.
- **Balance des Angebots 12 + 12:** erste Designwerte; einzelne Fähigkeiten nach der Bot-Messung K33 angepasst (`spell_balance_factor`). Regression und Klassen-Suite prüfen weiter das alte System im Altmodus.
- Große DPS-Spreizung im Run: Lightning, Iceball und Arcane Barrage liegen weit unter Ice Prison, Ember Field und Gravity Well (`docs/_archive/berichte/QA_V3_SIMULATION_REPORT.md`). Nur Empfehlung, nichts geändert.
- Die drei Altprojektil-Objekte haben je eine `Collision_ObjectMonster.gml`, die in ihrer `.yy` nicht registriert ist und daher nie läuft ([[Bugs & Ideen]]).
