# Spielstand-Simulation: 7 Laeufe aus 3 Spielstaenden

## 1. Versuche, bis ein Level faellt

Median (kleinster-groesster Wert) der Versuche je Spielstand; "offen" = Obergrenze der Versuche erreicht.

| Regel                            | Klasse | Bot         | Level 1      |
|----------------------------------|--------|-------------|--------------|
| Talente alle, Ausruestung bleibt | Mage   | experienced | -, offen 1/1 |
| Talente alle, Ausruestung bleibt | Ranger | experienced | -, offen 2/2 |

## 2. Verlauf der Versuche

Je Versuch: Stand am Start (ausgegebene Talentpunkte, freie Auto-Hits, Ausruestungsteile) und Ergebnis. Median ueber die Spielstaende.

| Regel                            | Level | Klasse | Versuch | n | Talente | Hits | Teile | Minuten | Stufe | Kills | Bosse | Leben verloren | geschafft |
|----------------------------------|-------|--------|---------|---|---------|------|-------|---------|-------|-------|-------|----------------|-----------|
| Talente alle, Ausruestung bleibt | 1     | Mage   | 1       | 1 | 0       | 1    | 0     | 5.3     | 15    | 1981  | 0     | 2              | 0/1       |
| Talente alle, Ausruestung bleibt | 1     | Mage   | 2       | 1 | 0       | 1    | 1     | 9.0     | 17    | 2725  | 1     | 2              | 0/1       |
| Talente alle, Ausruestung bleibt | 1     | Mage   | 3       | 1 | 1       | 1    | 1     | 5.4     | 14    | 2225  | 0     | 2              | 0/1       |
| Talente alle, Ausruestung bleibt | 1     | Ranger | 1       | 2 | 0       | 1    | 0     | 5.4     | 12    | 1730  | 0     | 2              | 0/2       |
| Talente alle, Ausruestung bleibt | 1     | Ranger | 2       | 1 | 0       | 1    | 0     | 5.4     | 15    | 2138  | 0     | 2              | 0/1       |
| Talente alle, Ausruestung bleibt | 1     | Ranger | 3       | 1 | 1       | 1    | 0     | 5.5     | 16    | 2622  | 0     | 2              | 0/1       |

## 3. Wo die Laeufe enden

| Regel                            | Level | Klasse | 0-5 | 5-10 | 10-15 | 15-20 | 20-25 | 25-30 | 30+ | geschafft |
|----------------------------------|-------|--------|-----|------|-------|-------|-------|-------|-----|-----------|
| Talente alle, Ausruestung bleibt | 1     | Mage   | 0   | 3    | 0     | 0     | 0     | 0     | 0   | 0         |
| Talente alle, Ausruestung bleibt | 1     | Ranger | 0   | 4    | 0     | 0     | 0     | 0     | 0   | 0         |

Woran die Laeufe scheitern (Quelle des toedlichen Treffers):

- Talente alle, Ausruestung bleibt, Level 1: Boss mini_sentinel 5, Flaeche der Waldfee 2

Erlittener Schaden nach Quelle (Anteil am gesamten erlittenen Schaden):

| Quelle                                   | Anteil % |
|------------------------------------------|----------|
| Boss mini_sentinel                       | 34.5     |
| Spucke der Waldschlange                  | 23.4     |
| Nahkampf der Horde                       | 19.2     |
| Flaeche der Waldfee                      | 16.2     |
| Flaechen von Fee/Irrwisch (alte Messung) | 6.7      |

## 4. Bosskaempfe

Verloren = der Lauf endete im Kampf (Tod, Stillstand oder Zeitgrenze). Bossleben am Start enthaelt die Skalierung mit der Spielzeit.

| Level | Boss          | Klasse | Kaempfe | Siege | Dauer Sieg (s) | Dauer verloren (s) | Bossleben uebrig % | Bossleben Start |
|-------|---------------|--------|---------|-------|----------------|--------------------|--------------------|-----------------|
| 1     | mini_sentinel | Mage   | 3       | 1     | 184            | 22                 | 75                 | 5939            |
| 1     | mini_sentinel | Ranger | 4       | 0     | -              | 27                 | 88                 | 5939            |

