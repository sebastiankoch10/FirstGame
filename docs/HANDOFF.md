---
tags: [handoff, status]
updated: 2026-12-12
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 12.12.2026** · K62 „Fähigkeiten“: Auswahl eingetragen, **Bauplan vom Nutzer freigegeben** („ok außer bei 5“). **Gebaut ist noch nichts.**

## Als Nächstes
- **Bau K62 in neuen Sitzungen, ein Paket je Form** nach [[Formen & Elemente]] 7. Reihenfolge: **Fläche**, Nova, Beschwörung, Geschoss, Fächer, Strahl, Kette, Regen, Wirbel, Welle, dann Aura, Schild, Begleiter, Schritt, Wall. Der Plan ist abgenickt: ohne Rückfragen arbeiten, je Paket ein Commit mit Tests, `qa`, `visual-qa` und Doku.
- **Paket Fläche (zuerst):** Dornenfeld, Flächenbrand, Winterkreis, Spannungsfeld, Windkäfig, Treibsand, Abgrund neu; Sonnenurteil bleibt; Glutspur wird gelöscht. Vorlagen: Bogen `07_flaeche.png`, Auswahl in `tests/tools/art/ability_concepts/choice.py`.
- **Vor Beschwörung und Begleiter:** Konzeptbilder der Figuren in Spielgröße zeigen, Bau nach dem OK.
- **Code aufräumen (später, Nutzer 12.12.):** nur tote Funktionen und Ressourcen; nach dem Bau von K62.
- **Drache im Spiel ansehen** (17 Attacken als 3D-Körper, nicht abgenommen) und **Spieltest** K56–K61.

## Stand
- **120 Fähigkeiten stehen fest** (15 Formen × ohne Element und sieben Elemente): 17 gebaute bleiben, 103 sind neu. Tabellen mit Namen und Beschreibung: [[Formen & Elemente]] 3 und 4.
- **Regeln des Baus (freigegeben):** das gewählte Bild ist die Vorlage; erste Werte im Rahmen der Form von heute, markiert als ungetestet; jede Fähigkeit setzt den Zustand ihres Elements, die gemeinsamen Zusatzwirkungen (`fm_el_hit`) entfallen für neue Fähigkeiten; zunächst keine Wahlränge; je Form ein Skript `scripts/form_<key>`; vorhandene Töne.
- **Abgelehnt (Punkt 5 der Liste im Chat):** die kleine Zeile „Form · Element“ unter dem Namen der Karte. Lesart: nur der Fantasiename; das Symbol zeigt Form und Element.
- **Figuren zeichnet der Agent** (Nutzer: „ich will das von dir, codex soll nichts machen“): 13 Figuren für Beschwörung und Begleiter, kein Auftrag an Codex. Winterwölfe und Sturmfalke bekommen eigene Figuren, die sich von Frostwolf und Falke des Waldläufers abheben.
- **Ersetzt werden beim Bau:** Glutspur → Flächenbrand, Sturmtotem → Donnerluchs, Seelenernte → Nachtraben, Bebenschritt entfällt ganz (Welle + Erde = Lawine, Schritt + Erde = Felskugel).
- **Strahl + Blitz:** C Blitzschneise nach Empfehlung (der Nutzer nannte keinen Buchstaben), bis zum Paket Strahl änderbar.
- **Spiel unverändert:** kein GML, keine Werte geändert (Drache 3D, K57–K61 wie am 12.12. vormittags).

## Tests (12.12.)
- **Dieser Auftrag:** docs PASS. Build-Suiten NOT RUN (nur Werkzeug, Bilder, Doku).
- **Davor am selben Tag, Stufe 3:** docs, effects, anchors, static PASS; regression 628, feature 1303, boss 287, level 46, visual 30, world 169 PASS.
- **perf, Simulationen:** NOT RUN.

## Offen (Information)
- **K62:** was auf der Karte statt der abgelehnten Zeile stehen soll (falls der Nutzer mehr will als den Namen); die sechs fehlenden Reaktionen und Wahlränge sind nicht Teil des Baus ([[Bugs & Ideen]] 64).
- **Drache 3D:** nicht abgenommen; Befunde der `visual-qa` vom 12.12. in [[Bugs & Ideen]]. **Welt 3D:** weicher dunkler Streifen jenseits des Südrands.
- **Wartet auf Codex (nicht K62):** Samurai-Combos, Symbole der Reaktionen, Morgenstern, Gegner des Versunkenen Tempels, Waldböden.
- **GameMaker:** Beim Öffnen „Neu laden“ wählen. `ObjectSpawner/Step_0.gml` und die IDE-Sortierung in `FirstGame.yyp` bleiben uncommittet. Kein Push.
