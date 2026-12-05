# Flammenteppich

Seitlich offene Glutstücke, drei brennende Varianten und eine Vorzeichen-Schleife.

RGBA-PNG. Ein Kunstpixel entspricht einer Welteinheit und belegt 2 × 2 Dateipixel. Der Ansatzpunkt ist in Dateipixeln ab der linken oberen Zellkante angegeben. Die Zeit läuft von links nach rechts. Zeilen stehen in Leserichtung von oben nach unten.

| Bogen | Zelle (px) | Ansatz (px) | Zeitspalten | Zeilen | Ebenen |
|---|---:|---|---:|---|---|
| `flammenteppich` | 512² | 256/384 | 8 | glimmen, brennen_a, brennen_b, brennen_c | boden, ferne, kern, naehe |
| `flammenteppich_an` | 512² | 256/384 | 4 | brennen_a, brennen_b, brennen_c | boden, ferne, kern, naehe |
| `flammenteppich_aus` | 512² | 256/384 | 4 | brennen_a, brennen_b, brennen_c | boden, ferne, kern, naehe |

Trefferbild bei Aufbau und einmaligen Abläufen ist Spalte 3. Bei `pfeil` gilt das für die dritte Zeile. Schleifen haben keine Schadensmarke. Bodenanteile verwenden 0,8-fache Y-Projektion. Ansatz und Maße sind Grafikangaben.

Formatprüfung **PASS**. Einbau und Laufzeit **NOT RUN**. [Kontaktbogen Paket 1](../kontakt_paket_1.png) · [Manifest](lieferung.json)
