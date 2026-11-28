---
tags: [system, talente]
updated: 2026-11-28
---
# Talente

## Zweck
Datengetriebene Talentbäume: ein allgemeiner Baum mit 11 kleinen Knoten und je 8 pro Klasse, dazu je Klasse ein großer Knoten mit Elementarversionen (seit 28.11.). Seit 28.11. Reiter „Talente“ des Pausemenüs ([[UI, HUD & Menüs]]); Taste T öffnet ihn direkt.

## Wichtige Dateien
- `scripts/talents/talents.gml`:
  - `talent_config` (Punktequelle, `persistent`), `talent_definitions`
  - Regeln: `talent_block_reason`, `talent_invest`, `talent_stat` (addiert auch die Waffen-Upgrades über `weapon_upgrade_stat`, siehe [[Klassen & Startwaffen]])
  - Wirkung: `talent_equipment_apply`, Oberfläche: `talent_menu_*`
  - Bots: `talent_bot_invest`
- Klassenmechaniken in `scripts/master_combat` und `scripts/class_weapons`.
- Design und vollständige Doku: [[Progression & Builds]]. Test: `tests/feature_harness.gml`.

- Seit 26.11. liefert `talent_persistent()` in Test- und Review-Sitzungen false (`dev_session_active`), damit dort nichts in `firstgame_talents.ini` landet.

## Große Knoten (seit 28.11.)
- **Zwei Knotengrößen:** kleine Knoten (`talent_definitions`, kosten Talentpunkte) und große Knoten (`talent_big_definitions`). Ein großer Knoten kann jedes Element annehmen; je Klasse gibt es zuerst einen, den Waffenkern (`s_core` Elementarklinge, `m_core` Elementarstab, `r_core` Elementarsehne; `talent_core_id`).
- **Erreichen, erwerben, wechseln:**
  - erreicht ist ein Knoten, wenn seine Voraussetzung im Klassenbaum erfüllt ist oder schon eine Version erworben wurde (`talent_big_reached`); ein erworbener Knoten bleibt auch im neuen Run und nach einem Respec;
  - eine Version kostet 500 Partikel ihres Elements (`talent_big_buy`, `talent_big_block_reason`) und bleibt für immer;
  - aktiv ist genau eine (`talent_big_active`); der Wechsel ist kostenlos und wirkt sofort (`talent_big_set_active`, −1 schaltet den Knoten ab).
- **Wirkung:** `talent_equipment_apply` ruft `weapon_element_apply`; die Mechanik steht in [[Elemente]].
- **Bewegungstalente (seit 28.11.):** `g_leap` „Weiter Sprung“ (+6 % Sprungweite, Erholung nach Landung und Rolle 8 % kürzer, je Rang) und `g_roll` „Gewandte Rolle“ (+6 % Ausweichdistanz je Rang), beide 3 Ränge, Voraussetzung „Zweiter Atem“ 1. Gelesen in `movement_step` ([[Spieler & Bewegung]]).
- **Elementarkugeln (seit 28.11.):** `talent_orbs_draw` zeigt unten im allgemeinen Baum je Element eine große Kugel: entdeckt oder nicht, Bestand als Zahl und Füllstand (gemessen am Preis einer Version), Punkt für eine erworbene und weißer Ring für die aktive Version des Waffenkerns; Tooltip `talent_orb_tooltip_draw`.
- **Oberfläche:** runder, größerer Knoten unten rechts im Klassenbaum, leuchtet in der Farbe der aktiven Version; darunter je Version eine kleine Kugel (dunkel = nicht erworben, farbig = erworben, weißer Ring = aktiv). Klick auf eine Kugel kauft oder wechselt (`talent_big_draw`, `talent_big_tooltip_draw`, Abfrage in `talent_menu_step`).

## Abhängigkeiten
[[Elemente]] · [[Zauber & Passiva]] (`apply_passives`) · [[Klassen & Startwaffen]] · [[Ausrüstung]] (gemeinsamer Bildschirm) · [[UI, HUD & Menüs]] · [[Progression & Level-up]]

## Persistenz
- Seit 2026-11-25 gibt es zwei Punkte-Töpfe: Punkte von Hauptbossen sind dauerhaft (`talent_ranks_meta`, je Klasse in `firstgame_talents.ini`, nur im Projekt „FirstGame“), Punkte aus Levelaufstiegen gelten nur im laufenden Run. Minibosse geben derzeit 0 Punkte (`miniboss_points`).
- `talent_persistent()`, `talent_respec()` per Taste R. Speicherort: [[Speichern & Einstellungen]].
- **Talentkarte (seit 28.11.):** `talent_menu_layout(_local)` legt beide Bäume, den großen Knoten und die Elementarkugeln auf eine Karte (1220 × 850 px), die größer ist als der Reiter; `talent_map_pan`, `talent_map_step` (ziehen mit der Maus auf freier Fläche oder mit rechter / mittlerer Taste, Mausrad, W A S D), `talent_map_draw` (zeichnet in eine Surface, damit die Karte sauber am Rand endet; Tooltips darüber). `talent_menu_open` öffnet das Pausemenü im Reiter Talente, `talent_menu_step` behandelt nur noch die Taste T und das Ablegen eines gezogenen Gegenstands mit Escape. Keine neuen Talente, keine neuen Werte.

- **Punktetakt seit 28.11.:** `first_point_level` 2, `level_interval` 2 (vorher 4 und 4), weil es etwa halb so viele Stufen gibt; im Altmodus bleibt der alte Takt.

## Offene Entscheidungen
- Entschieden am 25.11.: dauerhaft (nur Hauptboss-Punkte) und Respec per Taste R, siehe „Persistenz“ und [[DECISIONS]].
- Punktetempo
- Zahlenwerte (neue Designwerte, nicht ausbalanciert)
