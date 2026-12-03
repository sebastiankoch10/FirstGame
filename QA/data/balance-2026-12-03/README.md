# Balancing K33, 03.12.2026: Bot-Messung nach K30–K36 und Einstellung T1

Auftrag des Nutzers (03.12.): Statistiken sammeln (Schaden und Heilung je Zauber, wie weit Bots mit welchen Zaubern, Talenten und Ausrüstung kommen, Stärke von Zauberkombinationen und Auto-Hits) und „gerne auch bisschen anpassen, wenn etwas deutlich zu schwach oder zu stark ist“ (Spieler- und Gegnerseite, [[DECISIONS]] 03.12.).

## Methode
- Spielstand-Simulation `QA/tools/run_career.py`, Level 1 (Wald), Bot `experienced`, Auswertung `QA/tools/analyze_career.py` (seit 03.12. mit Schaden nach Art, Heilung je Quelle, Fähigkeiten im Build gegen Fortschritt, Kombinationen, Wahlrängen, Fusion/Duo, erstem Sieg je Spielstand, Talenten der besten Läufe).
- **Tempo (`k33r0-a0`):** unverwundbar (`--god`), neues Konto, vier Klassen × zwei Spielstände, `seedstart` 970000. Misst Stufe, Schaden je Quelle und Dauer der Bosskämpfe über volle 30 Minuten. Achtung: Unverwundbare Bots lösen ständig die Makellos-Entladung aus (kein Treffer setzt sie zurück); deren Anteil ist dort überhöht.
- **Spielstand (`k33c1`):** verwundbar, Talente und Ausrüstung bleiben, bis zu 10 Versuche, `seedstart` 980000. Abgebrochen nach 2 Stunden (13 Läufe aus 4 Spielständen), weil die übrigen Spielstände noch im ersten langen Versuch steckten und die Rechenzeit für Kontrolle und Tests gebraucht wurde.
- Kontostufe 7 und 25 der Tempomessung nicht gemessen: Schon das neue Konto ist am Ende übermächtig.
- Bots sind keine Spieler; zwei Spielstände je Klasse streuen stark (der Bot wählt Fähigkeiten je Lauf zufällig).

## Werkzeug-Fehler, die die Messung vorher verfälscht hätten (behoben)
- Bots nahmen bei Wahlrängen immer Veränderung A und nie Fusions- oder Duo-Karten; jetzt wie das Spiel (`qa_resolve_choice`).
- Nach einem verlorenen Leben (drei Leben seit 01.12.) wartet das Spiel in der Pause; der Bot schloss sie nie, der Lauf fror ein und endete als „festgefahren“. Jetzt verteilt er seine Punkte und spielt weiter.
- Ein geschafftes Level wurde als „Tod“ gemeldet (der Endbildschirm setzt auch Game Over). Bot und Auswertung zählen es jetzt als Sieg.

## Befunde (vor T1)
| Messung | Befund |
|---|---|
| Tempo | Stufe bei Minute 30: 92–120 (Ziel 60–90). Alle Bosse fallen; ab Minute 15 in 11–67 s (Zwillinge 32.500 Leben in 11–16 s, Drache 53.360 in 24–67 s), die geschriebenen Kämpfe kommen nicht zum Tragen. |
| Tempo | Schaden je Minute: Entladungen 85.000, Feuerball 51.000, Sternenfall 48.000, Sonnenurteil 43.000, Gravitationsbrunnen 37.000, Reaktionen 29.000, Seelenernte 24.000, Sturmtotem 22.000, Frostnova 17.000, Kettenblitz 11.000, Frostlanze 6.800, Bebenschritt 4.500, Klingenwirbel 1.000, Glutspur 560; Auto-Hits 2.500–9.600 (1–4 % des Schadens). |
| Spielstand | Schwertmeister (neues Konto): Sieg im ersten Versuch, Stufe 109, alle sechs Bosse. Arkanistin und Waldläufer: kein Sieg in 2–6 Versuchen, Tod nach 3–7 Minuten (drei Leben verloren), 0–3 Talentpunkte, höchstens ein Boss. |
| Spielstand | Tödlich für die Fernkämpfer: der Waldwächter (Miniboss Minute 5) in 7 von 12 Toden (Wurfgeschoss, Blitz, Geschoss). Erlittener Schaden Fernkampf 70–100 je Minute bei 20–30 Heilung und 80–100 Leben; Schwertmeister 29 bei 28 Heilung und 250 Leben. |
| Spielstand | Im verwundbaren frühen Spiel liegen Klingenwirbel, Frostlanze und Seelenernte mit gut 7.000 je Minute gleichauf mit dem Feuerball; die neuen Fähigkeiten fallen erst ab Rang 6 zurück (nur die alten sechs haben den großen Sprung). Entladungen beim Schwertmeister 73.000 je Minute, stärkste Einzelquelle. |
| Spielstand | Heilung: Kriegeratem 66 je Minute, Lichtfee 13, Geisterschritt 10, Seelenernte 10; Lebensschild, Vitality und Erneuerung 4 und weniger. |

