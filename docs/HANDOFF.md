---
tags: [handoff, status]
updated: 2026-12-17
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 17.12.2026** · Testraum mit Liste aller 120 Fähigkeiten auf `entwicklung`, kein Push. Codex arbeitet an K68 weiter (unten).

## K68 · 120 Spielerfähigkeiten
- Der Folgeauftrag des Nutzers erweitert die Dreierprobe auf alle 80 aktiven und 40 passiven Fähigkeiten ohne Zwischenstopp. Die Effekte sind direkt eingebunden. Für Claude ist kein separater Einbau nötig.
- Alle 15 Formen einschließlich der älteren Elementfassungen nutzen 24 Blender-Körper, eine kachelbare Textur und `sh_skill3d`. Keine Änderung an Trefferflächen, Schaden, Abklingzeiten oder Klassenwerten. → [[Zauber & Passiva]], [[Effekt-Bestand]].
- `skillbook` prüft die tatsächlichen Zeichenaufrufe und nimmt sechs Ausgaben à 20 Bilder auf. `skill3d` zeigt den Ablauf von Lunte, Eisblume und Blitzschere. → [[Tests & QA]].
- Letzte Gesamtaufnahme PASS mit 120 unterschiedlichen IDs, 120 Bildern und keinem Laufzeitfehler. Stufe 3 PASS nach Wiederholung von `anchors`. Lasttest bei 150 Gegnern FAIL in beiden Szenarien, siehe [[Bugs & Ideen]] K68.
- Sichtung durch den Nutzer offen, einschließlich Überlagerungen durch Lebensbalken und Trefferzahlen. → [[Bugs & Ideen]] K68.
- Tests nur nacheinander starten. Unter paralleler Last hat der PC zweimal neu gestartet.

## Testraum: Liste aller 120 Fähigkeiten (17.12.)
- Links im Testraum alle 120 Fähigkeiten mit Codex' Bildnummern 001–120, Symbol und Name. Klick legt auf Platz 1, Ziehen auf Platz 1–3; Rang 1–9 und A/B für den gewählten Platz, „Plätze leeren“, Taste L blendet aus ([[Boss-Testmodus]] „Testraum“). Die Spalte „Fähigkeiten“ im Testmenü (P) ist weg. Nicht abgenommen.
- Tests: in einer sauberen Kopie ohne Codex' offene Änderungen Kompilieren PASS; Stufe 2 (Plan des Runners: docs, effects, anchors, regression 628, feature 1532 mit 17 neuen Prüfungen zur Liste) PASS, im ersten Lauf und nach den Bildkorrekturen; Prüfer `qa` ohne Fehler; `visual-qa` an zwei Aufnahmen (Punkte der Kopfzeile zu hoch, Ziele beim Ziehen zu schwach), beides behoben.
- Offen: [[Bugs & Ideen]] „Testraum-Liste“.

## Fähigkeiten gemessen angeglichen (16.12.)
- Nutzer: alle Zauber mit Bots messen, etwa gleich stark, Nutzen kostet Schaden, kurze Abklingzeiten ([[Progression & Builds]] „Gleich stark“, [[DECISIONS]]); Messszene [[Tests & QA]] „Messung der Fähigkeiten“, Faktoren in `tests/tools/spell_balance.json`. Ergebnis und Tests: [[LOG]] 16.12.
- Offen: [[Bugs & Ideen]] „Messung der Fähigkeiten“ (zu schwache Fähigkeiten trotz ×6, Schilde in der Horde, Riposte, Felskugel, Feuerball-Durchschlag von Codex ungemessen, Anteil der Auto-Hits).

## Talentnetz (Teil 3, 15.12.)
- Je Klasse ein Netz wie in Path of Exile 2; Regeln: [[Talente]] „Talentnetz“, Soll: [[Progression & Builds]] „Talentbaum“, Ergebnis: [[Roadmap & Vertical Slice]] K69. Lage und Linien erzeugt `tests/tools/ui/talent_net.py`. Nicht abgenommen; offene Befunde in [[Bugs & Ideen]] „Talentnetz“.

## Reaktionen und Fähigkeiten nach dem Spieltest (15.12.)
- Reaktionen sind eine Grundmechanik: Ein Zauber auf dem Zustand eines anderen Elements zündet die Reaktion des Paars, je Gegner höchstens alle 1,5 s ([[Progression & Builds]], [[Zauber & Passiva]]). Fähigkeiten nach dem Spieltest: kürzere Abklingzeiten, Flächen auf Rang 9 etwa ein halbes Bild, Kette, Welle und Fächer reichen weiter (`TUNE` im Katalog-Bauer); seit 16.12. ist der Schaden gemessen (oben).

## K67 und Gegner (15.12.)
- Jedes Level zeichnet in 1920×1080; nicht abgenommen ([[Bugs & Ideen]] K67). Ferne Gegner rechnen jedes zweite Bild ([[Gegner & Spawns]]). `rare_salvo` ist FAIL (Wald 38,3 ms, Grenze 33,4 ms).

## Offen (Information)
- Leistung: `rare_salvo` über der Grenze; größter Hebel bleibt YYC (laut Nutzer später), danach die Gegner im Bild ([[Bugs & Ideen]] K61).
- Abnahme durch den Nutzer: Testraum-Liste (Kommentare per Sprache im Chat), Talentnetz. Boss-Attacken werden 3D, in einem eigenen Auftrag ([[Boss-Design]] E3). Hörprobe der Waldmusik steht aus (`FirstGame_ArtPack/audio/level1_music_concept_2026-11/`, unversioniert; löschen nur nach Rückfrage).
- Fremde Änderungen bleiben erhalten: Projektdatei (IDE-Sortierung), Spawner, Berichte, `QA/data`, Codex' offene K68-Arbeit.
- GameMaker-IDE: Nach dem Öffnen bei geänderten Dateien „Neu laden“ wählen.
