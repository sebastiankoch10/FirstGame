# Spielstand-Simulation: 4 Laeufe aus 4 Spielstaenden

## 1. Versuche, bis ein Level faellt

Median (kleinster-groesster Wert) der Versuche je Spielstand; "offen" = Obergrenze der Versuche erreicht.

| Regel                            | Klasse  | Bot         | Level 1            |
|----------------------------------|---------|-------------|--------------------|
| Talente alle, Ausruestung bleibt | Mage    | experienced | 1 (1-1), offen 0/1 |
| Talente alle, Ausruestung bleibt | Ranger  | experienced | 1 (1-1), offen 0/1 |
| Talente alle, Ausruestung bleibt | Samurai | experienced | 1 (1-1), offen 0/1 |
| Talente alle, Ausruestung bleibt | Sword   | experienced | 1 (1-1), offen 0/1 |

## 2. Verlauf der Versuche

Je Versuch: Stand am Start (ausgegebene Talentpunkte, freie Auto-Hits, Ausruestungsteile) und Ergebnis. Median ueber die Spielstaende.

| Regel                            | Level | Klasse  | Versuch | n | Talente | Hits | Teile | Minuten | Stufe | Kills | Bosse | Leben verloren | geschafft |
|----------------------------------|-------|---------|---------|---|---------|------|-------|---------|-------|-------|-------|----------------|-----------|
| Talente alle, Ausruestung bleibt | 1     | Mage    | 1       | 1 | 0       | 1    | 0     | 31.3    | 93    | 42728 | 6     | 0              | 1/1       |
| Talente alle, Ausruestung bleibt | 1     | Ranger  | 1       | 1 | 0       | 1    | 0     | 31.4    | 104   | 55553 | 6     | 0              | 1/1       |
| Talente alle, Ausruestung bleibt | 1     | Samurai | 1       | 1 | 0       | 1    | 0     | 30.5    | 87    | 38810 | 6     | 0              | 1/1       |
| Talente alle, Ausruestung bleibt | 1     | Sword   | 1       | 1 | 0       | 1    | 0     | 30.7    | 88    | 38398 | 6     | 0              | 1/1       |

## 3. Wo die Laeufe enden

| Regel                            | Level | Klasse  | 0-5 | 5-10 | 10-15 | 15-20 | 20-25 | 25-30 | 30+ | geschafft |
|----------------------------------|-------|---------|-----|------|-------|-------|-------|-------|-----|-----------|
| Talente alle, Ausruestung bleibt | 1     | Mage    | 0   | 0    | 0     | 0     | 0     | 0     | 0   | 1         |
| Talente alle, Ausruestung bleibt | 1     | Ranger  | 0   | 0    | 0     | 0     | 0     | 0     | 0   | 1         |
| Talente alle, Ausruestung bleibt | 1     | Samurai | 0   | 0    | 0     | 0     | 0     | 0     | 0   | 1         |
| Talente alle, Ausruestung bleibt | 1     | Sword   | 0   | 0    | 0     | 0     | 0     | 0     | 0   | 1         |

Woran die Laeufe scheitern (Quelle des toedlichen Treffers):


Erlittener Schaden nach Quelle (Anteil am gesamten erlittenen Schaden):

(keine Daten)

## 4. Bosskaempfe

Verloren = der Lauf endete im Kampf (Tod, Stillstand oder Zeitgrenze). Bossleben am Start enthaelt die Skalierung mit der Spielzeit.

