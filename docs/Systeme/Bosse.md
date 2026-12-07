---
tags: [system, bosse]
updated: 2026-12-07
---
# Bosse

## Zweck

**Seit 28.11. (zweiter Auftrag, nach dem ersten Spieltest):** Übersicht aller Bosse im selben Aufbau: [[Bosskatalog]] (aus dem Code erzeugt). Im Wald feste Hauptbosse (Minute 10 Sumpfbehemoth, 20 Zwillingshexen, 30 Drache; `boss_order` in `level_definitions`, `boss_v2_pick(_slot)`). Keine Trefferhöhen mehr: Flächen prüfen die Füße (`bv2_hazard_hit`), Geschosse den Körper (`player_body_hit` in `boss_hazards_step`). Nachwirkende Flächen: `bc_linger` und `bc_board_config` (`scripts/boss_choreo`); Hazard-Felder `quiet` (keine eigene Warnung) und `show_lead` (Warnung erscheint erst so lange vor dem Treffer). Drache: Meteor-Schachbrett (`dragon_meteor_cell`, `dragon_burn_cell`). Hexen: Durchflug (`twins_strafe_fire/ice`, `twins_trail_fire/ice`, Formation `strafe`, Plan in `v2_strafe`).
**Zeitplan seit 28.11., alle Level:** Minibosse in Minute 5, 15, 25 (Waldwächter, Runenwächter, Dornenhüter); Hauptbosse in Minute 10, 20, 30 (zufällig Drache, Zwillingshexen oder Sumpfbehemoth), je 9 Fähigkeiten, freigeschaltet 3/6/9 nach Begegnung.
**Wald:** Der dritte Hauptboss erwacht ab Minute 30 im Tempelhof des Weltverlaufs ([[Level & Welten]]): `boss_schedule_step` überspringt seinen Slot (`dwp_owns_slot`) und pausiert während des Übergangs (`dwp_schedule_locked`). Der Wald schließt sich erst, wenn der Miniboss der Minute 25 gefallen ist (`dwp_gate_ready`).
- **Zeitplan im Code:** `global.boss_spawn_times` hat sechs Slots (300/600/900/1200/1500/1800 s); gerade Slots sind Minibosse, ungerade Hauptbosse (`boss_slot_main`, `boss_slot_mini_id`, `BOSS_SLOT_FINAL`). Ein Level kann eigene Zeiten mitbringen (`boss_times` in `level_definitions`, derzeit keines).
- **Freischaltung:** `boss_v2_schedule_count(Sekunden)` liest die Zeiten der Hauptboss-Slots: vor dem zweiten Hauptboss 3, vor dem dritten 6, danach 9 Fähigkeiten. `boss_v2_ability_count` nutzt das, außer der Testmodus oder ein Review-Szenario legt die Stufe fest (`global.boss_test.unlock`, [[Boss-Testmodus]]).
- **Angriffsursprung, Tempo, Strahlendichte (28.11.):** Anker `bv2_anchor` für Drachenstrahl und Giftatem, gekürzte Vorläufe und Pausen, dichterer Feuerstrahl; Werte und Begründung in [[Boss-Design]] H3.
- **Minibosse** (`scripts/boss_combat`, älterer Zustandsautomat `boss_step`, Gefahren auf `bv2`):
  - Rotation je Miniboss in `boss_mini_rotation`, Größe je Stufe in `boss_mini_config`. Runenwächter und Dornenhüter wechseln unter 50 % Leben in eine zweite Phase.
  - Waldwächter (Minute 5): Einzelgeschoss alle 1,6 s, Blitz- und Wurfzonen.
  - Runenwächter (Minute 15): Fächer, Blitz und **Sturmlauf** (`charge`: angekündigte Bahn `mini_charge`, 430 px; der Körper läuft die Bahn im Trefferfenster ab, danach 1,25 s Erholung); in Phase 2 dazu der Ring mit Sicherheitskeil.
  - Dornenhüter (Minute 25): **Dornenfolge** (`thorns`: zwei bis drei Ausbrüche, die dem Spieler nacheinander folgen), Fächer und **Dornenkäfig** (`cage`: Ring aus sieben Ausbrüchen mit einer Lücke um den Spieler, 0,8 s später die Mitte; sicher ist innen beim Ring und draußen bei der Mitte). Zonen `mini_thorns` mit der Dornenoptik des Weltverlaufs.
  - Eigene Modelle `spr_mini_sentinel|warden|thornkeeper` (3 Posen, in Spielgröße gebacken, unskaliert gezeichnet in `boss_large_draw`), abgeleitet aus `spr_fg_boss_golem` mit `tests/tools/bosses/build_minibosses.py` (eigene Palette je Miniboss, Dornen am Dornenhüter). Zwischenlösung bis zu eigener Grafik ([[Roadmap & Vertical Slice]] 9).
  - Leben (4.400 / 5.800 / 8.000 vor Zeitskalierung) sind neue, ungetestete Designwerte; die Schadenswerte sind unverändert und folgen der Zeitskalierung.
