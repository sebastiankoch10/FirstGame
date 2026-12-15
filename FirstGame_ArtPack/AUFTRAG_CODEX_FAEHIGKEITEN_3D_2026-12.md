# Auftrag an Codex: Die neuen Fähigkeiten modern bauen, mit 3D-Bausteinen statt Sprite-Folgen (Nutzer 15.12.2026)

Wortlaut des Nutzers vom 15.12.2026; Claude hat ihn nur hier abgelegt, ohne Änderung am Inhalt.

## Worum es geht
Der Nutzer hat die Konzeptbilder der Ausgabe 01 (20 Fähigkeiten, Galerie, [[Formen & Elemente]] 1) gesehen. Sie gefallen ihm. Diese Fähigkeiten sollen jetzt so ins Spiel, dass sie wie in einem modernen Spiel aussehen (Hades, Diablo IV, Path of Exile 2). Das ist der letzte Versuch mit GameMaker, bevor er über einen Engine-Wechsel nachdenkt. Die Konzeptbilder sind das Zielbild, keine Bauvorlage: keine fertigen Sprite-Folgen Bild für Bild. Ein eventuell schon begonnener Sprite-Ausbau der 20 Fähigkeiten wird dadurch ersetzt.

## So werden die Effekte gebaut (verbindlich)
1. Bausteine statt Einzelanfertigung:
   - einfache 3D-Formen aus Blender 5.3, zum Beispiel Ring, Kegel, Klinge, Schweif, Kugel, Band, Bodenscheibe, Säule, Splitter;
   - darauf wandernde Graustufen-Texturen: Rauschen, Verläufe, Flammen, Schlieren, Funkenkacheln, nahtlos kachelbar.
2. Eine kleine Shader-Familie in GLSL ES statt eines Shaders je Fähigkeit, gesteuert über Parameter:
   - UV-Verschiebung (Fließen);
   - Auflösen über Rauschen (Zerfließen, Aufbauen);
   - leuchtende Ränder;
   - Flackern;
   - Farbverlauf je Element.
   Verzerrung, Glühen, Druckwellen und Hitzeflimmern laufen über die vorhandene Nachbearbeitung (`scripts/render_fx`).
3. Den Rest machen Partikel, Licht, Glühen und Kamerawackeln: die vorhandenen Lichtquellen (atmosphere), das Glühen der Nachbearbeitung und das vorhandene Kamerawackeln. Nichts davon neu erfinden, wenn es schon existiert.
4. Wiederverwendung:
   - Ein Baustein dient vielen Fähigkeiten.
   - Die Farbe kommt vom Element ([[Techniken & Farben]]).
   - Größe, Reichweite und Ablauf kommen aus den Spielwerten.
   - Jede Fähigkeit ist ein Rezept aus Daten, als statisches Struct-Array in einer Funktion wie die übrigen Definitionen. Es nennt die Bausteine, die Ebenen fern, Kern und nah, die Phasen Sammeln, Auslösen, Wirkung und Nachklang sowie Farbe und Zeiten. Kein eigener Code je Fähigkeit.

## Mittel und Grenzen (Ist-Stand)
- GameMaker 2024. Die 3D-Welt und die 3D-Angriffe von Drache und Hydra zeigen, wie 3D-Körper mit Weltlicht und Tiefe gezeichnet werden ([[Welt 3D]], [[Bosse]]). Diesen Weg nutzen: Modelle als eingefrorene Vertex-Buffer, Dateien unter `datafiles/`.
- Zeichenfläche seit K67 in jedem Level 1920×1080 mit 2 Bildpixeln je Welteinheit ([[Rendering & Pixelraster]], [[Visuelles Leitbild & Animation]] 4.5). Gemalte und weiche Bilder stehen zwischen `paint_begin` und `paint_end`.
- Lesbarkeit nach [[Visuelles Leitbild & Animation]] 8:
  - eigene Effekte unter den Bossgefahren;
  - Bodeneffekte mit höchstens 0,35 Deckkraft;
  - die Obergrenzen für Größe und Licht;
  - keine Klassenfarben für Angriffe;
  - eigene Effekte nie in feindlicher Formsprache.
- Leistung ist Pflicht: Bei 150 Gegnern und vielen Fähigkeiten gleichzeitig liegen 95 % der Bilder bei höchstens 33,4 ms. Messen mit der perf-Suite (`FG_PERF_SCN=horde,rare_salvo`). Primitive in Pakete von höchstens 480 Ecken teilen, besser Vertex-Buffer nutzen.
- Keine Balancing-Änderung: Schaden, Abklingzeiten, Trefferflächen und Reichweiten bleiben. Nur das Aussehen ändert sich.

## Ablauf
1. Probe: Zwei bis drei Fähigkeiten aus Ausgabe 01 vollständig bauen und einbinden, mit unterschiedlichen Grundformen, zum Beispiel ein Geschoss, eine Fläche und ein Schwung.
   - Prüfen: Szenenaufnahme mit `tests/tools/record_scene.py` und Leistungsmessung mit 150 Gegnern.
   - Dem Nutzer Aufnahme und Messwerte zeigen; das ist die einzige Rückfrage.
2. Nach seinem OK alle übrigen Fähigkeiten der Ausgabe aus denselben Bausteinen und Shadern bauen, ohne weitere Rückfrage. Fehlende Bausteine ergänzen, nicht je Fähigkeit neu zeichnen.
3. Einbinden: Codex bindet selbst ein (Wunsch des Nutzers). Das weicht von AGENTS.md ab: Die Techniken der Formen und Elemente baut dort Claude. Die Abweichung kommt mit Datum in `docs/DECISIONS.md`.

## Kollisionen, im selben Auftrag in DECISIONS eintragen
- Ersetzt für diese Fähigkeiten „Pixel-Effekte im Raum, keine 3D-Modelle“ (06.12.2026, [[Visuelles Leitbild & Animation]] 8).
- Ersetzt für diese Fähigkeiten „Zauberpartikel bleiben Pixelquadrate“ (K67, 15.12.2026, 4.5). Wo Pixelschwärme zum Rezept passen, bleiben sie erlaubt.
- Ändert die Ausnahme „Techniken baut Claude“ (AGENTS.md, Nutzer 09.12.2026) für diesen Auftrag.

## Nicht Teil des Auftrags
- Boss-Angriffe: Sie werden 3D, aber in einem eigenen Auftrag ([[Boss-Design]] E3). Die Bausteine dürfen später dafür genutzt werden.
- Figuren, Gegner, Ausrüstung, Menüs.

## Zusammenarbeit mit Claude
- Claude arbeitet an K67: Zeichenweg, Abbau des Probelevels, `scripts/painted_art`. Vor dem Start `docs/HANDOFF.md`, `git log` und `git status` lesen.
- Nicht gleichzeitig ändern: `render_pipeline`, `world3d`, `painted_art`, `level_worlds`, `title_menu`, `forms`. Fremde, nicht committete Änderungen nicht überschreiben und nicht mitcommitten.

## Abschluss je Schritt nach AGENTS.md
- Tests über `python tests/tools/qa.py`, dazu die Suiten `effects` und `perf`. Ergebnisse als PASS / FAIL / BLOCKED / NOT RUN.
- `visual-qa` auf dem günstigen Modell mit Aufnahme.
- Doku: [[Fähigkeiten, VFX & Audio]], [[Techniken & Farben]], [[Zauber & Passiva]], Roadmap, HANDOFF, LOG.
- Commit mit `[Codex]`, kein Push.
