# Klingenwirbel — K46, zweite Lieferung

04.12.2026 · Imagegen-Zeichnungen und genehmigte Python-Aufbereitung. Grafikquelle; noch nicht importiert, nicht im Spiel geprüft und nicht künstlerisch abgenommen.

Kreisende Klingen um die leere Position des Helden: vollständige achtphasige Umkreisung, hintere Hälfte kleiner/dunkler, vordere Hälfte heller. Individuell gezeichnete Klingenposen werden im Offline-Bogen auf dem Orbit angeordnet; keine neu gezeichneten Spielwerte. Asymmetrische Klingenidentitäten verhindern ein bloßes Zwei-Bild-Flackern.

## Dateivertrag

- RGBA-PNG, **512 × 512 pro Zelle**, acht Zeitspalten, **2 × 2 Dateipixel pro Kunstpixel**.
- Ausschließlich Grautreppe **24/48/80/112/152/188/224/255**; Alpha getrennt, vollständig transparente Pixel RGB0. Keine Element-/Seitenfarben, kein eingebautes Licht und kein Bodenschatten.
- Gemeinsamer lokaler Ansatzpunkt: **(0.5;0.625)** der Zelle. Für die hohe Front ist dies der Fußpunkt; auflösende Teilchen dürfen sich davon lösen, ohne am Zellrand abgeschnitten zu werden.
- Zeilenblöcke Stufe1/6/9; innerhalb eines Blocks die benannten Form-/Blickvarianten. Nur lokale Bildgeometrie, keine neue Trefferfläche oder Spielreichweite.
- Einmalige Bögen: Spalten1–2 Aufbau, **3 Kontakt**,4 Fortsetzung,5–8 Nachklang. Dauerformen: acht Schleifenphasen, kein Schadenszeitpunkt aus der Dateispalte abgeleitet.

## Dateien und Zeilen

| Datei | Zeilen von oben | Ablauf |
|---|---|---|
| `klingenwirbel_ferne.png` | 1: neutral Stufe 1 klingen; 2: neutral Stufe 6 klingen; 3: neutral Stufe 9 klingen | Schleife |
| `klingenwirbel_kern.png` | 1: neutral Stufe 1 klingen; 2: neutral Stufe 6 klingen; 3: neutral Stufe 9 klingen | Schleife |
| `klingenwirbel_naehe.png` | 1: neutral Stufe 1 klingen; 2: neutral Stufe 6 klingen; 3: neutral Stufe 9 klingen | Schleife |

Alle Prompts, Rohquellen, Quellraster, geprüften Zuschnitte und Varianten stehen in `lieferung.json`; `quelle_*.json` bewahrt zusätzlich den einzelnen Generierungsauftrag. Keine Rohquelle direkt importieren.

Grafische Staffelung:2Klingen aufStufe1,4aufStufe6,4mit vorhandener Haki-Zeichnung aufStufe9. Das beschreibt die Zeichnung, keine Änderung der Fähigkeit. Die Kern-Datei enthält nur seitliche Spitzenglimmer und darf zwischen Tangentenphasen leer sein. Rang9 hat den bestehenden Haki-Baustein bereits eingebettet (`haki_baked:true`), nach Kameratiefe getrennt; beim Einbau nicht ungeprüft doppelt darüberlegen. Die ursprüngliche Haki-Datei wurde nicht verändert.

**Nachfolger/Ausarbeitung des unverbauten Entwurfs `techniken/schlagbogen`:** für die hier genannten Verwendungen. Alte Technikreferenz und eingebaute Hit-Bögen werden nicht ersetzt oder überschrieben.

## Vorschauen

- [klingenwirbel: Kontaktbogen](klingenwirbel_kontakt.png) · [WebP](klingenwirbel_animation.webp)

## Prüfung / offen

- **PASS (04.12.):** `python tests/tools/vfx/prepare_technique_book.py --check` und die gezielte Prüfung `prepare_technique_delivery2.py --check`. Technische Sichtprüfung einschließlich korrigierter Nova- und Richtungszuschnitte: PASS; keine künstlerische Abnahme.
- Reproduzieren nur dieser Lieferung: `python tests/tools/vfx/prepare_technique_delivery2.py --build` (oder Ordnernamen vor `--build`). Der Helfer schützt die alten Ordner vor Schreibzugriffen.
- Kontakt-/Loopvorschauen sind Grafikprüfung, keine Spielaufnahmen. Ihre 120-ms-Anzeige ist keine vorgegebene Spielzeit.
- **NOT RUN:** Import, Hitbox-/Schadens-/Tonsynchronität, Licht, Kreisverlegung/Frontbewegung im Spiel, Leistung und künstlerische Abnahme. Einbau, Farbe, Laufzeittiming und Spieltests bleiben bei Claude; persönliche Abnahme nur beim Nutzer.
