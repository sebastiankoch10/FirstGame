# Spielstand-Simulation: 48 Laeufe aus 8 Spielstaenden

## 1. Versuche, bis ein Level faellt

Median (kleinster-groesster Wert) der Versuche je Spielstand; "offen" = Obergrenze der Versuche erreicht.

| Regel                            | Klasse  | Bot         | Level 1      |
|----------------------------------|---------|-------------|--------------|
| Talente alle, Ausruestung bleibt | Mage    | average     | -, offen 1/1 |
| Talente alle, Ausruestung bleibt | Mage    | experienced | -, offen 1/1 |
| Talente alle, Ausruestung bleibt | Ranger  | average     | -, offen 1/1 |
| Talente alle, Ausruestung bleibt | Ranger  | experienced | -, offen 1/1 |
| Talente alle, Ausruestung bleibt | Samurai | average     | -, offen 1/1 |
| Talente alle, Ausruestung bleibt | Samurai | experienced | -, offen 1/1 |
| Talente alle, Ausruestung bleibt | Sword   | average     | -, offen 1/1 |
| Talente alle, Ausruestung bleibt | Sword   | experienced | -, offen 1/1 |

## 2. Verlauf der Versuche

Je Versuch: Stand am Start (ausgegebene Talentpunkte, freie Auto-Hits, Ausruestungsteile) und Ergebnis. Median ueber die Spielstaende.

| Regel                            | Level | Klasse  | Versuch | n | Talente | Hits | Teile | Minuten | Stufe | Kills | Bosse | geschafft |
|----------------------------------|-------|---------|---------|---|---------|------|-------|---------|-------|-------|-------|-----------|
| Talente alle, Ausruestung bleibt | 1     | Mage    | 1       | 2 | 0       | 1    | 0     | 6.5     | 7     | 519   | 0     | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Mage    | 2       | 2 | 0       | 1    | 0     | 4.2     | 6     | 468   | 0     | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Mage    | 3       | 2 | 0       | 1    | 0     | 3.6     | 6     | 527   | 0     | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Mage    | 4       | 2 | 0       | 1    | 0     | 3.5     | 6     | 503   | 0     | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Mage    | 5       | 2 | 0       | 1    | 1     | 3.2     | 6     | 324   | 0     | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Mage    | 6       | 2 | 0       | 1    | 1     | 4.0     | 6     | 432   | 0     | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Ranger  | 1       | 2 | 0       | 1    | 0     | 5.2     | 8     | 1084  | 0     | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Ranger  | 2       | 2 | 0       | 1    | 0     | 4.5     | 6     | 581   | 0     | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Ranger  | 3       | 2 | 0       | 1    | 1     | 4.2     | 8     | 635   | 0     | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Ranger  | 4       | 2 | 0       | 1    | 1     | 5.5     | 8     | 1038  | 0     | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Ranger  | 5       | 2 | 0       | 1    | 2     | 8.4     | 12    | 2074  | 0     | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Ranger  | 6       | 2 | 1       | 1    | 2     | 4.5     | 8     | 770   | 0     | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Samurai | 1       | 2 | 0       | 1    | 0     | 11.9    | 26    | 3820  | 0     | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Samurai | 2       | 2 | 0       | 1    | 4     | 10.0    | 22    | 2692  | 1     | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Samurai | 3       | 2 | 2       | 1    | 6     | 21.3    | 53    | 14246 | 3     | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Samurai | 4       | 2 | 2       | 2    | 7     | 18.2    | 52    | 16464 | 2     | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Samurai | 5       | 2 | 6       | 4    | 7     | 13.8    | 40    | 10380 | 2     | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Samurai | 6       | 2 | 9       | 4    | 7     | 21.7    | 59    | 17619 | 3     | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Sword   | 1       | 2 | 0       | 1    | 0     | 15.7    | 31    | 5214  | 1     | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Sword   | 2       | 2 | 0       | 1    | 6     | 11.3    | 26    | 3720  | 1     | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Sword   | 3       | 2 | 2       | 2    | 6     | 12.0    | 28    | 4038  | 1     | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Sword   | 4       | 2 | 4       | 2    | 6     | 18.2    | 46    | 9266  | 2     | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Sword   | 5       | 2 | 4       | 3    | 7     | 31.1    | 80    | 24730 | 5     | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Sword   | 6       | 2 | 7       | 4    | 7     | 31.0    | 86    | 28282 | 5     | 0/2       |

