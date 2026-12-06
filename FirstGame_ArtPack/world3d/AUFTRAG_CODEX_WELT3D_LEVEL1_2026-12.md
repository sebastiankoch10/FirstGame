# Auftrag an Codex: 3D-Welt für Level 1 „Verzauberter Wald“

Stand 06.12.2026, **dritte Fassung** (zweimal am selben Tag geändert), geschrieben von Claude für Codex.

Technik, Format und Kamera gelten unverändert aus `AUFTRAG_CODEX_WELT3D_LEVEL2_2026-12.md`, Abschnitte 3 und 4 (Blender 5.3, 1 Einheit = 1 m, Achsen, Ursprung, OBJ-Export, Texturen, Polygone, Biegegewicht, Licht-Marker, `<teil>.json`, Spielkamera). Hier steht nur, was für den Wald dazukommt oder anders ist.

## Nachtrag der dritten Fassung (Nutzer, 06.12.2026): der Zugang zum Bossplatz wechselt
1. **Der Nutzer:** „Das soll nicht immer gleich sein. Also das soll man von oben rein, mal von unten, mal von links, rechts, je nachdem was man sieht, das soll random sein. Dementsprechend müssen auch die Eingänge anders sein. Das gilt für jedes Level und jedes Mal, wenn das passiert. Also wenn ich in die neue Zone übergehe ab Minute 25.“
2. **Was daraus folgt:** Die Bosslichtung hat **fünf Zugänge** (Süd, West, Ost, Nordwest, Nordost; je 6 m breit). Bis Minute 25 sind alle offen. Ab Minute 25 lässt das Spiel je Lauf einen zufällig offen und verschließt die anderen vier, immer außerhalb des Bildes.
3. **Was du dafür baust** (Abschnitt 4, Paket 2, „Bosslichtung“): fünf Zugänge, die verschieden aussehen, und die Teile, die einen Zugang verschließen.
4. **Der Grundriss liegt** unter `level1/grundriss/` (`draufsicht.png`, `grundriss.json`, `grundriss.obj`), gebaut nach deinen sieben Schauplätzen. Was er enthält und was für Bäume gilt: Abschnitt 4, Paket 3.

## Änderungen gegenüber der ersten Fassung (Nutzer, 06.12.2026)
1. **Kreative Freiheit.** Der Nutzer: „Du sollst den Wald nicht 1:1 so machen, wie er jetzt ist. Hab kreative Freiheit. Mach Sachen, die cool aussehen, Sachen, die vielleicht noch nicht da sind, dann erstell die.“ Die Regel „kein neues Motiv“ ist gestrichen. Der heutige Wald ist der Ausgangspunkt, nicht die Grenze.
2. **Kein Tempelhof im Wald.** Der Tempel wird ein eigenes Level (Level 2, `AUFTRAG_CODEX_WELT3D_TEMPEL_2026-12.md`). Im Wald gibt es stattdessen eine **Bosslichtung** vor dem Außentor des Tempels (Abschnitt 4, Paket 2). Das Tor selbst kommt aus dem Tempel-Bausatz.
3. **Stilprobe frei komponiert** statt eine Stelle nachzustellen; `vergleich.png` entfällt.
4. **Leuchtendes ist erlaubt** (Pflanzen, Pilze, Geisterlichter), ebenso **flaches Wasser**.
5. **Was du schon gebaut hast, bleibt gültig** (Materialien, Bäume, Ruinenstein). Nichts wegwerfen; erweitern.

## 0. Entscheidungen des Nutzers (06.12.2026)
- Level 1 wird eine echte 3D-Welt, gebaut und dargestellt wie der versunkene Tempel. Figuren, Gegner, Bosse, Effekte und UI bleiben Pixel-Art.
- **Drei Level bilden einen Weg:** Level 1 Wald → Level 2 Tempel → Level 3 Versunkener Tempel (das heutige Level 2). Ab Minute 25 führt jedes Level zum Übergang ins nächste: im Wald zum Tor des Tempels.
- **Der Wald soll cool aussehen.** Er bleibt als der Wald dieses Spiels erkennbar (Abschnitt 1), darf aber reicher, größer gedacht und überraschender sein als heute.
- Der Nutzer entscheidet an der Stilprobe (Paket 1) über den Look, bevor der Bausatz in die Breite geht.

