# dampf — Elementreaktion

05.12.2026 · Codex. Originale eingebaute Imagegen-Erzeugung und genehmigte Python-Aufbereitung. Grafikquelle, noch nicht importiert; keine persönliche Abnahme.

Feuer + Eis: niedriger rollender Dampf, Radius 70 Welteinheiten; zentraler Körper im Kern, rückwärtige und vordere Randrollen in Ferne/Nähe.

## Format und Ansatz

- RGBA, **512 × 512 je Zelle**, ein Kunstpixel = **2 × 2 Dateipixel**. Grautreppe **24/48/80/112/152/188/224/255**, Alpha getrennt; transparente Pixel RGB 0.
- Genau **eine neutrale Zeile**, keine Rangblöcke, kein Haki. Farben/Licht bleiben beim Spiel.
- Ansatz **(0,5; 0,75)** der Zelle: Fuß-/Bodenpunkt bzw. Ansatz an der Flamme oder Unterkante der Wolke. Gewitterwolke steht durch das Spiel über dem Spieler, nicht durch einen mitgezeichneten Höhenversatz. Bei beiden senkrechten Schlägen ist der Ansatz der Bodentreffer.
- Gemeinsames maximales Bildmaß der drei Ebenen **280 × 140 Dateipixel**, ein physischer Faktor über sämtliche Phasen. Kleine Restteile dürfen deutlich weniger Platz belegen; Dateizellen selbst bleiben unverändert.
- **Ferne** hintere Effektteile hinter der Figur, **Kern** die eigentliche Form, **Nähe** die vorderen Teile/Funken. Diese Formulierung meint Zeichenreihenfolge: Ferne zuerst hinter die Figur, Nähe zuletzt davor. Keine mitgezeichneten Bodenschatten oder Lichthalos.

## Dateien

| Datei | Phase | Zeitspalten |
|---|---|---:|
| `dampf_ferne.png` | loop, ferne | 8 |
| `dampf_kern.png` | loop, kern | 8 |
| `dampf_naehe.png` | loop, naehe | 8 |
| `dampf_an_ferne.png` | an, ferne | 4 |
| `dampf_an_kern.png` | an, kern | 4 |
| `dampf_an_naehe.png` | an, naehe | 4 |
| `dampf_aus_ferne.png` | aus, ferne | 4 |
| `dampf_aus_kern.png` | aus, kern | 4 |
| `dampf_aus_naehe.png` | aus, naehe | 4 |

Die Hauptdateien sind eine Schleife. Der WebP-Loop ist technisch gesichtet, der Pixelvergleich des Übergangs ist nur eine zusätzliche Heuristik. Anzeigezeit 100 ms ist Vorschau, kein Spielwert.
`_an` und `_aus` sind je vier einzeln gezeichnete Aufbau-/Vergehensphasen. `_an` endet am bereitstehenden Material; `_aus` beginnt damit und löst es auf. Nicht als neue Zünd-/Schadenszeit in das Spiel übernehmen.

[Kontaktbogen](kontakt.png)
 · [dampf: WebP](dampf_animation.webp)
 · [dampf_an: WebP](dampf_an_animation.webp)
 · [dampf_aus: WebP](dampf_aus_animation.webp)

Herkunft, vollständiger Prompt, feste Quellzuordnung, Größenmaß und Dateien: `lieferung.json`; die gemeinsame reproduzierbare Auswahl steht in `../quellen_liste.json`. Rohbilder nicht importieren.

## Prüfung und offen

**PASS:** Format (RGBA, Grautreppe, Null-RGB, vollständiges 2×2-Raster, freie Zellränder, gemeinsames Größenmaß), technische Sichtprüfung und bei Schleifen Übergangsprüfung. **NOT RUN:** Import, Farben/Licht im Spiel, Hitbox-/Schadens-/Tonsynchronität, Gameplay und Laufzeitleistung. Einbau/Tests macht Claude, künstlerische Abnahme nur der Nutzer.
