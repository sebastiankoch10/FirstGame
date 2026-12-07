---
tags: [system, klassen]
updated: 2026-12-07
---
# Klassen & Startwaffen

## Zweck
Drei Klassen mit eigener automatischer Startwaffe: Held (`Sword`, bis 03.12. Schwertmeister), Arkanistin (`Mage`), Waldläufer (`Ranger`); Anzeigenamen in `menu_labels` (`scripts/gameplay`). Die Startwaffe belegt keinen Zauberslot.

## Wichtige Dateien
- `scripts/reset_round`: Basiswerte (Schwert 120 HP / Tempo 3,2 / Power 2; Magierin 70 / 2,8 / 4; Waldläufer 82 / 4,2 / 1).
- `scripts/gameplay`: `weapon_definition`, `weapon_auto_step`.
- `scripts/attack_timeline` (seit 25.11.): Zeitachsen der Startwaffen (`atl_definitions`, `atl_get`, `atl_due`, `atl_time`). Schwertkette `sword_chain`, Kombostufen `mage_1`…`mage_4`, `ranger_light|heavy|finisher`.
- `scripts/master_combat`: Schwertkette aus 3 Hieben, läuft als Zeitachse `sword_chain` auf `sword_combo_clock` (Cursor `sword_combo_event`); die Körperpose kommt aus dem Bogen des Hits (`player_attack_frame`) oder dem Angriffsfortschritt (`ObjectPlayer` Step, [[Charaktergrafik]]). `ObjectSwordHitbox`. Talent-Hooks: Druckwelle, Rundumhieb, Sturmangriff, Heilung. Hiebe seit 25.11. als Pixel-Halbmond (`vfx_slash_draw`, `vfx_slash_strip`) statt gestreckter `spr_master_slash_*`; Seltenheit der Waffe färbt den Rand.
- `scripts/class_weapons`:
  - Auto-Hits von Arkanistin und Waldläufer: `class_move_release` (Hit 1–9). Die festen Abfolgen von 4 bzw. 12 Schritten (Projektil → Bogen → Kreis → Sternenorb; 1,1,3,…,5,1,1,Hagel) gehörten zum Altmodus und sind seit 05.12. gelöscht.
  - Klasseneffekte (`class_effects_*`), seit 25.11. als Pixel-Komposite: `vfx_arc_sweep` (Bogen), `vfx_magic_circle` (Kreis), `vfx_star_orb` und `vfx_class_burst` (Sternenorb, Detonation), `vfx_arrow_fall`/`vfx_arrow_hit` (Hagel). Schüsse der Klassenwaffen über `class_shot_draw` (seit 06.12., vorher `class_fx_sprite`): der Bolzen der Arkanistin ist der `flug` des Technikbuchs in Arkan (Stufe 1), der Pfeil des Waldläufers bleibt per Code (`vfx_arrow_shot`), bis der Pfeil von Codex da ist.
  - Auto-Hit → Zeitachse über `class_move_timeline` (Stufe, Körperdauer, Auslösezeitpunkt)
- **Auto-Hits 1–6 (seit 29.11., zweite Fassung):** Jede Klasse startet mit Hit 1; die großen Talentknoten geben Hit 2–3 und 4–6 ([[Talente]]). Namen und Kurztexte: `weapon_moves(Klasse)`.
  - Schwertmeister und Samurai: eine Kette spielt die freien Hits 1–3 (`sword_chain_limit`); mit dem zweiten Knoten spielen die folgenden Ketten 4–6 (`sword_chain_base` 3), bis Schaden sie zurücksetzt (`weapon_seq_abort` beendet die laufende Kette nach dem aktuellen Hieb). Zeitachse `sword_chain`. **Samurai seit 07.12.: keine Kette mehr**, siehe unten „Schwere Hiebe“ (`samurai_chain` und `master_chain_name` sind entfernt).
  - Arkanistin und Waldläufer: je Angriff ein Hit der Folge (`class_move_timeline`, `class_move_release`); im Altmodus weiter die alten Folgen aus 4 bzw. 12 Schritten (`class_weapon_release`).
  - Anzeige der Folge über den Plätzen im HUD (`hud_combo_draw`).
