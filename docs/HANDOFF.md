---
tags: [handoff, status]
updated: 2026-12-12
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 12.12.2026** · K62 „Fähigkeiten“: Der Nutzer hat aus den Konzeptbögen gewählt; die Auswahl ist eingetragen, der Bauplan ist vorgelegt. **Nichts davon ist gebaut.**

## Als Nächstes (entscheidet der Nutzer)
- **OK zum Bauplan** ([[Formen & Elemente]] 7, neun Vorschläge) und **Strahl + Blitz wählen** (A Donnerlanze, B Lichtbogen, C Blitzschneise; Empfehlung C). Danach Bau in einer neuen Sitzung, ein Paket je Form, zuerst Fläche und Nova.
- **Erster Schritt des Baus:** Auftrag an Codex für 13 Figuren schreiben (Beschwörung und Begleiter), damit Codex parallel zeichnen kann.
- **Code aufräumen (später, Nutzer 12.12.):** nur tote Funktionen und Ressourcen; nach dem Bau von K62.
- **Drache im Spiel ansehen** (17 Attacken als 3D-Körper, nicht abgenommen) und **Spieltest** K56–K61.

## Stand
- **Auswahl (Nutzer 12.12.):** 120 Fähigkeiten (15 Formen × ohne Element und sieben Elemente). 17 gebaute bleiben, 102 sind neu gewählt, eine Zeile ist offen. Tabellen mit Namen und Beschreibung: [[Formen & Elemente]] 3 und 4; maschinenlesbar `tests/tools/art/ability_concepts/choice.py`.
- **Ersetzt werden beim Bau:** Glutspur → Flächenbrand, Sturmtotem → Donnerluchs, Seelenernte → Nachtraben, Bebenschritt entfällt ganz (Welle + Erde = Lawine, Schritt + Erde = Felskugel). Hirschgeist, Moosgolem und Lichtfee bleiben Begleiter.
- **Zusätze des Nutzers:** Fläche + Feuer „etwas anderes als Glutspur, du entscheidest“: Entwurf **Flächenbrand** (wer im Feuer stirbt, lässt ein neues, kleineres Feuer zurück; Bild auf Bogen 07, Begründung in [[DECISIONS]]). **Sandwurm** macht Schaden rundum (Bogen 10 angepasst).
- **Bauplan, Kernpunkte:** ein Paket je Form mit eigenem Commit; das gewählte Bild ist die Vorlage; erste Werte im Rahmen der Form von heute; jede Fähigkeit setzt den Zustand ihres Elements, die gemeinsamen Zusatzwirkungen (`fm_el_hit`) entfallen für neue Fähigkeiten; zunächst keine Wahlränge; je Form ein Skript `scripts/form_<key>`; die vier ersetzten Fähigkeiten werden gelöscht.
- **Grundsatz K62:** Jede Form und jede Kombination ist eine eigenständige Fähigkeit mit Fantasienamen; das Element behält sein Thema, tut aber in jeder Form etwas deutlich anderes ([[Formen & Elemente]] 1).
- **Spiel unverändert:** kein GML, keine Werte geändert (Drache 3D, K57–K61 wie am 12.12. vormittags).

## Tests (12.12.)
- **Dieser Auftrag:** docs PASS. Build-Suiten NOT RUN (nur Werkzeug, Bilder, Doku).
- **Davor am selben Tag, Stufe 3:** docs, effects, anchors, static PASS; regression 628, feature 1303, boss 287, level 46, visual 30, world 169 PASS.
- **perf, Simulationen:** NOT RUN.

## Offen (Information)
- **K62:** OK zum Plan, Strahl + Blitz, die sechs fehlenden Reaktionen (nicht Teil des Baus), Wahlränge der neuen Fähigkeiten ([[Bugs & Ideen]] 64).
- **Drache 3D:** nicht abgenommen; Befunde der `visual-qa` vom 12.12. in [[Bugs & Ideen]].
- **Welt 3D:** weicher dunkler Streifen jenseits des Südrands, Ursache offen.
- **Wartet auf Codex:** 13 Figuren von K62 (Auftrag noch nicht geschrieben), Samurai-Combos, Symbole der Reaktionen, Morgenstern, Gegner des Versunkenen Tempels, Waldböden.
- **GameMaker:** Beim Öffnen „Neu laden“ wählen. `ObjectSpawner/Step_0.gml` und die IDE-Sortierung in `FirstGame.yyp` bleiben uncommittet. Kein Push.
