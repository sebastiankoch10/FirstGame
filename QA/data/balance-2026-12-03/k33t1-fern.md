# Spielstand-Simulation: 11 Laeufe aus 4 Spielstaenden

## 1. Versuche, bis ein Level faellt

Median (kleinster-groesster Wert) der Versuche je Spielstand; "offen" = Obergrenze der Versuche erreicht.

| Regel                            | Klasse | Bot         | Level 1            |
|----------------------------------|--------|-------------|--------------------|
| Talente alle, Ausruestung bleibt | Mage   | experienced | 2 (2-2), offen 1/2 |
| Talente alle, Ausruestung bleibt | Ranger | experienced | -, offen 2/2       |

## 2. Verlauf der Versuche

Je Versuch: Stand am Start (ausgegebene Talentpunkte, freie Auto-Hits, Ausruestungsteile) und Ergebnis. Median ueber die Spielstaende.

| Regel                            | Level | Klasse | Versuch | n | Talente | Hits | Teile | Minuten | Stufe | Kills | Bosse | Leben verloren | geschafft |
|----------------------------------|-------|--------|---------|---|---------|------|-------|---------|-------|-------|-------|----------------|-----------|
| Talente alle, Ausruestung bleibt | 1     | Mage   | 1       | 2 | 0       | 1    | 0     | 18.4    | 60    | 28684 | 2     | 2              | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Mage   | 2       | 2 | 7       | 4    | 4     | 18.5    | 61    | 29296 | 3     | 2              | 1/2       |
| Talente alle, Ausruestung bleibt | 1     | Mage   | 3       | 1 | 1       | 1    | 1     | 6.5     | 18    | 2864  | 0     | 2              | 0/1       |
| Talente alle, Ausruestung bleibt | 1     | Ranger | 1       | 2 | 0       | 1    | 0     | 5.3     | 16    | 1650  | 0     | 2              | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Ranger | 2       | 2 | 0       | 1    | 0     | 5.2     | 16    | 2873  | 0     | 2              | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Ranger | 3       | 2 | 2       | 1    | 2     | 4.6     | 14    | 1872  | 0     | 2              | 0/2       |

## 3. Wo die Laeufe enden

| Regel                            | Level | Klasse | 0-5 | 5-10 | 10-15 | 15-20 | 20-25 | 25-30 | 30+ | geschafft |
|----------------------------------|-------|--------|-----|------|-------|-------|-------|-------|-----|-----------|
| Talente alle, Ausruestung bleibt | 1     | Mage   | 0   | 3    | 0     | 0     | 0     | 0     | 1   | 1         |
| Talente alle, Ausruestung bleibt | 1     | Ranger | 3   | 3    | 0     | 0     | 0     | 0     | 0   | 0         |

Woran die Laeufe scheitern (Quelle des toedlichen Treffers):

- Talente alle, Ausruestung bleibt, Level 1: Boss mini_sentinel 6, Flaeche der Waldfee 2, Boss storm_warden 1, Nahkampf der Horde 1

Erlittener Schaden nach Quelle (Anteil am gesamten erlittenen Schaden):

| Quelle                                               | Anteil % |
|------------------------------------------------------|----------|
| Boss storm_warden                                    | 32.1     |
| Flaeche der Waldfee                                  | 24.1     |
| Spucke der Waldschlange                              | 15.9     |
| Boss mini_sentinel                                   | 14.6     |
| Nahkampf der Horde                                   | 8.9      |
| Flaechen von Fee/Irrwisch (alte Messung)             | 2.9      |
| Boss twins                                           | 1.2      |
| Geschoss ohne Quelle (alte Messung: Schlangenspucke) | 0.3      |
| Boss mini_thornkeeper                                | 0.0      |

## 4. Bosskaempfe

Verloren = der Lauf endete im Kampf (Tod, Stillstand oder Zeitgrenze). Bossleben am Start enthaelt die Skalierung mit der Spielzeit.

