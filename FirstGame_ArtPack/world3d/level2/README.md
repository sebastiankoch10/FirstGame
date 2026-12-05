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

## Danach

Paket 1 ist zur Look-Entscheidung vorgelegt. **Paket 2/3 werden erst danach ausgearbeitet.** Der [Auftrag, Paket 1](../AUFTRAG_CODEX_WELT3D_LEVEL2_2026-12.md) verlangt: „Dann anhalten und berichten. Der Nutzer entscheidet über den Look, bevor der Bausatz in die Breite geht.“ Die derzeitigen neun Teile sind ausschließlich die in der Probe verwendeten Teile, kein vollständiger Bausatz.
