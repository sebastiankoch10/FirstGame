# Spielstand-Simulation: 114 Laeufe aus 12 Spielstaenden

## 1. Versuche, bis ein Level faellt

Median (kleinster-groesster Wert) der Versuche je Spielstand; "offen" = Obergrenze der Versuche erreicht.

| Regel                            | Klasse  | Bot         | Level 1      |
|----------------------------------|---------|-------------|--------------|
| Talente alle, Ausruestung bleibt | Samurai | average     | -, offen 3/3 |
| Talente alle, Ausruestung bleibt | Samurai | experienced | -, offen 3/3 |
| Talente alle, Ausruestung bleibt | Sword   | average     | -, offen 3/3 |
| Talente alle, Ausruestung bleibt | Sword   | experienced | -, offen 3/3 |

## 2. Verlauf der Versuche

Je Versuch: Stand am Start (ausgegebene Talentpunkte, freie Auto-Hits, Ausruestungsteile) und Ergebnis. Median ueber die Spielstaende.

| Regel                            | Level | Klasse  | Versuch | n | Talente | Hits | Teile | Minuten | Stufe | Kills | Bosse | geschafft |
|----------------------------------|-------|---------|---------|---|---------|------|-------|---------|-------|-------|-------|-----------|
| Talente alle, Ausruestung bleibt | 1     | Samurai | 1       | 6 | 0       | 1    | 0     | 11.2    | 12    | 2411  | 0     | 0/6       |
| Talente alle, Ausruestung bleibt | 1     | Samurai | 2       | 6 | 6       | 3    | 3     | 20.4    | 36    | 12851 | 3     | 0/6       |
| Talente alle, Ausruestung bleibt | 1     | Samurai | 3       | 6 | 24      | 6    | 7     | 21.1    | 42    | 17011 | 3     | 0/6       |
| Talente alle, Ausruestung bleibt | 1     | Samurai | 4       | 6 | 42      | 6    | 7     | 25.6    | 42    | 17354 | 4     | 0/6       |
| Talente alle, Ausruestung bleibt | 1     | Samurai | 5       | 6 | 42      | 6    | 7     | 18.4    | 33    | 11570 | 2     | 0/6       |
| Talente alle, Ausruestung bleibt | 1     | Samurai | 6       | 6 | 42      | 6    | 7     | 20.8    | 38    | 14338 | 3     | 0/6       |
| Talente alle, Ausruestung bleibt | 1     | Samurai | 7       | 6 | 42      | 6    | 7     | 20.5    | 39    | 15092 | 3     | 0/6       |
| Talente alle, Ausruestung bleibt | 1     | Samurai | 8       | 6 | 42      | 6    | 7     | 20.7    | 40    | 15507 | 3     | 0/6       |
| Talente alle, Ausruestung bleibt | 1     | Samurai | 9       | 6 | 42      | 6    | 7     | 21.1    | 41    | 16226 | 3     | 0/6       |
| Talente alle, Ausruestung bleibt | 1     | Samurai | 10      | 3 | 42      | 6    | 7     | 21.0    | 41    | 15801 | 3     | 0/3       |
| Talente alle, Ausruestung bleibt | 1     | Sword   | 1       | 6 | 0       | 1    | 0     | 10.2    | 10    | 1871  | 0     | 0/6       |
| Talente alle, Ausruestung bleibt | 1     | Sword   | 2       | 6 | 5       | 3    | 5     | 20.5    | 35    | 12568 | 3     | 0/6       |
| Talente alle, Ausruestung bleibt | 1     | Sword   | 3       | 6 | 24      | 6    | 7     | 21.0    | 44    | 18098 | 3     | 0/6       |
| Talente alle, Ausruestung bleibt | 1     | Sword   | 4       | 6 | 42      | 6    | 7     | 20.6    | 38    | 14050 | 3     | 0/6       |
| Talente alle, Ausruestung bleibt | 1     | Sword   | 5       | 6 | 42      | 6    | 7     | 23.4    | 43    | 17714 | 4     | 0/6       |
| Talente alle, Ausruestung bleibt | 1     | Sword   | 6       | 6 | 42      | 6    | 7     | 23.1    | 46    | 20188 | 4     | 0/6       |
| Talente alle, Ausruestung bleibt | 1     | Sword   | 7       | 6 | 42      | 6    | 7     | 20.9    | 41    | 16152 | 3     | 0/6       |
| Talente alle, Ausruestung bleibt | 1     | Sword   | 8       | 6 | 42      | 6    | 7     | 18.0    | 35    | 12540 | 2     | 0/6       |
| Talente alle, Ausruestung bleibt | 1     | Sword   | 9       | 5 | 42      | 6    | 7     | 20.9    | 40    | 15054 | 3     | 0/5       |
| Talente alle, Ausruestung bleibt | 1     | Sword   | 10      | 2 | 42      | 6    | 7     | 21.0    | 37    | 14314 | 3     | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Sword   | 11      | 1 | 42      | 6    | 7     | 20.9    | 41    | 16837 | 3     | 0/1       |
| Talente alle, Ausruestung bleibt | 1     | Sword   | 12      | 1 | 42      | 6    | 7     | 21.2    | 41    | 16035 | 3     | 0/1       |

