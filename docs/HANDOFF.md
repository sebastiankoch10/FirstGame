---
tags: [handoff, status]
updated: 2026-12-16
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 16.12.2026** · Reaktionen als Grundmechanik und Balancing der Fähigkeiten auf `entwicklung`, kein Push. Codex arbeitet an K68 weiter (unten).

## K68 · 120 Spielerfähigkeiten
- Der Folgeauftrag des Nutzers erweitert die Dreierprobe auf alle 80 aktiven und 40 passiven Fähigkeiten ohne Zwischenstopp. Die Effekte sind direkt eingebunden. Für Claude ist kein separater Einbau nötig.
- Alle 15 Formen einschließlich der älteren Elementfassungen nutzen 24 Blender-Körper, eine kachelbare Textur und `sh_skill3d`. Keine Änderung an Trefferflächen, Schaden, Abklingzeiten oder Klassenwerten. → [[Zauber & Passiva]], [[Effekt-Bestand]].
- `skillbook` prüft die tatsächlichen Zeichenaufrufe und nimmt sechs Ausgaben à 20 Bilder auf. `skill3d` zeigt den Ablauf von Lunte, Eisblume und Blitzschere. → [[Tests & QA]].
- Letzte Gesamtaufnahme PASS mit 120 unterschiedlichen IDs, 120 Bildern und keinem Laufzeitfehler. Stufe 3 PASS nach Wiederholung von `anchors`. Lasttest bei 150 Gegnern FAIL in beiden Szenarien, siehe [[Bugs & Ideen]] K68.
- Sichtung durch den Nutzer offen, einschließlich Überlagerungen durch Lebensbalken und Trefferzahlen. → [[Bugs & Ideen]] K68.
- Tests nur nacheinander starten. Unter paralleler Last hat der PC zweimal neu gestartet.

## Talentnetz (Teil 3, 15.12.)
- Je Klasse ein Netz wie in Path of Exile 2: ein Talentpunkt je Knoten, lernbar am Kompass oder neben einem erlernten Knoten, große Knoten in fester Reihenfolge, verlernen nur ohne abgeschnittene Knoten. Die großen Knoten kosten auf dem günstigsten Weg so viele Klassenpunkte wie vorher (3, 8, 11, 15). Alte Spielstände bekommen ihre Talentpunkte einmal zurück (Meldung im Spiel); gekaufte Elementversionen bleiben.
- Lage und Linien: `tests/tools/ui/talent_net.py` erzeugt `scripts/talent_net_data` (`--check` läuft in der Suite `docs`, `--preview DIR` malt je Klasse ein Bild). Regeln: [[Talente]] „Talentnetz“; Soll: [[Progression & Builds]] „Talentbaum“; Plan und Ergebnis: [[Roadmap & Vertical Slice]] K69.
- Tests: in einer sauberen Kopie ohne Codex' Änderungen Kompilieren und Stufe 2 PASS (docs, effects, anchors, static, regression 628, feature 1508, level 46, review 23); boss, visual, world NOT RUN (nicht im Plan der Stufe 2). Aufnahme des Talentreiters aller Klassen mit `visual-qa` geprüft: Klassenname und Beschriftungen wurden von Knoten und Linien gekreuzt (behoben, Schilder); offene Befunde in [[Bugs & Ideen]] „Talentnetz“. Nicht abgenommen: Lage und Linien sind eine erste Fassung des Agenten.

## Reaktionen und Fähigkeiten nach dem Spieltest (15.12.)
- Reaktionen sind eine Grundmechanik (Nutzer): Ein Zauber auf dem Zustand eines anderen Elements zündet die Reaktion des Paars, je Gegner höchstens alle 1,5 s; der Combo-Hit mit Element zündet weiter ([[Progression & Builds]], [[Zauber & Passiva]]). Die Meldung „alle Talentpunkte erstattet“ bleibt jetzt stehen; Samurai und Schwertmeister in Spielstand 1 haben seit dem Netz keinen Knoten erlernt.
- Balancing der Fähigkeiten (Nutzer, Gegner unverändert): Abklingzeiten meist halbiert, einmalige Treffer ×1,5, Flächen auf Rang 9 etwa ein halbes Bild, Kette, Welle und Fächer reichen weiter, Bosse nehmen je Sekunde so viel wie vorher (`TUNE` im Katalog-Bauer, [[Progression & Builds]]). Erste Werte, nicht gemessen; offen in [[Bugs & Ideen]].
- Tests: Reaktionen in einer sauberen Kopie ohne Codex' offene Änderungen Kompilieren PASS; Stufe 3: docs, effects, anchors, static, regression 628, feature 1517, level 46, world 175 PASS; boss erst FAIL (Hydra-Saal: eine wartende Reaktion traf die Hydra von außen, der Test leert sie jetzt), Wiederholung PASS 423; Prüfer `qa` ohne Fehler; Balancing in einer sauberen Kopie ohne Codex' offene Änderungen Kompilieren PASS; Stufe 2 (Plan des Runners): docs, effects, anchors, regression 628 PASS, feature erst FAIL (13 Regelprüfungen der Formen standen auf festen Abständen der alten Werte), mit `ft_own_pin` PASS 1517; Prüfer `qa` ohne Fehler.

## Fenster je Auto-Hit (Teil 1) und Gegner (Teil 2), 15.12.
- Shift auf Auto-Hit 7, 8 oder 9 erklärt genau diesen Hit ([[Talente]]); feature PASS (1512, zweiter Lauf). `ObjectMonster` legt seine Felder in Create an, außerhalb der Zeichenfläche rechnet ein einfacher Läufer jedes zweite Bild mit doppeltem Schritt ([[Gegner & Spawns]]): 0,2–0,5 ms je Bild bei 190 Gegnern, kleiner als die Laufschwankung, `rare_salvo` bleibt FAIL; Stufe 3 PASS.

## K67: Stand
- Jedes Level zeichnet in 1920×1080, der Laubpavian ist die Horde des Tempels, Hofbosse, Fundstücke und Lichtpunkte sind gemalt. Nicht abgenommen; die Paviane wirken weicher als die Pixelfiguren ([[Bugs & Ideen]] K67). `rare_salvo` ist FAIL (Wald 38,3 ms, Grenze 33,4 ms; vor K67 38,8 ms). Details: [[Roadmap & Vertical Slice]] K67.

## Offen (Information)
- Leistung: `rare_salvo` über der Grenze; größter Hebel bleibt YYC (laut Nutzer später), danach die Gegner im Bild ([[Bugs & Ideen]] K61).
- Talentnetz: Abnahme durch den Nutzer. „Fortschritt zu schnell“ ([[Bugs & Ideen]] 7) löst das Netz nicht. `req` in `talent_definitions` wird nicht mehr gelesen.
- Boss-Attacken werden 3D, in einem eigenen Auftrag ([[Boss-Design]] E3).
- Die Hörprobe der Waldmusik steht aus. Unversioniert liegt `FirstGame_ArtPack/audio/level1_music_concept_2026-11/`; löschen nur nach Rückfrage.
- Fremde Änderungen bleiben erhalten: Projektdatei (IDE-Sortierung), Spawner, Berichte, `QA/data`.
- GameMaker-IDE: Nach dem Öffnen bei geänderten Dateien „Neu laden“ wählen. Neu sind unter anderem `form_skill3d` und `sh_skill3d`.
