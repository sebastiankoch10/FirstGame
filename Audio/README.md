# FirstGame – Audio

Stand: 25.12.2026. Maßgeblich für das Ist ist `docs/Systeme/Audio.md`, für das Soll `docs/Design/Fähigkeiten, VFX & Audio.md` Abschnitt 5.

## Effekte: echte Aufnahmen (seit 14.12.2026)

- **Quelle:** Sonniss GDC Game Audio Bundles 2015–2024. Lizenz: lizenzfrei, auch kommerziell, ohne Namensnennung, im Spiel mitlieferbar. **Verboten:** die Klänge als einzelne Dateien öffentlich weitergeben und sie für KI-Training nutzen. Das Repository ist privat (Nutzer 14.12.2026).
- **Bausteine:** Ein Baustein ist ein Klang mit bis zu vier Varianten, Datei `godot/assets/sfx/<baustein>_<n>.wav` (Mono, 44,1 kHz, 16 Bit); `slots.json` daneben nennt die Varianten. Gruppen:
  - `w_*` Waffen (Schwert, Samurai, Magier, Bogen, Armbrust),
  - `e_<element>_<cast|hit|big>` Elemente (Stahl, Feuer, Eis, Blitz, Wind, Erde, Licht, Dunkelheit),
  - `f_*` Körper der Formen, `b_*` Tierstimmen,
  - Lauf und Oberfläche (`player_hit`, `level_up`, `ui_click` …), Drache, Hydra und Sumpfbehemoth.
- **Quellenbuch:** `Recorded/sources.json` nennt je Datei den Teil der Sammlung, die Originaldatei, den Ausschnitt und eine Prüfsumme.
- **Im Spiel:** Welche Klänge zu einem Ereignis gehören, steht in `godot/scripts/fx/fx.gd`.

## Werkzeuge (`Sources/`)

| Datei | Zweck |
|---|---|
| `sonniss.py` | Verzeichnis aller Dateien der Sammlungen (`index`, `find <Wörter>`); lädt einzelne Dateien per Bereichsanfrage, ohne die Archive herunterzuladen. Zwischenspeicher `%LOCALAPPDATA%\FirstGame-Audio\sonniss\`, außerhalb von Git. |
| `recorded_slots.py` | Was jeder Baustein darstellen soll, mit Such- und Ausschlusswörtern. |
| `recorded_picks.py` | Die gewählten Aufnahmen je Baustein: Bibliothek, Datei, Takes, Länge, Pegel. |
| `build_recorded_sfx.py` | `analyze` (Takes je Quelle), `build` (schneiden, pegeln, nach `godot/assets/sfx/` schreiben), `check` (jeder Klang hat Datei und Quelle). |
| `build_godot_sfx.py` | Klänge der Geschichte und Stimmen des Chors. |

```powershell
python Audio/Sources/sonniss.py index
python Audio/Sources/build_recorded_sfx.py build
python Audio/Sources/build_recorded_sfx.py check
```

Danach `python tests/tools/godot/run.py import`.

## Musik (seit 18.12.2026, K74)

- Acht Stücke von Kevin MacLeod (incompetech.com), Lizenz **Creative Commons BY 4.0**: frei nutzbar, auch kommerziell, mit Namensnennung. Die Namensnennung steht im Titelmenü unter „Musik und Lizenzen“ (`Music.CREDITS` in `godot/scripts/view/music.gd`).
- `Sources/build_music.py` nennt Stück und Einsatzort (Titel, je Welt, zwei Bossthemen im Wechsel, Endboss). `build` lädt die MP3s in einen Zwischenspeicher außerhalb von Git (`%LOCALAPPDATA%\FirstGame-Work\music-cache`), pegelt auf −16 LUFS und schreibt Ogg nach `godot/assets/music/`; `check` vergleicht Stücke, Dateien und die Namensnennung im Spiel. Braucht ffmpeg.

```powershell
python Audio/Sources/build_music.py build
python Audio/Sources/build_music.py check
```

- Ein neues Stück: Zeile in `TRACKS`, `build`, Zeile in `Music.CREDITS`. Eigene Stücke: `tests/tools/musik/lied.py`, Herkunft unter `Music/ki/`.
- `Ambience/` enthält die Umgebungsklänge von Sumpf und Ruinen; im Spiel nicht verwendet.
