# FirstGame – Audio

Stand: 18.12.2026 (K74). Maßgeblich für das Ist ist `docs/Systeme/Audio.md`, für das Soll `docs/Design/Fähigkeiten, VFX & Audio.md` Abschnitt 5.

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

## Musik (seit 18.12.2026, K74)

- Acht Stücke von Kevin MacLeod (incompetech.com), Lizenz **Creative Commons BY 4.0**: frei nutzbar, auch kommerziell, mit Namensnennung. Die Namensnennung steht im Titelmenü unter „Musik und Lizenzen“ (`music_credits` in `scripts/audio_manager`).
- `Sources/build_music.py` nennt Stück und Einsatzort (Titel, je Welt, zwei Bossthemen im Wechsel, Endboss). `build` lädt die MP3s in einen Zwischenspeicher außerhalb von Git (`%LOCALAPPDATA%\FirstGame-Work\music-cache`), pegelt auf −16 LUFS und schreibt Ogg nach `sounds/mus_fg_*`; `check` vergleicht Stücke, Ressourcen und die Namensnennung im Spiel. Braucht ffmpeg.

```powershell
python Audio/Sources/build_music.py build
python Audio/Sources/build_music.py check
```

- Ein neues Stück: Zeile in `TRACKS`, `build`, die Ressource in `FirstGame.yyp` registrieren (IDE-Ordner Audio/Music) und die Zeile in `music_credits` ergänzen.
- Die Waldmusik von Codex (14.12.) und die Musik vom November samt Werkzeugen sind mit K74 entfernt.
- `Ambience/` enthält die Umgebungsklänge von Sumpf und Ruinen, seit 02.12.2026 nicht registriert.