| Level | Boss             | Klasse | Kaempfe | Siege | Dauer Sieg (s) | Dauer verloren (s) | Bossleben uebrig % | Bossleben Start |
|-------|------------------|--------|---------|-------|----------------|--------------------|--------------------|-----------------|
| 1     | behemoth         | Mage   | 2       | 2     | 11             | -                  | -                  | 12420           |
| 1     | mini_sentinel    | Mage   | 5       | 2     | 21             | 9                  | 95                 | 5939            |
| 1     | mini_sentinel    | Ranger | 3       | 0     | -              | 76                 | 49                 | 5939            |
| 1     | mini_thornkeeper | Mage   | 2       | 2     | 27             | -                  | -                  | 33182           |
| 1     | mini_warden      | Mage   | 2       | 2     | 8              | -                  | -                  | 14267           |
| 1     | storm_warden     | Mage   | 2       | 1     | 104            | 100                | 41                 | 87400           |
| 1     | twins            | Mage   | 2       | 2     | 13             | -                  | -                  | 39000           |

Toedliche Bossfaehigkeiten (Nummer oder Name / Art des Treffers):

- Level 1, mini_sentinel: lightning/mini_lightning 4, automatic_projectile/projectile 1, lob/mini_lob 1
- Level 1, storm_warden: 8/dragon_vortex 1

## 5. Faehigkeiten

Nur Laeufe, in denen die Quelle Schaden gemacht hat. Anteil = Anteil am gesamten Schaden des Laufs; "Boss" = Anteil ihres Schadens, der auf Bosse ging.

| Level | Quelle              | Laeufe | Anteil % | Schaden/min | Kills/min | Boss % | Heilung/min |
|-------|---------------------|--------|----------|-------------|-----------|--------|-------------|
| 1     | Auto-Hits (Ranger)  | 6      | 38.5     | 7221        | 98.8      | 0.8    | 0.0         |
| 1     | Frostlanze          | 3      | 38.5     | 12526       | 150.0     | 4.9    | 0.0         |
| 1     | Seelenernte         | 3      | 37.2     | 15469       | 227.0     | 1.7    | 0.0         |
| 1     | Feuerball           | 3      | 31.0     | 8277        | 173.4     | 0.0    | 0.0         |
| 1     | Kettenblitz         | 2      | 20.4     | 37756       | 197.4     | 2.3    | 0.0         |
| 1     | Sonnenurteil        | 4      | 19.9     | 7209        | 120.8     | 1.2    | 0.0         |
| 1     | Klingenwirbel       | 3      | 15.1     | 4766        | 48.6      | 3.3    | 0.0         |
| 1     | Gravitationsbrunnen | 3      | 14.2     | 7715        | 105.9     | 1.3    | 0.0         |
| 1     | Sturmtotem          | 3      | 13.5     | 3654        | 66.8      | 0.0    | 0.0         |
| 1     | Frostnova           | 5      | 11.2     | 3284        | 42.7      | 0.4    | 0.0         |
| 1     | Reaktionen          | 2      | 10.7     | 31910       | 191.0     | 2.6    | 0.0         |
| 1     | Sternenfall         | 2      | 9.0      | 27032       | 151.0     | 9.3    | 0.0         |
| 1     | Auto-Hits (Mage)    | 5      | 6.8      | 1620        | 30.7      | 1.6    | 0.0         |
| 1     | Glutspur            | 4      | 6.7      | 1007        | 16.6      | 35.8   | 0.0         |
| 1     | Splitterschild      | 4      | 2.6      | 530         | 8.7       | 0.0    | 0.0         |
| 1     | Entladungen         | 2      | 2.5      | 7388        | 44.2      | 13.8   | 0.0         |
| 1     | Bebenschritt        | 4      | 1.1      | 221         | 6.5       | 0.3    | 0.0         |
| 1     | Hirschgeist         | 1      | 1.1      | 214         | 1.6       | 0.0    | 0.0         |
| 1     | Lichtfee            | 3      | 0.3      | 627         | 1.2       | 14.9   | 15.0        |
| 1     | Frosthauch          | 1      | 0.1      | 314         | 0.7       | 0.0    | 0.0         |
| 1     | Moosgolem           | 1      | 0.0      | 46          | 0.5       | 0.0    | 0.0         |
| 1     | Dornenwall          | 3      | 0.0      | 8           | 0.1       | 0.0    | 0.0         |
| 1     | Orbit Shield        | 1      | 0.0      | 2           | 0.0       | 100.0  | 0.0         |
| 1     | Geisterschritt      | 1      | 0.0      | 0           | 0.0       | 0.0    | 11.8        |
| 1     | Vitality            | 11     | 0.0      | 0           | 0.0       | 0.0    | 3.5         |
| 1     | Kriegeratem         | 3      | 0.0      | 0           | 0.0       | 0.0    | 12.7        |
| 1     | Erneuerung          | 5      | 0.0      | 0           | 0.0       | 0.0    | 12.0        |
| 1     | Renewal             | 2      | 0.0      | 0           | 0.0       | 0.0    | 1.0         |
| 1     | Lebensschild        | 2      | 0.0      | 0           | 0.0       | 0.0    | 4.6         |

