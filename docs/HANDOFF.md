---
tags: [handoff, status]
updated: 2026-12-04
agent: Claude
---
# Übergabe (wird nach jeder Aufgabe überschrieben, max. ~40 Zeilen)

**Zuletzt dran:** Claude, 04.12.2026 nachts: K46 Schritt 0–4 (Stilregelwerk, Farbsystem in drei Fassungen, weiches Licht, Tafeln, Auftrag an Codex). **Halt: Der Nutzer wählt eine Fassung (A, B oder C).** Alles lokal committet, nichts gepusht. GameMaker war offen: beim Öffnen „Neu laden“ wählen (Skripte, Shader, Projektdatei geändert).

## Stand
- **Regelwerk** in [[Visuelles Leitbild & Animation]] 8 (Mängelverzeichnis, Farbsystem, Ebenen, Tiefe, Licht, Zeitablauf, Rangmuster 1/6/9, Lesbarkeit, Vokabular); dazu Leitbild G20, [[Fähigkeiten, VFX & Audio]], [[Boss-Design]] B4, [[Qualitätsstandard]] 3a. Drache und Originale nicht mehr geschützt, Löschen erlaubt (AGENTS „Löschen“), Arbeitsteilung mit Codex (AGENTS).
- **Technische Grundlage** ([[Licht, Wetter & Effekte]]): zentrale Farben `scripts/style_colors` mit drei Fassungen (`global.style_version_id`, bis zur Wahl B „Sternlicht“), Codex-Bögen werden über `sh_fx_ramp` nachgefärbt, Licht weich (`sh_fx_light`, `LIGHT_STORE`, Radius ≤ 320, `light_merge` gegen Stapeln). Das behebt technisch die Scheibe am Behemoth.
- **Tafeln** `FirstGame_ArtPack/vfx/stil_2026-12/tafeln/K46_Fassung_A|B|C.png` (Aufnahme `record_scene.py styleplate` und `styleboss`), klar als Farb- und Technikentwurf beschriftet: Farbsystem, Feuerball Rang 1/6/9, Auto-Hit des Helden mit Blitz, Feuerstrahl des Drachen.
- **Auftrag an Codex:** `FirstGame_ArtPack/vfx/AUFTRAG_CODEX_STILREGELWERK_2026-12.md`; Codex beginnt erst nach der Wahl. Alles Gestaltete „wartet auf Codex“ ([[Bugs & Ideen]]).

## Nach der Wahl (ohne weiteren Halt)
- `global.style_version_id` in `style_colors` auf die Wahl setzen, die anderen Fassungen entfernen, Abschnitt 8.2 und DECISIONS eintragen.
- Block 1 Licht und Grundlagen, dann Block 2–5 nur mit Codex-Bögen; fehlt ein Bogen, bleibt die bisherige Darstellung. Nach jedem Block Aufnahmen, Prüfliste 3a, `qa.py`, Commit, HANDOFF.

## Tests (04.12. nachts)
- Stufe 3: anchors, static, regression 841, feature 1165, boss 199, level 48, classes 151, visual 30, world 100 PASS (regression und boss mit dem bekannten Absturzcode beim Beenden nach vollständigem Ergebnis); docs zuerst FAIL (Ordnerregel für `style_colors` fehlte), nach der Regel PASS. Aufnahmen `styleplate` und `styleboss` PASS.
- Feindliche Farbseite (`style_side_set`) gilt für Draw_73 und den Drachenkörper; Teilchen aus feindlichen Step-Funktionen sind noch eigen gefärbt (Block 4). Beobachtung: Am Ende des Feuerstrahls überstrahlt das Licht den Drachen ([[Bugs & Ideen]]).

## Offen (nur zur Information; was als Nächstes kommt, entscheidet der Nutzer)
- **K42** (nach K46): seltene Gegner mit Eigenschaften, stärkere Eliten, Frostnova. **K43:** Glossar mit Dev-Fenster. K44 ist in K46 aufgegangen.
- **Klassenunterschied im Tempo** (Balancing, Messung K41; Empfehlung: erst drei Läufe je Klasse).
- **Warnungen:** seit 03.12. im Test aus; wo es sie braucht, entscheidet der Nutzer.
- **Alter Name „Schwertmeister“** in mehreren Designdokumenten und Tabellen ([[Bugs & Ideen]]).
- **Fusionspartner verliert die Rang-9-Stufe** (seit K36): Einzeiler in `spell_awake`, wartet auf Freigabe.
- **Spieltest:** Talentbaum, Figuren und Effekte, K40, K41, K45.
- **K37 Rest** (Testmenü, Titelmenü, Paare im Pausemenü, HUD, Testraum), **K34/K35 Rest** (Minibosse, Attacken in 3D, Länge der Drachenattacken).
- **Leistung:** Bosskämpfe über 16,7 ms; YYC wäre der große Hebel (braucht Visual Studio).

## Bekannte Bugs / Risiken
- **GameMaker schreibt alte Fassungen zurück:** beim Öffnen „Neu laden“.
- Absturzcode 0xC0000005 der Testprogramme (Tonsystem, Ursache offen, [[Bugs & Ideen]]).
- Nicht von Claude: `.cache/` und Codex-Ordner im ArtPack liegen unversioniert; dort nichts überschreiben oder löschen.
