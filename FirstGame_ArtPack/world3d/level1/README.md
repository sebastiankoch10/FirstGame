# Verzauberter Wald

## Paket 1 · Stilprobe

06.12.2026 · Codex. Frei komponierter Waldausschnitt von etwa 24 × 14 m. Die erhaltenen Waldfarben, die gebrochenen Platten, alte Ruinen und die warme Feuerschale stehen neben einem neuen Motiv. Die Mondpilze wachsen kühl leuchtend an den Wegrändern. Ihre dunklen Hüte halten den Kontrast zum beleuchteten Saum, und die freie Wegmitte bleibt dunkel.

[Alle Kronen](stilprobe/vorschau_1.png) · [Krone am Kampffeld ausgeblendet](stilprobe/vorschau_2.png) · [Blender-Szene](quellen/stilprobe.blend)

## Geplante Schauplätze

1. **Mondpilzruine.** Türkise Lamellen ziehen am Rand eines alten Plattenwegs den Blick zu einer zerbrochenen Säule, mit einer offenen Mitte zwischen den Inseln.
2. **Wurzelbogen des Urbaums.** Die hoch ansetzende Krone und bogenförmige Wurzeln eines großen Baums rahmen eine begehbare Lichtung.
3. **Spiegelbach.** Flaches Wasser läuft durch eine offene Senke, in der große Trittsteine, niedrige Uferpflanzen und die Spiegelung das Gelände lesbar machen.
4. **Gestürzter Wächter.** Der seitlich liegende Torwächter des alten Tempels wird zwischen Felsen zu einer bemoosten Landmarke.
5. **Roter Hain.** Niedrige Felsinseln und rotgoldene Ahornkronen fassen einen dunklen lichten Boden mit verstreutem Herbstlaub.
6. **Laternenpfad.** Abgebrochene Spiralpfeiler und warme Laternen führen über einen breiten alten Prozessionsweg nach Norden.
7. **Bosslichtung am Tempeltor.** Alte Wurzeln und Steine rahmen die große, ebene Kampffläche. Nach Norden führt der Plattenweg auf das Außentor aus dem Tempel-Bausatz.

Mondpilze und die frei komponierte Ruinenecke sind in dieser Stilprobe zu sehen. Wurzelbogen, Spiegelbach, gestürzter Wächter, Hain, Laternenpfad und Bosslichtung sind Entwürfe für die weitere Ausarbeitung und den Grundriss.

## Technischer Stand

1 m entspricht 48 Welteinheiten. Z zeigt nach oben, −Y nach Süden. Die Kameravorschau folgt dem Vertrag mit 28° vertikalem Blickwinkel, 52° Neigung und 22,6 m Abstand. Die flache Maßfigur ist 1,67 m hoch. Beide PNGs zeigen dieselbe Einstellung. Die exportierten Teile verwenden triangulierte OBJ/MTL-Dateien, Normalen, UVs und relative PNG-Pfade. Die Kronen liegen als eigene Teile vor. Das Biegegewicht liegt im roten Vertexfarbkanal.

Die Texturen entstammen dem heutigen Wald und seiner Farbpalette. Harte Schnittkanten am Laub, Beleuchtung und Sichtbarkeit sind in Blender geprüft. Die vier Bodentexturen sind nahtlose 1024er-Kacheln für 8 × 8 m. Die Platzierungen in [pruefung.json](stilprobe/pruefung.json) dienen der Vorschau. Die spätere Materialkarte, Kollision, Wind im Spiel und bedarfsgerechte Kronenausblendung gehören zum Einbau. Das Leuchten der Pilze ist ein Vorschlag für Helligkeit und Reichweite und kann mit tatsächlichen Figuren und Gefahrenflächen anders wirken.

Reproduktion im Projektordner mit Python, Pillow und NumPy sowie Blender 5.3.

