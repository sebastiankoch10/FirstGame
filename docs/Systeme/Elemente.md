---
tags: [system, elemente, progression]
updated: 2026-12-10
---
# Elemente

## Zweck
Elementarpartikel ersetzen seit 28.11. die Münzen: Ein Partikel gibt beim Aufsammeln Erfahrung für den Run (wie vorher die Münze) **und** füllt die Kugel seines Elements. **Seit K54 (10.12.) gelten Elemente nur im Lauf:** Eine volle Kugel geht beim Stufenaufstieg auf eine Form ([[Zauber & Passiva]]) oder einen erreichten großen Talentknoten ([[Talente]]); eine zweite Kugel mit Reaktion ergibt eine Fusion. Den dauerhaften Bestand und die gekauften Knotenversionen gibt es nicht mehr. Soll: [[Progression & Builds]], „Formen und Elementkugeln“.

## Wichtige Dateien
- `scripts/elements/elements.gml`:
  - Daten: `element_definitions` (Feuer, Eis, Blitz, Wind, Erde, Licht, Dunkelheit; `ready` = hat eine eigene Waffenversion: die ersten drei), `element_config` (Bossmengen, Hervorhebung im HUD).
  - Zustand `global.elem` (`element_state`), nur für den Lauf: `run` (gesammelt), `pulse`, die Kugeln (`orb_p`, `orb_full`, `orbs_done`) und `node_els` (Elemente der großen Knoten, je Knoten höchstens zwei). `element_reset_run` leert alles zu Beginn eines Laufs.
  - Drops: `element_roll` (Element nach den Gewichten des Levels, eigener Zufallsgenerator), `element_drop`, `element_particle_setup`, `element_boss_elements`, `element_boss_burst`.
  - Aufsammeln: `element_collect` → `element_gain` (Laufzähler, Kugel, Laufstatistik; seit K56 auch die Partikel-Testknöpfe des HUD, [[UI, HUD & Menüs]]).
  - **Elementkugeln (seit 10.12., K55; [[Progression & Builds]] „Formen und Elementkugeln“):** Jedes aufgesammelte Partikel füllt zusätzlich die Kugel seines Elements (`element_orb_add` in `element_collect`; Stand `orb_p`, `orb_full`, `orbs_done` in `element_state`). Eine volle Kugel bleibt voll, weitere Partikel ihres Elements füllen sie nicht. Bedarf `element_orb_need`: erste Kugel `first` Partikel, jede weitere ×`grow` (`element_orb_config`, vorläufige Schätzung, Messung mit Bots in K54); `element_orb_state` gibt Füllung und „voll“. Zurückgesetzt mit dem Lauf (`element_reset_run`). Ausgegeben werden volle Kugeln erst mit K54.
  - **Kugelschritt (seit 10.12., K54):** `element_orb_options` baut für die erste volle Kugel je Ziel eine Karte (`type:"orb"`, `el`, `target` `spell` oder `node`, Vorschau `pv` aus `fm_preview`): jeder Eintrag des Builds, der das Element nehmen kann (`fm_can_take`), und jeder erreichte große Knoten der Klasse (`talent_big_block_reason`). Ohne Ziel bleibt die Kugel voll und wartet, gefragt wird die nächste volle Kugel. `element_orb_take` gibt das Element (`fm_give` oder `talent_big_give`), leert die Kugel und meldet es. Aufgerufen nach der Karte eines Stufenaufstiegs in `ObjectController` `Step_0`, je volle Kugel ein Schritt, ohne Überspringen; die Karten zeichnet `spell_choices_draw` ([[UI, HUD & Menüs]]).
  - ~~Speichern: `element_save`, `element_load`~~ entfallen mit K54 (10.12.). Anzeige: ~~Zähler `element_hud_draw`~~ seit 10.12. (K55) die Elementkugeln im HUD ([[UI, HUD & Menüs]] `hud_orbs_draw`, mit den Zeichen `spr_elem_<id>`); `element_role_text` erklärt je Element Thema und Fähigkeiten (Elementfenster im Zauber-Reiter, [[UI, HUD & Menüs]]).