Toedliche Bossfaehigkeiten (Nummer oder Name / Art des Treffers):

- Level 1, mini_sentinel: lightning/mini_lightning 5

## 5. Faehigkeiten

Nur Laeufe, in denen die Quelle Schaden gemacht hat. Anteil = Anteil am gesamten Schaden des Laufs; "Boss" = Anteil ihres Schadens, der auf Bosse ging.

| Level | Quelle              | Laeufe | Anteil % | Schaden/min | Kills/min | Boss % | Heilung/min |
|-------|---------------------|--------|----------|-------------|-----------|--------|-------------|
| 1     | Frostlanze          | 2      | 56.7     | 15107       | 187.9     | 3.0    | 0.0         |
| 1     | Klingenwirbel       | 1      | 50.4     | 15631       | 239.0     | 2.6    | 0.0         |
| 1     | Feuerball           | 3      | 33.3     | 8193        | 165.3     | 0.7    | 0.0         |
| 1     | Seelenernte         | 1      | 33.3     | 8192        | 123.1     | 5.9    | 44.6        |
| 1     | Auto-Hits (Ranger)  | 4      | 32.3     | 7346        | 99.6      | 1.4    | 0.0         |
| 1     | Sonnenurteil        | 2      | 29.5     | 6724        | 121.7     | 0.9    | 0.0         |
| 1     | Kettenblitz         | 1      | 19.3     | 3389        | 62.5      | 3.4    | 0.0         |
| 1     | Gravitationsbrunnen | 3      | 17.4     | 3649        | 49.8      | 1.1    | 0.0         |
| 1     | Glutspur            | 1      | 15.1     | 3155        | 96.5      | 0.0    | 0.0         |
| 1     | Sturmtotem          | 1      | 14.8     | 3984        | 55.7      | 0.0    | 0.0         |
| 1     | Frostnova           | 3      | 12.3     | 2971        | 33.4      | 0.4    | 0.0         |
| 1     | Hirschgeist         | 1      | 9.0      | 2363        | 22.3      | 1.1    | 0.0         |
| 1     | Auto-Hits (Mage)    | 3      | 6.6      | 1598        | 29.2      | 7.8    | 0.0         |
| 1     | Bebenschritt        | 3      | 2.6      | 546         | 11.1      | 4.5    | 0.0         |
| 1     | Splitterschild      | 3      | 1.1      | 224         | 5.4       | 0.0    | 0.0         |
| 1     | Dornenwall          | 2      | 0.9      | 194         | 3.3       | 0.0    | 0.0         |
| 1     | Lichtfee            | 1      | 0.1      | 24          | 0.0       | 23.4   | 4.5         |
| 1     | Geisterschritt      | 1      | 0.0      | 0           | 0.0       | 0.0    | 29.7        |
| 1     | Vitality            | 7      | 0.0      | 0           | 0.0       | 0.0    | 3.2         |
| 1     | Kriegeratem         | 2      | 0.0      | 0           | 0.0       | 0.0    | 54.5        |
| 1     | Erneuerung          | 2      | 0.0      | 0           | 0.0       | 0.0    | 28.4        |
| 1     | Lebensschild        | 1      | 0.0      | 0           | 0.0       | 0.0    | 2.1         |

Lesart: Die Werte haengen am Bot. Er waehlt je Lauf zufaellig drei aktive und drei passive Faehigkeiten und bevorzugt sie; Schutzwirkung (Schilde, Frost) misst die Tabelle nicht, nur Schaden und Heilung.

Paare aktiver Faehigkeiten (beide im Build am Ende des Laufs), nur Paare mit mindestens 4 Laeufen:

(keine Daten)

## 6. Tempo eines Laufs je Klasse

Ziele des Nutzers (30.11.): in Akt 1 Level 1 bis Minute 30 Stufe 60-90; Auto-Hits 30-40 % des Schadens; alle Klassen etwa gleich schnell. Stufe und Anteil aus den Zeitproben des Laufs; ein Lauf zaehlt fuer eine Minute nur, wenn er sie erlebt hat (n in Klammern).

