# Posen-Nachtrag vom 05.12.2026

| Figur | Bögen | Inhalt |
|---|---:|---|
| [Arkanistin](arkanistin/README.md) | 4 | Hit 5, Hit 9, Drehen, Landen |
| [Fuchs](fuchs/README.md) | 9 | Eigene Geste oder Sprungfolge je Auto-Hit |
| [Waldläufer](waldlaeufer/README.md) | 8 | Hit 1–6, Entladung, Makellos |
| [Samurai](samurai/README.md) | 11 | Hit 1–6, Entladung, Makellos, Stehen, Treffer, Tod |

Alle Bögen sind PNGs mit hartem RGBA-Alpha. Die Zellen sind 160 × 160 px groß. Ursprung und Standlinie entsprechen den Spielfiguren (80/145 und y=144). Die Zeit läuft von links nach rechts. Die acht Richtungszeilen lauten von oben nach unten `down`, `down_left`, `left`, `up_left`, `up`, `up_right`, `right`, `down_right`. Die drei rechten Ansichten sind am Ursprung gespiegelt. In `drehen.png` gibt die Zeile die Zielrichtung an. Flexible Waffen und die liegende Todespose dürfen über die Standlinie reichen.

Die Figurenvorlagen stammen aus den aktuellen Spielgrafiken. Neu gezeichnete Schlüsselposen aus dem integrierten ImageGen sind mit ausgewählten Spielphasen kombiniert, am Fußpunkt ausgerichtet und auf die Palette je Figur gesetzt. Die Posen zeigen Körper, Kostüm und die gehaltene Ausrüstung. [lieferung.json](lieferung.json) enthält die Prompts und die nullbasierten Schlüsselbilder. Beim Einbau kann Claude die Schlüsselbilder auf die bestehenden Trefferzeiten legen.

**PASS** für Umfang, 160er-Raster, feste Transparenz, Palette, Spiegelung und Sichtung der Kontaktbögen. **NOT RUN** für Import, Laufzeit und persönliche Abnahme.
