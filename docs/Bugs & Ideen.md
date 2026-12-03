---
tags: [bugs, ideen, backlog]
updated: 2026-12-03
---
# Bugs & Ideen

Nur Notizen, **nichts davon wurde behoben**. Gefunden beim Lesen von Code und Doku (Claude, 24.–26.11.2026). Status: offen, wenn nicht anders vermerkt. Größere Arbeiten stehen geordnet in [[Roadmap & Vertical Slice]].

## Mögliche Bugs und Aufräumpunkte
- **Fernkampf-Bots sterben um Minute 5 (03.12., nach Ausweichregel):** Der Bot verlässt Warnkreise jetzt (Blitz des Waldwächters je Kampfminute 7,5 → 4,4, Fee −60 %), läuft dabei aber in die Horde (Berührungen doppelt so oft) und stirbt weiter nach 4–6 Minuten an Blitz, Horde, Spucke und Bossgeschossen zugleich. Für die ersten Minuten der Fernkämpfer bleibt der Bot ohne belastbare Aussage; der Spieltest entscheidet. → [[Tests & QA]], `QA/data/balance-2026-12-03/README.md`
- **Einmaliger Hänger eines Bot-Laufs (03.12.):** Tempomessung, Schwertmeister, Seed 990000: über eine Stunde Rechenzeit ohne Fortschritt; Nachspiel mit demselben Seed (alter und neuer Stand) lief durch. Bei weiteren Hängern den Herzschlag `QA_HB` im Protokoll nutzen, um die Spielzeit einzugrenzen. → [[Tests & QA]]
- **Codex-Bögen, Lücken nach dem Einbau (03.12.):** Von Codex neu zu liefern, mit transparentem Hintergrund und der gewählten Figur: Effekte Arkanistin Hit 9 (Kometenfall) und Waldläufer Hit 4 (Pfeilhagel) (weißer Hintergrund), Waldläufer-Entladung (Landschaftsbild), Samurai-Makellos (mit Figur und Schleier); Posen Arkanistin Hit 5 und 9 (Entwurf 2), Drehen (4 × 6 statt 8 × 2) und Landen (5 × 4); Fuchs-Posen je Hit (`fuchs/hit1–9`); Hits 1–6 von Waldläufer und Samurai im Spielaussehen (die Übersichten zeigen Kapuze bzw. rotes Gewand); Entladung und Makellos als Posenbögen (die Übersichten zeigen andere Figuren); Begleiter und Klone der Makellos-Formen als eigene Figuren. → [[Charaktergrafik]], [[Klassen & Startwaffen]]
- **Alte Figuren Schwertmeister und Arkanistin noch im Projekt (03.12.):** `spr_fg_swordsman_*` und `spr_fg_mage_*` (etwa 150 Sprites) sind seit dem Einbau von Held und Arkanistin unbenutzt; entfernen, sobald der Nutzer die neuen gesehen hat (`tests/tools/assets/resources.py remove`). → [[Charaktergrafik]]
- **Größe und Ansatzpunkt der Codex-Effekte von Auge (03.12.):** in Aufnahmen gesetzt; der Bodenriss des Helden (Hit 9) und die Schnitte der Samurai bleiben große, helle Flächen und können Gegner überdecken (G5). Nach dem Spieltest nachziehen. → [[Klassen & Startwaffen]]
- **Bosskämpfe unter 60 Bildern (Lastmessung 02.12. abends):** Szene Zwillinge Phase 3 mit 60 Gegnern 25 ms je Bild (27.11.: 17 ms), Drachenszene 23 ms (27.11.: 18 ms). Größte Posten laut `profile_perf.py`: Flammenteppiche (`hz_act_auto`/`hz_act_fire`, etwa 5,5 ms), Kesselwand (4,1 ms), Vorzeichen (`hz_pre_render`, beim Drachen bis 4 ms), Glutwind der Bahnen (1,5 ms). Der Anstieg kommt aus mehreren Tagen Effektarbeit; eine Leistungsrunde für Bosskämpfe steht aus.
- **Drachenattacken kürzer als gewünscht (Drachen-Testlauf 02.12.):** Der Nutzer wollte am 01.12. alle Attacken länger, etwa 10–20 s. Gemessen dauern Ankündigung und Wirkung zusammen: Feuerbogen in Phase 1 etwa 1,7 s, Feuerwirbel in Phase 1 etwa 2,6 s, Magmaeruption 4,3 s, Bodeneinschlag 5 s, Flügelsturm 6,5 s, Void-Salven 7 s, Feuerstrahl 7 s, geteilter Atem 8 s, Feuerringe 8,6 s, Void-Kugeln 9 s, Meteoritenregen 9–10 s, Labyrinth 10 s. Nutzer 02.12.: „Drache kannst du verlängern, wenn du das für richtig hältst“; der Agent entscheidet in Roadmap K34.
- **Testmodus „Bosskampf“ nutzt die alte Stufenkurve (02.12.):** `boss_test_preset` setzt bei Minute 30 Stufe 52 und 56 Fähigkeitsstufen; die Bots erreichen seit dem schnellen Anfang Stufe 74–84. Bei Minute 30 sind die sechs Fähigkeiten ohnehin alle auf Rang 9; bei früheren Minuten liegt der Testaufbau unter dem echten Lauf.
- **Platzhalter (01.12.):** Grafik von Heiltrank und Bombe (`run_pickup_draw`) und der neuen Orte (Altar, Quelle, Schrein, Lager) bis zum Entwurf des Nutzers.
- **Minibosse ohne eigene Grafik:** seit 28.11. drei aus dem Golem abgeleitete Modelle (Zwischenlösung); eigene Grafik mit Blickrichtungen: [[Assets & Pipeline]] 7.6. → [[Roadmap & Vertical Slice]] Schritt 9.
- **Spielgefühl, Aufräumen, neue Charaktermodelle 28.11., offen** ([[Roadmap & Vertical Slice]] 6):
  - Neue Figuren (seit 29.11. im Spiel): Ausweichen, Hechtsprung, Slide und Tod behalten die Seitenlage von Codex (Umrissmitte) und können zwischen Bildern leicht seitlich springen; Waffenleuchten fehlt bis zu Griffpunkten für die neuen Figuren ([[Charaktergrafik]]).
  - Aufräumen, bewusst nicht angefasst: Bosscode (drei Codepfade, toter Zweig `spr_fg_<species>_<action>` in `boss_combat`, die Grafikgenerationen der Hexen und des Behemoth sind seit 29.11. durch die Figuren von Codex ersetzt) gehört zum Boss-Auftrag; der Parameter `_height` der Schadensfunktionen bleibt als Hinweis für das Aussehen und für die Telemetrie; unbenutzte Klänge bleiben (Nutzerentscheidung).
  - Boss-Figuren von Codex (29.11.): Der Behemoth ist mit 2 × 2 Weltpixeln je Artpixel gröber als die übrigen Figuren (Lieferung zu klein für seine Spielgröße); einzelne Richtungen der Lieferung weichen in der Größe um bis etwa 8 % ab; Angriffseffekte sind teils in die Körperbilder gemalt (Sporenwolke, Hiebbogen, Feuerball). Minibosse weiter mit der Golem-Zwischengrafik.
  - Balancing (nicht ausgeglichen): Ohne Waffenstufen ist die Klassenwaffe schwächer; Obergrenze für Berührungsschaden, Rolle 1,1 s, Landepause 0,2 s und das weite Sturzfenster sind ungetestete Designwerte.
  - Bild der Ausweichrolle: Nachbilder als hellblaue Silhouetten; Farbe je Klasse oder Element wäre möglich.
  - Leistung nach diesem Auftrag nicht neu gemessen (`perf` NOT RUN).
