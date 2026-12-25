---
tags: [log]
updated: 2026-12-25
---
# Änderungslog (neueste Einträge oben, je 2–5 Zeilen). Ältere Einträge: [[LOG_2026]]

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

### 25.12.2026 · Claude · Glasskorpion fertig und im Spiel
Krieger der Wüste aus Glas statt des Skelettkriegers, Filme per Klick bestätigt („Passt so“), Zahlen unverändert. Er holt weiter aus als der Tempelskorpion; der bekommt das auf Wunsch des Nutzers auch.
Tests: `run.py import` PASS, Godot-Logik 2243 PASS, 0 FAIL; `vault_check.py` PASS; `visual-qa` einmal: Größe und Stand, Ausholen und Stich seitlich und schräg vorn, lose Krümel PASS; Kontrast auf dem blauen Glas, Laufen, Fuge an der Schere von hinten UNKLAR; Einheit der fünf Richtungen (schräg von hinten wirkt anders) und Stich von vorn und hinten FAIL (offen, der Nutzer hat diese Fassung bestätigt); Lasttest NOT RUN.
Dateien: `tests/tools/bildki/` (`glieder.py`, `wesen.py`), `tests/tools/godot/import_assets.py`, `godot/scripts/view/world_view.gd`, `godot/assets/figures/glass_scorpion.*`, `FirstGame_ArtPack/gegner_2026-12/glass_scorpion.*`.

### 2026-12-25 · Claude · Lasttest der neuen Welten
Tempel mit der Arkanistin FAIL (71,4 Bilder je Sekunde, 91,7 % in 1/60 s statt 95 %), alles andere BLOCKED, weil andere Spiele liefen. Dateien: `docs/HANDOFF.md`, `docs/Bugs & Ideen.md`.

### 25.12.2026 · Claude · Leiste neu, Partikelzahl aus dem HUD
Nutzer: aktive Zauber unten, passive darüber, die Form an der Seite; die Partikel sehen aus wie eine Ressource. Gebaut für das ganze Spiel: zwei Reihen, seitlich Waffe oder Form, die sieben Behältnisse als Rosette statt der Partikel-Kugel, Kugel-Menü in derselben Anordnung ([[Progression & Builds]] „HUD“). Vom Nutzer abgenommen (Klick), das Elementarkonto bleibt nur im Talentfenster.
Tests: Godot-Logik 2241 PASS, 0 FAIL (davon 5 neu), zusammengeführt 2243 PASS, 0 FAIL; `vault_check.py` PASS; `ui_kit.py --check` PASS; `qa` ohne belegten Fehler, Doku nachgezogen; `visual-qa`: Leiste PASS, Mängel an Kugel-Menü und leeren Kugeln behoben und selbst nachgesehen; Lasttest NOT RUN.
Dateien: `hud.gd`, `packs_strip.gd`, `screens.gd`, `test_room_ui.gd` (`godot/scripts/ui/`), `hit_tests.gd`, `ui_kit.py`, `ui_kit_pieces.html`, `motes.png` entfernt, Doku.

### 25.12.2026 · Claude · Tempelskorpion fertig und im Spiel
Späher der goldenen Stadt statt des Skelettspähers, Filme per Klick bestätigt („Passt so“), Zahlen unverändert. Neuer Weg für Tiere mit vielen Beinen: Skizze je Richtung, Bild-KI malt darauf weiter, Glieder per Skript bewegt ([[Bild-KI]]).
Tests: `run.py import` PASS, Godot-Logik 2236 PASS, 0 FAIL; `vault_check.py` PASS; `visual-qa` einmal: Kontrast, lose Krümel PASS; Stand und Größe, Laufen UNKLAR; Ausholen und Reichweite des Stichs, spitze Lappen am Schwanzansatz FAIL (offen, weil der Nutzer genau diese Fassung bestätigt hat); Lasttest NOT RUN.
Dateien: `tests/tools/bildki/` (`kriecher.py`, `glieder.py`, `male.py`, `wesen.py`), `tests/tools/godot/import_assets.py`, `godot/scripts/view/world_view.gd`, `godot/assets/figures/temple_scorpion.*`, `FirstGame_ArtPack/gegner_2026-12/temple_scorpion.*`.

