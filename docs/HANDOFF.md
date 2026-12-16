---
tags: [handoff, status]
updated: 2026-12-16
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 16.12.2026** · Fähigkeiten gemessen angeglichen auf `entwicklung`, kein Push. Codex arbeitet an K68 weiter (unten).

## K68 · 120 Spielerfähigkeiten
- Der Folgeauftrag des Nutzers erweitert die Dreierprobe auf alle 80 aktiven und 40 passiven Fähigkeiten ohne Zwischenstopp. Die Effekte sind direkt eingebunden. Für Claude ist kein separater Einbau nötig.
- Alle 15 Formen einschließlich der älteren Elementfassungen nutzen 24 Blender-Körper, eine kachelbare Textur und `sh_skill3d`. Keine Änderung an Trefferflächen, Schaden, Abklingzeiten oder Klassenwerten. → [[Zauber & Passiva]], [[Effekt-Bestand]].
- `skillbook` prüft die tatsächlichen Zeichenaufrufe und nimmt sechs Ausgaben à 20 Bilder auf. `skill3d` zeigt den Ablauf von Lunte, Eisblume und Blitzschere. → [[Tests & QA]].
- Letzte Gesamtaufnahme PASS mit 120 unterschiedlichen IDs, 120 Bildern und keinem Laufzeitfehler. Stufe 3 PASS nach Wiederholung von `anchors`. Lasttest bei 150 Gegnern FAIL in beiden Szenarien, siehe [[Bugs & Ideen]] K68.
- Sichtung durch den Nutzer offen, einschließlich Überlagerungen durch Lebensbalken und Trefferzahlen. → [[Bugs & Ideen]] K68.
- Tests nur nacheinander starten. Unter paralleler Last hat der PC zweimal neu gestartet.

## Fähigkeiten gemessen angeglichen (16.12.)
- Nutzer: alle Zauber mit Bots messen, etwa gleich stark, Nutzen kostet Schaden, kurze Abklingzeiten ([[Progression & Builds]] „Gleich stark“, [[DECISIONS]]). Messszene je Fähigkeit: [[Tests & QA]] „Messung der Fähigkeiten“; Faktoren in `tests/tools/spell_balance.json`.
- Letzte Runde: Rang 1 58 von 80 aktiven zwischen 0,8 und 1,25 des Bezugs (vorher 20), Rang 9 59 im Band oder gesättigt (vorher 12); Passive 24 von 60 im Band ihrer Form (vorher 14). Die stärksten blieben gleich stark, Bosse nehmen je Sekunde so viel wie vorher, Abklingzeiten 1–3 s, Wesen dauerhaft.
- Gegenprobe mit Spielstand-Bots (Level 1, gleiche Startwerte, alt gegen neu): normale Bots sterben in beiden Ständen in Level 1 am Beschuss; unverwundbare kommen mit den neuen Werten weiter (Minute 30 Stufe 36–49 statt 34–44, 3 statt 2 Siege), der größte Anteil einer einzelnen Fähigkeit am Schaden sinkt von 36–46 % auf 17–24 %.
- Tests: in einer sauberen Kopie ohne Codex' offene Änderungen Kompilieren PASS; Stufe 2 (Plan des Runners) erst docs FAIL (Kunstpfad in den neuen Werkzeugen, jetzt über `art_paths`) und feature FAIL (Bosstest ohne `hi_k`, acht Regelprüfungen der Passiven mit `pv_k`), danach docs, effects, anchors, regression 628, feature 1518 PASS; zusätzlich boss 423 PASS; Prüfer `qa` ohne Fehler. Messung: fünf Runden der aktiven, drei der passiven; Gegenprobe 2×24 normale und 2×8 unverwundbare Spielstand-Läufe.
- Offen: [[Bugs & Ideen]] „Messung der Fähigkeiten“ (zu schwache Fähigkeiten trotz ×6, Schilde in der Horde, Riposte, Felskugel, Feuerball-Durchschlag von Codex ungemessen, Anteil der Auto-Hits).

## Talentnetz (Teil 3, 15.12.)
- Je Klasse ein Netz wie in Path of Exile 2; Regeln: [[Talente]] „Talentnetz“, Soll: [[Progression & Builds]] „Talentbaum“, Ergebnis: [[Roadmap & Vertical Slice]] K69. Lage und Linien erzeugt `tests/tools/ui/talent_net.py`. Nicht abgenommen; offene Befunde in [[Bugs & Ideen]] „Talentnetz“.

## Reaktionen und Fähigkeiten nach dem Spieltest (15.12.)
- Reaktionen sind eine Grundmechanik: Ein Zauber auf dem Zustand eines anderen Elements zündet die Reaktion des Paars, je Gegner höchstens alle 1,5 s ([[Progression & Builds]], [[Zauber & Passiva]]). Fähigkeiten nach dem Spieltest: kürzere Abklingzeiten, Flächen auf Rang 9 etwa ein halbes Bild, Kette, Welle und Fächer reichen weiter (`TUNE` im Katalog-Bauer); seit 16.12. ist der Schaden gemessen (oben).

## K67 und Gegner (15.12.)
- Jedes Level zeichnet in 1920×1080; nicht abgenommen ([[Bugs & Ideen]] K67). Ferne Gegner rechnen jedes zweite Bild ([[Gegner & Spawns]]). `rare_salvo` ist FAIL (Wald 38,3 ms, Grenze 33,4 ms).

## Offen (Information)
- Nächster Auftrag des Nutzers: Testraum mit Liste aller 120 Fähigkeiten. Plan liegt dem Nutzer vor; gebaut wird erst nach „Balancing ist committet, jetzt bauen“.
- Leistung: `rare_salvo` über der Grenze; größter Hebel bleibt YYC (laut Nutzer später), danach die Gegner im Bild ([[Bugs & Ideen]] K61).
- Talentnetz: Abnahme durch den Nutzer. Boss-Attacken werden 3D, in einem eigenen Auftrag ([[Boss-Design]] E3). Hörprobe der Waldmusik steht aus (`FirstGame_ArtPack/audio/level1_music_concept_2026-11/`, unversioniert; löschen nur nach Rückfrage).
- Fremde Änderungen bleiben erhalten: Projektdatei (IDE-Sortierung), Spawner, Berichte, `QA/data`, Codex' offene K68-Arbeit.
- GameMaker-IDE: Nach dem Öffnen bei geänderten Dateien „Neu laden“ wählen.
