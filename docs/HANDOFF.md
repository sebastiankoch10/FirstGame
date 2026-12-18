---
tags: [handoff, status]
updated: 2026-12-18
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 18.12.2026** · **K75 „Oberfläche neu“ läuft:** Konzeptbilder in drei Versionen vorgelegt (`FirstGame_ArtPack/ui/konzepte_k75_2026-12-18/auswahl.html`: A Pixel-Metall, B Dark Fantasy, C modern; je Kampf mit Boss, Hauptmenü, Stufenaufstieg), **wartet auf die Wahl des Nutzers** und seine Antwort zu echten Umlauten ([[Bugs & Ideen]] K75); danach Umbau aller Bildschirme in Paketen ([[Roadmap & Vertical Slice]] K75). Aufträge K70–K74 des Nutzers vom 17.12. umgesetzt, nicht abgenommen (unten). Codex arbeitet an K68 weiter (unten).

## An Codex · Auftrag des Nutzers · 18.12.2026
- „Offene Gestaltung Fähigkeiten, Reaktionen, Symbole“ in sechs Paketen (K68 abschließen, sechs Reaktionen K72, Symbole der 21 Reaktionen, eigenes Symbol je Fähigkeit und Fusion, Wahl- und Fusionsränge im Effekt, alles „wartet auf Codex“): `FirstGame_ArtPack/AUFTRAG_CODEX_OFFENE_GESTALTUNG_2026-12-18.md`. Start auf das „los“ des Nutzers. Nur Gestaltung, keine Werte; die Zeichenwege der Oberfläche (K75) bleiben bei Claude.

## K68 · 120 Spielerfähigkeiten
- Der Folgeauftrag des Nutzers erweitert die Dreierprobe auf alle 80 aktiven und 40 passiven Fähigkeiten ohne Zwischenstopp. Die Effekte sind direkt eingebunden. Für Claude ist kein separater Einbau nötig.
- Alle 15 Formen einschließlich der älteren Elementfassungen nutzen 24 Blender-Körper, eine kachelbare Textur und `sh_skill3d`. Keine Änderung an Trefferflächen, Schaden, Abklingzeiten oder Klassenwerten. → [[Zauber & Passiva]], [[Effekt-Bestand]].
- `skillbook` prüft die tatsächlichen Zeichenaufrufe und nimmt sechs Ausgaben à 20 Bilder auf. `skill3d` zeigt den Ablauf von Lunte, Eisblume und Blitzschere. → [[Tests & QA]].
- Letzte Gesamtaufnahme PASS mit 120 unterschiedlichen IDs, 120 Bildern und keinem Laufzeitfehler. Stufe 3 PASS nach Wiederholung von `anchors`. Lasttest bei 150 Gegnern FAIL in beiden Szenarien, siehe [[Bugs & Ideen]] K68.
- Sichtung durch den Nutzer offen, einschließlich Überlagerungen durch Lebensbalken und Trefferzahlen. → [[Bugs & Ideen]] K68.

