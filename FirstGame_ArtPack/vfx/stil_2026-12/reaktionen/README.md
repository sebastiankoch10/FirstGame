# Elementreaktionen — Grafiklieferung 05.12.2026

Alle zwölf beauftragten Gruppen einschließlich Zündmoment und drei Zusatzformen sind als Quellen geliefert: **15 Ordner,81 Ebenen-PNGs**. Drei neutrale Ebenen, feste2px-Kunstpixel, keine Rangblöcke und kein Haki. Originale eingebaute Imagegen-Erzeugung mit genehmigter Python-Aufbereitung; keine API/CLI-Generierung. Noch nicht importiert.

[Kontaktübersicht](uebersicht.png)

| Ordner | Zweck |
|---|---|
| [zuendung](zuendung/README.md) | sieben Elementzeilen, vier Körperphasen |
| [gewitterwolke](gewitterwolke/README.md) | Blitz + Wind: dunkle Wolke über dem Spieler. Höhe und Folgen setzt Claude. Der senkrechte Schlag ist separat unter gewitterwolke_schlag geliefert. |
| [gewitterwolke_schlag](gewitterwolke_schlag/README.md) | Ein Blitz von der Gewitterwolke zum Boden, 150 Welteinheiten = 300 Dateipixel hoch; kleiner Einschlag. Ansatz am Einschlag, Cloud-Ursprung darüber. |
| [dampf](dampf/README.md) | Feuer + Eis: niedriger rollender Dampf, Radius 70 Welteinheiten; zentraler Körper im Kern, rückwärtige und vordere Randrollen in Ferne/Nähe. |
| [zerspringen](zerspringen/README.md) | Eis + Blitz: eine körpergroße Eisschale springt zu unregelmäßigen Platten und Splittern auseinander. Kein Gegnerkörper wird mitgezeichnet. Das bewegte Einzelgeschoss liegt unter eissplitter. |
| [eissplitter](eissplitter/README.md) | Ein einzelner Eissplitter, 16 Welteinheiten = 32 Dateipixel lang, zeigt nach rechts. Vier Glanzphasen. Diese geringe Größe ist beauftragt, nicht versehentlich verkleinert. |
| [ueberladung](ueberladung/README.md) | Feuer + Blitz: kompakter Einschlag, Radius 80 Welteinheiten, mit stärker verzweigten elektrischen Kernen. Kein Haki-Kranz. |
| [richtspruch](richtspruch/README.md) | Blitz + Licht: senkrechter Himmelsblitz, 240 Welteinheiten = 480 Dateipixel hoch, kleiner Einschlag am Fuß. Kein vom Spiel losgelöster Warnkreis. |
| [magma](magma/README.md) | Feuer + Erde: aufgebrochene niedrige Kruste, enge glühende Adern, Radius 70 Welteinheiten. Zentraler Boden im Kern; rückwärtiger und vorderer Rand getrennt. |
| [schneesturm](schneesturm/README.md) | Eis + Wind: treibende Schnee-/Eispartikel in einem flachen Band um eine offene Mitte, Radius 60 Welteinheiten. Der vorhandene wirbel wird nicht ersetzt oder neu gezeichnet. |
| [seelenflamme](seelenflamme/README.md) | Feuer + Dunkel: körpernahe dunkle Flamme; schlanke helle Risse im dunklen Material. Keine Schutzhülle und kein deckender Gegnerkörper. Sprungform separat unter seelenflamme_sprung. |
| [seelenflamme_sprung](seelenflamme_sprung/README.md) | Einzelne Seelenflamme zeigt nach rechts; der Bogenflug selbst, Höhe und Zielbewegung werden von Claude gesetzt. Keine eingezeichnete Flugbahn und kein Bodenschatten. |
| [leerenriss](leerenriss/README.md) | Blitz + Dunkel: Einbruch nach innen mit gerichteten Bruchstücken und leerem Fokus am Boden, Radius 160 Welteinheiten; keine nach außen expandierende Warnscheibe. |
| [sonnenfeuer](sonnenfeuer/README.md) | Feuer + Licht: helle Sonnenflamme am Gegner, kleine aufwärts gerichtete Zungen. Zum Spieler fliegende Heilfunken macht Claude; sie werden nicht zusätzlich gezeichnet. |
| [prisma](prisma/README.md) | Eis + Licht: kurzer Kristallblitz am Ziel mit drei kurzen Brechungsglanzstücken. Die verbindenden Strahlen bleiben die vorhandene kette. Die erste rundliche Quelle ist verworfen; maßgeblich ist quelle_prisma_korrigiert_imagegen.png. |

