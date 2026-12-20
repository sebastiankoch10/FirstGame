---
tags: [system, effekte]
updated: 2026-12-20
---
# Effekt-Bestand

## Zweck
Woraus jeder Effekt im Spiel heute besteht und was ihm zur Regel „Ein Aussehen für alle Effekte“ noch fehlt (Nutzer 05.12.2026, [[Visuelles Leitbild & Animation]] 8.3 und 8.4). Stand: nach der Umsetzung von Teil B am 06.12.2026. Regeln: [[Fähigkeiten, VFX & Audio]], [[Techniken & Farben]]; Systeme: [[Licht, Wetter & Effekte]], [[Zauber & Passiva]].

## Dateien und Prüfung
- **Prüfung:** `python tests/tools/vfx/effect_rules.py` (Suite `effects` in `qa.py`, [[Tests & QA]]). FAIL bei jeder per Code gezeichneten Form, jedem Sprite mit freiem Maßstab und jedem alten Effekt-Sprite außerhalb der Ausnahmeliste.
- **Ausnahmeliste:** `tests/tools/vfx/effect_exceptions.json`, je Funktion mit Status (`bleibt`, `wartet auf Codex`, `Einbau offen`, seit 10.12. `Technik (Claude)` für die Formen aus `scripts/forms`, [[Visuelles Leitbild & Animation]] 8.3), Grund und erlaubter Zahl von Zeichenaufrufen. `effect_rules.py --list` zeigt sie nach Status. Sie ist die genaue Liste; die Tabellen hier fassen sie nach Effekten zusammen.
- **Helfer ohne Größe:** `scripts/technique_fx` (`tech_fx_add`, `tech_loop_draw`, `tech_aura_draw`, `tech_flug_draw`, `tech_form_draw`, `tech_band_ring`, `tech_crest_ring`, `tech_crest_line`, `tech_front_draw`), `forest_fx_add`: keiner nimmt einen Größenfaktor. `tech_fill` liefert die Stückzahl einer Punktform (1, 1 + 3, 1 + 6).
- **Auftrag an Codex:** `FirstGame_ArtPack/vfx/AUFTRAG_CODEX_EFFEKTE_RAUM_2026-12.md`. Codex hat alle drei Pakete am 06.12. geliefert (`FirstGame_ArtPack/vfx/stil_2026-12/raum/`, Tafeln unter `FirstGame_ArtPack/vfx/attacken_2026-12/nachtrag/`); importiert und eingebaut ist davon noch nichts. Offene Posten: [[Bugs & Ideen]] („Effekte, Einbau offen“).

## Lesehilfe
- **Machart:** *Codex* = Bogen, Tafel oder Figur von Codex in Originalgröße (ein Artpixel = eine Welteinheit) · *alt* = altes gemaltes Sprite · *Code* = per Code gezeichnet (Blöcke, Kreise, Linien).
- **Stand:** *ok* = entspricht der Regel · *wartet auf Codex* = Form ist bestellt, bis dahin das bisherige Bild · *Einbau offen* = Codex hat geliefert, das Spiel zeichnet noch das alte Bild · *bleibt* = keine Effektform (Abschnitt 9).

K72 · Die sechs Bildfolgen und ihre Fusionsanläufe liegen unter `vfx/stil_2026-12/reaktionen` im ArtPack. Die animierte Farbvorschau `k72_vorschau.gif` zeigt erst die Reaktion, dann die Fusion. Seit 19.12. sind 78 weitere Sprites für Anlauf, Fusion, Schleife, Ende, Staub und Kopfzeichen eingebaut. Import mit `tests/tools/vfx/import_skill_delivery.py` über `import_techniques.py`. → [[Zauber & Passiva]]

