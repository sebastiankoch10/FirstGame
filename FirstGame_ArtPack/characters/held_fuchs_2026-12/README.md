# Held und Arkanistin mit Fuchs

Stand: 03.12.2026. Entwurfswahl des Nutzers: Held = Entwurf 1, Arkanistin/Fuchs = Entwurf 3. Dieses Paket enthält 32 PNGs: zwei Dreier-Entwurfstafeln, zwölf Held-Bögen, zwölf Arkanistin-Bögen und sechs eigenständige Fuchs-Bögen. Keine GameMaker-Ressourcen, kein Import.

| Ordner | Inhalt | Trefferbild | Ursprung / Raster | Offen |
|---|---|---|---|---|
| `entwuerfe/` | Je eine Tafel mit 3 Designs × 4 Ansichten (12 Ansichten pro Tafel) | Keine; die letzte Ansicht ist eine Kampfhaltung | Präsentationsgrafiken, keine Sprite-Zellen | Die gewählten Designs sind die Referenz für die Bögen. |
| `held/` | 12 Aktionsbögen: stehen, gehen, laufen, drehen, springen, fallen, landen, Ausweichrolle, Hechtsprung, Slide, Treffer, Tod | Kein Nutzerurteil pro Einzelbogen | ImageGen-Canvases 1086×1448 bis 1254×1254 px; 160×160-Zellgrenzen nicht vermessen | Zellzuschnitt, Fußanker y=144, Körperhöhe 82–84 px und Bewegungsfolge fachlich prüfen. |
| `arkanistin/` | 12 Aktionsbögen mit denselben Bewegungsarten wie beim Helden | Kein Nutzerurteil pro Einzelbogen | Canvases 887×1774 bis 1983×793 px; Raster nicht bestätigt | Bewegungsfolge, Zellgrenzen, Randfarben und einheitliche Figurgröße vor jeder Nutzung überarbeiten. |
| `fuchs/` | 6 eigene Bögen: stehen, laufen, Sprung zum Ziel, Schweifgeste, Treffer und gemeinsame Rolle mit der Arkanistin | Kein Nutzerurteil pro Einzelbogen | Zielgröße 40 px Körperhöhe je 160×160-Zelle; nicht vermessen | Weitere Richtungs-/Aktionsbögen fehlen; Schweifglühen und gemeinsame Rolle sind nicht in saubere Einzelatlanten getrennt. |

## Bildmaße und Ursprung

Die ImageGen-Ausgabe hat die angeforderten Atlasmaße nicht eingehalten. Die PNGs sind lesbare Konzepttafeln, keine technisch verifizierten Sprite-Atlanten. Canvasgrößen und erkennbare Zellteilungen unterscheiden sich; es wurde nichts zugeschnitten, umskaliert oder an einen Ursprung gesetzt. Ziel bleibt: Held/Arkanistin 82–84 px, Fuchs 40 px, Zelle 160×160, Füße auf y=144. Je Datei stehen die gemessenen PNG-Maße in den Unterordner-README-Dateien.

## Ursprung

`entwuerfe/held_entwuerfe.png` ist die Referenz für den langhaarigen Helden mit einer schweren Morgensternkugel an Kette. `entwuerfe/arkanistin_fuchs_entwuerfe.png` ist die Referenz für die violett gekleidete Arkanistin mit großem Stab und separatem dunkellila Fuchs. Die Samurai ist Größen- und Stilreferenz. Commit `184be04e` enthielt nur den Talentbaum-Entwurf, keine Charakterbilder.

## Trefferbild, Ursprung und Status

Die gewählten Identitäten sind die erste Spalte der Held-Entwurfstafel und die dritte Spalte der Arkanistin/Fuchs-Tafel. Alle nachfolgenden Bögen stammen aus eigenständiger ImageGen-Erzeugung nach dieser Wahl. Kein Einzelbogen wurde vom Nutzer geprüft oder freigegeben. Keine externen Spielgrafiken wurden übernommen.

## Fehlend / nicht abgeschlossen

- Technisch korrekte, konsistente 160×160-Atlanten mit überprüften 8 Richtungen und Ankerpunkten.
- Saubere Körperbögen ohne Effektpixel und ohne Artefakte; bisherige Bildgenerierung kann unerwünschte Leucht- und Randpixel enthalten.
- Auto-Hit-Posen und Effekte liegen separat unter `../hits_2026-12/` und `../../vfx/attacken_2026-12/`; deren Raster-/Atlaskonformität ist ebenfalls nicht bestätigt.
