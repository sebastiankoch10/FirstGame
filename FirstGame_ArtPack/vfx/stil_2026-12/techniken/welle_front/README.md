# Wandernde Front — K46, zweite Lieferung

04.12.2026 · Imagegen-Zeichnungen und genehmigte Python-Aufbereitung. Grafikquelle; noch nicht importiert, nicht im Spiel geprüft und nicht künstlerisch abgenommen.

Wandernde hohe Front für Flügelsturm und Sumpfwelle. Drei eigenständig gezeichnete Perspektiven: seitlich nach rechts (nach links spiegelbar), nach oben/weg, nach unten/zur Kamera. Höhe bleibt immer bildaufwärts; kein Drehen eines Seitenbilds als Ersatz für die anderen Ansichten.

## Dateivertrag

- RGBA-PNG, **512 × 512 pro Zelle**, acht Zeitspalten, **2 × 2 Dateipixel pro Kunstpixel**.
- Ausschließlich Grautreppe **24/48/80/112/152/188/224/255**; Alpha getrennt, vollständig transparente Pixel RGB0. Keine Element-/Seitenfarben, kein eingebautes Licht und kein Bodenschatten.
- Gemeinsamer lokaler Ansatzpunkt: **(0.5;0.75)** der Zelle. Für die hohe Front ist dies der Fußpunkt; auflösende Teilchen dürfen sich davon lösen, ohne am Zellrand abgeschnitten zu werden.
- Zeilenblöcke Stufe1/6/9; innerhalb eines Blocks die benannten Form-/Blickvarianten. Nur lokale Bildgeometrie, keine neue Trefferfläche oder Spielreichweite.
- Einmalige Bögen: Spalten1–2 Aufbau, **3 Kontakt**,4 Fortsetzung,5–8 Nachklang. Dauerformen: acht Schleifenphasen, kein Schadenszeitpunkt aus der Dateispalte abgeleitet.

## Dateien und Zeilen

| Datei | Zeilen von oben | Ablauf |
|---|---|---|
| `welle_front_ferne.png` | 1: neutral Stufe 1 seitlich; 2: neutral Stufe 1 oben; 3: neutral Stufe 1 unten; 4: neutral Stufe 6 seitlich; 5: neutral Stufe 6 oben; 6: neutral Stufe 6 unten; 7: neutral Stufe 9 seitlich; 8: neutral Stufe 9 oben; 9: neutral Stufe 9 unten | Aufbau/Kontakt/Nachklang |
| `welle_front_kern.png` | 1: neutral Stufe 1 seitlich; 2: neutral Stufe 1 oben; 3: neutral Stufe 1 unten; 4: neutral Stufe 6 seitlich; 5: neutral Stufe 6 oben; 6: neutral Stufe 6 unten; 7: neutral Stufe 9 seitlich; 8: neutral Stufe 9 oben; 9: neutral Stufe 9 unten | Aufbau/Kontakt/Nachklang |
| `welle_front_naehe.png` | 1: neutral Stufe 1 seitlich; 2: neutral Stufe 1 oben; 3: neutral Stufe 1 unten; 4: neutral Stufe 6 seitlich; 5: neutral Stufe 6 oben; 6: neutral Stufe 6 unten; 7: neutral Stufe 9 seitlich; 8: neutral Stufe 9 oben; 9: neutral Stufe 9 unten | Aufbau/Kontakt/Nachklang |
| `welle_front_seitlich_ferne.png` | 1: neutral Stufe 1 seitlich; 2: neutral Stufe 6 seitlich; 3: neutral Stufe 9 seitlich | Aufbau/Kontakt/Nachklang |
| `welle_front_seitlich_kern.png` | 1: neutral Stufe 1 seitlich; 2: neutral Stufe 6 seitlich; 3: neutral Stufe 9 seitlich | Aufbau/Kontakt/Nachklang |
| `welle_front_seitlich_naehe.png` | 1: neutral Stufe 1 seitlich; 2: neutral Stufe 6 seitlich; 3: neutral Stufe 9 seitlich | Aufbau/Kontakt/Nachklang |
| `welle_front_oben_ferne.png` | 1: neutral Stufe 1 oben; 2: neutral Stufe 6 oben; 3: neutral Stufe 9 oben | Aufbau/Kontakt/Nachklang |
| `welle_front_oben_kern.png` | 1: neutral Stufe 1 oben; 2: neutral Stufe 6 oben; 3: neutral Stufe 9 oben | Aufbau/Kontakt/Nachklang |
| `welle_front_oben_naehe.png` | 1: neutral Stufe 1 oben; 2: neutral Stufe 6 oben; 3: neutral Stufe 9 oben | Aufbau/Kontakt/Nachklang |
| `welle_front_unten_ferne.png` | 1: neutral Stufe 1 unten; 2: neutral Stufe 6 unten; 3: neutral Stufe 9 unten | Aufbau/Kontakt/Nachklang |
| `welle_front_unten_kern.png` | 1: neutral Stufe 1 unten; 2: neutral Stufe 6 unten; 3: neutral Stufe 9 unten | Aufbau/Kontakt/Nachklang |
| `welle_front_unten_naehe.png` | 1: neutral Stufe 1 unten; 2: neutral Stufe 6 unten; 3: neutral Stufe 9 unten | Aufbau/Kontakt/Nachklang |