## 1. Ausgangspunkt: der heutige Wald
- **Bilder aus dem Spiel:** `FirstGame_ArtPack/world3d/level1/referenz/wald_*.jpg` (960 × 540, eigene Aufnahmen aus einem Film, leicht komprimiert; 48 Pixel = 1 m, die Figur ist 80 Pixel hoch).
  - `wald_1` Waldboden am Start · `wald_2`, `wald_3` Ruinenplatz mit Säulen, Bogen und Feuerschalen · `wald_4` Dickicht des schließenden Waldes · `wald_5` Bogen, Ahorn, Sträucher · `wald_6` bis `wald_9` der heutige Tempelhof (gehört künftig zu Level 2).
  - Die violetten Ovale in `wald_4` bis `wald_6` sind der alte Nebel. Er gehört nicht zur Welt.
- **Alle Requisiten auf einem Blatt:** `referenz/requisiten_heute.png` (pixelgenau, Maßstab 1; im Spiel 0,6- bis 1,25-fach).
- **Quellgrafik:** `FirstGame_ArtPack/environment/master_world/`, dazu `sprites/spr_dwp_*`.

**Was den Wald ausmacht (das soll man wiedererkennen):**
- **Nacht und Zauber:** dunkler Boden, kühles Mondlicht, warme Feuer, leuchtende Farben als Akzente (Rot, Gold, Blau, Türkis).
- **Bäume:** knorrig, gewundene bemooste Stämme mit Wurzelfuß; Eiche dunkel-türkis mit goldgelben Lichtern, Ahorn leuchtend rot, Kiefer türkis in Etagen, Urbaum mit rotem Wein und hängendem Moos.
- **Ruinen des Tempels** liegen verstreut im Wald: heller, verwitterter Stein, Moos, roter Wein, Spiralrelief an Säulen, Feuerschalen mit Wappen.
- **Boden:** dunkle Erde, Moos, alte Steinplatten, rotes Laub.

## 2. Was der Spieler sehen soll
- Einen verzauberten Wald bei Nacht, der Lust macht, ihn zu erkunden: Jede Gegend hat ein eigenes Gesicht, und alle paar Bildschirme steht etwas, das man so noch nicht gesehen hat.
- **Tiefe:** Stämme und Kronen stehen im Raum, die Figur läuft hinter einem Stamm vorbei, Licht liegt auf Boden, Stämmen und Mauern, Vordergrund und Ferne sind leicht unscharf.
- **Schauplätze (Landmarken).** Du entwirfst **mindestens sechs**, jeden mit eigenem Charakter. Angebote, keine Pflichtliste; eigene Ideen sind erwünscht:
  - ein riesiger Urbaum, dessen Wurzeln Bögen bilden, mit Lichtern in der Krone;
  - eine Lichtung mit leuchtenden Pilzen und Blüten, über der Glühwürmchen stehen;
  - ein Bach oder Teich mit Trittsteinen, in dem sich Feuer und Mond spiegeln;
  - ein Steinkreis oder umgestürzte Kolossalstatue des Tempels, halb im Moos versunken;
  - ein gefallener Riesenstamm, hohl, als Tor über einem Weg;
  - ein alter Prozessionsweg mit Laternenpfeilern, der zum Tempel führt;
  - ein Hain roter Ahornbäume, dessen Boden unter Laub verschwindet.
- **Die Bosslichtung** am Nordrand: der größte Schauplatz, vor dem Tor des Tempels (Paket 2).
- **Spielablauf:** Horden aus allen Richtungen, 30 Minuten. Die meiste Fläche ist frei begehbar; Bäume, Felsen und Ruinen stehen als Inseln, nicht als Gänge. Jeder Schauplatz hat eine freie Mitte zum Kämpfen.

