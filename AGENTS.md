# FirstGame – Anleitung für KI-Agenten (Claude Code und Codex)

**Einzige Hauptquelle** für beide Agenten. `CLAUDE.md` importiert nur diese Datei. Projektsprache, Doku und Berichte sind **Deutsch**. Laufender Stand: `docs/HANDOFF.md`.

## Projekt
- **Spiel:** Pixel-Art-Action-RPG im Run-Format: Top-down, Runs von 30 Minuten, Horden, Builds, anspruchsvolle Bosskämpfe. Leitbild und alle Designregeln: `docs/Design/` (siehe „Design-Kanon“).
  - Klassen: Held `Sword` (bis 03.12. Schwertmeister), Arkanistin `Mage`, Waldläufer `Ranger`, seit 29.11. Samurai `Samurai` (Größenmaßstab für künftige Figuren), jeweils mit automatischer Startwaffe. Figuren von Codex in acht Richtungen (`docs/Systeme/Charaktergrafik.md`); seit 03.12. ist der Held mit Morgenstern die Klasse `Sword` (im Spiel „Held“) und die Arkanistin die Figur mit Fuchs (Begleiter, nur Darstellung), mit eigenen Posen und Effekten für die Auto-Hits; bei der Samurai sind Stehen, Treffer und Tod Platzhalter, ihr Ausweichen ist ein Phasenstoß ohne Rolle.
  - Fähigkeiten (seit 02.12.): 12 aktive und 12 passive im Angebot, Stufe 1–9, je 3 Plätze (seit 04.12.; 02.–04.12. je 4), Wahlränge auf Rang 3, 6 und 9, Fusionen; aktive lösen automatisch aus (kein Tastendruck), Passiva sind Heilung, Schilde, Kontrolle und Begleiter. Seit 01.12. bringt Rang 6 den großen Sprung (Fläche, Ketten mit Flächentreffer, durchdringender Feuerball, Sternenfall im ganzen Bild), Rang 9 hat seit 05.12. keine Haki-Stufe mehr (nur Werte und Wahl); Bosse nehmen vom Sprung keinen Mehrschaden. Die früheren 18 + 18 und ihr Altmodus sind seit 05.12. gelöscht (Nutzer: „Altmodus komplett raus“; `docs/Systeme/Zauber & Passiva.md`).
  - Pausemenü (Escape, seit 29.11. im Stil von Codex): Reiter Status, Ausrüstung, Zauber, Talente, Optionen; Taste T öffnet den Talent-Reiter, Tab die Weltkarte (`docs/Systeme/UI, HUD & Menüs.md`). HUD seit 29.11. nach Entwurf G: Minimap im Eck, Leben und Erfahrung als dünne Leisten daneben, Bossleiste in Klammern; seit 01.12. Zeit ganz unten, Bossleiste oben, Auto-Hit-Leiste doppelt so breit wie drei Fähigkeiten, drei Herzen für die Leben. Testhilfen (unverwundbar, jeder Treffer tötet) als Knopf über der Minimap in jedem Modus, Testpunkte in der Werte-Spalte des Talentfensters (Entwicklungs-Builds). Seit 02.12. Testraum im Testmenü: Trainingspuppe mit Schadenszähler, Fähigkeiten auf jedem Rang, Stufe, Talentpunkte, Ausrüstung, Monster und Bosse auf Knopfdruck (Taste P; `docs/Systeme/Boss-Testmodus.md`).
  - Talente (seit 29.11.): kleine Knoten sind nur Werte; zwei große Knoten je Klasse geben die Auto-Hits (Hit 1 frei, erster Knoten Hit 2–3, zweiter Hit 4–6 mit Schleife 4-5-6; Schaden setzt die Folge auf 1 zurück) und sind die einzigen Knoten mit Element, wählbar erst bei vollen Rängen. Linksklick lernt, Rechtsklick verlernt; die Vorschau spielt die echten Auto-Hits. Seit 01.12. ist der Baum eine dunkle Sternenkarte (Konzept von Codex, `scripts/talent_tree_v4`) mit Werte-Spalte und Shift-Fenster; der Talentbaum-Entwurf im Titelmenü (Entwicklungs-Builds) bearbeitet nur das Layout und übergibt es als Text (`docs/Systeme/Talente.md`). Ausrüstung mit sieben Plätzen (Ring). Fundorte und optionale Ziele je Run: `docs/Systeme/Weltkarte & Laufziele.md`.
  - Elementarpartikel (seit 28.11., statt Münzen; Objekt `ObjectElementParticle`): geben Erfahrung und zählen dauerhaft je Element; sie schalten Elementarversionen großer Talentknoten frei, die den Auto-Hit verändern. Seit 29.11. kleine Wolken aus Leuchtpunkten, die verschmelzen (`docs/Systeme/Elemente.md`).
  - Level und Kampagne (seit 30.11.): neun Level in drei Akten, je 30 Minuten; bis eigene Level entstehen, ist jedes der Wald (`Room1`) mit eigenen Faktoren (`campaign_config`); Level 2 ist seit 05.12. der „Versunkene Schrein“ in 3D (`RoomShrine`, Gegner und Bosse des Waldes, Zahlen unverändert). Das nächste Level öffnet der Endboss (in Entwicklungs-Builds ist seit 05.12. jedes Level zum Testen wählbar; ein Sieg dort zählt nicht für den Spielstand); Stand je Spielstand (drei Plätze, automatisch gespeichert, `docs/Systeme/Spielstände & Titelmenü.md`). Seit 01.12. drei Leben je Lauf: Nach einem Tod geht es auf der Stelle weiter, ein Boss beginnt neu. Sumpf und Aschenfrost-Ruinen sind seit 29.11. aus dem Spiel entfernt (Nutzerauftrag).
  - 3D-Welt (seit 05.12., Nutzer): Die Welt eines Levels wird echtes 3D (zuerst Level 2 „Versunkener Schrein“ nach Dragon-Quest-III-HD-2D-Vorbild, nicht kopiert); Figuren, Gegner, Bosse, Effekte und UI bleiben Pixel. Der Wald bleibt vorerst 2D. Codex baut die Modelle in Blender (Auftrag `FirstGame_ArtPack/world3d/AUFTRAG_CODEX_WELT3D_LEVEL2_2026-12.md`), Claude Renderer, Kamera, Grundriss und Einbau (`docs/Systeme/Welt 3D.md`). Level 2 läuft seit 05.12. in 3D (`scripts/world3d`, Präfix `w3_`): Figuren und Codex' Effektbögen stehen aufrecht am Fußpunkt, Warnflächen und Felder liegen am Boden. Seit 05.12. mit der Welt von Codex (Bausatz und Ausgestaltung, Paket 2/3), Wasser, Mondschatten, den Pixeleffekten der Welt (`scripts/w3_pixfx`: Flammen, Wasserringe, Nebelbänke), dem Verlauf (Nebel ab Minute 25, Saal als Bossplatz) sowie Fundorten, Zielen und Karte.
  - Gegner im Wald (seit 29.11.): Skelettkrieger, -späher und -wache als Horde, selten Waldfee, Waldschlange und Wald-Irrwisch mit Eliteform (`docs/Systeme/Gegner & Spawns.md`).
  - Bosse (seit 28.11.): Minibosse in Minute 5, 15, 25 (Waldwächter, Runenwächter, Dornenhüter); Hauptbosse in Minute 10, 20, 30 mit 9 Fähigkeiten, freigeschaltet 3/6/9 nach Begegnung. Feste Reihenfolge im Wald: Sumpfbehemoth, Zwillingshexen, Drache als Endboss. Der Drache als Endboss kämpft seit 02.12. nach einem geschriebenen Ablauf wie ein Ultimate (Kombinationen, Kessel, Zwischenphase, Enrage; `docs/Design/Boss-Design.md` E2, `scripts/dragon_ultimate`). Übersicht aus dem Code: `docs/Systeme/Bosskatalog.md` (`python tests/tools/write_boss_catalog.py`). Figuren seit 29.11.: Zwillingshexen als astrale Lichtkörper (die früheren Hexen sind seit 30.11. gelöscht), Sumpfbehemoth als krötenartiger Mireheart, Drache aus Teilen und grün; seit 03.12. nicht mehr geschützt, er darf überarbeitet oder ersetzt werden wie alles andere (K46), Minibosse mit Zwischengrafik (`docs/Systeme/Bosse.md`). Die Attacken des Drachen zeigen ihre Fläche ohne Marker (keine Randlinien, keine flachen Farbflächen).
    - Treffer (seit 28.11.): keine Trefferhöhen. Flächen am Boden prüfen die Füße, fliegende Geschosse den sichtbaren Körper; Schutz geben nur die Ausweichrolle und der Beginn eines Slides.
    - Wald (Prototyp „Dynamic World Progression“, `docs/Design/Kampf & Begegnungen.md` Abschnitt 10): Der Tempelhof steht ab Minute 5 (vier Tore, auf der Karte). Ab 25:00 schließt sich der Wald sofort wie eine Zone (seit 01.12. rückt der Nebel in 55 s Schicht für Schicht vom Rand zum Tempel, die Bäume schließen in 20 s, keine Dornen); der Miniboss der Minute 25 wartet im Tempelhof, der dritte Hauptboss erwacht dort ab Minute 30, danach endet das Level. Am Tempel kommen Gegner in begrenzten Wellen, der Weg zum Boss bleibt frei.