- **Nach dem ersten Spieltest 28.11., offen** ([[Roadmap & Vertical Slice]] 6, Tabelle S1–S11 und „Offene Fragen“):
  - Leistung: Horde mit 150 Gegnern und der Drachenkampf liegen im Mittel über 16,7 ms je Bild. Größte Posten laut `profile_perf.py`: Gegnerlogik (`enemy_pursue` mit Nachbarsuche), Zeichnen der Gegner, im Drachenkampf das Zeichnen der Vorzeichen (`telegraph_flush`). Gegnerbewegung und einige Zähler laufen je Bild statt nach Zeit: Bei weniger als 60 Bildern werden Gegner langsamer als der Spieler.
  - Ruckeln am Run-Start ist nicht gefunden. Ungeprüfte Kandidaten: 60 Bilder des Spiels auf Bildschirmen mit 120 / 144 Hz, Ausgabe über DisplayLink (USB), Kamera in ganzen Pixelschritten ohne Glättung (`ObjectPlayer/Step_0` setzt die Kamera hart auf die gerundete Position). Idee: Kamera mit Bruchteil-Versatz beim Hochskalieren (weiches Scrollen bei scharfen Pixeln).
  - Spirale um den Strahl ist dezent (2–3 px große Punkte); ob sie als „Partikel fliegen um den Strahl“ reicht, muss der Nutzer im Spiel sehen. Stellschrauben in `vfx_beam_orbit`.
  - Eisbahnen der Hexen nutzen die allgemeine Flächendarstellung; die Feuerbahnen haben das Flammenbild des Drachen. Ein eigenes Eisbild fehlt.
  - Die Szenariotexte der zurückgezogenen Review-Einträge nennen weiter „T“ als eigenen Bildschirm und teils das Überspringen von Bodenattacken.
  - Titelmenü, Level-up-Auswahl und Testmenü haben noch den alten Stil (das Pausemenü seit 29.11. den Stil von Codex).
