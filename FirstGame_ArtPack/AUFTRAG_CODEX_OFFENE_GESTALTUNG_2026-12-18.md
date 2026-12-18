# Auftrag an Codex · Offene Gestaltung Fähigkeiten, Reaktionen, Symbole · 18.12.2026

Auftrag des Nutzers vom 18.12.2026, von Claude unverändert weitergegeben. Start auf das „los“ des Nutzers; die Pakete der Reihe nach, ohne Rückfragen.

## Rahmen
- Nur Gestaltung: Formen, Animation, Symbole. Trefferflächen, Schaden, Abklingzeiten und Klassenwerte bleiben unverändert.
- Figuren und Effekte bleiben Pixel. Es gelten `docs/Design/Fähigkeiten, VFX & Audio.md`, `Techniken & Farben.md` und `Formen & Elemente.md`.
- Die Oberfläche (K75: HUD, Menüs, Rahmen, Schrift) baut Claude. Die Symbole kommen von Codex.
- Leistung: Der Lasttest mit 150 Gegnern verfehlt die Grenze von 33,4 ms (`horde` 37,94 ms, `rare_salvo` 55,32 ms). Neue Darstellungen dürfen das nicht verschlechtern.

## Paket 1 · K68 abschließen (120 Spielerfähigkeiten)
- Überarbeitung der Bildnummern 004, 006, 015–018, 021–022, 027, 030, 033, 039, 041, 044, 045, 058, 065, 072–073, 077, 079, 086, 093–107 und 114 fertigstellen.
- Bei allen eigenen Fähigkeiten die leeren Kreisindikatoren entfernen.
- Bodenflächen und Schatten bei allen 120 nachziehen, auch bei den übrigen 82.
- Danach Gesamtaufnahme (`record_scene.py skillbook`) und Lasttest wiederholen.

## Paket 2 · Die sechs neuen Reaktionen (K72)
- Sandhose, Lichtschwingen, Spuk, Bergkristall, Erdgrab, Finsternis: heute einfache Pixelformen von Claude ohne Konzeptbilder. Überarbeiten nach `FirstGame_ArtPack/AUFTRAG_CODEX_REAKTIONEN_K72_2026-12.md`.
- Dazu die sechs zugehörigen Fusionen.

## Paket 3 · Symbole der Reaktionen
- Alle 21 Reaktionen brauchen ein Symbol, auch die sechs neuen. Auftrag: `FirstGame_ArtPack/ui/AUFTRAG_CODEX_SYMBOLE_REAKTIONEN_2026-12.md`.

## Paket 4 · Fähigkeitssymbole
- Ein eigenes Symbol je Fähigkeit statt des Formsymbols in der Elementfarbe (15 Formen × 8 Fassungen = 120).
- Fusionen: ein eigenes Symbol je Fusion statt des Bilds aus zwei Hälften.
- Format wie bisher 64 × 64. Sie müssen auch in doppelter Größe sauber aussehen, weil die neue Oberfläche sie auf den Karten des Stufenaufstiegs größer zeigt.

## Paket 5 · Wahlränge 3/6/9 und Fusionsränge 1–9
- Die gewählte Ausprägung je Form und je Fusion soll im Effekt sichtbar sein. Umfang nach `Formen & Elemente.md` (K72).

## Paket 6 · Alles, was als „wartet auf Codex“ geführt wird
- Einträge in `docs/Bugs & Ideen.md`, `docs/Systeme/Effekt-Bestand.md` und `tests/tools/vfx/effect_exceptions.json`.
- Darunter: der Pfeil am Bildrand der Wegweisung (heute per Code gezeichnet).

## Nicht Teil dieses Auftrags
- Hydra A: geliefert, der Einbau ist vom Nutzer zurückgehalten.
- Figuren der Wesen (K62): hat Claude gezeichnet.

## Hinweise von Claude zur Übergabe (nicht Teil des Auftragstexts)
- **Dateien getrennt halten:** Claude baut parallel K75 und arbeitet dabei in den Zeichenwegen der Oberfläche (`scripts/hud`, `menu_v3`, `pause_tabs`, `spell_ui_v2`, `title_menu`, `talent_v3`, `ui_type` und verwandte). Bitte diese nicht anfassen. Symbole kommen als Sprites `icon_*` und über ihre Zuordnung (`spell_icon_source`, `spell_fusion_icon` in `scripts/spell`); die neue Oberfläche zeichnet jedes Symbol weiter über `spell_ui_icon`.
- **Größen der Symbole in der neuen Oberfläche** (Konzeptbilder in `FirstGame_ArtPack/ui/konzepte_k75_2026-12-18/`, die Wahl des Nutzers steht aus): 64 px in der Leiste, 96 bis 128 px auf den Karten des Stufenaufstiegs. Der eingebaute Rahmen der heutigen Symbole (Türkis bzw. Violett mit Goldecken) steht in der neuen Oberfläche in einem eigenen Rahmen; ob neue Symbole ohne eigenen Rahmen kommen sollen, entscheidet der Nutzer mit der Wahl der Version.
- Neue Festlegung aus Paket 4 steht in `docs/DECISIONS.md` (18.12.2026); Codex trägt beim Einbau die Ist-Beschreibung in `docs/Systeme/Zauber & Passiva.md` („Symbole“) nach.
