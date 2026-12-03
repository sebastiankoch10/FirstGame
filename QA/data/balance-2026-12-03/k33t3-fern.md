# Spielstand-Simulation: 12 Laeufe aus 4 Spielstaenden

## 1. Versuche, bis ein Level faellt

Median (kleinster-groesster Wert) der Versuche je Spielstand; "offen" = Obergrenze der Versuche erreicht.

| Regel                            | Klasse | Bot         | Level 1      |
|----------------------------------|--------|-------------|--------------|
| Talente alle, Ausruestung bleibt | Mage   | experienced | -, offen 2/2 |
| Talente alle, Ausruestung bleibt | Ranger | experienced | -, offen 2/2 |

## 2. Verlauf der Versuche

Je Versuch: Stand am Start (ausgegebene Talentpunkte, freie Auto-Hits, Ausruestungsteile) und Ergebnis. Median ueber die Spielstaende.

| Regel                            | Level | Klasse | Versuch | n | Talente | Hits | Teile | Minuten | Stufe | Kills | Bosse | Leben verloren | geschafft |
|----------------------------------|-------|--------|---------|---|---------|------|-------|---------|-------|-------|-------|----------------|-----------|
| Talente alle, Ausruestung bleibt | 1     | Mage   | 1       | 2 | 0       | 1    | 0     | 5.4     | 16    | 2086  | 0     | 2              | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Mage   | 2       | 2 | 0       | 1    | 0     | 5.1     | 14    | 1615  | 0     | 2              | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Mage   | 3       | 2 | 1       | 1    | 2     | 5.8     | 20    | 2899  | 0     | 2              | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Ranger | 1       | 2 | 0       | 1    | 0     | 5.5     | 17    | 2358  | 0     | 2              | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Ranger | 2       | 2 | 0       | 1    | 2     | 18.4    | 54    | 22076 | 2     | 2              | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Ranger | 3       | 2 | 6       | 4    | 6     | 18.7    | 58    | 27576 | 2     | 2              | 0/2       |

## 3. Wo die Laeufe enden

| Regel                            | Level | Klasse | 0-5 | 5-10 | 10-15 | 15-20 | 20-25 | 25-30 | 30+ | geschafft |
|----------------------------------|-------|--------|-----|------|-------|-------|-------|-------|-----|-----------|
| Talente alle, Ausruestung bleibt | 1     | Mage   | 0   | 6    | 0     | 0     | 0     | 0     | 0   | 0         |
| Talente alle, Ausruestung bleibt | 1     | Ranger | 0   | 4    | 0     | 0     | 0     | 0     | 2   | 0         |

Woran die Laeufe scheitern (Quelle des toedlichen Treffers):

- Talente alle, Ausruestung bleibt, Level 1: Boss mini_sentinel 6, Flaeche der Waldfee 3, Boss storm_warden 2, Nahkampf der Horde 1

Erlittener Schaden nach Quelle (Anteil am gesamten erlittenen Schaden):

| Quelle                                   | Anteil % |
|------------------------------------------|----------|
| Boss mini_sentinel                       | 27.5     |
| Boss storm_warden                        | 16.7     |
| Flaeche der Waldfee                      | 16.3     |
| Spucke der Waldschlange                  | 14.7     |
| Nahkampf der Horde                       | 10.0     |
| Boss mini_warden                         | 6.5      |
| Flaechen von Fee/Irrwisch (alte Messung) | 4.7      |
| Boss mini_thornkeeper                    | 2.3      |
| Boss twins                               | 0.6      |
| Boss behemoth                            | 0.5      |
| Angriff forest_wisp_elite                | 0.3      |

## 4. Bosskaempfe

Verloren = der Lauf endete im Kampf (Tod, Stillstand oder Zeitgrenze). Bossleben am Start enthaelt die Skalierung mit der Spielzeit.

