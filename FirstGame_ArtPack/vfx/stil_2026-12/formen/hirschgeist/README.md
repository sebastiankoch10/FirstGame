# Hirschgeist — Figurenquelle K46

Stand 04.12.2026. Farbige Imagegen-Zeichnung, genehmigte Python-Aufbereitung, kein Import. Künstlerische Abnahme: nicht erfolgt.

- Zellen **160 × 160**, Fußpunkt **(80; 144)** = (0,5; 0,9). Alpha 0/255, gemeinsame 48-Farben-Palette je Figur.
- Acht Zeilen: unten, unten-links, links, oben-links, oben, oben-rechts, rechts, unten-rechts.
- Ein Größenfaktor für alle Richtungen und Zustände, kalibriert auf die mediane Standhöhe **92 px**. Unterschiedliche Körperhaltung wird nicht auf gleiche Höhe gestreckt.
- Ansatz bleibt auf der Fußlinie; Perspektive, Figurmaßstab und Bewegung in der Welt muss Claude beim Einbau prüfen.
- Quellname, Prompt und Zustandszuordnung: `figur.json`. Rohquellen nicht importieren.

| Datei | Spalten | Inhalt |
|---|---:|---|
| `hirschgeist_stehen.png` | 1 | stehen |
| `hirschgeist_laufen.png` | 6 | laufen |
| `hirschgeist_angriff.png` | 2 | angriff |
| `hirschgeist_treffer.png` | 1 | treffer |
| `hirschgeist_tod.png` | 2 | tod |

Trefferpose: Spalte 1 der Trefferdatei. Angriffskontakt: Spalte 2 der Angriffsdatei; das ist eine grafische Pose, kein neuer Schadenszeitpunkt.

Formatcheck: `python tests/tools/vfx/prepare_technique_figures.py`. Laufzeit, Bewegungsqualität im Spiel, Ton und künstlerische Abnahme: **NOT RUN**. Kein neuer Drache.

[Kontaktbogen](kontakt.png) · [Sechsbild-Laufvorschau](laufen_animation.webp)
