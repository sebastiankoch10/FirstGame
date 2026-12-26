---
tags: [handoff, status]
updated: 2026-12-26
agent: Claude
---
# Übergabe
**Zuletzt dran: Claude, 26.12.2026** (Zwischenlevel).
Höchstens 6000 Zeichen, geprüft von `vault_check.py`: je Chat ein kurzer Absatz, Einzelheiten in die Systemnotiz, Testläufe ins [[LOG]]. **Merge-Konflikt hier:** diese kurze Fassung behalten und nur den eigenen Absatz einsetzen. Die lange Fassung davor: `git show a066664cd:docs/HANDOFF.md`.

## Stand je Chat
- **Figuren:** malt alle Figuren (zuerst ein Bild mit Frage, dann Richtungen und Bewegungen). Fertig gemalt, aber noch nicht im Spiel, weil ihre Kämpfe fehlen: Glutwal, Sphinx, Falkenkönig, Schakalfürst, Glockenträger, Scherenschmied (`scissor_smith`). Ebenfalls fertig gemalt: alle drei Türen (`door_first`, `door_second`, `door_third`), ihre Kämpfe sind im Spiel (`sentinel`, `warden`, `thornkeeper`), nur die Bilder noch nicht. Irrlicht klein und groß sind gemalt und im Spiel (später Wald). Als Nächstes Elite-Wächter Tempel, danach neue Gegner Level 3 und 4. Arbeitskopie `FirstGame-Work\figuren`. Auswahl und Höhen: [[Visuelles Leitbild & Animation]] 4.7, Werkzeuge: [[Bild-KI]].
- **Runen und Zauber im Lauf:** Das ganze Spiel läuft seit 26.12. mit Runen: Jeder Hieb wirft den nächsten Zauber, vierzehn Runen, bis fünf je Zauber, drei aktive Plätze und ein Schutzplatz. Jeder Stufenaufstieg zieht drei Karten aus allen 112 Zaubern (ohne Element gibt es keine mehr, die Gabe ist weg), daneben steht der Elementkreis. Runen lassen sich in der Pause mit der Maus umsetzen. Jeder Schutzzauber heilt, jeder auf eigene Art, auch gegen Bosse. Regeln: [[Progression & Builds]] „Runen in den Zaubern“, Zahlen und Messungen: [[Zauber & Runen]], Offenes: [[Bugs & Ideen]] „Runen, offen“. Film abgenommen (Klick, 26.12.). Sonnenfeuer heilt seitdem nur noch wie ein Heilzauber. Die Arkanistin ist noch schwächer als vorher.
- **Horde:** Blaue und gelbe Packs statt eigener Angriffe je Monster (26.12.), Film noch ohne Klick. Regeln: [[Kampf & Begegnungen]] 7, Umsetzung: [[Horde & Packs]].
- **Bosse:** alle Hauptbosse und drei Minibosse nach Path of Exile 2 und Final Fantasy XIV umgebaut, alle Filme abgenommen (26.12.). Nur der Vernichtungsangriff tötet auf einmal. Der nächste Boss kommt auf Auftrag. Regeln: [[Boss-Design]] E6.
- **Zauber:** alle nach dem Vorbild Path of Exile neu gebaut und abgenommen (26.12.). Regeln: [[Fähigkeiten, VFX & Audio]].
- **Welten:** alle sechs Welten nach der Weltregel gebaut und abgenommen (25.12.). Offen ist nur der Lasttest. Stand je Schritt: [[Roadmap & Vertical Slice]] „Weltregel“.
- **Ablauf eines Laufs:** In Minute 10, 20 und 30 zerspringt das Bild, sie steht in der verschlossenen Bosshalle ohne Horde, die Uhr steht. Nach dem Boss Magnet, Tränke und ein Portal zur nächsten Etage. Den Weg nach unten gibt es nicht mehr. Film abgenommen (Klick, 26.12.). Regeln: [[Kampf & Begegnungen]] 10, Technik: [[Karten & Etagen]] „Verlauf“, Messung, eine offene Frage: [[Bugs & Ideen]] „Bosshallen“.
- **Karte:** Tab legt den Umriss der Karte mit Nebel über das laufende Spiel, die Minikarte ist gleich gezeichnet; steht das Portal offen, führen Pfeile an den Toren zu ihm. Der Schadensmesser steht nur noch dort (Tab oder `M`). Beschreibung: [[Oberfläche]]. Karte, Zeichen und Schadensmesser abgenommen (Klick, 26.12.). Perfektes Ausweichen zeigt ein rotes Abbild der Heldin statt Schrift, die Meldung zu neuen Elementen ist weg (abgenommen, [[Heldin & Klassen]]).
- **Zwischenlevel:** Probe hinter Level 1 gebaut (`inter=1`). Weg und Lauf je Held. [[Boss-Design]] E7, [[Bugs & Ideen]].
- **Doku:** Die eine große Systemnotiz ist seit 26.12. in 13 neue und drei ergänzte Notizen aufgeteilt (Zuschnitt per Klick freigegeben). Welche wofür da ist: [[Godot-Fassung]]; nur die passende lesen. Über 30 KB meldet `vault_check.py` eine Notiz als HINWEIS.

