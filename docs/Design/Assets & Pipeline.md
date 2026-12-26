---
tags: [design, verbindlich, assets, pipeline, struktur]
updated: 2026-12-26
status: verbindlich (Fachgebiet Asset-Organisation, Namen, Arbeitsablauf)
---
# Assets & Pipeline

Rang 2 unter [[Leitbild]]. *Bestand, Namen und Anforderungen der GameMaker-Fassung sind am 25.12.2026 mit ihr entfallen (letzter Stand: Commit `281da458b`).*

## 1. Begriffe

| Begriff | Bedeutung | Beispiel |
|---|---|---|
| **Quelle** | Original, aus dem etwas erzeugt wird. Wird nicht von Hand verändert. | `FirstGame_ArtPack/world3d/`, `FirstGame_ArtPack/helden_2026-12/` |
| **Referenz** | Vorbild oder Konzepttafel, kommt nicht ins Spiel | `FirstGame_ArtPack/references/`, `auswahl_2026-12/` |
| **Erzeugt** | Von einem Werkzeug geschrieben, jederzeit neu erzeugbar | `godot/assets/`, `godot/data/abilities.json` |
| **Temporär** | Aufnahmen und Logs. Gehört nicht ins Repo. | `%LOCALAPPDATA%\FirstGame-Tests\godot` |

## 2. Wo was liegt

| Ordner | Inhalt |
|---|---|
| `FirstGame_ArtPack/` | Quellgrafik und Referenzen; Ordner und Rollen in ihrem `README.md`, Pfade für Werkzeuge nur in `tests/tools/assets/art_paths.py` (`--check` prüft sie) |
| `Audio/` | Werkzeuge, Quellenbuch und Herkunft der Klänge und Stücke ([[Audio]]) |
| `godot/assets/` | fertige Grafik und Klänge: `figures/`, `world/<welt>/`, `ui/`, `fonts/`, `fx/`, `sfx/`, `music/` |
| `C:\BildKI\` | lokale Bild-KI und Musikmodell mit ihren Arbeitsordnern, außerhalb von Git ([[Bild-KI]]) |

## 3. Oberfläche und Schriften
- **Schriften** in `godot/assets/fonts/`: Barlow, Barlow Condensed, Cinzel, Alegreya Sans und Alegreya Italic (Sätze der Geschichte), je mit `OFL-<Familie>.txt` (SIL Open Font License 1.1; die Lizenz liegt dem Spiel bei).
- **Rahmen, Schiefer, Runensteine, Heldinnen** (seit 26.12.2026): `tests/tools/ui/metal.py`, `runes.py`, `portraits.py`; die Vorlagen malt die lokale Bild-KI. **Bilder der Zauber:** `tests/tools/bildki/zauberbilder.py` (`paint`, `sheet`, `pack`) nach `godot/assets/ui/spell/`, je Zauber eines; der Satz zum Malen steht im Skript.
- **Gezeichnete Teile** der Oberfläche (Pfeil, Zeichen): Quelle ist `tests/tools/ui/ui_kit_pieces.html` (HTML und SVG), Werkzeug `tests/tools/ui/ui_kit.py`. Kein Teil wird von Hand nachbearbeitet.

## 4. Lizenzen und fremdes Material
- `reference/octopath/` und `reference/dragonquest/` liegen nur lokal (gitignored): fremde Bildschirmfotos als Qualitätsrichtung. Nie committen, nie pushen, nie ins Spiel einbinden, nichts daraus nachbauen.
- Klänge aus den Sonniss-Sammlungen: frei nutzbar, aber nie als einzelne Dateien öffentlich weitergeben und nicht für KI-Training. Musik von Kevin MacLeod: CC BY 4.0, Namensnennung im Titel ([[Audio]]).

## 5. Arbeitsablauf für neue Grafik und Klänge
1. **Quelle ablegen** in `FirstGame_ArtPack/` (bzw. `Audio/`), mit Herkunft: Werkzeug, Prompt oder Vorlage, Datum, Lizenz bzw. eigene Erstellung; Pfad in `art_paths.py` eintragen.
2. **Erzeugen nur per Skript** (reproduzierbar), Ausgabe nach `godot/assets/`, danach `python tests/tools/godot/run.py import`.
3. **Prüfen:** die betroffenen Tests (`run.py test only=<Name>`), bei Sichtbarem eine Aufnahme (`shot`, `record`, `frames`); Abnahme nach [[Qualitätsstandard]].
4. **Dokumentieren:** Systemnotiz bzw. Designdokument.

**Figuren** malt die lokale Bild-KI nach der Standardtafel ([[Visuelles Leitbild & Animation]] 4.7), Welten entstehen in Blender ([[Welt 3D]]).

**Verboten:** erzeugte Dateien von Hand nachbearbeiten, Grafik ohne Quelle einchecken, alte Projektgrafiken als Ersatz verwenden. **Löschen:** Nicht mehr Gebrauchtes darf weg, aber nur in Git Versioniertes und nach kurzer Auflistung; Unversioniertes nur nach Rückfrage.
