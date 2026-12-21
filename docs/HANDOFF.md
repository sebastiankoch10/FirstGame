---
tags: [handoff, status]
updated: 2026-12-21
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 21.12.2026** · Branch `entwicklung` · K81 läuft in einer Sitzung weiter („mach alles hier in diesem Chat … auch die nachfolgenden“, keine künstlerische Abnahme). Paket 1, 2 und 3 gebaut (nur Teil 2a zurückgestellt); Paket 4 Teil 1 (Arkanistin mit Fuchs) gebaut. Nicht gepusht.

## Modellwahl K81 (feste Regel des Nutzers, 21.12.2026)
- **Alles auf Opus 5.5:** Paket 4 außer dem Entwurf des Talentnetzes, Pakete 5 bis 7.
- **Einzige Ausnahme (Test): Entwurf des Talentnetzes in Paket 4.** Vorher anhalten und als eigene Zeile schreiben: „STOPP – Talentnetz: bitte auf Fable 5.2 wechseln (/model) und die Werte der Nutzungsanzeige (Fable und alle Modelle) notieren." Auf die Antwort warten, eigenes Modell prüfen, erst als Fable 5.2 beginnen.
- **Ablauf:** Fable leitet, liest nur das Nötigste (Kanon zum Talentnetz, [[Klassen]], Roadmap K81) und schreibt einen vollständigen Auftrag (Ziel, Kanon-Vorgaben, Dateien, Tests, Bilder; AGENTS.md gilt, kein Push, keine Balancing-Zahlen). Fable startet genau einen Subagenten mit Modell Opus; er baut, testet, nimmt auf. Nacharbeit als weiterer Auftrag an ihn; Fable prüft kurz und committet. Der Entwurf ist der Halt: Bilder zeigen, erst nach dem OK weiter.
- **Danach:** kurzer Bericht (was Fable selbst tat, Zahl der Aufträge an den Subagenten, Tests PASS/FAIL/NOT RUN, Offenes), dann als eigene Zeile: „Talentnetz-Entwurf fertig – bitte die Nutzungswerte notieren und zurück auf Opus 5.5 wechseln (/model)." Weiter erst als Opus.
- Läuft ein Opus-Teil auf Fable: sofort sagen und auf den Wechsel warten.

