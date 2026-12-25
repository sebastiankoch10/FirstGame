---
tags: [design, verbindlich, klassen]
updated: 2026-12-25
status: verbindlich (Fachgebiet Spielerklassen)
---
# Klassen

Rang 2 unter [[Leitbild]]. Technischer Ist-Stand: [[Godot-Fassung|Klassen & Startwaffen]], [[Godot-Fassung|Charaktergrafik]].

## 1. Warum die Anforderungen bisher getrennt waren

- **Grund:** Der Auftrag vom 22.11. („Zaubermeisterin, Waldläufer, Drachenboss …“) überarbeitete nur Zaubermeisterin und Waldläufer, weil der Schwertkämpfer kurz vorher eigene Aufträge hatte (Master-Style, neues Modell). Deshalb standen dort für nur zwei Klassen Anforderungen, die für alle gelten müssten:
  - „in jeder Animation dieselbe Figur“;
  - „Robe, Haare und Umhang schwingen mit“;
  - „Kleidung zieht beim Richtungswechsel nach“;
  - „mindestens acht Richtungen“;
  - „Kombo mit Finisher“;
  - „eigene Sounds und Licht“;
  - „gleiche Logik für die visuelle Waffenentwicklung“.
- **Fundstellen:** `docs/_archive/berichte/CLASS_DRAGON_REPORT.md` (Abschnitte Zaubermeisterin, Waldläufer) und `FirstGame_ArtPack/characters/class_overhaul/CHARACTER_ART.md`.
- **Neu (Auftrag 25.11.):** Diese Anforderungen gelten jetzt global (Abschnitt 2). Die Klassenprofile in Abschnitt 3 enthalten nur noch die echten Besonderheiten.

## 2. Anforderungen an jede Klasse (auch künftige)

### Identität und Spiel
- **Rolle:** eine klare Kampfrolle, z. B. Nahkampf/Bewegung, langsame Wucht oder schnelle Salven. Klassen spielen sich verschieden, sind aber über viele Runs ähnlich konkurrenzfähig (Auftrag 22.11.). Seit 30.11.: Alle kommen in der Kampagne etwa gleich schnell durch; einzelne Level oder Bosse dürfen eine Klasse bevorzugen. **Jede Klasse hat eigene Grundwerte.**
- **Startwaffe:**
  - eine eigene automatische Startwaffe, die keinen der Plätze für aktive Fähigkeiten belegt;
  - eine feste, wiedererkennbare Kombofolge mit Finisher;
  - keine übersprungenen Schritte, keine Rücksetzung bei Richtungswechsel;
  - Schaden nur bei echtem Treffer.
- **Weitere Fortschrittsquellen:**
  - ein eigener Talentbaum, der die Identität vertieft statt die Klassen anzugleichen;
  - Ausrüstung wirkt nur über Werte und ändert das Aussehen nicht; seit 29.11. gehört auch die Waffe zur Zeichnung der Figur ([[Visuelles Leitbild & Animation]] 5.5a).
- **Angriffe sperren nie die Bewegung.** Automatische Angriffe laufen beim Laufen und Sliden weiter; ~~beim Springen~~ seit 30.11. (Nutzer, geplant) nicht mehr im Sprung ([[Kampf & Begegnungen]] 2).

### Darstellung (G7, G8)
- **Look (Nutzer 21.12.2026):** Jede Klasse erscheint in Bildschirmauflösung im Pixel-Look wie die neuen Skelette, ohne grobe Pixelgrafik ([[Visuelles Leitbild & Animation]] 4.6). **In Godot werden nur die Samurai (sobald ihre Hiebe als feine Vorlage vorliegen, Nutzer 21.12.2026) und die neue Arkanistin samt Fuchs (Paket 4) so neu gezeichnet**; die Arkanistin mit Fuchs übernimmt dafür die feinen Bilder ihrer Optik A aus dem Bestand, die diesen Look schon haben (21.12.2026, [[DECISIONS]]); die alten Sprites der anderen Klassen werden nicht übernommen. Held und Waldläufer: offen, ob sie entfallen oder später neu gezeichnet kommen (Frage an den Nutzer).
- **Richtungen:** acht Blickrichtungen. Die Figur ist in jeder Richtung und jedem Zustand **dieselbe Figur**: gleiche Proportionen, Größe, Farben und Details. Abweichungen höchstens 1 Artpixel bei Kopf- und Fußhöhe, siehe [[Qualitätsstandard]].
- **Angriffe zeigen die eigene Figur (Nutzer 21.12.2026):** Kein Angriff bekommt eine zweite, anders gezeichnete Figur oder eine eigene Figurentafel, weder ein Auto-Hit noch das Aufladen, eine Entladung oder eine Attacke aus dem Talentnetz. Die normale Figur führt die Bewegung selbst aus (Posen ihrer Hiebe, Drehung); was der Angriff zusätzlich zeigt, sind Effekte um sie. Ersetzt die eigenen Posenfolgen „Wirbel und Finale“ der Samurai vom 18. und 19.12.
- **Zustände:**
  - Bewegung: Idle mit Atmung, Gehen, Laufen, Drehen/Richtungswechsel;
  - Sprung: Vorbereitung, Flug, Fall, Landung;
  - Ausweichen, Slide, Treffer, Tod;
  - jede Kombostufe mit Vorbereitung, Treffer und Nachschwung.
- **Sekundärbewegung:** Haare, Kleidung, Umhang und angelegte Ausrüstung reagieren zeitversetzt auf Bewegung, Richtungswechsel, Sprung und Landung.
- **Waffe:** Teil der Zeichnung der Figur (seit 29.11.; vorher eigene Ebene). Ein Waffengegenstand ändert das Aussehen nicht.
- **Schatten:** ein passender Bodenschatten, der sich bei Sprunghöhe anpasst.
- **Klassenfarbe:** ~~eine eigene Licht- und Effektfarbe als Akzent (siehe Profile)~~ seit 09.12.2026 (Nutzer) nur noch Farbe der Figur und ihres Lichts. Effekte der Auto-Hits und Fähigkeiten sind ohne Element farblos, Farbe trägt nur das Element; die Klasse erkennt man an Form und Ton ([[Fähigkeiten, VFX & Audio]] „Auto-Hits aller Klassen schlicht“).

