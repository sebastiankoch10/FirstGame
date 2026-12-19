---
tags: [handoff, status]
updated: 2026-12-19
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 19.12.2026** · Branch `entwicklung`. K75 (Oberfläche) ist gebaut, Abnahme offen. Fremde Änderungen von Codex am Feuerball, der Projektdatei und Testberichten getrennt lassen.

## Übergabe an Codex · Fähigkeiten zuerst
Auftrag `FirstGame_ArtPack/AUFTRAG_CODEX_OFFENE_GESTALTUNG_2026-12-18.md`. Gegner-Sprites auf Wunsch des Nutzers zurückgestellt. Keine Balancing-Änderung.
- 1 · Alle 120 Fassungen überarbeitet, Schlussaufnahme 120/120, mit Symbolen und Shader 242 Prüfungen PASS. Sechs Seiten unter `%LOCALAPPDATA%/FirstGame-Tests/scene/20261218-164315`. In Teilen der Aufnahme fehlt der 3D-Hintergrund. Lasttest mit 150 Gegnern FAIL → [[Bugs & Ideen]] K68.
- 2 · Sechs Reaktionen mit Fusionsanläufen, Landestaub und Kopfzeichen geliefert. Vorschau `vfx/stil_2026-12/reaktionen/k72_vorschau.gif` im ArtPack. Im Spiel weiter erste Darstellung. Einbau durch Claude in `rx_field_draw_k72` und Laufzeitprüfung offen.
- 3 · 21 Reaktionssymbole, Wirkungen, Fusion und Combo-Hit unter `ui/symbole_reaktionen` im ArtPack. Einbau in K75 durch Claude offen.
- 4 · 120 Fähigkeitssymbole und 1.890 Fusionsbilder eingebaut, bisherige Rahmen beibehalten. Vorschau `ui/faehigkeiten_120.png` und `ui/fusionen_dampf.png`.
- 5 · Wahlränge 3/6/9 und Fusionsstufen 1–9 auf den Zaubern. Kontrast, Schilde und Elmsfeuer nachgezogen. A/B-Kombinationen und beide Partner persönlich im Testraum sichten → [[Zauber & Passiva]].
- 6 · Samurai-Posen, Klingenlicht, Bänder, Schwertkreise, Elementmantel und Ladepunkte in `characters/samurai_combos_2026-12`, Pfeil in `ui/marker/wegweiser_24.png`. Einbau offen. Wald- und Tempelatlas aktualisiert.
- Prüfstand · Kompilierung, docs, effects, anchors, static, regression (628), feature (1.581) und visual (43) PASS. boss, level und world NOT RUN. Kein Push wegen Lasttest FAIL. → [[Tests & QA]]

## K75 Oberfläche neu (Claude; Nutzer 18.12.: HUD nach Konzept B, alle Menüs nach C)
- Fertig 18.12. in fünf Paketen und Aufräumen: Baukasten `scripts/ui_kit` (Shader `sh_ui_shape`, SDF-Schriften unter OFL in `datafiles/fonts`, Teile `spr_uk_*`), HUD nach B; Stufenaufstieg, Titel, Pause, Laufende, Kugelwahl, Ziehmenü, Weltkarte, Testmodus, Review-Center nach C, das Spiel dahinter weichgezeichnet. Alte Menüs zeichnen über `mv3_*` dunkel, ihre Schrift kommt aus dem Baukasten → [[UI, HUD & Menüs]]. Aufnahmen aller Bildschirme: `run_native_harness.py uik75` → [[Tests & QA]].
- Offen: echte Umlaute (Frage an den Nutzer), Abnahme im Spiel, Reste in Codex-Dateien nach dessen Commit → [[Bugs & Ideen]] K75.
- **Nächster Auftrag K76 Spielgefühl (Plan abgenickt 19.12.):** in einer neuen Sitzung, sobald Codex committet hat; dazu Einbau seiner offenen Lieferungen → [[Roadmap & Vertical Slice]] K76.
- Für Codex (offene Änderungen): `player_body_draw` in `player_looks` liest jetzt `visual_action_now` / `input_moving` statt der Step-Lokalen (Absturz behoben, Claude 18.12., bitte so mitcommitten); `scripts/cast_spell` liest `ObjectFireball.damage_radius` vor dem Setzen, `review` scheitert daran → [[Bugs & Ideen]] K68.

