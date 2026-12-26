---
tags: [log]
updated: 2026-12-26
---
# Änderungslog (neueste Einträge oben, je 2–5 Zeilen). Ältere Einträge: [[LOG_2026]]

### 26.12.2026 · Claude · Runen im ganzen Spiel
Nutzer, Klick auf den Plan: „Ja, so bauen“. Vierzehn statt sechs Runen, ein Schutzzauber mit bis zu fünf Runen, Funde seltener; Pakete, Ladungshieb, Finale, Formfenster, Elementkugeln, zweite Sockel, Wahl auf Rang 3/6/9, zwei passive Plätze und der Modus „Runen-Probe“ entfernt. Was am Ladungshieb hing, gilt für jeden dritten Hieb. Der Schutzzauber heilt und schützt doppelt und nimmt einen Teil jedes Treffers, damit der Bot so lange lebt wie vorher (Samurai: 70 gegen 69 Tode bis Minute 20). Runen zeichneten anfangs keine eigenen Effekte (Filter in `fx_abilities.gd`), behoben. Viele Runen auf einmal kosten nur noch etwa halb so viel Rechenzeit.
Tests: **Gesamtlauf** (alle Reihen einzeln, vor dem letzten Umbau): 2282 PASS, 5 FAIL, behoben (vier Testerwartungen, eine Tempoprüfung unter Last). Zuletzt 20 betroffene Reihen samt `core` 1321 PASS, 0 FAIL; `vault_check.py` PASS; `qa` einmal, zwei Befunde behoben; `visual-qa` einmal, Befunde zu fehlenden Zeichen und Zähler behoben, Rest in [[Bugs & Ideen]]. Lasttest mit vollem Endbuild FAIL (46 bis 68 Bilder je Sekunde), ohne Runen 73 bis 88. Bot über 30 Minuten: Samurai 75 gegen 85 Tode vorher, Arkanistin 15,5 gegen 3,5 (offen). Film abgenommen (Klick „Passt“).
Dateien: neu `rune_work.gd`, `throws.gd`; `packs.gd` heißt jetzt `blows.gd`; entfernt `elements.gd`, `forms/fields.gd`, `pack_signs.gd` und drei Testreihen; geändert fast alle Dateien unter `godot/scripts/sim/` und `ui/`, `fx_abilities.gd`, `fx_kit.gd`, `main.gd`, `build_abilities.py`, `talent_net.py`, `balance.py`, Tests, Doku.

### 26.12.2026 · Claude · Glockenträger in allen Richtungen und Bewegungen
Vier Richtungen gemalt, dazu fünf Bilder ohne den Hammerarm; das Boss-Werkzeug kann jetzt Arme, die weit ausholen. Laufen, Atmen, Hammer über die Glocke und Schlag, Film per Klick bestätigt („Passt so“). Noch nicht im Spiel.
Tests: `vault_check.py` PASS; Godot-Logik NOT RUN (kein Spielcode); `visual-qa` NOT RUN (kommt mit dem Einbau).
Dateien: `tests/tools/bildki/bossfiguren.py`, `FirstGame_ArtPack/gegner_2026-12/bell_bearer.*`, Doku.

### 26.12.2026 · Claude · Regeln, Übergabe und Gedächtnis aufgeräumt
Nutzer: „Machen meine Agents, MD-Files, meine Arbeitsweise … Sinn?“, dann „Alles aufräumen“ und vier Klicks. Übergabe von 25 624 auf rund 4 000 Zeichen (ab 10 000 kam sie in neuen Chats nur gekürzt an), Obergrenze 6000 in der Doku-Prüfung; Testregel vom 17.12. wieder da; nur der Klick zählt als Abnahme; Regel für mehrere Chats; Gedächtnis von 38 auf 30 Einträge; 118 nur scheinbar geänderte `.import`-Dateien behoben.
Tests: `vault_check.py` PASS (die neue Prüfung schlägt bei zu langer Übergabe an); Godot-Logik NOT RUN (kein Spielcode).
Dateien: `AGENTS.md`, `CLAUDE.md`, `.gitattributes`, `vault_check.py`, `qa.md`, `qa.toml`, [[HANDOFF]], [[Qualitätsstandard]], [[Tests & QA]], überholte Vermerke „im Spiel offen“ in vier Notizen.

### 26.12.2026 · Claude · Schakalfürst in allen Richtungen und Bewegungen
Vier Richtungen gemalt, dazu drei Bilder ohne den vorderen Arm; das Boss-Werkzeug kann jetzt Klingen an Ketten. Laufen, Atmen, Ausholen und Hieb mit beiden Sicheln, Film per Klick bestätigt („Passt so“). Noch nicht im Spiel.
Tests: `vault_check.py` PASS; Godot-Logik NOT RUN (kein Spielcode); `visual-qa` NOT RUN (kommt mit dem Einbau).
Dateien: `tests/tools/bildki/bossfiguren.py`, `FirstGame_ArtPack/gegner_2026-12/jackal_lord.*`, Doku.

