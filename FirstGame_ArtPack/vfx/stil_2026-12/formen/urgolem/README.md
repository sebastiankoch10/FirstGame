# Uralter Golem

Ein eigener Körper in der größeren Figurengröße mit schwereren Steinplatten, dichterem Moos und Wurzeln an Füßen, Armen und Rücken. Die integrierte Bildgenerierung verwendete den Moosgolem als Referenz für Material und Haltung. Die ausgearbeiteten Zustände stammen aus neuen Zeichnungen.

Zellen **240 × 240**, Fußpunkt **120/216** (0,5 / 0,9), Standhöhe etwa **132 px**, RGBA mit Alpha 0/255 und gemeinsamer 48-Farben-Palette. Acht Zeilen von oben nach unten: unten, unten-links, links, oben-links, oben, oben-rechts, rechts, unten-rechts. Die rechten Diagonalen und die rechte Seite spiegeln die linken Richtungen.

| Datei | Spalten | Inhalt |
|---|---:|---|
| `urgolem_stehen.png` | 1 | Schwere Standpose mit gespreizten Wurzelfüßen |
| `urgolem_laufen.png` | 6 | Schwerer Gang |
| `urgolem_angriff.png` | 2 | Ausholen und Überkopfwurf, Spalte 2 gibt die Freigabe |
| `urgolem_treffer.png` | 1 | Rückstoß |
| `urgolem_tod.png` | 2 | Einknicken und abgesunkener Körper |

Die Hände erreichen in Spalte 2 ihren höchsten Punkt. Der Fels startet genau auf diesem Bild, damit das Hochreißen der Arme als Wurffreigabe lesbar wird. Fels und Flugbahn setzt Claude. Der Ansatz bleibt in allen Bögen an derselben Stelle. Die verwendeten Stand- und Laufvorlagen wurden an die gemeinsame Figurengröße angepasst. Die Dateien `quelle_*.png` sind Rohmaterial.

Format **PASS**. Einbau, Bewegung im Spiel und Laufzeit **NOT RUN**. [Kontaktbogen](kontakt.png) · [Manifest](figur.json) · [ImageGen-Prompts](bildentwuerfe.json)
