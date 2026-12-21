---
tags: [handoff, status]
updated: 2026-12-22
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 22.12.2026** · Branch `entwicklung` · K81 läuft in einer Sitzung weiter („mach alles hier in diesem Chat … auch die nachfolgenden“, keine künstlerische Abnahme). Paket 1, 2 und 3 gebaut (nur Teil 2a zurückgestellt); Paket 4 Teil 1 (Arkanistin mit Fuchs), Teil 2 (Ausrüstung) und Teil 3 (Kontostufe) gebaut. Nicht gepusht.

## Modellregel K81 (Nutzer 21.12.2026 abends, ersetzt den Fable-Test)
- **Alles auf Opus 5.5**, auch der Entwurf des Talentnetzes. Keine STOPP-Zeile, kein Modellwechsel, keine Nutzungswerte.
- **Kein Halt**, auch nicht beim Entwurf des Talentnetzes: bauen, aufnehmen, selbst prüfen (`visual-qa` wie üblich), dann ohne Warten weiter mit Paket 4 bis 7.
- **Fragen, die nur der Nutzer entscheiden kann,** stehen in [[Bugs & Ideen]] („K81 Godot …“) und unten unter „Offen“; er sieht sie sich an, wenn er zurück ist.

## K81 Alles nach Godot (Hauptweg seit 20.12.2026)
- **Plan und Stand:** [[Roadmap & Vertical Slice]] „K81 Alles nach Godot: Plan“ (sieben Pakete, keine Halte mehr). Aufbau, Bedienung, Werkzeuge: [[Godot-Fassung]]. Ausprobieren immer mit `& "godot\Spiel starten.cmd" -- …` (PowerShell im Projektordner).
- **Paket 1 (20.12., nicht abgenommen):** ganzer Versunkener Tempel, Samurai, Horde und Wellen der 30 Minuten, Erfahrung, Stufen, HUD und Fenster (K75), drei Leben, Lauf-Ende, Fundstücke. **Paket 2 (21.12., nicht abgenommen):** 15 neutrale Formen in allen acht Fassungen, Elementkugeln mit Ziehmenü, Truhen, Wahlränge 3/6/9, Neu würfeln, 21 Reaktionen, Fusion (`-- build=610:6`).
- **Paket 3 (21.12., nicht abgenommen):** Gefahren-Bausteine `hazards.gd`, Bossrahmen `bosses.gd`, Bild `boss_view.gd`; Drache, Hydra (Minute 30), Sumpfbehemoth (Minute 10), Zwillingshexen, Seidenkönigin (Minute 20), Glasheilige, Grabastronom, Aschebraut, Maskenprozession (ohne Platz im Tempel nur über `boss=`), Minibosse (Minute 5/15/25), Bossplatz im Saal, Boss-Testmodus (F1–F7, F9–F12; `-- boss=dragon stage=3`, `-- time=1490`).
- **Paket 4 Teil 1 Arkanistin mit Fuchs (21.12., nicht abgenommen):** `arcane.gd`, `fox.gd`, `view/figure_pages.gd`; Bilder der Optik A aus dem Bestand. Bis zum Talentnetz Zauber 4–6 ab Stufe 5, 7–9 ab Stufe 10. Ausprobieren: `-- class=mage level=10`.
- **Paket 4 Teil 2 Ausrüstung (22.12., nicht abgenommen):** `sim/gear.gd` (nach `scripts/equipment` der Vorlage, Zahlen unverändert), `view/gear_view.gd` (Funde am Boden: Lichtsäule nach Seltenheit, schwebendes Bild, eigenes Licht), `ui/gear_window.gd` (Charakterfenster `T` oder Knopf in der Pause: Werte, sieben Plätze, Rucksack 99, Ziehen, Rechtsklick, Shift-Vergleich). Funde nur von Bossen (Endboss immer, Hauptbosse 1/4). Wirkung über `Sim.refresh_stats`, `Form.tune`, `Form.dmg`, `Reactions`, `Heavy`, `Arcane`. Ein echtes Spiel ohne Optionen hält sie je Klasse in `user://gear_<klasse>.json` bis Paket 6. Ausprobieren: `-- loot=20 test`, dann `T`, F9 legt einen legendären Fund ab ([[DECISIONS]] 22.12.).
- **Paket 4 Teil 3 Kontostufe (22.12., nicht abgenommen):** `sim/account.gd` nach `scripts/savegame` (Erfahrung der Partikel mal 1,6, Stufe n kostet 1500 + 400 je weitere, ein Talentpunkt je Stufe für alle Klassen), Meldung im Lauf, Balken und gewonnene Punkte auf der Abschlusskarte; ein echtes Spiel hält das Konto in `user://account.json` bis Paket 6; der Boss-Test ändert es nicht. Ausprobieren: `-- account_xp=1480 end_at=2400 demo build=all`.
- **Als Nächstes:** das Talentnetz nach K80 (Entwurf ohne Halt; Punkte aus `Account.points_total`), danach Pakete 5–7. Teil 2a (Samurai neu) zurückgestellt (Nutzer 21.12., Wahl C), bis die Hiebe fein vorliegen.
- **Bausteine (Nutzer 21.12.):** alle Bossfähigkeiten aus gemeinsamen Bausteinen, eine Uhr je Boss ([[Technische Architektur]] 8). **Grafikregel (Nutzer 21.12.):** alle Figuren in Bildschirmauflösung im Pixel-Look wie die neuen Skelette; Bossfähigkeiten 3D ([[Visuelles Leitbild & Animation]] 4.6).
- **Zwischenlösungen** ([[DECISIONS]] 20.–22.12.): kein Weltverlauf (damit keine Funde der Arenen), keine Talente, Minikarte, Klassenwahl im Menü, keine Spielstände. **Spielen:** WASD/Pfeile/Maus, Strg Rolle, Leertaste Sprung, `T` Ausrüstung, Esc Pause, `F` eigene Effekte an/aus.
- **Tests (22.12.):** Godot-Logik 1277 PASS, 0 FAIL, Import PASS; eine Testdatei allein: `run.py test only=account`. GameMaker-Suiten NOT RUN (nur Godot, Godot-Werkzeuge und Doku geändert). **Aufnahmen** nur über `python tests/tools/godot/run.py shot | record | frames` (Fenster im Hintergrund ohne Fokus); das Fenster mit `gear_at=`, `gear_hover=`, `gear_shift`.

