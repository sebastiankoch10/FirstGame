# Tempel

## Paket 1 · Stilprobe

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

| Teil | Maße X/Y/Z in m | Dreiecke | Texturen | Marker |
|---|---|---:|---|---|
| [bodensiegel](bausatz/bodensiegel/bodensiegel.json) | 6,40 × 6,40 × 0,00 | 72 | siegel_farbe | — |
| [hofprobe](bausatz/hofprobe/hofprobe.json) | 24,00 × 14,00 × 0,00 | 128 | hofpflaster_farbe | — |
| [nischenwand](bausatz/nischenwand/nischenwand.json) | 4,57 × 1,06 × 3,51 | 2652 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe, tempel_bronze_farbe | licht_kerze |
| [saeulengang](bausatz/saeulengang/saeulengang.json) | 6,76 × 1,32 × 6,28 | 2712 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe, tempel_bronze_farbe | — |
| [saeulenstumpf](bausatz/saeulenstumpf/saeulenstumpf.json) | 1,32 × 1,20 × 1,24 | 320 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe | — |
| [torwaechter](bausatz/torwaechter/torwaechter.json) | 1,52 × 1,30 × 3,01 | 834 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe, tempel_bronze_farbe | — |
| [treppenfront](bausatz/treppenfront/treppenfront.json) | 3,70 × 2,59 × 1,17 | 1188 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe | — |
| [wurzelbruch](bausatz/wurzelbruch/wurzelbruch.json) | 2,59 × 1,00 × 0,14 | 176 | kalkstein_dunkel_farbe, tempel_bronze_farbe | — |

**PASS** für Eevee-Render, Export, Format und technische Sichtprüfung. **NOT RUN** für GameMaker-Import und Laufzeit. Der Nutzer bestätigte die Stilrichtung des warmen, offenen Haupthofs am 06.12.2026 mit „ja, mach weiter“.

## Paket 2 · Bausatz

Der Bausatz erweitert die acht Teile der Stilprobe um 53 neue Teile. [Kontaktbogen mit 61 Teilen](bausatz/uebersicht.png) · [Teiledaten](bausatz/teile_paket_2.json) · [Blender-Quelle](quellen/bausatz_tempel.blend)

- [Außentor vom Wald aus](bausatz/aussentor_vorschau.png). Der Rahmen ist 12 m breit und 3,54 m tief. Die geschlossene Stellung besteht aus `tor_aussen`, `tor_aussen_fluegel_w` und `tor_aussen_fluegel_o`. Die JSON des Rahmens gibt beide lokalen Positionen und Scharnierpunkte an. Für die offene Ankunft im Tempel steht der Rahmen an der Südmauer.
- [Abstieg zum Versunkenen Tempel](bausatz/abstieg_vorschau.png). Die Treppe ist 14 m breit. Setzt man sie auf Z = −3,48 m, liegt der oberste Tritt auf der Höhe des Hallenbodens. `abstieg_siegel` ist einzeln bewegbar. Am Treppenfuß tragen Glimmstein und zwei Korallenmarker das türkise Licht.
- Die Hallentore haben 6 m lichte Breite. `verschluss_a` ist ein geschlossener Flügel, `verschluss_b` ein Fallgitter. `verschluss_sued` ist 1,05 m hoch. Die drei Verschlüsse sind separate Teile mit Bodenursprung und Breite entlang X. Das offene Hoftor ist 5 m breit.
- Hallenfliesen und nasser Stein ergänzen das Hofpflaster. Mauern, Fenster, Gebälk, Säulen, Brüstungen, gebrochene Figuren, Becken, Kerzen, Wandhalter und Opferplatten begleiten die Höfe. Wein und Banner haben Biegegewichte im roten Vertexkanal. Die oberen Ansatzpunkte bleiben fest.
- Ruine, Altar, Quelle, Schrein und Lager passen je in eine 4 × 4 m große Stellfläche. Die Mitte bleibt frei und jeder Fundort hat einen Licht-Marker.

```powershell
python FirstGame_ArtPack/world3d/tempel/quellen/materialien_bausatz_tempel.py
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' -b --factory-startup --python-exit-code 1 -P FirstGame_ArtPack/world3d/tempel/quellen/build_bausatz_tempel.py
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' -b --factory-startup --python-exit-code 1 -P FirstGame_ArtPack/world3d/tempel/quellen/render_bausatz_tempel.py
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' -b --factory-startup --python-exit-code 1 -P FirstGame_ArtPack/world3d/tempel/quellen/vorschau_tempel.py -- --bausatz
python FirstGame_ArtPack/world3d/tempel/quellen/pruefen_bausatz_tempel.py
```

