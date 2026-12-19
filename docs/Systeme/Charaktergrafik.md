---
tags: [system, grafik, charaktere]
updated: 2026-12-19
---
# Charaktergrafik

## Schritte am Boden und feinere Arkanistin (K77) · 19.12.2026
Nur für die klassische Samurai und die neue Arkanistin mit Fuchs (Nutzer); Soll: [[Visuelles Leitbild & Animation]] 2a und 5.2.
- **Schritte:** `python tests/tools/characters/step_sync.py` misst die Geh- und Laufbögen dieser Figuren und schreibt `scripts/step_sync` (erzeugt, `step_sync_sheet(name)`: Bildzahl, Schrittlänge eines Zyklus in Bildpixeln, Phase des Aufsetzens, x-Versatz je Bild). `--check` prüft, ob das Skript aktuell ist; `--sheet NAME` zeichnet einen Vorher-nachher-Bogen; `--all` zeigt die Tabelle für alle Optiken, ohne zu schreiben.
  - Ausrichtung am Oberkörper statt an den Füßen; die Lieferung stellte jeden Standfuß auf den Ursprung, der Körper sprang bis zu 50 Welteinheiten. Seitenansicht: Schrittlänge aus der Wanderung des Standfußes, Rest mit höchstens 4 % der Höhe geglättet. Gleiten des Standfußes je Bild (Welteinheiten) vorher → nachher: Arkanistin Gehen 13 → 1,4, Laufen 20 → 6; Fuchs Laufen (Schrittlänge geschätzt, zu wenige Fußkontakte) nur ausgerichtet. Die klassische Samurai behält ihre Ausrichtung am Kopf aus dem Import (ein Körperbezug wackelte dort wegen Pferdeschwanz und Umhang); ihr Schritt folgt nur dem Weg: Gehen 17 → 9, Laufen 12 → 9.
  - Laufzeit: `player_step_advance` und `player_step_ox` in `scripts/player_looks`, Gangart nach Tempo in `ObjectPlayer` `Step_0`, Versatz auch am Griff des Morgensterns (`alt_flail_grip`) und beim Fuchs (`fox_step`, `fox_draw`).
- **Feinere Arkanistin:** `import_alternates.py --actors arcanist,fox` exportiert die gezeichneten Posen aus den Quellen der Lieferung vom 13.12. gemalt (`alternate_delivery.prepare_actor(..., out, pixel=False)` in einen Zwischenordner) und importiert sie wie die Optiken C mit 2 Bildpixeln je Einheit (Arkanistin 1,048, Fuchs 0,604). `player_look_painted` gilt jetzt auch für sie; der Fuchs wird in halber Größe gefiltert gezeichnet. Die Pixelfassung unter `frames/arcanist` und `frames/fox` der Lieferung nutzt das Spiel nicht mehr.

## Sternengärtnerin mit Fuchs in 3D · 19.12.2026
Die Studie basiert auf `alternativen_2026-12-10/arkanistin-a.png`. [Drehbare Vorschau](../../FirstGame_ArtPack/characters/sternengaertnerin_3d_2026-12/index.html) lokal mit WebGL 2 öffnen. Für die Standphase „Gehen“ oder „Laufen“, dann „Fußarbeit“ und „Zeitlupe“ wählen. [Film](../../FirstGame_ArtPack/characters/sternengaertnerin_3d_2026-12/Sternengaertnerin.mp4) und [GLB](../../FirstGame_ArtPack/characters/sternengaertnerin_3d_2026-12/Sternengaertnerin.glb) enthalten Stand, Gehen, Laufen und Angriff. Das Stilbild C der 3D-Reihe und die Gesichtstextur stammen aus Imagegen. Die Eingaben stehen in `prompts.json`.

`HERO_STUDY_3D` in `tests/tools/assets/art_paths.py` führt zum Modell. `arkana.js` erzeugt die Geometrie und berechnet die Beinstellung per inverser Kinematik. `python tests/tools/characters/heldenprobe/bauen.py check` prüft Fußhöhe, Gleiten und Gelenkanschlüsse der Arkanistin auf ebener Fläche. `export` schreibt mit Node.js die Animationen der starren Einzelteile samt Vorwärtsbewegung ins GLB. `film` benötigt zusätzlich Chrome und FFmpeg. Die Beleuchtung der WebGL-Vorschau gehört zur Bühne. Keine GameMaker-Integration, keine Prüfung der Füße auf Spielgelände. → [[Visuelles Leitbild & Animation]] 2a

