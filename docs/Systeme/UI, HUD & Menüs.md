---
tags: [system, ui]
updated: 2026-11-28
---
# UI, HUD & Menüs

## Zweck
Hauptmenü, Charakter- und Levelauswahl, Pause, Level-up-Wahl, HUD, Charakterbildschirm.

## Wichtige Dateien
- `objects/ObjectMainMenu`: Ablauf Neues Spiel → Charakter → Level, dazu Einstellungen und „Testmodus“ (bis 25.11. „Boss testen“, siehe [[Boss-Testmodus]]). Einstellungen seit 25.11. mit „Effektqualitaet“ (Index 5, „Zurueck“ jetzt 6 bzw. im Pausenmenü 6/7).
- `scripts/gameplay`:
  - Hauptmenü: `menu_labels`, `menu_activate`
  - Pausenmenü: `round_menu_labels`, `round_menu_activate`, `round_menu_draw`
- `scripts/gameplay_polish`: `ui_modal_draw`, Pause-Geometrie (`pause_geometry`; `pause_row_pitch` rückt die Zeilen nur zusammen, wenn eine lange Liste sonst die Hilfezeilen unten überdeckt, seit 26.11.), Minimap.
- `scripts/hud`: je drei aktive und passive Plätze in einer Reihe mittig am unteren Rand, ohne Beschriftung (`hud_layout`, seit 28.11.; aktive lösen automatisch aus), Abklingzeit, XP-Leiste, Timer, Bossleiste, Talenthinweis; unten rechts die Lebensanzeige und der Bestand jedes entdeckten Elements (`element_hud_draw`, leuchtet beim Aufsammeln, ab 10 000 in Tausendern, [[Elemente]]). Die Ausrüstungsleiste im HUD ist seit 28.11. entfernt.
  - Seit 28.11.: dauerhafte Lebensanzeige unten rechts, links neben der Minimap und über den Elementzählern (`hud_health_draw`, `hud_health_rect`): Balken mit Schadensspur, aktuelle / maximale Lebenspunkte, darüber je ein dünner Balken für Splitterschild und Lebensschild. Der Balken über der Figur nach einem Treffer bleibt.
- `scripts/pause_tabs` (seit 28.11., Nutzerauftrag nach dem ersten Spieltest): **ein Menü über Escape mit Reitern.**
  - Links die schmale Aktionsspalte (`round_menu_labels`: Weiter, Neues Spiel, Einstellungen, Zurück zum Titel, Beenden; `pause_geometry` 190 px, in Review-Szenarien weiter 22 % der Breite für die langen Einträge und die Urteilsknöpfe).
  - Oben die Reiter Übersicht (`spell_pause_draw`), Talente, Ausrüstung: `pause_tab_get/set`, `pause_tabs_layout`, `pause_tabs_step`, `pause_tabs_draw`, `equipment_tab_draw`. Wechsel per Klick, Pfeil links / rechts oder Tab.
  - Reiter Talente: verschiebbare Karte, größer als der Reiter ([[Talente]]). Reiter Ausrüstung: Ausrüstung und Rucksack links, die Figur groß daneben.
  - Taste T öffnet dasselbe Menü direkt im Reiter Talente; der frühere bildschirmfüllende Charakterbildschirm ist entfernt.
- `scripts/spell_ui_v2`: Level-up-Karten, Tooltips, Pausen-Inventar mit Run-Statistiken.
- Weitere Bildschirme: der Charakterbildschirm in `scripts/talents` und `scripts/equipment` (seit 28.11. mit großen Knoten und Elementarkugeln, [[Talente]]), die Levelvorschau in `scripts/level_worlds`. Objekt: `ObjectOverlay` (`ObjectSpellHUD` war leer und ist seit 28.11. gelöscht).
- **Charakterauswahl (seit 28.11.):** rechts die Figur in doppelter Größe (ganzzahlig, damit jeder Figurenpixel quadratisch bleibt), darunter der Knopf „Modell: Alt / Neu (Vorschau)“ (`menu_model_rect`, `menu_model_draw`, `menu_model_step` in `scripts/gameplay`; Klick oder Links / Rechts). Die Wahl gilt je Klasse und steht in `firstgame_settings.ini`, Abschnitt `Figuren` ([[Spieler & Bewegung]]).

- **Review-Center** (seit 26.11.): Hauptmenüpunkt „Review-Center (N offen)“, Listenbildschirm mit Reitern und Detailfeld; im Szenario erweitert sich das Pausenmenü um Review-Aktionen und die Urteilszeilen „Gut“ (grün) und „Nicht gut“ (rot) mit Kommentardialog. Seit 27.11. zeigt der Reiter „Archiv“ auch zurückgezogene Einträge (Präfix `[-]`, Status „Zurueckgezogen - vom Agenten nach Design-Kanon entschieden“). Siehe [[Review-Center]].

- Einstellungen seit 26.11. mit „Lichtblitze“ (Index 6). „Zurueck“ liegt jetzt auf 7, im Pausenmenü auf 7 bzw. 8.

## Abhängigkeiten
[[Spielablauf & Zustände]] · [[Talente]] · [[Ausrüstung]] · [[Zauber & Passiva]] · [[Boss-Testmodus]]
