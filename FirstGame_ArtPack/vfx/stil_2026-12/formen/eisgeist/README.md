# Eisgeist — K46, zweite Lieferung

04.12.2026 · Imagegen-Zeichnungen und genehmigte Python-Aufbereitung. Grafikquelle; noch nicht importiert, nicht im Spiel geprüft und nicht künstlerisch abgenommen.

Neue neutrale Figur für Seelenfrost, wo heute Stil knight ein Rechteck zeichnet. Kein Klon einer Spielfigur und keine neue Spielerklasse.

## Dateivertrag

- RGBA, Zellen **160 × 160**, Kunstpixel 1 Dateipixel; neutrale Grautreppe 24/48/80/112/152/188/224/255, Alpha 0/255, Null-RGB bei Alpha0.
- Ursprung **(80;144)** = (0,5;0,9), Standhöhe **84 Dateipixel** als Bezug zur Samurai-Standhöhe 84. Ein Faktor über alle Richtungen und Zustände der Hauptquelle; die separate Angriffsvorlage ist über ihre Windup-Standhöhe einheitlich kalibriert.
- Bei einem halbierenden Import bleibt eine Figur nur 42 Pixel hoch. Für Samurai-Maßstab beim Einbau entweder 1:1 übernehmen oder anschließend mit ganzzahligem Faktor 2 zeichnen; das wird hier nicht importiert oder im Spiel verändert.
- Acht Richtungszeilen: unten, unten-links, links, oben-links, oben, oben-rechts, rechts, unten-rechts.

| Datei | Spalten |
|---|---:|
| `eisgeist_stehen.png` | 1 |
| `eisgeist_laufen.png` | 6 |
| `eisgeist_angriff.png` | 2 |
| `eisgeist_treffer.png` | 1 |
| `eisgeist_tod.png` | 2 |

Angriff: Spalte1 Ansetzen, **Spalte2 gerichteter Kontakt**. Linke Richtungen stoßen links, Rückansicht nach oben, vordere Richtungen zum Betrachter; keine bloß gedrehte Standpose. Die Angriffsspalten der ersten Master-Rohquelle werden durch `quelle_angriff_richtungen_imagegen.png` ersetzt. Der x-Bezug der Angriffe kommt aus dem Bootband, nicht aus der schwertverbreiterten Bounding-Box.

Prompts und Quellen: `lieferung.json`, genaue Zustandszuordnung: `figur.json`. `quelle_eisgeist_neutral.png` ist reproduzierbares Zwischenmaterial. Nicht die Rohquellen importieren.

[Kontaktbogen](kontakt.png) · [Laufvorschau](laufen_animation.webp)

## Prüfung / offen

- **PASS (04.12.):** `python tests/tools/vfx/prepare_technique_book.py --check` und die gezielte Prüfung `prepare_technique_delivery2.py --check`. Technische Sichtprüfung einschließlich korrigierter Nova- und Richtungszuschnitte: PASS; keine künstlerische Abnahme.
- Reproduzieren nur dieser Lieferung: `python tests/tools/vfx/prepare_technique_delivery2.py --build` (oder Ordnernamen vor `--build`). Der Helfer schützt die alten Ordner vor Schreibzugriffen.
- Kontakt-/Loopvorschauen sind Grafikprüfung, keine Spielaufnahmen. Ihre 120-ms-Anzeige ist keine vorgegebene Spielzeit.
- **NOT RUN:** Import, Hitbox-/Schadens-/Tonsynchronität, Licht, Kreisverlegung/Frontbewegung im Spiel, Leistung und künstlerische Abnahme. Einbau, Farbe, Laufzeittiming und Spieltests bleiben bei Claude; persönliche Abnahme nur beim Nutzer.