## Pixelprobe K67 · 15.12.2026

`PIXEL_UMSTELLUNG` in `tests/tools/assets/art_paths.py` führt zur [Lieferbeschreibung](../../FirstGame_ArtPack/pixel_umstellung_2026-12/README.md). Der [Probebogen](../../FirstGame_ArtPack/pixel_umstellung_2026-12/probebogen.png) stellt Held C, Laubpavian und Seidenkönigin in Stand und Angriff den unveränderten Referenzen Arkanistin A und Fuchs gegenüber. Die beiden Beinteile verwenden eine eigene gemeinsame Palette. Der Probebogen bleibt als verworfene Stilprobe außerhalb des Spiels. Die bisherigen Sprites bleiben erhalten. Prüfer und Vorschau in [[Tests & QA]], Soll in [[Visuelles Leitbild & Animation]] 4.5.

## Zweck
**Seit 04.12. importiert (Codex, zweite Lieferung; Claude eingebaut):** `FirstGame_ArtPack/vfx/stil_2026-12/formen/eisgeist/` für Seelenfrost: neutrale Grautreppe, fünf Zustände/acht Richtungen, Zelle 160, Fußursprung 80/144, Standhöhe 84 als Samurai-Bezug. `tests/tools/vfx/prepare_technique_delivery2.py` bereitet Master- und separate gerichtete Angriffsvorlage auf; `figur.json`/`lieferung.json` halten Quellen und Prompts. `prepare_technique_book.py --check` schließt die echte Figurenprüfung ein. Halbierender Import würde 42 Pixel ergeben: beim späteren Einbau Maßstab ausdrücklich erhalten (1:1 oder ganzzahlig 2 nach Halbierung). Platzhalter im Spiel unverändert. [[Techniken & Farben]] Im Spiel als `spr_form_eisgeist_<zustand>` in voller Größe (1:1, keine Halbierung) und über die Eis-Rampe gefärbt (`tech_form_draw(..., 2)`), Stil `knight` der Begleiter in `scripts/combo_charges` (Seelenfrost).

Zusätzlich seit 04.12. (Codex, K46): neun farbige Grafikquellen für Begleiter/Makellos-Formen und Sturmtotem; seit 04.12. (Claude, K46 Block 3) als `spr_form_<figur>_<zustand>` importiert (`tests/tools/vfx/import_techniques.py`, halbe Auflösung, Füße als Ursprung) und über `tech_form_draw` (`scripts/technique_fx`) gezeichnet: Hirschgeist, Lichtfee, Moosgolem und die Begleiter der Entladungen (die Sprites des Sturmtotems sind seit 13.12. entfernt, die Fähigkeit ist gelöscht). `tests/tools/vfx/prepare_technique_figures.py` erzeugt aus `figur.json` fünf Zustände in acht Richtungen (Lauf sechs Bilder), 160er-Zellen, Fußlinie 144, gemeinsame Palette und einen Maßstab je Figur; Totem mit separaten Graustufen-Glasflächen. Prüfung ohne `--build`, Erzeugung mit `--build`. Quellpfad `TECHNIQUE_BOOK_2026_12` in `tests/tools/assets/art_paths.py`; Liefervertrag und Grenzen: `FirstGame_ArtPack/vfx/stil_2026-12/README.md`. Bewegung im Spiel per Aufnahme `techbook` technisch geprüft, keine künstlerische Abnahme. [[Techniken & Farben]] · [[Licht, Wetter & Effekte]]

