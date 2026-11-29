---
tags: [handoff, status]
updated: 2026-11-29
agent: Claude
---
# Übergabe (wird nach jeder Aufgabe überschrieben, max. ~40 Zeilen)

**Zuletzt dran:** Claude, 2026-11-29. Zwei Aufträge des Tages: (1) Spielerfiguren von Codex eingebaut, alte entfernt; (2) Boss-Figuren von Codex eingebaut, alte entfernt, Drache grün. Davor am 28.11. Ü1–Ü9, S1–S11, A1–C3. **Alles lokal committet, nichts gepusht** (Vorgabe des Nutzers vom 28.11.).

## Stand
- **Spielfiguren:** Entwürfe von Codex, alle Zustände in acht Richtungen (fünf gezeichnet, drei gespiegelt), Standhöhe 80 px ([[Charaktergrafik]]). Alte Figuren, Vorschau und Ausrüstungsebenen entfernt.
- **Bosse ([[Bosse]]):**
  - Feuerhexe, Eishexe, Sumpfbehemoth: Figuren von Codex in acht gezeichneten Richtungen, dem Spieler zugewandt; 184 Sprites `spr_boss_*`, Import `tests/tools/bosses/import_boss_models.py` (gleicht den Maßstab der Rohatlanten an). Alte Körper `spr_bv2_*`/`spr_bv2b_*` und ihr Rig entfernt; Angriffseffekte bleiben.
  - Behemoth in ganzen Pixeln verdoppelt (Lieferung etwa 170 px, Spielgröße 340 px, Trefferflächen unverändert).
  - Drache: Modell aus Teilen unverändert, grün nach Codex' Variante (`recolor_dragon.py`, im Teile-Bau eingehängt).
  - Minibosse: weiter Golem-Zwischengrafik (Nutzerentscheidung).
- **Tests 29.11. (nach dem Boss-Umbau):** Regression 820, Klassen 151 (beide Altmodus), Feature 543, Boss 199, Level 201, Welt 89, Review 23, Sichtprüfung 23, docs, anchors, static PASS. Boss-Aufnahmen (Hexen, Behemoth) gesichtet. Kein Spieltest in Echtzeit durch den Agenten; `perf` und Simulationen NOT RUN.

## Offen (nur zur Information, nicht ungefragt abarbeiten)
- **Boss-Figuren:** Behemoth gröber als die Welt (2 × 2 Pixel); einzelne Richtungen weichen bis etwa 8 % in der Größe ab; Effekte teils in die Körper gemalt; Minibosse ohne eigene Figur ([[Roadmap & Vertical Slice]] 6, [[Bugs & Ideen]]).
- **Spielfiguren:** Ausweichstufen nur im ArtPack (Mechanik offen); kein Waffenleuchten bis zu Griffpunkten für die neuen Figuren; Seitenlage von Ausweichen, Hechtsprung, Slide, Tod von Codex. Künstlerische Abnahme durch den Nutzer.
- **Entscheidungen des Nutzers** (Roadmap 6): abgeschaltete 12 + 18 Fähigkeiten; alte Berichte; Waffenfortschritt; Karte „Build vollständig“; Fähigkeiten der Bosse bei fester Reihenfolge, Berührung im Sprung, Ruckeln am Run-Start, Titelmenü und Level-up-Auswahl im neuen Stil.
- **Balancing (Ü10):** alle Zahlen der Aufträge vom 28.11. sind ungetestete Designwerte.

## Bekannte Bugs / Risiken
- **GameMaker schreibt alte Fassungen zurück:** Ressourcen nur bei geschlossener IDE entfernen oder umbenennen (`resources.py`). Nach diesen Aufträgen beim Öffnen „Neu laden“ wählen, nicht speichern. Zeigt `git status` alte `spr_bv2b_*`-, `*v3`- oder `spr_eqv_*`-Ordner, mit `git checkout -- .` und `git clean -fd sprites objects` zurücksetzen.
- GML: Instanz-IDs sind Referenzen; `pi`, `depth`, `x`, `y` sind vergeben (auch nicht als `var` in Testcode); ein `//` in einer Einzeilen-Anweisung schluckt den Rest. Nach jeder Änderung `compile_check.py`.
- Python in Heredocs: `\1` in normalen Zeichenketten wird zum Steuerzeichen; solche Skripte als Datei schreiben. `qa.py` mit umgeleiteter Ausgabe braucht `PYTHONIOENCODING=utf-8`. `record_scene` nie parallel starten.
