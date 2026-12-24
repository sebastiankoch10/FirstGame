---
tags: [handoff, status]
updated: 2026-12-24
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 24.12.2026** · Branch `entwicklung` · Dauerauftrag und die Restliste R1 bis R26 ([[Roadmap & Vertical Slice]]) sind abgearbeitet. Nichts davon ist persönlich abgenommen.

## Zuletzt gearbeitet an
- **Levelorte neu (24.12., Nutzer):** Die Orte der Level 5 bis 9 aus der Geschichte sind verworfen; erst spektakuläre Orte, dann wird die Geschichte angepasst ([[Roadmap & Vertical Slice]] „Levelorte“). Sechs Ideen für die Wüste nach dem Versunkenen Tempel liegen in `FirstGame_ArtPack/auswahl_2026-12/ort_wueste_*.jpg`.
- **Erste Wahl der Figurentafeln (24.12., Nutzer):** Ergebnis in [[Visuelles Leitbild & Animation]] 4.7; gemalt und eingebaut wird noch nichts davon.
- **Drache Aschenflügel neu (23.12., Nutzer „B, leg los“):** grün mit Aschenflügeln, acht Richtungen, 36 gemalte Haltungen, Bewegung dazwischen im Spiel ([[Godot-Fassung]] `dragon_figure.gd`, [[Bild-KI]] `drache.py`). Schaden, Zeiten und Größen gleich. Aussehen vom Nutzer nach dem Video bestätigt (24.12., „Passt so“). Danach Blick beim Geteilten Atem berichtigt; Film aller Attacken `abnahme_drache_attacken.mp4`. Als Nächstes will der Nutzer einen neuen Boss anfangen (welcher, ist offen).
- **Sichtbarkeit und Ruhe (23.12., Nutzer):** kein Bildschirmwackeln durch eigene Angriffe; die Heldin steht vor ihren eigenen Effekten; Kleinigkeiten an mehreren Bossen.
- **Geschichte (23.12., Nutzer „mach einfach mal“):** in Godot gebaut: seltene Sätze im Lauf, Seite „Chronik“, neue Bossnamen (Die Amme, Der Chor, drei Türen, König ohne Namen, Ise und Brande), nach Level 9 die Frage mit zwei Enden. Soll und alle Texte: [[Geschichte & Welt]] (verrät alles), Ist: [[Geschichte im Spiel]].
- **Skelette neu (23.12.):** Krieger, Späher und Wache nach dem neuen Figurenstandard in allen Richtungen und Bewegungen gemalt und im Spiel (Wald, Nebelgrat, Versunkener Tempel); Laufen seit dem Abend mit acht Bildern je Richtung ([[Bild-KI]] `laufen.py`).

## Ausprobieren
- `& "godot\Spiel starten.cmd"` (PowerShell im Projektordner).
- Der Drache: `& "godot\Spiel starten.cmd" -- boss=dragon stage=3` (`ability=beam` wiederholt nur den Feuerstrahl).
- Das Ende der Geschichte ohne Durchspielen: `& "godot\Spiel starten.cmd" -- campaign=9 seed=3 time=1500 level=60 nodeath protect story_end=60` (dann selbst antworten; mit `story_answer=ISEBRANDE` antwortet das Spiel).
- Waldwesen: Level 5 bis 9, ab Minute 3 bis 5. Talentvorschau: im Talentfenster auf einen Elementstein zeigen.
- Abnahmefilme: `%LOCALAPPDATA%\FirstGame-Tests\godot\abnahme_*.mp4`.

## Halb fertig und Bugs
- **Lasttest FAIL (23.12.), auch mit dem Stand vor der letzten Änderung:** Die Grafikkarte war von anderen Programmen belegt. Auf freiem Rechner neu messen (`run.py perf`); Zahlen in [[Bugs & Ideen]] „Lasttest“.
- Gamepad nur mit nachgestellten Eingaben geprüft, nicht mit echtem Controller. Weitere Punkte: [[Bugs & Ideen]].

## Tests
Godot-Logik 1943 PASS, 0 FAIL (24.12.). `qa.py --suites docs,static,effects` PASS. `visual-qa` Drache: zwei FAIL behoben, danach nur selbst geprüft. Lasttest mit dem neuen Drachen NOT RUN (zuletzt FAIL, siehe oben); gepusht am 24.12. auf Wunsch des Nutzers trotz offenem Lasttest. GameMaker-Suiten NOT RUN (Vorlage unverändert).

## Push und fremde Änderungen
`objects/ObjectSpawner/Step_0.gml`, `QA/data`, `tests/reports`, `.cache`, untracked unter `FirstGame_ArtPack/` und `tests/tools/art/build_guardian_poses.py` sind fremd: nicht anfassen, nicht committen.

## Offen: Entscheidungen nur des Nutzers
- **Wüste:** welcher der sechs Orte A bis F; danach Vorschläge für Gegner, Boss und Grundriss. Ob Burg Nebelgrat (Level 4) bleibt und wo.
- **Geschichte:** anhören und abnehmen (Klopfen, Glocke, Sätze, Enden). Kleine Änderungen an Bossfiguren (erst als Bild) und die großen Teile (Köpfe des Chors, zweite Gestalt des Königs, zwei versteckte Bosse) warten auf die Orte.
- **Figurenstandard seit 23.12.:** Tafel der [[Bild-KI]] ([[Visuelles Leitbild & Animation]] 4.7). Die drei Skelette sind im Spiel, Abnahme offen. Kein Codex.
- Abnahme im Spiel: alle K81-Pakete, K82, K83, neue Symbole, Fusion als ein Zauber, Waldwesen. Die neuen Boss- und Wächterfiguren sind 3D-Render und widersprechen der 2D-Regel.
- **Samurai und Arkanistin mit Fuchs (Nutzer 23.12., vor den neuen Gegnern):** gewählt jeweils A (`FirstGame_ArtPack/helden_2026-12/`); Samurai und Arkanistin sind eingebaut (noch nicht committet), der Fuchs wird gemalt. Pavian folgt später.