- **Vierter Auftrag 29.11., offen** ([[Roadmap & Vertical Slice]] 6):
  - Die Werkzeuge in `tests/tools/levels/`, die Sumpf und Aschenfrost erzeugen, sind noch da (der Laufzeitcode der beiden Level ist seit 29.11. gelöscht).
  - Platzhalter-Grafik: Samurai ohne eigene Bilder für Stehen, Treffer, Tod, Slide, Hechtsprung; Mireheart in doppelten Pixeln; astrale Hexen mit hartem Rand (das weiche Leuchten der Quelle entsteht nur über die additive Lage), ihre Auflösung als blasse Fläche; Ruinen aus Waldteilen; Nebel der Zone und Talentvorschau gezeichnet; Ring-Symbol aus dem Icon-Werkzeug.
  - **Sporadischer Absturzcode beim Beenden der Testprogramme (gefunden 30.11.):** Der Spielprozess endet nach `game_end` manchmal mit 0xC0000005, nachdem alle Prüfungen bestanden und das Ergebnis geschrieben ist; die Runner werten das als FAIL. Gemessen mit dem Regressions-Build, je 24 Starts: Stand nach dem vierten Auftrag (`1c0e5f28`) 1 Absturz, Stand nach dem fünften (`7b322456`) 6, aktueller Stand 3 von 28. Älter als der sechste Auftrag, Ursache unbekannt (kein Eintrag im Windows-Ereignisprotokoll). Seit 30.11. (Nutzer) werten die Runner den Absturz nach vollständigem Ergebnis ohne Fehlschlag als PASS mit Hinweis ([[Tests & QA]]); die Ursache ist weiter offen.
    - **Eingegrenzt am 03.12. (Claude): Tonsystem.** Der Absturz kommt auch mitten im Lauf, in der Feature-Suite immer beim ersten Wurf der Stufe 16 (Wahlränge), kurz nach dem Start eines Effekttons (`skill_101`, nach `audio_play_sound`, `audio_sound_gain` und `audio_sound_pitch`, vor dem nächsten `fg_audio_tick`; also im Mischer des Tonsystems, nicht im GML). Nur Stufe 16 gestartet, je 6–10 Starts: mit Ton 9 von 31 Abstürzen (auch auf `439ed7b6`, vor der Glutwind-Arbeit), ohne Musik 1 von 9, ohne Tonhöhenänderung 1 von 10, **ganz ohne Ton 0 von 9**. Die Ursache liegt also im Tonsystem von GameMaker oder in der Art, wie `scripts/audio_manager` es nutzt; noch nicht behoben. Ansätze: Lautstärke und Tonhöhe gleich beim Start übergeben (`audio_play_sound` mit gain/pitch) statt danach, `audio_master_gain` nicht jedes Bild setzen, Musik nicht gestreamt (`compression` 3 in `build_level1_music.py`). Ob das Spiel des Nutzers betroffen ist, ist offen (bisher kein gemeldeter Absturz).
  - Waldgegner (29.11., sechster Auftrag): eine Pose je Aktion und Richtung, Laufen aus zwei Posen; Fee, Schlange und Irrwisch mit herausgerechnetem dunklem Hintergrund (unsaubere Kanten); Elite-Irrwisch nur eine Pose. Verhalten und Werte ungetestet.
  - Samurai-Ausweichen: Posen aus dem Rollen-Bogen ohne die Purzelbilder, kein eigener Phasen-Bogen. Eigene Standpose fehlt weiter.
  - Talentvorschau: Boden und Skelett als Bild, kein Licht und keine Partikel der Welt; Elementversion zeigt nur den farbigen Klingenrand.
  - Icons: Ausrüstungsstücke aus den Tafeln freigestellt (Kanten), Bodenbilder der Beute nicht genutzt; die drei Varianten je Fähigkeit und Talent dienen als Stufen (Zuordnung vom Agenten).
  - Leuchtende Flora: gezeichnete Pixelblüten, keine Grafik von Codex.
  - Drachen-Effekte (29.11.): im Spiel gezeichnete Lagen nach den Konzepttafeln, kein Feinschliff. Flammen sind Stufenformen, keine gemalten Flammenmassen; der Flügelsturm zeigt am Maul weiter eine große Windklinge. Hexen, Behemoth und Minibosse haben noch die gerahmten Flächen.
  - Die drei Geschoss-Bögen des ArtPacks (Eislanze, Feuerprojektil, Sporensamen) sind nicht importiert.
  - Ungetestet im Spiel: alle Werte der Hits 4–6, der Schleife 4-5-6, des Nebels, der Samurai, des Rings und die kleineren Radien des Mireheart. Der Waldläufer feuert öfter Salven als früher.
  - Der Wechsel der Level-Musik bei Minute 25 ist eine Überblendung von 2,5 s, kein Taktpunkt; die Prototypen sind nicht abgehört. Der Titelbildschirm spielt mangels eigenem Stück das Hauptthema.
  - Klick-Test über alle Reiter gibt es nur als Zusatz-Harness im Arbeitsordner der Sitzung, nicht als feste Suite.
  - Talentfeld wird automatisch gelegt; Talent-Icons sind weiter Zauber-Icons. Titelmenü und Testmenü haben noch den alten Stil (Hauptmenü macht der Nutzer getrennt).
