---
tags: [log]
updated: 2026-12-21
---
# Änderungslog (neueste Einträge oben, je 2–5 Zeilen). Ältere Einträge: [[LOG_2026]]

### 2026-12-21 · Claude · K81 Paket 3 Teil 3: Drache Aschenfluegel
- Neu: `godot/scripts/sim/bosses/boss_dragon.gd` (neun Fähigkeiten aus den Bausteinen, Nahkampf, Wellen, vier Drehbücher), `godot/scripts/view/boss_view.gd`, `shaders/boss_flame|boss_dust|boss_bed.gdshader`, `boss_matter.gdshaderinc`, `godot/tests/dragon_tests.gd` (28 Prüfungen), Figur `godot/assets/figures/dragon.*`, Klänge, `ui/bosscap.png`.
- Geändert: `bosses.gd` (Berührung, `interject`, Kessel ab sechs, `start_test`), `boss_def.gd`, `shots.gd` (`single`, Lebensdauer, Familien), `population.gd`, `world_view.gd`, `fx.gd`, `hud.gd` (Bossleiste, Phasentitel), `overlay.gd` (Namensleiste), `main.gd` (`boss=`), `tests/tools/godot/import_assets.py` (Posen des Drachen). `visual-qa` gelaufen, Befunde nachgebessert.

### 2026-12-21 · Claude · K81 Paket 3 Teil 2: Bossrahmen nach K79
- Neu: `godot/scripts/sim/bosses.gd`, `godot/scripts/sim/bosses/boss_def.gd`, `godot/tests/boss_tests.gd` (33 Prüfungen). Zeitplan, Skalierung, Drehbuch, Namensleiste, Kessel, Luft, Vernichtungsangriff, Neustart nach verlorenem Leben, Tod mit Truhe und Kugel.
- Geändert: `horde.gd` (`F_BOSS`, `body_r`, `max_r`), Treffertests der Formen und `heavy.gd`, `hero.gd` (`receive` mit `sure`), `hazards.gd` (Schachbrett, Nachbrennen, Schwenk), `sim.gd`, `population.gd` (`hold`), `elements.gd`, `run_tests.gd`.

### 2026-12-21 · Claude · K81 Paket 3 Teil 1: gemeinsame Gefahren-Bausteine
- `godot/scripts/sim/hazards.gd` (neu, ersetzt `zones.gd`): Kreis, Ring, Kegel, Linie, Kreuz, Fläche, Turm, Blick, Markierung, Rückstoß, eine Uhr je Besitzer, Wurzeln und Gift an der Heldin (`hero.gd`), Eliten nutzen die Bausteine (`horde.gd`, `bot.gd`, `sim.gd`).
- Bild: `world_view.gd`, `shaders/fx_area.gdshader` (Ring und Streifen dazu), `fx.gd` (`hz_on`). Tests: `godot/tests/hazard_tests.gd` (41 Prüfungen), `run_tests.gd`, `demo_events.gd`.

### 2026-12-21 · Claude · Samurai-Neuzeichnung zurückgestellt (Wahl C)
- Nutzer wählt C: Teil 2a wartet auf eine feine Vorlage der Hiebe, des Aufladens und der Kombo-Posen; bis dahin bleibt die Samurai ganz grob. Geändert: `docs/Design/Roadmap & Vertical Slice.md`, `docs/DECISIONS.md`, `docs/HANDOFF.md`, `docs/Bugs & Ideen.md`.

### 2026-12-21 · Claude · K81 Paket 2 Abschluss: visual-qa, Dampf und Splitter ruhiger
- `visual-qa` für Paket 2: bis zu 96 Dampffelder leuchteten als Eisfelder über dem halben Bild. Dampf jetzt graue Schwaden ohne Licht (`rx_steam`), Splitter kleines Splittern, „Weniger bei Masse“ für Reaktionen, Ränge einer Fusion nur mit Ton (`godot/scripts/fx/fx_abilities.gd`, `godot/scripts/sim/reactions.gd`).
- Doku: `Systeme/Godot-Fassung.md`, Bugs & Ideen (Hinweise des Prüfers), Roadmap, HANDOFF.

### 2026-12-21 · Claude · Bossfähigkeiten aus gemeinsamen Bausteinen
- Auftrag des Nutzers festgehalten in `docs/Design/Technische Architektur.md` 8 (dazu der übrig gebliebene Satz „Pixelbilder, ungefiltert“ nach der Grafikregel ersetzt), Roadmap K81 Zeile 3, `DECISIONS.md`, HANDOFF.

### 2026-12-21 · Claude · K81 Godot Paket 2 Teil 20: Reaktionen und Fusion
- Neu `godot/scripts/sim/reactions.gd`: Zustände der Elemente, alle 21 Reaktionen mit den Zahlen der Vorlage, Fusion (Angebot auf Rang 9, Ränge 1–9, Wahlränge 3/6/9); Daten aus `rx_pair` und `fmc_fusion_defs` per `tests/tools/godot/build_abilities.py` nach `godot/data/abilities.json`.
- Angeschlossen in `horde.gd` (Zustand, Flucht, Würfe, Seelen), `forms/form.gd` (Haken in `dmg`), `abilities.gd`, `progress.gd`, `hero.gd`, `sim.gd`; Bild und Ton in `fx/fx_abilities.gd`, `view/world_view.gd`, `ui/hud.gd`, `ui/screens.gd`.
- Tests `godot/tests/reaction_tests.gd` (63 Prüfungen). Paket 2 damit gebaut; Doku in `Systeme/Godot-Fassung.md`, Roadmap, Bugs & Ideen.

