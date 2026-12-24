---
tags: [handoff, status]
updated: 2026-12-24
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 24.12.2026** · Branch `entwicklung` · Dauerauftrag und die Restliste R1 bis R26 ([[Roadmap & Vertical Slice]]) sind abgearbeitet. Nichts davon ist persönlich abgenommen.

## Aufteilung der Chats (Nutzer 24.12.)
- **Figuren-Chat:** malt alle Figuren, auch die der Wüste. Jede neue Figur zuerst als ein Bild im Chat mit Frage zum Anklicken, erst danach alle Richtungen und Bewegungen.
- **Wüsten-Chat:** hat die beiden Wüstenlevel gebaut (Welt, Karte, Licht, keine Figuren) und am 24.12. aus dem Branch `wueste` nach `entwicklung` gebracht. Zusammengeführt wurde in der Arbeitskopie `%LOCALAPPDATA%\FirstGame-Work\wueste`, weil im Hauptordner offene Änderungen eines anderen Chats lagen: **dort vor dem nächsten Push erst committen, dann `git pull`** (gleiche Dateien: `art_paths.py`, `import_assets.py`, HANDOFF, LOG, DECISIONS, [[Bugs & Ideen]], [[Godot-Fassung]]).

## Zuletzt gearbeitet an
- **Die Wüste aus Glas (24.12., Level 5, Welt `glaswueste`):** Gewitternacht über schwarzem Glas, Glut darunter, Glaswellen, Stacheln, Blitzbäume, dunkle Ruinen, Blitze mit leisem Donner. Im Krater der Bosshalle schwimmt ein dunkler Körper mit Glutrand unter dem Glas: der Platz des Glutwals, der Boss selbst ist nicht gebaut ([[Godot-Fassung]] „Die Wüste aus Glas“). Abnahme offen.
- **Die goldene Stadt (24.12., Level 6, Welt `goldstadt`):** nach dem Urteil „Mehr Tiefe“ überarbeitet: rund 30 % der Karte offen, begehbare Bodenfenster, Mosaike, Wasserbecken, Palmen ([[Godot-Fassung]] „Die goldene Stadt“). Abnahme offen. In beiden Leveln stehen Platzhalter (Skelette, Schreinwächterin, Bosse des Bestands).
- **Laubpavian C und Schlange C (24.12.):** in allen Richtungen und Bewegungen gemalt und im Spiel ([[Bild-KI]] `helden.py`, `wesen.py`; Atlanten in `FirstGame_ArtPack/gegner_2026-12/`). Abnahme offen, bekannte Schwächen in [[Bugs & Ideen]].
- **Als Nächstes (Nutzer 24.12.):** die gewählten Wüstenfiguren. Glas: Glasskorpion, Blitzechse, Glutschürer, Boss Der Glutwal. Goldene Stadt: Schakalwache, Krokodilbrecher, Tempelskorpion, Goldener Stadtwächter, Bosse Die Sphinx, Der Falkenkönig, Der Schakalfürst. Texte in `tests/tools/bildki/wueste.py`, gewählte Bilder in `C:\BildKI\bilder\wueste`.
- **Danach offen aus der ersten Wahl:** Irrlicht klein und groß A, Elite-Wächter Wald A und Tempel A (Aufträge vorbereitet, nicht gemalt), neue Gegner Level 3 und 4, Chor A, drei Türen B, Scherenschmied C, Glockenträger C ([[Visuelles Leitbild & Animation]] 4.7).
- **Davor:** Samurai, Arkanistin und Fuchs neu (24.12., 1720 Bilder, Abnahme offen); Drache Aschenflügel (Aussehen am 24.12. bestätigt); Geschichte in Godot gebaut (23.12., [[Geschichte & Welt]], [[Geschichte im Spiel]]); Skelette im neuen Standard (23.12.). Die Orte der Level 7 bis 9 sind offen ([[Roadmap & Vertical Slice]] „Levelorte“).

## Ausprobieren
- `& "godot\Spiel starten.cmd"` (PowerShell im Projektordner). Wüste aus Glas: `-- world=glaswueste`, goldene Stadt: `-- world=goldstadt` (oder Level 5 und 6 in der Levelwahl).
- Laubpavian: `-- campaign=2 seed=3 time=240 level=12 nodeath`. Schlange (Wald ab Level 5, ab Minute 3 bis 5): `-- campaign=5 seed=3 time=330 level=30 nodeath`.
- Der Drache: `-- boss=dragon stage=3`. Das Ende der Geschichte: `-- campaign=9 seed=3 time=1500 level=60 nodeath protect story_end=60`. Filme: `%LOCALAPPDATA%\FirstGame-Tests\godot\abnahme_*.mp4`, `glas_*.mp4`, `gold_*.mp4`.

## Halb fertig und Bugs
- **Lasttest FAIL (23.12.):** Die Grafikkarte war von anderen Programmen belegt. Auf freiem Rechner neu messen (`run.py perf`); mit den beiden Wüstenleveln NOT RUN.
- Offene Punkte beider Wüstenlevel und „Horde an Zonenwänden“: [[Bugs & Ideen]]. Gamepad nur mit nachgestellten Eingaben geprüft.

## Tests
Nach dem Zusammenführen (24.12.): Godot-Logik 1967 PASS, 0 FAIL; `run.py import` PASS; `qa.py --suites docs` PASS. `visual-qa` je einmal für goldene Stadt, Wüste aus Glas, Pavian und Schlange; Reste in [[Bugs & Ideen]]. Lasttest NOT RUN (zuletzt FAIL). GameMaker-Suiten NOT RUN (Vorlage unverändert).

## Fremde Änderungen
`objects/ObjectSpawner/Step_0.gml`, `QA/data`, `tests/reports`, `.cache`, drei `.import`-Dateien (Schrift, zwei Klänge), untracked unter `FirstGame_ArtPack/` (außer `gegner_2026-12`) und `tests/tools/art/build_guardian_poses.py` sind fremd: nicht anfassen, nicht committen.

## Offen: Entscheidungen nur des Nutzers
- **Wüste:** beide Level ansehen und abnehmen (Filme im Chat vom 24.12.). **Wüstenfiguren:** je Figur das erste Bild bestätigen.
- **Geschichte:** anhören und abnehmen; Änderungen an Bossfiguren und die großen Teile warten auf die Orte.
- **Abnahme im Spiel:** alle K81-Pakete, K82, K83, neue Symbole, Fusion, Waldwesen, Skelette, Samurai, Arkanistin, Fuchs, Laubpavian, Schlange. Die Boss- und Wächterfiguren aus 3D-Rendern widersprechen der 2D-Regel.
- Verworfene Probeskripte `tests/tools/godot/figures2d/` und `figures3d/skeleton.py` (unversioniert): löschen?
