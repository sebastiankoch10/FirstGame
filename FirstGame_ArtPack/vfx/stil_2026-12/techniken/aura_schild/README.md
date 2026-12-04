# Aura/Schild — Grafikquellen K46

Stand 04.12.2026. Imagegen-Zeichnungen, anschließend mit genehmigter Python-Aufbereitung normalisiert. Kein Spielcode, kein Import, keine GameMaker-Ressourcen. Künstlerische Abnahme: nicht erfolgt.

## Dateivertrag

- RGBA-PNG, Zellen **512 × 512**, acht Zeitspalten. Ein Artpixel = 2 × 2 Dateipixel; beim vorgesehenen halben Spielmaßstab ein Spielpixel. Keine unscharfe Laufzeitstreckung.
- Helligkeitsrampe 24 / 48 / 80 / 112 / 152 / 188 / 224 / 255, RGB identisch. Alpha getrennt, quantisiert; vollständig transparente Pixel haben RGB 0.
- Ansatzpunkt (Bruchteile einer Zelle): **(0.5; 0.75)**. Dies ist der grafische Bezugspunkt, keine neue Hitbox oder Spielgeometrie.
- Einmalige Formen: Spalten 1–2 Aufbau, **Spalte 3 Trefferreferenz**, 4 Trefferfortsetzung, 5–8 Nachklang. Bei Dauerformen ist Spalte 3 nur eine Schleifenphase; Schadenszeit bestimmt Claude.
- Alle benutzten Imagegen-Prompts, Quellraster, Zuschnitte, Varianten und Zusammensetzungen stehen in `lieferung.json`. `quelle_*.png` sind Rohmaterial, keine Importdateien.

## Bögen und Zeilen

| Datei | Zeilen (von oben) | Ablauf |
|---|---|---|
| `aura_schild_ferne.png` | 1: neutral Stufe 1; 2: neutral Stufe 6; 3: neutral Stufe 9 | 8er-Schleife |
| `aura_schild_kern.png` | 1: neutral Stufe 1; 2: neutral Stufe 6; 3: neutral Stufe 9 | 8er-Schleife |
| `aura_schild_naehe.png` | 1: neutral Stufe 1; 2: neutral Stufe 6; 3: neutral Stufe 9 | 8er-Schleife |
| `aura_schild_bruch_ferne.png` | 1: neutral Bruch | Aufbau / Treffer / Nachklang |
| `aura_schild_bruch_kern.png` | 1: neutral Bruch | Aufbau / Treffer / Nachklang |
| `aura_schild_bruch_naehe.png` | 1: neutral Bruch | Aufbau / Treffer / Nachklang |

**Grundtechnik:** Drei verschiedene gezeichnete Ebenen. Die Basiszeilen sind neutral und mit den Elementbausteinen zu kombinieren; es werden keine acht nur umgefärbten Elementzeilen vorgetäuscht. Stufe 6 hat zusätzliche Formteile, Stufe 9 zusätzlich den eigenständigen Haki-Kranz aus `bausteine/haki_kranz/`. Kein neues Drachenmodell.

Hülle als atmende Schleife, Bruch als zusätzliche eigene Zeichnung. In Bruch/Ferne ist Spalte 1 absichtlich leer: noch keine hinteren Splitter. Der Bruchbogen ist eine neutrale Form, ohne eigene zusätzliche Rangblöcke.

## Prüfung und Grenzen

- Formatprüfung über `python tests/tools/vfx/prepare_technique_book.py --check` (vom Projektordner). Nur ein tatsächlicher PASS dieses Befehls ist ein Prüfnachweis.
- Laufzeit-Prüfliste 3a, Waldkontrast, Hitbox-Deckung, Ton-/Schadenssynchronität und Leistung: **NOT RUN**, da Einbau ausdrücklich nicht Teil dieser Lieferung ist.
- Loop-Heuristik prüft nur den Größenvergleich von Bildübergängen, keine natürliche Bewegung. Kontaktbogen und WebP ansehen; Vorschau mit 120 ms je Bild legt keine Spielzeiten fest.
- Maßstab und Ansatz müssen beim Zusammensetzen mit einer echten Spielfigur geprüft werden. Hohe feste Formen bleiben aufrecht; zusätzliche perspektivische Richtungsformen werden nicht durch bloßes Drehen eines Seitenbilds vorgetäuscht.
- Quellüberläufe werden, wo markiert, als ganze zusammenhängende Teile zurückgeholt. Dabei entfallen Alpha-Anteile unter 144; schwache Ausläufer sind im Spiel gesondert zu beurteilen.

## Vorschauen

- [aura_schild: Kontaktbogen](aura_schild_kontakt.png) · [Animation](aura_schild_animation.webp)
- [aura_schild_bruch: Kontaktbogen](aura_schild_bruch_kontakt.png) · [Animation](aura_schild_bruch_animation.webp)