- **Tech-Stack:**
  - GameMaker 2024, Runtime 2024.14.4.268, Sprache GML.
  - Projektdatei `FirstGame.yyp`.
  - Werkzeuge in Python 3: Igor-Builds über das pipx-Paket `gms-mcp`; numpy/PIL für prozedurale Pixelgrafik.
  - Blender 5.3 (seit 05.12., `C:\Program Files\Blender Foundation\Blender 5.3lender.exe`, per Skript mit `-b -P`) für die 3D-Welt.
  - Kein npm- oder pip-Projekt im Repo.
- **Git:** Branch `entwicklung`, Remote `origin` (GitHub); Pushen von `entwicklung` erlaubt (seit 25.11.).

## Ordner
| Pfad | Inhalt |
|---|---|
| `FirstGame.yyp` | Ressourcenliste. Jede neue Ressource muss hier registriert sein. |
| `scripts/<name>/<name>.gml` | Spiellogik, je Skript eine `.gml` und eine `.yy` |
| `objects/<Objekt>/` | Events wie `Create_0`, `Step_0`, `Draw_0` (Welt), `Draw_64` (GUI), `Draw_73` (nach dem Licht) |
| `rooms/` | `RoomMenu` (Start), `Room1` (Wald), `RoomShrine` (Level 2, 3D-Welt) |
| `datafiles/` | Included Files. `datafiles/world3d/level2/`: Modelle (`.vbuf`) und Texturen der 3D-Welt, erzeugt mit `tests/tools/world3d/build_level2_kit.py` |
| `sprites/`, `sounds/`, `tilesets/`, `options/` | GameMaker-Assets. Nicht mehr gebrauchte Ressourcen dürfen entfernt werden, auch Originale und der Drache (seit 03.12., Regeln: „Löschen“). IDE-Ordnerbaum nach Kategorien (`tests/tools/assets/ide_folders.py`). |
| `FirstGame_ArtPack/`, `Audio/`, `Assets/` | Quell-, Referenz- und generierte Grafik bzw. Tonquellen. Einordnung je Unterordner und Zielstruktur: `docs/Design/Assets & Pipeline.md` |
| `tests/` | Test-Harnesses (`*_harness.gml`), Runner und Werkzeuge (`tests/tools/`, Levelgrafik in `tests/tools/levels/`, Figuren in `tests/tools/characters/`, Asset-Ordnung in `tests/tools/assets/`) |
| `QA/` | Bot-Simulationen, Daten (`QA/data/`), Berichte (`QA/*.md`), Werkzeuge (`QA/tools/`) |
| `docs/Design/` | **Design-Kanon (verbindlich):** Leitbild, Kampf, Boss-Design, Klassen, Progression, Visuelles Leitbild, Fähigkeiten/VFX/Audio, Techniken & Farben (Technikbuch: Grundtechniken, Bausteine, Farben, Attacke → Techniken), Technische Architektur, Assets, Qualitätsstandard, Roadmap |
| `docs/` | Obsidian-Vault mit Übergabe (`HANDOFF.md`, `LOG.md`, `DECISIONS.md`), Systemnotizen (`docs/Systeme/`), Archiv, Export (`docs/_export/`, nur Momentaufnahme) |
| `output/` | Alte Codex-Builds (ca. 820 MB), gitignored. Keine neuen Builds hier ablegen; kann vom Nutzer gelöscht werden. |
| `docs/_archive/berichte/` | Alle Berichte aus der Codex-Zeit (bis 30.11. im Projektordner und in `QA/`: `*_REPORT.md`, `DEVELOPMENT_PROGRESS.md`, `TODO.md`, `BOSS_CATALOG.md`, `SPELL_CATALOG.md`, `QA_*.md`). Alter Stand, nicht maßgeblich; Werte können veraltet sein, im Zweifel gilt der Code. Aktueller Stand: `docs/HANDOFF.md`. |

