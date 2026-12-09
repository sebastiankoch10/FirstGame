---
tags: [system, ui]
updated: 2026-12-09
---
# UI, HUD & Menüs

## Zweck
Hauptmenü, Charakter- und Levelauswahl, Pause, Level-up-Wahl, HUD, Charakterbildschirm.

## Wichtige Dateien
- `objects/ObjectMainMenu`: seit 30.11. nur noch Aufrufe von `title_step` / `title_draw` ([[Spielstände & Titelmenü]]: Ladebildschirm, Spielstände, Hauptliste, Talente im Stil der Spielmenüs). Ablauf Spielen → Charakter → Level, dazu Einstellungen und „Testmodus“ (bis 25.11. „Boss testen“, siehe [[Boss-Testmodus]]). Einstellungen seit 25.11. mit „Effektqualitaet“ (Index 5, „Zurueck“ jetzt 6 bzw. im Pausenmenü 6/7).
- `scripts/gameplay`:
  - Hauptmenü: `menu_labels`, `menu_activate`
  - Pausenmenü: `round_menu_labels`, `round_menu_activate`, `round_menu_step`, `round_menu_draw` (seit 29.11. Knopfleiste unten über `pause_button_rect`; „Einstellungen“ öffnet den Reiter Optionen)
- `scripts/gameplay_polish`: `ui_modal_draw` (zeichnet seit 29.11. auch die Weltkarte), Pause-Geometrie (`pause_geometry`, nur noch für Review-Szenarien, Game Over und Einstellungen; `pause_row_pitch`), Minimap.
- `scripts/hud`: je drei aktive und passive Plätze (`spell_slot_limit`; seit 04.12., 02.–04.12. vier) in einer Reihe mittig am unteren Rand, ohne Beschriftung (`hud_layout`; aktive lösen automatisch aus), Abklingzeit, XP-Leiste, Timer, Bossleiste, Talenthinweis. Seit 01.12. (Nutzer): die Zeit ganz unten unter den Plätzen (`timer_y`), die Bossleiste oben an ihrer früheren Stelle (`boss_hud_draw` bei y 8), die Plätze etwas höher, die Auto-Hit-Leiste (`hud_combo_draw`, sechs Abschnitte, `combo_*`) doppelt so breit wie drei Plätze, drei Herzen für die Leben über der Stufe (`run_lives_hud`); unten rechts die Lebensanzeige und der Bestand jedes entdeckten Elements (`element_hud_draw`, leuchtet beim Aufsammeln, ab 10 000 in Tausendern, [[Elemente]]). Die Ausrüstungsleiste im HUD ist seit 28.11. entfernt.
  - Seit 28.11.: dauerhafte Lebensanzeige unten rechts, links neben der Minimap und über den Elementzählern (`hud_health_draw`, `hud_health_rect`): Balken mit Schadensspur, aktuelle / maximale Lebenspunkte, darüber je ein dünner Balken für Splitterschild und Lebensschild. Der Balken über der Figur nach einem Treffer bleibt.
- `scripts/pause_tabs` (seit 28.11., neu gefasst 29.11. nach dem Menü von Codex): **ein Menü über Escape mit Reitern** Status, Ausrüstung, Zauber, Talente, Optionen (`PAUSE_TAB_*`, `pause_tab_get/set`, `pause_tabs_step`, `pause_tabs_draw`). Wechsel per Klick, Pfeil links / rechts.
  - Die Aktionsknöpfe (Fortsetzen, Neues Spiel, Einstellungen, Zurück zum Titel, Beenden) liegen in einer Leiste am unteren Rand; in Review-Szenarien, bei Game Over und in den Einstellungen bleibt die linke Spalte (`pause_button_rect`, `pause_button_label`).
  - Taste T öffnet das Menü im Reiter Talente, Tab die Weltkarte ([[Weltkarte & Laufziele]]).
