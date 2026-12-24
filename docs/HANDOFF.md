---
tags: [handoff, status]
updated: 2026-12-24
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 24.12.2026** · Branch `main` (Nutzer 24.12.: kein Entwicklungsbranch mehr; `entwicklung` ist entfernt, nicht neu anlegen) · Dauerauftrag und die Restliste R1 bis R26 ([[Roadmap & Vertical Slice]]) sind abgearbeitet. Nichts davon ist persönlich abgenommen.

## Aufteilung der Chats (Nutzer 24.12.)
- **Figuren-Chat:** malt alle Figuren, auch die der Wüste. Jede neue Figur zuerst als ein Bild im Chat mit Frage zum Anklicken, erst danach alle Richtungen und Bewegungen.
- **Wüsten-Chat:** hat die beiden Wüstenlevel gebaut (Welt, Karte, Licht, keine Figuren) und am 24.12. in den Hauptbranch gebracht (der Arbeitsbranch `wueste` ist gelöscht). **Boss-Chat:** Drache und Chor sind neu ausgearbeitet; der nächste Boss kommt auf Auftrag.

## Zuletzt gearbeitet an
- **Regeln bereinigt, Weltregel, Musik (24.12., Nutzer angeklickt):** kein Codex (Claude gestaltet alles, `AGENTS.md` „Wer gestaltet“), kein Pixel-Art-Spiel mehr, Abnahme per Klick im Chat, Prüfer `visual-qa` und [[Qualitätsstandard]] auf Godot umgestellt, mit Kriterien für Welten (W1 bis W8). **Weltregel:** Die goldene Stadt ist Maßstab für alle Welten; Höhe fürs Auge, Dächer und Höhlen, eigene Kartenformen und Kamera mit Ausblick sind erlaubt, bei Welt- und Bossaufträgen zwei bis drei eigene Ideen ([[Visuelles Leitbild & Animation]] 4.3a; nichts davon gebaut, Schritte WR1 bis WR7 in der [[Roadmap & Vertical Slice]]). **Musik:** lokales Musikmodell in der Bild-KI, `tests/tools/musik/lied.py` ([[Audio]]); seit 24.12. spielt die Wüste aus Glas ihr eigenes Stück (dunkel und elektronisch, vom Nutzer aus drei Fassungen per Klick gewählt; Fassungen entstehen mit `--grundlage` und `schneiden`), die goldene Stadt noch das Stück des Walds.
- **Der Chor (Boss Level 3, 24.12.):** nach Bild Chor A ganz neu: Gewand, Hälse, sieben eigene Gesichter mit vier Mündern, Schlafende sichtbar, der Siebte bricht beim Vernichtungsangriff auf, Stimmen aus echten Aufnahmen ([[Boss-Design]] E4, [[Bild-KI]] `chor.py`, [[Audio]]). Regeln und Zahlen gleich, Halsansätze jetzt am Gewand. Aussehen und Stimmen am 24.12. vom Nutzer bestätigt („Passt so“).
- **Die Wüste aus Glas (24.12., Level 5, Welt `glaswueste`):** Gewitternacht über schwarzem Glas, Glut darunter, Glaswellen, Stacheln, Blitzbäume, dunkle Ruinen, Blitze mit leisem Donner. Im Krater der Bosshalle schwimmt ein dunkler Körper mit Glutrand unter dem Glas: der Platz des Glutwals, der Boss selbst ist nicht gebaut ([[Godot-Fassung]] „Die Wüste aus Glas“). Aussehen nach dem Film bestätigt (Nutzer 24.12., „Passt so“), Abnahme im Spiel offen. **Die goldene Stadt (24.12., Level 6, Welt `goldstadt`):** nach dem Urteil „Mehr Tiefe“ überarbeitet: rund 30 % der Karte offen, begehbare Bodenfenster, Mosaike, Wasserbecken, Palmen ([[Godot-Fassung]] „Die goldene Stadt“). Aussehen nach dem Film bestätigt (Nutzer 24.12., „Passt so“), Abnahme im Spiel offen. In beiden Leveln stehen Platzhalter (Skelette, Schreinwächterin, Bosse des Bestands); nur der Krieger der goldenen Stadt ist schon die Schakalwache.
- **Schakalwache (24.12., erste fertige Wüstenfigur), Laubpavian C und Schlange C (24.12.):** in allen Richtungen und Bewegungen gemalt und im Spiel ([[Bild-KI]] `helden.py`, `wesen.py`; Atlanten in `FirstGame_ArtPack/gegner_2026-12/`). Die Schakalwache ist der Krieger der goldenen Stadt (`jackal_guard`, 75 Bilder, Ausholen und Hieb); ihre Bewegungen sind nach zwei Filmen im Chat bestätigt („Passt so“). Abnahme im Spiel bei allen dreien offen, bekannte Schwächen in [[Bugs & Ideen]].
- **Als Nächstes (Nutzer 24.12.):** die übrigen gewählten Wüstenfiguren, zuerst der Krokodilbrecher; alle ersten Bilder sind bestätigt (Höhen in [[Visuelles Leitbild & Animation]] 4.7). Goldene Stadt: Krokodilbrecher, Tempelskorpion, Goldener Stadtwächter, Bosse Die Sphinx, Der Falkenkönig, Der Schakalfürst. Glas: Glasskorpion, Blitzechse, Glutschürer, Boss Der Glutwal. Texte in `tests/tools/bildki/wueste.py` und `wesen.py`, Bilder in `C:\BildKI\bilder\wueste`, Arbeitsordner je Figur daneben. Für Neues gilt „etwas mehr Studio Ghibli“ (Nutzer 24.12.; nichts Bestehendes überarbeiten).
- **Danach offen aus der ersten Wahl:** Irrlicht klein und groß A, Elite-Wächter Tempel A (Aufträge vorbereitet, nicht gemalt; Wald A entfällt, der Wurzelwächter bleibt, wie er ist, Nutzer 24.12.), neue Gegner Level 3 und 4, drei Türen B, Scherenschmied C, Glockenträger C ([[Visuelles Leitbild & Animation]] 4.7).
- **Davor:** Samurai, Arkanistin und Fuchs neu (24.12., 1720 Bilder, Abnahme offen); Drache Aschenflügel (Aussehen am 24.12. bestätigt); Geschichte in Godot gebaut (23.12., [[Geschichte & Welt]], [[Geschichte im Spiel]]); Skelette im neuen Standard (23.12.). Die Orte der Level 7 bis 9 sind offen ([[Roadmap & Vertical Slice]] „Levelorte“). **Begriffsliste (24.12.):** neue Notiz [[Begriffe]] mit den Wörtern des Projekts in einfachen Sätzen, nur beschreibend; sie ersetzt das Glossar in [[Leitbild]] 7 (dort ein Verweis), und `AGENTS.md` „Wörter des Nutzers“ verlangt ihre Wörter in Plänen, Fragen und Berichten.

