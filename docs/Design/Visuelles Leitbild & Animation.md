---
tags: [design, verbindlich, grafik, animation, referenz]
updated: 2026-12-26
status: verbindlich (Fachgebiet Art Direction, Darstellung, Animationsqualität)
---
# Visuelles Leitbild & Animation

Rang 2 unter [[Leitbild]]. Die Technik (wie es gebaut wird) steht in [[Technische Architektur]], die Effekte stehen in [[Fähigkeiten, VFX & Audio]].

## 0. Was heute gilt (Stand 24.12.2026)

Dieses Dokument ist in Schichten gewachsen. Gültig sind:
- **Figuren:** 4.7 (gemalt, für immer 2D, wie die Standardtafel; über das Aussehen entscheidet der Nutzer an Bildtafeln).
- **Welt:** 4.3 und die Weltregel 4.3a (Maßstab ist die goldene Stadt).
- **Bossfähigkeiten in 3D:** 4.6. **Effekte:** [[Fähigkeiten, VFX & Audio]] 3 „Wucht ohne Fülle“ und „Gestalt vor Licht“.
- **Oberfläche, Symbole, Schrift:** Abschnitt 2 (Schiefer und Metall, gemalte Zauberbilder, „Leuchtlinien“).
- **Wer gestaltet:** Claude, kein Codex (`AGENTS.md` „Wer gestaltet“, Nutzer 24.12.2026).

**Nur noch Geschichte:** 3, 3a, 4.1, 4.2, 4.4, 4.5, 6, 7 und das Stilregelwerk 8 in seiner Pixelfassung; daraus gelten in Godot nur die Farben der Elemente und der Gedanke der drei Ebenen weiter. Das Spiel ist kein Pixel-Art-Spiel mehr (Nutzer 24.12.2026, [[Leitbild]] 2).

## 1. Das Problem und das Ziel

**Ist (Nutzerbeobachtung 25.11., durch das Audit bestätigt):**
- Figuren, Gegner und Fähigkeiten wirken wie statische Sprite-Blöcke, die je nach Aktion ausgetauscht werden.
- Sie bewegen sich, wirken aber nicht wie lebendige, zusammenhängende Körper.
- Es fehlt eine gemeinsame visuelle Identität. Assets wirken wie unabhängig voneinander erzeugt.

**Soll:**
- Die Bewegungsqualität, Körperlichkeit und räumliche Glaubwürdigkeit eines animierten 3D-Modells, in hochwertiger 2D/2.5D-Pixel-Art.
- ~~Echte 3D-Modelle sind dafür nicht nötig.~~ Ersetzt am 05.12.2026 (Nutzer): ~~Figuren, Gegner, Bosse,~~ Effekte ~~und UI~~ bleiben Pixel-Art (Figuren, Gegner und Bosse seit 21.12.2026 in Bildschirmauflösung im Pixel-Look, Abschnitt 4.6; die Oberfläche seit 18.12.2026 nicht mehr zwingend, K75; Effekte seit 20.12.2026 nicht mehr: weiche, leuchtende Partikel und Licht, K81, [[Fähigkeiten, VFX & Audio]] 3 „Wucht ohne Fülle“), die **Welt** eines Levels wird echtes 3D (zuerst Level 2, Abschnitt 4.3). Entscheidend bleibt das wahrgenommene Ergebnis.
- Die Lösung besteht **nicht** darin, nur immer mehr Sprites zu produzieren. Sie besteht aus einer Architektur, die alle visuellen Bausteine verbindet.

> ~~Das Ziel ist nicht mehr Pixel-Art, sondern besser inszenierte, lebendige und kohärente Pixel-Art.~~ **Ersetzt (Nutzer 24.12.2026): kein Pixel-Art-Spiel mehr. Ziel sind gemalte 2D-Figuren aus einem Guss in 3D-Welten, die überraschen (Abschnitt 0).**

## 2. Art Direction (gesammelte, weiter gültige Regeln)

- **Quellen:** Nur das FirstGame-ArtPack und daraus abgeleitete eigene Grafik (Auftrag 22.11.).
  - Keine alten Projektgrafiken als Ersatz, kein Mischbetrieb im aktiven Spiel.
  - Konzeptbilder sind keine fertigen Spritesheets.
- **Aktuelle Grafikreferenzen (Nutzer 10.12.2026):** ausschließlich moderne Spiele; die bisherige Bindung an das Masterbild des Schwertkämpfers ist ersetzt (Abschnitt 2a).
  - Weitere Referenzen: Konzepttafeln in `FirstGame_ArtPack/references/` (Zaubermeisterin, Waldläufer, Drachenangriffe, Hexen, Behemoth).
- **Stil:**
  - hochwertige, detailreiche Fantasy-Grafik nach zeitgenössischen Qualitätsreferenzen (Abschnitt 2a); ~~für die Produktion gilt weiterhin das Pixelraster mit den dort genannten Ausnahmen~~ (kein Pixelraster mehr, Abschnitt 0);
  - ~~dunkle Welt, die von Magie und Angriffen beleuchtet wird;~~ seit 24.12.2026 (Weltregel 4.3a, Lesart von Claude): Jede Welt hat ihre eigene Lichtstimmung, auch hell wie die goldene Stadt; Figuren und Gefahren heben sich überall vom Boden ab;
  - deutliche Charakter- und Objektschatten.
- **Ein Guss:**
  - einheitliche Pixelgröße (Abschnitt 4), konsistente Konturen, saubere Transparenz;
  - stimmige Paletten, gleichmäßige Schattierung, einheitliche Lichtrichtung (oben links);
  - passende Größenverhältnisse, klare Silhouetten, vergleichbare Detail- und Animationstiefe.
- **Kanten:**
  - keine pauschale Weichzeichnung, keine verschwommen hochskalierten Sprites;
  - keine farbigen Ränder durch falsche Alpha-Behandlung (Auftrag 23.11.).
- **Größe:**
  - Bosse sind sofort als Bosse erkennbar.
  - Sehr große Hauptbosse dürfen etwa ein Viertel des Bildes einnehmen.
  - Kleine Sprites werden **nicht** einfach hochskaliert (Auftrag 22.11.).
- ~~**Bestehendes bewahren:** Das Drachenmodell und die ArtPack-Originale werden nicht verändert. Erweitert wird nur.~~ Ersetzt am 03.12.2026 (Nutzer, K46, [[Leitbild]] G14): Drache und Originale sind nicht mehr geschützt; was nicht mehr gebraucht wird, darf weg.
- **Oberfläche (Nutzer 26.12.2026, Plan samt Bildern freigegeben, Film von Weltkarte, Kartenwahl, Kampf und Pause abgenommen, Klick „Passt so“; ersetzt den Stil der K75-Wahl vom 18.12.2026: HUD nach B, Menüs flach nach C):** Eine Gestaltung für alles, Maßstab ein Titel wie Path of Exile 2 (Qualität, Lesbarkeit, Aufbau; kein Aussehen kopieren).
  - **Material:** dunkler Schiefer in einem Rahmen aus gegossenem Metall mit Ecken und einem Stein in der Mitte, Gold `#e3bd72` als einzige Akzentfarbe, dazu die Farben der Elemente. Dahinter liegt das gemalte Bild der Welt, unscharf und dunkel. Gold gefüllt ist nur, was gewählt ist oder als Nächstes gedrückt werden soll.
  - **Platz:** Ein Fenster nutzt den ganzen Bildschirm in drei Spalten; keine Kästen in Kästen, keine doppelten Überschriften. Zahlen stehen rechtsbündig in Spalten, eine Einheit nur einmal.
  - **Bilder statt Symbole, wo Platz ist:** Jeder Zauber hat ein gemaltes Bild (Nutzer, „gemalt 1“); es steht auf der Karte, im Reiter Zauber und in Auswahlfenstern. Klein und im Kampf bleiben die „Leuchtlinien“. Runen sind geschliffene Steine in Metallfassungen, leere Fassungen sind sichtbar leer.
  - **Texte:** ein kurzer Satz je Zauber, Rune, Reaktion und Talent: was passiert, nicht wie es sich anfühlt. Begriffe, die mehr bedeuten (Verbrannt, Schild, Reaktionen), sind Schlüsselwörter: unterstrichen, der Zeiger darauf öffnet ein Fenster mit der Regel. Keine Erklärung auf der Fläche, die nur beim ersten Mal hilft. Echte Umlaute, Komma in Zahlen.
  - **Zeiger zeigt Folgen:** Liegt er auf einer Karte mit einem neuen Zauber, leuchtet unten der Platz, in den er kommt, mit dem Zauber darin. Namen der Reaktionen stehen erst an der Verbindung, auf der der Zeiger liegt.
  - **Farbe der Werte:** besser grün, schlechter orange, gleich grau, immer nach der Wirkung für den Spieler.
  - **Pause:** eine Leiste oben mit Held, Zauber, Talente, Karte, Chronik und Einstellungen; links Zeit und Ort, rechts „Esc Weiterspielen“. Was einen Lauf beendet, steht nur in den Einstellungen und fragt nach.
  - **Zeichenfläche:** gestaltet in Bildpunkten einer Fläche von 1920×1080, die auf das Spielbild gelegt wird (bei 1080p ein Punkt = ein Bildpunkt); Formen und Schrift bleiben bei jeder Fenstergröße scharf, kein Pixelraster.
  - Entwürfe zur Wahl: `tests/tools/ui/k75_concepts/`, Bilder in `FirstGame_ArtPack/ui/konzepte_k75_2026-12-18/` (alte Wahl).
  - **Tasten (Nutzer 26.12.2026, Klick „Ganz weg“):** Im Kampfbild stehen keine Tastenhinweise. Die Übersicht der Tasten steht in den Einstellungen, in der Pause und im Titel.
  - **Umrisskarte (Nutzer 26.12.2026):** Eine große Karte als eigenes Fenster gibt es nicht. Tab legt wie in Path of Exile oder Diablo den Umriss der Karte über das Spiel, das weiterläuft. Zu sehen ist nur, was man erkundet hat; der Rest ist Nebel, der beim Erkunden weicht. Jeder Ort hat ein klar erkennbares Zeichen, und es ändert sich deutlich, wenn er erledigt ist. Den Ausgang zur nächsten Karte muss niemand suchen: Der Lauf springt selbst in die Bosshalle, und steht danach das Portal offen, zeigt die Karte aus jedem Feld den Weg zu ihm ([[Kampf & Begegnungen]] 10). Links auf der Karte steht der Schadensmesser, im Spiel nicht mehr (Nutzer 26.12.2026). Karte und Zeichen abgenommen (Klick, 26.12.2026). Umsetzung: Claude ([[Oberfläche]]).
- ~~**Menüs (seit 29.11., Stil von Codex)**~~ ersetzt durch K75 (Wahl 18.12.2026, Umbau in Paketen; bis ein Menü umgebaut ist, zeigt es noch den alten Stil): helle Elfenbeinkarten im dunkelblauen Rahmen, blaue Auswahlflächen, zurückhaltende Goldkanten (`FirstGame_ArtPack/ui/menu_style_tests_2026-11/`, `scripts/menu_v3`).
- **Symbole der Fähigkeiten: „Leuchtlinien“ (Nutzer 22.12.2026, gewählt aus drei Stilproben A Leuchtlinien, B Gemalt, C Gegenlicht):** leuchtende Linien mit hellem Kern und weichem Schein in der Farbe des Elements auf fast schwarzem Grund. Gilt für alle aktiven und passiven Fähigkeiten der Godot-Fassung.
  - Jede Fähigkeit hat ihr eigenes Motiv; es zeigt, was sie tut, nicht nur ihre Form in anderer Farbe.
  - Ein Symbol trägt eine Farbe: die Rampe seines Elements, Stahl ohne Element. Für dünne Linien sind drei Rampen verschoben, damit Nachbarn sich trennen: Eis nach Türkis, Blitz nach Blauviolett, Erde nach mattem Braun. Ausnahmen: Schädel (Gegner) in Knochenweiß, Herzen (Heilung) und die drei Fähigkeiten ohne Form in Rot.
  - Aktive füllen das Quadrat, passive sitzen in einem leuchtenden Ring (Claude: an der Form zu unterscheiden, ohne Text).
  - **Talente und Ausrüstung im selben Stil (Nutzer 22.12.2026):** ohne eigenen Grund, weil sie in den Kreisen des Netzes und den Feldern des Inventars stehen. Jedes benannte Talent und jede Klassenstufe hat ein eigenes Motiv in der Farbe seines Bereichs (Kampf rot, Magie blau, Überleben grün, Bewegung gelb; Samurai Stahl, Arkanistin violett); Ausrüstung leuchtet in der Farbe ihrer Seltenheit.
  - Lesbar von 30 bis 128 Punkten; keine Linie feiner als in den Bauteilen vorgesehen.
- Weiter gültig aus dem alten Menüstil: Talentknoten als leere Orbs, Symbole erst bei Auswahl; unentdeckte Elemente farblos mit Fragezeichen.
- **Schrift (seit 18.12.2026, neu verteilt 26.12.2026):** freie Schriften unter der SIL Open Font License (`godot/assets/fonts`, Lizenztexte daneben): **Cinzel** für Namen und Titel, **Barlow** für Text und Werte, **Barlow Condensed** für Reiter, Knöpfe und Abschnitte, **Alegreya** kursiv nur für Sätze der Geschichte. Kleinste Größe 15. Die Schrift in der Welt (Schadenszahlen) bleibt die eigene Weltschrift. Texte stehen im Code weiter mit ae/oe/ue; die Anzeige setzt die Umlaute.
- ~~**Schrift (Soll seit 07.12.2026, Agent nach der freien Hand des Nutzers, Paket F)**~~ ersetzt durch K75 (18.12.2026; gilt nur noch für Menüs, die noch nicht umgebaut sind): eine Pixelschrift für alle Menüs, Hinweise und das HUD, wie in den Entwürfen von Codex:
  - drei Größen, immer 1:1 gezeichnet und nie krumm skaliert;
  - klein (Großbuchstaben 7 px) für Hinweise, Legenden und Nebenwerte;
  - normal (9 px), als normaler Schnitt für Fließtext und als fetter für Überschriften, Knöpfe, Reiter und wichtige Werte;
  - Titel (18 px) für Fenstertitel und große Zahlen; das Logo als ganzes Vielfaches des Titels.
  - Text sitzt auf ganzen Pixeln. Die Schrift ist Pixel Operator (CC0). Die Schrift in der Welt (Schadenszahlen) bleibt die eigene Weltschrift.
