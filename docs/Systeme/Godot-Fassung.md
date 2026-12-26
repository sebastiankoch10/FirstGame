---
tags: [system, godot, technik, uebersicht]
updated: 2026-12-26
---
# Godot-Fassung

Übersicht über das Spiel in Godot. Bis 26.12.2026 stand hier alles; seitdem hat jedes System seine eigene Notiz. **Nur die eine passende lesen.**

## Welche Notiz wofür
| Thema | Notiz |
|---|---|
| Starten, Optionen hinter `--`, Aufnahmen, Testmodus, Testraum | [[Starten & Testmodus]] |
| Samurai, Arkanistin, Fuchs, Hiebe, Element der Waffe, Heldin im Bild | [[Heldin & Klassen]] |
| Zauber, Runen, Reaktionen, Schutzzauber, Balancing der Zauber | [[Zauber & Runen]] |
| Erfahrung, Kontostufe, Talente, Elementarkonto, Ausrüstung | [[Fortschritt & Ausrüstung]] |
| Normale Gegner, Trupps, Eliten, blaue und gelbe Packs | [[Horde & Packs]] |
| Bosse: gemeinsamer Ablauf, Gefahrenflächen, Geschosse, Boss-Testmodus | [[Bosse]] |
| Jeder Boss für sich: Angriffe, Drehbuch, Offenes | [[Bosskatalog]] |
| Figuren und Angriffe der Bosse im Bild | [[Bosse im Bild]] |
| Kampagne, sechs Welten, Licht, Wetter, Höhe und Tiefe, Wandel | [[Welten]] |
| Erzeugte Karten, Etagen, Arenen, Fundorte, Laufziele, Verlauf mit Bosshallen und Portalen | [[Karten & Etagen]] |
| HUD, Fenster, Pause, Schadensmesser, Buffs, Karte, Gamepad | [[Oberfläche]] |
| Titelmenü, Spielstände, Lauf fortsetzen, Einstellungen | [[Titel & Spielstände]] |
| Effekte, Feuer, Leuchtspuren, Zauber im Bild, Kamera | [[Effekte]] |
| Musik und Klänge | [[Audio]] |
| Geschichte, Chronik, Enden | [[Geschichte im Spiel]] |
| Tests, Lasttest, Messungen, selbst spielender Bot | [[Tests & QA]] |
| Grafik übernehmen, Symbole, Zahlen der Fähigkeiten schreiben | [[Werkzeuge]] |
| Figuren malen | [[Bild-KI]] |
| Quellen der 3D-Welten | [[Welt 3D]] |

## Zweck und Herkunft
Seit 20.12.2026 (K81) entsteht das Spiel in Godot 4.8 im Ordner `godot/`. **Die Vorlage in GameMaker ist seit 25.12.2026 entfernt** (Nutzer, [[DECISIONS]]); wo eine Systemnotiz „Vorlage“ oder deren Funktionen und Skripte nennt, ist das die Herkunft, lesbar mit `git show 281da458b:<pfad>`. Soll und Plan: [[Roadmap & Vertical Slice]] „K81 Alles nach Godot: Plan“ (freigegeben, sieben Pakete), Technik: [[Technische Architektur]] 8, Effekte: [[Fähigkeiten, VFX & Audio]] 3 „Wucht ohne Fülle“.

## Kern
- **Spiellogik ohne Bild** (`godot/scripts/sim/`, reine Klassen, 60 Schritte je Sekunde, dieselben Welteinheiten und Zahlen wie in GameMaker, mit festem Startwert wiederholbar):
  - `sim.gd` (`Sim`): ein Lauf; `step(eingabe)`, Ereignisliste (`emit`, `take_events`), `state_hash` für den Vergleich zweier Läufe; Kurzstopp, Leben (drei, Fenster „Leben verloren“), Lauf-Ende bei 30:00. `prof` misst auf Wunsch die Teile eines Schritts. Seit Paket 5 nimmt `Sim.new` die Nummer des Levels: Welt (`stage.json`), `level_hp`, `level_dmg`, `level_xp`, die Hauptbosse (`Bosses.main_order`) und die Stufe der Ausrüstung (`Gear.level_index`). Seit Paket 5 Teil 4 die Summen des Laufs für die Karte (`weapon_dealt`, `weapon_hits` aus `Horde.damage`, `healed` an allen vier Stellen des Heilens) und die Marker (`markers`).