**Seit 13.12. (K62, Agent): Figuren der Wesen als Tonkarten.** Die acht Wesen der Beschwörung (Eisenwächter, Lavakröte, Winterwolf, Donnerluchs, Sturmfalke, Sandwurm, Lichtkranich, Nachtrabe) zeichnet der Agent selbst (Nutzer 12.12.: kein Auftrag an Codex). `tests/tools/art/wesen/figs.py` baut jede Figur aus einfachen Formen und schattiert sie nach Regel (heller Kopf, Körperton, dunkler unterer Rand; dunkle Figuren mit hellem Rand); `build.py` schreibt die Tonkarten nach `scripts/wesen_figuren` (`--check` meldet einen veralteten Stand). Ein Kartenpixel ist ein Weltpixel, die Füße liegen in der letzten Zeile; `scripts/wesen` färbt mit der Rampe des Elements. Keine Sprites, keine acht Richtungen: zwei Bilder je Figur, gespiegelt nach Blickrichtung.

Die vier Spielfiguren (Held, Arkanistin, Waldläufer, seit 29.11. Samurai) als animierte Sprites in acht Blickrichtungen.

- **Seit 29.11. (Nutzerauftrag):** Die Figuren sind die Entwürfe von Codex (`FirstGame_ArtPack/characters/entwuerfe_2026-11/`). Die alten Figuren (`swordsmanv3`, `magev3`, `rangerv3`), die Vorschau vom 28.11. (`*v4`, Standbild) und das Ausrüstungs-Ebenensystem sind aus dem Projekt entfernt; die Quellgrafik bleibt im ArtPack, der Code in der Git-Historie.
- **Waffe:** Teil der Zeichnung. Ausrüstung ist an der Figur nicht zu sehen und wirkt nur über Werte ([[Visuelles Leitbild & Animation]] 5.5a).

## Konzeptquellen ohne Einbau (10.12.2026)
- `FirstGame_ArtPack/characters/alternativen_2026-12-10/`: zwölf alternative Figurenentwürfe (A/B/C je Klasse), bei der Arkanistin mit Fuchs; Galerie `index.html`, vollständiger Promptsatz `prompts.json`. Gewählt: Held C, Arkanistin mit Fuchs A, Waldläufer C, Samurai C. Noch keine neuen Laufzeit-Sprites oder Auswahl vor dem Run. Soll und Auswahlfolge: [[Klassen]] „Zweites wählbares Aussehen“, Darstellungsversuche: [[Visuelles Leitbild & Animation]] 2a.

## Alternative Figuren – Animationslieferung (13.12.2026)
- `FirstGame_ArtPack/characters/alternativen_animation_2026-12-13/`: Körperfolgen der gewählten Zusatzoptiken, Fuchs und Morgensternteile; Quellen, RGBA-Einzelbilder, Liefermanifest, animierte Exportvorschau und Prüffilme. Vertrag und Grenzen im dortigen `README.md`; keine GameMaker-Ressourcen importiert.
- `tests/tools/characters/alternate_delivery.py`: Quellaudit, technischer Zuschnitt, Export und `--check-export`; `--prepare --preview` erzeugt Körper-PNGs/Prüffilme, `--weapons` die Waffenteile. Quellpfade: `CHARACTER_ALTERNATES_DESIGNS` und `CHARACTER_ALTERNATES_ANIMATION` in `tests/tools/assets/art_paths.py`. Das Bildwerkzeug zeichnet Posen; der Export erzeugt keine Bewegungsposen.
- C bewahrt malerische RGBA-Farben; Arkanistin/Fuchs A erhalten eine Palette je Figur und harte Transparenz. Tatsächliche Zuschnitte verwenden, keinen alten Raster-/48-Farben-Importer darüberlaufen lassen. Ursprung, Maßstab, Phasen und unvermessene Griffanker sind ausdrücklich als Kalibrierungsdaten bzw. offen ausgewiesen. Soll: [[Klassen]] 2, Stilausnahme: [[Visuelles Leitbild & Animation]] 2a.

