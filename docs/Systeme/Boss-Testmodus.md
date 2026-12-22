---
tags: [system, bosse]
updated: 2026-12-22
---
# Boss-Testmodus

## Zweck
Entwicklermenü „Testmodus“ im Hauptmenü (bis 25.11. „Boss testen“). Vier Modi, umschaltbar in der ersten Zeile: Bosskampf, freie Szene, Run ab Minute X, Testraum.

**Godot-Fassung (K81 Paket 6 Teil 5a, 22.12.2026):** Bosskampf, freie Szene und Lauf ab Minute X mit den Regeln und Zahlen dieser Notiz in `godot/scripts/ui/test_menu.gd`; Klassen Samurai, Arkanistin, zufällig; der Bosskampf im Versunkenen Tempel wie `-- boss=`; Talente „automatisch“ im Lauf ab Minute X nach dem Akt der Minute (das Talentnetz K80 hängt am Konto). Seit Teil 5b (22.12.2026) auch der **Testraum** nach dem Abschnitt „Testraum“ unten (`godot/scripts/sim/test_room.gd`, `ui/test_room_ui.gd`, `view/dummy_view.gd`). Abweichungen ([[DECISIONS]] 22.12.): die Uhr läuft weiter, nur die Stärke der Gegner bleibt die der Minute; die Puppe ist ein Bosskörper der Horde mit einer Million Leben (unter der Hälfte wieder voll), Frost friert sie nicht ein, Stoß und Zug bewegen sie nicht; rufbar sind Skelettkrieger, -späher, -wache und Elite-Krieger; der Raum spielt auf dem Grundriss der Welt; DPS unter ihren Füßen. Einzelheiten: [[Godot-Fassung]].

## Wichtige Dateien
- `scripts/boss_test_mode`:
  - **Bosskampf:** Boss oder Zufallsboss, Minute, Klasse, Build, Schwierigkeit, Einzelangriff, Seed; Direktstart „Drache / Minute 30 / alle neun“ (seit 28.11.: neun Fähigkeiten hat nur der dritte Hauptboss).
    - Die Spielminute bestimmt wie im Run die Stufe: bis Minute 19 drei, Minute 20–29 sechs, Minute 30 neun Fähigkeiten (`boss_v2_schedule_count`). Auswählbar sind auch alle drei Minibosse.
    - `boss_test_start(…, _unlock)` und das Szenario-Feld `unlock` (3, 6, 9) legen die Stufe unabhängig von der Minute fest.
    - **Welt (seit 09.12. nur 3D):** Jeder Boss ohne eigene Welt startet in Level 1, dem 3D-Wald (`boss_test_level`). Läuft schon ein Lauf in derselben Welt und ist kein Tor geschlossen, beginnt der Test sofort im selben Raum (`boss_test_pending_start`, synchron); sonst über `level_enter`.
    - **Fünf Endbosse aus K64 (14.12.).** Die Auswahl lädt über `court_level` den konkreten Kampagnenindex, auch wenn mehrere Level die Waldkarte teilen. `court_test_place` stellt beide Figuren in den Bossbereich. Bei Minute 30 stehen alle neun Angriffe einzeln und als geschriebener Kampf zur Wahl.
    - **Bosse mit eigener Welt (seit 07.12.):** Die Hydra (`world:"schrein"` im Katalog) startet über `boss_test_level` im Versunkenen Tempel in 3D; nach dem Spawn stellt `hydra_test_place` den Helden vor das Becken. Der Zufallsboss wählt keinen Boss mit `order_only`.
  - **Freie Szene** (seit 25.11.): Level, Spielminute (0–30), Klasse, Build (leer, ausgewogen, zufällig), ein zusätzlicher Zauber auf Stufe 1/3/5/7/9, volle Ausrüstung (magisch, selten, episch), Gegner normal oder keine. Ohne geplante Bosse. Funktionen `scene_test_start`, `scene_test_pending_start`, `scene_test_spells`.
- Tasten im Test:
  - F1 Unverwundbarkeit, F2 Heilen, F3 Phase, F4 Boss-HP 25 %, F5 Attacke
  - F6 Attacke wechseln, F7 Aufholattacke, F8 +5 Talentpunkte, F9 Testgegenstand, F10 Körperboxen
  - In der freien Szene gelten F1, F2, F8, F9, F10.
  - **Weltverlauf des Walds (seit 27.11.):** Freie Szene mit Level Wald und Spielminute 25 startet den Übergang sofort, Spielminute 30 schaltet zusätzlich den Endboss frei. Im laufenden Test: F11 springt auf Minute 25 (Wald schließt sich), F12 auf Minute 30 (Endboss erwacht beim Betreten des Hofs).