## 3. Was beim Wald anders ist als beim Schrein
- **Lesbarkeit zuerst.** Die Pixelfiguren müssen sich überall vom Boden abheben: begehbarer Boden bleibt dunkel und ruhig, Farbe und Leuchten sitzen an Rändern, in Inseln und in der Höhe. Kein leuchtender Teppich unter dem Kampf.
- **Bäume verdecken das Kampffeld.** Die Kamera schaut von Süden schräg nach unten: Eine Krone in 4 m Höhe verdeckt den Boden bis etwa 3 m nördlich des Stamms.
  - Deshalb je Baum **zwei Materialien**: `<baum>_stamm` (Stamm, Wurzelfuß, dicke Äste) und `<baum>_krone` (Laub und dünne Zweige). Claude blendet Kronen aus, wo sie den Helden und das Kampffeld verdecken.
  - Der Stamm muss auch ohne Krone gut aussehen: gewunden, mit Astgabeln, Rinde, Moos und Wurzelfuß.
  - Gewöhnliche Bäume 4–6 m. **Riesen sind erlaubt** (Urbaum bis 14 m), wenn sie als Insel stehen und ihre Krone hoch ansetzt; sie zählen als Schauplatz.
- **Laub:** stilisierte, geschlossene Laubmassen mit gemalter Textur; am Rand Karten mit **hartem Alpha** (Material mit der Endung `_blatt`). Kein halbdurchsichtiges Laub.
- **Der Boden ist überall eben** (z = 0). Keine Stufen oder Podeste unter begehbarer Fläche (in Level 2 liegen Bodeneffekte an der Saalkante falsch). Relief nur über Decals, Wurzeln und Steine bis 0,15 m. Höhe entsteht durch das, was am Rand und auf Inseln steht.
- **Bodenmaterialien** nahtlos kachelbar, 1024 × 1024 für 8 × 8 m: `waldboden_erde`, `waldboden_moos`, `waldboden_laub`, `weg_platten` (alte Platten in Erde) und weitere nach deinem Entwurf. Claude mischt sie nach einer Karte (Paket 3); es gibt kein Plattenraster.
- **Wasser** nur als flache, begehbare Fläche (knöcheltief wie im Schrein). Du gestaltest Ufer, Steine und Pflanzen; die Wasserfläche und die Spiegelung macht Claude.
- **Licht-Marker:** `licht_feuer` (Feuerschalen, Laternen mit Flamme), neu `licht_pflanze` (kühles Leuchten von Pilzen, Blüten, Moos) und `licht_geist` (schwebende Lichter). Farbe und Reichweite schlägst du in der `<teil>.json` vor. Flammen und schwebende Lichtpunkte zeichnet das Spiel; `_leuchten`-Texturen für alles, was selbst glimmt.
- **Schwingt:** Kronen, Sträucher, Farne, Blumen, hängendes Moos, Lampions (Vertexfarbe Rot = Biegegewicht).
- **Vordergrund:** einzelne große Stämme, Wurzeln und Felsen für den unteren Bildrand (werden unscharf).

## 4. Lieferpakete (Reihenfolge = Priorität)

### Paket 1: Stilprobe
- **Ein Ausschnitt von etwa 24 × 14 m** (eine Kameraansicht), frei komponiert. Er soll zeigen, wie gut der Wald aussehen kann:
  - Waldboden mit einem Stück altem Weg, Moos und Laub;
  - drei bis vier Bäume verschiedener Art, Pflanzen in Gruppen;
  - eine Ruinenecke mit Feuerschale;
  - **ein neues Motiv deiner Wahl**, das es heute nicht gibt (zum Beispiel leuchtende Pilze, ein Wurzelbogen, ein Stück Bach);
  - ein Stamm oder Fels im Vordergrund.
- **Vorschau** aus der Spielkamera mit Figurenattrappe (1,67 m), Nachtlicht, Punktlichter an den Markern:
  - `stilprobe/vorschau_1.png` mit allen Kronen;
  - `stilprobe/vorschau_2.png` mit ausgeblendeten Kronen über dem Kampffeld (so sieht es im Spiel aus).
- **Dazu in der README:** deine Liste der geplanten Schauplätze (je ein Satz) und der neuen Motive.
- Die verwendeten Teile im Format von Paket 2.
- **Dann anhalten und berichten.** Der Nutzer entscheidet über den Look.

