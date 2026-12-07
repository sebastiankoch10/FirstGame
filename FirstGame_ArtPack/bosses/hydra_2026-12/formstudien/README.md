# Hydra · Drei Formstudien · 07.12.2026

[Aktuelle Spielaufnahme](referenz_spiel.png) · [Vergleich A–C](vergleich.png) · [Sieben Elementköpfe zu A](elementkoepfe/alle_elemente.png)

Die drei Entwürfe verwenden den breit im Wasser liegenden Rücken, die hellen Rückenstacheln, den Schwanz und die drei Hälse der bestehenden Startpose. Die Augen- und Kehlakzente zeigen dieselben drei Elemente. Die Tafel zeigt die Konturen mit einer vereinfachten Wasserlinie und einheitlichem Licht.

| Studie | Modellierung |
|---|---|
| A · Breiter Kiefer | Mehr Breite an der Schnauze und am Kiefergelenk. Der vorhandene Hals setzt kräftiger hinter dem Kopf an. Die Rückenstacheln haben eine breitere Basis. |
| B · Fließende Hälse | Flacherer Kopf und sanfterer Übergang vom Schädel in den Hals. Die bestehenden Hörner folgen stärker der Halskurve. |
| C · Kantiger Schädel | Deutlichere Brauen und Wangenflächen. Größere Schuppenflächen und kantigere vorhandene Rückenstacheln. |

**Gewählt ist A.** Für das spätere Ummodellieren gelten dieselben Anschlusspunkte, Maße und Drehstufen. Kopfzahl und Elemente bleiben phasenabhängig bei drei, vier und fünf Köpfen. Angriffe, Arena und Kampfablauf bleiben erhalten. Die überzeichnete einzelne Zahnspitze in den Studien und der Farbtafel ist eine Bildabweichung. Für das Modell gilt der bestehende Zahnsatz.

## Kopffarben

Form A ist als Kopf mit breiterem Kiefer aus Blender gerendert. Alle Schuppen des Kopfsprites einschließlich Schnauze, Kiefer und Halsansatz tragen die jeweilige Elementfarbe. Es gibt je eine Fassung für Feuer, Eis, Blitz, Wind, Erde, Licht und Dunkelheit, jeweils in drei Schuppentönen. Grün gehört zur Windfassung. Hörner und Zähne behalten den Knochenton, Augen und Kehle ihre eigene Leuchtebene.

Die drei Startköpfe sind Eis, Blitz und Dunkelheit. Kopf 4 und 5 verwenden bei der bisherigen Phasenfolge erneut Eis und Blitz. Die [alte Teilfärbung](kopffarben_a.png) ist durch die voll eingefärbten Köpfe ersetzt. [Startköpfe](elementkoepfe/startkoepfe.png) · [Dateiformat, Maße und Einbauzuordnung](elementkoepfe/README.md)

## Schwanz

Der bestehende Schwanz rechts am Rücken ist als eigenes, animiertes Blender-Netz mit drei Rückenstacheln ausgearbeitet. Der Ansatz bleibt fest, während eine seitliche Bewegung und die Welle zur Spitze hin stärker werden. Die Spitze taucht ab und kommt wieder hoch.

- [Bewegung als Endlosschleife](schwanz/schwimmen.webp), 2 s bei 12 Bildern/s.
- [Tafel 1 · Ganze Bewegung](schwanz/tafel_1_koerperkurve.png), sechs Ansichten ohne Verdeckung.
- [Tafel 2 · Wasserlinie](schwanz/tafel_2_wasserlinie.png), zwölf sichtbare Posen. Der vollständige [Atlas](schwanz/atlas_24.png) enthält 24 RGBA-Zellen à 160 × 128 px, in sechs Spalten und vier Zeilen.
- [Blender-Szene](schwanz/schwanz.blend) und [Renderquelle](schwanz/bauen.py). [tafeln.py](schwanz/tafeln.py) erzeugt daraus Tafeln, Atlas und Vorschau.

Der Schwanz ist im gleichen Metermaß wie die Hydra aufgebaut. Der Wurzelpunkt in Körperkoordinaten liegt bei `(3.0, 0.6, −0.5) m`, die Wasserlinie in der Vorschau bei `Z = 0`. Atlas und Tafeln nutzen wie die Körpersprites 50 Kunstpixel pro Meter und 35° Blickneigung. Im Atlas liegt der projizierte Körperursprung bei ungefähr `(−98.5, 66.5)` px relativ zur linken oberen Zellenecke. Der Alt-Schwanz steckt in den derzeitigen Körperbildern. Beim Einbau sind die Körperbilder ohne eingebrannten Schwanz neu auszugeben. Die Schwanzphase soll an der fortlaufenden Bosszeit hängen, über Ankündigung und Wirkung von Angriffen hinweg. Position und Wassergrenze folgen Körper und Wasserhöhe im Spiel.

