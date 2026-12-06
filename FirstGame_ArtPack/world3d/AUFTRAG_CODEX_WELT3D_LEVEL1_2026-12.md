# Auftrag an Codex: 3D-Welt für Level 1 „Verzauberter Wald“

Stand 06.12.2026, geschrieben von Claude für Codex. **Mit Paket 1 sofort beginnen.**

Technik, Format und Kamera gelten unverändert aus `AUFTRAG_CODEX_WELT3D_LEVEL2_2026-12.md`, Abschnitte 3 und 4 (Blender 5.3, 1 Einheit = 1 m, Achsen, Ursprung, OBJ-Export, Texturen, Polygone, Biegegewicht, Licht-Marker, `<teil>.json`, Spielkamera). Hier steht nur, was für den Wald dazukommt oder anders ist.

## 0. Entscheidung des Nutzers (06.12.2026)
- Wortlaut: „Das ganze Level 1 soll in 3D gemacht werden, wie der versunkene Tempel. Design und alles soll so aussehen wie die jetzige Pixelgrafik.“
- **Lesart (Claude):** Der Wald wird eine echte 3D-Welt, gebaut und dargestellt wie Level 2. Er bleibt **derselbe Wald**: dieselben Motive, dieselben Farben, dieselbe Stimmung, derselbe Aufbau wie heute im Spiel. Figuren, Gegner, Bosse, Effekte und UI bleiben Pixel-Art.
- **Kein neues Level.** Was heute nicht im Wald steht, kommt nicht hinein. Eigene Ideen gehören als Vorschlag in die README, nicht in die Lieferung.
- Der Nutzer prüft die Lesart an der Stilprobe (Paket 1), bevor der Bausatz in die Breite geht.

## 1. Vorlage: der heutige Wald
- **Bilder aus dem Spiel:** `FirstGame_ArtPack/world3d/level1/referenz/wald_*.jpg` (960 × 540, eigene Aufnahmen aus einem Film, leicht komprimiert; 48 Pixel = 1 m, die Figur ist 80 Pixel hoch). Sie zeigen Licht, Farben und Dichte, so wie der Nutzer den Wald kennt. **Diese Bilder sind der Maßstab für das Aussehen.**
  - `wald_1` Waldboden am Start · `wald_2`, `wald_3` Ruinenplatz mit Säulen, Bogen und Feuerschalen · `wald_4` Dickicht des schließenden Waldes · `wald_5` Bogen, Ahorn, Sträucher · `wald_6`, `wald_7` Hoftor von außen und innen · `wald_8`, `wald_9` Tempelhof mit Siegel und Boss.
  - Die violetten Ovale in `wald_4` bis `wald_6` sind der alte Nebel. Er gehört nicht zur Welt; im 3D-Level stehen dort die vorhandenen Nebelbänke.
- **Alle Requisiten auf einem Blatt:** `referenz/requisiten_heute.png` (pixelgenau, Maßstab 1; im Spiel 0,6- bis 1,25-fach).
- **Quellgrafik:** `FirstGame_ArtPack/environment/master_world/` (`sources/ground.png`, `sources/scenery.png`, je Requisite ein Ordner `spr_master_*`), dazu `sprites/spr_dwp_*`, `sprites/spr_ruin_floor`, `sprites/spr_ruin_seal`.
- **Heutige Verteilung:** `FirstGame_ArtPack/environment/master_world/layout.json` (1087 Requisiten auf 4096 × 4096 Pixeln, also etwa 85 × 85 m).

| Heute im Wald | Anzahl heute | Wird in 3D |
|---|---:|---|
| Waldboden (Erde, Moos, gebrochene Platten, Herbstlaub) | eine Textur | Bodenmaterialien und Decals |
| Eiche, Ahorn, Urbaum, Kiefer | 115 / 54 / 44 / 29 | Bäume, Stamm und Krone getrennt |
| Farn, blaue Blumen, roter Strauch, goldener Busch | 160 / 183 / 152 / 147 | niedrige Pflanzen, schwingen |
| Laubhaufen | 167 | Decals und flache Haufen |
| Felsen, Baumstumpf, Pflasterplatten | 7 / 5 / 10 | Bauteile |
| Säule, Mauerstück, Bogen, Feuerschale | 4 / 4 / 2 / 4 | Ruinenteile, Lichtträger |
| Tempelhof mit vier Toren, Pflaster, Boss-Siegel | entsteht im Lauf | fester Platz des Levels (Bossarena) |
| Dornendickicht, umgestürzter Stamm, Wurzelteppich | wächst ab Minute 25 | Bauteile, die das Spiel zur Laufzeit setzt |
| Fundorte: Ruine, Altar, Quelle, Schrein, Lager | 5 Arten je Lauf | je ein eigenes Bauteil (heute Platzhalter) |

