# Tempel · Paket 1

06.12.2026 · Codex. Vorschau auf den trockenen Haupthof des neuen Level 2. Zwei warme Feuerschalen, ein helles offenes Portal, ein steinerner Torwächter und eine vom Ahorn zurückeroberte Treppenfront rahmen das ruhige Bodenfeld. Die Wurzel hebt ein Fragment am Rand des Vogelsiegels an. [Spielkamera](stilprobe/vorschau_1.png) · [Blender-Szene](quellen/stilprobe.blend)

## Geplante Orte von Süd nach Nord

1. **Vorhof der Wächter.** Hinter dem Außentor rahmen zwei Statuen und offene Feuer die freie Ankunftsfläche.
2. **Haupthof des Vogelsiegels.** Die breiteste Pflastermitte fasst das alte Siegel, während Säulengänge an den Seiten Schatten werfen.
3. **Garten der offenen Halle.** Ein Baum wächst in einer dachlosen Ruine durch das Pflaster, mit freier Kampffläche zwischen Wurzelinseln.
4. **Beckenhof.** Flaches Wasser und leise Rinnen spiegeln zum ersten Mal das Feuer und kündigen die nasse Welt unter dem Tempel an.
5. **Halle der erloschenen Banner.** Niedrige Kerzengruppen und verwitterte Banner rahmen eine freie, dachlose Halle.
6. **Halle des Abstiegs.** Die letzte offene Kampffläche liegt südlich der großen Treppe nach unten, hinter deren Siegel sich türkises Licht zeigt.

Der Haupthof ist die Stilprobe. Außentor, weitere Höfe und der Abstieg folgen als Teile von Paket 2 nach der Stilentscheidung.

## Dateiformat und Übergabe

Der 24 × 14 m große Hofboden liegt bei z=0. Der gerissene Bodenreliefteil bleibt unter 0,15 m. Die Treppenfront steht als Randkulisse. Die Spielkamera verwendet 28° vertikalen Blickwinkel, 52° Neigung und 22,6 m Abstand. Die flache Maßfigur misst 1,67 m. Die PNG-Grundfarben enthalten kein Szenenlicht. Die Vorschau verwendet die Feuer- und Kerzenmarker mit warmen Punktlichtern.

Feuerschalen, Ahorn, Strauch, Farn und Fels stammen direkt aus `level1/bausatz/`. Die Zuordnung läuft in [pruefung.json](stilprobe/pruefung.json) über Pfade wie `level1/feuerschale`. Blender enthält gepackte Texturen für die Vorschau. Die neuen OBJ/MTL-Dateien verwenden relative Texturpfade, Normalen, UVs und triangulierte Flächen. Das endgültige Licht und die Lesbarkeit des Siegels unter Bosswarnungen werden beim Einbau geprüft.

```powershell
python FirstGame_ArtPack/world3d/tempel/quellen/materialien_tempel.py
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' -b --factory-startup --python-exit-code 1 -P FirstGame_ArtPack/world3d/tempel/quellen/build_stilprobe_tempel.py
python FirstGame_ArtPack/world3d/tempel/quellen/pruefen_tempel.py
```

## Teile

| Teil | Ma?e X/Y/Z in m | Dreiecke | Texturen | Marker |
|---|---|---:|---|---|
| [bodensiegel](bausatz/bodensiegel/bodensiegel.json) | 6,40 ? 6,40 ? 0,00 | 72 | siegel_farbe | ? |
| [hofprobe](bausatz/hofprobe/hofprobe.json) | 24,00 ? 14,00 ? 0,00 | 128 | hofpflaster_farbe | ? |
| [nischenwand](bausatz/nischenwand/nischenwand.json) | 4,57 ? 1,06 ? 3,51 | 2652 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe, tempel_bronze_farbe | licht_kerze |
| [saeulengang](bausatz/saeulengang/saeulengang.json) | 6,76 ? 1,32 ? 6,28 | 2712 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe, tempel_bronze_farbe | ? |
| [saeulenstumpf](bausatz/saeulenstumpf/saeulenstumpf.json) | 1,32 ? 1,20 ? 1,24 | 320 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe | ? |
| [torwaechter](bausatz/torwaechter/torwaechter.json) | 1,52 ? 1,30 ? 3,01 | 834 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe, tempel_bronze_farbe | ? |
| [treppenfront](bausatz/treppenfront/treppenfront.json) | 3,70 ? 2,59 ? 1,17 | 1188 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe | ? |
| [wurzelbruch](bausatz/wurzelbruch/wurzelbruch.json) | 2,59 ? 1,00 ? 0,14 | 176 | kalkstein_dunkel_farbe, tempel_bronze_farbe | ? |

**PASS** f?r Eevee-Render, Export, Format und technische Sichtpr?fung. **NOT RUN** f?r GameMaker-Import und Laufzeit. Der Look wartet auf das Urteil des Nutzers.
