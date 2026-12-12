---
tags: [handoff, status]
updated: 2026-12-12
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 12.12.2026** · Auftrag „Fähigkeiten: zu allem drei Konzeptbilder, zuerst die Grundformen“ (K62). Die zehn aktiven Formen liegen als Konzeptbögen vor. **Nichts davon ist gebaut.**

## Als Nächstes (entscheidet der Nutzer)
- **Auswahl treffen:** `FirstGame_ArtPack/vfx/faehigkeiten_konzepte_2026-12/auswahl.html` im Browser öffnen, je Zeile A, B oder C anklicken (oder „keiner“ mit Anmerkung), „Auswahl kopieren“, Text in den Chat einfügen. 71 Zeilen; die Bögen `01_geschoss.png` bis `10_beschwoerung.png` zeigen dasselbe als Bild.
- **Passive Formen** (Aura, Schild, Begleiter, Schritt, Wall): Konzeptbögen fehlen noch.
- **Danach Bau** der gewählten Fähigkeiten ([[Formen & Elemente]] 7); Werte und Balancing nur mit Auftrag.
- **Code aufräumen (später, Nutzer 12.12.):** nur tote Funktionen und Ressourcen entfernen; nach dem Bau von K62.
- **Drache im Spiel ansehen** (17 Attacken als 3D-Körper, nicht abgenommen) und **Spieltest** K56–K61.

## Stand
- **Grundsatz K62 (Nutzer 12.12.):** Jede Form und jede Kombination aus Form und Element ist eine eigenständige Fähigkeit mit Fantasienamen. Das Element behält sein Thema, tut aber in jeder Form etwas deutlich anderes (Kette + Blitz ist der Kettenblitz, Kette + Feuer kein „Feuerblitz“). Ersetzt „Faden und Handschrift“ vom 11.12. ([[Formen & Elemente]] 1, [[DECISIONS]]).
- **Konzeptbögen:** je Form ein Bogen, je Element drei Vorschläge A, B, C mit Namen und Beschreibung (213 Vorschläge). Neun gebaute Fähigkeiten stehen zum Vergleich dabei (Feuerball, Frostlanze, Kettenblitz, Frostnova, Sternenfall, Glutspur, Sonnenurteil, Klingenwirbel, Gravitationsbrunnen). Sturmtotem, Seelenernte und Bebenschritt stehen als „bleibt wie heute“ mit zur Wahl.
- **Werkzeug:** `tests/tools/art/ability_concepts/` (`python build.py` im Ordner; [[Zauber & Passiva]] „Konzeptbögen“). Die Tiere der Beschwörung sind nur Skizzen; die Figuren zeichnet Codex nach der Auswahl.
- **Namen:** alle 213 gegen die Namen im Spiel geprüft; neun umbenannt (u. a. Hirschgeist → Windhund). Der Hirschgeist bleibt Begleiter.
- **Spiel unverändert:** kein GML, keine Werte geändert. Stand des Spiels wie am 12.12. vormittags (Drache 3D, K57–K61).

## Tests (12.12.)
- **Dieser Auftrag:** docs PASS. Build-Suiten NOT RUN (nur Werkzeug, Bilder, Doku).
- **Davor am selben Tag, Stufe 3:** docs, effects, anchors, static PASS; regression 628, feature 1303, boss 287, level 46, visual 30, world 169 PASS.
- **perf, Simulationen:** NOT RUN.

## Offen (Information)
- **K62:** Auswahl des Nutzers; Bögen der passiven Formen; ob eine gemeinsame Elementschicht (`fm_el_hit`) bleibt; die sechs fehlenden Reaktionen ([[Bugs & Ideen]] 64).
- **Drache 3D:** nicht abgenommen; Befunde der `visual-qa` vom 12.12. in [[Bugs & Ideen]].
- **Welt 3D:** weicher dunkler Streifen jenseits des Südrands, Ursache offen.
- **Wartet auf Codex:** Samurai-Combos, Symbole der Reaktionen, Morgenstern, Gegner des Versunkenen Tempels, Waldböden; Tiere von K62 nach der Auswahl.
- **GameMaker:** Beim Öffnen „Neu laden“ wählen. `ObjectSpawner/Step_0.gml` und die IDE-Sortierung in `FirstGame.yyp` bleiben uncommittet. Kein Push.