### 25.12.2026 · Claude · Die Samurai läuft ruhig
Nutzer: „Ich hasse es, dass die Samurai so dumm springt … Das muss irgendwie ruhiger sein“, Vergleich mit Path of Exile. Ursache: Der Kopf sprang zwischen zwei der acht Laufbilder um bis zu 26 Bildpunkte (jetzt höchstens 1), und sie stand fast immer auf demselben Bein. Jetzt bleibt der Oberkörper je Richtung ein vorhandenes Bild und gleitet, die Beine sind ein gerechneter Schritt in 24 Stufen, Haar und Umhang wehen leise, das Neigen ist halb so stark, beim Anhalten gleiten Kopf und Brust an ihren Platz ([[Visuelles Leitbild & Animation]] 4.7, [[Godot-Fassung]] `living_hero.gd`). Tempo und Steuerung unverändert.
Tests: Godot-Logik 2242 PASS, 0 FAIL (in fünf Teilen gleichzeitig, der Skriptfehler-Punkt zählt je Teil), `vault_check.py` PASS; `visual-qa` fand Mängel an Mantelsaum, Umhangkante und Anhalten, behoben und von Claude an Einzelbildern nachgeprüft; `qa` nicht nötig (unter 150 Zeilen GDScript, keine Kerndatei); Lasttest NOT RUN. Filme `lauf_vergleich.mp4`, `lauf_hieb.mp4`, vom Nutzer per Klick bestätigt („Passt so“).
Dateien: neu `tests/tools/godot/samurai_run.py`; geändert `build_living.py`, `living_hero.gd`, `world_view.gd`, `figure_living.gdshaderinc`, `living_tests.gd`, Beinbilder der Samurai, Doku.

### 25.12.2026 · Claude · Probe: Die zweite Kugel färbt den Ladungshieb
Nutzer (Klick): „Ladungshieb färben“. Die Hiebe werfen weiter den Zauber, der Ladungshieb wirft ihn abwechselnd mit seiner Fassung im Element der zweiten Kugel (Feuerball, Eisblume, Feuerball), im Finale fliegt die zweite Fassung. Nur im Testraum; dort sind die Elementarbehältnisse jetzt immer gefüllt ([[Progression & Builds]] „Probe: ein Zauber je Hieb“).
Tests: Godot-Logik 2236 PASS, 0 FAIL (davon 16 neu); `vault_check.py` PASS; `qa`: zwei Fehler behoben; `visual-qa`: zwei Elemente in Rundum und Finale PASS, im Fächer UNKLAR; Gegner im Finale FAIL (Schwertkreise, wie im Spiel), offene Punkte in [[Bugs & Ideen]]; Lasttest NOT RUN.
Dateien: `packs.gd`, `abilities.gd`, `reactions.gd`, `forms/form.gd` (`godot/scripts/sim/`), `packs_strip.gd`, `hud.gd`, `screens.gd`, `pause_menu.gd`, `test_menu.gd` (`godot/scripts/ui/`), `damage_meter.gd`, `fx_abilities.gd`, `fx_bodies.gd`, `packs_tests.gd`, Doku.

### 25.12.2026 · Claude · Weltregel fertig: Welten abgenommen, Lied der goldenen Stadt
Filme aller Welten vom Nutzer per Klick abgenommen. Lied „Finding the Balance“ (Kevin MacLeod, CC BY 4.0) gewählt; neue Musik nur noch frei und von Menschen. Unter Dächern bleibt der Boden jetzt fest, Boote liegen im Wasser, keine alten Platten mehr im Sand.
Tests: Godot-Logik 2268 PASS, 0 FAIL; `run.py import`, `vault_check.py`, `build_music.py check` PASS; Lasttest der neuen Welten BLOCKED (andere Spiele liefen).
Dateien: `music.gd`, `title_menu.gd`, `music_tests.gd`, `build_music.py`, `goldstadt.ogg`, `clear_round_her.gdshaderinc`, `fade_part.gdshader`, `world_view.gd`, `map_isles.gd`, `map_gen.gd`

