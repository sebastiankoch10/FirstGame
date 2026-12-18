---
tags: [system, ausruestung]
updated: 2026-12-17
---
# Ausrüstung

## Zweck
Start ohne Ausrüstung. Gegenstände fallen selten (seit K71 nur vom Endboss sicher, von den Hauptbossen der Minuten 10 und 20 und aus Arenen ab und zu), werden durch Darüberlaufen aufgenommen und angelegt oder kommen in den Rucksack.

## Wichtige Dateien
- `scripts/equipment/equipment.gml`:
  - Werte: `equipment_config`, Seltenheiten, Wertepools je Slot, `equipment_generate` (eigener RNG)
  - Drops: `equipment_boss_drop`, `equipment_arena_drop` (für die Arenen aus K73), `equipment_step`; `equipment_enemy_drop` ist seit K71 entfernt
  - Wirkung seit K71: `equipment_hit_bonus` (in `apply_attack_damage`), `equipment_heal_bonus` (in `run_stats_heal`), `equipment_form_extra` (Zahl der Geschosse einer Form in `spell_v2_values`, Sprünge der Kette in `fm_cast`), Dauer in `spell_field_add`; Abklingzeit und Fläche weiter über `talent_equipment_apply`
  - `equipment_item_valid`: nur Stücke mit Werten aus `equipment_stat_info` kommen aus dem Spielstand zurück
  - Darstellung (seit 29.11. Stil von Codex): **sieben Plätze** (Waffe, Kopf, Brust, Hände, Füße, Talisman, Ring; der Ring mittig in der dritten Reihe) und Rucksack mit 99 Plätzen (seit 03.12., vorher 18) im Reiter „Ausrüstung“: 6 bis 10 Spalten nach Kartenbreite (bei 1280 Breite acht, ohne leeren Streifen), so viele Reihen wie in die Karte passen, Scrollen mit Mausrad, rechtem Stick oder Ziehen an den Rand, schmale Bildlaufleiste (`equipment_panel_geometry`, `equipment_slot_rect`, `equipment_bag_rect` mit `vis`, `equipment_bag_scroll_step`, `equipment_bag_show`, `equipment_bag_bar_draw`, `global.equipment_bag_scroll`; gezeichnet in `mv3_equipment_draw`, [[UI, HUD & Menüs]]), Tooltip mit Vergleich am Mauszeiger (`scripts/equipment_ui`), Bodenring, Einblendungen (`feedback_toast_*`).
  - **Gegenstandsbilder** sind die Platz-Symbole `spr_eq_icons` (9 Bilder, Ring neu; `tests/tools/levels/equip_icons.py`); die aus den alten Figuren geschnittenen `spr_item_icons_*` sind am 29.11. entfernt, die Seltenheit zeigt die Rahmenfarbe.
  - **Ring:** Wertepool seit K71 Element, Abklingzeit, Heilung, Abschluss (`equipment_slot_pool`).
- Icons: `sprites/spr_eq_icons`, erzeugt mit `tests/tools/levels/equip_icons.py`.

- Item-Icons je Klasse: `spr_item_icons_<swordsman|mage|ranger>` über `equipment_item_icon` und `equipment_item_tier` (Stufe 0–3 aus der Gegenstandsstufe). Am Charakter ist Ausrüstung seit 29.11. nicht zu sehen, auch die Waffe nicht ([[Charaktergrafik]]).

- **Bedienung seit 26.11.** (`scripts/equipment_ui`): Transaktionen `equipment_tx_*`, Ziehen und Ablegen (`equipment_input`, `equipment_drag_draw`), Rechtsklick legt ab, Tooltips aus echten Daten mit Shift-Vergleich (`equipment_tooltip_lines`, `equipment_tooltips_draw`). `equipment_menu_step` und `equipment_tooltip_draw` leiten dorthin weiter. Regeln: [[Progression & Builds]].
  - `equipment_is_upgrade` (seit 04.12.): ein Gegenstand im Beutel ist besser als der getragene (Anforderungen erfüllt, leerer Platz oder höhere `equipment_score`); der Beutel zeigt dann einen grünen Pfeil ([[UI, HUD & Menüs]]).

## Seit 29.11. (sechster Auftrag)
- `equipment_item_icon`: Bild des Stücks `spr_eqi_<Art>`, Waffe je Klasse; die Bilder der Tafel sind Entwürfe zur Auswahl, gezeigt wird bis zur Wahl der erste (`icon_variant` in `scripts/spell`, seit 30.11.); `spr_eq_icons` bleibt für leere Plätze.
- `equipment_player_aura_draw` ist entfernt (ersetzt durch die Trefferlinie).

