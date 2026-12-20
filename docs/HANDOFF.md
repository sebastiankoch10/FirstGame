---
tags: [handoff, status]
updated: 2026-12-20
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 20.12.2026 abends** · Branch `entwicklung` · K81 Godot: Paket 0 (Muster) gebaut und committet, nicht gepusht; der Vorschlag „Alles nach Godot“ wartet auf die Freigabe des Nutzers

## K81 Godot (Nutzer 20.12.: Wechsel endgültig, das ganze Spiel wird übertragen)
- **Entscheidung des Nutzers (abends, nach dem ersten Blick auf das Muster):** „auf jeden Fall wechseln, mir gefällt alles besser“; übertragen wird alles, mit den besprochenen Änderungen (weiche, leuchtende Effekte, neue Oberfläche, 3D-Welt), nicht als Kopie. → [[DECISIONS]]
- **Wartet auf den Nutzer:** (1) Wahl der Effektfassung A „Glutkern“, B „Druckwelle“ oder C „Feuerblüte“. (2) Freigabe des Vorschlags mit acht Fragen: [[Roadmap & Vertical Slice]] „K81 Alles nach Godot: Vorschlag“. Bis dahin wird über Paket 0 hinaus nichts gebaut.
- **Paket 0 steht:** Ordner `godot/` (Godot 4.8). Südtor des Versunkenen Tempels mit Wasserhof und Saal, klassische Samurai (Laufen, Rolle, Combo 1), 30 Skelettkrieger, Feuerball Rang 1, drei Fassungen der Effekte. Aufbau, Bedienung und Werkzeuge: [[Godot-Fassung]].
- **Spielen:** `godot/Ausschnitt starten.cmd`; `1` `2` `3` Fassung, `4` 30 oder 150 Gegner, `F` eigene Effekte an und aus, WASD oder Maus laufen, Strg Rolle.
- **Vergleichsbilder:** `FirstGame_ArtPack/vfx/godot_muster_2026-12-20/` (Einschlag im Wasser, auf Stein, Hieb; je Zeile eine Fassung). Filme: `%LOCALAPPDATA%\FirstGame-Tests\godot\muster_A.mp4`, `_B`, `_C` (nicht im Projekt).
- **Tests 20.12.:** Godot-Logik 34 PASS (`python tests/tools/godot/run.py test`), Import PASS, `docs` PASS. Messung der fünf Regeln und Lasttest mit 150 Gegnern NOT RUN. GameMaker unverändert, dort keine Suite gelaufen.
- **Offen:** [[Bugs & Ideen]] K81.

## Vorgemerkt, ruht
- K79 Bosse wie in FFXIV, K80 Talentnetz wie in Path of Exile 2: Ob sie gleich in neuer Form nach Godot kommen, ist Frage 2 des Vorschlags.
- K78 Teil 4 Symbole: Stilwahl A, B oder C des Nutzers offen (`FirstGame_ArtPack/ui/konzepte_k78_2026-12-20/symbole_stile.png`).

## GameMaker (Vorlage, unverändert spielbar)
- Stand K78 Teile 1, 2, 3, 5 (20.12.), nicht abgenommen; ältere Stände K75–K77 und frühere ebenso → [[Roadmap & Vertical Slice]], Offenes je in [[Bugs & Ideen]].
- Eigenständige Fassung (Stand 20.12. vor K78): `output/production-build/20261220-122646/game/FirstGame.exe`.
- GameMaker-IDE: Nach dem Öffnen bei geänderten Dateien „Neu laden“ wählen.

## Push
- `entwicklung` ist seit mehreren Aufträgen nicht gepusht (auch Codex' Commits). Der Nutzer hat auf die Frage nach dem Push noch nicht geantwortet: nicht pushen, bis er es sagt.

## Fremde, offene Änderungen im Arbeitsverzeichnis (nicht von diesem Auftrag, nicht mitcommittet)
- `objects/ObjectSpawner/Step_0.gml`, `QA/data/*.json`, `tests/reports/*.json`, mehrere unversionierte Ordner unter `FirstGame_ArtPack/` und `tests/tools/art/build_guardian_poses.py`.

## Offen (Information)
- Nur der Nutzer: Wahl der Effektfassung und Freigabe des Vorschlags (K81), Stilwahl der Symbole (K78), Abnahmen, Balancing-Zahlen, Push.
