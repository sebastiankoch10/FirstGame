---
tags: [system, ausruestung]
updated: 2026-12-14
---
# Ausrüstung

## Zweck
Start ohne Ausrüstung. Gegenstände fallen, werden durch Darüberlaufen aufgenommen und angelegt oder kommen in den Rucksack.

## Wichtige Dateien
- `scripts/equipment/equipment.gml`:
  - Werte: `equipment_config`, Seltenheiten, Wertepools je Slot, `equipment_generate` (eigener RNG)
  - Drops: `equipment_boss_drop`, `equipment_enemy_drop`, `equipment_step`
  - Darstellung (seit 29.11. Stil von Codex): **sieben Plätze** (Waffe, Kopf, Brust, Hände, Füße, Talisman, Ring; der Ring mittig in der dritten Reihe) und Rucksack mit 99 Plätzen (seit 03.12., vorher 18) im Reiter „Ausrüstung“: 6 bis 10 Spalten nach Kartenbreite (bei 1280 Breite acht, ohne leeren Streifen), so viele Reihen wie in die Karte passen, Scrollen mit Mausrad, rechtem Stick oder Ziehen an den Rand, schmale Bildlaufleiste (`equipment_panel_geometry`, `equipment_slot_rect`, `equipment_bag_rect` mit `vis`, `equipment_bag_scroll_step`, `equipment_bag_show`, `equipment_bag_bar_draw`, `global.equipment_bag_scroll`; gezeichnet in `mv3_equipment_draw`, [[UI, HUD & Menüs]]), Tooltip mit Vergleich am Mauszeiger (`scripts/equipment_ui`), Bodenring, Einblendungen (`feedback_toast_*`).
  - **Gegenstandsbilder** sind die Platz-Symbole `spr_eq_icons` (9 Bilder, Ring neu; `tests/tools/levels/equip_icons.py`); die aus den alten Figuren geschnittenen `spr_item_icons_*` sind am 29.11. entfernt, die Seltenheit zeigt die Rahmenfarbe.
  - **Ring:** Wertepool Krit, Angriffstempo, Abklingzeit, Elementarbonus, Power, Bewegungstempo (`equipment_slot_pool`; neue, ungetestete Werte).
- Icons: `sprites/spr_eq_icons`, erzeugt mit `tests/tools/levels/equip_icons.py`.

- Item-Icons je Klasse: `spr_item_icons_<swordsman|mage|ranger>` über `equipment_item_icon` und `equipment_item_tier` (Stufe 0–3 aus der Gegenstandsstufe). Am Charakter ist Ausrüstung seit 29.11. nicht zu sehen, auch die Waffe nicht ([[Charaktergrafik]]).

- **Bedienung seit 26.11.** (`scripts/equipment_ui`): Transaktionen `equipment_tx_*`, Ziehen und Ablegen (`equipment_input`, `equipment_drag_draw`), Rechtsklick legt ab, Tooltips aus echten Daten mit Shift-Vergleich (`equipment_tooltip_lines`, `equipment_tooltips_draw`). `equipment_menu_step` und `equipment_tooltip_draw` leiten dorthin weiter. Regeln: [[Progression & Builds]].
  - `equipment_is_upgrade` (seit 04.12.): ein Gegenstand im Beutel ist besser als der getragene (Anforderungen erfüllt, leerer Platz oder höhere `equipment_score`); der Beutel zeigt dann einen grünen Pfeil ([[UI, HUD & Menüs]]).

## Seit 29.11. (sechster Auftrag)
- `equipment_item_icon`: Bild des Stücks `spr_eqi_<Art>`, Waffe je Klasse; die Bilder der Tafel sind Entwürfe zur Auswahl, gezeigt wird bis zur Wahl der erste (`icon_variant` in `scripts/spell`, seit 30.11.); `spr_eq_icons` bleibt für leere Plätze.
- `equipment_player_aura_draw` ist entfernt (ersetzt durch die Trefferlinie).

## Seit 30.11. (K9: seltener, stärker, dauerhaft)
- **Seltenheiten:** Gewöhnlich (weiß), Magisch (blau), Selten (gelb), Legendär (orange) mit 1 bis 4 Werten und Wertfaktor ×1 / 1,25 / 1,6 / 2,1; dazu Faktor 2,2 auf jeden Wert (`equipment_config`: `rarity_stats`, `rarity_mult`, `power`).
- **Seltenheit nach Level:** `equipment_roll_rarity(luck)` liest die Gewichte des Kampagnen-Levels (`rarity_weights`: Level 1 nur weiß, Gelb ab Level 3, Legendär ab Level 5). Minibosse würfeln, als wäre das Level eins höher, Hauptbosse zwei, die Waffe des Endbosses drei.
- **Funde:** Gegner 0,06 % (`enemy_drop_chance`, vorher 0,3 %); Elitegegner wie bisher mit 10 %, die Seltenheit aber nach derselben Regel mit einem Level Glück (`elite_on_death` in `scripts/survivor_balance`); genau ein Fund je Boss (`equipment_boss_drop`); der Endboss eines Levels lässt zusätzlich eine Waffe der Klasse fallen, mindestens blau.
- **Gegenstandsstufe:** `equipment_item_level` = 1 + 4 je Kampagnen-Level + 1 je 7,5 Minuten des Laufs.
- **Waffe im Auto-Hit:** Der Waffenwert `weapon_pct` geht in `weapon_damage_mult` (`talent_equipment_apply`) und damit in den Schaden jedes Auto-Hits.
- **Dauerhaft:** Angelegtes und Rucksack liegen je Spielstand und Klasse in `firstgame_slot<N>_gear_<klasse>.json` (`equipment_save`, `equipment_load`, `equipment_snapshot`; Datei `savegame_gear_file`, als JSON-Text, weil eine INI die Daten nicht fasst). Geschrieben mit dem Spielstand (`savegame_write`, `savegame_flush`), geladen in `equipment_reset_run`; `savegame_delete` löscht die Dateien mit. Testkopien, Testmodus und Review speichern nichts (`equipment_persistent`).

- **Tempel (Probe) · K66 (14.12.2026):** `equipment_drop` legt in der Probe nichts ab, weil die Gegenstände am Boden Pixelbilder sind.

## Abhängigkeiten
[[Talente]] (gemeinsamer Bildschirm, `talent_equipment_apply`) · [[Bosse]] (ein Fund je Boss) · [[Gegner & Spawns]] (0,06 %) · [[Spielstände & Titelmenü]] (Speicherort) · [[Level & Welten]] (Kampagnen-Level) · [[Licht, Wetter & Effekte]] · [[Charaktergrafik]]

## Bekannte Probleme
- Seit 26.11. abends ist nur die Waffe an der Figur sichtbar; Rüstung wirkt nur über Werte (`EQUIPMENT_ARMOR_VISIBLE` false, [[Charaktergrafik]]). Vorher war Ausrüstung sichtbar (Figur + Layer; seit 25.11. Pixeldichte 1:1 und Helme als Kopf-Komposit). Grenzen siehe [[Charaktergrafik]].
- Drop-Raten, Seltenheitsgewichte und Wertfaktoren sind erste, ungetestete Werte (Balancing K4).
- Im echten Spiel nicht gesichtet: Speichern und Laden der Ausrüstung ist über die Suite `feature` in einer Testkopie geprüft (Hin- und Rückweg), nicht mit einem echten Spielstand.
