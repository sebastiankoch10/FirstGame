# Leben der Eliten, Messung 07.12.2026

Auftrag des Nutzers (06./07.12.): „Eine Elite darf bei seiner Stärke bis zu 20 Sekunden leben“; Antwort auf die Rückfrage: die Kurve nach Minute **mit Bots messen**, und **alle Eliten etwa 20 s**, gleich welche Gegnerart darunter steckt.

## Methode
- Spielstand-Simulation `QA/tools/run_career.py`, Level 1 (Wald), Bot `experienced`, unverwundbar (`--god`), Kontostufe 7 (`--xp 18900`), je Klasse 2 Spielstände, ein Versuch.
- Neu in der Testkopie: `qa_elite_track` / `qa_elite_died` (`QA/tools/qa_telemetry.gml`, Anker in `elite_on_death`) halten für jede Elite fest, wann sie zuerst Schaden nahm und wann sie fiel, dazu Leben und Schild. Ein unverwundbarer Bot verliert bei einem Treffer jetzt trotzdem seine Makellos-Ladungen (`combo_on_hit`); vorher blähte die Dauer-Entladung seinen Schaden auf.
- Auswertung `tests/tools/enemies/elite_life_fit.py`: je Elite Schaden je Sekunde = Leben / (Tod − erster Schaden); je Minute der Kurve der Median im Fenster darum. Skaliert auf den Nutzer über den Gesamtschaden bis Minute 13 (Nutzer 12,9 Mio., Spieltest 05.12.; Bots im Median 1,31 Mio.): Faktor 9,8.

```
python QA/tools/run_career.py --label elite-a7 --xp 18900 --seedstart 990000 --classes Sword,Mage,Ranger,Samurai --personas experienced --keep all --gear 1 --careers 2 --levels 1 --attempts 1 --god --workers 8 --timeout 7200
python tests/tools/enemies/elite_life_fit.py "%LOCALAPPDATA%\FirstGame-Tests\career\elite-a7-<zeit>" --user-damage 12900000 --user-minute 13
```

## Ergebnis (8 Läufe, 438 Eliten erschienen, 352 gefallen)
| Minute | n | Schaden/s der Bots an einer Elite (Median) | × 9,8 = Bezug in `dps_curve` | Leben bei 20 s |
|---|---|---|---|---|
| 2 | 16 | 67 | 650 | 13.000 |
| 5 | 26 | 79 | 770 | 15.400 |
| 8 | 30 | 91 | 890 | 17.800 |
| 11 | 32 | 119 | 1.170 | 23.400 |
| 15 | 48 | 154 | 1.520 | 30.400 |
| 20 | 51 | 315 | 3.090 | 61.800 |
| 25 | 55 | 475 | 4.660 | 93.200 |
| 30 | 46 | 576 | 5.660 | 113.200 |

## Lesart und Grenzen
- Bots treffen eine Elite meist nebenbei; ihr Schaden an einer Elite ist 5–10 % ihres Gesamtschadens. Das ist die Spielwirklichkeit eines Bots, nicht die eines Spielers, der die Elite gezielt angreift.
- Die Skalierung auf den Nutzer beruht auf **einem** Messpunkt (Minute 13) und nimmt an, dass sein Vorsprung über den ganzen Lauf gleich bleibt (vollerer Talentbaum von Beginn an).
- Eine Kontrollrunde mit den neuen Werten (erwartet: Bots etwa 200 s je Elite) ist nicht gelaufen.
- Nebenbefund: Mit Bossen × 6 und den damals sehr hohen Eliten-Startwerten erreichte kein Bot das Levelende in 45 Minuten (2–3 von 6 Bossen besiegt).
