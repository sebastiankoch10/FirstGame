---
tags: [system, talente]
updated: 2026-11-29
---
# Talente

## Zweck
Datengetriebene Talentbäume: ein allgemeiner Baum mit 11 kleinen Knoten, je Klasse 10–11 kleine Knoten (davon drei für den Auto-Hit-Pfad, seit 29.11.), dazu je Klasse ein großer Knoten mit Elementarversionen (seit 28.11.). Reiter „Talente“ des Pausemenüs ([[UI, HUD & Menüs]]); Taste T öffnet ihn direkt.

## Wichtige Dateien
- `scripts/talents/talents.gml`:
  - `talent_config` (Punktequelle, `persistent`), `talent_definitions`
  - Regeln: `talent_block_reason`, `talent_invest`, `talent_stat`
  - Wirkung: `talent_equipment_apply`; Bereich eines Knotens auf dem Feld: `talent_area` (Kampf, Magie, Bewegung, Überleben)
  - Auto-Hit-Pfad (seit 29.11.): Knoten `*_hit2|3|4` mit `hit:` und `fx:{weapon_hit:1}`; `weapon_hits_unlocked()` liefert 1–4 (Altmodus immer 4), gelesen in `class_weapon_step` und `master_combat`
  - Bots: `talent_bot_invest`
- `scripts/talent_v3/talent_v3.gml` (seit 29.11., Oberfläche): `talent_menu_layout`, `tv3_nodes` (legt die Orbs je Bereich in ein Raster: Tiefe nach außen, Pfade in Reihen), `tv3_node_state`, `talent_map_step`, `tv3_action`, `talent_map_draw`, `tv3_card_draw` (Detailkarte, „Braucht: …“), `tv3_preview_draw` (gezeichnete Vorschau, Schleife 2,4 s), Ring der Elemente am großen Knoten (`tv3_radial_*`). `talent_menu_step` in `talents.gml` schließt den Ring mit Esc.
- Klassenmechaniken in `scripts/master_combat` und `scripts/class_weapons`.
- Design und vollständige Doku: [[Progression & Builds]]. Test: `tests/feature_harness.gml`.

- Seit 26.11. liefert `talent_persistent()` in Test- und Review-Sitzungen false (`dev_session_active`), damit dort nichts in `firstgame_talents.ini` landet.

## Große Knoten (seit 28.11.)
- **Zwei Knotengrößen:** kleine Knoten (`talent_definitions`, kosten Talentpunkte) und große Knoten (`talent_big_definitions`). Ein großer Knoten kann jedes Element annehmen; je Klasse gibt es zuerst einen, den Waffenkern (`s_core` Elementarklinge, `m_core` Elementarstab, `r_core` Elementarsehne; `talent_core_id`).
- **Erreichen, erwerben, wechseln:**
  - erreicht ist ein Knoten, wenn seine Voraussetzung erfüllt ist (seit 29.11. Auto-Hit 4 der Klasse: `s_hit4`, `m_hit4`, `r_hit4`) oder schon eine Version erworben wurde (`talent_big_reached`); ein erworbener Knoten bleibt auch im neuen Run und nach einem Respec;
  - eine Version kostet 500 Partikel ihres Elements (`talent_big_buy`, `talent_big_block_reason`) und bleibt für immer;
  - aktiv ist genau eine (`talent_big_active`); der Wechsel ist kostenlos und wirkt sofort (`talent_big_set_active`, −1 schaltet den Knoten ab).
- **Wirkung:** `talent_equipment_apply` ruft `weapon_element_apply`; die Mechanik steht in [[Elemente]].
- **Bewegungstalente (seit 28.11.):** `g_leap` „Weiter Sprung“ (+6 % Sprungweite, Erholung nach Landung und Rolle 8 % kürzer, je Rang) und `g_roll` „Gewandte Rolle“ (+6 % Ausweichdistanz je Rang), beide 3 Ränge, Voraussetzung „Zweiter Atem“ 1. Gelesen in `movement_step` ([[Spieler & Bewegung]]).
- **Elementwahl (seit 29.11.):** Klick auf den großen Knoten öffnet einen Ring mit den gefundenen Elementen und „aus“; die Detailkarte zeigt Partikel und Kosten des gewählten Elements, der Knopf kauft oder wechselt. Die früheren Elementarkugeln (`talent_orbs_draw`) sind entfernt.
- **Oberfläche:** größerer Orb im Bereich Kampf am Ende des Auto-Hit-Pfads, in der Farbe der aktiven Version.

## Abhängigkeiten
[[Elemente]] · [[Zauber & Passiva]] (`apply_passives`) · [[Klassen & Startwaffen]] · [[Ausrüstung]] (gemeinsamer Bildschirm) · [[UI, HUD & Menüs]] · [[Progression & Level-up]]

## Persistenz
- Seit 2026-11-25 gibt es zwei Punkte-Töpfe: Punkte von Hauptbossen sind dauerhaft (`talent_ranks_meta`, je Klasse in `firstgame_talents.ini`, nur im Projekt „FirstGame“), Punkte aus Levelaufstiegen gelten nur im laufenden Run. Minibosse geben derzeit 0 Punkte (`miniboss_points`).
- `talent_persistent()`, `talent_respec()` per Taste R. Speicherort: [[Speichern & Einstellungen]].
- **Talentfeld (seit 29.11., ersetzt die verschiebbare Karte vom 28.11.):** passt ohne Verschieben in den Reiter; Verbindungen nur innerhalb eines Bereichs. `s_whirl` „Klingensturm“ entfällt (der Rundumhieb ist jetzt Auto-Hit 4 des Schwerts).

- **Punktetakt seit 28.11.:** `first_point_level` 2, `level_interval` 2 (vorher 4 und 4), weil es etwa halb so viele Stufen gibt; im Altmodus bleibt der alte Takt.

## Offene Entscheidungen
- Entschieden am 25.11.: dauerhaft (nur Hauptboss-Punkte) und Respec per Taste R, siehe „Persistenz“ und [[DECISIONS]].
- Punktetempo
- Zahlenwerte (neue Designwerte, nicht ausbalanciert); der Start mit einem Glied der Kette ist schwächer als vorher (29.11.)
