---
tags: [system, ablauf]
updated: 2026-12-19
---
# Spielablauf & Zustände

## Zweck
Zentrale Schleife und Spielzustände. Sie legt fest, was in welchem Frame läuft und wann pausiert wird.

## Wichtige Dateien
- `rooms/RoomMenu` ist der Startraum. Danach geht es in `RoomWorld3D`, den Raum aller Level (`level_room`).
- `objects/ObjectController/Step_0.gml` steuert die Reihenfolge pro Frame:
  1. Testmodus (`boss_test_pending_start` startet Bosskampf oder „Freie Szene“, `boss_test_tick`; siehe [[Boss-Testmodus]])
  2. Charakterbildschirm (`talent_menu_step`)
  3. Pause, Level-up und Truhenwahl
  4. `boss_world_step`
  5. HUD, Effekte, Zauber, Ausrüstung
  6. `apply_passives`, Level-up-Prüfung, automatische Zauber
- `objects/ObjectController/Draw_73.gml` zeichnet nach dem Licht: Zauber, Bossgefahren, Beute. `Draw_64.gml` zeichnet die GUI-Modals.
- **Texturen vorladen** (Nutzerentscheidung 26.11.: im Menü verteilt laden, `scripts/render_pipeline`):
  - `texture_warmup_step` läuft im Hauptmenü (`ObjectMainMenu/Step_0`) und entpackt alle 8 Bilder eine Seite der Gruppen `Default`, `Equipment` und seit K75 `UI` (Teile der Oberfläche).
  - `texture_warmup_finish` (`ObjectController/Create_0`) lädt beim Run-Start den Rest nach (Log `TEXTURE_PREFETCH ms … pages n of m`), seit K75 auch die Schriften der Oberfläche (`uk_fonts_load`; ihr erster Gebrauch kostete beim ersten Stufenaufstieg rund 300 ms).
  - Gemessen: alle Seiten nach 161 Menübildern. Beim Run-Start 0 ms statt 5,1 s, im Kampf kein Entpacken mehr. Das längste Menübild dauert etwa 0,55 s, das Menü ruckelt also in den ersten Sekunden spürbar.
  - Die Levelgruppen lädt `level_world_create`. Vorher entpackte GameMaker die bz2-Seiten erst beim ersten Gebrauch mitten im Kampf, mit Einzelbildern bis etwa 350 ms. Die Levelgruppen `Level_Swamp` und `Level_Ashfrost` lädt `level_world_create`.
- `scripts/reset_round`: setzt alles für einen neuen Run zurück (Klassenwerte, Talente, Ausrüstung, Bosse, Level-Schwierigkeit; seit K73 Etage und Ereignisse, `mev_reset`).
- `objects/ObjectRender` (persistent, vom Hauptmenü erzeugt): Raumstart setzt Ansicht und GUI-Größe, Post-Draw gibt die Welt-Surface pixelgenau aus ([[Rendering & Pixelraster]]).
- Globale Zustände: `global.game_paused`, `normal_pause_active`, `levelup_active`, `chest_collected`, `talent_menu_active`, `game_over`, `round_active`.
- **Kurzstopp (seit 19.12.2026, K76):** `global.gf_freeze_until` hält die Welt höchstens 60 ms an, ohne Pause und ohne HUD-Wechsel ([[Spielgefühl]]).
- **Level-Ende (seit 27.11., nur Wald):** `dwp_level_complete` setzt `global.level_complete` und nutzt den Game-Over-Pfad (`round_menu_draw` zeigt „WALD BEZWUNGEN“ mit Zeit, Gegnern und Bossen; Auswahl Neustart oder Hauptmenü). `reset_round` setzt den Weltverlauf zurück (`dwp_reset`).


## Drei Leben (seit 01.12.2026, `scripts/run_lives`)
- `run_life_lost` (aus `player_receive_damage` beim tödlichen Treffer): Mit einem Leben übrig endet der Lauf nicht; Spielstand, Partikel und Talentpunkte werden geschrieben, die Pause öffnet sich auf dem Reiter Talente (`run_life_banner` im Kopf der Pause; verteilen kann man dort seit K60 auch sonst jederzeit). **Todesanzeige (seit 09.12.):** `player_receive_damage` führt mit dem Namen des Angriffs (`_src`) die letzten Treffer (`hurt_log_add`, `global.hurt_log`), beim tödlichen merkt `hurt_lethal_note` ihn samt den Treffern der zwei Sekunden davor (`global.hurt_lethal`, dazu eine Zeile `[death]` mit Aufrufstapel in der Ausgabe); `hurt_lethal_text` steht unter dem Kopf der Pause und auf der Endkarte, dort mit den verlorenen Leben (`run_deaths_total`) und dem Anteil an den Lebenspunkten („% der Lebenspunkte“). Gefahrenflächen nennt `hurt_hazard_name` (seit 10.12.) auf Deutsch: den Boss, beim Drachen mit dem Namen des Angriffs (`dragon_pattern_label`), Eliten, Waldfee und Irrwisch. Ist die Zeile für die Endkarte zu lang, rücken die verlorenen Leben in eine zweite Zeile, dann entfallen die Treffer davor, zuletzt nimmt sie den kleinen Schnitt der Schrift. `reset_round` leert beides.
- `run_life_resume_step` (aus dem `ObjectController` Step, erster Schritt nach der Pause): volles Leben, 3 s Schutz (`guard_time`), normale Gegner im Umkreis von 300 px verschwinden ohne Beute, Geschosse und Bossgefahren enden, jeder Boss hat wieder volles Leben und beginnt in Phase 1; bei der Hydra enden auch ihre geplanten Treffer und Angriffskörper, die Arena hat wieder ihre volle Größe und drei Köpfe (`hydra_reset`, seit 08.12.; die Halle bleibt geschlossen).
- Zustand `global.run_lives`, `global.life_pending`, `global.run_deaths`; zurückgesetzt in `reset_round` (`run_lives_reset`). Ein neues Leben leert seit 10.12. auch den Kugelhagel (`bp_reset`, [[Kugelhagel]]). Nicht im Altmodus und nicht in Review-Szenarien. Anzeige: `run_lives_hud`.

## Abhängigkeiten
[[Spieler & Bewegung]] · [[UI, HUD & Menüs]] · [[Bosse]] · [[Zauber & Passiva]] · [[Talente]] · [[Ausrüstung]] · [[Rendering & Pixelraster]] · [[Boss-Testmodus]]

## Bekannte Probleme
- Die Pause hängt an vielen Flags. Neue Modals müssen sie konsequent setzen und zurücksetzen (siehe `talent_menu_open/close`).
