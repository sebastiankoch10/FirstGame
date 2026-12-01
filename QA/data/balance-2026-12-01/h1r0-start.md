# Spielstand-Simulation: 24 Laeufe aus 16 Spielstaenden

## 1. Versuche, bis ein Level faellt

Median (kleinster-groesster Wert) der Versuche je Spielstand; "offen" = Obergrenze der Versuche erreicht.

| Regel                            | Klasse  | Bot         | Level 1      |
|----------------------------------|---------|-------------|--------------|
| Talente alle, Ausruestung bleibt | Mage    | experienced | -, offen 4/4 |
| Talente alle, Ausruestung bleibt | Ranger  | experienced | -, offen 4/4 |
| Talente alle, Ausruestung bleibt | Samurai | experienced | -, offen 4/4 |
| Talente alle, Ausruestung bleibt | Sword   | experienced | -, offen 4/4 |

## 2. Verlauf der Versuche

Je Versuch: Stand am Start (ausgegebene Talentpunkte, freie Auto-Hits, Ausruestungsteile) und Ergebnis. Median ueber die Spielstaende.

| Regel                            | Level | Klasse  | Versuch | n | Talente | Hits | Teile | Minuten | Stufe | Kills | Bosse | geschafft |
|----------------------------------|-------|---------|---------|---|---------|------|-------|---------|-------|-------|-------|-----------|
| Talente alle, Ausruestung bleibt | 1     | Mage    | 1       | 6 | 0       | 1    | 0     | 33.3    | 84    | 25828 | 6     | 0/6       |
| Talente alle, Ausruestung bleibt | 1     | Ranger  | 1       | 6 | 0       | 1    | 0     | 32.7    | 76    | 21135 | 6     | 0/6       |
| Talente alle, Ausruestung bleibt | 1     | Samurai | 1       | 6 | 0       | 1    | 0     | 33.0    | 86    | 26990 | 6     | 0/6       |
| Talente alle, Ausruestung bleibt | 1     | Sword   | 1       | 6 | 0       | 1    | 0     | 32.7    | 76    | 21946 | 6     | 0/6       |

## 3. Wo die Laeufe enden

| Regel                            | Level | Klasse  | 0-5 | 5-10 | 10-15 | 15-20 | 20-25 | 25-30 | 30+ | geschafft |
|----------------------------------|-------|---------|-----|------|-------|-------|-------|-------|-----|-----------|
| Talente alle, Ausruestung bleibt | 1     | Mage    | 0   | 0    | 0     | 0     | 0     | 0     | 6   | 0         |
| Talente alle, Ausruestung bleibt | 1     | Ranger  | 0   | 0    | 0     | 0     | 0     | 0     | 6   | 0         |
| Talente alle, Ausruestung bleibt | 1     | Samurai | 0   | 0    | 0     | 0     | 0     | 0     | 6   | 0         |
| Talente alle, Ausruestung bleibt | 1     | Sword   | 0   | 0    | 0     | 0     | 0     | 0     | 6   | 0         |

Woran die Laeufe scheitern (Quelle des toedlichen Treffers):

- Talente alle, Ausruestung bleibt, Level 1: ?/ 24

Erlittener Schaden nach Quelle (Anteil am gesamten erlittenen Schaden):

(keine Daten)

## 4. Bosskaempfe

Verloren = der Lauf endete im Kampf (Tod, Stillstand oder Zeitgrenze). Bossleben am Start enthaelt die Skalierung mit der Spielzeit.

