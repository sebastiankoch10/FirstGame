# Strahl — Grafikquellen K46

Stand 04.12.2026. Imagegen-Zeichnungen, anschließend mit genehmigter Python-Aufbereitung normalisiert. Kein Spielcode, kein Import, keine GameMaker-Ressourcen. Künstlerische Abnahme: nicht erfolgt.

## Dateivertrag

- RGBA-PNG, Zellen **512 × 512**, acht Zeitspalten. Ein Artpixel = 2 × 2 Dateipixel; beim vorgesehenen halben Spielmaßstab ein Spielpixel. Keine unscharfe Laufzeitstreckung.
- Helligkeitsrampe 24 / 48 / 80 / 112 / 152 / 188 / 224 / 255, RGB identisch. Alpha getrennt, quantisiert; vollständig transparente Pixel haben RGB 0.
- Ansatzpunkt (Bruchteile einer Zelle): **(0.5; 0.5)**. Dies ist der grafische Bezugspunkt, keine neue Hitbox oder Spielgeometrie.
- Einmalige Formen: Spalten 1–2 Aufbau, **Spalte 3 Trefferreferenz**, 4 Trefferfortsetzung, 5–8 Nachklang. Bei Dauerformen ist Spalte 3 nur eine Schleifenphase; Schadenszeit bestimmt Claude.
- Alle benutzten Imagegen-Prompts, Quellraster, Zuschnitte, Varianten und Zusammensetzungen stehen in `lieferung.json`. `quelle_*.png` sind Rohmaterial, keine Importdateien.

## Bögen und Zeilen

| Datei | Zeilen (von oben) | Ablauf |
|---|---|---|
| `strahl_ferne.png` | 1: neutral Stufe 1; 2: neutral Stufe 6; 3: neutral Stufe 9 | 8er-Schleife |
| `strahl_kern.png` | 1: neutral Stufe 1; 2: neutral Stufe 6; 3: neutral Stufe 9 | 8er-Schleife |
| `strahl_naehe.png` | 1: neutral Stufe 1; 2: neutral Stufe 6; 3: neutral Stufe 9 | 8er-Schleife |
| `strahl_anfang_ferne.png` | 1: neutral Stufe 1; 2: neutral Stufe 6; 3: neutral Stufe 9 | 8er-Schleife |
| `strahl_anfang_kern.png` | 1: neutral Stufe 1; 2: neutral Stufe 6; 3: neutral Stufe 9 | 8er-Schleife |
| `strahl_anfang_naehe.png` | 1: neutral Stufe 1; 2: neutral Stufe 6; 3: neutral Stufe 9 | 8er-Schleife |
| `strahl_mitte_ferne.png` | 1: neutral Stufe 1; 2: neutral Stufe 6; 3: neutral Stufe 9 | 8er-Schleife; horizontal kachelbar |
| `strahl_mitte_kern.png` | 1: neutral Stufe 1; 2: neutral Stufe 6; 3: neutral Stufe 9 | 8er-Schleife; horizontal kachelbar |
| `strahl_mitte_naehe.png` | 1: neutral Stufe 1; 2: neutral Stufe 6; 3: neutral Stufe 9 | 8er-Schleife; horizontal kachelbar |
| `strahl_ende_ferne.png` | 1: neutral Stufe 1; 2: neutral Stufe 6; 3: neutral Stufe 9 | 8er-Schleife |
| `strahl_ende_kern.png` | 1: neutral Stufe 1; 2: neutral Stufe 6; 3: neutral Stufe 9 | 8er-Schleife |
| `strahl_ende_naehe.png` | 1: neutral Stufe 1; 2: neutral Stufe 6; 3: neutral Stufe 9 | 8er-Schleife |

**Grundtechnik:** Drei verschiedene gezeichnete Ebenen. Die Basiszeilen sind neutral und mit den Elementbausteinen zu kombinieren; es werden keine acht nur umgefärbten Elementzeilen vorgetäuscht. Stufe 6 hat zusätzliche Formteile, Stufe 9 zusätzlich den eigenständigen Haki-Kranz aus `bausteine/haki_kranz/`. Kein neues Drachenmodell.

Anfang, Mitte und Ende getrennt. Mitte: gespiegeltes 64-px-Texturmotiv mit acht zyklischen 8-px-Schritten, ohne Streckung; X-Kanten passen in jeder Zeitspalte. Mündung/Aufprall atmen in einer Hin-/Rückfolge. Die hintere Endspur bleibt als Bodenmal konstant; Kern und Vordergrund sind animiert.

## Prüfung und Grenzen

- Formatprüfung über `python tests/tools/vfx/prepare_technique_book.py --check` (vom Projektordner). Nur ein tatsächlicher PASS dieses Befehls ist ein Prüfnachweis.
- Laufzeit-Prüfliste 3a, Waldkontrast, Hitbox-Deckung, Ton-/Schadenssynchronität und Leistung: **NOT RUN**, da Einbau ausdrücklich nicht Teil dieser Lieferung ist.
- Loop-Heuristik prüft nur den Größenvergleich von Bildübergängen, keine natürliche Bewegung. Kontaktbogen und WebP ansehen; Vorschau mit 120 ms je Bild legt keine Spielzeiten fest.
- Maßstab und Ansatz müssen beim Zusammensetzen mit einer echten Spielfigur geprüft werden. Hohe feste Formen bleiben aufrecht; zusätzliche perspektivische Richtungsformen werden nicht durch bloßes Drehen eines Seitenbilds vorgetäuscht.
- Quellüberläufe werden, wo markiert, als ganze zusammenhängende Teile zurückgeholt. Dabei entfallen Alpha-Anteile unter 144; schwache Ausläufer sind im Spiel gesondert zu beurteilen.

## Vorschauen

- [strahl: Kontaktbogen](strahl_kontakt.png) · [Animation](strahl_animation.webp)
- [strahl_anfang: Kontaktbogen](strahl_anfang_kontakt.png) · [Animation](strahl_anfang_animation.webp)
- [strahl_mitte: Kontaktbogen](strahl_mitte_kontakt.png) · [Animation](strahl_mitte_animation.webp)
- [strahl_ende: Kontaktbogen](strahl_ende_kontakt.png) · [Animation](strahl_ende_animation.webp)
