---
tags: [handoff, status]
updated: 2026-11-29
agent: Claude
---
# Übergabe (wird nach jeder Aufgabe überschrieben, max. ~40 Zeilen)

**Zuletzt dran:** Claude, 2026-11-29. Fünf Aufträge des Tages; der letzte: offener ArtPack-Kontext von Codex (astrale Hexen, Mireheart, Drachen-Effekte, dunklere Welt) und drei Entscheidungen des Nutzers (Level-Code aufräumen, alten Behemoth löschen, nur noch die neue Musik). **Alles lokal committet, nichts gepusht** (Vorgabe des Nutzers vom 28.11.).

## Stand
- **Spiel:** vier Klassen (Samurai als Größenmaßstab), nur Level 1 (Wald), große Talentknoten geben die Auto-Hits 1–6, Zone ab Minute 25, Drache ab Minute 30 ([[Talente]], [[Level & Welten]]).
- **Aufgeräumt (29.11.):** Laufzeitcode der entfernten Level (`level_world`, `ObjectLevelWorld`, `ObjectLevelProp`, Gegnerarten) und die alte Behemoth-Figur (72 Sprites) sind gelöscht.
- **Bosse:** Zwillingshexen als astrale Lichtkörper (112 Sprites, Umschalter `BV2_WITCH_ASTRAL`; die früheren Hexen bleiben im Projekt), Sumpfbehemoth nur noch als Mireheart mit Prankenbogen für den Stampfer, Drache unverändert und grün ([[Bosse]]).
- **Drachen-Effekte:** alle neun Fähigkeiten ohne Randlinien und Farbflächen; Flammensaum, Glutbett, Wirbelarme, Eruption, Void-Orbs und -Lanzen, Windklingen. Trefferflächen, Schaden und Zeiten unverändert ([[Telegraphs & Gefahrenflächen]]).
- **Welt:** dunkler und kontrastreicher, Effekte leuchten stärker, Licht um die Figur etwas weiter ([[Licht, Wetter & Effekte]]).
- **Musik:** nur noch Hauptthema und Variante ab Minute 25, durchgehend auch im Bosskampf; alte Musik entfernt, Titelbild spielt das Hauptthema ([[Audio]]).
- **Tests 29.11. (Endstand):** Regression 820, Feature 833, Boss 199, Level 39, Klassen 151, Sichtprüfung 30, Welt 93, Review 23, docs, anchors, static PASS (alle Suiten erzwungen neu gebaut). Aufnahmen aller neun Drachen-Fähigkeiten, der Hexen und des Mireheart gesichtet. Kein Spieltest in Echtzeit durch den Agenten; Musik nicht abgehört; `perf` und Simulationen NOT RUN.

## Platzhalter (Grafik ist Prototyp, die endgültige entsteht mit Codex)
- Drachen-Effekte: im Spiel gezeichnete Lagen nach den Konzepttafeln, kein Feinschliff. Astrale Hexen: harter Rand, Leuchten nur über eine additive Lage. Mireheart: doppelte Pixel.
- Samurai: Stehen, Treffer, Tod, Slide, Hechtsprung aus vorhandenen Posen. Ruinen aus Waldteilen. Nebel, Talentvorschau, Ring-Symbol gezeichnet.
- Alle neuen Zahlen (Hits 4–6, Nebel, Samurai, Ring, Radien des Mireheart) sind ungetestet.

## Offen (nur zur Information, nicht ungefragt abarbeiten)
- Fragen an den Nutzer in [[Roadmap & Vertical Slice]] 6: Marker bei Hexen, Behemoth und Minibossen; Geschosse aus dem ArtPack (Eislanze, Feuerprojektil, Sporensamen); alte Hexen löschen; Titelmusik; Größe des Mireheart; Bilder und Werte der Samurai; Musik abhören.
- Hauptmenü macht der Nutzer getrennt; Testmenü im alten Stil.
- Ältere Punkte: abgeschaltete 12 + 18 Fähigkeiten, alte Berichte, Waffenfortschritt, Ausweichstufen, Minibosse ohne eigene Figur, Werkzeuge der entfernten Level ([[Bugs & Ideen]]).
- Nicht von Claude: `.cache/` und die Ordner von Codex im ArtPack (`audio/`, `bosses/full_action_atlas_drafts_2026-11`, `mireheart_development_2026-11`, `quality_study_2026-11`, `witch_astral_forms_2026-11`, `preview-tools/`) liegen unversioniert im Projekt; dort nichts überschreiben oder löschen. Integrationsstand steht am Ende von `FirstGame_ArtPack/HANDOFF_TO_CLAUDE_AUDIO_AND_ART.md`.

## Bekannte Bugs / Risiken
- **GameMaker schreibt alte Fassungen zurück:** Ressourcen nur bei geschlossener IDE ändern. Nach diesem Auftrag beim Öffnen „Neu laden“ wählen, nicht speichern. Zeigt `git status` wieder `spr_boss_behemoth_*`, `mus_fg_boss`, `ObjectLevelWorld` oder `spr_lv_*`, mit `git checkout -- .` und `git clean -fd sprites sounds objects scripts rooms` zurücksetzen.
- Ein Reiter des Pausemenüs wird im Bild des Klicks gezeichnet, bevor sein Schritt lief: Zustand immer auch im Zeichencode anlegen.
- GML: `pi`, `depth`, `x`, `y`, `id` sind vergeben (auch nicht als `var`). Nach jeder Änderung `compile_check.py`.
- Python: Skripte mit vielen Anführungszeichen als Datei schreiben, nicht als Heredoc. `qa.py` mit umgeleiteter Ausgabe braucht `PYTHONIOENCODING=utf-8`.