## 3. Wo die Laeufe enden

| Regel                            | Level | Klasse  | 0-5 | 5-10 | 10-15 | 15-20 | 20-25 | 25-30 | 30+ | geschafft |
|----------------------------------|-------|---------|-----|------|-------|-------|-------|-------|-----|-----------|
| Talente alle, Ausruestung bleibt | 1     | Mage    | 10  | 2    | 0     | 0     | 0     | 0     | 0   | 0         |
| Talente alle, Ausruestung bleibt | 1     | Ranger  | 8   | 3    | 1     | 0     | 0     | 0     | 0   | 0         |
| Talente alle, Ausruestung bleibt | 1     | Samurai | 0   | 3    | 5     | 0     | 1     | 0     | 3   | 0         |
| Talente alle, Ausruestung bleibt | 1     | Sword   | 0   | 0    | 5     | 2     | 1     | 0     | 4   | 0         |

Woran die Laeufe scheitern (Quelle des toedlichen Treffers):

- Talente alle, Ausruestung bleibt, Level 1: Flaeche der Waldfee 9, Flaechen von Fee/Irrwisch (alte Messung) 9, Nahkampf der Horde 7, Boss storm_warden 7, Boss mini_sentinel 4, Boss behemoth 4, Spucke der Waldschlange 2, festgefahren 2, Boss twins 2, Flaeche des Irrwischs 1, Boss mini_warden 1

Erlittener Schaden nach Quelle (Anteil am gesamten erlittenen Schaden):

| Quelle                                   | Anteil % |
|------------------------------------------|----------|
| Flaeche der Waldfee                      | 20.4     |
| Boss storm_warden                        | 15.1     |
| Spucke der Waldschlange                  | 12.2     |
| Boss twins                               | 10.1     |
| Flaechen von Fee/Irrwisch (alte Messung) | 9.7      |
| Boss behemoth                            | 9.3      |
| Nahkampf der Horde                       | 7.9      |
| Boss mini_sentinel                       | 5.9      |
| Boss mini_warden                         | 5.2      |
| Boss mini_thornkeeper                    | 1.9      |
| Angriff forest_wisp_elite                | 1.2      |
| Flaeche des Irrwischs                    | 1.0      |

## 4. Bosskaempfe

Verloren = der Lauf endete im Kampf (Tod, Stillstand oder Zeitgrenze). Bossleben am Start enthaelt die Skalierung mit der Spielzeit.

| Level | Boss             | Klasse  | Kaempfe | Siege | Dauer Sieg (s) | Dauer verloren (s) | Bossleben uebrig % | Bossleben Start |
|-------|------------------|---------|---------|-------|----------------|--------------------|--------------------|-----------------|
| 1     | behemoth         | Samurai | 8       | 4     | 57             | 77                 | 74                 | 12420           |
| 1     | behemoth         | Sword   | 12      | 6     | 113            | 107                | 62                 | 12420           |
| 1     | mini_sentinel    | Mage    | 2       | 0     | -              | 153                | 89                 | 5939            |
| 1     | mini_sentinel    | Ranger  | 4       | 0     | -              | 59                 | 86                 | 5940            |
| 1     | mini_sentinel    | Samurai | 12      | 9     | 185            | 123                | 30                 | 5940            |
| 1     | mini_sentinel    | Sword   | 12      | 12    | 162            | -                  | -                  | 5939            |
| 1     | mini_thornkeeper | Samurai | 3       | 3     | 35             | -                  | -                  | 22117           |
| 1     | mini_thornkeeper | Sword   | 4       | 4     | 46             | -                  | -                  | 22107           |
| 1     | mini_warden      | Samurai | 4       | 4     | 51             | -                  | -                  | 11889           |
| 1     | mini_warden      | Sword   | 6       | 5     | 64             | 4                  | 98                 | 11889           |
| 1     | storm_warden     | Samurai | 3       | 0     | -              | 47                 | 54                 | 53360           |
| 1     | storm_warden     | Sword   | 4       | 0     | -              | 63                 | 62                 | 53360           |
| 1     | twins            | Samurai | 4       | 3     | 56             | 34                 | 36                 | 32500           |
| 1     | twins            | Sword   | 5       | 4     | 71             | 84                 | 39                 | 32500           |

