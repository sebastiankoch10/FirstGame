---
tags: [system, progression]
updated: 2026-12-19
---
# Progression & Level-up

## Zweck
Erfahrung über Elementarpartikel (bis 27.11. Münzen), Levelaufstieg, Zauberwahl, Truhen, Magnet-Orb.

Die zusätzliche Grafiklieferung für [[Assets & Pipeline#2.7 Tempel (Probe) · K66 (14.12.2026)|Tempel (Probe)]] unterscheidet die sichtbaren Elementwolken von der alten Münzmaske. Seit dem 15.12. (K67) zeigen die Elementwolken in jedem Level ihre gemalten Lichtpunkte; Truhe, Magnetkugel, Trank und Bombe sind ebenfalls gemalt ([[Level & Welten]]).

## Wichtige Dateien
- `scripts/spell_v2`: `progression_try_level` (zwischen zwei Stufen mindestens 6 s). Seit 01.12. (K4) gehen die Stufen nach vollem, erwachtem Build weiter, dann ohne Wahl und nur mit dem Stufenwachstum (`level_growth`); Talentpunkte kommen nur vom Kontolevel ([[Spielstände & Titelmenü]]); `talent_on_level` und der Altmodus sind seit 05.12. gelöscht.
- XP-Kurve über `progression_cost`. Details in `docs/_archive/berichte/QA_PROJECT_INVENTORY.md`.
- **Seit 28.11. ist die Münze ein Elementarpartikel** ([[Elemente]]): gleiche Erfahrung; sie füllt das Elementarbehältnis ihres Elements und seit K57 (10.12. abends) wieder das dauerhafte Elementarkonto. Objekt, Culling und Magnet sind unverändert.
- **Stufenaufstieg seit K57 (10.12. abends) wieder nur drei Karten:** Der Kugelschritt von K54 ist entfernt; volle Behältnisse setzt der Spieler jederzeit über das Ziehmenü ein (`scripts/element_drag`, [[Elemente]]).
- Objekte: `objects/ObjectElementParticle` (Elementarpartikel, technischer Name unverändert), `ObjectMagnetOrb` (Bossbelohnung oder Fundstück über `run_pickup_spawn`), `ObjectChest` (Bossbelohnung, löst eine Zauberwahl aus).
  - **Münz-Culling** (seit 26.11., `particle_cull_step` in `scripts/combat_feedback`, Aufruf in `ObjectController/Step_0`): Münzen verfallen nie und haben keine Obergrenze. Alle 10 Bilder werden Münzen außerhalb von Bildausschnitt plus Rand (mindestens 260 px, mindestens der Sammelradius) deaktiviert und im Ausschnitt wieder aktiviert. Wert, Position und Anzahl bleiben gleich; `magnet_collect` und `reset_round` aktivieren zuerst alle Münzen. Gemessen mit 2.500 liegenden Münzen: 56,7 → 66,7 FPS unbegrenzt. Wichtig für neuen Code: `instance_number(ObjectElementParticle)` und `with(ObjectElementParticle)` sehen nur aktive Münzen; wer alle braucht, ruft vorher `instance_activate_object(ObjectElementParticle)` auf.
- `scripts/handle_chest_selection` leitet an `spell_choices_v2` weiter.
- **Seit 27.11.:** Münzen außerhalb des Aufsammelquadrats verlassen ihren Step sofort (gleiches Verhalten, weniger Rechenzeit); Glitzern, Magnetspur, Aufsammelfunken und der Level-up-Effekt kommen aus `scripts/fx_world` ([[Licht, Wetter & Effekte]]).
- **Angebot:** `spell_choices_v2` bietet nur aktive und passive Fähigkeiten an (die Waffenkarte `id -2` ist seit 28.11. entfernt). Seit 10.12. (K54) sind das die zehn aktiven und fünf passiven Formen; hat eine Form schon ein Element genommen, gilt das Upgrade dem Eintrag, wie er jetzt ist (Geschoss als Feuerball, `fm_entry_of_form`). Die Fusionskarte auf Rang 9 (mit K54 entfallen) ist seit K58 zurück: Stehen zwei aktive verschiedener Elemente mit Reaktion auf Rang 9, ist sie bei jedem Stufenaufstieg eine der drei Karten (`rx_offers`, Abzeichen „FUSION“); die Gabe bleibt. Seit K72 (18.12.) steigt eine Fusion von Rang 1 bis 9 über Karten im selben Angebot (`fmc_fusion_offers` in `scripts/form_choices`, Typ `fusionrank`, Abzeichen „FUSION“ oder „WAHLRANG“); auf Rang 3, 6 und 9 folgt das Fenster mit ihren zwei Veränderungen (`fmc_fusion_take`). Wahlränge der Formen: [[Zauber & Passiva]]. Ist nichts mehr wählbar, erscheint die Karte „Build vollstaendig“ (`id -1`).
- **Neu würfeln (seit 19.12.2026, K76, Soll in [[Progression & Builds]]):** Im Stufenaufstieg zieht `spell_reroll` (`scripts/spell_choices_v2`) neue Karten nach denselben Regeln, 3 Mal je Lauf (`REROLL_PER_RUN`, `global.reroll_left`, gesetzt in `reset_round`); kommen dieselben Karten, versucht es bis zu viermal. Nicht bei der Truhe, nicht in der Wahl eines Wahlrangs, nicht auf der Infokarte (`spell_reroll_can`). Bedienung: Taste R (dort frei), Y am Pad (`pad_action_buttons` „reroll“; die Talente öffnen im Stufenaufstieg nicht) oder der Knopf unten rechts mit Taste und Restzahl (`spell_reroll_draw` in `scripts/spell_ui_v2`, Abfrage im `ObjectController` Step vor der Bestätigung). Prüfung: Suite `feature`.
- Talentpunkte kommen seit 30.11. aus der Kontostufe des Spielstands, nicht aus dem Lauf ([[Spielstände & Titelmenü]], [[Talente]]).
- `scripts/progression_audit`: speichert Messpunkte des Runs als JSON (siehe [[Speichern & Einstellungen]]).

- **Tempo seit 01.12. (K4, erste Werte):** `progression_config().scale` = 0,45 multipliziert jede Stufe (außer im Altmodus); damit erreichen Bots in Akt 1 Level 1 bei Minute 30 Stufe 63–72 (Kontostufe 7) bzw. 48–62 (neues Konto), Ziel des Nutzers 60–90. Messung: `QA/data/balance-2026-12-01/`.
- **Seit 03.12. (K33, Bot-Messung):** `scale` = 0,85 (Stufe bei Minute 30 lag bei 92–120 statt 60–90, mit 0,6 noch bei 87–104); die schnellen ersten Stufen haben eigene Kosten und bleiben. Messung und Einstellung T1: `QA/data/balance-2026-12-03/README.md`.
- **Weniger, größere Level-ups (seit 28.11.):** `progression_cost` kostet je Stufe so viel wie 113/59 alte Stufen zusammen (`progression_stretch`, alte Kurve in `progression_cost_base`); 59 Stufen kosten exakt, was vorher 113 kosteten. Jede Stufe bringt zusätzlich Stufenwachstum ([[Zauber & Passiva]]). Talentpunkte ab Stufe 2 alle 2 Stufen ([[Talente]]).


## Schneller Anfang (seit 01.12.2026, seit 03.12. nur die erste Minute)
- `progression_cost` nimmt für die Stufen 1–3 `progression_config().early_costs` (3, 10, 16 Partikel) und lässt die Stufen 4–6 in die gewohnte Kurve übergehen (`progression_early_cost`, `bridge` 3, `bridge_step` 20); ab Stufe 7 gilt `progression_cost_normal`, die Kurve ohne diesen Anfang. Bis 03.12. (K41, Nutzer: 16 Fähigkeitsränge in Minute 3 waren zu viele) waren es sechs schnelle Stufen (3–34 Partikel) und sechs Übergangsstufen.
- `spell_choices_v2`: In den ersten sechs Level-ups (`early_offers`) zeigt das Angebot zwei neue Fähigkeiten und ein Upgrade.
- Drei Leben je Lauf: [[Spielablauf & Zustände]].

## Abhängigkeiten
[[Zauber & Passiva]] · [[Talente]] · [[Bosse]] (Belohnung) · [[UI, HUD & Menüs]] · [[Klassen & Startwaffen]]

## Bekannte Probleme
- `progression_audit` schreibt im normalen Spiel an 11 festen Zeitpunkten je Run (Minute 1 bis 30) eine kleine JSON-Datei. Das ist gewollt, denn so entstehen Messdaten echter Läufe für die Kalibrierung. Geprüft am 26.11.: kein Leistungsproblem, Entwicklungssitzungen schreiben nichts.