## 1. Eigene aktive Fähigkeiten
| Effekt | Machart | Stelle | Stand |
|---|---|---|---|
| Einschläge (Feuerball, Sonnenurteil), Staubkranz | Codex `einschlag`, `staubkranz`; größere Fläche als Gruppe von 3 oder 6 Stücken | `spell_v2 spell_fx_burst` → `technique_fx tech_fx_add` | ok |
| Einschläge der Zauber ohne eigenen Bogen | seit 06.12. Codex `einschlag` (Stufe 1, oberstes Band) statt des gemalten Bursts; weißes Kreuz per Code | `spell_v2 spell_fx_burst`, `spell_fx_draw` | Kreuz: Einbau offen (`kernblitz`) |
| Frostnova, Gletscher, Riss des Bollwerks | Codex `welle_eis`, `welle_erde`, Stücke auf Kreis oder Linie | `tech_crest_ring`, `tech_crest_line` | ok |
| Frostlanze, Seelen im Flug | Codex `flug` | `tech_flug_draw` | ok |
| Feuerball im Flug | Glutkugel mit bewegter Oberfläche, Flammen und Schweif | `form_skill3d s3d_legacy` | Persönliche Abnahme offen |
| Kettenblitz, Prisma-Strahlen, Blitze des Kugelblitzes | Zickzacklinie und Licht am Ziel. Für Kettenblitz mit Varianten zusätzlich 3D-Verzweigungen | `gameplay_polish chain_visual_draw`, `spell_variants`, `form_skill3d s3d_classics` | Persönliche Abnahme offen |
| Sternenfall | Codex `fall` + Code (Streifen, Sammeln, Fels) | `spell_v2 spell_v2_draw` | geliefert 06.12., Einbau offen (`meteor`) |
| Gravitationsbrunnen | Code (Rand, Spiralpunkte, Trichter) + alt `spr_v2_fx` als Kern | `spell_vfx vfx_gravity_draw`, `spell_v2 spell_fx_core_draw` | Einbau offen (`wirbel_sog`); Nutzer: „gut“ |
| Sonnenurteil | Sieben schmale Lichtstrahlen und Wirkfläche | `form_skill3d s3d_legacy`, `spell_v2_step` | Persönliche Abnahme offen |
| Glutfeld | Code | `spell_vfx vfx_ember_field_draw` | Einbau offen (`bodenmal`, `nachgluehen`, `glutwind`) |
| Fläche (K62, seit 12.12.): Dornenfeld, Flächenbrand, Winterkreis, Spannungsfeld, Windkäfig, Treibsand, Abgrund | Code, Technik „Kern mit Schwarm“ des Agenten nach Bogen `07_flaeche.png` | `form_flaeche fm_flaeche_draw` (nur Zeichenhelfer `fm_*` aus `scripts/forms`, keine eigene Ausnahme) | technisch geprüft, nicht abgenommen |
| Nova (K62, seit 13.12.): Klingenkranz, Feuerrad, Blitzkäfig, Karussell, Dreibeben, Strahlenkranz, Seelensog | Code, Technik „Kern mit Schwarm“ des Agenten nach Bogen `05_nova.png` | `form_nova fm_nova_draw` (Zeichenhelfer `fm_*` und `fm_nv_*`, keine eigene Ausnahme) | technisch geprüft, nicht abgenommen |
| Beschwörung (K62, seit 13.12.): Eisenwächter, Lavakröte, Winterwölfe, Donnerluchs, Sturmfalke, Sandwurm, Lichtkranich, Nachtraben | Code: Figuren des Agenten als Tonkarten (`wesen_figuren`), Technik „Kern mit Schwarm“ nach Bogen `10_beschwoerung.png` | `form_beschwoerung fm_wesen_draw`, `wesen wesen_figure` (Zeichenhelfer `fm_*`, keine eigene Ausnahme) | technisch geprüft, nicht abgenommen |
| Alle 120 Spielerfähigkeiten (K68) | **Seit 20.12.2026 (K78) abgeschaltet (`S3D_BODIES`), es gelten wieder die Pixelbilder der Formen; betrifft auch die Zeilen mit `s3d_legacy`, `s3d_classics`, `s3d_guard` und `s3d_classic_passives` (→ [[Zauber & Passiva]]).** Vorher: 3D-Körper mit Elementfarben, mit weichen Bodenflächen und Kontaktschatten, Partikeln und Figuren der folgenden Einträge | `form_skill3d` mit `s3d_draw`, `s3d_form`, `s3d_passive`, `s3d_classics` und `sh_skill3d` → [[Zauber & Passiva]] | Persönliche Abnahme offen |
| Geschoss (K62, seit 13.12.): Spürklinge, Donnerkeil, Rammwind, Walzstein, Pilgerlicht, Seelenfresser | Code: Technik „Kern mit Schwarm“ nach Bogen `01_geschoss.png` | `form_geschoss fm_geschoss_draw` (Zeichenhelfer `fm_*`, keine eigene Ausnahme) | technisch geprüft, nicht abgenommen |
| Fächer (K62, seit 13.12.): Klingenfächer, Glutodem, Kristallfächer, Schwalbenflug, Geröllwurf, Sternensaat, Nachtkrallen | Code: Technik „Kern mit Schwarm“ nach Bogen `02_faecher.png` | `form_faecher fm_faecher_draw` (Zeichenhelfer `fm_*`, keine eigene Ausnahme) | technisch geprüft, nicht abgenommen |
| Strahl (K62, seit 13.12.): Stahllanze, Flammenpeitsche, Blitzschneise, Schnittwind, Erdspalte, Spiegelstrahl, Schnitter | Code: Technik „Kern mit Schwarm“ nach Bogen `03_strahl.png` | `form_strahl fm_strahl_draw` (Zeichenhelfer `fm_*`, keine eigene Ausnahme) | technisch geprüft, nicht abgenommen |
| Kette (K62, seit 13.12.): Sprungklinge, Kältebrücke, Böenwurf, Prellstein, Sternzeichen, Schicksalsband | Code: Technik „Kern mit Schwarm“ nach Bogen `04_kette.png` | `form_kette fm_kette_draw` (Zeichenhelfer `fm_*`, keine eigene Ausnahme) | technisch geprüft, nicht abgenommen |
| Regen (K62, seit 13.12.): Klingenregen, Feuerstern, Hagelschlag, Sturmwolke, Schrägregen, Geröllhalde, Neumond | Code: Technik „Kern mit Schwarm“ nach Bogen `06_regen.png` | `form_regen fm_regen_draw` (Zeichenhelfer `fm_*`, keine eigene Ausnahme) | technisch geprüft, nicht abgenommen |
| Wirbel (K62, seit 13.12.): Klingenkreisel, Feuerteufel, Splitterrose, Dynamo, Felsenmonde, Sternenreigen | Code: Technik „Kern mit Schwarm“ nach Bogen `08_wirbel.png` | `form_wirbel fm_wirbel_draw` (Zeichenhelfer `fm_*`, keine eigene Ausnahme) | technisch geprüft, nicht abgenommen |
| Welle (K62, seit 13.12.): Doppelwoge, Flammenwoge, Erstarrte Woge, Donnerschritt, Mitreißer, Lawine, Gnadenwoge, Geisterritt | Code: Technik „Kern mit Schwarm“ nach Bogen `09_welle.png` | `form_welle fm_welle_draw` (Zeichenhelfer `fm_*`, keine eigene Ausnahme) | technisch geprüft, nicht abgenommen |
| Aura (K62, seit 13.12.): Stahlkreis, Funkenflug, Elmsfeuer, Windspiel, Grenzsteine, Himmelsauge, Totenkranz | Code: Technik „Kern mit Schwarm“ nach Bogen `11_aura.png` | `form_aura fm_aura_draw` (Zeichenhelfer `fm_*`, keine eigene Ausnahme) | technisch geprüft, nicht abgenommen |
| Eisenhülle, Flammenschild, Blitzableiter, Gegenwind, Schattenzwilling | Offene Lichtkanten, beim Zwilling Abbild und Bodenschatten | `form_schild fm_schild_draw`, `s3d_guard` | Persönliche Abnahme offen |
| Begleiter (K62, seit 13.12.): Eisenhund, Glutmotte, Schneehermelin, Blitzwiesel, Schattenkatze | Code: Figuren des Agenten (Tonkarten) und Technik „Kern mit Schwarm“ nach Bogen `13_begleiter.png` | `form_begleiter fm_begleiter_draw` (Zeichenhelfer `fm_*`, keine eigene Ausnahme) | technisch geprüft, nicht abgenommen |
| Schritt (K62, seit 13.12.): Riposte, Glutrolle, Frostbild, Kurzschluss, Luftsprung, Felskugel, Dreigestirn | Code: Technik „Kern mit Schwarm“ nach Bogen `14_schritt.png`; das Frostbild ist ein Nachbild der Figur; das Frostbild zeigt das Abbild der Figur in ihrer Größe (Ausnahmeliste: „Technik (Claude)“) | `form_schritt fm_schritt_draw` (Zeichenhelfer `fm_*`, keine eigene Ausnahme) | technisch geprüft, nicht abgenommen |
| Wall (K62, seit 13.12.): Vergeltung, Stichflamme, Eisigel, Racheblitz, Hebewind, Sühne, Seelenpfand | Code: Technik „Kern mit Schwarm“ nach Bogen `15_wall.png` | `form_wall fm_wall_draw` (Zeichenhelfer `fm_*`, keine eigene Ausnahme) | technisch geprüft, nicht abgenommen |
| Klingenwirbel | Code | `abilities_v3 ab3_whirl_draw` | geliefert 06.12., Einbau offen (`klinge`) |
| Irrlicht-Wächter, Seelen | Code | `spell_vfx vfx_wisp_draw`, `abilities_v3 ab3_draw` | geliefert 06.12., Einbau offen (`seele`) |
| Wirbelsturm, Feuersturm und Blizzard der Reaktionen | Code (`hzd_tornado`, Trichter aus Bändern) | `abilities_v3 ab3_field_draw`, `reactions rx_fx_draw` | geliefert 06.12., Einbau offen (`wirbel_gross`) |
| Wahlränge: Sturmzelle, Kugelblitz, Frost- und Lichtboden, Eissäulen | Code | `spell_variants`, `abilities_v3 ab3_field_draw` | Einbau offen (`flaeche`, `kristallsprung`, Bausteine) |
| Ladungen (Felder der Entladungen) | Code + Reaktionsformen von Codex | `combo_charges combo_field_draw` | Einbau offen (Bausteine) |
| Alte Flächeneffekte (Heilung, Bosspuls) | Code | `spell_vfx vfx_area_effect_draw` | Einbau offen (`ring_nova`, `druckwelle`) |