**PASS** für Export und Format. **NOT RUN** für Einbau und Laufzeit. Die Lichtwirkung von Glimmstein und Feuer im Spiel sowie das Öffnen der Torflügel und des Siegels sind beim Einbau zu prüfen.

<details>
<summary>Teiltabelle Paket 2</summary>

| Teil | Maße X/Y/Z in m | Dreiecke | Texturen | Marker |
|---|---|---:|---|---|
| [abstieg](bausatz/abstieg/abstieg.json) | 14,00 × 7,39 × 3,83 | 7212 | abstieg_glimmstein_farbe, abstieg_glimmstein_leuchten, kalkstein_dunkel_farbe, kalkstein_hoch_farbe, nassstein_farbe | licht_koralle, licht_koralle |
| [abstieg_siegel](bausatz/abstieg_siegel/abstieg_siegel.json) | 7,19 × 0,92 × 0,84 | 972 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe, tempel_bronze_farbe | — |
| [altar](bausatz/altar/altar.json) | 2,08 × 1,31 × 1,08 | 512 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe, tempel_bronze_farbe | — |
| [aussenmauer](bausatz/aussenmauer/aussenmauer.json) | 5,98 × 1,25 × 4,07 | 1368 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe | — |
| [banner](bausatz/banner/banner.json) | 1,74 × 0,13 × 2,23 | 348 | bannerstoff_farbe, tempel_bronze_farbe | — |
| [beckenrand](bausatz/beckenrand/beckenrand.json) | 3,03 × 3,04 × 0,34 | 1836 | nassstein_farbe | — |
| [bogen_ganz](bausatz/bogen_ganz/bogen_ganz.json) | 5,82 × 1,05 × 4,05 | 2036 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe, tempel_bronze_farbe | — |
| [bogen_gebrochen](bausatz/bogen_gebrochen/bogen_gebrochen.json) | 5,82 × 1,02 × 3,99 | 1608 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe | — |
| [bruestung](bausatz/bruestung/bruestung.json) | 3,99 × 0,78 × 0,98 | 708 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe | — |
| [decal_laub](bausatz/decal_laub/decal_laub.json) | 1,60 × 1,16 × 0,00 | 72 | decal_laub_farbe | — |
| [decal_moos](bausatz/decal_moos/decal_moos.json) | 1,43 × 1,16 × 0,00 | 72 | decal_moos_farbe | — |
| [decal_rinne](bausatz/decal_rinne/decal_rinne.json) | 3,20 × 0,47 × 0,00 | 72 | decal_rinne_farbe | — |
| [decal_riss](bausatz/decal_riss/decal_riss.json) | 2,40 × 0,95 × 0,00 | 72 | decal_riss_farbe | — |
| [decal_russ](bausatz/decal_russ/decal_russ.json) | 1,56 × 1,31 × 0,00 | 72 | decal_russ_farbe | — |
| [decal_wurzeln](bausatz/decal_wurzeln/decal_wurzeln.json) | 2,30 × 1,43 × 0,00 | 72 | decal_wurzeln_farbe | — |
| [fackelhalter](bausatz/fackelhalter/fackelhalter.json) | 0,51 × 0,68 × 0,66 | 340 | kalkstein_dunkel_farbe, tempel_bronze_farbe | licht_feuer |
| [fenstermauer](bausatz/fenstermauer/fenstermauer.json) | 4,13 × 0,83 × 3,56 | 936 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe | — |
| [feuerschale_gross](bausatz/feuerschale_gross/feuerschale_gross.json) | 1,19 × 1,04 × 1,14 | 416 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe, tempel_bronze_farbe | licht_feuer |
| [fundort_altar](bausatz/fundort_altar/fundort_altar.json) | 3,96 × 3,96 × 1,05 | 944 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe, tempel_bronze_farbe | licht_kerze |
| [fundort_lager](bausatz/fundort_lager/fundort_lager.json) | 3,96 × 3,96 × 0,62 | 972 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe, tempel_bronze_farbe | licht_kerze |
| [fundort_quelle](bausatz/fundort_quelle/fundort_quelle.json) | 3,96 × 3,96 × 0,84 | 1340 | abstieg_glimmstein_farbe, abstieg_glimmstein_leuchten, kalkstein_hoch_farbe, nassstein_farbe | licht_koralle |
| [fundort_ruine](bausatz/fundort_ruine/fundort_ruine.json) | 3,96 × 3,96 × 1,52 | 864 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe | licht_kerze |
| [fundort_schrein](bausatz/fundort_schrein/fundort_schrein.json) | 3,96 × 3,96 × 1,70 | 882 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe, tempel_bronze_farbe | licht_kerze |
| [gebaelkrest](bausatz/gebaelkrest/gebaelkrest.json) | 2,50 × 0,71 × 0,53 | 864 | kalkstein_hoch_farbe, tempel_bronze_farbe | — |
| [glimmbecken](bausatz/glimmbecken/glimmbecken.json) | 1,59 × 1,43 × 1,02 | 364 | abstieg_glimmstein_farbe, abstieg_glimmstein_leuchten, kalkstein_dunkel_farbe | licht_koralle |
| [hallentor_nordost](bausatz/hallentor_nordost/hallentor_nordost.json) | 7,52 × 1,02 × 2,72 | 1080 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe | — |
| [hallentor_nordwest](bausatz/hallentor_nordwest/hallentor_nordwest.json) | 7,52 × 1,02 × 3,95 | 1608 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe | — |
| [hallentor_rahmen](bausatz/hallentor_rahmen/hallentor_rahmen.json) | 7,52 × 1,21 × 4,24 | 2190 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe, tempel_bronze_farbe | — |
| [hallentor_west](bausatz/hallentor_west/hallentor_west.json) | 7,52 × 1,05 × 4,01 | 2036 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe, tempel_bronze_farbe | — |
| [hofmauer](bausatz/hofmauer/hofmauer.json) | 3,99 × 0,82 × 3,00 | 888 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe | — |
| [hofmauer_bruch](bausatz/hofmauer_bruch/hofmauer_bruch.json) | 3,98 × 0,71 × 2,28 | 636 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe | — |
| [hoftor](bausatz/hoftor/hoftor.json) | 6,52 × 1,21 × 4,24 | 2190 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe, tempel_bronze_farbe | — |
| [kerzenfeld](bausatz/kerzenfeld/kerzenfeld.json) | 3,32 × 1,73 × 0,29 | 1044 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe | licht_kerze, licht_kerze, licht_kerze |
| [kerzengruppe](bausatz/kerzengruppe/kerzengruppe.json) | 1,19 × 1,08 × 0,28 | 252 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe | licht_kerze |
| [mauerecke_niedrig](bausatz/mauerecke_niedrig/mauerecke_niedrig.json) | 2,46 × 0,54 × 0,84 | 336 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe | — |
| [opferschale](bausatz/opferschale/opferschale.json) | 0,86 × 0,86 × 0,27 | 456 | kalkstein_dunkel_farbe, tempel_bronze_farbe | — |
| [saeule_bruch](bausatz/saeule_bruch/saeule_bruch.json) | 1,33 × 1,22 × 2,18 | 308 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe | — |
| [saeule_ganz](bausatz/saeule_ganz/saeule_ganz.json) | 1,32 × 1,32 × 4,75 | 888 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe, tempel_bronze_farbe | — |
| [saeule_vordergrund](bausatz/saeule_vordergrund/saeule_vordergrund.json) | 1,33 × 1,22 × 1,20 | 308 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe | — |
| [saeulengang_ecke](bausatz/saeulengang_ecke/saeulengang_ecke.json) | 3,14 × 3,14 × 3,60 | 1020 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe | — |
| [saeulengang_ende](bausatz/saeulengang_ende/saeulengang_ende.json) | 2,06 × 1,32 × 4,17 | 996 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe, tempel_bronze_farbe | — |
| [saeulentrommel](bausatz/saeulentrommel/saeulentrommel.json) | 1,38 × 1,12 × 1,10 | 148 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe | — |
| [statue_bruch](bausatz/statue_bruch/statue_bruch.json) | 1,31 × 1,17 × 1,22 | 226 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe, tempel_bronze_farbe | — |
| [statue_fragment](bausatz/statue_fragment/statue_fragment.json) | 0,79 × 0,82 × 0,59 | 188 | kalkstein_hoch_farbe, tempel_bronze_farbe | — |
| [tor_aussen](bausatz/tor_aussen/tor_aussen.json) | 12,00 × 3,54 × 6,67 | 4802 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe, tempel_bronze_farbe, wein_blatt_farbe | licht_feuer, licht_feuer |
| [tor_aussen_fluegel_o](bausatz/tor_aussen_fluegel_o/tor_aussen_fluegel_o.json) | 3,43 × 0,56 × 5,27 | 2002 | kalkstein_dunkel_farbe, tempel_bronze_farbe | — |
| [tor_aussen_fluegel_w](bausatz/tor_aussen_fluegel_w/tor_aussen_fluegel_w.json) | 3,43 × 0,56 × 5,27 | 2002 | kalkstein_dunkel_farbe, tempel_bronze_farbe | — |
| [truemmer](bausatz/truemmer/truemmer.json) | 1,63 × 1,31 × 0,23 | 864 | kalkstein_dunkel_farbe, kalkstein_hoch_farbe | — |
| [verschluss_a](bausatz/verschluss_a/verschluss_a.json) | 6,00 × 0,56 × 3,24 | 1746 | kalkstein_dunkel_farbe, tempel_bronze_farbe | — |
| [verschluss_b](bausatz/verschluss_b/verschluss_b.json) | 6,00 × 0,33 × 3,13 | 930 | kalkstein_dunkel_farbe, tempel_bronze_farbe | — |
| [verschluss_sued](bausatz/verschluss_sued/verschluss_sued.json) | 6,00 × 0,24 × 1,05 | 740 | kalkstein_dunkel_farbe, tempel_bronze_farbe | — |
| [wasserrinne](bausatz/wasserrinne/wasserrinne.json) | 1,09 × 2,05 × 0,21 | 648 | nassstein_farbe | — |
| [wein](bausatz/wein/wein.json) | 1,51 × 0,31 × 2,39 | 72 | wein_blatt_farbe | — |