## Für alle Chats
- **Merge-Konflikt in `Godot-Fassung.md`:** die kurze Übersicht behalten und die eigene Änderung in die neue Notiz des Systems einsetzen.
- Nach dem Holen von `main` in einem Ordner einmal `python tests/tools/godot/run.py import`, sonst startet das Spiel dort nicht (neue Klassen).
- Filme zum Vergleichen immer mit `seed=`: Jeder Lauf zieht sonst eigene Zauber.
- `QA/.venv` bleibt stehen, der Figuren-Chat malt mit diesem Python (Nutzer, 25.12.).

## Ausprobieren
- `& "godot\Spiel starten.cmd"` im Projektordner; Optionen dahinter nach `--`, alle in [[Starten & Testmodus]] „Starten“.
- Bosshalle: `time=595 level=20` (Sprung nach 5 s), dazu `beat_boss=3` (Boss fällt nach 3 s).
- Welten: `world=glaswueste`, `world=goldstadt`. Bosse: `boss=dragon stage=3`, `boss=hydra stage=3`. Packs: `campaign=6 pack_show=1 nodeath noweapon`.
- Figuren: Schakalwache `world=goldstadt seed=3 time=150 level=14 nodeath`, Laubpavian `campaign=2 seed=3 time=240 level=12 nodeath`, Schlange und Irrlichter `campaign=7 seed=3 time=500 level=30 nodeath`.
- Ende der Geschichte: `campaign=9 seed=3 time=1500 level=60 nodeath protect story_end=60`.

## Halb fertig und Bugs
- **Lasttest:** Wald und Hauptbosse PASS, seit den Runen im Wald mit vollem Endbuild FAIL (46 bis 68 Bilder je Sekunde). Tempel mit der Arkanistin FAIL, die übrigen vier Welten nicht gemessen; nur auf Auftrag ([[Bugs & Ideen]] „K81 Godot, Lasttest“).
- Gamepad nur mit nachgestellten Eingaben geprüft. Alles Weitere: [[Bugs & Ideen]].

## Fremde Änderungen: nicht anfassen, nicht committen
`.cache`, `.claude/worktrees/`, unversionierte Ordner unter `FirstGame_ArtPack/` und `tests/tools/art/`.

## Offen: Entscheidungen nur des Nutzers
- **Noch ohne Klick:** Film der Packs, neue Symbole, Waldwesen, Skelette, Arkanistin mit Fuchs, Laubpavian, Schlange, die Samurai außer Lauf und lebendiger Bewegung, die Pakete K81 bis K83, soweit sie nie als Film oder Bild kamen, und die Geschichte (anhören).
- Die übrigen Boss- und Wächterfiguren aus 3D-Rendern widersprechen der 2D-Regel: neu malen?
- Verworfene Probeskripte `tests/tools/godot/figures2d/` und `figures3d/skeleton.py` (unversioniert): löschen?