## 2. Passive Fähigkeiten und Begleiter
| Effekt | Machart | Stelle | Stand |
|---|---|---|---|
| Splitterschild, Lebensschild, Bollwerk | Lichtkanten mit Elementakzenten, Bruch über `aura_bruch` | `form_skill3d s3d_classic_passives`, `s3d_guard` | Persönliche Abnahme offen |
| Frostaura | Gefüllter Boden mit Eisspitzen | `form_skill3d s3d_legacy` | Persönliche Abnahme offen |
| Frosthauch, Dornenwall, Kriegeratem, Erneuerung, Überlauf- und Feenschild | Code | `passives_v3 pv3_draw`, `spell_variants` | Einbau offen (`aura_koerper`, `aura_schild`) |
| Hirschgeist, Lichtfee, Moosgolem, Eisgeist, Begleiter der Entladungen | Codex-Figuren `spr_form_*`; der alte Hirsch und der Golemkörper per Code sind seit 06.12. entfernt, der Uralte Golem hat keinen Faktor 1,5 mehr | `spell_variants pv3_stag_draw`, `abilities_v3 ab3_pv_draw`, `combo_charges` | ok; größere Golemfigur als Wunsch an Codex |
| Letzter Funke, Erdung, Verzweiflungs-Nova | Codex `ring_nova` (ein Stück) | `abilities_v3`, `reactions rx_fire` | ok |