</details>

## Paket 3 · Ausgestaltung

Der Tempel ist auf Claudes [Grundriss](grundriss/grundriss.json) aufgebaut. Die [Platzierungsdatei](platzierung.json) enthält 398 feste Platzierungen und deckt alle 67 Grundrissanker ab. Die sieben Orte führen vom Vorhof über den Haupthof mit Vogelsiegel bis zum Abstieg. Im frei belegbaren Nordosthof stehen alte Wasserrinnen und die ersten Glimmkorallen. In der Kerzenhalle bleibt der Mittelgang frei. Wiederverwendete Waldteile stehen als `level1/<teil>` in der Platzierungsdatei. Die [Blender-Szene](quellen/ausgestaltung.blend) enthält die gesamte Welt mit gepackten Texturen.

[Vorhof](ausgestaltung/vorhof.png) · [Haupthof](ausgestaltung/haupthof.png) · [Garten](ausgestaltung/garten.png) · [Beckenhof](ausgestaltung/beckenhof.png) · [Kerzenhalle](ausgestaltung/bannerhalle.png) · [Nordosthof](ausgestaltung/nordost.png) · [Halle des Abstiegs](ausgestaltung/abstieg.png)

| Datei | Inhalt |
|---|---|
| [Bodenkarte](bodenkarte.png) | Rot = Hallenfliesen, Grün = nasser Stein, Blau = Gartenerde aus dem Wald, Schwarz = Hofpflaster. |
| [Wasserkarte](wasserkarte.png) | Weiß = flaches Wasser des Beckenhofs, Schwarz = trocken. |

