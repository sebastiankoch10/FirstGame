# FirstGame – Figuren- und Bewegungsentwürfe

Stand: 28.11.2026

Dieses Paket enthält drei neue Figurenentwürfe und vollständige Animationsstreifen für alle acht Blickrichtungen des Schwertmeisters, der Arkanistin und des Waldläufers. Die bisherigen GameMaker-Sprites wurden nicht geändert oder gelöscht. Es wurde nichts in das Projekt importiert.

## Inhalt

- `UEBERSICHT.png`: Figurenvergleich.
- `<klasse>/A/`: bearbeitete Bildtafeln, Vorschauanimationen und Vergleich mit dem aktuellen Spielbild.
- `<klasse>/A/animationen/`: die bisherigen Streifen nach unten blickend; sie bleiben als Referenz und bequemer Zugriff erhalten.
- `<klasse>/A/animationen/richtungen/<richtung>/`: vollständige Streifen für alle Zustände je Blickrichtung.
- `quellen/`: 50 unbearbeitete Bildquellen, darunter Bewegungs-Storyboards, Richtungsatlanten und die separat ergänzte Rückwärts-Ausweichbewegung des Waldläufers.
- `A` bezeichnet jeweils den einen Entwurf pro Klasse; es gibt keine zusätzlichen Alternativmodelle.

## Bildtafeln in jedem Klassenordner

- `stehen.png`: einzelnes Standbild, 160×160 Pixel.
- `drehbogen.png`: fünf Zellen à 160×160; vorne, vorne-links, links, hinten-links und hinten.
- `gehen.png` / `gehen.gif`: acht Zellen nach unten blickend; GIF mit acht Frames und 170 ms pro Frame.
- `laufen.png` / `laufen.gif`: acht Zellen nach unten blickend; GIF mit acht Frames und 170 ms pro Frame.
- `angriff.png`: einzelnes Angriffs-Keyframe, nach unten blickend.
- `bewegungsatlas.png`: 4×4 Keyframe-Übersicht in 160×160-Zellen, nach unten blickend.
- `vergleich_im_spiel.png`: neuer Entwurf und heutige Figur in einer Gameplay-Aufnahme nebeneinander.

Die Einzeltafeln und GIFs bleiben Anschauungsbilder. Die vollständigen Richtungsanimationen liegen in `animationen/richtungen/`.

## Bewegungsstreifen

Jede PNG-Datei in `animationen/richtungen/<richtung>/` ist ein horizontaler Streifen aus 160×160-Zellen. Framezahlen und Zustandsnamen entsprechen den vorhandenen Animationsumfängen. Die Streifen haben transparente Hintergründe, binäre Transparenz und höchstens 24 opake Farben.

| Klasse | Streifen pro Richtung | Zustände |
|---|---:|---|
| Schwertmeister | 15 | alle vorhandenen; Angriff 4 existiert nicht |
| Arkanistin | 16 | alle vorhandenen, einschließlich Angriff 4 |
| Waldläufer | 15 | alle vorhandenen; Angriff 4 existiert nicht |

Die Zellzahlen je Zustand sind:

| Zustand | Schwertmeister | Arkanistin | Waldläufer |
|---|---:|---:|---:|
| Stehen | 1 | 1 | 1 |
| Gehen | 8 | 8 | 8 |
| Laufen | 8 | 8 | 8 |
| Drehen | 1 | 1 | 1 |
| Angriff 1 | 2 | 3 | 4 |
| Angriff 2 | 2 | 3 | 4 |
| Angriff 3 | 3 | 3 | 3 |
| Angriff 4 | – | 3 | – |
| Sprung | 3 | 3 | 3 |
| Fallen | 2 | 2 | 2 |
| Landen | 1 | 2 | 2 |
| Treffer | 3 | 3 | 3 |
| Ausweichen | 4 | 3 | 3 |
| Hechtsprung | 1 | 3 | 3 |
| Slide | 4 | 3 | 3 |
| Tod | 5 | 5 | 5 |

