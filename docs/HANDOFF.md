---
tags: [handoff, status]
updated: 2026-12-21
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 21.12.2026** · Branch `entwicklung` · K81 läuft in einer Sitzung weiter („mach alles hier in diesem Chat … auch die nachfolgenden“, keine künstlerische Abnahme). Paket 1 und 2 gebaut; Paket 3 Teil 1–3 gebaut (Bausteine, Bossrahmen, Drache). Nicht gepusht.

## Modellwahl K81 (feste Regel des Nutzers, 21.12.2026)
- **Alles auf Opus 5.5:** Rest von Paket 2, ganzes Paket 3 samt Drache, Paket 4 außer dem Entwurf des Talentnetzes, Pakete 5 bis 7. Die frühere Absprache „Drache mit Fable“ ist ersetzt.
- **Einzige Ausnahme (Test): Entwurf des Talentnetzes in Paket 4**, Reihenfolge des Plans bleibt. Vorher anhalten und als eigene Zeile schreiben: „STOPP – Talentnetz: bitte auf Fable 5.2 wechseln (/model) und die Werte der Nutzungsanzeige (Fable und alle Modelle) notieren." Auf die Antwort warten, eigenes Modell prüfen, erst als Fable 5.2 beginnen.
- **Ablauf:** Fable leitet, liest nur das Nötigste (Kanon zum Talentnetz, [[Klassen]], Roadmap K81) und schreibt einen vollständigen Auftrag (Ziel, Kanon-Vorgaben, Dateien, Tests, Bilder; AGENTS.md gilt, kein Push, keine Balancing-Zahlen). Fable startet genau einen Subagenten mit Modell Opus (vom Nutzer erlaubt, immer nur einer); er baut, testet, nimmt auf. Nacharbeit als weiterer Auftrag an ihn; Fable prüft kurz und committet. Der Entwurf ist der Halt: Bilder zeigen, erst nach dem OK weiter.
- **Danach:** kurzer Bericht (was Fable selbst tat, Zahl der Aufträge an den Subagenten, Tests PASS/FAIL/NOT RUN, Offenes), dann als eigene Zeile: „Talentnetz-Entwurf fertig – bitte die Nutzungswerte notieren und zurück auf Opus 5.5 wechseln (/model)." Weiter erst als Opus.
- Läuft ein Opus-Teil auf Fable: sofort sagen und auf den Wechsel warten.