| Level | Boss             | Klasse  | Kaempfe | Siege | Dauer Sieg (s) | Dauer verloren (s) | Bossleben uebrig % | Bossleben Start |
|-------|------------------|---------|---------|-------|----------------|--------------------|--------------------|-----------------|
| 1     | behemoth         | Mage    | 6       | 6     | 115            | -                  | -                  | 12420           |
| 1     | behemoth         | Ranger  | 6       | 6     | 139            | -                  | -                  | 12420           |
| 1     | behemoth         | Samurai | 6       | 6     | 135            | -                  | -                  | 12420           |
| 1     | behemoth         | Sword   | 6       | 6     | 138            | -                  | -                  | 12420           |
| 1     | mini_sentinel    | Mage    | 6       | 6     | 132            | -                  | -                  | 5939            |
| 1     | mini_sentinel    | Ranger  | 6       | 6     | 119            | -                  | -                  | 5939            |
| 1     | mini_sentinel    | Samurai | 6       | 6     | 121            | -                  | -                  | 5939            |
| 1     | mini_sentinel    | Sword   | 6       | 6     | 166            | -                  | -                  | 5939            |
| 1     | mini_thornkeeper | Mage    | 6       | 6     | 91             | -                  | -                  | 22145           |
| 1     | mini_thornkeeper | Ranger  | 6       | 6     | 81             | -                  | -                  | 22087           |
| 1     | mini_thornkeeper | Samurai | 6       | 6     | 66             | -                  | -                  | 22131           |
| 1     | mini_thornkeeper | Sword   | 6       | 6     | 67             | -                  | -                  | 22088           |
| 1     | mini_warden      | Mage    | 6       | 6     | 77             | -                  | -                  | 11889           |
| 1     | mini_warden      | Ranger  | 6       | 6     | 98             | -                  | -                  | 11889           |
| 1     | mini_warden      | Samurai | 6       | 6     | 84             | -                  | -                  | 11889           |
| 1     | mini_warden      | Sword   | 6       | 6     | 96             | -                  | -                  | 11889           |
| 1     | storm_warden     | Mage    | 6       | 6     | 184            | -                  | -                  | 53360           |
| 1     | storm_warden     | Ranger  | 6       | 6     | 149            | -                  | -                  | 53360           |
| 1     | storm_warden     | Samurai | 6       | 6     | 165            | -                  | -                  | 53360           |
| 1     | storm_warden     | Sword   | 6       | 6     | 147            | -                  | -                  | 53360           |
| 1     | twins            | Mage    | 6       | 6     | 80             | -                  | -                  | 32500           |
| 1     | twins            | Ranger  | 6       | 6     | 98             | -                  | -                  | 32500           |
| 1     | twins            | Samurai | 6       | 6     | 102            | -                  | -                  | 32500           |
| 1     | twins            | Sword   | 6       | 6     | 111            | -                  | -                  | 32500           |

Toedliche Bossfaehigkeiten (Nummer oder Name / Art des Treffers):


## 5. Faehigkeiten

Nur Laeufe, in denen die Quelle Schaden gemacht hat. Anteil = Anteil am gesamten Schaden des Laufs; "Boss" = Anteil ihres Schadens, der auf Bosse ging.

| Level | Quelle              | Laeufe | Anteil % | Schaden/min | Kills/min | Boss % | Heilung/min |
|-------|---------------------|--------|----------|-------------|-----------|--------|-------------|
| 1     | Feuerball           | 13     | 42.5     | 48124       | 279.3     | 1.6    | 0.0         |
| 1     | Gravitationsbrunnen | 7      | 29.5     | 39366       | 180.2     | 2.4    | 0.0         |
| 1     | Sternenfall         | 16     | 28.9     | 38003       | 206.9     | 3.7    | 0.0         |
| 1     | Kettenblitz         | 7      | 28.7     | 47521       | 274.4     | 1.5    | 0.0         |
| 1     | Frostnova           | 13     | 21.3     | 28580       | 159.2     | 1.9    | 0.0         |
| 1     | Auto-Hits (Ranger)  | 6      | 17.2     | 20408       | 61.3      | 6.9    | 0.0         |
| 1     | Auto-Hits (Mage)    | 6      | 16.0     | 22249       | 112.8     | 4.4    | 0.0         |
| 1     | Auto-Hits (Samurai) | 6      | 15.2     | 22662       | 92.8      | 7.1    | 0.0         |
| 1     | Sonnenurteil        | 16     | 14.5     | 18464       | 115.5     | 4.1    | 0.0         |
| 1     | Auto-Hits (Sword)   | 6      | 12.2     | 13531       | 75.4      | 7.7    | 0.0         |
| 1     | Hirschgeist         | 12     | 2.4      | 3236        | 12.3      | 6.1    | 0.0         |
| 1     | Lichtfee            | 15     | 0.3      | 464         | 2.4       | 13.3   | 94.4        |
| 1     | Orbit Shield        | 7      | 0.0      | 12          | 0.0       | 24.2   | 0.0         |
| 1     | Erneuerung          | 10     | 0.0      | 0           | 0.0       | 0.0    | 341.1       |
| 1     | Renewal             | 19     | 0.0      | 0           | 0.0       | 0.0    | 14.3        |
| 1     | Vitality            | 24     | 0.0      | 0           | 0.0       | 0.0    | 2.9         |

