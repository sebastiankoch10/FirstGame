# Versunkener Schrein — Paket 1, Stilprobe

05.12.2026 · Codex. Originale Blender-Modelle und Imagegen-Grundmaterial; keine fremden Assets oder Referenzbilder in der Lieferung. **Nicht im Spiel und nicht künstlerisch abgenommen.**

[Stilprobe aus der Spielkamera](stilprobe/vorschau_1.png) · [gleiche Kamera ohne Tiefenunschärfe](stilprobe/vorschau_2_scharf.png) · [native Blender-Quelle](quellen/stilprobe.blend)

Die offene, 24 × 14 m große Probe kombiniert knöcheltief angedeutetes Wasser mit alten Steinplatten, Säulen, einem gebrochenen Schaft, einem Bogen, einer warmen Feuerschale, violetten Korallen, Moos und Felsen. Das eigene kleine Kerbmotiv an den Säulen ist kein kopiertes Ornament. Der flache neutrale Körper in der Mitte ist ausschließlich die beauftragte Maßattrappe (1,67 m), keine Spielerfigur.

## Verbindlicher Maßstab und Export

- 1 Blender-Einheit = 1 m = 48 Welteinheiten; Z oben, −Y Süden/zur Kamera, +X Osten.
- Ursprung jedes Teils: Mitte seiner Grundfläche bei z = 0. Die 2-m-Bodenplatte ist 0,12 m dick. Im Ausschnitt steht die Architektur darauf; der Vorschau-Wasserspiegel liegt bei z = 0,23 m.
- OBJ/MTL je Teil: trianguliert, Normalen und UVs, angewandte Modifikatoren; Exportachsen `forward_axis='Y', up_axis='Z'`. Keine Kollision geliefert.
- PNG-Grundfarben in sRGB, 1024 bzw. 512 quadratisch. Achsenprojektion mit etwa 96 Texeln/m; Bevel-UVs folgen dem Mesh. Das Steinmaterial ist an beiden Rändern exakt periodisch. Andere Materialien sind zurückhaltende Farbableitungen derselben gemalten Quelle.
- Koralle: separates `_leuchten.png`, MTL `map_Ke`; Vertexfarbe Rot = Biegegewicht. OBJ verwendet die RGB-Erweiterung an `v`-Zeilen, die Blender-Datei zusätzlich das Point-Attribut `biegung`. Der Importer muss diese Erweiterung erhalten; normalisierte OBJ-Farben sind keine Abnahme der Windbewegung.
- Licht-Marker stehen in der Blender-Datei als Empties und in den Teil-JSONs relativ zum Teilursprung. OBJ selbst kann keine Empties speichern. Keine modellierten Flammen.

## Teile

| Teil | Inhalt | Besonderheiten |
|---|---|---|
| [bodenplatte](bausatz/bodenplatte/bodenplatte.json) | 2 × 2 × 0,12 m | Ruhige gemalte Steinfläche, weiche Kanten |
| [saeule](bausatz/saeule/saeule.json) | Schaft Ø 0,8 m, etwa 4 m hoch | Sockel und Kapitell stehen über; eigenes flaches Kerbmotiv |
| [saeule_bruch](bausatz/saeule_bruch/saeule_bruch.json) | etwa 1,5 m hoher Bruch | Unregelmäßige Bruchkante |
| [bogen](bausatz/bogen/bogen.json) | 4 m lichte Weite, etwa 4,5 m hoch | Einzelne verwitterte Bogensteine, niedriger Ansatz |
| [fels_gross](bausatz/fels_gross/fels_gross.json) | etwa 4 m Vordergrundstück | Unregelmäßige Kontur, Zentrum am Boden |
| [fels_klein](bausatz/fels_klein/fels_klein.json) | kleiner verwitterter Fels | Wiederverwendbares Dekor |
| [feuerschale](bausatz/feuerschale/feuerschale.json) | Sockel mit offener Bronzeschale | `licht_feuer`, keine Flamme |
| [koralle](bausatz/koralle/koralle.json) | gegabeltes violettes Büschel | `licht_koralle`, Biegegewicht, Leuchttextur |
| [moos](bausatz/moos/moos.json) | niedriges Blattpolster | höchstens 0,035 m hoch, Vorschlag nicht blockierend |

Die JSONs führen die gemessenen Maße, Dreieckszahlen, Texturen, Materialnamen, Marker und Blockierungsvorschläge. Die Vorschauplatzierung ist separat in `stilprobe/platzierung.json`; sie ersetzt **nicht** Claudes Grundriss und ist keine Platzierung des ganzen Levels.

## Vorschau und Grenzen

