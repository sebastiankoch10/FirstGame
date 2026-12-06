# Wurzelwächter des Verzauberten Walds

Ein dunkler Steinkörper, den alte Wurzeln zusammenhalten. Das bernsteinfarbene Auge öffnet sich, wenn der Wächter seinen schweren Wurzelarm hebt.

[Stilprobe](tafel.png)

## Gelieferte Animationen

Die bestätigte Stilprobe bleibt als Einzelpose und Tafel erhalten. Die vollständigen Streifen liegen im Unterordner `animation/`. [Alle Zustände](animationen.png) · [Laufen](vorschau_laufen.webp) · [Angriff](vorschau_angriff.webp) · [Tod](vorschau_tod.webp)

| Datei | Bilder je Zeile | Richtungen | Bewegung |
|---|---:|---:|---|
| `animation/ruhen.png` | 5 | 1 | Fast stiller Stand. |
| `animation/erwachen.png` | 7 | 1 | Der Wächter verlagert sein Gewicht. Die Augen bzw. der Wurzelknoten leuchten auf. |
| `animation/laufen.png` | 8 | 8 | Zwei Schritte mit Gegenphase und Federung. |
| `animation/angriff.png` | 8 | 8 | Ausholen 1–4, Kontakt 5, Nachschwingen 6–8. |
| `animation/treffer.png` | 3 | 8 | Kurzer Rückstoß und Rückkehr in den Stand. |
| `animation/tod.png` | 8 | 8 | Der Körper sackt ab, kippt und bleibt liegen. |

Zelle **256 × 256 px**, Fußursprung **128/233**, Standlinie **y = 232**, Standhöhe in der Ruhepose **164 px**. Zeit von links nach rechts. Von oben nach unten stehen unten, unten links, links, oben links, oben, oben rechts, rechts und unten rechts. Ruhen und Erwachen sind jeweils nach unten gezeichnet.

Der Angriff trifft in **Spalte 5** (nullbasierter Index 4). Die letzte Todpose bleibt als Endbild stehen. Das schwebende Zeichen hat sechs 48 × 48 px große Bilder. Die Kartensymbole liegen in 16 × 16 und 12 × 12 px vor. Ihre Grautreppe ist neutral.

[Figurformat](figur.json) · [Quellen und Prompts](lieferung.json)

**PASS** für Zellmaß, Standlinie, Transparenz, Anzahl der Zustände und das Kartenzeichen. **NOT RUN** für Import und Laufzeit.