- **Gameplay-Überarbeitung 28.11., offen** ([[Roadmap & Vertical Slice]] 6):
  - Ü7 umgesetzt, aber unbalanciert: Werte der sechs aktiven Fähigkeiten, der sechs Passiva und des Stufenwachstums sind erste Schätzungen aus `docs/_archive/berichte/QA_V3_SIMULATION_REPORT.md` (alte Bot-Läufe), nicht simuliert und nicht gespielt.
  - Altmodus `global.spell_legacy_mode`: `regression` und `classes` laufen weiter mit 18 + 18 Fähigkeiten und sechs automatischen Plätzen. Zum Balancing gehört, diese Suiten auf das neue System umzustellen und den Altmodus danach zu entfernen (die Bots spielen seit 30.11. das neue System, [[Tests & QA]]).
  - Begleiter: Hirschgeist als prozedurales Sprite, Lichtfee aus Pixeln im Code; weitere Begleiter je Biom fehlen.
  - Ü10: Bots und Spielstand-Simulation seit 30.11. auf dem heutigen Stand, Level 1 vermessen; das Balancing selbst ist nicht begonnen ([[Roadmap & Vertical Slice]], Schritte K1–K6). Alle Zahlen der Überarbeitung sind ungetestete Designwerte.
  - `QA/tools/ability_bench_harness.gml` (kontrollierte Schadensmessung je Fähigkeit) misst noch die Fähigkeiten des Altmodus (IDs 106, 201–218). Bots kaufen keine Elementarversionen; `talent_bot_invest` nimmt die zwei neuen Bewegungsknoten mit.
  - Minibosse: Kampfablauf (Sturmlauf, Dornenkäfig, zweite Phase) ist nicht durch einen ausgespielten Test oder das Orakel abgedeckt; sie geben weiter 0 Talentpunkte.
  - Anker nur für Drachen-Schwenkstrahl und Giftatem; Kegel, Wellen und Projektile starten am richtigen Punkt, wandern aber nicht mit ([[Boss-Design]] H3).
  - Elementarkerne wirken in allen drei Klassen gleich; klassenspezifische Unterschiede, weitere große Knoten und Versionen für Wind, Erde, Licht, Dunkelheit fehlen. Kein eigener Klang je Element.
  - Hexen und Behemoth haben keine choreografierten Sequenzen (nur der Drache, [[Boss-Design]] H2); abschnittsweise Welterweiterung ([[Kampf & Begegnungen]] 10) fehlt.
  - Technische Namen `ObjectElementParticle` und `global.xp` blieben (Tests, Telemetrie, Simulationen); Umbenennung wäre ein eigener Aufräumschritt.