### 26.12.2026 · Claude · Falkenkönig in allen Richtungen und Bewegungen
Vier Richtungen gemalt, dazu die Flügel allein; das Boss-Werkzeug kann jetzt Arme. Laufen, Atmen, Aufreißen der Flügel und Krallenhieb, Film per Klick bestätigt („Passt so“). Noch nicht im Spiel.
Tests: `vault_check.py` PASS; Godot-Logik NOT RUN (kein Spielcode); `visual-qa` NOT RUN (kommt mit dem Einbau).
Dateien: `tests/tools/bildki/bossfiguren.py`, `FirstGame_ArtPack/gegner_2026-12/falcon_king.*`, Doku.

### 26.12.2026 · Claude · Nur der Vernichtungsangriff tötet auf einmal
Nutzer, Klick „Treffer deckeln“: Jeder andere Treffer eines Bosses oder Minibosses nimmt höchstens 90 % des Lebens, zusammen innerhalb von 0,3 s (Ergänzung Claude). Verlorene Leben des Bots ohne zu mit Deckel: Grabastronom 15,6 zu 14,3, Maskenprozession 22,6 zu 19,5, Drache 18,2 zu 18,1, Sumpfbehemoth 34,7 zu 34,0, Glasheilige 21,0 zu 20,8.
Tests: Godot-Logik alle 54 Reihen einzeln, 2525 PASS, 0 FAIL (6 neu, eine Prüfung des Drachen angepasst: Heldin mit mehr Leben); `vault_check.py` PASS; Bot-Messung je 18 gleiche Kämpfe; Lasttest, `qa`, `visual-qa` NOT RUN (kleiner Nachtrag, nichts Sichtbares).
Dateien: `hero.gd`, `bosses.gd`, `hazards.gd`, `shots.gd`, `boss_hydra.gd` (`godot/scripts/sim/`), `boss_tests.gd`, [[Boss-Design]] E6, Doku.

### 26.12.2026 · Claude · Sphinx in allen Richtungen und Bewegungen
Vier Richtungen gemalt, dazu Bilder ohne Flügel und Schwanz; neues Werkzeug für Bosse mit Gliedern. Laufen, Atmen, Aufbäumen und Prankenhieb, Film per Klick bestätigt („Passt so“). Noch nicht im Spiel.
Tests: `vault_check.py` PASS; Godot-Logik NOT RUN (kein Spielcode); `visual-qa` NOT RUN (kommt mit dem Einbau).
Dateien: `tests/tools/bildki/bossfiguren.py`, `FirstGame_ArtPack/gegner_2026-12/ruin_sphinx.*`, Doku.

### 26.12.2026 · Claude · Runen-Probe abgenommen, Plan für den Umbau
Nutzer zum Film, zwei Klicks: „Passt, ganz einbauen“ und „Runen seltener“ (nicht die Große Rune). Plan des Umbaus geschrieben, er wartet auf die Freigabe; am Spiel ist nichts geändert.
Tests: `vault_check.py` PASS; Godot-Logik NOT RUN (nur Doku). Dateien: [[Progression & Builds]], [[DECISIONS]], [[Bugs & Ideen]], [[HANDOFF]].

### 26.12.2026 · Claude · Runen-Probe: Runen in den Zaubern als eigener Modus
Nutzer nach dem Spielen: drei aktive und drei passive Zauber spielen sich nicht gut, der Build steht nach 20 Sekunden; Idee Runen wie in Path of Exile. Vier Klicks: jeder Hieb wirft den nächsten Zauber mit allen Runen, ein Schutzplatz, bis vier Zauberplätze über den Lauf, zuerst eine Probe. Gebaut: sechs Runen für alle angreifenden Zauber, Fenster, Leiste, Pause, Eintrag „Runen-Probe“ im Titel; das normale Spiel rechnet wie vorher. Regeln: [[Progression & Builds]] „Runen in den Zaubern“.
Tests: Godot-Logik mit den neuen Packs und Bossen zusammengeführt, alle 54 Reihen einzeln, 2519 PASS, 0 FAIL (45 neu in `only=rune`, eine neu in `only=testmode`), nach der letzten Bildänderung die vier betroffenen Reihen erneut ohne FAIL; `vault_check.py` PASS; `qa` einmal: ein Fehler behoben (nach einem Sieg in der Probe startete „Nächstes Level“ ein echtes, speicherndes Spiel), sonst PASS; `visual-qa` einmal: PASS für Fenster, Leiste, Fächer, Rundum und Helligkeit; FAIL für Rückflug, Salve und Fülle mit vielen Runen, danach nachgebessert (helle Spur zurück, kleinere Folgeeinschläge und Flammen) und nur noch selbst angesehen; Lasttest und Bot-Messung NOT RUN (nur auf Auftrag).
Dateien: neu `runes.gd`, `forms/form_rune.gd` (`godot/scripts/sim/`), `rune_signs.gd`, `rune_hud.gd`, `rune_window.gd` (`godot/scripts/ui/`), `godot/tests/rune_tests.gd`; geändert `abilities.gd`, `packs.gd`, `progress.gd`, `elements.gd`, `pickups.gd`, `bot.gd`, `sim.gd`, `forms/form.gd`, `forms/form_flaeche.gd`, `main.gd`, `hud.gd`, `screens.gd`, `pause_menu.gd`, `test_menu.gd`, `title_menu.gd`, `overlay.gd`, `fx.gd`, `fx_abilities.gd`, `fx_kit.gd`, `fx_spells.gd`, `fx_voice.gd`, `forms/form_geschoss.gd`, `world_view.gd`, `resume_tests.gd`, `testmode_tests.gd`, Doku.

