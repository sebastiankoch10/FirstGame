---
tags: [system, elemente, progression]
updated: 2026-12-10
---
# Elemente

## Zweck
Elementarpartikel ersetzen seit 28.11. die Münzen: Ein Partikel gibt beim Aufsammeln Erfahrung für den Run (wie vorher die Münze) **und** zählt dauerhaft für sein Element. Der Bestand schaltet nur Elementarversionen großer Talentknoten frei ([[Talente]]); die aktive Version verändert den Auto-Hit der Klasse. Soll: [[Progression & Builds]], Abschnitt „Elementarsystem“.

## Wichtige Dateien
- `scripts/elements/elements.gml`:
  - Daten: `element_definitions` (Feuer, Eis, Blitz, Wind, Erde, Licht, Dunkelheit; `ready` = hat schon Versionen: die ersten drei), `element_config` (Speicherdatei, Bossmengen, Testbestand).
  - Zustand `global.elem` (`element_state`): `total` (dauerhafter Bestand), `run` (in diesem Run gesammelt), `seen` (entdeckt), `owned` und `active` (Versionen großer Knoten).
  - Drops: `element_roll` (Element nach den Gewichten des Levels, eigener Zufallsgenerator), `element_drop`, `element_particle_setup`, `element_boss_elements`, `element_boss_burst`.
  - Aufsammeln: `element_collect`; Ausgeben: `element_spend` (nur durch `talent_big_buy`).
  - **Elementkugeln (seit 10.12., K55; [[Progression & Builds]] „Formen und Elementkugeln“):** Jedes aufgesammelte Partikel füllt zusätzlich die Kugel seines Elements (`element_orb_add` in `element_collect`; Stand `orb_p`, `orb_full`, `orbs_done` in `element_state`). Eine volle Kugel bleibt voll, weitere Partikel ihres Elements füllen sie nicht. Bedarf `element_orb_need`: erste Kugel `first` Partikel, jede weitere ×`grow` (`element_orb_config`, vorläufige Schätzung, Messung mit Bots in K54); `element_orb_state` gibt Füllung und „voll“. Zurückgesetzt mit dem Lauf (`element_reset_run`). Ausgegeben werden volle Kugeln erst mit K54.
  - Speichern: `element_save`, `element_load`, `element_persistent` (Regel wie bei den Talenten); Anzeige: ~~Zähler `element_hud_draw`~~ seit 10.12. (K55) die Elementkugeln im HUD ([[UI, HUD & Menüs]] `hud_orbs_draw`, mit den Zeichen `spr_elem_<id>`); `element_role_text` erklärt je Element Thema und Fähigkeiten (Elementfenster im Zauber-Reiter, [[UI, HUD & Menüs]]).
- `objects/ObjectElementParticle`: bleibt technisch das Pickup (Culling, Magnet, Telemetrie unverändert). `Create_0` macht daraus einen Partikel (`element`, `elem_value`, `elem_big`, Sprite `spr_elem_<id>`); `Step_0` fliegt Boss-Partikel im Bogen aus (`burst_time`); `Collision_ObjectPlayer` bucht Erfahrung (`xp_value`) und Element.
- `objects/ObjectMonster/Step_0`: Der Partikel entsteht vor dem Todeseffekt, damit der Körper in das Element seines Partikels zerfällt.
- `scripts/level_worlds`: Feld `elements` je Level (Gewichte der dominanten Elemente). Verteilung je Level: unten „Je Level“.
- `scripts/weapon_elements/weapon_elements.gml`: Elementarversionen des Waffenkerns (`weapon_element_definitions`, `weapon_element`, `weapon_element_apply`, `weapon_element_hit`, `weapon_element_vfx`).
  - **Glutkern (Feuer):** +50 % Schaden, −22 % Tempo; Treffer entzünden, jeder vierte Treffer explodiert (Radius 72, 60 %), höchstens alle 0,35 s. Der Brand zählt für die Waffe, zeigt aber keine Tick-Zahlen (`burn_quiet`).
  - **Frostkern (Eis):** −10 % Schaden; Treffer unterkühlen, der dritte friert 1,2 s ein (danach 3,5 s kein erneutes Einfrieren), ein Treffer auf Gefrorene zersplittert sie mit doppeltem Schaden. Bosse werden nur leicht verlangsamt, nie eingefroren.
  - **Sturmkern (Blitz):** +8 % Tempo, −20 % Schaden; ein Treffer springt auf bis zu zwei weitere Gegner im Umkreis von 150 px über (55 % und 35 %), höchstens eine Kette alle 0,12 s.
  - Die Mindestabstände (`blast_gap`, `arc_gap`) gibt es, weil Mehrfachtreffer (Pfeilsalven, Schwerthiebe durch eine Gruppe) sonst bei jedem Einzeltreffer auslösen und das Bild unter Blitzen und Schadenszahlen begraben (Hordenaufnahme 28.11.).
  - Einhängepunkte: `talent_equipment_apply` (Tempo, Schaden), `apply_attack_damage` für Waffentreffer (Zauber-ID 0), die Bänder der Hits aus `scripts/hit_bands` (seit 10.12., K52: Rampe `heavy_ramp_el(weapon_element())`, Stahl oder Element), `weapon_fx_color` (seit 03.12.: Stahl oder Element des Knotens für Licht, Druckwelle und Entladung der Waffenklassen).
  - Farben seit 03.12. (K46) aus der zentralen Tabelle `scripts/style_colors` ([[Licht, Wetter & Effekte]]); `weapon_fx_color` holt Stahl von dort.
