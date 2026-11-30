# Spielstand-Simulation Level 1, 30.11.2026 (K1, pausiert)

Messung des heutigen Walds als Maßstab, bevor das Spiel eine Gesamtstruktur hat. Seit dem Nutzerauftrag vom 30.11. pausiert: Bot-Balancing erst nach dem Gesamtplan (Spiellänge, Akte und Level, Tempo von Talentpunkten und Ausrüstung). Einordnung: `docs/Systeme/Tests & QA.md`, Abschnitt „Spielstand-Simulation“; Schritte K1–K6 in `docs/Design/Roadmap & Vertical Slice.md`.

| Bericht | Inhalt | Läufe |
|---|---|---|
| `base-melee.md` | Schwertmeister und Samurai, Bots `average` und `experienced`, je drei Spielstände; alle Talentpunkte und die Ausrüstung bleiben | 114 aus 12 Spielständen, **abgebrochen** am 30.11. um 16:13 nach 9–12 Versuchen (Nutzerauftrag) |
| `base-melee-meta.md` | wie oben, nur `experienced`, je zwei Spielstände; Talentregel des Spiels heute (nur Punkte von Hauptbossen bleiben) | 60 aus 4 Spielständen, je 15 Versuche (Obergrenze) |
| `base-ranged.md` | Arkanistin und Waldläufer, `average` und `experienced`, je ein Spielstand; alle Talentpunkte und die Ausrüstung bleiben | 60 aus 4 Spielständen, je 15 Versuche (Obergrenze) |

„offen“ in Abschnitt 1 heißt: Level 1 nicht geschafft. Bei `base-melee` liegt das am Abbruch, nicht an der Obergrenze der Versuche.

## Stand des Programms
- Commit `be97a05a` (Spielcode und Bot). Der Spielcode ist seitdem unverändert (Stand 30.11.).
- `base-melee` und `base-melee-meta` liefen auf einem Build kurz vor diesem Commit. Ihm fehlte nur die Bewegungsregel der Fernkampfklassen (`if(!is_melee)` in `qa_bot_step`), die für Schwertmeister und Samurai nicht greift. `base-ranged` lief auf einem Build mit dieser Regel.
- Gleiche Seeds auf demselben Stand sollten dieselben Läufe ergeben (feste 60-Hz-Logik, eigener Zufall des Bots). Durch Wiederholung geprüft ist das nicht.
- Unter voller Last (20 Prozesse auf 20 logischen Kernen) liefen die Simulationen mit der 1,2-fachen Echtzeit je Prozess; die Last ändert nur die Dauer, nicht die Ergebnisse.

## Wiederholen
Vom Projektordner aus, auf `be97a05a` oder einem Stand mit unverändertem Spielcode und Bot. Der Runner baut eine Testkopie unter `%LOCALAPPDATA%\FirstGame-Tests\career\<label>-<zeit>\`; `--reuse <Ordner>\artifact` nutzt einen vorhandenen Build.

```
python QA/tools/run_career.py --label base-melee --classes Sword,Samurai --personas average,experienced --keep all --gear 1 --careers 3 --levels 1 --attempts 15 --seedstart 910000 --workers 12 --timeout 14400
python QA/tools/run_career.py --label base-melee-meta --classes Sword,Samurai --personas experienced --keep meta --gear 1 --careers 2 --levels 1 --attempts 15 --seedstart 910000 --workers 4 --timeout 14400
python QA/tools/run_career.py --label base-ranged --classes Mage,Ranger --personas average,experienced --keep all --gear 1 --careers 1 --levels 1 --attempts 15 --seedstart 910000 --workers 4 --timeout 14400
python QA/tools/analyze_career.py "%LOCALAPPDATA%\FirstGame-Tests\career\<label>-<zeit>" --md QA/data/career-2026-11-30/<label>.md
```

Seed eines Spielstands = `seedstart + 1000·n + 100000·Klasse + 10000·Bot` mit Klasse Sword 0, Mage 1, Ranger 2, Samurai 3 und Bot beginner 0, average 1, experienced 2; n zählt die Spielstände ab 0.

| Messung | Seeds |
|---|---|
| base-melee | Sword average 920000, 921000, 922000 · Sword experienced 930000, 931000, 932000 · Samurai average 1220000, 1221000, 1222000 · Samurai experienced 1230000, 1231000, 1232000 |
| base-melee-meta | Sword experienced 930000, 931000 · Samurai experienced 1230000, 1231000 (dieselben Seeds wie in base-melee, damit die Regeln mit demselben Glück verglichen werden) |
| base-ranged | Mage average 1020000 · Mage experienced 1030000 · Ranger average 1120000 · Ranger experienced 1130000 |

Wer `base-melee` vollständig wiederholt, bekommt bis zu 15 Versuche je Spielstand statt der abgebrochenen 9–12.

## Lesart
Bots sind keine Spieler: Die Zahlen vergleichen Regeln, Klassen und Fähigkeiten untereinander. Ob ein Mensch Level 1 schafft, sagen sie nicht. Die Fähigkeitswerte hängen an der Bauweise des Bots (je Lauf zufällig drei aktive und drei passive Fähigkeiten); Schutzwirkung wird nicht gemessen, nur Schaden und Heilung.
