# Balancing K4, Runden 0–2, 01.12.2026 (Level 1, unverwundbare Bots)

Ziele des Nutzers vom 30.11. (Roadmap K4 in `docs/Design/Roadmap & Vertical Slice.md`): in Akt 1 Level 1 bis Minute 30 **Stufe 60–90**; **Auto-Hits 30–40 %** des Schadens, den Großteil machen die Zauber; **alle Klassen etwa gleich schnell**.

## Methode
- Spielstand-Simulation (`QA/tools/run_career.py`) mit `--god`: Der Bot nimmt keinen Schaden, damit Tempo und Schadensanteile über die vollen 30 Minuten messbar sind, unabhängig davon, wie gut er ausweicht. Seit 01.12. bricht ein unverwundbarer Bot bei langen Bosskämpfen nicht mehr ab, nur noch, wenn er 4 Minuten nichts tötet.
- Level 1 (Wald), je Klasse 2 Spielstände, Bot `experienced`, ein Versuch. Drei Kontostände über `--xp`: **neu** (0), **Kontostufe 7** (18.900 Erfahrung, etwa die Mitte der Versuche in Akt 1 Level 1) und **Kontostufe 25** (157.500, fortgeschritten). Die Talentpunkte verteilt der Bot zu Beginn: erst die großen Knoten, dann abwechselnd Klassen- und allgemeiner Baum (seit Runde 1; in Runde 0 zuerst der ganze Klassenbaum).
- Auswertung: `QA/tools/analyze_career.py`, Abschnitt 6 „Tempo eines Laufs je Klasse“ (Stufe bei Minute 10/20/30 aus den Zeitproben, Auto-Hit-Anteil bis Minute 30, Kills je Minute) und Abschnitt 5 (Schaden je Quelle).
- Bots sind keine Spieler: Die Zahlen vergleichen Zustände und Klassen untereinander. Mit n = 2 je Klasse streuen sie stark (der Bot wählt seine Fähigkeiten je Lauf zufällig).

## Befehle und Seeds
Vom Projektordner aus; `<runde>` ist `k4r0`, `k4r1`, `k4r2`. Die Runde mit Konto 0 baut die Testkopie, die anderen nutzen sie mit `--reuse <Ordner>\artifact`.

```
python QA/tools/run_career.py --label <runde>-a0  --xp 0      --seedstart 950000 --classes Sword,Mage,Ranger,Samurai --personas experienced --keep all --gear 1 --careers 2 --levels 1 --attempts 1 --god --workers 8 --timeout 7200
python QA/tools/run_career.py --label <runde>-a7  --xp 18900  --seedstart 951000 --reuse <artefakt> (übrige Schalter wie oben)
python QA/tools/run_career.py --label <runde>-a25 --xp 157500 --seedstart 952000 --reuse <artefakt> (übrige Schalter wie oben)
python QA/tools/analyze_career.py "%LOCALAPPDATA%\FirstGame-Tests\career\<label>-<zeit>" --md QA/data/balance-2026-12-01/<label>.md
```

Seed eines Spielstands = `seedstart + 1000·n + 100000·Klasse + 20000` (Bot `experienced`) mit Klasse Sword 0, Mage 1, Ranger 2, Samurai 3 und n = 0, 1. Alle drei Runden nutzen dieselben Seeds, damit die Änderungen mit demselben Glück verglichen werden. Programmstand: Runde 0 mit dem Spielcode von `a142e432` und den Werkzeugschaltern vom 01.12., Runde 1 und 2 mit den Änderungen der jeweiligen Runde (alle im Commit des K4-Schritts).

## Ergebnisse (Median, n = 2 je Klasse)

| Runde | Konto | Stufe Minute 30 | Auto-Hits % | Kills/min |
|---|---|---|---|---|
| 0 | neu | Mage 19, Samurai 24, Ranger 32, Sword 34 | 3–20 | 167–420 |
| 0 | Stufe 7 | 33–36 | 21–28 | 403–453 |
| 0 | Stufe 25 | 44–53 | 53–67 | 633–835 |
| 1 | neu | 42–56 | 4–13 | 323–483 |
| 1 | Stufe 7 | 56–57 (Obergrenze 58) | 17–22 | 463–558 |
| 1 | Stufe 25 | 58 ab Minute 20 (Obergrenze) | 44–59 | 735–1104 |
| 2 | neu | Mage 48, Samurai 52, Ranger 57, Sword 62 | 4–12 | 369–525 |
| 2 | Stufe 7 | 63–72 | 16–24 | 521–761 (Mage) |
| 2 | Stufe 25 | 80–92 | 44–56 | 866–1169 (Mage) |

Einzelberichte: `k4r<runde>-a<konto>.md` in diesem Ordner.

## Änderungen je Runde
- **Runde 0:** Stand vor K4. Befund außerdem: Mit frischem Konto schaffen die Bots selbst unverwundbar den Miniboss der Minute 5 oft nicht in 7 Minuten (Waldwächter 5.939 Leben, etwa 13 Schaden je Sekunde am Boss); nur 2–3 % ihres Schadens gehen auf Bosse, weil die Horde in der offenen Waldphase weiterläuft und Auto-Hits wie Fähigkeiten den nächsten Gegner treffen.
- **Runde 1:** Stufenkosten ×0,5 (`progression_config().scale`); Startstab der Arkanistin 40 / 72 statt 25 / 96; Bot verteilt Talentpunkte gemischt. Ergebnis: Alle Klassen schaffen frisch alle sechs Bosse; Stufen fast verdoppelt, aber bei 58 war Schluss (voller Build samt Erwachen).
- **Runde 2:** Stufen gehen nach vollem, erwachtem Build ohne Wahl weiter (nur Stufenwachstum); Stufenkosten ×0,45; alle Startwaffen +40 % (Arkanistin 56 / 72). Ergebnis: Stufenziel erreicht; Auto-Hit-Anteil kaum verändert; Arkanistin ab Kontostufe 7 die schnellste Klasse.
- **Danach (ohne eigene Messung):** Stab der Arkanistin 46 / 72.

## Lesart und offene Punkte
- **Stufe 60–90:** erreicht für Kontostufe 7 (63–72) und 25 (80–92); ein ganz neues Konto liegt bei 48–62.
- **Auto-Hits 30–40 %: nicht erreicht, und mit den heutigen Regeln nicht über die ganze Kampagne erreichbar.** Auto-Hits wachsen mit dem Spielstand etwa um das 20-Fache (Kontostufe 0 → 25), vor allem durch die Auto-Hits 4–6 der großen Knoten, die ganze Gruppen treffen; die Fähigkeiten wachsen nur im Lauf. Kollision zweier Vorgaben (große Stärkesprünge aus den Auto-Hit-Stufen gegen einen festen Anteil von 30–40 %), dem Nutzer gemeldet (Roadmap, „Offene Fragen“).
- **Klassen:** frisch ist die Arkanistin am langsamsten, ab Kontostufe 7 (mit 56er Stab) am schnellsten; der Waldläufer ist ab Kontostufe 7 am langsamsten. Wegen n = 2 und zufälliger Fähigkeiten nur eine Richtung.
