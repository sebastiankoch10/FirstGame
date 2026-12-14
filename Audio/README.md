# FirstGame – Audio

Stand: 14.12.2026 (K63). Maßgeblich für das Ist ist `docs/Systeme/Audio.md`, für das Soll `docs/Design/Fähigkeiten, VFX & Audio.md` Abschnitt 5.

## Effekte: echte Aufnahmen (seit 14.12.2026)

- **Quelle:** Sonniss GDC Game Audio Bundles 2015–2024. Lizenz: lizenzfrei, auch kommerziell, ohne Namensnennung, im Spiel mitlieferbar. **Verboten:** die Klänge als einzelne Dateien öffentlich weitergeben und sie für KI-Training nutzen. Das Repository ist privat (Nutzer 14.12.2026).
- **Bausteine:** Ein Baustein ist ein Klang mit bis zu vier Varianten, Ressource `sfx_rec_<baustein>_<n>` (Mono, 44,1 kHz, 16 Bit, IDE-Ordner Audio/Recorded). Gruppen:
  - `w_*` Waffen (Schwert, Samurai, Magier, Bogen, Armbrust),
  - `e_<element>_<cast|hit|big>` Elemente (Stahl, Feuer, Eis, Blitz, Wind, Erde, Licht, Dunkelheit),
  - `f_*` Körper der Formen, `b_*` Tierstimmen,
  - Lauf und Oberfläche (`player_hit`, `level_up`, `ui_click` …), Drache, Hydra und Sumpfbehemoth.
- **Quellenbuch:** `Recorded/sources.json` nennt je Datei den Teil der Sammlung, die Originaldatei, den Ausschnitt und eine Prüfsumme.
- **Im Spiel:** Ein Cue nennt einen Baustein oder mehrere, die zusammen erklingen (`scripts/audio_manager`, `fg_audio_cues`).

## Werkzeuge (`Sources/`)

| Datei | Zweck |
|---|---|
| `sonniss.py` | Verzeichnis aller Dateien der Sammlungen (`index`, `find <Wörter>`); lädt einzelne Dateien per Bereichsanfrage, ohne die Archive herunterzuladen. Zwischenspeicher `%LOCALAPPDATA%\FirstGame-Audio\sonniss\`, außerhalb von Git. |
| `recorded_slots.py` | Was jeder Baustein darstellen soll, mit Such- und Ausschlusswörtern. |
| `recorded_picks.py` | Die gewählten Aufnahmen je Baustein: Bibliothek, Datei, Takes, Länge, Pegel. |
| `build_recorded_sfx.py` | `analyze` (Takes je Quelle), `build` (schneiden, pegeln, Ressourcen schreiben und registrieren), `prune` (nicht mehr gewählte Klänge entfernen), `check` (auch: kein Cue des Codes bleibt stumm). |
| `listen_page.py` | Hörseite alt gegen neu mit Quellen, unter `%LOCALAPPDATA%\FirstGame-Tests\hoerprobe\`. Nicht veröffentlichen. |

```powershell
python Audio/Sources/sonniss.py index
python Audio/Sources/build_recorded_sfx.py build
python Audio/Sources/build_recorded_sfx.py check
python Audio/Sources/listen_page.py
```

GameMaker muss beim Bauen geschlossen sein oder danach „Neu laden“ wählen.

## Musik

- Im Spiel laufen nur `mus_fg_level1_main` und `mus_fg_level1_phase25`, seit 14.12.2026 die Waldmusik von Codex aus `Music/wald_2026-12/` (`Sources/compose_wald_music.py`), unverändert übernommen.
- `Sources/compose.py`, `import_sounds.py`, die Partituren `*.score.json`, `manifest.json` und `Music/menu|level|boss.wav` gehören zur Musik vom November, die seit 29.11.2026 keine Ressource mehr ist.
- `Ambience/` enthält die Umgebungsklänge von Sumpf und Ruinen, seit 02.12.2026 nicht registriert.
