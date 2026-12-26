---
tags: [log]
updated: 2026-12-26
---
# Änderungslog (neueste Einträge oben, je 2–5 Zeilen). Ältere Einträge: [[LOG_2026]]

### 26.12.2026 · Claude · Ganze Oberfläche neu
Auftrag „Upgrade von der UI, absolut alles … Qualität wie Path of Exile“, Plan samt Entwürfen freigegeben (Klick „gemalt 1“). Neu: Rahmen aus Metall und Schiefer, Kartenwahl mit gemaltem Bild je Zauber (die Karte zeigt ihren Platz, Namen der Reaktionen erst am Zeiger), Pause mit Held, Zauber, Talente, Karte, Chronik, Einstellungen, schmalere Kampfleiste mit Runensteinen, Aufgaben unter der Minikarte, Titel mit runder Weltkarte (Level und Klasse auf einem Bildschirm, jede Heldin mit eigenem Weg und eigenem gespeichertem Lauf, die Lichtung im Moor ist von dort zu betreten). Alle Texte der Zauber, Runen, Reaktionen und Hinweise neu: ein Satz mit Schlüsselwörtern, echte Umlaute (`Words`). Eigene Zauber ohne Warnung am Boden. Balancing-Zahlen unverändert (per Vergleich geprüft).
Tests: `test only=` nach dem Zusammenführen mit dem Zwischenlevel: resume 26, interlude 42, saves 26, music 12, story 50, settings 25, testmode 24, hud 20, change 24, course 41, pause 34, pad 37, map 32, gen 64; davor: gear 75, buff 8, meter 17, talent 63, ability 109, rune 87, room 35, mend 28, world 44, places 48, run 1, form 169, reaction 63, core 185, alle PASS, 0 FAIL; `vault_check.py` PASS; `qa` fand einen Fehler (Entf beim Ziehen) und `visual-qa` Lesbarkeit und Abstände, behoben; beide liefen vor dem Zusammenführen mit dem Zwischenlevel. Gemeldet: Zahlen, die auf Rang 6 fallen ([[Bugs & Ideen]]). NOT RUN: Gesamtlauf, Lasttest.
Dateien: `godot/scripts/ui/*` (neu `words.gd`, `choice_window.gd`), neu `view/world_globe.gd`, `sim/gear.gd`, `runes.gd`, `places.gd`, `campaign.gd`, `form_strahl.gd`, `form_beschwoerung.gd`, `assets/ui/spell/`, `assets/world/karte/`, `ability_texts.py`, neu `tests/tools/ui/metal.py`, `runes.py`, `portraits.py`, `bildki/zauberbilder.py`, `world3d/weltkugel.py`, Tests, Doku.

### 26.12.2026 · Claude · Zwischenlevel abgenommen, Erzrivale gewählt
Klicks des Nutzers: Film „Passt so“, „Einer“ statt drei im Wechsel, „A Ritter ohne Gesicht“. Seine Figur in allen Richtungen und sein Kampf sind nicht begonnen.
Tests: nur Doku, `vault_check.py` PASS. Dateien: Doku.

### 26.12.2026 · Claude · Zwischenlevel hinter Level 1, Rivale geht statt zu sterben, Fortschritt je Held
Plan per Klick freigegeben („Nur der Boss“), danach vom Nutzer erweitert: allgemeine Angriffe, Erzrivale, jeder Held geht den Weg für sich. Gebaut: Lichtung im Moor als einziger Platz, schlafender Boss (Platzhalter Sumpfbehemoth), Herzschlag, Sternensturz mit Siegelsteinen und Weltenrad in den Farben des Levels, schrumpfender Platz, Aufstehen, Gehen mit sicherer legendärer Beute; Weg, Standort und gespeicherter Lauf je Klasse, alte Spielstände gelten für beide. Drei Vorschläge für den Rivalen gemalt.
Tests: `test only=` interlude 42, resume 23, saves 26, account 26, change 24, boss 56, behemoth 53, silk 48, course 41, course_worlds 16, story 50, map 32, gen 64, hud 19, testmode 24, music 12, vista 6, alle PASS, 0 FAIL; `vault_check.py` PASS. `qa`: zwei Fehler gefunden, behoben. `visual-qa`: Warnung des Herzschlags unklar, behoben, danach nur selbst angesehen. In behemoth und silk erwartete je eine Prüfung den Boss noch ohne den Sprung in die Bosshalle; angepasst. Gesamtlauf, Lasttest und Messung der Schwierigkeit NOT RUN.
Dateien: `godot/scripts/sim/interlude.gd`, `unleashed.gd`, `map_clearing.gd` (neu), `bosses.gd`, `account.gd`, `campaign.gd`, `run_save.gd`, `sim.gd`, `horde.gd`, `hero.gd`, `bot.gd`, `map_gen.gd`, `core/saves.gd`, `main.gd`, `fx/bosses/picture_realm.gd` (neu), `boss_matter.gd`, `fx/boss_craft.gd`, `fx/fx.gd`, `view/boss_view.gd`, `world_change.gd`, `world_view.gd`, `stage_builder.gd`, `vista.gd`, `music.gd`, `course.gd`, `boss_onslaught.gd`, `boss_behemoth.gd`, `tests/interlude_tests.gd` (neu), `change_tests.gd`, `behemoth_tests.gd`, `silk_tests.gd`, `tests/tools/bildki/rivale.py` (neu), Doku.

