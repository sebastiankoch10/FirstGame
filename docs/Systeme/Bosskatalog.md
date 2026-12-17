---
tags: [system, bosse, generiert]
updated: 2026-12-17
---
# Bosskatalog

Erzeugt aus dem Code mit `python tests/tools/write_boss_catalog.py`; nicht von Hand ändern. Regeln und Begründungen: [[Boss-Design]], Aufbau des Systems: [[Bosse]].

## Gemeinsame Regeln
- **Zeitplan (alle Level):** Minibosse in Minute 5, 15, 25; Hauptbosse in Minute 10, 20, 30. Der Kampf beginnt bei der Begegnung.
- **Bossfolge:** je Level fest (Tabelle unten). Kein Boss kommt in einem Level zweimal vor, jeder ist in genau einem Level Endboss.
- **Fähigkeiten:** Jeder Hauptboss hat neun, die Hydra acht. Der erste Hauptboss eines Runs nutzt drei davon, der zweite sechs, der dritte alle; welche, zieht er je Run zufällig (Übergang seit 30.11., im Testmodus fest 1–3 bzw. 1–6). Drache und Hydra spielen als Endboss einen geschriebenen Kampf mit allen Fähigkeiten.
- **Treffer:** Es gibt keine Trefferhöhen. Flächen am Boden treffen, wenn die Füße darin stehen; fliegende Geschosse (alle als Perle des Kugelhagels) treffen einen kleinen Kern in der Körpermitte, danach 0,5 s keine weiteren Geschosse. Schutz geben sonst nur die Ausweichrolle und der Beginn eines Slides.
- **Warnung und Wirkung:** Warnungen sind blass, die Phase, die Schaden macht, ist kräftig und hat einen hellen Rand.
- Alle Zahlen sind Grundwerte vor der Skalierung nach Spielzeit. Zeiten in Sekunden.

## Bossfolge je Level

| Level | Minute 10 | Minute 20 | Minute 30 |
|---|---|---|---|
| 1 (Akt 1) | Sumpfbehemoth | Die Zwillingshexen | Aschenfluegel |
| 2 (Akt 1) | Die Zwillingshexen | Aschenfluegel | Die Seidenkoenigin |
| 3 (Akt 1) | Sumpfbehemoth | Die Seidenkoenigin | Die Hydra |
| 4 (Akt 2) | Aschenfluegel | Die Seidenkoenigin | Die Glasheilige |
| 5 (Akt 2) | Sumpfbehemoth | Die Glasheilige | Der Grabastronom |
| 6 (Akt 2) | Die Zwillingshexen | Der Grabastronom | Die Aschebraut |
| 7 (Akt 3) | Die Glasheilige | Die Aschebraut | Die Maskenprozession |
| 8 (Akt 3) | Der Grabastronom | Die Maskenprozession | Sumpfbehemoth |
| 9 (Akt 3) | Die Aschebraut | Die Maskenprozession | Die Zwillingshexen |

## Aschenfluegel (`storm_warden`)

Grundleben 9.200. Kommt vor in: Level 1 Minute 30, Level 2 Minute 20, Level 4 Minute 10.

| Nr. | Fähigkeit | Mechanik | Warnung | Wirkung | Grundschaden |
|---|---|---|---|---|---|
| 1 | Feuerstrahl | `beam` | 1,2 | 1 | 36 |
| 2 | Feuerbogen | `arc` | 1,3 | 0,7 | 32 |
| 3 | Magmaeruption | `stomp` | 1,05 | 0,55 | 64 |
| 4 | Meteoritenregen | `meteor` | 1,5 | 1,8 | 38 |
| 5 | Bodeneinschlag | `slam` | 1,3 | 1,1 | 42 |
| 6 | Fluegelsturm | `wind` | 0,9 | 1,7 | 14 |
| 7 | Void-orbs | `void` | 0,8 | 1,6 | 24 |
| 8 | Feuerwirbel | `vortex` | 1,45 | 1,6 | 32 |
| 9 | Void-salven | `volley` | 0,65 | 1,7 | 20 |

