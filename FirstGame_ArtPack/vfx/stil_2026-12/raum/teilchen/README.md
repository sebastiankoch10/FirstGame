# Teilchen

Zwölf Partikel. Die vier Zeitbilder drehen oder verändern den einzelnen Körper. Flugbahn und Lebenszeit werden je Instanz im Spiel gesetzt.

RGBA-PNG. Ein Kunstpixel entspricht einer Welteinheit und belegt 2 × 2 Dateipixel. Der Ansatzpunkt ist in Dateipixeln ab der linken oberen Zellkante angegeben. Die Zeit läuft von links nach rechts. Zeilen stehen in Leserichtung von oben nach unten.

| Bogen | Zelle (px) | Ansatz (px) | Zeitspalten | Zeilen | Ebenen |
|---|---:|---|---:|---|---|
| `teilchen` | 64² | 32/32 | 4 | funke, glutflocke, asche, staubflocke, brocken, eissplitter, tropfen, blatt, spore, rauchballen, lichtpunkt, heilfunke | kern |

Trefferbild bei Aufbau und einmaligen Abläufen ist Spalte 3. Bei `pfeil` gilt das für die dritte Zeile. Schleifen haben keine Schadensmarke. Bodenanteile verwenden 0,8-fache Y-Projektion. Ansatz und Maße sind Grafikangaben.

Formatprüfung **PASS**. Einbau und Laufzeit **NOT RUN**. [Kontaktbogen Paket 3](../kontakt_paket_3.png) · [Manifest](lieferung.json)