Einzelberichte: `k33r0-a0.md` (Tempo), `k33c1.md` (Spielstand).

## Einstellung T1–T4 (Spieler- und Gegnerseite; der Altmodus der alten Suiten behält alle alten Werte)
| Bereich | Änderung (Stufe) | Grund |
|---|---|---|
| Stufentempo | `progression_config().scale` 0,45 → 0,6 (T1) → 0,85 (T4); die schnellen ersten Stufen haben eigene Kosten | Stufe 92–120 statt 60–90; mit 0,6 noch 87–104 |
| Hauptbosse | Leben je Fünf-Minuten-Stufe [1,35 1,9 2,5 3,4 4,5 5,8] → [1,35 1,9 3 4,6 6,8 9,5] (T1) → [1,35 1,9 3,6 6,5 10 14,5] (T4) | ab Minute 15 in 11–67 s besiegt, mit T1 noch 2–73 s |
| Minibosse Minute 15 / 25 | Leben ×1,2 / ×1,5 (T1) → ×1,5 / ×2,2 (T4) | Dornenhüter in 10–31 s |
| Waldwächter (Minute 5) | Schlag 42 → 30, Wurf 26 → 18, Geschoss 8 → 6, Berührung 12 → 10 (T1) | tötete die Fernkämpfer |
| Waldschlange | Treffer 0,9 → 0,7 (T1) → 0,55, Warnung 0,55 → 0,7 s, ab Sekunde 150 → 210 (T2) | mit der Fee die Hälfte des frühen Schadens |
| Waldfee | Treffer 1 → 0,8 (T1) → 0,65, ab Sekunde 240 → 300 (T2) | dto. |
| Klassen | Arkanistin 70 → 85 Leben, Waldläufer 82 → 95 (T1); Auto-Hit Arkanistin 46 → 56, Waldläufer 8 → 11 (T3) | Tod nach 3–7 Minuten; Waldwächter nie besiegt |
| Entladungen | `combo_power` ×0,6 (T1) | stärkste Einzelquelle in beiden Messungen |
| Fähigkeiten | Feuerball, Sternenfall, Sonnenurteil, Gravitationsbrunnen ×0,8; Glutspur ×2,5; Bebenschritt ×2 (`spell_balance_factor`, T1) | 30–50 % über dem Feld bzw. weit darunter |
| Neue aktive Fähigkeiten | Rang 6: ×1,7 statt ×1,4 (`ab3_dmg`, T1) | fallen ab Rang 6 hinter die alten zurück |

## Kontrolle
| Runde | Stand | Ergebnis |
|---|---|---|
| `k33t1-tempo` | T1, unverwundbar, neues Konto, Seeds wie `k33r0` | Stufe bei Minute 30: Arkanistin 93, Waldläufer 104, Samurai 87 (vorher 92–120); alle Level geschafft. Bosse: Zwillinge (39.000) 2–21 s, Drache (87.400) 18–73 s, Dornenhüter 10–31 s, Waldwächter 94–168 s, Behemoth 33–176 s. Schaden: Fähigkeiten 54–75 %, Reaktionen 10–24 %, Entladungen bei der Arkanistin 34 %, Auto-Hits 1–2 %. |
| `k33t1-fern` | T1, Arkanistin und Waldläufer verwundbar, Seeds wie `k33c1` | Tod nach 2,8–6,5 Minuten (vorher 3,5–7,5); Spucke und Fee weiter 67 % des erlittenen Schadens. |
| `k33t2-fern` | T2 | Tod nach 5,1–5,6 Minuten, eine Arkanistin 9 Minuten mit einem Boss; jetzt tötet der Blitz des Waldwächters (5 von 7 Toden), Spucke und Fee nur noch 40 %. |
| `k33t3-fern` | T3 | Tod nach 5–6 Minuten im Kampf gegen den Waldwächter (22–47 s, Boss behält 77–86 %). Der Blitz zielt auf den Spieler (Kreis 40 px, 1,15 s Warnung); die Bots weichen ihm kaum aus, obwohl sie Bossflächen sehen und Rollen planen. Für Menschen ist er gut vermeidbar; deshalb keine weitere Entschärfung allein wegen der Bots. |
| `k33t4-tempo` | T4, unverwundbar, neues Konto, Seeds wie `k33r0` | Stufe bei Minute 30: Samurai 65, Arkanistin 76, Schwertmeister 83, Waldläufer 88 (Ziel 60–90); alle Level geschafft. Bosse: Drache 91–127 s, Zwillinge 11–51 s, Dornenhüter 33–40 s, Runenwächter 8–65 s, Behemoth 26–122 s, Waldwächter 20–271 s. Schaden: Fähigkeiten 65–88 %, Reaktionen 0–32 %, Entladungen bis 31 % (Arkanistin, unverwundbar), Auto-Hits 0,5–3 %. Werte einzelner Fähigkeiten streuen bei 1–3 Läufen stark (Sternenfall 48.000 → 10.000 je Minute, Feuerball 51.000 → 90.000); Bebenschritt und Glutspur bleiben auch verdoppelt sehr niedrig, weil sie an Rollen und Laufwege gebunden sind, die der Bot kaum nutzt (Messgrenze, keine weitere Änderung). |