## Seit 30.11. (K9: seltener, stärker, dauerhaft)
- **Seltenheiten:** Gewöhnlich (weiß), Magisch (blau), Selten (gelb), Legendär (orange) mit 1 bis 4 Werten und Wertfaktor ×1 / 1,25 / 1,6 / 2,1; dazu bis K71 Faktor 2,2 auf jeden Wert (`equipment_config`: `rarity_stats`, `rarity_mult`, `power`).
- **Seltenheit nach Level:** `equipment_roll_rarity(luck)` liest die Gewichte des Kampagnen-Levels (`rarity_weights`: Level 1 nur weiß, Gelb ab Level 3, Legendär ab Level 5). Minibosse würfeln, als wäre das Level eins höher, Hauptbosse zwei, die Waffe des Endbosses drei.
- **Funde (bis K71, ersetzt):** Gegner 0,06 % (`enemy_drop_chance`, vorher 0,3 %); Elitegegner wie bisher mit 10 %, die Seltenheit aber nach derselben Regel mit einem Level Glück (`elite_on_death` in `scripts/survivor_balance`); genau ein Fund je Boss (`equipment_boss_drop`); der Endboss eines Levels lässt zusätzlich eine Waffe der Klasse fallen, mindestens blau.
- **Gegenstandsstufe:** `equipment_item_level` = 1 + 4 je Kampagnen-Level + 1 je 7,5 Minuten des Laufs.
- **Waffe im Auto-Hit (bis K71):** Der Waffenwert `weapon_pct` geht in `weapon_damage_mult` (`talent_equipment_apply`) und damit in den Schaden jedes Auto-Hits.
- **Dauerhaft:** Angelegtes und Rucksack liegen je Spielstand und Klasse in `firstgame_slot<N>_gear_<klasse>.json` (`equipment_save`, `equipment_load`, `equipment_snapshot`; Datei `savegame_gear_file`, als JSON-Text, weil eine INI die Daten nicht fasst). Geschrieben mit dem Spielstand (`savegame_write`, `savegame_flush`), geladen in `equipment_reset_run`; `savegame_delete` löscht die Dateien mit. Testkopien, Testmodus und Review speichern nichts (`equipment_persistent`).

## Seit 17.12. (K71: Werte, die den Build verändern)
- Nutzer: „viel, viel seltener … soll nie Stats geben, sondern immer sowas wie Cooldown Reduction, Prozent Schaden auf X Element“. Design: [[Progression & Builds]] „Ausrüstung“.
- **Werte** (`equipment_stat_info`, je Stück (Grundwert + Zuwachs × Gegenstandsstufe) × Seltenheitsfaktor; erste, ungetestete Werte): Abklingzeit 4 % (+0,1 je Stufe), Schaden mit einem der sieben Elemente 8 % (+0,2), Reaktionsschaden 10 % (+0,2), Wirkfläche 6 % (+0,2), Dauer von Feldern 8 % (+0,2), Schaden des Abschlusses (Hit 3, 6, 9) 10 % (+0,2), Heilung der Fähigkeiten 8 % (+0,2), dazu fest **+1 Geschoss** der Form Geschoss oder Fächer, +1 Einschlag des Regens, +1 Wesen der Beschwörung oder +1 Sprung der Kette. Der Faktor 2,2 auf jeden Wert entfällt (`power` 1).
- **Wertepools je Platz** (der erste ist sicher): Waffe Abschluss, Element, +1, Reaktion, Abklingzeit · Kopf Abklingzeit, Element, Fläche, Dauer · Brust Heilung, Element, Dauer, Reaktion · Hände Abschluss, Reaktion, Element, Fläche, +1 · Füße Dauer, Abklingzeit, Element, Heilung · Talisman Element, Reaktion, Fläche, Dauer, +1 · Ring Element, Abklingzeit, Heilung, Abschluss.
- **Funde:** Der Endboss eines Levels lässt immer ein Stück fallen (Seltenheit, als wäre das Level drei höher), die Hauptbosse der Minuten 10 und 20 eins in vier Fällen (`boss_chance` 0,25; zwei höher), Arenen eins in fünf Fällen (`arena_chance` 0,2, K73). Minibosse, Eliten und normale Gegner lassen nichts mehr fallen.
- **Alte Stücke** (Rüstung, Leben, Tempo, Krit, Power, Waffenschaden usw.) entfernt `equipment_load` beim Laden.

## Abhängigkeiten
[[Talente]] (gemeinsamer Bildschirm, `talent_equipment_apply`) · [[Bosse]] (Endboss sicher, Hauptbosse selten) · [[Gegner & Spawns]] (seit K71 keine Funde) · [[Spielstände & Titelmenü]] (Speicherort) · [[Level & Welten]] (Kampagnen-Level) · [[Licht, Wetter & Effekte]] · [[Charaktergrafik]]

## Bekannte Probleme
- Seit 26.11. abends ist nur die Waffe an der Figur sichtbar; Rüstung wirkt nur über Werte (`EQUIPMENT_ARMOR_VISIBLE` false, [[Charaktergrafik]]). Vorher war Ausrüstung sichtbar (Figur + Layer; seit 25.11. Pixeldichte 1:1 und Helme als Kopf-Komposit). Grenzen siehe [[Charaktergrafik]].
- Drop-Raten, Seltenheitsgewichte und Werte sind erste, ungetestete Werte (Balancing K4; Werte seit K71).
- Im echten Spiel nicht gesichtet: Speichern und Laden der Ausrüstung ist über die Suite `feature` in einer Testkopie geprüft (Hin- und Rückweg), nicht mit einem echten Spielstand.