- **Leben × 6 (seit 07.12., Nutzer 06.12.):** `BOSS_HP_FACTOR` (6, `scripts/boss_combat`) multipliziert das Leben jedes Bosses in `boss_configure` (Minibosse) und `boss_v2_init` (Hauptbosse); Diener (`bv2_minion`) bleiben ([[Boss-Design]] H).

## Wichtige Dateien
- `scripts/boss_combat`: Zeitplan, Belohnung (Truhe, Orb, Talentpunkt, Ausrüstung), Minibosse, `boss_world_step`.
- `scripts/boss_framework_v2`: Katalog, Freischaltung beim Spawn, Skalierung, Zufallsauswahl (`boss_v2_pick`).
  - **Ein Ablauf für alle Hauptbosse (seit 01.12., Nutzerentscheidung 30.11.: der Drache ist ein Boss wie die anderen):** `boss_encounter_step` → `boss_encounter_flow` führt Uhr, Navigation, Aufholattacke, Ansage → Wirkung → Erholung, Phasenwechsel, Wahl der nächsten Attacke und Tod (`boss_v2_die`, `boss_v2_death_step`) für Drache, Zwillingshexen und Sumpfbehemoth. Dazu `boss_encounter_state`, `boss_encounter_timing` (Pausen je Art, Werte der früheren zwei Abläufe), `boss_encounter_phase` (Behemoth 70/40/10 %, sonst 75/50/25 %), `boss_encounter_rotation` (Reihenfolge je Art und Phase als Fähigkeiten 1–9, auf die freigeschalteten gekürzt), `boss_encounter_next` (erzwungene Attacke, Sequenz, Biss/Schweif des Drachen, sonst Reihenfolge), `boss_encounter_begin` / `boss_encounter_begin_key`, `boss_v2_key_index`, `boss_encounter_draw`. Nach einem Phasenwechsel beginnt jede Art ihre Reihenfolge von vorn.
- `scripts/boss_encounters_v2` (Hexen, Behemoth): nur noch die eigenen Teile, also Attacken (`bv2_encounter_attack_begin`, `bv2_encounter_release`), eigene Uhren (`bv2_encounter_tick`), Abbruch beim Platzwechsel (`bv2_encounter_break`), Formation und Bewegung (`bv2_encounter_move`).
- `scripts/dragon_encounter` und `scripts/dragon_boss` (Drache): nur noch die eigenen Teile, also Attacken (`dragon_encounter_begin`, `dragon_melee_try`), eigene Uhren (`dragon_encounter_tick`), Abbruch (`dragon_encounter_break`), Ansage, Zündung, Ende (`dragon_encounter_windup`, `_release`, `_finish`), Wellen, Zielen und Laufen (`dragon_encounter_move`), Blickseite und Teilemodell. Entfernt am 01.12.: `dragon_encounter_step`, `dragon_state`, `dragon_rotation`, `dragon_phase_for_hp`, `dragon_die`, `dragon_death_step` und die Hüllen `dragon_step`, `dragon_attack_begin`, `dragon_vfx_draw`; dazu `bv2_encounter_step`, `bv2_encounter_state`, `bv2_encounter_rotation`, `bv2_encounter_phase`, `boss_v2_dragon_rotation`.
- `scripts/dragon_parts` (seit 25.11.): Drache als Verbund aus Teilen. Körper ohne Kopf, Halsglieder mit Rückenstacheln entlang einer Kurve, Kopf geschlossen oder offen mit 32 vorberechneten Drehstufen. Der Kopf zielt auf den Spieler, beim Feueratem sitzt das Maul exakt auf dem Ursprung des Strahls, beim Biss stößt der Kopf in den angekündigten Sektor. Kopf und Hals sind Trefferformen derselben Einheit (`dragon_parts_distance` in `combat_body_distance`, `boss_parts_collide` für Projektile): eine Lebensleiste, ein Flächentreffer zählt einmal.
  - Teile werden mit `tests/tools/bosses/build_dragon_parts.py` in Spielgröße gebacken (Sprites `spr_drg_*`, Daten `scripts/dragon_parts_data`). Ganze Posen (Stampfen, Sprung, Tod usw.) sind ebenfalls in Spielgröße gebacken (`spr_drg_full_*`).
  - Das frühere Skinning-Rig (`dragon_rig_*`) zeichnet den Drachen nicht mehr; `rig_draw_frame` nutzen weiter Hexen, Behemoth und die Spielfigur.
