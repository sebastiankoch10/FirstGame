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
| Talente alle, Ausruestung bleibt | 1     | Mage    | 1       | 1 | 0       | 1    | 0     | 31.8    | 76    | 40157 | 6     | 0              | 1/1       |
| Talente alle, Ausruestung bleibt | 1     | Ranger  | 1       | 1 | 0       | 1    | 0     | 31.9    | 88    | 53410 | 6     | 0              | 1/1       |
| Talente alle, Ausruestung bleibt | 1     | Samurai | 1       | 1 | 0       | 1    | 0     | 31.7    | 65    | 29977 | 6     | 0              | 1/1       |
| Talente alle, Ausruestung bleibt | 1     | Sword   | 1       | 1 | 0       | 1    | 0     | 32.3    | 83    | 49604 | 6     | 0              | 1/1       |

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
| 1     | behemoth         | Mage    | 1       | 1     | 30             | -                  | -                  | 12420           |
| 1     | behemoth         | Ranger  | 1       | 1     | 57             | -                  | -                  | 12420           |
| 1     | behemoth         | Samurai | 1       | 1     | 122            | -                  | -                  | 12420           |
| 1     | behemoth         | Sword   | 1       | 1     | 26             | -                  | -                  | 12420           |
| 1     | mini_sentinel    | Mage    | 1       | 1     | 271            | -                  | -                  | 5939            |
| 1     | mini_sentinel    | Ranger  | 1       | 1     | 20             | -                  | -                  | 5939            |
| 1     | mini_sentinel    | Samurai | 1       | 1     | 238            | -                  | -                  | 5940            |
| 1     | mini_sentinel    | Sword   | 1       | 1     | 40             | -                  | -                  | 5939            |
| 1     | mini_thornkeeper | Mage    | 1       | 1     | 35             | -                  | -                  | 48449           |
| 1     | mini_thornkeeper | Ranger  | 1       | 1     | 37             | -                  | -                  | 48562           |
| 1     | mini_thornkeeper | Samurai | 1       | 1     | 33             | -                  | -                  | 48589           |
| 1     | mini_thornkeeper | Sword   | 1       | 1     | 40             | -                  | -                  | 48564           |
| 1     | mini_warden      | Mage    | 1       | 1     | 65             | -                  | -                  | 17835           |
| 1     | mini_warden      | Ranger  | 1       | 1     | 52             | -                  | -                  | 17834           |
| 1     | mini_warden      | Samurai | 1       | 1     | 36             | -                  | -                  | 17834           |
| 1     | mini_warden      | Sword   | 1       | 1     | 8              | -                  | -                  | 17833           |
| 1     | storm_warden     | Mage    | 1       | 1     | 98             | -                  | -                  | 133400          |
| 1     | storm_warden     | Ranger  | 1       | 1     | 104            | -                  | -                  | 133400          |
| 1     | storm_warden     | Samurai | 1       | 1     | 91             | -                  | -                  | 133400          |
| 1     | storm_warden     | Sword   | 1       | 1     | 127            | -                  | -                  | 133400          |
| 1     | twins            | Mage    | 1       | 1     | 51             | -                  | -                  | 46800           |
| 1     | twins            | Ranger  | 1       | 1     | 32             | -                  | -                  | 46800           |
| 1     | twins            | Samurai | 1       | 1     | 44             | -                  | -                  | 46800           |
| 1     | twins            | Sword   | 1       | 1     | 11             | -                  | -                  | 46800           |

Toedliche Bossfaehigkeiten (Nummer oder Name / Art des Treffers):


## 5. Faehigkeiten

Nur Laeufe, in denen die Quelle Schaden gemacht hat. Anteil = Anteil am gesamten Schaden des Laufs; "Boss" = Anteil ihres Schadens, der auf Bosse ging.

