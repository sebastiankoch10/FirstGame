# Symbole der Sammelkarte · 18.12.2026

[Kontaktbogen auf Elfenbein und Dunkelblau](kontakt.png) · [Lieferliste](lieferung.json)

21 Reaktionen, Fusion, Combo-Hit, elf Wirkungen und eine zweite Fassung von Seelenbrand. Bei `seelenbrand` springt die Flamme zum stehenden Ziel, bei `seelenbrand_b` brennen beide. `lightning_16.png` ersetzt nur die kleine Blitzfassung.

| Prüfung | Ergebnis |
|---|---|
| 35 Motive in 16 × 16 und 28 × 28, ein Blitz in 16 × 16 | PASS |
| Jedes Raster direkt gezeichnet, zusätzliche Lichtkante bei 28 px | PASS |
| RGBA, binäre Deckung und acht Graustufen | PASS |
| Dunkle Kontur, helle Akzente, ohne Text oder Rahmen | PASS |
| Statisch und alle 71 Bildinhalte verschieden | PASS |
| Import und Abgleich mit den Quellen über `tests/tools/vfx/import_skill_delivery.py --check` | PASS |
| Persönliche Abnahme von Farbe und Lesbarkeit im Spiel | offen |

Erzeugung und Prüfung mit `python tests/tools/art/build_rx_symbols.py`. Die persönliche Wahl des Seelenbrands bleibt offen.
