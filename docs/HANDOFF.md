---
tags: [handoff, status]
updated: 2026-12-22
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 22.12.2026** · Branch `entwicklung` · K81 läuft in einer Sitzung weiter („mach alles hier in diesem Chat … auch die nachfolgenden“, keine künstlerische Abnahme). Paket 1, 2, 3 und 4 gebaut (nur Teil 2a zurückgestellt), Paket 5 Teil 1 bis 5 gebaut. Nicht gepusht.

## Modellregel K81 (Nutzer 21.12.2026 abends, ersetzt den Fable-Test)
- **Alles auf Opus 5.5**, auch der Entwurf des Talentnetzes. Keine STOPP-Zeile, kein Modellwechsel, keine Nutzungswerte.
- **Kein Halt**: bauen, aufnehmen, selbst prüfen (`visual-qa` wie üblich), dann ohne Warten weiter mit Paket 5 bis 7.
- **Fragen, die nur der Nutzer entscheiden kann,** stehen in [[Bugs & Ideen]] („K81 Godot …“) und unten unter „Offen“; er sieht sie sich an, wenn er zurück ist.

## K81 Alles nach Godot (Hauptweg seit 20.12.2026)
- **Plan und Stand:** [[Roadmap & Vertical Slice]] „K81 Alles nach Godot: Plan“ (sieben Pakete, keine Halte mehr). Aufbau, Bedienung, Werkzeuge: [[Godot-Fassung]]. Ausprobieren immer mit `& "godot\Spiel starten.cmd" -- …` (PowerShell im Projektordner).
- **Paket 1 (20.12.) und 2 (21.12.), nicht abgenommen:** ganzer Versunkener Tempel, Samurai, Horde und Wellen, Erfahrung, Stufen, HUD und Fenster (K75), drei Leben, Lauf-Ende, Fundstücke; 15 Formen in allen acht Fassungen, Elementkugeln mit Ziehmenü, Truhen, Wahlränge, Neu würfeln, 21 Reaktionen, Fusion.
- **Paket 3 (21.12., nicht abgenommen):** Gefahren-Bausteine, Bossrahmen, alle Hauptbosse, Minibosse (Minute 5/15/25), Bossplatz im Saal, Boss-Testmodus (`-- boss=dragon stage=3`, `-- time=1490`).
- **Paket 4 (21.–22.12., nicht abgenommen):** Arkanistin mit Fuchs (`-- class=mage talents=1`); Ausrüstung (`C`; `-- loot=20 test`, F9 legendärer Fund); Kontostufe (`-- account_xp=1480 end_at=2400 demo build=all`); Talentnetz nach K80 (`T`; `-- talents=1 test`); **Teil 5 (22.12.) Elementarkonto und Elemente der Waffe:** `sim/element_bank.gd`, `sim/weapon_elements.gd`; Partikel mit Element, große Partikel von Eliten und Bossen, Fassungen der Stufen für 500 Partikel als Edelsteine im Talentfenster, Glutkern/Frostkern/Sturmkern und Archetypen auf Hieben und Zaubern, Entladungen der Arkanistin mit Element (Feuerboden, Kugelblitz, Frostsphäre, Gewitterkrone, Drachenatem), Schwertkreise mit Element, Abschlüsse mit Zustand, Gabe (eine von acht Stufen, einmal je Lauf). Ausprobieren: `-- test talents=4 versions=0,1,2,6`, dann `T`. Ein echtes Spiel hält das Konto in `user://elements.json` ([[DECISIONS]] 22.12.).
- **Paket 5 (22.12., nicht abgenommen), Teil 1 Vier Welten und Kampagne:** `sim/campaign.gd` (neun Level der Vorlage mit Faktoren, Bossen, Hauptelementen; `Sim.new(level)`), Wald, Tempel und Burg Nebelgrat ganz übernommen (`import_assets.py world`), Boden aus Lagen (`ground.gdshader`), Wasser nach der Wasserkarte, Licht je Welt, Lichtung der Kronen (`fade_part.gdshader`, globale Shaderwerte), Horde je Welt, Bot-Runde je Welt. Ausprobieren: `-- campaign=1` (Wald), `campaign=2` (Tempel), `campaign=4` (Burg); ohne Option der Versunkene Tempel.
- **Paket 5 Teil 2 (22.12., nicht abgenommen) Weltverlauf:** `sim/course.gd` nach `dwp_*` der Vorlage: ab 25:00 ein offenes Tor (aus dem Seed, im echten Spiel mit Uhr), die anderen schließen außerhalb des Bildes (Flügel, Verschlüsse), Nebel in 55 s bis vor den Bossplatz und Zehren (`shaders/mist.gdshader`, weiche Schichten), gedeckelte Wellen, Band im HUD, Pfeil am Bildrand, Saaltexte je Welt im Takt der Vorlage, Level geschafft 10 s nach dem Endboss (Titel der Welt). Ausprobieren: `-- time=1500` (auch mit `campaign=1|2|4`); Bilder geschlossener Tore mit `goto=x,y,N`.
- **Paket 5 Teil 3 (22.12., nicht abgenommen) Fundorte und Laufziele:** `sim/places.gd` nach `run_progress` der Vorlage: zwölf Orte je Lauf (Truhen, Ruinen, Elite-Wachen, Altäre, Quelle, Schrein, Lager) als Fundort-Stücke der Welt, entdecken ab 380, erkunden 1,5 s im Stehen, Belohnungen, Elite-Wache (`Horde.make_guardian`) ruht mit drei Begleitern unter ihrem Zeichen und erwacht bei Schaden, zwei Laufziele mit 600 Erfahrung für das Konto, Marken mit Platte. Im Spiel an, `noplaces` schaltet aus; feste Orte mit `-- seed=1`. **Teil 4 Karte und Minikarte** (nicht abgenommen): Tab öffnet die Weltkarte (Land, Nebel, Orte, Ziel, Legende, Laufstatistik; Klick setzt einen von fünf Markern, Rechtsklick nimmt ihn weg), oben rechts die Minikarte, Pfeile am Bildrand zu Markern außer Sicht (`ui/map_window.gd`, `ui/map_land.gd`, `sim/map_markers.gd`).
- **Paket 5 Teil 5 (22.12., nicht abgenommen) erzeugte Karten und Etagen:** `sim/map_gen.gd`, `sim/map_events.gd` nach `w3_gen` und `map_events`: jeder Lauf auf einer eigenen Karte aus 3 × 3 Zonen mit Bossblock, Wegen und Bodenkarte (alle vier Welten), zwei Arenen (Wächter, Tür, Kugel mit Wahl aus drei Elementen), zwei Wellenkreise, Weg nach unten zur nächsten Etage (+20 %), Etagen-Zeile unter der Minikarte. `nogen` nimmt den Grundriss (alte Bild-Optionen `at=`, `goto=`), `tasks_done=10` öffnet den Abstieg zum Ansehen. **Als Nächstes:** Teil 6 Wetter, dann Paket 6 und 7. Teil 2a (Samurai neu) zurückgestellt (Nutzer 21.12., Wahl C).
- **Bausteine (Nutzer 21.12.):** alle Bossfähigkeiten aus gemeinsamen Bausteinen, eine Uhr je Boss ([[Technische Architektur]] 8). **Grafikregel (Nutzer 21.12.):** alle Figuren in Bildschirmauflösung im Pixel-Look wie die neuen Skelette; Bossfähigkeiten 3D ([[Visuelles Leitbild & Animation]] 4.6).
- **Zwischenlösungen** ([[DECISIONS]] 20.–22.12.): keine Liste der Laufziele in der Pause, keine Klassen- und Levelwahl im Menü (`class=`, `campaign=`), keine Spielstände. **Spielen:** WASD/Pfeile/Maus, Strg Rolle, Leertaste Sprung, `T` Talente, `C` Ausrüstung, Esc Pause, Tab Karte, `F` eigene Effekte an/aus.
- **Tests (22.12.):** Godot-Logik 1586 PASS, 0 FAIL, Import PASS, Doku-Prüfung PASS; eine Testdatei allein: `run.py test only=gen`. GameMaker-Suiten NOT RUN (nur Godot und Doku geändert). **Aufnahmen** nur über `python tests/tools/godot/run.py shot | record | frames`; Talentfenster mit `talent_at=`, `talent_gem=Zeile:Element`, Gabe mit `gift_at=`.