| Level | Boss             | Klasse  | Kaempfe | Siege | Dauer Sieg (s) | Dauer verloren (s) | Bossleben uebrig % | Bossleben Start |
|-------|------------------|---------|---------|-------|----------------|--------------------|--------------------|-----------------|
| 1     | behemoth         | Mage    | 1       | 1     | 33             | -                  | -                  | 12420           |
| 1     | behemoth         | Ranger  | 1       | 1     | 76             | -                  | -                  | 12420           |
| 1     | behemoth         | Samurai | 1       | 1     | 176            | -                  | -                  | 12420           |
| 1     | behemoth         | Sword   | 1       | 1     | 72             | -                  | -                  | 12420           |
| 1     | mini_sentinel    | Mage    | 1       | 1     | 135            | -                  | -                  | 5939            |
| 1     | mini_sentinel    | Ranger  | 1       | 1     | 94             | -                  | -                  | 5940            |
| 1     | mini_sentinel    | Samurai | 1       | 1     | 168            | -                  | -                  | 5939            |
| 1     | mini_sentinel    | Sword   | 1       | 1     | 50             | -                  | -                  | 5939            |
| 1     | mini_thornkeeper | Mage    | 1       | 1     | 29             | -                  | -                  | 36881           |
| 1     | mini_thornkeeper | Ranger  | 1       | 1     | 31             | -                  | -                  | 33119           |
| 1     | mini_thornkeeper | Samurai | 1       | 1     | 10             | -                  | -                  | 33085           |
| 1     | mini_thornkeeper | Sword   | 1       | 1     | 17             | -                  | -                  | 33106           |
| 1     | mini_warden      | Mage    | 1       | 1     | 47             | -                  | -                  | 14268           |
| 1     | mini_warden      | Ranger  | 1       | 1     | 22             | -                  | -                  | 14268           |
| 1     | mini_warden      | Samurai | 1       | 1     | 82             | -                  | -                  | 14267           |
| 1     | mini_warden      | Sword   | 1       | 1     | 28             | -                  | -                  | 14267           |
| 1     | storm_warden     | Mage    | 1       | 1     | 61             | -                  | -                  | 87400           |
| 1     | storm_warden     | Ranger  | 1       | 1     | 73             | -                  | -                  | 87400           |
| 1     | storm_warden     | Samurai | 1       | 1     | 18             | -                  | -                  | 87400           |
| 1     | storm_warden     | Sword   | 1       | 1     | 31             | -                  | -                  | 87400           |
| 1     | twins            | Mage    | 1       | 1     | 21             | -                  | -                  | 39000           |
| 1     | twins            | Ranger  | 1       | 1     | 15             | -                  | -                  | 39000           |
| 1     | twins            | Samurai | 1       | 1     | 2              | -                  | -                  | 39000           |
| 1     | twins            | Sword   | 1       | 1     | 9              | -                  | -                  | 39000           |

Toedliche Bossfaehigkeiten (Nummer oder Name / Art des Treffers):


## 5. Faehigkeiten

Nur Laeufe, in denen die Quelle Schaden gemacht hat. Anteil = Anteil am gesamten Schaden des Laufs; "Boss" = Anteil ihres Schadens, der auf Bosse ging.

| Level | Quelle              | Laeufe | Anteil % | Schaden/min | Kills/min | Boss % | Heilung/min |
|-------|---------------------|--------|----------|-------------|-----------|--------|-------------|
| 1     | Seelenernte         | 2      | 30.8     | 76450       | 413.7     | 3.2    | 0.0         |
| 1     | Kettenblitz         | 3      | 25.7     | 63309       | 398.8     | 3.5    | 0.0         |
| 1     | Sternenfall         | 2      | 19.9     | 54247       | 357.0     | 1.6    | 0.0         |
| 1     | Entladungen         | 2      | 17.6     | 43182       | 213.5     | 3.6    | 0.0         |
| 1     | Reaktionen          | 4      | 16.0     | 37833       | 200.6     | 1.5    | 0.0         |
| 1     | Feuerball           | 3      | 15.6     | 46495       | 233.0     | 0.9    | 0.0         |
| 1     | Sonnenurteil        | 2      | 14.2     | 33743       | 245.5     | 1.4    | 0.0         |
| 1     | Frostnova           | 3      | 5.1      | 12510       | 60.4      | 0.6    | 0.0         |
| 1     | Gravitationsbrunnen | 1      | 5.0      | 11578       | 39.2      | 1.1    | 0.0         |
| 1     | Sturmtotem          | 1      | 4.2      | 10340       | 82.6      | 1.4    | 0.0         |
| 1     | Klingenwirbel       | 2      | 3.6      | 8231        | 31.8      | 25.4   | 0.0         |
| 1     | Frostlanze          | 4      | 2.5      | 6136        | 24.9      | 16.0   | 0.0         |
| 1     | Auto-Hits (Ranger)  | 1      | 1.8      | 5257        | 22.8      | 8.7    | 0.0         |
| 1     | Auto-Hits (Samurai) | 1      | 1.6      | 3704        | 18.5      | 3.8    | 0.0         |
| 1     | Hirschgeist         | 1      | 1.2      | 2863        | 9.7       | 3.9    | 0.0         |
| 1     | Glutspur            | 1      | 1.0      | 2468        | 9.0       | 41.1   | 0.0         |
| 1     | Auto-Hits (Sword)   | 1      | 0.9      | 1971        | 12.3      | 2.6    | 0.0         |
| 1     | Auto-Hits (Mage)    | 1      | 0.9      | 2116        | 11.6      | 11.5   | 0.0         |
| 1     | Frosthauch          | 1      | 0.7      | 1538        | 3.2       | 0.1    | 0.0         |
| 1     | Splitterschild      | 3      | 0.5      | 1235        | 5.8       | 5.1    | 0.0         |
| 1     | Moosgolem           | 2      | 0.1      | 305         | 2.3       | 20.1   | 0.0         |
| 1     | Bebenschritt        | 3      | 0.0      | 126         | 1.4       | 34.7   | 0.0         |
| 1     | Dornenwall          | 3      | 0.0      | 56          | 0.3       | 4.1    | 0.0         |
| 1     | Vitality            | 4      | 0.0      | 0           | 0.0       | 0.0    | 3.4         |

