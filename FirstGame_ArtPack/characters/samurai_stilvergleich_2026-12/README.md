# Samurai für Claude Code · Godot 4.8

**Stand 23.12.2026 (Nutzer):** Arcade ist gelöscht. Diorama bleibt hier liegen und ist **nicht im Spiel** (gerendertes 3D-Modell, widerspricht der 2D-Figurenregel). Was unten zu Arcade oder zum Einbau steht, ist Verlauf.

**Auftrag für die Übergabe, 22.12.2026**

Vergleiche [Arcade und Diorama in Bewegung](animation.html). Unter [Standbilder](index.html) liegen fünf frühere Stilentwürfe mit dem heutigen Spiel als Maßstab. Die beiden ausgewählten Figuren wurden für alle Blickrichtungen und Bewegungen neu modelliert. Die beiden Originalzeichnungen in `quelle/` sind die gestalterischen Vorlagen. Die spielnahen Aufnahmen des Ergebnisses sind Arcade (gelöscht), [Diorama](diorama_tempel.png) und [zehn Posen pro Stil](Bewegungen.png).

**Stand** · Zwei alternative Sprite-Pakete zur Einbindung. Kein Paket ist als Spielstandard ausgewählt oder persönlich abgenommen. Die Zeichnungen im Größenvergleich zeigen das Konzept. Die Animationen verwenden die fertigen Tafeln auf einem festen Godot-Hintergrund. Die Tempel-PNGs der Pakete zeigen echte Zeichnung über die Figuren-Shader im isolierten Godot-Test. Bewegung durch die Welt, Schatten, Sprunghöhe, Effekte und Spielregeln bleiben Aufgaben des Spiels.

## Einbau

1. Im gewählten Ordner `arcade/` oder `diorama/` alle fünf gleichnamigen Paare aus PNG und JSON nach `godot/assets/figures/` kopieren. Pro Variante nur fünf Seiten laden. Die Quellen, Webseite und Beispielbilder bleiben im ArtPack. Die alten `samurai.*` können während der Umstellung unangetastet bleiben. `tests/tools/godot/import_assets.py` baut noch die klassische Samurai. Für einen dauerhaften Neuimport den gewählten Satz dort separat berücksichtigen.
2. `python tests/tools/godot/run.py import` ausführen. Verlustfrei, keine Mipmaps, kein Größenlimit. Godot legt seine eigenen Importdateien an.
3. In `godot/scripts/view/world_view.gd` für die Samurai die bestehende Einrichtung von `hero_batch` und `hero_ghost` anpassen. Die Arkanistin bleibt im eigenen Zweig. Beide Batches brauchen exakt dieselben Seiten in derselben Reihenfolge.

```gdscript
var style := "arcade" # or "diorama"
var pages := []
for suffix in ["a", "b", "c", "d", "e"]:
    pages.append("samurai_" + style + "_" + suffix)
var pixel := style == "arcade"
var k := 1.0 if pixel else 0.5
hero_batch.setup(pages, 10, FigureBatch.SHADER if pixel else FigureBatch.PAINTED, k)
hero_ghost.setup(pages, 1, FigureBatch.GHOST, k)
```

4. Die Größe beim Anlegen kompensiert die Auflösung der Tafeln. Bei 1080p wird ein Arcade-Pixel mit zwei Bildpunkten und ein Diorama-Pixel mit einem Bildpunkt gezeichnet. Beide teilen den Fußpunkt. Die fünf Höhen im Standvergleich sind Versuche. Eine zusätzliche Größenänderung am Laufzeitmodell müsste für Figur, Schattenriss und Nachbilder gemeinsam erfolgen. Die Trefferregeln bleiben unverändert.
5. In `godot/scripts/ui/ui.gd` die Zeile `Ui.FIGURES["samurai"]` auf `["samurai_arcade_a", 4.0, true]` oder `["samurai_diorama_a", 2.0, false]` legen. `idle_down` steht jeweils auf Seite a. Titel, Pause und Klassenauswahl auf Platz und Lesbarkeit prüfen.

| Eigenschaft | Arcade | Diorama |
|---|---|---|
| Dateistamm | `samurai_arcade_` | `samurai_diorama_` |
| Blatt mit 16 × 16 Zellen | 2048 × 1792 | 4096 × 3584 |
| Zelle | 128 × 112 | 256 × 224 |
| Ursprung ab oben links | (64, 77) | (128, 154) |
| Kanten | harte Kontur | gefiltert mit weichem Rand |

## Animationsvertrag

Jeder Satz enthält 1.280 Bilder. Jede Aktion hat acht eigene Ansichten in der Reihenfolge von `U.DIR_NAMES` ab rechts über rechts oben gegen den Uhrzeigersinn. Keine Spiegelung. Die JSON-Datei je Tafel trägt unter `anims` für jeden Schlüssel `aktion_richtung` den ersten Index und die Anzahl. Zeilenweise ab 0. Für die Kombination über mehrere Seiten `FigurePages.cells()` und `add()` verwenden. Der Seitenanteil des Bildindexes bleibt auch für Nachbilder erhalten.

