# Körperaura — K46, zweite Lieferung

04.12.2026 · Imagegen-Zeichnungen und genehmigte Python-Aufbereitung. Grafikquelle; noch nicht importiert, nicht im Spiel geprüft und nicht künstlerisch abgenommen.

Ruhige feindliche Körperaura für Eliten: kurze anliegende Wisps/Glanzfragmente hinter, an und vor dem Körper. Keine Schutzhülle, kein umlaufender Rand und kein neuer Ersatz für Splitterschild. Varianten aufrecht und niedrig/breit für unterschiedliche Waldgegner.

## Dateivertrag

- RGBA-PNG, **512 × 512 pro Zelle**, acht Zeitspalten, **2 × 2 Dateipixel pro Kunstpixel**.
- Ausschließlich Grautreppe **24/48/80/112/152/188/224/255**; Alpha getrennt, vollständig transparente Pixel RGB0. Keine Element-/Seitenfarben, kein eingebautes Licht und kein Bodenschatten.
- Gemeinsamer lokaler Ansatzpunkt: **(0.5;0.75)** der Zelle. Für die hohe Front ist dies der Fußpunkt; auflösende Teilchen dürfen sich davon lösen, ohne am Zellrand abgeschnitten zu werden.
- Zeilenblöcke Stufe1/6/9; innerhalb eines Blocks die benannten Form-/Blickvarianten. Nur lokale Bildgeometrie, keine neue Trefferfläche oder Spielreichweite.
- Einmalige Bögen: Spalten1–2 Aufbau, **3 Kontakt**,4 Fortsetzung,5–8 Nachklang. Dauerformen: acht Schleifenphasen, kein Schadenszeitpunkt aus der Dateispalte abgeleitet.

## Dateien und Zeilen

| Datei | Zeilen von oben | Ablauf |
|---|---|---|
| `aura_koerper_ferne.png` | 1: neutral Stufe 1 aufrecht; 2: neutral Stufe 1 niedrig; 3: neutral Stufe 6 aufrecht; 4: neutral Stufe 6 niedrig; 5: neutral Stufe 9 aufrecht; 6: neutral Stufe 9 niedrig | Schleife |
| `aura_koerper_kern.png` | 1: neutral Stufe 1 aufrecht; 2: neutral Stufe 1 niedrig; 3: neutral Stufe 6 aufrecht; 4: neutral Stufe 6 niedrig; 5: neutral Stufe 9 aufrecht; 6: neutral Stufe 9 niedrig | Schleife |
| `aura_koerper_naehe.png` | 1: neutral Stufe 1 aufrecht; 2: neutral Stufe 1 niedrig; 3: neutral Stufe 6 aufrecht; 4: neutral Stufe 6 niedrig; 5: neutral Stufe 9 aufrecht; 6: neutral Stufe 9 niedrig | Schleife |
| `aura_koerper_aufrecht_ferne.png` | 1: neutral Stufe 1 aufrecht; 2: neutral Stufe 6 aufrecht; 3: neutral Stufe 9 aufrecht | Schleife |
| `aura_koerper_aufrecht_kern.png` | 1: neutral Stufe 1 aufrecht; 2: neutral Stufe 6 aufrecht; 3: neutral Stufe 9 aufrecht | Schleife |
| `aura_koerper_aufrecht_naehe.png` | 1: neutral Stufe 1 aufrecht; 2: neutral Stufe 6 aufrecht; 3: neutral Stufe 9 aufrecht | Schleife |
| `aura_koerper_niedrig_ferne.png` | 1: neutral Stufe 1 niedrig; 2: neutral Stufe 6 niedrig; 3: neutral Stufe 9 niedrig | Schleife |
| `aura_koerper_niedrig_kern.png` | 1: neutral Stufe 1 niedrig; 2: neutral Stufe 6 niedrig; 3: neutral Stufe 9 niedrig | Schleife |
| `aura_koerper_niedrig_naehe.png` | 1: neutral Stufe 1 niedrig; 2: neutral Stufe 6 niedrig; 3: neutral Stufe 9 niedrig | Schleife |

Alle Prompts, Rohquellen, Quellraster, geprüften Zuschnitte und Varianten stehen in `lieferung.json`; `quelle_*.json` bewahrt zusätzlich den einzelnen Generierungsauftrag. Keine Rohquelle direkt importieren.

Für Waldgegner: aufrechte Figurgrößen orientieren sich an Späher76, Krieger92 und Wache110Pixeln; niedrige/breite Variante für bodennahe Körper. Das sind Referenzgrößen der bestehenden Grafik, keine Änderungen an Gegnerwerten. Kein Haki-Kranz oder helles Trefferblitzen in dieser ruhigen Aura; feindliche Farben und Licht setzt Claude. `aura_schild` bleibt eine Schutzhülle und wird von dieser Lieferung nicht geändert.

## Vorschauen

- [aura_koerper: Kontaktbogen](aura_koerper_kontakt.png) · [WebP](aura_koerper_animation.webp)
- [aura_koerper_aufrecht: Kontaktbogen](aura_koerper_aufrecht_kontakt.png) · [WebP](aura_koerper_aufrecht_animation.webp)
- [aura_koerper_niedrig: Kontaktbogen](aura_koerper_niedrig_kontakt.png) · [WebP](aura_koerper_niedrig_animation.webp)

## Prüfung / offen

- **PASS (04.12.):** `python tests/tools/vfx/prepare_technique_book.py --check` und die gezielte Prüfung `prepare_technique_delivery2.py --check`. Technische Sichtprüfung einschließlich korrigierter Nova- und Richtungszuschnitte: PASS; keine künstlerische Abnahme.
- Reproduzieren nur dieser Lieferung: `python tests/tools/vfx/prepare_technique_delivery2.py --build` (oder Ordnernamen vor `--build`). Der Helfer schützt die alten Ordner vor Schreibzugriffen.
- Kontakt-/Loopvorschauen sind Grafikprüfung, keine Spielaufnahmen. Ihre 120-ms-Anzeige ist keine vorgegebene Spielzeit.
- **NOT RUN:** Import, Hitbox-/Schadens-/Tonsynchronität, Licht, Kreisverlegung/Frontbewegung im Spiel, Leistung und künstlerische Abnahme. Einbau, Farbe, Laufzeittiming und Spieltests bleiben bei Claude; persönliche Abnahme nur beim Nutzer.