- **Samurai (seit 29.11.):** vierte Klasse, Nodachi (`weapon_definition`); seit 30.11. eigene Grundwerte (erste Werte, ungetestet; Schaden und Abklingzeit seit 07.12. 56 / 96): Schaden 20, Abklingzeit 48, Reichweite 136, Leben 104, Tempo 3,4 (Schwertmeister: 18 / 44 / 116 / 120 / 3,2). Ihre Bilder tragen die Hiebe schon; das Spiel zeichnet nur die breiten Hiebe zusätzlich (`hit.baked`).
- **Keine Waffenstufen (seit 28.11.):** Die Karten und `weapon_upgrade_*` sind entfernt, die Waffe bleibt auf dem Grundwert ([[Progression & Builds]]). `weapon_visual_tier` (`scripts/class_weapons`) liefert fest 1 und bleibt als Haken für einen neuen Waffenfortschritt; die Stufen 2 und 3 der Hieb- und Geschossbilder sind damit derzeit nicht erreichbar.
- Projektile laufen über `ObjectLightningball` (Stab und Pfeil).

- **Grundpfeile seit 26.11. neutral** (`vfx_arrow_shot`, `vfx_arrow_fall`, `vfx_arrow_hit`, silberne Stufen-Spur in `projectile_draw`).
- **Keine Zielmarken am Boden (seit 28.11.):** Sternenorb und Pfeilhagel zeigen nur noch Geschoss, Treffer und Einschlag; die Kegelwarnung des Magierbogens ist seit 26.11. entfernt.
- **Grafik-Overhaul (27.11.):** `vfx_star_orb` als durchscheinender Körper mit gegenläufigen Pixelringen, Spiralarmen und Kern (vorher flache Vollscheibe); Partikel aller Klasseneffekte über `fx_class_effect_particles` (Aufruf in `class_effects_step`), Projektilspuren `fx_projectile_trail` (Stab: Arkanfunken, Pfeil: nur ein feiner Luftstrich, G16), Speed-Lines beim Schwerthieb `fx_sword_swing` ([[Licht, Wetter & Effekte]]).

- **Element der großen Knoten (seit 28.11., je Knoten seit 29.11.):** Die aktive Elementarversion des Knotens, dem der gerade gespielte Hit gehört, verändert ihn (Glut, Frost, Sturm): Tempo und Schaden über `weapon_element_apply`, Treffereffekte über `weapon_element_hit` in `apply_attack_damage` ([[Elemente]]). Geschosse nehmen das Element des Hits, der beim Einschlag läuft.

## Seit 29.11. (sechster Auftrag)
- `vfx_slash_draw`: dünne Klingenspur statt gefüllter Sichel; Druckwelle `sword_wave` als lose Striche.

## Seit 30.11.
- **Kein Auto-Hit im Sprung** (`weapon_auto_step`): Im Steigen und Fallen beginnt kein neuer Hit; ein laufender Hieb oder Schuss läuft zu Ende, die Abklingzeit läuft weiter. Slide greift weiter an.
- **Schlagspur an der Reichweite** (`vfx_slash_reach` in `scripts/master_combat`): dünne helle Sichel auf dem echten Radius und Winkel des Treffers, auch bei Hieben, die die Figur selbst zeigt. Platzhalter bis zur Slash-Grafik des Nutzers.

## Seit 01.12. (K4, erste Werte)
- `weapon_definition` (`scripts/gameplay`) = Grundwerte aus `weapon_definition_base` plus Schaden und Abklingzeit aus `weapon_balance`: Schwert 25 / 44, Samurai 28 / 48, Waldläufer 8 / 18, Arkanistin 46 / 72 (vorher 18, 20, 6 und 25 / 96). Der Altmodus der Suiten behält die alten Werte. Grund und Messung: [[DECISIONS]], `QA/data/balance-2026-12-01/`.


## Seit 01.12.2026 (Nutzerauftrag)
- **Zielwahl:** `combat_nearest` (`scripts/gameplay`) nimmt einen Boss in Reichweite vor jedem näheren normalen Gegner (`boss_is_actor`; nicht im Altmodus). Gilt für Auto-Hits, automatische Fähigkeiten und Begleiter.
- **Angriffe in Rolle und Slide:** Die Kette läuft weiter; ist die Figur in Rolle, Slide oder Luft, zeichnet die Engine den Hieb selbst (`hit.baked` in `master_sword_step`).
- **Eigene Optik je Auto-Hit:** `auto_hit_flourish` / `auto_hit_flourish_fx` / `vfx_auto_hit_draw` (`scripts/master_combat`; Arten `hit_*` in `global.class_effects`, gezeichnet in `class_effects_draw`, auch in der Vorschau des Talentfensters). Samurai 2–6, Schwertmeister 4–6, Arkanistin 5, Waldläufer 2, 3, 5, 6.
- **Zahlen der Fernkampf-Hits** stehen in `weapon_move_numbers` (`scripts/class_weapons`); `class_move_release` feuert mit ihnen, das Talentfenster zeigt sie (`talent_hit_detail`).

