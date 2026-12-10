---
tags: [system, bosse, generiert]
updated: 2026-12-10
---
# Bosskatalog

Erzeugt aus dem Code mit `python tests/tools/write_boss_catalog.py`; nicht von Hand ändern. Regeln und Begründungen: [[Boss-Design]], Aufbau des Systems: [[Bosse]].

## Gemeinsame Regeln
- **Zeitplan (alle Level):** Minibosse in Minute 5, 15, 25; Hauptbosse in Minute 10, 20, 30. Der Kampf beginnt bei der Begegnung.
- **Reihenfolge der Hauptbosse:** fest in Wald und Tempel: Sumpfbehemoth, Die Zwillingshexen, Aschenfluegel; im Versunkenen Tempel: Sumpfbehemoth, Die Zwillingshexen, Die Hydra. In Sumpf und Aschenfrost-Ruinen zufällig.
- **Fähigkeiten:** Jeder Hauptboss hat neun, die Hydra acht. Der erste Hauptboss eines Runs nutzt drei davon, der zweite sechs, der dritte alle; welche, zieht er je Run zufällig (Übergang seit 30.11., im Testmodus fest 1–3 bzw. 1–6). Drache und Hydra spielen als Endboss einen geschriebenen Kampf mit allen Fähigkeiten.
- **Treffer:** Es gibt keine Trefferhöhen. Flächen am Boden treffen, wenn die Füße darin stehen; fliegende Geschosse (alle als Perle des Kugelhagels) treffen einen kleinen Kern in der Körpermitte, danach 0,5 s keine weiteren Geschosse. Schutz geben sonst nur die Ausweichrolle und der Beginn eines Slides.
- **Warnung und Wirkung:** Warnungen sind blass, die Phase, die Schaden macht, ist kräftig und hat einen hellen Rand.
- Alle Zahlen sind Grundwerte vor der Skalierung nach Spielzeit. Zeiten in Sekunden.

## Sumpfbehemoth (`behemoth`)

Grundleben 9.200. Im Wald: Minute 10.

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

Grundleben 13.000. Im Wald: Minute 20.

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

## Aschenfluegel (`storm_warden`)

Grundleben 9.200. Im Wald: Minute 30.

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

## Die Hydra (`hydra`)

Grundleben 9.200. Nur im Versunkenen Tempel: Minute 30.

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

## Minibosse

| Minute | Miniboss | ID | Grundleben |
|---|---|---|---|
| 5 | Waldwaechter | `mini_sentinel` | 4.400 |
| 15 | Runenwaechter | `mini_warden` | 5.800 |
| 25 | Dornenhueter | `mini_thornkeeper` | 8.000 |

Die Minibosse haben eigene Angriffssätze (`boss_mini_rotation` in `scripts/boss_combat`), keine neun Fähigkeiten.
