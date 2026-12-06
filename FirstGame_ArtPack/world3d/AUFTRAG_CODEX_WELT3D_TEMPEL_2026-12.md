# Auftrag an Codex: 3D-Welt für Level 2 „Tempel“ (Arbeitstitel)

Stand 06.12.2026, **zweite Fassung** (am selben Tag ergänzt), geschrieben von Claude für Codex. Beginnen, sobald die Stilprobe des Waldes (`AUFTRAG_CODEX_WELT3D_LEVEL1_2026-12.md`, Paket 1) abgegeben ist.

Technik, Format und Kamera gelten unverändert aus `AUFTRAG_CODEX_WELT3D_LEVEL2_2026-12.md`, Abschnitte 3 und 4. Die Zusätze aus dem Wald-Auftrag, Abschnitt 3, gelten auch hier (ebener Boden, Lesbarkeit zuerst, Laub mit hartem Alpha, Stamm und Krone getrennt, Licht-Marker, flaches Wasser).

## Nachtrag der zweiten Fassung (Nutzer, 06.12.2026): der Zugang zum Bossplatz wechselt
1. **Der Nutzer:** „Das soll nicht immer gleich sein. Also das soll man von oben rein, mal von unten, mal von links, rechts, je nachdem was man sieht, das soll random sein. Dementsprechend müssen auch die Eingänge anders sein. Das gilt für jedes Level und jedes Mal, wenn das passiert. Also wenn ich in die neue Zone übergehe ab Minute 25.“
2. **Was daraus folgt:** Die Halle des Abstiegs hat **fünf Zugänge** (Süd, West, Ost, Nordwest, Nordost; je 6 m breit). Bis Minute 25 sind alle offen. Ab Minute 25 lässt das Spiel je Lauf einen zufällig offen und verschließt die anderen vier, immer außerhalb des Bildes.
3. **Was du dafür baust** (Abschnitt 4, Paket 2, „Tore“): Hallentore mit Rahmen und Verschluss.
4. **Der Grundriss liegt schon** unter `tempel/grundriss/` (`draufsicht.png`, `grundriss.json`, `grundriss.obj`), gebaut nach deinen sechs Orten aus der Stilprobe. Den Nordosthof belegst du frei.
5. **Im versunkenen Tempel** (Ordner `level2/`) ist dafür nichts zu tun: Seine vier Tore haben Flügel, das Spiel schließt sie selbst.

## 0. Entscheidung des Nutzers (06.12.2026)
- **Drei Level bilden einen Weg:** Level 1 Wald → **Level 2 Tempel** → Level 3 Versunkener Tempel.
  - Das heutige Level 2 („Versunkener Schrein“, Ordner `world3d/level2/`) wird Level 3. Es bleibt, wie es ist.
  - Dieser Auftrag ist das neue Level dazwischen.
- **Übergänge:** Im Wald führt der Weg ab Minute 25 zum Tor des Tempels. Im Tempel führt er ab Minute 25 zum **Abstieg in den versunkenen Tempel**.
- **Kreative Freiheit** wie beim Wald: „Mach Sachen, die cool aussehen, Sachen, die vielleicht noch nicht da sind.“
- Richtung, Qualität und Verbote wie im Auftrag zu Level 2, Abschnitt 0 (Pixelfiguren in einer 3D-Welt; nichts aus anderen Spielen nachbauen).

## 1. Ausgangspunkt
- **Der heutige Tempelhof im Wald:** `FirstGame_ArtPack/world3d/level1/referenz/wald_6` bis `wald_9` (Hoftor, Mauern mit Nischen und rotem Wein, Pflaster, Feuerschalen, Boss-Siegel). Das ist der Keim, nicht das Maß: Der Tempel wird ein ganzes Level und soll viel mehr sein als dieser Hof.
- **Die Ruinen im Wald** (dein Ruinenstein, Säulen mit Spiralrelief, Feuerschalen mit Wappen) sind Trümmer dieses Tempels. Derselbe Stein, dieselbe Ornamentik, hier in groß und besser erhalten.
- **Der versunkene Tempel** (`world3d/level2/`: Kalkstein, türkises Wasser, Korallen, Saal mit Fliesen, Teppich, Bannern, Wächterstatue) liegt unter diesem Tempel. Wer Level 2 gespielt hat, soll in Level 3 dieselbe Baukunst wiedererkennen.

