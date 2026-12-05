# Auftrag an Codex: 3D-Welt für Level 2 „Versunkener Schrein“ (Arbeitstitel)

Stand 05.12.2026, geschrieben von Claude für Codex. **Mit Paket 1 sofort beginnen.**

## 0. Entscheidung des Nutzers (05.12.2026)
- **Die Welt wird 3D. Figuren, Gegner, Bosse, Effekte und UI bleiben Pixel-Art.**
- Level 2 ist das erste 3D-Level. Der Wald (Level 1) bleibt vorerst 2D.
- **Richtung:** Dragon Quest III HD-2D. Der Nutzer: „genau so … nicht 1:1 kopieren, aber inspirieren lassen“.
  - Referenzbilder liegen lokal in `FirstGame_ArtPack/reference/dragonquest/` (`dq_1.png` überfluteter Schrein, `dq_2.png` Ruinen mit Laterne, `dq_3.png` Palastsaal).
  - Die Bilder sind nicht versioniert und dürfen nie ins Spiel.
- **Nichts nachbauen:** keine Grundrisse, Ornamente, Bodenmuster, Figuren oder Farbschemata aus Dragon Quest.
  Übernommen werden nur Qualität, Stimmung und die Technik „Pixelfiguren in einer 3D-Welt“.

## 1. Was der Spieler sehen soll
- Ein versunkener Tempel bei Nacht.
  - Knöcheltiefes, klares, türkises Wasser über alten Steinplatten. Lichtnetze (Kaustik) wandern über den Boden.
  - Violett und blau leuchtende Korallen- und Blütenbüschel.
  - Säulen, Bögen, zerbrochene Mauern, umgestürzte Säulentrommeln, Moos und Algen.
- **Licht:** warme Feuerschalen und Laternen gegen kühles Blau, Lichtsäulen von oben, schwebende Funken.
- **Vordergrund:** Große Felsen und Ruinen am unteren Bildrand, unscharf. Die Tiefenunschärfe macht das Spiel.
- **Bossarena:** In der Mitte ein **Heiligtum mit vier Toren**, innen ein Saal mit gemusterten Fliesen, einer Teppichbahn, Kerzenleuchtern und Bannern.
  - Es übernimmt die Rolle, die im Wald der Tempelhof hat.
- **Spielablauf:** Horden aus allen Richtungen, 30 Minuten.
  - Die Wege müssen breit sein: mindestens 4 m, die meiste Fläche offen.
  - Säulen und Ruinen stehen als Inseln in großen Wasserflächen, nicht als enge Gänge.

## 2. Arbeitsteilung
- **Du (Codex) gestaltest alles, was man sieht:** Bauteile, Texturen, Dekor, Stilprobe; später die Ausgestaltung des ganzen Levels über Claudes Grundriss (Paket 3).
- **Claude baut die Technik:**
  - 3D-Darstellung in GameMaker, Kamera, Laden der Modelle;
  - Licht (echte Lichtquellen an deinen Licht-Markern), Wasseroberfläche (Shader), Nebel, Tiefenunschärfe;
  - Kollision und begehbare Fläche, Grundriss (graue Klötze), Spielablauf, Einbau, Tests.
- **Kollision modellierst du nicht.** Sie kommt aus Claudes Grundriss.

## 3. Werkzeug und technische Vorgaben (verbindlich)
- **Blender 5.3** ist installiert: `C:\Program Files\Blender Foundation\Blender 5.3\blender.exe`.
  - Ohne Oberfläche per Skript: `blender.exe -b -P <skript.py>`. Skripte und `.blend`-Quellen mitliefern.
- **Einheiten:** 1 Blender-Einheit = 1 m. Im Spiel gilt 1 m = 48 Welteinheiten.
  - Eine Figur ist 80 Welteinheiten hoch, also 1,67 m.
  - Türen mindestens 2,5 m hoch, Durchgänge mindestens 4 m breit.
- **Achsen:** Z zeigt nach oben, −Y nach Süden (zur Kamera), +X nach Osten.
- **Ursprung** jedes Teils: Mitte der Grundfläche auf Bodenhöhe (z = 0). Raster 1 m; Bodenplatten 2 × 2 m.
- **Export** je Teil als OBJ mit MTL, trianguliert, mit Normalen und UVs, Modifikatoren angewandt:
  - Aufruf: `bpy.ops.wm.obj_export(filepath=…, forward_axis='Y', up_axis='Z', export_triangulated_mesh=True, export_normals=True, export_uv=True, export_materials=True, export_selected_objects=True, apply_modifiers=True)`.
  - Diese Achsen behalten die Blender-Koordinaten bei; die Umrechnung macht Claude.