### 2026-12-21 · Claude · K81 Paket 3 ohne Musterboss und ohne Halt
- Nutzer: alle Bosse der Reihe nach, kein Halt nach dem ersten; einziger Halt noch der Entwurf des Talentnetzes. Roadmap K81 (Zeile 3, Halte, „Was der Spieler sieht“), `DECISIONS.md`, HANDOFF, `AGENTS.md` (Halte).

### 2026-12-21 · Claude · Klassen in Godot: nur Samurai und Arkanistin mit Fuchs neu gezeichnet
- Präzisierung des Nutzers in `docs/Design/Visuelles Leitbild & Animation.md` 4.6 (Frage zu den Optiken C damit entschieden), `Klassen.md` (Look, zweites Aussehen entfällt), Roadmap K81 Paket 4, `DECISIONS.md`, HANDOFF. Held und Waldläufer offen.

### 2026-12-21 · Claude · Grafikregel: alle Figuren in Bildschirmauflösung im Pixel-Look
- Neue Regel des Nutzers in `docs/Design/Visuelles Leitbild & Animation.md` 4.6 und `Leitbild.md` G8; alte Sätze gestrichen in `AGENTS.md`, `Klassen.md`, `Assets & Pipeline.md`, `Fähigkeiten, VFX & Audio.md`, `Kampf & Begegnungen.md`, `Systeme/Welt 3D.md`, `Systeme/Godot-Fassung.md`, `.claude/agents/visual-qa.md`, `.codex/agents/visual-qa.toml`, HANDOFF, Bugs & Ideen, DECISIONS.
- Roadmap K81: Teil 2a „Samurai neu gezeichnet“ nach Paket 2.

### 2026-12-21 · Claude · K81 Godot Paket 2 Teil 19: eigene Wahlränge der passiven Fähigkeiten
- `godot/scripts/sim/forms/form_schild.gd` (Splitterschild, Lebensschild, Bollwerk), `form_aura.gd` (Frosthauch), `form_begleiter.gd` (Hirschgeist, Lichtfee, Moosgolem, zweites Wesen `twin`), `form_schritt.gd` (Geisterschritt), `form_wall.gd` (Dornenwall), `form.gd` (`_own_pv`, Geschoss mit Schaden), `fields.gd` (Lichtkreis, Erdriss, Fallstart).
- `horde.gd` (`weak_until`, Konter), `heavy.gd` (`add_charge`), `abilities.gd` (`counter_until`, Reihenfolge Lichtschild vor Schild, Geschosse), `shots.gd`; Tests `choice_tests.gd`, `passive_tests.gd`: Godot-Logik 634 PASS.

### 2026-12-21 · Claude · K81 Godot Paket 2 Teil 18: eigene Wahlränge von Klingenwirbel und Frostlanze
- `godot/scripts/sim/forms/form_wirbel.gd` (Weiter/Enger Kreis, Bumerang, Geschossfänger, Wirbelsturm, Schleier), `form_strahl.gd` (Frostspitze, Rückkehr, Gletscher, Dreizack, Zersplittern, Eiswand); Tornado in `fields.gd`, Splitter beim Tod für alle Formen (`Form.shards`, `Fields.shatter`).
- Tests: `choice_tests.gd`; Godot-Logik 581 PASS.

### 2026-12-21 · Claude · K81 Godot Paket 2 Teil 17: eigene Wahlränge von Sternenfall, Gravitationsbrunnen, Sonnenurteil
- `godot/scripts/sim/forms/form_regen.gd` (Schauer, Komet, Sternenkreis, Sternenregen, Polarstern), `form_wirbel.gd` (Implosion, Fluch, Zwillingsbrunnen, Schwarzes Loch, Gegenpol), `form_flaeche.gd` (Markierung, Echo, Wandernde Säule, Jüngstes Gericht, Heiliger Boden); `Form.second_target`.
- Tests: `choice_tests.gd`; Godot-Logik 571 PASS.

### 2026-12-21 · Claude · K81 Godot Paket 2 Teil 16: eigene Wahlränge von Feuerball, Kettenblitz, Frostnova
- Neu `godot/scripts/sim/forms/fields.gd` (Felder der Wahlränge nach `spell_field_add`); Haken in `form.gd`, `abilities.gd`, Bilder in `fx_abilities.gd`; `Horde.mark_until`; großer Schritt entfällt bei Wahl B auf Rang 6 (`ability_data.gd`).
- Feuerball (Glutboden, Zwillinge, Meteor, Glutkern, Kleine Sonne), Kettenblitz (Gabelung, Leiter, Gewitterzelle, Kugelblitz, Himmelsschlag), Frostnova (Splitter, Schockwelle, Eisgefängnis, Permafrost, Eissäulen); Option `picks=` in `main.gd`.
- Tests: `choice_tests.gd` erweitert; Godot-Logik 554 PASS; Bilder selbst geprüft.

### 2026-12-21 · Claude · K81 Godot Paket 2 Teil 14 und 15: Elementkugeln, Ziehmenü, Truhe, Wahlränge der Formen
- Neu `godot/scripts/sim/elements.gd` (Behältnisse, Aufladungen, Zwischenquelle der Kugeln), Truhe und Kugel in `pickups.gd`, `Abilities.give_element`; HUD-Bogen und Ziehmenü in `hud.gd`/`screens.gd`, Lichter in `fx.gd`, `fx_abilities.gd`, `world_view.gd`; Phiolen und Funken über `tests/tools/godot/import_assets.py`.
- Wahlränge 3/6/9: `build_abilities.py` liest `fmc_form_defs`, `spell_variant_defs`, `fmc_config`; `Form.chose`/`_chosen`/`dmg`, Nachhall in `abilities.gd`, Kettensprünge in `form_kette.gd`, Fenster in zwei Schritten (`progress.gd`, `screens.gd`), Aufnahme-Option `choose=` in `main.gd`.
- Tests: neu `element_tests.gd`, `choice_tests.gd`; Godot-Logik 535 PASS, ganzer Lauf (Stand Teil 14) 9 PASS; Bilder selbst geprüft.