### Ton
- Eigene Cues je Kombostufe und Finisher, dazu Bewegungsgeräusche (Sprung, Landung, Ausweichen).
- Bei hoher Angriffsfrequenz gilt die Drosselung aus [[Fähigkeiten, VFX & Audio]].

### Visuelle Waffenentwicklung
- **Ist:** drei visuelle Stufen ab Spielerstufe 1, 34 und 68, gleich für alle Klassen (`sword_visual_tier`). Sie sind bewusst ohne Schadenswirkung (Auftrag 22.11.).
- **Seit 28.11.:** Die Waffenstufen sind vorerst entfernt (Nutzerentscheidung); die Waffe zeigt immer die erste Optikstufe (`weapon_visual_tier`). Kommt ein neuer Waffenfortschritt, folgt die Optik wieder ihm. Details: [[Progression & Builds]].
  - Die Regeln der visuellen Progression gelten auch für Klassenwaffen.

### Checkliste für eine neue Klasse
Abnahme nach [[Qualitätsstandard]]:
- Rolle, Kombofolge, Finisher, Klassenfarbe und Talentbaum-Richtung sind schriftlich in diesem Dokument festgelegt.
- Figur in acht Richtungen (fünf gezeichnet, drei gespiegelt) mit allen Zuständen, Standhöhe 80 px, ein Maßstab für alle Bilder; Import mit `import_character_models.py --check` ohne Befund.
- Für jede Kombostufe ist die Zeitachse (Attack Timeline) mit Gameplay-, Effekt- und Ton-Ereignissen definiert.
- Die Suiten `classes` und `visual` sind um die neue Klasse erweitert.

### Zweites wählbares Aussehen (Nutzer 10.12.2026, Plan bestätigt)
- **Entfällt (Nutzer 21.12.2026):** „Die zweite Optik je Klasse entfällt.“ Die Godot-Fassung hat je Klasse eine Figur und keine Auswahl der Optik vor dem Run; was unten steht, ist Geschichte und galt nur für die entfernte GameMaker-Fassung.
- ~~**Soll:**~~ (ersetzt, siehe oben) Für Held, Arkanistin mit Fuchs, Waldläufer und Samurai jeweils eine zusätzliche vollständige Figur. Vor dem Run wählt der Spieler zwischen bestehender und zweiter Optik derselben Klasse. Die Wahl ist kosmetisch; Klassenlogik, Trefferformen und Balancing bleiben gleich.
- **Zunächst Stilfindung:** Drei stark unterschiedliche Entwürfe je Klasse, insgesamt zwölf. Sie unterscheiden sich in Kleidung, Silhouette, Materialbehandlung und Darstellung; keine bloßen Umfärbungen. Der Fuchs bekommt in jeder Fassung der Arkanistin eine passende eigene Gestaltung.
- **Auswahlfolge:** Erst Konzeptwahl des Nutzers, danach vollständige Animationen/Richtungen und die Auswahl vor dem Run. Eine Tafel ist kein fertiges Spritesheet. Die alten Figuren bleiben bis zum Einbau verfügbar.
- **Darstellung:** A moderne Pixel-Art, B grafisch gezeichnete Sprites, C malerisch-körperhafte Sprites; B und C dürfen in diesen Stilversuchen ausdrücklich ohne Pixelraster erprobt werden ([[Visuelles Leitbild & Animation]] 2a). Noch keine globale Entscheidung für einen neuen Produktionsstil.
- **Tafeln:** `FirstGame_ArtPack/characters/alternativen_2026-12-10/` mit Galerie und vollständigen Prompts; jede Fassung zeigt Vergrößerung, Angriffspose und Größenstudie aus erhöhter Spielperspektive. Die Größenstudie ist ein schematischer Entwurf, keine vermessene Spielaufnahme.

| Klasse | A · Moderne Pixel-Art | B · Grafisch gezeichnet | C · Malerisch und körperhaft |
|---|---|---|---|
| Held | Sonnenwanderer | Nachtwächter | Aschenpilger |
| Arkanistin mit Fuchs | Sternengärtnerin | Dämmerorakel | Moormystikerin |
| Waldläufer | Falkenpfad | Dachläufer | Grenzgänger |
| Samurai | Morgenrot | Rabenbanner | Eisenregen |

- **Konzeptauswahl des Nutzers (10.12.2026):** Held **C – Aschenpilger**, Arkanistin mit Fuchs **A – Sternengärtnerin**, Waldläufer **C – Grenzgänger**, Samurai **C – Eisenregen**. Die Arkanistin einschließlich Fuchs bleibt in moderner Pixel-Art (ersetzt am 19.12.2026, K77: im Spiel fein aus ihren Quellbildern, [[Visuelles Leitbild & Animation]] 2a); die drei anderen zusätzlichen Optiken werden malerisch-körperhaft ohne erzwungenes Pixelraster ausgearbeitet. Die Wahl gilt je Zusatzoptik, nicht als globale Umstellung sämtlicher Grafik.
- **Produktion beauftragt und Plan bestätigt (Nutzer 13.12.2026):** Alle notwendigen gerichteten Körperanimationen einschließlich Fuchs und separater Morgensternteile als Lieferung für Claude Code; keine Änderung von Klassenlogik, Trefferformen oder Balancing. Umfang und Übergabe: [[Godot-Fassung|Charaktergrafik]].
- **Status:** Quellen und technische Einzelbildexporte in `characters/alternativen_animation_2026-12-13`; Einzelbefunde und Kalibrierungssperren im dortigen Liefermanifest. Einbau, kosmetische Auswahl vor dem Run, Laufzeitprüfung und persönliche Abnahme stehen aus.

## 3. Klassenprofile (nur Besonderheiten)