## 2. Was der Spieler sehen soll
- Einen großen Tempel mitten im Wald, bei Nacht, halb verfallen und vom Wald zurückerobert. **Offene Höfe und dachlose Hallen** unter freiem Himmel, Säulengänge, Treppenfronten, Statuen.
- **Licht:** warmes Feuer auf hellem Stein gegen blaue Nacht; mehr Feuer als im Wald (Feuerschalen, Fackeln, Kerzenfelder).
- **Der Wald dringt ein:** Wurzeln sprengen das Pflaster, ein Baum wächst durch eine eingestürzte Halle, rotes Laub liegt in den Ecken, Wein an den Mauern.
- **Je weiter nach Norden, desto nasser:** Rinnsale, Becken, feuchter Stein, erste leuchtende Korallen und Blüten. Der versunkene Tempel kündigt sich an.
- **Ein Weg von Süd nach Nord** durch Orte mit eigenem Gesicht. Angebote, keine Pflichtliste; eigene Ideen sind erwünscht:
  - **Vorhof** hinter dem Außentor (Start): Feuerschalen, ein Paar Wächterfiguren;
  - **Haupthof** mit dem großen Bodensiegel, Säulengänge an den Seiten;
  - **Garten**, verwildert, mit einem alten Baum in der Mitte;
  - **Beckenhof** mit flachem Wasser, in dem sich die Feuer spiegeln;
  - **Kerzenhalle** ohne Dach, mit Bannern und Hunderten Kerzen;
  - **Halle des Abstiegs** im Norden (Bossarena): dachlos, am Nordende die große Treppe nach unten, aus der türkises Licht heraufscheint.
- **Unterschied zu den Nachbarn:** Im Wald herrscht die Pflanze und der Stein ist Gast; hier herrscht der Stein und die Pflanze ist Gast. Der versunkene Tempel ist kühl, nass und türkis; dieser ist trocken, warm und golden.

## 3. Was beim Tempel gilt
- **Spielablauf:** Horden aus allen Richtungen, 30 Minuten. Die meiste Fläche ist offen; Durchgänge mindestens 4 m; Säulen, Becken und Mauerreste stehen als Inseln in großen Höfen, nicht als Gänge.
- **Kein Dach über begehbarer Fläche.** Hallen sind eingestürzt oder offen; Decken nur als Reste am Rand (Balken, Bogenansätze).
- **Hohe geschlossene Wände nur im Norden und an den Seiten.** An der Südkante eines Hofs nichts Geschlossenes über 1,2 m (sonst verdeckt es die Figur); dort Säulenstümpfe, Brüstungen, Bögen.
- **Der Boden ist überall eben** (z = 0), auch in der Halle des Abstiegs. Treppen und Terrassen nur als Kulisse am Rand; die Treppe des Abstiegs beginnt hinter der begehbaren Fläche.
- **Lesbarkeit zuerst:** Pflaster ruhig und eher dunkel, Ornamente flach und kontrastarm, wo gekämpft wird. Das Bodensiegel darf auffallen, muss aber Warnflächen der Bosse tragen können.
- **Wiederverwenden statt kopieren:** Teile aus dem Wald (`level1/bausatz/`) und aus dem versunkenen Tempel (`level2/bausatz/`) darfst du in der Platzierung verwenden; nenne sie dort mit ihrem Ordner (zum Beispiel `level1/eiche_a`). Keine Kopien anlegen.
- **Licht-Marker:** `licht_feuer`, `licht_kerze`, `licht_laterne`, `licht_koralle`, `licht_pflanze`; neue Arten mit Vorschlag für Farbe und Reichweite in der `<teil>.json`.

## 4. Lieferpakete (Reihenfolge = Priorität)

### Paket 1: Stilprobe
- **Ein Ausschnitt von etwa 24 × 14 m** (eine Kameraansicht) aus dem Haupthof:
  - Pflaster mit einem Stück des Bodensiegels, von einer Wurzel aufgebrochen;
  - ein Stück Säulengang, eine Mauer mit Nische im Norden, eine Treppenfront am Rand;
  - zwei Feuerschalen, eine Statue;
  - ein Baum oder Wein, der eindringt;
  - ein Säulenstumpf im Vordergrund.
- **Vorschau** aus der Spielkamera mit Figurenattrappe (1,67 m), Nachtlicht, Punktlichter an den Markern: `stilprobe/vorschau_1.png` …
- **Dazu in der README:** deine Liste der geplanten Orte (je ein Satz).
- Die verwendeten Teile im Format von Paket 2.
- **Dann anhalten und berichten.** Der Nutzer entscheidet über den Look.

### Paket 2: Bausatz (nach der Entscheidung zur Stilprobe)
- **Boden:** Materialien (Hofpflaster, Hallenfliesen, feuchter Stein im Norden), das große Bodensiegel als eigenes Motiv, Decals (Risse, Moos, Laub, Wurzeln, Wasserlauf, Ruß um Feuerstellen).
- **Mauern und Fronten:** Außenmauer, Hofmauern ganz und zerbrochen, Nischen, Fenster, Treppenfronten, Brüstungen.
- **Säulen und Bögen:** Säulengang (Stück, Ecke, Ende), Säulen ganz und abgebrochen, Trommeln, Bögen ganz und zerbrochen, Gebälkreste.
- **Tore:**
  - **Außentor** (Hauptstück, etwa 12 m breit): die Schauseite zum Wald, monumental, überwuchert, mit geschlossenen Torflügeln (Rahmen und Flügel getrennt). Es steht in Level 1 am Nordrand der Bosslichtung; seine Innenseite ist der Start von Level 2.
  - Hoftore zwischen den Höfen (5 m, offen).
  - **Hallentore** für die fünf Zugänge der Halle des Abstiegs (Öffnung 6 m; Feld `tore` im Grundriss):
    - `hallentor_rahmen`: steht immer und darf je Zugang anders aussehen (Varianten). Am Südzugang nur Pfeiler oder ein offener Bogen, nichts Geschlossenes über 1,2 m;
    - der Verschluss als eigenes Teil, das die Öffnung ganz füllt: `verschluss_a` und `verschluss_b` (geschlossene Torflügel oder Fallgitter) und `verschluss_sued` (höchstens 1,2 m hoch oder ein Gitter aus Stäben, durch das man die Figur sieht);
    - Verschluss 6 m breit und höchstens 0,8 m tief; Ursprung in der Mitte am Boden, die Breite entlang X. Das Spiel dreht das Teil in die Richtung des Zugangs.
