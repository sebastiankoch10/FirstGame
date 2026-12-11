---
tags: [system, talente]
updated: 2026-12-11
---
# Talente

## Zweck
Datengetriebene Talentbäume mit drei Knotengrößen (seit 30.11., Baum für drei Akte): je Klasse 49–50 Knoten mit 130–133 Punkten; kleine Knoten geben Werte, vier mittlere eine besondere Mechanik, vier große eine Auto-Hit-Stufe (die ersten zwei nehmen ein Element an, die zwei weiteren sind Platzhalter). Vier Klassen (Sword, Mage, Ranger, Samurai). Reiter „Talente“ des Pausemenüs ([[UI, HUD & Menüs]]); Taste T öffnet ihn direkt.

## Wichtige Dateien
- `scripts/talents/talents.gml`:
  - `talent_config` (Punktequelle, `persistent`), `talent_definitions`
  - Regeln: `talent_block_reason`, `talent_invest`, `talent_stat`
  - Wirkung: `talent_equipment_apply`; Bereich eines Knotens auf dem Feld: `talent_area` (Kampf, Magie, Bewegung, Überleben)
  - Große Knoten (`big:true`, `hits:[…]`, `cost`): `*_core` (2 Ränge, `fx:{weapon_hit:1}`, Hits 2–3) und `*_flow` (1 Rang, `fx:{weapon_flow:1}`, Hits 4–6). `weapon_hits_unlocked()` liefert 1–3 bzw. 6 (Altmodus immer 4); `weapon_seq_advance` (nächster Hit; mit `*_flow` einmal 1–6, dann Schleife 4-5-6), `weapon_seq_break` (Schaden setzt auf 1 zurück, Aufruf in `player_receive_damage`). Seit 02.12. meldet `weapon_seq_advance` den Kombo-Abschluss (höchster freigeschalteter Hit) an `spell_event_combo` ([[Zauber & Passiva]]). Gelesen in `class_weapon_auto_step` und `master_combat`.
  - `talent_big_definitions` (aus den Definitionen abgeleitet), `talent_is_big`, `talent_big_for_hit(k)` (Knoten, dem Hit k gehört), `talent_core_id` (erster großer Knoten)
  - Bots: `talent_bot_invest(_mixed)` (große Knoten zuerst, dann Klassenbaum; mit `_mixed` seit 01.12. abwechselnd Klassen- und allgemeiner Baum, so die Spielstand-Simulation)
  - Testhilfe: `dev_cheat_points` in `scripts/gameplay` gibt Punkte für die laufende Sitzung und nimmt sie mit einem Respec wieder zurück (nie gespeichert).
- `scripts/talent_v3/talent_v3.gml` (seit 29.11., Oberfläche): `talent_menu_layout`, `tv3_nodes` (legt die Orbs je Bereich in ein Raster: Tiefe nach außen, Pfade in Reihen), `tv3_node_state`, `talent_map_step`, `tv3_action`, `talent_map_draw`, `tv3_info_draw` (Fenster des Knotens am Feldrand, seit 06.12.), `talent_bar_draw` (Leiste unter dem Feld, seit 06.12.), `tv3_preview_draw` (Live-Vorschau), Ring der Elemente am großen Knoten (`tv3_radial_*`). `talent_menu_step` in `talents.gml` schließt den Ring mit Esc.
- Klassenmechaniken in `scripts/master_combat` und `scripts/class_weapons`.
- Design und vollständige Doku: [[Progression & Builds]]. Test: `tests/feature_harness.gml`.

- Seit 26.11. liefert `talent_persistent()` in Test- und Review-Sitzungen false (`dev_session_active`), damit dort nichts in der Talentdatei des Spielstands landet.

