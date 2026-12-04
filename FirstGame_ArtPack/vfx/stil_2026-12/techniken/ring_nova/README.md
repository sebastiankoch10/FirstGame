# Nova-Ring — K46, zweite Lieferung

04.12.2026 · Imagegen-Zeichnungen und genehmigte Python-Aufbereitung. Grafikquelle; noch nicht importiert, nicht im Spiel geprüft und nicht künstlerisch abgenommen.

Ausbreitender Nova-Ring für Duale Nova, Notwehr und Erdung: niedrige Bodenellipse mit dunklerem hinterem Bogen, seitlichen Kontaktfacetten und hellerem, tieferem vorderem Bogen. Mitte bleibt offen. Die drei Auslösungen der Dualen Nova setzt Claude mit der vorhandenen Uhr zusammen; der Bogen legt keine Spielzeiten oder neuen Radien fest.

## Dateivertrag

- RGBA-PNG, **512 × 512 pro Zelle**, acht Zeitspalten, **2 × 2 Dateipixel pro Kunstpixel**.
- Ausschließlich Grautreppe **24/48/80/112/152/188/224/255**; Alpha getrennt, vollständig transparente Pixel RGB0. Keine Element-/Seitenfarben, kein eingebautes Licht und kein Bodenschatten.
- Gemeinsamer lokaler Ansatzpunkt: **(0.5;0.5)** der Zelle. Für die hohe Front ist dies der Fußpunkt; auflösende Teilchen dürfen sich davon lösen, ohne am Zellrand abgeschnitten zu werden.
- Zeilenblöcke Stufe1/6/9; innerhalb eines Blocks die benannten Form-/Blickvarianten. Nur lokale Bildgeometrie, keine neue Trefferfläche oder Spielreichweite.
- Einmalige Bögen: Spalten1–2 Aufbau, **3 Kontakt**,4 Fortsetzung,5–8 Nachklang. Dauerformen: acht Schleifenphasen, kein Schadenszeitpunkt aus der Dateispalte abgeleitet.

## Dateien und Zeilen

| Datei | Zeilen von oben | Ablauf |
|---|---|---|
| `ring_nova_ferne.png` | 1: neutral Stufe 1 nova; 2: neutral Stufe 6 nova; 3: neutral Stufe 9 nova | Aufbau/Kontakt/Nachklang |
| `ring_nova_kern.png` | 1: neutral Stufe 1 nova; 2: neutral Stufe 6 nova; 3: neutral Stufe 9 nova | Aufbau/Kontakt/Nachklang |
| `ring_nova_naehe.png` | 1: neutral Stufe 1 nova; 2: neutral Stufe 6 nova; 3: neutral Stufe 9 nova | Aufbau/Kontakt/Nachklang |

Alle Prompts, Rohquellen, Quellraster, geprüften Zuschnitte und Varianten stehen in `lieferung.json`; `quelle_*.json` bewahrt zusätzlich den einzelnen Generierungsauftrag. Keine Rohquelle direkt importieren.

Der ursprüngliche, zu schildartige Versuch ist verworfen. Maßgeblich: `quelle_nova_korrigiert_imagegen.png`; der echte Vorderbogen verbindet links und rechts durch die untere Ringhälfte. Nachklang wird bei wachsendem Radius schwächer. Die Hinter-/Vorderbögen werden an den seitlichen Facetten zusammengeführt, ohne die Zeichnung anisotrop zu strecken.

**Nachfolger des unverbauten Entwurfs `techniken/welle_ring`:** Für die hier genannten Verwendungen maßgeblich; die alte Datei bleibt unverändert als erste Referenz erhalten.

## Vorschauen

- [ring_nova: Kontaktbogen](ring_nova_kontakt.png) · [WebP](ring_nova_animation.webp)

## Prüfung / offen

- **PASS (04.12.):** `python tests/tools/vfx/prepare_technique_book.py --check` und die gezielte Prüfung `prepare_technique_delivery2.py --check`. Technische Sichtprüfung einschließlich korrigierter Nova- und Richtungszuschnitte: PASS; keine künstlerische Abnahme.
- Reproduzieren nur dieser Lieferung: `python tests/tools/vfx/prepare_technique_delivery2.py --build` (oder Ordnernamen vor `--build`). Der Helfer schützt die alten Ordner vor Schreibzugriffen.
- Kontakt-/Loopvorschauen sind Grafikprüfung, keine Spielaufnahmen. Ihre 120-ms-Anzeige ist keine vorgegebene Spielzeit.
- **NOT RUN:** Import, Hitbox-/Schadens-/Tonsynchronität, Licht, Kreisverlegung/Frontbewegung im Spiel, Leistung und künstlerische Abnahme. Einbau, Farbe, Laufzeittiming und Spieltests bleiben bei Claude; persönliche Abnahme nur beim Nutzer.