| Level | Quelle              | Laeufe | Anteil % | Schaden/min | Kills/min | Boss % | Heilung/min |
|-------|---------------------|--------|----------|-------------|-----------|--------|-------------|
| 1     | Feuerball           | 3      | 33.3     | 90373       | 477.3     | 1.1    | 0.0         |
| 1     | Seelenernte         | 2      | 27.3     | 74834       | 431.5     | 3.8    | 0.0         |
| 1     | Kettenblitz         | 1      | 24.8     | 57224       | 359.9     | 9.2    | 0.0         |
| 1     | Sonnenurteil        | 2      | 18.0     | 34567       | 246.5     | 2.0    | 0.0         |
| 1     | Frostlanze          | 2      | 16.5     | 29979       | 150.4     | 21.7   | 0.0         |
| 1     | Reaktionen          | 4      | 13.7     | 27696       | 159.9     | 1.5    | 0.0         |
| 1     | Sturmtotem          | 1      | 9.2      | 21259       | 174.3     | 1.6    | 0.0         |
| 1     | Klingenwirbel       | 2      | 8.8      | 15516       | 49.1      | 20.5   | 0.0         |
| 1     | Sternenfall         | 3      | 3.6      | 10340       | 64.4      | 10.1   | 0.0         |
| 1     | Frostnova           | 2      | 3.6      | 10034       | 52.7      | 2.0    | 0.0         |
| 1     | Entladungen         | 3      | 3.1      | 8296        | 25.1      | 16.7   | 0.0         |
| 1     | Auto-Hits (Samurai) | 1      | 3.0      | 5210        | 22.9      | 2.9    | 0.0         |
| 1     | Auto-Hits (Ranger)  | 1      | 2.9      | 8241        | 30.9      | 6.0    | 0.0         |
| 1     | Hirschgeist         | 1      | 2.1      | 4865        | 15.3      | 5.8    | 0.0         |
| 1     | Gravitationsbrunnen | 2      | 1.8      | 4601        | 9.8       | 8.1    | 0.0         |
| 1     | Auto-Hits (Mage)    | 1      | 1.0      | 2240        | 13.0      | 20.1   | 0.0         |
| 1     | Frosthauch          | 1      | 0.6      | 1089        | 4.5       | 0.0    | 0.0         |
| 1     | Auto-Hits (Sword)   | 1      | 0.5      | 1361        | 7.8       | 7.2    | 0.0         |
| 1     | Splitterschild      | 2      | 0.4      | 899         | 3.8       | 13.5   | 0.0         |
| 1     | Glutspur            | 1      | 0.4      | 1045        | 0.0       | 99.4   | 0.0         |
| 1     | Dornenwall          | 2      | 0.2      | 277         | 1.8       | 25.0   | 0.0         |
| 1     | Moosgolem           | 2      | 0.1      | 263         | 2.0       | 40.7   | 0.0         |
| 1     | Bebenschritt        | 3      | 0.1      | 105         | 0.6       | 11.8   | 0.0         |
| 1     | Vitality            | 4      | 0.0      | 0           | 0.0       | 0.0    | 2.9         |

Lesart: Die Werte haengen am Bot. Er waehlt je Lauf zufaellig drei aktive und drei passive Faehigkeiten und bevorzugt sie; Schutzwirkung (Schilde, Frost) misst die Tabelle nicht, nur Schaden und Heilung.

Paare aktiver Faehigkeiten (beide im Build am Ende des Laufs), nur Paare mit mindestens 4 Laeufen:

(keine Daten)

## 6. Tempo eines Laufs je Klasse

Ziele des Nutzers (30.11.): in Akt 1 Level 1 bis Minute 30 Stufe 60-90; Auto-Hits 30-40 % des Schadens; alle Klassen etwa gleich schnell. Stufe und Anteil aus den Zeitproben des Laufs; ein Lauf zaehlt fuer eine Minute nur, wenn er sie erlebt hat (n in Klammern).

| Level | Klasse  | Bot         | Laeufe | Stufe Min 10 | Stufe Min 20 | Stufe Min 30 | Auto-Hits % | Kills/min | Minuten | Bosse |
|-------|---------|-------------|--------|--------------|--------------|--------------|-------------|-----------|---------|-------|
| 1     | Mage    | experienced | 1      | 24 (1)       | 56 (1)       | 76 (1)       | 0.9         | 1317      | 31.8    | 6     |
| 1     | Ranger  | experienced | 1      | 39 (1)       | 68 (1)       | 78 (1)       | 2.9         | 1758      | 31.9    | 6     |
| 1     | Samurai | experienced | 1      | 21 (1)       | 47 (1)       | 65 (1)       | 3.1         | 980       | 31.7    | 6     |
| 1     | Sword   | experienced | 1      | 28 (1)       | 67 (1)       | 82 (1)       | 0.5         | 1625      | 32.3    | 6     |