- **Figuren seit 29.11. (Nutzerauftrag):** Feuerhexe, Eishexe und Sumpfbehemoth sind die Entwürfe von Codex (`FirstGame_ArtPack/bosses/directional_2026-11/`), in acht gezeichneten Richtungen: Sprites `spr_boss_<fire|ice|behemoth>_<aktion>_<richtung>`, Import `tests/tools/bosses/import_boss_models.py`.
  - Aktionen: Hexen `fly`, `fast`, `charge`, `cast`, `hurt`, `phase`, `death`; Behemoth `idle`, `walk`, `spore_charge`, `spore`, `slam_charge`, `slam`, `hurt`, `phase`, `death` (Sporenangriffe für spit, breath, bloom, summon; Prankenhieb für stomp, roots, wave: `bv2_spore_animation`).
  - `bv2_actor_animation` wählt Aktion und Fortschritt, `bv2_actor_draw` die Richtung zum Spieler (`bv2_facing_angle`, auf 45° gerastet, beim Sterben eingefroren) und zeichnet 1:1 ohne Spiegeln und ohne Rig. Hand der Hexen (`bv2_twins_origin`) und Maul des Behemoth (`bv2_behemoth_mouth`) folgen der Richtung.
  - Größe: Hexen etwa 128 px (1:1), Behemoth etwa 330 px, in ganzen Pixeln verdoppelt (die Lieferung zeigt ihn nur etwa 170 px groß); Trefferflächen unverändert.
  - Entfernt: alte Körper `spr_bv2_<fire|ice|behemoth>_*`, gebackene `spr_bv2b_*`, Rig der Hexen und des Behemoth (`bv2_rig_*`, `rig_bones_scaled`), `build_boss_baked.py`. Effekte `spr_bv2_<twins|swamp>_fx_*`, Brut und Geschosse bleiben (`import_boss_v2_art.py` legt nur noch sie an).
- **Drache seit 29.11. grün** (Nutzerentscheidung; seit 03.12. nicht mehr geschützt, darf überarbeitet oder ersetzt werden, K46): Modell aus Teilen unverändert, Farben nach Codex' grüner Variante (`tests/tools/bosses/recolor_dragon.py`; `build_dragon_parts.py` färbt beim Schreiben um, die Originale bleiben).
- **Effekte der Bosse seit 04.12. (K46 Rest):** Geschosse aller Bosse fliegen als Flug des Technikbuchs (`boss_hazards_draw` in `scripts/boss_combat`, Element aus der Art), Schläge und bleibende Flächen nutzen Einschlag und Fläche von Codex ([[Telegraphs & Gefahrenflächen]], [[Techniken & Farben]] 5.5). Aufnahme je Boss: `record_scene.py techfoe --boss behemoth|twins --minute N`, Minibosse `techmini`.
- `scripts/boss_hazards_v2` und `scripts/attack_telegraph`: gemeinsame Gefahren aller Bosse und Minibosse, eine Uhr `v2_clock` je Boss; `scripts/hazard_looks` (seit 27.11.): Ankündigung, aktive Darstellung und Zündung je Gefahrenart.
- `scripts/boss_choreo`: Muster, Schwenkstrahlen mit 2.600 px, Aufholattacken und die Eskalationsregel `bc_complex`.
  - Seit 26.11. choreografierte Sequenzen ([[Boss-Design]] H2): Daten in `bc_sequences`, Entscheidung über `bc_seq_decide`. Der Boss spielt nach je 2 regulären Angriffen eine Sequenz, als faire Pause dient `bc_owner_busy` plus `seq_gap`, nach der Sequenz ruht er `seq_rest` (`bc_seq_recovery`). Sequenzen hat bisher nur der Drache (`bc_sequences`); angebunden für alle Bosse in `boss_encounter_next`. Die Testanzeige zeigt „Sequenz Name n/m“, das Review-Szenario-Feld `sequence` erzwingt eine Sequenz.
  - Bewegungsidentität von Hexen und Behemoth beim Aufladen und Einschlag: `bv2_motion_offset` in `scripts/boss_encounters_v2`. Das ist nur Darstellung.
