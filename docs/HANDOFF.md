---
tags: [handoff, status]
updated: 2026-12-20
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 20.12.2026** · Branch `entwicklung` · Plan K78–K80 abgenickt, nächster Auftrag K78 in einer neuen Sitzung

## Nächste Aufträge K78–K80 (Nutzer 20.12., Plan abgenickt, nichts gebaut)
- K78 Anzeige und Effekte (Heilzahlen, Buffs und Debuffs, Effekte aus feinen Pixeln, neue Symbole, Ruckeln), K79 Bosse wie in FFXIV, K80 Talentbaum wie in Path of Exile 2 → [[Roadmap & Vertical Slice]] K78–K80. Claude gestaltet alles, auch die Symbole, zu allem zuerst Konzeptbilder (Nutzer).
- Eigenständige Fassung zum Spielen ohne GameMaker (Stand 20.12., Commit 69d2ae59a): `output/production-build/20261220-122646/game/FirstGame.exe` (`tests/tools/build_production.py`).

## Sternengärtnerin in 3D (Codex, 19.12.)
- Eine eigenständige Studie zum neueren Arkanistin-Skin mit Fuchs. [Vorschau](../FirstGame_ArtPack/characters/sternengaertnerin_3d_2026-12/index.html) lokal im Browser öffnen. Film, GLB und Prüfumfang unter [[Charaktergrafik]]. Stilfreigabe offen, kein Einbau ins Spiel.

## K77 Schritte am Boden und feinere Arkanistin (Nutzer 19.12., umgesetzt, nicht abgenommen)
- Nur klassische Samurai und neue Arkanistin mit Fuchs (Nutzer); alles von Claude, kein Codex. Soll: [[Visuelles Leitbild & Animation]] 2a, 5.2.
- Geh- und Laufbilder folgen dem Weg und stehen am Körper (`scripts/step_sync`, erzeugt von `tests/tools/characters/step_sync.py`); Gangart nach Tempo. Die Arkanistin und ihr Fuchs sind fein aus den Quellbildern (`import_alternates.py --actors arcanist,fox`). → [[Charaktergrafik]]
- Tests: feature, visual, regression und die schnellen Prüfungen PASS; boss, level, world NOT RUN. Offen: Abnahme im Spiel, Takt der Samurai, Reste → [[Bugs & Ideen]] K77.

## K76 Spielgefühl (umgesetzt 19.12., nicht abgenommen)
- Pakete 1, 2, 4, 5, 6 fertig, 3 Kamera entfällt (Nutzer); Tastenbelegung unverändert. → [[Roadmap & Vertical Slice]] K76, [[Spielgefühl]]
- Offen nur für den Nutzer: Abnahme im Spiel, Hörabnahme der fünf neuen Klänge → [[Bugs & Ideen]] K76.

## Fähigkeiten und Zauber (Codex, 19.12.)
- Die sechs Pakete aus `FirstGame_ArtPack/AUFTRAG_CODEX_OFFENE_GESTALTUNG_2026-12-18.md` sind eingebaut: 120 Fassungen mit Wahlrängen 3/6/9, Fusionsstufen 1–9, 120 Symbole, 1.890 Fusionsbilder, sechs K72-Reaktionen, Samurai-Posen und Wegpfeil. Gegner-Sprites zurückgestellt, Hydra A zurückgehalten. → [[Zauber & Passiva]]
- Codex' Lasttest mit 150 Gegnern FAIL (41–62 ms, Grenze 33,4 ms), deshalb hat er nicht gepusht → [[Bugs & Ideen]] K68, K72.

## K75 Oberfläche neu (Claude 18.12.)
- Baukasten `scripts/ui_kit`, HUD nach Konzept B, alle Menüs nach C, Spiel dahinter weichgezeichnet → [[UI, HUD & Menüs]]. Offen: echte Umlaute (Frage an den Nutzer), Abnahme im Spiel → [[Bugs & Ideen]] K75.
- 19.12.: Bildrate nach dem ersten Kampf behoben (`uk_fill` schaltete Mipmaps um), Absturz beim Zeichnen des Samurai behoben, Weg nach unten mit Pfeil, Schrift und Ring (K73).

## Push
- `entwicklung` ist seit mehreren Aufträgen nicht gepusht (auch Codex' Commits, wegen seines Lasttests). Der Nutzer hat auf die Frage nach dem Push noch nicht geantwortet: nicht pushen, bis er es sagt.

## Offen (Information)
- Nur der Nutzer: Abnahmen (Druckwellen 3D, Testraum, Talentnetz, K67, Figuren K65, Klänge K63 und K76, Musik K74, Burg Nebelgrat, Drache 3D, Formen K62, Hydra, Fähigkeiten von Codex), Balancing-Zahlen, Designfragen (Fusionskarte, Gewitterwolke, Talentpunkte im Testmodus, Stufenkurve des Bosstests).
- Leistung: [[Bugs & Ideen]] K61 (Profil 19.12.) und K68; Abbau ist Teil von K78. YYC laut Nutzer später. K70–K74 umgesetzt 18.12., Offenes je in [[Bugs & Ideen]].
- GameMaker-IDE: Nach dem Öffnen bei geänderten Dateien „Neu laden“ wählen.
