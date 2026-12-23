---
tags: [handoff, status]
updated: 2026-12-23
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 23.12.2026** · Branch `entwicklung` · Dauerauftrag und die Restliste R1 bis R20 ([[Roadmap & Vertical Slice]]) sind abgearbeitet. Nichts davon ist persönlich abgenommen.

## Zuletzt gearbeitet an
- **Geschichte (23.12., Nutzer „mach einfach mal“):** in Godot gebaut: seltene Sätze im Lauf, Seite „Chronik“, neue Bossnamen (Die Amme, Der Chor, drei Türen, König ohne Namen, Ise und Brande), nach Level 9 die Frage mit zwei Enden. Soll und alle Texte: [[Geschichte & Welt]] (verrät alles), Ist: [[Geschichte im Spiel]].
- Visuelles (23.12.): neuer Figurenstandard (Nutzer), Aussehen der neuen Skelette gewählt; am Spiel nichts geändert.
- R13 bis R20: Boss-Restbefunde, Zahlenvergleich mit der Vorlage, Talentvorschau, Waldwesen ab Level 5, Gamepad.
- R16 (Miniboss-Figuren) gestrichen (Nutzer). R18 (beschworene Wesen als Figuren) nicht gebaut: nicht beauftragt.
- K84 beendet (Nutzer 23.12.): Arcade gelöscht, Diorama nur noch im ArtPack, Einstellung „Samurai-Stil“ raus.
- Neu 23.12.: die 16 Wesen und Begleiter sind 2D-Figuren (Ausnahme vom Maßstab, [[DECISIONS]]); Behemoth bleibt wie er ist (Nutzer).

## Ausprobieren
- `& "godot\Spiel starten.cmd"` (PowerShell im Projektordner).
- Das Ende der Geschichte ohne Durchspielen: `& "godot\Spiel starten.cmd" -- campaign=9 seed=3 time=1500 level=60 nodeath protect story_end=60` (dann selbst antworten; mit `story_answer=ISEBRANDE` antwortet das Spiel).
- Waldwesen: Level 5 bis 9, ab Minute 3 bis 5. Talentvorschau: im Talentfenster auf einen Elementstein zeigen.
- Abnahmefilme: `%LOCALAPPDATA%\FirstGame-Tests\godot\abnahme_*.mp4`.

## Halb fertig und Bugs
- Am laufenden Bild nicht geprüft: Rand und Augen der Behemoth-Brut, helle Kante der Kesselwand.
- Elementversionen der Hiebe sind an der Farbe kaum zu unterscheiden (Feuer fast weiß).
- Gamepad nur mit nachgestellten Eingaben geprüft, nicht mit echtem Controller.
- Weitere Punkte: [[Bugs & Ideen]].

## Tests
Godot-Logik 1932 PASS, 0 FAIL (23.12.). Zahlenvergleich 618 gleich, 1 gewollt anders. `qa.py --suites docs` PASS. GameMaker-Suiten NOT RUN (Vorlage unverändert).

## Push und fremde Änderungen
`objects/ObjectSpawner/Step_0.gml`, `QA/data`, `tests/reports`, `.cache`, untracked unter `FirstGame_ArtPack/` und `tests/tools/art/build_guardian_poses.py` sind fremd: nicht anfassen, nicht committen.

## Offen: Entscheidungen nur des Nutzers
- **Geschichte:** anhören und abnehmen (Klopfen, Glocke, Sätze, Enden). Kleine Änderungen an Bossfiguren (erst als Bild) und die großen Teile (Köpfe des Chors, zweite Gestalt des Königs, Welten 5 bis 9, zwei versteckte Bosse) sind nicht beauftragt.
- **Figurenstandard seit 23.12.:** Tafel der [[Bild-KI]] ([[Visuelles Leitbild & Animation]] 4.7). Neue Skelette gewählt (Krieger B, Späher B, Wache A, `FirstGame_ArtPack/skelette_2026-12/`); Krieger in allen Richtungen und Bewegungen nachgemalt, Urteil offen; dann Einbau, Späher und Wache. Kein Codex.
- Abnahme im Spiel: alle K81-Pakete, K82, K83, neue Symbole, Fusion als ein Zauber, Waldwesen. Die neuen Boss- und Wächterfiguren sind 3D-Render und widersprechen der 2D-Regel.
- Samurai und Pavian: nach dem neuen Standard neu malen (Nutzer 23.12.).