- Objekt: `ObjectBossMonster`. Regeln: [[Boss-Design]] und [[Kampf & Begegnungen]] (verbindlich). Test: `tests/boss_harness.gml`.

- **Seit 26.11. (Phase 2A/2B):**
  - Druck nach Entfernung (`bc_pressure`, schnellere Annäherung, kürzere Erholung, Aufholen nach 1,2 s, Abklingzeit 9 s, Fern-Pool des Drachen).
  - Spielfeldweites Schachbrett (Hexen 3, Drache 3, komplexe Varianten).
  - Kontrahierende Feuerringe (Drache 8, komplex).
  - Feueratem als Strom mit Aufladung und Ausholbewegung (`dragon_parts_breath_offset`).
  - Details: [[Telegraphs & Gefahrenflächen]], Regeln [[Boss-Design]] A2/A3.

- **Bossbelohnung seit 28.11.:** `boss_reward_once` ruft `element_boss_burst`: Der Boss zerfällt in große Elementarpartikel, die im Bogen herausfliegen und eingesammelt werden ([[Elemente]]). Truhe, Magnetkugel, Talentpunkt und Ausrüstung bleiben.

- **Mireheart ist der Sumpfbehemoth (seit 29.11., Nutzerentscheidung):** 72 Sprites `spr_boss_mireheart_<aktion>_<richtung>`; die frühere Figur `spr_boss_behemoth_*` ist gelöscht (Quellen bleiben im ArtPack).
  - Import: `python tests/tools/bosses/import_boss_models.py --only mireheart` aus `FirstGame_ArtPack/bosses/full_action_atlas_drafts_2026-11/mireheart/` (Pose-, Lauf-, Sporen- und Prankenbogen). Das Werkzeug entfernt den roten Rand der Freistellung und verdoppelt in ganzen Pixeln auf etwa 250 px Höhe (rund dreifache Höhe der Samurai, wie im Entwurf).
  - Posen: Ruhe, Lauf (4 Bilder), Sporen laden / speien, Pranke heben / schlagen (aus dem Prankenbogen), Zucken (Treffer), Brüllen (Phase), Hocke und Flachliegen (Tod).
  - Körper- und Berührungsradius folgen der kleineren Figur (96 / 74 statt 130 / 100, Sichthöhe 250 statt 340; neue, ungetestete Werte).