Lesart: Die Werte haengen am Bot. Er waehlt je Lauf zufaellig drei aktive und drei passive Faehigkeiten und bevorzugt sie; Schutzwirkung (Schilde, Frost) misst die Tabelle nicht, nur Schaden und Heilung.

Paare aktiver Faehigkeiten (beide im Build am Ende des Laufs), nur Paare mit mindestens 4 Laeufen:

(keine Daten)

## 6. Tempo eines Laufs je Klasse

Ziele des Nutzers (30.11.): in Akt 1 Level 1 bis Minute 30 Stufe 60-90; Auto-Hits 30-40 % des Schadens; alle Klassen etwa gleich schnell. Stufe und Anteil aus den Zeitproben des Laufs; ein Lauf zaehlt fuer eine Minute nur, wenn er sie erlebt hat (n in Klammern).

| Level | Klasse  | Bot         | Laeufe | Stufe Min 10 | Stufe Min 20 | Stufe Min 30 | Auto-Hits % | Kills/min | Minuten | Bosse |
|-------|---------|-------------|--------|--------------|--------------|--------------|-------------|-----------|---------|-------|
| 1     | Mage    | experienced | 1      | 32 (1)       | 69 (1)       | 92 (1)       | 0.8         | 1408      | 31.3    | 6     |
| 1     | Ranger  | experienced | 1      | 49 (1)       | 86 (1)       | 103 (1)      | 1.8         | 1835      | 31.4    | 6     |
| 1     | Samurai | experienced | 1      | 24 (1)       | 65 (1)       | 86 (1)       | 1.6         | 1288      | 30.5    | 6     |
| 1     | Sword   | experienced | 1      | 19 (1)       | 64 (1)       | 86 (1)       | 0.9         | 1272      | 30.7    | 6     |

Anfang eines Laufs: Stufe bei Minute 2 und 5, belegte Plaetze (von 6) bei Minute 2, lebende Gegner bei Minute 5.

| Level | Klasse  | Bot         | Stufe Min 2 | Plaetze Min 2 | Stufe Min 5 | Gegner Min 5 |
|-------|---------|-------------|-------------|---------------|-------------|--------------|
| 1     | Mage    | experienced | 8 (1)       | 2 (1)         | 14 (1)      | 192 (1)      |
| 1     | Ranger  | experienced | 9 (1)       | 3 (1)         | 22 (1)      | 112 (1)      |
| 1     | Samurai | experienced | 9 (1)       | 3 (1)         | 14 (1)      | 239 (1)      |
| 1     | Sword   | experienced | 9 (1)       | 7 (1)         | 13 (1)      | 300 (1)      |

## 8. Schaden nach Art

Median des Anteils am Schaden eines Laufs, nach Klasse und Versuchsgruppe (frueh 1-3, mitte 4-6, spaet 7+).

