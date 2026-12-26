---
tags: [handoff, status]
updated: 2026-12-26
agent: Claude
---
# Übergabe
**Zuletzt dran: Claude, 26.12.2026** (Regeln, Übergabe und Gedächtnis aufgeräumt).
Höchstens 6000 Zeichen, geprüft von `vault_check.py`: je Chat ein kurzer Absatz, Einzelheiten in die Systemnotiz, Testläufe ins [[LOG]]. **Merge-Konflikt hier:** diese kurze Fassung behalten und nur den eigenen Absatz einsetzen. Die lange Fassung davor: `git show a066664cd:docs/HANDOFF.md`.

## Stand je Chat
- **Figuren:** malt alle Figuren (zuerst ein Bild mit Frage, dann Richtungen und Bewegungen). Fertig gemalt, aber noch nicht im Spiel, weil ihre Kämpfe fehlen: Glutwal, Sphinx, Falkenkönig, Schakalfürst. Als Nächstes der Glockenträger. Danach Irrlicht klein und groß, Elite-Wächter Tempel, neue Gegner Level 3 und 4, drei Türen, Scherenschmied. Auswahl und Höhen: [[Visuelles Leitbild & Animation]] 4.7, Werkzeuge: [[Bild-KI]].
- **Runen:** In `main` gibt es die Runen-Probe als eigenen Modus im Titel (Film abgenommen, 26.12.). Der Umbau des ganzen Spiels auf Runen (Plan per Klick freigegeben) entsteht in der Arbeitskopie `FirstGame-Work\runen` und ist noch nicht in `main`. Er ersetzt Pakete, Ladungshieb und Elementkugeln; daran nichts mehr bauen. Regeln: [[Progression & Builds]] „Runen in den Zaubern“.
- **Horde:** Blaue und gelbe Packs statt eigener Angriffe je Monster (26.12.), Film noch ohne Klick. Regeln: [[Kampf & Begegnungen]] 7, Umsetzung: [[Godot-Fassung]].
- **Bosse:** alle Hauptbosse und drei Minibosse nach Path of Exile 2 und Final Fantasy XIV umgebaut, alle Filme abgenommen (26.12.). Nur der Vernichtungsangriff tötet auf einmal. Der nächste Boss kommt auf Auftrag. Regeln: [[Boss-Design]] E6.
- **Zauber:** alle nach dem Vorbild Path of Exile neu gebaut und abgenommen (26.12.). Regeln: [[Fähigkeiten, VFX & Audio]].
- **Welten:** alle sechs Welten nach der Weltregel gebaut und abgenommen (25.12.). Offen ist nur der Lasttest. Stand je Schritt: [[Roadmap & Vertical Slice]] „Weltregel“.

## Für alle Chats
- Nach dem Holen von `main` in einem Ordner einmal `python tests/tools/godot/run.py import`, sonst startet das Spiel dort nicht (neue Klassen).
- Filme zum Vergleichen immer mit `seed=`: Jeder Lauf zieht sonst eigene Zauber.
- `QA/.venv` bleibt stehen, der Figuren-Chat malt mit diesem Python (Nutzer, 25.12.).
- GameMaker ist seit 25.12. entfernt; alte Regeln und Zahlen: `git show 281da458b:<pfad>`.

## Ausprobieren
- `& "godot\Spiel starten.cmd"` im Projektordner; Optionen dahinter nach `--`, alle in [[Godot-Fassung]] „Starten“.
- Welten: `world=glaswueste`, `world=goldstadt`. Bosse: `boss=dragon stage=3`, `boss=hydra stage=3`. Packs: `campaign=6 pack_show=1 nodeath noweapon`.
- Figuren: Schakalwache `world=goldstadt seed=3 time=150 level=14 nodeath`, Laubpavian `campaign=2 seed=3 time=240 level=12 nodeath`, Schlange `campaign=5 seed=3 time=330 level=30 nodeath`.
- Ende der Geschichte: `campaign=9 seed=3 time=1500 level=60 nodeath protect story_end=60`.

## Halb fertig und Bugs
- **Lasttest:** Wald und Hauptbosse PASS. Tempel mit der Arkanistin FAIL, die übrigen vier Welten nicht gemessen; nur auf Auftrag ([[Bugs & Ideen]] „K81 Godot, Lasttest“).
- Gamepad nur mit nachgestellten Eingaben geprüft. Alles Weitere: [[Bugs & Ideen]].

## Fremde Änderungen: nicht anfassen, nicht committen
`.cache`, `.claude/worktrees/`, `tests/tools/bildki/bossfiguren.py` (Figuren-Chat), unversionierte Ordner unter `FirstGame_ArtPack/` und `tests/tools/art/`.

## Offen: Entscheidungen nur des Nutzers
- **Noch ohne Klick:** Film der Packs, Runen im ganzen Spiel, neue Symbole, Waldwesen, Skelette, Arkanistin mit Fuchs, Laubpavian, Schlange, die Samurai außer Lauf und lebendiger Bewegung, die Pakete K81 bis K83, soweit sie nie als Film oder Bild kamen, und die Geschichte (anhören).
- Die übrigen Boss- und Wächterfiguren aus 3D-Rendern widersprechen der 2D-Regel: neu malen?
- Verworfene Probeskripte `tests/tools/godot/figures2d/` und `figures3d/skeleton.py` (unversioniert): löschen?
