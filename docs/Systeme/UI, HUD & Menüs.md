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
- `scripts/hud`: je drei aktive und passive Plätze (seit 28.11.; aktive mit Tastenbuchstabe Q / E / F, rotem Rahmen bei „kein Ziel“), Abklingzeit, XP-Leiste, Timer, Bossleiste, Talenthinweis, Ausrüstungsleiste; seit 28.11. unten rechts der Bestand jedes entdeckten Elements (`element_hud_draw`, leuchtet beim Aufsammeln, [[Elemente]]).
- `scripts/spell_ui_v2`: Level-up-Karten, Tooltips, Pausen-Inventar mit Run-Statistiken.
- Weitere Bildschirme: der Charakterbildschirm in `scripts/talents` und `scripts/equipment` (seit 28.11. mit großen Knoten und Elementarkugeln, [[Talente]]), die Levelvorschau in `scripts/level_worlds`. Objekte: `ObjectOverlay`, `ObjectSpellHUD`.

- **Review-Center** (seit 26.11.): Hauptmenüpunkt „Review-Center (N offen)“, Listenbildschirm mit Reitern und Detailfeld; im Szenario erweitert sich das Pausenmenü um Review-Aktionen und die Urteilszeilen „Gut“ (grün) und „Nicht gut“ (rot) mit Kommentardialog. Seit 27.11. zeigt der Reiter „Archiv“ auch zurückgezogene Einträge (Präfix `[-]`, Status „Zurueckgezogen - vom Agenten nach Design-Kanon entschieden“). Siehe [[Review-Center]].

- Einstellungen seit 26.11. mit „Lichtblitze“ (Index 6). „Zurueck“ liegt jetzt auf 7, im Pausenmenü auf 7 bzw. 8.

## Abhängigkeiten
[[Spielablauf & Zustände]] · [[Talente]] · [[Ausrüstung]] · [[Zauber & Passiva]] · [[Boss-Testmodus]]
