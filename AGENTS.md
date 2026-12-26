# FirstGame – Anleitung für KI-Agenten (Claude Code und Codex)

**Einzige Hauptquelle der Arbeitsregeln** für beide Agenten; `CLAUDE.md` importiert nur diese Datei. Projektsprache, Doku und Berichte sind **Deutsch**.
Hier stehen nur dauerhafte Regeln. Stand: `docs/HANDOFF.md`. Verlauf: `docs/LOG.md` und Git. Begründungen und Ersetztes: `docs/DECISIONS.md`. Was es im Spiel gibt: `docs/00_Index.md` und `docs/Systeme/`.

## Projekt
- **Spiel:** Action-RPG im Run-Format: Top-down, Runs von 30 Minuten, Horden, Builds, anspruchsvolle Bosskämpfe; mehrere Klassen, Kampagne aus Leveln. **Kein Pixel-Art-Spiel mehr (Nutzer 24.12.2026):** Die Welt eines Levels ist echtes 3D, Maßstab für jede Welt ist die goldene Stadt (Weltregel, `docs/Design/Visuelles Leitbild & Animation.md` 4.3a); alle Figuren (Heldin, alle Klassen samt Fuchs, alle Gegner, alle Bosse) sind gemalte 2D-Bilder in Bildschirmauflösung ohne grobe Pixel und bleiben für immer 2D, Maßstab ist die Standardtafel der lokalen Bild-KI (dort 4.7); Bossfähigkeiten sind 3D in der Welt (dort 4.6); Effekte sind weiche, leuchtende Partikel und Licht (K81, `docs/Design/Fähigkeiten, VFX & Audio.md` „Wucht ohne Fülle“); die Oberfläche hat kein Pixelraster (K75).
- **Godot-Fassung:** Das Spiel entsteht in Godot 4.8 (GDScript) im Ordner `godot/`; Übersicht, welche Systemnotiz wofür da ist: `docs/Systeme/Godot-Fassung.md`, Bedienung und Optionen: `docs/Systeme/Starten & Testmodus.md`, Technik: `docs/Design/Technische Architektur.md` 8. Godot liegt unter `C:\Godot\` (`Godot_v4.8-stable_win64.exe` Editor und Spiel, `Godot_v4.8-stable_win64_console.exe` für Läufe ohne Fenster). Werkzeuge in Python 3 (numpy, PIL). Blender 5.3 für die 3D-Welt (`C:\Program Files\Blender Foundation\Blender 5.3\blender.exe`, per Skript mit `-b -P`). Kein npm- oder pip-Projekt im Repo.
- **GameMaker gibt es nicht mehr (Nutzer 24.12.2026):** Projekt, Tests und Werkzeuge sind seit 25.12.2026 gelöscht. Alte Regeln und Zahlen stehen nur noch in Git: `git show 281da458b:scripts/<name>/<name>.gml`. Kommentare im Godot-Code, die „the GameMaker version“ oder deren Funktionen nennen, sind Herkunftsangaben.
- **Git:** Branch `main`, Remote `origin` (GitHub). Einen Entwicklungsbranch gibt es seit 24.12.2026 nicht mehr (Nutzer).

## Ordner
| Pfad | Inhalt |
|---|---|
| `FirstGame_ArtPack/`, `Audio/` | Quell- und Referenzgrafik, Tonquellen (`docs/Design/Assets & Pipeline.md`) |
| `godot/` | Das Spiel: `project.godot`, Szenen, GDScript (`scripts/sim/` Logik ohne Bild, `scripts/ui/`, `scripts/view/`, `scripts/fx/`), Daten (`data/`), Grafik und Klänge (`assets/`, erzeugt von `tests/tools/`), Tests (`tests/`) |
| `tests/tools/` | Werkzeuge: `godot/` (Tests, Aufnahmen, Daten, Import), `bildki/` (Figuren), `musik/`, `world3d/`, `ui/`, `vault_check.py` (Doku-Prüfung) |
| `docs/Design/` | **Design-Kanon (verbindlich)** |
| `docs/` | Obsidian-Vault: `HANDOFF.md`, `LOG.md`, `DECISIONS.md`, `Bugs & Ideen.md`, Systemnotizen (`docs/Systeme/`), Archiv (`docs/_archive/`, alter Stand, nicht maßgeblich) |

## Design-Kanon (verbindlich)
- **Ort:** `docs/Design/`. Einstieg ist `Leitbild.md`: Identität, Säulen, globale Grundsätze und die Vorrangregeln.
- **Vorrang bei Widersprüchen:** (1) `Leitbild.md`, (2) übrige `docs/Design/*` im eigenen Fachgebiet, (3) `docs/DECISIONS.md` (die neuere Entscheidung gilt sofort), (4) `docs/Systeme/*` (nur Ist-Beschreibung), (5) HANDOFF und LOG, (6) `Bugs & Ideen` (unverbindlich), (7) `docs/_archive/`, `FirstGame_ArtPack/**/*.md`, `docs/_export/` (historisch).
- **Geltungsbereich:** Global gilt, was im Leitbild steht. Systemspezifisch gelten die Fachdokumente. Klassenspezifisch gilt nur Abschnitt 3 in `Klassen.md`; was alle Klassen betrifft, gehört ins Leitbild bzw. in `Klassen.md` Abschnitt 2.
- **Neue Designentscheidungen** aus Nutzeraufträgen kommen im selben Auftrag mit Datum in das passende Designdokument, dazu eine Zeile in `DECISIONS.md`. Nichts Wesentliches bleibt nur im Chat.
- **Soll gegen Ist:** Designdokumente sind das Soll, der Code ist das Ist. Abweichungen kommen in die Roadmap oder in `Bugs & Ideen`, statt das Soll still anzupassen.
- **Fertig** ist ein Inhalt erst nach `docs/Design/Qualitätsstandard.md` (Statusskala). „Künstlerisch abgenommen“ und „vollständig“ setzt nur der Nutzer.

## Architektur
- **Je System eine Notiz** in `docs/Systeme/` (Zweck, Dateien, Funktionen, Abhängigkeiten, Probleme). **Dort zuerst nachsehen, statt den Code zu durchsuchen.**
- **Kern-Ablauf:** `Sim.step` (`godot/scripts/sim/sim.gd`) rechnet einen Schritt der Logik ohne Bild, 60 je Sekunde; Bild, Effekte, Ton und Fenster lesen Zustand und Ereignisse nur. Jeder Boss hat eine Uhr, aus der Warnung und Treffer kommen.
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
- **Löschen:** Nicht mehr Gebrauchtes darf weg, auch Originale. Nur in Git versionierte Dateien; vorher kurz auflisten und prüfen, dass kein Werkzeug und keine Szene sie noch liest.
- **Git:** auf `main` committen (Nutzer 24.12.2026: kein Entwicklungsbranch mehr; `entwicklung` ist in `main` aufgegangen und entfernt, nicht neu anlegen), Nachricht beginnt mit `[Claude]` oder `[Codex]`. **Push (Nutzer 17.12.2026):** am Ende jedes Auftrags `main` nach `origin` pushen, wenn alle gelaufenen Tests bestanden sind (kein FAIL oder BLOCKED); sonst nicht pushen und melden. Nie Force-Push.
- **Nicht gegeneinander arbeiten:** Fremde, nicht committete Änderungen (`git status`) nicht überschreiben und nicht mitcommitten.
  - **Mehrere Chats gleichzeitig (Nutzer 26.12.2026):** Jeder Chat, der etwas ändert, arbeitet in seiner eigenen Arbeitskopie (`git worktree` unter `%LOCALAPPDATA%\FirstGame-Work\`, ab `origin/main`); der Hauptordner ist zum Spielen da. Fertige Commits kommen nach `main`, danach den Hauptordner mit `git pull --ff-only` und `run.py import` nachziehen, damit das Spiel dort startet.
  - **Codex** und Claude arbeiten nie gleichzeitig an denselben Dateien; wer fertig ist, committet, erst dann beginnt der andere. Wer zuletzt dran war, steht in HANDOFF.
- **Agenten und Tokens (Nutzer 17.12.2026):** Ein Auftrag je Sitzung. Außer den Prüfern (Abschnitt „Vor dem Commit“) startet ein Agent weitere Agenten nur, wenn der Nutzer es sagt. Lange Läufe laufen im Hintergrund, gelesen werden nur die PASS/FAIL-Zeilen. Berichte sind kurz: was gemacht wurde, Tests, Offenes. Dauerhafte Regeln (Memory, AGENTS, HANDOFF, Doku) legt ein Agent nur an, wenn der Nutzer sie gesagt oder auf Nachfrage bestätigt hat.
- **Lieferung:** Änderungen direkt im Projekt; der Nutzer startet das Spiel mit `godot/Spiel starten.cmd` (oder F5 im Godot-Editor). Keine EXE oder ZIP ohne ausdrücklichen Wunsch. Testartefakte und Aufnahmen nicht anhäufen.
- **Grafik, Animation, Effekte, Ton** folgen `docs/Design/Visuelles Leitbild & Animation.md`, `Fähigkeiten, VFX & Audio.md` und `Techniken & Farben.md`; Bossarbeit folgt `Boss-Design.md` und `Kampf & Begegnungen.md`. Referenzen anderer Spiele gelten nur für Bewegung und Technik, nie Assets oder Stil kopieren.

## Starten und Testen
- **Nach neuen Dateien** unter `godot/assets/`: `python tests/tools/godot/run.py import`.
- **Tests:** `python tests/tools/godot/run.py test` prüft die Spiellogik ohne Fenster (PASS/FAIL je Prüfung; `only=<Name>` für eine einzelne Reihe). **Doku:** `python tests/tools/vault_check.py` (Frontmatter, Links, Index, erzeugte Daten).
- **Je Auftrag (Nutzer 17.12.2026, bestätigt 26.12.2026):** nach Codeänderungen nur die betroffenen Reihen (`test only=<Name>`), nach Doku- oder Werkzeugänderungen `vault_check.py`, danach committen und pushen. **Alle Reihen zusammen höchstens einmal am Tag, für alle Chats zusammen;** wer sie laufen lässt, schreibt „Gesamtlauf“ in seinen LOG-Eintrag, dort sieht der nächste nach. Lasttest (`run.py perf`), Bot-Messungen (`balance.py`) und Vergleiche **nur auf Auftrag** oder wenn die Änderung die Leistung betrifft. Was nicht gelaufen ist, steht im Bericht als NOT RUN.
- **Bilder und Filme:** `run.py shot`, `record`, `frames` (Ablage `%LOCALAPPDATA%\FirstGame-Tests\godot`, nie im Projektordner). Spiel starten und Testläufe sind ohne Rückfrage erlaubt; lange Läufe im Hintergrund.
- **Kein Spielfenster zu sehen (Nutzer 25.12.2026, gilt für alle Chats; ersetzt „Fenster nur auf dem Laptop“):** Der Nutzer will von Agentenläufen kein Fenster mehr sehen, auf keinem Bildschirm, auch nicht kurz. `run.py` öffnet jedes Fenster (Aufnahme, Film, Lasttest, Probe) auf einem unsichtbaren Desktop. Deshalb Godot immer über `run.py` starten; eigene Skripte rufen `run.window_run` oder `hidden.run` auf (`tests/tools/godot/hidden.py`), nie Godot direkt, außer mit `--headless`. Sichtbar startet nur der Nutzer selbst.
- **Ergebnisse** immer als PASS / FAIL / BLOCKED / NOT RUN. Nichts erfinden.
- **Technische QA ist keine persönliche Freigabe.** Stufen: technisch funktionsfähig → zur Laufzeit überprüft → visuell technisch geprüft → spielerisch durch automatisierte Tests analysiert → persönlich vom Game Designer freigegeben (nur der Nutzer).
- Einzelheiten: `docs/Systeme/Tests & QA.md` und die Notiz des jeweiligen Systems.

## Vor dem Commit
- **Selbst prüfen (immer):** Passt der Diff zum Auftrag? Sind Balancing-Zahlen unberührt? Ist die Doku nachgezogen? Sind die passenden Tests gelaufen?
- **Prüfer `qa` (nur bei größeren Codeänderungen):** ab etwa 150 geänderten GDScript-Zeilen oder bei Kerndateien (`sim`, `hero`, `horde`, `abilities`, `hazards`, `bosses` unter `godot/scripts/sim/`) einmal je Auftrag (bei mehrteiligen Aufträgen vor dem letzten Commit). Er beantwortet dieselben vier Fragen unabhängig und sieht den Code auf niedriger Stufe durch (nur belegbare Fehler). Kein eigener Code-Review daneben; höhere Stufen nur auf Wunsch des Nutzers. Nie bei Doku, Werkzeugen oder Assets.
- **`visual-qa`:** nur wenn sich Sichtbares geändert hat, einmal je Auftrag mit einer Aufnahme.
- **Modell (Nutzer 14.12.2026):** Prüfer laufen nie auf einem teuren Modell. Bei Claude steht das günstigere Modell fest in `.claude/agents/*.md` (`model: sonnet`); Codex startet seine Prüfer ebenfalls mit einem günstigen Modell.
- Dateien: `.claude/agents/qa.md`, `.claude/agents/visual-qa.md` und mit gleichem Inhalt `.codex/agents/*.toml`. Wer eine ändert, zieht das Gegenstück nach.

## Abnahme
1. **Abnahme per Klick (Nutzer 24.12.2026):** Abgenommen ist, wozu der Nutzer im Chat „passt“ anklickt (Film, Bild oder Stück). Es gilt für das Gezeigte und wird mit Datum im Designdokument bzw. in `docs/Bugs & Ideen.md` vermerkt. **Der Klick reicht (Nutzer 26.12.2026):** Eine zweite Abnahme im Spiel gibt es nicht, „Abnahme im Spiel offen“ wird nicht mehr geführt; was der Nutzer nie als Film, Bild oder Stück gesehen hat, bleibt „ohne Klick“. Er kann einen Klick jederzeit zurücknehmen. Agenten klicken nie selbst und werten Schweigen nie als Abnahme. Das Review-Center im Spiel gibt es nicht mehr (Nutzer 24.12.2026).
2. **Abgenommene Inhalte sind die Qualitätsreferenz.** Ändert sich einer sichtbar oder spielerisch wesentlich, gilt die Abnahme nicht weiter: neu zeigen und fragen.

## Code-Konventionen
- **GDScript:** Typen angeben, kurze Funktionen, Daten als `const`-Tabellen oder JSON unter `godot/data/`. Die Spiellogik (`godot/scripts/sim/`) bleibt ohne Knoten und ohne Bild; Zufall nur aus den eigenen Strömen des Laufs, damit jeder Lauf wiederholbar ist.
- **Kommentare** im Code auf Englisch, UI-Texte auf Deutsch mit ae/oe/ue (Ausnahme: Sätze der Geschichte); `Ui.text` zeigt sie über `Words.de` mit echten Umlauten und Komma (Nutzer 26.12.2026). Was sie falsch liest, steht in den Listen von `words.gd`.
- **Erzeugte Dateien** (`godot/data/abilities.json`, `talent_net.json`, `story.json`, `godot/assets/`) nie von Hand ändern, sondern über ihr Werkzeug.
- **Quellgrafik-Pfade** unter `FirstGame_ArtPack/` liest jedes Werkzeug nur aus `tests/tools/assets/art_paths.py`.
- **Shell:** Bash-Heredocs mit Python-Code, der `'''` enthält, brechen im Tool-Wrapper ab; solche Skripte als Datei schreiben.

## Lesen: nur so viel wie nötig, in dieser Reihenfolge
1. **Start:** `docs/HANDOFF.md` (Claude bekommt sie per Hook, Codex liest sie selbst), `git log --oneline -5` und `git status --short`. Nicht die ganze Doku.
2. **Bei Design-, Inhalts- oder Grafikaufgaben:** `docs/Design/Leitbild.md` (Abschnitte 4–5 genügen meist), das **eine** passende Designdokument und `Qualitätsstandard.md`.
3. **Die eine passende Systemnotiz** in `docs/Systeme/` (Liste in `docs/00_Index.md`). `[[Name]]` ist die Datei `docs/**/Name.md`.
4. **Erst dann Code, und gezielt:** nach Funktionsnamen aus der Notiz suchen und nur die betroffenen Zeilen lesen. Nie ganze Skripte „zur Orientierung“.
- **Nicht komplett lesen:** `docs/LOG.md` (nur die obersten ~15 Zeilen), `docs/DECISIONS.md` (nur per Suche), `docs/_archive/`, `docs/_export/`, generierte Dateien (`godot/data/*.json`).
- **Ausgaben klein halten:** lange Ausgaben kürzen, Testläufe nur über die PASS/FAIL-Zahlen auswerten, gerade geschriebene Dateien nicht erneut lesen.

## Schreiben: am Ende jedes Auftrags
- a) `docs/HANDOFF.md` nachziehen: **höchstens 6000 Zeichen** (`vault_check.py` prüft es; ab 10 000 Zeichen kommt sie in neuen Chats nur noch gekürzt an). Jeder Chat ersetzt nur seinen eigenen kurzen Absatz und `Zuletzt dran: Claude/Codex, Datum`; Einzelheiten in die Systemnotiz, Testläufe nur ins LOG, Offenes in `Bugs & Ideen`.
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