- `objects/ObjectElementParticle`: bleibt technisch das Pickup (Culling, Magnet, Telemetrie unverändert). `Create_0` macht daraus einen Partikel (`element`, `elem_value`, `elem_big`, Sprite `spr_elem_<id>`); `Step_0` fliegt Boss-Partikel im Bogen aus (`burst_time`); `Collision_ObjectPlayer` bucht Erfahrung (`xp_value`) und Element.
- `objects/ObjectMonster/Step_0`: Der Partikel entsteht vor dem Todeseffekt, damit der Körper in das Element seines Partikels zerfällt.
- `scripts/level_worlds`: Feld `elements` je Level (Gewichte der dominanten Elemente). Verteilung je Level: unten „Je Level“.
- `scripts/weapon_elements/weapon_elements.gml`: Elementarversionen des Waffenkerns (`weapon_element_definitions`, `weapon_element`, `weapon_element_apply`, `weapon_element_hit`, `weapon_element_vfx`). Das Element ist das erste des Knotens, der den Hit besitzt (`talent_big_active`). Seit K54: Wind, Erde, Licht und Dunkelheit spielen auf der Waffe den Archetyp der Formen (`fm_el_hit`, [[Zauber & Passiva]]); trägt der Knoten zwei Elemente, zündet jeder Waffentreffer zusätzlich ihre Reaktion (`rx_fused_pair`, je Gegner höchstens alle 1,5 s).
  - **Glutkern (Feuer):** +50 % Schaden, −22 % Tempo; Treffer entzünden, jeder vierte Treffer explodiert (Radius 72, 60 %), höchstens alle 0,35 s. Der Brand zählt für die Waffe, zeigt aber keine Tick-Zahlen (`burn_quiet`).
  - **Frostkern (Eis):** −10 % Schaden; Treffer unterkühlen, der dritte friert 1,2 s ein (danach 3,5 s kein erneutes Einfrieren), ein Treffer auf Gefrorene zersplittert sie mit doppeltem Schaden. Bosse werden nur leicht verlangsamt, nie eingefroren.
  - **Sturmkern (Blitz):** +8 % Tempo, −20 % Schaden; ein Treffer springt auf bis zu zwei weitere Gegner im Umkreis von 150 px über (55 % und 35 %), höchstens eine Kette alle 0,12 s.
  - Die Mindestabstände (`blast_gap`, `arc_gap`) gibt es, weil Mehrfachtreffer (Pfeilsalven, Schwerthiebe durch eine Gruppe) sonst bei jedem Einzeltreffer auslösen und das Bild unter Blitzen und Schadenszahlen begraben (Hordenaufnahme 28.11.).
  - Einhängepunkte: `talent_equipment_apply` (Tempo, Schaden), `apply_attack_damage` für Waffentreffer (Zauber-ID 0), die Bänder der Hits aus `scripts/hit_bands` (seit 10.12., K52: Rampe `heavy_ramp_el(weapon_element())`, Stahl oder Element), `weapon_fx_color` (seit 03.12.: Stahl oder Element des Knotens für Licht, Druckwelle und Entladung der Waffenklassen).
  - Farben seit 03.12. (K46) aus der zentralen Tabelle `scripts/style_colors` ([[Licht, Wetter & Effekte]]); `weapon_fx_color` holt Stahl von dort.
- Grafik: `tests/tools/art/build_elements.py` erzeugt je Element ein kleines (16 px) und ein großes (28 px) Sprite mit 6 Bildern, jedes mit eigener Silhouette und Bewegung (Flamme, Kristall, Blitz, Sichel, Stein, Stern, Kugel).
- Effekte in `scripts/fx_world`: `fx_enemy_death` (Zerfall nach Körpertyp, `fx_death_style`), `fx_boss_dissolve`, Glitzern, Magnetspur und Aufsammeln in der Farbe des Elements.