## Neue Optiken im Spiel (K65, 14.12.2026)
Nutzer: alle neuen Optiken in jedem Level, je Klasse neben der bisherigen wählbar, nie im alten Pixelraster. Soll: [[Visuelles Leitbild & Animation]] 4.4.
- **Import:** `python tests/tools/characters/import_alternates.py [--check | --measure PNG]`.
  - Erzeugt `spr_alt_<actor>_<aktion>_<richtung>`: fünf gezeichnete Richtungen mit je 8 Bildern; Actor `hero`, `ranger`, `samurai`, `arcanist`, `fox`.
  - Die gemalten Optiken C werden einmal auf 2 Bildpixel je Spieleinheit gebracht (Held 0,957, Waldläufer 0,914, Samurai 0,936). Ihre Farbe wird in den durchsichtigen Rand gezogen, damit die Filterung keine dunkle Kante zeigt.
  - Texturgruppen `Figur_Alt_Held`, `_Waldlaeufer`, `_Samurai` und seit K77 `Figur_Alt_Arkanistin` mit Mipmaps. ~~Arkanistin A und Fuchs bleiben 1:1.~~ Seit 19.12. aus den Quellen fein (oben, K77).
  - Morgensternteile `spr_alt_flail_ball` (8 Rollbilder), `_link_flat`, `_link_edge`.
  - Erzeugtes Skript `scripts/alt_figures`: `alt_grip(aktion, richtung, bild)` liefert den Griffring des Helden als x, y und „gesehen“. In 428 von 800 Bildern ist er gemessen; sonst wird er geschätzt, läuft mit dem Körper mit und liegt am Körper. `alt_contact(actor, aktion)` liefert das Trefferbild (3, laut den Phasen der Lieferung).
- **Laufzeit:** `scripts/player_looks`.
  - Die Wahl je Klasse steht in `firstgame_settings.ini` `[Figuren]` (1 neu, 0 bisherig); voreingestellt ist die neue Optik.
  - `player_alt_asset`: jede Klasse hat eigene Hits 1–9. Der Held dreht sich bei Hit 4–6 im Wirbel (`wirbel_run` beim Laufen). Die Samurai schlägt Hit 4–6 im Lauf mit `_run` und lädt in der Haltepose des Finales mit `charge`.
  - `player_body_draw` zeichnet den Körper; `player_portrait` liefert das Menübild. Aktion und Eingabe des Bildes liest es aus `visual_action_now` und `input_moving`, die `ObjectPlayer` `Step_0` setzt (seit 18.12.; die Werte dort sind lokale `var` und im Draw nicht sichtbar).
  - `player_initialize_artpack` prüft alle Sprites der Optik und lädt ihre Texturgruppe vor.
- **Zeichnung (K67, 15.12.):** Held, Waldläufer und Samurai C zeichnet `ObjectPlayer` Draw gefiltert in halber Größe in die Fläche von 1920×1080, also 1:1 auf Full HD. Seit K77 (19.12.) ebenso Arkanistin A und Fuchs ([[Rendering & Pixelraster]]). Die scharfe Ebene aus K65 ist gelöscht.
- **Morgenstern** (`scripts/alt_flail`):
  - Kette aus 5 Gliedern zu je 6 Einheiten und eine Kugel am Griffring, mit Schwerkraft und Bodenreibung (nur Darstellung).
  - Bei Hit 1–3 und 7–9 zieht der Schlag die Kugel von hinter der Schulter durch die Angriffsrichtung; beim Trefferbild ist sie am Boden. Jeder neue Hit schwingt von der anderen Seite. Im Wirbel kreist sie auf Hüfthöhe.
  - Teile nördlich der Figur liegen hinter ihr. Ist der Griffring in der Pose verdeckt, beginnt die Kette hinter dem Körper.
- **Fuchs A** (`fox_alt_pose` in `scripts/arcanist_fox`): eigene Pose zu jedem Hit über die ganze Rolle. Nach 2,5 s Stehen setzt er sich. Sonst gilt das Bild des bisherigen Zustands, auf 8 Bilder gestreckt.
- **Auswahl:** Auf der Karte der Charakterauswahl wechseln Links/Rechts (A/D, Steuerkreuz) oder ein Klick auf die Zeile „Optik“ die Optik der markierten Klasse. Das Talentmenü zeigt die gewählte Optik.
- **Tests:** Suite `visual`. Sie prüft alle Aktionen der neuen Optik in fünf Richtungen mit 8 Bildern, die Wahl von Hit 5 im Laufen und die Zeichnung in der Fläche von 1920×1080 in halber Größe (K67).