### Paket 2: Bausatz (nach der Entscheidung zur Stilprobe)
- **Boden:** Materialien aus Abschnitt 3; Decals: Laubhaufen, Moos, Wurzeln, Plattenreste, Erdflecken, Pfütze, Pilzringe.
- **Bäume** (Stamm und Krone getrennt): Eiche (3 Varianten), Ahorn (2), Urbaum (2), Kiefer (2), dazu neue Arten nach deinem Entwurf; Baumstumpf, umgestürzter Stamm, Wurzelbogen.
- **Pflanzen:** Farn, Blumen, Sträucher, Büsche in Varianten, Gras- und Krautbüschel bis 0,4 m, Leuchtendes (Pilze, Blüten).
- **Ruinen des Tempels:** Säule ganz und abgebrochen, Säulentrommel, Mauerstücke, Bogen ganz und zerbrochen, Statuenreste; Felsen groß und klein, Geröll.
- **Lichtträger:** Feuerschale auf Sockel, Laternenpfeiler; was sonst leuchtet.
- **Schauplätze:** die Teile deiner Landmarken, Unikate als eigene Teile.
- **Bosslichtung** (freie Fläche 34,6 × 24,6 m; Maße und Lage in `grundriss.json`, Feld `bossarena`):
  - ein Boden, der sie als besonderen Ort zeigt (dein Entwurf; er bleibt eben und ruhig genug für Warnflächen der Bosse);
  - ein Rand aus dem Wald selbst, 1,4 m tief: Riesenwurzeln, alte Bäume, stehende Steine. An der Südseite nichts über 1,2 m;
  - **fünf Zugänge** von 6 m (Feld `tore`: Süd, West, Ost, Nordwest, Nordost). Jeder sieht anders aus und ist von weitem als Eingang lesbar, zum Beispiel ein Wurzelbogen, zwei stehende Steine, ein Paar Laternenpfeiler am Ende des Laternenpfads. Was einen Zugang rahmt, steht neben der Öffnung, nicht in ihr. Am Südzugang nur Offenes (Pfeiler, Bogen), nichts Geschlossenes über 1,2 m;
  - **Verschluss der Zugänge:** Dornendickicht oder Wurzelgeflecht, das eine Öffnung ganz füllt und auf einen Blick sagt: Hier geht es nicht durch. Das Spiel setzt ihn ab Minute 25 in die vier Zugänge, die zu bleiben.
    - Teile `verschluss_a` und `verschluss_b` (2,5 bis 3 m hoch) und `verschluss_sued` (höchstens 1,2 m hoch, für den Südzugang);
    - je 6 m breit und höchstens 1,4 m tief; Ursprung in der Mitte am Boden, die Breite entlang X. Das Spiel dreht das Teil in die Richtung des Zugangs;
  - in der Mitte der Nordseite steht das **Außentor des Tempels** (Element `boss_schaustueck`: 12 m breit, vom Rand der Lichtung bis zum Waldrand). Das Tor baust du im Tempel-Auftrag; hier nur der Weg aus alten Platten, der darauf zuführt, und was der Wald davor getan hat (Wurzeln, Wein, umgestürzte Wächterfigur).
- **Schließender Wald:** Dornendickicht (2 Varianten, etwa 3 m breit und 2 m hoch, undurchdringlich), Wurzelteppich (Decal mit flachen Wurzeln). Das Spiel setzt sie ab Minute 25 zur Laufzeit.
- **Fundorte** (je auf 4 × 4 m, Mitte frei für die Figur, ein Licht-Marker): Ruine, Altar, Quelle, Schrein, Lager.
- **Kontaktbogen** `bausatz/uebersicht.png`: alle Teile aus der Spielkamera mit Namen.

