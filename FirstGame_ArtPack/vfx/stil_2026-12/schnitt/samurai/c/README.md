# C · Druckkamm

Breiter dunkler Drucksaum mit hellen Kerben am Kopf. Die Mitte bleibt ruhig, das Gewicht kommt über den dunklen Nachzug und die Bodenwirkung.

[Trefferbilder](tafel.png) · [Alle sechs Phasen](phasen.png) · [Animierte Ansicht in Originalpixeln](bildfolge.webp)

| Datei | Raster und Ursprung |
|---|---|
| `<lage>_profil.png` | 32 × 6 px. Jede Zeile ein Zeitbild, Spalte 0 am Trefferaußenrand. |
| `<lage>_verlauf.png` | 64 × 6 px. Jede Zeile ein Zeitbild, Spalte 0 am Kopf der Klinge. |
| `zerfall.png` | Nahtloses Feld von 64 × 64 px mit vier Helligkeitswerten. |
| `einschlag.png` | 8 Richtungen × 6 Bilder, Zelle 96 × 96 px, Ursprung 48/48, Spitze in Zeile 1 nach unten, Treffer in Spalte 3. |
| `glanz.png` | 1 × 4 Bilder, Zelle 48 × 48 px, Ursprung 24/24. |
| `boden.png` | 1 × 6 Bilder, Zelle 128 × 128 px, Ursprung 64/64, senkrechte Draufsicht. |
| `rand.png` | 1 × 4 Bilder, Zelle 32 × 8 px, Ursprung 0/4, längs kachelbar. |

Die Lagen heißen `fern`, `kern` und `nah`. Pro Einzelbildbogen liegen die drei Lagen auch getrennt vor. Die Datei ohne Lagenzusatz zeigt ihre Zusammensetzung. Die Masken aller Fassungen sind identisch.

[Lieferdaten](lieferung.json)

**PASS** für Pixelmaße und Alpha. **NOT RUN** für Einbau und Laufzeit.