## 3. Wo die Laeufe enden

| Regel                            | Level | Klasse  | 0-5 | 5-10 | 10-15 | 15-20 | 20-25 | 25-30 | 30+ | geschafft |
|----------------------------------|-------|---------|-----|------|-------|-------|-------|-------|-----|-----------|
| Talente alle, Ausruestung bleibt | 1     | Samurai | 0   | 4    | 7     | 8     | 26    | 1     | 11  | 0         |
| Talente alle, Ausruestung bleibt | 1     | Sword   | 0   | 5    | 2     | 9     | 29    | 3     | 9   | 0         |

Woran die Laeufe scheitern (Quelle des toedlichen Treffers):

- Talente alle, Ausruestung bleibt, Level 1: Boss twins 45, Boss storm_warden 20, Flaechen von Fee/Irrwisch 13, Boss mini_warden 12, Boss mini_sentinel 6, Geschoss ohne Quelle (Schlangenspucke) 5, Boss behemoth 4, Nahkampf der Horde 3, festgefahren 3, Boss mini_thornkeeper 3

Erlittener Schaden nach Quelle (Anteil am gesamten erlittenen Schaden):

| Quelle                                 | Anteil % |
|----------------------------------------|----------|
| Flaechen von Fee/Irrwisch              | 31.5     |
| Boss twins                             | 24.4     |
| Geschoss ohne Quelle (Schlangenspucke) | 11.4     |
| Boss mini_warden                       | 10.4     |
| Boss storm_warden                      | 6.4      |
| Boss behemoth                          | 6.0      |
| Boss mini_sentinel                     | 4.2      |
| Boss mini_thornkeeper                  | 3.0      |
| Nahkampf der Horde                     | 2.7      |

## 4. Bosskaempfe

Verloren = der Lauf endete im Kampf (Tod, Stillstand oder Zeitgrenze). Bossleben am Start enthaelt die Skalierung mit der Spielzeit.

| Level | Boss             | Klasse  | Kaempfe | Siege | Dauer Sieg (s) | Dauer verloren (s) | Bossleben uebrig % | Bossleben Start |
|-------|------------------|---------|---------|-------|----------------|--------------------|--------------------|-----------------|
| 1     | behemoth         | Samurai | 52      | 46    | 125            | 88                 | 59                 | 12420           |
| 1     | behemoth         | Sword   | 51      | 50    | 101            | 39                 | 70                 | 12420           |
| 1     | mini_sentinel    | Samurai | 57      | 52    | 71             | 85                 | 60                 | 5940            |
| 1     | mini_sentinel    | Sword   | 57      | 51    | 52             | 152                | 41                 | 5940            |
| 1     | mini_thornkeeper | Samurai | 11      | 11    | 76             | -                  | -                  | 22123           |
| 1     | mini_thornkeeper | Sword   | 12      | 9     | 64             | 31                 | 84                 | 22098           |
| 1     | mini_warden      | Samurai | 46      | 38    | 98             | 42                 | 60                 | 11889           |
| 1     | mini_warden      | Sword   | 50      | 41    | 86             | 37                 | 62                 | 11889           |
| 1     | storm_warden     | Samurai | 11      | 0     | -              | 57                 | 76                 | 53360           |
| 1     | storm_warden     | Sword   | 9       | 0     | -              | 61                 | 68                 | 53360           |
| 1     | twins            | Samurai | 38      | 12    | 127            | 53                 | 61                 | 32500           |
| 1     | twins            | Sword   | 41      | 12    | 101            | 46                 | 57                 | 32500           |

Toedliche Bossfaehigkeiten (Nummer oder Name / Art des Treffers):

- Level 1, behemoth: 1/swamp_spit 2, 2/swamp_emerge 1, 3/swamp_roots 1
- Level 1, mini_sentinel: lightning/mini_lightning 3, automatic_projectile/projectile 2, lob/mini_lob 1
- Level 1, mini_thornkeeper: thorns/mini_thorns 2, cage/mini_thorns 1
- Level 1, mini_warden: charge/contact 4, charge/mini_charge 3, lightning/mini_lightning 3, fan/projectile 2
- Level 1, storm_warden: 7/void 8, 3/dragon_burn_cell 4, 3/dragon_meteor_cell 4, 1/dragon_beam 2, 6/wind 1, 9/volley 1
- Level 1, twins: 1/twins_ice 12, 4/twins_link 9, 6/twins_fire_cross 5, 5/twins_fire_spiral 5, 5/twins_ice_spiral 3, 6/twins_ice_cross 3

