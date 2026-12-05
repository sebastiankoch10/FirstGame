# Zündmoment — Elementreaktionen

05.12.2026 · Codex. Originale Imagegen-Bilder mit genehmigter Python-Aufbereitung. Keine Rangblöcke, kein Haki, keine Ganzkörperfärbung im Bogen; die Färbung macht Claudes Shader. Noch nicht importiert, keine persönliche Abnahme.

## Dateien

- `zuendung_ferne.png`, `zuendung_kern.png`, `zuendung_naehe.png`: RGBA, **512 × 512 je Zelle**, **vier Zeitspalten**, sieben Zeilen.
- Zeilen von oben: **Feuer, Eis, Blitz, Wind, Erde, Licht, Dunkel**. Reihenfolge verbindlich in `lieferung.json`.
- Ein Kunstpixel = 2 × 2 Dateipixel. Grautreppe 24/48/80/112/152/188/224/255; Alpha getrennt; transparente Pixel RGB 0.
- Ansatz **(0,5; 0,75)**: Fußpunkt des betroffenen Gegners. Richtmaß des Körpers 40 × 70 Welteinheiten = 80 × 140 Dateipixel; die zusammengesetzte Animation überschreitet 104 × 182 Dateipixel (1,3-fach) nicht.
- Spalten: 1 Spannung, 2 Aufreißen, **3 Zünd-/Kontaktbild**, 4 verstreute abklingende Teile. Keine Dauerschleife. WebP wiederholt nur zur Betrachtung; die Anzeigezeiten sind kein Auftrag zur Änderung der Spielzeit.
- Ferne hinter den Körper, Kern am Körper, Nähe davor. Die Körpermitte bleibt weitgehend offen. Feuerzungen reißen ab, Eisschalen springen, Blitzfunken entladen sich, Windwindungen lösen sich, Erdkrusten brechen, Licht blitzt, Schatten wispern auseinander.

[Kontaktbogen](kontakt.png) · [Animation aller sieben Zeilen](animation.webp)

`quellen.json` und `lieferung.json` halten die vollständigen Prompts, Quelldateien und Aufbereitung. Rohquellen nicht importieren. Ein physischer Maßstab je Element gilt über alle vier Posen und drei Ebenen; kein unabhängiges Nachzentrieren jedes Frames.

## Prüfen

```powershell
python FirstGame_ArtPack/vfx/stil_2026-12/reaktionen/prepare_zuendung.py
```

Mit `--build` wird ausschließlich dieser neue Zündbogen erzeugt. **PASS:** RGBA, Zellraster, Grautreppe, Null-RGB, 2-px-Raster, nichtleere Zeitbilder, freie Zellränder und gemeinsame Körpergrenze. **NOT RUN:** Einbau, Farbshader, Licht, Zündmoment-/Reaktions-/Schadens-/Tonsynchronität und Prüfung im Spiel. Diese Arbeiten bleiben bei Claude.