```powershell
python FirstGame_ArtPack/world3d/level1/quellen/materialien_wald.py
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' -b --factory-startup --python-exit-code 1 -P FirstGame_ArtPack/world3d/level1/quellen/build_stilprobe_wald.py
python FirstGame_ArtPack/world3d/level1/quellen/pruefen_wald.py
```

## Teile

| Teil | Maße X/Y/Z in m | Dreiecke | Texturen | Marker |
|---|---|---:|---|---|
| [ahorn_krone](bausatz/ahorn_krone/ahorn_krone.json) | 4,99 × 4,24 × 2,06 | 2016 | ahorn_blatt_farbe, laub_ahorn_farbe | — |
| [ahorn_stamm](bausatz/ahorn_stamm/ahorn_stamm.json) | 3,41 × 2,79 × 4,21 | 1268 | rinde_farbe, ruinenstein_farbe | — |
| [baumstumpf](bausatz/baumstumpf/baumstumpf.json) | 1,59 × 1,39 × 0,95 | 210 | rinde_farbe | — |
| [blumen](bausatz/blumen/blumen.json) | 1,70 × 1,62 × 1,22 | 50 | blumen_blatt_farbe | — |
| [bodenprobe](bausatz/bodenprobe/bodenprobe.json) | 24,00 × 14,00 × 0,00 | 128 | waldboden_erde_farbe | — |
| [busch](bausatz/busch/busch.json) | 2,02 × 1,90 × 1,29 | 50 | busch_blatt_farbe | — |
| [eiche_krone](bausatz/eiche_krone/eiche_krone.json) | 5,03 × 4,44 × 2,19 | 2016 | eiche_blatt_farbe, laub_eiche_farbe | — |
| [eiche_stamm](bausatz/eiche_stamm/eiche_stamm.json) | 3,69 × 2,79 × 4,39 | 1268 | rinde_farbe, ruinenstein_farbe | — |
| [farn](bausatz/farn/farn.json) | 1,68 × 1,79 × 1,26 | 50 | farn_blatt_farbe | — |
| [fels](bausatz/fels/fels.json) | 2,00 × 1,33 × 1,03 | 160 | ruinenstein_farbe | — |
| [feuerschale](bausatz/feuerschale/feuerschale.json) | 1,34 × 1,34 × 1,77 | 1138 | bronze_farbe, glut_farbe, glut_leuchten, ruinenstein_farbe, schalenbronze_farbe | licht_feuer |
| [mauer_fenster](bausatz/mauer_fenster/mauer_fenster.json) | 2,88 × 0,85 × 2,71 | 1846 | pflaster_farbe, ruinenstein_farbe, strauch_blatt_farbe | — |
| [mondpilze](bausatz/mondpilze/mondpilze.json) | 1,92 × 1,21 × 1,38 | 1884 | pilzhaut_farbe, pilzsaum_farbe, pilzsaum_leuchten, pilzstiel_farbe | licht_pflanze |
| [plattenweg](bausatz/plattenweg/plattenweg.json) | 3,21 × 3,01 × 0,04 | 2700 | pflaster_farbe | — |
| [saeule_bruch](bausatz/saeule_bruch/saeule_bruch.json) | 1,38 × 1,12 × 2,94 | 1412 | pflaster_farbe, ruinenstein_farbe, strauch_blatt_farbe | — |
| [strauch](bausatz/strauch/strauch.json) | 1,88 × 1,95 × 1,48 | 50 | strauch_blatt_farbe | — |
| [urbaum_krone](bausatz/urbaum_krone/urbaum_krone.json) | 5,50 × 4,24 × 2,15 | 2016 | laub_urbaum_farbe, urbaum_blatt_farbe | — |
| [urbaum_stamm](bausatz/urbaum_stamm/urbaum_stamm.json) | 3,62 × 2,79 × 4,36 | 1284 | rinde_farbe, ruinenstein_farbe, strauch_blatt_farbe | — |