### 2026-12-21 · Claude · K81 Godot Paket 2 Teil 13: Angebot aus allen 15 Formen, Neu würfeln
- `godot/scripts/sim/abilities.gd`: Angebot aus den neutralen Formen des Katalogs (`pool`), gehaltene Form als ihre Fassung, Karte „Build vollständig“; `progress.gd`: Neu würfeln (3 je Lauf, nicht an der Truhe), `open_choice`; `sim.gd`, `main.gd`, `ui/screens.gd` (Knopf, Taste R, höhere Karten für vier Wertzeilen).
- Tests: `ability_tests.gd` und `run_tests.gd` auf das Angebot der Formen umgestellt; Godot-Logik 473 PASS; Bild des Fensters selbst geprüft.

### 2026-12-21 · Claude · K81 Godot Paket 2 Teil 12: passive Formen in allen acht Fassungen
- `godot/scripts/sim/forms/form_aura.gd`, `form_schild.gd`, `form_begleiter.gd` neu gefasst, neu `form_schritt.gd` und `form_wall.gd` nach `scripts/abilities_v3` und `passives_v3` (je acht Fassungen, Werte aus `ab3_pv_values`, `build_abilities.py` liest sie mit).
- Haken im Kampf: `form.gd` (touch, roll, perfect, after_hit, weapon_factor, taken_factor, bullet, area, hitter, frames), `abilities.gd`, `hero.gd`, `horde.gd` (Fluch `hex_until`, Angreifer `sim.hit_by`), `shots.gd` (Schütze je Geschoss), `sim.gd`; Bild: `fx_abilities.gd` (passive Dinge, Begleiterfiguren, `ab_ready`).
- Tests: neu `godot/tests/passive_tests.gd` je Fassung ihre Regel; Godot-Logik 466 PASS, Import PASS; Bilder von acht Fassungen selbst durchgesehen; `visual-qa` und ganzer Lauf NOT RUN.

### 2026-12-21 · Claude · K81 Godot Paket 2 Teil 11: Form Beschwörung in allen acht Fassungen
- Neu `godot/scripts/sim/forms/form_beschwoerung.gd` nach `scripts/form_beschwoerung` (Eisenwächter, Lavakröte, Winterwölfe, Donnerluchs, Sturmfalke, Sandwurm, Lichtkranich, Nachtraben); `horde.gd` mit Ködern (`lures`, Ziel normaler Gegner statt der Heldin) und `died_ids`; `abilities.gd` kennt die Form.
- Tests: `godot/tests/form_tests.gd` je Wesen seine Regel; Godot-Logik 419 PASS, Import PASS; Bilder aller acht selbst durchgesehen (Wesen ohne Gestalt, [[Bugs & Ideen]]); `visual-qa` und ganzer Lauf NOT RUN.

### 2026-12-21 · Claude · K81 Godot Paket 2 Teil 10: Form Welle in allen acht Fassungen
- Neu `godot/scripts/sim/forms/form_welle.gd` nach `scripts/form_welle` (Doppelwoge, Flammenwoge, Erstarrte Woge, Donnerschritt, Mitreißer, Lawine, Gnadenwoge, Geisterritt); `abilities.gd` kennt die Form.
- Bild: `fx_abilities.gd` mit dem Aussehen „front“ (Bogen am Boden mit Gischt, Glut hinter der Flammenwoge, Eisband, Staub der Lawine).
- Tests: `godot/tests/form_tests.gd` je Fassung ihre Regel; Godot-Logik 406 PASS, Import PASS; Bilder aller acht selbst durchgesehen (schwache in [[Bugs & Ideen]]); `visual-qa` und ganzer Lauf NOT RUN.

### 2026-12-21 · Claude · K81 Godot Paket 2 Teil 6 bis 9: Formen Nova, Regen, Fläche und Wirbel in allen acht Fassungen
- `godot/scripts/sim/forms/form_nova.gd` neu geschrieben (Frostnova unverändert, dazu die sieben eigenen Fassungen), neu `form_regen.gd`, `form_flaeche.gd`, `form_wirbel.gd` nach den GameMaker-Skripten; `form.gd` mit `hh`, `add_picture`; `horde.gd` mit `died`; `heavy.gd` zählt Schlusshiebe (`finishes`, Klingenwirbel); `abilities.gd` kennt die neuen Formen.
- Bild: `fx_abilities.gd` mit Speichen, Ringen, Lichtpunkten, Flammensäule am Geschoss und den Ereignissen `ab_drop`, `ab_pulse`, `ab_arcs`, `ab_zap`, `ab_quake`.
- Tests: `godot/tests/form_tests.gd` je Fassung ihre Regel; Godot-Logik 391 PASS, Import PASS; Bilder aller 32 selbst durchgesehen (schwache in [[Bugs & Ideen]]); `visual-qa` und ganzer Lauf NOT RUN.

### 2026-12-21 · Claude · K81 Godot Paket 2 Teil 4 und 5: Formen Strahl und Kette in allen acht Fassungen
- Neu `godot/scripts/sim/forms/form_strahl.gd` nach `scripts/form_strahl` (mit Frostlanze 123 aus `scripts/spell`), `form_kette.gd` neu geschrieben (Kettenblitz unverändert, dazu die sieben eigenen Fassungen); `form.gd` mit `seg`, `way`; `horde.gd` mit Fluch und `fallen`.
- Bild: `fx_abilities.gd` mit Strecken (`ab_line` in sechs Stilen), Brandstreifen, Erdriss, Lichtzeichen, bleibenden Strichen („links“) und den Eiswänden der Kältebrücke.
- Tests: `godot/tests/form_tests.gd` je Fassung ihre Regel; Godot-Logik 332 PASS, Import PASS; Bilder aller 16 selbst durchgesehen (schwache in [[Bugs & Ideen]]); `visual-qa` und ganzer Lauf NOT RUN.