- **Abstieg** (Hauptstück, Nordende der Bossarena): große Treppe nach unten zwischen zwei Wächterfiguren, mit einem Gitter oder Siegelstein, der sie verschließt (eigenes Teil, damit das Spiel ihn öffnen kann); unten Wasser und türkises Leuchten (`_leuchten`, `licht_koralle`).
- **Ausstattung:** Statuen (ganz, zerbrochen), Altar, Banner (schwingt), Kerzenfelder, Becken und Wasserrinnen (die Wasserfläche macht Claude), Opferschalen, Trümmer.
- **Lichtträger:** Feuerschale groß, Fackelhalter an der Wand, Kerzengruppen, jeweils mit Licht-Marker.
- **Der Wald im Tempel:** aufgebrochenes Pflaster mit Wurzel, Wein für Mauern, Laubhaufen; Bäume aus dem Wald-Bausatz.
- **Fundorte** (je auf 4 × 4 m, Mitte frei, ein Licht-Marker): Ruine, Altar, Quelle, Schrein, Lager.
- **Vordergrund:** große Säulenstümpfe, Statuenfragmente, Mauerecken für den unteren Bildrand.
- **Kontaktbogen** `bausatz/uebersicht.png`.

### Paket 3: Ausgestaltung des ganzen Levels (nach dem Bausatz; der Grundriss liegt)
- **Der Grundriss** liegt unter `FirstGame_ArtPack/world3d/tempel/grundriss/` (`grundriss.obj`, `draufsicht.png`, `grundriss.json`). Das Level misst 85,33 × 85,33 m, begehbar sind 78 × 78 m. Die Felder sind dieselben wie beim Wald: `plaetze` (deine sechs Orte und der freie Nordosthof), `elemente`, `wege`, `wasserflaechen` (Becken), `bossarena`, `tore`, `spawnzonen`, `start`.
  - Das Element `boss_schaustueck` ist der Abstieg: 14 m breit, vom Nordrand der Halle bis zur Außenmauer.
  - Der Vorhof endet an einer niedrigen Brüstung mit drei Öffnungen von 8 m.
- **Der Grundriss ist Werkzeug, kein Gesetz.** Passt ein Ort nicht in seinen Platz, nenne im Bericht, was wo wie groß sein soll. Dann wird der Grundriss angepasst und nicht dein Entwurf beschnitten.
- **Du setzt die Teile** über den Grundriss. Was den Weg versperrt, steht nur dort, wo der Grundriss es vorsieht.
- **Export:** `tempel/platzierung.json`, `tempel/bodenkarte.png` und `tempel/wasserkarte.png` wie beim Wald (Legende der Bodenkarte in der README).

## 5. Ablage
- `FirstGame_ArtPack/world3d/tempel/` mit `stilprobe/`, `bausatz/<teil>/`, `materialien/<name>/`, `quellen/`, `README.md`. `grundriss/` kommt von Claude.
- Der Ordner heißt nach der Welt, nicht nach der Levelnummer, weil `level2/` vom versunkenen Tempel belegt ist. Namen klein, ohne Umlaute.

## 6. Verbote
- Nichts aus anderen Spielen kopieren oder nachbauen. Keine fremden Assets, keine Fotos.
- Keine Spielwerte, kein Spielcode, keine GameMaker-Ressourcen, kein Import, kein Push.
- Die Ordner `level1/` und `level2/` in diesem Auftrag nicht ändern.
- Kollision modellierst du nicht; sie kommt aus Claudes Grundriss.
- Eigene Dateien auf `entwicklung` committen (`[Codex] …`). Vorher `git status` prüfen; fremde, nicht committete Änderungen weder überschreiben noch mitcommitten.

## 7. Bericht
- Nach jedem Paket kurz: was fertig ist, was unsicher ist, was als Nächstes kommt; eine Zeile oben in `docs/LOG.md`.
- Export und Format als PASS / FAIL, Einbau und Laufzeit als NOT RUN.
- Die künstlerische Abnahme macht der Nutzer.