## GameMaker (Vorlage, unverändert spielbar)
- Nur auf ausdrücklichen Auftrag. K78 Teil 4 Symbole: Stilwahl A/B/C des Nutzers offen. Die Vorlage zeigt für Hieb 4–9 noch die zweite Samurai ([[Bugs & Ideen]]).

## Push und fremde Änderungen
- Nicht pushen, bis der Nutzer es sagt. Nicht mitcommitten: `objects/ObjectSpawner/Step_0.gml`, `QA/data/*.json`, `tests/reports/*.json`, `.cache/`, unversionierte Ordner unter `FirstGame_ArtPack/`, `tests/tools/art/build_guardian_poses.py`.

## Offen: Entscheidungen nur des Nutzers
- Abnahme im Spiel: Paket 1 bis 4 (alle Bosse und Minibosse, Arkanistin, Ausrüstung, Kontostufe, Talentnetz, Elementarkonto), Paket 5 Teil 1 (vier Welten), Teil 2 (Weltverlauf, Nebel als eigene weiche Lösung statt der Pixelbänke der Vorlage) Teil 3 (Fundorte und Laufziele), Teil 4 (Karte und Minikarte) und Teil 5 (erzeugte Karten und Etagen).
- Talentnetz: Werte der 24 neuen besonderen und Schlüsselknoten (ungeprüft), Kritisch auf den ganzen Treffer statt nur den Elementteil, freie Startplätze für Held und Waldläufer, 0 Punkte bei neuem Konto (nur Hieb 1), Talente im Boss-Test nach Minute.
- Elementarkonto: Archetypen auf der Waffe (Zahlen der Formen, auf schnellen Hieben eher schwach).
- Figuren von Behemoth und Hexen (Empfehlung Blender-Modell), Grabastronom, Maskenprozession und Elite-Wache aus Pixelbildern der Vorlage; Runenring-Schaden ohne Vervielfacher der Minute.
- Leben der Arkanistin 70 (normaler Lauf der Vorlage) oder 85 (`reset_round`); Held und Waldläufer (entfallen oder neu); Pavian nur als Krieger statt in allen drei Rollen; Horde des Versunkenen Tempels (bleibt gemischt oder wie die Vorlage).
- Schwierigkeit, Balancing-Zahlen, Stilwahl der Symbole (K78), Push. Einzelheiten: [[Bugs & Ideen]] „K81 Godot …“.