## Aufträge K70–K74 (Nutzer 17.12.: „Alle“, nacheinander, je einer ein Commit, [[Roadmap & Vertical Slice]])
- K70 Kampf und Anzeige umgesetzt 18.12.: Gruppenschaden 30 % je 0,5 s, Sprung ohne Schutz, Schadensmesser (Taste M, Status, Abschluss), Waldgeschosse Blutrot. Offen [[Bugs & Ideen]] K70.
- K71 Elemente und Ausrüstung umgesetzt 18.12.: Partikel aller Elemente gleich oft, Kugeln als Aufladung (Boss zufällig, Ereignis eins aus drei), Ausrüstung selten und nur mit Build-Eigenschaften. Offen [[Bugs & Ideen]] K71.
- K72 Reaktionen, Fusionen, Wahlränge umgesetzt 18.12.: alle 21 Paare (neu Sandhose, Lichtschwingen, Spuk, Bergkristall, Erdgrab, Finsternis), Wahlränge 3/6/9 je Form und je Fusion, Fusionsränge 1–9, Testraum Fusion und A/B. Offen [[Bugs & Ideen]] K72.
- K73 Karten, Etagen, Ereignisse umgesetzt 18.12.: erzeugte Karten im echten Spiel (3 × 3 Zonen, Wege, Bossplatz des Grundrisses), Arenen mit Miniboss, Wellenkreise, Weg zur nächsten Etage, Karte und Minimap ([[Karten & Etagen]]); Weg nach unten seit 19.12. mit Pfeil, Schrift und Ring (war nicht zu finden). Offen [[Bugs & Ideen]] K73.
- K74 Musik und Fortsetzen umgesetzt 18.12.: acht Stücke von Kevin MacLeod (CC BY 4.0, Abspann „Musik und Lizenzen“): Titel, je Welt, zwei Bossthemen im Wechsel, Endboss; alte Musik entfernt. „Spiel fortsetzen“ über „Neues Spiel“, der Lauf wird je Spielstand gespeichert ([[Spielstände & Titelmenü]]). Offen [[Bugs & Ideen]] K74.

## Stand der letzten Aufträge
- Fähigkeiten gleich stark gemessen (16.12.): [[Progression & Builds]] „Gleich stark“, Faktoren `tests/tools/spell_balance.json`; offen [[Bugs & Ideen]] „Messung der Fähigkeiten“.
- Reaktionen sind Grundmechanik, je Gegner höchstens alle 1,5 s ([[Zauber & Passiva]]). K67: jedes Level in 1920×1080 ([[Bugs & Ideen]] K67); ferne Gegner rechnen jedes zweite Bild ([[Gegner & Spawns]]).

## Offen (Information)
- Nur der Nutzer: Abnahmen (Druckwellen im 3D-Level, Testraum-Liste, Talentnetz, K67, Figuren K65, Klänge K63, Musik K74, Burg Nebelgrat, Drache 3D, Formen K62, Hydra), Balancing-Zahlen, Designfragen (Fusionskarte, Gewitterwolke, Talentpunkte im Testmodus „Run ab Minute X“, Stufenkurve des Bosstests).
- Leistung: `rare_salvo` über der Grenze; größter Hebel bleibt YYC (laut Nutzer später), danach die Gegner im Bild ([[Bugs & Ideen]] K61).
- GameMaker-IDE: Nach dem Öffnen bei geänderten Dateien „Neu laden“ wählen.
