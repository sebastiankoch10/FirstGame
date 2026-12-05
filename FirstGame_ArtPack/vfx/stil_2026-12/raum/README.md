# Effekte im Raum

Grafikquellen für Claudes Übergabe vom 06.12.2026. Ein Kunstpixel entspricht einer Welteinheit und belegt 2 × 2 Dateipixel im Bogen. Die Schichten jedes Bogens teilen sich Zellmaß und Ursprung. Die Reihen im Manifest laufen von oben nach unten, die Zeit von links nach rechts.

- **Boden** enthält die flach projizierten Formen mit dem Tiefenfaktor 0,8. Glut, Rune oder Riss liegen um den gemeinsamen Ansatzpunkt.
- **Ferne, Kern und Nähe** sind die getrennten aufrechten Anteile. Fliegende Formen nutzen den im jeweiligen Manifest angegebenen Anker. Die Laufzeit platziert und färbt die Teile einzeln.
- Die Ruhe-, Treffer- und Nachklangbilder sind in den einzelnen Manifesten bezeichnet. PNG-Dateien mit dem Präfix `quelle_` sind die Bildentwürfe zur Herstellung. Kontaktbögen sind Vorschauen.

Die Quellen wurden mit integriertem ImageGen entworfen und auf der Weltrastergröße mit getrennten Vorder-, Kern-, Rück- und Bodenteilen ausgearbeitet. Die Prompts stehen je Form im Manifest. Glutbetten, Glyphen, Pfeile und die kleinsten Partikel wurden direkt auf dem Weltraster ausgearbeitet.

## Prüfen und erneut erzeugen

Vom Projektordner aus, mit Python, Pillow und NumPy. `--paket` wählt 1, 2 oder 3. `--build` erzeugt die dazugehörigen Bögen, Manifeste und den Kontaktbogen neu. Der reine Prüflauf liest die abgelegten Importbögen.

```text
python FirstGame_ArtPack/vfx/stil_2026-12/raum/bauen.py --paket 1
```

Die Prüfung erfasst RGBA, Zellraster, vollständig transparente Pixel, Farbtreppe, belegte Zeitbilder und Abstand zur Zellkante. Die Kontaktbögen zeigen nebeneinander liegende Phasen und ausgewählte Einzelebenen. GameMaker-Import und Laufzeitprüfung liegen beim Einbau.