Beide Karten haben 1024 × 1024 Pixel. Norden liegt oben, der begehbare Tempelboden auf Z = 0 m. Die tiefere Wasserfläche des Abstiegs steht separat in `abstieg` in der Platzierungsdatei. `bodenoeffnungen` gibt den Ausschnitt am Treppenlauf vor. `torverschluesse` enthält die fünf möglichen Verschlussplatzierungen. Das Spiel setzt ab Minute 25 je Lauf vier davon. `fundort_teile` benennt die Varianten für die Fundorte eines Laufs.

### Übergabe des Außentors an den Wald

Das Tor passt in die reservierte Zone `boss_schaustueck` des Waldes. Der Rahmen steht bei X = 0 m, Y = 35,15 m und Z = 0 m, mit der Schauseite nach Süden. Dazu kommen beide Flügel mit ihren relativen Koordinaten und Scharnierpunkten aus [tor_aussen.json](bausatz/tor_aussen/tor_aussen.json). Im Tempel steht der Rahmen an der Südmauer als offene Ankunft.

```powershell
python FirstGame_ArtPack/world3d/tempel/quellen/ausgestalten_tempel.py
python FirstGame_ArtPack/world3d/tempel/quellen/materialkarte_tempel.py
& 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe' -b --factory-startup --python-exit-code 1 -P FirstGame_ArtPack/world3d/tempel/quellen/vorschau_tempel.py
```

**PASS** für Grundrissabgleich, Gelände-Karten, Blender-Vorschau und direkte Umwandlung der 49 verwendeten OBJ-Quellen einschließlich Verschlüssen und Fundorten. **FAIL** für den aktuellen Spiel-Bausatz-Probelauf. Sein Pfadauflöser sucht die vier vorhandenen Waldreferenzen im Tempel-Ordner. **NOT RUN** für Einbau und Laufzeit. Wasser und Licht sind in Blender angenähert. Der Einbau prüft die Warnflächen auf dem Boden und den Blick auf die Figuren an den Toren.