### Paket 3: Ausgestaltung des ganzen Levels (nach dem Bausatz; der Grundriss liegt)
- **Der Grundriss** liegt unter `FirstGame_ArtPack/world3d/level1/grundriss/` (`grundriss.obj`, `draufsicht.png`, `grundriss.json`). Das Level misst 85,33 × 85,33 m, begehbar sind 78 × 78 m. Die Felder der `grundriss.json`:
  - `plaetze`: deine sieben Schauplätze mit Mitte und Radius der freien Fläche;
  - `elemente`: alles, was den Weg versperrt (Rand, Ruinenmauern, Felsen, Wurzelpfeiler, Stamm des Urbaums, gestürzte Wächterfigur, Laternenpfeiler, Bäume);
  - `wege` (Laternenpfad und Pfade zu den Schauplätzen als Linien mit Breite) und `wasserflaechen` (Spiegelbach): Vorlage für Boden- und Wasserkarte;
  - `bossarena`, `tore`, `spawnzonen` (bleiben frei) und `start`.
- **Bäume:** Ein Stamm steht nur auf einem Element der Art `baum` (ein Stamm, Radius 0,5 m) oder `hain` (Insel aus zwei bis vier Stämmen mit Unterholz). Ob Stämme den Weg versperren, entscheidet der Nutzer noch; so geht beides. Brauchst du mehr oder andere Bäume, nenne Ort und Radius im Bericht; sie kommen in den Grundriss.
- **Der Grundriss ist Werkzeug, kein Gesetz.** Passt ein Schauplatz nicht in seinen Platz, nenne im Bericht, was wo wie groß sein soll. Dann wird der Grundriss angepasst und nicht dein Entwurf beschnitten.
- **Du setzt die Teile** über den Grundriss. Was den Weg versperrt, steht nur dort, wo der Grundriss es vorsieht. Auf begehbarer Fläche nur Flaches (Decals, Pflanzen bis 0,4 m).
- **Export:**
  - `level1/platzierung.json` im Format von Level 2 (Teil, Position in m, Drehung um Z, Skalierung);
  - `level1/bodenkarte.png` (1024 × 1024 für das ganze Level, Norden oben): Rot = Moos, Grün = Laub, Blau = Weg aus Platten, Schwarz = Erde; weitere Materialien in einer zweiten Karte `bodenkarte_2.png` mit Legende in der README;
  - `level1/wasserkarte.png` (gleiche Größe): Weiß = flaches Wasser.

## 5. Nachträge zum versunkenen Tempel (heutiges Level 2; kleine Posten, nach Paket 1)
- **Fundorte:** dieselben fünf Arten (Ruine, Altar, Quelle, Schrein, Lager) im Stil des versunkenen Tempels, je auf 4 × 4 m mit Licht-Marker. Ablage `level2/bausatz/fundort_<art>/`. Heute stehen dort Platzhalter aus Bausatzteilen.
- **`bodenplatte_schief`:** Die Normale einer Seitenfläche weicht ab. Teil korrigiert neu exportieren (gleicher Name, gleiche Maße).

## 6. Ablage
- `FirstGame_ArtPack/world3d/level1/` mit `stilprobe/`, `bausatz/<teil>/`, `materialien/<name>/`, `quellen/` (`.blend`, Skripte), `README.md` (Teiletabelle wie bei Level 2). `referenz/` und `grundriss/` kommen von Claude.
- Namen klein, ohne Umlaute.

## 7. Verbote
- Nichts aus anderen Spielen kopieren oder nachbauen. Keine fremden Assets, keine Fotos.
- Keine Spielwerte, kein Spielcode, keine GameMaker-Ressourcen (`sprites/`, `scripts/`, `objects/`, `datafiles/`, `FirstGame.yyp`), kein Import, kein Push.
- Gelieferte Ordner von Level 2 nicht ändern, außer den beiden Posten in Abschnitt 5.
- Kollision modellierst du nicht; sie kommt aus Claudes Grundriss.
- Eigene Dateien auf `entwicklung` committen (`[Codex] …`). Vorher `git status` prüfen; fremde, nicht committete Änderungen weder überschreiben noch mitcommitten.

## 8. Bericht
- Nach jedem Paket kurz: was fertig ist, was unsicher ist, was als Nächstes kommt; eine Zeile oben in `docs/LOG.md`.
- Export und Format als PASS / FAIL, Einbau und Laufzeit als NOT RUN.
- Die künstlerische Abnahme macht der Nutzer.
