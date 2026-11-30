---
tags: [system, ausruestung]
updated: 2026-11-29
---
# Ausrüstung

## Zweck
Start ohne Ausrüstung. Gegenstände fallen, werden durch Darüberlaufen aufgenommen und angelegt oder kommen in den Rucksack.

## Wichtige Dateien
- `scripts/equipment/equipment.gml`:
  - Werte: `equipment_config`, Seltenheiten, Wertepools je Slot, `equipment_generate` (eigener RNG)
  - Drops: `equipment_boss_drop`, `equipment_enemy_drop`, `equipment_step`
  - Darstellung (seit 29.11. Stil von Codex): **sieben Plätze** (Waffe, Kopf, Brust, Hände, Füße, Talisman, Ring; der Ring mittig in der dritten Reihe) und Rucksack mit 18 Plätzen im Reiter „Ausrüstung“ (`equipment_panel_geometry`, `equipment_slot_rect`, `equipment_bag_rect`; gezeichnet in `mv3_equipment_draw`, [[UI, HUD & Menüs]]), Tooltip mit Vergleich am Mauszeiger (`scripts/equipment_ui`), Bodenring, Einblendungen (`feedback_toast_*`).
  - **Gegenstandsbilder** sind die Platz-Symbole `spr_eq_icons` (9 Bilder, Ring neu; `tests/tools/levels/equip_icons.py`); die aus den alten Figuren geschnittenen `spr_item_icons_*` sind am 29.11. entfernt, die Seltenheit zeigt die Rahmenfarbe.
  - **Ring:** Wertepool Krit, Angriffstempo, Abklingzeit, Elementarbonus, Power, Bewegungstempo (`equipment_slot_pool`; neue, ungetestete Werte).
- Icons: `sprites/spr_eq_icons`, erzeugt mit `tests/tools/levels/equip_icons.py`.

- Item-Icons je Klasse: `spr_item_icons_<swordsman|mage|ranger>` über `equipment_item_icon` und `equipment_item_tier` (Stufe 0–3 aus der Gegenstandsstufe). Am Charakter ist Ausrüstung seit 29.11. nicht zu sehen, auch die Waffe nicht ([[Charaktergrafik]]).

- **Bedienung seit 26.11.** (`scripts/equipment_ui`): Transaktionen `equipment_tx_*`, Ziehen und Ablegen (`equipment_input`, `equipment_drag_draw`), Rechtsklick legt ab, Tooltips aus echten Daten mit Shift-Vergleich (`equipment_tooltip_lines`, `equipment_tooltips_draw`). `equipment_menu_step` und `equipment_tooltip_draw` leiten dorthin weiter. Regeln: [[Progression & Builds]].

## Seit 29.11. (sechster Auftrag)
- `equipment_item_icon`: Bild des Stücks `spr_eqi_<Art>`, Waffe je Klasse; die Bilder der Tafel sind Entwürfe zur Auswahl, gezeigt wird bis zur Wahl der erste (`icon_variant` in `scripts/spell`, seit 30.11.); `spr_eq_icons` bleibt für leere Plätze.
- `equipment_player_aura_draw` ist entfernt (ersetzt durch die Trefferlinie).

## Abhängigkeiten
[[Talente]] (gemeinsamer Bildschirm, `talent_equipment_apply`) · [[Bosse]] (garantierte Drops) · [[Gegner & Spawns]] (0,3 %) · [[Licht, Wetter & Effekte]] · [[Charaktergrafik]]

## Bekannte Probleme
- Seit 26.11. abends ist nur die Waffe an der Figur sichtbar; Rüstung wirkt nur über Werte (`EQUIPMENT_ARMOR_VISIBLE` false, [[Charaktergrafik]]). Vorher war Ausrüstung sichtbar (Figur + Layer; seit 25.11. Pixeldichte 1:1 und Helme als Kopf-Komposit). Grenzen siehe [[Charaktergrafik]].
- Drop-Raten und Werte sind neue, ungetestete Designwerte.