- **Bots bleiben selten an einer Stelle hängen** („festgefahren“, 3 von 114 Läufen der Messung vom 30.11.). → [[Tests & QA]]
- **Testmodus „Run ab Minute X“** rechnet die Talentpunkte der Figur noch nach dem alten Takt (je zwei Stufen und je Hauptboss), obwohl ein Lauf seit 30.11. keine Punkte mehr gibt. Als Stärkeschätzung weiter brauchbar. → [[Boss-Testmodus]]
- **MCP-Zeitlimit:** `MCP_TIMEOUT` in `.claude/settings.json` wirkt nicht (25.11. geprüft). Abhilfe per `setx` nur mit Zustimmung des Nutzers. → [[Tests & QA]]
- **Boss-Testmenü im Release:** `#macro BOSS_TEST_MENU_ENABLED true` in `scripts/boss_test_mode`. Vor einer Veröffentlichung auf `false` setzen. → [[Boss-Testmodus]]
- **Pausenansicht in Review- und Testszenarien:** Die Zeile „Klasse | Leben“ des Pausen-Inventars (unten, etwa y 673) liegt auf den Statuszeilen von Review- und Boss-Testmodus. Nur Lesbarkeit; im normalen Spiel ohne Statuszeilen tritt es nicht auf. → [[UI, HUD & Menüs]]
- **Münz-Belastungstest unter 60 FPS** (`perf`, Szenario `horde_coins`: Horde plus 2.500 liegende Münzen; schon vor dem Overhaul 57–62 FPS):
  - Stand 27.11.: 18,2–18,4 ms je Bild (fps_real 56), Horde ohne Münzen 16,9 ms. Vor dem Overhaul 17,2–17,5 ms.
  - Geprüft 27.11.: Ohne Nachbearbeitung nur 0,3–0,6 ms schneller; halb so viele aktive Münzen (Rand 96 statt 260 px) brachten nichts messbares (zurückgenommen). Der Rest liegt also nicht bei den aktiven Münzen, Verdacht: die Verwaltung der etwa 2.200 deaktivierten Instanzen (`instance_activate_region` alle 10 Bilder) oder Tiefensortierung.
  - Vorschlag: Münzen als Datenfeld statt als Instanzen (ein Zeichendurchgang, keine Kollisionsereignisse); größerer Umbau, nur auf Auftrag. → [[Progression & Level-up]]
