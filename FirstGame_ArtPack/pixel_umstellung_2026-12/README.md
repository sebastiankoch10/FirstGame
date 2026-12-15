# K67 · Pixelprobe für den Tempel

[Originalgröße](probebogen.png) · [Vierfach ohne Glättung](probebogen_400.png) · [Posen und Hintergründe wechseln](vorschau.html) · [Lieferdaten](lieferung.json)

## Verworfene Stilprobe vom 15.12.2026

Der Nutzer behält die bestehenden Sprites. Dieser Bogen bleibt zum Vergleich erhalten. Die Umstellung betrifft die Ausgabeauflösung.

Oben stehen die Figuren, unten lösen sie ihren Angriff aus. Arkanistin A und Fuchs A sind die unveränderten Referenzen vom 13.12.2026. Für jede Figur gilt ein Bildpixel je Spieleinheit. Die Seidenkönigin behält wie in der Tempelprobe ihre feste Körperansicht. Die Vorschau zeigt beide Posen im Wechsel. Auf Sandstein, Moos, Schiefer und vor dunklem Grund lässt sich die Silhouette vergleichen.

| Figur | Stand | Angriff | Palette für beide Bilder |
|---|---|---|---|
| Held C | `idle/down/00` · 84 px | `hit1/down/03` | 128 |
| Laubpavian | `idle/down/00` · 58 px | `attack/down/04` | 64 |
| Seidenkönigin | `poses/none/00` | `poses/none/03` · Phase 06 | 128 |
| Beinsegmente | `pieces/none/00` und `01` | dieselben Teile | 64 |

Der Laubpavian hat jadegrüne Blätter, helles Gesicht und blaugraues Fell. Die helleren Stellen auf Armen und Schenkeln trennen ihn auch auf Schiefer vom Boden. Die Beinsegmente der Königin sind dunkler als ihr Gesicht und ihr Schleier. Den Aufbau mit acht Beinen liefert die bestehende Vorschau der Tempelprobe.

## Lieferdaten

- `frames/` enthält die acht Einzelbilder dieser Stichprobe. `quellen/` enthält Imagegen-Ausgaben, Bildaufträge mit Referenzen sowie die beiden Aufnahmen des Posenwechsels. Die Originalvorlagen bleiben erhalten.
- In `lieferung.json` verweist `replaces` je Bild auf den Pfad innerhalb der Vorlage. `characters` steht für die Charakterlieferung vom 13.12., `temple` für die Tempelprobe vom 14.12. Die Indizes beginnen bei 0. `frames` ist die Länge der ursprünglichen Folge. Nur `frames_data` listet die bereits vorliegenden Bilder.
- Leinwände, Ursprünge, Anker und sichtbare Grenzen sind ganzzahlige Bildpixel ab links oben. Die rechte und untere Grenze sind exklusiv. Der Griffring des Helden wurde in beiden Endbildern lokalisiert. Beim Pavian liegt der Handanker auf der aufgesetzten Faust. Die Vorlagen liefern die Posen und Trefferindizes. Beim Helden sind 00 und 04 die Grenzen vor und nach dem gezeigten Kontaktbild 03 für die Vorschau. Die übrigen Bewegungsphasen stehen noch aus.
- `assembly` enthält die beiden Aufstellungen aus K66 als Referenz für den Probebogen. Deren Versätze werden einmal beim Packen halbiert. Für die Sprites gilt bereits `native_to_world: 1`.

## Prüfung

**Formatprüfer PASS** für Schritt 1. Geprüft sind die acht vorgesehenen Dateien gegen die Vorlagen, RGBA mit Alpha 0 oder 255, gemeinsame Farbgrenzen je Figur, zusammenhängende Silhouetten, Leinwände, Maßstab, Standpunkte, Griffe, Kontaktangaben, Anker, unveränderte Referenzpixel und exakte 4×4-Pixelblöcke der Vergrößerung.

```powershell
python tests/tools/art/pixel_delivery.py --check-export
```

Der Schalter `--prepare` packt die Stichprobe aus den Originalbögen neu. Der Export erfordert Python mit Pillow, NumPy und SciPy sowie PowerShell 7 unter Windows. Keine Registrierung in GameMaker. Für diese Stichprobe sind keine weiteren Bilder und kein Einbau vorgesehen.
