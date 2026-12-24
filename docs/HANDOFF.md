---
tags: [handoff, status]
updated: 2026-12-24
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 24.12.2026** · Dauerauftrag und die Restliste R1 bis R26 ([[Roadmap & Vertical Slice]]) sind abgearbeitet. Nichts davon ist persönlich abgenommen.

## Branch: `wueste` wartet auf das Zusammenführen (Nutzer: Zusammenführen erlaubt, sobald der zweite Chat committet hat)
Die goldene Stadt liegt auf dem Branch `wueste` (Arbeitskopie `%LOCALAPPDATA%\FirstGame-Work\wueste`, enthält `entwicklung` bis 5d5faa4a7, nach `origin` gepusht). Sie ist **noch nicht in `entwicklung`**: Im Hauptordner lagen am 24.12. offene Änderungen des zweiten Chats an `tests/tools/assets/art_paths.py` und `tests/tools/godot/import_assets.py`, die auch hier geändert sind. Sobald sie committet sind: im Hauptordner `git merge wueste`, `run.py import`, `run.py test`, dann pushen.

## Zuletzt gearbeitet an
- **Wüste (24.12., Nutzer: zwei Level, Ort D und Orte C+F in einem):** „Die Pyramide über der goldenen Stadt“ ist als Welt `goldstadt` in Godot gebaut und **Level 6** (Nutzer). Nach dem Urteil „Mehr Tiefe“ überarbeitet: rund 30 % der Karte offen, begehbare Bodenfenster aus Glas, Mosaike, Wasserbecken, Palmen, neue Stadt in der Tiefe ([[Godot-Fassung]] „Die goldene Stadt“). Gegner und Bosse sind Platzhalter. Gewählt (Nutzer): Schakalwache, Krokodilbrecher, Tempelskorpion, Goldener Stadtwächter; Die Sphinx, Der Falkenkönig, Der Schakalfürst.
- **Wüste aus Glas (24.12.):** als Welt `glaswueste` in Godot gebaut, **Level 5** (Nutzer): Gewitternacht über schwarzem Glas, Glut darunter, Glaswellen, Stacheln, Blitzbäume, dunkle Ruinen, Blitze mit leisem Donner; im Krater der Bosshalle schwimmt ein dunkler Körper mit Glutrand unter dem Glas (Platz des Glutwals, der Boss selbst ist nicht gebaut). Gegner und Bosse sind Platzhalter; gewählt (Nutzer): Glasskorpion, Blitzechse, Glutschürer, Der Glutwal ([[Godot-Fassung]] „Die Wüste aus Glas“). Abnahme offen.
- **Samurai, Arkanistin und Fuchs neu (24.12., Nutzer jeweils A):** alle 1720 Bilder im Figurenstandard gemalt und im Spiel ([[Bild-KI]] `helden.py`). Abnahme offen. Der zweite Chat malt den Laubpavian.
- **Levelorte neu (24.12., Nutzer):** Die Orte der Level 5 bis 9 aus der Geschichte sind verworfen; erst spektakuläre Orte, dann wird die Geschichte angepasst ([[Roadmap & Vertical Slice]] „Levelorte“).
- **Erste Wahl der Figurentafeln (24.12., Nutzer):** Ergebnis in [[Visuelles Leitbild & Animation]] 4.7; gemalt und eingebaut wird noch nichts davon.
- **Drache Aschenflügel (23.12.):** Aussehen vom Nutzer bestätigt (24.12.). Als Nächstes will der Nutzer einen neuen Boss anfangen (welcher, ist offen).
- **Geschichte (23.12.):** in Godot gebaut; Soll und Texte in [[Geschichte & Welt]], Ist in [[Geschichte im Spiel]].

## Ausprobieren
- Die goldene Stadt (bis zum Zusammenführen aus der Arbeitskopie): `& "$env:LOCALAPPDATA\FirstGame-Work\wueste\godot\Spiel starten.cmd" -- world=goldstadt`. Filme: `%LOCALAPPDATA%\FirstGame-Tests\godot\gold_gang2.mp4`, `gold_gang3.mp4`, `gold_kampf2.mp4`. Die Wüste aus Glas: dasselbe mit `world=glaswueste`; Filme `glas_gang.mp4`, `glas_kampf.mp4`, `glas_krater.mp4`.
- `& "godot\Spiel starten.cmd"` (PowerShell im Projektordner); der Drache: `-- boss=dragon stage=3`.
- Das Ende der Geschichte: `-- campaign=9 seed=3 time=1500 level=60 nodeath protect story_end=60`.
- Abnahmefilme: `%LOCALAPPDATA%\FirstGame-Tests\godot\abnahme_*.mp4`.

## Halb fertig und Bugs
- **Lasttest FAIL (23.12.):** Die Grafikkarte war von anderen Programmen belegt. Auf freiem Rechner neu messen (`run.py perf`); mit der goldenen Stadt NOT RUN.
- Goldene Stadt: offene Punkte in [[Bugs & Ideen]] „Goldene Stadt, offen“. Gamepad nur mit nachgestellten Eingaben geprüft.

## Tests
Godot-Logik 1967 PASS, 0 FAIL (24.12., Branch `wueste`). `run.py import` PASS. `qa.py --suites docs` PASS. `visual-qa` je einmal für goldene Stadt und Wüste aus Glas: schwere Mängel behoben, danach nur selbst geprüft; Rest in [[Bugs & Ideen]]. Lasttest und GameMaker-Suiten NOT RUN.

## Fremde Änderungen
`objects/ObjectSpawner/Step_0.gml`, `QA/data`, `tests/reports`, `.cache`, untracked unter `FirstGame_ArtPack/` und `tests/tools/art/build_guardian_poses.py` sind fremd: nicht anfassen, nicht committen.

## Offen: Entscheidungen nur des Nutzers
- **Wüste:** goldene Stadt (nach „Mehr Tiefe“) und Wüste aus Glas ansehen und abnehmen.
- **Geschichte:** anhören und abnehmen; die großen Teile warten auf die Orte.
- **Figuren:** Skelette, Samurai, Arkanistin und Fuchs im Spiel abnehmen. Die Boss- und Wächterfiguren aus 3D-Rendern widersprechen der 2D-Regel. Kein Codex.
- Abnahme im Spiel: alle K81-Pakete, K82, K83, neue Symbole, Fusion als ein Zauber, Waldwesen.