Ab Phase 3 sind die Warnungen von Feuerstrahl, Feuerbogen und Feuerschwenk 12 % kürzer. Ab Phase 2 wird die Magmaeruption zum Meteor-Schachbrett: Meteore fallen schräg auf eine Farbe des Bretts, der Einschlag trifft voll, danach brennen die Felder 0,8 s (ein Treffer alle 0,4 s mit 30 % des Einschlags); die zweite Farbe folgt 1,6 s nach dem ersten Einschlag.

## Die Seidenkoenigin (`silk`)

Grundleben 9.200. Kommt vor in: Level 2 Minute 30, Level 3 Minute 20, Level 4 Minute 20. Die Wirkung bezeichnet die aktive Körperphase. Einzelne Bahnen können länger bestehen.

| Nr. | Fähigkeit | Mechanik | Warnung | Wirkung | Grundschaden |
|---|---|---|---|---|---|
| 1 | Fadenschnitt | `silk_cut` | 1,25 | 1,3 | 36 |
| 2 | Doppelstich | `silk_fang` | 1,05 | 1,1 | 32 |
| 3 | Kronensprung | `silk_jump` | 1,55 | 0,65 | 42 |
| 4 | Perlenfaecher | `silk_pearl` | 1,1 | 1,25 | 20 |
| 5 | Webstuhl | `silk_loom` | 1,4 | 1,75 | 36 |
| 6 | Rueckstich | `silk_back` | 1,55 | 0,55 | 32 |
| 7 | Pendelkokon | `silk_swing` | 1,25 | 2,4 | 64 |
| 8 | Schleiersaum | `silk_veil` | 1,4 | 1,65 | 32 |
| 9 | Kronennetz | `silk_crown` | 1,55 | 3,8 | 36 |

## Die Hydra (`hydra`)

Grundleben 9.200. Kommt vor in: Level 3 Minute 30.

| Nr. | Fähigkeit | Mechanik | Warnung | Wirkung | Grundschaden |
|---|---|---|---|---|---|
| 1 | Kopfreihe | `row` | 1,8 | 0,22 | 38 |
| 2 | Ringwelle | `wave` | 1,9 | 1,15 | 42 |
| 3 | Geysir | `geyser` | 2 | 0,45 | 42 |
| 4 | Kreuzatem | `cross` | 1,7 | 0,8 | 36 |
| 5 | Schachbrett der Tiefe | `checker` | 1,7 | 0,3 | 38 |
| 6 | Schwerer Biss | `bite` | 1,45 | 0,12 | 64 |
| 7 | Nebel der Dunkelheit | `mist` | 1,3 | 1,6 | 14 |
| 8 | Steigende Flut | `flood` | 1,4 | 4,1 | 14 |

Keine Markierungen am Boden: Jede Mechanik ist ein Körper in der Welt (Wasser, Eis, Blitz, Dunkelheit). Die Flut schadet je Berührung, der Nebel je Takt. Geschriebener Kampf (`hydra_timeline`): Phasen bei 70 und 35 %, Kombinationen, Zwischenphase „Sturmflut“, schrumpfende Arena und Enrage („Ertrinkender Saal“) nach 150 s der letzten Phase. Regeln: [[Boss-Design]] E4.

## Die Glasheilige (`glass`)

Grundleben 9.200. Kommt vor in: Level 4 Minute 30, Level 5 Minute 20, Level 7 Minute 10. Die Wirkung bezeichnet die aktive Körperphase. Einzelne Bahnen können länger bestehen.