- **Talentbaum-Ausnahme (Nutzerwahl 01.12.2026):** Für die Baumfläche gilt die dunkle, sternkartenartige Gestaltung mit feinen Verbindungen aus dem gewählten Konzept; der äußere Menürahmen bleibt im bestehenden Menüstil. Details und Editor-Anforderungen: [[Progression & Builds#Oberfläche]].

## 2a. Moderne Grafikreferenzen und Stilversuche (Nutzer 10.12.2026)
- **Referenzgrundsatz:** Neue grafische Ausarbeitung orientiert sich ausschließlich an modernen Spielen, auch bei Details, Materialflächen, Silhouetten und Schattierung. Alte Konsolenästhetik und das bisherige Masterbild sind keine verbindlichen Gestaltungsvorlagen mehr. Die historischen Analysen weiter unten dokumentieren technische Beobachtungen, keine aktuelle Grafikrichtung.
- **Bestätigter Versuch für vier Spielfiguren:** Je drei alternative Erscheinungen: A moderne Pixel-Art, B grafisch gezeichnet, C malerisch und körperhaft. B und C sind für diese Konzepte ausdrücklich ohne Pixelraster erlaubt. **Auswahl 10.12.2026:** Die zusätzlichen Optiken von Held, Waldläufer und Samurai werden nach C malerisch-körperhaft ohne erzwungenes Pixelraster ausgearbeitet; Arkanistin mit Fuchs nach A in moderner Pixel-Art. **Seit 19.12.2026 (Nutzer: im Spiel zu verpixelt, K77):** Arkanistin A und Fuchs werden aus ihren gezeichneten Quellbildern in voller Auflösung gewonnen und wie die Optiken C mit 2 Bildpixeln je Spieleinheit gefiltert gezeichnet; dieselben Posen und Farben der Entwürfe, im Spiel kein Pixelraster mehr. Diese Ausnahme gilt auch für die späteren gerichteten Animationsbögen dieser Zusatzoptiken; keine globale Umstellung der übrigen Produktionsgrafik. Klassenumfang und konkrete Entwürfe: [[Klassen]] 2 „Zweites wählbares Aussehen“.
- **3D-Studie (Nutzer 19.12.2026).** Für die Sternengärtnerin mit Fuchs aus K65, Optik A, eine eigenständige 3D-Fassung erproben. Beim Gehen und Laufen soll der belastete Fuß am Aufsetzpunkt bleiben. Diese Studie hat kein Pixelraster. Die Vorgaben für die Spielfiguren im Spiel bleiben bestehen. → [[Heldin & Klassen]]
- **Zeitgenössische technische Qualitätsreferenzen:** [Sea of Stars](https://sabotagestudio.com/presskits/sea-of-stars/) (2023: Pixelcluster und dynamisches Licht), [Hades II](https://www.supergiantgames.com/games/hades-ii/) (grafische Silhouetten und Schattenmassen), [No Rest for the Wicked](https://norestforthewicked.com/news/introducing-no-rest-for-the-wicked) (malerische Materialien und Volumen). Keine fremden Figuren oder Assets übernehmen; die FirstGame-Entwürfe sind eigenständig.
- **Vergleichbarkeit:** Jede Tafel zeigt dieselbe alternative Figur im Stand und Angriff, vergrößert und in einer schematischen Größenstudie. Kleidung, Proportionen und Waffe müssen innerhalb einer Fassung zusammenpassen. Erst nach Nutzerwahl folgen produktionsfähige gerichtete Animationen, Import und Prüfung im Spiel.

## 3a. Historische Analyse Angriffsaufbau und Telegraphing (26.11., technische Beobachtungen)
- **Quelle:** <https://www.youtube.com/watch?v=AbYWv1KrQwg>, Sequenz 03:43–03:58, besonders 03:56 (<https://www.youtube.com/watch?v=AbYWv1KrQwg&t=223s>). Es ist der Endkampf gegen Dark Gaia in Terranigma.
- **Zweck:** nur Aufbau, Formsprache und Timing von Angriffsankündigungen, keine Assets, Designs oder Musik.
- **Methode (ehrlich):** wie bei 3.1 die öffentlichen Storyboard-Bilder der Zeitleiste, hier 320×180 mit nur **einem Bild je ca. 4,9 s** (0:03:36, 03:41, 03:46, 03:51, 03:56, 04:01). Kein Download. Zwischenbilder, Partikel und Timing sind damit **nicht** sichtbar.
- **Tatsächlich beobachtet:**
  - 03:41: Der Boss breitet die Flügel mit magenta-gelben Energiestreifen aus.
  - 03:46: Vom Kern des Bosses geht eine große, flache, halbtransparente graue Trapezform über die Arena; dazu eine senkrechte cyanfarbene Energiesäule, und der Arenaboden hellt auf.
  - 03:51: Die Form ist auf ein schmaleres Dreieck mit Spitze am Boss **fokussiert**.
  - 03:56–04:01: Einschlag am Spieler (rot-orange).
- **Vermutung (nicht beobachtbar):** Das Zusammenziehen dient als Zeitanzeige und Zielfestlegung.
- **Die Beobachtungen des Nutzers** (Energie sammelt sich, Funken strömen zum Ursprung, Form füllt und verdichtet sich, innere Bewegung, Fokussierung, eindeutige sichere Bereiche, clean) sind die verbindliche Grundlage.
- **Umsetzung:**
  - `vfx_charge` (Sammeln am Ursprung).
  - ~~Füll-Countdown und Verdichtung (`tg_render`).~~ Seit 30.11. entfernt; die Verdichtung leisten die Vorzeichen (`hz_pre_render`).
  - ~~Fokus-Umriss: Ein heller, ungefüllter Umriss läuft von außen auf die echte Kante zusammen (`tg_scaled`).~~ Die getönte Fläche bleibt exakt die Schadensfläche.
  - *Seit 27.11. gilt [[Kampf & Begegnungen]] 5.0 (Die Attacke ist die Warnung):* Füll-Countdown und Fokus-Umriss sind als eigenständige Marker ersetzt; Sammeln, Verdichtung und Elementpartikel bleiben als Vorzeichen der Attacke selbst. Seit 30.11. für alle Gegner umgesetzt.
  - Elementpartikel innerhalb der Form.

## 3. Historische Bewegungsanalyse: Terranigma (keine aktuelle Grafikreferenz)

**Quelle:**
- Video: Terranigma – Release Date Trailer, <https://www.youtube.com/watch?v=TyG0oysLGf4>, 118 s.
- **Besonders relevant:** die Bosssequenz ab 0:37, <https://www.youtube.com/watch?v=TyG0oysLGf4&t=37s>.
- **Weitere Ausschnitte:** 0:27–0:35 Dungeons mit Lichtkegeln und Treppen, 0:45–0:52 Kampf in einem Turm.

**Zweck:** Referenz **nur** für Bewegungsqualität, Animationsarchitektur und das Zusammenspiel von Bewegung, Effekt und Kampf. Kein Vorbild für Artstyle, Figurendesigns, Sprites, Musik oder andere geschützte Inhalte. Nichts davon wird kopiert.

### 3.1 Analysemethode und Grenzen (ehrlich)

- **Verfügbare Werkzeuge:**
  - kein Browser-Werkzeug mit Videowiedergabe;
  - kein `ffmpeg`, kein `yt-dlp`;
  - keine direkte Videoeingabe.
- **Nicht gemacht:** Das Video wurde **nicht heruntergeladen**. Ein Download von YouTube widerspricht den Nutzungsbedingungen und ist keine „rechtmäßig verfügbare Videodatei“ im Sinne des Auftrags.
- **Tatsächlich ausgewertet:**
  - die öffentlichen Storyboard-Vorschaubilder, die YouTube selbst für die Zeitleiste ausliefert;
  - Auflösung 320×180, **ein Bild pro Sekunde**, 118 Bilder;
  - die Sequenz 0:37–0:39 vergrößert nebeneinander.
- **Damit sichtbar:**
  - Silhouetten, Posen im Sekundenabstand;
  - Größenverhältnisse, Bildaufbau, Effektplatzierung;
  - Licht und Farbwirkung.
- **Damit nicht sichtbar:**
  - Zwischenbilder, Timing, Beschleunigung;
  - Vorbereitung, Nachschwung, Haar- und Stoffbewegung im Detail;
  - die Frame-Abfolge einer Animation.
- **Für das Timing** gelten deshalb die Beobachtungen des Nutzers (3.4) als Grundlage.
- **Wenn eine rechtmäßige Videodatei vorliegt**, z. B. eine eigene Aufnahme des Spiels: Frames mit `ffmpeg -ss 37 -t 6 -i <datei> -vf fps=30 frame_%03d.png` extrahieren. Daraus Kontaktbögen und Differenzbilder erstellen und diesen Abschnitt ergänzen.

### 3.2 Tatsächlich beobachtet (Storyboard, 1 Bild/s)

- **0:37–0:39, Bosskampf in einem schmalen Steinkorridor:**
  - Ein großer, insektenartiger, goldfarbener Boss mit dunklem Kopf und vielen Gliedmaßen sitzt am oberen Ende des Korridors.
  - **Er nimmt etwa die halbe Korridorbreite und rund 40 % der Spielfeldhöhe ein.** Die Spielfigur ist etwa ein Achtel so groß.
- **Pose 0:37:** Gliedmaßen seitlich gespreizt, Körper ruhig. Eine helle, bläuliche Spur zwischen Spielfigur und Boss (Angriff der Spielfigur). Schadenszahl am Boss.
- **Pose 0:38:** Die vorderen Gliedmaßen sind waagerecht weit aufgefächert; die Silhouette wird breiter als der Korridor. Der Rumpf bleibt an derselben Stelle.
  - In der Korridormitte liegt ein dunkler ovaler Schatten ohne Figur darüber; die Spielfigur steht weiter oben bei den Klauen des Bosses.
  - Vermutlich ist sie im Sprung, und der Schatten bleibt am Boden zurück.
- **Pose 0:39:** Die Gliedmaßen sind nach vorn unten zusammengeführt und reichen weit in den Korridor hinein. Am unteren Ende, nahe der Spielfigur, steht eine helle Staub- bzw. Einschlagwolke.
- **Daraus ablesbar:**
  - Der **Rumpf ist der ruhende Anker**. Die **Gliedmaßen ändern die Silhouette drastisch**: gespreizt, aufgefächert, nach vorn gestreckt.
  - Der Angriff **überbrückt sichtbar den Raum** zwischen Boss und Spielfigur.
  - Der **Einschlag sitzt am Boden** am Zielort.
  - **Höhe** wird über einen getrennten Bodenschatten vermittelt.
- **Allgemein (0:27–0:52):**
  - Kleine Spielfiguren in großen, dunklen Räumen.
  - Lokales Licht um die Spielfigur (Lichtkegel, Vignette).
  - Kurze Ganzbild-Effekte (Entsättigung, Aufhellen) zur Betonung.
  - Klare Trennung von Spielfeld und Oberfläche.
  - Bossgröße als Hauptmittel der Bedrohung.

### 3.3 Vermutungen (nicht belegt)

- Ob die Gliedmaßen als **getrennt animierte Teile** oder als **ganze Einzelbilder** gezeichnet sind, ist aus 1 Bild/s **nicht** erkennbar. Wir behaupten weder Skelett-Animation noch Sprite-Layering.
- Der konstante Rumpf bei stark wechselnden Gliedmaßen **spricht für** eine teilbasierte Darstellung. Ganze Frames mit festem Rumpf sind aber ebenso möglich.

### 3.4 Beobachtungen des Nutzers (Grundlage für das Timing)

- Beim Sprung ändert sich nicht nur das Sprite; der ganze Körper vermittelt eine zusammenhängende Bewegung. Haare, Kleidung, Haltung und Landung reagieren aufeinander.
- Der Boss holt mit den Armen sichtbar aus. Körperregionen wirken zusammen, die Bewegungen wirken räumlich, der Boss hat wahrgenommene Masse und glaubwürdige Angriffsanimationen.

### 3.5 Ableitungen für FirstGame (Soll)

| Beobachtung | Umsetzung in FirstGame |
|---|---|
| Ruhender Rumpf, stark wechselnde Gliedmaßen | Große Bosse als **artikulierte Körper**: Rumpf als Anker, Gliedmaßen als Teile mit eigener Bewegung, gemeinsam gerendert ([[Technische Architektur]], Rig-System) |
| Angriff überbrückt den Raum | Die Reichweite eines Nahangriffs ist am Körper sichtbar (gestreckte Gliedmaße, Schweifbahn). Die Hitbox folgt dem Körperteil. |
| Einschlag am Boden, Staub | Jeder schwere Treffer hat einen Bodenkontakt-Effekt (Staub, Riss, Lichtpuls) am echten Trefferort |
| Getrennter Bodenschatten bei Höhe | Höhe immer über einen Schatten vermitteln (Spieler, Projektile, Boss im Flug). Ist: teilweise vorhanden |
| Kleine Figur, großer Boss | Bossgrößen nach [[Kampf & Begegnungen]]; Spielerfigur nicht weiter vergrößern |
| Lokales Licht, kurze Ganzbild-Betonung | Vorhandenes Lichtsystem für Fokus nutzen. Ganzbild-Effekte nur sparsam für Schlüsselmomente (Phasenwechsel, Finisher) |

## 4. Pixelraster und Darstellung

### 4.1 Ist (gemessen am 25.11.2026, isolierte Testkopie)

- **Verzerrung (Hauptbefund):** Die Kamera zeigt **800×600** Welteinheiten (4:3). Ausgegeben wird auf **1280×720** (16:9).
  - Die Welt wird also mit **1,6 horizontal und 1,2 vertikal** skaliert, **um 33 % in die Breite gezogen**.
  - Gemessen: Pixelläufe sind horizontal im Mittel 1,32-mal länger als vertikal.
  - Kreise erscheinen als Ellipsen, Pixel sind nicht quadratisch.
  - Ursache: `ObjectPlayer/Create_0.gml` erzeugt eine 800×600-Kamera; die Räume haben 1366×768-Viewports, das Fenster ist 1280×720.
- **Gemischte Pixelgrößen.** Ein Artpixel entspricht je nach Asset unterschiedlich vielen Welteinheiten:

  | Asset | Welteinheiten pro Artpixel | Bildschirmpixel (x × y) bei 1280×720 |
  |---|---|---|
  | Spielerfiguren (96er-Canvas) | 1,65 → **seit 25.11. 1,0** (160er-Canvas) | 2,64 × 1,98 → 1,33 × 1,33 (720p), 2 × 2 (1080p) |
  | Normale Gegner | 1,15–1,65; **seit 25.11. Kreaturen von Sumpf und Ruinen 1,0** (in Zielgröße gerendert) | bis 2,64 × 1,98; Kreaturen 1,33 × 1,33 |
  | Umgebung (Wald, Sumpf, Ruinen) | 1,0 | 1,6 × 1,2 |
  | Bosse (512er-Sprites auf Zielhöhe skaliert) | ca. 0,25–0,8 | uneinheitlich |
  | Zaubereffekte (`spr_v2_fx`, auf Radius gestreckt) | beliebig (Radius·2/208) | beliebig |
  | Feuer- und Eisball | 0,65 | ca. 1,0 × 0,8 |

- **Weitere Ist-Punkte:**
  - **Partikel und viele Zaubereffekte** sind Vektorformen (Linien, Kreise, Dreiecke) mit beliebiger Position. Sie liegen auf keinem Pixelraster.
  - Keine Shader. Texturfilterung aus (außer der weichen Lichtfläche in halber Auflösung). *Seit 26.11. abends gibt es eine Nachbearbeitung mit Shadern auf der Weltebene, siehe Abschnitt 7.*

**Folge:** Das Bild kann trotz guter Einzel-Assets nicht „aus einem Guss“ wirken.

### 4.2 Bisheriges Weltraster

Dieser Abschnitt dokumentiert die bisherige Darstellung der Kampagne. Als Ziel für die Ausgabe gilt seit 15.12.2026 Abschnitt 4.5.

1. **Quadratische Pixel, gleichmäßige Skalierung.** Die Kamera hat dasselbe Seitenverhältnis wie die Ausgabe (16:9).
2. **Ein Weltraster für Sprites.** Für jede Asset-Klasse ist die Pixeldichte festgelegt: ein Artpixel entspricht einer ganzen Zahl von Welteinheiten. Neue Assets werden für diese Dichte gezeichnet, nicht nachträglich gestreckt.
3. **Genau zwei erlaubte Detailebenen** (Hybrid):
   - **Sprite-Raster:** Figuren, Gegner, Bosse, Umgebung, Projektile.
   - ~~**Feinraster:** halbe Artpixel für Effektpartikel, Funken, Blitzverästelungen und Spuren.~~ *Ersetzt 05.12.2026 (Nutzer): Effekte und Teilchen haben dieselbe Pixelgröße wie die Figuren, ein Artpixel ist eine Welteinheit (8.3).*
   - **Weiche Lichtebene** (additives Licht, Glühen, seit 26.11. auch Bloom, Dunst und Tiefenunschärfe am Bildrand, Abschnitt 7) in Ausgabeauflösung. Sie ist kein Pixel-Art-Element und darf weich sein.
4. **Rotation und Skalierung** von Pixel-Art nur:
   - in ganzzahligen Schritten, oder
   - in einem Render-Ziel auf dem Sprite-Raster, sodass das Ergebnis wieder auf dem Raster liegt.
5. **Konkrete Auflösung:** **Vorschlag**; Entscheidung nach A/B-Prototyp, siehe [[Technische Architektur]]–R3.

### 4.3 3D-Welt (seit 05.12.2026, Nutzer)

- **Umfang:** Nur die Welt (Boden, Wände, Säulen, Dekor, Wasser, Himmel) wird 3D. ~~Figuren, Gegner, Bosse und Effekte bleiben Pixel-Art nach 4.2~~ (Figuren, Gegner und Bosse seit 21.12.2026 nach 4.6; die Oberfläche seit 18.12.2026 nicht mehr zwingend, K75; Effekte seit 20.12.2026 nicht mehr, K81). Zuerst der Versunkene Tempel (05.12. als Level 2 „Versunkener Schrein“, seit 06.12.2026 Level 3); ~~der Wald bleibt vorerst 2D~~ seit 06.12.2026 (Nutzer) wird auch Level 1 eine 3D-Welt (nächster Punkt); der 2D-Wald ist seit 09.12.2026 entfernt (Nutzer).
- **Drei 3D-Welten in Akt 1 (Nutzer 06.12.2026):** Level 1 „Verzauberter Wald“, Level 2 „Tempel“ (Arbeitstitel, neu), Level 3 „Versunkener Tempel“ (bisher Level 2). Der Nutzer entscheidet je Welt an einer Stilprobe von Codex.
  - **Wald:** „Du sollst den Wald nicht 1:1 so machen, wie er jetzt ist. Hab kreative Freiheit. Mach Sachen, die cool aussehen, Sachen, die vielleicht noch nicht da sind, dann erstell die.“ Der heutige Pixelwald ist der Ausgangspunkt (Nacht, knorrige Bäume, Ruinen des Tempels, leuchtende Farbakzente); neue Motive und Schauplätze sind erwünscht. Ersetzt die Lesart des Agenten vom selben Tag („derselbe Wald, keine neuen Motive“). Kein Tempelhof im Wald; am Nordrand liegt die Bosslichtung vor dem Tor des Tempels.
  - **Tempel:** offene Höfe und dachlose Hallen, warm, trocken und vom Wald zurückerobert. Die Stilrichtung des warm beleuchteten Haupthofs mit Vogelsiegel wurde am 06.12.2026 vom Nutzer bestätigt. Nach Norden wird es nasser. Dort liegt der Abstieg in den versunkenen Tempel (Bossarena). Dieselbe Baukunst wie die Ruinen im Wald und der versunkene Tempel.
  - **Bestätigte Stilrichtung des Waldes (Nutzer 06.12.2026):** Die Mondpilzruine aus der Stilprobe gibt die Richtung vor. Leuchtende türkise Pilze und warme Laternen fassen die dunklen Wege, mit rotgoldenen Kronen und bewachsenen Tempelruinen als Orientierungspunkten.
  - **Für alle drei galt bis 24.12.2026 (jetzt 4.3a: Höhe fürs Auge, Dächer mit Ausschnitt, auch helle Böden; die Lesbarkeit der Figuren bleibt Pflicht):** begehbarer Boden überall eben; Lesbarkeit der Figuren zuerst (ruhiger, dunkler Kampfboden, Farbe und Leuchten an Rändern und in der Höhe); kein Dach über begehbarer Fläche; Kronen werden ausgeblendet, wo sie den Helden und das Kampffeld verdecken. Offen bis zum Plan des Einbaus: sperrende Stämme, Verbleib des 2D-Waldes ([[Roadmap & Vertical Slice]] K48, K49).
- **Weitere 3D-Welt „Burg Nebelgrat“ (Stilrichtung B, Nutzer 07.12.2026):** Eine begehbare Schieferburg am Fels mit kühlem Außenlicht und warmen Wachräumen. Innenräume, Höfe und Wehrgänge bilden eine zusammenhängende Welt. Die Durchgänge zwischen drinnen und draußen sind auf dem Laufweg in beiden Richtungen begehbar. 24 Ausstattungsgruppen und sechs Bodenmaterialien sind gewählt (siehe [[DECISIONS]]).
  - **Kampagne (Nutzer 08.12.2026):** Level 4, erstes Level von Akt 2. Ohne Stilprobe durchgebaut; der Nutzer urteilt am Ende im Spiel.
  - **Arbeitsteilung, Ausnahme nur hier (Nutzer 08.12.2026):** Codex hat nur die Auswahltafeln geliefert. Claude baut Grundriss, Modelle, Materialien und Einbau selbst. Für alle anderen Welten gilt weiter der Punkt „Arbeitsteilung“ unten.
  - **Grundriss (08.12.2026):** Das Torhaus mit dem Start und dem Außentor liegt im Süden. Westlich liegen Wachstube und Westhof, östlich Versorgungshof und Osthof. In der Mitte liegt der Burghof mit dem Ziehbrunnen. Im Norden liegen Schlafsaal und Lager an der Felswand, dazwischen der Obere Hof vor dem Bergfried; er ist der Bossplatz mit fünf Toren. Ein Wehrgang führt am Ostrand über dem Nebeltal entlang. Grundriss und Draufsicht: `FirstGame_ArtPack/world3d/nebelgrat/grundriss/`.
  - **Innenräume ohne Dach, Südwände niedrig (Nutzer 08.12.2026):** Die Südwand jedes Raums ist eine Brüstung bis 1,1 m mit Durchgängen. Hohe Wände stehen nur im Norden, an den Rändern und zwischen Räumen. Innenräume bekommen statt eines Daches gedämpftes Tageslicht und ein schwaches warmes Grundlicht von Kamin und Laternen (warme Wachräume, 08.12.2026).
  - **Licht:** kühles Tageslicht mit hellem Nebel. Warmes Licht kommt nur von Feuerkörben, Kamin, Fenstern und Laternen; in den Räumen ohne Dach liegt ihr Schein als schwaches Grundlicht über dem ganzen Raum.
- **Vorbild:** die Bilder des Nutzers aus Dragon Quest III HD-2D (überfluteter Schrein, Ruinen mit Laterne, Palasthalle), **nur als Inspiration**: keine Nachbildung von Orten, Formen, Mustern oder Texturen.
- **Look (Nutzerwahl „wie auf den Bildern“):** echte Perspektive mit engem Blickwinkel (vertikal 28°, Neigung 52°), scharfes 3D in voller Ausgabeauflösung, Tiefenunschärfe zum oberen und unteren Bildrand, warmes Punktlicht (Feuer, Laternen, Korallen) gegen kühles Umgebungslicht, Wasser mit Spiegelung und Lichtnetz, leichter Nebel in der Tiefe.
- **Figuren in der 3D-Welt:** aufrecht stehende Bilder (Billboards) mit Abstandsausgleich, sodass ein Artpixel überall auf dem Bild gleich groß ist (G8); Bodeneffekte und Warnflächen liegen auf dem Boden der Welt; Verdeckung durch Säulen und Wände über die Tiefe.
- **Arbeitsteilung (ersetzt am 24.12.2026: Claude baut alles, kein Codex; was folgt, ist Geschichte):** Codex modelliert und texturiert in Blender (Aufträge `FirstGame_ArtPack/world3d/AUFTRAG_CODEX_WELT3D_LEVEL2_2026-12.md` für den Wald `AUFTRAG_CODEX_WELT3D_LEVEL1_2026-12.md`, für den Tempel `AUFTRAG_CODEX_WELT3D_TEMPEL_2026-12.md`), der Nutzer nimmt die Stilprobe ab; Claude baut Renderer, Kamera, Licht, Wasser, Tiefenunschärfe, Grundriss und Einbau ([[Technische Architektur]], [[Welt 3D]]).

### 4.3a Weltregel: jede Welt wie die goldene Stadt (Nutzer 24.12.2026)

**Entschieden (Nutzer 24.12.2026, angeklickt):** Die goldene Stadt (Level 6) ist der Maßstab für alle Welten: „so 'ne Qualität hätte ich ganz gerne überall“, dazu kreative Einfälle, die der Nutzer nicht kennt. Die Regel gilt für alle Welten; Wald, Tempel, Versunkener Tempel und Burg Nebelgrat werden als eigene Aufträge nachgezogen ([[Roadmap & Vertical Slice]] „Weltregel“).

**Jede Welt hat:**
1. **Eine Raumidee, die nur sie hat** (goldene Stadt: die Stadt in der Tiefe unter Öffnungen und Bodenfenstern; Wüste aus Glas: der Wal unter dem Glas).
2. **Drei Tiefenebenen, in denen sich etwas bewegt:** unten, hinten, oben.
3. **Drei Wahrzeichen,** die man von weitem sieht und an denen man sich orientiert.
4. **Einen Wandel über die 30 Minuten** (Dämmerung wird Nacht, ein Sturm zieht auf, die Stadt beginnt zu leuchten).
5. **Eine Antwort auf den Kampf** (Gras biegt sich, Glas reißt, Sand behält Spuren, Lampen schwingen).

**Dafür fallen vier Grenzen (Nutzer 24.12.2026, angeklickt):**
- **Höhe fürs Auge:** Treppen, Terrassen, Dünen, Hügel. Der Kampf rechnet weiter flach ([[Leitbild]] G4, keine Trefferhöhen); nur das Bild bekommt Höhe. Ersetzt „begehbarer Boden überall eben“ (4.3). **Im Wald (Nutzer 25.12.2026: „nur so ein Höhenunterschied, wenn man ins nächste Quadrat von der Map geht, aber nicht die ganze Zeit. Das passt nicht gut mit der Grafik“):** keine Hügel; jedes Quadrat der Karte ist eben, höher oder tiefer geht es nur am Übergang ins nächste. Die Schlucht bleibt. Film per Klick abgenommen (Nutzer 25.12.2026, „Passt so“; gilt für das Gezeigte).
- **Dächer und Höhlen:** Hallen, Höhlen, Bögen und Kronen über dem Weg; um die Heldin bleibt ein Ausschnitt frei (in Godot die Rolle `ueberhang` und `clear_round_her.gdshaderinc`). Ersetzt „kein Dach über begehbarer Fläche“ (4.3). **Keine Äste zwischen Kamera und Boden (Nutzer 25.12.2026 zum Wald: „Das muss weg, egal wie. Ich glaube, das würde immer nerven“):** Ein frei hängendes Blätterdach gibt es nicht, auch nicht mit Ausschnitt, und kein Baum ragt bis an die Kamera. Wurzelbögen über den Durchgängen und hohle Stämme über den Wegen bleiben (Nutzer, Klick 25.12.2026).
- **Eigene Kartenformen:** Statt immer 3 × 3 Felder im Quadrat darf jede Welt ihre Form haben: Ring, Tal, Inselkette, Spirale ([[Karten & Etagen]]).
- **Kamera mit Ausblick:** Die Kamera fährt bei großen Ausblicken kurz zurück; im Kampf bleibt sie wie bisher (Neigung 52°). Beim Auftritt eines Bosses und im Bosskampf bleibt sie auf der Heldin (Nutzer 25.12.2026; [[Kampf & Begegnungen]] 8).

**Es bleibt:** Figuren, Gegner und Gefahren heben sich überall vom Boden ab, auch auf hellem oder gemustertem ([[Kampf & Begegnungen]] 8); die Welt verdeckt die Heldin nie ohne Ausschnitt; Zahlen und Regeln des Kampfs ändern sich nicht.

**Eigene Einfälle (Nutzer 24.12.2026, angeklickt):** Bei Welt- und Bossaufträgen baut Claude zwei bis drei eigene Ideen mit ein, zeigt sie im Film und nennt sie im Bericht; was nicht gefällt, fliegt per Klick wieder raus. Ausnahme von [[Leitbild]] Säule 8.

**Stoff und Luft (Nutzer 25.12.2026: „dass alles benutzt wird und alles verbessert wird“; Einzelheiten Claude; Film der sechs Welten per Klick abgenommen, Nutzer 25.12.2026):** Jedes Material einer Welt hat Relief und eigenen Glanz; ein neues Material ist ohne sein Relief nicht fertig. Über dem Boden zieht dünner Nebel, in dem Licht zu sehen ist; er bleibt unter Kniehöhe und so dünn, dass jede Warnung hindurch lesbar ist. Glas und Wasser spiegeln, was fest auf ihnen steht; Stein, schwebende Zauber und dünne Klingen spiegeln sich nicht (sah wie ein Fehler aus). Gold, Bronze und Eisen behalten ihre gemalte Farbe und glänzen nur leicht. Die Figuren bleiben davon unberührt. Technik: [[Effekte]] „Effekte“, [[Welt 3D]].

**Techniken (Vorschlag von Claude, noch ungenutzt):** Wolkenschatten, die über den Boden ziehen; bewegte Schatten von Feuer und Laternen; Hitzeflimmern; ferne Kulissen, die sich beim Laufen gegeneinander verschieben; Übergänge zwischen Leveln als spielbare Szene (der Sturz in den Versunkenen Tempel).

**Ist (24.12.2026):** Die Regel ist Soll. Im Spiel ist der Boden aller Welten eben, jede Karte hat 3 × 3 Felder; die Kamera fährt seit 24.12. an Ausblicken zurück (um rund ein Fünftel und nur, solange kein Kampf ist); Überhänge mit Ausschnitt gibt es in den beiden Wüstenleveln. Geprüft wird eine Welt nach [[Qualitätsstandard]] 3 „Welt bzw. Level“.

### 4.4 Neuer Standard im Probelevel „Tempel (Probe)“ (Nutzer 14.12.2026)

Die folgende Beschreibung gilt für den Versuch vom 14.12.2026 in „Tempel (Probe)“ ([[Roadmap & Vertical Slice]] K66). Welche Teile davon in das ganze Spiel kommen, regelt Abschnitt 4.5. Das Probelevel selbst ist am 15.12.2026 abgebaut (K67).

**Neue Optiken der Spielfiguren in jedem Level (Nutzer 14.12.2026):** Die Optiken vom 13.12. (Held, Waldläufer und Samurai C, Arkanistin A mit Fuchs) sind in jedem Level spielbar und je Klasse in der Charakterauswahl neben der bisherigen wählbar. Voreingestellt ist die neue Optik.
- Die gemalten Optiken C werden nie in das 960×540-Raster verkleinert. Eine scharfe Zeichenebene zeichnet sie in Bildschirmauflösung über das Spielbild, mit demselben Licht. Wände und Säulen verdecken sie wie bisher, dahinter zeigt sich die helle Silhouette.
- Bis zur Umstellung des ganzen Spiels liegt die eigene Figur damit immer vor Gegnern und Effekten der Pixelebene. Neben ihr stehen in den übrigen Leveln weiter Pixelgegner. Das ist bis zur Umstellung bewusst so.
- ~~Arkanistin A und ihr Fuchs sind Pixel-Art und bleiben im Raster wie die bisherigen Figuren.~~ Ersetzt am 19.12.2026 (K77): beide fein aus ihren Quellbildern wie die Optiken C (Abschnitt 2a).
- Der Morgenstern des Helden C ist nur Aussehen: Kette und Kugel werden im Spiel simuliert, Treffer, Reichweite und Takt bleiben die bisherigen.
- **Kein Pixelraster.** Figuren, Gegner, Bosse, Effekte und Kleinteile sind gemalt, malerisch-körperhaft wie die Zusatzoptiken C vom 13.12. RGBA mit weichen Kanten, keine Palettenreduktion, keine harte Transparenz.
- **Ein Maßstab für alles: 2 Bildpixel je Spieleinheit** (`native_to_world` 0,5). Auf Full HD erscheint jedes Bild 1:1. Auf 1440p und 4K wird es weich hochgerechnet (1,33- bzw. 2-fach). Die Figuren vom 13.12. liegen mit 2,09 bis 2,19 Bildpixeln je Einheit nah daran und werden beim Einbau leicht verkleinert.
- **Darstellung:** Eine eigene Zeichenebene in Bildschirmauflösung mit weicher Filterung und Mipmaps ersetzt im Probelevel die 960×540-Fläche. Für die Spielfiguren gibt es sie seit dem 14.12. schon in jedem Level ([[Heldin & Klassen]]). Die 3D-Welt bleibt unverändert. Billboards behalten den Abstandsausgleich (4.3), jetzt in Bildpixeln statt Artpixeln.
- **Keine Mischung:** Im Probelevel erscheint keine Pixel-Art. Was dort nicht im neuen Standard vorliegt, ist dort nicht erhältlich.
- **Inhalt der Probe:**
  - Welt: der Tempel (Level 2).
  - Spielfiguren: Held, Waldläufer und Samurai in den Optiken C mit ihren Startwaffen. Der Morgenstern ist vorerst nur Aussehen.
  - Fähigkeiten: drei aktive und drei passive, im Bau ausgewählt (14.12.): Geschoss, Strahl und Nova, Aura, Schild und Wall. Alle sind neutral und nur aus der Schwarmtechnik gebaut, die hier weiche Punkte zeichnet. Ohne Element gibt es keine Reaktionen, denn deren Bilder sind Pixel-Art.
  - Gegner: ein neues Hordenmonster und die Bosse Seidenkönigin, Glasheilige und Aschebraut mit ihrer Spiellogik aus K64.
  - Kleinteile: Truhen, Erfahrung, Münzen und Aufnahmen; dazu Schatten, Lebensbalken und Schadenszahlen. Münzen fallen im Spiel derzeit nicht. Die Schadenszahlen nutzen eine glatte Schrift.
  - Menüs und Anzeigen bleiben in der Probe unverändert; über sie entscheidet der Nutzer danach.
- **Effekte** bleiben aus Stücken im Raum mit den Ebenen fern, Kern und nah gebaut (8.3, 8.4), nur ohne Raster.
- **Licht:** Die Bilder tragen weiches Oberlicht ohne harte farbige Lichtkanten und ohne gemalten Bodenschatten. Licht, Schatten und Farbstimmung legt das Spiel darüber.
- **Arbeitsteilung:**
  - Codex zeichnet Monster, Bosse, deren Angriffsformen und die Kleinteile (Auftrag `FirstGame_ArtPack/AUFTRAG_CODEX_PROBELEVEL_TEMPEL_2026-12.md`).
  - **Präzisierung 14.12.2026 (Nutzer):** Boss-Attacken sind immer 3D, nicht gemalt ([[Boss-Design]] E3). Die gemalten Effektstücke der Lieferung bleiben am Bosskörper. Die Pixel-Gefahren aus Code bleiben bis zur 3D-Fassung unverändert.
  - Claude baut Zeichenebene, Licht, Farben, Ebenen, Einbau und die Techniken der Fähigkeiten (Ausnahme vom 09.12.). ~~Die Konzeptbilder für alle Fähigkeiten der Probe legt Claude einmal gesammelt vor.~~ Ersetzt am 14.12.: Der Nutzer wollte alles sofort umgesetzt haben; die Probe selbst dient zur Abnahme ([[DECISIONS]]).

### 4.5 Bildschirmauflösung mit vorhandenen Sprites (Nutzer, 15.12.2026)

- **Ausgabe.** Die Darstellung der Tempelprobe soll für das ganze Spiel gelten. Welt, Figuren, Gegner, Bosse, Gegenstände, Effekte, Schrift und Anzeigen sollen ohne den Umweg über ein gemeinsames grobes Pixelraster ausgegeben werden. Menüs und HUD haben eigene Zeichenwege. Die 3D-Welt bleibt in Ausgabeauflösung.
- **Vorhandene Bilder.** ~~Die Sprites behalten ihre Gestaltung.~~ Für Figuren ersetzt am 21.12.2026 (4.6). Das gilt auch für Arkanistin A mit Fuchs (seit 19.12.2026 fein aus ihren Quellbildern, Abschnitt 2a), die Optiken C, den Laubpavian und die Seidenkönigin. Die Pixel der Quelldateien dürfen sichtbar bleiben. Die Palette und die Pixelgröße der Arkanistin sind keine Vorgabe für andere Bilder. Der Probebogen vom 15.12. wird nicht eingebaut.
- **Weltmaß.** Die Ausgabeauflösung verändert weder den sichtbaren Kartenausschnitt noch Größen, Drehpunkte, Kollisionen oder Trefferzeiten. Die Ebenen sollen einander in der richtigen Tiefe verdecken. Eine höhere Ausgabeauflösung erzeugt keine zusätzlichen Bilddetails in kleinen Vorlagen.
- **Ausnahme für K67 (Nutzer, 15.12.2026).** Die Ausrüstung wird separat neu gestaltet und bleibt bei dieser Umstellung unverändert. Andere Fundstücke wie Truhen, Tränke und Magnetkugeln bleiben im Umfang.
- **Abgrenzung.** Die Probe verwendet eine 1920×1080-Zeichenfläche und skaliert auf das Fenster. Für größere Ausgaben ist die konkrete interne Auflösung noch offen. Die Inhaltsbeschränkungen der Probe gelten nicht für die Kampagne. Bestehende Regeln für 3D-Bossangriffe bleiben gültig ([[Boss-Design]] E3).
- **Festgelegt am 15.12.2026 (Nutzer: „ok“ zum Plan):**
  - **Zeichenfläche 1920×1080** in jedem Level, auf 1440p und 4K hochgerechnet. Das 960×540-Raster, das Einrasten auf ganze Weltpixel und die scharfe Zusatzebene aus K65 entfallen.
  - ~~**Pixel-Sprites bleiben knackig:** ungefiltert, in ganzzahliger Vergrößerung, die Pixel sind sichtbar.~~ Für Figuren ersetzt am 21.12.2026 (4.6): keine grobe Pixelgrafik mehr. Gemalte Bilder (Optiken C, Inhalte der Probe) werden weich gefiltert.
  - **Zauberpartikel bleiben im Regelfall Pixelquadrate** in Weltgröße. Für die Spielerfähigkeiten sind ab K68 auch dreidimensionale Partikel erlaubt, wenn sie die Hauptform unterstützen (Abschnitt 8).
  - Schadenszahlen nutzen die glatte Schrift der Probe (bisher blockig im Weltraster).
- **Stand und Umsetzung.** [[Heldin & Klassen]], [[Roadmap & Vertical Slice]] K67.

### 4.6 Alle Figuren in Bildschirmauflösung im Pixel-Look (Nutzer 21.12.2026)

- **Stilversuch Samurai (Nutzer 22.12.2026).** Fünf verschiedene Spielstile bei wiedererkennbarer Figur vergleichen. Die Tempelszene, der Kameramaßstab und der Fußpunkt bleiben gleich. Die gezeichnete Höhe unabhängig vom Stil variieren und den Standpunkt sowie den Geschosskern nach [[Leitbild]] G4 sichtbar prüfen. Für diesen Vergleich sind auch grobe Pixel und andere Darstellungen erlaubt. Der Produktionsstil bleibt bis zur Auswahl unverändert.
- **Ausarbeitung für Claude Code (Nutzer 22.12.2026).** Zwei Alternativen als animierte Sprites in acht Richtungen ausarbeiten. Arcade hat eine harte Pixelkontur, Diorama die Lichtkanten und gerundeten Formen einer kleinen 3D-Figur. Beide behalten hohen Pferdeschwanz, roten Umhang und Katana über alle Bewegungen, neun Hiebe und Aufladen hinweg. Kein zweiter wählbarer Auftritt im Spiel beschlossen.
- **Regel (ersetzt alle früheren Regeln zu Figuren):** „Eine Grafikregel ersetzt alle früheren zu Figuren: ALLES ist in Bildschirmauflösung im Pixel-Look wie die neuen Skelette – Heldin (Samurai), alle Klassen samt Arkanistin, Fuchs und Waldläufer, alle Gegner, alle Bosse. Keine grobe Pixelgrafik mehr, keine Ausnahme.“
- **Was das heißt:** Jede Figur ist so gezeichnet wie die Skelette und der Laubpavian der Godot-Fassung ([[Kampf & Begegnungen]] „Normale Gegner der Godot-Fassung“): ein Bildpixel ist ein Bildpunkt bei 1080 Zeilen, die Zeichnung behält die Machart der Pixel-Art (klare Umrisse, gesetzte Farbflächen, Lichtkanten). Ein Kunstpixel aus mehreren Bildpunkten (die bisherige grobe Pixelfigur, zwei Bildpunkte je Kunstpixel) gibt es nicht mehr, auch nicht für die Heldin.
- **Bossfähigkeiten** sind 3D in der Welt ([[Boss-Design]] E3).
- **Präzisierung Klassen (Nutzer 21.12.2026):** „In Godot werden nur die Samurai und die neue Arkanistin samt Fuchs neu gezeichnet, im Stil der neuen Skelette. Die alten Sprites der anderen Klassen werden nicht übernommen. Die zweite Optik je Klasse entfällt.“ Held und Waldläufer: **offen**, ob sie entfallen oder später neu gezeichnet kommen (Frage an den Nutzer gestellt); bis zur Antwort gibt es sie in Godot nicht.
- **Folgen:** Die Samurai wird als eigener Teil des Godot-Plans in diesem Look neu gezeichnet ([[Roadmap & Vertical Slice]] „K81 Alles nach Godot: Plan“), und zwar erst, wenn auch ihre Hiebe, das Aufladen und die Kombo-Posen als Vorlage in hoher Auflösung vorliegen (Nutzer 21.12.2026, Wahl C): nie eine Figur halb fein, halb grob, nie bloß hochgerechnet. Bosse (Paket 3) und die Arkanistin mit Fuchs (Paket 4) kommen von Anfang an in diesem Look nach Godot, ~~die übrigen Klassen samt Fuchs (Paket 4)~~ ersetzt am selben Tag durch die Präzisierung oben. Die GameMaker-Vorlage bleibt, wie sie ist.
- **Ersetzt:** „Figuren, Gegner und Bosse bleiben Pixel“ (05.12., Abschnitte 1 und 4.3), die knackigen Pixel-Sprites in ganzzahliger Vergrößerung und die unveränderten vorhandenen Sprites aus 4.5 (für Figuren), „Arkanistin/Fuchs A bleiben Pixel-Art“ ([[Assets & Pipeline]]) und „die Heldin ist die einzige Pixelfigur“ (Godot, 21.12.).
- ~~**Offen:** ob die gemalten Optiken C (schon in Bildschirmauflösung, aber malerisch-körperhaft statt im Pixel-Look) so bleiben oder ebenfalls umgezeichnet werden; Frage an den Nutzer spätestens in Paket 4.~~ Entschieden am 21.12.2026 (Nutzer): die zweite Optik je Klasse entfällt in Godot, die Optiken C kommen nicht hinüber.

### 4.7 Grundregel Figuren (Nutzer 23.12.2026)

**Entschieden:** Alle Monster, Gegner, Bosse und Charaktere bleiben für immer 2D. Kein 3D-Modell, das zu 2D-Bildern gerendert wird, auch nicht beim Sumpfbehemoth. Ersetzt Claudes Weg „Figur als Blender-Modell“ (21.–23.12.).

**Standard (Nutzer 23.12.):** Maßstab für alle Figuren ist die Tafel in `FirstGame_ArtPack/figuren_standard_2026-12/` (Kröte, Baumstumpf, Tempeldiener aus der Bild-KI). Auch die Skelette werden danach neu gemacht; von da an wird alles so gemacht. Ersetzt die gemalten Skelette als Maßstab samt den an ihnen gemessenen Werten.

**Bestätigt (Nutzer 23.12.):**
1. Jede Figur ist gleich gemacht: gleich feine Pixel; dunkle Linien außen herum und zwischen den Teilen; gemaltes Licht von oben links, hell und dunkel klar getrennt; gedeckte Farben; derselbe Blick schräg von oben. Verschieden sein dürfen Gestalt, Größe, Ausrüstung und Farbton.
2. Maßstab ist die Standardtafel.
3. Keine groben Pixel.
4. Neue Gegner: zuerst Vorschläge als Bildtafel, der Nutzer wählt, dann wird gestaltet.
5. Über das Aussehen entscheidet der Nutzer; nichts wird ohne ihn gewählt.
6. Vorgaben sind klar und messbar.
7. Reihenfolge: zuerst die Skelette, dann alles Weitere (neue Gegner, Bestand) im Standard.
8. Bilder und Videos zum Ansehen kommen direkt in den Chat.

Punkt 4 und 5 heben für das Aussehen von Figuren das „angehalten wird nicht mehr“ vom 21.12. auf.

**Drache Aschenflügel (Nutzer 23.12.2026: „B, leg los“):** grün mit Aschenflügeln (`FirstGame_ArtPack/bosses/drache_2026-12/vorschlaege/B_gruen_asche.png`), acht Richtungen, Bewegung aus gemalten Schlüsselhaltungen, die im Spiel weich verformt und überblendet werden ([[Bosse im Bild]] `dragon_figure.gd`). Der Weg eignet sich für große Figuren, bei denen Einzelbilder flimmern oder ruckeln würden.

**Herstellung, ein Weg für alle:** die lokale [[Bild-KI]] mit den Standardbildern als Stilvorlage, freigestellt auf Spielgröße (1 Bildpunkt = 1 Bildschirmpunkt bei 1080p, nie vergrößert; eine größere Figur hat mehr Bildpunkte). Die Figuren haben 8 Richtungen und Stehen, Laufen, Angriff, Treffer, Tod. **Laufen: 8 Bilder je Richtung (Nutzer 23.12.),** Kopf, Kleidung und Waffe dürfen dabei nicht flimmern.

**Entschieden (Nutzer 23.12.):**
- Die 2D-Regel gilt nur für Figuren. Welt und Fähigkeiten bleiben 3D.
- Samurai und Laubpavian passten nicht und sind neu gemalt (24.12.). Die Samurai-Stilprobe (K84) ist beendet: beide Stile waren gerenderte 3D-Modelle. Arcade ist gelöscht, Diorama bleibt im ArtPack liegen und wird nicht eingesetzt.

**Figuren leben, ohne neu gemalt zu werden (Nutzer 25.12.2026, zuerst nur die Samurai):** „keine neuen Sprites oder andere Versionen, sondern so, wie sie sind, verbessert“: mehr Tiefe, aber weiter ein 2D-Bild; lebendiger; die Beine sollen beim Angreifen im Laufen weiterlaufen. Gewählt per Klick: alles an der Samurai, dann ein Film aus dem Spiel. Arkanistin, Fuchs und Gegner erst, wenn der Nutzer es will. **Film bestätigt (Nutzer 25.12.2026, Klick „Passt so“; gilt für das Gezeigte).**
1. **Beine:** Greift sie im Laufen an, kommt der Oberkörper aus dem Hieb und die Beine aus dem Lauf, im selben Schritt. Schlägt sie nach hinten, laufen die Beine rückwärts. Im Stehen gilt weiter das ganze Hiebbild.
2. **Leben:** Brust und Kopf heben sich beim Atmen (nach einem Kampf schneller), Haar und Umhang schwingen den Bewegungen nach, sie lehnt sich beim Loslaufen vor und beim Anhalten zurück.
3. **Tiefe:** Licht fällt nach der Form auf sie, die Lichtseite wird heller, die abgewandte Seite dunkler und kühler; im Mittel bleibt sie gleich hell. Das Gesicht bleibt fast flach.
4. **Schatten:** Sie wirft einen echten Schatten in ihrer Haltung, auch von Feuern; der runde Fleck unter den Füßen ist nur noch ein Hauch.
5. **Ruhiger Lauf (Nutzer 25.12.2026: „Ich hasse es, dass die Samurai so dumm springt … Das muss irgendwie ruhiger sein“, Vergleich mit Path of Exile):** Der Körper gleitet, die Beine arbeiten. Kopf, Umhang, Arme und Klinge bleiben im ganzen Lauf ein einziges Bild je Richtung und heben und senken sich weich um höchstens 2 % ihrer Größe; darunter läuft ein durchgehender Schritt, bei dem sich beide Beine abwechseln und der stehende Fuß am Boden bleibt. Haar und Umhang wehen leise. Das Neigen beim Loslaufen und Anhalten ist nur noch eine Andeutung (rund 3 statt 6 Grad). Zwischen Stehen und Laufen wechselt das Bild sofort, Kopf und Brust gleiten in etwa einem Sechstel einer Sekunde an ihren neuen Platz. Der Mantel fällt über die laufenden Beine, mit gemaltem Saum. Aussehen: Film vom Nutzer bestätigt (25.12.2026, „Passt so“).
Grenzen: Oberkörper, Kopf und Hiebe entstehen aus den fertigen Bildern; die Beine des Laufs sind seit 25.12.2026 in den Farben ihrer Bilder gerechnet, weil die acht gemalten Laufbilder fast immer auf demselben Bein stehen (deshalb hüpfte sie). Die Steuerung bleibt unberührt, jede Eingabe zeigt sich sofort (5.2).

**Ausnahme (Nutzer 23.12.):** Die 16 beschworenen Wesen und Begleiter sind so eingebaut, wie Claude sie vorgeschlagen hat (plastisch wirkend, eine Ansicht statt acht). Das gilt nur für sie und ist kein Maßstab für andere Figuren.

**Gewählt (Nutzer 23.12.):** Skelett-Krieger B, Späher B und Wache A, abgelegt in `FirstGame_ArtPack/skelette_2026-12/`; Samurai A, Arkanistin A und Fuchs A, abgelegt in `FirstGame_ArtPack/helden_2026-12/`.

**Gewählt (Nutzer 24.12.2026, erste Runde der Tafeln, Originale in `FirstGame_ArtPack/auswahl_2026-12/gewaehlt/`):**
- **Gegner im Bestand:** Laubpavian C (alt, mit Tempelmaske), Schlange C (Rinde und Pilze), Irrlicht klein und groß A, Elite-Wächter Tempel A (Elite-Wächter Wald A ersetzt am 24.12.: Der Wurzelwächter bleibt, wie er ist, siehe „Für die Zukunft etwas mehr Studio Ghibli“). **Stand 24.12.:** Laubpavian und Schlange sind in allen Richtungen und Bewegungen gemalt und im Spiel, ohne Klick. **Die Irrlichter in Bewegung (26.12.2026):** Film per Klick bestätigt („Passt so“), im Spiel; Aussehen unverändert die gewählten Fassungen. Der Rauch weht, die Flamme flackert, beim Angriff zieht sich das Licht erst zusammen und lodert dann auf, beim Tod erlischt es, und die Laterne fällt. **Der Elite-Wächter Tempel in Bewegung (26.12.2026):** Film per Klick bestätigt („Passt so“), im Spiel in Tempel, Schrein, Nebelgrat und Glaswüste. Er ruht als Statue mit erloschenen Augen, erwacht mit einem Ruck, stampft, schlägt mit dem Pfeilerarm zu und zerfällt in seine Steine. Danach für das Spiellicht abgedunkelt, damit er dort aussieht wie im Film (vorher fast weiß).
- **Wüstenfiguren, erstes Bild bestätigt (Nutzer 24.12.2026, je Figur ein Bild im Chat mit Frage zum Anklicken):** Wüste aus Glas: Glasskorpion, Blitzechse (größer), Glutschürer, Boss Der Glutwal (ohne das Bodenstück der Tafel, größer). Goldene Stadt: Schakalwache, Krokodilbrecher, Tempelskorpion (größer), Goldener Stadtwächter (größer), Bosse Die Sphinx, Der Falkenkönig, Der Schakalfürst (alle drei größer). Höhe im Spiel in Bildpunkten der Figurenbilder (Samurai 173, Skelettkrieger 180): 185, 200, 200, 590; 195, 235, 230, 280; 540, 560, 540. Originale: `FirstGame_ArtPack/auswahl_2026-12/gewaehlt/glas_*.png` und `stadt_*.png`. Regel dabei: an die gewählte Tafel halten; erst nach dem bestätigten Bild alle Richtungen und Bewegungen. **Fertig und im Spiel:** Schakalwache (24.12.2026; Bewegungen nach zwei Filmen im Chat bestätigt, „Passt so“; Krieger der goldenen Stadt), Krokodilbrecher (25.12.2026; Film per Klick bestätigt, „Passt so“; Wächter der goldenen Stadt), Goldener Stadtwächter (25.12.2026; Bewegungen per Klick bestätigt mit dem Wunsch „Gold dunkler“, umgesetzt; Elite-Wache der goldenen Stadt, ruht als Statue und erwacht), Glutschürer (25.12.2026; Filme per Klick bestätigt, „Passt so“; Wächter der Wüste aus Glas), Tempelskorpion (25.12.2026; Filme per Klick bestätigt, „Passt so“, danach mit kräftigerem Ausholen erneut bestätigt; Späher der goldenen Stadt), Glasskorpion (25.12.2026; Filme per Klick bestätigt, „Passt so“; Krieger der Wüste aus Glas), Blitzechse (25.12.2026; Filme per Klick bestätigt, „Passt so“; Späher der Wüste aus Glas). **Bosse (Nutzer 25.12.2026):** „Die Bosse sollen sich nicht ändern. Ich möchte nur andere Versionen von den schon ausgewählten.“ Gilt für Glutwal, Sphinx, Falkenkönig, Schakalfürst, Scherenschmied, Glockenträger und die drei Türen: je Boss neue Fassungen neben der gewählten, der Nutzer wählt, erst danach Richtungen und Bewegungen. **Gefährlicher, düsterer, epischer, böser (Nutzer 25.12.2026):** Zu den ersten freundlicheren Fassungen: „Gefällt mir alles nicht … gefährlicher und düsterer … Das sieht alles irgendwie zu lieb aus. Auch bei allen Monster-Designs und generell für alles. Ich möchte, dass es ein bisschen epischer und böser aussieht.“ Gilt ab jetzt für neue Figuren und geht der Neigung zu Studio Ghibli vom 24.12. vor, wo beide sich widersprechen. Fertige Figuren bleiben, wie sie sind („Nur Neues“, Klick 26.12.). **Gewählt (Nutzer 26.12.2026, Klick, Tafeln A bis D):** Glutwal C „Tiefseejäger“ (riesiger Rachen voller Glasnadeln, viele Augen), Sphinx C „Verweste“ (offene Rippen mit türkisem Feuer, Mumienbinden), Falkenkönig D „Geflügelter Henker“ (schwarze Flügel, zwei Arme statt vier), Schakalfürst C „Mumie“ (halb Schädel, blaues Feuer, zwei Sicheln), Glockenträger C „Ausgezehrter“ (unter der Glocke ein Schädel, Klöppel als Keule), alle drei Türen C „Türspalt“ (dünne Arme greifen heraus); der Scherenschmied bleibt A (`schmied_C.png`). Bilder: `FirstGame_ArtPack/auswahl_2026-12/gewaehlt/boss_*.png`; sie ersetzen die ersten Bilder der Bosse vom 23. und 24.12. **Glutwal in Bewegung (26.12.2026):** Film per Klick bestätigt („Passt so“), dabei neu leuchtende Lavarisse am Körper; gilt für die Figur, nicht für Kampf oder Durchbruch. **Sphinx in Bewegung (26.12.2026):** Film per Klick bestätigt („Passt so“); von hinten zottiges Fell statt glattem Stein, von der Seite sind beide Flügel zu sehen. **Falkenkönig in Bewegung (26.12.2026):** Film per Klick bestätigt („Passt so“). **Schakalfürst in Bewegung (26.12.2026):** Film per Klick bestätigt („Passt so“); die Sicheln hängen an Ketten und schwingen beim Hieb nach. **Glockenträger in Bewegung (26.12.2026):** Film per Klick bestätigt („Passt so“); er reißt den Hammer über die Glocke und schlägt vor sich auf den Boden. **Die erste Tür in Bewegung (26.12.2026):** Film per Klick bestätigt („Passt so“); sie wankt wie ein schwerer Schrank von Fuß zu Fuß, beim Schlag springt sie auf, Krallenarme greifen aus dem Schwarz, und beide Steinfäuste schlagen nach vorn. **Die zweite Tür in Bewegung (26.12.2026):** Film per Klick bestätigt („Passt so“); dieselben Bewegungen, dazu violette Augen im Schwarz, lange Krallen und zwei Fäuste an gerissenen Ketten, die vorn zusammenkrachen. **Die dritte Tür in Bewegung (26.12.2026):** Film per Klick bestätigt („Passt so“); die größte der drei, ein oranges Auge im Holz, beim Schlag reißt die Holztür auf, die dünnen Arme greifen heraus, und zwei Steinarme voller roter Dornen schlagen vorn zusammen. **Der Scherenschmied in Bewegung (26.12.2026):** Film per Klick bestätigt („Passt so“); Aussehen unverändert die gewählte Fassung. Er stakst auf seinen Klingen wie ein Zirkel, eine Spitze steckt im Boden, die andere schwingt vor; beim Schlag reißt er die Schere weit auf, Augen glühen, und sie schnappt zu.
- **Für die Zukunft etwas mehr Studio Ghibli (Nutzer 24.12.2026):** „Einfach nur für die Zukunft, alles soll ein bisschen mehr nach Studio Ghibli aussehen.“ Gilt für Neues; nichts Bestehendes wird deshalb überarbeitet, keine dickeren Pixelränder. Lesart (Claude): gemeint ist die Anmutung (handgemalt, ruhige klare Formen, warme Naturfarben), keine Figuren, Motive oder Bilder des Studios. Anlass war der Wurzelwächter, der dem Nutzer sehr gefällt; ihn zum Stilvorbild für alles zu machen, hat der Nutzer am selben Tag zurückgenommen (die Probe „Schakalwache flächig“ ist verworfen, die Schakalwache bleibt wie bestätigt). **Der Wurzelwächter selbst bleibt, wie er ist,** und wird nicht neu gemalt (Antwort zum Anklicken 24.12.; er ist ein gerendertes Gelenkmodell, `tests/tools/godot/figures3d/guardian.py`, und damit die Ausnahme von der 2D-Regel).
- **Bosse:** Chor A (sieben Hälse aus einem Gewand; **Stand 24.12.:** gemalt und im Spiel, mit sieben eigenen Gesichtern, [[Boss-Design]] E4, Aussehen und Stimmen vom Nutzer bestätigt), Scherenschmied C (selbst zur Schere geworden), die drei Türen und der Glockenträger in den düsteren Fassungen vom 26.12. (Absatz „Wüstenfiguren“, „Gewählt“). Grabastronom und Aschebraut nur zur Not A.
- **Neue Gegner:** Level 3 Krötenspießer, Säulenkrebs, Qualle, Muschelwache; Level 4 Nebelsoldat, Burghund, Armbruster.
- **Wüste, goldene Stadt (Nutzer 24.12.2026, Tafeln `wueste_stadt_*.jpg`):** Gegner Schakalwache, Krokodilbrecher, Tempelskorpion, Goldener Stadtwächter; Bosse Die Sphinx, Der Falkenkönig, Der Schakalfürst. Stand: Absatz „Wüstenfiguren“.
- **Wüste aus Glas (Nutzer 24.12.2026, Tafeln `wueste_glas_*.jpg`):** Gegner Glasskorpion, Blitzechse, Glutschürer; Boss Der Glutwal (schwimmt unter dem Glas und bricht durch). Stand: Absatz „Wüstenfiguren“.
- **Gefallen dem Nutzer, warten auf einen Ort:** Thronwache, Thronlöwe, Mantelpage, Baumstumpf, Moorleiche, Moorreiher, Zinnsoldat, Stoffbär, Nussknacker (gewählt für Level 7 bis 9, deren Orte am selben Tag verworfen wurden, siehe [[Roadmap & Vertical Slice]] „Levelorte“).
- **Abgelehnt:** die erste Runde von Fee, Amme, Maskenprozession, Glasheilige, Ise und Brande, König (zweite Gestalt), Gegner für Level 5 und 6. Genommen wurden Kämpfer in Rüstung, Tiere, Monster und bewaffnetes Spielzeug, abgelehnt steife Leute in Roben und Kleidern, Möbel und dünne, zerfranste Formen. Eine zweite Runde ist halb gemalt und ruht (Nutzer 24.12.: Schritt für Schritt, zuerst die Orte).

**Offen:**
- Die drei Skelette sind in 8 Richtungen und allen Bewegungen neu gemalt (alte Bilder als Haltung) und im Spiel; die Abnahme steht aus. Samurai, Arkanistin und Fuchs sind seit 24.12. ebenso neu gemalt und im Spiel, Abnahme offen. Für ganz neue Figuren ohne alte Bilder fehlt noch der Weg zu den Haltungen.
- Zwillingshexen, Wächter und die gemalten Bosse: wann sie nach dem Standard neu gemalt werden. Der Sumpfbehemoth bleibt vorerst, wie er ist (Nutzer 23.12.).

## 5. Animationsqualität: Anforderungen (Soll)

### 5.1 Grundprinzipien (gelten für alles, was sich bewegt)

1. **Vorbereitung, Ausführung, Nachschwung, Erholung** bei jeder deutlichen Aktion. Die Vorbereitung ist bei Spielerangriffen extrem kurz (0–2 Frames), bei Gegnern und Bossen die eigentliche Ankündigung.
2. **Gewicht:** Beschleunigen und Abbremsen sichtbar machen. Schwere Körper bewegen sich träge, leichte federnd.
3. **Zeitversetzte Bewegung:** Haare, Stoff, Schweif, Flügel und Ausrüstung folgen dem Körper mit Verzögerung und schwingen nach.
4. **Bögen statt gerader Linien** bei Gliedmaßen, Waffen und Sprüngen.
5. **Zusammenhängender Körper:** Teile überlappen und verdecken sich glaubwürdig. Keine sichtbaren Nähte, kein Papierpuppen-Effekt.
6. **Silhouette zuerst:** Jede Schlüsselpose ist als Silhouette lesbar.
7. **Füße am Boden:** kein Rutschen der Standpunkte, stabiler Ursprung, keine springenden Bodenlinien.

### 5.2 Spielerfiguren
- **Bewegung:** dynamische Haltung beim Laufen; leichte Neigung beim Beschleunigen, Gegenneigung beim Abbremsen; natürliche Richtungswechsel mit Nachziehen von Umhang und Haar.
- **Schritte am Boden (Nutzer 19.12.2026, K77).** Gilt vorerst nur für die klassische Samurai und die neue Arkanistin mit Fuchs; die übrigen Figuren bleiben, wie sie sind (Nutzer).
  - Geh- und Laufbilder folgen dem zurückgelegten Weg statt einer festen Bildrate. Ein Zyklus ist die gezeichnete Schrittlänge der Seitenansicht, so bleibt der Standfuß am Boden stehen.
  - Jedes Bild steht am Körper, nicht an den Füßen: Der Körper springt nicht hin und her, die Füße wandern unter ihm.
  - Gehen oder Laufen richtet sich nach dem tatsächlichen Tempo. Richtungs- und Gangwechsel behalten die Schrittstellung; der erste Schritt beginnt mit dem Aufsetzen.
- **Sprung in Phasen:**
  - Vorbereitung: ein kurzes Einknicken, **ohne Eingabeverzögerung**;
  - Absprung;
  - Flug mit Gegenbewegung von Haar und Kleidung;
  - Scheitel;
  - Fall;
  - Landung mit Abfedern, Staub und Nachschwingen.
- **Angriffe:** Körperrotation und Gewichtsverlagerung, glaubwürdige Waffenführung, Nachbewegung nach schnellen Aktionen.
- **Auch in einer Richtung** wirkt die Figur nicht starr: Atmung im Idle, Mikrobewegung von Haar und Stoff.
- **Steuerung zuerst:**
  - Visuelle Phasen passen sich dem Gameplay-Takt an, nie umgekehrt.
  - Eine Eingabe unterbricht jede rein visuelle Phase sofort.

### 5.3 Normale Gegner
- **Anatomie bestimmt die Bewegung:**
  - Skelett: klappernd, ruckartige Gelenke;
  - Wolf/Eber: Sprungkraft, Galopp;
  - Spinne/Krabbler: viele Beine, Wellenrhythmus;
  - Flieger: Schweben, Flügelschlag, Höhe mit Schatten;
  - magische Kreaturen: Pulsieren, Partikelkörper.
- Jeder Typ hat einen eigenen Angriffsrhythmus und eine eigene Trefferreaktion (Knochen splittern, Schleim verformt sich, Rüstung funkt).
- **Billige Lebendigkeit:** prozedurales Wippen, Lehnen in Laufrichtung, Treffer-Wackeln. Sie gilt für alle Gegner und kostet kaum Leistung.

- **Wächter der Kartenorte (Nutzer 06.12.2026):** In den Tempeln, im Nebelgrat und in der Glaswüste ruht der steinerne Elite-Wächter mit dem Pfeilerarm (seit 26.12.2026 gemalt, Absatz „Gegner im Bestand“ in 4.7; ersetzt den Torwächter mit türkisem Visier). Im Wald ruht ein Wurzelwächter mit bernsteinfarbenem Brustauge und schwerem Wurzelarm. Beide stehen in der Ruhepose 164 Pixel hoch. Ein eigenes Zeichen schwebt in Ruhe über der Figur (seit 07.12. eingebaut: sichtbar, solange der Wächter ruht, beim Aufstehen blendet es aus) und erscheint auf der Karte. Die Silhouette und der schwere Ansatz des Angriffs bleiben in allen Blickrichtungen erkennbar.

### 5.4 Bosse
- Artikulierte Körper, Angriff durch Körpereinsatz, wahrgenommene Masse. Details und Drachen-Anforderungen: [[Boss-Design]] G2.
- **Lebendig zwischen den Angriffen:** Atmung, Gewichtsverlagerung, Kopf folgt dem Spieler, Schweif und Flügel in Ruhe beweglich.

### 5.5 Waffen, Ausrüstung, Beschwörungen
- **Waffen** folgen der Hand (Ankerpunkt) und haben eigene Nachschwung- und Verwischungsbilder.
- **Ausrüstung** ist synchron zum Körper (Ist) und bekommt dieselbe Sekundärbewegung wie Kleidung (Soll, z. B. Schulterstücke, Umhangsaum).
- **Beschworene Kreaturen** folgen denselben Gegnerregeln. Ihr Erscheinen und Verschwinden ist inszeniert.

### 5.5a Charakterdarstellung und Ausrüstung (Nutzerentscheidung 26.11. abends, Figuren seit 29.11.; gilt für alle Klassen)
- **Die Figuren von Codex sind die Figuren** (Nutzerauftrag 29.11.; [[Klassen]], „Neue Charaktermodelle“, Technik: [[Heldin & Klassen]]).
  - Umhang, Schal, Robe, Mantel, Köcher und die Waffe gehören zur Zeichnung.
  - Die alten Figuren (`*v3`) und ihre Ausrüstungsebenen sind entfernt; Quellgrafik bleibt im ArtPack.
- **Ausrüstung ist an der Figur unsichtbar:** Kopf, Brust, Hände, Füße und Waffe wirken nur über Werte. Grund für die Rüstung (26.11.): aufgesetzte Ebenen wirkten auf der Pixel-Grafik nicht gut. Grund für die Waffe (29.11.): Die neuen Figuren tragen ihre Waffe in der Zeichnung; Waffenebenen gab es nur für die alten Figuren.
  - Gegenstände, Werte, Inventar und Icons bleiben.
  - Sichtbare Ausrüstung braucht eine neue Entscheidung des Nutzers und neue Grafik je Figur.
- **Ankerpunkte:** Waffen und künftige Nebenhand-Gegenstände hängen an Griffpunkten je Animationsbild, nie frei schwebend. *Ist 29.11.:* Für die neuen Figuren gibt es noch keine Griffpunkte; deshalb ist das Waffenleuchten aus.
- **Bewegung:** Körper, Haar, Umhang und Waffe reagieren gemeinsam: gezeichnet in den Animationen, dazu prozedural Neigung, Absprung und Landung (`player_motion_life`). Ohne Eingabeverzögerung (nur Darstellung).

### 5.6 Fähigkeiten
Visuell relevante Fähigkeiten haben Phasen; siehe [[Fähigkeiten, VFX & Audio]].

## 6. Ist-Stand der Animation (Audit 25.11.)

- **Spielerfiguren:**
  - **Seit 29.11. die Figuren von Codex** ([[Heldin & Klassen]]): 15 Zustände (Arkanistin 16) in acht Richtungen, gezeichnete Lauf-, Sprung-, Fall-, Lande-, Ausweich-, Slide-, Treffer- und Todesanimationen. Die Angaben unten zu 8 Ausgangsposen, Rig-Knochen und Ausrüstungsebenen betreffen die alten Figuren (bis 28.11.).
  - **Seit 25.11. prozedurale Lebendigkeit** (`player_motion_life` in `scripts/player_artpack`): Streckung beim Absprung, Abfedern bei der Landung, kurzes Stauchen beim Richtungswechsel, gefedertes Lehnen in Tempo und Beschleunigung (höchstens 2,8°). Rein visuell, keine Eingabeverzögerung.
  - 8 Richtungen × 8 Ausgangsposen je Klasse;
  - Laufen mit 8 Frames, Rennen als schneller abgespielter Lauf;
  - Sprung und Fall wählen Posen nach Fortschritt; Idle ist ein Frame mit Atembewegung;
  - **Seit 25.11. Sekundärbewegung:** Haar und Umhang (Schwertmeister, Waldläufer) bzw. Haar (Arkanistin) schwingen gefedert nach: beim Laufen, Abbremsen, Richtungswechsel und mit einem Impuls bei der Landung.
    - Pro Frame liefert die Pipeline je einen Knochen aus Haar-Label und Umhangmaske.
    - Die Laufzeit verformt das Basismodell über den gemeinsamen Rig (`player_layers_draw` mit Pose, `eqv_bones`).
    - Die Ausrüstungsebenen bleiben unverformt.
  - **Noch keine** gezeichneten Übergangsposen (Landung und Richtungswechsel sind prozedural).
  - Ausrüstung als synchrone Ebenen.
- **Skelette (Wald):** 8 Richtungen, 5 Aktionen, Frame-Animation.
- **Sumpf- und Ruinengegner:** 104er-Sprites, 5 Aktionen in 8 Richtungen, generiert.
- **Bossarten und Boss-Begleiter:** Streifen aus ArtPack 0.1 (64×64, ohne Richtungen), hochskaliert. **Stilbruch.** Die übrigen elf Gegnerarten dieses Pakets sind seit 28.11. gelöscht.
- **Drache:**
  - Seit 25.11. **Körper-Rig per 2D-Skinning** (`dragon_rig_*` in `scripts/dragon_boss`): ein Gitter über dem Original-Frame, verformt durch Knochen.
  - In allen Posen: linker Flügel und zweigliedriger Schweif mit Nachlauf.
  - In der Ruhepose zusätzlich: Hals, Kopf (folgt der Höhe des Spielers) und rechter Flügel.
  - Bei Angriffen: Flügelschlag beim Flügelsturm, Aufrichten in der Vorbereitung, Rückstoß bei Treffern.
  - Keine Nähte, Original-PNGs unverändert.
  - In Feuerposen bleiben Kopf und Hals unbewegt, damit Maul-Anker und Strahl übereinstimmen.
- **Hexen, Behemoth (seit 29.11.):** Figuren von Codex in acht gezeichneten Richtungen, 1–4 Bilder je Aktion, dem Spieler zugewandt, ohne Spiegeln und ohne Rig ([[Bosse im Bild]]). Der Behemoth ist in ganzen Pixeln verdoppelt (Artpixel 2 × 2 Weltpixel), weil die Lieferung ihn kleiner zeigt als seine Spielgröße. *Bis 28.11.:* Einzelsprites mit Spiegeln und gemeinsamem Rig.
- **Effekte der Attacken (seit 03.12.):** gemalte Bögen von Codex (keine Pixelkunst), ~~als Kunstpixel von 2 × 2 Weltpixeln gezeichnet~~ seit 06.12.2026 in der Pixelgröße der Figuren (1 : 1, die Größe steht im Import; 8.3); in jede Angriffsrichtung in der Bodenebene gedreht ([[Heldin & Klassen]]). Ob gemalte Effekte zum Pixelbild passen, entscheidet der Nutzer ([[DECISIONS]] 03.12.).
- **Zaubereffekte:** 4-Frame-Sprite auf Wirkradius gestreckt, dazu Vektorlinien und -kreise; Partikel als Vektorformen.

## 7. Licht, Atmosphäre und Effekte: Maßstab HD-2D (Grafik-Overhaul, Auftrag 26.11.)

**Dunkle Welt, leuchtende Effekte (Nutzerauftrag 29.11.2026):** Die Welt ist insgesamt dunkler und hat einen deutlich härteren Kontrast; Boss- und Fähigkeitseffekte leuchten stärker als die Umgebung. Umgebungsdetails, Spielfigur, sichere Wege und Ausweichräume bleiben lesbar (Licht um die Figur). Umsetzung als Farbkorrektur und Umgebungslicht des Walds, Werte in [[Welten]].

**Qualitätsrichtung:** Octopath Traveler (HD-2D) für Licht, Effekte, Tiefe und Atmosphäre, **keine 1:1-Vorlage** (Nutzer 04.12.2026: „nur eine Richtung … dass ich es einfach sehr schön haben möchte“). Verbindlich für Form, Farbe und Technik ist Abschnitt 8 (Stilregelwerk). Referenzen: 24 Bildschirmfotos des Nutzers in `FirstGame_ArtPack/reference/octopath/` (nur lokal, nicht versioniert, nie im Spiel; [[Assets & Pipeline]]). Keine Assets, Figuren, Szenen oder Farbschemata kopieren; eigener Stil auf diesem Niveau (G10). Gameplay, Bewegung und Angriffsabläufe bleiben unverändert. ~~Figuren bleiben unverändert.~~ *Ergänzung 26.11. abends: Die Figuren gehören zum Overhaul (7.5); ihre Sprites bleiben die Grundlage, die Rüstung bleibt unsichtbar.* Frühere zurückhaltende Licht- und VFX-Vorgaben gelten nur noch, soweit sie hier nicht ersetzt sind ([[DECISIONS]] 26.11. abends).

### 7.1 Was die Referenzen zeigen (Auswertung 26.11.)
- **Licht im Raum:** dunkle Grundstimmung, starke farbige Lichtinseln (Lampen, Feuer, Zauber) auf Boden, Wänden und Figuren; Lichtstrahlen schräg von oben; helle Kerne glühen weich nach (Bloom).
- **Tiefe:** Vordergrund und oberer Bildrand unscharf (Tilt-Shift), dunkle Bildecken (Vignette), Lichter im Hintergrund als weiche Kreise.
- **Atmosphäre:** Staub, Pollen, Glühwürmchen und Schnee schweben und leuchten nur im Licht auf; Dunst in Lichtstrahlen.
- **Angriffe aus vielen Pixeln:** Dutzende bis Hunderte 1–3-px-Partikel statt weniger großer Formen. Weich ist nur das Licht um sie herum.

### 7.2 Aufbau eines Angriffs (abgeleitet aus den Angriffsbildern, verbindlich für alle neuen Effekte)
1. **Sammeln:** Der Kern wächst, Partikel strömen ein, eine Aura steigt um den Wirker oder Boss auf (Lichtsäule, Ringe). Uhr und Timing wie bisher (G1).
2. **Zünden:** weißer, überstrahlter Kern für wenige Bilder, Druckwelle (Verzerrungsring), bei großen Angriffen kurzer Farbumschlag der ganzen Szene in die Angriffsfarbe und leichter Farbversatz (RGB) an den Bildrändern.
3. **Tragen:** eine klare, helle Kernform (Linie, Kugel, Sichel) und darum herum Bewegung: Funken, Glut, Splitter, Lichtbänder, Hitzeflimmern, Licht auf dem Boden.
4. **Einschlagen:** weißer Kern mit Zacken, radialer Funkenstrahl aus länglichen Glutsplittern (Speed-Lines), Druckwelle, Boden leuchtet in der Angriffsfarbe, Rauch oder Splitter je Element; Gewicht über Trefferstopp und Bildschirmwackeln.
5. **Nachglühen:** Funken steigen oder fallen mit Schwerkraft, Splitter fallen, Rauch steigt im Licht auf, Brand- oder Frostmal am Boden verblasst.

### 7.3 Regeln
- **Zwei Ebenen:** Die Weltebene (Gelände, Figuren, eigene Effekte, Angriffsdekor) bekommt Licht, Glühen, Hitzeflimmern, Druckwellen, Farbversatz, Tiefenunschärfe, Farbgebung und Vignette. Die **Lesbarkeitsebene** (Warnungen, Gefahrenflächen mit Rändern, Boss-Geschosse, Marker, Schadenszahlen) wird danach gezeichnet und von keinem dieser Effekte verändert. ~~Neues Dekor eines gegnerischen Angriffs liegt immer unter seiner Gefahrenfläche.~~ *Seit der Ergänzung 26.11. abends:* Auch die Gefahrenflächen selbst (Warnungen, Strahlen, Flächen) dürfen im HD-2D-Stil neu gestaltet werden. Harte Bedingungen: Form = Trefferfläche, sichere Bereiche eindeutig, die nächste Mechanik liegt oben, mindestens so klar wie vorher; je umgestalteter Gefahr eine visual-qa-Zweitmeinung. Funken und Glut **innerhalb** einer deckenden Gefahrenfläche liegen über ihrer Füllung, aber unter jeder Warnung (`FXP_TOP`) (G5, G15).
- **Licht:** verstärkbares Weltlicht (eine Lichtquelle kann bis aufs Doppelte aufhellen). Die Umgebung je Level ist dafür dunkler; jede Flamme, jeder Zauber und jedes Geschoss beleuchtet Boden und Figuren.
- **Pixel:** Partikel, Splitter und Funken liegen auf ganzen Weltpixeln; Hitzeflimmern und Druckwellen verschieben ganze Pixel. Weich sind nur Licht, Glühen, Dunst und die Tiefenunschärfe am Rand.
- **Tiefenunschärfe** nur am oberen und unteren Rand, der Bereich um die Spielfigur bleibt scharf; Gefahren sind davon ausgenommen (Lesbarkeitsebene). Gegner und Bosse bleiben über eine Schutzmaske scharf und werden von der Vignette kaum abgedunkelt; unscharf wird nur Gelände.
- **Atmosphäre je Level:** Wald warm-golden (Staub, Pollen, Glühwürmchen, Lichtstrahlen), Sumpf grünlich (Sporen, Glühwürmchen, schwache Strahlen), Aschenfrost kalt (Asche, Schnee, aufsteigende Glut, kalte Strahlen). Sumpf und Aschenfrost sind seit 29.11. nicht mehr im Spiel (Nutzerauftrag); ihre Beschreibung bleibt Vorlage für spätere Level der Kampagne.
- **Einstellungen:** „Effektqualität“ skaliert alles Neue (Niedrig: nur Farbgebung und Vignette, 30 % Partikel; Mittel: plus Glühen und Hitzeflimmern, 60 %; Hoch: alles). „Lichtblitze: Reduziert“ senkt Farbumschlag, Farbversatz und Blitze auf 35 %.
- **Leistung:** 60 FPS bei voller Horde und im Bosskampf (perf-Suite) bleiben Pflicht. Entlastung bei großen Horden (über 110 Gegner): Tiefenunschärfe und weites Glühen pausieren, Schwebeteilchen dünnen aus; Gegnerschatten sind ein einziges weiches Sprite statt vier Ellipsen.

### 7.3a Helligkeit des Walds und leuchtende Flora (Nutzerauftrag 29.11.2026)
- Der Wald war nach der Abdunklung vom selben Tag zu dunkel. Jetzt: Helligkeit wie davor, etwas mehr Kontrast, das stärkere Leuchten bleibt. Der Drache muss sich vom Hintergrund abheben.
- Leuchtende Blüten stehen in Lichtungen (fallende Lichttropfen entfallen seit 30.11.2026, dem Nutzer zu detailliert). Ihr Leuchten folgt dem Wetter: bei Wolken, Nebel und Regen offen und hell, in der Sonne fast geschlossen.

### 7.5 Figuren (Ergänzung 26.11. abends)
Ziel: dasselbe HD-2D-Niveau wie Licht und Effekte. Die vorhandenen Sprites bleiben die Grundlage, die Rüstung bleibt unsichtbar. Verbessert wird über Shader, Licht und Effekte:
- **Randlicht** (1 px, auf ganzen Pixeln) auf der Seite zur stärksten Lichtquelle in deren Farbe; ohne nahe Quelle ein schwaches Himmelslicht von oben links;
- **farbiges Licht** von Zaubern und Angriffen über das verstärkbare Weltlicht;
- **weicher Bodenschatten**, bei starkem Licht zusätzlich ein längerer Schatten vom Licht weg;
- **Auren** beim Aufladen schwerer Angriffe und bei starken Fähigkeiten;
- **weißes Trefferaufblitzen** (skaliert mit „Lichtblitze“);
- **Waffenglühen:** ein Lichtfunke läuft über die Klinge, die Stabkugel pulsiert; stärker beim Angriff;
- **Staub und Funken** bei Laufen, Absprung, Landung und Ausweichrolle, je Level in passender Farbe (Erde, Sumpf, Asche).

Wo echte neue Pixel-Grafik nötig wäre (z. B. eigene Lichtseiten-Schattierung, Normal Maps, neue Posen), wird nichts vorgetäuscht; die Anforderungen stehen in [[Assets & Pipeline]].

### 7.4 Ist-Stand (26.11. abends, Abschluss 27.11.)
- **27.11. (Nutzer):** Das Schaustück gefällt, die Richtung ist bestätigt. Das ist keine künstlerische Abnahme einzelner Inhalte; die Review-Einträge des Schaustücks sind zurückgezogen. Das Ausrollen ist beendet und läuft nicht automatisch weiter. Zauber und Passiva sowie Gegner-, Miniboss- und Bossangriffe samt Gefahrenflächen sind herausgelöst und kommen als eigene Aufträge. Offenes: [[Roadmap & Vertical Slice]] 14–16.
- **Grundlage umgesetzt:**
  - `scripts/render_fx` mit den Shadern `sh_fx_bright`, `sh_fx_blur` und `sh_fx_composite` (die Nachbearbeitung des 2D-Levels ist seit 17.12. entfernt, [[Effekte]]);
  - `scripts/fx_particles` (gemeinsames Partikelsystem), `scripts/atmos_fx` (Atmosphäre), `scripts/fx_attacks` (Angriffsdekor);
  - verstärkbares Licht in `atmosphere_draw`.
- **Schaustück** (Richtung bestätigt 27.11.): Drachen-Feueratem im Wald mit neu gestalteter Gefahrenfläche (`vfx_beam_fire_hd`), Feuerball (Schwertmeister), Kettenblitz (Arkanistin), Eisball (Waldläufer), Schwertmeister mit den Figuren-Effekten (`scripts/fx_character`, Shader `sh_fx_char`), Licht und Atmosphäre der drei Level.
- **27.11., Roadmap 14 (Nutzerauftrag „Mach das alles“):** Treffer, Tode, Münzen, Pickups, Level-up, pixelgenaues Wiegen der Pflanzen und die Startwaffen (Sternenorb neu, Spuren, Kreis, Bogen, Hagel, Speed-Lines beim Hieb) laufen über `scripts/fx_world`; kurzes Trefferaufblitzen der Figur (0,12 s, höchstens alle 0,4 s).
- **Noch nicht umgestellt** (nur auf Auftrag des Nutzers, Roadmap 15–16): alle übrigen Zauber und Passiva, die Startwaffen, alle übrigen Boss-, Miniboss- und Gegnerangriffe samt ihrer Gefahrenflächen, Gegnertreffer und -tode, Figuren-Effekte für Arkanistin und Waldläufer im Review, Münzen, Pickups, Level-up, sanft bewegte Vegetation. Liste in [[Roadmap & Vertical Slice]].
## 8. Stilregelwerk (verbindlich seit 03.12.2026, Nutzerauftrag K46)

Ein Regelwerk für alles Sichtbare an Angriffen, Fähigkeiten und Gefahren. Es geht in Grafikfragen den Abschnitten 2, 3a und 7 dieses Dokuments und den VFX-Regeln in [[Fähigkeiten, VFX & Audio]] vor, wo sie widersprechen; die ersetzten Stellen sind dort markiert. Effektregeln im Einzelnen: [[Fähigkeiten, VFX & Audio]] „Stilregelwerk für Effekte“; Bossattacken: [[Boss-Design]] B4; Prüfliste: [[Qualitätsstandard]]; global: [[Leitbild]] G20.

**Arbeitsteilung (Nutzer 03.12.2026; ersetzt am 24.12.2026: Claude gestaltet und baut alles, kein Codex, `AGENTS.md` „Wer gestaltet“; der Rest dieses Absatzes ist Geschichte):** Codex zeichnet alles Gestaltete (Formen von Effekten, Partikelbilder, Einschläge, Schlagbögen, Geschosse, Figuren, Posen). Claude setzt die Regeln technisch um: Licht, zentrale Farben, Ebenen und Zeichenreihenfolge, Tiefe, Zeitablauf, Rangmuster, Einbau. Fehlt ein Bogen, bleibt die bisherige Darstellung, bis er da ist.

**Technikbuch (Nutzer 04.12.2026, K46; ersetzt die Einzelanfertigung je Attacke):** Codex zeichnet wiederverwendbare Grundtechniken und Bausteine in Graustufen; Claude setzt daraus Attacken zusammen und färbt sie über die zentrale Tabelle. Codex beginnt unabhängig von der Farbwahl. Helligkeit kodiert die Farbrampe, Alpha getrennt die Deckkraft. Drei deckungsgleiche Dateien (`ferne`, `kern`, `naehe`), Zellen 512 × 512 (große Formen 1024 × 1024), acht Zeitspalten mit Treffer in Spalte 3; Dauerformen als nahtlose Schleife. Je Grundtechnik Zeilenblöcke für Stufe 1, 6 und 9, Elementzeilen nur bei Formunterschieden. Keine eingebrannten Bodenschatten, Flugbahnen oder Lichtscheine. Verbindlicher vollständiger Lieferauftrag einschließlich Figurenformat: `FirstGame_ArtPack/vfx/AUFTRAG_CODEX_STILREGELWERK_2026-12.md`. Das Dokument „Techniken & Farben“ legt Claude an; kein Spielcode oder Import durch Codex. Vorhandene Hit-Bögen bleiben erhalten; ein neues Drachenmodell nur auf ausdrücklichen Wunsch.

**Maßstab:** dieses Regelwerk und die vom Nutzer gewählte Fassung B (8.2); Octopath Traveler bleibt die Qualitätsrichtung, keine Vorlage (Abschnitt 7, G10; Nutzer 04.12.2026). **Nachschlagewerk** aller Techniken, Bausteine und Farben mit Bildern und der Zuordnung „Attacke → Techniken“: [[Techniken & Farben]].

### 8.1 Mängelverzeichnis (woraus die Regeln folgen)
| Nr. | Was war falsch | Was der Nutzer wollte | Regel |
|---|---|---|---|
| M1 | Warnflächen mit Rand, Füllung und Fokus-Umriss (26.–29.11.) | „Die Attacke ist die Warnung“ (27.11.), keine Marker, keine Randboxen (29.11.) | 8.3, 8.8 |
| M2 | Flache Farbflächen und Randlinien bei Drache und Bossen (29.–30.11.) | Fläche aus Flammensaum, Glutbett, Schleier; keine flachen Flächen | 8.3 |
| M3 | Warnung und Wirkung sahen gleich aus (28.11.) | Warnung blass, Wirkung kräftig | 8.6, 8.8 |
| M4 | Die Gefahrenwarnungen gefallen nicht (03.12.) | im Test alle aus; lesbar ohne Marker | 8.8 |
| M5 | Harte Lichtscheiben: Zauberkreis der Arkanistin, Kreis am Behemoth (Licht der Feuerball-Einschläge am Bosskörper, gestapelt) (03.12.) | keine Scheiben, die wie Flächen wirken | 8.5 |
| M6 | Alte und neue Effekte übereinander (03.12.) | alte Effekte weg, wenn neue dieselbe Attacke zeigen | 8.3 (eine Darstellung je Attacke) |
| M7 | Schwarzer Ring um Treffer (`fx_shock`, K40) | kein dunkler Saum | 8.5, Technik „Druckwelle“ |
| M8 | Fehlende Tiefe: flache Kreise und Bänder (02.12.) | „So wie es da jetzt 3D ist, so möchte ich alles“ | 8.4 |
| M9 | „Wie der Drachenatem“ wurde als Aussehen verstanden (03.12.) | gemeint ist die Technik | 8.9 Vokabular |
| M10 | Effekte zu groß und zu massiv schon auf Stufe 1 (22.–25.11.) | kompakt anfangen, verdient eskalieren | 8.7 |
| M11 | Effekte durch Umfärben eines Bildes (29.11.) | eigene Lagen: Kern, Licht, Volumen, Schatten, Partikel | 8.3 |
| M12 | Gestreckte, unscharfe Sprites (22.–25.11.) | ein Pixelraster | Abschnitt 4 |
| M13 | Frostnova sieht aus wie eine Gefahrenwarnung (03.12.) | eigene Effekte nie in feindlicher Formsprache | 8.2, 8.8 |
| M14 | Blitz in drei Farben: Nutzer „gelb“, Spiel blauweiß, Codex-Bögen lila (03.12.) | eine feste Blitzfarbe, Wahl aus drei Fassungen | 8.2 |
| M15 | Gemalte Schlagbögen in den Posen, doppelte Schlagspur (K40) | Waffen-Hits neutral wie Stahl, Element nur über den Knoten | 8.2 |
| M16 | Endgame-Kettenblitz überstrahlte den Boss weiß (27.11.) | eigene Zauber unter Bossgefahren | 8.5, 8.8 |
| M17 | Fallende Lichttropfen „zu detailliert“, Regen bleibt Striche (30.11.) | ruhige Umgebung, Details an Angriffen | 8.2 Kontrast |
| M18 | Wald zu dunkel bzw. Drache hebt sich nicht ab (29.11.) | dunkle Welt, Effekte und Bosse leuchten heraus | 8.2 Kontrast |
| M19 | Deckender Farbüberzug bei Statuseffekten (22.11.) | Status in der Silhouette | 8.3 |
| M20 | Glutwind fehlt bei den meisten Attacken (02.12.) | wehende Teilchen wo sinnvoll | 8.9 „Glutwind“ |

### 8.2 Farbsystem
- **Eine Quelle:** Alle Farben kommen aus einer zentralen Tabelle (`style_*`, [[Effekte]]); kein Effekt setzt eigene RGB-Werte. Jede Farbe ist eine **Rampe aus vier Tönen**: Kern (fast weiß), Licht, Körper, Schatten.
- **Elementfarben (fest):** Feuer orange (gelbweißer Kern, dunkelroter Schatten); Eis cyan (weißer Kern, tiefblauer Schatten); Blitz blauweiß; Natur/Gift grün; Arkan violett; Stahl ohne Element weiß bis grau; Erde ocker; Licht (heilig) warmes Weißgold.
- **Eigen gegen feindlich:** Die Elementfarbe ist für beide Seiten gleich, unterscheidbar macht sie der **Akzent**:
  - Eigene Effekte: heller Kern, Funken und Bodenlicht im eigenen Akzent; nie der feindliche Akzent, nie die Formsprache gegnerischer Vorzeichen (M13).
  - Feindliche Effekte: dunkler Schatten der Rampe zum feindlichen Akzent verschoben, Rauch und Funken im feindlichen Akzent, Licht etwas kräftiger als eigenes (8.5).
- **Gewählte Fassung: B „Sternlicht“** (Nutzer 04.12.2026, nach der Farbtafel an Techniken): Blitz blauweiß, eigener Akzent Türkisweiß, feindlicher Akzent Magenta. Die Fassungen A „Sonne“ (gelber Blitz, Weißgold/Karmesin) und C „Arkan“ (lila Blitz, Arkan indigo, Silberweiß/Blutrot) sind entfallen. Werte: [[Techniken & Farben]] 4.
- **Klassenfarben** nur für Oberfläche, Begleiter und Auren, nie für Attacken (die sind Stahl oder Element): Held Gold, Arkanistin Violett, Waldläufer Moosgrün, Samurai Indigo.
- **Seltenheit** nur für Ausrüstung (Rahmen, Lichtsäule am Fundort), Stufen nach [[Progression & Builds]]: Weiß (gewöhnlich), Blau (magisch), Gelb (selten), Orange (legendär); Farben aus `equipment_rarity_color`.
- **Kontrast zum Wald bei Regen und Nebel:** Der Wald bleibt in Mitteltönen (gedämpftes Grün und Braun). Kerne von Effekten liegen deutlich über allen Waldtönen, Schatten der Rampen deutlich darunter; feindliche Attacken behalten auch bei Regen und Nebel einen klar sichtbaren hellen Kern und ihren Akzent. Nebel und Regen dämpfen Licht, nie den Kern.

### 8.3 Aufbau jedes Effekts: drei Ebenen
*Gilt seit 20.12.2026 nur für die GameMaker-Fassung (Plan K81). In Godot sind Effekte weiche, leuchtende Partikel und Licht nach [[Fähigkeiten, VFX & Audio]] 3 „Wucht ohne Fülle“; die drei Ebenen bleiben dort als Gedanke (Bodenlicht und Bodenspur, Kern, Funken).*
- **Ferne** (hinten, zuerst gezeichnet): weiches Licht auf dem Boden, Dunst, Schatten, Bodenmal; klein in der Deckkraft, langsam.
- **Kern** (Mitte): die Form der Attacke (Geschoss, Bogen, Säule, Welle) mit Kern, Licht und Körper der Rampe; gezeichnet von Codex.
- **Nähe** (vorn, zuletzt): Funken, Brocken, Splitter, Glutwind; klein, hell, schnell, mit kurzen Spuren.
- **Nie eine flache Fläche, nie Randlinien.** Eine Trefferfläche zeigt sich durch Ebenen und Teilchen, nicht durch Umriss oder Füllung (M1, M2). *Ausnahme seit 13.12.2026: Die eigenen Fähigkeiten der Formen (K62) zeigen Rand und Füllung, wo ihr gewähltes Konzeptbild sie zeigt ([[Formen & Elemente]] 7, [[DECISIONS]]).*
- **Eine Darstellung je Attacke:** Zeigt ein Codex-Bogen eine Attacke, entfallen alle älteren Bilder derselben Attacke (M6).
- **Ein Aussehen für alle Effekte (Nutzer 05.12.2026):**
  - **Eine Pixelgröße:** Jeder Effekt hat die Pixelgröße der Figuren (ein Artpixel = eine Welteinheit), eigene wie die der Gegner und Bosse.
  - **Formen nur von Codex:** Per Code gezeichnete Effektformen (Blöcke, Kreise, Linien als Flamme, Funke, Bolzen, Staub) und die alten gemalten Effekt-Sprites entfallen. Per Code bleibt nur, was keine Effektform ist: Warn- und Trefferflächen, Markierungen, Schatten, Balken und HUD, Licht und Glühen, Wetter, Nachbilder der Figur, Teilchen als Punkte von 1 bis 2 Pixeln.
  - **Kein freier Maßstab:** Kein Effekt wird auf einen Radius skaliert. Eine größere Fläche füllt das Spiel mit mehreren Stücken in Originalgröße oder mit einer eigenen, größeren Zeichnung von Codex. Ringe liegen als Stücke auf dem echten Radius.
  - **Übergang:** Fehlt eine Form, bleibt die alte Darstellung nur als benannter Eintrag der Ausnahmeliste („wartet auf Codex“ oder „Einbau offen“, `tests/tools/vfx/effect_exceptions.json`), nie als Dauerzustand. **Ausnahme Techniken (Nutzer 09.12.2026, eingetragen 10.12.):** Die Techniken der Formen und Elemente (Pixelschwärme „Kern mit Schwarm“) gestaltet und baut Claude selbst, jede nach einem Konzeptbild mit dem OK des Nutzers; sie stehen mit dem Status „Technik (Claude)“ in der Ausnahmeliste und zeichnen Weltpixel in Originalgröße. Die Skript-Prüfung `effects` meldet alles Neue außerhalb der Liste ([[Tests & QA]]).
  - Ersetzt: Gegner-Bögen in zwei- bis dreifacher Größe (`tech_fit`), das Feinraster (4.2), gemalte Tafeln als 2 × 2-Pixel und „fehlt der Bogen, bleibt die alte Darstellung“.
- **Statuseffekte** bleiben in der Silhouette (Glanz, Funken an der Figur), kein deckender Überzug (M19).

### 8.4 3D und Tiefe
- **Schnittband der Samurai (Nutzer 06.12.2026, Fassung C):** Der Druckkamm hat einen breiten dunklen Nachzug, eine helle Schneide mit Kerben und kurze Splitter. Das Spiel erzeugt seine Geometrie aus der tatsächlichen Trefferfläche. Stich, beide Hiebe eines Doppelschnitts und die nachlaufenden Wellen haben eigene Profile und Verläufe in `FirstGame_ArtPack/vfx/stil_2026-12/schnitt/samurai/c/`.
- **Ausnahme für die 120 Spielerfähigkeiten (Nutzer 15.12.2026).** Für diese Fähigkeiten gelten die 3D-Rezepte aus [[Techniken & Farben]] 1. Größe, Licht und Vorrang feindlicher Gefahren bleiben verbindlich.
- **Im Raum aufgebaut (Nutzer 06.12.2026: „alle Attacken in 3D“, gewählt: Pixel-Effekte im Raum, keine 3D-Modelle):** Jeder Effekt besteht aus getrennten Stücken, die das Spiel in den Raum stellt: Das **Bodenstück** liegt flach auf dem Boden, der **Körper** (Ferne, Kern, Nähe) steht aufrecht auf seinem Fußpunkt, **Teilchen** fliegen mit echter Höhe. Die Welt verdeckt die Stücke nach Tiefe, das Weltlicht fällt auf Boden und Ferne. Echte 3D-Körper nur dort, wo ein flaches Stück nicht reicht (Bodenwelle, Strahl, Kuppel). Die Tiefe kommt aus Lage und Ebene, nie aus verschiedenen Pixelgrößen (ersetzt „ferne Ebene klein, nahe groß“ vom 02.12.). Neue Bögen von Codex liefern das Bodenstück als eigene Ebene. Ausnahmen: Die Attacken der Hydra (Nutzer 07.12.2026, [[Boss-Design]] E4) und des Drachen (Nutzer 10.12.2026, [[Boss-Design]] E2a) sind echte 3D-Körper. Für den Drachen werden vor dem Einbau je drei Entwürfe aus wiederverwendbaren Grundtechniken gewählt.
- **Höhe:** Was fliegt, hat einen weichen Bodenschatten, der mit der Höhe kleiner und blasser wird; Geschosse fliegen im Bogen und fallen (Abwurf, Scheitel, Fall), statt flach zu gleiten, wo es zur Attacke passt.
- **Einschlag:** Krater oder Bodenmal, Staubkranz und Brocken, die hochspringen und fallen; der Krater verblasst im Nachklang.
- **Bewegung auf den Spieler zu:** Angriffe, die auf die Kamera zulaufen (nach unten im Bild), werden etwas größer und heller, wegfliegende kleiner und dunkler.
- **Zeichenreihenfolge:** Boden (Ferne) → Schatten → Figuren und Kern nach Tiefe (Fußpunkt) → Nähe → Licht der Welt → Lesbarkeitsebene. Die Figur steht vor oder hinter einem hohen Effekt je nach Fußpunkt.

### 8.5 Licht
- **Nur weiche Ausläufer:** Jede Lichtquelle fällt glatt auf null ab, ohne Kante. Gestapelte Quellen werden weich begrenzt (sanfte Sättigung statt harter Kappung), damit nie eine Scheibe mit Rand entsteht (M5).
- **Obergrenzen:** Lichtradius höchstens das 1,5-fache des Effekts; eigene Effekte höchstens 220 px und halbe Stärke, Bossattacken höchstens 320 px. Kurze Blitze 0,2–0,35 s, höchstens acht gleichzeitig.
- **Kein Stapeln zu einer Fläche:** Gleichartige Lichter im selben Umkreis zählen einmal (das stärkste); Dauerlicht eines Effekts ist schwächer als sein Trefferblitz.
- **Kein dunkler Saum:** Druckwellen und Verzerrungen dunkeln nie ab (M7). Eigene Effekte überstrahlen nie Boss oder Bossgefahr (M16).

### 8.6 Zeitablauf
| Art | Aufbau | Treffer | Nachklang |
|---|---|---|---|
| Auto-Hit | Pose, bis 0,1 s | Kontaktbild | 0,2–0,3 s |
| Fähigkeit | 0,15–0,35 s (sofortige Würfe ohne) | Schadensbild | 0,4–0,8 s, Bodenmal bis 2 s |
| Bossattacke | Vorlaufzeit der Attacke (unverändert) | Beginn der Wirkung | 0,5–1,2 s |
- **Treffer synchron:** Kernblitz (zwei Bilder), Ton, Lichtspitze und Wackeln liegen auf dem Bild, in dem der Schaden fällt, an derselben Uhr (G1).
- Der Aufbau wird von blass zu kräftig, der Treffer ist der hellste Moment, der Nachklang fällt ab (M3).

### 8.7 Rangmuster (alle Fähigkeiten, Auto-Hits nach Knoten)
| Rang | Größe | Ebenen | Teilchen | Licht | Ton |
|---|---|---|---|---|---|
| 1 | Trefferfläche, kompakt | Kern und wenig Nähe | wenige | klein, schwach | eine Lage |
| 2–5 | Trefferfläche | Ferne kommt hinzu (Rang 3) | je Rang mehr | etwas stärker | eine Lage |
| 6 (großer Sprung) | neue Wirkung des Rangs | neue Phase (z. B. zweiter Einschlag, Schweif, Krater) | deutlich mehr | mittlere Blitze | zweite Lage |
| 7–8 | wie 6 | Nachklang länger | mehr | wie 6 | wie 6 |
| 9 | wie 6 | wie 6 (seit 05.12.2026 keine Haki-Fassung mehr, Nutzer: „Haki-Effekt komplett raus“) | wie 6 | wie 6 | wie 6 |
- Größe folgt immer der Trefferfläche (G6, G12); Wachstum entsteht durch Ebenen, Phasen und Teilchen, nicht durch Strecken.
- Codex zeichnet je Grundtechnik die Bögen der Stufen 1 und 6 (Stufe-9-Bögen und Haki-Kranz seit 05.12. ungenutzt); Claude setzt daraus die Fähigkeiten und ihre Ebenen, Teilchenzahl, Licht und Ton je Rang zusammen (Technikbuch, Nutzer 04.12.2026).

### 8.8 Lesbarkeit feindlicher Angriffe ohne Marker
- Der Körper kündigt an (Ausholen, Ansetzen), dann sammelt sich das Element **in der späteren Trefferform**, wird dichter und heller und löst aus (G19).
- Form der Vorzeichen = Trefferfläche (G15); sichere Bereiche bleiben dunkel und ruhig.
- Feindliche Attacken tragen den feindlichen Akzent und sind die hellsten Dinge im Bild; eigene Bodeneffekte bleiben bei Deckkraft ≤ 0,35 und liegen darunter.
- Ob einzelne Attacken doch eine Warnung brauchen, entscheidet der Nutzer nach dem Test (Warnungen sind seit 03.12. aus).

### 8.9 Technik-Vokabular
Die verbindlichen Grundtechniken (Prioritätsfolge, Nutzer 04.12.2026) sind **Flug, Einschlag, Strahl, Fall, Fläche, Welle/Ring, Wirbel, Kette, Aura/Schild, Schlagbogen, Beschwörung**. Bausteine: **Schweif, Kernblitz, Funkenkranz, Krater, Staubkranz, Brockenwurf, Splitter, Druckwelle, Hitzeflimmern, Glutwind, Spiralstrang, Lichtsäule, Bodenmal, Verästelung, Kristallsprung, Rauch, Nachglühen, Haki-Kranz**. Namen gelten auch für Code und Glossar; Codex liefert nur Grafikquellen.

Was jede Technik und jeder Baustein ist (Ebenen, Phasen, Stufen 1/6/9), was das Spiel selbst macht (Höhenschatten, Bogenflug, Licht, Färbung, Zeitablauf), Bilder aus dem Spiel und die Zuordnung „Attacke → Techniken“ stehen im Nachschlagewerk [[Techniken & Farben]] (seit 04.12.2026; ersetzt die Tabelle, die hier stand).
- Die Liste wächst mit; neue Techniken bekommen dort einen Namen und ein Beispiel. Das Glossar im Spiel (K43) zeigt dieselben Namen.