| Klasse  | Versuche | Laeufe | Auto-Hits | aktive Faehigkeiten | Passiva und Begleiter | Entladungen | Reaktionen |
|---------|----------|--------|-----------|---------------------|-----------------------|-------------|------------|
| Mage    | 1-3      | 1      | 0.9       | 53.7                | 1.7                   | 33.6        | 10.1       |
| Ranger  | 1-3      | 1      | 1.8       | 74.7                | 0.0                   | 0.0         | 23.5       |
| Samurai | 1-3      | 1      | 1.6       | 74.9                | 1.6                   | 0.0         | 21.9       |
| Sword   | 1-3      | 1      | 0.9       | 89.6                | 0.5                   | 1.5         | 7.5        |

## 9. Heilung und erlittener Schaden

Heilung je Quelle ueber alle Laeufe (Summe, je Minute im Median der Laeufe mit dieser Quelle) und Anteil an der gesamten Heilung. Schilde, Frost und Ausweichen misst die Tabelle nicht.

| Quelle   | Laeufe | Heilung/min | Anteil % |
|----------|--------|-------------|----------|
| Vitality | 4      | 3.4         | 100.0    |

Erlittener Schaden und Heilung je Minute, Lebenspunkte am Ende:

| Klasse  | Versuche | Laeufe | Schaden erlitten/min | Heilung/min | Leben max |
|---------|----------|--------|----------------------|-------------|-----------|
| Mage    | 1-3      | 1      | 0                    | 4           | 195       |
| Ranger  | 1-3      | 1      | 0                    | 4           | 219       |
| Samurai | 1-3      | 1      | 0                    | 3           | 223       |
| Sword   | 1-3      | 1      | 0                    | 3           | 224       |

## 10. Faehigkeiten im Build und Fortschritt

Jede Faehigkeit im Build am Ende eines Laufs: wie lange diese Laeufe dauerten, wie viele Bosse fielen, wie oft das Level geschafft wurde, Rang am Ende und ihr eigener Schaden je Minute. Vergleich: alle Laeufe derselben Klasse.

