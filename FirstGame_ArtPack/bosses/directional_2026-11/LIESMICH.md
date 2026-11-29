# Boss-Richtungs- und Animationsquellen

Generierte Bildquellen für die freigegebenen Boss-Designs:
- Zwillingshexen: vereinfachter Flugentwurf; Feuer- und Eisschwester als getrennte Figuren.
- Drache: bestehendes Modell beibehalten, erste grüne Farbvariante.
- Sumpfbehemoth: zweite/mittlere Designvariante.

## Atlas-Aufbau

Alle Dateien sind PNG-Quellatlanten. Die beabsichtigten Richtungsreihen laufen von oben nach unten:

down, down_left, left, up_left, up, up_right, right, down_right.

Die Dateien pose_atlas_8x8.png enthalten je Richtung acht Aktionsposen. Die Spalten sind in den Ordnern wie folgt belegt:

| Figur | Spalten von links nach rechts |
|---|---|
| Feuerhexe | Schweben, Flug, schneller Dash, Feuerzauber laden, Feuerprojektil, Feuerring, Treffer/Phasenreaktion, Niederlage |
| Eishexe | Schweben, Flug, schneller Dash, Frostzauber laden, Eisspeer, Frostwelle, Treffer/Phasenreaktion, Niederlage |
| Drache | Atmen/Idle, Vorrücken, Drehen/Laden, Bodenangriff laden, Feueratem laden, Feueratem, Treffer/Phasenreaktion, Niederlage |
| Sumpfbehemoth | Atmen/Idle, Laufen, Sporen laden, Sporenstoß, Hieb laden, Hiebtreffer, Trefferreaktion, Niederlage |

Die Zyklusatlanten flugzyklus_8x4.png, feuerzauber_8x4.png, frostzauber_8x4.png, laufzyklus_8x4.png, feueratem_8x4.png und sporenangriff_8x4.png haben acht Richtungsreihen und vier aufeinanderfolgende Frames je Reihe. In treffer_niederlage_8x8.png bilden Spalten 1–4 den Trefferzyklus und Spalten 5–8 die Niederlage.

## Dateien

- zwillingshexen/feuerhexe/: Posen, Flugzyklus, Feuerzauber, Treffer/Niederlage.
- zwillingshexen/eishexe/: Posen, Flugzyklus, Frostzauber, Treffer/Niederlage.
- drache/: Posen, Laufzyklus, Feueratem, Treffer/Niederlage.
- sumpfbehemoth/: Posen, Laufzyklus, Sporenangriff, Treffer/Niederlage.

## Übergabe und bekannte Grenzen

Diese 16 Dateien sind die unbearbeiteten Bildgenerator-Quellen und wurden nicht in GameMaker importiert. Die Atlanten sind noch nicht in einzelne Sprite-Streifen zerlegt; ihre Bildabmessungen variieren. Vor dem Zuschneiden bitte jede Quelle visuell auf Zellgrenzen, Anker und Transparenz prüfen. Dateinamen beschreiben die vorgesehene Atlasbelegung, sie garantieren kein pixelgenaues Raster.

Vorhandene Boss-Effekte können als Ausgangspunkt weitergenutzt werden:
- Hexen/Behemoth: ../boss_v2/sources/
- Drache: ../dragon_boss/sources/

Es wurden keine vorhandenen Boss-Sprites oder GameMaker-Ressourcen überschrieben.
