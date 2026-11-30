---
tags: [system, talente]
updated: 2026-11-30
---
# Talente

## Zweck
Datengetriebene Talentbäume mit zwei Knotengrößen (seit 29.11., zweite Fassung): 10 allgemeine kleine Knoten, je Klasse 4–5 kleine Knoten (nur Werte) und 2 große Knoten, die die Auto-Hits geben und ein Element annehmen. Vier Klassen (Sword, Mage, Ranger, Samurai). Reiter „Talente“ des Pausemenüs ([[UI, HUD & Menüs]]); Taste T öffnet ihn direkt.

## Wichtige Dateien
- `scripts/talents/talents.gml`:
  - `talent_config` (Punktequelle, `persistent`), `talent_definitions`
  - Regeln: `talent_block_reason`, `talent_invest`, `talent_stat`
  - Wirkung: `talent_equipment_apply`; Bereich eines Knotens auf dem Feld: `talent_area` (Kampf, Magie, Bewegung, Überleben)
  - Große Knoten (`big:true`, `hits:[…]`, `cost`): `*_core` (2 Ränge, `fx:{weapon_hit:1}`, Hits 2–3) und `*_flow` (1 Rang, `fx:{weapon_flow:1}`, Hits 4–6). `weapon_hits_unlocked()` liefert 1–3 bzw. 6 (Altmodus immer 4); `weapon_seq_advance` (nächster Hit; mit `*_flow` einmal 1–6, dann Schleife 4-5-6), `weapon_seq_break` (Schaden setzt auf 1 zurück, Aufruf in `player_receive_damage`). Gelesen in `class_weapon_auto_step` und `master_combat`.
  - `talent_big_definitions` (aus den Definitionen abgeleitet), `talent_is_big`, `talent_big_for_hit(k)` (Knoten, dem Hit k gehört), `talent_core_id` (erster großer Knoten)
  - Bots: `talent_bot_invest`
  - Testhilfe: `dev_cheat_points` in `scripts/gameplay` gibt Punkte für die laufende Sitzung und nimmt sie mit einem Respec wieder zurück (nie gespeichert).
- `scripts/talent_v3/talent_v3.gml` (seit 29.11., Oberfläche): `talent_menu_layout`, `tv3_nodes` (legt die Orbs je Bereich in ein Raster: Tiefe nach außen, Pfade in Reihen), `tv3_node_state`, `talent_map_step`, `tv3_action`, `talent_map_draw`, `tv3_card_draw` (Detailkarte, „Braucht: …“), `tv3_preview_draw` (gezeichnete Vorschau, Schleife 2,4 s), Ring der Elemente am großen Knoten (`tv3_radial_*`). `talent_menu_step` in `talents.gml` schließt den Ring mit Esc.
- Klassenmechaniken in `scripts/master_combat` und `scripts/class_weapons`.
- Design und vollständige Doku: [[Progression & Builds]]. Test: `tests/feature_harness.gml`.

- Seit 26.11. liefert `talent_persistent()` in Test- und Review-Sitzungen false (`dev_session_active`), damit dort nichts in der Talentdatei des Spielstands landet.

## Große Knoten (seit 28.11.)
- **Zwei Knotengrößen:** kleine Knoten (`talent_definitions`, kosten Talentpunkte) und große Knoten (`talent_big_definitions`). Ein großer Knoten kann jedes Element annehmen; je Klasse gibt es zuerst einen, den Waffenkern (`s_core` Elementarklinge, `m_core` Elementarstab, `r_core` Elementarsehne; `talent_core_id`).
- **Erreichen, erwerben, wechseln:**
  - erreicht ist ein Knoten, wenn seine Voraussetzung erfüllt ist (seit 29.11. Auto-Hit 4 der Klasse: `s_hit4`, `m_hit4`, `r_hit4`) oder schon eine Version erworben wurde (`talent_big_reached`); ein erworbener Knoten bleibt auch im neuen Run und nach einem Respec;
  - eine Version kostet 500 Partikel ihres Elements (`talent_big_buy`, `talent_big_block_reason`) und bleibt für immer;
  - aktiv ist genau eine (`talent_big_active`); der Wechsel ist kostenlos und wirkt sofort (`talent_big_set_active`, −1 schaltet den Knoten ab).