Die Eevee-Bilder verwenden exakt 28° vertikalen Blickwinkel, 52° Neigung, 22,6 m Abstand und 16:9. Bild 1 zeigt Tiefenunschärfe, Bild 2 dieselbe Kamera scharf. Mondlicht und einfache Punktlichter dienen der Materialbeurteilung.

**Wasser, Lichtnetz auf untergetauchtem Stein und schwebende Funken sind nur Blender-Vorschauhilfen.** Sie sind nicht in den OBJ-Teilen oder Grundfarbtexturen eingebrannt. Die echte Wasseroberfläche, Kaustik, Licht, Nebel, Tiefenunschärfe, Pixelfiguren und ihr Tiefentest im Spiel gehören zu Claude. Die Maßattrappe ersetzt keinen Pixel-Billboard-Test. Kein Produktions-Renderer und keine Spielressourcen wurden geändert.

## Reproduzieren und prüfen

```powershell
python FirstGame_ArtPack/world3d/level2/quellen/prepare_materials.py
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' -b --factory-startup --python-exit-code 1 -P FirstGame_ArtPack/world3d/level2/quellen/build_stilprobe.py
python FirstGame_ArtPack/world3d/level2/quellen/check_stilprobe.py
```

`-- --quick` nach dem Blender-Skript rendert 1280 × 720 statt 1920 × 1080; Kamera und Modelle bleiben gleich. `quellen/imagegen_prompts.json` enthält den vollständigen eingebauten Imagegen-Auftrag, `kalkstein_imagegen.png` die unveränderte generierte Quelle. Keine API-/CLI-Bildgenerierung.

**PASS:** nativer Eevee-Lauf und Exportprüfung (neun Teile; 5.884 Dreiecke je einmal, 22.062 Dreiecke in der Vorschauszene). **NOT RUN:** GameMaker-Import, Laufzeit, Kollision, Wind, Gameplay und Leistung im Spiel. **PASS:** unabhängige technische Sicht-/Werkzeugprüfung, einschließlich korrigierter fester Korallenwurzel und mindestens 4 m lichter Bogenbasis. Künstlerische Abnahme nur beim Nutzer.

## Paket 2 – Bausatz

Der Nutzer bestätigte am 05.12. die bisherige Stilrichtung. Der Bausatz verbindet Kalkstein, petrolfarbene Fliesen, abgenutztes Kupfer und violette Wasserpflanzen. Siehe [Kontaktbogen aller 65 Teile](bausatz/uebersicht.png).

Die vollständigen Prompts für Fliesen, Teppich, Mauerstein, Decals und Kaustik stehen in `quellen/bausatz_prompts.json`. Die Grundfarben sind periodisch aufbereitet. `materialien/kaustik/kaustik_00.png` bis `_15.png` bilden eine 512 × 512 große Graustufenschleife für Claudes Wassershader. Bei Pflanzen bleibt die Wurzel fest, beim Banner die obere Aufhängung. Die roten Biegegewichte stehen in den OBJ-Vertexfarben. Leuchttexturen stehen in den Materialdateien unter `map_Ke`.

