# Verzauberter Wald · Paket 1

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

| Teil | Ma?e X/Y/Z in m | Dreiecke | Texturen | Marker |
|---|---|---:|---|---|
| [ahorn_krone](bausatz/ahorn_krone/ahorn_krone.json) | 4,99 ? 4,24 ? 2,06 | 2016 | ahorn_blatt_farbe, laub_ahorn_farbe | ? |
| [ahorn_stamm](bausatz/ahorn_stamm/ahorn_stamm.json) | 3,41 ? 2,79 ? 4,21 | 1268 | rinde_farbe, ruinenstein_farbe | ? |
| [baumstumpf](bausatz/baumstumpf/baumstumpf.json) | 1,59 ? 1,39 ? 0,95 | 210 | rinde_farbe | ? |
| [blumen](bausatz/blumen/blumen.json) | 1,70 ? 1,62 ? 1,22 | 50 | blumen_blatt_farbe | ? |
| [bodenprobe](bausatz/bodenprobe/bodenprobe.json) | 24,00 ? 14,00 ? 0,00 | 128 | waldboden_erde_farbe | ? |
| [busch](bausatz/busch/busch.json) | 2,02 ? 1,90 ? 1,29 | 50 | busch_blatt_farbe | ? |
| [eiche_krone](bausatz/eiche_krone/eiche_krone.json) | 5,03 ? 4,44 ? 2,19 | 2016 | eiche_blatt_farbe, laub_eiche_farbe | ? |
| [eiche_stamm](bausatz/eiche_stamm/eiche_stamm.json) | 3,69 ? 2,79 ? 4,39 | 1268 | rinde_farbe, ruinenstein_farbe | ? |
| [farn](bausatz/farn/farn.json) | 1,68 ? 1,79 ? 1,26 | 50 | farn_blatt_farbe | ? |
| [fels](bausatz/fels/fels.json) | 2,00 ? 1,33 ? 1,03 | 160 | ruinenstein_farbe | ? |
| [feuerschale](bausatz/feuerschale/feuerschale.json) | 1,34 ? 1,34 ? 1,77 | 1138 | bronze_farbe, glut_farbe, glut_leuchten, ruinenstein_farbe, schalenbronze_farbe | licht_feuer |
| [mauer_fenster](bausatz/mauer_fenster/mauer_fenster.json) | 2,88 ? 0,85 ? 2,71 | 1846 | pflaster_farbe, ruinenstein_farbe, strauch_blatt_farbe | ? |
| [mondpilze](bausatz/mondpilze/mondpilze.json) | 1,92 ? 1,21 ? 1,38 | 1884 | pilzhaut_farbe, pilzsaum_farbe, pilzsaum_leuchten, pilzstiel_farbe | licht_pflanze |
| [plattenweg](bausatz/plattenweg/plattenweg.json) | 3,21 ? 3,01 ? 0,04 | 2700 | pflaster_farbe | ? |
| [saeule_bruch](bausatz/saeule_bruch/saeule_bruch.json) | 1,38 ? 1,12 ? 2,94 | 1412 | pflaster_farbe, ruinenstein_farbe, strauch_blatt_farbe | ? |
| [strauch](bausatz/strauch/strauch.json) | 1,88 ? 1,95 ? 1,48 | 50 | strauch_blatt_farbe | ? |
| [urbaum_krone](bausatz/urbaum_krone/urbaum_krone.json) | 5,50 ? 4,24 ? 2,15 | 2016 | laub_urbaum_farbe, urbaum_blatt_farbe | ? |
| [urbaum_stamm](bausatz/urbaum_stamm/urbaum_stamm.json) | 3,62 ? 2,79 ? 4,36 | 1284 | rinde_farbe, ruinenstein_farbe, strauch_blatt_farbe | ? |

**PASS** f?r Eevee-Render, Export, Texturformat, Kamera und technische Sichtpr?fung. **NOT RUN** f?r GameMaker-Import und Laufzeit. Der Look wartet auf das Urteil des Nutzers.