- **Texturen** als PNG (sRGB), Kantenlänge eine Zweierpotenz (256–2048).
  - **Texeldichte** ca. 96 Texel je Meter.
  - **Kachelbare Materialien** (Bodenstein, Mauerwerk, Fliesen) nahtlos, in `materialien/<name>/`. Trim-Sheets sind erlaubt.
  - **Dateinamen:** `<name>_farbe.png` (Grundfarbe), optional `<name>_leuchten.png` (selbstleuchtende Teile in ihrer Farbe, sonst schwarz) und `<name>_normal.png` (OpenGL-Konvention).
  - **Stil:** handgemalt und stilisiert, weich, detailreich, aber ruhig; **keine Fotos**.
    Kein gerichtetes Licht und keine harten Schatten einbacken; erlaubt ist weiche Umgebungsverdeckung (AO).
    Licht und Schatten macht das Spiel.
- **Polygone:** Bauteile 50–3000 Dreiecke, Hauptstücke (Statue, großes Tor) bis 8000. Eine Bildschirmansicht hat höchstens 150 000 Dreiecke.
- **Bewegliches** (Banner, Wasserpflanzen, Ranken): keine Skelettanimation. Die **Vertexfarbe Rot = Biegegewicht** (0 fest, 1 schwingt voll); den Wind macht Claude im Shader.
- **Licht-Marker:** Leere Objekte (Empties) an jeder Flamme oder Lichtquelle, Name `licht_<art>` (`licht_feuer`, `licht_kerze`, `licht_koralle`, `licht_laterne`).
  - Die Flamme selbst nicht modellieren; sie ist ein Pixel-Effekt des Spiels.
- **Je Teil eine `<teil>.json`:** Name, Maße in m, Dreiecke, Texturen, Licht-Marker (Art, Position in m), `schwingt` (ja/nein), Vorschlag `blockiert` (ja/nein; Claude entscheidet).

## 4. Kamera (für alle Vorschauen genau so)
- Feste Schrägsicht mit Perspektive, sie dreht sich nie.
  - Vertikaler Blickwinkel 28° (Sensor vertikal), Bild 16:9.
  - Neigung 52° unter die Waagerechte, Abstand 22,6 m zum Spieler.
  - Die Kamera steht also 17,8 m hoch und 13,9 m südlich des Spielers; der Spieler ist in der Bildmitte.
- Als Maßstab eine flache Figurenattrappe von 1,67 m Höhe in die Bildmitte stellen.
- **Sichtbar sind Süd- und Oberseiten.** Nordseiten sieht man kaum; dort genügt wenig Detail.
- **Hohe geschlossene Wände an der Südkante eines Raums verdecken den Spieler.** Solche Wände niedrig halten oder offen gestalten (Bögen, Ruinenreste).
- Die Werte kann Claude im Spiel noch anpassen; die Vorschau hält sich an diese.

## 5. Lieferpakete (Reihenfolge = Priorität)

### Paket 1: Stilprobe (sofort, damit der Nutzer den Look früh beurteilen kann)
- **Ein Ausschnitt von etwa 24 × 14 m** (eine Kameraansicht):
  - überfluteter Steinboden, 4–6 Säulen (eine abgebrochen), ein Bogen;
  - eine Feuerschale, leuchtende Korallenbüschel, einige Felsen, Moos;
  - im Vordergrund ein großer Fels.
- **Vorschau:** Eevee-Bilder aus der Spielkamera (`stilprobe/vorschau_1.png` …).
  - Licht als einfache Punktlichter an den Markern.
  - Wasser nur angedeutet; die echte Oberfläche macht Claude.
- **Dazu** die verwendeten Teile im Format von Paket 2.
- **Dann anhalten und berichten.** Der Nutzer entscheidet über den Look, bevor der Bausatz in die Breite geht.

### Paket 2: Bausatz (nach der Entscheidung zur Stilprobe)
- **Boden:**
  - Steinplatten 2 × 2 m in vier Arten: ganz, gesprungen, abgesackt/schräg, mit Gravur.
  - Großes Bodenornament 6 × 6 m (eigenes Motiv).
  - Randstein 2 m, Treppe 2 m breit (3 Stufen, 0,5 m), Podest 4 × 4 × 0,5 m.