Lesart: Die Werte haengen am Bot. Er waehlt je Lauf zufaellig drei aktive und drei passive Faehigkeiten und bevorzugt sie; Schutzwirkung (Schilde, Frost) misst die Tabelle nicht, nur Schaden und Heilung.

Paare aktiver Faehigkeiten (beide im Build am Ende des Laufs), nur Paare mit mindestens 4 Laeufen:

(keine Daten)

## 6. Tempo eines Laufs je Klasse

Ziele des Nutzers (30.11.): in Akt 1 Level 1 bis Minute 30 Stufe 60-90; Auto-Hits 30-40 % des Schadens; alle Klassen etwa gleich schnell. Stufe und Anteil aus den Zeitproben des Laufs; ein Lauf zaehlt fuer eine Minute nur, wenn er sie erlebt hat (n in Klammern).

| Level | Klasse | Bot         | Laeufe | Stufe Min 10 | Stufe Min 20 | Stufe Min 30 | Auto-Hits % | Kills/min | Minuten | Bosse |
|-------|--------|-------------|--------|--------------|--------------|--------------|-------------|-----------|---------|-------|
| 1     | Mage   | experienced | 5      | 48 (2)       | 86 (2)       | 104 (2)      | 7.1         | 397       | 6.5     | 0     |
| 1     | Ranger | experienced | 6      | -            | -            | -            | 49.1        | 299       | 5.2     | 0     |

Anfang eines Laufs: Stufe bei Minute 2 und 5, belegte Plaetze (von 6) bei Minute 2, lebende Gegner bei Minute 5.

| Level | Klasse | Bot         | Stufe Min 2 | Plaetze Min 2 | Stufe Min 5 | Gegner Min 5 |
|-------|--------|-------------|-------------|---------------|-------------|--------------|
| 1     | Mage   | experienced | 8 (5)       | 3 (5)         | 16 (5)      | 120 (5)      |
| 1     | Ranger | experienced | 8 (6)       | 4 (6)         | 16 (3)      | 175 (3)      |

## 8. Schaden nach Art

Median des Anteils am Schaden eines Laufs, nach Klasse und Versuchsgruppe (frueh 1-3, mitte 4-6, spaet 7+).

| Klasse | Versuche | Laeufe | Auto-Hits | aktive Faehigkeiten | Passiva und Begleiter | Entladungen | Reaktionen |
|--------|----------|--------|-----------|---------------------|-----------------------|-------------|------------|
| Mage   | 1-3      | 5      | 6.8       | 89.5                | 0.4                   | 0.0         | 0.0        |
| Ranger | 1-3      | 6      | 38.5      | 60.2                | 0.0                   | 0.0         | 0.0        |

## 9. Heilung und erlittener Schaden

