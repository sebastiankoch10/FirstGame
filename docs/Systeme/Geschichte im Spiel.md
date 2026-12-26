---
tags: [system, geschichte, godot]
updated: 2026-12-25
---
# Geschichte im Spiel (Godot-Fassung)

## Zweck
Erzählt die Geschichte aus [[Geschichte & Welt]] (dort steht das Soll samt allen Sätzen): ganz selten ein Satz, eine Seite „Chronik“, Bossnamen mit Bedeutung und eine Frage ganz am Ende.

## Texte
- Einzige Quelle ist die Notiz [[Geschichte & Welt]]. `python tests/tools/godot/build_story.py` liest sie und schreibt `godot/data/story.json`; mit `check` vergleicht es nur. Geprüft werden dabei: höchstens 90 Zeichen, kein Ausrufezeichen, nie das Wort „Tod“, die neun Endboss-Sätze ergeben ISEBRANDE.
- Sätze und Bossnamen haben echte Umlaute in den Daten; die übrigen Texte stehen mit ae/oe/ue im Code, die Anzeige setzt ihre Umlaute (`Words.de`). Schrift der Sätze: Alegreya Italic (`Ui.book()`).

## Was wann kommt (`godot/scripts/sim/story.gd`, `Story`)
| Was | Regel |
|---|---|
| Satz des Endbosses | beim ersten Sieg im Level, 1 s nach dem Fall |
| Fundort (Ruine, Altar, Quelle, Lager) | höchstens ein Satz je Lauf; nach einem stummen Lauf sicher, sonst in jedem zweiten (`SPEAK`) |
| Flüstern | in jedem dritten Lauf ein Skelett, Minute 2 bis 24; die Laubpaviane sprechen nicht |
| Gegenstand | elf Namen tragen eine Zeile im Hinweis |
| Leben verloren | jedes dritte Mal, drei Zeilen, jede einmal je Spielstand |

Ein Satz steht 7 s über der Leiste, nie während eines Bosskampfs (abgeschnitten kommt er danach wieder). Eigene Zufallszahlen: Ein Lauf spielt sich mit und ohne Geschichte gleich. An ist sie nur im echten Spiel und bei Bildern mit einer Option `story…`, nicht im Bosstest und im Testraum. Der Spielstand hält alles in `Saves.STORY` (Gefundenes, Neues, Name), ein fortgesetzter Lauf behält sein Los (`RunSave`, Feld `story`).

## Chronik (`godot/scripts/ui/chronicle.gd`)
Reiter in der Pause und Eintrag im Titel. Links die Sätze der Endbosse mit großem Anfangsbuchstaben, rechts die übrigen nach Level. Kein Sprecher, kein Zähler, ein kleiner Punkt vor Neuem.

## Namen (`Story.boss_name`)
Die Amme (`silk`), Der Chor (`hydra`), Die erste, zweite, dritte Tür (`sentinel`, `warden`, `thornkeeper`), Aschenflügel. Der Sumpfbehemoth hat in Level 8 keinen Namen (leeres Schild, `Hud._nameless`), die Zwillingshexen heißen in Level 9 „Ise und Brande“; ist Level 8 geschafft, gilt beides in allen Leveln.

## Das Ende (`godot/scripts/sim/finale.gd`, `godot/scripts/ui/tale_end.gd`)
- Nach dem Endboss von Level 9, bei jedem Sieg, bis der Name genannt ist (`Story.ask`). Solange es läuft, führt `Sim.step` nichts anderes aus: kein Schaden, keine Eingabe, keine Musik, kein HUD.
- Ablauf: Nebel, die Horde stellt sich in Schlangen an, dreimal Klopfen, „Wie heißt du?“ mit neun Stellen. Tippen, oder Pfeiltasten, Maus und Gamepad mit einem Buchstabenfeld.
- Falsch oder leer: „Dann frage ich weiter.“, das Level endet wie immer. ISEBRANDE: ein Glockenschlag, die Horde legt sich hin, zwei Sätze, der Spielstand heißt „Isebrande“.
- Klänge `st_knock` und `st_bell` aus echten Aufnahmen (`Audio/Sources/build_godot_sfx.py`, [[Audio]]).

## Bilder und Tests
- Optionen nach `--`: `story`, `story_all`, `story_say=<id>:<Schritt>`, `story_whisper=<Sekunde>`, `story_end=<Schritt>`, `story_answer=TEXT` (`-` für Schweigen), `story_board=N`.
- `python tests/tools/godot/run.py test only=story`.

## Bekannte Grenzen
- „Das Tier steht auf“ ist nur zu hören (ein ferner Flügelschlag), nicht zu sehen.
- Klopfen, Glocke und Sätze sind vom Agenten nicht gehört bzw. nicht im Spiel erlebt, nur gemessen und auf Bildern geprüft; nicht abgenommen.