## K81 Alles nach Godot (Hauptweg seit 20.12.2026)
- **Plan und Stand:** [[Roadmap & Vertical Slice]] „K81 Alles nach Godot: Plan“ (sieben Pakete; Halte: nach den ersten sechs Fähigkeiten – vom Nutzer weitergegeben –, sonst nur noch mit dem Entwurf des Talentnetzes; Paket 3 ohne Musterboss und ohne Halt, alle Bosse der Reihe nach, Nutzer 21.12.). Aufbau, Bedienung, Werkzeuge: [[Godot-Fassung]].
- **Paket 1 (20.12., nicht abgenommen):** ganzer Versunkener Tempel, Samurai, Horde und Wellen der 30 Minuten, Erfahrung, Stufen, HUD und Fenster (K75), drei Leben, Lauf-Ende, Fundstücke.
- **Paket 2 (21.12., nicht abgenommen):** das Angebot hält die 15 neutralen Formen (zehn aktive, fünf passive), jede in allen acht Fassungen gebaut (`godot/scripts/sim/forms/form_*.gd`); Elementkugeln (Zwischenquelle: eine um 5, 10, 15, 20, 25 Minuten) geben über das Ziehmenü (Taste E oder Klick auf eine volle Kugel) einer Fähigkeit ihr Element; Eliten lassen Truhen fallen (freie Wahl). Wahlränge 3/6/9: die Karte zeigt danach zwei Änderungen. Neu würfeln dreimal je Lauf (Knopf, Taste R). Treffer verschiedener Elemente zünden Reaktionen (21 Paare); zwei aktive Fähigkeiten auf Rang 9 mit reagierenden Elementen werden als Fusion angeboten (`godot/scripts/sim/reactions.gd`). Zum Ausprobieren: `& "godot\Spiel starten.cmd" -- build=610:6` (PowerShell im Projektordner; jede Nummer des Katalogs), Reaktionen etwa mit `build=101:9,104:9,103:6`.
- **`visual-qa` für Paket 2 gelaufen (21.12.):** Flut der Dampffelder behoben (graue Schwaden, „Weniger bei Masse“ für Reaktionen); Hinweise in [[Bugs & Ideen]].
- **Paket 3 Teil 1–3 gebaut (21.12.):** gemeinsame Gefahren-Bausteine `godot/scripts/sim/hazards.gd` (ersetzt `Zones`), Bossrahmen nach K79 `godot/scripts/sim/bosses.gd`, Drache Aschenfluegel `bosses/boss_dragon.gd` mit Bild `godot/scripts/view/boss_view.gd`, Bossleiste (`hud.gd`), Namensleiste (`overlay.gd`). Ausprobieren: `& "godot\Spiel starten.cmd" -- boss=dragon stage=3` (`ability=beam|arc|stomp|meteor|slam|wind|void|vortex|volley`, `boss_hp=0.5`). Im Lauf noch kein Boss (Drache erst mit seinem Level; die Tempelbosse folgen). `visual-qa` gelaufen, Befunde nachgebessert. **Als Nächstes:** Hydra, dann Sumpfbehemoth, Zwillingshexen, Seidenkönigin, Glasheilige, Grabastronom, Aschebraut, Maskenprozession, Minibosse, Bossplatz; Tempelbosse in `Bosses.DEFS` eintragen. Teil 2a (Samurai neu) ist zurückgestellt (Nutzer 21.12., Wahl C): erst wenn eine Vorlage der Hiebe, des Aufladens und der Kombo-Posen in hoher Auflösung vorliegt; Laufen, Springen, Rolle, Stand liegen fein unter `FirstGame_ArtPack/characters/samurai_animation_drafts_2026-11/`.
- **Paket 3 (Nutzer 21.12.):** alle Bossfähigkeiten aus gemeinsamen Bausteinen (Kreis, Ring, Kegel, Linie, Kreuz, Fläche, Turm, Blick, Markierung, Rückstoß; eine Uhr je Boss für Warnung und Treffer); ein Boss legt nur Ablauf, Zahlen und Aussehen fest, ein neuer Baustein nur, wenn keiner passt, dann für alle ([[Technische Architektur]] 8).
- **Grafikregel (Nutzer 21.12.):** alle Figuren (Heldin, alle Klassen samt Fuchs, alle Gegner, alle Bosse) in Bildschirmauflösung im Pixel-Look wie die neuen Skelette, keine grobe Pixelgrafik; Bossfähigkeiten 3D ([[Visuelles Leitbild & Animation]] 4.6). Die Samurai wird als Teil 2a neu gezeichnet, sobald die Hiebe fein vorliegen (Roadmap). Präzisierung (Nutzer 21.12.): in Godot werden nur Samurai und die neue Arkanistin mit Fuchs neu gezeichnet, alte Sprites der anderen Klassen nicht übernommen, keine zweite Optik je Klasse; Held und Waldläufer offen (entfallen oder später neu).
- **Bild:** jede Fähigkeit aus gemeinsamen Bausteinen in Farbe, Partikeln und Klang ihres Elements ([[DECISIONS]] 21.12.); eigene gezeichnete Gestalten fehlen ([[Bugs & Ideen]]).
- **Zwischenlösungen** ([[DECISIONS]] 20./21.12.): keine Bosse (Sieg bei 30:00), kein Weltverlauf, keine Talente, Ausrüstung, Minikarte.
- **Samurai und Horde (Nutzer 21.12.):** alle neun Hiebe mit der normalen Figur ([[Klassen]] 2); Horde nur Laubpavian und Skelette, alle gemalt in Bildschirmauflösung.
- **Spielen:** WASD/Pfeile/Maus, Strg Rolle, Leertaste Sprung, Esc Pause, `F` eigene Effekte an/aus.
- **Tests (21.12.):** Godot-Logik 799 PASS, 0 FAIL, Import PASS. Ganzer Lauf von 30 Minuten (Stand Teil 14, Formen, Kugeln, Truhen) 9 PASS. GameMaker-Suiten NOT RUN (nur Godot geändert).
- **Aufnahmen** nur über `python tests/tools/godot/run.py shot | record | frames` (Fenster im Hintergrund ohne Fokus).

## GameMaker (Vorlage, unverändert spielbar)
- Nur auf ausdrücklichen Auftrag. K78 Teil 4 Symbole: Stilwahl A/B/C des Nutzers offen. Die Vorlage zeigt für Hieb 4–9 noch die zweite Samurai ([[Bugs & Ideen]]).

## Push und fremde Änderungen
- Nicht pushen, bis der Nutzer es sagt. Nicht mitcommitten: `objects/ObjectSpawner/Step_0.gml`, `QA/data/*.json`, `tests/reports/*.json`, `.cache/`, unversionierte Ordner unter `FirstGame_ArtPack/`, `tests/tools/art/build_guardian_poses.py`.

## Offen (Information)
- Nur der Nutzer: Abnahme von Paket 1 und 2 und des Drachen im Spiel, Schwierigkeit, Stilwahl der Symbole (K78), Balancing-Zahlen, Push, Pavian nur als Krieger statt in allen drei Rollen. Weiteres: [[Bugs & Ideen]] „K81 Godot …“.