## Wichtige Dateien
- **Sprites:** `spr_fg_<actor>_<zustand>_<richtung>`
  - Actor `ranger` aus diesem Import; `hero`, `arcanist` mit Fuchs `fox` und `samurai` von Codex (unten). Die alten Actors `mage` und `swordsman` sind seit 10.12. bzw. 17.12. entfernt (Quellen bleiben unter `FirstGame_ArtPack/characters/`).
  - 15 Zustände: `idle`, `walk` 8, `run` 8, `turn`, `attack1`–`attack3`/`attack4`, `jump` 3, `fall` 2, `landing`, `hurt` 3, `dodge`, `dive`, `slide`, `death` 5. Bildzahlen wie bei den alten Figuren.
  - Gezeichnet sind die fünf Richtungen `down`, `down_left`, `left`, `up_left`, `up`; `right`, `down_right`, `up_right` werden beim Zeichnen gespiegelt.
  - Zelle 160 × 160, Ursprung 80/145, Füße auf Zeile 144, Standhöhe 80 px, 24 Farben je Klasse, harte Transparenz. 230 Sprites, 775 Bilder.
- **Laufzeit:** `scripts/player_artpack`
  - `player_actor(class)`, `player_actions(actor)`, `player_drawn_direction(dir)` (Richtung und Spiegelung), `player_visual_asset(actor, aktion, richtung, stufe)`, `player_visual_direction(winkel)`.
  - `player_motion_life`: Streckung beim Absprung, Stauchung bei der Landung, Neigung in die Bewegung (nur Darstellung).
- **Zeichenstellen:** `objects/ObjectPlayer/Draw_0` (Spielfigur über `player_body_draw`, Tod mit der Todesanimation; gemalte Optiken gefiltert zwischen `paint_begin` und `paint_end`), `title_draw` in `scripts/title_menu` (Figur in der Charakterauswahl in der gewählten Optik).
- **Item-Icons:** `spr_item_icons_<actor>` (20 Bilder, Bild = Slot·4 + Stufe; 2026-11 aus den Ausrüstungsteilen der alten Figuren gerendert), `equipment_item_icon` und `equipment_item_tier` in `scripts/equipment`.
- **Import:** `python tests/tools/characters/import_character_models.py [--check] [--report] [--sheet PNG]`.
- **Tests:** Suite `visual` (`tests/visual_harness.gml`: alle Zustände in acht Richtungen, Standhöhe im Spiel gemessen, Kontaktbogen), Suite `feature` (Sprites, Spiegelung, Angriffsstufen), Suite `classes` (Ursprünge).

- **Samurai (seit 29.11., vierte Klasse):** Sprites `spr_fg_samurai_<zustand>_<richtung>` aus den Bögen von Codex (`FirstGame_ArtPack/characters/samurai_animation_drafts_2026-11/`: Laufen, Springen, Rolle; 8 Richtungen × 8 Posen). Die Angriffsposen aus Schnitt, Stich und Fächer (`spr_fg_samurai_attack1–3`) sind seit 09.12. entfernt: Die Samurai zeigt immer ihre Posen der Hits 1–9; `import_samurai.py` liest diese drei Bögen nicht mehr.
  - Import: `python tests/tools/characters/import_samurai.py [--sheet PNG|--check]`. Es schneidet jede Pose mit allem, was am Körper hängt, aus ihrer Zelle, skaliert alle mit einem Faktor (Standhöhe 82–84 px), stellt die Füße auf die Fußlinie (die Klingenspitze darf darunter reichen) und den Körper auf die Zellmitte, 40 Farben. Seit 03.12. entfernt es die in die Angriffsposen gemalten Schlagbögen und Wirbel (`tests/tools/characters/smear_strip.py`, auch für Hit 7–9 in `import_codex_figures.py`); den Schlag zeigt nur noch der Effekt-Bogen von Codex (Nutzer: „man soll nur die neuen sehen“).
  - Platzhalter aus Vorhandenem: Stehen, Drehen, Treffer = Bereitschaftspose; Gehen = Laufen; Fallen, Landen = Teile des Sprungs; Hechtsprung, Slide = Teile der Rolle; Tod = Hocke des Sprungs.