## Seit 02.12.2026 (Nutzerauftrag): Hits 7–9
- Mit dem vierten großen Knoten laufen die Auto-Hits bis 9 (Schleife 7-8-9). Nahkampf: `master_hit_shape` Hits 7–9 (Schwertmeister Doppelwelle, Kreuzhieb, Himmelsspalter; Samurai Iai, Kreuzschnitt, Mondsichel), Ketten 1–3, 4–6, 7–9 in `master_sword_start` (seit 07.12. nur noch Schwertmeister; die Samurai schlägt Einzelhiebe, `scripts/samurai_heavy`). Fernkampf: `weapon_move_numbers` und `class_move_release` (Arkanistin Sternenlanze, Doppelnova, Kometenfall; Waldläufer Durchschuss, Neunerfächer, Sternenpfeil), `class_move_timeline`. Namen in `weapon_moves`, Aussehen vorerst aus den Hits 4–6 (`auto_hit_flourish_fx`). Werte erste Werte. Katalog: [[Klassen]] 3.

## Seit 03.12.2026 (Nutzerauftrag): Effekte von Codex
- **`scripts/attack_fx`:** die Effekt-Bögen von Codex (`FirstGame_ArtPack/vfx/attacken_2026-12/`) als Sprites `spr_fx_atk_<klasse>_<hit1–9|dis|flaw>`, je 24 Bilder (Zeile = Element neutral, Feuer, Eis, Blitz; sechs Zeitstände). `attack_fx_table` legt je Hit fest, wie der Effekt steht (`ground` am Boden in Angriffsrichtung gedreht, `side` seitlich gespiegelt und bis 35° geneigt, `round` fest am Ort), wo (`self` mit Vorversatz, `target` am Ziel) und wie lange.
- **Einbau:** `auto_hit_flourish_fx` (`scripts/master_combat`) liefert zuerst den Codex-Effekt (Art `hit_codex`, gezeichnet von `attack_fx_draw` in `class_effects_draw`, auch in der Talentvorschau); die früheren Platzhalter `hit_*` bleiben nur für Hits ohne brauchbaren Bogen (Arkanistin 9, Waldläufer 4). Beim Nahkampf trägt der Bogen den Schlag (`hit.baked`, `hit.board`); die Schlagspur an der Reichweite (`vfx_slash_reach`, Platzhalter seit 30.11.), Funken am Bogen und Tempolinien (`fx_sword_swing`) entfallen dann (seit 03.12., Nutzer: „man soll nur die neuen sehen“). **Seit 03.12. spätabends für alle Klassen** (Nutzer: „alte Effekte weg, wenn sie mit neuen überlappen“): Effekte mit Bogen tragen `board` (`class_move_release` für Arkanistin und Waldläufer, `sword_wave` in `master_combat`); `class_effects_draw` und `fx_class_effect_particles` zeichnen dann weder Bogen, Zauberkreis, Pfeilregen noch Partikel (nur der Flug des Sterns bleibt), `class_fx_burst(..., quiet)` nur ein kleines weiches Licht statt Scheibe, Pixelringen und großem Licht, keine Verzerrung (`fx_shock`). Einfache Entladung mit Bogen (`combo_discharge`): ohne Verzerrung, `combo_field_draw` zeichnet `cx_storm`, `cx_wave`, `cx_iai`, `cx_rain` nicht. **Farbe der Waffen-Hits (seit 03.12., Nutzer):** Stahl ohne Element, sonst das Element des großen Knotens, dem der Hit gehört (`weapon_fx_color` in `scripts/weapon_elements`, Zeile des Bogens über `weapon_element`); gilt für Licht, Druckwelle `sword_wave` und den Stoß der Entladung (`combo_discharge`, Element von „Ladung“ bzw. „Hit 7–9“). Die Arkanistin behält ihre Farben. Entladung und Makellos-Entladung zeigen ihren Bogen über der gezeichneten Form (`attack_fx_discharge` in `combo_discharge`).
- **Farben (seit 03.12., K46):** `attack_fx_draw` färbt die Element-Zeilen (Feuer, Eis, Blitz) über die Rampe des Elements nach (`style_ramp_begin`, `sh_fx_ramp`, [[Licht, Wetter & Effekte]]); die neutrale Zeile bleibt wie gezeichnet.
- **Richtungen:** Die Bögen zeigen eine Richtung; `attack_fx_ground_matrix` dreht sie in der Bodenebene (entzerren, drehen, stauchen mit `ATTACK_FX_GROUND`), das ergibt jede Richtung.
- **Import:** `python tests/tools/vfx/import_attack_fx.py [--check|--sheet DIR|--only KLASSE]` (Zellen an den ruhigsten Linien geschnitten, Schleier entfernt, Größe je Hit, Ursprung am Ansatzpunkt; `--sheet` zeigt alle Bilder und die acht Richtungen).

