---
tags: [handoff, status]
updated: 2026-12-21
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 21.12.2026** · Branch `entwicklung` · K81 läuft in einer Sitzung weiter („mach alles hier in diesem Chat … auch die nachfolgenden“, keine künstlerische Abnahme). Paket 1 und 2 gebaut; Paket 3 Teil 1–9 gebaut (Bausteine, Bossrahmen, Drache, Hydra, Sumpfbehemoth, Zwillingshexen, Seidenkönigin, Glasheilige, Grabastronom). Nicht gepusht.

## Modellwahl K81 (feste Regel des Nutzers, 21.12.2026)
- **Alles auf Opus 5.5:** ganzes Paket 3, Paket 4 außer dem Entwurf des Talentnetzes, Pakete 5 bis 7.
- **Einzige Ausnahme (Test): Entwurf des Talentnetzes in Paket 4.** Vorher anhalten und als eigene Zeile schreiben: „STOPP – Talentnetz: bitte auf Fable 5.2 wechseln (/model) und die Werte der Nutzungsanzeige (Fable und alle Modelle) notieren." Auf die Antwort warten, eigenes Modell prüfen, erst als Fable 5.2 beginnen.
- **Ablauf:** Fable leitet, liest nur das Nötigste (Kanon zum Talentnetz, [[Klassen]], Roadmap K81) und schreibt einen vollständigen Auftrag (Ziel, Kanon-Vorgaben, Dateien, Tests, Bilder; AGENTS.md gilt, kein Push, keine Balancing-Zahlen). Fable startet genau einen Subagenten mit Modell Opus; er baut, testet, nimmt auf. Nacharbeit als weiterer Auftrag an ihn; Fable prüft kurz und committet. Der Entwurf ist der Halt: Bilder zeigen, erst nach dem OK weiter.
- **Danach:** kurzer Bericht (was Fable selbst tat, Zahl der Aufträge an den Subagenten, Tests PASS/FAIL/NOT RUN, Offenes), dann als eigene Zeile: „Talentnetz-Entwurf fertig – bitte die Nutzungswerte notieren und zurück auf Opus 5.5 wechseln (/model)." Weiter erst als Opus.
- Läuft ein Opus-Teil auf Fable: sofort sagen und auf den Wechsel warten.