## Blickrichtungen

Die Ordner heißen `down`, `down_left`, `left`, `up_left`, `up`, `up_right`, `right` und `down_right`.

- `down`, `down_left`, `left`, `up_left` und `up` sind separat gezeichnete Richtungsfolgen.
- `up_right` ist zellweise horizontal aus `up_left` gespiegelt.
- `right` ist zellweise horizontal aus `left` gespiegelt.
- `down_right` ist zellweise horizontal aus `down_left` gespiegelt.
- In `down` liegt eine Kopie der bisherigen Streifen aus `animationen/`.

Das Paket enthält 46 Zustandsstreifen je Blickrichtung und damit 368 Richtungsstreifen insgesamt. Die Spiegelung dreht die Reihenfolge der Animationsframes nicht um. Für den Waldläufer wurde der fehlende dreibildrige Dodge in Rückansicht separat ergänzt; die Rohzeichnung liegt in `quellen/ranger_animation_up_dodge_atlas.png`.

## Quellen und Weitergabe

Die `quellen/*_animation_*.png`-Dateien sind unbearbeitete Zeichenreferenzen. Die Streifen wurden daraus auf ein einheitliches Raster zugeschnitten und an die bestehende kleine Klassenpalette angepasst. Auch ergänzende oder alternative Quellen bleiben erhalten.

Für die spätere GameMaker-Integration die Streifen als getrennte Ressourcen importieren und alle Zustände im Review-Center prüfen. Die bestehenden Figurenressourcen dabei unangetastet lassen, bis der Austausch ausdrücklich freigegeben ist.

## Neue Ausweichstufen – Bildentwürfe

Für alle drei Klassen gibt es je drei getrennte Bildstreifen in `bewegungsstufen/<klasse>/<richtung>/`:

- `stufe_1_rueckschritt.png`: kurzer Rückwärtsschritt mit aktiver Abwehr, ohne Rolle.
- `stufe_2_phasendash.png`: kurzer Phasendash mit Nachbildern.
- `stufe_3_phasenlauf.png`: längerer Phasenlauf mit Anlauf und kontrolliertem Stopp.

Jeder Streifen hat fünf 160×160-Zellen. Alle drei Stufen sind für die acht Blickrichtungen `down`, `down_left`, `left`, `up_left`, `up`, `up_right`, `right` und `down_right` vorhanden: 72 Streifen insgesamt.

- `down`, `down_left`, `left`, `up_left` und `up` wurden separat gezeichnet.
- `up_right` ist zellweise aus `up_left`, `right` aus `left` und `down_right` aus `down_left` gespiegelt.
- Die 3×5-Storyboard-Rohquellen liegen in `quellen/`: für `down` heißen sie `*_evade_tiers_atlas.png`, für die übrigen gezeichneten Richtungen `*_evade_tiers_<richtung>_atlas.png`.

Das sind Bildentwürfe, noch keine GameMaker-Ressourcen. Die Freischaltung über Talent oder Ausrüstung ist nicht festgelegt oder implementiert. Die Phaseneffekte behalten teilweise Transparenz und folgen nicht zwingend der 24-Farben-Palette der regulären Richtungsstreifen.

## Prüfung und Umfang

**PASS:** 368 Richtungs-PNGs vorhanden und lesbar; erwartete Dateizahl je Klasse und Richtung; 160×160-Zellraster; binäre Transparenz; höchstens 24 opake Farben.

**PASS:** Zusätzlich sind 72 Stufenstreifen vorhanden und lesbar; jeder misst 800×160 Pixel mit fünf 160×160-Zellen und transparenter Bildfläche in jedem Frame. 15 Roh-Storyboards messen jeweils 1536×1024 Pixel. Die Stufeneffekte können halbtransparent sein.

Ein GameMaker-Import, Build oder Laufzeittest fand nicht statt, da dieses Paket ausschließlich Bilddateien und Quellen für die spätere Übergabe enthält.