### 2026-12-21 · Claude · K81 Godot Paket 2 Teil 3: Form Fächer in allen acht Fassungen
- Neu `godot/scripts/sim/forms/form_faecher.gd` nach `scripts/form_faecher` (Klingenfächer, Glutodem, Kristallfächer, Blitzschere, Schwalbenflug, Geröllwurf, Sternensaat, Nachtkrallen), eingehängt in `abilities.gd`.
- Bild: `fx_abilities.gd` mit Feuerkegel (`ab_breath`, Partikelart `breath`), Blitzklingen („blades“), Zuschnappen, Krallenrissen, Lichtsäulen; Steine fliegen mit Höhe, kleine Salven dämpfen ihr Licht. Modellregel des Nutzers in [[HANDOFF]] und im Memory.
- Tests: `godot/tests/form_tests.gd` je Fassung ihre Regel; Godot-Logik 303 PASS, Import PASS; Bilder aller acht im Hintergrund selbst durchgesehen; `visual-qa` (am Ende von Paket 2) und ganzer Lauf NOT RUN.

### 2026-12-21 · Claude · K81 Godot Paket 2 Teil 2: Form Geschoss in allen acht Fassungen
- Nutzer: „mach alles hier in diesem Chat … auch die nachfolgenden“ (Rest von Paket 2 und folgende Pakete). Spürklinge, Eisblume, Donnerkeil, Rammwind, Walzstein, Pilgerlicht und Seelenfresser nach `scripts/form_geschoss` (`godot/scripts/sim/forms/form_geschoss.gd`); Werkzeugkasten aller Formen in `forms/form.gd`, `ability_data.gd` (`pierce`, `spread`), `horde.gd` (Wegstoßen, Frostsperre, Gefressene), `main.gd`, `fx.gd`.
- Bild: `godot/scripts/fx/fx_abilities.gd` zeigt die Dinge aller Formen (Geschoss, Bodenlicht, Stein), Blitz vom Himmel, Aufschlag, Heilung; Klänge aller Elemente und Formen übernommen (`tests/tools/godot/import_assets.py`, `godot/assets/sfx/`).
- Tests: neu `godot/tests/form_tests.gd` (Werte aller 80 aktiven und passiven Katalogeinträge, je Fähigkeit ihre Regel); Godot-Logik 283 PASS, Import PASS; Bilder im Hintergrund selbst durchgesehen; `visual-qa` am Ende von Paket 2.

### 2026-12-21 · Claude · K81 Godot: Skelette in Bildschirmauflösung
- Nutzer: „die anderen Skelettmobs [sehen] auch ok aus, mach die einfach auch hd bildschirmauflösend“. `tests/tools/godot/import_assets.py` (`board_frames`, `_resized`, `_bled`) schneidet Späher und Wache aus den gemalten Tafeln in doppelter Größe; `godot/assets/figures/skeleton_scout.*`, `skeleton_guard.*` neu, `skeleton_warrior.*` gelöscht (ungenutzt); `godot/scripts/view/world_view.gd` (ganze Horde gemalt, `HORDE_BLADE` statt `HORDE_PAINTED`), `fx.gd`, `figure_batch.gd`.
- [[DECISIONS]], [[Kampf & Begegnungen]] „Normale Gegner der Godot-Fassung“, [[Godot-Fassung]], [[Bugs & Ideen]] (Heldin einzige Pixelfigur), [[HANDOFF]].
- Tests: Godot-Logik 263 PASS, Import PASS, `docs` PASS; eine Aufnahme aus Minute 7 selbst durchgesehen (Größe wie vorher, Kanten sauber); `visual-qa` einmal für beide Figurenänderungen des Tages: Skelette ohne Pixelraster, Kanten sauber, Stand und Größe plausibel (PASS); die dunklen Wachen heben sich im dunklen Wasserhof im Gedränge nur mäßig ab (Risiko, notiert); Samurai in allen 140 Ausschnitten die normale Figur (PASS; das gemeldete Rot ist ihr Trefferblinken). Bewegung und ganzer Lauf NOT RUN.

### 2026-12-21 · Claude · K81 Godot: Samurai schlägt alle neun Hiebe mit ihrer normalen Figur
- Nutzer: beim aufgeladenen neunten Hieb „kommt da eine ganz andere Samurai … der normale Sprite soll einfach wie vorher die Drehung machen“. Die Tafeln `combo4` bis `combo10` (Codex 19.12.) sind aus dem Bestand; `godot/scripts/view/world_view.gd` zeigt für jeden Hieb `hit<Bild>` ihrer Figur, `tests/tools/godot/import_assets.py` übernimmt `hit4`, `hit6` bis `hit9`, `godot/assets/figures/samurai.*` neu, `figure_batch.gd` (Kommentar).
- Regel für alle Klassen in [[Klassen]] 2 „Angriffe zeigen die eigene Figur“, [[DECISIONS]], [[Godot-Fassung]], [[Bugs & Ideen]] (Vorlage GameMaker zeigt die Tafeln noch), [[HANDOFF]].
- Tests: Godot-Logik 263 PASS, Import PASS; `docs` PASS; Aufnahme der Hiebe 4 bis 9 im Hintergrund selbst durchgesehen (überall die normale Figur); `visual-qa` und ganzer Lauf NOT RUN.