### 26.12.2026 · Claude · Irrlicht klein und groß gemalt und im Spiel
Fünf Ansichten, neues Werkzeug für schwebende Lichter: Rauch weht, Flamme flackert, beim Angriff zieht sich das Licht zusammen und lodert auf, beim Tod erlischt es und fällt. Film per Klick bestätigt („Passt so“). Im späten Wald anstelle der alten Bilder; keine Zahl geändert. Alte Haltungsbilder der Irrlichter entfernt.
Tests: `core` 185 PASS, `foe` 35 PASS, `vault_check.py` PASS, `visual-qa` PASS nach einer Nachbesserung (Licht des großen Irrlichts überstrahlte die Heldin dahinter, es geht jetzt zurück). Lasttest NOT RUN.
Dateien: `tests/tools/bildki/lichter.py` (neu), `bossfiguren.py`, `helden.py`, `import_assets.py`, `import_forest_enemies.py`, `godot/scripts/view/world_view.gd`, `godot/shaders/wisp_light.gdshader` (neu), `godot/assets/figures/forest_wisp*`, `FirstGame_ArtPack/gegner_2026-12/`, Doku.

### 26.12.2026 · Claude · Kämpfe in der Bosshalle mit dem Bot gemessen
24 Kämpfe einzeln und vier ganze Läufe, keine Zahl geändert; Ergebnis in [[Bugs & Ideen]] „Bosshallen“. Der Bot geht jetzt zum Miniboss, der den Sprung aufhält; die Zeile je Bosskampf in `bench.gd` zählt den Schaden nur aus diesem Kampf.
Tests: `test only=` course 41, course_worlds 16, core 185, gen 64, rune 87, world 44, picture 13, alle PASS, 0 FAIL; `vault_check.py` PASS; `qa` NOT RUN (unter 150 Zeilen), Gesamtlauf und Lasttest NOT RUN.
Dateien: `godot/scripts/sim/bot.gd`, `godot/tests/bench.gd`, Doku.

### 26.12.2026 · Claude · Sprung in die Bosshalle, Portal, drei Etagen
Auftrag mit Plan und vier Klicks: In Minute 10, 20 und 30 zerspringt das Bild in feine Splitter (Nutzer: „b“ aus drei Filmen) und wird zum Portal verdreht, dann Kampf in der verschlossenen Halle ohne Horde bei stehender Uhr; danach Magnet, drei Tränke und ein Portal aus dem Stoff des Bosses zur nächsten Etage, nach Minute 30 zur Abschlusskarte. Weg nach unten und schließender Level ab Minute 25 sind weg. Die nächste Karte entsteht nebenher, solange das Portal steht. Fünf neue Klänge. Bot: geht nach dem Sieg ohne Pause durch das Portal.
Tests: `test only=` course 41, course_worlds 16, gen 64, map 32, foe_pack 46, mini 50, boss 56, core 185, resume 23, saves 26, story 50, testmode 24, places 48, pause 31, pad 37, hud 19, bank 58, hydra 56, living 16, foe 35, settings 25, meter 17, reaction 63, relief 112, room 35, change 23, world 44, vista 6, account 26, music 12, load 3, picture 13, alle PASS, 0 FAIL; `vault_check.py` PASS; `qa` fand drei Fehler (Schaden der Minibosse und Takt der Packs liefen mit der stehenden Uhr weiter, alte Spielstände ab Minute 25), `visual-qa` drei am Portal, alle behoben. Gesamtlauf und Lasttest NOT RUN.
Dateien: `sim/course.gd`, `sim.gd`, `bosses.gd`, `map_events.gd`, `map_gen.gd`, `population.gd`, `pickups.gd`, `run_save.gd`, `bot.gd`, `view/passage.gd`, `passage_glass.gd`, `portal_view.gd`, `world_view.gd`, `stage_builder.gd`, `fx/fx.gd`, `main.gd`, `ui/map_land.gd`, `map_overlay.gd`, `overlay.gd`, sieben neue Shader, `build_godot_sfx.py`, `bench.gd`, `balance.py`, Tests, Doku.

