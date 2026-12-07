# Schrift der Menüs und des HUD

- **Schrift:** Pixel Operator von Jayvee Enaguas, Fassung vom 04.10.2018 (Zip von dafont.com, `pixel_operator`).
- **Lizenz:** Creative Commons Zero (CC0 1.0, `LICENSE.txt` liegt bei): gemeinfrei, auch kommerziell nutzbar, ohne Namensnennung. Die Namensnennung steht trotzdem hier.
- **Geholt:** 07.12.2026 von Claude für Paket F (Menüdurchgang, `docs/DECISIONS.md` 07.12.).
- **Dateien:** nur die drei Schnitte, die das Spiel nutzt:
  - `PixelOperator.ttf` (16 px);
  - `PixelOperator-Bold.ttf` (16 und 32 px);
  - `PixelOperator8.ttf` (8 px).
  Das Zip enthält dazu Mono-, HB- und SC-Schnitte.
- **Einbau:** `python tests/tools/ui/import_ui_fonts.py` rendert die Glyphen ohne Glättung in der Größe ihres Pixelrasters. Daraus entstehen die GameMaker-Schriften `fnt_ui_small`, `fnt_ui_body`, `fnt_ui_bold` und `fnt_ui_title`. Gezeichnet werden sie im Spiel 1:1 über `scripts/ui_type`.
