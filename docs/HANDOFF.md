---
tags: [handoff, status]
updated: 2026-12-20
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 20.12.2026 abends** · Branch `entwicklung` · K81: Plan „Alles nach Godot“ vom Nutzer freigegeben, Paket 0 gebaut; als Nächstes Paket 1 in einer neuen Sitzung („K81 Paket 1 bauen“). Nicht gepusht.

## K81 Alles nach Godot (Hauptweg seit 20.12.2026)
- **Plan und Stand je Paket:** [[Roadmap & Vertical Slice]] „K81 Alles nach Godot: Plan“. Sieben Pakete, je Paket eine eigene Sitzung, jedes endet spielbar mit Commit und Tests.
- **Entschieden (Nutzer 20.12. abends, „Plan freigeben“):** Effekte in Fassung A „Glutkern“, die gebogene Luft aus B nur bei großen Treffern, C entfällt; Bosse (K79) und Talentnetz (K80) entstehen gleich in der neuen Form; nur drei Halte (nach den ersten sechs Fähigkeiten, nach dem Drachen, mit dem Entwurf des Talentnetzes); Zahlen unverändert aus GameMaker; in Godot baut Claude alles, kein Codex; Spielstände beginnen neu. → [[DECISIONS]]
- **Paket 0 steht:** Ordner `godot/` (Godot 4.8): Südtor des Versunkenen Tempels, klassische Samurai (Laufen, Rolle, Combo 1), 30 Skelettkrieger, Feuerball Rang 1, drei Fassungen der Effekte. Aufbau, Bedienung, Werkzeuge: [[Godot-Fassung]].
- **Paket 1 (als Nächstes):** ein ganzer Lauf: ganzer Versunkener Tempel, Samurai vollständig (neun Hiebe, Ladungen, Sprung; Combo 2 ab Stufe 5, Finale ab Stufe 10, bis das Talentnetz steht), alle Gegnerarten und Wellen der 30 Minuten, Erfahrung, Stufenaufstieg, HUD, Schadenszahlen, Tod und Lauf-Ende. Dazu die Effekte auf Fassung A festlegen: B und C samt Tasten `1` `2` `3` entfernen, gebogene Luft nur bei großen Treffern.
- **Spielen:** `godot/Spiel starten.cmd`; `1` `2` `3` Fassung, `4` 30 oder 150 Gegner, `F` eigene Effekte an und aus, WASD oder Maus laufen, Strg Rolle.
- **Tests:** `python tests/tools/godot/run.py test` (Logik ohne Fenster), `import` nach neuen Dateien unter `godot/assets/`. Stand 20.12.: Logik 34 PASS, Import PASS, `docs` PASS. Messung der fünf Regeln und Lasttest mit 150 Gegnern NOT RUN (Paket 7).
- **Vergleichsbilder der drei Fassungen:** `FirstGame_ArtPack/vfx/godot_muster_2026-12-20/`.
- **Offen:** [[Bugs & Ideen]] K81 (unter anderem: Prüfer `qa` ist nur für GML beschrieben).

## GameMaker (Vorlage, unverändert spielbar)
- Wird nur noch auf ausdrücklichen Auftrag geändert. Stand K78 Teile 1, 2, 3, 5 (20.12.), nicht abgenommen; offene GameMaker-Punkte entfallen, sobald ihr Gegenstück in Godot steht → [[Roadmap & Vertical Slice]], [[Bugs & Ideen]].
- K78 Teil 4 Symbole: Stilwahl A, B oder C des Nutzers offen (`FirstGame_ArtPack/ui/konzepte_k78_2026-12-20/symbole_stile.png`); bis dahin gelten in Godot die bisherigen Symbole.
- Eigenständige Fassung (Stand 20.12. vor K78): `output/production-build/20261220-122646/game/FirstGame.exe`.

## Push
- `entwicklung` ist seit mehreren Aufträgen nicht gepusht (auch Codex' Commits). Der Nutzer hat auf die Frage nach dem Push noch nicht geantwortet: nicht pushen, bis er es sagt.

## Fremde, offene Änderungen im Arbeitsverzeichnis (nicht von diesem Auftrag, nicht mitcommittet)
- `objects/ObjectSpawner/Step_0.gml`, `QA/data/*.json`, `tests/reports/*.json`, mehrere unversionierte Ordner unter `FirstGame_ArtPack/` und `tests/tools/art/build_guardian_poses.py`.

## Offen (Information)
- Nur der Nutzer: Start von Paket 1, die drei Halte, Stilwahl der Symbole (K78), Abnahmen, Balancing-Zahlen, Push, Löschen von GameMaker-Teilen.