## Große Knoten (seit 28.11.)
- **Zwei Knotengrößen:** kleine Knoten (`talent_definitions`, kosten Talentpunkte) und große Knoten (`talent_big_definitions`). Ein großer Knoten kann jedes Element annehmen; je Klasse gibt es zuerst einen, den Waffenkern (`s_core` Elementarklinge, `m_core` Elementarstab, `r_core` Elementarsehne; `talent_core_id`).
- **Erreichen, erwerben, wechseln:**
  - ~~erreicht ist ein Knoten, wenn seine Voraussetzung erfüllt ist oder schon eine Version erworben wurde~~ seit 29.11. erst bei vollen Rängen (`talent_big_reached`);
  - eine Version kostet `cost` (500) Partikel ihres Elements aus dem Elementarkonto und bleibt für immer (`talent_big_buy`, `talent_big_owned`, Schlüssel `talent_big_key`, Zustand `owned`/`active` in `element_state`); die erste erworbene wird sofort aktiv, wechseln ist frei (`talent_big_set_active`, −1 schaltet aus). `talent_big_block_reason`: Ränge voll, kein Platzhalter, nicht schon erworben, genug Partikel. **Seit K59 (11.12.) wieder wie vor K54**, jetzt für alle sieben Elemente (`talent_big_elements`; Wind, Erde, Licht und Dunkelheit spielen auf den Auto-Hits den Archetyp der Formen, `fm_el_hit`). K54–K58 bekam ein Knoten sein Element nur im Lauf aus einer Kugel, ein zweites war eine Fusion; das ist entfernt;
  - `talent_big_active` liefert die aktive Version (sie wählt die Waffenversion, `weapon_element`).
- **Wirkung:** `talent_equipment_apply` ruft `weapon_element_apply`; die Mechanik steht in [[Elemente]].
- **Bewegungstalente (seit 28.11.):** `g_leap` „Weiter Sprung“ (+6 % Sprungweite, Erholung nach Landung und Rolle 8 % kürzer, je Rang) und `g_roll` „Gewandte Rolle“ (+6 % Ausweichdistanz je Rang), beide 3 Ränge, Voraussetzung „Zweiter Atem“ 1. Gelesen in `movement_step` ([[Spieler & Bewegung]]).
- ~~**Elementwahl (seit 29.11.):** Ring mit den gefundenen Elementen am vollen großen Knoten~~ **entfernt mit K54 (10.12.):** der Ring, die Preise und der Vorrat je Element in Fenster und Leiste. Das Fenster eines großen Knotens nennt das Element des laufenden Laufs oder, dass es aus einer Elementkugel kommt.
- **Oberfläche:** Orb mit Radius 20 statt 9, zweiter Ring, Rangpunkte und Aufschrift „Hit 2-3“ bzw. „Hit 4-6“, in der Farbe der aktiven Version. Kleine Knoten zeigen kein Symbol und keine Vorschau; ihr Fenster nennt den Wert jetzt und im nächsten Rang.