| Teil | Maße X/Y/Z in m | Dreiecke | Texturen | Marker |
|---|---|---:|---|---|
| altar | 3,00 × 1,30 × 1,17 | 420 | fliesen_farbe, kalkstein_farbe, mauerstein_farbe |  |
| arkade | 4,72 × 0,82 × 4,49 | 2484 | kalkstein_farbe, mauerstein_farbe |  |
| banner | 1,70 × 0,19 × 2,40 | 100 | banner_farbe, bronze_farbe |  |
| bluete_gross | 1,24 × 1,27 × 0,65 | 514 | bluete_farbe, bluete_leuchten, koralle_fuss_farbe | licht_koralle |
| bluete_klein | 0,67 × 0,68 × 0,28 | 514 | bluete_farbe, bluete_leuchten, koralle_fuss_farbe | licht_koralle |
| bluete_mittel | 0,89 × 0,92 × 0,44 | 514 | bluete_farbe, bluete_leuchten, koralle_fuss_farbe | licht_koralle |
| bodenornament | 6,00 × 6,00 × 0,07 | 1116 | fliesen_farbe |  |
| bodenplatte | 2,00 × 2,00 × 0,12 | 108 | kalkstein_farbe |  |
| bodenplatte_gravur | 2,00 × 2,00 × 0,12 | 180 | decal_gravur_farbe, kalkstein_farbe |  |
| bodenplatte_riss | 2,00 × 2,00 × 0,12 | 352 | kalkstein_farbe |  |
| bodenplatte_schief | 2,00 × 2,00 × 0,13 | 108 | kalkstein_farbe |  |
| bogen | 5,92 × 0,96 × 4,49 | 2484 | kalkstein_farbe |  |
| bogen_bruch | 4,72 × 0,82 × 4,20 | 1944 | kalkstein_farbe, mauerstein_farbe |  |
| bruestung | 4,00 × 0,60 × 1,38 | 972 | kalkstein_farbe, mauerstein_farbe |  |
| decal_algen | 1,80 × 1,80 × 0,00 | 72 | decal_algen_farbe |  |
| decal_gravur | 1,80 × 1,80 × 0,00 | 72 | decal_gravur_farbe |  |
| decal_moos | 1,80 × 1,80 × 0,00 | 72 | decal_moos_farbe |  |
| decal_muscheln | 1,80 × 1,80 × 0,00 | 72 | decal_muscheln_farbe |  |
| decal_pfuetze | 1,80 × 1,80 × 0,00 | 72 | decal_pfuetze_farbe |  |
| decal_riss | 1,80 × 1,80 × 0,00 | 72 | decal_riss_farbe |  |
| fels_gross | 4,00 × 2,64 × 2,36 | 80 | kalkstein_farbe |  |
| fels_klein | 1,38 × 1,09 × 0,68 | 80 | kalkstein_farbe |  |
| feuerschale | 1,16 × 1,16 × 1,24 | 556 | bronze_farbe, kalkstein_farbe | licht_feuer |
| geroell | 0,85 × 0,68 × 0,05 | 1344 | kalkstein_farbe |  |
| kerzengruppe | 0,48 × 0,48 × 0,37 | 1112 | bronze_farbe | licht_kerze, licht_kerze, licht_kerze |
| kerzenleuchter | 0,48 × 0,48 × 1,05 | 1420 | bronze_farbe | licht_kerze, licht_kerze, licht_kerze, licht_kerze |
| kiesel | 0,88 × 0,79 × 0,06 | 1728 | kalkstein_farbe |  |
| koralle | 0,70 × 0,71 × 0,68 | 724 | koralle_farbe, koralle_leuchten, koralle_fuss_farbe | licht_koralle |
| koralle_gross | 1,04 × 1,06 × 0,64 | 724 | koralle_blau_farbe, koralle_blau_leuchten, koralle_fuss_farbe | licht_koralle |
| koralle_klein | 0,47 × 0,48 × 0,26 | 724 | koralle_blau_farbe, koralle_blau_leuchten, koralle_fuss_farbe | licht_koralle |
| koralle_mittel | 0,69 × 0,71 × 0,30 | 724 | koralle_blau_farbe, koralle_blau_leuchten, koralle_fuss_farbe | licht_koralle |
| mauer_2 | 2,00 × 0,60 × 3,00 | 1188 | kalkstein_farbe, mauerstein_farbe |  |
| mauer_4 | 4,00 × 0,60 × 3,00 | 2268 | kalkstein_farbe, mauerstein_farbe |  |
| mauer_bruch_a | 3,98 × 0,59 × 2,70 | 1512 | mauerstein_farbe |  |
| mauer_bruch_b | 3,98 × 0,59 × 2,70 | 1512 | mauerstein_farbe |  |
| mauer_ecke | 1,98 × 1,94 × 2,70 | 1620 | mauerstein_farbe |  |
| mauer_ende | 1,98 × 0,59 × 2,70 | 972 | mauerstein_farbe |  |
| mauer_gitter | 2,00 × 0,60 × 3,00 | 532 | bronze_farbe, mauerstein_farbe |  |
| mauer_nische | 2,00 × 0,67 × 3,00 | 1188 | kalkstein_farbe, mauerstein_farbe |  |
| moos | 0,97 × 0,91 × 0,04 | 56 | moos_farbe |  |
| muscheln | 0,96 × 0,80 × 0,05 | 960 |  |  |
| podest | 4,00 × 4,00 × 0,50 | 216 | kalkstein_farbe |  |
| randstein | 2,00 × 0,48 × 0,28 | 108 | kalkstein_farbe |  |
| ranke | 0,37 × 0,26 × 1,31 | 234 | schilf_farbe |  |
| saalfliese | 2,00 × 2,00 × 0,11 | 108 | fliesen_farbe |  |
| saalstufe | 5,00 × 1,56 × 0,30 | 324 | kalkstein_farbe |  |
| saeule | 1,22 × 1,22 × 4,00 | 1204 | kalkstein_farbe |  |
| saeule_bruch | 1,20 × 1,20 × 1,58 | 592 | kalkstein_farbe |  |
| saeule_bruch_hoch | 1,14 × 1,14 × 2,59 | 484 | kalkstein_farbe |  |
| saeule_kapitell | 1,18 × 1,18 × 0,57 | 404 | kalkstein_farbe |  |
| saeule_sockel | 1,20 × 1,20 × 0,46 | 296 | kalkstein_farbe |  |
| saeulen_trommel | 1,15 × 0,80 × 0,80 | 188 | kalkstein_farbe |  |
| schilf | 0,37 × 0,26 × 0,39 | 234 | schilf_farbe |  |
| teppich_ende | 2,00 × 2,05 × 0,03 | 232 | teppich_farbe |  |
| teppich_gerade | 2,00 × 2,00 × 0,03 | 96 | teppich_farbe |  |
| teppich_kreuzung | 2,00 × 2,00 × 0,04 | 144 | teppich_farbe |  |
| tor_fluegel_links | 2,44 × 0,30 × 2,64 | 1000 | bronze_farbe, mauerstein_farbe |  |
| tor_fluegel_rechts | 2,44 × 0,30 × 2,64 | 1000 | bronze_farbe, mauerstein_farbe |  |
| tor_rahmen | 5,84 × 0,82 × 4,74 | 2484 | kalkstein_farbe, mauerstein_farbe |  |
| treppe | 2,00 × 1,56 × 0,50 | 324 | kalkstein_farbe |  |
| uferkante | 2,00 × 0,65 × 0,31 | 216 | kalkstein_farbe, mauerstein_farbe |  |
| waechterstatue | 1,16 × 0,92 × 1,71 | 476 | fliesen_farbe, kalkstein_farbe |  |
| wandlaterne | 0,37 × 0,38 × 0,70 | 700 | bronze_farbe | licht_laterne |
| wasserpflanze | 0,37 × 0,26 × 0,32 | 234 | schilf_farbe |  |
| wassertreppe | 2,00 × 1,56 × 0,30 | 324 | kalkstein_farbe |  |