| Level | Klasse | Bot         | Laeufe | Stufe Min 10 | Stufe Min 20 | Stufe Min 30 | Auto-Hits % | Kills/min | Minuten | Bosse |
|-------|--------|-------------|--------|--------------|--------------|--------------|-------------|-----------|---------|-------|
| 1     | Mage   | experienced | 3      | -            | -            | -            | 6.8         | 372       | 5.4     | 0     |
| 1     | Ranger | experienced | 4      | -            | -            | -            | 33.8        | 386       | 5.4     | 0     |

Anfang eines Laufs: Stufe bei Minute 2 und 5, belegte Plaetze (von 6) bei Minute 2, lebende Gegner bei Minute 5.

| Level | Klasse | Bot         | Stufe Min 2 | Plaetze Min 2 | Stufe Min 5 | Gegner Min 5 |
|-------|--------|-------------|-------------|---------------|-------------|--------------|
| 1     | Mage   | experienced | 6 (3)       | 3 (3)         | 14 (3)      | 117 (3)      |
| 1     | Ranger | experienced | 8 (4)       | 2 (4)         | 14 (4)      | 196 (4)      |

## 8. Schaden nach Art

Median des Anteils am Schaden eines Laufs, nach Klasse und Versuchsgruppe (frueh 1-3, mitte 4-6, spaet 7+).

| Klasse | Versuche | Laeufe | Auto-Hits | aktive Faehigkeiten | Passiva und Begleiter | Entladungen | Reaktionen |
|--------|----------|--------|-----------|---------------------|-----------------------|-------------|------------|
| Mage   | 1-3      | 3      | 6.6       | 92.4                | 1.0                   | 0.0         | 0.0        |
| Ranger | 1-3      | 4      | 32.3      | 62.4                | 0.6                   | 0.0         | 0.0        |

## 9. Heilung und erlittener Schaden

Heilung je Quelle ueber alle Laeufe (Summe, je Minute im Median der Laeufe mit dieser Quelle) und Anteil an der gesamten Heilung. Schilde, Frost und Ausweichen misst die Tabelle nicht.

| Quelle         | Laeufe | Heilung/min | Anteil % |
|----------------|--------|-------------|----------|
| Kriegeratem    | 2      | 54.5        | 50.9     |
| Erneuerung     | 2      | 28.4        | 17.6     |
| Seelenernte    | 1      | 44.6        | 13.8     |
| Geisterschritt | 1      | 29.7        | 9.1      |
| Vitality       | 7      | 3.2         | 6.6      |
| Lichtfee       | 1      | 4.5         | 1.4      |
| Lebensschild   | 1      | 2.1         | 0.7      |

Erlittener Schaden und Heilung je Minute, Lebenspunkte am Ende:

| Klasse | Versuche | Laeufe | Schaden erlitten/min | Heilung/min | Leben max |
|--------|----------|--------|----------------------|-------------|-----------|
| Mage   | 1-3      | 3      | 97                   | 45          | 102       |
| Ranger | 1-3      | 4      | 74                   | 18          | 112       |

## 10. Faehigkeiten im Build und Fortschritt

Jede Faehigkeit im Build am Ende eines Laufs: wie lange diese Laeufe dauerten, wie viele Bosse fielen, wie oft das Level geschafft wurde, Rang am Ende und ihr eigener Schaden je Minute. Vergleich: alle Laeufe derselben Klasse.