- **Mauern:**
  - gerade 2 m und 4 m (3 m hoch, 0,6 m dick), Ecke, Mauerende;
  - zerbrochen (2 Varianten);
  - Nische mit Bogen (Laterne darin), Fenster mit Gitter.
- **Säulen:**
  - ganz (0,8 m Durchmesser, 4 m hoch), abgebrochen (1,5 m und 2,5 m);
  - umgestürzte Säulentrommeln, Sockel, Kapitell.
- **Bögen:** Bogen 4 m breit und 4,5 m hoch, Bogen zerbrochen, Arkadenstück.
- **Tor:** Tempeltor 5 m breit (die vier Tore des Heiligtums); Rahmen und Torflügel getrennt (offen/geschlossen).
- **Heiligtum innen:**
  - Fliesenmaterial mit eigenem Muster;
  - Teppichbahn 2 m breit (gerade, Ende, Kreuzung);
  - Kerzenleuchter, Banner (schwingt);
  - Altar und eine abstrakte Wächterstatue (Hauptstück).
- **Wasser:**
  - Uferkanten und Stufen ins Wasser.
  - **Kaustik-Textur:** nahtlos kachelbar, Graustufen, 512 × 512, 16 Bilder Schleife, als `materialien/kaustik/kaustik_00.png` … `_15.png`.
  - Die Wasseroberfläche selbst macht Claude.
- **Natur:**
  - leuchtende Korallen- und Blütenbüschel (3 Größen, mit `_leuchten`);
  - Wasserpflanzen und Schilf (schwingt), Ranken für Mauern;
  - Felsen groß (3–5 m, für den Vordergrund) und klein, Geröll, Kiesel und Muscheln.
- **Lichtträger:** Feuerschale auf Sockel, Wandlaterne, Kerzengruppe, jeweils mit Licht-Marker.
- **Decals** (flach, mit Alpha, liegen auf Boden oder Wand): Moos, Risse, Algen, Pfützenränder, Gravuren.
- **Kontaktbogen** `bausatz/uebersicht.png`: alle Teile aus der Spielkamera mit Namen.

### Paket 3: Ausgestaltung des ganzen Levels (sobald Claudes Grundriss liegt)
- **Claude legt ab:** `FirstGame_ArtPack/world3d/level2/grundriss/` mit Grundriss als OBJ und Draufsicht-Bild, dazu `grundriss.json`.
  - Das JSON enthält begehbare Fläche, Wände, Säulen, Tore, Spawnzonen und Bossarena.
  - Das Level misst ca. 85 × 85 m.
- **Du ersetzt die grauen Klötze** durch Bauteile und setzt Dekor.
  - Was den Weg versperrt, steht nur dort, wo der Grundriss es vorsieht.
  - Auf begehbarer Fläche nur flaches Dekor (Decals, Wasserpflanzen bis 0,4 m).
- **Export:**
  - Platzierung als `level2/platzierung.json` (Teil, Position in m, Drehung um Z in Grad, Skalierung);
  - Unikate als eigene Teile.

## 6. Ablage
- `FirstGame_ArtPack/world3d/level2/` mit `stilprobe/`, `bausatz/<teil>/`, `materialien/<name>/`, `quellen/` (`.blend`, Skripte), `grundriss/` (von Claude), `README.md`.
- Die **README** führt eine Teiletabelle: Name, Maße, Dreiecke, Texturen, Licht-Marker, Besonderheiten, Unsicheres.
- Namen klein, ohne Umlaute.

## 7. Verbote
- Nichts aus Dragon Quest kopieren oder nachbauen (siehe 0). Keine fremden Assets, keine Fotos.
- Keine Spielwerte, kein Spielcode, keine GameMaker-Ressourcen, kein Import, kein Push.
- Eigene Dateien auf `entwicklung` committen. Vorher `git status` prüfen; fremde, nicht committete Änderungen nie überschreiben.
- Je Lieferung eine Zeile oben in `docs/LOG.md`.

## 8. Bericht
- Nach jedem Paket kurz: was fertig ist, was unsicher ist, was als Nächstes kommt.
- Die künstlerische Abnahme macht der Nutzer.