## Design-Kanon (verbindlich)
- **Ort:** `docs/Design/`. Einstieg ist `Leitbild.md`: Identität, Säulen, globale Grundsätze G1–G14 und die **Vorrangregeln**.
- **Vorrang bei Widersprüchen:**
  1. `Leitbild.md`
  2. übrige `docs/Design/*` im eigenen Fachgebiet
  3. `docs/DECISIONS.md` (neuere Entscheidung gilt sofort)
  4. `docs/Systeme/*` (nur Ist-Beschreibung)
  5. HANDOFF und LOG (Stand)
  6. `Bugs & Ideen` (unverbindlich)
  7. `docs/_archive/` (darin seit 30.11. alle alten Berichte: `berichte/`), `FirstGame_ArtPack/**/*.md`, `docs/_export/` (historisch, Momentaufnahme)
- **Geltungsbereich:**
  - **Global** gilt, was im Leitbild steht.
  - **Systemspezifisch** gelten Kampf, Boss-Design, Progression, Fähigkeiten/VFX/Audio, Technische Architektur und Assets.
  - **Klassenspezifisch** gilt nur Abschnitt 3 in `Klassen.md`.
  - Anforderungen, die für eine Klasse formuliert sind, aber alle betreffen, gehören ins Leitbild bzw. in `Klassen.md` Abschnitt 2.
- **Neue Designentscheidungen** aus Nutzeraufträgen werden im selben Auftrag mit Datum in das passende Designdokument übernommen, dazu eine Zeile in `DECISIONS.md`. Nichts Wesentliches bleibt nur im Chat.
- **Soll gegen Ist:** Designdokumente sind das Soll, der Code ist das Ist. Abweichungen kommen in die Roadmap oder in `Bugs & Ideen`, statt das Soll stillschweigend anzupassen.
- **Fertig** ist ein Inhalt erst nach `docs/Design/Qualitätsstandard.md` (Statusskala). „Künstlerisch abgenommen“ und „vollständig“ setzt nur der Nutzer.

## Architektur
- **Systemkarte:** `docs/00_Index.md`.
- **Je System eine Notiz** in `docs/Systeme/` (Zweck, Dateien, Funktionen, Abhängigkeiten, Probleme). **Dort zuerst nachsehen, statt den Code zu durchsuchen.**
- **Kern-Ablauf:**
  - `ObjectController` Step ruft `boss_world_step`, die Zauber und `apply_passives` auf.
  - `apply_passives` ruft am Ende `talent_equipment_apply` auf (Talente und Ausrüstung).
  - Bossgefahren laufen über `bv2_*`, eine Uhr je Boss.

## Bauen, Starten, Testen

