# Kleiner Schlagbogen — K46, zweite Lieferung

04.12.2026 · Imagegen-Zeichnungen und genehmigte Python-Aufbereitung. Grafikquelle; noch nicht importiert, nicht im Spiel geprüft und nicht künstlerisch abgenommen.

Zurückhaltender kurzer Stahlbogen für Skelettkrieger und Skelettwache, dazu ein eigener kurzer gegabelter Geweih-Schlagbogen für den Hirschgeist. Waffe und Figur bleiben im offenen Inneren sichtbar.

## Dateivertrag

- RGBA-PNG, **512 × 512 pro Zelle**, acht Zeitspalten, **2 × 2 Dateipixel pro Kunstpixel**.
- Ausschließlich Grautreppe **24/48/80/112/152/188/224/255**; Alpha getrennt, vollständig transparente Pixel RGB0. Keine Element-/Seitenfarben, kein eingebautes Licht und kein Bodenschatten.
- Gemeinsamer lokaler Ansatzpunkt: **(0.6;0.5)** der Zelle. Für die hohe Front ist dies der Fußpunkt; auflösende Teilchen dürfen sich davon lösen, ohne am Zellrand abgeschnitten zu werden.
- Zeilenblöcke Stufe1/6/9; innerhalb eines Blocks die benannten Form-/Blickvarianten. Nur lokale Bildgeometrie, keine neue Trefferfläche oder Spielreichweite.
- Einmalige Bögen: Spalten1–2 Aufbau, **3 Kontakt**,4 Fortsetzung,5–8 Nachklang. Dauerformen: acht Schleifenphasen, kein Schadenszeitpunkt aus der Dateispalte abgeleitet.

## Dateien und Zeilen

| Datei | Zeilen von oben | Ablauf |
|---|---|---|
| `schlagbogen_klein_ferne.png` | 1: neutral Stufe 1 skelett; 2: neutral Stufe 1 hirschgeist; 3: neutral Stufe 6 skelett; 4: neutral Stufe 6 hirschgeist; 5: neutral Stufe 9 skelett; 6: neutral Stufe 9 hirschgeist | Aufbau/Kontakt/Nachklang |
| `schlagbogen_klein_kern.png` | 1: neutral Stufe 1 skelett; 2: neutral Stufe 1 hirschgeist; 3: neutral Stufe 6 skelett; 4: neutral Stufe 6 hirschgeist; 5: neutral Stufe 9 skelett; 6: neutral Stufe 9 hirschgeist | Aufbau/Kontakt/Nachklang |
| `schlagbogen_klein_naehe.png` | 1: neutral Stufe 1 skelett; 2: neutral Stufe 1 hirschgeist; 3: neutral Stufe 6 skelett; 4: neutral Stufe 6 hirschgeist; 5: neutral Stufe 9 skelett; 6: neutral Stufe 9 hirschgeist | Aufbau/Kontakt/Nachklang |
| `schlagbogen_klein_skelett_ferne.png` | 1: neutral Stufe 1 skelett; 2: neutral Stufe 6 skelett; 3: neutral Stufe 9 skelett | Aufbau/Kontakt/Nachklang |
| `schlagbogen_klein_skelett_kern.png` | 1: neutral Stufe 1 skelett; 2: neutral Stufe 6 skelett; 3: neutral Stufe 9 skelett | Aufbau/Kontakt/Nachklang |
| `schlagbogen_klein_skelett_naehe.png` | 1: neutral Stufe 1 skelett; 2: neutral Stufe 6 skelett; 3: neutral Stufe 9 skelett | Aufbau/Kontakt/Nachklang |
| `schlagbogen_klein_hirschgeist_ferne.png` | 1: neutral Stufe 1 hirschgeist; 2: neutral Stufe 6 hirschgeist; 3: neutral Stufe 9 hirschgeist | Aufbau/Kontakt/Nachklang |
| `schlagbogen_klein_hirschgeist_kern.png` | 1: neutral Stufe 1 hirschgeist; 2: neutral Stufe 6 hirschgeist; 3: neutral Stufe 9 hirschgeist | Aufbau/Kontakt/Nachklang |
| `schlagbogen_klein_hirschgeist_naehe.png` | 1: neutral Stufe 1 hirschgeist; 2: neutral Stufe 6 hirschgeist; 3: neutral Stufe 9 hirschgeist | Aufbau/Kontakt/Nachklang |

Alle Prompts, Rohquellen, Quellraster, geprüften Zuschnitte und Varianten stehen in `lieferung.json`; `quelle_*.json` bewahrt zusätzlich den einzelnen Generierungsauftrag. Keine Rohquelle direkt importieren.

Skelett/Nähe ist in Spalte1 absichtlich leer: noch keine Kontaktfunken. Die bisherigen Spieler-Hit-Bögen unter `vfx/attacken_2026-12/` bleiben vollständig unverändert.

**Nachfolger/Ausarbeitung des unverbauten Entwurfs `techniken/schlagbogen`:** für die hier genannten Verwendungen. Alte Technikreferenz und eingebaute Hit-Bögen werden nicht ersetzt oder überschrieben.

## Vorschauen

- [schlagbogen_klein: Kontaktbogen](schlagbogen_klein_kontakt.png) · [WebP](schlagbogen_klein_animation.webp)
- [schlagbogen_klein_skelett: Kontaktbogen](schlagbogen_klein_skelett_kontakt.png) · [WebP](schlagbogen_klein_skelett_animation.webp)
- [schlagbogen_klein_hirschgeist: Kontaktbogen](schlagbogen_klein_hirschgeist_kontakt.png) · [WebP](schlagbogen_klein_hirschgeist_animation.webp)

## Prüfung / offen

- **PASS (04.12.):** `python tests/tools/vfx/prepare_technique_book.py --check` und die gezielte Prüfung `prepare_technique_delivery2.py --check`. Technische Sichtprüfung einschließlich korrigierter Nova- und Richtungszuschnitte: PASS; keine künstlerische Abnahme.
- Reproduzieren nur dieser Lieferung: `python tests/tools/vfx/prepare_technique_delivery2.py --build` (oder Ordnernamen vor `--build`). Der Helfer schützt die alten Ordner vor Schreibzugriffen.
- Kontakt-/Loopvorschauen sind Grafikprüfung, keine Spielaufnahmen. Ihre 120-ms-Anzeige ist keine vorgegebene Spielzeit.
- **NOT RUN:** Import, Hitbox-/Schadens-/Tonsynchronität, Licht, Kreisverlegung/Frontbewegung im Spiel, Leistung und künstlerische Abnahme. Einbau, Farbe, Laufzeittiming und Spieltests bleiben bei Claude; persönliche Abnahme nur beim Nutzer.
