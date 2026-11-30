---
tags: [handoff, status]
updated: 2026-11-30
agent: Claude
---
# Übergabe (wird nach jeder Aufgabe überschrieben, max. ~40 Zeilen)

**Zuletzt dran:** Claude, 2026-11-30 (Auftrag vom 29.11., sechster des Tages): Gesamtauftrag Run-Balancing, Talente, Bosse, Wald, HUD, Effekte (Text von Codex, sieben Review-Bilder des Nutzers in `FirstGame_ArtPack/reference/review_2026-11-29/`). **Alles lokal committet, nichts gepusht** (Vorgabe vom 28.11.). Schritte G1–G18: [[Roadmap & Vertical Slice]] 6.

## Stand
- **Tempel:** Hof ab Minute 5 mit vier Toren; im schließenden Wald und im Hof begrenzte Wellen statt Dauernachschub, Weg zum Boss frei. Gemessen: 131 → höchstens 33 Gegner im Hof ([[Level & Welten]], [[Gegner & Spawns]]).
- **Zauber:** Ränge 7–9 wachsen zur Endstufe (Kettenblitz 26 Ziele, Feuerball durchdringt, Frostnova halber Bildschirm); Bosse nehmen keinen Mehrschaden. Gemessen: Kettenblitz Rang 9 fällt 21–25 von 50 späten Skeletten ([[Zauber & Passiva]]).
- **Talente:** Linksklick lernt, Rechtsklick verlernt, Baum über die ganze Fläche, Infofeld am Knoten, Elementring erst bei vollen Rängen, Live-Vorschau mit echten Figuren und Effekten ([[Talente]]).
- **HUD:** Entwurf G (Karte im Eck, dünne Leisten, Bossleiste in Klammern), Testhilfen-Knopf über der Minimap ([[UI, HUD & Menüs]]).
- **Gegner:** neue Figuren für die drei Skelette; neu Waldfee, Waldschlange, Wald-Irrwisch mit Eliteform und Angriffsbildern ([[Gegner & Spawns]]).
- **Drache und Effekte:** Feuerstrahl ohne Linien und Scheibe, Windwirbel, Kopf folgt dem Spieler, runder Halsansatz; eigene Auto-Hits ohne Flächen, dünne Trefferlinie ([[Bosse]]).
- **Welt:** wieder heller; leuchtende Blüten und Lichttropfen; Elementarpartikel als Punktwolken; Icons aus den Tafeln von Codex ([[Licht, Wetter & Effekte]], [[Elemente]]).
- **Tests 29.11. (Endstand):** Regression 820, Feature 893, Boss 199, Level 39, Klassen 151, Sichtprüfung 30, Welt 100, Review 23, docs, anchors, static PASS (Gesamtlauf auf dem Endstand, 30.11.). Davor waren anchors und feature einmal rot (eigene Fehler, behoben); Regression und Welt endeten mehrfach trotz bestandener Prüfungen mit einem Absturzcode beim Beenden, ein älterer sporadischer Fehler ([[Bugs & Ideen]]). Kein Spieltest in Echtzeit durch den Agenten; Musik nicht abgehört; `perf` und Simulationen NOT RUN.

## Platzhalter (Grafik ist Prototyp, die endgültige entsteht mit Codex)
- Waldgegner: eine Pose je Aktion und Richtung, Fee/Schlange/Irrwisch mit herausgerechnetem Hintergrund. Icons freigestellt. Blüten gezeichnet. Samurai-Ausweichen aus Rollen-Posen.
- Alle neuen Zahlen (Wellen am Tempel, Endstufen, Werte der drei neuen Gegner) sind erste Werte; gemessen sind nur die zwei Ziele oben.

## Offen (nur zur Information, nicht ungefragt abarbeiten)
- Fragen an den Nutzer in [[Roadmap & Vertical Slice]] 6: Zuordnung der Icon-Varianten zu Stufen, Verhalten und Werte der neuen Gegner, Bossmusik ja oder nein, Marker bei Hexen/Behemoth/Minibossen/Elite, Level 2 und 3.
- Hauptmenü macht der Nutzer getrennt; Testmenü im alten Stil.
- Nicht von Claude: `.cache/` und die Ordner von Codex im ArtPack (`audio/`, `bosses/full_action_atlas_drafts_2026-11` u. a., `preview-tools/`) liegen unversioniert im Projekt; dort nichts überschreiben oder löschen.

## Bekannte Bugs / Risiken
- **GameMaker schreibt alte Fassungen zurück:** Ressourcen nur bei geschlossener IDE ändern. Nach diesem Auftrag beim Öffnen „Neu laden“ wählen, nicht speichern (rund 300 neue Sprites, Skript `forest_enemies`).
- Bilder zu einem Auftrag kommen im Chat nicht an: im Projektordner nach losen Bildern sehen. Das Sitzungsprotokoll von Codex darf nicht gelesen werden.
- Ein Reiter des Pausemenüs wird im Bild des Klicks gezeichnet, bevor sein Schritt lief: Zustand immer auch im Zeichencode anlegen.
- GML: `pi`, `depth`, `x`, `y`, `id` sind vergeben (auch nicht als `var`). Nach jeder Änderung `compile_check.py`.
- Python: Skripte mit vielen Anführungszeichen als Datei schreiben, nicht als Heredoc. `qa.py` mit umgeleiteter Ausgabe braucht `PYTHONIOENCODING=utf-8`.
