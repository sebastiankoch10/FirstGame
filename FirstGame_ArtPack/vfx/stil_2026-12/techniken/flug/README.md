# Flug — Formatversuch, keine verwendbare Lieferung

Stand: 04.12.2026. Erzeugt mit dem eingebauten Imagegen-Werkzeug; kein Import, keine GameMaker-Ressourcen. Beide PNGs sind **abgelehnte Entwürfe**, keine Kern-Ebene für Claude. Künstlerische Abnahme: nicht erfolgt.

## Soll

- Drei Dateien `flug_ferne.png`, `flug_kern.png`, `flug_naehe.png`, deckungsgleich; noch nicht geliefert.
- Zellen 512 × 512, acht Zeitspalten; Spalten 1–2 Aufbau, 3–4 Treffer, 5–8 Nachklang. Trefferbild: Spalte 3.
- Erster Versuch: drei neutrale Zeilen, Stufe 1 / 6 / 9. Weitere Elementformen und Bogenflug-Ansichten fehlen.
- Zellmitte (0,5; 0,5); geplanter Kopfansatz (300/512; 0,5), nach rechts. Tatsächliche Ansatzstabilität nicht nachgewiesen.
- Figurmaßstab: 160 px Standhöhe in der Zelle entsprechen 80 px im Spiel. Nicht durch eine Referenzfigur im Entwurf verifiziert.

## Prüfung

Gemessen mit `System.Drawing.Bitmap`, alle Pixel vollständig durchlaufen; nicht graue Pixel zählen nur bei Alpha > 0.

| Prüfung | Entwurf 01 | Entwurf 02 |
|---|---:|---:|
| Bildgröße | 2048 × 768 | 2048 × 768 |
| Sollbildgröße | 4096 × 1536 | 4096 × 1536 |
| Implizite Zellgröße bei 8 × 3 | 256 × 256 | 256 × 256 |
| Alpha Minimum / Maximum | 0 / 254 | 0 / 254 |
| Vollständig transparente Pixel | 995266 | 1327424 |
| Nicht graue sichtbare Pixel | 446419 | 200221 |
| Format und Graustufen | FAIL | FAIL |

Sichtprüfung: Lichtschleier weiterhin vorhanden, kein belastbarer Nachweis eines einheitlichen Pixelrasters. Die vorhandene Transparenz ist keine Bestätigung sauberer Kanten. Ebenentrennung, Verlauf als Animation und Maßstab: **NOT RUN**. Laufzeitprüfliste 3a: **NOT RUN**, da kein Einbau erlaubt ist. Serienproduktion: **BLOCKED** bis zur Entscheidung über deterministische Nachbearbeitung bzw. direkte Rasterzeichnung. Kein bloßes Hochskalieren als Qualitätsnachweis.

## Verwendete Prompts

### Entwurf 01 — Neugenerierung, transparenter Hintergrund angefordert

Create a production pixel-art VFX sprite sheet, grayscale ONLY, genuinely transparent background. Asset: reusable projectile FLUG core layer (kern), not a whole attack. Exact canvas 4096x1536: 8 columns by 3 rows, cells 512x512. No labels, grid, border, shadow or background. Each cell identical origin (256,256); projectile points right, head at (300,256), trail extends left. Consistent crisp 2px pixel clusters. Row1 neutral compact projectile, maximum 120px long, 64px tall; row2 rank6 maximum 240px long 120px tall with extra orbiting narrow secondary strand; row3 rank9 same as row2 with dark jagged lightning arcs and tiny white cores. Eight animation columns: 1-2 buildup, 3 peak contact flash, 4 sustained impact, 5-8 fading fragments. Maintain head anchor and leave generous transparent margins; never cross cell boundaries. Sculpted volumetric teardrop core with white pinpoint, bright light facets, midgray body and charcoal underside. Use full grayscale range, no bloom, no ground shadow, no baked trajectory. Original high quality action RPG pixel effect. This is ONLY the core layer, rear haze and foreground sparks will be separate aligned sheets.

### Entwurf 02 — Bearbeitung von Entwurf 01, Transparenz angefordert

Correct this sprite sheet for actual game asset use. Keep the 8 columns, 3 rows, grayscale projectile forms and rank progression. REQUIRED final PNG canvas 4096 x 1536 with 512 x 512 cells. Remove ALL soft glow, halos, gradients, smoky background and haze. Background must be truly alpha=0, including between every single pixel cluster. No black or gray background. Only sharp pixel-art projectile solids with discrete grayscale values. No blur. Head of projectile anchored at x=300 y=256 within every 512px cell, consistent same size within each row. Columns 1-2 buildup, 3-4 strongest core flash, 5-8 diminishing fragments. No opaque backdrop, no sheet-wide wash. The sheet MUST have real transparency, not painted black.