### 26.12.2026 · Claude · Perfektes Ausweichen als Bild, Meldung zu neuen Elementen weg
Nutzer: „Neues Element entdeckt“ ist „komplett outdated“, und beim perfekten Ausweichen „stattdessen irgendwas Visuelles“. Drei Fassungen im Film gezeigt, gewählt: Trugbild (rotes Abbild wird durchgeschnitten und verbrennt, Umriss glüht bis zum Konter); die beiden anderen wieder entfernt. Schadensmesser auf der Karte per Klick abgenommen.
Tests: `test only=` hud 19, bank 58, hydra 56, living 16, foe 35, alle PASS, 0 FAIL; `vault_check.py` PASS; `visual-qa` ohne schweren Fund (drei Kleinigkeiten behoben); `qa` NOT RUN (unter 150 Zeilen), Gesamtlauf und Lasttest NOT RUN.
Dateien: neu `godot/scripts/view/dodge_view.gd`, `godot/shaders/figure_echo.gdshader`, `figure_halo.gdshader`; geändert `figure.gdshaderinc`, `world_view.gd`, `fx.gd`, `hud.gd`, `element_bank.gd`, `main.gd`, `hud_tests.gd`, `bank_tests.gd`, Doku.

### 26.12.2026 · Claude · Schadensmesser nur noch auf der Karte, Torbogen erst nach dem Entdecken
Nutzer zum Film der Umrisskarte: Karte und Zeichen „passt“; den Schadensmesser links auf die Karte, nicht mehr im Spiel, „schöner und ausgearbeiteter“; Ausgang „weniger verraten“. Gebaut: Tafel mit Schaden pro Sekunde, Band aller Anteile, Zeile je Quelle, Heilung und Schutz; `M` öffnet jetzt wie Tab die Karte; der Torbogen steht erst nach dem Entdecken darauf. Der Nebel endet am Rand des Feldes jetzt weich statt an einer geraden Kante.
Tests: `test only=` meter 17, map 32, hud 15, settings 25, room 35, pad 37, story 50, pause 31, saves 26, alle PASS, 0 FAIL; `vault_check.py` PASS; `qa` ohne Fund am Code, `visual-qa` nur Kleinigkeiten (behoben); Gesamtlauf und Lasttest NOT RUN.
Dateien: `godot/scripts/ui/meter_panel.gd` (neu), `damage_meter.gd`, `map_overlay.gd`, `map_land.gd`, `hud.gd`, `screens.gd`, `godot/scripts/core/settings.gd`, `main.gd`, `map_outline.gdshader`, `godot/tests/meter_tests.gd`, `map_tests.gd`, Doku.

### 26.12.2026 · Claude · Sonnenfeuer heilt schwächer, Film abgenommen
Klicks des Nutzers: Film „Passt so“ (Elementkreis, Runen umsetzen, Vorher/Nachher, grüner Heilfaden), Sühne „So lassen“, Sonnenfeuer „Schwächer machen“. Sonnenfeuer heilt in der Menge höchstens einmal je Sekunde und 12 statt 15 % der Zündung, mit dem Bot auf die Höhe der reinen Heilzauber gesetzt; gegen Bosse unverändert.
Tests: reaction 63, core 185, mend 28, resume 23, rules 5 PASS, 0 FAIL; `vault_check.py` PASS. `qa` und `visual-qa` NOT RUN (kleine Änderung, nichts Sichtbares), Gesamtlauf, Lasttest und ganze Bot-Läufe NOT RUN.
Dateien: `sim/reactions.gd`, `reaction_tests.gd`, `bench.gd`, Doku.