Anfang eines Laufs: Stufe bei Minute 2 und 5, belegte Plaetze (von 6) bei Minute 2, lebende Gegner bei Minute 5.

| Level | Klasse  | Bot         | Stufe Min 2 | Plaetze Min 2 | Stufe Min 5 | Gegner Min 5 |
|-------|---------|-------------|-------------|---------------|-------------|--------------|
| 1     | Mage    | experienced | 8 (1)       | 2 (1)         | 12 (1)      | 193 (1)      |
| 1     | Ranger  | experienced | 8 (1)       | 2 (1)         | 15 (1)      | 108 (1)      |
| 1     | Samurai | experienced | 8 (1)       | 3 (1)         | 11 (1)      | 274 (1)      |
| 1     | Sword   | experienced | 9 (1)       | 6 (1)         | 13 (1)      | 249 (1)      |

## 8. Schaden nach Art

Median des Anteils am Schaden eines Laufs, nach Klasse und Versuchsgruppe (frueh 1-3, mitte 4-6, spaet 7+).

| Klasse  | Versuche | Laeufe | Auto-Hits | aktive Faehigkeiten | Passiva und Begleiter | Entladungen | Reaktionen |
|---------|----------|--------|-----------|---------------------|-----------------------|-------------|------------|
| Mage    | 1-3      | 1      | 1.0       | 66.1                | 2.1                   | 30.6        | 0.2        |
| Ranger  | 1-3      | 1      | 2.9       | 65.1                | 0.0                   | 0.2         | 31.8       |
| Samurai | 1-3      | 1      | 3.0       | 75.7                | 1.8                   | 0.0         | 19.5       |
| Sword   | 1-3      | 1      | 0.5       | 88.3                | 0.3                   | 3.1         | 7.8        |

## 9. Heilung und erlittener Schaden

Heilung je Quelle ueber alle Laeufe (Summe, je Minute im Median der Laeufe mit dieser Quelle) und Anteil an der gesamten Heilung. Schilde, Frost und Ausweichen misst die Tabelle nicht.

| Quelle   | Laeufe | Heilung/min | Anteil % |
|----------|--------|-------------|----------|
| Vitality | 4      | 2.9         | 100.0    |

Erlittener Schaden und Heilung je Minute, Lebenspunkte am Ende:

| Klasse  | Versuche | Laeufe | Schaden erlitten/min | Heilung/min | Leben max |
|---------|----------|--------|----------------------|-------------|-----------|
| Mage    | 1-3      | 1      | 0                    | 3           | 175       |
| Ranger  | 1-3      | 1      | 0                    | 3           | 199       |
| Samurai | 1-3      | 1      | 0                    | 2           | 197       |
| Sword   | 1-3      | 1      | 0                    | 3           | 218       |

## 10. Faehigkeiten im Build und Fortschritt

Jede Faehigkeit im Build am Ende eines Laufs: wie lange diese Laeufe dauerten, wie viele Bosse fielen, wie oft das Level geschafft wurde, Rang am Ende und ihr eigener Schaden je Minute. Vergleich: alle Laeufe derselben Klasse.