## Baum für drei Akte (seit 30.11., K3)
- **Größe abgeleitet, nicht „zehnmal“:** Ein Spielstand verdient über neun Level etwa 75 Talentpunkte (Rechnung in [[DECISIONS]]); der Baum einer Klasse hält 130–133, also nie alles (Vorbild Path of Exile 2, [[Progression & Builds]]).
- **Daten:** `talent_definitions` baut die Liste einmal (`static`) aus den bisherigen Knoten und `talent_definitions_more`. Felder: `mid:true` (mittlerer Knoten, ein Rang), `area` (Bereich auf dem Feld, sonst aus den Werten: `talent_area`), `no_element:true` und `label` (Platzhalter-Stufe ohne Elementring).
- **Kleine Knoten (nur Werte, mit Abzweigungen):** allgemein `g_wall`, `g_guard`, `g_heart`, `g_blood`, `g_titan` (Überleben), `g_swift`, `g_wind`, `g_magnet`, `g_land`, `g_glide` (Bewegung), `g_spell`, `g_spell2`, `g_wide`, `g_haste`, `g_elem` (Magie), `g_critd`, `g_arms`, `g_arms2`, `g_tempo`, `g_tempo2` (Kampf); je Klasse `<s|m|r|k>_edge2`, `_crit`, `_far`, `_fast`, `_master`, `_guard`, `_step`.
- **Mittlere Knoten (eine Mechanik):** `g_last` Überlebenswille (ein tödlicher Treffer je Lauf lässt 1 Leben, danach kurz kein Schaden; `last_stand`, `guard_time` in `player_receive_damage`), `g_rush` Windschritt (+25 % Tempo für 2 s nach einer Rolle; `rush_time` in `scripts/gameplay_polish`), `g_surge` Kraftfluss (+20 % Zauberschaden ab 80 % Leben; `flow_pct`), `g_exec` Hinrichtung (+25 % Schaden gegen normale Gegner unter 30 % Leben; `execute_pct`). Die Schadenshaken stehen in `apply_attack_damage` (`scripts/spell`), dort auch `spell_pct` (Zauberschaden der kleinen Knoten).
- **Seit K54 (10.12.2026):** `g_warbreath` Kriegeratem (Kombo-Abschluss heilt 0,75 Leben je Gegner in der Nähe, höchstens 6; `war_breath`, `ab3_breath_combo`) und `g_despair` Notwehr (unter 35 % Leben +20 % Tempo, Abklingzeiten doppelt so schnell; `despair`, `ab3_desperate`), beide im Bereich Überleben, mit den Werten von Rang 1 der früheren Passiva 309 und 312; erste Werte, ungetestet.
- **Seit 02.12.2026 (Nutzerauftrag):** `*_form2` ist „Ladung“ (`fx:{combo_charge:1}`, keine eigenen Hits) und `*_form3` „Combo 7-9 und Makellos“ (bis 08.12. „Kombo“; bei der Samurai seit 08.12. „Finale“) (`fx:{weapon_nine:1}`, Hits 7–9); beide nehmen ein Element an (Kosten 500 Partikel), Rang 2 gibt der Entladung +50 %. `weapon_hits_unlocked` liefert 9, `weapon_seq_advance` schleift 7-8-9, `talent_big_for_hit` sucht den Knoten über seine Hit-Liste. Ladungen, Makellos und Entladungen: `scripts/combo_charges` (`combo_on_finish` aus `spell_event_combo`, `combo_on_hit` aus `player_receive_damage` vor den Schilden, `combo_discharge` je Klasse und Element, Feldarten „cx_*“, `combo_hud_draw` an der Auto-Hit-Leiste, `combo_glow_draw`, `combo_thunder_hit` für die Donnerkette). Die Nahkampfklassen melden den Kombo-Abschluss jetzt auch (`master_sword_step`; vorher nur die Fernkampfklassen). **Samurai seit 08.12.:** ihre Ladungen gehören zu den drei Combos und kommen ab `k_flow`; `k_form2` „Ladung“ gibt den Schwertkreisen des Finales sein Element (Rang 2 +50 %), `k_form3` heißt „Finale“ (Rang 2 Rundumschnitt +50 %); keine Entladung, keine Makellos-Ladungen ([[Klassen & Startwaffen]]).
- ~~**Große Knoten:** `*_core` und `*_flow` wie bisher; neu `*_form2` „Stufe III“ (+10 % Auto-Hit-Schaden, Hits 1–3) und `*_form3` „Stufe IV“ (+12 %, Hits 4–6) als allgemeine Platzhalter, bis der Nutzer die endgültigen Stufen entwirft. Ihr Wert `hit_pct` geht in `weapon_damage_mult`; ein Element nehmen sie nicht an (`talent_big_block_reason`).
- **Oberfläche (`scripts/talent_v3`):** Radien seit 03.12. 20 / 13 / 6 (groß, mittel, klein; vorher 18 / 12 / 8 bzw. 19 / 12 / 7), mittlere Knoten mit eigenem Ring; das Raster wird je Klasse einmal berechnet (`global.tv3_layout`).

## Bedienung und Vorschau (seit 29.11., sechster Auftrag)
- `talent_refund_block_reason`, `talent_refund` (`scripts/talents`): ein Rang zurück, Punkt erstattet; verweigert, solange ein erlernter Knoten ihn braucht.
- `talent_big_reached` gilt erst bei vollen Rängen; `weapon_element()` liest dieselbe Regel.
- `scripts/talent_v3`: `talent_map_step` (Linksklick lernt, Rechtsklick verlernt; ein weiterer Klick auf einen fertigen großen Knoten öffnet den Ring der Elemente, `tv3_radial_elements`/`tv3_radial_pos`: Klick auf ein erworbenes schaltet, ein neues braucht einen zweiten Klick für den Preis; Esc schließt zuerst den Ring; mit K54 entfernt, seit K59 zurück), `tv3_info_draw` (seit 06.12. Fenster am Feldrand statt Karte am Knoten; Abschnitt „Seit 06.12.2026“), `tv3_preview_step`, `tv3_preview_draw` (Live-Vorschau in eigener Surface 480 × 270, im Fenster unter dem Text). Das Feld nutzt die ganze Breite.
- `master_hit_shape` (`scripts/master_combat`): eine Tabelle für Reichweite, Winkel, Schaden und Welle der Auto-Hits 4–6, gelesen von Spiel und Vorschau; seit 09.12. nur noch für den Schwertmeister (die Samurai nimmt `heavy_shape`, `scripts/samurai_heavy`).
- Icons: `icon_tal_<Knoten>` mit drei Bildern (Ränge), `tv3_icon`, `tv3_icon_frame`.


