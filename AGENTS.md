# FirstGame – Anleitung für KI-Agenten (Claude Code und Codex)

**Einzige Hauptquelle der Arbeitsregeln** für beide Agenten; `CLAUDE.md` importiert nur diese Datei. Projektsprache, Doku und Berichte sind **Deutsch**.
Hier stehen nur dauerhafte Regeln. Stand: `docs/HANDOFF.md`. Verlauf: `docs/LOG.md` und Git. Begründungen und Ersetztes: `docs/DECISIONS.md`. Was es im Spiel gibt: `docs/00_Index.md` und `docs/Systeme/`.

## Projekt
- **Spiel:** Action-RPG im Run-Format: Top-down, Runs von 30 Minuten, Horden, Builds, anspruchsvolle Bosskämpfe; mehrere Klassen, Kampagne aus Leveln. **Kein Pixel-Art-Spiel mehr (Nutzer 24.12.2026):** Die Welt eines Levels ist echtes 3D, Maßstab für jede Welt ist die goldene Stadt (Weltregel, `docs/Design/Visuelles Leitbild & Animation.md` 4.3a); alle Figuren (Heldin, alle Klassen samt Fuchs, alle Gegner, alle Bosse) sind gemalte 2D-Bilder in Bildschirmauflösung ohne grobe Pixel und bleiben für immer 2D, Maßstab ist die Standardtafel der lokalen Bild-KI (dort 4.7); Bossfähigkeiten sind 3D in der Welt (dort 4.6); Effekte sind weiche, leuchtende Partikel und Licht (K81, `docs/Design/Fähigkeiten, VFX & Audio.md` „Wucht ohne Fülle“); die Oberfläche hat kein Pixelraster (K75).
- **Hauptweg seit 20.12.2026: Godot 4.8** (nächster Punkt). Neue Arbeit entsteht dort; an GameMaker wird nur noch auf ausdrücklichen Auftrag gearbeitet.
- **Vorlage GameMaker:** GameMaker 2024 (Runtime 2024.14.4.268, GML), Projektdatei `FirstGame.yyp`; bleibt unverändert spielbar und ist die Vorlage für Regeln und Zahlen. Werkzeuge in Python 3 (Igor-Builds über das pipx-Paket `gms-mcp`, numpy/PIL). Blender 5.3 für die 3D-Welt (`C:\Program Files\Blender Foundation\Blender 5.3\blender.exe`, per Skript mit `-b -P`). Kein npm- oder pip-Projekt im Repo.
- **Godot-Fassung (K81, Nutzer 20.12.2026, Plan freigegeben):** Der Wechsel zu Godot ist entschieden; das ganze Spiel wird übertragen, mit den besprochenen Änderungen, in sieben Paketen (je Paket eine eigene Sitzung; Halte nach der Roadmap). Es entsteht im Ordner `godot/` in Godot 4.8 (GDScript), Stand und Bedienung: `docs/Systeme/Godot-Fassung.md`. Godot liegt unter `C:\Godot\` (`Godot_v4.8-stable_win64.exe` Editor und Spiel, `Godot_v4.8-stable_win64_console.exe` für Läufe ohne Fenster). Plan und Stand: `docs/Design/Roadmap & Vertical Slice.md` „K81 Alles nach Godot: Plan“, Technik: `docs/Design/Technische Architektur.md` 8. Zahlen und Regeln kommen unverändert aus GameMaker; die Regeln dieser Datei zu GameMaker (GML, Suiten, Ressourcen) gelten nur noch für Änderungen an der Vorlage.
- **Git:** Branch `main`, Remote `origin` (GitHub). Einen Entwicklungsbranch gibt es seit 24.12.2026 nicht mehr (Nutzer).

## Ordner
| Pfad | Inhalt |
|---|---|
| `FirstGame.yyp` | Ressourcenliste. Jede neue Ressource muss hier registriert sein. |
| `scripts/<name>/<name>.gml` | Spiellogik, je Skript eine `.gml` und eine `.yy` |
| `objects/<Objekt>/` | Events wie `Create_0`, `Step_0`, `Draw_0` (Welt), `Draw_64` (GUI), `Draw_73` (nach dem Licht) |
| `rooms/`, `sprites/`, `sounds/`, `shaders/`, `datafiles/` | GameMaker-Ressourcen; `datafiles/` sind Included Files (Modelle und Texturen der 3D-Welt) |
| `FirstGame_ArtPack/`, `Audio/`, `Assets/` | Quell-, Referenz- und generierte Grafik, Tonquellen, Lieferungen und Aufträge von Codex (`docs/Design/Assets & Pipeline.md`) |
| `godot/` | Godot-Fassung K81: `project.godot`, Szenen, GDScript, übernommene Grafik und Klänge (`godot/assets/`, erzeugt von `tests/tools/godot/`), Tests (`godot/tests/`) |
| `tests/` | Harnesses (`*_harness.gml`), Runner und Werkzeuge (`tests/tools/`) |
| `QA/` | Bot-Simulationen, Daten und Werkzeuge |
| `docs/Design/` | **Design-Kanon (verbindlich)** |
| `docs/` | Obsidian-Vault: `HANDOFF.md`, `LOG.md`, `DECISIONS.md`, `Bugs & Ideen.md`, Systemnotizen (`docs/Systeme/`), Archiv (`docs/_archive/`, alter Stand, nicht maßgeblich) |
| `output/` | Alte Builds, gitignored. Nichts Neues hier ablegen. |

## Design-Kanon (verbindlich)
- **Ort:** `docs/Design/`. Einstieg ist `Leitbild.md`: Identität, Säulen, globale Grundsätze und die Vorrangregeln.
- **Vorrang bei Widersprüchen:** (1) `Leitbild.md`, (2) übrige `docs/Design/*` im eigenen Fachgebiet, (3) `docs/DECISIONS.md` (die neuere Entscheidung gilt sofort), (4) `docs/Systeme/*` (nur Ist-Beschreibung), (5) HANDOFF und LOG, (6) `Bugs & Ideen` (unverbindlich), (7) `docs/_archive/`, `FirstGame_ArtPack/**/*.md`, `docs/_export/` (historisch).
- **Geltungsbereich:** Global gilt, was im Leitbild steht. Systemspezifisch gelten die Fachdokumente. Klassenspezifisch gilt nur Abschnitt 3 in `Klassen.md`; was alle Klassen betrifft, gehört ins Leitbild bzw. in `Klassen.md` Abschnitt 2.
- **Neue Designentscheidungen** aus Nutzeraufträgen kommen im selben Auftrag mit Datum in das passende Designdokument, dazu eine Zeile in `DECISIONS.md`. Nichts Wesentliches bleibt nur im Chat.
- **Soll gegen Ist:** Designdokumente sind das Soll, der Code ist das Ist. Abweichungen kommen in die Roadmap oder in `Bugs & Ideen`, statt das Soll still anzupassen.
- **Fertig** ist ein Inhalt erst nach `docs/Design/Qualitätsstandard.md` (Statusskala). „Künstlerisch abgenommen“ und „vollständig“ setzt nur der Nutzer.

## Architektur
- **Je System eine Notiz** in `docs/Systeme/` (Zweck, Dateien, Funktionen, Abhängigkeiten, Probleme). **Dort zuerst nachsehen, statt den Code zu durchsuchen.**
- **Kern-Ablauf:** `ObjectController` Step ruft `boss_world_step`, die Zauber und `apply_passives` auf; `apply_passives` ruft am Ende `talent_equipment_apply` auf. Bossgefahren laufen über `bv2_*`, eine Uhr je Boss (`v2_clock`), damit Warnung und Treffer synchron bleiben.
- **Größere Umbauten** an Rendering, Animation oder Kampfsystem nur nach `docs/Design/Technische Architektur.md` und der Roadmap.

## Arbeitsregeln
- **Ein Auftrag, ein Commit.** Jeder Auftrag endet mit einem Commit samt Doku (Abschnitt „Schreiben“); bei mehrteiligen Aufträgen je Teil einer. Ein neuer Auftrag gehört in eine neue Sitzung (der Nutzer startet sie). Kleine Nachträge zum selben Thema dürfen in der Sitzung bleiben und bekommen einen eigenen Commit. Ein Sicherungs-Commit vor großen Umbauten ist erlaubt.
- **Große Aufgaben: einmal einen Plan abnicken lassen, danach ohne Rückfragen arbeiten.** Groß heißt: voraussichtlich mehr als eine Stunde, mehrere Systeme oder eine sichtbare Richtungsentscheidung.
  - In den Plan gehören: Lesart des Auftrags (bei sichtbaren Änderungen: was der Spieler sehen wird), Vorgehen, alle Fragen, Kollisionen mit älteren Festlegungen und Strukturprobleme (unlogische Vorgaben, bremsende Bedingungen, Code, der die Arbeit vervielfacht), jeweils mit Empfehlung.
  - Taucht eine Kollision erst während der Arbeit auf, gilt der neuere Auftrag: in `DECISIONS.md` eintragen, Ersetztes entfernen oder als ersetzt markieren, am Ende melden. Nie still nach der alten Fassung arbeiten.
  - Kleine Aufgaben, kleine Unklarheiten und in den Designdokumenten als „offen“ markierte Entscheidungen entscheidet der Agent ohne Plan nach bestem fachlichen Standard; echte Entscheidungen begründet er in `DECISIONS.md`.
- **Wörter des Nutzers (Nutzer 24.12.2026):** Pläne, Fragen und Berichte benutzen die Wörter aus `docs/Begriffe.md`; Namen aus dem Code nur mit Erklärung. Dort bei Bedarf nachschlagen, nicht jedes Mal ganz lesen. Neue oder ersetzte Wörter kommen im selben Auftrag in die Liste; sie erklärt nur Wörter, Regeln bleiben in den Designdokumenten.
- **Immer vorher fragen:** kostenpflichtige Dienste, Balancing-Zahlen, Löschen unversionierter Dateien.
- **Keine Zahlenänderungen am Balancing** (HP, Schaden, XP, Klassenwerte, Skalierung) ohne ausdrücklichen Auftrag. Empfehlungen nur dokumentieren.
- **Qualitätsanspruch:** höchster fachlicher Standard, auch bei frühen Festlegungen. Ist ein Vorschlag des Nutzers erkennbar ohne Fachwissen entstanden, kurz sagen, wie es besser ginge.
- **Offenes melden statt abarbeiten:** Am Ende jedes Auftrags auflisten, was offen blieb, und es in die Roadmap (`docs/Design/Roadmap & Vertical Slice.md`) bzw. `docs/Bugs & Ideen.md` eintragen. Offenes nie ungefragt abarbeiten, auch nicht in späteren Sitzungen. Zum Auftrag gehört, was er ausdrücklich verlangt, und die Behebung von Fehlern, die er selbst verursacht hat. **Ausnahme eigene Ideen (Nutzer 24.12.2026):** Bei Welt- und Bossaufträgen baut Claude zwei bis drei eigene Einfälle mit ein, die nicht bestellt waren, zeigt sie im Film und nennt sie im Bericht; was dem Nutzer nicht gefällt, fliegt per Klick wieder raus.
- **Wer gestaltet (Nutzer 24.12.2026; ersetzt die Arbeitsteilung mit Codex vom 03.12.2026 samt ihren Ausnahmen):** Claude gestaltet und baut alles Sichtbare und Hörbare selbst: Welt, Licht, Effekte, Oberfläche, Symbole, Klänge und Musik; die Figuren malt die lokale Bild-KI. Codex zeichnet nichts mehr, auf eine Lieferung wird nie gewartet.
  - **Figuren (Nutzer 23.12.2026):** Über das Aussehen entscheidet der Nutzer. Zuerst Vorschläge als Bildtafel im Chat mit einer Frage zum Anklicken, dann wird gestaltet; jede neue Figur zuerst als ein Bild, erst danach alle Richtungen und Bewegungen.
  - **Alles andere (Welt, Bosse, Effekte, Oberfläche, Musik):** bauen, dann eine Aufnahme, einen Film oder das Stück aus Godot in den Chat schicken und zum Anklicken fragen, ob es passt; dafür wird nicht angehalten (Nutzer 21.12.2026).
  - **Fragen immer zum Anklicken (Nutzer 24.12.2026):** Jede Frage und jede Auswahl kommt als anklickbare Antwort, das Bild oder der Film direkt davor; kein Scrollen, kein Tippen. Was offen bleibt, steht in `docs/Bugs & Ideen.md` und in der HANDOFF.
- **Löschen:** Nicht mehr Gebrauchtes darf weg, auch Originale. Nur in Git versionierte Dateien; vorher kurz auflisten; Ressourcen sauber entfernen (`tests/tools/assets/resources.py remove`, `usage_audit.py`).
- **Git:** auf `main` committen (Nutzer 24.12.2026: kein Entwicklungsbranch mehr; `entwicklung` ist in `main` aufgegangen und entfernt, nicht neu anlegen), Nachricht beginnt mit `[Claude]` oder `[Codex]`. **Push (Nutzer 17.12.2026):** am Ende jedes Auftrags `main` nach `origin` pushen, wenn alle gelaufenen Tests bestanden sind (kein FAIL oder BLOCKED); sonst nicht pushen und melden. Nie Force-Push.
- **Nicht gegeneinander arbeiten:** Fremde, nicht committete Änderungen (`git status`) nicht überschreiben und nicht mitcommitten. Claude und Codex arbeiten nie gleichzeitig an denselben Dateien; wer fertig ist, committet, erst dann beginnt der andere. Wer zuletzt dran war, steht in HANDOFF.
- **Agenten und Tokens (Nutzer 17.12.2026):** Ein Auftrag je Sitzung. Außer den Prüfern (Abschnitt „Vor dem Commit“) startet ein Agent weitere Agenten nur, wenn der Nutzer es sagt. Lange Läufe laufen im Hintergrund, gelesen werden nur die PASS/FAIL-Zeilen. Berichte sind kurz: was gemacht wurde, Tests, Offenes. Dauerhafte Regeln (Memory, AGENTS, HANDOFF, Doku) legt ein Agent nur an, wenn der Nutzer sie gesagt oder auf Nachfrage bestätigt hat.
- **Lieferung:** Änderungen direkt im Projekt; der Nutzer startet die Godot-Fassung mit `godot/Spiel starten.cmd` (oder F5 im Godot-Editor), die Vorlage mit F5 in GameMaker. Keine EXE oder ZIP (Produktions-ZIP nur auf ausdrücklichen Wunsch: `tests/tools/build_production.py`). Test-Builds nie im Projektordner; Testartefakte und Aufnahmen nicht anhäufen.
- **Grafik, Animation, Effekte, Ton** folgen `docs/Design/Visuelles Leitbild & Animation.md`, `Fähigkeiten, VFX & Audio.md` und `Techniken & Farben.md`; Bossarbeit folgt `Boss-Design.md` und `Kampf & Begegnungen.md`. Referenzen anderer Spiele gelten nur für Bewegung und Technik, nie Assets oder Stil kopieren.

## Bauen, Starten, Testen
- **Kompilieren:** `python tests/tools/levels/compile_check.py`. Ein erfolgreicher Build ist kein Gameplay-Nachweis.
- **Tests immer über den Stufen-Runner:** `python tests/tools/qa.py --plan` zeigt Stufe und Suiten für den aktuellen Diff, `python tests/tools/qa.py` führt sie aus. Unveränderte Build-Eingaben nutzen das letzte PASS wieder.
  - **Je Auftrag (Nutzer 17.12.2026):** Bei Codeänderungen nur Kompilieren, die schnellen Prüfungen ohne Build (`docs`, `anchors`, `static`, `effects`) und die betroffenen Suiten (die des geänderten Systems; bei Kerndateien oder mehreren Systemen jede betroffene), danach committen und pushen. Der Gesamtlauf aller Suiten (Stufe 3, etwa 40 min) höchstens einmal am Tag, nicht am Ende jedes Auftrags, nie je Teil und nie nach reinen Doku- oder Aufräumänderungen. Simulationen und Messungen (Stufe 4) **nur auf Auftrag**. Die Stufe aus `qa.py --plan` ist ein Hinweis, keine Pflicht.
  - Was nicht gelaufen ist, steht im Bericht als NOT RUN.
  - Suiten: `regression`, `feature`, `boss`, `level`, `visual`, `world`, dazu ohne Build `docs`, `anchors`, `static`, `effects` (Effektregeln mit Ausnahmeliste). `review` und `perf` nur auf Anlass.
- **Godot (K81, Hauptweg):** `python tests/tools/godot/run.py import` nach neuen Dateien unter `godot/assets/`, `python tests/tools/godot/run.py test` für die Spiellogik ohne Fenster (PASS/FAIL je Prüfung), Bilder und Filme mit `shot`, `record`, `frames` (Ablage `%LOCALAPPDATA%\FirstGame-Tests\godot`). Bei Änderungen nur unter `godot/` laufen diese statt der GameMaker-Suiten.
- **Ergebnisse** immer als PASS / FAIL / BLOCKED / NOT RUN. Nichts erfinden.
- **Technische QA ist keine persönliche Freigabe.** Stufen: technisch funktionsfähig → zur Laufzeit überprüft → visuell technisch geprüft → spielerisch durch automatisierte Tests analysiert → persönlich vom Game Designer freigegeben (nur der Nutzer).
- Alle Builds sind isolierte Kopien unter `%LOCALAPPDATA%\FirstGame-Tests\`. Lange Läufe als eigenständigen Prozess starten. Spiel starten und Testläufe sind ohne Rückfrage erlaubt.
- Einzelne Runner, Aufnahmen (`tests/tools/record_scene.py`), Simulationen, Import- und Aufräumwerkzeuge: `docs/Systeme/Tests & QA.md` und die Notiz des jeweiligen Systems.

## Vor dem Commit
- **Selbst prüfen (immer):** Passt der Diff zum Auftrag? Sind Balancing-Zahlen unberührt? Ist die Doku nachgezogen? Sind die passenden Tests gelaufen?
- **Prüfer `qa` (nur bei größeren GML-Änderungen):** ab etwa 150 geänderten GML-Zeilen oder bei Kerndateien (`gameplay`, `spell`, `class_weapons`, `boss_hazards_v2`, `world3d`) einmal je Auftrag (bei mehrteiligen Aufträgen vor dem letzten Commit). Er beantwortet dieselben vier Fragen unabhängig und sieht den Code auf niedriger Stufe durch (nur belegbare Fehler). Kein eigener Code-Review daneben; höhere Stufen nur auf Wunsch des Nutzers. Nie bei Doku, Werkzeugen oder Assets.
- **`visual-qa`:** nur wenn sich Sichtbares geändert hat, einmal je Auftrag mit einer Aufnahme.
- **Modell (Nutzer 14.12.2026):** Prüfer laufen nie auf einem teuren Modell. Bei Claude steht das günstigere Modell fest in `.claude/agents/*.md` (`model: sonnet`); Codex startet seine Prüfer ebenfalls mit einem günstigen Modell.
- Dateien: `.claude/agents/qa.md`, `.claude/agents/visual-qa.md` und mit gleichem Inhalt `.codex/agents/*.toml`. Wer eine ändert, zieht das Gegenstück nach.

## Review-Center
Der Nutzer prüft Inhalte im Spiel und urteilt mit „Gut“ oder „Nicht gut“, jeweils mit Kommentar. Details: `docs/Systeme/Review-Center.md`.
1. **Vor der Arbeit:** `python tests/tools/review/review.py sync` (Claude: per Hook; Codex: selbst). Neue Urteile und Kommentare sind Arbeitsaufträge: „komplett weg“ heißt entfernen oder abschalten, „anders umsetzen“ und „Gut“ mit Wunsch heißen überarbeiten und danach `bump`. Unklare Kommentare kommen als Frage in den Plan.
2. **Neue Einträge nur auf ausdrücklichen Wunsch des Nutzers** (Feld `requested`). Sonst entscheidet der Agent nach dem Design-Kanon.
3. **Freigegebene Inhalte sind die Qualitätsreferenz.** Ändert sich einer sichtbar oder spielerisch wesentlich: `review.py bump ID --reason "…"`. Nie eine alte Freigabe übertragen.
4. **`withdrawn`** (zurückgezogen) ist keine Freigabe und wird nie als Urteil des Nutzers ausgegeben.
5. **Urteile setzt nur der Nutzer im Spiel.** Agenten schreiben nie in `review_approvals.*` und simulieren keine Freigabe.
6. **Aus der offenen Liste** verschwindet ein Eintrag nur über seinen Status; die produktive Implementierung wird dabei nie gelöscht.
7. **Abnahme per Klick (Nutzer 24.12.2026):** Das Review-Center gibt es nur in der GameMaker-Vorlage. In der Godot-Fassung gilt als Abnahme, wenn der Nutzer zu einem Film, Bild oder Stück im Chat „passt“ anklickt; sie gilt für das Gezeigte und wird mit Datum im Designdokument bzw. in `docs/Bugs & Ideen.md` vermerkt. Agenten klicken nie selbst und werten Schweigen nie als Abnahme.

## Code-Konventionen (GML)
- **Stil:** dichtes GML, kurze Hilfsfunktionen. Daten als statische Struct-Arrays in Funktionen (`talent_definitions()`, `level_definitions()`).
- **Präfixe je System:** `talent_`, `equipment_`, `bc_` (Choreografie), `bv2_` (Bossgefahren), `dragon_`, `level_`, `spell_v2_`, `spell_vfx_`, `boss_test_`, `w3_` (3D-Welt).
- **Kommentare** im Code auf Englisch, UI-Texte auf Deutsch ohne Umlaute (ae/oe/ue).
- **Asset-Namen sind globale Bezeichner.** Ein bloßes `if(master_skeleton)` liefert die Skript-Referenz, nicht die Instanzvariable: `self.<name>` verwenden oder solche Namen meiden. Auch jede Skriptfunktion ist eine globale Variable: `global.vfx_quality` ist die Funktion `vfx_quality`, und `variable_global_exists("vfx_quality")` ist immer wahr. Globale Werte nie wie eine Funktion benennen (z. B. `global.vfx_quality_level`).
- **Reservierte Namen** wie `other`, `speed`, `score`, `mean`, `all`, `solid` und eingebaute Funktionsnamen wie `real` nicht als Variablen nutzen. Folgefehler zeigen sonst irreführende Zeilen („Unknown token eArrayRef“, „cannot redeclare a builtin variable“).
- **Neue Skripte, Sprites und Objekte** in `FirstGame.yyp` registrieren (z. B. `tests/tools/levels/gm_project.py`). Unbekannte Funktionen kompilieren sonst als Variablen und scheitern erst zur Laufzeit.
- **Die IDE-Diagnose** meldet bei einzeiligen `if(...)return` und Komma-`var`-Listen viele Fehlalarme („unreachable“, „argument-count“).
- **Telemetrie-Anker:** `QA/tools/telemetry_injections.py` braucht exakte Code-Anker. Nach Änderungen an `class_weapons`, `spell`, `boss_hazards_v2` usw. die Anker prüfen (Suite `anchors`).
- **Quellgrafik-Pfade** unter `FirstGame_ArtPack/` liest jedes Werkzeug nur aus `tests/tools/assets/art_paths.py`.
- **Shell:** Bash-Heredocs mit Python-Code, der `'''` enthält, brechen im Tool-Wrapper ab; solche Skripte als Datei schreiben. Der GMS-MCP-Server kann beim Start in einen Timeout laufen; die Python-Runner rufen Igor direkt auf.

## Lesen: nur so viel wie nötig, in dieser Reihenfolge
1. **Start:** `docs/HANDOFF.md` (Claude bekommt sie per Hook, Codex liest sie selbst), Review-Sync, `git log --oneline -5` und `git status --short`. Nicht die ganze Doku.
2. **Bei Design-, Inhalts- oder Grafikaufgaben:** `docs/Design/Leitbild.md` (Abschnitte 4–5 genügen meist), das **eine** passende Designdokument und `Qualitätsstandard.md`.
3. **Die eine passende Systemnotiz** in `docs/Systeme/` (Liste in `docs/00_Index.md`). `[[Name]]` ist die Datei `docs/**/Name.md`.
4. **Erst dann Code, und gezielt:** nach Funktionsnamen aus der Notiz suchen und nur die betroffenen Zeilen lesen. Nie ganze Skripte „zur Orientierung“.
- **Nicht komplett lesen:** `docs/LOG.md` (nur die obersten ~15 Zeilen), `docs/DECISIONS.md` (nur per Suche), `docs/_archive/`, `docs/_export/`, `QA/data/`, `QA/logs/`, generierte Dateien (`level_layout_*`, `spell_v2_catalog`).
- **Ausgaben klein halten:** lange Ausgaben kürzen, Testläufe nur über die PASS/FAIL-Zahlen auswerten, gerade geschriebene Dateien nicht erneut lesen.

## Schreiben: am Ende jedes Auftrags
- a) `docs/HANDOFF.md` **überschreiben**, höchstens 40 Zeilen: Stand, zuletzt gearbeitet an, halb fertig, Bugs, Offenes (nur zur Information), `Zuletzt dran: Claude/Codex, Datum`.
- b) **Oben** in `docs/LOG.md` 2–5 Zeilen: `### Datum · Agent · Thema`, dazu die geänderten Dateien. Über ~150 Zeilen wandern ältere Einträge nach `docs/_archive/LOG_<Jahr>.md`.
- c) Nur bei echten Entscheidungen eine Zeile in `docs/DECISIONS.md`.
- d) Jede Systemnotiz, die eine geänderte Datei nennt (`grep -l <name> docs/Systeme/*.md`): nur die betroffenen Zeilen ändern und `updated:` anpassen. Neues System: neue Notiz nach dem Muster der bestehenden und ein Link in `docs/00_Index.md`.
- e) Neue Bugs und Ideen als eine Zeile in `docs/Bugs & Ideen.md`. Erledigtes dort entfernen.
- f) Committen (Abschnitt „Arbeitsregeln“).

