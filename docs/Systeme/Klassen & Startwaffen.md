---
tags: [system, klassen]
updated: 2026-11-29
---
# Klassen & Startwaffen

## Zweck
Drei Klassen mit eigener automatischer Startwaffe: Schwertmeister (`Sword`), Arkanistin (`Mage`), Waldläufer (`Ranger`); Anzeigenamen in `menu_labels` (`scripts/gameplay`). Die Startwaffe belegt keinen Zauberslot.

## Wichtige Dateien
- `scripts/reset_round`: Basiswerte (Schwert 120 HP / Tempo 3,2 / Power 2; Magierin 70 / 2,8 / 4; Waldläufer 82 / 4,2 / 1).
- `scripts/gameplay`: `weapon_definition`, `weapon_auto_step`.
- `scripts/attack_timeline` (seit 25.11.): Zeitachsen der Startwaffen (`atl_definitions`, `atl_get`, `atl_due`, `atl_frame`, `atl_time`). Schwertkette `sword_chain`, Kombostufen `mage_1`…`mage_4`, `ranger_light|heavy|finisher`.
- `scripts/master_combat`: Schwertkette aus 3 Hieben, läuft als Zeitachse `sword_chain` auf `sword_combo_clock` (Cursor `sword_combo_event`); Körperpose über `master_sword_frame` aus denselben Ereignissen. `ObjectSwordHitbox`. Talent-Hooks: Druckwelle, Rundumhieb, Sturmangriff, Heilung. Hiebe seit 25.11. als Pixel-Halbmond (`vfx_slash_draw`, `vfx_slash_strip`) statt gestreckter `spr_master_slash_*`; Seltenheit der Waffe färbt den Rand.
- `scripts/class_weapons`:
  - Magierin-Kombo: Projektil → Bogen → Kreis → Sternenorb
  - Waldläufer-Kombo: 1,1,3,1,1,1,1,1,5,1,1,Hagel
  - Klasseneffekte (`class_effects_*`), seit 25.11. als Pixel-Komposite: `vfx_arc_sweep` (Bogen), `vfx_magic_circle` (Kreis), `vfx_star_orb` und `vfx_class_burst` (Sternenorb, Detonation), `vfx_arrow_fall`/`vfx_arrow_hit` (Hagel). `class_fx_sprite` wird von den Klassen nicht mehr benutzt.
  - Kombostufe → Zeitachse über `class_weapon_timeline` (Stufe, Körperdauer, Auslösezeitpunkt)
- **Auto-Hit-Pfad (seit 29.11.):** Jede Klasse startet mit einem Glied; Glied 2–4 kommen aus Talentknoten ([[Talente]], `weapon_hits_unlocked`). Schwert: die Kette endet nach dem letzten freien Hieb, Glied 4 macht den dritten Hieb zum Rundumhieb (vorher Talent „Klingensturm“). Magierin: die Kombo durchläuft nur die freien Stufen (1 Projektil, 2 Bogen, 3 Kreis, 4 Sternenorb). Waldläufer: gesperrte Salve (Pfeil 3), Fächer (Pfeil 9) und Hagel (Pfeil 12) schießen einen einfachen Pfeil (`class_weapon_step`). Im Altmodus sind alle vier frei.
- **Keine Waffenstufen (seit 28.11.):** Die Karten und `weapon_upgrade_*` sind entfernt, die Waffe bleibt auf dem Grundwert ([[Progression & Builds]]). `weapon_visual_tier` (`scripts/class_weapons`) liefert fest 1 und bleibt als Haken für einen neuen Waffenfortschritt; die Stufen 2 und 3 der Hieb- und Geschossbilder sind damit derzeit nicht erreichbar.
- Projektile laufen über `ObjectLightningball` (Stab und Pfeil).

- **Grundpfeile seit 26.11. neutral** (`vfx_arrow_shot`, `vfx_arrow_fall`, `vfx_arrow_hit`, silberne Stufen-Spur in `projectile_draw`).
- **Keine Zielmarken am Boden (seit 28.11.):** Sternenorb und Pfeilhagel zeigen nur noch Geschoss, Treffer und Einschlag; die Kegelwarnung des Magierbogens ist seit 26.11. entfernt.
- **Grafik-Overhaul (27.11.):** `vfx_star_orb` als durchscheinender Körper mit gegenläufigen Pixelringen, Spiralarmen und Kern (vorher flache Vollscheibe); Partikel aller Klasseneffekte über `fx_class_effect_particles` (Aufruf in `class_effects_step`), Projektilspuren `fx_projectile_trail` (Stab: Arkanfunken, Pfeil: nur ein feiner Luftstrich, G16), Speed-Lines beim Schwerthieb `fx_sword_swing` ([[Licht, Wetter & Effekte]]).

- **Elementarer Waffenkern (seit 28.11.):** Die aktive Elementarversion des großen Knotens der Klasse verändert den Auto-Hit (Glut, Frost, Sturm): Tempo und Schaden über `weapon_element_apply`, Treffereffekte über `weapon_element_hit` in `apply_attack_damage`, Farbe von Hieb und Geschoss über `weapon_element_vfx`. Details: [[Elemente]].

## Abhängigkeiten
[[Spieler & Bewegung]] · [[Talente]] (Klassenbäume) · [[Ausrüstung]] (Waffenschaden %) · [[Licht, Wetter & Effekte]] · [[Progression & Level-up]] (Waffenkarten)

## Bekannte Probleme
- Die QA-Telemetrie braucht exakte Code-Anker in `class_weapons` und `master_combat` (siehe AGENTS.md).