**PASS** für Eevee-Render, Export, Texturformat, Kamera und technische Sichtprüfung. **NOT RUN** für GameMaker-Import und Laufzeit. Der Nutzer hat die Stilrichtung am 06.12.2026 mit „Ja, in diesem Look weiterbauen“ bestätigt.

## Paket 2 · Bausatz

Der Bausatz ergänzt die 18 Teile der Stilprobe um 68 neue Teile. Der [Kontaktbogen](bausatz/uebersicht.png) zeigt alle 86 namentlich, jeweils in der Neigung der Spielkamera. Die [Teiledaten](bausatz/teile_paket_2.json) liefern Maße in Metern, Dreieckszahlen, Texturen, Licht-Marker und Schwingung. Je Teil liegen `OBJ`, `MTL` und `JSON` unter `bausatz/<name>/`. Die gepackte [Blender-Quelle](quellen/bausatz_wald.blend) enthält alle Neuteile.

- Eichen (3), Ahorne (2), Urbaum (2 und das große Einzelstück) und Kiefern (2) haben getrennte Stämme und Kronen. Pflanzen reichen von Ufergras und Farn bis zu Mondblüten und Mondpilzen. Zum Boden gehören Erde, Moos, Laub, Platten und ein Material für die Bosslichtung sowie einzelne flache Aufleger und Wurzeln.
- Ruinenbogen, Mauerreste, Säulen, Trittsteine, stehende Steine und der gefallene Wächter bauen die Schauplätze. Feuerschalen, Laternen, Mondpilze und Mondblüten liefern Marker für die Beleuchtung.
- `verschluss_a` und `verschluss_b` sind 2,73 m bzw. 2,91 m hoch. `verschluss_sued` ist 1,14 m hoch. Alle drei füllen 6 m breite Öffnungen, sind 1,28 m tief und stehen mittig am Boden. Das kleine Dornendickicht und der 0,11 m hohe Wurzelteppich sind eigene Teile für den schließenden Wald.
- Die Fundorte Ruine, Altar, Quelle, Schrein und Lager passen je in eine 4 × 4 m große Stellfläche. Ihre Mitte ist frei, jeder Ort hat einen Licht-Marker.

```powershell
python FirstGame_ArtPack/world3d/level1/quellen/materialien_bausatz_wald.py
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' -b --factory-startup --python-exit-code 1 -P FirstGame_ArtPack/world3d/level1/quellen/build_bausatz_wald.py
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' -b --factory-startup --python-exit-code 1 -P FirstGame_ArtPack/world3d/level1/quellen/render_bausatz_wald.py
python FirstGame_ArtPack/world3d/level1/quellen/pruefen_bausatz_wald.py
```

**PASS** für OBJ/MTL, Maße, Normalen, UVs, Texturen und Kontaktbogen. **NOT RUN** für Einbau, Schwingung und Kronenausblendung im Spiel.

<details>
<summary>Teiltabelle Paket 2</summary>