| Klasse  | Faehigkeit (A aktiv, P passiv) | Laeufe | Minuten | Bosse | geschafft | Rang | eigener Schaden/min | Klasse: Minuten / Bosse |
|---------|--------------------------------|--------|---------|-------|-----------|------|---------------------|-------------------------|
| Mage    | A Kettenblitz                  | 1      | 31.3    | 6     | 1         | 9    | 63309               | 31.3 / 6                |
| Mage    | A Sturmtotem                   | 1      | 31.3    | 6     | 1         | 9    | 10340               | 31.3 / 6                |
| Mage    | A Frostnova                    | 1      | 31.3    | 6     | 1         | 9    | 12510               | 31.3 / 6                |
| Mage    | A Frostlanze                   | 1      | 31.3    | 6     | 1         | 9    | 3358                | 31.3 / 6                |
| Mage    | P Lebensschild                 | 1      | 31.3    | 6     | 1         | 9    | 0                   | 31.3 / 6                |
| Mage    | P Splitterschild               | 1      | 31.3    | 6     | 1         | 9    | 1235                | 31.3 / 6                |
| Mage    | P Hirschgeist                  | 1      | 31.3    | 6     | 1         | 9    | 2863                | 31.3 / 6                |
| Mage    | P Dornenwall                   | 1      | 31.3    | 6     | 1         | 9    | 7                   | 31.3 / 6                |
| Ranger  | A Feuerball                    | 1      | 31.4    | 6     | 1         | 9    | 46495               | 31.4 / 6                |
| Ranger  | A Bebenschritt                 | 1      | 31.4    | 6     | 1         | 9    | 126                 | 31.4 / 6                |
| Ranger  | A Kettenblitz                  | 1      | 31.4    | 6     | 1         | 9    | 23851               | 31.4 / 6                |
| Ranger  | A Frostlanze                   | 1      | 31.4    | 6     | 1         | 9    | 9158                | 31.4 / 6                |
| Ranger  | P Lebensschild                 | 1      | 31.4    | 6     | 1         | 9    | 0                   | 31.4 / 6                |
| Ranger  | P Moosgolem                    | 1      | 31.4    | 6     | 1         | 9    | 21                  | 31.4 / 6                |
| Ranger  | P Geisterschritt               | 1      | 31.4    | 6     | 1         | 9    | 0                   | 31.4 / 6                |
| Ranger  | P Notwehr                      | 1      | 31.4    | 6     | 1         | 9    | 0                   | 31.4 / 6                |
| Samurai | A Bebenschritt                 | 1      | 30.5    | 6     | 1         | 9    | 861                 | 30.5 / 6                |
| Samurai | A Sonnenurteil                 | 1      | 30.5    | 6     | 1         | 9    | 40414               | 30.5 / 6                |
| Samurai | A Klingenwirbel                | 1      | 30.5    | 6     | 1         | 9    | 16140               | 30.5 / 6                |
| Samurai | A Gravitationsbrunnen          | 1      | 30.5    | 6     | 1         | 9    | 11578               | 30.5 / 6                |
| Samurai | P Moosgolem                    | 1      | 30.5    | 6     | 1         | 9    | 589                 | 30.5 / 6                |
| Samurai | P Splitterschild               | 1      | 30.5    | 6     | 1         | 9    | 1613                | 30.5 / 6                |
| Samurai | P Dornenwall                   | 1      | 30.5    | 6     | 1         | 9    | 56                  | 30.5 / 6                |
| Samurai | P Frosthauch                   | 1      | 30.5    | 6     | 1         | 9    | 1538                | 30.5 / 6                |
| Sword   | A Feuerball                    | 1      | 30.7    | 6     | 1         | 9    | 52726               | 30.7 / 6                |
| Sword   | A Seelenernte                  | 1      | 30.7    | 6     | 1         | 9    | 96768               | 30.7 / 6                |
| Sword   | A Frostlanze                   | 1      | 30.7    | 6     | 1         | 9    | 7707                | 30.7 / 6                |
| Sword   | A Bebenschritt                 | 1      | 30.7    | 6     | 1         | 9    | 49                  | 30.7 / 6                |
| Sword   | P Erneuerung                   | 1      | 30.7    | 6     | 1         | 9    | 0                   | 30.7 / 6                |
| Sword   | P Bollwerk                     | 1      | 30.7    | 6     | 1         | 9    | 0                   | 30.7 / 6                |
| Sword   | P Splitterschild               | 1      | 30.7    | 6     | 1         | 9    | 555                 | 30.7 / 6                |
| Sword   | P Dornenwall                   | 1      | 30.7    | 6     | 1         | 9    | 592                 | 30.7 / 6                |

## 11. Kombinationen der aktiven Faehigkeiten

Gleiche Auswahl aktiver Faehigkeiten am Ende des Laufs (ab 2 Laeufen), mit Anteil der Faehigkeiten und der Auto-Hits am Schaden.

(keine Daten)

## 12. Wahlraenge, Fusion und Duo-Karten

Gewaehlte Veraenderung je Faehigkeit und Wahlrang (A oder B) und der Schaden der Faehigkeit je Minute in diesen Laeufen. Ohne Wahl gilt A.

