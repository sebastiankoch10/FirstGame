# Hydra A · Elementköpfe

[Drei Startköpfe](startkoepfe.png) · [Alle sieben Elemente](alle_elemente.png)

Die Kopfgeometrie A verbreitert Schnauze und Kiefer im bestehenden Blender-Kopf. Die Schuppen sind je Element voll eingefärbt, einschließlich Stirn, Schnauze, Kiefer und Halsansatz. Jede [Palette](paletten.json) hat genau drei Schuppentöne mit dunklen Fugen. Die Skala orientiert sich am Technikbuch. Blitz verwendet ein tieferes Blau als Eis und hebt sich über seine blasse Leuchtfarbe ab. Der Grünanteil gehört zur Windpalette.

| Phase | Verwendete Köpfe in Kopfindex-Reihenfolge |
|---|---|
| Start | Eis, Blitz, Dunkelheit |
| 4 Köpfe | Eis als vierter Kopf |
| 5 Köpfe | Blitz als fünfter Kopf |

Die Bögen liegen unter den Spiel-IDs `fire`, `ice`, `lightning`, `wind`, `earth`, `light`, `dark`. Je Element gibt es `closed.png` und `open.png` mit jeweils 32 transparenten Zellen à 250 × 250 px in 8 Spalten und 4 Zeilen. Die Drehrichtung läuft zeilenweise ab 0 wie bei der eingebauten Hydra. Die beiden gemeinsamen weißen Bögen `glow_closed.png` und `glow_open.png` liefern Augen und Kehle für die bestehende Elementtönung. [koepfe.json](koepfe.json) enthält Ursprung, Mundpunkte und Halsradius.

## Rendern und prüfen

Blender 5.3 erzeugt die markierten Kopf- und Leuchtbilder aus der bestehenden Hydra-Quelle. Python mit NumPy und Pillow exportiert die Bögen in diesen Ordner. Der Blender-Zielordner liegt temporär.

```powershell
$blender = 'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe'
$render = Join-Path $env:TEMP 'FirstGame-Hydra-A-Elementkoepfe'
& $blender -b --factory-startup --python-exit-code 1 -P tests/tools/bosses/build_hydra.py -- $render --form-a
python FirstGame_ArtPack/bosses/hydra_2026-12/formstudien/elementkoepfe/ausgeben.py --source $render
python FirstGame_ArtPack/bosses/hydra_2026-12/formstudien/elementkoepfe/ausgeben.py --check
```

**PASS** für sieben Farbpaletten, 32 Richtungen je Kieferstellung, Alpha, Leuchtmasken und Übereinstimmung der Anschlusspunkte mit den eingebauten Kopfpositionen. **NOT RUN** für Einbau und Wiedergabe im Spiel.