| Teil | Maße X/Y/Z in m | Dreiecke | Texturen | Marker |
|---|---|---:|---|---|
| [ahorn_b_krone](bausatz/ahorn_b_krone/ahorn_b_krone.json) | 5,25 × 4,24 × 2,25 | 2016 | ahorn_blatt_farbe, laub_ahorn_farbe | — |
| [ahorn_b_stamm](bausatz/ahorn_b_stamm/ahorn_b_stamm.json) | 3,51 × 2,79 × 4,66 | 1268 | rinde_farbe, ruinenstein_farbe | — |
| [blumen_b](bausatz/blumen_b/blumen_b.json) | 1,59 × 1,68 × 1,04 | 50 | blumen_blatt_farbe | — |
| [busch_b](bausatz/busch_b/busch_b.json) | 1,76 × 1,76 × 1,17 | 50 | busch_blatt_farbe | — |
| [dornendickicht_a](bausatz/dornendickicht_a/dornendickicht_a.json) | 3,41 × 1,03 × 1,88 | 990 | rinde_farbe | — |
| [dornendickicht_b](bausatz/dornendickicht_b/dornendickicht_b.json) | 3,04 × 1,20 × 1,86 | 1254 | rinde_farbe | — |
| [eiche_b_krone](bausatz/eiche_b_krone/eiche_b_krone.json) | 5,03 × 4,44 × 2,36 | 2016 | eiche_blatt_farbe, laub_eiche_farbe | — |
| [eiche_b_stamm](bausatz/eiche_b_stamm/eiche_b_stamm.json) | 3,37 × 2,79 × 4,85 | 1268 | rinde_farbe, ruinenstein_farbe | — |
| [eiche_c_krone](bausatz/eiche_c_krone/eiche_c_krone.json) | 4,99 × 4,24 × 2,06 | 2016 | eiche_blatt_farbe, laub_eiche_farbe | — |
| [eiche_c_stamm](bausatz/eiche_c_stamm/eiche_c_stamm.json) | 3,55 × 2,79 × 4,20 | 1268 | rinde_farbe, ruinenstein_farbe | — |
| [erdfleck](bausatz/erdfleck/erdfleck.json) | 2,34 × 1,83 × 0,00 | 50 | decal_erde_farbe | — |
| [farn_gross](bausatz/farn_gross/farn_gross.json) | 2,20 × 1,95 × 1,46 | 50 | farn_blatt_farbe | — |
| [farn_klein](bausatz/farn_klein/farn_klein.json) | 1,30 × 1,18 × 0,77 | 50 | farn_blatt_farbe | — |
| [fels_gross](bausatz/fels_gross/fels_gross.json) | 3,12 × 2,22 × 1,66 | 160 | ruinenstein_farbe | — |
| [fels_klein](bausatz/fels_klein/fels_klein.json) | 1,17 × 0,93 × 0,52 | 160 | ruinenstein_farbe | — |
| [fundort_altar](bausatz/fundort_altar/fundort_altar.json) | 1,96 × 1,71 × 1,16 | 480 | bronze_farbe, pflaster_farbe, ruinenstein_farbe | licht_feuer |
| [fundort_lager](bausatz/fundort_lager/fundort_lager.json) | 3,13 × 1,65 × 0,62 | 540 | pflaster_farbe, rinde_farbe | licht_feuer |
| [fundort_quelle](bausatz/fundort_quelle/fundort_quelle.json) | 3,64 × 1,88 × 0,54 | 668 | pflaster_farbe, ruinenstein_farbe | licht_pflanze |
| [fundort_ruine](bausatz/fundort_ruine/fundort_ruine.json) | 2,64 × 1,94 × 1,61 | 432 | pflaster_farbe, ruinenstein_farbe | licht_feuer |
| [fundort_schrein](bausatz/fundort_schrein/fundort_schrein.json) | 2,64 × 1,94 × 1,68 | 540 | pflaster_farbe, ruinenstein_farbe | licht_feuer |
| [geroell](bausatz/geroell/geroell.json) | 1,22 × 1,24 × 0,20 | 720 | ruinenstein_farbe | — |
| [kiefer_a_krone](bausatz/kiefer_a_krone/kiefer_a_krone.json) | 4,53 × 4,31 × 3,19 | 1640 | kiefer_blatt_farbe, laub_kiefer_farbe | — |
| [kiefer_a_stamm](bausatz/kiefer_a_stamm/kiefer_a_stamm.json) | 2,28 × 1,93 × 4,31 | 452 | rinde_farbe | — |
| [kiefer_b_krone](bausatz/kiefer_b_krone/kiefer_b_krone.json) | 4,93 × 4,77 × 3,36 | 1640 | kiefer_blatt_farbe, laub_kiefer_farbe | — |
| [kiefer_b_stamm](bausatz/kiefer_b_stamm/kiefer_b_stamm.json) | 2,28 × 1,93 × 4,64 | 452 | rinde_farbe | — |
| [krautbueschel](bausatz/krautbueschel/krautbueschel.json) | 1,26 × 1,29 × 0,36 | 50 | farn_blatt_farbe | — |
| [laternenpfeiler](bausatz/laternenpfeiler/laternenpfeiler.json) | 0,81 × 0,81 × 1,79 | 504 | bronze_farbe, ruinenstein_farbe | licht_feuer |
| [laubhaufen_a](bausatz/laubhaufen_a/laubhaufen_a.json) | 1,45 × 1,16 × 0,00 | 50 | laub_decal_farbe | — |
| [laubhaufen_b](bausatz/laubhaufen_b/laubhaufen_b.json) | 2,41 × 2,30 × 0,00 | 50 | laub_decal_farbe | — |
| [laubhaufen_c](bausatz/laubhaufen_c/laubhaufen_c.json) | 2,61 × 2,67 × 0,00 | 50 | laub_decal_farbe | — |
| [mauer_2](bausatz/mauer_2/mauer_2.json) | 2,00 × 0,62 × 1,97 | 1296 | ruinenstein_farbe | — |
| [mauer_4](bausatz/mauer_4/mauer_4.json) | 3,92 × 0,64 × 2,46 | 2664 | ruinenstein_farbe | — |
| [mauer_zerbrochen_a](bausatz/mauer_zerbrochen_a/mauer_zerbrochen_a.json) | 3,92 × 0,67 × 1,97 | 2052 | ruinenstein_farbe | — |
| [mauer_zerbrochen_b](bausatz/mauer_zerbrochen_b/mauer_zerbrochen_b.json) | 2,63 × 0,64 × 1,97 | 1188 | ruinenstein_farbe | — |
| [mondblueten](bausatz/mondblueten/mondblueten.json) | 1,14 × 0,64 × 0,77 | 1278 | pilzsaum_farbe, pilzsaum_leuchten, rinde_farbe | licht_pflanze |
| [moosfeld_a](bausatz/moosfeld_a/moosfeld_a.json) | 1,87 × 1,62 × 0,00 | 50 | decal_moos_farbe | — |
| [moosfeld_b](bausatz/moosfeld_b/moosfeld_b.json) | 3,39 × 3,12 × 0,00 | 50 | decal_moos_farbe | — |
| [pfuetze](bausatz/pfuetze/pfuetze.json) | 2,04 × 1,32 × 0,00 | 50 | decal_pfuetze_farbe | — |
| [pilzring](bausatz/pilzring/pilzring.json) | 1,48 × 1,12 × 0,00 | 50 | decal_pilzring_farbe | — |
| [plattenreste_a](bausatz/plattenreste_a/plattenreste_a.json) | 1,34 × 1,16 × 0,05 | 324 | pflaster_farbe | — |
| [plattenreste_b](bausatz/plattenreste_b/plattenreste_b.json) | 1,08 × 0,86 × 0,05 | 432 | pflaster_farbe | — |
| [plattenreste_c](bausatz/plattenreste_c/plattenreste_c.json) | 2,01 × 1,14 × 0,05 | 540 | pflaster_farbe | — |
| [ruinenbogen](bausatz/ruinenbogen/ruinenbogen.json) | 5,99 × 0,90 × 4,51 | 1488 | pflaster_farbe, ruinenstein_farbe | — |
| [ruinenbogen_zerbrochen](bausatz/ruinenbogen_zerbrochen/ruinenbogen_zerbrochen.json) | 5,99 × 0,90 × 4,51 | 1356 | pflaster_farbe, ruinenstein_farbe | — |
| [saeule_bruch_klein](bausatz/saeule_bruch_klein/saeule_bruch_klein.json) | 1,20 × 1,06 × 1,15 | 804 | pflaster_farbe, ruinenstein_farbe | — |
| [saeule_bruch_mittel](bausatz/saeule_bruch_mittel/saeule_bruch_mittel.json) | 1,20 × 1,06 × 2,02 | 804 | pflaster_farbe, ruinenstein_farbe | — |
| [saeule_ganz](bausatz/saeule_ganz/saeule_ganz.json) | 1,20 × 1,06 × 3,52 | 804 | pflaster_farbe, ruinenstein_farbe | — |
| [saeulentrommel](bausatz/saeulentrommel/saeulentrommel.json) | 1,02 × 0,74 × 0,72 | 80 | ruinenstein_farbe | — |
| [stamm_umgestuerzt](bausatz/stamm_umgestuerzt/stamm_umgestuerzt.json) | 4,55 × 1,75 × 1,17 | 298 | rinde_farbe | — |
| [stehender_stein](bausatz/stehender_stein/stehender_stein.json) | 1,20 × 0,87 × 1,56 | 160 | ruinenstein_farbe | — |
| [strauch_b](bausatz/strauch_b/strauch_b.json) | 1,95 × 1,89 × 1,34 | 50 | strauch_blatt_farbe | — |
| [trittsteine](bausatz/trittsteine/trittsteine.json) | 2,38 × 0,89 × 0,10 | 540 | pflaster_farbe | — |
| [ufergras](bausatz/ufergras/ufergras.json) | 1,42 × 1,34 × 0,37 | 50 | farn_blatt_farbe | — |
| [urbaum_b_krone](bausatz/urbaum_b_krone/urbaum_b_krone.json) | 5,38 × 4,24 × 2,23 | 2016 | laub_urbaum_farbe, urbaum_blatt_farbe | — |
| [urbaum_b_stamm](bausatz/urbaum_b_stamm/urbaum_b_stamm.json) | 3,88 × 2,79 × 4,65 | 1284 | rinde_farbe, ruinenstein_farbe, strauch_blatt_farbe | — |
| [urbaum_riese_krone](bausatz/urbaum_riese_krone/urbaum_riese_krone.json) | 5,13 × 4,17 × 3,70 | 2016 | laub_urbaum_farbe, urbaum_blatt_farbe | — |
| [urbaum_riese_stamm](bausatz/urbaum_riese_stamm/urbaum_riese_stamm.json) | 3,96 × 2,79 × 9,31 | 1284 | rinde_farbe, ruinenstein_farbe, strauch_blatt_farbe | — |
| [verschluss_a](bausatz/verschluss_a/verschluss_a.json) | 6,00 × 1,28 × 2,73 | 1156 | rinde_farbe, ruinenstein_farbe | — |
| [verschluss_b](bausatz/verschluss_b/verschluss_b.json) | 6,00 × 1,28 × 2,91 | 1156 | rinde_farbe, ruinenstein_farbe | — |
| [verschluss_sued](bausatz/verschluss_sued/verschluss_sued.json) | 6,00 × 1,28 × 1,14 | 1156 | rinde_farbe, ruinenstein_farbe | — |
| [waechter_gefallen](bausatz/waechter_gefallen/waechter_gefallen.json) | 4,64 × 2,56 × 2,07 | 832 | bronze_farbe, pflaster_farbe, ruinenstein_farbe | — |
| [waechter_kopf](bausatz/waechter_kopf/waechter_kopf.json) | 1,25 × 1,19 × 1,25 | 352 | bronze_farbe, pflaster_farbe, ruinenstein_farbe | — |
| [wurzelbogen](bausatz/wurzelbogen/wurzelbogen.json) | 5,68 × 1,37 × 3,34 | 636 | rinde_farbe | — |
| [wurzeldecal_a](bausatz/wurzeldecal_a/wurzeldecal_a.json) | 2,12 × 1,32 × 0,00 | 50 | decal_wurzeln_farbe | — |
| [wurzeldecal_b](bausatz/wurzeldecal_b/wurzeldecal_b.json) | 3,55 × 2,96 × 0,00 | 50 | decal_wurzeln_farbe | — |
| [wurzelrand_hoch](bausatz/wurzelrand_hoch/wurzelrand_hoch.json) | 3,95 × 1,53 × 1,60 | 648 | rinde_farbe | — |
| [wurzelrand_niedrig](bausatz/wurzelrand_niedrig/wurzelrand_niedrig.json) | 3,93 × 1,35 × 0,91 | 648 | rinde_farbe | — |
| [wurzelteppich](bausatz/wurzelteppich/wurzelteppich.json) | 3,82 × 0,96 × 0,11 | 320 | rinde_farbe | — |