### 26.12.2026 · Claude · Elf Bossfilme abgenommen, fünf Bosse wieder so schwer
Nutzer zu den Filmen: „Alle passen“, zur Schwierigkeit „Wieder so schwer“. Schaden von Grabastronom, Maskenprozession, Drache, Sumpfbehemoth und Glasheiliger angehoben, bis der Bot je Kampf wieder etwa so viele Leben verliert (92 bis 95 % des alten Werts, 36 Kämpfe zur Kontrolle, die nicht zum Einstellen dienten). Folge gemeldet: Einzelne Angriffe nehmen jetzt ein ganzes Leben ([[Bugs & Ideen]]).
Tests: Godot-Logik mit den neuen Packs der Horde zusammengeführt, alle 53 Reihen einzeln, 2473 PASS, 0 FAIL; `run.py import` und `vault_check.py` PASS. Zwei Prüfungen (Pilz, Feuerring) geben der Heldin mehr Leben, weil der Treffer die ungerüstete sonst tötet; neue Prüfung für die Faktoren. Aufnahmen und Lasttest NOT RUN (nur Zahlen geändert).
Dateien: `boss_def.gd` (`force`), `bosses.gd`, `boss_grave.gd`, `boss_masks.gd`, `boss_dragon.gd`, `boss_behemoth.gd`, `boss_glass.gd`, `boss_tests.gd`, `behemoth_tests.gd`, `dragon_tests.gd`, Doku.

### 26.12.2026 · Claude · Blaue und gelbe Packs statt eigener Angriffe
Nutzer: „wie in Diablo, in Path of Exile, Blue und Yellow Packs“, „der Sprunghieb ist schrecklich“. Die 13 Angriffe je Monster entfernt, Abnahme und „So lassen“ zurückgenommen. Neu: ganze Gruppen mit einer Fähigkeit aus einem gemeinsamen Vorrat von zehn, gelbe mit starkem Anführer. Bot-Messung: gleich schwer.
Tests: Godot-Logik, alle 53 Reihen einzeln, 2472 PASS, 0 FAIL, nach der Nachbesserung der Bilder die elf betroffenen Reihen erneut ohne FAIL (die Zeitprüfung der Logik fiel auf dem überlasteten Rechner durch, allein wiederholt PASS); `vault_check.py` PASS; `qa` einmal, Befunde behoben (Packs verloren nach einem verlorenen Leben ihre Fähigkeit, ein Pack konnte die Obergrenze der Horde überschreiten, gemischte Arten in Wellen); `visual-qa` einmal, FAIL bei Eis (aufgemalte Kreise), Ankündigung von Blitz und Explosion, Anführer im Haufen und Namen; nachgebessert und von Claude an neuen Aufnahmen nachgeprüft, offen in [[Bugs & Ideen]]; Bot-Messung gleich schwer; Lasttest NOT RUN.
Dateien: neu `foe_packs.gd`, `pack_craft.gd`, `pack_glow.gdshader`, `foe_pack_tests.gd`; geändert `foe_attacks.gd`, `horde.gd`, `population.gd`, `hazards.gd`, `shots.gd`, `map_events.gd`, `test_room.gd`, `foe_craft.gd`, `overlay.gd`, `world_view.gd`, `figure_batch.gd`, `main.gd`, Tests, Doku; entfernt `foe_sand.gdshader`.

### 26.12.2026 · Claude · Glutwal in allen Richtungen und Bewegungen
Fünf Richtungen gemalt, Schwimmen, Atmen, Biss mit aufflammender Glut und Treffer aus den Standbildern gerechnet, Film per Klick bestätigt („Passt so“). Noch nicht im Spiel, der Kampf fehlt.
Tests: `vault_check.py` PASS; Godot-Logik NOT RUN (kein Spielcode); `visual-qa` NOT RUN (kommt mit dem Einbau).
Dateien: `tests/tools/bildki/wal.py`, `FirstGame_ArtPack/gegner_2026-12/ember_whale.*`, Doku.

### 26.12.2026 · Claude · Der schwere Hieb zählt als Berührung
Nutzer (Klick „Ja, soll zählen“): Eisigel, Hebewind, Dornenwall, Seelenpfand und Vergeltung antworten auch auf den schweren Hieb von Skelettwache, Elite und Wächter, in derselben Reihenfolge wie beim normalen. Der Stoß des Dornenwalls schiebt den Gegner auch dabei zurück. Keine Zahl geändert.
Tests: Godot-Logik, alle 52 Reihen einzeln, 2495 PASS, 1 FAIL in `room` aus der noch offenen Änderung eines anderen Chats; nach dessen Commit die sieben betroffenen Reihen erneut, 786 PASS, 0 FAIL (acht neue Prüfungen in `only=foe`); `vault_check.py` PASS; `qa` PASS; `visual-qa` und Lasttest NOT RUN.
Dateien: `godot/scripts/sim/horde.gd`, `godot/tests/foe_tests.gd`, Doku.