Toedliche Bossfaehigkeiten (Nummer oder Name / Art des Treffers):

- Level 1, behemoth: 7/swamp_breath 1, 2/swamp_acid 1, 8/swamp_wave 1, 3/swamp_roots 1
- Level 1, mini_sentinel: automatic_projectile/projectile 2, lob/mini_lob 2
- Level 1, mini_warden: charge/mini_charge 1
- Level 1, storm_warden: 7/void 3, 3/dragon_meteor_cell 2, 1/dragon_beam 1, 9/volley 1
- Level 1, twins: 6/twins_ice_cross 1, 2/twins_ring 1

## 5. Faehigkeiten

Nur Laeufe, in denen die Quelle Schaden gemacht hat. Anteil = Anteil am gesamten Schaden des Laufs; "Boss" = Anteil ihres Schadens, der auf Bosse ging.

| Level | Quelle              | Laeufe | Anteil % | Schaden/min | Kills/min | Boss % | Heilung/min |
|-------|---------------------|--------|----------|-------------|-----------|--------|-------------|
| 1     | Auto-Hits (Ranger)  | 12     | 41.1     | 6853        | 51.3      | 0.0    | 0.0         |
| 1     | Gravitationsbrunnen | 23     | 38.8     | 9952        | 109.2     | 1.0    | 0.0         |
| 1     | Feuerball           | 25     | 29.9     | 9668        | 88.9      | 1.0    | 0.0         |
| 1     | Sternenfall         | 14     | 27.3     | 5279        | 70.8      | 0.0    | 0.0         |
| 1     | Auto-Hits (Sword)   | 12     | 25.1     | 16768       | 117.2     | 2.8    | 0.0         |
| 1     | Sonnenurteil        | 18     | 23.7     | 8992        | 93.5      | 2.2    | 0.0         |
| 1     | Auto-Hits (Samurai) | 12     | 22.1     | 9369        | 62.2      | 2.1    | 0.0         |
| 1     | Kettenblitz         | 15     | 20.3     | 6975        | 64.4      | 1.2    | 0.0         |
| 1     | Frostnova           | 14     | 18.1     | 8694        | 69.0      | 1.3    | 0.0         |
| 1     | Auto-Hits (Mage)    | 12     | 16.1     | 1762        | 14.1      | 0.0    | 0.0         |
| 1     | Hirschgeist         | 14     | 3.1      | 1253        | 9.8       | 1.6    | 0.0         |
| 1     | Splitterschild      | 14     | 0.7      | 147         | 1.0       | 4.8    | 0.0         |
| 1     | Lichtfee            | 20     | 0.4      | 125         | 0.8       | 1.3    | 14.9        |
| 1     | Orbit Shield        | 6      | 0.0      | 7           | 0.0       | 37.6   | 0.0         |
| 1     | Vitality            | 48     | 0.0      | 0           | 0.0       | 0.0    | 2.1         |
| 1     | Erneuerung          | 11     | 0.0      | 0           | 0.0       | 0.0    | 21.9        |
| 1     | Lebensschild        | 22     | 0.0      | 0           | 0.0       | 0.0    | 3.8         |
| 1     | Renewal             | 28     | 0.0      | 0           | 0.0       | 0.0    | 6.3         |