## 3. Reaktionen
| Effekt | Machart | Stelle | Stand |
|---|---|---|---|
| 15 Reaktionen, Zündung, Nachtrag (168 Sprites `spr_tech_rx_*`) | Codex; große Fläche = eigene größere Zeichnung | `reactions rx_sheet_draw`, `rx_fx_draw` | ok; drei Code-Formen in `rx_fx_draw`: Einbau offen. Seit 20.12.2026 (K78) aus feinen Pixeln statt der Bilder von Codex: Gewitterwolke, ihr Blitz, Zündung, Sonnenfeuer ([[Zauber & Passiva]]) |

## 4. Auto-Hits der Klassen
| Effekt | Machart | Stelle | Stand |
|---|---|---|---|
| Auto-Hits, Entladungen und Makellos-Ring von Held, Arkanistin und Waldläufer als Bänder (Bogen, Stoß, Ring, aufrecht; K52, seit 10.12.; ersetzen die 30 Tafeln `spr_fx_atk_*`, die Platzhalter `hit_*`, Schlag- und Klingenspur, Zauberkreis, Sternenorb, Detonation und Pfeilregen) | Technik der Samurai-Bänder (Codex-Datenbild `spr_heavy_band`, `sh_heavy_band`) in 5–10 px Breite, Stahl oder Rampe des Elements | `hit_bands` (`hb_*`), gezeichnet von `samurai_heavy heavy_draw` | seit 10.12., nicht abgenommen |
| Bolzen der Arkanistin, ihr Stern im Flug (Hits 4, 6, 8, 9) | Codex `flug` (Stufe 1) in Stahl oder im Element (bis 10.12. Arkan), mit Band | `class_weapons class_shot_draw`, `class_effects_draw`, `hit_bands hb_trail_draw` | seit 10.12., nicht abgenommen |
| Pfeil des Waldläufers (im Flug, im Regen am Kopf der fallenden Bänder) | Code, mit Band | `class_weapons vfx_arrow_shot`, `samurai_heavy heavy_band_draw` | geliefert 06.12., Einbau offen (`pfeil`) |
| Band „Druckkamm“ der Samurai (Hits 1–9; seit 08.12. Rundumschnitte der Hits 4–6 und 9, eigene Profile für Wirbel, Finale und Schwertkreise seit 19.12.), Funkeln, Einschlag, Boden (der Rand nur beim Gegner) | Codex (Version C), vom Shader `sh_heavy_band` über die echte Trefferfläche gelegt; Sprites `spr_heavy_*` | `samurai_heavy heavy_band_draw`, `heavy_sheet_draw`; `tests/tools/vfx/import_samurai_heavy.py` | seit 07.12. eingebaut, nicht abgenommen |
| Element-Mantel der schweren Hiebe (Feuerzungen, Reif, Blitzbögen) | Codex (`spr_heavy_mantle`, Rampen der Elemente) | `samurai_heavy heavy_mantle_draw`, `heavy_frost_draw` | am 19.12. eingebaut → [[Charaktergrafik]] |
| Schwerer Schlag der Gegner (Band, Rand, Funkeln in Gegnerfarben) | dieselben Codex-Bilder, Seite „Gegner“ der Rampe | `foe_heavy foe_heavy_draw` | seit 07.12., nicht abgenommen |