| Level | Boss             | Klasse | Kaempfe | Siege | Dauer Sieg (s) | Dauer verloren (s) | Bossleben uebrig % | Bossleben Start |
|-------|------------------|--------|---------|-------|----------------|--------------------|--------------------|-----------------|
| 1     | behemoth         | Ranger | 2       | 2     | 16             | -                  | -                  | 12420           |
| 1     | mini_sentinel    | Mage   | 6       | 0     | -              | 22                 | 77                 | 5939            |
| 1     | mini_sentinel    | Ranger | 6       | 2     | 21             | 47                 | 86                 | 5939            |
| 1     | mini_thornkeeper | Ranger | 2       | 2     | 26             | -                  | -                  | 33080           |
| 1     | mini_warden      | Ranger | 2       | 2     | 21             | -                  | -                  | 14267           |
| 1     | storm_warden     | Ranger | 2       | 0     | -              | 63                 | 36                 | 87400           |
| 1     | twins            | Ranger | 2       | 2     | 15             | -                  | -                  | 39000           |

Toedliche Bossfaehigkeiten (Nummer oder Name / Art des Treffers):

- Level 1, mini_sentinel: lightning/mini_lightning 3, lob/mini_lob 1, lightning/contact 1, automatic_projectile/projectile 1
- Level 1, storm_warden: 8/dragon_vortex 1, 4/dragon_meteor 1

## 5. Faehigkeiten

Nur Laeufe, in denen die Quelle Schaden gemacht hat. Anteil = Anteil am gesamten Schaden des Laufs; "Boss" = Anteil ihres Schadens, der auf Bosse ging.

| Level | Quelle              | Laeufe | Anteil % | Schaden/min | Kills/min | Boss % | Heilung/min |
|-------|---------------------|--------|----------|-------------|-----------|--------|-------------|
| 1     | Gravitationsbrunnen | 4      | 52.5     | 15706       | 238.0     | 1.0    | 0.0         |
| 1     | Sternenfall         | 1      | 37.4     | 105472      | 550.1     | 0.2    | 0.0         |
| 1     | Auto-Hits (Ranger)  | 6      | 35.7     | 12725       | 156.5     | 2.4    | 0.0         |
| 1     | Feuerball           | 4      | 31.2     | 8720        | 154.9     | 0.4    | 0.0         |
| 1     | Klingenwirbel       | 4      | 26.7     | 7888        | 112.9     | 2.3    | 0.0         |
| 1     | Frostlanze          | 4      | 21.0     | 8280        | 122.5     | 4.4    | 0.0         |
| 1     | Frostnova           | 4      | 17.6     | 5047        | 86.2      | 0.5    | 0.0         |
| 1     | Sonnenurteil        | 6      | 14.7     | 5720        | 102.0     | 1.4    | 0.0         |
| 1     | Seelenernte         | 3      | 13.3     | 3745        | 43.1      | 20.4   | 0.0         |
| 1     | Reaktionen          | 2      | 12.8     | 32083       | 170.5     | 1.9    | 27.4        |
| 1     | Auto-Hits (Mage)    | 6      | 6.5      | 1555        | 32.9      | 2.6    | 0.0         |
| 1     | Sturmtotem          | 3      | 3.7      | 9038        | 74.5      | 8.4    | 0.0         |
| 1     | Glutspur            | 4      | 2.7      | 1536        | 20.2      | 15.7   | 0.0         |
| 1     | Moosgolem           | 2      | 2.2      | 617         | 6.3       | 27.0   | 0.0         |
| 1     | Hirschgeist         | 1      | 2.1      | 5133        | 27.5      | 2.7    | 0.0         |
| 1     | Splitterschild      | 4      | 2.1      | 536         | 8.0       | 0.0    | 0.0         |
| 1     | Bebenschritt        | 4      | 1.7      | 445         | 7.0       | 15.1   | 0.0         |
| 1     | Entladungen         | 2      | 1.6      | 4576        | 26.9      | 53.7   | 0.0         |
| 1     | Lichtfee            | 3      | 0.4      | 73          | 0.0       | 2.7    | 13.8        |
| 1     | Lebensschild        | 2      | 0.1      | 27          | 0.0       | 2.8    | 10.0        |
| 1     | Dornenwall          | 4      | 0.0      | 16          | 0.3       | 0.0    | 0.0         |
| 1     | Geisterschritt      | 2      | 0.0      | 0           | 0.0       | 0.0    | 32.0        |
| 1     | Vitality            | 12     | 0.0      | 0           | 0.0       | 0.0    | 3.4         |
| 1     | Kriegeratem         | 3      | 0.0      | 0           | 0.0       | 0.0    | 30.0        |
| 1     | Erneuerung          | 7      | 0.0      | 0           | 0.0       | 0.0    | 30.0        |
| 1     | Renewal             | 4      | 0.0      | 0           | 0.0       | 0.0    | 7.3         |