## Wie der Import arbeitet
Codex lieferte je Klasse, Richtung und Zustand einen Streifen aus 160er-Zellen. Der Import korrigiert drei Mängel der Lieferung:
1. **Maßstab:** Außer nach unten hat Codex jedes Bild einzeln so vergrößert, dass es die Zelle füllt. Ein geduckter Angriff war dadurch größer als ein Gehbild.
   - Der Import liest die Figurenhöhe jedes Bildes aus den Rohquellen (`quellen/<klasse>_animation_<richtung>_atlas.png`). Dort steht je Richtung alles in einem Maßstab, eine Zeile je Zustand.
   - Das Standbild wird 80 px hoch, jedes andere Bild behält seine Höhe im Verhältnis dazu.
   - Blätter ohne Standbild (nach unten: `atlas_02`) werden über die Pixeldichte geeicht.
   - **Pixeldichte:** Die mittlere Länge gleichfarbiger Pixelreihen wächst mit dem Vergrößerungsfaktor. Gegen die Rohquellen geprüft, sagt sie den Maßstab eines Bildes auf ±5 % voraus, unabhängig von der Pose.
   - Zeigt ein gelieferter Streifen eine andere Pose als die Rohquelle (liegend statt geduckt), weichen Quelle und Dichte um mehr als 10 % voneinander ab; dann entscheidet die Dichte.
   - Ausnahme von Hand: Das nachgelieferte Ausweichen des Waldläufers von hinten (eigenes Blatt mit gröberen Pixeln) bekommt den Faktor des Standbilds.
2. **Farben:** Die Richtung „unten“ hatte 24 Farben mehr als die übrigen. Jedes Bild wird auf die 24 Farben der Seiten- und Rückansichten abgebildet.
3. **Seitenversatz:** Codex hat jedes Bild nach seinem Umriss zentriert; ein ausgestellter Umhang schob den Körper zur Seite, Gehen → Laufen sprang um etwa 10 px. Aufrechte Zustände werden am Kopf ausgerichtet (Kopf an der Stelle des Standbilds). Ausweichen, Hechtsprung, Slide und Tod behalten die Lage von Codex.

Kontrolle: `--report` zeigt die Zielhöhe jedes Bildes und markiert Dichte-Fälle (`d`) und Handfälle (`s`). Die Kopfbreite aller Bilder liegt im Median bei 1,00 der Kopfbreite des Standbilds.

## Seit 29.11. (sechster Auftrag)
- Samurai: Ausweichen ohne die Purzelposen (Rollen-Bogen Posen 1, 2, 2, 5, 6) und blasse Figur während des Stoßes (`ObjectPlayer` `Draw_0`); Nachbilder wie bei allen Klassen.
- `player_hit_outline_draw` (`scripts/gameplay`): dünne Trefferlinie um die Füße, trägt den Schildanteil.