- `scripts/ui_type` (seit 07.12., Paket F): die Schrift aller Menüs und des HUD. `ui_text`, `ui_text_ext` zeichnen, `ui_text_w`, `ui_text_h`, `ui_text_ext_h`, `ui_text_ext_w` messen; `ui_font_for` ordnet die alte Größenangabe der Leiter zu (`fnt_ui_small`, `fnt_ui_body`, `fnt_ui_bold`, `fnt_ui_title`, Pixel Operator, `tests/tools/ui/import_ui_fonts.py`), `ui_mul_for` gibt dem Logo ein ganzes Vielfaches, `ui_top_pad` gibt von oben gesetztem Text den Abstand der alten Schrift. Jeder Text der Oberfläche geht hier durch; `draw_text` steht nur noch hier und in der Weltschrift (`world_font`, Schadenszahlen). Soll: [[Visuelles Leitbild & Animation]] „Schrift“.
- `scripts/menu_v3` (seit 29.11.): Zeichenbausteine im Stil von Codex (`mv3_col`, `mv3_frame`, `mv3_card`, `mv3_ribbon`, `mv3_button`, `mv3_orb`, `mv3_crystal`), Rahmen und Reiterfläche (`mv3_layout`) und die Reiter:
  - Status: Heldenkarte, Laufübersicht aus `run_totals` (Gesamt-, Zauber- und Autoschaden, Monster, Auto-Hits, Heilung, erlittene Treffer; die Zauber-Auslösungen seit 06.12. nicht mehr, Nutzer) und die optionalen Ziele (`mv3_status_draw`).
  - Ausrüstung: kleines Porträt, darunter die Charakterwerte (`mv3_player_stats`), in der Mitte die Plätze, rechts der Rucksack (99 Plätze mit Scrollen, seit 03.12.); Tooltip mit Vergleich am Mauszeiger (`mv3_equipment_draw`, `scripts/equipment_ui`).
  - Zauber: drei aktive und drei passive Plätze, Beschreibung, Werte, nächste Stufe und die Zahlen des Laufs (`mv3_spells_step`, `mv3_spells_draw`; ohne Elemente, [[Zauber & Passiva]]).
  - Optionen: links die Einstellungen (`mv3_options_step`, `mv3_options_draw`), rechts die **Testhilfen** (`mv3_cheat_rows`, `mv3_cheat_rect`): unverwundbar, jeder Treffer tötet. Testpunkte stehen seit 01.12. in der Werte-Spalte des Talentfensters ([[Talente]]). Zustand in `dev_cheats()` (`scripts/gameplay`), nur für die Sitzung; `hud_cheat_draw` zeigt oben links, was an ist.
- `scripts/talent_v3` (seit 29.11.): Reiter Talente, ein Feld aus Orbs in vier Bereichen um den Helden, seit 06.12. ein festes Fenster am Feldrand (Text, darunter die Vorschau) und eine Leiste mit Punkten, Erfahrung und Partikeln, Ring der Elemente am großen Knoten ([[Talente]]). Seit 02.12. zoombar (Mausrad oder RT / LT um den Zeiger, bis dreifach; gezoomt verschiebt Ziehen auf einer freien Stelle die Karte).
- `scripts/spell_ui_v2`: Level-up-Karten und Tooltips (das Pausen-Inventar ist seit 29.11. durch den Reiter Status ersetzt).
- Weitere Bildschirme: die Levelvorschau in `scripts/level_worlds`, die Weltkarte in `scripts/world_map`. Objekt: `ObjectOverlay`.
- **Charakterauswahl:** rechts die Figur der Klasse in doppelter Größe (ganzzahlig, damit jeder Figurenpixel quadratisch bleibt). Der Knopf „Modell: Alt / Neu“ ist am 29.11. mit den alten Figuren entfallen.

- **Review-Center** (seit 26.11.): Hauptmenüpunkt „Review-Center (N offen)“, Listenbildschirm mit Reitern und Detailfeld; im Szenario erweitert sich das Pausenmenü um Review-Aktionen und die Urteilszeilen „Gut“ (grün) und „Nicht gut“ (rot) mit Kommentardialog. Seit 27.11. zeigt der Reiter „Archiv“ auch zurückgezogene Einträge (Präfix `[-]`, Status „Zurueckgezogen - vom Agenten nach Design-Kanon entschieden“). Siehe [[Review-Center]].

