---
tags: [handoff, status]
updated: 2026-12-22
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 22.12.2026** · Branch `entwicklung` · K81 läuft in einer Sitzung weiter („mach alles hier in diesem Chat … auch die nachfolgenden“, keine künstlerische Abnahme). Paket 1, 2 und 3 gebaut (nur Teil 2a zurückgestellt); Paket 4 Teil 1 (Arkanistin mit Fuchs), Teil 2 (Ausrüstung), Teil 3 (Kontostufe) und Teil 4 (Talentnetz) gebaut. Nicht gepusht.

## Modellregel K81 (Nutzer 21.12.2026 abends, ersetzt den Fable-Test)
- **Alles auf Opus 5.5**, auch der Entwurf des Talentnetzes. Keine STOPP-Zeile, kein Modellwechsel, keine Nutzungswerte.
- **Kein Halt**, auch nicht beim Entwurf des Talentnetzes: bauen, aufnehmen, selbst prüfen (`visual-qa` wie üblich), dann ohne Warten weiter mit Paket 4 bis 7.
- **Fragen, die nur der Nutzer entscheiden kann,** stehen in [[Bugs & Ideen]] („K81 Godot …“) und unten unter „Offen“; er sieht sie sich an, wenn er zurück ist.

## K81 Alles nach Godot (Hauptweg seit 20.12.2026)
- **Plan und Stand:** [[Roadmap & Vertical Slice]] „K81 Alles nach Godot: Plan“ (sieben Pakete, keine Halte mehr). Aufbau, Bedienung, Werkzeuge: [[Godot-Fassung]]. Ausprobieren immer mit `& "godot\Spiel starten.cmd" -- …` (PowerShell im Projektordner).
- **Paket 1 (20.12.) und 2 (21.12.), nicht abgenommen:** ganzer Versunkener Tempel, Samurai, Horde und Wellen, Erfahrung, Stufen, HUD und Fenster (K75), drei Leben, Lauf-Ende, Fundstücke; 15 Formen in allen acht Fassungen, Elementkugeln mit Ziehmenü, Truhen, Wahlränge, Neu würfeln, 21 Reaktionen, Fusion.
- **Paket 3 (21.12., nicht abgenommen):** Gefahren-Bausteine, Bossrahmen, alle Hauptbosse, Minibosse (Minute 5/15/25), Bossplatz im Saal, Boss-Testmodus (`-- boss=dragon stage=3`, `-- time=1490`).
- **Paket 4 (nicht abgenommen):** Teil 1 Arkanistin mit Fuchs (`-- class=mage talents=1`); Teil 2 Ausrüstung (Charakterfenster jetzt `C`; `-- loot=20 test`, F9 legendärer Fund); Teil 3 Kontostufe (`-- account_xp=1480 end_at=2400 demo build=all`); **Teil 4 Talentnetz nach K80 (22.12.):** `sim/talents.gd`, `ui/talent_window.gd`, Daten `godot/data/talent_net.json` aus `tests/tools/godot/talent_net.py` (233 Knoten, Startpunkt je Klasse, sechs Schlüsselknoten mit Nachteil, Klassenbaum mit den Stufen der Hiebe und Zauber); Fenster `T` mit Zoom, Suche, Weg, Planen; alle Werte wirken; Ladungen der Arkanistin mit Arkaner Welle und Sternenstrahl. Ein echtes Spiel hält Talente in `user://talents_<klasse>.json`. Ausprobieren: `-- talents=1 test`, dann `T` ([[DECISIONS]] 22.12.).
- **Als Nächstes:** Paket 4 Teil 5 (Elementarkonto, Elementversionen der Stufen, Element der Waffe, Gabe, Abschlüsse mit Zustand), danach Pakete 5–7. Teil 2a (Samurai neu) zurückgestellt (Nutzer 21.12., Wahl C).
- **Bausteine (Nutzer 21.12.):** alle Bossfähigkeiten aus gemeinsamen Bausteinen, eine Uhr je Boss ([[Technische Architektur]] 8). **Grafikregel (Nutzer 21.12.):** alle Figuren in Bildschirmauflösung im Pixel-Look wie die neuen Skelette; Bossfähigkeiten 3D ([[Visuelles Leitbild & Animation]] 4.6).
- **Zwischenlösungen** ([[DECISIONS]] 20.–22.12.): kein Weltverlauf, kein Elementarkonto, keine Minikarte, keine Klassenwahl im Menü, keine Spielstände. **Spielen:** WASD/Pfeile/Maus, Strg Rolle, Leertaste Sprung, `T` Talente, `C` Ausrüstung, Esc Pause, `F` eigene Effekte an/aus.
- **Tests (22.12.):** Godot-Logik 1342 PASS, 0 FAIL, Import PASS; eine Testdatei allein: `run.py test only=talent`. GameMaker-Suiten NOT RUN (nur Godot, Godot-Werkzeuge und Doku geändert). **Aufnahmen** nur über `python tests/tools/godot/run.py shot | record | frames`; das Talentfenster mit `talent_at=`, `talent_hover=`, `talent_zoom=`, `talent_plan`, `talent_search=`.

## GameMaker (Vorlage, unverändert spielbar)
- Nur auf ausdrücklichen Auftrag. K78 Teil 4 Symbole: Stilwahl A/B/C des Nutzers offen. Die Vorlage zeigt für Hieb 4–9 noch die zweite Samurai ([[Bugs & Ideen]]).

## Push und fremde Änderungen
- Nicht pushen, bis der Nutzer es sagt. Nicht mitcommitten: `objects/ObjectSpawner/Step_0.gml`, `QA/data/*.json`, `tests/reports/*.json`, `.cache/`, unversionierte Ordner unter `FirstGame_ArtPack/`, `tests/tools/art/build_guardian_poses.py`.

## Offen: Entscheidungen nur des Nutzers
- Abnahme im Spiel: Paket 1 und 2, alle Bosse und Minibosse, Arkanistin, Ausrüstung, Kontostufe, Talentnetz.
- Talentnetz: Werte der 24 neuen besonderen und Schlüsselknoten (ungeprüft), Kritisch auf den ganzen Treffer statt nur den Elementteil, freie Startplätze für Held und Waldläufer, 0 Punkte bei neuem Konto (nur Hieb 1), Talente im Boss-Test nach Minute.
- Figuren von Behemoth und Hexen (Empfehlung Blender-Modell), Grabastronom und Maskenprozession aus Pixelbildern der Vorlage; Runenring-Schaden ohne Vervielfacher der Minute.
- Leben der Arkanistin 70 (normaler Lauf der Vorlage) oder 85 (`reset_round`); Held und Waldläufer (entfallen oder neu); Pavian nur als Krieger statt in allen drei Rollen.
- Schwierigkeit, Balancing-Zahlen, Stilwahl der Symbole (K78), Push. Einzelheiten: [[Bugs & Ideen]] „K81 Godot …“.