- Schalter: `#macro BOSS_TEST_MENU_ENABLED true`.

- Seit 26.11. nutzt auch das [[Review-Center]] diese Start-Pipeline (`boss_test_pending_start` → `review_after_start`). Test- und Review-Sitzungen lesen und schreiben keine Talente mehr (`dev_session_active`).

- F10 zeigt die Trefferflächen von Boss und Spieler; der Waffen-Ankerpunkt ist am 29.11. mit den alten Figuren entfallen ([[Charaktergrafik]]).

- **Seit 28.11.:** Testbuild mit drei aktiven und drei passiven Fähigkeiten (Feuerball, Kettenblitz, Sonnenurteil; Erneuerung, Splitterschild, Hirschgeist) und umgerechneten Stufen (`boss_test_preset`: Level 9/17/27/37/45/52, Wahlen 10/20/28/40/50/56 für Minute 5 bis 30; Faktor 59/113). Im Testmodus wirkt man wie im Spiel per Taste.
- **Run ab Minute X (seit 28.11., Nutzerauftrag):** dritter Modus des Testmenüs. Regler für die Startminute (0 bis 29; Maus ziehen oder Links / Rechts), Level, Klasse, Build, Talente (automatisch verteilt oder selbst), Ausrüstung (passend zur Minute oder fest). Es startet ein normaler Run zu dieser Zeit (`run_test_start`, `run_test_apply`, `boss_test_run`): Bossplätze vor der Startminute gelten als besiegt, Zeitplan und Weltverlauf laufen normal weiter (der Wald wartet auf den Miniboss der Minute 25), Gegnerstärke nach der Zeit. Die Figur hat Stufe und Fähigkeiten nach `boss_test_preset` (zwischen den Stützpunkten interpoliert), Talentpunkte für Stufen und Bosse, Level-ups laufen weiter. Elementarpartikel sind der Testbestand; der echte Spielstand wird nicht berührt. Annahmen: Ausrüstungsstufe je Minute (`run_test_gear`: keine bis Minute 5, magisch bis 13, selten bis 21, danach episch) ist nicht gemessen.


## Seit 01.12.2026
- **Neustart:** „Neues Spiel“ in der Pause und „Neustart“ nach dem Ende starten denselben Test erneut (`test_restart`, `test_restart_remember`, `global.test_restart_request`).
- **Talent-Voreinstellungen** in allen drei Modi (`boss_test_talent_label`, `talent_test_preset`): Keine, Akt 1, Akt 2, Akt 3, Alle (Standard in Boss- und Szenentest); im Run-Modus zusätzlich automatisch verteilt.
- **Direktstart Waldwandel** im Run-Modus: `run_test_start(s, 10)` beginnt zehn Sekunden vor Minute 25 (`lead`).
- **Elemente im Testmodus** unbegrenzt und bekannt (`element_unlimited`, `element_seen`, [[Elemente]]).