## Seit 01.12.2026: Talentfenster, Sternenkarte, Editor, Testhilfen
- **Werte-Spalte** links (`talent_stats_draw`, einklappbar über `talent_stats_toggle_rect`, Zustand `global.talent_stats_open`): im Lauf `mv3_player_stats`, darunter `talent_stat_totals` (Bezeichnungen in `talent_stat_labels`).
- **Shift hält das Fenster** eines Knotens (`S.pin` in `talent_map_step`); Zeilen tragen Schlüssel (`hit:k`, `fx:<Wert>`) und öffnen `tv3_panel_draw` mit `talent_attr_detail` / `talent_hit_detail`.
- **Sternenkarte** (`scripts/talent_tree_v4`): `tt4_layout` (seit 03.12. Sternbild-Baum: Sektor je Bereich nach Gewicht der Äste, `tt4_centre_order`, `tt4_branch_angles`, `tt4_branch_dist`, Abstand nach `tt4_clear`, jeder Ast bis an den Feldrand gestreckt; übernommene Editor-Layouts aus `talent_layout_live`), `tt4_round_icon` (rundes Bild eines Icons, auch grau, einmal erzeugt und als Sprite gehalten; `talent_map_draw` erzeugt sie vor der eigenen Surface), `tt4_spike`, `tt4_field_draw`, `tt4_hub_draw`, `tt4_link_draw`, `tt4_node_draw`; `tv3_nodes` nutzt `tt4_layout`. Visuelle Größe `size` (klein, mittel, groß) getrennt von der Bedeutung `big` / `mid`.
- **Talentbaum-Editor** (`tte_*` in `scripts/talent_tree_v4`, Titelmenü „Talentbaum-Entwurf“): `tte_template` (alle Knoten klein an der Stelle der Vorlage), `tte_guides` (Hilfslinien aus den Voraussetzungen), `tte_link_toggle`, `tte_set_size`, `tte_panel_items` (Klassen, drei Leisten, Suche, Filter `tte_filters`), `tte_save` / `tte_load` (`talent_layout_drafts.json` im Speicherordner, getrennt vom Spiel), `tte_handover_data` / `tte_handover_text` (Zwischenablage und `talent_layout_handover.txt`). Klickton `ui_place`.
- **Testhilfen:** `talent_test_preset` (Punkte von Akt 1–3 aus `talent_act_points` oder alle, `talent_tree_total`), `talent_test_points` (Testpunkte im Lauf über `dev_cheat_points`, im Titel über `savegame_bonus`); `talent_bot_invest` erlaubt bis zu 400 Schritte.
- **ID-Korrektur:** Der zweite Knoten „Schwachstelle“ des Waldläufers heißt `r_weak` (vorher doppelt `r_crit`, nie lernbar).

## Seit 02.12.2026: Zoom und Controller im Talentbaum
- **Zoom** (Nutzer: „rein und raus scrollen für einen besseren Überblick“): Mausrad oder RT / LT um den Zeiger, vom ganzen Baum (1) bis dreifach (`TV3_ZOOM_MAX`); gezoomt verschiebt Ziehen auf einer freien Stelle (linke oder mittlere Taste) die Karte. Die Knoten bleiben in Kartenkoordinaten (`tv3_nodes`); `tv3_to_screen` / `tv3_to_map`, `tv3_zoom_at`, `tv3_zoom_clamp` (die Karte deckt das Feld immer), `tv3_zoom_reset`, `tv3_screen_node` (Infofeld und Vorschau am gezoomten Knoten). `talent_map_draw` zeichnet das Feld in eine eigene Surface in Fensterauflösung (je Bild angelegt und wieder freigegeben, Maßstab `rs`; Alphakanal bleibt deckend), damit die gezoomte Karte am Feldrand endet.
- **Controller** (Nutzer: Talente ließen sich nicht anwählen, und der Stick bewegte die Maus): `tv3_pad_nav` springt mit linkem Stick oder Steuerkreuz zum nächsten Talent in der Richtung und setzt den Pad-Zeiger darauf; eine gezoomte Karte folgt. Der Pad-Zeiger ist vom Mauszeiger getrennt ([[UI, HUD & Menüs]], „Eingabe und Gamepad“).

