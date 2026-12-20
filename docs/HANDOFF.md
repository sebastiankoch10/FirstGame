---
tags: [handoff, status]
updated: 2026-12-20
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 20.12.2026** · Branch `entwicklung` · K78 Teile 1, 2, 3, 5 gebaut und committet, nicht gepusht; Teil 4 wartet auf die Stilwahl des Nutzers

## K78 Anzeige und Effekte (Nutzer 20.12., umgesetzt bis auf die Symbole, nicht abgenommen)
- **Heilzahlen:** grün über dem Helden, schnelle Heilungen als eine Summe; die Einstellung der Schadenszahlen gilt mit. → [[Licht, Wetter & Effekte]]
- **Buffs und Debuffs:** Fassung A (Nutzer), Reihe links neben der Minimap, Debuffs rot darunter; Erklärung auf der Statusseite der Pause. → [[UI, HUD & Menüs]], Soll [[Kampf & Begegnungen]] 9
- **Effekte:** Fassung A „Nur feine Pixel“ (Nutzer). Die 3D-Körper der Fähigkeiten (K68) werden nicht mehr gezeichnet, es gelten die Pixelbilder der Formen. Nach dem ersten Einbau verwarf der Nutzer ein Bild aus Ringlinien: keine Ringlinien, keine Teppiche gleicher Zeichen, Gleiches am selben Ort nur einmal. Aus feinen Pixeln neu: Feuerstern, Sturmwolke, Gewitterwolke mit Blitz, Sonnenfeuer, Zündung der Reaktionen, Windkäfig. → [[Fähigkeiten, VFX & Audio]] 3, [[Zauber & Passiva]]
- **Urteil des Nutzers nach dem Spielen (20.12.):** Die Effekte gefallen nicht (wie zuvor die 3D-Körper), die Grafik stört am meisten, das Spielgefühl passt. Ein Engine-Wechsel wird erwogen, nichts entschieden; die Effektarbeit ruht bis dahin → [[Bugs & Ideen]] K78.
- **Ruckeln:** Elementwolken per Shader, 1,0 statt 4,7 ms je Bild, das ganze Bild im Profil 26,8 statt 31–34 ms; Schadensmesser rechnet viermal je Sekunde. → [[Elemente]], [[Bugs & Ideen]] K61 (5)
- **Symbole (Teil 4):** nur das Konzeptbild `FirstGame_ArtPack/ui/konzepte_k78_2026-12-20/symbole_stile.png`; **der Nutzer wählt Stil A, B oder C**, erst dann entstehen die Symbole.
- Vergleich im Spielbild: `effekte_horde_stand.png` im selben Ordner (heute gegen eingebaut).
- Tests 20.12.: Kompilieren, docs, static, effects, anchors, regression (628), visual (43), level (54) PASS; feature PASS (1649) in der Wiederholung, der erste Lauf stürzte nativ ab (0xC0000005, bekannter sporadischer Absturz); boss, world, perf NOT RUN.
- Offen: Abnahme im Spiel, übrige Reaktionsbilder und einzelne Fähigkeiten, Aufräumen der abgeschalteten 3D-Körper nur auf Wunsch → [[Bugs & Ideen]] K78.
- `FirstGame.yyp`: Die IDE hat die Datei neu gespeichert (131 doppelte Einträge weg, andere Reihenfolge, gleicher Inhalt); das ist mit committet.

## Nächste Aufträge
- **K81 Wechsel zu Godot 4 (Nutzer 20.12., entschieden):** Ausschnitt in Godot 4.8 mit einem Level von 10 Minuten, zwei Bossen, drei aktiven und drei passiven Fähigkeiten, je Fähigkeit ein festes Element. Erste Anforderung des Nutzers: „Wucht ohne Fülle“ (Effekte weich und leuchtend statt Pixel, fünf Regeln) → [[Fähigkeiten, VFX & Audio]] 3. Der Nutzer installiert Godot und startet eine neue Sitzung; dort zuerst der Plan mit den offenen Fragen → [[Roadmap & Vertical Slice]] K81. Ob K79 und K80 bis dahin ruhen, ist offen.
- K79 Bosse wie in FFXIV, K80 Talentbaum wie in Path of Exile 2 → [[Roadmap & Vertical Slice]]. Claude gestaltet alles, zu allem zuerst Konzeptbilder (Nutzer 20.12.).
- Eigenständige Fassung (Stand 20.12. vor K78, Commit 69d2ae59a): `output/production-build/20261220-122646/game/FirstGame.exe`.

## Ältere Stände, nicht abgenommen
- Sternengärtnerin in 3D (Codex, 19.12.): Studie, Stilfreigabe offen, kein Einbau → [[Charaktergrafik]].
- K77 Schritte am Boden und feinere Arkanistin, K76 Spielgefühl, K75 Oberfläche neu, Fähigkeiten von Codex (120 Fassungen, Symbole, Fusionsbilder) → [[Roadmap & Vertical Slice]], Offenes je in [[Bugs & Ideen]].
- Codex' Lasttest mit 150 Gegnern FAIL (41–62 ms, Grenze 33,4 ms) → [[Bugs & Ideen]] K68; seit K78 nicht neu gemessen.

## Push
- `entwicklung` ist seit mehreren Aufträgen nicht gepusht (auch Codex' Commits). Der Nutzer hat auf die Frage nach dem Push noch nicht geantwortet: nicht pushen, bis er es sagt.

## Offen (Information)
- Nur der Nutzer: Abnahmen (K78, K77, K76, K75, Druckwellen 3D, Testraum, Talentnetz, K67, Figuren K65, Klänge K63 und K76, Musik K74, Burg Nebelgrat, Drache 3D, Formen K62, Hydra, Fähigkeiten von Codex), Balancing-Zahlen, Designfragen (Fusionskarte, Talentpunkte im Testmodus, Stufenkurve des Bosstests, echte Umlaute).
- Leistung: [[Bugs & Ideen]] K61 und K68. YYC laut Nutzer später.
- GameMaker-IDE: Nach dem Öffnen bei geänderten Dateien „Neu laden“ wählen.