### 25.12.2026 · Claude · Probe: Leiste einfach, zweite Kugel gemessen
Nutzer zum Film: „sieht schon mal ganz gut aus“, die Leiste aber „doppelt gemoppelt“, eine zweite Kugel tue „gefühlt gar nix“. Die drei Zauber stehen nur noch auf ihren Plätzen, ein Zeichen zeigt die Form des Pakets. Zweite Kugel: im Versuch 28 bis 38 % weniger Schaden bei drei Elementen; Vorschlag und Frage beim Nutzer ([[Progression & Builds]] „Probe: ein Zauber je Hieb“).
Tests: Godot-Logik 2220 PASS, 0 FAIL (in vier Teilen gleichzeitig); `vault_check.py` PASS; Leiste im Film selbst angesehen; `qa`, `visual-qa` für diesen Nachtrag und Lasttest NOT RUN.
Dateien: `packs_strip.gd`, `hud.gd` (`godot/scripts/ui/`), Doku.

### 25.12.2026 · Claude · Probe im Testraum: ein Zauber je Hieb
Nutzer: „Probe bauen“. Jeder Hieb der Samurai wirft genau einen Zauber, der Hieb ist der Takt (keine eigenen Abklingzeiten), drei Treffer laden einen vierten Hieb mit Muster (Fächer, Echo, Rundum), das dritte Paket endet mit allen drei Zaubern auf einmal. Nur im Testraum (Zeile „Hiebe“ oder Taste H), das Spiel ist unverändert ([[Progression & Builds]] „Probe: ein Zauber je Hieb“, [[Godot-Fassung]]).
Tests: Godot-Logik 2220 PASS, 0 FAIL (davon 37 neu für die Probe); `vault_check.py` PASS; `qa` einmal (zwei Fehler behoben: ausgetauschter Zauber flog noch, Nachhall fehlte bei Zaubern rund um sie); `visual-qa` einmal: Leiste und Geschosse PASS, Licht an der Klinge und Lage der Leiste FAIL, beide behoben und von Claude am neuen Film nachgesehen, Rundum und Finale unklar, im neuen Film mit Zaubern ohne Verzögerung klar; Lasttest NOT RUN.
Dateien: neu `packs.gd`, `packs_strip.gd`, `packs_tests.gd`; geändert `heavy.gd`, `abilities.gd`, `horde.gd`, `forms/form*.gd`, `test_room.gd` (`godot/scripts/sim/`), `test_menu.gd`, `test_room_ui.gd`, `hud.gd` (`godot/scripts/ui/`), `fx_abilities.gd`, Tests, Doku.

### 25.12.2026 · Claude · Kamera nie auf den Boss
Nutzer: Die Kamera beim Boss ist „komplett schrecklich“, man sieht nicht, was von der anderen Seite kommt, „das muss wieder weg“. Entfernt: Zurückfahren beim Bossauftritt, Nachrücken zum Boss (bis 135 Einheiten), feste Kamera beim Chor. Sie bleibt auf der Heldin (`Vista.target`); Köpfe großer Bosse ragen dadurch oben aus dem Bild. Ausblicke an Wahrzeichen ohne Kampf bleiben. Nachtrag: beides vom Nutzer per Klick bestätigt („Passt so“).
Tests: Godot-Logik 2183 PASS, 1 FAIL (Tempo des Bot-Laufs, 114 s bei stark belastetem Rechner; allein wiederholt 7 PASS, 0 FAIL in unter 11 s); `vault_check.py` PASS; `visual-qa`: Heldin mittig, Abstand gleich, Warnungen ringsum PASS; ob unten am HUD etwas neu verdeckt ist, UNKLAR (keine Vorher-Aufnahme); Lasttest NOT RUN. Filme `kamera_chor.mp4`, `kamera_drache.mp4`, abgenommen.
Dateien: `vista.gd`, `camera_rig.gd`, `boss_view.gd`, `hydra_view.gd` (`godot/scripts/view/`), `godot/scripts/main.gd`, `godot/scripts/core/units.gd`, `godot/tests/vista_tests.gd`, Doku.

### 25.12.2026 · Claude · Glutschürer fertig und im Spiel
Erste Figur der Wüste aus Glas, Filme per Klick bestätigt („Passt so“); Wächter der Horde statt des Skelettwächters, Zahlen unverändert. Neue Aufnahme-Option `pack_kind=0|1|2` (Gruppe aus einer Gegnerart). Offenes: [[Bugs & Ideen]].
Tests: `run.py import` PASS, Godot-Logik 2184 PASS, 0 FAIL; `vault_check.py` PASS; `visual-qa` einmal: Boden, Größe, Kontrast, Freistellen, Ausholen und Wurf PASS, Farbsprung an den Beinen zwischen Stehen und Laufen FAIL; die graue Haut ist danach an das Standbild angeglichen und von Claude an den Bildern nachgeprüft, der Unterschied Beinlinge gegen Wickel bleibt offen; Lasttest NOT RUN.
Dateien: `tests/tools/bildki/wesen.py`, `tests/tools/godot/import_assets.py`, `godot/scripts/view/world_view.gd`, `godot/scripts/main.gd`, `godot/assets/figures/ember_stoker.*`, `FirstGame_ArtPack/gegner_2026-12/ember_stoker.*`.