- **Maße** (`godot/scripts/core/units.gd`, `U`): Umrechnung Spielkoordinaten ↔ Godot (48 Einheiten je Meter, y nach Süden), Winkel wie in GameMaker, Kamera (28°, 52°, 1083 Einheiten), Bildausschnitt.

## Verlauf der Pakete
Jedes Paket steht in der Notiz seines Systems; hier nur, was alle betrifft.
- **Stand 20.12.: Paket 1 (ein ganzer Lauf).** Der ganze Versunkene Tempel (Wasserhof rundum, Saal mit vier Toren), die klassische Samurai vollständig (neun Hiebe, seit 25.12. in drei Reihen, die mit den Hauptbossen kommen, Konter, Schwertkreise, Rolle, Sprung mit Sturzhieb), alle Gegnerarten und Wellen der 30 Minuten (Krieger, Späher, Wächter, Elite; seit 21.12. ohne Fee, Schlange und Irrlicht, der Krieger ist der gemalte Laubpavian; Ringe, Mauern, Rudel, Schwärme, Elitegegner mit Schild und Sprung, schwere Hiebe, Geschossmuster, Gefahrenflächen), Erfahrung und Stufenaufstieg (Angebot bis Paket 2 nur der Feuerball, Rang 1 bis 9), HUD und Fenster im Aussehen von K75, Schadenszahlen, drei Leben, Lauf-Ende (Sieg bei 30:00 oder Niederlage mit dem dritten Tod), Fundstücke (Heiltrank, Bombe, Magnet). Effekte in Fassung A „Glutkern“. Nicht abgenommen.
- Paket 7 Teil 5, **Feinschliff** der Meldungen, die die Läufe ausgaben: Fähigkeiten ohne Form (Erneuerung, Kriegeratem, Notwehr; im Boss-Test Erneuerung) zeigen ihr Symbol wie in der Vorlage statt eines leeren Platzes (`Ui.ability_icon` mit der Nummer); das Titelmenü misst die Mausposition erst im Baum; nichts bleibt beim Beenden zurück (der Titel legt Welt und Kamera erst beim Aufbau an und gibt Ton und Menü frei, wenn ein Start mit Optionen gleich weitergeht; der Fuchs entsteht nur für die Arkanistin, die Oberfläche des Testraums nur mit `room=`); der Testlauf meldet eine Testdatei, die nicht lädt, und jeden Skriptfehler als FAIL.
- Paket 7 Teil 6, **Aufräumen**: vier Funktionen, die nichts mehr aufrief, sind entfernt (`Horde.has_trait`, `Talents.open_hits`, `WorldMap.line_free` mit `_seg_box`, `BossDragon.mouth_height`); überholte Punkte in [[Bugs & Ideen]] und hier sind gestrichen. Damit ist K81 bis auf Paket 2 Teil 2a (Samurai neu, zurückgestellt) gebaut; abgenommen ist nichts.
- **Noch nicht gebaut:** das Bild der fliegenden Seelen (Dunkelheit auf der Waffe; ihr Einschlag ist zu sehen). Einen Schalter für die Minikarte hat die Vorlage nicht (`minimap_visible` ist immer an). Ohne Bosse strömt die Horde alle 30 Minuten.
- Paket 1 ist technisch geprüft, nicht abgenommen; die Liste des Offenen steht in [[Bugs & Ideen]] „K81 Godot, offen nach Paket 1“.

## Abhängigkeiten
- Welten aus [[Welt 3D]], Karten [[Karten & Etagen]], Figuren aus [[Bild-KI]], Klänge aus [[Audio]], Sätze aus [[Geschichte im Spiel]]; Soll in den Designdokumenten ([[Leitbild]]).