## GameMaker (Vorlage, unverändert spielbar)
- Nur auf ausdrücklichen Auftrag. K78 Teil 4 Symbole: Stilwahl A/B/C des Nutzers offen. Die Vorlage zeigt für Hieb 4–9 noch die zweite Samurai ([[Bugs & Ideen]]).

## Push und fremde Änderungen
- Nicht pushen, bis der Nutzer es sagt. Nicht mitcommitten: `objects/ObjectSpawner/Step_0.gml`, `QA/data/*.json`, `tests/reports/*.json`, `.cache/`, unversionierte Ordner unter `FirstGame_ArtPack/`, `tests/tools/art/build_guardian_poses.py`.

## Offen: Entscheidungen nur des Nutzers
- Abnahme im Spiel: Paket 1 und 2, alle Bosse und Minibosse, Arkanistin, Ausrüstung, Kontostufe.
- Figuren von Behemoth und Hexen (Empfehlung Blender-Modell), Grabastronom und Maskenprozession aus Pixelbildern der Vorlage; Runenring-Schaden ohne Vervielfacher der Minute.
- Leben der Arkanistin 70 (normaler Lauf der Vorlage) oder 85 (`reset_round`); Held und Waldläufer (entfallen oder neu); Pavian nur als Krieger statt in allen drei Rollen.
- Schwierigkeit, Balancing-Zahlen, Stilwahl der Symbole (K78), Push. Einzelheiten: [[Bugs & Ideen]] „K81 Godot …“.