## 5. Bosse und Minibosse
| Effekt | Machart | Stelle | Stand |
|---|---|---|---|
| Vorzeichen: Flammen, Glut, Risse, Sog, Lauf, Bahn, Meteorfels | Code | `hazard_looks hz_pre_*` | geliefert 06.12., Einbau offen (`flammenteppich`, `meteor`); die Warnfläche selbst bleibt |
| Flammenteppich, Feuermeer, Feuersäule, Eruption, Spirale, Hieb | Code | `hazard_looks hz_act_*` | geliefert 06.12., Einbau offen (`flammenteppich`, `feuersaeule`) |
| Magma, Rissnetz, Eis- und Felsspitzen, Blitzknistern | Code | `hazard_looks`, `hazard_fx hz_crackle` | Einbau offen (`bodenmal`, `kristallsprung`, `veraestelung`) |
| Dornen | Code | `hazard_looks hz_act_thorns` | geliefert 06.12., Einbau offen (`dornen`) |
| Dauerflächen ab 0,8 s (außer Blitz) | Codex `flaeche`, bis 8 Stücke in der Fläche | `hazard_looks hz_act_field` | ok |
| Einschlag, Fall, Staubkranz der Gefahren | Codex; seit 06.12. in Originalgröße, größere Fläche als Gruppe (vorher Faktor 2–3) | `hazard_looks hz_look_activate`, `hz_tech_activate`, `hz_tech_pre` | ok |
| Novas der Zwillingshexen | seit 06.12. Codex `ring_band` auf dem echten Ring (Doppel-Nova: Feuer links, Eis rechts), Eis-Nova `ring_nova` in Originalgröße | `hazard_looks hz_look_active`, `hz_look_activate` | ok (Regel erfüllt); Aussehen des Bandes an großen Ringen: überarbeiten, [[Bugs & Ideen]] |
| Feuer-Eis-Ring, Feuerringe, Giftring | Codex `ring_band`, darunter Code (Feuermeer) | `hazard_looks hz_band_ring`, `technique_fx tech_band_ring` | Band ok; Feuermeer geliefert 06.12., Einbau offen (`flammenteppich`) |
| Sumpfwelle | Codex `front_seite` | `hazard_looks hz_look_active` | ok |
| Feuerstrahl, Verbindungs- und Kreuzstrahl | Code | `hazard_fx vfx_beam_*` | Einbau offen (`strahl`); Nutzer: „gut“ |
| Feuertornado (wandernd und auf den Magmafeldern) | Codex `wirbel`, seit 06.12. immer in Originalgröße | `hazard_depth hzd_tornado` | ok; hoher Wirbel geliefert 06.12., Einbau offen (`wirbel_gross`) |
| Erdwelle, Atemstrom, Ringfluss, Meteorschweif, Bahnwind | Code | `hazard_depth hzd_*` | Einbau offen (`glutwind`, `schweif`; `wirbel_gross` und `meteor` geliefert 06.12.) |
| Geschosse aller Bosse | Codex `flug`; die Rückfälle (Elementkugel, Void-Kugel, Void-Lanze) sind seit 06.12. entfernt | `boss_combat boss_hazards_draw` | ok; Windgeschoss (Trichter und Spirale per Code): Einbau offen (`wirbel`) |
| Ladung | Code | `hazard_fx vfx_charge` | Feuerzunge und Sammeln am Maul des Drachen seit 12.12. gelöscht (3D-Körper, [[Bosse]]) |
| Wurfkugel des Waldwächters | Codex `flug` | `hazard_looks` | ok |
| Blitz des Runenwächters | Code (Linien) | `hazard_looks hz_look_active` | Einbau offen (Himmelsblitz der Reaktionen) |
| Feuerwand der Arena | Code | `dragon_ultimate dult_arena_draw` | geliefert 06.12., Einbau offen (`flammenteppich`) |
| Drache: alle 17 Attacken (Ströme, Wellen, Wirbel, Ausbrüche, Meteore, Geschosse, Kessel) | Code des Agenten als 3D-Körper nach den Konzepttafeln von Codex ([[Boss-Design]] E2a); ersetzt in jedem 3D-Level die Drachen-Zeilen oben | `boss3d`, `dragon3d`, `sh_boss3d` | erste Fassung 11.12., Abnahme offen |
| Hydra: Angriffskörper (Eis, Blitz, Dunkelheit, Wasser, Atemstrahl, Nebel, Flut) | Code des Agenten als 3D-Körper (Nutzer 07.12.: „ohne Codex, mach alles selbst“) | `hydra_fx`, `sh_hydra_fx` | erste Fassung 07.12., Abnahme offen |

