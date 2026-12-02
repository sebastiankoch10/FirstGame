# Auto-Hit-Effekte, Entladungen und Makellosformen

Stand: 03.12.2026. 44 PNGs in vier Klassenordnern: je neun Auto-Hit-Effektbögen plus eine Entladungs- und eine Makellos-Tafel. Grundlage sind die Attacken aus `docs/Design/Klassen.md` und `AUFTRAG_CODEX_ATTACKEN_2026-12.md`.

| Klasse | Dateien | Inhalt / Zielbild |
|---|---:|---|
| Held | 11 | `hit1.png`–`hit9.png`, `entladung.png` Kettensturm, `makellos.png` Titanenball / Meteorball / Frostkoloss / Donnerkette |
| Arkanistin | 11 | `hit1.png`–`hit9.png`, `entladung.png` Arkane Welle, `makellos.png` Sternenstrahl / Drachenatem / Frostsphäre / Gewitterkrone |
| Waldläufer | 11 | `hit1.png`–`hit9.png`, `entladung.png` Pfeilregen, `makellos.png` Falke / Phönix / Frostwolf / Sturmadler |
| Samurai | 11 | `hit1.png`–`hit9.png`, `entladung.png` Iai-Schnitt, `makellos.png` Schattenklon / Flammenklon / Zeitstillstand / Blitzschritt |

## Aufbau und Trefferbild

Jede einzelne `hitN.png` ist die zugehörige Attacke. Bei den Auto-Hit-Tafeln ist die beabsichtigte Zeilenfolge neutral, Feuer, Eis, Blitz; innerhalb der Zeile verläuft die Animation links nach rechts. Entladungstafeln folgen derselben Vier-Elemente-Reihenfolge. Makellos-Tafeln zeigen in den vier Reihen die oben genannten vier Klassenformen. Kein Effektbild hat bislang ein Nutzerurteil.

ImageGen wurde auf eine Konzepttafel mit vier Variantenreihen und sechs Zeitständen sowie transparentem Hintergrund ausgerichtet. Die tatsächlichen PNG-Canvases variieren zwischen 1024×1536 und 1774×887 px (meist 1536×1024); exakte Alphaqualität, Zellgrenzen und 192×192-Zielzellen sind nicht garantiert. Die Tafeln zeigen 3D-Tiefe als Konzept (ferne Lage, heller Kern, nahe Glanz-/Partikellage und Bodenschatten), sind aber keine zugeschnittenen Pixelatlanten. Acht Richtungsreihen fehlen bei den Effektbögen.

## Noch offen

- Technisches Ausschneiden und Ausrichten der Frames im Zielraster sowie Prüfung von Transparenz, Pixelkanten und gleicher Animationsdauer.
- Acht Richtungsvarianten pro Auto-Hit-Effekt.
- Entladung und Makellos als echte Richtungs- und Animationsbögen, nicht nur als Konzepttafeln.
- Die von der Arkanistin beschworenen Begleiter/Fuchs- und Samurai-Klonformen benötigen bei Umsetzung separate Körperatlanten; diese Tafeln ersetzen sie nicht.