### 26.12.2026 · Claude · Jeder Schutzzauber heilt, Runen umsetzen, Elementkreis in der Auswahl
Auftrag mit Plan und drei Klicks: 30 Schutzzauber heilen neu, jeder auf eigene Art, halb so viel wie die reinen Heilzauber; Runen in der Pause mit der Maus umsetzen, beim Einsetzen Vorher und Nachher; Elementkreis neben den Karten; Zauber ohne Element und Gabe raus (112 Zauber); größerer Mauszeiger mit Einstellung; der helle Rest der Lebensbalken läuft auch unter Dauerschaden ab.
Tests: ability 108, bank 58, blows 61, boss 56, buff 8, core 185, foe 35, foe_pack 46, form 169, gear 69, hazard 46, hud 15, mage 56, mend 28, meter 11, map 31, mini 61, pad 37, passive 48, pause 31, reaction 60, resume 23, room 35, rules 5, rune 87, saves 26, settings 25, story 50, talent 63, testmode 24 PASS, 0 FAIL; `vault_check.py` PASS. Heilung mit dem Bot gemessen ([[Zauber & Runen]]). `qa`: Sühne wich vom Plan ab (zurückgenommen); `visual-qa`: Lichtfaden der Heilung schlecht zu sehen, Element im Auswahlkreis dunkel (beides behoben, selbst an neuem Film geprüft). NOT RUN: Gesamtlauf, Lasttest, ganze Bot-Läufe.
Dateien: `sim/forms/*.gd`, `ability_data.gd`, `abilities.gd`, `runes.gd`, `rune_work.gd`, `reactions.gd`, `core/units.gd`, `ui/element_circle.gd`, `pointer.gd`, `rune_window.gd`, `pause_menu.gd`, `screens.gd`, `main.gd`, `ability_base.json`, `ability_catalog.json`, `balance.py`, `bench.gd`, Tests, Doku.

### 26.12.2026 · Claude · Umrisskarte mit Nebel statt Weltkarte
Nutzer: kein großes Kartenfenster mehr, Umriss wie in Path of Exile oder Diablo auf Tab, Nebel, bessere Zeichen mit klarem „erledigt“, Ausgang in jedem Feld zu sehen. Gebaut: Umriss über dem laufenden Spiel, Nebel weicht beim Laufen, 27 neue Zeichen, Pfeile an den Toren zum Weg nach unten, Minikarte gleich gezeichnet; Gamepad auf der Karte (Größe, Marker). Altes Fenster und 34 alte Kartenbilder gelöscht.
Tests: `test only=` map 31, pad 37, story 50, saves 26, hud 12, buff 8, meter 11, pause 19, places 48, resume 23, course 33, gen 66, testmode 24, alle PASS, 0 FAIL; `vault_check.py` PASS; `qa` und `visual-qa` je einmal, Befunde behoben; Gesamtlauf und Lasttest NOT RUN.
Dateien: `godot/scripts/ui/map_land.gd`, `map_overlay.gd` (neu), `map_window.gd` (gelöscht), `hud.gd`, `screens.gd`, `overlay.gd`, `pad_input.gd`, `godot/scripts/main.gd`, `sim/map_markers.gd`, `godot/shaders/map_field.gdshader`, `map_outline.gdshader`, `godot/assets/ui/map_*.png`, `tests/tools/ui/map_icons.py`, `godot/tests/map_tests.gd`, `pad_tests.gd`, `saves_tests.gd`, `story_tests.gd`, Doku.

### 26.12.2026 · Claude · Der Scherenschmied in allen Richtungen und Bewegungen
Fünf Ansichten, neues Werkzeug für steife Glieder: stakst auf den Klingen wie ein Zirkel, reißt beim Schlag die Schere auf und lässt sie zuschnappen. Film per Klick bestätigt („Passt so“). Noch nicht im Spiel, sein Kampf fehlt.
Tests: `vault_check.py` PASS; Godot-Logik NOT RUN (kein Spielcode); `visual-qa` NOT RUN (kommt mit dem Einbau).
Dateien: `tests/tools/bildki/schmied.py` (neu), `FirstGame_ArtPack/gegner_2026-12/scissor_smith.*`, Doku.

### 26.12.2026 · Claude · Die dritte Tür in allen Richtungen und Bewegungen
Nach dem Muster der anderen: wanken, atmen, die Holztür reißt auf, das orange Auge glüht, dünne Arme greifen heraus, zwei Steinarme mit roten Dornen schlagen vorn zusammen. Film per Klick bestätigt („Passt so“). Damit sind alle drei Türen gemalt, noch nicht im Spiel.
Tests: `vault_check.py` PASS; Godot-Logik NOT RUN (kein Spielcode); `visual-qa` NOT RUN (kommt mit dem Einbau).
Dateien: `tests/tools/bildki/tueren.py`, `FirstGame_ArtPack/gegner_2026-12/door_third.*`, Doku.

