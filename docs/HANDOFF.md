---
tags: [handoff, status]
updated: 2026-12-19
agent: Codex
---
# Übergabe

**Zuletzt dran: Codex, 19.12.2026** · Branch `entwicklung` · K76 Spielgefühl in Arbeit

## Sternengärtnerin in 3D (Codex, 19.12.)
- Eine eigenständige Studie zum neueren Arkanistin-Skin mit Fuchs. [Vorschau](../FirstGame_ArtPack/characters/sternengaertnerin_3d_2026-12/index.html) lokal im Browser öffnen. Film, GLB und Prüfumfang unter [[Charaktergrafik]]. Stilfreigabe offen, kein Einbau ins Spiel.

## K76 Spielgefühl nach modernem Standard (Nutzer 19.12.: „das alles“, die Tasten bleiben)
- Plan und Soll: [[Kampf & Begegnungen]] 2, 8, 9 und [[Progression & Builds]] „Neu würfeln“; Pakete in [[Roadmap & Vertical Slice]] K76, je eines ein Commit.
- **Paket 1 Ausweichen fertig (19.12.):** Eingabepuffer 0,15 s für Rolle und Sprung, die Rolle bricht Lande- und Slide-Erholung ab, Bogen der Bereitschaft unter dem Helden mit Aufleuchten und leisem Ton. Der Sturz bleibt ungepuffert (DECISIONS). → [[Spieler & Bewegung]]
- Neue Aufnahmen für K76 schon gebaut: `roll_ready`, `k_crit`, `k_kill`, `k_elite`, `heartbeat` ([[Audio]]). Gehört hat sie der Agent nicht; Hörabnahme offen.
- **Paket 2 Treffergefühl fertig (19.12.):** Trefferpause für alle, Kurzstopp bis 60 ms, ein Bildschirmwackeln mit Einstellung, Wegkippen besiegter Gegner, Töne; eine Einstellungsliste für Titel, Pause und Optionen. → [[Spielgefühl]]
- **Paket 3 Kamera entfällt (Nutzer 19.12.):** keine Vorausschau, die Kamera bleibt fest auf der Figur wie bei PoE 2 (DECISIONS).
- **Paket 4 Lesbarkeit fertig (19.12.):** eine Kennzeichnung für alles Benutzbare, Randpfeile nur für Weg nach unten und Bosstor, Trefferrichtung am Bildrand, roter Rand und Herzschlag unter 30 % Leben (`scripts/hud_cues`). → [[Spielgefühl]]
- **Paket 5 Schadenszahlen und Leisten fertig (19.12.):** Zahlen in eigener Kit-Schrift mit Umriss, Krits bernstein und größer, Elementfarben, Einstellung Alle / Zusammengefasst / Aus; schmale Gegnerleisten mit goldener Spur. → [[Licht, Wetter & Effekte]]
- **Als Nächstes:** Paket 6 Neu würfeln. Danach Prüfer `qa`, `visual-qa`, Leistung Horde.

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