- Einstellungen seit 26.11. mit „Lichtblitze“ (Index 6). „Zurueck“ liegt jetzt auf 7, im Pausenmenü auf 7 bzw. 8.

- **Seit 02.12.:** vier aktive und vier passive Plätze (seit 04.12. drei); die Auto-Hit-Leiste hat mit dem vierten großen Knoten neun Segmente, rechts daneben drei blaue Rauten für die Ladungen und darüber drei goldene für Makellos (rot blinkend, wenn ein Treffer sie löscht), Einblendung mit dem Namen jeder Entladung (bei der Samurai seit 08.12. nicht mehr: keine Entladung, kein Makellos, `combo_hud_draw` zeichnet für sie nichts); die Figur leuchtet, wenn eine Entladung nah ist. Elementzähler brechen neben den Plätzen in eine zweite Zeile um.
- **Seit 04.12. abends (Nutzer):**
  - Auto-Hit-Leiste (`hud_combo_draw`): nur freigeschaltete Hits, gleiche Breite je Balken wie in der vollen Reihe, mittig; wächst mit jedem großen Knoten. Seit 08.12. (Nutzer) bei der Samurai mit breiter Lücke zwischen den drei Combos und den Ladepunkten darin: zwei vor Combo 2, drei vor dem Finale; gefüllt sind so viele, wie sie Ladungen hat, alle hell, sobald es für die nächste Combo reicht.
  - Elementvorrat unten rechts mit den Elementzeichen (`element_hud_draw`, `spr_elem_<id>`), bewegt.
  - Hinweis über einer Fähigkeit (`spell_detail_draw` in `scripts/spell_ui_v2`): bei einer Fusion Titel „A + B“, Fusionssymbol, Elemente, Reaktion und beide Beschreibungen; darunter „GEWAEHLT“ mit den Wahlrängen (`spell_variant_lines`), bei Fusionen beider Teile.
  - Zauber-Reiter (`scripts/menu_v3`): Elementzeichen an jeder Zeile (zwei bei einer Fusion); Beschreibung in halber Breite (`mv3_spell_geometry`: `dw`, `ex`, `ew`); rechts das Elementfenster (`mv3_element_window`, `mv3_element_geo`, `mv3_element_pos`): sieben Elemente im Kreis, eigene mit Schein, Gold für Auto-Hit-Elemente, Linien aller Reaktionen (kräftig: eigene aus `rx_owned`), Regeltext und Liste; Hinweis je Element beim Überfahren (`mv3_element_tip`, Texte `element_role_text`).
  - Verbindungslinien im Elementfenster (seit 05.12., Nutzer): Die Linie unter der Maus wird dick (`mv3_element_line_at`, 6 px, eigene Reaktionen zuerst, nie über einem Elementkreis) und öffnet `mv3_pair_tip`: seit 08.12. (Nutzer, Sammelkarte) nur die Gleichung `[Element] + [Element] = Reaktion` (`mv3_rx_equation`: Elementsymbole 16 px, Name der Reaktion, bis zur Lieferung der Symbole von Codex als Text) und die kurze Zeile aus `rx_pair`. Unter dem Kreis eine Regel in zwei Sätzen und die eigenen Reaktionen als Gleichungen mit kurzer Zeile.
  - Beutel der Ausrüstung: kleiner grüner Pfeil unten rechts an besseren Gegenständen (`equipment_is_upgrade`, `mv3_upgrade_arrow`).
  - Optionen: Zeile „Anzeige“ mit Fenster, Vollbild, Vollbild im Fenstermodus (`render_set_display_mode`); lange Werte bekommen einen breiteren Knopf.