### Held (`Sword`, Figur `hero`; bis 03.12. Schwertmeister mit Figur `swordsman`, davor „Schwertkämpfer“)
- **Name seit 03.12.2026 (Nutzer):** „Den Schwertmeister gibt es nicht mehr, das ist jetzt der Held.“ Im Spiel heißt die Klasse „Held“; der Klassenschlüssel `Sword` bleibt. Was unten noch vom Schwertmeister spricht (Startwaffe, Aussehen, Soll vom 25.11.), ist Geschichte; es gelten der Held mit Morgenstern und seine Hits weiter unten.
- **Wird ersetzt (Nutzer 02.12.2026):** durch einen Helden mit Morgenstern (Kugel mit Stacheln an einer Kette), neue Figur und neue Auto-Hits 1–9 („da möchte ich coole“). Der Klassenschlüssel `Sword` bleibt. Codex entwirft und zeichnet (Antwort des Nutzers auf die Rückfrage: Codex-Bilder sind besser als vom Agenten gezeichnete), Auftrag: `FirstGame_ArtPack/characters/AUFTRAG_CODEX_HELD_UND_FUCHS_2026-12.md`. Am 03.12. wählte der Nutzer Entwurf 1; Konzept- und Aktionsbögen liegen in `FirstGame_ArtPack/characters/held_fuchs_2026-12/`. **Seit 03.12. im Spiel** (Bewegung und Hits 1–9 aus den Bögen von Codex, [[Godot-Fassung|Charaktergrafik]]); künstlerisch nicht abgenommen. Die alte Figur ist nicht mehr im Spiel.
- **Held mit Morgenstern, neu (Nutzer 08.12.2026, Spieltest 34; Entwurf des Agenten, der Nutzer will ihn nicht durchsprechen):** Soll; gebaut wird nach der Lieferung von Codex (`FirstGame_ArtPack/characters/AUFTRAG_CODEX_MORGENSTERN_KETTE_2026-12.md`). Bis dahin gilt im Spiel der Stand vom 03.12.
  - **Idee:** langsam und sehr mächtig, mit Flächenschaden. Die Kugel ist ein eigenes Ding in der Welt, an einer Kette mit Gewicht und Schwung. Der Held hält nur den Griff. Vorbild nur für Bewegung und Technik: Richter in Castlevania: Symphony of the Night.
  - **Die Kugel liegt:** Nach einem Hieb bleibt sie, wo sie einschlug. Läuft er weiter, strafft sich die Kette, und er schleift sie hinter sich her: Sie rollt, holpert und zieht eine Spur. Steht er, liegt sie still.
  - **Der Hieb beginnt bei der Kugel:** Er reißt an der Kette, die Kugel fliegt im Bogen um ihn herum in die dichteste Gegnergruppe in Reichweite der Kette. Alles auf dem Bogen wird mitgetroffen, am Einschlag trifft sie eine Fläche. Liegt die Kugel hinter ihm, wird der Bogen groß; wer klug steht, trifft die Horde schon auf dem Weg.
  - **Gewicht:** längeres Ausholen als die Samurai, beim Einschlag kurzer Stillstand, Krater, Staub, Brocken. Gegner taumeln, denn jeder Hieb ist ein schwerer Treffer ([[Kampf & Begegnungen]] 9).
  - **Element:** Die Kugel lädt sich sichtbar auf: Feuer brennt, beim Schleifen schlagen die Flammen nach hinten; Eis ist bereift; Blitz knistert und springt zum Boden. Die Schleifspur trägt das Element: Wer die Kugel durch Gegner zieht, setzt sie schwach in Brand, verlangsamt oder schockt sie. Der Einschlag trägt das Element wie jeder Auto-Hit.
  - **Drei Combos wie bei der Samurai** (ihre „Drei Combos“, Abschnitt 3 Samurai): Die Ladungen sind seine eigenen. Ein eingesteckter Treffer setzt nur die laufende Combo auf ihren ersten Hieb zurück; Stufe und Ladungen bleiben, das Finale ist geschützt.
    - **Combo 1 (Hits 1–3), sammelt Ladungen:** 1 Schwung (von ihrem Platz im Bogen in die Gruppe), 2 Rückschwung (dieselbe Gruppe von der anderen Seite), 3 Überkopfschlag als Combo-Hit (beidhändig über den Kopf in die Gruppe: großer Krater, Erdwelle). Jeder volle Durchgang gibt eine Ladung.
    - **Combo 2 (Hits 4–6), ab zwei Ladungen, Kettenwirbel:** Er wirbelt die Kugel an langer Kette um sich, im Stehen und Laufen. Drei Runden, jede weiter; alles im Kreis wird getroffen. Die dritte Runde lässt die Kugel als Combo-Hit in die dichteste Gruppe fahren. Gibt eine Ladung.
    - **Combo 3 (Hits 7–9), mit drei Ladungen, Himmelsspalter** („overpowered“ wie das Finale der Samurai): 7 Hochwurf (die Kugel fliegt in den Himmel, ihr Schatten wächst über der dichtesten Gruppe), 8 Meteor (er reißt an der Kette, die Kugel stürzt glühend in die Gruppe: sehr großer Krater, das Element bleibt einige Sekunden als Fläche), 9 Erdspalter (er zieht die Kugel in einem ganzen Kreis durch den Krater, Erdspitzen brechen ringsum aus). Danach wieder Combo 1.
  - **Talente:** Der Knoten „Ladung“ verstärkt sein Finale (Element, +50 %), wie bei der Samurai.
  - **Technik (Claude):** Kette aus 8–10 Gliedern mit Verlet-Physik, Kugel mit Masse und Bodenreibung, in der Luft mit Höhe und Schatten, in 3D-Leveln auf Bodenhöhe. Codex zeichnet Figur ohne Kugel, Posen, Kugel, Kettenglied, Mantel der Elemente und Spuren.
  - **Werte** (Schaden, Kettenlänge, Takt, Wirkung der Schleifspur) legt der Agent beim Bau vor; sie gelten erst nach Freigabe des Nutzers.
  - **Ersetzt** (nach dem Bau): die Tabelle „Held mit Morgenstern“ der Hits 1–9 unten, die Entladung „Kettensturm“ und die Makellos-Formen des Helden.
