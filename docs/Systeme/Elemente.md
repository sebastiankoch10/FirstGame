---
tags: [system, elemente, progression]
updated: 2026-12-14
---
# Elemente

## Zweck
Elementarpartikel ersetzen seit 28.11. die Münzen: Ein Partikel gibt beim Aufsammeln Erfahrung für den Run (wie vorher die Münze), füllt das **Elementarbehältnis** seines Elements (nur im Lauf) und zählt auf das **Elementarkonto** seines Elements (dauerhaft im Spielstand). **Seit K57 (10.12. abends):** Ein volles Behältnis setzt der Spieler über das Ziehmenü auf eine der sechs Fähigkeiten ([[Zauber & Passiva]]); ein Element je Fähigkeit, ein neues ersetzt das alte. Soll: [[Progression & Builds]], „Elementarbehältnisse, Elementarkonto und Fusion“.

## Wichtige Dateien
- `scripts/elements/elements.gml`:
  - Daten: `element_definitions` (Feuer, Eis, Blitz, Wind, Erde, Licht, Dunkelheit; `ready` = hat eine eigene Waffenversion: die ersten drei), `element_config` (Bossmengen, Hervorhebung im HUD, seit K57 `level_share` 0,8, `elite_big` 3, `elite_value` 6, `save_interval` 20 s, `dev_stock` 5000).
  - Zustand `global.elem` (`element_state`): für den Lauf `run` (gesammelt), `pulse`, die Behältnisse (`orb_p`, `orb_full`, `orbs_done`, `drain`) (`node_els` der großen Knoten gab es K54–K58); dauerhaft `total` (Konto je Element), `seen` (einmal gefunden), `owned` und `active` (Versionen der großen Knoten, seit K59 wieder wie vor K54) mit `dirty`, `save_timer`, `loaded`. `element_reset_run` leert den Laufteil zu Beginn eines Laufs (und schließt ein offenes Ziehmenü).
  - Drops: `element_roll` (seit K57: mit `level_share` ein Element des Levels nach dessen Gewichten, sonst eines der übrigen, `element_foreign`; eigener Zufallsgenerator `element_rand`), `element_drop`, `element_particle_setup`, `element_boss_elements`, `element_boss_burst`, `element_elite_drop` (seit K57, aus `elite_on_death` in `scripts/survivor_balance`: `elite_big` große Partikel eines levelfremden Elements zu je `elite_value`, ohne Erfahrung).
  - Aufsammeln: `element_collect` → `element_gain` (Konto, Laufzähler, Behältnis, Laufstatistik; seit K56 auch die Partikel-Testknöpfe des HUD, [[UI, HUD & Menüs]]).
  - **Konto (seit K57, Code vor K54 zurück):** `element_load` liest beim Wählen eines Spielstands `firstgame_slot<N>_elements.ini` (`stock`, `seen`, seit K59 auch `owned` und `active`; Modus `save`); im Testmodus gilt ein eigener Vorrat von `dev_stock` je Element, alle gefunden (`dev`), ohne Spielstand `none`. Das erste Partikel eines neuen Elements meldet „Neues Element entdeckt“ (seit K59 wieder; `element_seen`, `element_hud_text` für die Leiste des Talent-Reiters). `element_save` schreibt nur im Modus `save`: alle `save_interval` Sekunden, wenn sich etwas geändert hat (`element_step`), beim Tod, beim Sieg, am Lauf-Ende, beim Wechsel des Spielstands und in `savegame_flush`. `element_stock`, `element_account_total` (Summe für den Bogen im HUD und die Karte im Titelmenü), `element_spend` (für K59).
  - **Elementarbehältnisse (seit K55, im Code noch `orb`):** Jedes aufgesammelte Partikel füllt das Behältnis seines Elements (`element_orb_add`; Stand `orb_p`, `orb_full`, `orbs_done`). Ein volles bleibt voll, weitere Partikel füllen es nicht. Bedarf `element_orb_need`: erstes Behältnis `first` Partikel, jedes weitere ×`grow` (`element_orb_config`, vorläufige Schätzung). `element_orb_state` gibt `{fill, full, drain}`; `element_orb_spend` leert ein volles und lässt es in `ELEMENT_DRAIN_S` (0,7 s) sichtbar auslaufen; `element_orbs_full` listet die vollen. Zurückgesetzt mit dem Lauf.
  - **Ziehmenü (seit K57, `scripts/element_drag`, Präfix `edrag_`):** `edrag_step` (in `ObjectController` `Step_0` vor der Weltkarte) öffnet bei einem Klick auf ein volles Behältnis im Bogen (`hud_orb_at`) oder mit Pad X (erstes volles) und pausiert den Lauf (`global.game_paused` ohne normale Pause). Loslassen über einem Platz, ein Klick auf einen Platz, Enter oder A verknüpfen (`edrag_link`: `fm_give`, `element_orb_spend`, Meldung); Rechtsklick, Esc oder B schließen, das Behältnis bleibt voll. LB/RB oder ein Klick auf ein anderes volles Behältnis wechseln das Element. `edrag_draw` zeichnet aus `ui_modal_draw` ([[UI, HUD & Menüs]]). Der Kugelschritt von K54 (`element_orb_options`, `element_orb_take`) ist entfernt.
  - Anzeige: der Bogen im HUD ([[UI, HUD & Menüs]] `hud_orbs_draw`, Zeichen `spr_elem_<id>`), die Kontokarte im Titelmenü ([[Spielstände & Titelmenü]]); `element_role_text` erklärt je Element Thema und Fähigkeiten (Elementfenster im Zauber-Reiter, [[UI, HUD & Menüs]]).