- **Astrale Zwillingshexen (seit 29.11.):** 112 Sprites `spr_boss_astralice_*` / `spr_boss_astralfire_*` (Flug, Dash, Laden, Wirken, Treffer, Phase, Auflösung; acht Richtungen) aus `full_action_atlas_drafts_2026-11/eishexe|feuerhexe/`. Seit 30.11. die einzigen Hexenfiguren: die früheren Hexen `spr_boss_ice_*` / `spr_boss_fire_*` und der Umschalter `BV2_WITCH_ASTRAL` sind gelöscht (Nutzer). Die Lichtkörper leuchten über eine zweite, additive Zeichenlage. Die drei Geschoss-Bögen (`vfx/`: Eislanze, Feuerprojektil, Sporensamen) sind nicht importiert.
- **Alle Bosse ohne Marker (seit 30.11., Nutzerentscheidung):** Zwillingshexen, Sumpfbehemoth und Minibosse kündigen jede Attacke mit ihren eigenen Elementen an und zeigen die Fläche durch ihr Bild (`hz_auto_look`, `hz_act_auto`; Minibosse: Blitz mit springenden Funken und hellem Einschlag samt Licht, Wurf mit wachsendem Schatten, Ansturm mit Staub in der Bahn, Geschossfächer als Sammeln am Boss). Erste Fassung aus den Bausteinen des Drachen ([[Telegraphs & Gefahrenflächen]]).
- **Drachen-Effekte ohne Marker (seit 29.11., Konzepttafeln von Codex):** Für `dragon_*`-Gefahren entfielen zuerst der kräftige Unterbau, der helle Rand (seit 30.11. für alle entfernt) und die Randlinie der Warnung (`hz_pre_render`). Das Bild trägt die Fläche selbst (`scripts/hazard_looks`):
  - Feuer (Bogen, Ringe, Wirbel, brennende Felder): `hz_act_fire` mit verkohltem Boden, Glutbett (`hz_act_embers`), größeren Flammen in Stufen (`hz_act_flame`), Flammensaum an jeder Grenze, Strahlen aus dem Maul (`hz_act_streaks`); der Wirbel zusätzlich mit vier Flammenarmen (`hz_act_spiral`).
  - Magmaeruption und Meteor: `hz_act_magma` mit Eruption bei der Zündung (`hz_act_eruption`: weißglühender Kern, Flammenkrone, geschleuderte Brocken). Bodeneinschlag: Staubwelle mit glühenden Rissen und Flammen (`hz_act_shock_fire`).
  - Feuerstrahl: stärker wabernde Innenlagen, unregelmäßige Flammenzungen an den Kanten, vier Spiralstränge (`vfx_beam_fire_hd`, `vfx_beam_orbit` in `scripts/hazard_fx`).
  - Geschosse (`scripts/dragon_encounter`): Windklinge mit Strömungslinien und Laub (`vfx_wind_blade`), Void-Kugel und Void-Salve fliegen seit 04.12. als `flug` des Technikbuchs; ihre älteren per Code gezeichneten Bilder (`vfx_void_orb`, `vfx_void_bolt`) sind seit 06.12. entfernt ([[Effekt-Bestand]]).
  - Warnung: dünner Wärmeschleier mit wandernden Glutflecken (`hz_pre_heat`) statt einer gleichmäßig getönten Form.
- **Miniboss der Minute 25 im Wald:** erscheint seit 29.11. im Tempelhof, nicht mehr im Wald ([[Level & Welten]]).

## Drache: Korrekturen vom 29.11. (sechster Auftrag)
- `dragon_face_step` (`scripts/dragon_boss`): Seite folgt dem Spieler in jedem Zustand außer Ausholen, Wirkzeit, Phasenwechsel und Sturzflug; beim Wechsel beginnt der Kopf in der Ruhelage.
- Ein Platzwechsel beendet den Zustand der abgebrochenen Attacke (seit 01.12. `dragon_encounter_break`).
- `dragon_parts_step`: Blick −72° bis 78° statt −50° bis 60°, schnellere Rückkehr in die Ruhelage.
- `tests/tools/bosses/build_dragon_parts.py`: `NECK_BASE` (runder Halsansatz am Körper), `drop_specks` (keine Einzelpixel).
- Bilder: `dragon_mouth_gather` (Sammeln am Maul ohne Scheibe), `vfx_wind_spiral`, `dragon_wind_gust_draw` (`scripts/dragon_encounter`); `vfx_wind_blade` gibt es nicht mehr.

## Seit 30.11.
- **Zufällige Fähigkeiten je Lauf (Übergang):** `boss_v2_init` mischt `v2_order`; freigeschaltet sind die ersten `v2_unlocked` Einträge (`boss_v2_has`). Testmodus, Review-Szenarien und die Altmodus-Suiten behalten 1..9.
- **Geschosse:** Jedes Geschoss in `global.hostile_bullets` bekommt unter seinem Bild einen leuchtenden Hof mit Schweif und darüber einen hellen Rand (`hostile_bullet_glow`, `hostile_bullet_rim` in `scripts/boss_combat`), in der Lesbarkeitsebene.
- **Alte Hexen gelöscht:** 112 Sprites `spr_boss_fire_*` / `spr_boss_ice_*` und der Umschalter `BV2_WITCH_ASTRAL`.