- **HUD seit 29.11.:** die drei passiven Plätze in einer Reihe über den drei aktiven, 44 px, mittig über der Erfahrungsleiste (`hud_layout`: `passive_y`, `y0`); darüber die Anzeige der Auto-Hit-Folge (`hud_combo_draw`: ein Punkt je freiem Hit, Gold in der Schleife 4-5-6, rotes Blinken nach einem Abbruch).
- **Level-up- und Truhenwahl seit 29.11. im Menüstil** (`spell_choices_draw`, `spell_choice_detail_draw` in `scripts/spell_ui_v2`): Karten in Elfenbein im dunkelblauen Rahmen, gewählte Karte blau mit Goldrand, rechts die Details der gewählten Fähigkeit. Geometrie unverändert (`spell_ui_layout`).
- **Charakterauswahl:** vier Klassen (Samurai seit 29.11.); die Levelauswahl zeigt nur noch den Wald.
- **Behoben 29.11.:** Ein Klick auf den Reiter „Zauber“ ließ das Spiel abstürzen (eine Variable wurde gezeichnet, bevor der erste Schritt des Reiters sie setzte; der Wechsel per Klick übersprang diesen Schritt). Der Reiter legt seinen Zustand jetzt beim Zeichnen selbst an.

## HUD nach Entwurf G und Testhilfen-Knopf (seit 29.11., sechster Auftrag)
- `hud_corner()` (`scripts/hud`): eine Geometrie für die Ecke unten rechts. Minimap 112 px quadratisch im Eck (`hud_minimap`, Eckklammern, Tempelmarke; seit 07.12. die Weltkarte im Kleinen, maßstabstreu über `hud_minimap_geometry`: Gelände aus `world_map_surface`, unerkundete Zellen dunkel (`hud_minimap_fog`, zweimal je Sekunde neu), gefundene Orte, Ziel, Beute, Heldenzeiger, Sichtfeld und Marker; Klicks in `hud_minimap_step`, `hud_minimap_hit` hält den Helden an, [[Weltkarte & Laufziele]]), links daneben Erfahrung und Leben als dünne Leisten (`hud_line`, `hud_health_draw`), darunter die Elementzähler als kleine Wolken (`element_hud_draw`, `element_cloud_icon`).
- Der Erfahrungsbalken über die ganze Breite ist entfernt; Stufe und Erfahrung stehen an der Lebensleiste.
- Bossleiste: dünne Linie zwischen zwei Klammern mit Raute, Name links, laufende Attacke rechts (`boss_hud_draw`).
- Stufenaufstieg zum Testen (seit 05.12., Nutzer): Knopf mit Pfeil über dem Testhilfen-Knopf (`hud_levelup_rect`, `hud_test_levelup`) füllt die Erfahrung und löst den echten Stufenaufstieg aus (`progression_try_level`, drei Karten mit Fusion und Gabe); verborgen, solange das Testhilfen-Menü offen ist.
- Testhilfen: Knopf über der Minimap (`hud_cheat_menu`, `hud_cheat_step`, `hud_cheat_draw`) öffnet ein kleines Menü mit „Kein Schaden“ und „Ein-Treffer-Kill“; in jedem Spielmodus, während des Laufs umschaltbar. Dieselben Schalter stehen im Reiter Optionen (`dev_cheats`).

