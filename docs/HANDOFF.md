---
tags: [handoff, status]
updated: 2026-12-21
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 21.12.2026** · Branch `entwicklung` · K81 Paket 2 Teil 1 (sechs Musterfähigkeiten) gebaut und committet. Der Nutzer hat am 21.12. weiterarbeiten lassen („mach alles hier in diesem Chat“, keine künstlerische Abnahme): der Rest von Paket 2 und die folgenden Pakete entstehen in einer Sitzung. Nicht gepusht.

## K81 Alles nach Godot (Hauptweg seit 20.12.2026)
- **Plan und Stand je Paket:** [[Roadmap & Vertical Slice]] „K81 Alles nach Godot: Plan“. Sieben Pakete, je Paket eine eigene Sitzung, drei Halte. Aufbau, Bedienung, Werkzeuge: [[Godot-Fassung]].
- **Paket 1 steht (20.12., nicht abgenommen):** ganzer Versunkener Tempel, Samurai vollständig, Horde und Wellen der 30 Minuten, Erfahrung, Stufenaufstieg, HUD und Fenster (K75), drei Leben, Lauf-Ende, Fundstücke. Effekte in Fassung A „Glutkern“.
- **Paket 2 Teil 1 steht (21.12., nicht abgenommen): der erste Halt.** Sechs Fähigkeiten mit Rang 1 bis 9 und den Zahlen der Vorlage: aktiv Feuerball (Geschoss, Feuer), Kettenblitz (Kette, Blitz), Frostnova (Nova, Eis); passiv Glutmotte (Begleiter, Feuer), Elmsfeuer (Aura, Blitz), Splitterschild (Schild, Eis). Der Lauf beginnt ohne Fähigkeit, der Stufenaufstieg bietet die sechs an (drei aktive, drei passive Plätze).
  - Unterbau: eine Fähigkeit ist Ablauf (Form) × Element plus eigene Regel; Zahlen per Werkzeug aus GameMaker (`tests/tools/godot/build_abilities.py`). Eine weitere Fähigkeit einer vorhandenen Form ist nur ein Katalogeintrag.
  - **Zum Anschauen:** elf Kontaktbögen in `FirstGame_ArtPack/vfx/godot_faehigkeiten_2026-12-21/` (je Fähigkeit, dazu `alle_r6.png`), Film `%LOCALAPPDATA%\FirstGame-Tests\godot\p2_alle_sechs.mp4`; spielen mit `godot/Spiel starten.cmd`. Alle sechs sofort auf Rang 6: `& "godot\Spiel starten.cmd" -- build=all rank=6` (PowerShell im Projektordner).
  - **Nicht gebaut (Rest von Paket 2, erst nach dem OK):** alle 15 Formen mit allen Elementen, Wahlränge 3, 6, 9, Neu würfeln, Elementkugeln, Reaktionen, Fusion, Truhe.
- **Zwischenlösungen** ([[DECISIONS]] 20. und 21.12.): keine Bosse (die Horde strömt 30 Minuten, Sieg bei 30:00), kein Weltverlauf, keine Talente, Ausrüstung, Minikarte; ist alles auf Rang 9, steigt die Stufe ohne Fenster.
- **Spielen:** WASD, Pfeile oder gehaltene Maustaste laufen, Strg Rolle, Leertaste Sprung, Esc Pause, `F` eigene Effekte an und aus.
- **Tests (21.12.):** Godot-Logik 263 PASS, Import PASS, ganzer Lauf von 30 Minuten 7 PASS (`run_tests.gd -- long`, alle sechs erreichen Rang 9), `docs` PASS. `visual-qa` einmal: Elemente unterscheidbar; Frostnova Rang 6 zu flächig und Fackel der Glutmotte zu hell (beide danach gedämpft, nicht erneut geprüft); Bodenlicht schneidet an Mauern hart ab (offen). Messung der fünf Regeln und GameMaker-Suiten NOT RUN.
- **Aufnahmen:** `run.py shot | record | frames` und `record_abilities.py` laufen im Hintergrund ohne Fokus. Godot für Tests nie direkt mit sichtbarem Fenster starten.
- **Samurai (Nutzer 21.12.):** Alle neun Hiebe und das Aufladen zeigen ihre normale Figur; die anders gezeichneten Tafeln `combo4` bis `combo10` sind aus Godot entfernt. Regel für alle Klassen: nie eine zweite Figur für einen Angriff ([[Klassen]] 2). Die Vorlage GameMaker zeigt die Tafeln noch (nur auf Auftrag).
- **Horde (Nutzer 21.12.):** nur noch Laubpavian (Krieger) und Skelette (Späher, Wächter); Fee, Schlange, Irrlichter entfernt. Die Skelette sind seit 21.12. wie der Pavian gemalt in Bildschirmauflösung; die Heldin ist die einzige Pixelfigur ([[Bugs & Ideen]]). Verdeckte Heldin als blassblauer Schattenriss. Beides im Spiel nicht abgenommen.
- **Offen:** [[Bugs & Ideen]] „K81 Godot, offen nach Paket 2 Teil 1“ und „… nach Paket 1“.

## GameMaker (Vorlage, unverändert spielbar)
- Wird nur noch auf ausdrücklichen Auftrag geändert. Stand K78 Teile 1, 2, 3, 5 (20.12.), nicht abgenommen.
- K78 Teil 4 Symbole: Stilwahl A, B oder C des Nutzers offen (`FirstGame_ArtPack/ui/konzepte_k78_2026-12-20/symbole_stile.png`); bis dahin gelten in Godot die bisherigen Symbole.

## Push
- `entwicklung` ist seit mehreren Aufträgen nicht gepusht (auch Codex' Commits). Der Nutzer hat den Push ausgesetzt: nicht pushen, bis er es sagt.

## Fremde, offene Änderungen im Arbeitsverzeichnis (nicht mitcommittet)
- `objects/ObjectSpawner/Step_0.gml`, `QA/data/*.json`, `tests/reports/*.json`, `.cache/`, mehrere unversionierte Ordner unter `FirstGame_ArtPack/` (auch `vfx/faehigkeiten_2026-12/effekte/`) und `tests/tools/art/build_guardian_poses.py`.

## Offen (Information)
- Nur der Nutzer: **OK zu den sechs Fähigkeiten (Halt)**, Abnahme von Paket 1 samt Schattenriss und Horde im Spiel, ob die Schildhülle mit hellem Rand so bleiben darf, Schwierigkeit, Stilwahl der Symbole (K78), Balancing-Zahlen, Push, Löschen von GameMaker-Teilen.