Lesart: Die Werte haengen am Bot. Er waehlt je Lauf zufaellig drei aktive und drei passive Faehigkeiten und bevorzugt sie; Schutzwirkung (Schilde, Frost) misst die Tabelle nicht, nur Schaden und Heilung.

Paare aktiver Faehigkeiten (beide im Build am Ende des Laufs), nur Paare mit mindestens 4 Laeufen:

(keine Daten)

## 6. Tempo eines Laufs je Klasse

Ziele des Nutzers (30.11.): in Akt 1 Level 1 bis Minute 30 Stufe 60-90; Auto-Hits 30-40 % des Schadens; alle Klassen etwa gleich schnell. Stufe und Anteil aus den Zeitproben des Laufs; ein Lauf zaehlt fuer eine Minute nur, wenn er sie erlebt hat (n in Klammern).

| Level | Klasse | Bot         | Laeufe | Stufe Min 10 | Stufe Min 20 | Stufe Min 30 | Auto-Hits % | Kills/min | Minuten | Bosse |
|-------|--------|-------------|--------|--------------|--------------|--------------|-------------|-----------|---------|-------|
| 1     | Mage   | experienced | 6      | -            | -            | -            | 6.9         | 376       | 5.4     | 0     |
| 1     | Ranger | experienced | 6      | 38 (2)       | 68 (2)       | 94 (2)       | 38.1        | 464       | 6.0     | 0     |

Anfang eines Laufs: Stufe bei Minute 2 und 5, belegte Plaetze (von 6) bei Minute 2, lebende Gegner bei Minute 5.

| Level | Klasse | Bot         | Stufe Min 2 | Plaetze Min 2 | Stufe Min 5 | Gegner Min 5 |
|-------|--------|-------------|-------------|---------------|-------------|--------------|
| 1     | Mage   | experienced | 8 (6)       | 3 (6)         | 14 (6)      | 104 (6)      |
| 1     | Ranger | experienced | 8 (6)       | 4 (6)         | 16 (6)      | 103 (6)      |

## 8. Schaden nach Art

Median des Anteils am Schaden eines Laufs, nach Klasse und Versuchsgruppe (frueh 1-3, mitte 4-6, spaet 7+).

| Klasse | Versuche | Laeufe | Auto-Hits | aktive Faehigkeiten | Passiva und Begleiter | Entladungen | Reaktionen |
|--------|----------|--------|-----------|---------------------|-----------------------|-------------|------------|
| Mage   | 1-3      | 6      | 6.5       | 91.3                | 1.6                   | 0.0         | 0.0        |
| Ranger | 1-3      | 6      | 35.7      | 59.6                | 1.1                   | 0.0         | 0.0        |

## 9. Heilung und erlittener Schaden

Heilung je Quelle ueber alle Laeufe (Summe, je Minute im Median der Laeufe mit dieser Quelle) und Anteil an der gesamten Heilung. Schilde, Frost und Ausweichen misst die Tabelle nicht.