### 25.12.2026 · Claude · Wald ohne Äste und Hügel, alle Zauber im Pool
Nutzer: Äste oben im Wald „nerven brutal“, Höhen nur am Übergang ins nächste Quadrat, alle Zauber in den Pool. Kronendach samt drei Modellen entfernt, Riesenbaum auf normale Höhe gebracht; neun ebene Quadrate auf zwei Höhen mit Böschung und Rampe statt Hügeln; der Stufenaufstieg zieht aus allen 128 Fähigkeiten statt nur aus den Hauptelementen ([[DECISIONS]]). Film vom Wald per Klick abgenommen (Nutzer 25.12., „Passt so“): Wurzelbögen und hohle Stämme bleiben.
Tests: Godot-Logik 2113 PASS, 0 FAIL, mit den drei neuen Welten zusammengeführt 2184 PASS, 0 FAIL (neu: alle 128 im Pool, ebene Quadrate, nichts ragt bis an die Kamera); `run.py import` und `vault_check.py` PASS; `qa` einmal (eine Schwelle neben dem Bossfeld, behoben); `visual-qa` einmal: Äste, Durchgang, Karten PASS, Stufe nicht erkennbar (danach erhöht), Fleck auf der Heldin hinter ausgedünnten Stämmen FAIL (älter, offen in [[Bugs & Ideen]]); Lasttest und Bot-Messung NOT RUN.
Dateien: `map_forest.gd`, `map_gen.gd`, `map_relief.gd`, `abilities.gd`, `sim.gd` (`godot/scripts/sim/`), `ability_tests.gd`, `relief_tests.gd`, `godot/assets/world/wald/`, `FirstGame_ArtPack/world3d/level1/` (`kronendach_a` bis `c`, `build_tiefe_wald.py`), Doku.

### 25.12.2026 · Claude · Weltregel WR5: Versunkener Tempel und Burg Nebelgrat neu
Versunkener Tempel: acht Inseln um eine Lagune, Dämme, klares Wasser über der ertrunkenen Stadt, Nachmittag bis Mondnacht. Burg: Höfe in drei Stufen über einem Wolkenmeer, überdachte Brücken, offener Rand, Morgen bis Nordlicht. Je drei Wahrzeichen und drei eigene Ideen ([[Godot-Fassung]] „Höhe und Tiefe der Welten“). Der Bild-Import packt nur noch geänderte Bilder und bricht nicht mehr nach 15 Minuten ab.
Tests: Godot-Logik 2206 PASS, 0 FAIL (mit Samurai, Stadtwächter und Grafik 1 bis 3 zusammengeführt); `run.py import` PASS; `vault_check.py` PASS; `visual-qa` und Lasttest siehe [[HANDOFF]]. Filme per Klick abgenommen (Nutzer 25.12.).
Dateien: `map_isles.gd`, `map_ridge.gd`, `map_gen.gd`, `map_relief.gd`, `world_map.gd` (`godot/scripts/sim/`), `lantern_view.gd`, `cloud_view.gd`, `depth_view.gd`, `stage_builder.gd`, `world_view.gd`, `world_change.gd`, `world_answer.gd` (`godot/scripts/view/`), `sea_water.gdshader`, `lantern_drift.gdshader`, `cloud_sea.gdshader`, `import_assets.py`, `run.py`, `FirstGame_ArtPack/world3d/level2/`, `nebelgrat/`, `relief_tests.gd`