### 26.12.2026 · Claude · Doku-Prüfung meldet zu lange Systemnotizen
Nutzer (Klick „Ja, einbauen“): Wächst eine Notiz unter `docs/Systeme/` über 30 KB, gibt `vault_check.py` einen HINWEIS mit Größe aus; kein FAIL, sperrt keinen Push. Heute liegt keine darüber (größte: [[Welten]], 25 KB).
Tests: `vault_check.py` PASS, 0 Hinweise; mit probeweise gesenkter Grenze werden genau die längeren Notizen gemeldet; Godot-Logik NOT RUN (kein Spielcode).
Dateien: `tests/tools/vault_check.py`, [[Tests & QA]], [[DECISIONS]], [[HANDOFF]].

### 26.12.2026 · Claude · Drei aktive Zauber, jeder Stufenaufstieg zieht aus allen 128
Der Nutzer hat die Runen gespielt und bekam kaum neue Zauber: Neue kamen nur, wenn ein Platz aufging. Jetzt drei aktive Plätze und ein Schutzplatz von Anfang an, jede Karte zufällig aus allen 128 (eigene 60 zu 40 öfter), bei vollen Plätzen nur Ränge. Dazwischen falsch gebaut (unbegrenzt viele Zauber) und verworfen. [[Zauber & Runen]] „Auswahl und Plätze“
Tests: rune, ability, room, hud, pause, testmode, boss, bank, blows, core, resume, saves, pad, buff, meter PASS; ganzer 30-Minuten-Lauf und Bot-Messung NOT RUN (abgebrochen, der Nutzer wollte spielen); `qa` und `visual-qa` je einmal, Befunde behoben; `vault_check.py` PASS; Lasttest NOT RUN.
Dateien: `sim/runes.gd`, `abilities.gd`, `test_room.gd`, `ui/hud.gd`, `rune_hud.gd`, `rune_signs.gd`, `rune_window.gd`, `pause_menu.gd`, `fx/fx_abilities.gd`, Tests, Doku.

### 26.12.2026 · Claude · Die zweite Tür in allen Richtungen und Bewegungen
Nach dem Muster der ersten: wanken, atmen, Türflügel springen auf, violette Augen und Krallen im Schwarz, die Fäuste mit den Ketten krachen vorn zusammen. Film per Klick bestätigt („Passt so“). Noch nicht im Spiel.
Tests: `vault_check.py` PASS; Godot-Logik NOT RUN (kein Spielcode); `visual-qa` NOT RUN (kommt mit dem Einbau).
Dateien: `tests/tools/bildki/tueren.py`, `FirstGame_ArtPack/gegner_2026-12/door_second.*`, Doku.

### 26.12.2026 · Claude · Systemnotiz „Godot-Fassung“ aufgeteilt
Eine Notiz mit 215 KB für fast das ganze Spiel ist jetzt 13 neue Notizen und drei ergänzte ([[Karten & Etagen]], [[Audio]], [[Tests & QA]]), die größte 25 KB; Zuschnitt per Klick freigegeben („Ja, so aufteilen“). Texte nur verschoben. [[Godot-Fassung]] ist eine kurze Übersicht; 164 Verweise umgestellt. Weggelassen, weil es das im Code nicht mehr gibt: Review-Center (Optionen, Testreihe), Fenster für Pakete und Elementkugeln, alte Angriffskörper in `boss_view.gd`, `_boss_strike` und `_court_impact`, `fx_shell.gdshader`, `Fields`, Import von Klängen, Oberfläche und Hydra über `import_assets.py`. Der alte Text: `git show 79d9e236a:docs/Systeme/Godot-Fassung.md`.
Tests: Wortvergleich alt gegen neu PASS (33 494 Wörter, 1 004 nicht mehr da, jede Stelle erklärt); `vault_check.py` PASS; Godot-Logik NOT RUN (kein Spielcode).
Dateien: `docs/Systeme/*`, Verweise in `docs/Design/*`, [[00_Index]], [[Begriffe]], [[Bugs & Ideen]], `AGENTS.md`, `visual-qa.md`, `visual-qa.toml`.

### 26.12.2026 · Claude · Die erste Tür in allen Richtungen und Bewegungen
Fünf Ansichten, dazu Bilder ohne Arme, nur mit den Armen und mit aufgerissener Tür; neues Werkzeug für Figuren aus einem Block. Wanken, Atmen, Tür springt auf und beide Fäuste schlagen zu, Film per Klick bestätigt („Passt so“). Noch nicht im Spiel.
Tests: `vault_check.py` PASS; Godot-Logik NOT RUN (kein Spielcode); `visual-qa` NOT RUN (kommt mit dem Einbau).
Dateien: `tests/tools/bildki/tueren.py` (neu), `bossfiguren.py` (Glut in vier Farben, schneller), `FirstGame_ArtPack/gegner_2026-12/door_first.*`, Doku.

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