Heilung je Quelle ueber alle Laeufe (Summe, je Minute im Median der Laeufe mit dieser Quelle) und Anteil an der gesamten Heilung. Schilde, Frost und Ausweichen misst die Tabelle nicht.

| Quelle         | Laeufe | Heilung/min | Anteil % |
|----------------|--------|-------------|----------|
| Lichtfee       | 3      | 15.0        | 29.6     |
| Erneuerung     | 5      | 12.0        | 26.0     |
| Kriegeratem    | 3      | 12.7        | 20.3     |
| Vitality       | 11     | 3.5         | 11.5     |
| Seelenernte    | 1      | 54.5        | 7.5      |
| Renewal        | 2      | 1.0         | 1.8      |
| Geisterschritt | 1      | 11.8        | 1.7      |
| Lebensschild   | 2      | 4.6         | 1.5      |
| Sonnenurteil   | 1      | 0.1         | 0.1      |

Erlittener Schaden und Heilung je Minute, Lebenspunkte am Ende:

| Klasse | Versuche | Laeufe | Schaden erlitten/min | Heilung/min | Leben max |
|--------|----------|--------|----------------------|-------------|-----------|
| Mage   | 1-3      | 5      | 70                   | 30          | 105       |
| Ranger | 1-3      | 6      | 72                   | 15          | 115       |

## 10. Faehigkeiten im Build und Fortschritt

Jede Faehigkeit im Build am Ende eines Laufs: wie lange diese Laeufe dauerten, wie viele Bosse fielen, wie oft das Level geschafft wurde, Rang am Ende und ihr eigener Schaden je Minute. Vergleich: alle Laeufe derselben Klasse.