## K81 Alles nach Godot (Hauptweg seit 20.12.2026)
- **Plan und Stand:** [[Roadmap & Vertical Slice]] „K81 Alles nach Godot: Plan“ (sieben Pakete; einziger Halt noch der Entwurf des Talentnetzes). Aufbau, Bedienung, Werkzeuge: [[Godot-Fassung]]. Ausprobieren immer mit `& "godot\Spiel starten.cmd" -- …` (PowerShell im Projektordner).
- **Paket 1 (20.12., nicht abgenommen):** ganzer Versunkener Tempel, Samurai, Horde und Wellen der 30 Minuten, Erfahrung, Stufen, HUD und Fenster (K75), drei Leben, Lauf-Ende, Fundstücke. **Paket 2 (21.12., nicht abgenommen):** 15 neutrale Formen in allen acht Fassungen, Elementkugeln mit Ziehmenü, Truhen, Wahlränge 3/6/9, Neu würfeln, 21 Reaktionen, Fusion (`-- build=610:6`).
- **Paket 3 (21.12., nicht abgenommen):** Gefahren-Bausteine `hazards.gd`, Bossrahmen `bosses.gd`, Bild `boss_view.gd`; Drache (`-- boss=dragon stage=3`), Hydra (Minute 30, `hydra_view.gd`), Sumpfbehemoth (Minute 10), Zwillingshexen, Seidenkönigin (Minute 20, Rahmen der Hofbosse `boss_court.gd`), Glasheilige, Grabastronom, Aschebraut, Maskenprozession (die Bosse ohne Platz im Tempel nur über `boss=`), Minibosse (`boss_mini.gd`, Minute 5/15/25), Bossplatz im Saal und Boss-Testmodus (Tasten F1–F7, F10–F12; `-- time=1490`). Fähigkeiten je Boss mit `ability=…` und `boss_hp=…` ([[Godot-Fassung]]). `visual-qa` je Teil gelaufen, nachgebessert.
- **Fragen an den Nutzer aus Paket 3:** Figuren von Behemoth und Hexen noch grob (Empfehlung Blender-Modell), Grabastronom und Maskenprozession aus Pixelbildern der Vorlage, Runenring-Schaden ohne Vervielfacher der Minute ([[Bugs & Ideen]] „K81 Godot, …“).
- **Paket 4 Teil 1 Arkanistin mit Fuchs (21.12., nicht abgenommen):** `godot/scripts/sim/arcane.gd` (neun Zauber der Vorlage, Folge, Taumeln nur beim Schluss einer Folge), `fox.gd` (Fuchs nur im Bild, spielt in jedem Zauber mit), `view/figure_pages.gd` (Figur auf mehreren Atlanten, BPTC), Klassen in `hero.gd`/`Sim.set_class`. Feine Bilder der Optik A aus dem Bestand, nicht neu gezeichnet ([[DECISIONS]] 21.12.). Bis zum Talentnetz Zauber 4–6 ab Stufe 5, 7–9 ab Stufe 10; Stahl ohne Element. Ausprobieren: `-- class=mage level=10`. **Frage an den Nutzer:** Leben 70 (normaler Lauf der Vorlage) oder 85 (`reset_round`, [[Klassen]]) ([[Bugs & Ideen]] „K81 Godot, Arkanistin“ 2). `visual-qa` gelaufen; Rest dort.
- **Als Nächstes:** Paket 4 Teil 2 Ausrüstung, Teil 3 Kontostufe, dann vor dem Entwurf des Talentnetzes die STOPP-Zeile. Teil 2a (Samurai neu) zurückgestellt (Nutzer 21.12., Wahl C), bis die Hiebe fein vorliegen.
- **Bausteine (Nutzer 21.12.):** alle Bossfähigkeiten aus gemeinsamen Bausteinen, eine Uhr je Boss; ein Boss legt nur Ablauf, Zahlen und Aussehen fest ([[Technische Architektur]] 8). **Grafikregel (Nutzer 21.12.):** alle Figuren in Bildschirmauflösung im Pixel-Look wie die neuen Skelette; Bossfähigkeiten 3D ([[Visuelles Leitbild & Animation]] 4.6).
- **Zwischenlösungen** ([[DECISIONS]] 20./21.12.): die Zwischenquelle der Elementkugeln greift im Lauf nicht mehr (alle sechs Zeitfenster haben einen Boss); kein Weltverlauf, keine Talente, Ausrüstung, Minikarte, keine Klassenwahl im Menü. **Spielen:** WASD/Pfeile/Maus, Strg Rolle, Leertaste Sprung, Esc Pause, `F` eigene Effekte an/aus.
- **Tests (21.12.):** Godot-Logik 1183 PASS, 0 FAIL, Import PASS; eine Testdatei allein: `run.py test only=mage`. GameMaker-Suiten NOT RUN (nur Godot und Godot-Werkzeuge geändert). **Aufnahmen** nur über `python tests/tools/godot/run.py shot | record | frames` (Fenster im Hintergrund ohne Fokus). Neue Figuren: `import_assets.py figures=arcanist,fox`, danach `run.py import`.

## GameMaker (Vorlage, unverändert spielbar)
- Nur auf ausdrücklichen Auftrag. K78 Teil 4 Symbole: Stilwahl A/B/C des Nutzers offen. Die Vorlage zeigt für Hieb 4–9 noch die zweite Samurai ([[Bugs & Ideen]]).

## Push und fremde Änderungen
- Nicht pushen, bis der Nutzer es sagt. Nicht mitcommitten: `objects/ObjectSpawner/Step_0.gml`, `QA/data/*.json`, `tests/reports/*.json`, `.cache/`, unversionierte Ordner unter `FirstGame_ArtPack/`, `tests/tools/art/build_guardian_poses.py`.

## Offen (Information)
- Nur der Nutzer: Abnahme von Paket 1 und 2, aller Bosse und Minibosse und der Arkanistin im Spiel, Figuren von Behemoth, Hexen, Grabastronom und Maskenprozession, Leben der Arkanistin, Schwierigkeit, Stilwahl der Symbole (K78), Balancing-Zahlen, Push, Pavian nur als Krieger statt in allen drei Rollen. Weiteres: [[Bugs & Ideen]] „K81 Godot …“.