- **Rolle:** Nahkampf, Bewegung, kontrollierte Fläche. Robust (Ist: 120 HP, Tempo 3,2, Power 2).
- **Startwaffe:** Kette aus drei Hieben mit festem Ablauf (`master_combat`, `ObjectSwordHitbox`). Slash-Effekte mit drei visuellen Stufen.
- **Talentrichtung:** Druckwelle am Finale, Rundumhieb, Sturmangriff nach Ausweichrolle, Heilung beim Finale.
- **Aussehen** (die heutige Figur, [[Visuelles Leitbild & Animation]] 5.5a): blondes Haar, navyblauer Waffenrock, roter Umhang und Schal. Angelegte Rüstung ändert das Aussehen nicht, die Waffe schon. Klassenfarbe warm (Stahl, Glut).
- **Soll (Auftrag 25.11.):**
  - Hiebe mit sichtbarer Körperrotation und Gewichtsverlagerung.
  - Ausholen, Treffer und Nachschwung mit Verwischungsbild (Smear) statt eines einzelnen Slash-Sprites.
  - Trefferstopp bei Gegnern.
  - Erste Klasse des Vertical Slice.

### Arkanistin (`Mage`, Figur `mage`; früher „Zaubermeisterin“)
- **Neu mit Fuchs (Nutzer 02.12.2026):** eine neue Figur der Arkanistin mit einem Fuchs als ständigem Begleiter, der Teil ihrer Auto-Hits ist (eigene Bögen). Gleicher Auftrag an Codex wie beim Helden. Am 03.12. wählte der Nutzer Entwurf 3; Konzept- und Aktionsbögen liegen in `FirstGame_ArtPack/characters/held_fuchs_2026-12/`. **Seit 03.12. im Spiel** mit dem Fuchs als Begleiter (nur Darstellung, spielt in jedem Hit mit, [[Godot-Fassung|Charaktergrafik]]); künstlerisch nicht abgenommen.
- **Rolle:** langsame, wuchtige Kombos. Zerbrechlich (Ist: 85 HP seit 03.12., vorher 70; Tempo 2,8, Power 4).
- **Startwaffe:** Vierer-Kombo, danach wieder von vorn:
  1. Kristallprojektil
  2. aufsteigender Stabbogen
  3. Runenkreis
  4. ballistischer Sternenorb mit Implosion
- **Talentrichtung:** Fläche (Weite Glyphen), Sternenorb, Bannkreis, Elementarfokus, Supernova.
- **Aussehen** (Figur von Codex, seit 29.11.): lavendelfarbenes Haar mit langen Zöpfen und Mondspange, dunkle Robe mit hellem Rock, Sternenstab. Klassenfarbe violett-blau.
- **Soll (Auftrag 25.11.):**
  - „Wuchtig“ heißt **Macht durch Phasen und Klarheit**: Aufladen, Entladung, Implosion. Bildschirmfläche ist kein Maßstab.
  - Auf niedriger Stufe sind die Effekte kompakt, der Sternenorb wird mit der Entwicklung sichtbar größer.
  - Robe und Haare schwingen spürbar nach (lange Stoffflächen sind ihr Hauptmerkmal für Sekundärbewegung).

### Waldläufer (`Ranger`, Figur `ranger`)
- **Rolle:** schneller Fernkampf, viele kleine Treffer, Gruppenkontrolle. Beweglich (Ist: 95 HP seit 03.12., vorher 82; Tempo 4,2, Power 1).
- **Startwaffe:** fester Zwölf-Schuss-Zyklus:

  | Schuss | 1 | 2 | 3 | 4–8 | 9 | 10 | 11 | 12 |
  |---|---|---|---|---|---|---|---|---|
  | Angriff | Pfeil | Pfeil | 3er-Salve | je ein Pfeil | 5er-Salve | Pfeil | Pfeil | Pfeilhagel |

  - Eine Salve zählt als ein Schritt.
  - Ein Pfeil trifft dasselbe Ziel nur einmal.
- **Talentrichtung:** Tempo, Salvenbreite, Pfeilhagel, Sturmköcher.
- **Aussehen** (Figur von Codex, seit 29.11.): helles Haar, olivgrüner Kapuzenmantel, Lederkleidung, Köcher, Bogen. Klassenfarbe grün mit Naturakzenten.
- **Soll (Auftrag 25.11.):**
  - Hohe Frequenz verlangt **kleine, präzise Projektile** mit feiner Spur.
  - Die Wucht steckt in Salve und Hagel, nicht im Einzelpfeil.
  - Ton gedrosselt und variiert, damit Dauerfeuer nicht ermüdet.