## 5. Faehigkeiten

Nur Laeufe, in denen die Quelle Schaden gemacht hat. Anteil = Anteil am gesamten Schaden des Laufs; "Boss" = Anteil ihres Schadens, der auf Bosse ging.

| Level | Quelle              | Laeufe | Anteil % | Schaden/min | Kills/min | Boss % | Heilung/min |
|-------|---------------------|--------|----------|-------------|-----------|--------|-------------|
| 1     | Auto-Hits (Samurai) | 57     | 60.7     | 64204       | 395.9     | 1.9    | 0.0         |
| 1     | Auto-Hits (Sword)   | 57     | 56.5     | 62997       | 421.2     | 2.1    | 0.0         |
| 1     | Gravitationsbrunnen | 61     | 15.8     | 18094       | 90.5      | 1.8    | 0.0         |
| 1     | Feuerball           | 43     | 14.9     | 13238       | 97.3      | 1.2    | 0.0         |
| 1     | Sonnenurteil        | 73     | 11.4     | 12080       | 92.7      | 2.4    | 0.0         |
| 1     | Sternenfall         | 40     | 10.1     | 7504        | 69.5      | 3.3    | 0.0         |
| 1     | Kettenblitz         | 65     | 9.6      | 7468        | 64.2      | 1.8    | 0.0         |
| 1     | Frostnova           | 47     | 7.3      | 7887        | 64.4      | 2.2    | 0.0         |
| 1     | Hirschgeist         | 56     | 1.3      | 1344        | 8.4       | 3.1    | 0.0         |
| 1     | Splitterschild      | 46     | 0.0      | 57          | 0.4       | 17.8   | 0.0         |
| 1     | Orbit Shield        | 70     | 0.0      | 22          | 0.1       | 14.6   | 0.0         |
| 1     | Renewal             | 108    | 0.0      | 0           | 0.0       | 0.0    | 32.6        |
| 1     | Lebensschild        | 53     | 0.0      | 0           | 0.0       | 0.0    | 11.0        |
| 1     | Vitality            | 114    | 0.0      | 0           | 0.0       | 0.0    | 2.1         |
| 1     | Erneuerung          | 58     | 0.0      | 0           | 0.0       | 0.0    | 108.4       |
| 1     | Lichtfee            | 49     | 0.0      | 0           | 0.0       | 0.0    | 93.4        |

Lesart: Die Werte haengen am Bot. Er waehlt je Lauf zufaellig drei aktive und drei passive Faehigkeiten und bevorzugt sie; Schutzwirkung (Schilde, Frost) misst die Tabelle nicht, nur Schaden und Heilung.

Paare aktiver Faehigkeiten (beide im Build am Ende des Laufs), nur Paare mit mindestens 4 Laeufen:

| Level | Paar                               | Laeufe | Minuten | Kills/min | geschafft |
|-------|------------------------------------|--------|---------|-----------|-----------|
| 1     | Sternenfall + Gravitationsbrunnen  | 18     | 21.0    | 765       | 0         |
| 1     | Feuerball + Sternenfall            | 12     | 20.9    | 754       | 0         |
| 1     | Feuerball + Gravitationsbrunnen    | 20     | 20.8    | 745       | 0         |
| 1     | Feuerball + Sonnenurteil           | 22     | 20.7    | 739       | 0         |
| 1     | Sternenfall + Sonnenurteil         | 24     | 21.3    | 734       | 0         |
| 1     | Kettenblitz + Sternenfall          | 14     | 20.7    | 730       | 0         |
| 1     | Gravitationsbrunnen + Sonnenurteil | 32     | 20.9    | 729       | 0         |
| 1     | Frostnova + Gravitationsbrunnen    | 21     | 20.9    | 713       | 0         |
| 1     | Kettenblitz + Gravitationsbrunnen  | 29     | 20.6    | 706       | 0         |
| 1     | Kettenblitz + Sonnenurteil         | 33     | 20.6    | 697       | 0         |
| 1     | Frostnova + Sternenfall            | 10     | 21.0    | 696       | 0         |
| 1     | Feuerball + Kettenblitz            | 22     | 20.3    | 689       | 0         |
| 1     | Kettenblitz + Frostnova            | 23     | 20.9    | 686       | 0         |
| 1     | Frostnova + Sonnenurteil           | 30     | 20.5    | 668       | 0         |
| 1     | Feuerball + Frostnova              | 9      | 20.5    | 661       | 0         |

## 6. Tempo der Simulation

2313 simulierte Minuten in 1971 Rechenminuten je Prozess: 1.2-fache Echtzeit.