| Seite | Aktionen und Bilder je Richtung |
|---|---|
| a | `idle`, `walk`, `run` je 8 · `turn`, `jump_start` je 4 |
| b | `jump`, `fall`, `dive`, `landing`, `slide`, `hurt` je 4 · `dodge` 8 |
| c | `hit1`, `hit2`, `hit3`, `death` je 8 |
| d | `hit4`, `hit5`, `hit6`, `spin_run` je 8 |
| e | `hit7`, `hit8`, `hit9`, `charge` je 8 |

**Hiebe** · `godot/scripts/sim/heavy.gd` liefert die Uhr. Im Samurai-Zweig der Ansicht die Nummer des aktuellen Hiebs `H.k` verwenden. Die Vorlage setzt `hero.attack_sheet` bei Hieb 5 auf 8. Das würde den eigenen Gegenschnitt überspringen. Hieb 8 hat zwei Schnitte ab Index 2 und 4, alle übrigen Hiebe treffen ab Index 3. Für das Aufladen vor dem Finale auf Index 2 in die Schleife wechseln und anschließend mit Index 3 von `hit9` fortfahren. Beispiel im laufenden Angriffs-Zweig von `world_view.gd` mit dessen Variablen

```gdscript
var pose := H.pose_frame()
var charging := H.k == 9 and pose == 2
var action := "charge" if charging else "hit%d" % H.k
c = hero_batch.cells(action, U.dir8(hero.attack_direction))
if charging:
    pose = int((H.clock - H.starts[2]) * 8.0 / 60.0) % int(c[1])
frame = c[0] + clampi(pose, 0, int(c[1]) - 1)
flip = c[2]
```

**Weitere Zustände** · Laufen wie bisher an `hero.travel` binden. Im Stand passen vier Bilder pro Sekunde. Für Sprung, Rolle, Rutschen und Landung die jeweilige vorhandene Zustandszeit auf die Anzahl der Bilder verteilen. Bei Tod am Schlussbild halten. Der Trefferzweig zeigt derzeit nur das erste Bild, hier die restliche Zeit von `hurt_flash` auswerten. Gehen, Drehung, Sprungvorbereitung und Wirbellauf sind ergänzende Folgen ohne eigenen automatischen Abruf im bisherigen Godot-Code. `spin_run` enthält den ganzen Körper. Während eines Hiebs haben die Treffergesten Vorrang. Beim Absprung keinen zusätzlichen Eingabeverzug einführen.

**Trefferpunkte** · Die zuschaltbare Anzeige in beiden HTML-Dateien gilt für die ruhende Heldin in der aufgenommenen Szene. Türkis markiert die Bodenprobe am Fußpunkt. Gelb zeigt `Hero.BODY_R` für Bewegung und Kontakt. Rosa zeigt nur den projizierten Geschosskern mit `Hero.CORE_H` und `Hero.CORE_R`. Die Flugbahnprüfung berücksichtigt zusätzlich den Geschossradius und beim Sprung die Höhe. Umhang, Schwert und Zopf gehören nicht zum Kern. Die Vorschau simuliert keinen Kampf.

## Neu erzeugen und prüfen

`quelle/figur.gd` enthält Geometrie, Materialien, Gelenke und Posen. `quelle/export.gd` rendert die Tafeln und prüft freie Ränder, belegte Zellen, Bewegung und die Griffposition. Die zwei Konzept-PNGs sind Referenzen. Der Renderer läuft mit Grafikgerät. In PowerShell vom Projektstamm aus

```powershell
$env:SAMURAI_DIR = (Resolve-Path 'FirstGame_ArtPack/characters/samurai_stilvergleich_2026-12').Path
$godot = 'C:/Godot/Godot_v4.8-stable_win64_console.exe'
& $godot --path godot --windowed --resolution 256x256 --position 0,20000 --disable-vsync --script "$env:SAMURAI_DIR/quelle/export.gd" -- probe
& $godot --path godot --windowed --resolution 256x256 --position 0,20000 --disable-vsync --script "$env:SAMURAI_DIR/quelle/export.gd" -- build
```

`build` schreibt beide PNG/JSON-Sätze neu. `probe` liefert nur Kontaktbögen im Testordner. Für den gemeinsamen Test in einer separaten Kopie des Godot-Projekts beide Sätze unter `assets/figures/` importieren. Mit dem Pfad dieser Kopie in `$kopie` ausführen

```powershell
& $godot --path $kopie --headless --import
& $godot --path $kopie --windowed --resolution 1920x1080 --position 0,20000 --fixed-fps 60 --script "$env:SAMURAI_DIR/quelle/pruefen.gd" -- background mute campaign=2 nogen seed=45 scene pack=3 noweapon
```

Der Test prüft den realen Figurenlader einschließlich Schattenriss und speichert Aufnahmen unter `%LOCALAPPDATA%/FirstGame-Tests/godot/stilprobe/`. Nach dem späteren Einbau im Spiel zusätzlich `python tests/tools/godot/run.py test` und Aufnahmen mit allen neun Hieben, Konter, Lauf, Sprung, Wasser, verdeckter Figur und Menüs prüfen. Die persönliche Sichtung beider Alternativen steht aus.