## Seit 03.12.2026 (Nutzerauftrag 02.12.): Held, Arkanistin mit Fuchs, eigene Hit-Posen
- **Neue Figuren von Codex** (Entwürfe gewählt vom Nutzer: Held 1, Arkanistin/Fuchs 3): `player_actor` gibt für `Sword` den Helden mit Morgenstern (`hero`), für `Mage` die Arkanistin (`arcanist`). Die alte Arkanistin `spr_fg_mage_*` (80 Sprites) ist seit 10.12. entfernt (Hinweis des Nutzers: im Ressourcenbaum lagen alte und neue Arkanistin und der Fuchs durcheinander); die Figur liegt im Ordner `Sprites/Charaktere/Arkanistin`, der Fuchs in `Arkanistin/Fuchs`. Der alte Schwertmeister `spr_fg_swordsman_*` bleibt unbenutzt im Projekt (Entfernen offen).
- **Hit-Posen 1–9:** `spr_fg_<actor>_hit<k>_<richtung>` für Held, Arkanistin und Samurai (alle neun; die Samurai seit 07.12. mit den Posen von Codex für ihre schweren Hiebe, ohne Kettenposen) und den Waldläufer (7–9; seine Hits 1–6 spielen die Angriffsposen der Kettenstufe wie bisher). `player_visual_asset(…, _hit)` wählt den Bogen des laufenden Hits (`attack_hit`, gesetzt in `master_sword_step` und `class_weapon_auto_step`; Altmodus: die Stufe). `player_hit_contact` nennt das Trefferbild je Bogen, `player_attack_frame` / `player_hit_frame` legen es genau auf den Treffer (Nahkampf: Kettenuhr und `atl_stage_window`; Fernkampf: Freigabezeit `attack_release`). Die Talentvorschau nutzt dieselbe Regel.
- **Fuchs** (`scripts/arcanist_fox`): Begleiter der Arkanistin, nur Darstellung (keine Kollision, kein Schaden). Folgt ihr seitlich hinter ihr, läuft, sitzt, zuckt bei Treffern; spielt in jedem Auto-Hit mit: Hits 2 und 8 Sprung zum Ziel und zurück, Hit 3 Sprung zum Ziel und Schweifgeste dort, 6 und 9 lange, übrige kurze Schweifgeste. Sprites `spr_fg_fox_<idle|run|leap|cast|hurt>_<richtung>`, Standhöhe 40. Gezeichnet in `ObjectPlayer` `Draw_0` vor oder hinter ihr, je nach Tiefe.
  - Seit 04.12. abends mit Abstand: wechselnde Plätze 36–64 px um die Arkanistin über `companion_spot` (wie die Begleiter, [[Zauber & Passiva]]). Der Hirschgeist ist seit 04.12. zwei Drittel so groß: `import_techniques.py` verkleinert ihn beim Import (`FIGURE_SCALE`, `shrink`: Mittelung, Alphaschwelle, Rückführung auf die eigene Palette), weil ein Laufzeitmaßstab von 2/3 flimmern würde.
- **Import:** `python tests/tools/characters/import_codex_figures.py [--only hero,arcanist,fox,samurai,ranger] [--check] [--report] [--sheet PNG --states … --dirs …]`, Schneiden über `tests/tools/characters/codex_cells.py`. Befunde der Lieferung und was das Werkzeug dagegen tut:
  - **Raster:** Die Leinwände halten kein 160er-Raster. Das Raster ergibt sich aus den Mittelpunkten der Figuren; jede Pose wird als zusammenhängende Teile ausgeschnitten (Kette und Klinge über die Zellgrenze bleiben ganz, Nachbarzeile und Fuchs bleiben draußen).
  - **Maßstab:** Jeder Bogen hat seinen eigenen, und auch die Zeilen eines Bogens sind verschieden groß (meist Zeile 0 größer, die stehende Arkanistin 1,3-fach). Jede Zeile wird an der Körperhöhe ihrer Bezugspose auf die Standhöhe gebracht (Held 84, Arkanistin 88 mit Hut, Fuchs 40 je Bogen, weil er von der Seite flacher ist); `ratio` gibt die Höhe der Bezugspose zur Standpose (von Auge am Kontaktbogen).
  - **Richtungen:** Nur einige Bögen zeichnen die linken Zeilen als Linksansicht, die meisten zeigen auch dort Rechtsansichten. Die Zeilen 5–7 (oben-rechts, rechts, unten-rechts) sind überall Rechtsansichten; das Werkzeug nimmt sie gespiegelt für die linke Seite, die Engine spiegelt wie bei allen Klassen für rechts. So wechselt die Kugel zwischen zwei Animationen nicht die Seite.
  - **Farben:** eine Palette je Figur (Held und Arkanistin 48 Farben, Fuchs 24); die Hits 7–9 des Waldläufers nehmen die Farben seiner vorhandenen Sprites; die Hits 1–9 der Samurai importiert `tests/tools/vfx/import_samurai_heavy.py`.
  - **Leinwand:** Füße eine Zeile über dem Ursprung, Körperachse auf dem Ursprung; weit reichende Posen bekommen eine breitere Leinwand (bis 282 px).
- **Platzhalter, weil die Bögen nicht passen:** Arkanistin Drehen (Bogen 4×6) = Stehen, Landen (Bogen 5×4) = erste Pose des Sprungs, Hit 5 (Entwurf 2 mit Geweihhut) = Posen von Hit 7, Hit 9 (Stab aus Entwurf 2) = Posen von Hit 4. Nicht verwendet: die Übersichten „Entladung/Makellos“ aller Klassen (andere Figuren als die gewählten), die Sammelübersichten Hits 1–6 von Samurai (rotes Gewand) und Waldläufer (Kapuze), der Paarbogen „Rolle mit der Arkanistin“ des Fuchses.

