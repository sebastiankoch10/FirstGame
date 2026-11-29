---
tags: [handoff, status]
updated: 2026-11-29
agent: Claude
---
# Übergabe (wird nach jeder Aufgabe überschrieben, max. ~40 Zeilen)

**Zuletzt dran:** Claude, 2026-11-29. Auftrag: „Alles, was Codex gemacht hat, integrieren; die alten Charaktere entfernen.“ Davor am 28.11. drei Aufträge (Gameplay-Überarbeitung Ü1–Ü9, Spieltest S1–S11, Spielgefühl/Aufräumen A1–C3). **Alles lokal committet, nichts gepusht** (Vorgabe des Nutzers vom 28.11.).

## Stand
- **Spielfiguren (29.11.):** die Entwürfe von Codex mit allen 15 Zuständen (Arkanistin 16) in acht Richtungen, fünf gezeichnet, drei gespiegelt; Sprites `spr_fg_<swordsman|mage|ranger>_<zustand>_<richtung>` ([[Charaktergrafik]]).
  - Import `tests/tools/characters/import_character_models.py` gleicht die Lieferung aus: Maßstab je Bild (Codex hatte jedes Bild einzeln auf die Zelle vergrößert), Standhöhe 80 px, eine Palette, Kopf-Ausrichtung der aufrechten Zustände.
  - Entfernt: alte Figuren `*v3`, Vorschau `*v4`, Ausrüstungsebenen `spr_eqv_*` mit `equipment_visual(_data)` und `equipment_attach_data`, Modellwahl „Alt / Neu“, Waffenleuchten, Haar-/Umhangfedern, Werkzeuge der alten Figurenpipeline. Item-Icons heißen `spr_item_icons_<actor>`. Sprites 1187 → 920.
  - Schwertmeister nutzt jetzt wie die anderen die Laufanimation und das weiche Drehen.
- **Sonst unverändert:** Stand der drei Aufträge vom 28.11. (6 + 6 Fähigkeiten automatisch, keine Trefferhöhen, feste Bosse im Wald, Pausemenü mit Reitern, keine Waffenstufen, HUD mittig unten).
- **Tests 29.11.:** Regression 820 und Klassen 151 (Altmodus), Feature 543, Boss 199, Level 201, Welt 89, Review 23, Sichtprüfung 23 (neu gefasst), docs, anchors, static PASS; Sichtprüfung, Feature und Klassen nach dem letzten Neuimport erneut PASS. Kein Spieltest in Echtzeit durch den Agenten; `perf` und Simulationen NOT RUN.

## Offen (nur zur Information, nicht ungefragt abarbeiten)
- **Ausweichstufen** von Codex (Rückschritt, Phasendash, Phasenlauf) nur im ArtPack; Mechanik entscheidet der Nutzer ([[Roadmap & Vertical Slice]] 6, „Offene Fragen“).
- **Figuren künstlerisch nicht abgenommen.** Bekannt: Ausweichen, Hechtsprung, Slide und Tod behalten die Seitenlage von Codex (kann leicht springen); kein Waffenleuchten bis zu Griffpunkten für die neuen Figuren (Roadmap 13).
- **Entscheidungen des Nutzers** (Roadmap 6): abgeschaltete 12 + 18 Fähigkeiten behalten oder löschen; alte Berichte im Projektordner; Waffenfortschritt neu; Karte „Build vollständig“; Fähigkeiten der Bosse bei fester Reihenfolge, Berührung im Sprung, Ruckeln am Run-Start, Titelmenü und Level-up-Auswahl im neuen Stil.
- **Balancing (Ü10):** alle Zahlen der Aufträge vom 28.11. sind ungetestete Designwerte.
- **Bosse:** eigener Auftrag des Nutzers steht aus. Neuer, nicht von Claude stammender Ordner `FirstGame_ArtPack/bosses/review_concepts_2026-11/` liegt unversioniert im Projekt (nicht angefasst).

## Bekannte Bugs / Risiken
- **GameMaker schreibt alte Fassungen zurück:** Ressourcen nur bei geschlossener IDE entfernen oder umbenennen (`resources.py`). Nach diesem Auftrag beim Öffnen „Neu laden“ wählen, nicht speichern. Zeigt `git status` alte Figuren- oder `spr_eqv_*`-Ordner, mit `git checkout -- .` und `git clean -fd sprites objects` zurücksetzen.
- GML: Instanz-IDs sind Referenzen (`id mod 6` bricht ab); `pi` und `depth` sind vergeben; ein `//` in einer Einzeilen-Anweisung schluckt den Rest. Nach jeder Änderung `compile_check.py`.
- Bash-Heredocs mit Apostrophen oder doppelten Rückstrichen im Python-Text gehen kaputt: solche Skripte als Datei schreiben. `qa.py` mit umgeleiteter Ausgabe braucht `PYTHONIOENCODING=utf-8`. `record_scene` nie parallel starten.