## Drache seit 01.12.2026 (Nutzerauftrag, nur der Drache; [[Boss-Design]] B3b)
- `dragon_encounter_begin`: `enc_extra` verlängert den aktiven Zustand über die ganze Folge (der Drache steht), `enc_sweeps` (drei Durchgänge des Strahls), Meteorregen (`count`+12, Verzögerung 0,55 s), Magmaeruption in drei Runden, Feuerwirbel mit vier langsameren Ringen, Labyrinth (`bc_rect` mit Art `dragon_wall`) statt Meteor-Schachbrett, geteilter Atem mit `enc_stream` (Pixel sprudeln aus dem Maul über `fxp_flame_line`).
- `dragon_wave_plan`: Wellen von Void-Kugeln (16 bzw. 20 alle 0,5 s, jede dritte ein drehender Ring aus zwölf), Salven (10 alle 0,6 s), Flügelsturm (8 alle 0,7 s); `dragon_encounter_move` feuert sie und lässt den Kopf dem brennenden Strahl-Durchgang folgen.
- `dragon_enc_hazards`: Bodeneinschlag dreimal im Abstand von 1,5 s.
- Seit 02.12. (Nutzer, 3D-Effekte): Feuerwirbel in Phase 1 als drei wandernde Feuertornados, 8 s (`enc_twisters`, Gefahr `dragon_twister`, Bahnen in `dragon_twisters_move`); Magmaeruption mit Feuertornado, Bodeneinschlag als Erdwelle, fliegender Flammenatem (Bilder in `scripts/hazard_depth`, [[Telegraphs & Gefahrenflächen]]). Die Ankündigungen tragen die Drachen-Kennung jetzt wirklich (vorher ging sie in `telegraph_draw` verloren). Magmaeruption ab Phase 2 wieder als Meteor-Schachbrett (`bc_field_checker`, `bc_linger`), Feuerringe ab Phase 2 als sechs Ringe mit Breiten 110/46/46 px (`bc_closing_ring`), Labyrinth entfernt.
- **Ultimate-Kampf des Endbosses (seit 02.12.):** `scripts/dragon_ultimate`: `dult_timeline` (Schritte je Phase), `dult_next` (aus `boss_encounter_next`, vor Sequenzen und Rotation), `dult_step` (aus `boss_encounter_flow`: Abschneiden kombinierter Attacken, Flug der Zwischenphase, Enrage-Uhr), Kessel `dult_arena_start` / `dult_arena_step` / `dult_arena_draw` (`global.dult_cage`), Ansagen `dult_say` / `dult_banner_draw` (ObjectController Draw GUI), `dult_untargetable` (in `apply_attack_damage`), `dult_reset_all` (nach einem verlorenen Leben), Form einer Attacke über `bc_complex` (`ult.form`). Tornados bewegen sich über `twisters_all` unabhängig von der laufenden Attacke. Aus mit `global.dult_off`. Film: `record_scene.py dragonult`.
- Bilder: `hz_act_fire_sea` und `hz_fire_pillar` (`scripts/hazard_looks`) auf jeder brennenden Fläche des Drachen; Ankündigung ohne Wärmeschleier, Rissnetz und Tönung (`_g.dragon` aus `bv2_hazard`, `hz_pre_core_flames` für Magma).
- Klänge: `dragon_roar` zu Beginn jeder Attacke, je Attacke ein eigener (`dragon_encounter_release`, `hz_look_activate` für die Wände).

## Geschriebene Kämpfe für Sumpfbehemoth und Zwillingshexen (seit 02.12.2026, [[Boss-Design]] E3)
- `scripts/dragon_ultimate`: `dult_enabled` gilt jetzt auch für `behemoth` und `twins` (der Drache weiter nur mit allen neun Fähigkeiten); `dult_timeline_for` wählt `dult_timeline` (Drache) oder `dult_timeline_kind` (Behemoth: Brodelnder Sumpf, Verfaulter Grund, Verfallsblüte, Moorgrab; Zwillinge: Zwei Flammen, Kreuzfeuer, Vereinigung, Ewige Zwillinge). Nicht freigeschaltete Attacken werden übersprungen; Kessel erst ab sechs Fähigkeiten, die Enrage nur mit allen neun.
- Kessel in den Farben des Bosses (`dult_arena_draw`, Feld `kind`): Moorgift beim Behemoth, eine Hälfte Feuer und eine Hälfte Eis bei den Zwillingen; Enrage „Moorgrab“ bzw. „Ewige Sonnenwende“.
- Haken: `boss_encounter_flow` ruft `dult_step` und `boss_encounter_next` `dult_next` für alle Bosse; das Abschneiden kombinierter Attacken (`cut`) leert nur beim Drachen die Bühne.
- Tests: Regression (Ablauf, Phasentitel, Kessel je Boss). Die Boss-Suite prüft die Grundabläufe weiter mit `dult_off` dort, wo sie Sequenzen misst.
- Glutwind (seit 02.12. abends): Über Bahn und Spur des Durchflugs der Zwillinge (ihr Schachbrett) weht der Glutwind des Feueratems, Feuer waagrecht, Frost senkrecht (`hzd_lane_wind`, [[Telegraphs & Gefahrenflächen]]).
- Offen (K34): Tiefe und Glutwind der übrigen Attacken von Behemoth und Zwillingen, Minibosse, Länge der Drachenattacken.