## Seit 06.12.2026: Fenster am Feldrand und Leiste (Spieltest 14–16)
- **Fenster des Knotens** (`tv3_info_draw`, Breite `TV3_INFO_W` 392): steht oben am rechten Rand des Feldes, Text oben, Live-Vorschau großer Knoten darunter (schrumpft bei Platzmangel im selben Seitenverhältnis). Läge der Knoten darunter, rückt es an den linken Rand (`tv3_info_rect`, `tv3_overlap`). Inhalt: Name, Rang, Art („Großer Knoten - Auto-Hits a bis b“, „Mittlerer Knoten“), Beschreibung (große Knoten ihr `desc` ohne Kopf, `tv3_plain`; vorher fehlte sie, z. B. bei „Ladung“ und „Klingentanz“), Hits, „Braucht“, die Elementarversionen mit Preis und eigenem Vorrat (`talent_big_elements`, `element_stock`), Kosten, Handlung. Die Tasten des Elementrings stehen im Fenster (vorher eine Leiste unten im Feld, die das Fenster verdeckte). Ein hellgoldener Ring in `talent_map_draw` bindet das Fenster an seinen Knoten.
- **Im Lauf** (`talent_edit_allowed` falsch) bietet das Fenster keinen Klick an, sondern sagt, dass Talente im Titelmenü verteilt werden; ein Klick zeigt die Notiz im Fenster dieses Knotens (`S.sel`, `tv3_note` merkt `note_id`; vorher wurde die Notiz gesetzt, aber nie gezeigt). Die Wahl selbst funktionierte im Titelmenü; „Klick: Element wählen“ im Lauf war ein Anzeigefehler.
- **Leiste unter dem Feld** (`talent_bar_draw`, zwei Reihen, `ph` 52): Talentpunkte, Kontostufe mit Balken und Erfahrung bis zum nächsten Talentpunkt (`savegame_progress`); in der zweiten Reihe die Tasten (die längste von bis zu drei Fassungen, die Platz hat). ~~Partikel je gefundenem Element hinter der Perle `spr_ui_particle`~~ seit K54 (10.12.) entfernt; das Sprite ist seither unbenutzt.

## Seit 07.12.2026: schwere Hiebe der Samurai
- `talent_hit_detail` zeigt für die Samurai je Hit Schaden, Reichweite, Bogen oder Stich, Welle, „schwerer Hieb“, Abschluss (3, 6, 9) und die Folge 1 bis höchster Hit; die Kette des Schwerts heißt fest `sword_chain`. Die Live-Vorschau (`tv3_preview_step`) spielt bei der Samurai Rand, Funkeln, Band und Wellen mit einer eigenen Effektliste (`pv.hv`, gezeichnet mit `heavy_draw_list`) und die Posen über `heavy_pose_at`; seit 10.12. (K52) zeigen dort auch Held, Arkanistin und Waldläuferin ihre Bänder (`hb_sword_hit`, `hb_class_hit` aus `scripts/hit_bands` in `pv.hv`, Sterne über `class_effects_draw`) ([[Klassen & Startwaffen]]).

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
- ~~Die großen Knoten „Stufe III“ und „Stufe IV“ sind Platzhalter~~ (seit 02.12. Ladung und Kombo 7–9). Die Bilder der Entladungen und Hits 7–9 sind erste Fassungen des Agenten bis zu den Bögen von Codex (Roadmap K39). Früher: die endgültigen Auto-Hit-Stufen je Akt entwirft der Nutzer. Namen, Werte und Lage aller neuen Knoten sind eine erste Fassung des Agenten.