- `objects/ObjectElementParticle`: bleibt technisch das Pickup (Culling, Magnet, Telemetrie unverändert). `Create_0` macht daraus einen Partikel (`element`, `elem_value`, `elem_big`, Sprite `spr_elem_<id>`); `Step_0` fliegt Boss-Partikel im Bogen aus (`burst_time`); `Collision_ObjectPlayer` bucht Erfahrung (`xp_value`) und Element.
- `objects/ObjectMonster/Step_0`: Der Partikel entsteht vor dem Todeseffekt, damit der Körper in das Element seines Partikels zerfällt.
- `scripts/level_worlds`: Feld `elements` je Level (Gewichte der dominanten Elemente). Verteilung je Level: unten „Je Level“.
- `scripts/weapon_elements/weapon_elements.gml`: Elementarversionen des Waffenkerns (`weapon_element_definitions`, `weapon_element`, `weapon_element_apply`, `weapon_element_hit`, `weapon_element_vfx`). Das Element ist die aktive Version des Knotens, der den Hit besitzt (`talent_big_active`, seit K59 wieder gekauft aus dem Konto, [[Talente]]). Seit K54: Wind, Erde, Licht und Dunkelheit spielen auf der Waffe den Archetyp der Formen (`fm_el_hit`, [[Zauber & Passiva]]). Die Fusion zweier Elemente auf einem Knoten (K54–K58, `rx_fused_pair` je Waffentreffer) ist entfernt.
  - **Glutkern (Feuer):** +50 % Schaden, −22 % Tempo; Treffer entzünden, jeder vierte Treffer explodiert (Radius 72, 60 %), höchstens alle 0,35 s. Der Brand zählt für die Waffe, zeigt aber keine Tick-Zahlen (`burn_quiet`).
  - **Frostkern (Eis):** −10 % Schaden; Treffer unterkühlen, der dritte friert 1,2 s ein (danach 3,5 s kein erneutes Einfrieren), ein Treffer auf Gefrorene zersplittert sie mit doppeltem Schaden. Bosse werden nur leicht verlangsamt, nie eingefroren.
  - **Sturmkern (Blitz):** +8 % Tempo, −20 % Schaden; ein Treffer springt auf bis zu zwei weitere Gegner im Umkreis von 150 px über (55 % und 35 %), höchstens eine Kette alle 0,12 s.
  - Die Mindestabstände (`blast_gap`, `arc_gap`) gibt es, weil Mehrfachtreffer (Pfeilsalven, Schwerthiebe durch eine Gruppe) sonst bei jedem Einzeltreffer auslösen und das Bild unter Blitzen und Schadenszahlen begraben (Hordenaufnahme 28.11.).
  - Einhängepunkte: `talent_equipment_apply` (Tempo, Schaden), `apply_attack_damage` für Waffentreffer (Zauber-ID 0), die Bänder der Hits aus `scripts/hit_bands` (seit 10.12., K52: Rampe `heavy_ramp_el(weapon_element())`, Stahl oder Element), `weapon_fx_color` (seit 03.12.: Stahl oder Element des Knotens für Licht, Druckwelle und Entladung der Waffenklassen).
  - Farben seit 03.12. (K46) aus der zentralen Tabelle `scripts/style_colors` ([[Licht, Wetter & Effekte]]); `weapon_fx_color` holt Stahl von dort.
- Grafik: `tests/tools/art/build_elements.py` erzeugt je Element ein kleines (16 px) und ein großes (28 px) Sprite mit 6 Bildern, jedes mit eigener Silhouette und Bewegung (Flamme, Kristall, Blitz, Sichel, Stein, Stern, Kugel).
- Effekte in `scripts/fx_world`: `fx_enemy_death` (Zerfall nach Körpertyp, `fx_death_style`), `fx_boss_dissolve`, Glitzern, Magnetspur und Aufsammeln in der Farbe des Elements.