| Klasse | Faehigkeit (A aktiv, P passiv) | Laeufe | Minuten | Bosse | geschafft | Rang | eigener Schaden/min | Klasse: Minuten / Bosse |
|--------|--------------------------------|--------|---------|-------|-----------|------|---------------------|-------------------------|
| Mage   | A Glutspur                     | 1      | 31.9    | 6     | 1         | 9    | 1218                | 6.5 / 0                 |
| Mage   | P Dornenwall                   | 1      | 31.9    | 6     | 1         | 9    | 8                   | 6.5 / 0                 |
| Mage   | P Erneuerung                   | 2      | 31.8    | 6     | 1         | 9    | 0                   | 6.5 / 0                 |
| Mage   | P Lichtfee                     | 3      | 31.7    | 5     | 1         | 9    | 627                 | 6.5 / 0                 |
| Mage   | A Seelenernte                  | 1      | 31.7    | 5     | 0         | 9    | 171577              | 6.5 / 0                 |
| Mage   | A Sternenfall                  | 1      | 31.7    | 5     | 0         | 9    | 45427               | 6.5 / 0                 |
| Mage   | A Bebenschritt                 | 1      | 31.7    | 5     | 0         | 9    | 6581                | 6.5 / 0                 |
| Mage   | P Moosgolem                    | 1      | 31.7    | 5     | 0         | 9    | 46                  | 6.5 / 0                 |
| Mage   | A Sonnenurteil                 | 2      | 19.2    | 3     | 1         | 6    | 29382               | 6.5 / 0                 |
| Mage   | A Klingenwirbel                | 2      | 19.2    | 3     | 1         | 6    | 2513                | 6.5 / 0                 |
| Mage   | P Kriegeratem                  | 2      | 18.5    | 3     | 1         | 6    | 0                   | 6.5 / 0                 |
| Mage   | A Gravitationsbrunnen          | 2      | 18.4    | 2     | 0         | 5    | 21917               | 6.5 / 0                 |
| Mage   | A Frostlanze                   | 3      | 6.5     | 0     | 1         | 4    | 12526               | 6.5 / 0                 |
| Mage   | P Frosthauch                   | 3      | 6.5     | 0     | 0         | 4    | 0                   | 6.5 / 0                 |
| Mage   | P Notwehr                      | 1      | 6.5     | 0     | 0         | 1    | 0                   | 6.5 / 0                 |
| Mage   | P Splitterschild               | 2      | 5.8     | 0     | 0         | 2    | 482                 | 6.5 / 0                 |
| Mage   | A Feuerball                    | 1      | 5.1     | 0     | 0         | 2    | 8542                | 6.5 / 0                 |
| Mage   | A Frostnova                    | 3      | 5.1     | 0     | 0         | 3    | 3284                | 6.5 / 0                 |
| Mage   | P Geisterschritt               | 1      | 5.1     | 0     | 0         | 6    | 0                   | 6.5 / 0                 |
| Mage   | P Hirschgeist                  | 1      | 5.1     | 0     | 0         | 1    | 214                 | 6.5 / 0                 |
| Mage   | A Sturmtotem                   | 1      | 5.1     | 0     | 0         | 5    | 3654                | 6.5 / 0                 |
| Ranger | A Klingenwirbel                | 1      | 6.5     | 0     | 0         | 7    | 22447               | 5.2 / 0                 |
| Ranger | A Gravitationsbrunnen          | 1      | 6.5     | 0     | 0         | 5    | 7715                | 5.2 / 0                 |
| Ranger | A Frostnova                    | 1      | 6.3     | 0     | 0         | 2    | 2455                | 5.2 / 0                 |
| Ranger | A Kettenblitz                  | 1      | 6.3     | 0     | 0         | 3    | 3623                | 5.2 / 0                 |
| Ranger | P Kriegeratem                  | 1      | 6.3     | 0     | 0         | 1    | 0                   | 5.2 / 0                 |
| Ranger | A Sonnenurteil                 | 2      | 5.9     | 0     | 0         | 3    | 5140                | 5.2 / 0                 |
| Ranger | P Lebensschild                 | 2      | 5.9     | 0     | 0         | 2    | 0                   | 5.2 / 0                 |
| Ranger | A Sturmtotem                   | 1      | 5.5     | 0     | 0         | 3    | 5630                | 5.2 / 0                 |
| Ranger | P Frosthauch                   | 1      | 5.5     | 0     | 0         | 2    | 0                   | 5.2 / 0                 |
| Ranger | P Splitterschild               | 2      | 5.3     | 0     | 0         | 4    | 1673                | 5.2 / 0                 |
| Ranger | A Seelenernte                  | 2      | 5.2     | 0     | 0         | 4    | 12390               | 5.2 / 0                 |
| Ranger | A Feuerball                    | 2      | 5.2     | 0     | 0         | 5    | 8023                | 5.2 / 0                 |
| Ranger | P Dornenwall                   | 2      | 4.9     | 0     | 0         | 2    | 133                 | 5.2 / 0                 |
| Ranger | P Erneuerung                   | 3      | 4.9     | 0     | 0         | 3    | 0                   | 5.2 / 0                 |
| Ranger | A Bebenschritt                 | 3      | 4.9     | 0     | 0         | 2    | 112                 | 5.2 / 0                 |
| Ranger | P Bollwerk                     | 2      | 4.6     | 0     | 0         | 4    | 0                   | 5.2 / 0                 |
| Ranger | A Glutspur                     | 3      | 4.3     | 0     | 0         | 2    | 795                 | 5.2 / 0                 |
| Ranger | P Geisterschritt               | 1      | 2.8     | 0     | 0         | 1    | 0                   | 5.2 / 0                 |

## 11. Kombinationen der aktiven Faehigkeiten

Gleiche Auswahl aktiver Faehigkeiten am Ende des Laufs (ab 2 Laeufen), mit Anteil der Faehigkeiten und der Auto-Hits am Schaden.

(keine Daten)

## 12. Wahlraenge, Fusion und Duo-Karten

Gewaehlte Veraenderung je Faehigkeit und Wahlrang (A oder B) und der Schaden der Faehigkeit je Minute in diesen Laeufen. Ohne Wahl gilt A.