Abgelesen aus den Skripten. Alle Builds sind isolierte Kopien unter `%LOCALAPPDATA%\FirstGame-Tests\`.

- **Starten (Nutzer):** `FirstGame.yyp` in GameMaker öffnen und F5 drücken. Keine EXE oder ZIP als Lieferung.
- **Kompilieren:** `python tests/tools/levels/compile_check.py` (Igor, Windows VM). Ein erfolgreicher Build ist kein Gameplay-Nachweis.
- **Native Tests:** Jede Suite baut eine eigene Kopie mit injiziertem Test-GML. Normalerweise über `tests/tools/qa.py` starten, siehe unten.
  - `python QA/tools/run_qa_regression.py`: Kernprüfungen aus der Codex-Zeit, seit 05.12. auf das heutige Spiel umgestellt (drei + drei Plätze), 627 Prüfungen
  - `python tests/tools/run_level_smoke.py`: Level Wald, 48 Prüfungen
  - `python tests/tools/run_native_harness.py feature`: Talente, Auto-Hits, Ausrüstung, Menü, Weltkarte, Testhilfen, Effekte, drei Leben, Horde, Fundstücke, Talentbaum-Editor, Zoom und Controller im Talentbaum, Testraum, Hit-Posen, Effekt-Bögen und Fuchs, mit vier Klassen, 1171 Prüfungen
  - `python tests/tools/run_native_harness.py boss`: Bossmuster, Ausweich-Orakel, Kiting und Aufholattacken, dazu Warnflächen-Geometrie (`bh_unit_checks`), 235 Prüfungen
  - `python tests/tools/run_native_harness.py world`: Weltverlauf des Walds (offene Phase, Zone ab Minute 25, Nebel, Tempelhof mit Miniboss, Endboss, Level-Ende) und von Level 2 in 3D (Bausatz, Lichter, Pixeleffekte, Fundorte, Nebel, Saal, Bosse, Weg der Horde durch das Tor), 142 Prüfungen
  - `python QA/tools/validate_project.py`: statische Ressourcenprüfung, 1–3 min
  - `python QA/tools/audit_visual_preservation.py`: meldet PNGs, die von der QA-Baseline abweichen (seit 03.12. kein Verbot mehr, nur Übersicht)
- **Simulationen:**
  - Vollständige Runs: `QA/tools/run_cohort.py --reuse <Artefakt> …`
  - Isolierte Bosskämpfe: `QA/tools/run_boss_mc.py`
  - Auswertung: `QA/tools/analyze_v3.py`
  - Artefakte liegen unter `%LOCALAPPDATA%\FirstGame-Tests\native-mc-*`.
  - Lange Läufe als eigenständigen Prozess starten (PowerShell `Start-Process`).
- **Aufräumen (seit 28.11.):** `python tests/tools/assets/usage_audit.py` listet Ressourcen und Funktionen, auf die nichts mehr verweist; `python tests/tools/assets/resources.py remove|rename …` entfernt oder benennt Ressourcen samt Projektdatei um (GameMaker dabei geschlossen). Die archivierten Harnesses in `tests/_legacy/` sind seit 28.11. gelöscht (Git-Historie).
- **Weitere Werkzeuge:**
  - Szenen-Aufnahme: `python tests/tools/record_scene.py walk|combat|spell|boss|horde|world` (feste 60-Hz-Bildzeit, WebP und Übersichtsbild unter `%LOCALAPPDATA%\FirstGame-Tests\scene\`). Für Bewegung, Timing und Effekte statt Einzelbildern. `record_scene.py dragonsheet`: jede Drachenattacke in vier Momenten (beschriftete Bilder) und vier Kampfmessungen von 60 s (Schaden je Sekunde, Kampfdauer); `dragonfilm`: Filme der Drachenattacken mit Tiefeneffekten; `dragonult`: der Ultimate-Kampf des Drachen im Zeitraffer. Technikbuch (K46): `techbook [--passives N]` (eigene Techniken), `techrx` (die Reaktionen über ihren echten Auslöser, seit 05.12.), `techboss` (Drache), `techfoe --boss behemoth|twins --minute N`, `techmini` (Minibosse); Zustand je Bild in `dragon/shots.json`. 3D-Level 2: `--level 1` bei `walk|combat|spell|horde|world|techrx`, `--at X,Y` (Ort im Level), `--full` (Bilder in voller Ausgabeauflösung, langsam), `w3tour [--minute N]` (acht Orte mit Kampf, der Held hinter einer hohen Wand und die Fundorte, beschriftete Bilder).
  - Produktions-ZIP nur auf ausdrücklichen Wunsch: `python tests/tools/build_production.py`.
  - 3D-Welt Level 2: `tests/tools/world3d/` (alle mit `--check`): `build_grundriss_level2.py` (Grundriss), `write_level2_data.py` (Spieldaten `scripts/w3_level2` aus dem Grundriss), `build_level2_kit.py` (Codex' Bausatzteile nach `datafiles/world3d/level2/`), `setup_level2_resources.py` (Skripte, Shader, Raum registrieren), `convert_obj.py`, `preview_camera.py` (Blender).
  - Levelwerkzeuge: `tests/tools/levels/` (Kompilieren, Projektdatei, Waldruinen, Ausrüstungsicons, Levelvorschau). Die Generatoren von Sumpf und Aschenfrost sind seit 02.12. entfernt (Git-Historie).
  - Spielerfiguren: `python tests/tools/characters/import_character_models.py [--check|--report|--sheet PNG]` importiert die Streifen aus `FirstGame_ArtPack/characters/entwuerfe_2026-11/` und gleicht dabei Maßstab, Farben und Seitenlage aus. Samurai: `python tests/tools/characters/import_samurai.py [--check|--sheet PNG]`. Held, Arkanistin, Fuchs und Hit-Posen (Codex 03.12.): `python tests/tools/characters/import_codex_figures.py [--check|--report|--sheet PNG]`; Effekte der Attacken: `python tests/tools/vfx/import_attack_fx.py [--check|--sheet DIR]`. Technikbögen und Figuren des Technikbuchs (K46): `python tests/tools/vfx/import_techniques.py [--check|--report]`.
  - Boss-Figuren: `python tests/tools/bosses/import_boss_models.py [--check|--report|--only FIGUR]` (Figuren `astralfire`, `astralice`, `mireheart`); Drache grün: `python tests/tools/bosses/recolor_dragon.py [--check]`; Drachenteile: `python tests/tools/bosses/build_dragon_parts.py [--preview]`.
  - Waldgegner: `python tests/tools/enemies/import_forest_enemies.py [--check|--report|--sheet PNG]`. Icons für Fähigkeiten, Talente und Ausrüstung: `python tests/tools/ui/import_icons.py [--check|--sheet PNG]`.
  - Musik: `python Audio/Sources/build_level1_music.py [--check]` (Prototypen von Codex als Schleifen, Ogg). Sie ist die einzige Musik im Spiel und läuft im Level durchgehend, auch im Bosskampf.
  - Pfade zu Quellgrafik unter `FirstGame_ArtPack/` liest jedes Werkzeug nur aus `tests/tools/assets/art_paths.py`. Prüfung: `python tests/tools/assets/art_paths.py --check` (0 Verweise außerhalb der Tabelle).

## Regeln
- **Löschen (seit 03.12., Nutzer K46; ersetzt „Keine Originalassets löschen“):** Assets, die nicht mehr gebraucht werden, dürfen gelöscht werden, auch Originale, wenn es Speicher spart oder aufräumt.
  - Nur Dateien, die in Git versioniert sind (sie bleiben in der Historie). Unversionierte Lieferungen von Codex nur nach Rückfrage.
  - Vorher kurz auflisten, was weg ist; Ressourcen sauber entfernen (`resources.py remove`, Projektdatei, `usage_audit.py`).
- **Keine Zahlenänderungen am Balancing** (HP, Schaden, XP, Klassenwerte, Skalierung) ohne ausdrücklichen Auftrag. Empfehlungen nur dokumentieren.
- **Testergebnisse** immer als PASS / FAIL / BLOCKED / NOT RUN angeben. Nichts erfinden.
- **Git** auf `entwicklung`: am Ende jeder abgeschlossenen Aufgabe committen (siehe unten), sofern die Aufgabe nichts anderes sagt; vor größeren Änderungen committen statt ein ZIP anzulegen.
  - Pushen von `entwicklung` nach `origin` ist erlaubt (Nutzerfreigabe 25.11.). Kein Force-Push, `main` nicht verändern.
- **Qualitätsanspruch des Nutzers (25.11.):** Alles auf den höchsten fachlichen Standard bringen, auch frühe Festlegungen aus der Zeit vor der KI-Nutzung (z. B. Pixelgrößen). Wo ein Nutzervorschlag erkennbar ohne Fachwissen entstanden ist, kurz sagen, wie es besser ginge.
  - Der Nutzer hat für Umsetzungsentscheidungen generell zugestimmt. Weiterhin vorher fragen: kostenpflichtige Dienste, Balancing-Zahlen, künstlerische Abnahme.
  - Spiel starten, Testläufe und Simulationen sind ohne Rückfrage erlaubt.
- **Speicherplatz:** Testartefakte nicht anhäufen. `tests/tools/clean_test_artifacts.py` läuft nach `qa.py` und `record_scene.py` automatisch; Aufnahmen, die nicht mehr gebraucht werden, löschen.
- **Arbeitsweise des Nutzers:** Änderungen direkt im Projekt. Test-Builds nie im Projektordner ablegen und danach löschen.
- **Offenes melden statt abarbeiten (seit 27.11.):**
  - Am Ende jedes Auftrags im Bericht kurz auflisten, was offen geblieben ist, und es in die Roadmap (`docs/Design/Roadmap & Vertical Slice.md`) bzw. `docs/Bugs & Ideen.md` eintragen.
  - Offenes nicht ungefragt abarbeiten, auch nicht in späteren Sitzungen und auch nicht, wenn HANDOFF, Roadmap oder `Bugs & Ideen` es nennen. Was als Nächstes kommt, entscheidet der Nutzer.
  - Zum laufenden Auftrag gehört, was er ausdrücklich verlangt, und die Behebung von Fehlern, die er selbst verursacht hat.
- **Bei Widersprüchen und Strukturproblemen erst fragen (seit 27.11.):**
  - Vor großem Aufwand (vor allem vor Arbeiten von mehreren Stunden) kurz anhalten, wenn eine Vorgabe des Nutzers unlogisch ist oder er sich widerspricht, wenn eine absolute Bedingung (Reviews, Freigaben, Verbote, Prüfpflichten) das Ziel unnötig bremst oder wenn der Code die Arbeit unnötig vervielfacht (Beispiel: drei Boss-Codepfade).
  - Dann in wenigen Sätzen: Was ist das Problem, was kostet es, was schlägst du vor (mit Empfehlung)? Auf die Antwort warten, dann übernehmen.
  - Kleine Unklarheiten entscheidet der Agent weiter selbst nach bestem Standard (Generalfreigabe 25.11.).
- **Bossarbeit** folgt `docs/Design/Boss-Design.md` und `docs/Design/Kampf & Begegnungen.md`. Gefahren laufen über eine Uhr je Boss (`v2_clock`), sodass Warnung und Treffer synchron bleiben.
- **Arbeitsteilung mit Codex (seit 03.12., Nutzer K46; präzisiert „Entwurf zuerst mit Codex“ vom 30.11.):**
  - Claude macht nie etwas, was Codex macht. Codex zeichnet alles Gestaltete: Formen von Effekten, Partikelbilder, Einschläge, Schlagbögen, Geschosse, Figuren und Posen, auf Wunsch ein neues Drachenmodell.
  - Claude macht nur, was Codex nicht liefert: Regelwerk, Licht (weich, Obergrenzen, kein Stapeln), zentrale Farben, Ebenen und Zeichenreihenfolge, Tiefe (Höhe, Schatten, Bogen und Fall), Zeitablauf (Treffer synchron mit Schaden und Ton), Rangmuster als Technik, Einbau der Codex-Bögen, Aufräumen, Tests.
  - Fehlt der Codex-Bogen für einen Eintrag, zeichnet Claude keine eigene Form, auch keine ausgearbeitete Zwischenfassung; die bisherige Darstellung bleibt. Der Eintrag kommt als „wartet auf Codex“ nach `docs/Bugs & Ideen.md`, dann weiter mit dem nächsten Eintrag oder Block. Ist gar nichts ohne Codex möglich: anhalten und melden, worauf gewartet wird. Nichts vorbauen, was später ersetzt wird.
- **Grafik-, Animations-, Effekt- und Tonarbeit** folgt `docs/Design/Visuelles Leitbild & Animation.md` und `Fähigkeiten, VFX & Audio.md`. Bewegungsreferenz Terranigma nur für Bewegungsqualität, nie Assets oder Stil kopieren.
- **Größere Umbauten** an Rendering, Animation oder Kampfsystem nur nach `docs/Design/Technische Architektur.md` und `Roadmap & Vertical Slice.md`. Mit „Offen“ markierte Entscheidungen trifft der Agent nach bestem Standard (Generalfreigabe 25.11.) und begründet sie in `docs/DECISIONS.md`.

## Review-Workflow (Development Review Center, verbindlich seit 26.11., neu gefasst 27.11.)
Details: `docs/Systeme/Review-Center.md`. Der Nutzer prüft Inhalte im Spiel (Hauptmenü → Review-Center) und urteilt im Escape-Menü mit **„Gut“** oder **„Nicht gut“**, jeweils mit Kommentar. Bei „Nicht gut“ wählt er „komplett weg“ oder „anders umsetzen“.
1. **Vor der Arbeit:** `python tests/tools/review/review.py sync`. Claude erledigt das per SessionStart-Hook, Codex führt den Befehl selbst aus.
   - Der Befehl überträgt neue Urteile aus `%LOCALAPPDATA%\FirstGame\` in `review/registry.json`: „Gut“ wird Status `processed`, „Nicht gut“ wird Status `rejected` (Feld `feedback`).
   - `status` zeigt Offenes und alle Kommentare: „NICHT GUT“ und „GUT MIT WUNSCH“.
   - **Kommentare sind Arbeitsaufträge des Nutzers:**
     - „Nicht gut, komplett weg“: den Inhalt entfernen oder abschalten.
     - „Nicht gut, anders umsetzen“: nach dem Kommentar überarbeiten, dann `bump`.
     - „Gut“ mit Wunsch (z. B. „genau so, nur schneller“): umsetzen, dann `bump`, weil sich ein freigegebener Inhalt sichtbar ändert.
     - Ist ein Kommentar unklar, beim Nutzer nachfragen, statt zu raten.
2. **Neue Einträge nur auf ausdrücklichen Wunsch des Nutzers (seit 27.11.).**
   - Sonst beurteilt und entscheidet der Agent Inhalte selbst nach dem Design-Kanon (`docs/Design/`, Statusskala in `Qualitätsstandard.md`). Technische QA und visual-qa laufen wie bisher.
   - Ein gewünschter Eintrag trägt das Feld `requested` (Datum und Wortlaut des Wunsches); `review.py check` lehnt neue Einträge ohne dieses Feld ab.
   - Das Szenario startet mit den echten Systemen, mit realistischer Ausrüstung, Level und Talenten (Konfiguration siehe Systemnotiz); danach `review.py build` und QA.
   - Keine Einträge für nicht Umgesetztes. Ein Eintrag für eine Einzelattacke gibt nicht den ganzen Boss frei.
3. **Freigegebene Inhalte sind die verbindliche Qualitätsreferenz.**
   - Ohne nachvollziehbaren Grund nicht wesentlich verändern.
   - Erlaubt: Fehlerkorrekturen, Performance, interne Refactorings ohne sichtbare Wirkung, ausdrücklich neue Anforderungen.
   - Ändert sich ein freigegebener oder bewerteter Inhalt sichtbar oder spielerisch wesentlich: `review.py bump ID --reason "…"`. Nie eine alte Freigabe übertragen.
     - Ohne `--request` bekommt die neue Revision den Status `withdrawn` (Agent entscheidet nach Kanon).
     - Mit `--request "Datum: Wortlaut"` ist sie wieder offen; nur wenn der Nutzer sie sehen will.
4. **Status `withdrawn`** bedeutet „zurückgezogen, vom Agenten nach Design-Kanon entschieden“.
   - Das ist keine Freigabe und wird nie als Urteil des Nutzers ausgegeben.
   - Das Szenario bleibt im Reiter „Archiv“ startbar; ein Urteil, das der Nutzer dort abgibt, überträgt `sync` wie jedes andere.
   - Am 27.11. wurden alle damals offenen 43 Einträge so zurückgezogen (Nutzerauftrag). Weitere offene Einträge zieht der Agent nur auf Auftrag zurück: `review.py withdraw ID|--all-open --reason "…"`.
5. **Persönliche Urteile („Gut“ und „Nicht gut“) setzt ausschließlich der Nutzer im Spiel.** Agenten schreiben nie in `review_approvals.*` und simulieren keine Freigabe.
   - Technische QA ist keine Freigabe.
   - Tests nutzen nur gekennzeichnete Testfreigaben in Testkopien (`review_e2e.py`). `--include-test` ist nur mit einer Registry-Kopie erlaubt.
6. **Entfernen aus der offenen Liste geschieht nur über den Status** (`processed`, `rejected`, `superseded`, `withdrawn`).
   - Die produktive Implementierung wird dabei nie gelöscht.
   - Verarbeitete und zurückgezogene Szenarien bleiben startbar (Reiter „Archiv“).

## Code-Konventionen (GML)
- **Stil:** dichtes GML, kurze Hilfsfunktionen.
- **Präfixe je System:** `talent_`, `equipment_`, `bc_` (Choreografie), `bv2_` (Bossgefahren), `dragon_`, `level_`, `spell_v2_`, `spell_vfx_`, `boss_test_`, `w3_` (3D-Welt).
- **Daten** als statische Struct-Arrays in Funktionen, z. B. `talent_definitions()` oder `level_definitions()`.
- **Kommentare** im Code auf Englisch, UI-Texte auf Deutsch ohne Umlaute (ae/oe/ue).
- **Asset-Namen sind globale Bezeichner.** Ein bloßes `if(master_skeleton)` liefert die Skript-Referenz, nicht die Instanzvariable. Deshalb `self.<name>` verwenden oder solche Namen meiden.
  - Auch jede Skriptfunktion ist eine globale Variable: `global.vfx_quality` ist die Funktion `vfx_quality`, und `variable_global_exists("vfx_quality")` ist immer wahr. Globale Werte nie wie eine Funktion benennen (z. B. `global.vfx_quality_level`).
- **Reservierte Namen** wie `other`, `speed`, `score`, `mean`, `all` (Schlüsselwort) und eingebaute Funktionsnamen wie `real` nicht als Variablen nutzen. Folgefehler zeigen sonst irreführende Zeilen („Unknown token eArrayRef“).
- **Neue Skripte, Sprites und Objekte** in `FirstGame.yyp` registrieren, z. B. mit `tests/tools/levels/gm_project.py`. Unbekannte Funktionen kompilieren sonst als Variablen und scheitern erst zur Laufzeit.
- **Die IDE-Diagnose** meldet bei einzeiligen `if(...)return` und Komma-`var`-Listen viele Fehlalarme („unreachable“, „argument-count“).
- **Telemetrie-Anker:** `QA/tools/telemetry_injections.py` braucht exakte Code-Anker. Nach Änderungen an `class_weapons`, `spell`, `boss_hazards_v2` usw. die Anker prüfen.
- **Shell:** Bash-Heredocs mit Python-Code, der `'''` enthält, brechen im Tool-Wrapper ab; solche Skripte als Datei schreiben. Der GMS-MCP-Server kann beim Start in einen Timeout laufen; die Python-Runner rufen Igor direkt auf.

## Synchron bleiben und Token sparen (gilt für Claude **und** Codex)

### Lesen: nur so viel wie nötig, in dieser Reihenfolge
1. **Start:**
   - `docs/HANDOFF.md` (Claude bekommt sie per Hook eingeblendet, Codex liest sie selbst)
   - Review-Freigaben: `python tests/tools/review/review.py sync` (Claude: per Hook; siehe „Review-Workflow“)
   - `git log --oneline -5` und `git status --short`
   - **Nicht** die ganze Doku.
2. **Bei Design-, Inhalts- oder Grafikaufgaben:** `docs/Design/Leitbild.md` (Abschnitte 4–5 genügen meist) plus das **eine** passende Designdokument und `Qualitätsstandard.md`. Nicht den ganzen Kanon lesen.
3. **Passende Systemnotiz:** die eine Notiz in `docs/Systeme/`, die zur Aufgabe gehört (Liste in `docs/00_Index.md`).
   - `[[Name]]` ist die Datei `docs/**/Name.md`.
   - Obsidian ist nur die Ansicht für den Nutzer. Agenten lesen die Notizen als normale Dateien.
4. **Erst dann Code, und gezielt:**
   - Nach Funktionsnamen aus der Notiz suchen (`rg -n` oder `grep -n`) und nur die betroffenen Zeilenbereiche lesen.
   - Nie ganze Skripte oder den ganzen Code „zur Orientierung“ durchgehen.
- **Nicht komplett lesen:**
  - `docs/LOG.md`: nur die obersten ~15 Zeilen
  - `docs/DECISIONS.md`: nur gezielt per Suche
  - `docs/ai-activity.log` (lokal, seit 26.11. nicht mehr versioniert), `docs/_archive/`, `docs/_export/`, `QA/data/`, `QA/logs/`
  - generierte Dateien (`level_layout_*`, `spell_v2_catalog`)
- **Ausgaben klein halten:**
  - Lange Ausgaben kürzen (`| tail -30`, `| head`).
  - Testläufe nur über die PASS/FAIL-Zahlen auswerten.
  - Gerade geschriebene Dateien nicht erneut lesen.

### Testen: nur passend zur Änderung, über den Stufen-Runner
- `python tests/tools/qa.py --plan` zeigt die Stufe und die passenden Suiten für den aktuellen Diff; `python tests/tools/qa.py` führt sie aus.
- **Stufen:**
  - 1: kleiner Fix, die eine passende Suite
  - 2: Systemänderung, die betroffenen Suiten
  - 3: Architektur, alle Suiten
  - 4: Simulationen, **nur auf Auftrag**
- **Cache:** Unveränderte Build-Eingaben nutzen das letzte PASS wieder.
- **Suiten:** `regression`, `feature`, `boss`, `level`, `visual`, `world` (die Suite `classes` und der Altmodus sind seit 05.12. gelöscht). Details in `docs/Systeme/Tests & QA.md`.
  - Testfenster laufen unsichtbar außerhalb des Bildschirms (seit 05.12.); `FG_TEST_SHOW=1` zeigt sie.
  - `docs` (Sekunden, ohne Build): Vault-Links, Frontmatter, Review-Registry, IDE-Ordner, Kunstpfade, Systemnotiz-Abdeckung. Läuft bei jeder relevanten Änderung automatisch mit, auch bei reinen Doku-Änderungen.
  - `review` (Review-Center Ende-zu-Ende): nur wenn Review-Code oder Review-/Pausenmenü-Zeilen geändert wurden.
  - `perf` (Lastmessung, `run_native_harness.py perf`): nur auf Anlass und ohne parallele Last.
- **Technische QA ist keine persönliche Freigabe.** Stufen: technisch funktionsfähig → zur Laufzeit überprüft → visuell technisch geprüft → spielerisch durch automatisierte Tests analysiert → persönlich vom Game Designer freigegeben (nur der Nutzer).
- **QA-Prüfer** (nur lesend): `.codex/agents/qa.toml` (Codex) und `.claude/agents/qa.md` (Claude), mit demselben Inhalt.

### Schreiben: am Ende jeder abgeschlossenen Aufgabe, nicht nach jeder Nachricht
`docs/` ist der Obsidian-Vault des Nutzers. Nach jeder abgeschlossenen Aufgabe kurz die betroffenen Systemnotizen, HANDOFF und LOG aktualisieren und neue Notizen im Index verlinken:
- a) `docs/HANDOFF.md` **überschreiben**, höchstens 40 Zeilen:
  - Stand, zuletzt gearbeitet an, halb fertig, Bugs, offene Punkte (nur zur Information; was als Nächstes kommt, entscheidet der Nutzer)
  - `Zuletzt dran: Claude/Codex, Datum`
- b) **Oben** in `docs/LOG.md` 2–5 Zeilen: `### Datum · Agent · Thema`, dazu die geänderten Dateien.
- c) Nur bei echten Entscheidungen eine Zeile in `docs/DECISIONS.md`.
- d) Eine Systemnotiz nur ändern, wenn sich Dateien, Funktionen, Abhängigkeiten oder bekannte Probleme des Systems geändert haben.
  - Nur die betroffenen Zeilen ändern und `updated:` anpassen.
  - Neues System: neue Notiz nach dem Muster der bestehenden und einen Link in `docs/00_Index.md`.
  - Betroffen ist jede Notiz, die eine geänderte Datei nennt: `grep -l <name> docs/Systeme/*.md`.
- e) Neue Bugs und Ideen als eine Zeile in `docs/Bugs & Ideen.md`. Erledigtes dort entfernen.
- f) Committen, die Nachricht beginnt mit `[Claude]` oder `[Codex]`; danach `entwicklung` pushen ist erlaubt.

### Grundsätze
- **Neue Anforderungen in das Bestehende einarbeiten (verbindlich seit 26.11.):**
  - Neue bestätigte Anforderungen gehören in das jeweils maßgebliche vorhandene Dokument (Boss → `Boss-Design.md`, Talente und Ausrüstung → `Progression & Builds.md`, Klassen → `Klassen.md` usw.), nicht in neue Dateien oder zusätzliche Erinnerungen.
  - **Kollisionen melden (verbindlich seit 30.11.):** Widerspricht eine neue Vorgabe einer älteren Designfestlegung, Philosophie oder Fähigkeit, nennt der Agent die Kollision und lässt den Nutzer entscheiden; danach wird das Ersetzte entfernt bzw. als ersetzt markiert. Nie still nach der alten oder der neuen Fassung arbeiten.
  - **Projekt aufgeräumt halten (wichtig, Nutzer 30.11.):** Veraltete Berichte, Werkzeuge, Ressourcen und Regeln nicht stehen lassen; was ein Auftrag überholt, im selben Auftrag aufräumen oder als offen melden.
  - Vorher prüfen, ob sie bestehende Regeln **ergänzen, präzisieren oder ersetzen**. Widersprüchliche aktive Vorgaben entfernen; Ersetztes kurz in `DECISIONS.md` vermerken (Historie bleibt nachvollziehbar, wirkt aber nicht mehr als Anweisung). Nicht eindeutig Entschiedenes als „offen“ führen.
  - Keine Prioritätsinflation: Designphilosophie, konkrete Anforderung, technische Entscheidung, aktiver Auftrag, künftige Idee und offene Entscheidung unterscheiden. Die Roadmap ändert sich nur bei einer echten neuen Priorität.
  - Design (Soll), geplant, implementiert und getestet klar trennen; nichts Geplantes als fertig und keinen nicht gelaufenen Test als bestanden ausgeben.
  - Nur betroffene Abschnitte lesen und ändern; keine Neugenerierung des Vaults, keine redundanten Zusammenfassungen.
- **Jede Information steht an genau einer Stelle:**
  - Arbeitsregeln: AGENTS.md
  - Designregeln (Soll): `docs/Design/`
  - Stand: HANDOFF
  - Verlauf: LOG und git
  - Begründungen: DECISIONS
  - Systemkarte: `docs/Systeme/`
  - Backlog: Bugs & Ideen
- Verlinken statt kopieren. Keine neuen Status- oder Berichtsdateien anlegen.
- **Nicht gegeneinander arbeiten:** Fremde, nicht committete Änderungen (`git status`) nicht überschreiben. Wer zuletzt dran war, steht in HANDOFF.
- **Pflege:**
  - Wächst `docs/LOG.md` über ~150 Zeilen, ältere Einträge nach `docs/_archive/LOG_<Jahr>.md` verschieben.
  - Jede Notiz unter `docs/` hat Frontmatter (`tags`, `updated`) und verlinkt mit `[[Notiz]]`. `docs/.obsidian/` nicht anfassen.