## Ausprobieren
- `& "godot\Spiel starten.cmd"` (PowerShell im Projektordner). Wüste aus Glas: `-- world=glaswueste`, goldene Stadt: `-- world=goldstadt` (oder Level 5 und 6 in der Levelwahl). Schakalwache: `-- world=goldstadt seed=3 time=150 level=14 nodeath`. Laubpavian: `-- campaign=2 seed=3 time=240 level=12 nodeath`. Schlange (Wald ab Level 5, ab Minute 3 bis 5): `-- campaign=5 seed=3 time=330 level=30 nodeath`.
- Der Chor: `-- boss=hydra stage=3` (einzeln `ability=row|wave|geyser|cross|checker|bite|mist|flood`). Der Drache: `-- boss=dragon stage=3`. Das Ende der Geschichte: `-- campaign=9 seed=3 time=1500 level=60 nodeath protect story_end=60`. Filme: `%LOCALAPPDATA%\FirstGame-Tests\godot\abnahme_*.mp4`, `glas_*.mp4`, `gold_*.mp4`.

## Halb fertig und Bugs
- **Lasttest FAIL (23.12.):** Die Grafikkarte war von anderen Programmen belegt. Auf freiem Rechner neu messen (`run.py perf`); mit den beiden Wüstenleveln NOT RUN. Offene Punkte beider Wüstenlevel und „Horde an Zonenwänden“: [[Bugs & Ideen]]. Gamepad nur mit nachgestellten Eingaben geprüft.

## Tests
Mit dem Lied der Wüste aus Glas (24.12.): Godot-Logik 1976 PASS, 0 FAIL; `run.py import` PASS; `qa.py --suites docs` PASS; `visual-qa` Lizenzseite PASS; das Lied hat Claude nur gemessen, nicht gehört. Mit der Schakalwache: `static`, `effects` PASS. `visual-qa` Schakalwache: Boden, Kontrast, Freistellen, Waffe PASS; Kontaktbogen FAIL (Laufbeine anders als im Stand, Schrittweite schwankt), Film vom Prüfer NOT RUN, von Claude an Einzelbildern durchgesehen. Chor: 4 Prüfpunkte FAIL, danach behoben und selbst nachgeprüft; je einmal für goldene Stadt, Wüste aus Glas, Pavian und Schlange. Reste in [[Bugs & Ideen]]. Lasttest NOT RUN (zuletzt FAIL). GameMaker-Suiten NOT RUN (Vorlage unverändert).

## Fremde Änderungen
`objects/ObjectSpawner/Step_0.gml`, `QA/data`, `tests/reports`, `.cache`, drei `.import`-Dateien (Schrift, zwei Klänge), untracked unter `FirstGame_ArtPack/` (außer `gegner_2026-12`) und `tests/tools/art/build_guardian_poses.py` sind fremd: nicht anfassen, nicht committen.

## Offen: Entscheidungen nur des Nutzers
- **Wüste:** Aussehen beider Level per Klick abgenommen (Filme vom 24.12.). **Musik:** das Stück der Wüste aus Glas im Spiel anhören; Stück für die goldene Stadt. **Wüstenfiguren:** je Figur das erste Bild bestätigen.
- **Geschichte:** anhören und abnehmen; Änderungen an Bossfiguren und die großen Teile warten auf die Orte.
- **Abnahme im Spiel:** alle K81-Pakete, K82, K83, neue Symbole, Fusion, Waldwesen, Skelette, Samurai, Arkanistin, Fuchs, Laubpavian, Schlange, Schakalwache. Die übrigen Boss- und Wächterfiguren aus 3D-Rendern widersprechen der 2D-Regel.
- Verworfene Probeskripte `tests/tools/godot/figures2d/` und `figures3d/skeleton.py` (unversioniert): löschen?