Lesart: Die Werte haengen am Bot. Er waehlt je Lauf zufaellig drei aktive und drei passive Faehigkeiten und bevorzugt sie; Schutzwirkung (Schilde, Frost) misst die Tabelle nicht, nur Schaden und Heilung.

Paare aktiver Faehigkeiten (beide im Build am Ende des Laufs), nur Paare mit mindestens 4 Laeufen:

| Level | Paar                               | Laeufe | Minuten | Kills/min | geschafft |
|-------|------------------------------------|--------|---------|-----------|-----------|
| 1     | Kettenblitz + Frostnova            | 5      | 32.1    | 1055      | 0         |
| 1     | Kettenblitz + Sternenfall          | 4      | 32.4    | 890       | 0         |
| 1     | Sternenfall + Gravitationsbrunnen  | 4      | 32.3    | 843       | 0         |
| 1     | Feuerball + Frostnova              | 5      | 33.5    | 807       | 0         |
| 1     | Frostnova + Sternenfall            | 9      | 32.7    | 725       | 0         |
| 1     | Feuerball + Sonnenurteil           | 10     | 33.5    | 647       | 0         |
| 1     | Frostnova + Sonnenurteil           | 6      | 33.6    | 634       | 0         |
| 1     | Sternenfall + Sonnenurteil         | 10     | 33.6    | 629       | 0         |
| 1     | Gravitationsbrunnen + Sonnenurteil | 5      | 33.1    | 625       | 0         |
| 1     | Feuerball + Sternenfall            | 5      | 33.7    | 596       | 0         |

## 6. Tempo eines Laufs je Klasse

Ziele des Nutzers (30.11.): in Akt 1 Level 1 bis Minute 30 Stufe 60-90; Auto-Hits 30-40 % des Schadens; alle Klassen etwa gleich schnell. Stufe und Anteil aus den Zeitproben des Laufs; ein Lauf zaehlt fuer eine Minute nur, wenn er sie erlebt hat (n in Klammern).

| Level | Klasse  | Bot         | Laeufe | Stufe Min 10 | Stufe Min 20 | Stufe Min 30 | Auto-Hits % | Kills/min | Minuten | Bosse |
|-------|---------|-------------|--------|--------------|--------------|--------------|-------------|-----------|---------|-------|
| 1     | Mage    | experienced | 6      | 34 (6)       | 64 (6)       | 81 (6)       | 16.0        | 826       | 33.3    | 6     |
| 1     | Ranger  | experienced | 6      | 30 (6)       | 57 (6)       | 74 (6)       | 17.2        | 675       | 32.7    | 6     |
| 1     | Samurai | experienced | 6      | 34 (6)       | 66 (6)       | 84 (6)       | 15.3        | 868       | 33.0    | 6     |
| 1     | Sword   | experienced | 6      | 28 (6)       | 56 (6)       | 74 (6)       | 12.4        | 702       | 32.7    | 6     |

Anfang eines Laufs: Stufe bei Minute 2 und 5, belegte Plaetze (von 6) bei Minute 2, lebende Gegner bei Minute 5.

| Level | Klasse  | Bot         | Stufe Min 2 | Plaetze Min 2 | Stufe Min 5 | Gegner Min 5 |
|-------|---------|-------------|-------------|---------------|-------------|--------------|
| 1     | Mage    | experienced | 10 (6)      | 4 (6)         | 18 (6)      | 85 (6)       |
| 1     | Ranger  | experienced | 9 (6)       | 4 (6)         | 17 (6)      | 76 (6)       |
| 1     | Samurai | experienced | 12 (6)      | 6 (6)         | 20 (6)      | 86 (6)       |
| 1     | Sword   | experienced | 12 (6)      | 4 (6)         | 18 (6)      | 74 (6)       |

## 7. Tempo der Simulation

792 simulierte Minuten in 864 Rechenminuten je Prozess: 0.9-fache Echtzeit.