## Seit 07.12.2026: schwere Hiebe der Samurai (Codex 06.12.)
- **Samurai, Wirbel und Finale (18.12.).** Acht Posenfolgen und Effektquellen unter `characters/samurai_combos_2026-12` im ArtPack. Erzeugung mit `tests/tools/art/build_combo_art.py` über `art_paths.SAMURAI_COMBOS`. Seit 19.12. importiert über `tests/tools/vfx/import_skill_delivery.py`. `heavy_combo_pose` wählt für die Standardfigur in `player_body_draw` und für die Talentvorschau die Bilder je Blickrichtung. Treffer 4–6 haben eigene Laufbilder. Treffer 9 hält beim Laden die Klinge mit zunehmendem Licht. → [[Effekt-Bestand]]
- **Posen der Hits 1–9:** `spr_fg_samurai_hit<k>_<richtung>` (fünf gezeichnete Richtungen, je 8 Bilder, Zelle 160, Ursprung 80/145, unverändert übernommen) aus `FirstGame_ArtPack/` (Pfad `SAMURAI_HEAVY_POSES` in `tests/tools/assets/art_paths.py`); Import `python tests/tools/vfx/import_samurai_heavy.py [--check]` (nicht mehr `import_codex_figures.py`). `player_hit_has` gibt der Samurai alle neun, `player_actions` nennt für sie hit1–9 ohne attack1–3; das Bild wählt `heavy_pose_frame` (Ausholen, gehaltene Pose, Schlag, Nachschwingen nach `heavy_hit_table`). Die Kettenposen attack1–3 der Samurai spielt das Spiel nicht mehr.
- **Spitze der Klinge:** `scripts/heavy_tips` (vom Import erzeugt) hält je Hit und Richtung den Punkt, an dem die Klinge vor dem Schlag aufblitzt.

## Abhängigkeiten
[[Spieler & Bewegung]] (Animationszustände, Bildtakt) · [[Klassen & Startwaffen]] (Angriffsbilder je Kombostufe) · [[Ausrüstung]] (Icons, Stufe) · [[UI, HUD & Menüs]] (Charakterauswahl) · [[Licht, Wetter & Effekte]] (Randlicht, Nachbilder der Rolle) · [[Tests & QA]] (Suiten `visual`, `feature`, `classes`)

## Bekannte Probleme / Grenzen
- **Künstlerisch nicht abgenommen.** Die Figuren sind KI-Entwürfe; kleine Schwankungen der Kopfgröße (bis etwa ±10 %) in Posen mit erhobener Waffe oder ausgebreiteten Haaren sind möglich.
- **Kein Waffenleuchten mehr:** Es brauchte Handanker je Bild, die es nur für die alten Figuren gab.
- **Keine Haar- und Umhangfedern mehr:** Haar und Umhang bewegen sich nur noch in der Zeichnung.
- **Seitenlage von Ausweichen, Hechtsprung, Slide und Tod** stammt von Codex (Umrissmitte); dort kann die Figur zwischen Bildern leicht seitlich springen.
- **Ausweichstufen** (`bewegungsstufen/`: Rückschritt, Phasendash, Phasenlauf) sind nur im ArtPack, nicht importiert; Mechanik offen (Nutzerentscheidung 29.11.).
- **Held und Arkanistin von Codex (03.12.):** KI-Konzeptbögen, nicht künstlerisch abgenommen; Größe einzelner Posen kann um etwa ±10 % schwanken (Maßstab von Auge), die Schweifgeste des Fuchses oben-links schaut nach rechts (so im Bogen). Fuchs-Posen je Hit (`fuchs/hit1–9` des Auftrags) fehlen in der Lieferung; Sprung und Schweifgeste vertreten sie.
- **Kollisionsmaske:** `combat_mask()` (`scripts/gameplay`) dupliziert seit 03.12. `spr_fg_hero_idle_down` (vorher `spr_fg_swordsman_idle_down`); die Box kommt aus dessen Ursprung und ist für alle Klassen gleich.