### Samurai (`Samurai`, Figur `samurai`; vierte Klasse seit 29.11.2026, Nutzerentscheidung)
- **Figur:** erwachsene Schwertkämpferin mit dunkelgrünem Zopf, rotem Umhang, schlichter dunkler Kleidung und genau einem Nodachi (bestätigte Vorlage: `FirstGame_ArtPack/characters/fourth_samurai_comparison_2026-11/Samurai_B_InGame_Mockup_v5_RedCape_SingleNodachi.png`). Sie ist der **Größenmaßstab** für künftige Figuren und Bosse; der blonde Schwertmeister ist es nicht mehr.
- **Spiel:** Nahkampf mit weiter Reichweite: langer Schnitt, schmaler weiter Stich, breiter Fächer; seit 08.12.2026 in drei Combos (unten „Drei Combos“, [[Progression & Builds]]). Grundwerte der Schwertklasse (neue Zahlen nur für Reichweite und Kette, ungetestet); **Soll seit 30.11.: eigene Grundwerte** wie jede Klasse. Fehlende Bilder (Stehen, Treffer, Tod, Slide, Hechtsprung) liefert der Nutzer mit Codex.
- **Platzhalter:** Stehen, Drehen und Treffer sind die Bereitschaftspose; Gehen ist das Laufen; Fallen und Landen sind Teile des Sprungs; Hechtsprung und Slide Teile der Rolle; Tod ist die Hocke des Sprungs. Standhöhe 82–84 px. Künstlerische Abnahme durch den Nutzer; die endgültige Grafik entsteht mit Codex.
- **Schwere Hiebe (Nutzer 06./07.12.2026, nur die Samurai; Ausführung des Agenten, erste Werte):**
  - Jeder Auto-Angriff ist **ein** schwerer Hieb, keine Dreierkette mehr. ~~Abklingzeit 96 Bilder, Schaden 56 (freigegeben).~~ Seit 08.12.2026 Abklingzeit 60 Bilder, Schaden 40 (freigegeben, „Drei Combos“). Die Posen der Hits 1–9 und das Band „Druckkamm“ (Ränder, Kerben, Ausfransen) zeichnet Codex.
  - ~~**Hit-Folge:** 1, 2, … bis zum höchsten freigeschalteten Hit, dann wieder 1. Jeder Treffer, den sie einsteckt, setzt die Folge auf 1 zurück.~~ Ersetzt am 08.12.2026 durch „Drei Combos“.
  - **Gewicht ohne Rückstoß:** Ausholen mit gehaltener Pose (die Klinge blitzt kurz vor dem Schlag), dann ein Schlag von wenigen Bildern und Nachschwingen. Beim ersten Kontakt stehen Schlag und Gegner kurz still, die Gegner taumeln auf der Stelle ([[Kampf & Begegnungen]] 9). Kein Gegner wird weggestoßen.
  - **Band statt Bogen:** Das Band „Druckkamm“ läuft über die echte Trefferfläche (Bogen oder Stich), mit ferner, mittlerer und naher Lage; ~~die Wellen von Hit 6 und 9 rollen über die Reichweite hinaus~~ (seit 08.12. ohne Wellen; nach Hit 9 laufen die Schwertkreise). ~~Beim Ausholen zeigt der gestrichelte Rand die Reichweite.~~ Seit 07.12. (Sichtprüfung) kein Rand beim eigenen Ausholen: Der gestrichelte Rand ist die Warnung der Gegner ([[Kampf & Begegnungen]] 8, eigene Angriffe nutzen nie die Formsprache gegnerischer Warnungen).
  - **Element als Mantel:** Ein Element des Hits liegt als Mantel über dem Band: Feuer züngelt, Eis setzt Reif (bleibt kurz am Boden liegen), Blitz schlägt kleine Bögen. Die Form bleibt dieselbe.
  - **Ton in drei Schichten:** Zug der Klinge beim Schlag, schwerer Aufprall beim ersten Kontakt, Nachklang bei den Abschlüssen.
  - ~~**Schleife aus Zauber und Combo-Hit:** Zauber markieren Gegner; die Combo-Hits (Hit 3, 6, 9) zünden die Marken.~~ (ersetzt am 25.12.2026: Die Waffe zündet keine Reaktion mehr, [[Progression & Builds]] „Nur die Fähigkeit selbst reagiert“.) ~~Sie geben eine Ladung, Hit 9 dazu eine makellose Ladung.~~ Seit 08.12. laden sie die Ladungen der drei Combos; makellose Ladungen hat die Samurai nicht mehr.
  - **Konter:** Weicht sie dem schweren Schlag eines Gegners im letzten Moment aus ([[Kampf & Begegnungen]] 7), kommt ihr nächster Hieb sofort mit verkürztem Ausholen, 1,5-fachem Schaden und als Combo-Hit. Die Hit-Folge bleibt dabei erhalten.
- **Drei Combos (Nutzer 08.12.2026, Spieltest [[Bugs & Ideen]] 33; Werte freigegeben, Ausführung des Agenten). Ersetzt am 25.12.2026 (Nutzer) durch „Pakete: ein Zauber je Hieb“ ([[Progression & Builds]]):** Neun Auto-Hits in drei Paketen, die mit der Zeit des Laufs kommen, jeder wirft einen Zauber; Posen, Reichweiten und Formen der neun Hiebe, der Ablauf des Finales mit seinen Schwertkreisen und der Konter bleiben. Bis dahin galt:
  - **Combo 1 (Hits 1–3):** Schnitt, Stich, Fächer, je Hieb etwa 1 s, Schaden 40. Sie wiederholt sich. Ab dem zweiten großen Knoten gibt jeder Combo-Hit, der trifft, eine Ladung, **seit 09.12.2026 (Nutzer) höchstens bis zur zweiten:** Die dritte Ladung gibt nur der Combo-Hit 6, man arbeitet sich hoch.
  - **Combo 2 (Hits 4–6), ab zwei Ladungen** (zweiter großer Knoten „Klingentanz“): drei schnelle Schnitte rundum in 0,5 s, im Stehen und im Laufen, je ×0,6, Kreis 120 px um sie. Ihr Combo-Hit gibt eine Ladung. Ohne das Finale verbraucht das Ende von Combo 2 die Ladungen.
  - **Finale (Hits 7–9), mit drei Ladungen** (vierter großer Knoten „Finale“); es verbraucht sie. Ablauf:
    - zwei schnelle Hiebe, je ×1 (Wert des Agenten, nicht freigegeben);
    - 2 s Aufladen mit leuchtender Klinge;
    - Rundumschnitt ×4, Radius 170;
    - danach ~~5 s lang~~ drei Schwertkreise (seit 17.12.2026, Nutzer: „zu stark, weil er sich etwa 10 Sekunden lang immer wieder auslöst … Der Kreis selbst soll bleiben“), alle 0,5 s einer von ihr aus bis 400 px, je ×1,5.

    Fehlen nach Combo 2 die drei Ladungen, folgt wieder Combo 2. Nach dem Finale beginnt Combo 1.
  - **Treffer:** Ein eingesteckter Treffer setzt nur die laufende Combo auf ihren ersten Hieb zurück. Stufe und Ladungen bleiben. Das Finale ist geschützt; der Schaden trifft sie normal.
  - **Anzeige:** Die Ladepunkte stehen in der Auto-Hit-Leiste zwischen den Combos, ein Punkt je Ladung, von links gefüllt: zwei vor Combo 2 (Ladung 1 und 2), einer vor dem Finale (Ladung 3) ([[Godot-Fassung|UI, HUD & Menüs]]). ~~drei vor dem Finale~~ ersetzt am 10.12.2026 abends (Spieltest: „einer je Ladung“; sie hat höchstens drei Ladungen).
  - **Talente:** Die Ladungen gehören zu den Combos.
    - Der dritte große Knoten „Ladung“ gibt den Schwertkreisen sein Element; Rang 2: Schwertkreise +50 %.
    - Der vierte „Finale“ bringt die Hits 7–9; Rang 2: Rundumschnitt +50 %.
    - Die Samurai hat keine Entladung und keine makellosen Ladungen mehr.
  - **Bilder:** Bis zur Lieferung von Codex (Auftrag `FirstGame_ArtPack/characters/AUFTRAG_CODEX_SAMURAI_COMBOS_2026-12.md`) leiht das Spiel die Posen der schweren Hiebe:
    - Hit 4: Doppelschnitt; Hit 5 und 8: Kreuzschnitt; Hit 6: Fächersturm; Hit 7: Iai; Hit 9: Mondsichel.
    - Die Schwertkreise sind die Druckwelle von Hit 9.
    - Das Leuchten der Klinge ist ihr Glanz mit wachsendem Licht.
  - **Ersetzt:** die Hit-Folge „1 bis zum höchsten Hit“, Abklingzeit 96 und Schaden 56, die Entladung „Iai-Schnitt“ und die Makellos-Formen der Samurai (unten, [[DECISIONS]]).