| Faehigkeit          | Rang | A Laeufe | A Schaden/min | B Laeufe | B Schaden/min |
|---------------------|------|----------|---------------|----------|---------------|
| Bebenschritt        | 3    | 1        | 6581          | 1        | 49            |
| Bebenschritt        | 6    | 1        | 6581          | 0        | -             |
| Bebenschritt        | 9    | 1        | 6581          | 0        | -             |
| Bollwerk            | 3    | 1        | 0             | 0        | -             |
| Dornenwall          | 3    | 0        | -             | 2        | 136           |
| Dornenwall          | 6    | 1        | 8             | 0        | -             |
| Dornenwall          | 9    | 0        | -             | 1        | 8             |
| Erneuerung          | 3    | 2        | 0             | 2        | 0             |
| Erneuerung          | 6    | 2        | 0             | 0        | -             |
| Erneuerung          | 9    | 2        | 0             | 0        | -             |
| Feuerball           | 3    | 1        | 8277          | 1        | 7769          |
| Frosthauch          | 3    | 0        | -             | 2        | 157           |
| Frosthauch          | 6    | 0        | -             | 1        | 314           |
| Frosthauch          | 9    | 1        | 314           | 0        | -             |
| Frostlanze          | 3    | 2        | 14932         | 0        | -             |
| Frostlanze          | 6    | 0        | -             | 1        | 17687         |
| Frostlanze          | 9    | 0        | -             | 1        | 17687         |
| Frostnova           | 3    | 2        | 5595          | 1        | 3284          |
| Frostnova           | 6    | 0        | -             | 1        | 3410          |
| Frostnova           | 9    | 0        | -             | 1        | 3410          |
| Geisterschritt      | 3    | 0        | -             | 1        | 0             |
| Geisterschritt      | 6    | 0        | -             | 1        | 0             |
| Glutspur            | 3    | 1        | 1218          | 1        | 3051          |
| Glutspur            | 6    | 1        | 1218          | 0        | -             |
| Glutspur            | 9    | 0        | -             | 1        | 1218          |
| Gravitationsbrunnen | 3    | 1        | 42651         | 1        | 7715          |
| Gravitationsbrunnen | 6    | 0        | -             | 1        | 42651         |
| Gravitationsbrunnen | 9    | 1        | 42651         | 0        | -             |
| Kettenblitz         | 3    | 0        | -             | 2        | 37756         |
| Kettenblitz         | 6    | 1        | 71889         | 0        | -             |
| Kettenblitz         | 9    | 0        | -             | 1        | 71889         |
| Klingenwirbel       | 3    | 0        | -             | 2        | 11354         |
| Klingenwirbel       | 6    | 1        | 22447         | 1        | 260           |
| Klingenwirbel       | 9    | 0        | -             | 1        | 260           |
| Kriegeratem         | 3    | 1        | 0             | 1        | 0             |
| Kriegeratem         | 6    | 1        | 0             | 0        | -             |
| Kriegeratem         | 9    | 1        | 0             | 0        | -             |
| Lichtfee            | 3    | 3        | 627           | 0        | -             |
| Lichtfee            | 6    | 0        | -             | 2        | 727           |
| Lichtfee            | 9    | 0        | -             | 2        | 727           |
| Moosgolem           | 3    | 1        | 46            | 0        | -             |
| Moosgolem           | 6    | 1        | 46            | 0        | -             |
| Moosgolem           | 9    | 1        | 46            | 0        | -             |
| Seelenernte         | 3    | 2        | 93523         | 1        | 9311          |
| Seelenernte         | 6    | 1        | 171577        | 0        | -             |
| Seelenernte         | 9    | 1        | 171577        | 0        | -             |
| Sonnenurteil        | 3    | 1        | 5035          | 2        | 27418         |
| Sonnenurteil        | 6    | 1        | 49591         | 0        | -             |
| Sonnenurteil        | 9    | 0        | -             | 1        | 49591         |
| Splitterschild      | 3    | 1        | 578           | 1        | 2768          |
| Sternenfall         | 3    | 1        | 8637          | 1        | 45427         |
| Sternenfall         | 6    | 0        | -             | 2        | 27032         |
| Sternenfall         | 9    | 2        | 27032         | 0        | -             |
| Sturmtotem          | 3    | 2        | 3303          | 1        | 3654          |
| Sturmtotem          | 6    | 0        | -             | 1        | 975           |
| Sturmtotem          | 9    | 0        | -             | 1        | 975           |