| Nr. | Fähigkeit | Mechanik | Warnung | Wirkung | Grundschaden |
|---|---|---|---|---|---|
| 1 | Prisma | `glass_prism` | 1,3 | 0,55 | 36 |
| 2 | Fluegelschlag | `glass_wing` | 1,1 | 1,3 | 20 |
| 3 | Fensterrose | `glass_rose` | 1,5 | 1,7 | 32 |
| 4 | Brechung | `glass_split` | 1,2 | 1,5 | 36 |
| 5 | Scherbenfall | `glass_rain` | 1,35 | 1,9 | 38 |
| 6 | Spiegelgang | `glass_mirror` | 1,5 | 2 | 36 |
| 7 | Sonnenkranz | `glass_halo` | 1,25 | 2,2 | 32 |
| 8 | Bleifenster | `glass_gate` | 1,4 | 1,9 | 32 |
| 9 | Morgenlicht | `glass_dawn` | 1,6 | 3 | 36 |

## Der Grabastronom (`grave`)

Grundleben 9.200. Kommt vor in: Level 5 Minute 30, Level 6 Minute 20, Level 8 Minute 10. Die Wirkung bezeichnet die aktive Körperphase. Einzelne Bahnen können länger bestehen.

| Nr. | Fähigkeit | Mechanik | Warnung | Wirkung | Grundschaden |
|---|---|---|---|---|---|
| 1 | Steinmond | `grave_moon` | 1,35 | 3,4 | 64 |
| 2 | Steinschleuder | `grave_sling` | 1,2 | 1,8 | 38 |
| 3 | Sternenstaub | `grave_star` | 1,1 | 1,2 | 20 |
| 4 | Polachse | `grave_axis` | 1,4 | 2,3 | 36 |
| 5 | Mondkrater | `grave_crater` | 1,5 | 1,65 | 42 |
| 6 | Doppelgestirn | `grave_twin` | 1,4 | 3,8 | 64 |
| 7 | Finsternis | `grave_eclipse` | 1,55 | 2,1 | 24 |
| 8 | Kometenschweif | `grave_tail` | 1,4 | 2,6 | 38 |
| 9 | Himmelssturz | `grave_fall` | 1,6 | 3,8 | 42 |

## Die Aschebraut (`ash`)

Grundleben 9.200. Kommt vor in: Level 6 Minute 30, Level 7 Minute 20, Level 9 Minute 10. Die Wirkung bezeichnet die aktive Körperphase. Einzelne Bahnen können länger bestehen.

| Nr. | Fähigkeit | Mechanik | Warnung | Wirkung | Grundschaden |
|---|---|---|---|---|---|
| 1 | Erster Schritt | `ash_step` | 1,3 | 1,3 | 32 |
| 2 | Pirouette | `ash_turn` | 1,3 | 1,7 | 32 |
| 3 | Rosenwurf | `ash_bloom` | 1,1 | 1,2 | 20 |
| 4 | Schleppe | `ash_train` | 1,5 | 2 | 36 |
| 5 | Walzerschritt | `ash_waltz` | 1,4 | 2,4 | 32 |
| 6 | Kohleregen | `ash_coal` | 1,4 | 2,2 | 38 |
| 7 | Glutkuss | `ash_kiss` | 1,25 | 2,1 | 24 |
| 8 | Flammenband | `ash_ribbon` | 1,5 | 2,8 | 32 |
| 9 | Letzter Schwur | `ash_vow` | 1,7 | 3,8 | 42 |

## Die Maskenprozession (`masks`)

Grundleben 9.200. Kommt vor in: Level 7 Minute 30, Level 8 Minute 20, Level 9 Minute 20. Die Wirkung bezeichnet die aktive Körperphase. Einzelne Bahnen können länger bestehen.

