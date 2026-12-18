---
tags: [system, ui, progression, speichern]
updated: 2026-12-18
---
# Spielstände & Titelmenü

## Zweck
Drei Spielstände mit automatischem Speichern, die Erfahrung des Spielstands (Kontostufe, ein Talentpunkt je Stufe), der gespeicherte Lauf zum Fortsetzen (seit K74), der Abschluss eines Laufs mit Gutschrift und das Titelmenü im Stil der Spielmenüs samt Ladebildschirm. Seit 30.11. (Nutzerentscheidungen, Soll in [[Progression & Builds]] „Gesamtplan“ und [[Leitbild]] „Kampagne als Spielstand“).

## Wichtige Dateien
- `scripts/savegame/savegame.gml`:
  - Regeln: `savegame_config` (Erfahrung je Kontostufe: 1500 + 400 je weitere Stufe, Speichertakt 20 s; erste Werte), `SAVE_SLOTS` 3.
  - Zustand `global.save` (`savegame_state`): Platz, Erfahrung, Läufe, Spielzeit, Testpunkte (`bonus`), übernommene Altpunkte (`legacy`), offener Lauf.
  - Dateien je Platz im Speicherordner des Spiels: `firstgame_slot<N>.ini` (Konto), `firstgame_slot<N>_talents.ini`, `firstgame_slot<N>_elements.ini` (Elementarkonto, seit K59 auch die gekauften Versionen der großen Knoten; mit K54 entfallen, seit K57 wieder: `element_load` beim Wählen des Platzes, `element_save` am Lauf-Ende, beim Tod, beim Sieg und in `savegame_flush`, [[Elemente]]), `firstgame_slot<N>_gear_<klasse>.json` (Ausrüstung je Klasse, [[Ausrüstung]]) (`savegame_file`, `savegame_talent_file`, `savegame_element_file`, `savegame_gear_file`).
  - Stufe und Punkte: `savegame_level_total`, `savegame_level_of`, `savegame_progress`, `savegame_points_total`.
  - Laden und Wechseln: `savegame_select` (leerer Platz = neues Spiel), `savegame_peek` (Anzeige im Titel), `savegame_delete` (nur aus dem Titel nach Bestätigung), `savegame_adopt_old` (die Stände von vor den Plätzen werden einmalig Platz 1; die Originaldateien bleiben liegen).
  - Im Lauf: `savegame_xp_add` (aus `ObjectElementParticle` beim Aufsammeln), `savegame_step` (schreibt alle 20 s, wenn sich etwas geändert hat; aus `ObjectController` Step).
  - Lauf-Ende: `savegame_run_begin` (aus `reset_round`), `savegame_run_end(reason)` (Tod, Sieg, Abbruch, Neustart, Fenster zu, seit K74 `suspend`: der Lauf bleibt gespeichert und zählt noch nicht), `savegame_flush` (Game-End-Ereignis `ObjectController/Other_3`: hält den Lauf fest, wo das geht). Ein Reset ohne Spielzeit und ohne Erfahrung zählt nicht als Lauf. Jedes Ende außer `suspend` löscht den gespeicherten Lauf.