- **Befunde der visual-qa vom 27.11. (schon vorher vorhanden, nicht Teil des Overhaul-Blocks):**
  - Schadenszahlen stapeln sich und überdecken Lebensleisten (z. B. Waldläufer, Bosskampf). → [[UI, HUD & Menüs]]
  - Arkanistin: Der Bogen ist fast deckend (etwa 0,68), und der Kreis mit gepunktetem Rand ähnelt der Formsprache gegnerischer Warnungen ([[Kampf & Begegnungen]] 5.7, 8). → [[Klassen & Startwaffen]]
  - Pflanzenwiegen: Bei schwachem Wind springt die Spitze nur zwischen 0 und 1 Pixel; ob das als Wiegen oder als Zucken wirkt, ist UNKLAR. Nächster Schritt: Aufnahme mit starkem Wind. → [[Level & Welten]]
- **Diktieren im Urteilsdialog ungetestet** (seit 26.11. abends): Die Windows-Spracheingabe (Win+H) sollte direkt ins Kommentarfeld schreiben (`keyboard_string`); automatisch nicht prüfbar, bisher nicht ausprobiert. → [[Review-Center]]
- **Grafik-Overhaul, Restpunkte der visual-qa-Zweitmeinung (26.11.):**
  - Rauch über einem waagerechten Feuerstrahl könnte die Fläche nach oben verlassen; nicht geprüft, weil die Aufnahme nur senkrechte und schräge Strahlen zeigt.
  - Der getönte Strahlbereich ist auf hell beleuchtetem Boden nur über Farbton und Rand vom Boden abgesetzt (Tönung inzwischen 0,65).
  → [[Visuelles Leitbild & Animation]] 7
- **Drache, Befunde der visual-qa vom 27.11. außerhalb der Gefahrenflächen (offen, nicht ungefragt bearbeiten):**
  - Ursprung von Strahl, Leere und Salve liegt nicht am gezeichneten Maul (Strahl etwa 65 px unter dem Kopf, Leere und Salve starten am Flügel, Windladung über dem Kopf); Verdacht: Maul-Anker der Bauteil-Figur bei Blick nach rechts (`dragon_parts_fire_mouth`). Spielrelevant (G1), weil der Ursprung die Trefferlinie bestimmt.
  - Biss: Bei weitem Ausfall wird der Hals als gerade Segmentsäule über mehr als 250 px gezeichnet (`dragon_parts`, Biss).
  - Navigation bricht laufende Ankündigungen ab (`bv2_clear_enc`), z. B. das zweite, invertierte Schachbrett; Verhalten wie vor der Zusammenführung, widerspricht aber Boss-Design H2 „Nie abbrechen“.
  → [[Boss-Design]], [[Bosse]]
- **Zauber, Befunde der visual-qa vom 27.11. (schon vorher vorhanden, offen):**
  - Eigene Zauber-Sprites verdecken teils die Spielerfigur (Stone Spikes, Frost Nova, Healing Pulse und Wisp auf Stufe 9), verstößt gegen Rang 1 in [[Kampf & Begegnungen]] 8.
  - Ember Field auf Stufe 9 ähnelt dem Feuerboden des Drachen (gleiches Element, ähnliche Form) und ist deckender als der Richtwert 0,35; ein gemeinsamer Test mit dem Drachen fehlt.
  - Alte Partikelformen ohne Pixelraster (hohle Quadrate, Vektorlinien in `spell_vfx`), sichtbar bei Thunder Seal und Solar Verdict.
  - Partikel der Passiva (Heilfunken, Schutzschimmer, Resonanz, Schwüre, Orbit Shield) sind in keiner Aufnahme geprüft (NOT RUN); der Recorder hat dafür keine Szene.
  → [[Fähigkeiten, VFX & Audio]]