| Quelle         | Laeufe | Heilung/min | Anteil % |
|----------------|--------|-------------|----------|
| Erneuerung     | 7      | 30.0        | 73.0     |
| Geisterschritt | 2      | 32.0        | 7.9      |
| Reaktionen     | 1      | 54.9        | 7.2      |
| Kriegeratem    | 3      | 30.0        | 4.8      |
| Renewal        | 4      | 7.3         | 3.9      |
| Vitality       | 12     | 3.4         | 1.7      |
| Lichtfee       | 3      | 13.8        | 0.8      |
| Lebensschild   | 2      | 10.0        | 0.5      |
| Sonnenurteil   | 1      | 2.4         | 0.3      |

Erlittener Schaden und Heilung je Minute, Lebenspunkte am Ende:

| Klasse | Versuche | Laeufe | Schaden erlitten/min | Heilung/min | Leben max |
|--------|----------|--------|----------------------|-------------|-----------|
| Mage   | 1-3      | 6      | 82                   | 31          | 103       |
| Ranger | 1-3      | 6      | 62                   | 36          | 115       |

## 10. Faehigkeiten im Build und Fortschritt

Jede Faehigkeit im Build am Ende eines Laufs: wie lange diese Laeufe dauerten, wie viele Bosse fielen, wie oft das Level geschafft wurde, Rang am Ende und ihr eigener Schaden je Minute. Vergleich: alle Laeufe derselben Klasse.