### 26.12.2026 · Claude · Jeder Lauf zieht eigene Zauber
Nutzer: „es kommen immer nur dieselben 3 Zauber“. Ursache: `main.gd` startete jedes echte Spiel mit der Zufallszahl 1, die erste Auswahl war immer Heilquelle, Hagelschlag, Bollwerk. Jetzt eigene Zahl je Lauf (`Sim.seed_for`); 400 Läufe: vorher 1, jetzt 400 verschiedene erste Auswahlen. Reste von Level-Elementen gibt es keine.
Tests: Godot-Logik, alle 52 Reihen einzeln, 2496 PASS, 0 FAIL (davon 4 neu in `only=ability`, 8 aus einer offenen fremden Änderung an der Horde); `vault_check.py` PASS; `qa` ohne Fehler im Code, fehlende Doku-Zeilen ergänzt; `visual-qa` und Lasttest NOT RUN (Aussehen und Leistung nicht betroffen).
Dateien: `sim.gd`, `main.gd`, `test_menu.gd` (`godot/scripts/`), `ability_tests.gd`, `room_tests.gd` (`godot/tests/`), Doku.

### 26.12.2026 · Claude · Horde tritt näher heran, bevor sie zuschlägt
Fund aus dem Umbau der Zauber: Normale Gegner holten bei 48 aus, ihr Hieb reicht bis 43, Krieger trafen eine stehende Heldin erst nach 18 s. Drei Lösungen gemessen, Nutzer wählte per Klick „Näher herantreten“: Ausholen ab 40. Zahlen in [[Kampf & Begegnungen]] „Halbes Tempo und Trupps“.
Tests: Godot-Logik, alle 52 Reihen einzeln, 2484 PASS, 0 FAIL (fünf neue Prüfungen in `only=foe`); `vault_check.py` PASS; `qa` PASS; `visual-qa` ohne FAIL: Heldin bei Krieger und Späher und Warnfläche der Wache PASS, Heldin hinter der Wache und Ausholen von Späher und Wache unklar ([[Bugs & Ideen]]), Gleiten beim Übergang vom Gehen zum Hieb NOT RUN; Lasttest NOT RUN.
Dateien: `godot/scripts/sim/horde.gd`, `godot/tests/foe_tests.gd`, Doku.

### 26.12.2026 · Claude · Bosse in düsteren Fassungen gewählt
Der Nutzer fand die ersten neuen Fassungen zu lieb; je Boss drei düstere gemalt, sieben Klicks: Glutwal C, Sphinx C, Falkenkönig D, Schakalfürst C, Glockenträger C, Türen C, Scherenschmied bleibt. Fertige Figuren bleiben. Noch nichts davon im Spiel.
Tests: `vault_check.py` PASS; Godot-Logik NOT RUN (kein Code).
Dateien: `tests/tools/bildki/bossfassungen.py`, `FirstGame_ArtPack/auswahl_2026-12/gewaehlt/boss_*.png`, Doku.

### 26.12.2026 · Claude · Alle Bosse nach Path of Exile 2 und Final Fantasy XIV
Nutzer nach dem Film der Zwillingshexen: „Passt so“ und „Wieder so schwer“ (ihr Schaden ein Fünftel höher). Danach ohne weiteren Halt Drache, Sumpfbehemoth, Amme, Glasheilige, Grabastronom, Aschebraut, Maskenprozession, Chor und die drei Minibosse: neues Drehbuch aus normalen Hieben und Aufgaben, jeder Angriff ein Körper aus dem Element des Bosses, Spuren am Boden, eigener Vernichtungsangriff. Das alte gemeinsame Bild der Bossangriffe ist weg. Schwierigkeit mit Bots gemessen (je Boss 18 Kämpfe, Stand vor dem Zusammenführen mit den Angriffen der Horde; verlorene Leben je Kampf, vorher zu jetzt): Drache 18,5 zu 13,4, Sumpfbehemoth 35,7 zu 30,4, Grabastronom 17,3 zu 11,3, Maskenprozession 25,9 zu 17,9, Glasheilige 21,5 zu 18,4 (leichter); Amme 5,2 zu 5,2, Chor 43,0 zu 46,2, Aschebraut 10,7 zu 12,3, Dornenhüter 5,0 zu 4,6 (etwa gleich); Waldwächter 3,0 zu 4,3, Runenwächter 4,9 zu 6,5 (schwerer). Zahlen nur bei den Zwillingshexen geändert.
Tests: Godot-Logik, alle 52 Reihen einzeln auf dem Endstand, 2479 PASS, 0 FAIL; `vault_check.py` PASS; `qa` einmal, Befunde behoben (Wände und Muster blieben nach Tod oder Neustart stehen, Zufall ohne den Lauf); `visual-qa` einmal: Waldwächter PASS, neun Filme mit Befunden; die belegten behoben (Spuren großer Treffer leuchteten nach, sicherer Schritt der Aschebraut im Feuer nicht zu sehen, Glas zu weiß, Monde ineinander, zackiger Wellensaum, Dornenkranz auf Sand zu blass, Moor zu hell) und von Claude an neuen Aufnahmen nachgeprüft; Lasttest der neun Hauptbosse auf freiem Rechner PASS (122 bis 175 Bilder je Sekunde, 99,8 bis 100 % der Bilder in höchstens 1/60 s; ein früherer Lauf neben Aufnahmen anderer Chats und mit Temperaturbremse war durchgefallen). Dabei gefunden und behoben: ein Aussetzer von einer halben Sekunde beim ersten Ausholen jedes Bosses.
Dateien: neu `boss_walls.gd` (`sim/bosses/`), `boss_matter.gd`, `boss_picture.gd`, neun `picture_*.gd` (`fx/bosses/`), `boss_body.gdshader`, `boss_plates.png`, `picture_tests.gd`; geändert `boss_craft.gd`, `fx.gd`, `fx_matter.gd`, `boss_view.gd`, `hydra_view.gd`, `bosses.gd`, `hazards.gd`, `bot.gd`, alle `boss_*.gd`, `main.gd` (`solve`, `step`), Testdateien, Doku; gelöscht `boss_bed.gdshader`.