- **Weltverlauf des Walds, offene Punkte (27.11., nicht ungefragt bearbeiten):**
  - Sumpf und Aschenfrost haben weiter sechs Hauptbosse im Fünf-Minuten-Takt und kein Level-Ende.
  - Kein Spieltest in Echtzeit (Minute 25 bis 30); Tempo des Tals (170 s), Dornenschaden (6 %) und Frontgeschwindigkeit sind ungetestete Designwerte.
  - Bosse im Hof: Jeder Boss wurde nur gestartet, nicht gegen die Hofmauern ausgekämpft. Feldweite Muster (kontrahierende Ringe, Windstoß) können den Spieler an den Rand drücken.
  - Beute in zugewachsenen Zellen ist nicht erreichbar (Magnet-Orb sammelt Münzen weiter ein).
  - Eigene Klänge fehlen (Übergang und Dornen nutzen vorhandene Klänge); der Bausatz ist nicht künstlerisch abgenommen.
  - visual-qa 27.11., nicht umgesetzt: gemischte Maßstäbe im Hof (Bogen 1,9-fach, Säulen 1,6-fach neben 1-fach-Figur; die Wald-Requisiten sind schon vorher skaliert), gerade Zellkanten von Pflaster und Dickicht, Stacheln und Pfeil als Vektorformen statt Pixel-Sprites, gleichförmiges Hofpflaster. Bosserwachen und HUD-Meldungen sind nur per Test, nicht per Aufnahme in Echtzeit geprüft.
  → [[Kampf & Begegnungen]] 10, [[Level & Welten]]
- **Gegnerzustand per Existenzprüfung:** `ObjectMonster` unterscheidet Art und Zustand über etwa 12 `variable_instance_exists`-Abfragen je Gegner und Bild (`boss_twin`, `boss_minion`, `lvl_kind`, `hit_stun`, `lvl_hover` …). Das ist fehleranfällig bei neuen Gegnerarten und kostet Zeit. Vorschlag: alle Felder in `ObjectMonster/Create_0` mit Standardwerten anlegen und die Abfragen schrittweise durch Feldvergleiche ersetzen, abgesichert durch Level- und Regression-Suite. → [[Gegner & Spawns]]
- **Drachenkopf bei steilen Winkeln:** Die Kopfansichten entstehen durch Drehen der Seitenansicht; nach unten gerichtet wirkt der Kopf flach. Besser: eigene Draufsicht-Variante des Kopfes; Anforderungen in [[Assets & Pipeline]] 7.4. → [[Bosse]]

- **Performance bei vielen Gegnern** (26.11., `tests/tools/profile_perf.py`): Szenerie-Kollision mit Zellindex, Skelett-Sprite gecacht, Texturen im Menü vorgeladen. 148 Gegner unbegrenzt etwa 73–75 FPS (vorher 64–66), Bosskämpfe mit 60 Gegnern 87–100. Bewusst nicht optimiert, weil Pixel oder Review-Inhalte betroffen wären: Schatten in `enemy_draw` (4 Ellipsen je Gegner, etwa 0,5 ms) und `bv2_hazards_draw` im Drachenkampf (etwa 2,4 ms). Weitere Optimierung nur bei Bedarf; das Verhalten darf sich nicht ändern. → [[Gegner & Spawns]]

- **Boss-Kennzahl „Muster erzwingen Bewegung“** ist ein Schwellenwert-Test (Hälfte der Fälle über 20 px). Nach dem Bossdruck lag die Hexen-Kennzahl kurz bei 8 von 17; behoben durch die Eisflut-Regel (Spielerbahn zuerst). Bei künftigen Taktänderungen im Blick behalten. → [[Tests & QA]]

