---
tags: [system, audio]
updated: 2026-11-29
---
# Audio

## Zweck
Musik (Menü, Level, Boss) und Soundeffekte mit zentralem Mixer.

## Wichtige Dateien
- `scripts/audio_manager`:
  - `fg_sfx`: höchstens 16 Stimmen, 2 je Cue. Wiederholte, nicht wichtige Cues variieren die Tonhöhe um ±5 % (deterministisch, ohne Zufall).
  - `fg_music_set` mit Überblendung, Lautstärken, Ton im Hintergrund
  - Musikabsenkung: in der Pause auf 45 %; solange eine Bossgefahr in der Warnphase ist, weich auf 72 % (`danger_duck`), damit Warntöne herausstechen ([[Bosse]]).
- Dateien: `sounds/` (registriert), `Audio/` (Quellen). Ambience: `amb_fg_swamp`, `amb_fg_ruins`.

- **Musik Level 1 (seit 29.11., Prototypen von Codex):** `mus_fg_level1_main` (Hauptthema, Schleife 177 s) und `mus_fg_level1_phase25` (Variante, 87 s) als Ogg. `level_music_asset` (`scripts/level_worlds`) wählt die Variante, sobald der Wald sich schließt (Minute 25); `fg_music_set` blendet beim Wechsel innerhalb des Levels 2,5 s über (`fade_time`). `mus_fg_level` bleibt als Ressource und Rückfall.
  - Bau: `python Audio/Sources/build_level1_music.py [--check]` aus `FirstGame_ArtPack/audio/level1_music_concept_2026-11/renders/GameMaker_Import_Review/`: Kreuzblende von 3 s zwischen Ende und Anfang für die Schleife, Pegel wie die übrige Musik, Ogg über das ffmpeg der GameMaker-Runtime.

## Abhängigkeiten
[[Level & Welten]] (Musik und Ambience je Level) · [[Speichern & Einstellungen]] · [[UI, HUD & Menüs]]

## Bekannte Probleme
- Die Klänge sind programmatisch synthetisierte Prototypen; kein Hörtest.
- Lautstärken (Gesamt, Musik, Effekte) werden seit 26.11. in `firstgame_audio.ini` gespeichert und beim Start geladen (`fg_audio_init`, `fg_audio_cycle_volume`).
