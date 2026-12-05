---
tags: [system, qa]
updated: 2026-12-05
---
# Tests & QA

## Zweck
Native GameMaker-Tests in isolierten Kopien unter `%LOCALAPPDATA%\FirstGame-Tests\`, dazu Bot-Simulationen. Ergebnisse immer als PASS / FAIL / BLOCKED / NOT RUN.

## Einstieg: Stufen-Runner `tests/tools/qa.py`
- **Aufruf:** `--plan` zeigt Stufe und Suiten für den aktuellen Diff (`git diff HEAD` plus neue Dateien); ohne Option wird ausgeführt. Optionen: `--since <rev>`, `--tier N`, `--suites a,b`, `--force`.
- **Stufen:**

| Stufe | Auslöser | Was läuft |
|---|---|---|
| 0 | nur Doku | nichts |
| 1 | ≤40 GML-Zeilen, 1 System | eine Suite |
| 2 | Systemänderung | Suiten der Systeme |
| 3 | Kerndateien oder ≥3 Systeme | alle Suiten |
| 4 | Simulationen | nie automatisch; Befehle werden nur angezeigt |

- **`anchors`** (`QA/tools/check_telemetry_anchors.py`, Sekunden, ohne Build) läuft ab Stufe 1 immer: Alle Telemetrie-Anker der Simulationen müssen zum Code passen. Seit 25.11.
- **`static`** (`validate_project`, 1–3 min) läuft nur bei geänderten `.yy`/`.yyp` und in Stufe 3. Jede Suite baut das Projekt ohnehin selbst, das ist der Compile-Check.
- **Cache:** `%LOCALAPPDATA%\FirstGame-Tests\qa-cache.json`.
  - Schlüssel ist der SHA-256 aller Build-Eingaben plus Harness. Ein stat-Index hält den Hash bei etwa 1 s.
  - Bei unveränderten Eingaben wird das letzte PASS wiederverwendet.
- **Ausgabe:** eine Zeile pro Suite. Die Zusammenfassung steht in `tests/reports/qa-last.json`, das Log unter `%LOCALAPPDATA%\FirstGame-Tests\qa-<suite>.log`.

| Suite | Runner | Inhalt |
|---|---|---|
| `regression` | `QA/tools/run_qa_regression.py` | Kernprüfungen aus der Codex-Zeit (Bewegung, Kampf, Zauber, Elementarpartikel, Pause, Game Over, Bosse v2, Testmodus), inklusive `tests/boss_v2_harness.gml`; seit 05.12. ohne Altmodus |
| `feature` | `run_native_harness.py feature` | Talente, Auto-Hits aller vier Klassen, Ausrüstung, Zauber-VFX, Reaktionen, Gamepad, Testraum |
| `boss` | `run_native_harness.py boss` | Erster Lauf `units` (seit 05.12. aus `classes` übernommen): Warnflächen-Geometrie aller Formen (Countdown, Grenzen); danach Muster, Orakel, Kiting, Aufholattacken. Die Drachen-Prüfungen von `classes` liefen dort nur hinter einem Schalter (Weg vor Boss v2) und sind gelöscht; den Drachen prüfen `regression` (`bt_dragon_ultimate`) und die Muster der Boss-Suite |
| `level` | `tests/tools/run_level_smoke.py` | Level Wald: Menü, Welt, Gegner, Bosse, Neustart |
| `visual` | `run_native_harness.py visual` | Spielerfiguren (seit 29.11.): alle Zustände in acht Richtungen mit Ursprung 80/145, Standhöhe im Spiel gemessen (80 px, Füße auf der Linie), alle 88 Zellen des Kontaktbogens gefüllt, deterministisches Zeichnen, Trefferstopp; Kontaktbogen und Weltaufnahme je Klasse |

- **QA-Prüfer** (nur lesend, gleicher Inhalt): `.codex/agents/qa.toml` und `.claude/agents/qa.md`. Dazu `visual-qa` (`.claude/agents/visual-qa.md`, `.codex/agents/visual-qa.toml`). Der Copilot-Prüfer `.github/agents/qa.agent.md` ist seit 05.12. gelöscht.
- **Abnahme von Inhalten:** Statusskala und Kriterien Q1–Q11 in [[Qualitätsstandard]].
- **Simulationen** (Stufe 4): Spielstände mit `QA/tools/run_career.py` und `analyze_career.py` (seit 30.11., Abschnitt „Spielstand-Simulation“); isolierte Bosskämpfe mit `run_boss_mc.py` (seit 30.11. vier Klassen, alle sechs Bosse, Hauptbosse in Minute 10 / 20 / 30 mit Fähigkeiten 1–3 / 1–6 / 1–9, Minibosse in ihrer Minute; die Phase `baseline`, die den eingefrorenen Stand vom 24.11. aus `QA/baseline/project` baute, gibt es seit 30.11. nicht mehr, Standard ist `after` = aktueller Stand); ältere Werkzeuge `run_cohort.py`, `analyze_v3.py` (Codex-Zeit, kennen den heutigen Stand nicht).
- **Szenen-Aufnahme** (kein Test): `python tests/tools/record_scene.py walk|combat|spell|spellsheet|boss|horde` mit `--class`, `--level`, `--spell NAME --spell-level N`, `--boss`, `--minute`, `--hits 3|6|9`, `--element N` (erster großer Knoten) und `--element2 N` (Knoten Hit 4–6, seit 03.12.). Harness `tests/scene_harness.gml` (Präfix `sc`), `delta_time` fest auf 60 Hz, Ergebnis WebP plus Übersichtsbild unter `%LOCALAPPDATA%\FirstGame-Tests\scene\<Zeit>\`. **3D-Level (seit 05.12.):** `--level 1` filmt Level 2 (Bilder über `w3_capture`, weil die App-Surface dort nur die Pixelebene hält); `--at X,Y` setzt den Ort, `--full` speichert in voller Ausgabeauflösung (langsam). `record_scene.py w3tour [--minute N] [--hits N --learn NAME]`: acht Orte des Schreins in einem Build (Start, Südtor, Saal, Saal-Säule, Kolonnade, Bogen, Felsen, Nordtor), je ein Bild im Kampf und eines vom Ort, beschriftete Übersichten `dragon_sheet_*.png`; ab `--minute 1` mit Horde. Eine Aufnahme kostet auf diesem Rechner rund 10 Minuten (Kopie und Build 7), deshalb Prüfungen bündeln. Seit 25.11.
- **Aufräumen:** `tests/tools/clean_test_artifacts.py` (läuft nach `qa.py` und `record_scene.py`). Welche Testordner es gibt, steht seit 30.11. nur in `qa.py`: `SUITES[..]['dir']` (je Suite die 2 neuesten Läufe), `TOOL_DIRS` (Aufnahmen, Spielstand-Simulationen, Profiler, `native-mc-*` mit eigener Zahl) und `KEEP_DIRS` (nie angefasst: `charcache`, `overhaul`, `dragon-parts`, `reference`). Andere Ordner sind Probeordner und gehen nach 3 Tagen oder mit `--probes`; nichts, in das in den letzten 3 Stunden geschrieben wurde. Dazu Capture-PNGs in den Build-Speicherordnern, die älter als 3 Stunden sind (seit 02.12.; eine laufende Aufnahme behält ihre Bilder). `qa-cache.json` bleibt.
- **Included Files (seit 05.12.):** Jede Testkopie nimmt `datafiles/` mit (Modelle und Texturen der 3D-Welt); `qa.py` zählt den Ordner zu den Build-Eingaben (`BUILD_DIRS`).
- **Gemeinsame Teile der Runner (seit 30.11.):** `tests/tools/test_copy.py` – `CREATE_PREFIX` (Ton aus, echte Pads aus), `rewrite_inputs` (Tastatur und Maus der Testkopie durch die Eingabe des Harness ersetzen; Familien `gp`, `qr`, `qa`), `exception_handler`, `exit_verdict`. Alle Runner (`run_native_harness.py` und was darauf aufbaut, `run_level_smoke.py`, `QA/tools/run_qa_regression.py`, `QA/tools/run_native_mc.py`, `review_e2e.py`) nutzen es; eine neue Eingabefunktion oder Regel wird nur dort ergänzt.
- **Regression** baut seit 30.11. in `%LOCALAPPDATA%\FirstGame-Tests\regression\<Zeit>\` wie alle anderen Suiten, nicht mehr in `QA/logs/` im Projekt.
- `run_native_harness.py`: `EXTRA_REPLACEMENTS` für zusätzliche Code-Ersetzungen in der Testkopie; Captures werden verschoben statt kopiert.
- **Feste Bildzeit für `boss`** (`FIXED_DT_SUITES`, seit 25.11.): `delta_time` ist in der Testkopie 16667 µs. Grund: Der Orakel-Bot rechnet mit 1/60 s, die Bosse mit der echten Bildzeit; Bildraten-Schwankungen verschoben die Kennzahl „Muster erzwingen Umpositionierung“ (10/9/8 von 17).

## QA-Agent: Überprüfung 2026-11-24 (Claude)
**Vorher**
- `.codex/agents/qa.toml` war ein guter, nur lesender Codex-Prüfer mit sauberen Beweisregeln.
- Sein Fokus stammte aber aus der Zeit vor Talenten, Ausrüstung, Bossen v2 und Levels. Er kannte die vorhandenen Suiten nicht und hatte keine Stufen; jede Prüfung hätte die Testwege neu erarbeitet.
- Der Bericht hatte immer 5 Abschnitte. Ein Claude-Gegenstück fehlte.

**Ineffizient oder veraltet**
- 6 Runner (`run_atmosphere`/`dragon`/`gameplay`/`player`/`spell`/`survivor_smoke.py`) waren Aliase auf den abstürzenden `run_combat_smoke.py` und wurden entfernt.
- Alte Runner bauten in `output/` im Projekt. (Die damals reparierte Suite `classes` ist seit 05.12. gelöscht.)
- Der Warnflächen-Check prüft jetzt das aktuelle Design: sichtbar ab 0 %, Rand-Countdown wächst monoton.
- Jede Suite baute neu, auch bei unverändertem Code; jetzt greift der Cache.
- `static` lief 1–3 min als „Schnellcheck“; jetzt nur bei Ressourcenänderung.

**MCP**
- `gms-mcp` braucht 13–15 s bis zur ersten Antwort und reißt beim Sitzungsstart das 30-s-Limit von Claude.
- `.claude/settings.json` setzt `MCP_TIMEOUT=60000`. **Geprüft am 25.11.: wirkt nicht**; der Server brach nach dem Neustart wieder nach 30.000 ms ab. Vermutlich wird der Wert gelesen, bevor die Projekteinstellungen greifen. Abhilfe nur mit Zustimmung des Nutzers: Windows-Umgebungsvariable `setx MCP_TIMEOUT 60000`.
- Die Test-Runner brauchen das MCP nicht, sie rufen Igor direkt auf.

**Legacy:** `tests/_legacy/` (archivierte Harnesses und Runner) ist seit 28.11. gelöscht; die Dateien stehen in der Git-Historie.

- **Review-Center End-to-End** (seit 26.11.): `python tests/tools/review/review_e2e.py`. Zwei Builds und drei Starts mit Testurteilen: Dialog per Esc abbrechen, „Gut“ mit Kommentar (Umlaut) und „Nicht gut / komplett weg“ mit Kommentar per Klick und Enter, Persistenz nach Neustart, Sync genau einmal, Revision mit Prüfwunsch erneut offen, seit 27.11. auch Zurückziehen (`withdraw`), `bump` ohne Prüfwunsch (Status `withdrawn`), zurückgezogener Eintrag nur im Archiv und von dort startbar, `check` lehnt neue Einträge ohne `requested` ab; echter Speicherordner und Registry unverändert. Ergebnis in `tests/reports/review-e2e-result.json`, Nachweise unter `%LOCALAPPDATA%\FirstGame-Tests\review-e2e\`. Die Feature-Suite prüft seit 26.11. auch das Inventar (Ziehen, Tausch, ungültige Plätze, Abbruch, Rechtsklick, voller Rucksack, Vergleich).

- **Seit 26.11.:**
  - `record_scene.py --boss-hp` (Bossphase in Aufnahmen).
  - Die Klassen-Suite leert die Warteschlange (`telegraph_flush`) vor dem Pixeltest.
  - Die Boss-Suite zählt Feld-Gefahren (`field`) als Musterzellen.
  - `run_level_smoke.py` läuft mit fester Bildzeit (60 Hz), weil die Gegnerprüfungen zeitabhängig flackerten.
  - Seit 26.11. auch die Feature-Suite (`FIXED_DT_SUITES` in `run_native_harness.py`). Die Klassen-Suite hat mit `cd_sim_dt` schon eine simulierte Bildzeit.
  - Boss-Suite seit 26.11. mit dem Lauf `sequences` (Drache): Jede choreografierte Sequenz jeder Phase wird mit dem Orakel erzwungen. Geprüft wird: läuft vollständig und in Reihenfolge, jeder Schritt startet und erreicht die Aktivierung, sichere Position erreichbar. Danach ein natürlicher Lauf über 40 s: Sequenzen ergänzen, reguläre Angriffe bleiben.
  - Audit 26.11.:
    - Das Orakel der Boss-Suite sieht auch die geometrischen Altangriffe und die Projektile des Drachen (`legacy` in `bh_relevant`: Geometrie, Ring über `dragon_ring_geometry`, Flugbahn bis zum Horizont). Je Fall stehen `bullets` und `bullet_frames` im Bericht.
    - Die Perf-Suite hat das Szenario `horde_coins` (Horde plus 2.500 liegende Münzen, Kennzahl `active_coins`).
    - Die Level-Suite prüft das Schlafenlegen entfernter Elementarpartikel in allen drei Leveln (`lv_coin_cull_check`).
  - `record_scene.py spellsheet --spell-level N`: alle 18 aktiven Zauber in einem Build, je 3 Zeitpunkte, beschriftetes Raster `spellsheet.png`.
  - `record_scene.py dragonsheet` (seit 02.12.): alle Attacken des Drachen samt späterer Phasenformen (14), je Ankündigung, Beginn, Mitte und spät, als beschriftete Bilder in `<Lauf>/dragon` und Übersichten `dragon_sheet_*.png`; danach vier Kämpfe von 60 s (Aufnahme-Szene Minute 15, Minute 30 ohne Talente, mit 25 Talentpunkten, mit allen) mit Schaden je Sekunde, Anteil Auto-Hits / Zauber und daraus der Kampfdauer. Der Drache behält dabei sein Leben (hundertfach), die Figur ist unverwundbar.
  - `record_scene.py techplate` (seit 04.12., K46; ersetzt `styleplate` und `styleboss` nach der Wahl der Fassung B): Flug und Einschlag (Feuerball Rang 6), Kette (Kettenblitz Rang 1 und 6), Welle/Ring (Frostnova), Sog (Gravitationsbrunnen) und der Schlagbogen der Klasse (`--element 2 --element2 2 --hits 6`: beide Knoten Blitz) im Wald, feste Zeitpunkte nach dem Wirken (`sc_plate_list`, `sc_plate_spots`). Bilder in `<Lauf>/dragon` wie bei `dragonsheet`.
  - `record_scene.py techbook` und `techboss` (seit 04.12., K46 Technikbuch): je Technik ein Beispiel aus dem Spiel für [[Techniken & Farben]]. `techbook`: Feuerball 1/6/9, Kettenblitz 1/6, Frostnova, Sternenfall, Gravitationsbrunnen, Sonnenurteil zu fünf Zeitpunkten (0,1 bis 1,6 s, `sc_tech_list`, sieben Puppen `sc_tech_spots`), danach die ersten Auto-Hits, die Passiva am Helden (`--passives 6` zeigt Splitterschild, Hirschgeist und Lichtfee) und seit 04.12. die Begleiter der Entladungen mit dem Sturmtotem (Figuren von Codex, zwei Bilder); `techboss`: zehn Drachenattacken nach Technik benannt (Strahl, Fläche, Fall, Einschlag, Welle, Flug, Wirbel, Ring) in vier Momenten, ohne Kessel (`global.dult_off`). Die Technikbögen von Codex (`global.tech_fx`) setzt die Szene nur einmal zurück, nicht je Bild.
  - Seit 04.12. (K46 Rest): `techbook --passives 9` zeigt zusätzlich (bis 05.12. auch den Haki-Kranz auf Rang 9, seither entfernt) Frostlanze Rang 1/6 als Flug sowie Erscheinen und Vergehen der Begleiter, Seelenernte und Bebenschritt; `techfoe --boss behemoth|twins --minute N` nimmt einen Hauptboss mit seinen Fähigkeiten in vier Momenten auf (Plan aus `boss_v2_definition`); `techmini` die drei Minibosse je 720 Bilder (`sc_mini_tick`). Jede dieser Szenen schreibt `dragon/shots.json` mit dem Zustand je Bild (Zustand und Attacke des Bosses, Brennen/Schock/Verlangsamung, Zahl der Lichtblitze und -pulse, aktive Gefahren mit Art, Form, Alter, Warnzeit; `sc_hz_list`). Damit war der überstrahlte Drachenkopf als Zündblitz der Strahldurchgänge belegbar.
  - Seit 04.12. (K46 zweite Lieferung): `techbook` zusätzlich Frostnova 6/9, Riss von Bebenschritt, Gletscher, Erdung, Nova-Ring von Notwehr, Eisgeist (Seelenfrost), Skelette und Eliten mit Körperaura; `techfoe --boss behemoth` zusätzlich Sumpfbrut ab Phase 3 (Giftring).
  - Seit 05.12.: `record_scene.py techrx` löst jede Reaktion mit neuer Codex-Form über `rx_ignite` an einer Puppe aus (Paare so gewählt, dass alle sieben Zündzeilen einmal vorkommen; Richtspruch auf markierte Puppen; zuletzt stirbt die Puppe mit Seelenbrand, die Seelenflammen springen) und hält Zündbild, Kontakt, Schleife und Aus beschriftet fest. Die Feature-Suite prüft dazu die Reihenfolge Zündung → Form → Schaden, alle Bögen, die Felder mit Aufbau, Formen am Körper und die Heilfunken.
  - `python tests/tools/vfx/import_techniques.py --check` (seit 04.12., K46; ohne Build): Technikbögen und Figuren von Codex gegen ihre Quelle (2×2-Raster, Bildzahl, Ursprung) und Sprites `spr_tech_*`/`spr_form_*` ohne Eintrag in der Liste des Werkzeugs; `--report` zeigt Größe und Bildzahl.
  - Ultimate-Kampf in den Suiten (seit 02.12.): die Regression prüft Ablauf, Kessel, Kombination, Zwischenphase und Enrage (`bt_dragon_ultimate`); die Boss-Suite prüft die festen Sequenzen weiter mit `global.dult_off`.
  - `record_scene.py dragonult` (seit 02.12.): der Ultimate-Kampf des Drachen in fünf Minuten (Leben bei 70, 140, 230 s auf die nächste Phase, Enrage-Uhr vorgestellt), Zeitraffer `ultimate_zeitraffer.webp`, `ultimate_sheet.png`, Liste der Ansagen.
  - `record_scene.py dragonfilm` (seit 02.12.): Filme der überarbeiteten Drachenattacken (Magmaeruption, Bodeneinschlag, Feuerbogen, geteilter Atem, Feuertornados) von der Ankündigung bis zum Ende, je ein WebP mit 15 Bildern/s und `film_sheet.png`.
  - `tests/tools/characters/check_base_neutral.py`: technische Abnahme von Basisfigur-Atlanten (echte Zellgrenzen und Alpha-Schnitt des Importers, `--dir` für Entwürfe). Seit 26.11. abends ohne Auftrag, weil die Basemodels verworfen sind ([[DECISIONS]]).

- **QA-Runner seit 26.11.:** Suiten `docs` (immer, Sekunden, `tests/tools/vault_check.py`), `review` (nur bei Review-Änderungen, Regeln `REVIEW_RX`/`REVIEW_TOUCH` in `qa.py`) und `perf` (`run_native_harness.py perf`, Lastmessung ohne parallele Last; GameMaker liefert weder Draw Calls noch Prozessspeicher an GML, Ersatz: `fps_real`, Lichtpass-Zeit, Instanzzahl). Level-Auswertung der Bots: `QA/tools/analyze_levels.py`.
  - CPU-Profil ohne Projektänderung: `python tests/tools/profile_perf.py [--funcs a,b]` umhüllt in einer Testkopie jedes Step-/Draw-Ereignis und die genannten Funktionen mit `get_timer()` und meldet ms und Aufrufe je Bild und Szenario (`tests/reports/perf-profile.json`). Die Hüllen kosten etwa 1 µs je Aufruf; nur Läufe dieses Werkzeugs untereinander vergleichen. Veraltete Harnesses und Runner liegen in `tests/_legacy/`. Prüf-Agenten: `qa` und `visual-qa` (je Claude und Codex).
  - `perf` meldet seit 26.11. zusätzlich Ausreißer über 50 ms (`spikes_over_50ms`, Logzeile `PERF SPIKE` mit Bildnummer). Mit `texture_debug_messages` stehen Texturlade-Meldungen im Log; `PERF WINDOW <Szenario>` markiert den Beginn jedes Messfensters. Ladezeit des Vorladens beim Run-Start: Logzeile `TEXTURE_PREFETCH ms`.
- **Grafik-Overhaul (26.11. abends):**
  - Die Testkopien aller Runner übernehmen jetzt auch `shaders/` (`run_native_harness`, `run_level_smoke`, `run_qa_regression`, `run_native_mc`; Hash-Eingaben in `qa.py`). Ohne den Ordner scheitert jeder Build.
  - `qa.py` ordnet `render_fx`, `fx_particles`, `atmos_fx`, `fx_attacks`, `render_pipeline` und `shaders/` den Suiten feature, visual und regression zu.
  - Die Feature-Suite prüft:
    - Partikelpool und Rate je Effektqualität;
    - die Nachbearbeitung je Stufe;
    - Lichtblitze reduziert auf 35 %;
    - die Obergrenze für Druckwellen;
    - dass die neuen Effekte den Spiel-Zufallsgenerator nicht berühren;
    - die Bausteine eines Einschlags;
    - kompilierte und aktive Shader sowie die Atmosphäre.
  - `clean_test_artifacts.py` behält die Ordner aus `KEEP_DIRS` in `qa.py`.

- **Suite `world` (seit 27.11.):** `python tests/tools/run_native_harness.py world`, Harness `tests/world_harness.gml` (Präfix `wp`), feste Bildzeit, 74 Prüfungen in sieben Fällen (offen, vorwärts, zurück, Zickzack, stehen, Seed, Last). Wächter in jedem Bild: nichts entsteht im Bild, keine sichtbare Zelle wird blockiert, keine blockierte Randzelle ohne Dickicht, Tor erreichbar, jeder Treffer aus einem angekündigten Dornenausbruch. Der Übergang läuft im Zeitraffer (`global.dwp_time_scale`), Vorwarnzeiten und Spielertempo bleiben echt.
  - Aufnahme: `python tests/tools/record_scene.py world --minute 8` (Zeitfaktor; `--ability 1` verweilt, bis das Tal eng ist).
  - Die Level-Suite prüft den Zeitplan je Level (`boss_spawn_times`: Minibosse 5/15/25, Hauptbosse 10/20/30 mit 3/6/9 Fähigkeiten) und schaltet dafür den Weltverlauf ab (`global.dwp_disabled`).
- **Seit 29.11., fünfter Auftrag (Aufräumen, astrale Hexen, Drachen-Effekte, dunklere Welt):**
  - Level-Suite (39): die Prüfungen der erzeugten Level (Weltobjekt, Requisiten, Gegnerarten, Umweltgefahren) sind mit ihrem Code entfernt.
  - Feature-Suite: der Platzierungstest der Fundorte räumt Ruinen früherer Prüfungen vorher ab (`ft_clear_ruins`); ohne das verschob ein Rest gelegentlich die Platzierung.
  - Effekte, Figuren und Farbkorrektur wurden an Aufnahmen gesichtet (`record_scene.py boss --boss storm_warden --ability 1…9`, `--boss twins`, `--boss behemoth`); es gibt dafür keine automatische Bildprüfung.
- **Seit 29.11., vierter Auftrag (große Knoten, Zone, Samurai, Mireheart, ein Level):**
  - Feature-Suite (833 Prüfungen, vier Klassen): Folge der Auto-Hits ohne Knoten, mit Rang 1 und 2 des ersten und mit dem zweiten großen Knoten (1-6, dann 4-5-6), Abbruch durch Schaden über den echten Schadensweg, Ketten 1–3 und 4–6 von Schwert und Samurai, Hits 4–6 von Arkanistin und Waldläufer, Element je großem Knoten, Knoten ohne Rang wirkt nicht; zwei Knotengrößen im Talentfeld; HUD mit Passiven über Aktiven; Testhilfen (unverwundbar, jeder Treffer tötet, Punkte geben und zurücknehmen); Ruine aus dem Baukasten. Entfallen: die Prüfungen der entfernten Mechanik-Talente und der Zauber-Spezialisierung.
  - Welt-Suite (93): Zone ab 25:00 sofort, direkter Weg in Echtzeit ohne Schaden, Nebel-Ticks nach der Schonfrist, keine Gefahrenflächen mehr, Miniboss im Hof, Endboss wartet auf sein Ende.
  - Level-Suite (40): nur noch der Wald. Sichtprüfung (30): vier Klassen, Samurai mit 82–84 px Standhöhe.
  - **Klick-Test (kein fester Teil der Suiten):** ein Zusatz-Harness hat am 29.11. in sechs Runs (drei Klassen, normal und „Run ab Minute 24“) alle Reiter und die Weltkarte mit 35.598 Klicks, Zieh- und Rechtsklicks abgefahren. Er fand den Absturz des Reiters „Zauber“; nach der Korrektur lief er ohne Fehler. Das Harness lag nur im Arbeitsordner der Sitzung; als feste Suite ist es offen ([[Bugs & Ideen]]).
- **Seit 29.11. (Menü von Codex, Auto-Hit-Pfad, Fundorte):**
  - Feature-Suite (600 Prüfungen): Reiter Status, Ausrüstung, Zauber, Talente, Optionen per Klick und Pfeiltasten; alle Orbs innerhalb des Talentfelds; Ring am großen Knoten öffnet und schließt (Esc); Auto-Hit 1 frei, Glied 2–4 nur nacheinander und Elementarknoten erst nach Glied 4, Altmodus mit voller Folge, gesperrte Schritte des Waldläufers als einfacher Pfeil; Zauber-Spezialisierung (nur gelernte Zauber, nur gefundene Elemente, Kosten, Brennen beim Treffer, Abschalten); Laufstatistik trennt Auto- und Zauberschaden; Fundorte in Testkopien aus, sonst zwei Truhen, Ruine und Wächter mit Abstand, gleicher Startwert gibt gleiche Orte, zwei Ziele; Tab öffnet und schließt die Weltkarte und pausiert. **Nicht automatisch geprüft:** Entdecken der Orte im Lauf, Belohnung erfüllter Ziele, die Kette des Schwerts und die Kombo der Magierin mit weniger als vier Gliedern im echten Angriff. Bildschirmfotos aller Reiter und der Karte über `global.ft_shot`.
  - Die Telemetrie-Anker für `run_stats_cast` und `run_stats_heal` sind an die neuen Zeilen angepasst (`QA/tools/telemetry_injections.py`).
- **Seit 28.11., dritter Auftrag (Spielgefühl, Aufräumen, neue Charaktermodelle):**
  - Feature-Suite (543 Prüfungen): keine Waffenkarte in 40 Angeboten und ein nie leeres Angebot beim vollständigen Build; Lage der sechs HUD-Plätze und keine Überlappung mit Lebensanzeige, Talenthinweis und sieben Elementzählern; Obergrenze für Berührungsschaden (20 Gegner zugleich, Fenster, nächstes Fenster, Attacken ungedeckelt); Abklingzeit der Rolle, Landepause, Sturz bei 25 / 50 / 80 % des Sprungs und nicht bei 8 / 92 %, zu frühe Eingabe kostet nichts; Nachbilder der Rolle entstehen und verblassen; Charaktermodelle (Standard „Alt“, Vorschau mit fünf Sprites und drei gespiegelten Richtungen).
  - Level-Suite: Die Gegnermenge bei Minute 10 wird mit einer unverwundbaren Testfigur gemessen. Am 28.11. schlug die Prüfung einmal fehl (24 statt 80 Gegner), weil eine Attacke die stillstehende Figur tötete und das Spiel pausierte; die Bosse in Sumpf und Aschenfrost sind zufällig, der Lauf also nicht jedes Mal gleich.
  - Szene `walk` der Aufnahme enthält jetzt eine Ausweichrolle. (Die Option `--model` ist am 29.11. mit den alten Figuren entfallen.)
  - Ohne Build, für das Aufräumen: `python tests/tools/assets/usage_audit.py` (unbenutzte Ressourcen und Funktionen; Namen, die nur über zusammengesetzte Präfixe erreichbar sind, listet es je Präfix zur Prüfung von Hand) und `python tests/tools/characters/import_preview_models.py --check` (Drehbögen der neuen Figuren gegen die importierten Sprites).
- **Seit 28.11., zweiter Auftrag (nach dem ersten Spieltest):**
  - Feature-Suite (501 Prüfungen): Trefferregeln (Orb durch den Oberkörper trifft, daneben und über dem Kopf nicht; Springen weicht nichts aus; sicheres Schachbrettfeld bleibt sicher, obwohl der Kopf ins Nachbarfeld ragt; Schutz nur Rolle und Slide-Beginn, auch über die echte Bewegung gezählt), automatisches Wirken aller drei Plätze, Pausemenü mit Reitern (T öffnet den Talent-Reiter, schmale Aktionsspalte, Karte größer als der Reiter, Ziehen mit der Maus, Rand der Karte, Reiterwechsel). Bildschirmfotos `character-*`, `equipment-tab-*`, `pause-overview-*`.
  - Welt-Suite (89 Prüfungen): neuer Fall `run` für den Testmodus „Run ab Minute X“ (Start bei Minute 24, vier Begegnungen gelten als gewonnen, Stufe und Build der Minute, Talente verteilt, Ausrüstung, Gegnerstärke, Miniboss erscheint bei Minute 25, danach schließt sich der Wald, kein Zugriff auf den echten Spielstand); Endboss im Tempelhof ist der Drache.
  - Level-Suite (201 Prüfungen): feste Hauptbosse im Wald (Minute 10 Behemoth, 20 Hexen, 30 Drache). Die Gegnerprüfung (Stufe 4) schaltet seit 28.11. auch die Passiva ab: Schilde fingen sonst den geprüften Treffer ab, Frosthauch und Hirschgeist hielten den Gegner auf (je nach zufällig gelernter Passiva schlug die Prüfung fehl).
  - Boss-Suite (199 Prüfungen, unverändert in der Zahl): Ausweich-Orakel mit Meteor-Schachbrett, Durchflug der Hexen und der längeren Warnung des Feuerbogens.
  - Regression (820) und Klassen (151): Prüfungen zu Sprung und Slide umgestellt (Sprung schützt nicht mehr, Slide-Beginn und Rolle sind unverwundbar).
  - Perf-Suite seit 02.12.: `FG_PERF_HORDE="150,300,450"` misst nur das Horde-Szenario mit diesen Gegnerzahlen (Grenze der dichteren Horde).
  - Perf-Suite: zusätzliche Kennzahlen `frame_ms_std`, `frame_ms_p05/p50`, `frames_off_2ms`, `display_hz`. Mit `FG_PERF_PACING=1` misst sie statt der Lastszenarien die Bildtaktung in einer ruhigen Szene (Minute 1) mit und ohne VSync, mit `FG_PERF_PACING_X=<Desktop-x>` zusätzlich auf einem zweiten Bildschirm.
  - `python tests/tools/write_boss_catalog.py --check`: prüft, ob [[Bosskatalog]] zum Code passt.
- **Seit 28.11.:** Feature-Suite Stufe 12 (Elementarpartikel, große Knoten, Speichern, Glut/Frost/Sturm, Bewegungstalente; Stufe 10 seit Ü7; 459 Prüfungen gesamt); Boss-Suite mit Ankerprüfungen (Strahlursprung = Feuermaul in jedem Bild, folgt Körper und Kopf; 199 Prüfungen) und mit dem dritten Hauptboss (Minute 30) als Standardfall; Recorder-Option `--element 0|1|2` für den elementaren Waffenkern.
  - `qa.py` mit umgeleiteter Ausgabe: `PYTHONIOENCODING=utf-8` setzen.

- **Altmodus (28.11.–05.12.):** gelöscht (Nutzer 05.12.: „Altmodus komplett raus“). Mit ihm sind die früheren 18 + 18 Fähigkeiten, die Suite `classes` (`run_class_dragon_smoke.py`, `class_dragon_harness.gml`, das Fenster „Class Dragon Native Check“), ihre Berichte unter `tests/reports/class-dragon-*` und die Schadensmessung `QA/tools/ability_bench_harness.gml` weg. Noch gültige Prüfungen von `classes` laufen im ersten Lauf der Boss-Suite (`bh_unit_checks`); die Klassen und ihre Auto-Hits prüft die Feature-Suite. `regression` prüft seit 05.12. das heutige Spiel (drei + drei Plätze, nur Pool-Fähigkeiten im Angebot). Stand 05.12.: regression 627, feature 1159, boss 235, level 48, visual 30, world 100 Prüfungen, alle PASS.
- **Testfenster unsichtbar (seit 05.12.):** `test_copy.CREATE_PREFIX` setzt `global.test_window_hidden` und schiebt das Fenster nach dem Start aus dem Bild (`render_window_default` achtet darauf); das Spiel rendert weiter, Aufnahmen bleiben gültig. `FG_TEST_SHOW=1` zeigt die Fenster wieder.

## Gamepad (seit 30.11.)
- Alle Runner setzen in der Testkopie `global.pad_off=true` (`run_native_harness.py`, `run_level_smoke.py`, `QA/tools/run_qa_regression.py`, `QA/tools/run_native_mc.py`): Ein echtes Pad am Testrechner steuert keinen Test.
- Feature-Suite, Stufe 14 (nur die erste Klasse, die Eingabe ist für alle gleich): ein simuliertes Pad über `global.pad_fake` bewegt die Figur, springt, rollt, lernt und verlernt ein Talent, bewegt den Menüzeiger, wechselt Reiter, öffnet und schließt Pause und Weltkarte und wählt in der Level-up-Wahl erst nach der Sperre.

## Seit 29.11. (sechster Auftrag)
- Feature-Suite: großer Sprung der Zauber auf Rang 6 (seit 01.12.; Werte, späte Gruppe mit 50 Skeletten, Bossfaktor, durchdringender Feuerball), Talentklicks (links lernt, rechts verlernt, Ring erst bei vollen Rängen), Werte-Spalte und Baum teilen sich die Breite.
- Feature-Suite seit 01.12.: schneller Anfang (Kosten, Angebote), Horde (Fußvolk, Ring, Zustrom), Fundstücke, drei Leben, Talent-Voreinstellungen, Details, Rang 9 ohne Haki (seit 05.12.: gleicher Schaden wie Rang 8, keine Haki-Funktionen), HUD-Geometrie, Talentbaum-Editor (Vorlage, Verbindungen, Speichern, Übergabe, Talente unberührt) und Sternenkarte im Feld; Boss-Suite: Boss zuerst als Ziel, Neustart im Test.
- Welt-Suite: Fall `crowd` misst im selben Hof erst den alten Nachschub, dann die Wellenregel (Obergrenze, Abstand zur Linie zum Wächter).
- Prüfwerkzeuge: `import_forest_enemies.py --check`, `import_icons.py --check`.

## Spielstand-Simulation (seit 30.11.)
Zweck: Balancing über ganze Spielstände statt einzelne Runden (Vorgabe des Nutzers 30.11., [[Leitbild]] „Kampagne als Spielstand“).
- **Ablauf:** Ein Bot beginnt ein neues Spiel, spielt Level 1 bis zum Tod oder bis der Endboss fällt, behält Talente und Ausrüstung nach der gewählten Regel und versucht es erneut. Nach dem Endboss geht es ins nächste Level. Level 2 und höher sind bis zur Kampagne der Wald mit eigenen Faktoren für Leben und Schaden der Gegner und Bosse.
- **Werkzeuge:**
  - `python QA/tools/run_career.py --label NAME [--classes ...] [--personas average,experienced] [--keep all,meta,none] [--gear 1,0] [--careers N] [--levels N] [--hpmult 1,1.6,...] [--dmgmult 1,1.3,...] [--attempts N] [--workers N] [--reuse ARTEFAKT]` baut eine Testkopie (wie `run_native_mc.py`) und startet die Spielstände parallel. Ergebnis je Lauf eine Zeile in `%LOCALAPPDATA%\FirstGame-Tests\career\<label>-<zeit>\rows.jsonl`.
  - `python QA/tools/analyze_career.py <rows.jsonl | Laufordner> [...] [--md bericht.md]`: Versuche je Level, Verlauf der Versuche, Todeszeitpunkt und -ursache, erlittener Schaden nach Quelle, Bosskämpfe (Siege, Dauer, Bossleben beim Scheitern, tödliche Bossfähigkeit), Fähigkeiten (Anteil, Schaden, Kills und Heilung je Minute, Bossanteil, Paare), Tempo. Aus einem Laufordner liest es die Prozessprotokolle (sie enthalten jede Zeile).
  - Regeln: `keep=all` (alle verdienten Talentpunkte bleiben, Vorstellung des Nutzers), `meta` (nur Hauptboss-Punkte, Regel im Spiel heute), `none`; `gear=1` Ausrüstung bleibt.
  - Seit 01.12. (K4): `--xp N` startet jeden Spielstand mit dieser Kontoerfahrung (fortgeschrittener Spielstand, der Bot verteilt die Punkte); mit `--god` bricht ein langer Bosskampf den Lauf nicht mehr ab (nur 4 Minuten ohne Kill). Der Bot verteilt Talentpunkte nach den großen Knoten abwechselnd auf Klassen- und allgemeinen Baum (`talent_bot_invest(true)`; Testmodus und Review behalten den Klassenbaum zuerst). `analyze_career.py` hat den Abschnitt „Tempo eines Laufs je Klasse“ (Stufe bei Minute 10/20/30, Auto-Hit-Anteil bis Minute 30, Kills je Minute) zu den Zielen des Nutzers.
- **Bot (`QA/tools/native_mc_harness.gml`, Stand 30.11.):** vier Klassen; Zielbuild aus drei aktiven und drei passiven Fähigkeiten des Pools je Lauf (aus dem Zufall des Bots, damit Kombinationen gleichmäßig vorkommen); folgt ab Minute 25 dem Weg durch die Zone zum Tempeltor und bleibt im Hof; holt sichtbare Ausrüstung; springt über Schläge, die wirklich kommen (Berührung verfehlt eine Figur in der Luft), rollt gegen Geschosse und Bossflächen; prüft Geschosse gegen den Körper von den Füßen bis zum Kopf wie `player_body_hit`; sieht den Spuckangriff der Schlange am Aufbäumen. Läufe enden bei Tod, Level-Ende, 45 Minuten oder als „festgefahren“ (sieben Minuten Bosskampf oder vier Minuten ohne Kill).
- **Behoben am 30.11.:** Der Harness ließ sich seit 28.11. nicht übersetzen (schließende Klammer in einem Kommentar); die Szenerieliste wurde nach dem Bau des Tempelhofs nicht neu aufgebaut (Absturz „Unable to find instance“ in `scenery_point_blocked`, im Spiel baut sie `master_world_ground` im Zeichnen neu).
- **Tempo:** 3,5- bis 4-fache Echtzeit je Prozess bei wenigen Prozessen, unter voller Last (20 Prozesse, 20 logische Kerne) nur 1,1- bis 1,5-fach. Die späten Minuten mit vielen Gegnern kosten am meisten (Gegnerlogik); schnellerer Spielcode beschleunigt auch die Simulation.
- **Messung Level 1 (30.11.), seitdem pausiert:** Bot-Balancing erst nach dem Gesamtplan des Spiels ([[DECISIONS]], [[Roadmap & Vertical Slice]] K1–K6). Berichte und Befehle mit Seeds: `QA/data/career-2026-11-30/`. Befunde (Bots, nicht Spieler):
  - Nahkampf, alle Punkte bleiben (12 Spielstände, 114 Läufe, abgebrochen nach 9–12 Versuchen): Versuch 1 endet um Minute 10–11, ab Versuch 2 im Median um Minute 18–26. Baum (42 Punkte) und sieben Ausrüstungsplätze sind nach drei Versuchen voll, danach kein Fortschritt; kein Spielstand schafft Level 1. Zwillingshexen 24 Siege in 79 Kämpfen (tödlich vor allem Fähigkeit 1 Doppelsalve und 4 Verbindung), Drache 0 von 20 (Bot stirbt nach etwa einer Minute bei rund 70 % Drachenleben; Fähigkeit 7 Leere, 3 Brandfelder).
  - Fernkampf, alle Punkte bleiben (4 Spielstände, je 15 Versuche): Läufe enden meist in Minute 5–7, auch mit vollem Baum; Miniboss der Minute 5 6 Siege in 51 Kämpfen; Flächen von Fee und Irrwisch und die Schlangenspucke machen fast die Hälfte des erlittenen Schadens.
  - Regel im Spiel heute (nur Hauptboss-Punkte bleiben, 4 Spielstände, je 15 Versuche): Talente bleiben bei 0–2 Punkten, Läufe enden um Minute 10–12; der erste Miniboss dauert ohne Talente etwa fünf Minuten.
  - Punktetempo: etwa ein Talentpunkt je zwei Stufen, 4 Punkte bis Minute 10, 20 bis Minute 25, 27 in einem Lauf über Minute 30.
  - Fähigkeiten: Auto-Hits 57–61 % des Schadens (Nahkampf) bzw. 68–81 % (Fernkampf); vorn Gravitationsbrunnen, Feuerball, Sonnenurteil, dann Sternenfall, Kettenblitz, Frostnova; Hirschgeist etwa 1 %. Heilung je Minute: Erneuerung rund 108, Lichtfee 93, Renewal 33, Lebensschild 11, Vitality 2. Kein Paar aktiver Fähigkeiten schafft das Level, die Unterschiede sind klein.

## Balancing K4 (seit 01.12.)
- Runden 0–2 mit unverwundbaren Bots in Level 1, drei Kontostände: `QA/data/balance-2026-12-01/` (Befehle, Seeds, Ergebnisse, Lesart). Stufenziel erreicht, Auto-Hit-Anteil nicht (Kollision gemeldet), Klassen nur in der Richtung angeglichen.
- Spielstand-Simulation Akt 1 ohne Unverwundbarkeit (48 Läufe): kein Bot schafft Level 1 in 6 Versuchen; Nahkampf scheitert am Drachen, Fernkampf stirbt in Minute 3–6 an Waldfee-Flächen und Spucke und kommt nicht voran (Bericht `k4-act1.md` im selben Ordner).

## Seit 03.12.2026 (Einbau der Codex-Grafiken)
- Feature-Suite (1155 Prüfungen): Hit-Posen je Klasse (eigene Bögen, Trefferbild im Bogen, Zeitfenster der Kettenstufe), Effekt-Bögen (24 Bilder, Element-Zeile, Drehung in der Bodenebene, Entladungen), der Fuchs (Sprung in Hit 2, Schweifgeste in Hit 6). Die Figurenprüfungen von `feature`, `classes` und `visual` erlauben breitere Leinwände (Ursprung auf der Körperachse, 15 px über dem Rand) und kennen die Standhöhen Held 83–86, Arkanistin 86–93 px.
- Seit 03.12. abends: `python tests/tools/run_native_harness.py uishot` (`tests/ui_shot_harness.gml`, Aufnahmewerkzeug, kein Test, kein Bericht in `tests/reports/`) nimmt den Talent-Reiter aller vier Klassen in vier Zuständen auf (ohne Talente, Akt 1 mit Zeiger auf dem Waffenkern, Akt 3 mit Element, Akt 3 gezoomt), mit der ersten Klasse außerdem eine Fusion (Level-up mit gewählter Fusionskarte, Zauber-Reiter mit der Fusion gewählt und mit Tooltip; seit K45) und schreibt die Knotendaten als `UISHOT_NODES` ins Protokoll. Die Bilder bleiben im Arbeitsordner unter `%LOCALAPPDATA%\FirstGame-Tests\uishot\`.
- `record_scene.py combat --hits 3|6|9` filmt mit freigeschalteten Hits (auch `--class Samurai`). Zwei Aufnahmen derselben Szene nicht parallel starten (gemeinsame Szenendatei), und keine Aufnahme neben `qa.py` (das Aufräumen nach einer Suite löscht die Bilder der Aufnahme).

## Seit 03.12.2026 (Bot-Messung K33)
- Bot (`QA/tools/native_mc_harness.gml`): wählt Wahlränge (A/B), Fusion und Duo wie das Spiel; macht nach einem verlorenen Leben weiter (vorher fror der Lauf in der Pause ein und endete „festgefahren“); ein geschafftes Level heißt `level_complete` (vorher „death“, weil der Endbildschirm Game Over setzt); Herzschlag `QA_HB` alle 30 s Spielzeit; Export mit `variants`, `reactions`, `lives_lost`. Ausweichregel in `qa_bot_step`: Steht der Bot in einem sichtbaren runden Warnkreis (nach seiner Reaktionszeit), bekommt jede Richtung aus dem Kreis einen Bonus, Bleiben kostet, und die eingeschlagene Richtung bleibt bis draußen (vorher pendelte er zwischen Ziel und Gedränge im Kreis hin und her). Blitz des Waldwächters je Kampfminute 7,5 → 4,4, Fee −60 %, aber doppelt so viele Berührungen der Horde; Fernkämpfer sterben weiter um Minute 5 (Messgrenze, `QA/data/balance-2026-12-03/README.md`).
- `analyze_career.py`: Abschnitte 8–14 (Schaden nach Art, Heilung, Fähigkeiten im Build, Kombinationen, Wahlränge/Fusion/Duo, erster Sieg je Spielstand, Talente der besten Läufe); Namen aus dem Live-Katalog.
- Unter Volllast (mehr als etwa 12 Spielprozesse) überschreitet Igor die 240 s Bauzeit von `run_native_mc.build`; Messrunden nacheinander starten. Ein beendetes Hintergrundskript beendet seinen `run_career`-Kindprozess nicht mit: die Spielprozesse über ihren Pfad beenden.

## Abhängigkeiten
Alle Systeme, besonders [[Bosse]] · [[Talente]] · [[Ausrüstung]] · [[Level & Welten]] · [[Klassen & Startwaffen]]

## Bekannte Probleme
- **Absturzcode beim Beenden (seit 30.11. bekannt, älter):** Ein Testprogramm endet sporadisch mit 0xC0000005, nachdem alle Prüfungen bestanden sind. Seit 30.11. (Nutzer) werten die Runner das als PASS mit Hinweis, wenn das Ergebnis vollständig ist und keine Prüfung fehlschlägt (`exit_verdict` in `test_copy.py`, Feld `exit_note` im Bericht, `qa.py` zeigt den Hinweis in der Ergebniszeile). Jeder andere Ausgangscode, eine fehlende Ergebniszeile oder eine Ausnahme bleiben FAIL. Seit 03.12. eingegrenzt auf das Tonsystem (auch mitten im Lauf, Feature-Suite Stufe 16; Messung in [[Bugs & Ideen]]), Ursache selbst offen.
- **Telemetrie der Waldgegner (seit 30.11.):** `QA/tools/telemetry_injections.py` gibt Spucke, Blätter- und Irrwischfläche in der Testkopie eine eigene Quelle (`kind:"enemy_attack"`, `ability` `forest_snake` / `forest_fairy` / `forest_wisp`); vorher zählten sie als „ohne Quelle“ bzw. als Berührung des Spawners.
- Echtzeit-Harnesses nicht parallel unter Last laufen lassen (Level-Smoke 165/166 als Timing-Ausreißer).
- Die Telemetrie-Anker in `QA/tools/telemetry_injections.py` sind empfindlich. Die Suite `anchors` meldet Brüche jetzt sofort; am 25.11. waren zwei kaputt (Klassenprojektil nach den Waffen-Upgrades, Drachen-Nahangriff doppelter Anker) und sind repariert.
- `audit_visual_preservation.py` vergleicht mit der alten QA-Baseline. Absichtlich neu erzeugte Figuren-PNGs melden dort Abweichungen.