## K72 · 18.12.2026

[Animierte Farbvorschau der sechs Reaktionen und ihrer Fusionen](k72_vorschau.gif) · Die Vorschau zeigt die Ebenen mit den Spielpaletten bei 10 Bildern pro Sekunde. Die Platzierung im Spiel steht noch aus.

Sandhose, Lichtschwingen, Spuk, Bergkristall, Erdgrab und Finsternis haben je drei Ebenen und einen eigenen Kontaktbogen. `python tests/tools/art/build_k72.py` berechnet die Posen direkt auf dem Kunstpixelraster. Die Streifen sind neutral. Die beiden Farbnummern stehen unter `elements` in der jeweiligen `lieferung.json`.

- Mit 10 Bildern pro Sekunde vier Spalten `an`, acht Spalten Schleife und vier Spalten `aus` spielen. Für die Fusion ersetzt `fusion` den Einlauf. Der Zündmoment ist Spalte 3 (ab 1). Beide Elemente laufen dort zusammen.
- Anker bei 50 % Breite und 75 % Höhe auf den Boden setzen. Die Lichtschwingen gehören hinter die Figur. Beim Kristall wandern Splitter nach innen, im Auslauf brechen die Facetten auf. Beim Erdgrab wird die Figur zwischen Ferne und Nähe abgesenkt.
- Zusatzstreifen `sandhose_aufschlag` einmal am Landepunkt spielen. `spuk_zeichen` hat 16 × 16 px und folgt dem Kopf. Der Kontaktbogen je Hauptform zeigt Anlauf, zwei Schleifenphasen, Fusionskontakt und Auslauf.
- PASS für Raster, Grautreppe, Alpha und Zellränder. Import und Laufzeit am 19.12. PASS mit 48 Bildern aus `record_scene.py techrx --ability 72 --level 1 --class Mage`. Die persönliche Abnahme von Farbe und Timing sowie die Prüfung des Tons stehen aus.

## Reproduzieren und prüfen

```powershell
python FirstGame_ArtPack/vfx/stil_2026-12/reaktionen/prepare_zuendung.py --build
python FirstGame_ArtPack/vfx/stil_2026-12/reaktionen/prepare_reactions.py --build
python FirstGame_ArtPack/vfx/stil_2026-12/reaktionen/prepare_zuendung.py
python FirstGame_ArtPack/vfx/stil_2026-12/reaktionen/prepare_reactions.py --check
```

Die Helfer schreiben ausschließlich die neuen Reaktionsordner. Einzelne Namen vor `--build` begrenzen den zweiten Helfer. Vollständige Prompts und Quellen sind in `zuendung/quellen.json`, `quellen_liste.json` und den Einzelmanifesten versioniert. Die Zündquelle Wind besitzt geprüfte ungleiche Zeilengrenzen; der Schneesturm eine dokumentierte Übergangsphase. Die erste Prisma-Quelle wird nicht verwendet.

**PASS:** docs (QA-Runner), neue Format-/Maßprüfungen, unabhängige Werkzeug-/technische Sichtprüfung; bei Dauerformen alle WebP-Phasen gesichtet. Die Loop-Metrik ist eine Heuristik, kein Laufzeitnachweis. **NOT RUN:** GameMaker-Import und Laufzeitprüfung. Kein Spielcode, keine GameMaker-Ressourcen, keine Farben/Spielwerte und kein Push.

Feuersturm (`wirbel`), Gletscher (`welle_boden`), Erdung (`ring_nova`) und Seelenfrost (`formen/eisgeist`) bleiben unverändert. Keine ältere offene Grafiklieferung wurde zusätzlich abgearbeitet. Claude übernimmt Einbau, Farben, Licht, Höhe, Zeichenreihenfolge und Treffer-/Tonsynchronität; persönliche Abnahme nur durch den Nutzer.