## Aufträge K70–K74 (Nutzer 17.12.: „Alle“, nacheinander, je einer ein Commit, [[Roadmap & Vertical Slice]])
- K70 Kampf und Anzeige umgesetzt 18.12.: Gruppenschaden 30 % je 0,5 s, Sprung ohne Schutz, Schadensmesser (Taste M, Status, Abschluss), Waldgeschosse Blutrot. Offen [[Bugs & Ideen]] K70.
- K71 Elemente und Ausrüstung umgesetzt 18.12.: Partikel aller Elemente gleich oft, Kugeln als Aufladung (Boss zufällig, Ereignis eins aus drei), Ausrüstung selten und nur mit Build-Eigenschaften. Offen [[Bugs & Ideen]] K71.
- K72 Reaktionen, Fusionen, Wahlränge umgesetzt 18.12.: alle 21 Paare (neu Sandhose, Lichtschwingen, Spuk, Bergkristall, Erdgrab, Finsternis), Wahlränge 3/6/9 je Form und je Fusion, Fusionsränge 1–9, Testraum Fusion und A/B. Offen [[Bugs & Ideen]] K72.
- K73 Karten, Etagen, Ereignisse umgesetzt 18.12.: erzeugte Karten im echten Spiel (3 × 3 Zonen, Wege, Bossplatz des Grundrisses), Arenen mit Miniboss, Wellenkreise, Weg zur nächsten Etage, Karte und Minimap ([[Karten & Etagen]]). Offen [[Bugs & Ideen]] K73.
- K74 Musik und Fortsetzen umgesetzt 18.12.: acht Stücke von Kevin MacLeod (CC BY 4.0, Abspann „Musik und Lizenzen“): Titel, je Welt, zwei Bossthemen im Wechsel, Endboss; alte Musik entfernt. „Spiel fortsetzen“ über „Neues Spiel“, der Lauf wird je Spielstand gespeichert ([[Spielstände & Titelmenü]]). Offen [[Bugs & Ideen]] K74.

## Offene Punkte abgearbeitet (17.12.)
- Nach Codex' K68-Commit entfernen: fünf tote Funktionen ([[Bugs & Ideen]] „Code aufräumen“).
- Druckwelle, Hitzeflimmern, Farbumschlag und Farbversatz wirken seit 17.12. im 3D-Level ([[Rendering & Pixelraster]]). Tests: docs, effects, anchors, static, regression 628 PASS, visual 43 PASS (vor der letzten Rundung des Farbversatzes); feature, boss, level, world NOT RUN (Gesamtlauf auf Wunsch des Nutzers abgebrochen). Offen: Abnahme im Spiel ([[Bugs & Ideen]] „Reste des 2D-Walds“).
- Bossfolge je Level (17.12., Nutzer): kein Boss zweimal in einem Level, jeder genau einmal Endboss ([[Bosskatalog]], [[Boss-Design]]). Offen: Abnahme im Spiel, besonders Drache und K64-Endkämpfe in Minute 10 und 20 (nur 3 bzw. 6 Fähigkeiten).
- Auftrag „Balancing und Level-Elemente“ erledigt: Bosse −30 % Leben (Nutzer ohne Messung, [[Boss-Design]]); Hauptelemente je Level reagieren miteinander, alle sieben fallen weiter (Korrektur des Nutzers am selben Tag, [[Elemente]]); Samurai drei Schwertkreise statt zehn ([[Klassen]]). Offen: Abnahme im Spiel.

## Stand der letzten Aufträge
- Fähigkeiten gleich stark gemessen (16.12.): [[Progression & Builds]] „Gleich stark“, Faktoren `tests/tools/spell_balance.json`; offen [[Bugs & Ideen]] „Messung der Fähigkeiten“.
- Reaktionen sind Grundmechanik, je Gegner höchstens alle 1,5 s ([[Zauber & Passiva]]). K67: jedes Level in 1920×1080 ([[Bugs & Ideen]] K67); ferne Gegner rechnen jedes zweite Bild ([[Gegner & Spawns]]).

## Offen (Information)
- Nur der Nutzer: Abnahmen (Druckwellen im 3D-Level, Testraum-Liste, Talentnetz, K67, Figuren K65, Klänge K63, Musik K74, Burg Nebelgrat, Drache 3D, Formen K62, Hydra), Balancing-Zahlen, Designfragen (Fusionskarte, Gewitterwolke, Talentpunkte im Testmodus „Run ab Minute X“, Stufenkurve des Bosstests).
- Leistung: `rare_salvo` über der Grenze; größter Hebel bleibt YYC (laut Nutzer später), danach die Gegner im Bild ([[Bugs & Ideen]] K61).
- Fremde Änderungen bleiben erhalten: Projektdatei (IDE-Sortierung), Spawner, Berichte, `QA/data`, Codex' offene K68-Arbeit.
- GameMaker-IDE: Nach dem Öffnen bei geänderten Dateien „Neu laden“ wählen.