Alle Prompts, Rohquellen, Quellraster, geprüften Zuschnitte und Varianten stehen in `lieferung.json`; `quelle_*.json` bewahrt zusätzlich den einzelnen Generierungsauftrag. Keine Rohquelle direkt importieren.

Die drei Perspektiven haben separate Rohzeichnungen. Explizite Spaltengrenzen trennen die einzelnen Posen; wenige in der Vorlage verbundene niedrige Fußpixel laufen lokal weich aus. Große Roll-/Kammkörper werden nicht einer einzigen Zeitspalte zugeschlagen. Der Kernfuß wird gemeinsam mit den anderen Ebenen ausgerichtet; gelöste Nachklangfragmente bleiben innerhalb des Rasters.

**Nachfolger des unverbauten Entwurfs `techniken/welle_ring`:** Für die hier genannten Verwendungen maßgeblich; die alte Datei bleibt unverändert als erste Referenz erhalten.

## Vorschauen

- [welle_front: Kontaktbogen](welle_front_kontakt.png) · [WebP](welle_front_animation.webp)
- [welle_front_seitlich: Kontaktbogen](welle_front_seitlich_kontakt.png) · [WebP](welle_front_seitlich_animation.webp)
- [welle_front_oben: Kontaktbogen](welle_front_oben_kontakt.png) · [WebP](welle_front_oben_animation.webp)
- [welle_front_unten: Kontaktbogen](welle_front_unten_kontakt.png) · [WebP](welle_front_unten_animation.webp)

## Prüfung / offen

- **PASS (04.12.):** `python tests/tools/vfx/prepare_technique_book.py --check` und die gezielte Prüfung `prepare_technique_delivery2.py --check`. Technische Sichtprüfung einschließlich korrigierter Nova- und Richtungszuschnitte: PASS; keine künstlerische Abnahme.
- Reproduzieren nur dieser Lieferung: `python tests/tools/vfx/prepare_technique_delivery2.py --build` (oder Ordnernamen vor `--build`). Der Helfer schützt die alten Ordner vor Schreibzugriffen.
- Kontakt-/Loopvorschauen sind Grafikprüfung, keine Spielaufnahmen. Ihre 120-ms-Anzeige ist keine vorgegebene Spielzeit.
- **NOT RUN:** Import, Hitbox-/Schadens-/Tonsynchronität, Licht, Kreisverlegung/Frontbewegung im Spiel, Leistung und künstlerische Abnahme. Einbau, Farbe, Laufzeittiming und Spieltests bleiben bei Claude; persönliche Abnahme nur beim Nutzer.