## 6. Gegner im Wald
| Effekt | Machart | Stelle | Stand |
|---|---|---|---|
| Schlag, Pfeil, Beben | Codex `spr_fx_en_slash/dart/quake` (die Spucke `spr_fx_en_spit` ist seit 10.12. entfernt, die Schlange schießt eine Salve des Kugelhagels) | `forest_enemies forest_fx_draw` | ok; `quake` falsch zugeschnitten (07.12., [[Bugs & Ideen]]) |
| Blätter der Fee, Irrlicht | Codex `spr_fx_en_leaves/wisp`; seit 06.12. in der Größe des Imports, das Elite-Irrlicht mit eigenem Bild `spr_fx_en_wisp_big` | `forest_enemies forest_enemy_step` | ok |
| Kugelhagel: Perle, Hof, Kern des Spielers | Claude 10.12. (ohne Codex, Konzept „Perle“ vom Nutzer gewählt): `spr_fx_en_shot` (4 Bilder 13×13, Graustufen für die Rampe), `spr_fx_en_shot_glow` (21×21, additiv), `spr_fx_en_core` (5×5) | `bullet_patterns bp_draw_all`, `bp_core_draw` | neu, ungeprüft im Spiel ([[Kugelhagel]]) |
| Eliten: Körperaura, Frost, Stampfen | Codex `aura_aufrecht`, `aura_niedrig`, `einschlag` | `survivor_balance`, `hazard_looks hz_tech_activate` | ok |