| Klasse | Faehigkeit (A aktiv, P passiv) | Laeufe | Minuten | Bosse | geschafft | Rang | eigener Schaden/min | Klasse: Minuten / Bosse |
|--------|--------------------------------|--------|---------|-------|-----------|------|---------------------|-------------------------|
| Mage   | P Lebensschild                 | 1      | 6.2     | 0     | 0         | 8    | 55                  | 5.4 / 0                 |
| Mage   | A Gravitationsbrunnen          | 2      | 5.9     | 0     | 0         | 7    | 30329               | 5.4 / 0                 |
| Mage   | A Seelenernte                  | 1      | 5.7     | 0     | 0         | 1    | 3745                | 5.4 / 0                 |
| Mage   | P Moosgolem                    | 1      | 5.7     | 0     | 0         | 4    | 1226                | 5.4 / 0                 |
| Mage   | P Erneuerung                   | 3      | 5.7     | 0     | 0         | 4    | 0                   | 5.4 / 0                 |
| Mage   | A Frostnova                    | 3      | 5.5     | 0     | 0         | 2    | 3625                | 5.4 / 0                 |
| Mage   | P Frosthauch                   | 3      | 5.5     | 0     | 0         | 3    | 0                   | 5.4 / 0                 |
| Mage   | A Sonnenurteil                 | 3      | 5.5     | 0     | 0         | 3    | 6302                | 5.4 / 0                 |
| Mage   | A Klingenwirbel                | 1      | 5.5     | 0     | 0         | 2    | 7479                | 5.4 / 0                 |
| Mage   | P Notwehr                      | 1      | 5.5     | 0     | 0         | 1    | 0                   | 5.4 / 0                 |
| Mage   | P Lichtfee                     | 3      | 5.5     | 0     | 0         | 2    | 73                  | 5.4 / 0                 |
| Mage   | A Frostlanze                   | 2      | 5.4     | 0     | 0         | 2    | 8280                | 5.4 / 0                 |
| Mage   | P Splitterschild               | 2      | 5.3     | 0     | 0         | 2    | 317                 | 5.4 / 0                 |
| Mage   | A Sturmtotem                   | 1      | 5.2     | 0     | 0         | 4    | 9699                | 5.4 / 0                 |
| Mage   | P Kriegeratem                  | 1      | 5.2     | 0     | 0         | 3    | 0                   | 5.4 / 0                 |
| Mage   | A Feuerball                    | 1      | 5.1     | 0     | 0         | 4    | 8267                | 5.4 / 0                 |
| Mage   | P Geisterschritt               | 1      | 5.1     | 0     | 0         | 5    | 0                   | 5.4 / 0                 |
| Mage   | P Dornenwall                   | 1      | 5.0     | 0     | 0         | 4    | 423                 | 5.4 / 0                 |
| Ranger | P Geisterschritt               | 1      | 31.3    | 5     | 0         | 9    | 0                   | 6.0 / 0                 |
| Ranger | P Moosgolem                    | 1      | 31.3    | 5     | 0         | 9    | 7                   | 6.0 / 0                 |
| Ranger | A Sturmtotem                   | 2      | 31.1    | 5     | 0         | 9    | 7708                | 6.0 / 0                 |
| Ranger | A Frostlanze                   | 2      | 31.1    | 5     | 0         | 9    | 15723               | 6.0 / 0                 |
| Ranger | P Hirschgeist                  | 1      | 30.9    | 5     | 0         | 9    | 5133                | 6.0 / 0                 |
| Ranger | P Bollwerk                     | 2      | 18.7    | 2     | 0         | 6    | 0                   | 6.0 / 0                 |
| Ranger | P Erneuerung                   | 4      | 18.4    | 2     | 0         | 6    | 0                   | 6.0 / 0                 |
| Ranger | A Sonnenurteil                 | 2      | 18.2    | 2     | 0         | 6    | 3870                | 6.0 / 0                 |
| Ranger | P Kriegeratem                  | 2      | 18.2    | 2     | 0         | 5    | 0                   | 6.0 / 0                 |
| Ranger | A Klingenwirbel                | 3      | 6.1     | 0     | 0         | 7    | 8297                | 6.0 / 0                 |
| Ranger | A Glutspur                     | 3      | 6.1     | 0     | 0         | 3    | 1499                | 6.0 / 0                 |
| Ranger | A Gravitationsbrunnen          | 1      | 6.1     | 0     | 0         | 3    | 10397               | 6.0 / 0                 |
| Ranger | P Dornenwall                   | 3      | 6.0     | 0     | 0         | 4    | 9                   | 6.0 / 0                 |
| Ranger | A Seelenernte                  | 1      | 6.0     | 0     | 0         | 2    | 2823                | 6.0 / 0                 |
| Ranger | P Frosthauch                   | 1      | 6.0     | 0     | 0         | 2    | 0                   | 6.0 / 0                 |
| Ranger | A Feuerball                    | 2      | 5.8     | 0     | 0         | 3    | 8308                | 6.0 / 0                 |
| Ranger | A Bebenschritt                 | 4      | 5.8     | 0     | 0         | 2    | 445                 | 6.0 / 0                 |
| Ranger | A Frostnova                    | 1      | 5.6     | 0     | 0         | 5    | 6469                | 6.0 / 0                 |
| Ranger | P Lebensschild                 | 1      | 5.6     | 0     | 0         | 1    | 0                   | 6.0 / 0                 |
| Ranger | P Splitterschild               | 2      | 5.5     | 0     | 0         | 4    | 973                 | 6.0 / 0                 |

## 11. Kombinationen der aktiven Faehigkeiten

Gleiche Auswahl aktiver Faehigkeiten am Ende des Laufs (ab 2 Laeufen), mit Anteil der Faehigkeiten und der Auto-Hits am Schaden.

(keine Daten)

## 12. Wahlraenge, Fusion und Duo-Karten

Gewaehlte Veraenderung je Faehigkeit und Wahlrang (A oder B) und der Schaden der Faehigkeit je Minute in diesen Laeufen. Ohne Wahl gilt A.