Laeufe mit Angaben: 11; Fusionen: {"cooldown": 325.0, "cooldown_timer": 96.0, "id": 104.0, "level": 9.0, "name": " 1, {"cooldown": 488.0, "cooldown_timer": 0.0, "id": 113.0, "level": 9.0, "name": "S 1, {"cooldown": 190.0, "cooldown_timer": 0.0, "id": 103.0, "level": 9.0, "name": "L 1, {"cooldown": 434.0, "cooldown_timer": 0.0, "id": 124.0, "level": 9.0, "name": "S 1; Duo-Karten: keine

## 13. Erster Sieg je Spielstand

Der Versuch, in dem das Level zum ersten Mal fiel, mit dem Stand an seinem Anfang (ausgegebene Talentpunkte, Ausruestungsteile, Leben) und dem Build am Ende. Ohne Sieg: der beste Versuch (die meisten Bosse).

| Klasse | Bot         | Ergebnis                 | Talente | Teile | Leben | Ausruestung                     | Stufe | Minuten | Bosse | Aktive (Rang)                                                      | Passive (Rang)                                                |
|--------|-------------|--------------------------|---------|-------|-------|---------------------------------|-------|---------|-------|--------------------------------------------------------------------|---------------------------------------------------------------|
| Mage   | experienced | kein Sieg in 3, bester 3 | 1       | 1     | 85    | 12% Waffe, 1 Ruestung, 0% Tempo | 18.0  | 6.5     | 0.0   | Sonnenurteil 2, Klingenwirbel 2, Frostlanze 4, Frostnova 3         | Notwehr 1, Frosthauch 1, Lichtfee 4, Splitterschild 2         |
| Mage   | experienced | Sieg in Versuch 2        | 13      | 7     | 85    | 30% Waffe, 9 Ruestung, 0% Tempo | 106.0 | 31.9    | 6.0   | Sonnenurteil 9, Klingenwirbel 9, Frostlanze 9, Glutspur 9          | Erneuerung 9, Dornenwall 9, Kriegeratem 9, Lichtfee 9         |
| Ranger | experienced | kein Sieg in 3, bester 1 | 0       | 0     | 95    | 0% Waffe, 0 Ruestung, 0% Tempo  | 18.0  | 6.3     | 0.0   | Frostnova 2, Kettenblitz 3, Sonnenurteil 3                         | Splitterschild 3, Kriegeratem 1, Lebensschild 2, Erneuerung 3 |
| Ranger | experienced | kein Sieg in 3, bester 3 | 1       | 1     | 95    | 0% Waffe, 1 Ruestung, 0% Tempo  | 18.0  | 6.5     | 0.0   | Klingenwirbel 7, Gravitationsbrunnen 5, Bebenschritt 4, Glutspur 2 | Bollwerk 2                                                    |

## 14. Talente der besten Laeufe

Knoten mit Rang in den Laeufen mit den meisten Bossen je Klasse (bei Sieg: die Siege).

- Mage (1 Laeufe, 20 Talentpunkte): m_ward 1, m_form3 2, g_vigor 2, m_core 2, m_flow 1, m_edge2 2, m_form2 2, m_power 3, m_fast 2, m_glyph 3
- Ranger (6 Laeufe, 2 Talentpunkte): r_tips 2

## 7. Tempo der Simulation

111 simulierte Minuten in 99 Rechenminuten je Prozess: 1.1-fache Echtzeit.