**Was die Motive heute ausmacht (bitte halten):**
- **Bäume:** knorrig und gedrungen, 4–6 m hoch, Krone 4–5,5 m breit. Gewundene, bemooste Stämme mit sichtbarem Wurzelfuß und Steinen daran. Eiche dunkel-türkis mit goldgelben Lichtern, Ahorn leuchtend rot, Kiefer türkis in Etagen, Urbaum mit rotem Wein am Stamm und hängendem Moos.
- **Pflanzen:** 1,2–1,5 m hoch, 1,7–2 m breit; Farn grün, Blumen blau, Strauch rot, Busch gold und orange.
- **Ruinen:** heller, verwitterter Stein mit Moos und rotem Wein. Säule abgebrochen mit Spiralrelief (3 m), Mauerstück mit Fensternische (2,8 m), Bogen mit Schlussstein und Efeu (4,2 m breit, 4,4 m hoch), Feuerschale auf Sockel mit Wappen (2,5 m mit Flamme).
- **Boden:** dunkle Erde mit Moos, unregelmäßige alte Steinplatten, rotes Laub.

## 2. Was der Spieler sehen soll
- Den Wald von heute bei Nacht: dunkler Waldboden mit Moos, Laub und Resten alter Steinplatten, knorrige Bäume, Farne und leuchtend farbige Sträucher (blau, rot, gold), dazwischen Ruinen mit warmen Feuerschalen.
- **Neu ist nur die Tiefe:** Stämme und Kronen stehen wirklich im Raum, die Figur läuft hinter einem Stamm vorbei, das Licht der Feuerschalen liegt auf Boden, Stämmen und Mauern, Vordergrund und Ferne sind leicht unscharf.
- **Aufbau wie heute:** offener Wald mit gewundenen Wegen, fünf Ruinenplätze, Vegetation in Gruppen an deren Rändern, der Tempelhof als Ziel.
- **Spielablauf:** Horden aus allen Richtungen, 30 Minuten. Die meiste Fläche ist frei begehbar; Bäume und Ruinen stehen als Inseln, nicht als Gänge.

## 3. Was beim Wald anders ist als beim Schrein
- **Bäume verdecken das Kampffeld.** Die Kamera schaut von Süden schräg nach unten: Eine Krone in 4 m Höhe verdeckt den Boden bis etwa 3 m nördlich des Stamms.
  - Deshalb je Baum **zwei Materialien**: `<baum>_stamm` (Stamm, Wurzelfuß, dicke Äste) und `<baum>_krone` (Laub und dünne Zweige). Claude blendet Kronen aus, wo sie den Helden und das Kampffeld verdecken.
  - Der Stamm muss auch ohne Krone gut aussehen: gewunden, mit Astgabeln, Rinde, Moos und Wurzelfuß wie heute.
  - Größen wie heute (4–6 m), nicht höher. Die Krone beginnt wie heute bei etwa einem Drittel der Höhe.
- **Laub:** stilisierte, geschlossene Laubmassen mit gemalter Textur; am Rand sind Karten mit **hartem Alpha** erlaubt (Material mit der Endung `_blatt`). Kein halbdurchsichtiges Laub.
- **Der Boden ist überall eben** (z = 0), auch im Tempelhof. Keine Stufen, keine Podeste unter begehbarer Fläche (in Level 2 liegen Bodeneffekte an der Saalkante falsch). Relief nur über Decals, Wurzeln und Steine bis 0,15 m.
- **Bodenmaterialien** nahtlos kachelbar, 1024 × 1024 für 8 × 8 m: `waldboden_erde`, `waldboden_moos`, `waldboden_laub`, `weg_platten` (gebrochene Platten in Erde), `hof_pflaster`. Claude mischt sie im Spiel nach einer Karte (Paket 3), es gibt keine Bodenplatten als Raster.
- **Farben:** die des heutigen Waldes. Die leuchtenden Farben der Sträucher und Blumen kommen aus der Grundfarbe; `_leuchten` nur für die Glut der Feuerschalen.
- **Licht-Marker:** `licht_feuer` an jeder Feuerschale. Die Flamme zeichnet das Spiel (vorhandener Bogen `feuerschale_flamme`).
- **Schwingt:** Kronen, Sträucher, Farne, Blumen (Vertexfarbe Rot = Biegegewicht, wie bei Schilf und Bannern).
- **Vordergrund:** einzelne große Stämme und Felsen für den unteren Bildrand (werden unscharf).

## 4. Lieferpakete (Reihenfolge = Priorität)