| Klasse  | Faehigkeit (A aktiv, P passiv) | Laeufe | Minuten | Bosse | geschafft | Rang | eigener Schaden/min | Klasse: Minuten / Bosse |
|---------|--------------------------------|--------|---------|-------|-----------|------|---------------------|-------------------------|
| Mage    | A Kettenblitz                  | 1      | 31.8    | 6     | 1         | 9    | 57224               | 31.8 / 6                |
| Mage    | A Sturmtotem                   | 1      | 31.8    | 6     | 1         | 9    | 21259               | 31.8 / 6                |
| Mage    | A Gravitationsbrunnen          | 1      | 31.8    | 6     | 1         | 9    | 3454                | 31.8 / 6                |
| Mage    | A Klingenwirbel                | 1      | 31.8    | 6     | 1         | 9    | 717                 | 31.8 / 6                |
| Mage    | P Lebensschild                 | 1      | 31.8    | 6     | 1         | 9    | 0                   | 31.8 / 6                |
| Mage    | P Hirschgeist                  | 1      | 31.8    | 6     | 1         | 9    | 4865                | 31.8 / 6                |
| Mage    | P Splitterschild               | 1      | 31.8    | 6     | 1         | 9    | 0                   | 31.8 / 6                |
| Mage    | P Notwehr                      | 1      | 31.8    | 6     | 1         | 9    | 0                   | 31.8 / 6                |
| Ranger  | A Feuerball                    | 1      | 31.9    | 6     | 1         | 9    | 125954              | 31.9 / 6                |
| Ranger  | A Frostnova                    | 1      | 31.9    | 6     | 1         | 9    | 12301               | 31.9 / 6                |
| Ranger  | A Frostlanze                   | 1      | 31.9    | 6     | 1         | 9    | 6511                | 31.9 / 6                |
| Ranger  | A Glutspur                     | 1      | 31.9    | 6     | 1         | 9    | 1045                | 31.9 / 6                |
| Ranger  | P Geisterschritt               | 1      | 31.9    | 6     | 1         | 9    | 0                   | 31.9 / 6                |
| Ranger  | P Moosgolem                    | 1      | 31.9    | 6     | 1         | 9    | 29                  | 31.9 / 6                |
| Ranger  | P Lebensschild                 | 1      | 31.9    | 6     | 1         | 9    | 0                   | 31.9 / 6                |
| Ranger  | P Notwehr                      | 1      | 31.9    | 6     | 1         | 9    | 0                   | 31.9 / 6                |
| Samurai | A Bebenschritt                 | 1      | 31.7    | 6     | 1         | 9    | 105                 | 31.7 / 6                |
| Samurai | A Sonnenurteil                 | 1      | 31.7    | 6     | 1         | 9    | 43936               | 31.7 / 6                |
| Samurai | A Klingenwirbel                | 1      | 31.7    | 6     | 1         | 9    | 30315               | 31.7 / 6                |
| Samurai | A Sternenfall                  | 1      | 31.7    | 6     | 1         | 9    | 4316                | 31.7 / 6                |
| Samurai | P Moosgolem                    | 1      | 31.7    | 6     | 1         | 9    | 497                 | 31.7 / 6                |
| Samurai | P Dornenwall                   | 1      | 31.7    | 6     | 1         | 9    | 493                 | 31.7 / 6                |
| Samurai | P Frosthauch                   | 1      | 31.7    | 6     | 1         | 9    | 1089                | 31.7 / 6                |
| Samurai | P Splitterschild               | 1      | 31.7    | 6     | 1         | 9    | 1082                | 31.7 / 6                |
| Sword   | A Feuerball                    | 1      | 32.3    | 6     | 1         | 9    | 90373               | 32.3 / 6                |
| Sword   | A Seelenernte                  | 1      | 32.3    | 6     | 1         | 9    | 120524              | 32.3 / 6                |
| Sword   | A Bebenschritt                 | 1      | 32.3    | 6     | 1         | 9    | 578                 | 32.3 / 6                |
| Sword   | A Gravitationsbrunnen          | 1      | 32.3    | 6     | 1         | 9    | 5749                | 32.3 / 6                |
| Sword   | P Erneuerung                   | 1      | 32.3    | 6     | 1         | 9    | 0                   | 32.3 / 6                |
| Sword   | P Bollwerk                     | 1      | 32.3    | 6     | 1         | 9    | 0                   | 32.3 / 6                |
| Sword   | P Splitterschild               | 1      | 32.3    | 6     | 1         | 9    | 716                 | 32.3 / 6                |
| Sword   | P Dornenwall                   | 1      | 32.3    | 6     | 1         | 9    | 61                  | 32.3 / 6                |

## 11. Kombinationen der aktiven Faehigkeiten

Gleiche Auswahl aktiver Faehigkeiten am Ende des Laufs (ab 2 Laeufen), mit Anteil der Faehigkeiten und der Auto-Hits am Schaden.

(keine Daten)

## 12. Wahlraenge, Fusion und Duo-Karten

Gewaehlte Veraenderung je Faehigkeit und Wahlrang (A oder B) und der Schaden der Faehigkeit je Minute in diesen Laeufen. Ohne Wahl gilt A.