## Hydra (seit 07.12.2026, Teil 1 von 3: die Figur; [[Boss-Design]] E4)
- **Eigener Hauptboss** `hydra` (Art `hydra`), vom Agenten gezeichnet. Katalog in `boss_combat` (9.200 Leben vor × 6, erste Werte) und `boss_framework_v2` (`order_only`, `world:"schrein"`): nie per Zufall (`boss_v2_pick`), nur im Versunkenen Tempel in 3D (`hydra_world_ok` in `boss_spawn`). Als Endboss von Level 3 erst in Teil 3.
- **`scripts/hydra_boss`:** `hydra_config` (Becken, Wurzeln und Ruhelagen der fünf Hälse, drei leben anfangs), `hydra_init` (Becken am Boss-Punkt der Halle, `_b.hyd`, Trefferformen `_b.dp`, Kamera), `hydra_step` (Federn, Atmen, Drehstufe mit Hysterese `k.fr`, ein gezeigter Biss ohne Treffer alle 3,4 s: `hydra_pose_bite`, Platzhalter bis Teil 2; Tod: Hälse sinken), `hydra_curve`/`hydra_tube` (Hals als Röhre: kubische Kurve vom Wasser zum Kopf, 18 Ringe × 10 Seiten, ein Dreiecksstreifen), `hydra_layout` (Mäuler in der Welt, Trefferkreise an Kopf und Hals), `hydra_solid_draw`/`hydra_figure_draw` (Becken; Körper gedämpft unter der Wasserlinie, darüber eine Stufe dunkler als die Köpfe; Köpfe als Sprites mit Alphatest und Tiefe; dann je Hals von hinten nach vorn der Umriss ohne Tiefe und die Röhre mit `sh_hydra_neck`, so verschwindet das Halsende im Kopf und Biegungen werden nie schwarz; alles vor den Figuren), `hydra_glow_draw` (Augen und Kehlen nach dem Licht in der Elementfarbe, offenes Maul leuchtet), `hydra_focus` (Kamera), `hydra_test_place`.
- **Shader `sh_hydra_neck`:** Licht aus den zwei Sonnen des Modells in vier Bändern, Schuppenplatten und Bauchringe, Farben und Umriss aus `scripts/hydra_data`; unter der Wasserlinie verworfen.
- **Grafik:** `tests/tools/bosses/build_hydra.py` (Blender-Toon-Render → Pixel mit exakter Palette → Import, `--check`): `spr_hydra_body_idle|dive|death`, `spr_hydra_head_closed|open`, `spr_hydra_glow_closed|open` (je 32 Drehstufen), Daten `scripts/hydra_data` (Mäuler, Sonnen, Bänder, Farbrampen). Quelle `FirstGame_ArtPack/bosses/hydra_2026-12/` (`art_paths.HYDRA`).
  - `--form-a` im Blender-Aufruf rendert den breiteren Kopf für die ArtPack-Lieferung. `formstudien/elementkoepfe/` enthält sieben vollständige Elementfassungen, gemeinsame Glühmasken sowie die mit den eingebauten Köpfen übereinstimmenden Ansatzpunkte. Einbau im Spiel steht aus.
- **Haken im Ablauf:** `boss_v2_init` → `hydra_init`; `boss_encounter_step` → `hydra_step`; die Hydra hat noch keine Fähigkeiten (`abilities:[]`), der Ablauf überspringt Uhr, Navigation, Aufholen und Wahl der Attacke; `boss_encounter_draw` → `hydra_glow_draw`; `boss_v2_death_step` nimmt `hydra_config().death` (2,4 s); `boss_large_draw` (`scripts/atmosphere`) zeichnet sie nicht; `combat_body_distance` (ebenda) misst Treffer an ihren Formen in `dp.shapes`.
- **Tests:** Suite `world`, Fall `hydra` (Spawn im Becken, Köpfe, Trefferformen, Kamera, Biss ohne Schaden, nie per Zufall, Tod); Aufnahme `record_scene.py boss --boss hydra`.