## Eingabe und Gamepad (seit 30.11., eigener Zeiger seit 02.12.)
- `scripts/pad_input`: Jedes angeschlossene Pad wird automatisch gelesen und gilt gleichzeitig mit Maus und Tastatur, ohne Umschaltung ([[Leitbild]] G7). `pad_step` läuft einmal je Bild im Begin Step von `ObjectController` und `ObjectMainMenu`; abgefragt wird über `pad_pressed`, `pad_held`, `pad_move`, `ui_pointer_moved`, `pad_in_use` und `pad_hint`.
- **Zwei Zeiger (Nutzer 02.12.):** Das Pad hat in Menüs einen eigenen Zeiger (`pad_cursor_draw`, gezeichnet zuletzt in `ObjectController` und `ObjectMainMenu`, Draw GUI) und bewegt den Mauszeiger nicht mehr (bis 02.12. per `window_mouse_set`). Alle Menüs lesen den Zeiger über `ui_mx` / `ui_my`: den des Pads, solange zuletzt das Pad benutzt wurde, sonst die Maus. Der Systemzeiger verschwindet, solange der Pad-Zeiger gilt, und kommt mit der ersten Mausbewegung zurück. `pad_pointer_set` setzt den Pad-Zeiger, `pad_snap_claim` überlässt Stick und Steuerkreuz dem Talentbaum.
- Die Tastatur- und Mausabfragen stehen weiter an ihrer Stelle, jede Stelle fragt zusätzlich die passende Pad-Aktion ab. So bleiben die Testkopien gültig, die Tastatur und Maus ersetzen.
- **Belegung (Xbox-Bezeichnung):**
  - Im Lauf: linker Stick oder Steuerkreuz bewegen (analog, volle Geschwindigkeit ab etwa 70 % Ausschlag), A Sprung, B oder RB Ausweichrolle, Start Pause, View Weltkarte, Y Talente.
  - In Menüs: beide Sticks bewegen den Pad-Zeiger, A klickt bzw. bestätigt, X ist der Rechtsklick, B zurück (schließt Pause, Weltkarte, Elementring, bricht Ziehen ab), Steuerkreuz wie die Pfeiltasten, LB/RB wechseln die Reiter, LT gehalten vergleicht Ausrüstung.
  - Im Talentbaum (Titelmenü und Lauf): linker Stick oder Steuerkreuz springen von Talent zu Talent (zum nächsten in der gedrückten Richtung, `tv3_pad_nav`), das gewählte Talent leuchtet, A erlernt, X verlernt; der rechte Stick bewegt den Zeiger frei (Knöpfe der Werte-Spalte), RT / LT zoomen.
  - Start öffnet und schließt die Pause; B schließt sie nur, weil B im Lauf die Rolle ist.
- **Level-up- und Truhenwahl:** A wählt erst mit einem neuen Druck und frühestens 0,35 s nach dem Öffnen (A ist auch der Sprung); Steuerkreuz wählt die Karte.
- **Zeigerwahl:** Ein ruhender Zeiger übernimmt eine Listenauswahl nicht mehr. Erst wenn er sich bewegt oder klickt, gilt die Karte bzw. Zeile unter ihm; so funktionieren Pfeiltasten und Steuerkreuz, auch wenn der Zeiger auf einem Eintrag steht (Hauptmenü, Pause, Level-up, Testmodus).
- Hinweise in Weltkarte, Level-up, Talent- und Ausrüstungsreiter zeigen Pad-Tasten, wenn zuletzt das Pad benutzt wurde.
- Ohne Pad-Bedienung: Review-Center, Testhilfen-Knopf über der Minimap (dieselben Schalter im Reiter Optionen), Talente zurücksetzen (Taste R).
- Testkopien setzen `global.pad_off=true`, damit ein echtes Pad am Testrechner keinen Test steuert; die Feature-Suite prüft das Pad über `global.pad_fake` ([[Tests & QA]]).

## Abhängigkeiten
[[Spielablauf & Zustände]] · [[Talente]] · [[Ausrüstung]] · [[Zauber & Passiva]] · [[Weltkarte & Laufziele]] · [[Boss-Testmodus]]

## Bekannte Probleme
- Die Oberfläche wird bei Fenstern über 1280 × 720 von GameMaker mit Punktabtastung gestreckt (bei 1080p um 1,5): Pixel der Schrift und der Symbole sind dann teils 1, teils 2 Bildschirmpixel breit ([[Bugs & Ideen]]).
- Testmenü im alten Stil (Titelmenü seit 30.11., Level-up-Auswahl seit 29.11. im Menüstil); die Talentvorschau ist im Spiel gezeichnet, keine eigenen Animationen je Talent (Stand 29.11.).