Lesart: Die Werte haengen am Bot. Er waehlt je Lauf zufaellig drei aktive und drei passive Faehigkeiten und bevorzugt sie; Schutzwirkung (Schilde, Frost) misst die Tabelle nicht, nur Schaden und Heilung.

Paare aktiver Faehigkeiten (beide im Build am Ende des Laufs), nur Paare mit mindestens 4 Laeufen:

| Level | Paar                               | Laeufe | Minuten | Kills/min | geschafft |
|-------|------------------------------------|--------|---------|-----------|-----------|
| 1     | Kettenblitz + Frostnova            | 5      | 20.6    | 802       | 0         |
| 1     | Feuerball + Frostnova              | 8      | 25.7    | 756       | 0         |
| 1     | Frostnova + Sonnenurteil           | 4      | 20.8    | 599       | 0         |
| 1     | Feuerball + Kettenblitz            | 11     | 14.5    | 403       | 0         |
| 1     | Feuerball + Gravitationsbrunnen    | 9      | 17.0    | 379       | 0         |
| 1     | Feuerball + Sonnenurteil           | 9      | 14.5    | 353       | 0         |
| 1     | Feuerball + Sternenfall            | 5      | 11.3    | 338       | 0         |
| 1     | Gravitationsbrunnen + Sonnenurteil | 9      | 11.4    | 322       | 0         |
| 1     | Frostnova + Gravitationsbrunnen    | 5      | 11.5    | 310       | 0         |
| 1     | Kettenblitz + Gravitationsbrunnen  | 5      | 11.5    | 287       | 0         |
| 1     | Sternenfall + Gravitationsbrunnen  | 5      | 7.0     | 253       | 0         |
| 1     | Kettenblitz + Sonnenurteil         | 4      | 10.3    | 252       | 0         |

## 6. Tempo eines Laufs je Klasse

Ziele des Nutzers (30.11.): in Akt 1 Level 1 bis Minute 30 Stufe 60-90; Auto-Hits 30-40 % des Schadens; alle Klassen etwa gleich schnell. Stufe und Anteil aus den Zeitproben des Laufs; ein Lauf zaehlt fuer eine Minute nur, wenn er sie erlebt hat (n in Klammern).

| Level | Klasse  | Bot         | Laeufe | Stufe Min 10 | Stufe Min 20 | Stufe Min 30 | Auto-Hits % | Kills/min | Minuten | Bosse |
|-------|---------|-------------|--------|--------------|--------------|--------------|-------------|-----------|---------|-------|
| 1     | Mage    | average     | 6      | -            | -            | -            | 22.0        | 95        | 3.5     | 0     |
| 1     | Mage    | experienced | 6      | -            | -            | -            | 19.8        | 98        | 3.6     | 0     |
| 1     | Ranger  | average     | 6      | 13 (1)       | -            | -            | 43.7        | 157       | 4.8     | 0     |
| 1     | Ranger  | experienced | 6      | -            | -            | -            | 50.4        | 125       | 4.8     | 0     |
| 1     | Samurai | average     | 6      | 30 (6)       | 66 (4)       | 88 (3)       | 19.6        | 862       | 25.7    | 4     |
| 1     | Samurai | experienced | 6      | 21 (3)       | -            | -            | 36.0        | 250       | 10.4    | 0     |
| 1     | Sword   | average     | 6      | 26 (6)       | 66 (3)       | 84 (2)       | 32.4        | 444       | 19.2    | 2     |
| 1     | Sword   | experienced | 6      | 24 (6)       | 62 (2)       | 81 (2)       | 17.9        | 362       | 14.8    | 2     |

## 7. Tempo der Simulation

547 simulierte Minuten in 146 Rechenminuten je Prozess: 3.8-fache Echtzeit.
