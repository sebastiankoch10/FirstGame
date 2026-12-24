---
tags: [handoff, status]
updated: 2026-12-24
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 24.12.2026** · Branch `entwicklung` · Dauerauftrag und die Restliste R1 bis R26 ([[Roadmap & Vertical Slice]]) sind abgearbeitet. Nichts davon ist persönlich abgenommen.

## Aufteilung der Chats (Nutzer 24.12.)
- **Figuren-Chat (dieser Stand):** malt alle Figuren, auch die der Wüste. Jede neue Figur zuerst als ein Bild im Chat mit Frage zum Anklicken, erst danach alle Richtungen und Bewegungen.
- **Boss-Chat:** Drache und Chor sind neu ausgearbeitet; der nächste Boss kommt auf Auftrag. **Wüsten-Chat:** baut nur die beiden Wüstenlevel (Welt, Karte, Licht) im Ordner `%LOCALAPPDATA%\FirstGame-Work\wueste` (Branch `wueste`) und malt keine Figuren. Vom Figuren-Chat nicht anfassen: `map_gen.gd`, `stage_builder.gd`, `campaign.gd`, alles unter `world3d/goldstadt`.

## Zuletzt gearbeitet an
- **Der Chor (Boss Level 3, 24.12.):** nach Bild Chor A ganz neu: Gewand, Hälse, sieben eigene Gesichter mit vier Mündern, Schlafende sichtbar, der Siebte bricht beim Vernichtungsangriff auf, Stimmen aus echten Aufnahmen ([[Boss-Design]] E4, [[Bild-KI]] `chor.py`, [[Audio]]). Regeln und Zahlen gleich, Halsansätze jetzt am Gewand. Abnahme mit Augen und Ohren offen.
- **Laubpavian C und Schlange C (24.12.):** in allen Richtungen und Bewegungen gemalt und im Spiel ([[Bild-KI]] `helden.py`, neu `wesen.py`; Atlanten in `FirstGame_ArtPack/gegner_2026-12/`). Abnahme offen, bekannte Schwächen in [[Bugs & Ideen]].
- **Als Nächstes (Nutzer 24.12.):** die gewählten Wüstenfiguren. Glas: Glasskorpion, Blitzechse, Glutschürer, Boss Der Glutwal. Goldene Stadt: Schakalwache, Krokodilbrecher, Tempelskorpion, Goldener Stadtwächter, Bosse Die Sphinx, Der Falkenkönig, Der Schakalfürst. Texte in `tests/tools/bildki/wueste.py` (Branch `wueste`), gewählte Bilder in `C:\BildKI\bilder\wueste`.
- **Danach offen aus der ersten Wahl:** Irrlicht klein und groß A, Elite-Wächter Wald A und Tempel A (Aufträge vorbereitet, nicht gemalt), neue Gegner Level 3 und 4, drei Türen B, Scherenschmied C, Glockenträger C ([[Visuelles Leitbild & Animation]] 4.7).
- **Davor:** Samurai, Arkanistin und Fuchs neu (24.12., Nutzer jeweils A, 1720 Bilder, Abnahme offen); Drache Aschenflügel (23.12., Aussehen am 24.12. bestätigt); Geschichte in Godot gebaut (23.12., [[Geschichte & Welt]], [[Geschichte im Spiel]]); Skelette im neuen Standard (23.12.). Orte der Level 5 bis 9 verworfen, erst neue Orte, dann die Geschichte ([[Roadmap & Vertical Slice]] „Levelorte“).

## Ausprobieren
- `& "godot\Spiel starten.cmd"` (PowerShell im Projektordner).
- Laubpavian: `& "godot\Spiel starten.cmd" -- campaign=2 seed=3 time=240 level=12 nodeath`. Schlange (Wald ab Level 5, ab Minute 3 bis 5): `-- campaign=5 seed=3 time=330 level=30 nodeath`.
- Der Chor: `-- boss=hydra stage=3` (einzeln `ability=row|wave|geyser|cross|checker|bite|mist|flood`). Der Drache: `-- boss=dragon stage=3`. Das Ende der Geschichte: `-- campaign=9 seed=3 time=1500 level=60 nodeath protect story_end=60`. Abnahmefilme: `%LOCALAPPDATA%\FirstGame-Tests\godot\abnahme_*.mp4`.

## Halb fertig und Bugs
- **Lasttest FAIL (23.12.):** Die Grafikkarte war von anderen Programmen belegt. Auf freiem Rechner neu messen (`run.py perf`); Zahlen in [[Bugs & Ideen]] „Lasttest“.
- Gamepad nur mit nachgestellten Eingaben geprüft. Weitere Punkte: [[Bugs & Ideen]].

## Tests
Godot-Logik 1951 PASS, 0 FAIL (24.12.). `qa.py --suites docs,static,effects` PASS. `visual-qa` Chor: 4 Punkte FAIL, danach behoben und selbst nachgeprüft; Pavian und Schlange: Freistellung und Stand PASS, zwei Punkte offen eingetragen. Lasttest NOT RUN (zuletzt FAIL). GameMaker-Suiten NOT RUN (Vorlage unverändert).

## Fremde Änderungen
`objects/ObjectSpawner/Step_0.gml`, `QA/data`, `tests/reports`, `.cache`, drei `.import`-Dateien (Schrift, zwei Klänge), untracked unter `FirstGame_ArtPack/` (außer `gegner_2026-12`) und `tests/tools/art/build_guardian_poses.py` sind fremd: nicht anfassen, nicht committen.

## Offen: Entscheidungen nur des Nutzers
- **Wüstenfiguren:** je Figur das erste Bild bestätigen. Ob Burg Nebelgrat (Level 4) bleibt und wo.
- **Geschichte:** anhören und abnehmen; Änderungen an Bossfiguren und die großen Teile warten auf die Orte.
- **Abnahme im Spiel:** alle K81-Pakete, K82, K83, neue Symbole, Fusion, Waldwesen, Skelette, Samurai, Arkanistin, Fuchs, Laubpavian, Schlange, Der Chor. Die übrigen Boss- und Wächterfiguren aus 3D-Rendern widersprechen der 2D-Regel.
- Verworfene Probeskripte `tests/tools/godot/figures2d/` und `figures3d/skeleton.py` (unversioniert): löschen?