### 25.12.2026 · Claude · Weltregel WR5: der Tempel neu, drei Terrassen über einer Zisterne
Drei Terrassen mit Treppen hinauf zum Boss, Stützmauern mit Fries und Vogelspeiern, Mauern und Tore unter türkisen Ziegeln, Wandelgänge, Zisterne unter Bodengittern und Einbrüchen, drei Wahrzeichen. Warmer Morgen statt Nacht; ein Regenschauer zieht durch den Run. Materialien der alten Teile vom Grafik-Chat (Grafik 1).
Tests: Godot-Logik zusammen mit den beiden nächsten Welten (Eintrag darüber); `vault_check.py` PASS; `visual-qa` und Lasttest siehe [[HANDOFF]]. Filme per Klick abgenommen (Nutzer 25.12.).
Dateien: `map_temple.gd`, `map_gen.gd`, `map_relief.gd` (`godot/scripts/sim/`), `rain_view.gd`, `depth_view.gd`, `stage_builder.gd`, `world_view.gd`, `world_change.gd`, `world_answer.gd` (`godot/scripts/view/`), `temple_water.gdshader`, `rain.gdshader`, `FirstGame_ArtPack/world3d/tempel/`, `relief_tests.gd`

### 25.12.2026 · Claude · Horde: am Anfang halb so viele Gegner
Nutzer: zu viele Monster, vor allem am Anfang; per Klick: Start 36 statt 72, bis Minute 30 auf 260. Nur die Grundmenge (`COUNTS`) geändert, Zahlen und Messung in [[Kampf & Begegnungen]] „Halbes Tempo und Trupps“.
Tests: Godot-Logik 2088 PASS, 0 FAIL (saubere Kopie des letzten Commits mit dieser Änderung, weil ein anderer Chat offene Änderungen am Wald im Ordner hatte); `vault_check.py` PASS; Lasttest und `visual-qa` NOT RUN (nur die Menge geändert).
Dateien: `godot/scripts/sim/population.gd`, `godot/tests/run_tests.gd`, `docs/Design/Kampf & Begegnungen.md`, `docs/Systeme/Godot-Fassung.md`, `docs/DECISIONS.md`, `docs/Bugs & Ideen.md`, `docs/HANDOFF.md`.

### 25.12.2026 · Claude · Goldener Stadtwächter fertig und im Spiel
Dritte Wüstenfigur, Bewegungen per Klick bestätigt, Gold auf Wunsch dunkler; Elite-Wache der goldenen Stadt statt der Schreinwächterin, Zahlen unverändert. Angriff aus dem Standbild gedreht ([[Bild-KI]]). Offenes: [[Bugs & Ideen]].
Tests: `run.py import` PASS, Godot-Logik 2075 PASS, 0 FAIL; `vault_check.py` PASS; `visual-qa` einmal: Boden, Größe zur Heldin, Kontrast, Freistellen, Ausholen und Schlag PASS, Schulter schräg vorn und seitlich FAIL (Lücke), behoben und von Claude an den Bildern nachgeprüft; die Beinfarbe von hinten FAIL (leicht, offen); die behobene Schulter im Spiel und Laufen der übrigen Richtungen im Spiel NOT RUN; Lasttest NOT RUN.
Dateien: `tests/tools/bildki/wesen.py`, `laufen.py`, `tests/tools/godot/import_assets.py`, `godot/scripts/view/world_view.gd`, `godot/assets/figures/golden_guard.*`, `FirstGame_ArtPack/gegner_2026-12/golden_guard.*`.

### 25.12.2026 · Claude · Grafik ohne neue Figuren: Relief, Feuer und Rauch, Leuchtspuren, Luft und Spiegelung
Auftrag „alles benutzen, alles verbessern, nur kostenlos“. Alle sechs Welten haben Relief und Glanz (Teil 1). Feuer, Rauch, Staub und Explosionen der Zauber, Bosse und Fackeln sind bewegte Bildfolgen aus Blender, dazu Leuchtspuren hinter Geschossen und Klingen (Teil 2). Dünner Bodennebel mit Licht darin, Spiegelungen in Glas und Wasser, feinere Bodenbilder auf Entfernung (Teil 3; Nebel und Spiegelung nur auf „Hoch“). Verworfen: Kontaktschatten und die Spiegelung der Engine ([[DECISIONS]]).
Tests: Godot-Logik 2075 PASS, 0 FAIL; `run.py import` und `vault_check.py` PASS; `qa` ohne belegte Fehler; `visual-qa`: Heldin, Gefahren, Boden PASS, Spiegelbilder unter Feuerbällen FAIL, behoben und von Claude am Bild nachgeprüft, Bosse NOT RUN; Lasttest FAIL wie davor (Arkanistin im Wald 44 Bilder je Sekunde, alter Stand 43 bis 45; Wüste aus Glas 62 statt 65), nebenbei liefen andere Chats. Film per Klick abgenommen, Hochladen trotz Lasttest erlaubt (Nutzer 25.12.).
Dateien: `fx_matter.gd`, `fx_trail.gd`, `fx_bodies.gd`, `fx_shapes.gd`, `fx_abilities.gd`, `fx_kit.gd`, `fx.gd` (`godot/scripts/fx/`), `air_view.gd`, `boss_view.gd`, `stage_builder.gd`, `world_view.gd`, `world_answer.gd` (`godot/scripts/view/`), Shader, `project.godot`, `tests/tools/vfx/`, `tests/tools/world3d/relief.py`, `import_assets.py`, `build_fx_textures.py`