- Grafik: `tests/tools/art/build_elements.py` erzeugt je Element ein kleines (16 px) und ein großes (28 px) Sprite mit 6 Bildern, jedes mit eigener Silhouette und Bewegung (Flamme, Kristall, Blitz, Sichel, Stein, Stern, Kugel).
- Effekte in `scripts/fx_world`: `fx_enemy_death` (Zerfall nach Körpertyp, `fx_death_style`), `fx_boss_dissolve`, Glitzern, Magnetspur und Aufsammeln in der Farbe des Elements.

## Regeln
- **Ein Pickup, zwei Wirkungen:** Erfahrung wie die Münze (XP-Kurve unverändert) plus Elementarbestand. Ein normaler Gegner hinterlässt genau einen Partikel im Wert 1.
- **Bosse:** Miniboss 10 große Partikel im Wert 6, Hauptboss 24 im Wert 10, ohne zusätzliche Erfahrung (die Bossbelohnung bleibt, wie sie war). Elemente nach Boss: Drache Feuer, Zwillingshexen Feuer und Eis, Runenwächter Blitz, sonst die Elemente des Levels.
- **Dauerhaft:** Bestand, entdeckte Elemente, erworbene und aktive Versionen stehen in der Elementdatei des Spielstands, `firstgame_slot<N>_elements.ini` ([[Spielstände & Titelmenü]]); gespeichert wird beim Kauf, beim Wechsel, bei Spielende und sonst alle 20 s, solange Partikel hereinkommen.
- **Einziger Verwendungszweck des Bestands** sind die Versionen der großen Talentknoten (je Klasse zwei, [[Talente]]); Zauber nehmen keine Elemente an (Nutzerentscheidung 29.11.). Jeder eingesammelte Partikel zählt außerdem für die Laufstatistik (`run_totals().particles`, [[Weltkarte & Laufziele]]).
- **Testmodus und Review:** lesen und schreiben den echten Stand nie; sie starten mit 5.000 Partikeln je verfügbarem Element, damit sich alle Versionen ausprobieren lassen.
  - `element_load` kennt drei Sitzungsarten (`loaded`: `save` echtes Spiel, `dev` Testmodus und Review, `none` umbenannte Test- und Simulationsbuilds). Beim Wechsel der Art wird der Zustand neu aufgebaut; `element_save` schreibt nur einen Zustand, der aus der Datei geladen wurde. So gelangt der Testbestand nie in den echten Stand (geprüft in der Feature-Suite).

## Punktwolken (seit 29.11., sechster Auftrag)
- `element_particle_setup` setzt `cloud_n`, `cloud_r`, Farben und blendet das Symbol aus; `element_clouds_draw` (aus `ObjectController` `Draw_73`) zeichnet alle Wolken in einem Durchgang.
- `element_cloud_merge` (erster Schritt eines Partikels): schließt sich einer Wolke desselben Elements im Umkreis von 30 px an (höchstens 40 Punkte); nicht für Bosspartikel, fliegende oder angezogene Partikel, nicht im Altmodus.

## Seit 30.11.
- ~~Je Level höchstens zwei Elemente, je Akt drei~~ **Seit 10.12.** (Nutzer 09.12.: im ersten Akt jedes Element, je Level 2–3; `campaign_config` in `scripts/level_worlds`): Wald Feuer 40, Blitz 35, Wind 25; Tempel Erde 55, Licht 45; Versunkener Tempel Eis 55, Dunkelheit 45 (Zuordnung des Agenten, [[DECISIONS]]). Akt 2 und 3 behalten ihre zwei vom 30.11., bis ihre Level gebaut sind.


## Testmodus (seit 01.12.2026)
- `element_unlimited` (gleich `dev_session_active`): `element_stock` liefert 999 999, `element_spend` gelingt ohne Abzug, `element_seen` zeigt jedes Element als gefunden. Der Bestand einer Testsitzung wird nie gespeichert.

## Abhängigkeiten
[[Talente]] (große Knoten) · [[Progression & Level-up]] (Erfahrung, Magnet, Culling) · [[Klassen & Startwaffen]] (Auto-Hit) · [[Gegner & Spawns]] · [[Bosse]] · [[Level & Welten]] · [[Licht, Wetter & Effekte]] · [[UI, HUD & Menüs]]

## Bekannte Probleme
- Alle Zahlen (Kosten 500 je Version, Bossmengen, Werte der drei Kerne) sind neue, ungetestete Designwerte; die Bot-Simulationen kennen das System noch nicht.
- Wind, Erde, Licht und Dunkelheit haben Daten und Grafik, aber noch keine Versionen und fallen nirgends.
- Das Pickup heißt im Code weiter `ObjectElementParticle` und die Erfahrung `global.xp`; umbenannt wurde nichts, weil Tests, Telemetrie und Simulationen daran hängen.