- `scripts/run_resume/run_resume.gml` (seit K74, 18.12.2026, Nutzer 17.12.): der gespeicherte Lauf.
  - Datei je Platz `firstgame_slot<N>_run.json` (`run_resume_file`); Testkopien halten ihn im Speicher (`global.rr_mem`). Testmodus, Testraum und Review speichern keinen Lauf (`run_resume_allowed`).
  - Inhalt (`run_resume_write`): Klasse, Level, Zeit, Spielerstufe und Erfahrung, Fähigkeiten mit Rängen und Wahlrängen, Reaktionen und Fusionen, Elemente des Laufs samt Kugeln, Leben, getroffene Bosse, Saat und Etage der Karte, Fundorte, Aufgaben, Ereignisse, Kills, Schadensmesser, Lebensanteil. Nicht gespeichert: die Horde, Dinge am Boden, ein laufender Kampf (Boss und Arena beginnen neu), die Wahl einer Truhe. Eine offene Stufenwahl kommt nach dem Fortsetzen wieder.
  - Geschrieben alle 20 s im Lauf (`run_resume_step` aus `savegame_step`, nicht in Pause oder Wahl) und beim Verlassen (`run_resume_suspend` aus `round_end_to_title` und `savegame_flush`).
  - Fortsetzen: `run_resume_start` (Titel) setzt Klasse und Level und wechselt den Raum; `run_resume_early` (ObjectController Create, vor `w3_room_start`) setzt Saat, Etage und Zeit, damit dieselbe Karte entsteht; `run_resume_apply` (erster Step) setzt den Rest. Gefundene, nicht geöffnete Truhen und nicht besiegte Wachen werden neu entdeckt.
  - `run_resume_read` hält die gelesene Fassung (der Titel fragt jedes Bild), `run_resume_forget`, `run_resume_delete`, `run_resume_info` (Zeile im Titel).
  - Tests starten einen neuen Lauf mit dem ersten Eintrag der Hauptliste (`menu_activate(0)`). Da ein Fall, der zum Titel zurückkehrt, seinen Lauf speichert, verwerfen sie vorher mit `run_resume_delete` (Harnesses `world`, `feature`, `scene`, `visual`, `ui_shot`, `boss_v2`, `level`).
  - Abschlussbild: `run_end_step`, `run_end_draw` (Karte über dem Game-Over-Menü: Partikel fliegen in die Kristalle, Erfahrungsleiste, gewonnene Talentpunkte, nach einem Tod seit 09.12. rechts oben der tödliche Treffer und die verlorenen Leben; Klick überspringt). Platzhalter-Optik.
    - Seit K70 (17.12.) steht rechts neben den Knöpfen der Schadensmesser des Laufs mit seinen drei Seiten (`run_end_meter_rect`, [[UI, HUD & Menüs]] `scripts/damage_meter`).
  - Testhilfe: `savegame_bonus` (Testpunkte geben oder zurücknehmen, Titel-Talentbildschirm).
- `scripts/title_menu/title_menu.gml` (läuft in `ObjectMainMenu`, Step und Draw rufen nur `title_step` / `title_draw`):
  - Modi über `menu_mode`: `splash` (Ladebildschirm, entpackt die Texturseiten zügig, mindestens 1,2 s), `slots`, `main`, `characters`, `levels`, `talents`, `settings`, seit K74 `new_confirm` (Rückfrage vor einem neuen Spiel, solange ein Lauf gespeichert ist) und `credits` („Musik und Lizenzen“, `title_credits_step/draw`); Testmodus und Review-Center behalten ihre Bildschirme. **Seit 18.12.2026 nach Konzept C (K75)** mit dem Baukasten `scripts/ui_kit` gezeichnet (`title_draw` → je Modus `title_*_draw` zwischen `uk_begin`/`uk_end`): hinter allen Bildschirmen das Szenenbild `spr_uk_title`, langsam treibend und links abgedunkelt (`title_scene_draw`), Überschrift mit Bernsteinstrich (`title_head`), Tasten unten (`title_hints`, `title_back_hint`). Hauptliste groß links (`title_main_rows`, `title_main_draw`, Review-Zahl als Chip), Spielstände als drei Karten (`title_slot_rect`, `title_slots_draw`), Klassen als Liste mit großer Figurenkarte (`title_class_rows`, `title_classes_draw`), Level als Akte mit Detailkarte und Vorschaubild (`title_level_rect`, `title_levels_draw`), Einstellungen, Rückfrage und Abspann als Zeilen (`title_list_rows`, `title_list_draw`, `title_credits_draw` samt Schriften und ihrer Lizenz). Die Eingabe nimmt die gezeichneten Rechtecke in Bildpunkten des Baukastens (`uk_in`). Die Kontokarte im Hauptmenü (`title_account_draw`) zeigt Spielstand, Läufe, Spielzeit, Kontostufe mit Erfahrung und den Bestand je Element. Der Ladebildschirm lädt nebenbei die Schriften der Oberfläche (`uk_fonts_load`). Die Talente im Titel bleiben bis Paket 4 im alten Stil.
  - Charakterkarte (seit 14.12., K65): Links/Rechts oder ein Klick auf die Zeile „Optik“ wechselt die Optik der markierten Klasse (`title_look_rect`, `player_look_set`); das Bild zeigt die gewählte Optik ([[Charaktergrafik]]).
  - `title_start_mode` (Splash einmal je Programmstart im echten Spiel), `title_main_index` (Eintrag über den Anfang seiner Beschriftung finden), `title_note` (kurze Meldung, z. B. „Lauf gutgeschrieben“).
  - Zufall je Programmstart (seit 06.12.2026, [[DECISIONS]]): Beim Laden des Skripts ruft das echte Projekt `randomize()` auf (`game_project_name=="FirstGame"`). Testkopien und Simulationen heißen anders und behalten die feste Zufallsfolge von GameMaker.
  - Talente im Titel: `title_talents_open/class/close/step/draw` nutzen `talent_map_step` / `talent_map_draw` aus `scripts/talent_v3`; Reiter je Klasse. Testpunkte stehen seit 01.12. in der Werte-Spalte des Talentfensters (`talent_test_points`, Entwicklungs-Builds).
  - Talentbaum-Entwurf (seit 01.12., Entwicklungs-Builds): Eintrag „Talentbaum-Entwurf“, `menu_mode` `talent_editor`, `tte_step` / `tte_draw` aus `scripts/talent_tree_v4` ([[Talente]]).
