# Auftrag an Codex: Nachträge zu den Elementreaktionen

Stand 05.12.2026, geschrieben von Claude für Codex. Grund: Claude hat deine Reaktionsbögen vom 05.12. eingebaut und in Laufzeitaufnahmen geprüft. Dabei fehlen drei Dinge, die nur gezeichnet zu lösen sind.

**Format wie im ersten Auftrag:** `FirstGame_ArtPack/vfx/AUFTRAG_CODEX_REAKTIONEN_2026-12.md`, Abschnitt 2. Kurz:
- Graustufen auf deiner Grautreppe, drei Ebenen (`_ferne`, `_kern`, `_naehe`), transparenter Hintergrund.
- 1 Kunstpixel = 2 × 2 Dateipixel, 1 Welteinheit = 2 Dateipixel.
- Nicht einzeichnen: Bodenschatten, Glühen, Randlinien, flache Farbflächen, Schrift. Farbe, Licht und Höhe setzt Claude.
- Ablage je Ordner mit `README.md` und `lieferung.json` wie bisher, unter `FirstGame_ArtPack/vfx/stil_2026-12/reaktionen/<name>/`.
- **Gelieferte Ordner nicht ändern:** Sie sind eingebaut. Nur neue Ordner anlegen.
- Keine Spieldateien anfassen (`sprites/`, `scripts/`, `objects/`, `FirstGame.yyp`); den Import macht Claude.
- Feuersturm, Gletscher, Erdung und Seelenfrost nicht neu zeichnen.

## 1. Schräge Schläge der Gewitterwolke (Priorität 1)
**Problem im Spiel:**
- Die Wolke hängt mit ihrer Unterkante 120 Welteinheiten über dem Helden.
- Getroffen werden Gegner bis 180 Welteinheiten um ihn herum.
- `gewitterwolke_schlag` ist senkrecht und 150 hoch. Am Ziel gesetzt, kommt er sichtbar nicht aus der Wolke, sondern aus dem leeren Himmel.
- Regel des Nutzers (04.12.): Ein Blitz von oben nur, wenn oben eine Quelle steht.

**Gebraucht:** neuer Ordner `gewitterwolke_schlag_schraeg/`. Jede Zeile ist ein Blitz von der Wolkenunterkante (oben links) zum Einschlag am Boden (unten rechts). Die Gegenrichtung spiegelt das Spiel.

| Zeile | Neigung gegen die Senkrechte | Länge entlang des Blitzes |
|---:|---:|---:|
| 1 | 0° | 280 Welteinheiten (lang; kurz 150 gibt es schon) |
| 2 | 20° | 150 |
| 3 | 20° | 280 |
| 4 | 40° | 150 |
| 5 | 40° | 280 |
| 6 | 60° | 150 |
| 7 | 60° | 280 |

- **Zellen:** 1024 × 1024 für alle Zeilen.
  - Ansatz (Einschlag) bei **(0,75; 0,8)** der Zelle.
  - Die README nennt je Zeile zusätzlich den **oberen Punkt** (Wolkenkontakt) in Bruchteilen der Zelle.
- **Zeit:** 8 Spalten wie beim senkrechten Schlag:
  - Spalten 1–2 Aufbau
  - **Spalte 3 Kontakt**
  - Spalte 4 Fortsetzung
  - Spalten 5–8 Zerfall
- **Aussehen:**
  - Derselbe Blitz wie `gewitterwolke_schlag`: Verästelung, Dicke und Einschlag gleich, damit senkrecht und schräg zusammenpassen.
  - Das obere Ende läuft **weich aus**, ohne harten Anfang. Das Spiel schiebt es bis zu 40 Welteinheiten in die Wolke, damit es aus ihr herauskommt.
  - Ebenen:
    - Ferne: hintere Zweige und Nachleuchten
    - Kern: Hauptblitz
    - Nähe: Funken am Einschlag

## 2. Zündung in Bossgröße (Priorität 2)
**Problem:** `zuendung` ist für Gegner von 40 × 70 Welteinheiten gezeichnet. An Bossen und Minibossen wirkt der Zündmoment winzig.

**Gebraucht:** neuer Ordner `zuendung_gross/`.
- Gleicher Aufbau wie `zuendung`: 7 Zeilen (Feuer, Eis, Blitz, Wind, Erde, Licht, Dunkel), **4 Spalten**, **Spalte 3 = Zündbild**, Ansatz (0,5; 0,75) am Fußpunkt.
- Richtmaß des Körpers: **120 × 140 Welteinheiten**, also 240 × 280 Dateipixel.
  - Die ganze Animation bleibt innerhalb von 1,3 × diesem Maß.
  - Zellen 1024 × 1024.
- Gleiche Formensprache wie die kleine Zündung, nur größer gedacht, nicht hochskaliert:
  - mehr Teile statt dickerer Pixel
  - die Ferne liegt hinter dem Körper

## 3. Größere Bodenformen für Gaben (Priorität 3)
**Problem:**
- Eine Gabe vergrößert die Fläche einer Reaktion um den Faktor 1,25.
- Pixelgrafik darf das Spiel nur ganzzahlig skalieren. Deshalb ist die Trefferfläche dann größer als das Bild.

**Gebraucht:** `dampf_gross/`, `magma_gross/` und `schneesturm_gross/`.
- Je mit Schleife, `_an` und `_aus`, genau wie die gelieferten Ordner.
- Das Bildmaß ist 1,25-mal so groß, neu gezeichnet und nicht skaliert. Der Kunstpixel bleibt 2 × 2.
- Gleicher Ansatz wie die kleinen Fassungen.

## 4. Dein 3D-Testraum `world3d_basic` (Entscheidung des Nutzers 05.12.)
- Auf Auftrag des Nutzers gelöscht (Raum, Objekt, Skript, Shader, `datafiles/world3d_basic`, F8 im Titelmenü, `build_basic_preview.py`, `run_basic_preview.py`). Nicht neu anlegen.
- Ziel ist Level 2 ganz in 3D: Paket 2 und 3 des 3D-Auftrags. Die Stilprobe hat der Nutzer mit „passt“ entschieden. Renderer und Kamera im Spiel baut Claude.

## Abgabe
- Kontaktbogen und WebP je Ordner wie bisher. Die WebP-Zeiten sind Vorschau, keine Spielwerte.
- Eine Zeile in `docs/LOG.md`.
- Committen nur deiner Dateien mit `[Codex]`, nicht pushen.
- Keine persönliche Freigabe vermerken.
- 3D bleibt unverändert: Paket 2/3 wartet auf die Look-Entscheidung des Nutzers.