| Klasse | Faehigkeit (A aktiv, P passiv) | Laeufe | Minuten | Bosse | geschafft | Rang | eigener Schaden/min | Klasse: Minuten / Bosse |
|--------|--------------------------------|--------|---------|-------|-----------|------|---------------------|-------------------------|
| Mage   | A Sturmtotem                   | 1      | 9.0     | 1     | 0         | 5    | 3984                | 5.4 / 0                 |
| Mage   | P Frosthauch                   | 1      | 9.0     | 1     | 0         | 2    | 0                   | 5.4 / 0                 |
| Mage   | P Kriegeratem                  | 1      | 9.0     | 1     | 0         | 5    | 0                   | 5.4 / 0                 |
| Mage   | P Dornenwall                   | 1      | 9.0     | 1     | 0         | 1    | 36                  | 5.4 / 0                 |
| Mage   | A Frostlanze                   | 2      | 7.2     | 0     | 0         | 3    | 15107               | 5.4 / 0                 |
| Mage   | A Frostnova                    | 2      | 7.2     | 0     | 0         | 2    | 5759                | 5.4 / 0                 |
| Mage   | A Sonnenurteil                 | 1      | 5.4     | 0     | 0         | 4    | 9368                | 5.4 / 0                 |
| Mage   | P Hirschgeist                  | 1      | 5.4     | 0     | 0         | 2    | 2363                | 5.4 / 0                 |
| Mage   | P Erneuerung                   | 1      | 5.4     | 0     | 0         | 3    | 0                   | 5.4 / 0                 |
| Mage   | P Lichtfee                     | 1      | 5.4     | 0     | 0         | 1    | 24                  | 5.4 / 0                 |
| Mage   | A Feuerball                    | 2      | 5.4     | 0     | 0         | 3    | 5456                | 5.4 / 0                 |
| Mage   | A Gravitationsbrunnen          | 1      | 5.3     | 0     | 0         | 1    | 1595                | 5.4 / 0                 |
| Mage   | P Geisterschritt               | 1      | 5.3     | 0     | 0         | 6    | 0                   | 5.4 / 0                 |
| Mage   | P Splitterschild               | 1      | 5.3     | 0     | 0         | 1    | 224                 | 5.4 / 0                 |
| Ranger | A Frostnova                    | 1      | 5.6     | 0     | 0         | 1    | 2167                | 5.4 / 0                 |
| Ranger | A Kettenblitz                  | 1      | 5.6     | 0     | 0         | 3    | 3389                | 5.4 / 0                 |
| Ranger | A Sonnenurteil                 | 1      | 5.6     | 0     | 0         | 1    | 4080                | 5.4 / 0                 |
| Ranger | P Kriegeratem                  | 1      | 5.6     | 0     | 0         | 1    | 0                   | 5.4 / 0                 |
| Ranger | P Lebensschild                 | 1      | 5.6     | 0     | 0         | 1    | 0                   | 5.4 / 0                 |
| Ranger | A Klingenwirbel                | 1      | 5.5     | 0     | 0         | 6    | 15631               | 5.4 / 0                 |
| Ranger | P Bollwerk                     | 1      | 5.5     | 0     | 0         | 1    | 0                   | 5.4 / 0                 |
| Ranger | P Notwehr                      | 1      | 5.5     | 0     | 0         | 2    | 0                   | 5.4 / 0                 |
| Ranger | A Bebenschritt                 | 3      | 5.4     | 0     | 0         | 3    | 546                 | 5.4 / 0                 |
| Ranger | A Feuerball                    | 1      | 5.4     | 0     | 0         | 4    | 8193                | 5.4 / 0                 |
| Ranger | A Seelenernte                  | 1      | 5.4     | 0     | 0         | 4    | 8192                | 5.4 / 0                 |
| Ranger | P Erneuerung                   | 1      | 5.4     | 0     | 0         | 3    | 0                   | 5.4 / 0                 |
| Ranger | P Frosthauch                   | 1      | 5.4     | 0     | 0         | 1    | 0                   | 5.4 / 0                 |
| Ranger | P Splitterschild               | 2      | 5.4     | 0     | 0         | 2    | 3082                | 5.4 / 0                 |
| Ranger | A Gravitationsbrunnen          | 2      | 5.3     | 0     | 0         | 3    | 5799                | 5.4 / 0                 |
| Ranger | A Glutspur                     | 1      | 5.1     | 0     | 0         | 4    | 3155                | 5.4 / 0                 |
| Ranger | P Dornenwall                   | 1      | 5.1     | 0     | 0         | 4    | 353                 | 5.4 / 0                 |

## 11. Kombinationen der aktiven Faehigkeiten

Gleiche Auswahl aktiver Faehigkeiten am Ende des Laufs (ab 2 Laeufen), mit Anteil der Faehigkeiten und der Auto-Hits am Schaden.

