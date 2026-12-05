# Klinge

Einzelne Klinge mit einer ein Pixel schmalen Spur. Spalte 1 steht am rechten Kreispunkt und ist tangential nach unten ausgerichtet. Danach folgen 45°-Schritte im Uhrzeigersinn.

RGBA-PNG. Ein Kunstpixel entspricht einer Welteinheit und belegt 2 × 2 Dateipixel. Der Ansatzpunkt ist in Dateipixeln ab der linken oberen Zellkante angegeben. Die Zeit läuft von links nach rechts. Zeilen stehen in Leserichtung von oben nach unten.

| Bogen | Zelle (px) | Ansatz (px) | Zeitspalten | Zeilen | Ebenen |
|---|---:|---|---:|---|---|
| `klinge` | 512² | 256/256 | 8 | 30_we, 42_we | kern, naehe |

Trefferbild bei Aufbau und einmaligen Abläufen ist Spalte 3. Bei `pfeil` gilt das für die dritte Zeile. Schleifen haben keine Schadensmarke. Bodenanteile verwenden 0,8-fache Y-Projektion. Ansatz und Maße sind Grafikangaben.

Formatprüfung **PASS**. Einbau und Laufzeit **NOT RUN**. [Kontaktbogen Paket 2](../kontakt_paket_2.png) · [Manifest](lieferung.json)