</details>

## Paket 3 · Ausgestaltung

Der Wald ist über dem [Grundriss](grundriss/grundriss.json) von Claude aufgebaut. Die 85,33 × 85,33 m große Karte enthält 878 feste Platzierungen und 74 Grundrissanker einschließlich der Torreserve. [Platzierungsdatei](platzierung.json) enthalten Meterkoordinaten, Z-Drehungen, Skalierung und für jede Stamm-Kronen-Kombination eine gemeinsame Baum-ID. Die Quellfassung des Grundrisses ist über SHA-256 im Export festgehalten. Der gepackte [Blender-Aufbau](quellen/ausgestaltung.blend) enthält die ganze Welt.

| Karte | Werte |
|---|---|
| [Bodenkarte](bodenkarte.png) | Rot = Moos, Grün = Laub, Blau = Plattenweg, Schwarz = Erde. Die Kanalwerte geben die Deckkraft an. |
| [Bodenkarte 2](bodenkarte_2.png) | Rot = ruhiger, dunkler Boden der Bosslichtung. Grün und Blau sind 0. |
| [Wasserkarte](wasserkarte.png) | Weiß = flaches Wasser des Spiegelbachs, Schwarz = trocken. |

Alle drei Karten sind 1024 × 1024 Pixel groß, Norden liegt oben. Der begehbare Boden liegt bei Z = 0 m. Kronen sind als ausblendbare Teile gekennzeichnet. Die fünf Zugänge zur Bosslichtung bleiben in den festen Platzierungen frei. Die Einträge in `torverschluesse` liefern Position und Drehung für den Einbau der jeweils geschlossenen Zugänge. Am Rand des Südzugangs sind die Teile höchstens 1,2 m hoch. Die Aussparung `boss_schaustueck` bei X = 0 m, Y = 35,15 m und Z = 0 m nimmt das 12 m breite Außentor aus dem Tempel-Bausatz auf. Bis zu dieser Lieferung ist dort der Anlauf aus Platten und Wurzeln zu sehen.