| Faehigkeit          | Rang | A Laeufe | A Schaden/min | B Laeufe | B Schaden/min |
|---------------------|------|----------|---------------|----------|---------------|
| Bebenschritt        | 3    | 2        | 87            | 1        | 861           |
| Bebenschritt        | 6    | 1        | 126           | 2        | 455           |
| Bebenschritt        | 9    | 1        | 861           | 2        | 87            |
| Bollwerk            | 3    | 1        | 0             | 0        | -             |
| Bollwerk            | 6    | 1        | 0             | 0        | -             |
| Bollwerk            | 9    | 1        | 0             | 0        | -             |
| Dornenwall          | 3    | 2        | 324           | 1        | 7             |
| Dornenwall          | 6    | 3        | 56            | 0        | -             |
| Dornenwall          | 9    | 2        | 300           | 1        | 56            |
| Erneuerung          | 3    | 1        | 0             | 0        | -             |
| Erneuerung          | 6    | 0        | -             | 1        | 0             |
| Erneuerung          | 9    | 1        | 0             | 0        | -             |
| Feuerball           | 3    | 1        | 52726         | 2        | 29935         |
| Feuerball           | 6    | 2        | 33050         | 1        | 46495         |
| Feuerball           | 9    | 1        | 13374         | 2        | 49610         |
| Frosthauch          | 3    | 1        | 1538          | 0        | -             |
| Frosthauch          | 6    | 0        | -             | 1        | 1538          |
| Frosthauch          | 9    | 1        | 1538          | 0        | -             |
| Frostlanze          | 3    | 3        | 7707          | 1        | 3358          |
| Frostlanze          | 6    | 2        | 3961          | 2        | 8433          |
| Frostlanze          | 9    | 2        | 8433          | 2        | 3961          |
| Frostnova           | 3    | 2        | 13036         | 1        | 9776          |
| Frostnova           | 6    | 2        | 11143         | 1        | 13562         |
| Frostnova           | 9    | 3        | 12510         | 0        | -             |
| Geisterschritt      | 3    | 1        | 0             | 0        | -             |
| Geisterschritt      | 6    | 1        | 0             | 0        | -             |
| Geisterschritt      | 9    | 1        | 0             | 0        | -             |
| Glutspur            | 3    | 1        | 2468          | 0        | -             |
| Glutspur            | 6    | 1        | 2468          | 0        | -             |
| Glutspur            | 9    | 1        | 2468          | 0        | -             |
| Gravitationsbrunnen | 3    | 1        | 11578         | 0        | -             |
| Gravitationsbrunnen | 6    | 0        | -             | 1        | 11578         |
| Gravitationsbrunnen | 9    | 0        | -             | 1        | 11578         |
| Hirschgeist         | 3    | 1        | 2863          | 0        | -             |
| Hirschgeist         | 6    | 1        | 2863          | 0        | -             |
| Hirschgeist         | 9    | 0        | -             | 1        | 2863          |
| Kettenblitz         | 3    | 2        | 81523         | 1        | 23851         |
| Kettenblitz         | 6    | 2        | 61795         | 1        | 63309         |
| Kettenblitz         | 9    | 1        | 63309         | 2        | 61795         |
| Klingenwirbel       | 3    | 0        | -             | 2        | 8231          |
| Klingenwirbel       | 6    | 2        | 8231          | 0        | -             |
| Klingenwirbel       | 9    | 1        | 16140         | 1        | 323           |
| Lebensschild        | 3    | 0        | -             | 2        | 0             |
| Lebensschild        | 6    | 1        | 0             | 1        | 0             |
| Lebensschild        | 9    | 0        | -             | 2        | 0             |
| Moosgolem           | 3    | 2        | 305           | 0        | -             |
| Moosgolem           | 6    | 0        | -             | 2        | 305           |
| Moosgolem           | 9    | 2        | 305           | 0        | -             |
| Notwehr             | 3    | 1        | 0             | 0        | -             |
| Notwehr             | 6    | 1        | 0             | 0        | -             |
| Notwehr             | 9    | 0        | -             | 1        | 0             |
| Seelenernte         | 3    | 2        | 76450         | 0        | -             |
| Seelenernte         | 6    | 2        | 76450         | 0        | -             |
| Seelenernte         | 9    | 0        | -             | 2        | 76450         |
| Sonnenurteil        | 3    | 1        | 40414         | 1        | 27072         |
| Sonnenurteil        | 6    | 1        | 40414         | 1        | 27072         |
| Sonnenurteil        | 9    | 1        | 27072         | 1        | 40414         |
| Splitterschild      | 3    | 3        | 1235          | 0        | -             |
| Splitterschild      | 6    | 3        | 1235          | 0        | -             |
| Splitterschild      | 9    | 3        | 1235          | 0        | -             |
| Sternenfall         | 3    | 1        | 76445         | 1        | 32050         |
| Sternenfall         | 6    | 1        | 76445         | 1        | 32050         |
| Sternenfall         | 9    | 2        | 54247         | 0        | -             |
| Sturmtotem          | 3    | 0        | -             | 1        | 10340         |
| Sturmtotem          | 6    | 1        | 10340         | 0        | -             |
| Sturmtotem          | 9    | 0        | -             | 1        | 10340         |