### 2026-12-21 · Claude · K81 Godot Paket 2 Teil 1: sechs Musterfähigkeiten, Halt
- Unterbau Ablauf × Element plus eigene Regel: `godot/scripts/sim/ability_data.gd`, `abilities.gd`, `forms/form.gd` und sechs Formen (`form_geschoss`, `form_kette`, `form_nova`, `form_begleiter`, `form_aura`, `form_schild`); `fireball.gd` entfällt. Zahlen per Werkzeug aus der Vorlage (`tests/tools/godot/build_abilities.py` → `godot/data/abilities.json`, `godot/tests/abilities_reference.json`). Angeschlossen in `sim.gd`, `progress.gd`, `hero.gd` (Schild fängt ab), `horde.gd` (Verlangsamen, Schock, Einfrieren).
- Bild und Ton: `godot/scripts/fx/fx_abilities.gd` (neu), `fx.gd`, `fx_kit.gd` (`bolt`, `wash`, Bodenmal mit Muster), Shader `fx_bolt`, `fx_wash`, `fx_shell`, `fx_sprite`, `world_view.gd` (Zustandsfarben); Oberfläche `hud.gd`, `screens.gd`, `overlay.gd`, `ui.gd` (drei aktive und drei passive Plätze, Karten, Symbole nach Form und Element). Bestand: `import_assets.py` (Symbole `icon_form_*`, Wesen, Klänge; `icon_101_*` gelöscht), `build_fx_textures.py` (Reif, Kristall), `tests/tools/assets/art_paths.py`.
- Aufnahmen: `tests/tools/godot/record_abilities.py`, elf Bögen in `FirstGame_ArtPack/vfx/godot_faehigkeiten_2026-12-21/`, Film `%LOCALAPPDATA%\FirstGame-Tests\godot\p2_alle_sechs.mp4`; dafür `main.gd` (`build=`, `frames_on=` …), `godot/tests/demo_events.gd`. Ältere Einträge dieses Logs nach [[LOG_2026]] verschoben.
- [[DECISIONS]], [[Godot-Fassung]], [[Roadmap & Vertical Slice]] K81 Paket 2, [[Bugs & Ideen]] „offen nach Paket 2 Teil 1“, [[HANDOFF]].
- Tests: Godot-Logik 263 PASS (neu `godot/tests/ability_tests.gd`: Werte aller Ränge gegen die Vorlage, Build, Angebot, Zustände, sechs Formen), Import PASS, ganzer Lauf von 30 Minuten 7 PASS, `docs` PASS; `visual-qa` einmal (Elemente unterscheidbar PASS; Frostnova Rang 6 zu flächig, Fackel der Glutmotte zu hell: beide danach gedämpft, nicht erneut geprüft; Bodenlicht schneidet an Mauern hart ab: offen). GameMaker-Suiten und Messung der fünf Regeln NOT RUN.

### 2026-12-21 · Claude · K81 Godot: Horde nur noch Laubpavian und Skelette
- Nutzer: „bei den normalen Gegnern … nur die Skelette und diese Paviane … alte hässliche Sprites, alle raus“. Fee, Schlange, Irrwisch und Elite-Irrwisch aus Logik, Bild, Effekten und Bestand entfernt (`godot/scripts/sim/horde.gd`, `shots.gd`, `godot/scripts/fx/fx.gd`, `godot/assets/figures/` 12 Dateien gelöscht); der gemalte Laubpavian neu als Krieger (`tests/tools/godot/import_assets.py`, `godot/assets/figures/baboon.*`, `godot/scripts/view/world_view.gd`, `figure_batch.gd`), gefiltert mit weichem Rand (`godot/shaders/figure.gdshaderinc`, `figure_painted.gdshader`, `figure_painted_edge.gdshader`; `figure.gdshader` und `figure_ghost.gdshader` spiegeln jetzt um den Fußpunkt).
- [[DECISIONS]], [[Kampf & Begegnungen]] „Normale Gegner der Godot-Fassung“, [[Godot-Fassung]], [[Bugs & Ideen]], [[HANDOFF]]. Parallel lief die Sitzung „K81 Paket 2“ im selben Verzeichnis; committet sind nur die eigenen Änderungen.
- Tests: Godot-Logik 184 PASS, Import PASS, ganzer Lauf von 30 Minuten 7 PASS (Höchststand 300 Gegner, 300 Geschosse); `docs` FAIL mit einem Fehler in `tests/tools/godot/build_abilities.py` (offene Datei der Sitzung Paket 2, kein Fehler aus diesem Auftrag); `visual-qa` einmal (keine alten Gegner, Kanten sauber, Verdeckung stimmig; Kontaktschatten des Pavians auf dunklem Boden schwach, Umriss der Elite im Gedränge dünn).

### 2026-12-21 · Claude · K81 Godot: verdeckte Heldin als Schattenriss
- Nutzer: „Schattenriss nehmen“. `godot/shaders/figure_ghost.gdshader`: Fassung C statt B (eine blassblaue Fläche mit heller Linie statt ihrer eigenen Farben); Vergleichsbogen neu beschriftet (`FirstGame_ArtPack/vfx/godot_muster_2026-12-20/heldin_verdeckt.png`).
- [[DECISIONS]] (B ersetzt), [[Kampf & Begegnungen]] 8, [[Godot-Fassung]], [[Bugs & Ideen]], [[HANDOFF]].
- Tests: Godot-Logik 184 PASS, Import PASS, `docs` PASS; `visual-qa` einmal (Heldin zu finden, Geschosse lesbar, Linie ohne Lücken: PASS; Versatz zum sichtbaren Teil aus dem Einzelbild nicht belegbar, die Tafel liegt nach Bauart deckungsgleich).