### 26.12.2026 · Claude · Alle Zauber nach dem Vorbild Path of Exile
Nutzer zu den vier Filmen: alle vier Gruppen angeklickt, damit abgenommen.
Nutzer zum Film der fünf Muster: „Passt, alle anderen auch“. Alle übrigen Zauber mit und ohne Element, Heilungen, Schilde, Auren, Schritte, Vergeltungen, Begleiter und Reaktionen neu gebaut ([[Fähigkeiten, VFX & Audio]] „Vorbild Path of Exile“); nur das Bild, keine Regel und keine Zahl. Gleiches am selben Ort zeigt sich nur noch einmal (Feuersturm, Gewitterwolke, schwarze Sonne, Lichtschwingen lagen vorher übereinander).
Tests: `run.py import` PASS; Spiellogik 51 Reihen einzeln 2388 PASS, 0 FAIL; `vault_check.py` PASS; `qa` und `visual-qa` je einmal gelaufen, Befunde behoben oder in [[Bugs & Ideen]] eingetragen. Leistung mit 150 Gegnern und Zaubern auf Rang 9, alt gegen neu: im Schnitt gleich (sechs nachgebesserte zusammen 15,8 zu 15,4 ms je Bild); Schrägregen allein rund 0,5 ms teurer. Der ganze Lasttest: NOT RUN.
Dateien: neu `fx_voice.gd`, `fx_flight.gd`, `fx_line.gd`, `fx_place.gd`, `fx_near.gd`, `fx_react.gd` (`godot/scripts/fx/`), `fx_swirl`, `fx_shaft` (`godot/shaders/`); geändert `fx_craft.gd`, `fx_spells.gd`, `fx_bodies.gd`, `fx_abilities.gd`, `fx_fork.gdshader`, Doku.

### 25.12.2026 · Claude · Eigene Angriffe statt glühender Kugeln
Film abgenommen (Nutzer 26.12., Klick „Passt so“); Eigenschaften für ganze Gruppen: „So lassen“.
Nutzer (Plan und zwei Fragen per Klick): Normale Gegner und Eliten werfen keine Kugeln mehr. Jede Art hat einen eigenen Angriff nach dem Vorbild Path of Exile 2 (Sprunghieb, Wurfmesser, Bodenriss, Steinwurf, Sandklinge, Dornenreihe, Hammerschlag, Splitterstoß, Kriechblitz, Glutwurf, Blattklingen, Giftspucke, Geisterflammen), gleich oft, Schaden je Treffer gleich. Getroffen wird nur noch der Kreis unter ihren Füßen, auch von Bossen; Geschosse fliegen flach und werfen Schatten. Nebenbei behoben: Sprungfläche, Giftfeld und Frostspur einer Elite lagen leicht neben ihrem Platz.
Tests: Godot-Logik, alle 51 Reihen einzeln, 2388 PASS, 0 FAIL (die Zeitprüfung der Logik fiel auf dem überlasteten Rechner einmal durch, allein wiederholt PASS); `vault_check.py` PASS; `qa` einmal, Befunde behoben; `visual-qa` einmal: Unterscheidbarkeit PASS, FAIL bei rotem Spiegellicht auf Glas und blauem Umriss unter fliegenden Steinen, behoben und von Claude nachgeprüft, im dichten Gedränge ist sie weiter schwer zu sehen; Bot-Messung: Schwierigkeit gleich; `run.py import` nicht nötig; Lasttest NOT RUN.
Dateien: neu `foe_attacks.gd`, `foe_craft.gd`, `foe_ground.gdshader`, `foe_sand.gdshader`, `foe_tests.gd`; geändert `fx_shapes.gd`, `fx_kit.gd`, `hero_front.gdshaderinc`, `shots.gd`, `hazards.gd`, `horde.gd`, `hero.gd`, `sim.gd`, `finale.gd`, `fx.gd`, `boss_craft.gd`, `boss_view.gd`, `world_view.gd`, `overlay.gd`, `main.gd`, vier Testdateien, Doku.