## 7. Welt
| Effekt | Machart | Stelle | Stand |
|---|---|---|---|
| Flammen, Wasserringe, Nebelbänke im 3D-Level | Codex; Nebelbänke in der Breite gestreckt | `w3_pixfx` | bleibt (Wetter) |

## 8. Alte gemalte Sprites
| Sprites | Stand |
|---|---|
| `spr_class_fx_0..7`, `spr_dragon_fx_0..7`, `spr_bv2_swamp_fx_0..8`, `spr_bv2_twins_fx_0..8`, `spr_bv2_fire_projectile`, `spr_bv2_ice_projectile`, `spr_comp_stag` (37) | entfernt am 06.12. (nie gezeichnet oder nur Rückfall); die Importwerkzeuge erzeugen sie nicht mehr |
| `spr_v2_fx_0..5` (6) | nur noch Kern des Gravitationsbrunnens; fällt mit dem Einbau von `wirbel_sog` |
| `spr_fg_firebolt` | Für Fähigkeit 101 im Flug durch die 3D-Kugel ersetzt |
| `spr_fg_icebolt` | Sprite des Objekts der Klassenschüsse, wird nie gezeichnet |
| Entfernte Funktionen (06.12.) | `bv2_fx`, `vfx_element_orb`, `vfx_element_burst`, `vfx_void_orb`, `vfx_void_bolt`, `vfx_vortex`, `vfx_fire_bolt`, `vfx_fire_cone`, `vfx_cone_strip`, `vfx_arcane_bolt`, `vfx_dust_puff`; `class_fx_sprite` heißt jetzt `class_shot_draw` |

## 9. Keine Effektform (bleibt per Code; OK des Nutzers 06.12.)
- **Warn- und Trefferflächen:** `geo_fill`, `geo_fill_band`, `telegraph_*`, `hz_look_warning`. Sie sind die Trefferform selbst und müssen exakt bleiben.
- **Markierungen:** ~~`hostile_bullet_glow/rim`~~ (seit 10.12. entfernt, alle Geschosse sind Perlen), `miniboss_marker_draw`, `boss_direction_draw`, ~~`dwp_world_hint_draw`~~ (seit 19.12. entfernt, Pfeil am Bildrand `dwp_goal_arrow_draw`), `pickup_hint_draw`, `player_hit_outline_draw`.
- **Schatten:** `fx_soft_shadow`, `fx_char_shadow`, `master_shadow_draw`, `w3_shadow_*`, `hz_pre_shadow`; die Schatten- und Wasserkarte der 3D-Welt (`w3_shade_build`, Datentextur, seit 06.12.).
- **Balken und HUD:** Lebensbalken und Zustände in `enemy_draw`, `player_health_draw`, `hud_boss_draw`, `combo_hud_draw`, `hud_minimap`, `hud_orbs_draw`, Menüs (ganze Skripte unter `ui_scripts` der Ausnahmeliste).
- **Licht:** `vfx_glow_line`, `vfx_glow_disc`, `hz_soft_glow`, `hz_glow_radial`, `fx_attacks_draw`, `atmos_*`, Hitzeflimmern.
- **Wetter und Atmosphäre:** `atmos_draw`, Nebelbänke (Regen, Laub und Blüten des 2D-Walds sind seit 09.12. entfernt).
- **Nachbilder der Figur:** `fx_dash_draw`, Nachbild des Geisterschritts (das Sprite der Figur, keine eigene Form).
- **Teilchen als Punkte von 1 bis 2 Pixeln** (`fx_particles fxp_draw`); größere oder geformte Teilchen kommen als Teilchenbilder von Codex (`teilchen`, bestellt).
- **Keine Angriffseffekte, später zu Codex:** Elementarwolken, Aufsammelbares (Trank, Bombe, Aufwertungskugeln), Fundorte und Ziele.
- **Drehung und Spiegelung** eines Bogens (Flugrichtung, Bodenebene, Blickseite) sind kein Maßstab und bleiben.

## Probleme
- Die Ausnahmeliste zählt je Funktion; eine Funktion mit mehreren Effekten hat einen Status und einen Grund (den des größten Postens). Die Tabellen oben sind genauer.
- Die Leistung vieler Stücke in Originalgröße (Gruppen feindlicher Einschläge, bis 128 Formen gleichzeitig) ist nicht gemessen.
