# Neue Skelette (Nutzer, 23.12.2026)

Vom Nutzer gewählt: Krieger B, Späher B, Wache A (`wahl.png`, Spielgröße, links jeweils die alte Figur).

`krieger.png`, `spaeher.png`, `wache.png`: die gewählten Bilder in 1024 Punkten, Blick nach unten links. `auftrag.json`: Auftragstexte, Startwerte und Vorlagen (alte Skelette aus `tests/tools/bildki/vorlagen.py`, Stil aus `figuren_standard_2026-12/`).

`skeleton_warrior`, `skeleton_scout`, `skeleton_guard` (`.png` und `.json`): alle drei in 8 Richtungen und allen Bewegungen (je 112 Bilder: Laufen acht je Richtung, sonst wie der alte Atlas), gemalt mit `tests/tools/bildki/nachmalen.py`, `laufen.py`, `male.py` und `atlas.py`.

`haltung/`: die alten Atlanten des Spiels, Vorlage für die Haltungen.

`laufen/`: je Figur und Richtung der Körper ohne Beine, aus dem `laufen.py` die acht Laufbilder baut.

Im Spiel seit 23.12.2026 (`tests/tools/godot/import_assets.py figures=skeleton_warrior,skeleton_scout,skeleton_guard`), Abnahme durch den Nutzer offen. Regel: `docs/Design/Visuelles Leitbild & Animation.md` 4.7.