## Bot und Waldwächter (Nachmittag, Auftrag des Nutzers „Option A“)
- **Ursache:** Jeder Schritt des Bots (etwa 58 px) führt aus dem Blitzkreis (40 px), aber er entscheidet alle 0,12 s neu; Ziel (Abstand zum Boss) und Gedränge (100+ Gegner) zogen ihn im Kreis hin und her.
- **Erste Fassung** (`k33b1-fern`, Richtung weg vom Kreismittelpunkt bevorzugt): Blitztreffer je Kampfminute 7,5 → 4,6, aber mehr Berührungen der Horde (6 → 10 je Lauf), weil der Bot stur vom Mittelpunkt weg in die Gegner lief; kein Sieg.
- **Zweite Fassung** (`k33b2-fern`, jede Richtung aus dem Kreis bevorzugt, das Gedränge wählt unter ihnen, die eingeschlagene Richtung bleibt bis draußen; **bleibt im Bot**):

| Runde (je 12 Läufe, Arkanistin und Waldläufer, Seeds wie `k33c1`) | Kampf gegen den Waldwächter (Mittel) | Blitztreffer je Kampfminute | Siege | Boss behält (Median) | Treffer der Fee je Lauf | Berührungen der Horde je Lauf |
|---|---|---|---|---|---|---|
| `k33t3-fern` (ohne Ausweichregel) | 33 s | 7,5 | 2 von 12 | 81 % | 16,9 | 6,2 |
| `k33b1-fern` (erste Fassung) | – | 4,6 | 0 von 10 | 77 % | 6,2 | 12,9 |
| `k33b2-fern` (zweite Fassung) | 65 s | 4,4 | 0 von 10 | 80 % | 6,4 | 13,3 |

- **Ergebnis:** Der Bot weicht Blitz und Blätterkreis der Fee jetzt deutlich besser aus (Blitz je Kampfminute −40 %, Fee je Lauf −60 %) und überlebt den Kampf doppelt so lange. Er stirbt trotzdem nach 4–6 Minuten (Median 5,4): Wer aus dem Kreis läuft, läuft in die Horde (Berührungen doppelt so oft), und Spucke der Schlange (19 Treffer, 92 Schaden je Lauf) und Geschosse des Bosses bleiben. Erlittener Schaden je Lauf: Blitz 118, Horde 110, Schlange 92, Fee 52, Bossgeschoss 35.
- **Bewertung:** Die zwei Siege ohne Ausweichregel liegen bei 10–12 Läufen im Zufall. Die Ausweichregel bleibt, weil sie dem Verhalten eines Spielers entspricht. Für Minute 0–6 der Fernkämpfer bleibt der Bot trotzdem ohne belastbare Aussage: Er kann Gedränge, Spucke und Kreise nicht wie ein Mensch zugleich lesen (Messgrenze). Keine weitere Entschärfung der Gegner allein wegen der Bots; das entscheidet der Spieltest.

## Nachtmessung `k33n1` (03.12., abgebrochen, nicht wiederholt)
- Frage des Nutzers: Wann schaffen es die Bots über Kontostufe, Talente und Ausrüstung, mit Statistik je Zauber und Build. Vier Klassen × zwei Spielstände, Bot `experienced`, Talente und Ausrüstung bleiben, Level 1–3, bis zu 10 Versuche je Level, `seedstart` 990000.
- Start 15:38, beim Neustart des PCs um 17:28 abgebrochen; kein Bericht. Teilstand nach 23 Läufen (Protokoll `k33n1.log`): fast alle enden in Level 1 zwischen Minute 5 und 12 (Stufe 11–31); ein Arkanistin-Lauf erreichte den Endboss (31,1 min, Stufe 83, fünf Bosse), ein anderer Arkanistin-Spielstand blieb nach zehn Versuchen in Level 1.
- **Nicht wiederholt (Nutzer 03.12. abends, [[DECISIONS]]):** Solange Bosse (K34), Minibosse und Level noch entstehen, misst eine lange Spielstand-Messung vor allem das Können des Bots. Gemessen wird nur noch das Tempo bei Kontostufe 7 und 25 (`k33a7`, `k33a25`, unverwundbar, je Level 1, `seedstart` 970000; Berichte `k33-konto7.md`, `k33-konto25.md`, Fortschritt `k33r.log`).

## Offen
- Spieltest des Nutzers mit Arkanistin und Waldläufer in den ersten Minuten; die Bots erleiden dort aus vielen Quellen zugleich 70–100 Schaden je Minute (Horde, Spucke, Fee, Waldwächter).
- Ein Lauf der Tempomessung (Schwertmeister, Seed 990000) hing über eine Stunde ohne Fortschritt; das Nachspiel mit demselben Seed (alter und neuer Stand) lief durch. Nicht nachspielbar; beobachten.
- Auswertung der Kontostufen 7 und 25 (läuft seit 03.12. abends).
