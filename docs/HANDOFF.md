---
tags: [handoff, status]
updated: 2026-12-18
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 18.12.2026** · Branch `entwicklung`. Claude baut K75 (Oberfläche), Codex parallel die Gestaltung.

## Gestaltung
- 5 · Wahlränge 3/6/9 und Fusionsstufen 1–9 auf den Zaubern. Kontrast, Schilde und Elmsfeuer nachgezogen. A/B-Kombinationen und beide Partner persönlich im Testraum sichten → [[Zauber & Passiva]].
- 4 · 120 Fähigkeitsbilder und 1.890 Fusionsbilder eingebaut, bisherige Rahmen beibehalten. Vorschau im ArtPack unter `ui/faehigkeiten_120.png` und `ui/fusionen_dampf.png`.
- 3 · 71 Dateien in `FirstGame_ArtPack/ui/symbole_reaktionen/`, darunter zwei Fassungen Seelenbrand. Einbau durch Claude offen.
- 2 · Sechs Reaktionen samt Fusionsanlauf, Landestaub und Kopfzeichen geliefert. Import und Laufzeitprüfung durch Claude offen.
- Auftrag `FirstGame_ArtPack/AUFTRAG_CODEX_OFFENE_GESTALTUNG_2026-12-18.md` in sechs Paketen. Persönliche Sichtung ausstehend.
- 1 · K68 überarbeitet. Vorhandene separate Änderungen am Durchschlag des Feuerballs liegen weiter im Arbeitsbaum. Die Bildnummern bleiben erhalten ([[Tests & QA]], [[Zauber & Passiva]]).

## K75 Oberfläche neu (Claude; Nutzer 18.12.: HUD nach Konzept B, alle Menüs nach C)
- Paket 1 fertig: Baukasten `scripts/ui_kit` (Shader `sh_ui_shape`, SDF-Schriften unter OFL in `datafiles/fonts`, Teile `spr_uk_*`), HUD neu, Minimap im Steinrahmen, Bossleiste, Meldungen, Schadensmesser. Igor braucht `/pf=` (alle Runner nachgezogen) → [[UI, HUD & Menüs]], [[Tests & QA]].
- Folgen in eigenen Commits: Stufenaufstieg (2), Titel und Auswahl (3), Pause und Laufende (4), Weltkarte, Testmodus, Review-Center (5), Aufräumen → [[Roadmap & Vertical Slice]] K75.
- Offen: echte Umlaute (Frage an den Nutzer), Abnahme im Spiel → [[Bugs & Ideen]] K75.

## Aufträge K70–K74 (Nutzer 17.12.: „Alle“, nacheinander, je einer ein Commit, [[Roadmap & Vertical Slice]])
- K70 Kampf und Anzeige umgesetzt 18.12.: Gruppenschaden 30 % je 0,5 s, Sprung ohne Schutz, Schadensmesser (Taste M, Status, Abschluss), Waldgeschosse Blutrot. Offen [[Bugs & Ideen]] K70.
- K71 Elemente und Ausrüstung umgesetzt 18.12.: Partikel aller Elemente gleich oft, Kugeln als Aufladung (Boss zufällig, Ereignis eins aus drei), Ausrüstung selten und nur mit Build-Eigenschaften. Offen [[Bugs & Ideen]] K71.
- K72 Reaktionen, Fusionen, Wahlränge umgesetzt 18.12.: alle 21 Paare (neu Sandhose, Lichtschwingen, Spuk, Bergkristall, Erdgrab, Finsternis), Wahlränge 3/6/9 je Form und je Fusion, Fusionsränge 1–9, Testraum Fusion und A/B. Offen [[Bugs & Ideen]] K72.
- K73 Karten, Etagen, Ereignisse umgesetzt 18.12.: erzeugte Karten im echten Spiel (3 × 3 Zonen, Wege, Bossplatz des Grundrisses), Arenen mit Miniboss, Wellenkreise, Weg zur nächsten Etage, Karte und Minimap ([[Karten & Etagen]]). Offen [[Bugs & Ideen]] K73.
- K74 Musik und Fortsetzen umgesetzt 18.12.: acht Stücke von Kevin MacLeod (CC BY 4.0, Abspann „Musik und Lizenzen“): Titel, je Welt, zwei Bossthemen im Wechsel, Endboss; alte Musik entfernt. „Spiel fortsetzen“ über „Neues Spiel“, der Lauf wird je Spielstand gespeichert ([[Spielstände & Titelmenü]]). Offen [[Bugs & Ideen]] K74.

## Stand der letzten Aufträge
- Fähigkeiten gleich stark gemessen (16.12.): [[Progression & Builds]] „Gleich stark“, Faktoren `tests/tools/spell_balance.json`; offen [[Bugs & Ideen]] „Messung der Fähigkeiten“.
- Reaktionen sind Grundmechanik, je Gegner höchstens alle 1,5 s ([[Zauber & Passiva]]). K67: jedes Level in 1920×1080 ([[Bugs & Ideen]] K67); ferne Gegner rechnen jedes zweite Bild ([[Gegner & Spawns]]).

## Offen (Information)
- Nur der Nutzer: Abnahmen (Druckwellen im 3D-Level, Testraum-Liste, Talentnetz, K67, Figuren K65, Klänge K63, Musik K74, Burg Nebelgrat, Drache 3D, Formen K62, Hydra), Balancing-Zahlen, Designfragen (Fusionskarte, Gewitterwolke, Talentpunkte im Testmodus „Run ab Minute X“, Stufenkurve des Bosstests).
- Leistung: `rare_salvo` über der Grenze; größter Hebel bleibt YYC (laut Nutzer später), danach die Gegner im Bild ([[Bugs & Ideen]] K61).
- Fremde Änderungen bleiben erhalten: Projektdatei (IDE-Sortierung), Spawner, Berichte, `QA/data`, Feuerball-Mechanik.
- GameMaker-IDE: Nach dem Öffnen bei geänderten Dateien „Neu laden“ wählen.