### 25.12.2026 · Claude · Lebendige Samurai (nur sie)
Aus ihren fertigen Bildern gerechnet, nichts neu gemalt: Beine laufen unter dem Hieb weiter, sie atmet, Haar und Umhang schwingen, sie lehnt sich in den Lauf, Licht folgt ihrer Form, sie wirft einen echten Schatten ([[Visuelles Leitbild & Animation]] 4.7). Nebenbei behoben: blaue Füße der Samurai auf trockenem Boden. Film am 25.12. vom Nutzer bestätigt („Passt so“).
Tests: `run.py import` PASS, Godot-Logik 2088 PASS, 0 FAIL, `vault_check.py` PASS; `qa` einmal (zwei kleine Fehler behoben: Pause, Laufen gegen eine Wand); `visual-qa` einmal: Bewegung, Gesicht, Atmen, Größe PASS, Naht an der Hüfte, Schatten und Helligkeit FAIL, alle drei behoben und von Claude nachgemessen (2560 Paare aus Hieb und Laufbild ohne lose Teile, Umhang im Mittel 0,99 bis 1,04 so hell wie vorher); Lasttest NOT RUN.
Dateien: `living_hero.gd` (neu), `world_view.gd`, `figure_batch.gd`, `figure_pages.gd`, `main.gd`, Shader `figure_living*`, `figure_shadow`, `figure_ghost*`, `figure.gdshaderinc`, `tests/tools/godot/build_living.py` (neu), `living_tests.gd` (neu), `godot/assets/figures/samurai_*`.

### 25.12.2026 · Claude · Spielfenster nur noch auf dem Laptop
Aufnahmen, Filme und Lasttest öffnen ihr Fenster auf dem Laptop statt kurz auf dem Samsung (Nutzer, für alle Chats; Regel in `AGENTS.md` „Starten und Testen“). Mit echten Fenstern gemessen: 0 Pixel auf dem Samsung, auch mit dem echten Spiel.
Tests: `vault_check.py` PASS; Godot-Logik NOT RUN (kein GDScript geändert). Dateien: `tests/tools/godot/screens.py` (neu), `run.py`.

### 25.12.2026 · Claude · Weltregel WR5: der Wald neu, mit Höhe und Schlucht
Baustein Höhe fürs Auge (Höhenfeld unter Figuren, Teilen und Effekten; der Kampf rechnet flach). Wald: Hügel, Schlucht mit leuchtendem Bach, Stammbrücken, hohle Stämme, Kronendach, drei Wahrzeichen, Wandel bis zum Morgen. Alle Pflanzen, Rinde, Stein und Boden neu gemalt statt grober Pixel, helleres Mondlicht. Eigene Ideen: Lichtkarpfen, begehbare hohle Stämme, Lichter aus der Schlucht.
Tests: Godot-Logik 2121 PASS, 0 FAIL; `vault_check.py` PASS; `visual-qa` und Lasttest NOT RUN (kommen am Ende des Auftrags). Abnahme offen.
Dateien: `map_relief.gd`, `map_forest.gd`, `map_gen.gd`, `world_map.gd` (`godot/scripts/sim/`), `depth_view.gd`, `stage_builder.gd`, `world_view.gd`, `world_change.gd`, `world_answer.gd` (`godot/scripts/view/`), Shader, `import_assets.py`, `build_kit.py`, `FirstGame_ArtPack/world3d/level1/`, `relief_tests.gd`
