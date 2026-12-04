# Ringband — K46, zweite Lieferung

04.12.2026 · Imagegen-Zeichnungen und genehmigte Python-Aufbereitung. Grafikquelle; noch nicht importiert, nicht im Spiel geprüft und nicht künstlerisch abgenommen.

Dauerband für Feuerringe des Drachen, Feuer-Eis-Ring der Zwillinge und Ring der Sumpfbrut. Ein langes asymmetrisches, räumlich kachelbares Bandstück; kein fester Ring und keine Folge isolierter Flammenhütchen. Claude legt das Band an den jeweiligen Radius.

## Dateivertrag

- RGBA-PNG, **512 × 512 pro Zelle**, acht Zeitspalten, **2 × 2 Dateipixel pro Kunstpixel**.
- Ausschließlich Grautreppe **24/48/80/112/152/188/224/255**; Alpha getrennt, vollständig transparente Pixel RGB0. Keine Element-/Seitenfarben, kein eingebautes Licht und kein Bodenschatten.
- Gemeinsamer lokaler Ansatzpunkt: **(0;0.75)** der Zelle. Für die hohe Front ist dies der Fußpunkt; auflösende Teilchen dürfen sich davon lösen, ohne am Zellrand abgeschnitten zu werden.
- Zeilenblöcke Stufe1/6/9; innerhalb eines Blocks die benannten Form-/Blickvarianten. Nur lokale Bildgeometrie, keine neue Trefferfläche oder Spielreichweite.
- Einmalige Bögen: Spalten1–2 Aufbau, **3 Kontakt**,4 Fortsetzung,5–8 Nachklang. Dauerformen: acht Schleifenphasen, kein Schadenszeitpunkt aus der Dateispalte abgeleitet.

## Dateien und Zeilen

| Datei | Zeilen von oben | Ablauf |
|---|---|---|
| `ring_band_ferne.png` | 1: neutral Stufe 1 band; 2: neutral Stufe 6 band; 3: neutral Stufe 9 band | Schleife; X-kachelbar |
| `ring_band_kern.png` | 1: neutral Stufe 1 band; 2: neutral Stufe 6 band; 3: neutral Stufe 9 band | Schleife; X-kachelbar |
| `ring_band_naehe.png` | 1: neutral Stufe 1 band; 2: neutral Stufe 6 band; 3: neutral Stufe 9 band | Schleife; X-kachelbar |

Alle Prompts, Rohquellen, Quellraster, geprüften Zuschnitte und Varianten stehen in `lieferung.json`; `quelle_*.json` bewahrt zusätzlich den einzelnen Generierungsauftrag. Keine Rohquelle direkt importieren.

Die X-Ränder berühren bewusst die Zellgrenze und stimmen in jeder Phase überein. Das ist der räumliche Bandanschluss, kein Überlauf in eine Zeitnachbarzelle. Ein langes gemaltes Motiv je Stück, keine wiederholte 32-Pixel-Flammenkachel. Alle Ebenen haben denselben lokalen Fuß; der Ansatz x=0 beginnt das Bandstück. Das Einpassen in wechselnde Kreisradien und die feindliche Rampe übernimmt Claude.

**Nachfolger des unverbauten Entwurfs `techniken/welle_ring`:** Für die hier genannten Verwendungen maßgeblich; die alte Datei bleibt unverändert als erste Referenz erhalten.

## Vorschauen

- [ring_band: Kontaktbogen](ring_band_kontakt.png) · [WebP](ring_band_animation.webp)

## Prüfung / offen

- **PASS (04.12.):** `python tests/tools/vfx/prepare_technique_book.py --check` und die gezielte Prüfung `prepare_technique_delivery2.py --check`. Technische Sichtprüfung einschließlich korrigierter Nova- und Richtungszuschnitte: PASS; keine künstlerische Abnahme.
- Reproduzieren nur dieser Lieferung: `python tests/tools/vfx/prepare_technique_delivery2.py --build` (oder Ordnernamen vor `--build`). Der Helfer schützt die alten Ordner vor Schreibzugriffen.
- Kontakt-/Loopvorschauen sind Grafikprüfung, keine Spielaufnahmen. Ihre 120-ms-Anzeige ist keine vorgegebene Spielzeit.
- **NOT RUN:** Import, Hitbox-/Schadens-/Tonsynchronität, Licht, Kreisverlegung/Frontbewegung im Spiel, Leistung und künstlerische Abnahme. Einbau, Farbe, Laufzeittiming und Spieltests bleiben bei Claude; persönliche Abnahme nur beim Nutzer.