- **Seit 03.12. (K33, Bot-Messung):** Lebenskurve der Hauptbosse `boss_v2_scaling` ab Minute 15 steiler ([1,35 1,9 3,6 6,5 10 14,5] je Fünf-Minuten-Stufe statt [… 2,5 3,4 4,5 5,8]); Minibosse der Minute 15 und 25 ×1,5 bzw. ×2,2 Leben (`boss_combat`, nicht im Altmodus); Waldwächter mit weniger Schaden (Schlag 30, Wurf 18, Geschoss 6, Berührung 10). Grund: `QA/data/balance-2026-12-03/README.md`.

## Abhängigkeiten
[[Boss-Testmodus]] · [[Spieler & Bewegung]] · [[Licht, Wetter & Effekte]] · [[Ausrüstung]] · [[Talente]]

## Bekannte Probleme
- Der Drache ist ab Minute 10 für Bots sehr schwer: 17 % bzw. 8 % Siege.
- Der Doppelstampfer des Behemoth trifft bedrohte Bots zu 79 %.
- **Seit 27.11. ein gemeinsamer Gefahrenpfad für alle Bosse und Minibosse** (Nutzerentscheidung, [[DECISIONS]]): Jede Attacke ist eine `bv2`-Gefahr auf der Uhr `v2_clock` ihres Bosses (auch Minibosse). Treffertest, Geometrie und Abklingen in `boss_hazards_v2`; Ankündigung, aktive Darstellung und Zündung (Ton, Licht) an einer Stelle in `scripts/hazard_looks`.
  - Drache: `dragon_enc_hazards` legt die Trefferflächen der laufenden Attacke an (Fächer, Biss, Schweif, Bodenschlag und Wirbel als wachsender Ring über `ring_fn`, Stampf- und Meteorzonen); Form, Vorwarnung, aktive Zeit, Trefferhöhe, Schaden und Takt (0,35 s) wie vorher. Der Boss behält Zustandsautomat, Körperanimation und Projektile.
  - Minibosse: Blitz- und Wurfzonen als `bv2_zone` (`mini_lightning`, `mini_lob`), die Ankündigung von Fächer und Ring als Gefahr ohne Treffer (`mini_cast`). Projektile aller Bosse bleiben in `hostile_bullets`.
  - Das Orakel der Boss-Suite liest nur noch `bv2` und die Projektile aller Bosse; der Drachen-Sonderzweig ist entfallen.
  - **27.11.:** Gezielte Fächer (Leere, Wind) mit gerader Projektilzahl (ab Minute 15) ließen die Zielposition frei; jetzt um eine halbe Teilung versetzt, abwechselnd je Welle (`dragon_encounter_bullets`). Das Orakel muss in diesen Fällen jetzt ausweichen (31–122 Bilder) bei 0 unsicheren Bildern. Die Salven-Bahnen (`enc_lanes`, nicht gezeichnet) folgen der echten Projektilzahl.
  - **27.11.:** Sequenzen neu zusammengestellt (`bc_sequences`): „Inferno“ ist keine Kopie von „Feuersturm“ mehr, Leere und Salve kommen in je zwei Sequenzen vor, Stampfen in fünf statt sieben; je Phase bleibt eine Sequenz aus den Fähigkeiten 1–3 für den Boss in Minute 5 ([[DECISIONS]]).

    | Fall | Projektile im Blick (max., Bilder) | Ausweichbewegung (Bilder) |
    |---|---|---|
    | Wind P1 / P3 | 12 / 16, je 343 | 41 / 0 |
    | Leere P1 / P3 | 12 / 16, je 348 | 0 / 0 |
    | Salve P1 / P3 | 17 / 16, je 356 | 116 / 54 |

  - Offen: Bei Leere und bei Wind in Phase 3 kreuzt keine Flugbahn die stillstehende Testfigur, obwohl die Fächer auf sie zielen sollten ([[Bugs & Ideen]]).
  - Langfristig sollten diese Angriffe auf `bv2`-Gefahren umziehen, damit es nur einen Treffer- und Warnpfad gibt ([[Bugs & Ideen]]).