## Regeln
- **Ein Pickup, zwei Wirkungen:** Erfahrung wie die Münze (XP-Kurve unverändert) plus die Kugel seines Elements. Ein normaler Gegner hinterlässt genau einen Partikel im Wert 1.
- **Bosse:** Miniboss 10 große Partikel im Wert 6, Hauptboss 24 im Wert 10, ohne zusätzliche Erfahrung (die Bossbelohnung bleibt, wie sie war). Elemente nach Boss: Drache Feuer, Zwillingshexen Feuer und Eis, Runenwächter Blitz, sonst die Elemente des Levels.
- **Nur im Lauf (seit K54, 10.12.):** Kugeln, Elemente der Formen und der großen Knoten enden mit dem Lauf. Der Spielstand kennt keine Elemente mehr; die alte Datei `firstgame_slot<N>_elements.ini` wird nicht mehr gelesen oder geschrieben und bleibt liegen. Das Abschlussbild zeigt die gesammelten Partikel nur noch als Statistik des Laufs ([[Spielstände & Titelmenü]]).
- **Ziele einer Kugel:** Formen und ihre Fassungen ([[Zauber & Passiva]]) und die großen Knoten der Auto-Hits ([[Talente]]); höchstens zwei Elemente je Ziel, das zweite nur mit einer Reaktion (Fusion). Jeder eingesammelte Partikel zählt außerdem für die Laufstatistik (`run_totals().particles`, [[Weltkarte & Laufziele]]).

## Punktwolken (seit 29.11., sechster Auftrag)
- `element_particle_setup` setzt `cloud_n`, `cloud_r`, Farben und blendet das Symbol aus; `element_clouds_draw` (aus `ObjectController` `Draw_73`) zeichnet alle Wolken in einem Durchgang.
- `element_cloud_merge` (erster Schritt eines Partikels): schließt sich einer Wolke desselben Elements im Umkreis von 30 px an (höchstens 40 Punkte); nicht für Bosspartikel, fliegende oder angezogene Partikel, nicht im Altmodus.

## Seit 30.11.
- ~~Je Level höchstens zwei Elemente, je Akt drei~~ **Seit 10.12.** (Nutzer 09.12.: im ersten Akt jedes Element, je Level 2–3; `campaign_config` in `scripts/level_worlds`): Wald Feuer 40, Blitz 35, Wind 25; Tempel Erde 55, Licht 45; Versunkener Tempel Eis 55, Dunkelheit 45 (Zuordnung des Agenten, [[DECISIONS]]). Akt 2 und 3 behalten ihre zwei vom 30.11., bis ihre Level gebaut sind.


## Abhängigkeiten
[[Talente]] (große Knoten) · [[Zauber & Passiva]] (Formen, `scripts/forms`) · [[Progression & Level-up]] (Erfahrung, Magnet, Culling) · [[Klassen & Startwaffen]] (Auto-Hit) · [[Gegner & Spawns]] · [[Bosse]] · [[Level & Welten]] · [[Licht, Wetter & Effekte]] · [[UI, HUD & Menüs]]

## Bekannte Probleme
- Alle Zahlen (Bossmengen, Werte der Kerne, Kugelbedarf 60 und ×1,8) sind neue, ungetestete Designwerte; die Taktung der Kugeln ist noch nicht mit Bots gemessen.
- Für die sechs Paare aus Wind, Erde, Licht und Dunkelheit gibt es noch keine Reaktion; sie werden keine Fusion ([[Bugs & Ideen]]).
- Das Pickup heißt im Code weiter `ObjectElementParticle` und die Erfahrung `global.xp`; umbenannt wurde nichts, weil Tests, Telemetrie und Simulationen daran hängen.