| Faehigkeit          | Rang | A Laeufe | A Schaden/min | B Laeufe | B Schaden/min |
|---------------------|------|----------|---------------|----------|---------------|
| Bebenschritt        | 3    | 1        | 105           | 2        | 313           |
| Bebenschritt        | 6    | 3        | 105           | 0        | -             |
| Bebenschritt        | 9    | 2        | 313           | 1        | 105           |
| Bollwerk            | 3    | 0        | -             | 1        | 0             |
| Bollwerk            | 6    | 0        | -             | 1        | 0             |
| Bollwerk            | 9    | 0        | -             | 1        | 0             |
| Dornenwall          | 3    | 1        | 493           | 1        | 61            |
| Dornenwall          | 6    | 1        | 61            | 1        | 493           |
| Dornenwall          | 9    | 1        | 61            | 1        | 493           |
| Erneuerung          | 3    | 1        | 0             | 0        | -             |
| Erneuerung          | 6    | 0        | -             | 1        | 0             |
| Erneuerung          | 9    | 0        | -             | 1        | 0             |
| Feuerball           | 3    | 3        | 90373         | 0        | -             |
| Feuerball           | 6    | 3        | 90373         | 0        | -             |
| Feuerball           | 9    | 1        | 44662         | 2        | 108164        |
| Frosthauch          | 3    | 0        | -             | 1        | 1089          |
| Frosthauch          | 6    | 0        | -             | 1        | 1089          |
| Frosthauch          | 9    | 1        | 1089          | 0        | -             |
| Frostlanze          | 3    | 0        | -             | 2        | 29979         |
| Frostlanze          | 6    | 1        | 6511          | 1        | 53447         |
| Frostlanze          | 9    | 1        | 53447         | 1        | 6511          |
| Frostnova           | 3    | 0        | -             | 2        | 10034         |
| Frostnova           | 6    | 2        | 10034         | 0        | -             |
| Frostnova           | 9    | 1        | 12301         | 1        | 7767          |
| Geisterschritt      | 3    | 1        | 0             | 0        | -             |
| Geisterschritt      | 6    | 1        | 0             | 0        | -             |
| Geisterschritt      | 9    | 1        | 0             | 0        | -             |
| Glutspur            | 3    | 1        | 1045          | 0        | -             |
| Glutspur            | 6    | 0        | -             | 1        | 1045          |
| Glutspur            | 9    | 1        | 1045          | 0        | -             |
| Gravitationsbrunnen | 3    | 1        | 5749          | 1        | 3454          |
| Gravitationsbrunnen | 6    | 1        | 3454          | 1        | 5749          |
| Gravitationsbrunnen | 9    | 2        | 4601          | 0        | -             |
| Hirschgeist         | 3    | 0        | -             | 1        | 4865          |
| Hirschgeist         | 6    | 0        | -             | 1        | 4865          |
| Hirschgeist         | 9    | 1        | 4865          | 0        | -             |
| Kettenblitz         | 3    | 1        | 57224         | 0        | -             |
| Kettenblitz         | 6    | 0        | -             | 1        | 57224         |
| Kettenblitz         | 9    | 1        | 57224         | 0        | -             |
| Klingenwirbel       | 3    | 1        | 30315         | 1        | 717           |
| Klingenwirbel       | 6    | 2        | 15516         | 0        | -             |
| Klingenwirbel       | 9    | 0        | -             | 2        | 15516         |
| Lebensschild        | 3    | 0        | -             | 2        | 0             |
| Lebensschild        | 6    | 1        | 0             | 1        | 0             |
| Lebensschild        | 9    | 0        | -             | 2        | 0             |
| Moosgolem           | 3    | 2        | 263           | 0        | -             |
| Moosgolem           | 6    | 1        | 29            | 1        | 497           |
| Moosgolem           | 9    | 2        | 263           | 0        | -             |
| Notwehr             | 3    | 1        | 0             | 1        | 0             |
| Notwehr             | 6    | 1        | 0             | 1        | 0             |
| Notwehr             | 9    | 1        | 0             | 1        | 0             |
| Seelenernte         | 3    | 1        | 29144         | 1        | 120524        |
| Seelenernte         | 6    | 2        | 74834         | 0        | -             |
| Seelenernte         | 9    | 1        | 120524        | 1        | 29144         |
| Sonnenurteil        | 3    | 0        | -             | 2        | 34567         |
| Sonnenurteil        | 6    | 1        | 25198         | 1        | 43936         |
| Sonnenurteil        | 9    | 0        | -             | 2        | 34567         |
| Splitterschild      | 3    | 2        | 541           | 1        | 716           |
| Splitterschild      | 6    | 3        | 716           | 0        | -             |
| Splitterschild      | 9    | 2        | 899           | 1        | 0             |
| Sternenfall         | 3    | 2        | 7328          | 1        | 14805         |
| Sternenfall         | 6    | 0        | -             | 3        | 10340         |
| Sternenfall         | 9    | 1        | 4316          | 2        | 12573         |
| Sturmtotem          | 3    | 1        | 21259         | 0        | -             |
| Sturmtotem          | 6    | 0        | -             | 1        | 21259         |
| Sturmtotem          | 9    | 0        | -             | 1        | 21259         |