Laeufe mit Angaben: 4; Fusionen: {"cooldown": 488.0, "cooldown_timer": 0.0, "id": 113.0, "level": 9.0, "name": "S 2, {"cooldown": 163.0, "cooldown_timer": 0.0, "id": 101.0, "level": 9.0, "name": "F 1, {"cooldown": 868.0, "cooldown_timer": 0.0, "id": 118.0, "level": 9.0, "name": "S 1, {"cooldown": 60.0, "cooldown_timer": 0.0, "id": 122.0, "level": 9.0, "name": "Em 1, {"cooldown": 290.0, "cooldown_timer": 86.0, "id": 104.0, "level": 9.0, "name": " 1, {"cooldown": 60.0, "cooldown_timer": 0.0, "id": 121.0, "level": 9.0, "name": "So 1, {"cooldown": 190.0, "cooldown_timer": 0.0, "id": 103.0, "level": 9.0, "name": "L 1, {"cooldown": 136.0, "cooldown_timer": 0.0, "id": 123.0, "level": 9.0, "name": "F 1, {"cooldown": 325.0, "cooldown_timer": 154.0, "id": 104.0, "level": 9.0, "name":  1, {"cooldown": 54.0, "cooldown_timer": 33.0, "id": 119.0, "level": 9.0, "name": "B 1; Duo-Karten: keine

## 13. Erster Sieg je Spielstand

Der Versuch, in dem das Level zum ersten Mal fiel, mit dem Stand an seinem Anfang (ausgegebene Talentpunkte, Ausruestungsteile, Leben) und dem Build am Ende. Ohne Sieg: der beste Versuch (die meisten Bosse).

| Klasse  | Bot         | Ergebnis          | Talente | Teile | Leben | Ausruestung                      | Stufe | Minuten | Bosse | Aktive (Rang)                                                          | Passive (Rang)                                                |
|---------|-------------|-------------------|---------|-------|-------|----------------------------------|-------|---------|-------|------------------------------------------------------------------------|---------------------------------------------------------------|
| Mage    | experienced | Sieg in Versuch 1 | 0       | 0     | 85    | 27% Waffe, 8 Ruestung, 0% Tempo  | 93.0  | 31.3    | 6.0   | Kettenblitz 9, Sturmtotem 9, Frostnova 9, Frostlanze 9                 | Lebensschild 9, Splitterschild 9, Hirschgeist 9, Dornenwall 9 |
| Ranger  | experienced | Sieg in Versuch 1 | 0       | 0     | 95    | 28% Waffe, 8 Ruestung, 15% Tempo | 104.0 | 31.4    | 6.0   | Feuerball 9, Bebenschritt 9, Kettenblitz 9, Frostlanze 9               | Lebensschild 9, Moosgolem 9, Geisterschritt 9, Notwehr 9      |
| Samurai | experienced | Sieg in Versuch 1 | 0       | 0     | 120   | 27% Waffe, 7 Ruestung, 16% Tempo | 87.0  | 30.5    | 6.0   | Bebenschritt 9, Sonnenurteil 9, Klingenwirbel 9, Gravitationsbrunnen 9 | Moosgolem 9, Splitterschild 9, Dornenwall 9, Frosthauch 9     |
| Sword   | experienced | Sieg in Versuch 1 | 0       | 0     | 120   | 16% Waffe, 8 Ruestung, 0% Tempo  | 88.0  | 30.7    | 6.0   | Feuerball 9, Seelenernte 9, Frostlanze 9, Bebenschritt 9               | Erneuerung 9, Bollwerk 9, Splitterschild 9, Dornenwall 9      |

## 14. Talente der besten Laeufe

Knoten mit Rang in den Laeufen mit den meisten Bossen je Klasse (bei Sieg: die Siege).

- Mage (1 Laeufe, 0 Talentpunkte): 
- Ranger (1 Laeufe, 0 Talentpunkte): 
- Samurai (1 Laeufe, 0 Talentpunkte): 
- Sword (1 Laeufe, 0 Talentpunkte): 

## 7. Tempo der Simulation

124 simulierte Minuten in 142 Rechenminuten je Prozess: 0.9-fache Echtzeit.