| Faehigkeit          | Rang | A Laeufe | A Schaden/min | B Laeufe | B Schaden/min |
|---------------------|------|----------|---------------|----------|---------------|
| Bebenschritt        | 3    | 2        | 287           | 0        | -             |
| Bebenschritt        | 6    | 0        | -             | 1        | 102           |
| Bebenschritt        | 9    | 0        | -             | 1        | 102           |
| Bollwerk            | 3    | 1        | 0             | 1        | 0             |
| Bollwerk            | 6    | 0        | -             | 1        | 0             |
| Bollwerk            | 9    | 1        | 0             | 0        | -             |
| Dornenwall          | 3    | 1        | 24            | 3        | 9             |
| Dornenwall          | 6    | 1        | 24            | 0        | -             |
| Dornenwall          | 9    | 0        | -             | 1        | 24            |
| Erneuerung          | 3    | 3        | 0             | 3        | 0             |
| Erneuerung          | 6    | 1        | 0             | 1        | 0             |
| Erneuerung          | 9    | 1        | 0             | 1        | 0             |
| Feuerball           | 3    | 0        | -             | 3        | 9174          |
| Feuerball           | 6    | 0        | -             | 1        | 22896         |
| Feuerball           | 9    | 1        | 22896         | 0        | -             |
| Frosthauch          | 3    | 1        | 0             | 1        | 0             |
| Frostlanze          | 3    | 2        | 15723         | 0        | -             |
| Frostlanze          | 6    | 1        | 5197          | 1        | 26249         |
| Frostlanze          | 9    | 1        | 26249         | 1        | 5197          |
| Frostnova           | 3    | 1        | 9720          | 1        | 6469          |
| Geisterschritt      | 3    | 0        | -             | 2        | 0             |
| Geisterschritt      | 6    | 0        | -             | 1        | 0             |
| Geisterschritt      | 9    | 1        | 0             | 0        | -             |
| Glutspur            | 3    | 1        | 1499          | 2        | 1943          |
| Glutspur            | 6    | 1        | 1574          | 1        | 2311          |
| Glutspur            | 9    | 1        | 2311          | 1        | 1574          |
| Gravitationsbrunnen | 3    | 2        | 30329         | 2        | 10384         |
| Gravitationsbrunnen | 6    | 2        | 30329         | 1        | 10372         |
| Gravitationsbrunnen | 9    | 1        | 10372         | 0        | -             |
| Hirschgeist         | 3    | 0        | -             | 1        | 5133          |
| Hirschgeist         | 6    | 0        | -             | 1        | 5133          |
| Hirschgeist         | 9    | 0        | -             | 1        | 5133          |
| Klingenwirbel       | 3    | 0        | -             | 3        | 8297          |
| Klingenwirbel       | 6    | 0        | -             | 2        | 7564          |
| Klingenwirbel       | 9    | 1        | 6017          | 0        | -             |
| Kriegeratem         | 3    | 0        | -             | 2        | 0             |
| Kriegeratem         | 6    | 1        | 0             | 0        | -             |
| Kriegeratem         | 9    | 1        | 0             | 0        | -             |
| Lebensschild        | 3    | 0        | -             | 1        | 55            |
| Lebensschild        | 6    | 1        | 55            | 0        | -             |
| Lichtfee            | 3    | 1        | 161           | 0        | -             |
| Moosgolem           | 3    | 0        | -             | 2        | 617           |
| Moosgolem           | 6    | 0        | -             | 1        | 7             |
| Moosgolem           | 9    | 1        | 7             | 0        | -             |
| Seelenernte         | 3    | 1        | 98168         | 0        | -             |
| Seelenernte         | 6    | 0        | -             | 1        | 98168         |
| Seelenernte         | 9    | 0        | -             | 1        | 98168         |
| Sonnenurteil        | 3    | 4        | 3944          | 1        | 32956         |
| Sonnenurteil        | 6    | 2        | 17779         | 0        | -             |
| Sonnenurteil        | 9    | 0        | -             | 2        | 17779         |
| Splitterschild      | 3    | 2        | 536           | 1        | 1201          |
| Sternenfall         | 3    | 1        | 105472        | 0        | -             |
| Sternenfall         | 6    | 1        | 105472        | 0        | -             |
| Sternenfall         | 9    | 1        | 105472        | 0        | -             |
| Sturmtotem          | 3    | 3        | 9038          | 0        | -             |
| Sturmtotem          | 6    | 2        | 7708          | 0        | -             |
| Sturmtotem          | 9    | 2        | 7708          | 0        | -             |