## Regeln
- **Ein Pickup, drei Wirkungen:** Erfahrung wie die Münze (XP-Kurve unverändert), das Behältnis und das Konto seines Elements. Ein normaler Gegner hinterlässt genau einen Partikel im Wert 1; eine Elite zusätzlich drei große eines levelfremden Elements (K57).
- **Bosse:** Miniboss 10 große Partikel im Wert 6, Hauptboss 24 im Wert 10, ohne zusätzliche Erfahrung (die Bossbelohnung bleibt, wie sie war). Elemente nach Boss: Drache Feuer, Zwillingshexen Feuer und Eis, Runenwächter Blitz, sonst die Elemente des Levels.
- **Im Lauf und dauerhaft (seit K57):** Behältnisse und die Elemente der Fähigkeiten enden mit dem Lauf; das Konto bleibt im Spielstand (`firstgame_slot<N>_elements.ini`, vor K54 dieselbe Datei). Das Abschlussbild zeigt die gesammelten Partikel als Statistik des Laufs ([[Spielstände & Titelmenü]]).
- **Ziele eines Behältnisses:** nur die sechs Fähigkeiten, die aus einer Form stammen ([[Zauber & Passiva]] `fm_can_take`); ein Element je Fähigkeit, ein anderes ersetzt es. Keine Fusion durch ein Behältnis; eine Fusion aus zwei aktiven auf Rang 9 (seit K58) nimmt kein Element, das Ziehmenü zeigt sie gesperrt mit beiden Elementzeichen und „Eine Fusion behaelt ihre beiden Elemente.“, keine großen Knoten (seit K59 kaufen sie Versionen aus dem Konto, [[Talente]]). Jeder eingesammelte Partikel zählt außerdem für die Laufstatistik (`run_totals().particles`, [[Weltkarte & Laufziele]]).
- **Elemente je Level (seit K57):** Alle sieben fallen in jedem Level; die des Levels etwa 80 % (`level_share`), die übrigen den Rest.

## Punktwolken (seit 29.11., sechster Auftrag)
- `element_particle_setup` setzt `cloud_n`, `cloud_r`, Farben und blendet das Symbol aus; `element_clouds_draw` (aus `ObjectController` `Draw_73`) zeichnet alle Wolken in einem Durchgang.
- `element_cloud_merge` (erster Schritt eines Partikels): schließt sich einer Wolke desselben Elements im Umkreis von 30 px an (höchstens 40 Punkte); nicht für Bosspartikel, fliegende oder angezogene Partikel, nicht im Altmodus.

## Seit 30.11.
- ~~Je Level höchstens zwei Elemente, je Akt drei~~ **Seit 10.12.** (Nutzer 09.12.: im ersten Akt jedes Element, je Level 2–3; `campaign_config` in `scripts/level_worlds`): Wald Feuer 40, Blitz 35, Wind 25; Tempel Erde 55, Licht 45; Versunkener Tempel Eis 55, Dunkelheit 45 (Zuordnung des Agenten, [[DECISIONS]]). Akt 2 und 3 behalten ihre zwei vom 30.11., bis ihre Level gebaut sind.


- **Tempel (Probe) · K66 (14.12.2026):** Die Wolken zeigen dort die gemalten Lichtpunkte von Codex. Jeder vierte Punkt ist weiß wie Erfahrung. Das Elementarbehältnis lässt sich in der Probe nicht öffnen (`edrag_can_open`), die Formen bleiben neutral.

## Abhängigkeiten
[[Talente]] (große Knoten) · [[Zauber & Passiva]] (Formen, `scripts/forms`) · [[Progression & Level-up]] (Erfahrung, Magnet, Culling) · [[Klassen & Startwaffen]] (Auto-Hit) · [[Gegner & Spawns]] · [[Bosse]] · [[Level & Welten]] · [[Licht, Wetter & Effekte]] · [[UI, HUD & Menüs]]

## Bekannte Probleme
- Alle Zahlen (Bossmengen, Werte der Kerne, Bedarf der Behältnisse 60 und ×1,8, 80/20, Elite-Abwurf 3 × 6) sind neue, ungetestete Designwerte; die Taktung der Behältnisse ist noch nicht mit Bots gemessen.
- Für die sechs Paare aus Wind, Erde, Licht und Dunkelheit gibt es noch keine Reaktion; sie werden keine Fusion ([[Bugs & Ideen]]).
- Das Pickup heißt im Code weiter `ObjectElementParticle` und die Erfahrung `global.xp`; umbenannt wurde nichts, weil Tests, Telemetrie und Simulationen daran hängen.