[Mondpilzruine](ausgestaltung/pilzruine.png) · [Urbaum](ausgestaltung/urbaum.png) · [Spiegelbach](ausgestaltung/bach.png) · [Wächter](ausgestaltung/waechter.png) · [Roter Hain](ausgestaltung/roter_hain.png) · [Laternenpfad](ausgestaltung/laternenpfad.png) · [Bosslichtung, Südzugang](ausgestaltung/bosslichtung.png)

```powershell
python FirstGame_ArtPack/world3d/level1/quellen/ausgestalten_wald.py
python FirstGame_ArtPack/world3d/level1/quellen/materialkarte_vorschau.py
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' -b --factory-startup --python-exit-code 1 -P FirstGame_ArtPack/world3d/level1/quellen/vorschau_ausgestaltung_wald.py
```

**PASS** für Grundrissabgleich, Platzierungsformat, Karten, Maße der Zugänge und Blender-Bilder. `build_kit.py --world wald --dry` konnte alle 52 fest platzierten Teile umwandeln. Der Probelauf meldet Claude die noch fehlenden Regeln für Rollen, Lichtmarker, Kronen und die zusätzlichen Platzierungsabschnitte. **NOT RUN** für Import und Laufzeit. Wasser, Licht und Kronenausblendung sind in Blender angenähert. Lesbarkeit in Bewegung, Wind und die Verdeckung von Gegnern bleiben im Spiel zu prüfen.