### 25.12.2026 · Claude · Spielfenster der Agenten gar nicht mehr zu sehen
Aufnahmen, Filme und Lasttest laufen auf einem unsichtbaren Windows-Desktop statt in einer Ecke des Laptops (Nutzer, für alle Chats; Regel in `AGENTS.md` „Starten und Testen“). Ursache des letzten Fensters: Laptop-Bildschirm aus, Godot holte es auf den einzigen Bildschirm. Der alte Verschiebe-Code, `--front`, `override.cfg` und `screens.py` sind weg.
Tests: Godot-Logik, alle 50 Reihen einzeln, 2304 PASS, 0 FAIL; `vault_check.py` PASS; Bild, Bildfolge, Film und Titelbild unsichtbar aufgenommen, ein Wächter fand dabei keines ihrer Fenster auf dem Bildschirm, PASS; abgebrochener Lauf lässt nichts zurück, PASS; Lasttest auf dem unsichtbaren Desktop NOT RUN.
Dateien: `tests/tools/godot/hidden.py` (neu), `run.py`, `screens.py` (gelöscht), `main.gd`, `title.gd`, `ui.gd`, `godot/Spiel starten.cmd`, `godot/.gitignore`.

### 25.12.2026 · Claude · Blitzechse fertig und im Spiel
Späher der Wüste aus Glas statt des Skelettspähers, Filme per Klick bestätigt („Passt so“), Zahlen unverändert. Neues Werkzeug für Tiere auf vier Beinen. Alle Gegner beider Wüstenlevel sind damit gemalt; von den gewählten Bossen will der Nutzer erst andere Fassungen sehen.
Tests: `run.py import` PASS, Godot-Logik in 50 Teilen 2295 PASS, 0 FAIL; `vault_check.py` PASS; `visual-qa` einmal: Zeichenstil, Lesbarkeit auf Glas, Ausholen mit Blitzen, Ränder PASS; Stand, Laufen, Sterben UNKLAR; Einheit der Ansicht von der Seite und Biss FAIL (stehen gelassen, der Nutzer hat die Filme bestätigt); Lasttest NOT RUN.
Dateien: `tests/tools/bildki/` (`vierbeiner.py`, `bossfassungen.py`, `kriecher.py`, `wesen.py`), `tests/tools/godot/import_assets.py`, `godot/scripts/view/world_view.gd`, `godot/assets/figures/storm_lizard.*`, `FirstGame_ArtPack/gegner_2026-12/storm_lizard.*`.

### 25.12.2026 · Claude · Zauber reagieren wieder miteinander
Nutzer (am Telefon): Verschiedene Zauber sollen miteinander reagieren, zwischen allen Elementen; ersetzt „Reaktionen nur in der eigenen Fähigkeit“. Halbe Stärke und „ohne Stapeln“ bleiben. Karten nennen wieder „Reagiert mit …“, der Kreis der Pause verbindet alle Elemente ihrer Zauber.
Tests: Godot-Logik, alle 50 Reihen einzeln, 2304 PASS, 0 FAIL; `vault_check.py` PASS; `qa` einmal, Befunde behoben; `visual-qa` einmal: Pause und Karten PASS, die Heldin verschwindet im Gedränge unter weißen Waffenzahlen (nicht neu, [[Bugs & Ideen]]); Lasttest und ganze Läufe NOT RUN.
Dateien: `reactions.gd` (`hit`, `_spend`, `pairs_of`), `abilities.gd` (`mates`), `pause_menu.gd`, `screens.gd`, vier Testdateien, Doku.

### 25.12.2026 · Claude · Kein Verschmelzen, kein Level-Element, neue Hiebe vom Boss
Nutzer: Zauber sollen auf Rang 9 „einfach so bleiben“, alle Elemente gleich wahrscheinlich, die neue Form automatisch nach einem Boss (zwei Klicks). Fusion samt Karte, Rängen und Anzeige entfernt; Hauptelemente je Level, eigene Elemente der Bosse und Edelsteine der Levelwahl entfernt; Auto-Hits 4–6 bzw. 7–9 und das Formfenster kommen mit dem Sieg über den Hauptboss von Minute 10 bzw. 20.
Tests: Godot-Logik, alle 50 Reihen einzeln, 2294 PASS, 0 FAIL, danach `resume` 26 PASS; `vault_check.py` PASS; `qa` einmal (alter Lauf mit Fusion bei vollen Plätzen und zwei Dokuzeilen, behoben); `visual-qa` einmal; Lasttest, Bot-Messung, Gamepad im Fenster NOT RUN.
Dateien: `reactions.gd`, `packs.gd`, `bosses.gd`, `progress.gd`, `abilities.gd`, `element_bank.gd`, `campaign.gd`, `run_save.gd`, `forms/` und weitere (`godot/scripts/sim/`), `screens.gd`, `hud.gd`, `pack_signs.gd`, `pause_menu.gd`, `title_menu.gd`, `talent_window.gd`, `talent_preview.gd`, `test_room_ui.gd` (`godot/scripts/ui/`), `fx_abilities.gd`, `main.gd`, `ability_base.json`, Tests, Doku.