### 2026-12-20 · Claude · K81 Godot: verdeckte Heldin scheint durch
- Nutzer: „Umriss bauen“. Neu `godot/shaders/figure_ghost.gdshader`, zweite Tafel der Heldin in `world_view.gd`, `figure_batch.gd`: Wo Gegner oder Wände sie verdecken, scheint ihre Gestalt durch, mit heller Linie; Geschosse und Effekte bleiben darüber.
- Drei Fassungen verglichen (`FirstGame_ArtPack/vfx/godot_muster_2026-12-20/heldin_verdeckt.png`), gebaut ist B „Gestalt und Linie“ ([[DECISIONS]], [[Kampf & Begegnungen]] 8, [[Godot-Fassung]], [[Bugs & Ideen]]).
- Tests: Godot-Logik 184 PASS, Import PASS, `docs` PASS; `visual-qa` einmal (kein klarer Fehler, zwei Beobachtungen in [[Bugs & Ideen]]). Unverdeckt ändert sich kein Bildpunkt (Vergleich zweier Aufnahmen), kein Flimmern in einer Folge von 24 Schritten.

### 2026-12-20 · Claude · K81 Godot Paket 1: ein ganzer Lauf
- Effekte auf Fassung A „Glutkern“ festgelegt, B und C samt Tasten `1` `2` `3` entfernt (eigener Commit); gebogene Luft nur bei großen Treffern ([[DECISIONS]], [[Fähigkeiten, VFX & Audio]] 3).
- `godot/`: ganzer Versunkener Tempel (`import_assets.py`, `stage_builder.gd`, `world_map.gd`, `nav.gd`), Samurai vollständig (`hero.gd`, `heavy.gd`), alle Gegnerarten und Wellen (`horde.gd`, `population.gd`, `shots.gd`, `zones.gd`), Erfahrung, Stufen, Fundstücke (`progress.gd`, `pickups.gd`), HUD und Fenster (`scripts/ui/`), Effekte (`fx.gd`, `fx_kit.gd`, neue Shader), selbst spielender Lauf (`bot.gd` statt `demo.gd`), `main.gd`, `sim.gd`.
- Aufnahmen laufen im Hintergrund ohne Fokus (`tests/tools/godot/run.py`, Nutzer: Tests sollen den PC nicht blockieren). Horde beschleunigt (Raster ohne Listen, kein Wandtest auf freiem Boden).
- Tests: Godot-Logik 184 PASS, Import PASS, `docs` PASS, ganzer Lauf von 30 Minuten (`run_tests.gd -- long`) 7 PASS; `visual-qa` einmal, Trefferblitz nachgebessert, Rest in [[Bugs & Ideen]]. Messung der fünf Regeln und Lasttest NOT RUN. [[Godot-Fassung]], [[Roadmap & Vertical Slice]], [[HANDOFF]].

### 2026-12-20 · Claude · K81 Plan „Alles nach Godot“ freigegeben
- Nutzer: „Plan freigeben“. [[Roadmap & Vertical Slice]]: Vorschlag wird Plan (sieben Pakete, Stand je Paket), der Plan des Ausschnitts ist ersetzt, K79 und K80 sind Teil von K81. [[DECISIONS]], [[Fähigkeiten, VFX & Audio]] 3 (gewählte Fassung A).
- `AGENTS.md`: Godot als Hauptweg, GameMaker als Vorlage (Tech-Stack, Lieferung, Arbeitsteilung, Tests); [[00_Index]], [[Godot-Fassung]], [[Bugs & Ideen]].
- `godot/Ausschnitt starten.cmd` heißt jetzt `godot/Spiel starten.cmd`; Projektname und Kommentare ohne „Ausschnitt“.
- Tests: Godot-Logik 34 PASS, Import PASS, `docs` PASS. Kein Spielcode geändert.

### 2026-12-20 · Claude · K81 Godot: Paket 0 (Bühne und Muster), Auftrag auf das ganze Spiel erweitert
- Neu `godot/`: Projekt, Spiellogik ohne Bild (`scripts/sim/`: Samurai mit Laufen, Rolle, Combo 1; Skelettkrieger als Liste; Feuerball Rang 1), Darstellung (`scripts/view/`: Südtor des Versunkenen Tempels mit Licht, Wasser, Pixelfiguren), Effekte in drei Fassungen A „Glutkern“, B „Druckwelle“, C „Feuerblüte“ (`scripts/fx/`, `shaders/`).
- Neu `tests/tools/godot/`: `import_assets.py` (Figuren, Welt, Klänge aus dem Bestand), `build_fx_textures.py`, `run.py` (Import, Tests, Bilder, Filme), `compare.py`. Neue Notiz [[Godot-Fassung]].
- Nutzer abends: Wechsel endgültig, das ganze Spiel wird übertragen (mit den besprochenen Änderungen). Plan als Vorschlag in [[Roadmap & Vertical Slice]] K81, wartet auf Freigabe; [[DECISIONS]].
- Tests: Godot-Logik 34 PASS (`run.py test`), Import PASS, `docs` PASS; Prüfer `visual-qa` einmal mit den drei Vergleichsbögen (`FirstGame_ArtPack/vfx/godot_muster_2026-12-20/`), vier Befunde nachgebessert. Messung der fünf Regeln und Lasttest NOT RUN. GameMaker unverändert, dort keine Suite gelaufen.

