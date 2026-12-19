---
tags: [handoff, status]
updated: 2026-12-19
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 19.12.2026** · Branch `entwicklung` · K76 Spielgefühl umgesetzt

## Sternengärtnerin in 3D (Codex, 19.12.)
- Eine eigenständige Studie zum neueren Arkanistin-Skin mit Fuchs. [Vorschau](../FirstGame_ArtPack/characters/sternengaertnerin_3d_2026-12/index.html) lokal im Browser öffnen. Film, GLB und Prüfumfang unter [[Charaktergrafik]]. Stilfreigabe offen, kein Einbau ins Spiel.

## K76 Spielgefühl nach modernem Standard (umgesetzt 19.12., nicht abgenommen)
- Soll: [[Kampf & Begegnungen]] 2, 8, 9 und [[Progression & Builds]] „Neu würfeln“; Pakete in [[Roadmap & Vertical Slice]] K76. Die Tastenbelegung ist unverändert.
- **1 Ausweichen:** Eingabepuffer 0,15 s für Rolle und Sprung, Bogen der Bereitschaft unter dem Helden. → [[Spieler & Bewegung]]
- **2 Treffergefühl:** Trefferpause für alle, Kurzstopp bis 60 ms, ein Bildschirmwackeln mit Einstellung, Wegkippen, Töne; eine Einstellungsliste. → [[Spielgefühl]]
- **3 Kamera entfällt (Nutzer):** fest auf der Figur wie bei PoE 2, keine Vorausschau.
- **4 Lesbarkeit:** eine Kennzeichnung für Benutzbares, Randpfeile nur für Weg nach unten und Bosstor, Trefferbogen am Rand, roter Rand und Herzschlag unter 30 % Leben (`scripts/hud_cues`).
- **5 Schadenszahlen und Leisten:** Zahlen im GUI in eigener Kit-Schrift mit Umriss, Krits bernstein, Elementfarben, Einstellung Alle / Zusammengefasst / Aus; schmale Gegnerleisten mit goldener Spur. → [[Licht, Wetter & Effekte]]
- **6 Neu würfeln:** 3 Mal je Lauf im Stufenaufstieg, Taste R, Y am Pad oder Knopf. → [[Progression & Level-up]]
- Offen nur für den Nutzer: Abnahme im Spiel (Stärke von Wackeln, Pause und Wegkippen; Kennzeichnung; Zahlen), Hörabnahme der fünf neuen Klänge. Weiteres: [[Bugs & Ideen]] K76.

## Fähigkeiten und Zauber (Codex, 19.12.)
- Die sechs Pakete aus `FirstGame_ArtPack/AUFTRAG_CODEX_OFFENE_GESTALTUNG_2026-12-18.md` sind eingebaut: 120 Fassungen mit Wahlrängen 3/6/9, Fusionsstufen 1–9, 120 Symbole, 1.890 Fusionsbilder, sechs K72-Reaktionen, Samurai-Posen und Wegpfeil. Gegner-Sprites zurückgestellt, Hydra A zurückgehalten. → [[Zauber & Passiva]]
- Codex' Lasttest mit 150 Gegnern FAIL (41–62 ms, Grenze 33,4 ms), deshalb hat er nicht gepusht → [[Bugs & Ideen]] K68, K72.

## K75 Oberfläche neu (Claude 18.12.)
- Baukasten `scripts/ui_kit`, HUD nach Konzept B, alle Menüs nach C, Spiel dahinter weichgezeichnet → [[UI, HUD & Menüs]]. Offen: echte Umlaute (Frage an den Nutzer), Abnahme im Spiel → [[Bugs & Ideen]] K75.
- 19.12.: Bildrate nach dem ersten Kampf behoben (`uk_fill` schaltete Mipmaps um), Absturz beim Zeichnen des Samurai behoben, Weg nach unten mit Pfeil, Schrift und Ring (K73).

## Aufträge K70–K74 (umgesetzt 18.12., je Offenes in [[Bugs & Ideen]])
- K70 Kampf und Anzeige, K71 Elemente und Ausrüstung, K72 Reaktionen und Fusionen, K73 Karten und Etagen ([[Karten & Etagen]]), K74 Musik und Fortsetzen ([[Spielstände & Titelmenü]]).

## Push
- `entwicklung` ist seit mehreren Aufträgen nicht gepusht (auch Codex' Commits, wegen seines Lasttests). Der Nutzer hat auf die Frage nach dem Push noch nicht geantwortet: nicht pushen, bis er es sagt.

## Offen (Information)
- Nur der Nutzer: Abnahmen (Druckwellen 3D, Testraum, Talentnetz, K67, Figuren K65, Klänge K63 und K76, Musik K74, Burg Nebelgrat, Drache 3D, Formen K62, Hydra, Fähigkeiten von Codex), Balancing-Zahlen, Designfragen (Fusionskarte, Gewitterwolke, Talentpunkte im Testmodus, Stufenkurve des Bosstests).
- Leistung: [[Bugs & Ideen]] K61 und K68. YYC laut Nutzer später.
- GameMaker-IDE: Nach dem Öffnen bei geänderten Dateien „Neu laden“ wählen.
