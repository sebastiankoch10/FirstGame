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

## Schritt B · Gewählte Fassung

Jede Variante hat drei Lagen mit je 32 × 6 px Querprofil und 64 × 6 px Längsverlauf. Die erste Lage gibt den dunklen Drucksaum, die zweite die Schneide und die dritte die kurzen Splitter. Alle Varianten verwenden dieselbe Zerfallsmaske.

| Hit | Dateipräfixe in Reihenfolge | Verwendung |
|---|---|---|
| 4 · Doppelschnitt | `doppelschnitt4_1`, `doppelschnitt4_2` | Erst abwärts, dann aufwärts. Die beiden Spuren haben eigene Profile und Verläufe. |
| 5 · Durchstoß | `stich5` | Gerader Stich mit schmaler heller Spitze und dunklem Nachzug. |
| 6 · Fächersturm | Grundprofil, `welle` | Nach dem Rundhieb folgt die Welle am Boden. Ihre Kerndateien heißen `welle_profil.png` und `welle_verlauf.png`. |
| 7 · Iai | `stich7` | Dünne Spur für den langen Ziehschnitt, mit kurzem, schnell zerfallendem Nachzug. |
| 8 · Kreuzschnitt | `kreuzschnitt8_1`, `kreuzschnitt8_2` | Zwei diagonale Spuren für das X. |
| 9 · Mondsichel | `mondsichel9`, `welle9` | Schwerer Sichelhieb auf Klingenhöhe, danach eine breitere, langsam auslaufende Bodenwelle. |

[Hits 4–6 in Bewegung](hits4_6_phasen.webp) · [Hits 7–9 in Bewegung](hits7_9_phasen.webp) · [Zuordnung je Hit](schritt_b.json)

Die Vorschauen zeigen die Phasen im Originalmaßstab. Zeitpunkt und Verlauf der Motorik im Spiel, die Orientierungen der Diagonalen sowie Treffergrenze und Bodenprojektion setzt Claude um.

**PASS** für Pixelmaße und Alpha. **NOT RUN** für Einbau und Laufzeit.