- **Wirkung:** `talent_equipment_apply` ruft `weapon_element_apply`; die Mechanik steht in [[Elemente]].
- **Bewegungstalente (seit 28.11.):** `g_leap` „Weiter Sprung“ (+6 % Sprungweite, Erholung nach Landung und Rolle 8 % kürzer, je Rang) und `g_roll` „Gewandte Rolle“ (+6 % Ausweichdistanz je Rang), beide 3 Ränge, Voraussetzung „Zweiter Atem“ 1. Gelesen in `movement_step` ([[Spieler & Bewegung]]).
- **Elementwahl (seit 29.11.):** Ein großer Knoten mit mindestens einem Rang öffnet per Klick einen Ring mit den gefundenen Elementen; die Detailkarte zeigt Partikel und Kosten des gewählten Elements, der Knopf kauft oder wechselt. Ein Klick auf den Knoten in der Ringmitte führt zurück zu seinen Rängen. `talent_big_reached` = Rang > 0; ohne Rang wirkt eine gekaufte Version nicht (`weapon_element`).
- **Oberfläche:** Orb mit Radius 20 statt 9, zweiter Ring, Rangpunkte und Aufschrift „Hit 2-3“ bzw. „Hit 4-6“, in der Farbe der aktiven Version. Kleine Knoten zeigen kein Symbol und keine Vorschau; ihre Karte nennt den Wert jetzt und im nächsten Rang.

## Bedienung und Vorschau (seit 29.11., sechster Auftrag)
- `talent_refund_block_reason`, `talent_refund` (`scripts/talents`): ein Rang zurück, Punkt erstattet; verweigert, solange ein erlernter Knoten ihn braucht.
- `talent_big_reached` gilt erst bei vollen Rängen; `weapon_element()` liest dieselbe Regel.
- `scripts/talent_v3`: `talent_map_step` (Linksklick lernt, Rechtsklick verlernt, voller großer Knoten öffnet den Ring, neues Element braucht zwei Klicks), `tv3_chip_draw` (Infofeld am Knoten), `tv3_preview_rect`, `tv3_preview_step`, `tv3_preview_draw` (Live-Vorschau in eigener Surface 480 × 270). Detailkarte und Schaltfläche sind entfernt; das Feld nutzt die ganze Breite.
- `master_hit_shape` (`scripts/master_combat`): eine Tabelle für Reichweite, Winkel, Schaden und Welle der Auto-Hits 4–6, gelesen von Spiel und Vorschau.
- Icons: `icon_tal_<Knoten>` mit drei Bildern (Ränge), `tv3_icon`, `tv3_icon_frame`.

## Abhängigkeiten
[[Elemente]] · [[Zauber & Passiva]] (`apply_passives`) · [[Klassen & Startwaffen]] · [[Ausrüstung]] (gemeinsamer Bildschirm) · [[UI, HUD & Menüs]] · [[Progression & Level-up]]

## Persistenz
- **Seit 30.11. kommen Talentpunkte aus der Kontostufe des Spielstands** ([[Spielstände & Titelmenü]]): ein Punkt je Stufe, für alle Klassen; jede Klasse gibt sie im eigenen Baum aus (`talent_account_sync`). Ein Lauf gibt keine Punkte mehr (Stufen, Hauptbosse). Verteilt wird nur im Titelmenü; im Lauf ist der Reiter eine Übersicht (`talent_edit_allowed`).
- Die zwei Töpfe vom 25.11. bestehen technisch weiter: dauerhafte Punkte (`talent_ranks_meta`, je Klasse in `firstgame_slot<N>_talents.ini`) und Punkte nur für die Sitzung (`talent_grant`: Tests, Testmodus, Review, Altmodus-Suiten). Nur im Altmodus geben Stufen und Hauptbosse noch Punkte.
- `talent_persistent()`, `talent_respec()` per Taste R. Speicherort: [[Speichern & Einstellungen]].
- **Talentfeld (seit 29.11., ersetzt die verschiebbare Karte vom 28.11.):** passt ohne Verschieben in den Reiter; Verbindungen nur innerhalb eines Bereichs. Entfernt am 29.11.: die kleinen Mechanik-Knoten (`s_wave`, `s_charge`, `s_blood`, `s_whirl`, `m_star`, `m_frost`, `m_nova`, `r_volley`, `r_rain`, `r_quiver`, `g_last`) und der Pfad `*_hit2-4` vom Vormittag; `m_flow` (Zauberfluss) heißt jetzt `m_flow_cd`.

- **Punktetakt seit 28.11.:** `first_point_level` 2, `level_interval` 2 (vorher 4 und 4), weil es etwa halb so viele Stufen gibt; im Altmodus bleibt der alte Takt.

## Offene Entscheidungen
- Entschieden am 25.11.: dauerhaft und Respec per Taste R; seit 30.11. Punkte aus der Kontostufe statt von Hauptbossen ([[DECISIONS]]).
- Punktetempo
- Zahlenwerte (neue Designwerte, nicht ausbalanciert); der Start mit einem Glied der Kette ist schwächer als vorher (29.11.)