## Grundsätze der Doku
- **Jede Information steht an genau einer Stelle:** Arbeitsregeln hier, Designregeln (Soll) in `docs/Design/`, Stand in HANDOFF, Verlauf in LOG und Git, Begründungen in DECISIONS, Ist je System in `docs/Systeme/`, Backlog in `Bugs & Ideen`. Verlinken statt kopieren. Keine neuen Status- oder Berichtsdateien.
- **Neue Anforderungen in das Bestehende einarbeiten:** in das maßgebliche vorhandene Dokument, nicht daneben. Vorher prüfen, ob sie Bestehendes ergänzen, präzisieren oder ersetzen; Widersprüchliches entfernen und Ersetztes kurz in DECISIONS vermerken. Nicht eindeutig Entschiedenes als „offen“ führen.
- **Aufgeräumt halten:** Was ein Auftrag überholt (Berichte, Werkzeuge, Ressourcen, Regeln), im selben Auftrag aufräumen oder als offen melden.
- **Keine Prioritätsinflation:** Designphilosophie, konkrete Anforderung, technische Entscheidung, aktiver Auftrag, künftige Idee und offene Entscheidung unterscheiden. Die Roadmap ändert sich nur bei einer echten neuen Priorität.
- **Soll, geplant, implementiert und getestet trennen;** nichts Geplantes als fertig und keinen nicht gelaufenen Test als bestanden ausgeben.
- **Vault:** `docs/` ist der Obsidian-Vault des Nutzers. Jede Notiz hat Frontmatter (`tags`, `updated`) und verlinkt mit `[[Notiz]]`. `docs/.obsidian/` nicht anfassen. Nur betroffene Abschnitte ändern, nichts neu generieren.