### 2026-12-20 · Claude · K78 Anzeige und Effekte (Teile 1, 2, 3, 5)
- Grüne Heilzahlen (`scripts/combat_feedback`, `reset_round`) und Buff-Leiste nach Fassung A (`scripts/buffs`, `spr_buff_glyph`, `hud`, `menu_v3`).
- Effekte nach Fassung A „Nur feine Pixel“: 3D-Körper der Fähigkeiten aus (`S3D_BODIES` in `form_skill3d`), Pixelbilder zurück (`form_geschoss`, `form_faecher`, `form_kette`, `form_schild`, `passives_v3`, `spell_v2`, `spell_variants`, `ObjectPlayer` Draw); neu aus feinen Pixeln: Feuerstern, Sturmwolke, Gewitterwolke mit Blitz, Sonnenfeuer, Zündung der Reaktionen, Windkäfig (`form_regen` `fm_cloud_px`, `forms` `fm_burst_px`, `reactions`, `form_flaeche`).
- Ruckeln: Elementwolken per Shader (`sh_cloud_points`, `elements`), 1,0 statt 4,7 ms je Bild; Schadensmesser rechnet viermal je Sekunde (`damage_meter`). Aufnahme einer Horde mit festem Build: `record_scene.py --build/--fuse/--patch/--swap` (`scene_harness`, `run_native_harness`).
- Tests: Kompilieren, docs, static, effects, anchors, regression (628), visual (43), level (54) PASS; feature PASS (1649) in der Wiederholung nach einem nativen Absturz; boss, world, perf NOT RUN. Symbole (Teil 4): Konzeptbild, Stilwahl offen. Offenes → [[Bugs & Ideen]] K78.

### 2026-12-20 · Claude · Plan K78–K80 festgehalten, eigenständige Fassung
- Plan nach dem Spieltest abgenickt: K78 Anzeige und Effekte, K79 Bosse wie in FFXIV, K80 Talentbaum wie in Path of Exile 2; Soll in [[Boss-Design]] E5, [[Kampf & Begegnungen]] 9 und Begegnungen, [[Fähigkeiten, VFX & Audio]] 3, [[Progression & Builds]], [[Roadmap & Vertical Slice]] K78–K80, [[DECISIONS]], Ideen in [[Bugs & Ideen]].
- Eigenständige Fassung ohne GameMaker gebaut; `tests/tools/build_production.py` wartet jetzt bis 20 Minuten auf Igor (vorher 120 s, zu kurz).

### 2026-12-19 · Claude · Absturz beim Sternenstoß, Messung des Ruckelns
- `spell_second_target` prüft, ob das erste Ziel noch lebt: Der Sternenstoß der Arkanistin löst verzögert aus, starb das Ziel bis dahin, stürzte das Spiel ab (`scripts/spell_variants`). Kommentar in `scripts/player_looks` an K77 angepasst.
- Leistung gemessen: K77 ändert die Bildzeit nicht; größte Posten im Profil der Horde in [[Bugs & Ideen]] K61 (5).

### 2026-12-19 · Claude · K77 Schritte am Boden und feinere Arkanistin
- Nur klassische Samurai und neue Arkanistin mit Fuchs: Geh- und Laufbilder folgen dem zurückgelegten Weg, stehen am Körper statt an den Füßen, Gangart nach Tempo (`scripts/step_sync` erzeugt von `tests/tools/characters/step_sync.py`, `player_looks`, `ObjectPlayer` Step, `alt_flail`, `arcanist_fox`, `player_artpack`). → [[Charaktergrafik]]
- Arkanistin A und Fuchs fein aus ihren Quellbildern wie die Optiken C (`import_alternates.py --actors arcanist,fox`, `alternate_delivery.py`, 200 Sprites, Texturgruppe mit Mipmaps). `record_scene.py --classic`, Feature-Test.
- [[Visuelles Leitbild & Animation]] 2a/4.4/4.5/5.2, [[Klassen]], [[DECISIONS]], [[Roadmap & Vertical Slice]] K77, [[Spieler & Bewegung]], [[Tests & QA]], [[Bugs & Ideen]], [[HANDOFF]].

### 2026-12-19 · Codex · Sternengärtnerin mit Fuchs in 3D
- Eine bewegliche Studie des K65-Skins A mit drehbarer Vorschau, Fußansicht, Film und GLB unter `characters/sternengaertnerin_3d_2026-12`. → [[Charaktergrafik]]
- `tests/tools/characters/heldenprobe/`, `art_paths.py`, [[Visuelles Leitbild & Animation]], [[DECISIONS]], [[HANDOFF]].

### 2026-12-19 · Claude · K76 Paket 6: Neu würfeln
- Im Stufenaufstieg neue Karten nach denselben Regeln, 3 Mal je Lauf; Taste R (dort frei), Y am Pad oder Knopf unten rechts mit Restzahl; nicht bei der Truhe und nicht in der Wahl eines Wahlrangs (`spell_choices_v2`, `spell_ui_v2`, `pad_input`, `reset_round`, `ObjectController` Step, `feature_harness`). → [[Progression & Level-up]]
- Nach der Sichtprüfung: der Trefferbogen am Bildrand ist schmaler (`hud_cues`). Abschluss K76: Prüfer `qa` und `visual-qa`, Leistungsmessung Horde.

### 2026-12-19 · Claude · K76 Paket 5: Schadenszahlen und Gegnerleisten
- Schadenszahlen im GUI in einer eigenen Zahlenschrift des Baukastens mit Umriss (`UKF_NUM`), Waffe weiß, Zauber in ihrer Elementfarbe, Krits bernstein und größer, kurzes Anschwellen; Einstellung „Schadenszahlen: Alle / Zusammengefasst / Aus“ (Standard Zusammengefasst). Gegnerleisten schmal, dunkel gerahmt, rot (Elite violett) mit goldener Spur des eben verlorenen Lebens.
- `combat_feedback`, `ui_kit`, `game_feel`, `settings_list`, `gameplay` (`enemy_draw`), `spell`, `hud`, `ObjectMonster` Create, `feature_harness`. → [[Licht, Wetter & Effekte]], [[Gegner & Spawns]], [[Spielgefühl]]

