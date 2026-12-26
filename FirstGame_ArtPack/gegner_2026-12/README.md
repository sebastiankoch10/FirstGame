# Gegner im Figurenstandard (ab 24.12.2026)

Gegner, die der Nutzer am 24.12.2026 auf den Tafeln gewählt hat (`../auswahl_2026-12/gewaehlt/`), in allen Richtungen und Bewegungen mit der lokalen Bild-KI gemalt. Regel: `docs/Design/Visuelles Leitbild & Animation.md` 4.7.

Fertige Atlanten (`.png` mit `.json`), ins Spiel mit `tests/tools/godot/import_assets.py figures=NAME`:
- `baboon`: Laubpavian C, über die alten Haltungen gemalt (`tests/tools/bildki/helden.py`, Figur `pavian`).
- `forest_snake`: Waldschlange C, aus dem gewählten Bild entwickelt (`tests/tools/bildki/wesen.py`, Figur `schlange`).
- `forest_wisp`, `forest_wisp_great`: Irrlicht klein und groß A, aus den gewählten Bildern bewegt (`tests/tools/bildki/lichter.py`, Figuren `klein` und `gross`).
- `guardian_temple`: Elite-Wächter Tempel A, aus dem gewählten Bild bewegt (`tests/tools/bildki/waechter.py`, Figur `tempel`).

`haltung/`: die alten Atlanten, aus denen `helden.py` Haltung und Größe nimmt (Laubpavian).
