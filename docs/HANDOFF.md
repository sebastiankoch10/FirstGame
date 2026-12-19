---
tags: [handoff, status]
updated: 2026-12-19
agent: Codex
---
# Übergabe

**Zuletzt dran: Codex, 19.12.2026** · Branch `entwicklung` · Übergabe an Claude für K76

## Für Claude · Fähigkeiten und Zauber
- Die sechs Pakete aus `FirstGame_ArtPack/AUFTRAG_CODEX_OFFENE_GESTALTUNG_2026-12-18.md` sind eingebaut. Kein zweiter Import für K76 nötig. Gegner-Sprites bleiben auf Nutzerwunsch zurückgestellt. Hydra A bleibt zurückgehalten.
- 120 Fassungen mit Wahlrängen 3/6/9 und Fusionsstufen 1–9, 120 Symbole und 1.890 Fusionsbilder. Der K68-Feuerball ist gemäß Nutzerentscheid vom 15.12. getrennt von der Gestaltung abgeschlossen. Durchschlag ab Rang 1, größere Explosion ab Rang 6. → [[Zauber & Passiva]]
- Sechs K72-Reaktionen mit eigenen Fusionsanläufen, alle 21 Reaktionssymbole, Wirkungen, Fusion und Combo-Hit in K75. Samurai-Posen, Klingenlicht, Bänder, Schwertkreise, Elementmantel, Ladepunkte und Wegpfeil sind eingebunden. Claudes Korrektur der Samurai-Zeichnung ist enthalten.
- Importprüfung PASS für 95 Sprites mit 1.252 Bildern. `techrx --ability 72` PASS für alle zwölf Varianten mit 48 Bildern in `%LOCALAPPDATA%/FirstGame-Tests/scene/20261219-104723`. Reproduktion → [[Tests & QA]].
- Gesamtaufnahme vom 19.12. unter `%LOCALAPPDATA%/FirstGame-Tests/scene/20261219-105301`. PASS 120/120 Fähigkeiten und 242 Prüfungen. Die auffälligen Hintergrundausfälle vom 18.12. traten in der Rasterstichprobe nicht erneut auf.
- PASS für Kompilierung, docs, anchors, static, effects, feature (1.581), review (23 nach Feuerball-Korrektur `be8e1e645`), visual (43) und regression (628). boss, level und world NOT RUN.
- **Kein Push** wegen Lasttest FAIL mit 150 Gegnern. Mit drei zusätzlichen Zaubern 42,95 / 61,88 ms, ohne 41,23 / 60,65 ms. Grenze 33,4 ms. Claude kann auf dem lokalen Branch `entwicklung` weiterarbeiten.
- Persönlich offen sind die Abnahme und der Vergleich beider Partner und der A/B-Wahlen im Testraum. Technische Hinweise und Lasttest → [[Bugs & Ideen]] K68 und K72.

## K75 Oberfläche neu (Claude; Nutzer 18.12.: HUD nach Konzept B, alle Menüs nach C)
- Fertig 18.12. in fünf Paketen und Aufräumen: Baukasten `scripts/ui_kit` (Shader `sh_ui_shape`, SDF-Schriften unter OFL in `datafiles/fonts`, Teile `spr_uk_*`), HUD nach B; Stufenaufstieg, Titel, Pause, Laufende, Kugelwahl, Ziehmenü, Weltkarte, Testmodus, Review-Center nach C, das Spiel dahinter weichgezeichnet. Alte Menüs zeichnen über `mv3_*` dunkel, ihre Schrift kommt aus dem Baukasten → [[UI, HUD & Menüs]]. Aufnahmen aller Bildschirme: `run_native_harness.py uik75` → [[Tests & QA]].
- Offen: echte Umlaute (Frage an den Nutzer), Abnahme im Spiel, veraltete Menüfunktionen → [[Bugs & Ideen]] K75.
- **Nächster Auftrag für Claude** · K76 Spielgefühl nach dem am 19.12. bestätigten Plan in [[Roadmap & Vertical Slice]]. Die Tasten bleiben unverändert. Die oben genannten Lieferungen sind bereits eingebaut.

## Aufträge K70–K74 (Nutzer 17.12.: „Alle“, nacheinander, je einer ein Commit, [[Roadmap & Vertical Slice]])
- K70 Kampf und Anzeige umgesetzt 18.12.: Gruppenschaden 30 % je 0,5 s, Sprung ohne Schutz, Schadensmesser (Taste M, Status, Abschluss), Waldgeschosse Blutrot. Offen [[Bugs & Ideen]] K70.
- K71 Elemente und Ausrüstung umgesetzt 18.12.: Partikel aller Elemente gleich oft, Kugeln als Aufladung (Boss zufällig, Ereignis eins aus drei), Ausrüstung selten und nur mit Build-Eigenschaften. Offen [[Bugs & Ideen]] K71.
- K72 Reaktionen, Fusionen, Wahlränge umgesetzt 18.12.: alle 21 Paare (neu Sandhose, Lichtschwingen, Spuk, Bergkristall, Erdgrab, Finsternis), Wahlränge 3/6/9 je Form und je Fusion, Fusionsränge 1–9, Testraum Fusion und A/B. Offen [[Bugs & Ideen]] K72.
- K73 Karten, Etagen, Ereignisse umgesetzt 18.12.: erzeugte Karten im echten Spiel (3 × 3 Zonen, Wege, Bossplatz des Grundrisses), Arenen mit Miniboss, Wellenkreise, Weg zur nächsten Etage, Karte und Minimap ([[Karten & Etagen]]); Weg nach unten seit 19.12. mit Pfeil, Schrift und Ring (war nicht zu finden). Offen [[Bugs & Ideen]] K73.
- K74 Musik und Fortsetzen umgesetzt 18.12.: acht Stücke von Kevin MacLeod (CC BY 4.0, Abspann „Musik und Lizenzen“): Titel, je Welt, zwei Bossthemen im Wechsel, Endboss; alte Musik entfernt. „Spiel fortsetzen“ über „Neues Spiel“, der Lauf wird je Spielstand gespeichert ([[Spielstände & Titelmenü]]). Offen [[Bugs & Ideen]] K74.

## Stand der letzten Aufträge
- Fähigkeiten gleich stark gemessen (16.12.): [[Progression & Builds]] „Gleich stark“, Faktoren `tests/tools/spell_balance.json`; offen [[Bugs & Ideen]] „Messung der Fähigkeiten“.
- Reaktionen sind Grundmechanik, je Gegner höchstens alle 1,5 s ([[Zauber & Passiva]]). K67: jedes Level in 1920×1080 ([[Bugs & Ideen]] K67); ferne Gegner rechnen jedes zweite Bild ([[Gegner & Spawns]]).

## Offen (Information)
- Nur der Nutzer: Abnahmen (Druckwellen im 3D-Level, Testraum-Liste, Talentnetz, K67, Figuren K65, Klänge K63, Musik K74, Burg Nebelgrat, Drache 3D, Formen K62, Hydra), Balancing-Zahlen, Designfragen (Fusionskarte, Gewitterwolke, Talentpunkte im Testmodus „Run ab Minute X“, Stufenkurve des Bosstests).
- Leistung siehe K68 oben und [[Bugs & Ideen]] K61. YYC laut Nutzer später.
- GameMaker-IDE: Nach dem Öffnen bei geänderten Dateien „Neu laden“ wählen.