### 2026-12-19 · Claude · K76 Paket 4: Lesbarkeit
- Eine Kennzeichnung für Benutzbares (Lichtring, nah Name und Aktion auf dunkler Plakette): Truhe, Arena, Wellenkreis, Fundort, Elementkugel, Ausrüstung, Weg nach unten. Pfeile am Bildrand nur für den offenen Weg nach unten und das Bosstor (Pfeil an der Figur entfernt). Roter Bogen am Rand zur Richtung eines Treffers, unter 30 % Leben roter pulsierender Rand mit Herzschlag.
- `scripts/hud_cues` neu; `hud`, `map_events`, `world_progression`, `map_markers`, `elements`, `gameplay`, `boss_combat`, `foe_heavy`, `ObjectController` Step und Draw_73, `feature_harness`, `effect_exceptions.json`. → [[Spielgefühl]]

### 2026-12-19 · Claude · K76 Paket 3 entfällt
- Nutzer: keine Kamera-Vorausschau, die Kamera bleibt fest auf der Figur; das Wackeln aus Paket 2 bleibt. Soll, DECISIONS, Roadmap und HANDOFF angepasst, kein Code (`docs/Design/Kampf & Begegnungen.md`, `docs/DECISIONS.md`, `docs/Design/Roadmap & Vertical Slice.md`).

### 2026-12-19 · Claude · K76 Paket 2: Treffergefühl
- Trefferpause für alle Klassen, für Krits und schwere Zaubertreffer länger, Zucken in Schlagrichtung ohne Rückstoß; Kurzstopp bis 60 ms bei Elite, Boss und schwerem Treffer am Spieler; ein Bildschirmwackeln mit Obergrenze und Einstellung; besiegte Gegner kippen weg; Töne für Krit, Kill und Elite, steigende Tonhöhe beim Aufsammeln (`game_feel` neu, `combat_feedback`, `audio_manager`, `gameplay`, `spell`, `boss_combat`, `world3d`, Steps der Weltobjekte).
- Eine Einstellungsliste für Titel, Pause und Optionen (`settings_list` neu, `gameplay`, `menu_v3`, `title_menu`). Tests in `feature_harness`, `visual_harness`; `world_harness` hebt den Kurzstopp nach einem Bosstod im Test auf. → [[Spielgefühl]], [[Speichern & Einstellungen]]

### 2026-12-19 · Claude · K76 Paket 1: Ausweichen reagiert sofort
- Eingabepuffer 0,15 s für Rolle und Sprung, die Rolle bricht Lande- und Slide-Erholung ab, Bogen der Bereitschaft unter dem Helden mit Aufleuchten und leisem Ton (`gameplay_polish` `movement_step`, `move_ready_draw`; `hud`, `gameplay`).
- Fünf neue Aufnahmen für K76 (`roll_ready`, `k_crit`, `k_kill`, `k_elite`, `heartbeat`; `Audio/Sources/recorded_picks.py`, `sounds/sfx_rec_*`). Prüfungen in `tests/feature_harness.gml`. Build-Zeitlimit von `QA/tools/run_qa_regression.py` wie bei den anderen Runnern (900 s statt 180 s). → [[Spieler & Bewegung]], [[Audio]], [[Tests & QA]]

### 2026-12-19 · Codex · Einbau der Fähigkeiten abgeschlossen und an Claude übergeben
- 95 Sprites für sechs Reaktionen samt Fusionen, Symbole, Samurai und Wegpfeil in `FirstGame.yyp`. Zeichenwege in `reactions`, `menu_v3`, `spell_ui_v2`, `hud`, `map_markers`, `player_looks`, `samurai_heavy` und `talent_v3`. Quellen und Import im ArtPack, `tests/tools/art` und `tests/tools/vfx`.
- Aufnahmen in `scene_harness`, `record_scene.py` und `run_native_harness.py`. → [[Zauber & Passiva]], [[Tests & QA]], [[HANDOFF]]

### 2026-12-19 · Codex · K68 Feuerball aus der Rückmeldung vom 15.12. abgeschlossen
- Durchschlag der Gegnerreihe ab Rang 1. Gemeinsamer Kontaktradius für Flug und Zielsuche behebt den Fehler beim Spielende. `feature` und `review` PASS.
- Dateien `cast_spell`, `combat_feedback`, `spell`, `spell_v2`, `spell_variants`, Katalog und Generator, `tests/feature_harness.gml`, [[Formen & Elemente]], [[Zauber & Passiva]], [[Tests & QA]].

### 2026-12-19 · Claude · K76 Spielgefühl geplant
- Plan vom Nutzer abgenickt: Ausweichen mit Puffer und Vorrang, Treffergefühl, Kamera mit Vorausschau, einheitliche Kennzeichnung, Schadenszahlen und Gegnerleisten neu, Neu würfeln; Tasten bleiben. Umsetzung in einer neuen Sitzung nach Codex' Commit.
- Dateien [[Kampf & Begegnungen]], [[Progression & Builds]], [[Roadmap & Vertical Slice]], [[DECISIONS]], [[Bugs & Ideen]], `docs/HANDOFF.md`.

### 2026-12-19 · Claude · K73 Nachtrag · Weg nach unten auffindbar
- Der offene Bogen zur nächsten Etage war im Spiel nicht zu finden (sah aus wie Kulisse, kein Hinweis). Jetzt: violettes Licht im Bogen, Pfeil am Bildrand mit „ABSTIEG“, Schrift „WEG NACH UNTEN“ auf dunkler Plakette, Ring beim Hineinstellen; Meldung nennt den Pfeil.
- Dateien `scripts/map_events`, [[Karten & Etagen]], [[Bugs & Ideen]] (Vorschläge zum Spielgefühl).