### Auto-Hits 1–9 und Entladungen aller Klassen (Nutzerauftrag 02.12.2026, Ausarbeitung des Agenten)
Nutzer: „Für alle Auto-Hits und die großen Kombo-Dinger coole eigene Animationen, und die sollen alle so 3D aussehen, ob das ein Ball ist beim Kettenball mit Stacheln oder beim Arkanisten Orbs oder Sachen, die durchschießen, auch so kleine Tornados, nur seitlich … bei allen, auch Samurai.“ Der Agent arbeitet die Attacken aus, Codex zeichnet Posen und Effekte (Auftrag `FirstGame_ArtPack/vfx/AUFTRAG_CODEX_ATTACKEN_2026-12.md`). Mechanik und Werte setzt der Agent beim Einbau; Zahlen unten sind Richtwerte.

**Regeln für das Aussehen (gelten für jede Attacke)**
- **Tiefe statt Fläche:** ferne Lage (klein, dunkel, langsam), leuchtender Kern, nahe Lage (groß, hell, kurze Spuren); Dinge in der Luft haben einen Schatten am Boden, der ihre Höhe zeigt; Kreise am Boden sind perspektivische Ellipsen; Bögen und Wirbel sind vorn heller als hinten.
- **Körper mit Volumen:** ein Ball ist eine Kugel mit Glanzlicht und Stacheln, die das Licht fangen; ein Orb hat Kern, Hof und Funkenschweif; ein Pfeil fliegt im flachen Bogen über seinem Schatten.
- **Liegende Tornados:** Windwirbel laufen auch waagerecht, als Spirale um eine Flugbahn (um einen Pfeil, entlang einer Kette, als rollender Wirbel über den Boden).
- **Lesbarkeit (G5):** eigene Effekte bleiben unter den Bossgefahren und decken keine Warnung zu; die Treffer-Pose ist klar erkennbar.
- **Element:** Hat der große Knoten des Hits ein Element (Feuer, Eis, Blitz), trägt der Effekt dessen Farbe und dessen Zusatz (Glut, Frost, Funkenbögen), die Form bleibt.
- **Seit 09.12.2026 (Nutzer):** Die Auto-Hits aller Klassen werden so schlicht wie die schweren Hiebe der Samurai und ohne Element farblos ([[Fähigkeiten, VFX & Audio]] „Auto-Hits aller Klassen schlicht“). Die Tabellen unten bleiben als Beschreibung, was jeder Hit tut; ihre Spalte „Aussehen“ gilt nur noch als Richtung für die Form, nicht für Fülle und Farbe.

**Stand des Einbaus (03.12.2026):** Die Bögen von Codex sind im Spiel: Posen der Hits 1–9 für Held und Arkanistin, 7–9 für Waldläufer und Samurai ([[Godot-Fassung|Charaktergrafik]]); Effekte aller Hits, der Entladungen und der Makellos-Formen als Bögen mit Element-Zeilen, die das Spiel in jede Angriffsrichtung dreht ([[Godot-Fassung|Klassen & Startwaffen]]). Nicht eingebaut, weil der Bogen keinen transparenten Hintergrund hat oder andere Figuren zeigt: Effekte Arkanistin Hit 9, Waldläufer Hit 4 und Entladung, Samurai Makellos; Posen Arkanistin Hit 5 und 9 (Entwurf 2), die Übersichten „Entladung/Makellos“ und die Sammelübersichten Hits 1–6 von Waldläufer und Samurai. Der Fuchs hat keine eigenen Posen je Hit (Sprung und Schweifgeste vertreten sie). Die Effekte sind gemalt (keine Pixelkunst) und stehen als Kunstpixel von 2 × 2 Weltpixeln im Bild ([[Visuelles Leitbild & Animation]] 7.3).

**Held mit Morgenstern (`Sword`, ersetzt den Schwertmeister)** – schwer, Reichweite über die Kette, Einschläge im Boden. *Ersetzt am 08.12.2026 durch „Held mit Morgenstern, neu“ (Abschnitt 3, Held); Tabelle, Entladung und Makellos unten gelten im Spiel nur noch bis zu dessen Bau.*

| Hit | Name | Was passiert | Aussehen |
|---|---|---|---|
| 1 | Schwung | Halbkreis vor ihm, Reichweite 110 | der Ball zieht eine Schmierspur, die Kettenglieder blitzen |
| 2 | Rückschwung | dieselbe Bahn zurück, etwas weiter | Funken, wo die Stacheln treffen |
| 3 | Überkopfschlag | der Ball kracht 120 px vor ihm in den Boden | hoher Bogen, wachsender Schatten, kleiner Krater, Erdbrocken springen hoch, Staubring |
| 4 | Kettenwirbel | der Ball kreist einmal ganz um ihn (Radius 130) | Kreisbahn als schräge Ellipse aus Luftschlieren, vorn hell, hinten dunkel |
| 5 | Kettenwurf | der Ball fliegt 260 px geradeaus, durchschlägt die Linie und kommt zurück | Kette als gespannte Linie mit Perspektive, ein liegender Wirbel folgt dem Ball |
| 6 | Sprungschlag | er springt, landet mit beiden Händen: Erdwelle Radius 150, Gegner taumeln | Schatten bleibt am Boden, Erdwelle wie beim Drachen |
| 7 | Doppelwirbel | zwei Kreise, die Kette wächst von 90 auf 170 px | der zweite Kreis trägt einen liegenden Tornado auf der Kreisbahn |
| 8 | Kettenpeitsche | die Kette schlägt eine S-Kurve nach vorn (200 px), Knall am Ende | Druckring am Ballende |
| 9 | Himmelsspalter | der glühende Ball reißt einen Riss 300 px nach vorn | Erdspitzen und Glut (oder Element) steigen aus dem Riss, Bild ruckt |