Laeufe mit Angaben: 12; Fusionen: {"cooldown": 60.0, "cooldown_timer": 0.0, "id": 121.0, "level": 9.0, "name": "So 1, {"cooldown": 60.0, "cooldown_timer": 0.0, "id": 122.0, "level": 9.0, "name": "Em 1, {"cooldown": 150.0, "cooldown_timer": 18.0, "id": 101.0, "level": 9.0, "name": " 1, {"cooldown": 802.0, "cooldown_timer": 101.0, "id": 118.0, "level": 9.0, "name":  1, {"cooldown": 451.0, "cooldown_timer": 191.0, "id": 113.0, "level": 9.0, "name":  1, {"cooldown": 502.0, "cooldown_timer": 240.0, "id": 114.0, "level": 9.0, "name":  1; Duo-Karten: keine

## 13. Erster Sieg je Spielstand

Der Versuch, in dem das Level zum ersten Mal fiel, mit dem Stand an seinem Anfang (ausgegebene Talentpunkte, Ausruestungsteile, Leben) und dem Build am Ende. Ohne Sieg: der beste Versuch (die meisten Bosse).

| Klasse | Bot         | Ergebnis                 | Talente | Teile | Leben | Ausruestung                     | Stufe | Minuten | Bosse | Aktive (Rang)                                              | Passive (Rang)                                          |
|--------|-------------|--------------------------|---------|-------|-------|---------------------------------|-------|---------|-------|------------------------------------------------------------|---------------------------------------------------------|
| Mage   | experienced | kein Sieg in 3, bester 3 | 1       | 1     | 85    | 12% Waffe, 1 Ruestung, 0% Tempo | 17.0  | 5.5     | 0.0   | Sonnenurteil 2, Klingenwirbel 2, Frostlanze 2, Frostnova 2 | Notwehr 1, Frosthauch 1, Lichtfee 4, Splitterschild 4   |
| Mage   | experienced | kein Sieg in 3, bester 3 | 1       | 2     | 85    | 0% Waffe, 3 Ruestung, 0% Tempo  | 23.0  | 6.2     | 0.0   | Gravitationsbrunnen 8, Sonnenurteil 3                      | Lebensschild 8, Erneuerung 3, Lichtfee 1                |
| Ranger | experienced | kein Sieg in 3, bester 3 | 11      | 7     | 114   | 16% Waffe, 8 Ruestung, 0% Tempo | 100.0 | 31.3    | 5.0   | Glutspur 9, Sturmtotem 9, Frostlanze 9, Bebenschritt 9     | Geisterschritt 9, Bollwerk 9, Erneuerung 9, Moosgolem 9 |
| Ranger | experienced | kein Sieg in 3, bester 3 | 1       | 4     | 95    | 13% Waffe, 3 Ruestung, 0% Tempo | 16.0  | 6.1     | 0.0   | Klingenwirbel 7, Gravitationsbrunnen 3, Glutspur 3         | Bollwerk 4                                              |

## 14. Talente der besten Laeufe

Knoten mit Rang in den Laeufen mit den meisten Bossen je Klasse (bei Sieg: die Siege).

- Mage (6 Laeufe, 1 Talentpunkte): m_power 1
- Ranger (2 Laeufe, 14 Talentpunkte): r_core 2, r_string 3, r_tips 2, r_flow 1, r_edge2 2, r_form2 2, r_form3 2, g_vigor 1, r_fast 2

## 7. Tempo der Simulation

118 simulierte Minuten in 86 Rechenminuten je Prozess: 1.4-fache Echtzeit.