| Nr. | Fähigkeit | Mechanik | Warnung | Wirkung | Grundschaden |
|---|---|---|---|---|---|
| 1 | Trauerzug | `masks_tear` | 1,4 | 1,8 | 38 |
| 2 | Goldurteil | `masks_gold` | 1,25 | 0,9 | 36 |
| 3 | Klageschrei | `masks_cry` | 1,35 | 1,8 | 32 |
| 4 | Totenlied | `masks_dirge` | 1,1 | 1,25 | 20 |
| 5 | Thronsaal | `masks_court` | 1,45 | 2,3 | 36 |
| 6 | Echo | `masks_echo` | 1,45 | 2,4 | 24 |
| 7 | Klageband | `masks_chain` | 1,45 | 2 | 32 |
| 8 | Richterspruch | `masks_law` | 1,5 | 2,4 | 64 |
| 9 | Dreiklang | `masks_three` | 1,6 | 4,2 | 32 |

## Sumpfbehemoth (`behemoth`)

Grundleben 9.200. Kommt vor in: Level 1 Minute 10, Level 3 Minute 10, Level 5 Minute 10, Level 8 Minute 30.

| Nr. | Fähigkeit | Mechanik | Warnung | Wirkung | Grundschaden |
|---|---|---|---|---|---|
| 1 | Giftgespucke | `poison_spit` | 0,7 | 1 | 18 |
| 2 | Saeurepfuetzen | `acid_pools` | 1,1 | 1,5 | 8 |
| 3 | Packende Wurzeln | `grasping_roots` | 1,1 | 0,55 | 17 |
| 4 | Pilzexplosion | `growing_mushrooms` | 1,45 | 3 | 27 |
| 5 | Sumpfstampfer | `ground_shockwave` | 1,4 | 1,5 | 34 |
| 6 | Sumpfbrut | `bounded_brood` | 1,3 | 1,1 | 0 |
| 7 | Giftatem | `poison_breath` | 1,35 | 1,9 | 18 |
| 8 | Sumpfwelle | `travelling_mud_wave` | 1,3 | 2 | 28 |
| 9 | Verfallsbluete | `decay_bloom` | 1,65 | 4,1 | 30 |

## Die Zwillingshexen (`twins`)

Grundleben 13.000. Kommt vor in: Level 1 Minute 20, Level 2 Minute 10, Level 6 Minute 10, Level 9 Minute 30.

| Nr. | Fähigkeit | Mechanik | Warnung | Wirkung | Grundschaden |
|---|---|---|---|---|---|
| 1 | Doppelte Geschosssalve | `dual_salvo` | 0,55 | 1,1 | 14 |
| 2 | Rotierender Feuer-Eis-Ring | `element_ring` | 1,2 | 2,4 | 22 |
| 3 | Meteoriten und Eissplitterregen | `paired_rain` | 1,4 | 1,8 | 25 |
| 4 | Verbindungsstrahl | `moving_link` | 1,3 | 2,7 | 22 |
| 5 | Dualer Spiralwirbel | `counter_spirals` | 1,5 | 2,7 | 24 |
| 6 | Kreuzschlag-Strahlen | `cross_beams` | 1,4 | 2 | 28 |
| 7 | Brennender Froststoss | `burning_frost` | 1,5 | 2,5 | 36 |
| 8 | Vereinigte Zonenflut | `paired_flood` | 1,45 | 3 | 22 |
| 9 | Duale Nova | `three_stage_nova` | 1,6 | 3,1 | 40 |

Ab Phase 2 wird Fähigkeit 3 zum Durchflug: Die Hexen fliegen in 0,14 s durch Zeilen (Feuer) und Spalten (Eis) des Bretts. Jede Bahn erscheint 0,75 s vorher und bleibt 1,5 s liegen (40 % des Schadens je Treffer). Die vier Felder diagonal zum Startfeld des Spielers bleiben frei.

## Minibosse

| Minute | Miniboss | ID | Grundleben |
|---|---|---|---|
| 5 | Waldwaechter | `mini_sentinel` | 4.400 |
| 15 | Runenwaechter | `mini_warden` | 5.800 |
| 25 | Dornenhueter | `mini_thornkeeper` | 8.000 |

Die Minibosse haben eigene Angriffssätze (`boss_mini_rotation` in `scripts/boss_combat`), keine neun Fähigkeiten.