## K81 Alles nach Godot (Hauptweg seit 20.12.2026)
- **Plan und Stand:** [[Roadmap & Vertical Slice]] „K81 Alles nach Godot: Plan“ (sieben Pakete; einziger Halt noch der Entwurf des Talentnetzes; Paket 3 ohne Musterboss und ohne Halt, alle Bosse der Reihe nach). Aufbau, Bedienung, Werkzeuge: [[Godot-Fassung]].
- **Paket 1 (20.12., nicht abgenommen):** ganzer Versunkener Tempel, Samurai, Horde und Wellen der 30 Minuten, Erfahrung, Stufen, HUD und Fenster (K75), drei Leben, Lauf-Ende, Fundstücke.
- **Paket 2 (21.12., nicht abgenommen):** 15 neutrale Formen in allen acht Fassungen, Elementkugeln mit Ziehmenü, Truhen, Wahlränge 3/6/9, Neu würfeln, 21 Reaktionen, Fusion. Ausprobieren: `& "godot\Spiel starten.cmd" -- build=610:6` (PowerShell im Projektordner).
- **Paket 3 Teil 1–3 (21.12.):** gemeinsame Gefahren-Bausteine `godot/scripts/sim/hazards.gd`, Bossrahmen `bosses.gd`, Drache `bosses/boss_dragon.gd` mit Bild `boss_view.gd`, Bossleiste, Namensleiste. Ausprobieren: `-- boss=dragon stage=3` (`ability=beam|…`, `boss_hp=0.5`).
- **Paket 3 Teil 4 Hydra (21.12., nicht abgenommen):** `bosses/boss_hydra.gd`, Bild `view/hydra_view.gd` (Blender-Bilder der Vorlage halb verkleinert, Hälse als Röhren, Wasser-Shader), acht Angriffe, drei Phasen mit Sturmflut, „Ertrinkender Saal“. Sie ist im Lauf der Boss der Minute 30. Ausprobieren: `-- boss=hydra stage=3` (`ability=row|wave|geyser|cross|checker|bite|mist|flood`). `visual-qa` gelaufen, nachgebessert; Rest in [[Bugs & Ideen]] „K81 Godot, Hydra“.
- **Paket 3 Teil 5–6 Sumpfbehemoth und Zwillingshexen (21.12., nicht abgenommen):** `bosses/boss_behemoth.gd` (neun Angriffe, Brut `Horde.F_MINION`, geworfenes Geschoss; im Lauf Minute 10; `-- boss=behemoth stage=3`, `ability=spit|acid|roots|mushrooms|stomp|brood|breath|wave|bloom`) und `bosses/boss_twins.gd` (zwei Hexen, ein Leben, nur `-- boss=twins stage=3`, `ability=salvo|ring|rain|link|spirals|cross|frost|flood|nova`). **Frage an den Nutzer:** beide Figuren sind noch grob (keine feine Vorlage); Empfehlung Blender-Modell ([[Bugs & Ideen]] „K81 Godot, Sumpfbehemoth“ 2, „Zwillingshexen“).
- **Paket 3 Teil 7 Seidenkönigin (21.12., nicht abgenommen):** gemeinsamer Rahmen der fünf Hofbosse `bosses/boss_court.gd`, Königin `bosses/boss_silk.gd` (Kokons an vier Ankern, neun Angriffe, vier Phasen, Wut nach 150 s), gemalte Posen aus dem Bestand; neue Bausteine `orbit`/`slide`/`tear`/`cue`, gebogenes Geschoss, im Bild Stränge (`fx_strand`). Im Lauf der Boss der Minute 20. Ausprobieren: `-- boss=silk stage=3` (`ability=silk_cut|silk_fang|silk_jump|silk_pearl|silk_loom|silk_back|silk_swing|silk_veil|silk_crown`, `boss_hp=0.4`). `visual-qa` gelaufen, nachgebessert; Rest in [[Bugs & Ideen]] „K81 Godot, Seidenkönigin“.
- **Paket 3 Teil 8–9 Glasheilige und Grabastronom (21.12., nicht abgenommen):** `bosses/boss_glass.gd` (schwebend, Rosenfenster und Glasflügel, Lichtstrahlen, Spiegel, Scherben, `Shots.FAM_GLASS`; `-- boss=glass stage=3`, `ability=glass_prism|glass_wing|glass_rose|glass_split|glass_rain|glass_mirror|glass_halo|glass_gate|glass_dawn`) und `bosses/boss_grave.gd` (Steinmonde auf Bahnen, Polachse, Krater, Staubwelle, Finsternis, Sterne `Shots.FAM_STAR`; `-- boss=grave stage=3`, `ability=grave_moon|grave_sling|grave_star|grave_axis|grave_crater|grave_twin|grave_eclipse|grave_tail|grave_fall`), beide nur im Testmodus, `boss_hp=0.2` für Phase 4. **Frage an den Nutzer:** die Figur des Grabastronomen sind die Pixelbilder der Vorlage ([[Bugs & Ideen]] „K81 Godot, Grabastronom“ 2). `visual-qa` je gelaufen, nachgebessert.
- **Als Nächstes:** Aschebraut, Maskenprozession (auf `boss_court.gd`; gemalt liegt nur die Aschebraut vor), Minibosse (Waldwächter, Runenwächter, Dornenhüter), Bossplatz. Teil 2a (Samurai neu) zurückgestellt (Nutzer 21.12., Wahl C), bis die Hiebe fein vorliegen.
- **Bausteine (Nutzer 21.12.):** alle Bossfähigkeiten aus gemeinsamen Bausteinen, eine Uhr je Boss; ein Boss legt nur Ablauf, Zahlen und Aussehen fest ([[Technische Architektur]] 8).
- **Grafikregel (Nutzer 21.12.):** alle Figuren in Bildschirmauflösung im Pixel-Look wie die neuen Skelette; Bossfähigkeiten 3D ([[Visuelles Leitbild & Animation]] 4.6). Neu gezeichnet werden nur Samurai und Arkanistin mit Fuchs.
- **Zwischenlösungen** ([[DECISIONS]] 20./21.12.): Elementkugeln der Zwischenquelle in Minuten ohne gebauten Boss; kein Weltverlauf, keine Talente, Ausrüstung, Minikarte. **Spielen:** WASD/Pfeile/Maus, Strg Rolle, Leertaste Sprung, Esc Pause, `F` eigene Effekte an/aus.
- **Tests (21.12.):** Godot-Logik 1012 PASS, 0 FAIL, Import PASS; eine Testdatei allein: `run.py test only=grave`. GameMaker-Suiten NOT RUN (nur Godot und Godot-Werkzeuge geändert).
- **Aufnahmen** nur über `python tests/tools/godot/run.py shot | record | frames` (Fenster im Hintergrund ohne Fokus). Die Blender-Bilder der Hydra rechnet `import_assets.py hydra` neu, wenn sie fehlen (außerhalb des Projekts).

## GameMaker (Vorlage, unverändert spielbar)
- Nur auf ausdrücklichen Auftrag. K78 Teil 4 Symbole: Stilwahl A/B/C des Nutzers offen. Die Vorlage zeigt für Hieb 4–9 noch die zweite Samurai ([[Bugs & Ideen]]).

## Push und fremde Änderungen
- Nicht pushen, bis der Nutzer es sagt. Nicht mitcommitten: `objects/ObjectSpawner/Step_0.gml`, `QA/data/*.json`, `tests/reports/*.json`, `.cache/`, unversionierte Ordner unter `FirstGame_ArtPack/`, `tests/tools/art/build_guardian_poses.py`.

## Offen (Information)
- Nur der Nutzer: Abnahme von Paket 1 und 2, des Drachen, der Hydra, des Behemoths, der Hexen, der Seidenkönigin, der Glasheiligen und des Grabastronomen im Spiel, Figuren von Behemoth, Hexen und Grabastronom, Schwierigkeit, Stilwahl der Symbole (K78), Balancing-Zahlen, Push, Pavian nur als Krieger statt in allen drei Rollen. Weiteres: [[Bugs & Ideen]] „K81 Godot …“.