## Testraum (seit 02.12.2026, Nutzerauftrag)
„Ein Testraum, in dem ich alles testen kann: eine Puppe wie die Trainingspuppe in WoW, unendlich skillen, Level hoch und runter, Monster spawnen.“
- **Start:** Testmenü, Modus „Testraum“: Level, Spielminute (0–30 in Fünferschritten), Klasse. Startet als freie Szene ohne Aufbau, ohne Gegner (`troom_start` → `scene_test_pending_start` → `troom_setup`).
- **Die Welt steht still:** Die Spielminute bleibt fest, keine Horde, keine geplanten Bosse, kein Tempel, kein Waldwandel (`troom_step`, `dwp_level_enabled`).
- **Trainingspuppe:** Strohpuppe neben der Figur (Typ `ObjectMonster` mit `troom_dummy`), stirbt nie (auch nicht mit „Jeder Treffer tötet“), greift nicht an, bleibt stehen. Sie zeigt den Schaden je Sekunde über ihr; die Schadensbox rechts zeigt Schaden je Sekunde über 5 s, Gesamtschaden mit Zeit und den größten Treffer (`troom_dummy_step`, `troom_dps`).
- **Testmenü (Taste P, am Controller View; das Spiel pausiert):**
  - Puppe aufstellen oder entfernen, Zähler zurücksetzen.
  - Figur: Stufe −1 / +1 / +10, +10 und +100 Talentpunkte (Testpunkte, beliebig oft), Talente zurücksetzen, Talentfenster öffnen, heilen, unverwundbar, jeder Treffer tötet, Ausrüstung magisch / selten / legendär (je Klick ein Teil) oder ablegen.
  - Spielminute −5 / −1 / +1 / +5: Stärke der gerufenen Monster (gleiche Faktoren wie der Run).
  - Fähigkeiten: seit 17.12. in der Liste am linken Rand (unten); bis dahin eine Spalte im Testmenü mit −, + und „9“ je Fähigkeit des Angebots. Die übrigen zwei Spalten stehen seitdem in der Mitte.
  - Monster: Skelettkrieger, -späher, -wache, Waldfee, Waldschlange, Irrwisch (auch Elite), Elite-Krieger; Anzahl in Zehnern (seit 05.12., Nutzer: 1, 10, 20 … 100; „-“ und „+“ am Feld, das Feld selbst läuft nach 100 wieder auf 1; `troom_count_step`); alle entfernen. Die Puppe zeigt Zauberzustände am ganzen Körper wie jeder Gegner (`rx_status_color`). Einen echten Stufenaufstieg mit Karten gibt der Knopf über dem Testhilfen-Knopf ([[UI, HUD & Menüs]]).
  - Bosse: die fünf aus K64 ([[Bosse]]), drei Minibosse, Sumpfbehemoth, Zwillingshexen, Drache (alle neun Fähigkeiten, Ultimate-Kampf), Hydra (seit 07.12., nur im Versunkenen Tempel, sonst ein Hinweis); ein neuer ersetzt den alten; Boss entfernen.
- **Aussehen seit 18.12.2026 (K75 Paket 5):** Testmodus-Menü (`boss_test_menu_draw`) vor dem Szenenbild des Titels mit Zeilen aus `mv3_panel`, Testraum-Menü, Schadensbox und Liste (`troom_draw_gui`, `troom_list_draw`) in den dunklen Flächen und Farben von Konzept C ([[UI, HUD & Menüs]]).
- **Liste aller 120 Fähigkeiten (seit 17.12.2026, Nutzer: „Testraum mit Liste aller 120 Fähigkeiten“):** schmale Liste am linken Rand, solange das Spiel läuft; Taste L blendet sie aus und ein. Je Zeile die Bildnummer 001–120 wie auf Codex' Bildbögen (`troom_book`: erst die 20 festen Nummern, dann Form für Form mit ihren sieben Fassungen; die Docs-Suite prüft die 20 gegen `record_scene.py`), Symbol und Name, bei Passiven „passiv“, auf einem Platz dessen Nummer.
  - Klick: auf Platz 1 der eigenen Gruppe (aktiv oder passiv). Ziehen nach rechts: auf Platz 1, 2 oder 3 der Leiste; die passenden Plätze leuchten mit ihrer Nummer, die anderen sind abgedunkelt; Passive nur auf passive Plätze. Ziehen nach oben oder unten und das Mausrad scrollen.
  - Die Leiste hat keine Lücken: Ein leerer Platz 3 nimmt die Fähigkeit auf dem ersten freien Platz (mit Hinweis). Je Form nur eine Fassung wie im Spiel: Eine zweite nimmt die erste von ihrem Platz (mit Hinweis).
  - Unten: Rang 1–9 für den gewählten Platz, wirkt sofort und gilt auch für neu gelegte; ein Klick auf einen Platz der Leiste wählt ihn (Vorgabe Platz 1, blauer Rahmen), ein Ablegen per Ziehen ebenso. A/B je Wahlrang 3, 6, 9 (seit K72 für jede Fähigkeit: die eigenen Wahlränge der 20, sonst die der Form); neu gelegte beginnen mit A. Knopf „Plätze leeren“. Knopf „Fusion“ (seit 18.12., K72): Der gewählte aktive Platz verschmilzt mit dem ersten anderen aktiven, dessen Element mit seinem reagiert; beide auf Rang 9, die Fusion auf Rang 9 mit Wahl A/A/A, A/B schaltet dann die Wahlränge der Fusion (`troom_list_fuse`, `troom_fusion_key`; ein Platz, der die Leiste verlässt, löst seine Fusion, `troom_unfuse`). Oben groß Nummer, Rang und Wahlränge des gewählten Platzes.
  - Fähigkeiten entstehen wie im Spiel mit Form und Element (`fm_entry_init`); was eine entfernte Fähigkeit in der Welt gelassen hat (Wesen), geht mit. Klicks auf Liste und Plätze bewegen den Helden nicht (`hud_click_hit`). Nicht per Controller. Funktionen `troom_list_*`, gezeichnet in `hud_draw` über der Leiste.