### 25.12.2026 · Claude · Reaktionen überall, ohne Stapeln
Nutzer (Klick): Jeder Getroffene reagiert weiter, aber jeder Gegner nimmt nur den Schaden einer Reaktion zugleich; ersetzt „Eine je Wurf“ vor dem Bau. Anteil am Schaden in acht kurzen Bot-Läufen 27 statt 50 %.
Tests: Godot-Logik, alle 50 Suiten einzeln: 2320 PASS, 0 FAIL, nach dem Zusammenführen mit den Zwillingshexen 2335 PASS, 0 FAIL; `vault_check.py` PASS; `qa` einmal, ohne schwere Befunde (Haltezeit für den Eisritter nachgezogen); Pausenmenü im Bild geprüft; `visual-qa`, Lasttest und ganze Läufe NOT RUN.
Dateien: `reactions.gd`, `horde.gd`, `pause_menu.gd` (ein Satz), `reaction_tests.gd`, Doku.

### 25.12.2026 · Claude · Bosse nach Path of Exile 2 und Final Fantasy XIV: Muster Zwillingshexen
Nutzer: Bosse wie die Zauber mit ihrem Gegenstück vergleichen und umbauen; Plan per Klick freigegeben ([[Boss-Design]] E6, E6a). Neuer Ablauf mit normalen Hieben, Eiswänden, getragenem Feuer und Eiskäfig; jeder Angriff mit Ausholen, Einschlag und Spur; Zusatzangriffe aus Feuer und Eis; Raum im großen Angriff dunkler. Schaden und Leben gleich.
Tests nach dem Zusammenführen mit „Ein Zauber je Hieb“: Godot-Logik 2328 PASS, 0 FAIL (alle 49 Reihen und `only=core`, einzeln gelaufen); `vault_check.py` PASS; Lasttest im Bosskampf (neu: `run.py perf --boss twins`) PASS, 97,1 bis 149,7 Bilder je Sekunde, 98,8 und 99,1 % rechtzeitig; Bot je sechs Kämpfe: Dauer 142 und 143 s, verlorene Leben 11,7 und 10,1. Der Bot maß vor dem Zusammenführen. `qa`: zwei Fehler (Eiskristalle nach Kampfende, doppelte Kristalle in langen Kämpfen), behoben; `visual-qa`: Spur und Warnung zu ähnlich, Kristalle in Reihen, Heldin verdeckt, behoben.
Dateien: neu `boss_craft.gd`, `boss_ground.gdshader`, `figure_behind.gdshader`, `boss_ground.png` (`tests/tools/vfx/boss_ground.py`); geändert `boss_twins.gd`, `boss_def.gd`, `boss_onslaught.gd`, `fx.gd`, `boss_view.gd`, `load_test.gd`, `bench.gd`, `twins_tests.gd`, `run.py`.

### 25.12.2026 · Claude · Reaktionen halb so stark
Nutzer (Klick nach der Messung): Reaktionen machen halb so viel Schaden, der schwerere Anfang bleibt, Formen und Zeichen abgenommen. Nachgemessen: im Haufen weiter rund die Hälfte des Schadens, weil jeder Getroffene seine eigene Reaktion zündet ([[Bugs & Ideen]]).
Tests: Godot-Logik, alle 50 Suiten einzeln: 2313 PASS, 0 FAIL; `vault_check.py` PASS; `qa`, `visual-qa` und Lasttest NOT RUN (eine Zahl, nichts Sichtbares). Dateien: `reactions.gd`, `reaction_tests.gd`, `gear_tests.gd`, Doku.

### 25.12.2026 · Claude · Ein Zauber je Hieb im Spiel, Reaktionen nur in der eigenen Fähigkeit
Nutzer nach dem Spieltest, Plan per Klick: Reaktionen nur aus einer Fähigkeit mit zwei verschiedenen Kugeln; Auto-Hits 3, ab Minute 10 6, ab Minute 20 9 statt aus Talenten; Zauber fliegen nur mit einem Hieb; Formen als Fenster und Zeichen in der Leiste; beide Klassen gleich. Gemessen: Reaktionen 26 bis 37 % statt 44 bis 46 % des Schadens, am Anfang aber gut ein Viertel weniger Schaden ([[Bugs & Ideen]] „Pakete und Reaktionen“).
Tests: Godot-Logik 2264 PASS, 0 FAIL; `vault_check.py` PASS; `qa` einmal: zwei belegte Fehler (Talentvorschau zeigte die falschen Hiebe, Kugelwechsel beim Ausholen ließ den Hieb leer) behoben und mit Prüfungen gesichert; `visual-qa` einmal: Zeichen, Karten und Herzzeile nachgebessert, Rest in [[Bugs & Ideen]]; Lasttest und Gamepad im Formfenster NOT RUN.
Dateien: neu `pack_signs.gd`, entfernt `packs_strip.gd`; geändert `packs.gd`, `heavy.gd`, `arcane.gd`, `reactions.gd`, `abilities.gd`, `sim.gd`, `hero.gd`, `gear.gd`, `progress.gd`, `run_save.gd`, `element_bank.gd`, `talents.gd`, `test_room.gd`, `forms/` (`godot/scripts/sim/`), `hud.gd`, `screens.gd`, `overlay.gd`, `talent_window.gd`, `talent_preview.gd`, `pause_menu.gd`, `test_menu.gd`, `test_room_ui.gd`, `gear_window.gd`, `damage_meter.gd` (`godot/scripts/ui/`), `fx.gd`, `fx_abilities.gd`, `fx_bodies.gd`, `main.gd`, `talent_net.py`, `ability_base.json`, `ability_catalog.json`, Tests, Doku.