- **Entladung der Ladung „Kettensturm“:** drei schnelle Wirbel in 1 s (Radius 170), leichter Sog. Feuer: ein Feuerring bleibt 3 s. Eis: der Ring friert normale Gegner ein. Blitz: sechs Blitze schlagen um ihn ein.
- **Makellos-Entladung:** ohne Element „Titanenball“ (der Ball wächst zur großen Kugel und rollt 8 s im Kreis um ihn); Feuer „Meteorball“ (er schleudert den Ball in den Himmel, er kommt als Meteor zurück, danach 5 s Lava); Eis „Frostkoloss“ (ein Eisgolem mit Morgenstern kämpft 10 s); Blitz „Donnerkette“ (8 s springt jeder Auto-Hit auf drei weitere Gegner, ein Blitz schlägt in den Ball).

**Arkanistin mit Fuchs (`Mage`)** – Orbs, Glyphen, der Fuchs ist Teil jedes Hits.

| Hit | Name | Was passiert | Aussehen |
|---|---|---|---|
| 1 | Sternenbolzen | Orb auf das nächste Ziel | Kern, Hof, Funkenschweif; kleiner Schatten |
| 2 | Sternensichel | der Fuchs springt im Bogen durch die Reihe, eine Lichtsichel folgt ihm | Nachbilder des Fuchses, die Sichel liegt schräg im Raum |
| 3 | Glyphenkreis | der Fuchs zeichnet mit dem Schwanz einen Kreis unter das Ziel, der als Säule aufsteigt | perspektivische Glyphenellipse, Säule mit Ringen in der Höhe |
| 4 | Sternenorb | ein großer Orb steigt über ihr auf und stürzt auf das Ziel | wachsender Schatten, Einschlag mit Lichtring |
| 5 | Sternenfächer | drei Orbs im Fächer schießen durch alle Gegner | Spuren mit Tiefe, ein liegender Lichtwirbel um jeden Orb |
| 6 | Supernova | ein Stern zieht an, fällt zusammen, explodiert zweimal; der Fuchs heult | Sog-Spirale, dann Ring und Säule |
| 7 | Sternenlanze | ein Lichtspeer durchbohrt eine Linie bis zum Bildrand | Speer mit Kern, Ringe entlang der Bahn |
| 8 | Doppelnova | sie und der Fuchs zünden je eine Nova an zwei Zielen | zwei Ringe, die sich überlagern |
| 9 | Kometenfall | der Fuchs ruft einen Kometen, der schräg aus dem Himmel einschlägt | Schweif mit Lagen, wachsender Schatten, großer Einschlag |

- **Entladung „Arkane Welle“:** ein Ring läuft nach außen, der Fuchs dreht sich in der Mitte. Feuer: der Ring brennt nach. Eis: Frostring, Gefrorene zerspringen. Blitz: ein Kugelblitz kreist 3 s.
- **Makellos:** ohne Element „Sternenstrahl“ (6 s Strahl auf das stärkste Ziel); Feuer „Drachenatem“ (10 s Feuerstrahl wie der des Drachen, schwenkt durch den dichtesten Pulk); Eis „Frostsphäre“ (alles im großen Kreis friert 3 s ein, dann zerspringt es; Bosse nicht); Blitz „Gewitterkrone“ (8 s Blitze nacheinander auf alles im Bild). Der Fuchs leuchtet die ganze Zeit in der Elementfarbe.

**Waldläufer (`Ranger`)** – Pfeile mit Flugbahn, Wind.

| Hit | Name | Was passiert | Aussehen |
|---|---|---|---|
| 1 | Pfeil | ein Pfeil | flacher Bogen über seinem Schatten |
| 2 | Dreierschuss | drei Pfeile eng | Windschlieren an der Sehne |
| 3 | Fünferfächer | fünf Pfeile | Fächer mit Tiefe |
| 4 | Pfeilhagel | Pfeile regnen auf das Ziel | erst die Schatten, dann die Pfeile von oben |
| 5 | Siebenerfächer | sieben Pfeile weit | Windstoß an der Sehne |
| 6 | Sturmhagel | großer Hagel mit Wellen | Pfeile kommen aus verschiedenen Höhen |
| 7 | Durchschuss | ein Pfeil durchbohrt alles in der Linie | ein liegender Tornado windet sich um den Schaft |
| 8 | Neunerfächer | neun Pfeile im Halbkreis | jeder mit eigener Spur, vorne heller |
| 9 | Sternenpfeil | ein Pfeil steigt auf, zerbirst oben, Splitter regnen | Aufstieg mit Spirale, Splitter mit Schatten |

- **Entladung „Pfeilregen“** auf die dichteste Gruppe. Feuer: der Boden brennt. Eis: ein Eisfeld bleibt. Blitz: die Pfeile verketten.
- **Makellos:** ohne Element „Falke“ (Begleiter 10 s, stößt auf Ziele); Feuer „Phönix“ (fliegt 10 s Kreise und brennt alles darunter); Eis „Frostwolf“ (kämpft 10 s, Bisse verlangsamen); Blitz „Sturmadler“ (10 s Blitze aus der Luft).

**Samurai (`Samurai`)** – lange Schnitte, Präzision. Seit 07.12.2026 ist jeder Hit ein schwerer Hieb mit eigener Pose und dem Band „Druckkamm“ (oben „Schwere Hiebe“); die Spalte „Aussehen“ beschreibt den Stand davor, die Bänder von Codex ersetzen sie. *Seit 08.12.2026 gelten für die Hits 4–9 die drei Combos (Abschnitt 3, Samurai): 4 Wirbel, 5 Gegenwirbel, 6 Sturmwirbel, 7 Blitzhieb, 8 Kreuzhieb, 9 Mondkreis. Die Zeilen 4–9, die Entladung und Makellos unten sind ersetzt.*