### Paket 1: Stilprobe (sofort)
- **Ein Ausschnitt von etwa 24 × 14 m** (eine Kameraansicht), der eine Stelle aus `referenz/` nachstellt:
  - Waldboden mit einem Stück Weg aus gebrochenen Platten, Moos und Laub;
  - zwei Eichen, ein Ahorn, ein Urbaum oder eine Kiefer;
  - Farn, blaue Blumen, roter Strauch, goldener Busch;
  - eine Ruinenecke (Säule, Mauerstück), eine Feuerschale, ein Felsen, ein Baumstumpf;
  - ein Stamm im Vordergrund.
- **Vorschau** aus der Spielkamera mit Figurenattrappe (1,67 m), Nachtlicht wie im Referenzbild, Punktlicht an der Feuerschale:
  - `stilprobe/vorschau_1.png` mit allen Kronen;
  - `stilprobe/vorschau_2.png` mit ausgeblendeten Kronen über dem Kampffeld (so sieht es im Spiel aus);
  - `stilprobe/vergleich.png`: Referenzbild und Vorschau nebeneinander.
- Dazu die verwendeten Teile im Format von Paket 2.
- **Dann anhalten und berichten.** Der Nutzer entscheidet über den Look.

### Paket 2: Bausatz (nach der Entscheidung zur Stilprobe)
- **Boden:** die fünf Materialien aus Abschnitt 3; Decals: Laubhaufen (3), Moos (2), Wurzeln (2), Plattenreste (3), Erdflecken, Pfütze.
- **Bäume** (je Stamm und Krone getrennt): Eiche (3 Varianten), Ahorn (2, Herbstfarben wie heute), Urbaum (2), Kiefer (2); Baumstumpf; umgestürzter Stamm.
- **Pflanzen:** Farn (3 Größen), blaue Blumen (2), roter Strauch (2), goldener Busch (2), Gras- und Krautbüschel bis 0,4 m.
- **Ruinen:** Säule ganz und abgebrochen (2 Höhen), Säulentrommel, Mauerstück 2 m und 4 m, Mauer zerbrochen (2), Bogen, Bogen zerbrochen; Felsen groß (für den Vordergrund) und klein, Geröll.
- **Lichtträger:** Feuerschale auf Sockel mit `licht_feuer`.
- **Tempelhof** (Bossarena, etwa 37 × 27 m; das genaue Maß kommt mit dem Grundriss):
  - Pflaster (`hof_pflaster`) und das Boss-Siegel als Bodenornament (eigenes Motiv, nach `spr_ruin_seal`);
  - Hofrand aus niedrigen, zerbrochenen Mauern und Säulenstümpfen; an der Südseite nichts über 1,2 m;
  - ein Hoftor (5 m breit, viermal verwendet), mit zwei Feuerschalen.
- **Schließender Wald:** Dornendickicht (2 Varianten, etwa 3 m breit und 2 m hoch, undurchdringlich), Wurzelteppich (Decal mit flachen Wurzeln).
- **Fundorte** (je auf 4 × 4 m, Mitte frei für die Figur, ein Licht-Marker): Ruine, Altar, Quelle, Schrein, Lager.
- **Kontaktbogen** `bausatz/uebersicht.png`: alle Teile aus der Spielkamera mit Namen.

### Paket 3: Ausgestaltung des ganzen Levels (sobald Claudes Grundriss liegt)
- **Claude legt ab:** `FirstGame_ArtPack/world3d/level1/grundriss/` (Grundriss als OBJ, Draufsicht, `grundriss.json`) mit begehbarer Fläche, Wegen, den fünf Ruinenplätzen, Baumgruppen, Tempelhof mit Toren, Spawnzonen und Start. Das Level misst etwa 85 × 85 m.
- **Du setzt die Teile** über den Grundriss. Was den Weg versperrt, steht nur dort, wo der Grundriss es vorsieht. Auf begehbarer Fläche nur Flaches (Decals, Pflanzen bis 0,4 m).
- **Export:**
  - `level1/platzierung.json` im Format von Level 2 (Teil, Position in m, Drehung um Z, Skalierung);
  - `level1/bodenkarte.png` (1024 × 1024 für das ganze Level, Norden oben): Rot = Moos, Grün = Laub, Blau = Weg aus Platten, Schwarz = Erde. Der Tempelhof kommt aus dem Grundriss.

## 5. Nachträge zu Level 2 (nach Paket 1, kleine Posten)
- **Fundorte im Schrein:** dieselben fünf Arten (Ruine, Altar, Quelle, Schrein, Lager) im Stil von Level 2, je auf 4 × 4 m mit Licht-Marker. Ablage `level2/bausatz/fundort_<art>/`. Heute stehen dort Platzhalter aus Bausatzteilen.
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
