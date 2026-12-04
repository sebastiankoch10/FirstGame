# Spiralstrang — Grafikquellen K46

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
| `spiralstrang_ferne.png` | 1: neutral | Aufbau / Treffer / Nachklang |
| `spiralstrang_kern.png` | 1: neutral | 8er-Schleife |
| `spiralstrang_naehe.png` | 1: neutral | Aufbau / Treffer / Nachklang |
| `spiralstrang_hinten_ferne.png` | 1: neutral | Aufbau / Treffer / Nachklang |
| `spiralstrang_hinten_kern.png` | 1: neutral | 8er-Schleife |
| `spiralstrang_hinten_naehe.png` | 1: neutral | Aufbau / Treffer / Nachklang |
| `spiralstrang_vorn_ferne.png` | 1: neutral | Aufbau / Treffer / Nachklang |
| `spiralstrang_vorn_kern.png` | 1: neutral | 8er-Schleife |
| `spiralstrang_vorn_naehe.png` | 1: neutral | Aufbau / Treffer / Nachklang |

**Einzelbaustein:** Die Zeichnung liegt semantisch in `kern`. Die anderen beiden Dateien sind bewusst transparente Platzhalter im gemeinsamen Format, keine vorgetäuschten zusätzlichen Zeichnungen. Elementform: **neutral**.

Hinterer und vorderer Teil zusätzlich am Achsenbezug y=0,5 getrennt. Achtphasige atmende Formschleife (Hin-/Rückfolge), keine behauptete vollständige 360°-Rotation.

## Prüfung und Grenzen

- Formatprüfung über `python tests/tools/vfx/prepare_technique_book.py --check` (vom Projektordner). Nur ein tatsächlicher PASS dieses Befehls ist ein Prüfnachweis.
- Laufzeit-Prüfliste 3a, Waldkontrast, Hitbox-Deckung, Ton-/Schadenssynchronität und Leistung: **NOT RUN**, da Einbau ausdrücklich nicht Teil dieser Lieferung ist.
- Loop-Heuristik prüft nur den Größenvergleich von Bildübergängen, keine natürliche Bewegung. Kontaktbogen und WebP ansehen; Vorschau mit 120 ms je Bild legt keine Spielzeiten fest.
- Maßstab und Ansatz müssen beim Zusammensetzen mit einer echten Spielfigur geprüft werden. Hohe feste Formen bleiben aufrecht; zusätzliche perspektivische Richtungsformen werden nicht durch bloßes Drehen eines Seitenbilds vorgetäuscht.
- Quellüberläufe werden, wo markiert, als ganze zusammenhängende Teile zurückgeholt. Dabei entfallen Alpha-Anteile unter 144; schwache Ausläufer sind im Spiel gesondert zu beurteilen.

## Vorschauen

- [spiralstrang: Kontaktbogen](spiralstrang_kontakt.png) · [Animation](spiralstrang_animation.webp)
- [spiralstrang_hinten: Kontaktbogen](spiralstrang_hinten_kontakt.png) · [Animation](spiralstrang_hinten_animation.webp)
- [spiralstrang_vorn: Kontaktbogen](spiralstrang_vorn_kontakt.png) · [Animation](spiralstrang_vorn_animation.webp)