- **Dateien:** `scripts/test_room` (`troom_*`); Haken in `hud` (Liste zeichnen, Klicks), `boss_test_mode` (Modus „room“, Neustart, Ende), `ObjectController` Step und Draw GUI, `ObjectMonster` Step und Draw, `world_progression`, `spell` (Ein-Treffer-Hilfe schont die Puppe).
- **Tests:** Feature-Suite, 35 Prüfungen beim Helden (Aufbau, Puppe, Stufe, Punkte, Ausrüstung, Minute, Monster, Bosse, Menü mit Klick, Ende; seit 17.12. 17 zur Liste: 120 Nummern, Klick, Ziehen, abgelehnt, Lücke, gleiche Form, Rang, Platz wählen, A/B, Scrollen, Taste L, Leeren, der Held bleibt stehen), Bilder `world-test-room`, `test-room-hud`, `test-room-menu`, `hud-test-room-list` (Ziehen auf Platz 2).

- **Level des Kampfs (seit K66, 14.12.2026):** `boss_test_start` nimmt ein Level als letzten Wert (`_level`), der Neustart gibt es weiter. Die Szenenaufnahme `record_scene.py boss --boss X --level n` zeigt den Boss mit n > 0 in Level n, sonst in seinem eigenen Level (`boss_test_level`).

## Abhängigkeiten
[[Bosse]] · [[Talente]] · [[Ausrüstung]] · [[Zauber & Passiva]] · [[UI, HUD & Menüs]]

## Bekannte Probleme
- Der Menüpunkt ist auch in normalen Builds sichtbar, solange das Makro auf `true` steht.
- Testraum: Monster greifen die Figur an wie im Spiel; „Unverwundbar“ im Testmenü schützt. Die Puppe zählt nur Schaden, den sie selbst nimmt (Flächen, die mehrere Ziele treffen, zählen je Ziel).
- Die Build-Voreinstellungen (`boss_test_preset`) sind **seit 26.11. auf die gemessene Bot-Progression kalibriert** (Nutzerfreigabe). Level 17/33/51/70/87/100 und `decisions` 19/38/53/77/95/108 für Minute 5/10/15/20/25/30. Es sind Bot-Werte; sobald echte Läufe vorliegen (`progression_audit`), mit ihnen gegenprüfen.
- **Messung 26.11.** (`QA/tools/analyze_levels.py`; 1080 Bot-Läufe vom 24.11. und 108 Läufe mit aktuellem Code; nur Läufe, die den Zeitpunkt erreichen, daher wenige Fälle ab Minute 15):

  | Minute | Level gemessen (Median alt / neu) | Preset bis 26.11. | **Vorschlag Level (umgesetzt)** | Zauberstufen gemessen | Preset `decisions` bis 26.11. | **Vorschlag `decisions` (umgesetzt)** |
  |---|---|---|---|---|---|---|
  | 5 | 18 / 17 | 13 | **17** | ≈19 | 15 | **19** |
  | 10 | 34 / 33 | 23 | **33** | ≈38 | 26 | **38** |
  | 15 | 52 / 52 | 36 | **51** | ≈55 | 40 | **53** |
  | 20 | 71 / 69 | 84 | **70** | ≈79 | 96 | **77** |
  | 25 | 90 / 86 | 94 | **87** | – | 104 | **95** |
  | 30 | 100 / 102 | 102 | **100** | – | 108 | **108** |

  - Klassen: Schwertmeister und Arkanistin liegen gleichauf, der Waldläufer deutlich darunter (Minute 5: 12–14, Minute 10: 20–26). Anfänger-Bots erreichen Minute 5 praktisch nie.
  - Ausrüstung und Talente der Bots: um Minute 5–7 etwa 4 Gegenstände und 4 Talentpunkte, um Minute 10–12 etwa 11 und 10, um Minute 15–17 etwa 13 und 14. Vorschlag für Testcharaktere: ab Minute 10 alle sechs Plätze belegt, Talentpunkte ≈ 0,9 je Minute.
  - **Umgesetzt am 26.11.** (Nutzerfreigabe, Folgeauftrag Teil C, Punkt 11): die Vorschlagsspalten Level und `decisions`. Der Zusatzvorschlag zu Ausrüstung und Talenten der Testfiguren ist nicht umgesetzt. Das Review-Center übernimmt die neuen Werte automatisch, weil es dieselbe Tabelle liest.
