---
tags: [handoff, status]
updated: 2026-12-21
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 21.12.2026** · Branch `entwicklung` · K81 Paket 1 (ein ganzer Lauf) gebaut und committet, nicht abgenommen; als Nächstes Paket 2 in einer neuen Sitzung („K81 Paket 2 bauen“). Nicht gepusht.

## K81 Alles nach Godot (Hauptweg seit 20.12.2026)
- **Plan und Stand je Paket:** [[Roadmap & Vertical Slice]] „K81 Alles nach Godot: Plan“. Sieben Pakete, je Paket eine eigene Sitzung, jedes endet spielbar mit Commit und Tests. Aufbau, Bedienung, Werkzeuge: [[Godot-Fassung]].
- **Paket 1 steht:** ganzer Versunkener Tempel, Samurai vollständig (neun Hiebe, Ladungen, Konter, Schwertkreise, Rolle, Sprung; Combo 2 ab Stufe 5, Finale ab Stufe 10), alle Gegnerarten und Wellen der 30 Minuten (Elite, schwere Hiebe, Geschossmuster, Gefahrenflächen), Erfahrung, Stufenaufstieg (nur Feuerball, Rang 1 bis 9), HUD und Fenster im Aussehen von K75, Schadenszahlen, drei Leben, Lauf-Ende, Fundstücke (Heiltrank, Bombe, Magnet). Effekte in Fassung A „Glutkern“, gebogene Luft nur bei großen Treffern.
- **Zwischenlösungen bis zu den späteren Paketen** ([[DECISIONS]] 20.12.): keine Bosse (die Horde strömt alle 30 Minuten, Sieg bei 30:00), kein Weltverlauf, keine Elementkugeln, Talente, Ausrüstung, Truhe, Minikarte.
- **Paket 2 (als Nächstes):** Fähigkeiten: zuerst sechs als Muster (Feuerball, Kettenblitz, Frostnova, Glutmotte, Elmsfeuer, Splitterschild), dann **Halt zum Anschauen**; danach alle 15 Formen mit allen Elementen, Elementkugeln, Reaktionen, Fusion, Wahlränge, Truhe.
- **Spielen:** `godot/Spiel starten.cmd`; WASD, Pfeile oder gehaltene Maustaste laufen, Strg Rolle, Leertaste Sprung, Esc Pause, `F` eigene Effekte an und aus.
- **Tests:** `python tests/tools/godot/run.py test` (Logik ohne Fenster), `import` nach neuen Dateien unter `godot/assets/`. Stand 21.12. (nach dem Umbau der Horde): Logik 184 PASS, Import PASS, ganzer Lauf von 30 Minuten (`run_tests.gd -- long`, rund 7 Minuten Rechenzeit) 7 PASS; `docs` FAIL mit einem Fehler in `tests/tools/godot/build_abilities.py` (offene Datei der Sitzung Paket 2). Messung der fünf Regeln und förmlicher Lasttest NOT RUN (Paket 7).
- **Aufnahmen stören nicht mehr (Nutzer 20.12.):** `run.py shot | record | frames` laufen in einem Fenster außerhalb des sichtbaren Bereichs ohne Fokus; `--front` zeigt es. Godot für Tests nie direkt mit sichtbarem Fenster starten.
- **Nachträge 20. und 21.12. (Nutzer: „Umriss bauen“, „Schattenriss nehmen“):** Wo Gegner oder Wände die Heldin verdecken, erscheint sie als blassblauer Schattenriss mit heller Linie (Fassung C, vom Nutzer gewählt; Vergleich der drei Fassungen: `FirstGame_ArtPack/vfx/godot_muster_2026-12-20/heldin_verdeckt.png`). Im Spiel noch nicht abgenommen.
- **Nachtrag 21.12. (Nutzer: „nur die Skelette und diese Paviane … alte hässliche Sprites, alle raus“):** Die Horde hat nur noch drei Rollen: Krieger = gemalter Laubpavian, Späher und Wächter = Skelette. Fee, Schlange und Irrlichter sind aus Logik, Bild und Bestand entfernt ([[DECISIONS]] 21.12., [[Kampf & Begegnungen]] „Normale Gegner der Godot-Fassung“). Nicht abgenommen; offen: ob der Pavian im Tempel wie in der Vorlage alle drei Rollen trägt (`WorldView.HORDE_FIGURE`).
- **Offen:** [[Bugs & Ideen]] „K81 Godot, offen nach Paket 1“. Am wichtigsten: Mit nur dem Feuerball ist der Lauf ab etwa Minute 5 deutlich härter als die Vorlage mit vollem Build.

## GameMaker (Vorlage, unverändert spielbar)
- Wird nur noch auf ausdrücklichen Auftrag geändert. Stand K78 Teile 1, 2, 3, 5 (20.12.), nicht abgenommen; offene GameMaker-Punkte entfallen, sobald ihr Gegenstück in Godot steht → [[Roadmap & Vertical Slice]], [[Bugs & Ideen]].
- K78 Teil 4 Symbole: Stilwahl A, B oder C des Nutzers offen (`FirstGame_ArtPack/ui/konzepte_k78_2026-12-20/symbole_stile.png`); bis dahin gelten in Godot die bisherigen Symbole.
- Eigenständige Fassung (Stand 20.12. vor K78): `output/production-build/20261220-122646/game/FirstGame.exe`.

## Push
- `entwicklung` ist seit mehreren Aufträgen nicht gepusht (auch Codex' Commits). Der Nutzer hat auf die Frage nach dem Push noch nicht geantwortet: nicht pushen, bis er es sagt.

## Fremde, offene Änderungen im Arbeitsverzeichnis (nicht von diesem Auftrag, nicht mitcommittet)
- `objects/ObjectSpawner/Step_0.gml`, `QA/data/*.json`, `tests/reports/*.json`, `.cache/`, mehrere unversionierte Ordner unter `FirstGame_ArtPack/` und `tests/tools/art/build_guardian_poses.py`.
- Am 21.12. arbeitete die Sitzung „K81 Paket 2“ gleichzeitig im selben Verzeichnis (neue Dateien unter `godot/` und `tests/tools/godot/`, Änderungen an `import_assets.py`, `build_fx_textures.py`, `godot/assets/sfx/slots.json`); sie gehören zu ihrem Commit.

## Offen (Information)
- Nur der Nutzer: Start von Paket 2, die drei Halte, Abnahme von Paket 1 (samt Schattenriss der verdeckten Heldin und der Horde aus Pavian und Skeletten) im Spiel, Schwierigkeit bis Paket 2, ob die Hintergrund-Regel für Aufnahmen in `AGENTS.md` soll, Stilwahl der Symbole (K78), Balancing-Zahlen, Push, Löschen von GameMaker-Teilen.