- Talente ([[Talente]]): `talent_account_sync` (freie Punkte = Punkte des Kontos − Ausgegebenes der Klasse), Talente verteilt man überall (seit K60, 11.12.; vorher sperrte `talent_edit_allowed` den Lauf); `savegame_xp_add` gleicht beim Stufenaufstieg des Kontos sofort ab und meldet „Kontostufe N: +1 Talentpunkt [T]“, `talent_on_level` / `talent_on_boss_defeated` geben nur noch im Altmodus Punkte.
- Hauptliste: `menu_labels("main")` und `menu_activate` in `scripts/gameplay`, alle Einträge über die Beschriftung (seit K74): „Spiel fortsetzen“ (nur mit gespeichertem Lauf), „Neues Spiel“, „Talente“, „Einstellungen“, „Musik und Lizenzen“, „Spielstand wechseln“, „Beenden“. Die Kontokarte nennt den gespeicherten Lauf. „Neues Spiel“ in der Pause verwirft ihn.

## Verhalten
- **Automatisch gespeichert** wird bei jeder Talentänderung, alle 20 s im Lauf und am Ende jedes Laufs. Zurück zum Titel, Alt+F4 oder Fenster zu: Der Lauf bleibt gespeichert und geht mit „Spiel fortsetzen“ weiter (seit K74; vorher zählte er wie ein Tod). Verloren gehen höchstens die letzten Sekunden bei einem Absturz.
- **Konto:** Die Erfahrung gilt für alle Klassen; jede Klasse gibt die Punkte in ihrem eigenen Baum aus.
- **Testkopien, Testmodus, Review:** kein Lesen oder Schreiben von Dateien. Umbenannte Testkopien beginnen jeden Lauf mit leerem Konto im Speicher (reproduzierbar); Testmodus und Review lassen das Konto unberührt.

## Abhängigkeiten
[[Talente]] · [[Elemente]] · [[UI, HUD & Menüs]] · [[Spielablauf & Zustände]] · [[Tests & QA]]

## Bekannte Probleme
- Alle Zahlen sind erste, ungetestete Werte; das Tempo der Kontostufen gehört zum Balancing (K4).
- Das Abschlussbild ist noch aus den alten Menübausteinen gezeichnet (K75 Paket 4); der Titel nutzt seit K75 das Szenenbild des Konzepts, der Ladebildschirm zeigt nur den Namen.
- Ausrüstung liegt seit 30.11. je Klasse im Spielstand ([[Ausrüstung]]). Die Kampagne steht seit 30.11. als Gerüst: Feld `cleared` im Konto, neun Level als skalierte Kopien des Walds ([[Level & Welten]]).
- Fortsetzen (K74): geprüft in der Suite `level` (Speichern, Titelliste, Neustart verwirft, Wiederherstellen im selben Raum); das Fortsetzen über den Titel samt Raumwechsel und auf einer erzeugten Karte ist nicht automatisch geprüft ([[Bugs & Ideen]] K74).
- Im echten Spiel nicht gesichtet: geprüft über die Suiten `feature` und `level` (Bildschirmfotos der Titelbildschirme) in Testkopien. Die Suite `level` schreibt, lädt und löscht dabei einen Spielstand samt Talentdatei im Speicherordner der Testkopie; die Übernahme der alten Stände nach Platz 1 (`savegame_adopt_old`) ist nicht ausgeführt worden.