## Balancing-Beobachtungen (nur Empfehlungen, keine Zahlen geändert)
- **Bosse mit vollem Build (01.12.):** Bossfokus und Haki ×1,5 auf Rang 9 könnten Bosskämpfe deutlich kürzen: In der Testszene mit dem Build von Minute 30 fällt der Drache in wenigen Sekunden (ob das neu ist, ist nicht gemessen). Messung mit `run_boss_mc.py` auf Auftrag.
- **Drache (01.12.):** längere Attacken bringen mehr Treffer je Attacke; Schaden je Treffer unverändert. Spielstand-Simulation Akt 1 erneut laufen lassen, wenn der Nutzer es will.
- **Spielstand-Simulation Level 1 (30.11., Bots):** Zwillingshexen und Drache sind die Wände der Nahkampfbots (Hexen 24 von 79 Kämpfen, Drache 0 von 20, auch mit vollem Baum und voller Ausrüstung); Fernkampfbots scheitern meist am Miniboss der Minute 5 und an den Flächen von Fee und Irrwisch. Ob das am Bot oder am Spiel liegt, ist offen; vor Zahlenänderungen mit eigenen Läufen gegenprüfen. Einzelheiten: [[Tests & QA]]. → [[Bosse]], [[Gegner & Spawns]]
- **Level 1 in der Spielstand-Simulation (01.12., Bots, nach K4 Runde 2):** kein Spielstand schafft Level 1 in 6 Versuchen. Fernkampf stirbt meist in Minute 3–6 an Waldfee-Flächen und Schlangenspucke und verdient dabei kaum Kontoerfahrung (keine Fortschrittsschleife); Nahkampf kommt bis zum Drachen und verliert dort. Vor Zahlenänderungen die Einschätzung des Nutzers aus eigenem Spiel abwarten. → `QA/data/balance-2026-12-01/`, [[Gegner & Spawns]], [[Bosse]]
- **Hirschgeist** macht in den Bot-Läufen etwa 1 % des Schadens, Vitality heilt etwa 2 Leben je Minute (30.11.). → [[Zauber & Passiva]]
- **Waldläufer räumt in Bot-Händen deutlich langsamer** (Audit 26.11., 1.188 Bot-Läufe): Kills bis Minute 10 im Median 2.954 gegenüber 4.596 (Schwertkämpfer) und 5.160 (Arkanistin); Level in Minute 5 bei 12–14 statt 17–18. Der Boss-Schaden der drei Klassen liegt dagegen nah beieinander (97,5 bis 109,2 pro Sekunde, stehendes Ziel, Klassen-Suite). Der Rückstand entsteht also bei den Horden, nicht am Einzelziel. Bots sind keine Menschen; vor einer Zahlenänderung mit echten Läufen gegenprüfen. → [[Klassen & Startwaffen]]
- **Behemoth-Doppelstampfer:** trifft bedrohte Bots zu 79 %. Mehr Reaktionszeit oder deutlichere Warnung prüfen. → [[Bosse]]
- **Zauber-DPS-Spreizung:** Lightning, Iceball, Arcane Barrage und Wisp liegen weit hinter Ice Prison, Ember Field und Gravity Well (`docs/_archive/berichte/QA_V3_SIMULATION_REPORT.md`). → [[Zauber & Passiva]]
- **Talent- und Ausrüstungswerte** sind neue Designwerte, nicht ausbalanciert. → [[Talente]] · [[Ausrüstung]]

## Ideen
- Eigene Talent-Icons; derzeit werden Zauber-Icons wiederverwendet. → [[Talente]]
- ~~Eigene Meta-Punkte für ein langsameres Fortschrittstempo zwischen Runs~~ umgesetzt am 25.11. (zwei Punkte-Töpfe, siehe [[Talente]]). → [[Progression & Builds]]
- Menschliche Spieltests der neuen Bossmuster und Rückmeldungen hier sammeln. → [[HANDOFF]]
