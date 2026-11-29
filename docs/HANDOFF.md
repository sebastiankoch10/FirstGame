---
tags: [handoff, status]
updated: 2026-11-29
agent: Claude
---
# Übergabe (wird nach jeder Aufgabe überschrieben, max. ~40 Zeilen)

**Zuletzt dran:** Claude, 2026-11-29. Vier Aufträge des Tages: Spielerfiguren von Codex, Boss-Figuren, Menü von Codex, und nach dem Spieltest des Nutzers der große Umbau unten. **Alles lokal committet, nichts gepusht** (Vorgabe des Nutzers vom 28.11.).

## Stand (vierter Auftrag, 29.11.)
- **Talente:** kleine Knoten nur Werte; zwei große Knoten je Klasse geben die Auto-Hits (Hit 1 frei, Hit 2–3, dann 4–6 mit Schleife 4-5-6; Schaden setzt auf 1 zurück) und tragen als einzige ein Element ([[Talente]], [[Klassen & Startwaffen]]). Zauber ohne Elemente.
- **Wald ab Minute 25:** Zone schließt sofort in 55 s, Nebel statt Dornen, Hinweis mit Restzeit und Entfernung, Miniboss wartet im Tempelhof, Drache ab Minute 30 ([[Level & Welten]]).
- **Nur noch Level 1.** Sumpf und Aschenfrost samt 391 Sprites entfernt.
- **Vierte Klasse Samurai** (75 Sprites, Nodachi) und **Mireheart als Sumpfbehemoth** (72 Sprites, Umschalter `BV2_BEHEMOTH_FIGURE`), **Musik Level 1** mit Variante ab Minute 25 ([[Charaktergrafik]], [[Bosse]], [[Audio]]).
- **Oberfläche:** HUD mit Passiven über Aktiven, Level-up-Wahl im Menüstil, Testhilfen im Reiter Optionen, Ring als siebter Platz, alte Gegenstandsbilder weg ([[UI, HUD & Menüs]], [[Ausrüstung]]).
- **Absturz behoben:** Klick auf den Reiter „Zauber“.
- **Tests 29.11.:** Feature 833, Regression 820, Boss 199, Level 40, Klassen 151, Sichtprüfung 30, Welt 93, Review 23, docs, anchors, static PASS; Klick-Test über alle Reiter (35.598 und 12.146 Klicks) ohne Fehler. Kein Spieltest in Echtzeit durch den Agenten; Musik nicht abgehört; `perf` und Simulationen NOT RUN.

## Platzhalter (Grafik ist Prototyp, die endgültige entsteht mit Codex)
- Samurai: Stehen, Treffer, Tod, Slide, Hechtsprung aus vorhandenen Posen. Mireheart: doppelte Pixel, Bogen „maul_attack“ ungenutzt. Ruinen aus Waldteilen. Nebel, Talentvorschau, Ring-Symbol gezeichnet bzw. aus dem Icon-Werkzeug.
- Alle neuen Zahlen (Hits 4–6, Nebel, Samurai, Ring, Radien des Mireheart) sind ungetestet.

## Offen (nur zur Information, nicht ungefragt abarbeiten)
- Fragen an den Nutzer in [[Roadmap & Vertical Slice]] 6: Laufzeitcode der entfernten Level aufräumen, alten Behemoth löschen, Größe des Mireheart, Bilder und Werte der Samurai, Hexen-Studien, Musik abhören, Talentvorschau, Fundorte.
- Hauptmenü macht der Nutzer getrennt; Testmenü im alten Stil.
- Ältere Punkte: abgeschaltete 12 + 18 Fähigkeiten, alte Berichte, Waffenfortschritt, Karte „Build vollständig“, Ausweichstufen, Minibosse ohne eigene Figur ([[Bugs & Ideen]]).
- Nicht von Claude: `.cache/`, weitere Ordner von Codex im ArtPack (`bosses/quality_study`, `witch_astral_forms`, `mireheart_development`, `full_action_atlas_drafts`) liegen unversioniert im Projekt.

## Bekannte Bugs / Risiken
- **GameMaker schreibt alte Fassungen zurück:** Ressourcen nur bei geschlossener IDE ändern. Nach diesem Auftrag beim Öffnen „Neu laden“ wählen, nicht speichern. Zeigt `git status` wieder `spr_lv_*`, `RoomSwamp`, `spell_spec` oder `spr_item_icons_*`, mit `git checkout -- .` und `git clean -fd sprites rooms scripts` zurücksetzen.
- Ein Reiter des Pausemenüs wird im Bild des Klicks gezeichnet, bevor sein Schritt lief: Zustand immer auch im Zeichencode anlegen.
- GML: `pi`, `depth`, `x`, `y`, `id` sind vergeben (auch nicht als `var`). Nach jeder Änderung `compile_check.py`.
- Python: Skripte mit vielen Anführungszeichen als Datei schreiben, nicht als Heredoc. `qa.py` mit umgeleiteter Ausgabe braucht `PYTHONIOENCODING=utf-8`.