(keine Daten)

## 12. Wahlraenge, Fusion und Duo-Karten

Gewaehlte Veraenderung je Faehigkeit und Wahlrang (A oder B) und der Schaden der Faehigkeit je Minute in diesen Laeufen. Ohne Wahl gilt A.

| Faehigkeit          | Rang | A Laeufe | A Schaden/min | B Laeufe | B Schaden/min |
|---------------------|------|----------|---------------|----------|---------------|
| Bebenschritt        | 3    | 1        | 546           | 2        | 508           |
| Dornenwall          | 3    | 0        | -             | 1        | 353           |
| Erneuerung          | 3    | 1        | 0             | 1        | 0             |
| Feuerball           | 3    | 0        | -             | 2        | 9164          |
| Frostlanze          | 3    | 0        | -             | 2        | 15107         |
| Frostnova           | 3    | 0        | -             | 1        | 8547          |
| Geisterschritt      | 3    | 0        | -             | 1        | 0             |
| Geisterschritt      | 6    | 1        | 0             | 0        | -             |
| Glutspur            | 3    | 0        | -             | 1        | 3155          |
| Gravitationsbrunnen | 3    | 0        | -             | 1        | 7949          |
| Kettenblitz         | 3    | 1        | 3389          | 0        | -             |
| Klingenwirbel       | 3    | 0        | -             | 1        | 15631         |
| Klingenwirbel       | 6    | 1        | 15631         | 0        | -             |
| Kriegeratem         | 3    | 1        | 0             | 0        | -             |
| Seelenernte         | 3    | 0        | -             | 1        | 8192          |
| Sonnenurteil        | 3    | 0        | -             | 1        | 9368          |
| Splitterschild      | 3    | 0        | -             | 1        | 5968          |
| Sturmtotem          | 3    | 0        | -             | 1        | 3984          |

Laeufe mit Angaben: 7; Fusionen: keine; Duo-Karten: keine

## 13. Erster Sieg je Spielstand

Der Versuch, in dem das Level zum ersten Mal fiel, mit dem Stand an seinem Anfang (ausgegebene Talentpunkte, Ausruestungsteile, Leben) und dem Build am Ende. Ohne Sieg: der beste Versuch (die meisten Bosse).

| Klasse | Bot         | Ergebnis                 | Talente | Teile | Leben | Ausruestung                    | Stufe | Minuten | Bosse | Aktive (Rang)                                          | Passive (Rang)                                  |
|--------|-------------|--------------------------|---------|-------|-------|--------------------------------|-------|---------|-------|--------------------------------------------------------|-------------------------------------------------|
| Mage   | experienced | kein Sieg in 3, bester 2 | 0       | 1     | 85    | 0% Waffe, 1 Ruestung, 0% Tempo | 17.0  | 9.0     | 1.0   | Frostlanze 3, Sturmtotem 5, Frostnova 1                | Frosthauch 2, Kriegeratem 5, Dornenwall 1       |
| Ranger | experienced | kein Sieg in 1, bester 1 | 0       | 0     | 95    | 0% Waffe, 0 Ruestung, 0% Tempo | 10.0  | 5.6     | 0.0   | Frostnova 1, Kettenblitz 3, Sonnenurteil 1             | Splitterschild 2, Kriegeratem 1, Lebensschild 1 |
| Ranger | experienced | kein Sieg in 3, bester 3 | 1       | 0     | 95    | 0% Waffe, 1 Ruestung, 0% Tempo | 16.0  | 5.5     | 0.0   | Klingenwirbel 6, Gravitationsbrunnen 5, Bebenschritt 4 | Bollwerk 1, Notwehr 2                           |

## 14. Talente der besten Laeufe

Knoten mit Rang in den Laeufen mit den meisten Bossen je Klasse (bei Sieg: die Siege).

- Mage (1 Laeufe, 1 Talentpunkte): m_power 1
- Ranger (4 Laeufe, 0 Talentpunkte): r_tips 2

## 7. Tempo der Simulation

41 simulierte Minuten in 24 Rechenminuten je Prozess: 1.7-fache Echtzeit.
