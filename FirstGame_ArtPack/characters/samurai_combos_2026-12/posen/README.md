# Samurai · Wirbel und Finale

[Kontaktbogen](kontakt.png) · [Daten](lieferung.json) · Erzeugt mit `python tests/tools/art/build_combo_art.py`.

| Prüfung | Ergebnis |
|---|---|
| 160 × 160 Pixel pro Zelle, Ursprung 80/145, acht Richtungen ab unten über links | PASS |
| 480 belegte Zellen mit freiem Rand | PASS |
| Wirbel A, B und C für die Treffer 4–6, Blitzhieb und Kreuzhieb für 7–8, Mondkreis für 9, je acht Spalten | PASS |
| Vier Bilder Aufladen als Schleife, acht Laufbilder für die Beine | PASS |
| Einbau und Laufzeit | NOT RUN |

Für den Stand die vollständigen Posen nutzen. Beim Laufen ersetzt `wirbel_lauf` die Beine der Wirbelposen. Die Reihenfolge je Richtung und die Schleifen stehen in den Daten. Die Bänder und das Klingenlicht liegen separat unter [Effekte](../effekte/README.md). Persönliche Sichtung offen.