## Seit 03.12.2026 (K33, Bot-Messung)
- `weapon_balance` (`scripts/gameplay`): Auto-Hit der Arkanistin 56 (vorher 46), des Waldläufers 11 (vorher 8); Grundleben (`reset_round`) Arkanistin 85, Waldläufer 95 (nicht im Altmodus). Die Fernkämpfer bestanden den Miniboss der Minute 5 in keinem Bot-Lauf (`QA/data/balance-2026-12-03/README.md`).

## Seit 07.12.2026 (Nutzerauftrag): schwere Hiebe der Samurai, kein Rückstoß
- **`scripts/samurai_heavy`:** Statt der Kette spielt jeder Auto-Angriff der Samurai einen schweren Hieb (`weapon_auto_step` → `heavy_auto_step`). `heavy_hit_table` (Posenlängen, gehaltene Pose, Schnitte, Stillstand, Taumeln je Hit), `heavy_shape` (Reichweite und Winkel über `master_hit_shape`), `heavy_seq_next` (1 bis höchster Hit, dann 1; `weapon_seq_break` setzt bei der Samurai immer auf 0), `heavy_start` / `heavy_step` / `heavy_sweep` / `heavy_strike` (Treffer, wenn der Kopf des Bands den Gegner erreicht; `global.rx_hit` für die Reaktionen; Abschluss 3/6/9 oder Konter ruft `spell_event_combo`). `weapon_balance`: Samurai 56 / 96 (freigegeben).
- **Band „Druckkamm“:** Sprites `spr_heavy_*` von Codex (Import `tests/tools/vfx/import_samurai_heavy.py`), Shader `sh_heavy_band` (Profil- und Verlaufszeilen, Ausfransen, Ränder mit Lauftextur, Rampe des Elements). Er nimmt den Abstand eines Pixels zur Mitte aus der Eckpunkt-Position (`v_vPos` minus `u_world`), nicht aus Texturkoordinaten: Der Runner gibt Texturkoordinaten von `draw_vertex_texture` nicht unverändert weiter (gemessen 07.12.: Werte über 40 kamen im Shader nie an). Effekte in `global.heavy_fx`, gealtert von `heavy_fx_age`, gezeichnet in `ObjectController` Draw_73 (`heavy_draw(false)` ferne Lage, `heavy_draw(true)` nahe Lagen und Mantel); im 2D-Level Bodenbild und Reif unter den Figuren (`heavy_ground_draw` aus `ObjectController` Draw). Kein Rand beim eigenen Ausholen (nur Gegner). Holt ein Gegner aus (`foe_heavy_winding`), zeichnen sich die Hiebe mit 45 % Deckkraft (`global.heavy_dim`). Element als Mantel: `heavy_mantle_draw`, Reif `heavy_frost_*`.
- **Konter:** `heavy_counter_until` (gesetzt von `foe_heavy_perfect`, [[Gegner & Spawns]]): Der nächste Hieb startet sofort, auch in der Abklingzeit, mit halbem Ausholen, ×1,5 Schaden (`HEAVY_COUNTER_MULT`) und als Abschluss.
- **Talentfenster:** `talent_hit_detail` zeigt für die Samurai Schaden, Reichweite, Art, Welle, Abschluss und die Folge; die Vorschau (`tv3_preview_step`) spielt Band und Funkeln mit eigener Effektliste.
- **Kein Rückstoß für alle Klassen:** `knockback` aus `combat_config`, die Stoßzeilen aus `hit_reaction` und der Stoß von `cx_titan` (`scripts/combo_charges`) sind entfernt. Schieben und Ziehen bleiben nur bei Fähigkeiten, die es im Text sagen.

## Abhängigkeiten
[[Spieler & Bewegung]] · [[Talente]] (Klassenbäume) · [[Ausrüstung]] (Waffenschaden %) · [[Licht, Wetter & Effekte]] · [[Progression & Level-up]] (Waffenkarten)

## Bekannte Probleme
- **Codex-Bögen ohne Freigabe:** Größe und Ansatzpunkt je Effekt sind nach Aufnahmen gesetzt, nicht künstlerisch abgenommen. Vier Bögen sind nicht eingebaut (kein transparenter Hintergrund oder ein ganzes Bild): Arkanistin Hit 9, Waldläufer Hit 4 und Entladung, Samurai Makellos.
- Die QA-Telemetrie braucht exakte Code-Anker in `class_weapons` und `master_combat` (siehe AGENTS.md).