Formvergleich und ältere Teilfärbung entstanden mit ImageGen aus einer bestehenden Spielaufnahme. **PASS** für die neuen Kopfbögen und Leuchtmasken, 24 verschiedene Schwanzbilder, festen Wurzelpunkt, Wasserlinie und Schleifenschluss. **NOT RUN** für Einbau und Wiedergabe im Spiel.

<details>
<summary>ImageGen-Prompt</summary>

```text
Use case: style-transfer and shape comparison. Use the attached current FirstGame gameplay screenshot as the only design reference for the existing green three-headed hydra. Make ONE comparison sheet with THREE wide horizontal strips stacked vertically (A on top, B in middle, C at bottom), each showing exactly the same entire starting three-headed Hydra at the same steep top-down game camera, same zoom and rest pose, on the same plain matte dark blue-gray background with a restrained horizontal waterline. The image is a direct remodeling study for the same creature. Retain the screenshot's broad low partially submerged oval green back behind the necks, line of existing pale bone back spikes and existing tail curl low at the right. Retain exactly THREE low serpentine necks with ivory belly plates, visibly separate in silhouette, fanned left-center-right. Keep the existing forward and slightly down facing snouts, same length/reach positions, each head's existing two main backward horns and smaller cheek spurs as seen in the reference, same small eye and throat cues in ice, lightning and violet. Keep the muted emerald green scale color, ivory horn and belly color and geometry size; reproduce a readable game-style Blender toon-render look with a crisp dark pixel-art silhouette in each panel. Do not copy the screenshot UI, the player character, numbers, circular arena or attack effects. The screenshot's creature anatomy is the invariant, not its background.

A — top strip: give the existing heads a broader low predatory jaw and more visible jaw hinges. Slightly thicken the existing neck at the jaw transition. Spread the bases of existing dorsal spikes into the back, preserving their points and placement. Show the sculpted form difference on all three heads.
B — middle strip: give the same faces a flatter, finer streamlined wedge, soften the neck-to-skull bend and taper the same necks naturally while their curves and reach stay the same. Sweep the existing horns slightly along the neck shape. Keep the existing back and buoyant shape.
C — bottom strip: give the same heads a more angular carved brow and clearly defined cheek planes with larger natural overlapping patches of scales as part of the skin. Make existing spikes faceted with a broader base. Keep the green skin, supple neck and same underlying creature; this is living reptile anatomy, not rock or metal.

Each row must contain one complete copy of the EXISTING three-headed body from the reference with only these modest shape edits. No new anatomy, wings, tentacles, legs, collars, jewels, gear, accessories, extra horns, extra heads, flames or particles. The secondary silhouettes and all comparative lighting stay consistent. EXACTLY one small plain label A/B/C in the left margin, no other writing. Preserve the same waterline and visibility of the back in each row. Clear space between the three black-outline heads, no occluded faces or cropped necks. No redesign of the world or introduction of any other creature. Wide readable concept board.
```

</details>

<details>
<summary>ImageGen-Prompt für die Farbtafel</summary>

```text
Use case: stylized-concept. The reference is the existing FirstGame Hydra remodel comparison. Use ONLY its top row A as the exact creature form. Create a landscape model sheet of exactly five separate views of the SAME A head shape, in five equal labeled columns with the same slightly top-down three-quarter view. Each crop contains the broad short lower jaw, green forward-facing muzzle and original two backward ivory horns, small existing ivory cheek spikes, eye, and a short stub of green neck. Match the reference green ground palette and toon-render shading. The FIVE heads will coexist on ONE boss in later phases, so their dorsal crown and upper side scales have five distinctive colours. Directly forward-facing snout scales, lower front cheeks and short front neck retain the original emerald green on every head; the existing ivory horn, teeth and underside stay natural. The colour change is ONLY on the surfaces of the upper skull and side scale fields behind the front of the snout, with organic boundaries across individual scales. Make colour easily readable in the steep game camera. No separate objects, new anatomy, symbols, extra jaw fangs, armour, jewels, crests, effects or painted stripes.

From left to right, the exact five colour comparisons: 1 ice blue top scales and cool cyan eye; 2 ochre-gold top scales and pale yellow eye; 3 muted dark plum-purple top scales and violet eye; 4 saturated deep blue-turquoise top scales and icy cyan eye (noticeably stronger turquoise and darker than #1); 5 muted red copper top scales and pale yellow eye (warm copper clearly distinct from gold, lightning eye retained). Include the exact single label "1", "2", "3", "4", or "5" below its matching head. Neutral dark blue-gray ground, no other writing. All five show identical geometry and direction. Keep full horns visible, leave generous room between heads, no body or landscape.
```

</details>