### 25.12.2026 · Claude · Lasttest im Wald: Flächen je Material, HUD zeichnet nur Änderungen
Gemessen statt vermutet (`run.py perf --parts`): Bausatzteile mit einer Oberfläche je Materialwechsel (1 825, jetzt 138) und das HUD, das jedes Bild ganz neu zeichnete (5,8 ms). Beides behoben, dazu fertige Textzeilen und weniger Rechenarbeit bei Treffern, Horde, Rauch und schwebenden Teilchen; Aussehen, Regeln und Zahlen unverändert.
Tests: Lasttest PASS: Arkanistin in zwei Läufen 99,5 und 87,4 Bilder je Sekunde (98,3 und 95,8 % der Bilder in höchstens 1/60 s, nötig 95 %), Samurai 117,9 (99,0 %), Arkanistin ohne eigene Effekte 136,2 (99,3 %), vorher Arkanistin 46,2; Godot-Logik 2255 PASS, 0 FAIL (neu: `hud_tests.gd`, eine Oberfläche je Material); `vault_check.py` PASS; `qa` zweimal (HUD, dann Spiellogik); Bildvergleich ohne sichtbaren Unterschied; `visual-qa` NOT RUN.
Dateien: `hud.gd`, `hud_part.gd`, `ui.gd`, `overlay.gd` (`godot/scripts/ui/`), `sim.gd`, `horde.gd`, `reactions.gd`, `form.gd`, `form_kette.gd` (`godot/scripts/sim/`), `load_parts.gd`, `main.gd`, `fx_kit.gd`, `fx_matter.gd`, `world_view.gd`, `boss_view.gd`, `godot/assets/world/wald/parts/`, `run.py`, `hud_tests.gd`, `world_tests.gd`, Doku.

### 25.12.2026 · Claude · Zauber nach dem Vorbild Path of Exile: fünf Muster
Nutzer: höhere Qualität der Zauber, immer zuerst das Gegenstück in Path of Exile ansehen; per Klick: erst fünf Muster, beim Einschlag kurz fast weiß. Neu gebaut: Feuerball, Frostnova, Kettenblitz, Flammenwoge, Dreibeben ([[Fähigkeiten, VFX & Audio]] „Vorbild Path of Exile“). Alter Fehler behoben: Das Feld des Kettenblitzes zeigte Feuer. Urteil des Nutzers offen.
Tests: Godot-Logik 2243 PASS, 0 FAIL (in vier Teilen gleichzeitig, der Skriptfehler-Punkt zählt je Teil); `vault_check.py` PASS; `qa`: ein Fehler (Felsbild fehlt in beiden Wüstenwelten), behoben; `visual-qa`: Feuerball PASS, Mängel an den anderen vier (schwarze Flecken, Lücken im Feuer, zu gleichmäßiges Eis, Blitz zu lange weiß), behoben und von Claude an Einzelbildern nachgeprüft; Leistung im Vergleich (150 Gegner, alle fünf auf Stufe 9, je zwei Läufe): alt 25,4, neu 25,8 ms je Bild, also gleich; das Ziel von 60 Bildern je Sekunde verfehlen beide (37 bis 42). Voller Lasttest NOT RUN.
Dateien: neu `fx_spells.gd`, `fx_craft.gd`, `fx_shard`, `fx_streak`, `fx_fork`, `fx_slab`, `fx_hole`, `fx_jet` (`godot/shaders/`), `godot/assets/fx/matter/blaze.png`; geändert `fx.gd`, `fx_kit.gd`, `fx_matter.gd`, `fx_abilities.gd`, `fx_bodies.gd`, `matter.gdshaderinc`, `matter_sprite.gdshader`, `matter_sim.py`, `matter_sheet.py`, Doku.

### 25.12.2026 · Claude · Tempelskorpion holt kräftiger aus
Wunsch des Nutzers nach dem Glasskorpion: Schwanz weiter zurück, Zwischenbild vor dem Stich, Scheren weiter offen, Beine höher; neue Filme per Klick bestätigt („Passt so“), Zahlen unverändert.
Tests: `run.py import` PASS, Godot-Logik 2243 PASS, 0 FAIL; `vault_check.py` PASS; `visual-qa` für diese Fassung und Lasttest NOT RUN.
Dateien: `tests/tools/bildki/glieder.py`, `godot/assets/figures/temple_scorpion.*`, `FirstGame_ArtPack/gegner_2026-12/temple_scorpion.*`.