| Hit | Name | Was passiert | Aussehen |
|---|---|---|---|
| 1 | Schnitt | langer Schnitt | Klingenspur mit Tiefe |
| 2 | Stich | gerader Stich | Lichtlanze |
| 3 | Fächer | breiter Fächer, Abschluss | drei versetzte Bögen |
| 4 | Doppelschnitt | zwei Schnitte, hin und zurück | zwei Klingenspuren kreuzen sich im Raum |
| 5 | Durchstoß | sehr langer Stich | Spirale um die Lanze, Knall an der Spitze |
| 6 | Fächersturm | Schnitt, dann eine Druckwelle, Abschluss | Krone aus fünf Klingen fliegt aus |
| 7 | Iai | Schnitt aus der Scheide: ein Bild Stillstand, dann eine Linie bis zum Bildrand; Gegner zerfallen kurz danach | Linie mit Lichtkante, Staub in der Höhe |
| 8 | Kreuzschnitt | zwei Schnitte als X | Klingen in zwei Höhen, Funken im Schnittpunkt |
| 9 | Mondsichel | Halbmondschnitt fast rundum, dann eine Druckwelle, Abschluss | schräg stehende Welle mit drei Lagen, Schatten am Boden |

- ~~**Entladung „Iai-Schnitt“** quer durchs Bild in Blickrichtung. Feuer: die Linie brennt 2 s. Eis: die Linie friert. Blitz: ein zweiter Schnitt kreuzt den ersten.~~ Ersetzt am 08.12.2026 durch das Finale.
- ~~**Makellos:** ohne Element „Schattenklon“ (kämpft 10 s mit ihren Auto-Hits); Feuer „Flammenklon“ (wie der Schattenklon, explodiert am Ende); Eis „Zeitstillstand“ (2 s steht alles still, Bosse nicht, dann treffen alle Schnitte auf einmal); Blitz „Blitzschritt“ (sie springt durch acht Ziele und ist dabei unverwundbar).~~ Ersetzt am 08.12.2026 durch das Finale.

### Neue Charaktermodelle (Nutzeraufträge 28. und 29.11.)
- **Urteil des Nutzers (28.11.):** Die alten Figuren sahen schlecht aus und lagen unter dem Niveau der Gegner; sie werden komplett neu gestaltet.
- **Stand 29.11. (Nutzerauftrag):** Die Lieferung von Codex (`FirstGame_ArtPack/characters/entwuerfe_2026-11/`, alle Zustände in acht Richtungen) ist eingebaut, die alten Figuren und die Standbild-Vorschau vom 28.11. sind entfernt ([[Godot-Fassung|Charaktergrafik]]).
  - **Acht Richtungen**, davon fünf gezeichnet (unten, unten links, links, oben links, oben), die rechten gespiegelt. Damit ist die Frage „vier oder acht“ entschieden.
  - **Die Figur der Bewegungsbögen** (größerer Kopf, Chibi-Proportion) ist die Spielfigur; der schlankere Drehbogen vom 28.11. ist nicht mehr im Spiel, weil es zu ihm keine Animationen gibt.
  - **Standhöhe 80 px**, ein Maßstab für alle Bilder einer Klasse; der Import gleicht den von Bild zu Bild wechselnden Maßstab der Lieferung aus.
- **Für künftige Lieferungen** (aus der Prüfung vom 29.11.): jedes Bild im selben Maßstab wie das Standbild abgeben (nicht einzeln auf die Zelle vergrößern), eine Palette für alle Richtungen, Figur am Körper ausrichten (nicht an der Umrissmitte).
- **Ausweichstufen** (Rückschritt, Phasendash, Phasenlauf; `bewegungsstufen/`): nur Bildentwürfe im ArtPack, nicht im Spiel. Mechanik offen (Nutzerentscheidung 29.11.).

### Zahlen von Held und Waldläufer (aus der GameMaker-Fassung, gesichert 24.12.2026)
In Godot sind beide Klassen nicht gebaut. Letzter Stand mit GameMaker: Commit `281da458b` (`git show 281da458b:scripts/class_weapons/class_weapons.gml`, `gameplay`, `master_combat`, `combo_charges`, `talents`).

| | Leben | Tempo | Kraft | Waffe | Schaden | Kraftanteil | Abklingzeit (Schritte, 60 je s) | Reichweite |
|---|---|---|---|---|---|---|---|---|
| Held | 120 | 3,2 | 2 | Schwert | 25 | 1,5 | 44 | 116 |
| Waldläufer | 95 | 4,2 | 1 | Waldbogen, Pfeiltempo 16 | 11 | 0,5 | 18 | 580 |

- **Hits des Waldläufers** (Faktor je Pfeil oder Welle): 1 ×1; 2 drei Pfeile ×0,75; 3 fünf ×0,65; 4 Hagel ×1, Radius 125, 5 Wellen; 5 sieben ×0,65; 6 Hagel ×1, Radius 150, 7 Wellen; 7 drei ×1,8; 8 neun ×0,6; 9 Hagel ×1,3, Radius 190, 9 Wellen.
- **Talente Held** (je Rang, Ränge): Klingenschärfe +6 % Schaden (3), Weiter Schwung +6 % Reichweite (3), Kampfrhythmus +4 % Tempo (3), Eiserne Haltung +0,5 Rüstung (2).
- **Talente Waldläufer:** Scharfe Spitzen +8 % Schaden (3), Schnelle Sehne +4 % Tempo (3), Falkenauge +10 % Reichweite (2), Jägerinstinkt +3 % Lauftempo (3), Präzision +3 % kritisch (3).

## 4. Offene Entscheidungen
1. ~~Klassennamen~~: entschieden am 25.11.: Schwertmeister, Arkanistin, Waldläufer (im Spiel umgesetzt).
2. **Waffenfortschritt:** Die Karten vom 25.11. sind seit 28.11. entfernt. Neues System bestätigt 30.11.: je Endboss ein Fund, der den Auto-Hit erweitert; Einzelheiten offen.
3. ~~Umhang-Slot / neue Ausrüstungsplätze~~: entfällt am 26.11. abends. Umhänge gehören zur Figur, Rüstung ist unsichtbar ([[Visuelles Leitbild & Animation]] 5.5a).