Laeufe mit Angaben: 4; Fusionen: {"cooldown": 488.0, "cooldown_timer": 0.0, "id": 113.0, "level": 9.0, "name": "S 2, {"cooldown": 163.0, "cooldown_timer": 0.0, "id": 101.0, "level": 9.0, "name": "F 1, {"cooldown": 868.0, "cooldown_timer": 305.0, "id": 118.0, "level": 9.0, "name":  1, {"cooldown": 90.0, "cooldown_timer": 0.0, "id": 120.0, "level": 9.0, "name": "Qu 1, {"cooldown": 60.0, "cooldown_timer": 0.0, "id": 121.0, "level": 9.0, "name": "So 1, {"cooldown": 136.0, "cooldown_timer": 0.0, "id": 123.0, "level": 9.0, "name": "F 1, {"cooldown": 325.0, "cooldown_timer": 89.0, "id": 104.0, "level": 9.0, "name": " 1; Duo-Karten: keine

## 13. Erster Sieg je Spielstand

Der Versuch, in dem das Level zum ersten Mal fiel, mit dem Stand an seinem Anfang (ausgegebene Talentpunkte, Ausruestungsteile, Leben) und dem Build am Ende. Ohne Sieg: der beste Versuch (die meisten Bosse).

| Klasse  | Bot         | Ergebnis          | Talente | Teile | Leben | Ausruestung                     | Stufe | Minuten | Bosse | Aktive (Rang)                                                       | Passive (Rang)                                             |
|---------|-------------|-------------------|---------|-------|-------|---------------------------------|-------|---------|-------|---------------------------------------------------------------------|------------------------------------------------------------|
| Mage    | experienced | Sieg in Versuch 1 | 0       | 0     | 85    | 19% Waffe, 7 Ruestung, 0% Tempo | 76.0  | 31.8    | 6.0   | Kettenblitz 9, Sturmtotem 9, Gravitationsbrunnen 9, Klingenwirbel 9 | Lebensschild 9, Hirschgeist 9, Splitterschild 9, Notwehr 9 |
| Ranger  | experienced | Sieg in Versuch 1 | 0       | 0     | 95    | 32% Waffe, 8 Ruestung, 0% Tempo | 88.0  | 31.9    | 6.0   | Feuerball 9, Frostnova 9, Frostlanze 9, Glutspur 9                  | Geisterschritt 9, Moosgolem 9, Lebensschild 9, Notwehr 9   |
| Samurai | experienced | Sieg in Versuch 1 | 0       | 0     | 120   | 17% Waffe, 8 Ruestung, 0% Tempo | 65.0  | 31.7    | 6.0   | Bebenschritt 9, Sonnenurteil 9, Klingenwirbel 9, Sternenfall 9      | Moosgolem 9, Dornenwall 9, Frosthauch 9, Splitterschild 9  |
| Sword   | experienced | Sieg in Versuch 1 | 0       | 0     | 120   | 18% Waffe, 7 Ruestung, 0% Tempo | 83.0  | 32.3    | 6.0   | Feuerball 9, Seelenernte 9, Bebenschritt 9, Gravitationsbrunnen 9   | Erneuerung 9, Bollwerk 9, Splitterschild 9, Dornenwall 9   |

## 14. Talente der besten Laeufe

Knoten mit Rang in den Laeufen mit den meisten Bossen je Klasse (bei Sieg: die Siege).

- Mage (1 Laeufe, 0 Talentpunkte): 
- Ranger (1 Laeufe, 0 Talentpunkte): 
- Samurai (1 Laeufe, 0 Talentpunkte): 
- Sword (1 Laeufe, 0 Talentpunkte): 

## 7. Tempo der Simulation

128 simulierte Minuten in 119 Rechenminuten je Prozess: 1.1-fache Echtzeit.