## Paket 3 – Ausgestaltung

[`platzierung.json`](platzierung.json) listet alle 2337 Instanzen mit Teil, Position in Metern, Drehung um Z und Skalierung je Achse. Jede Struktur verweist auf ihren Anker im Grundriss. Der Hash im Manifest bindet die Lieferung an die verwendete Fassung. Der trockene Saal liegt auf 0,30 m. Die vier Torrahmen haben je 5 m lichte Weite. Die Flügel stehen als getrennte Teile im geschlossenen Zustand mit lokalen Drehpunkten im Manifest und sind in der Vorschau ausgeblendet. Claude nutzt den Grundriss weiterhin für die Kollision.

Die Kämpfflächen bleiben weitgehend offen. Das Bodenornament liegt im nördlichen Saalbereich. Auf begehbarer Fläche bleiben Pflanzen und Dekor bei höchstens 0,4 m. Die niedrigen Mauern im Süden halten die Sicht zum Spieler frei.

[Eingang am Südtor](ausgestaltung/suedtor.png) · [Heiligtum und Altar](ausgestaltung/heiligtum.png) · [Kolonnade](ausgestaltung/kolonnade.png) · [Ruinenbogen](ausgestaltung/ruinenbogen.png)

Die Blender-Datei `quellen/ausgestaltung.blend` enthält dieselben Bauteilinstanzen. Die Vorschau zeigt eine einfache Wasserfläche und den neutralen Maßkörper. Die Spielkamera bleibt bei 28°, 52° Neigung und 22,6 m Abstand. Der höchste Wert der konservativen Fenstermessung am Raster liegt bei 142.182 Dreiecken. Die Bildzeit misst Claude nach dem Einbau.

### Erzeugen und prüfen

```powershell
python FirstGame_ArtPack/world3d/level2/quellen/prepare_kit_materials.py
blender -b --factory-startup --python-exit-code 1 -P FirstGame_ArtPack/world3d/level2/quellen/build_bausatz.py
python FirstGame_ArtPack/world3d/level2/quellen/build_ausgestaltung.py
blender -b FirstGame_ArtPack/world3d/level2/quellen/bausatz.blend --python-exit-code 1 -P FirstGame_ArtPack/world3d/level2/quellen/render_bausatz.py
python FirstGame_ArtPack/world3d/level2/quellen/check_bausatz.py
```

Für den Kontaktbogen den Renderaufruf um `-- --kit` ergänzen und danach `check_bausatz.py --contact` ausführen. **PASS** für Modell-, Material-, Maß- und Platzierungsprüfung sowie die 16 Kaustikbilder. **NOT RUN** für GameMaker-Import und Laufzeitprüfung der neuen Quellen. Einbau und Kollisionsprüfung liegen bei Claude.
