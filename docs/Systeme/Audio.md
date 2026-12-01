---
tags: [system, audio]
updated: 2026-12-01
---
# Audio

## Zweck
Musik (ein Thema mit Variante, seit 29.11.) und Soundeffekte mit zentralem Mixer.

## Wichtige Dateien
- `scripts/audio_manager`:
  - `fg_sfx`: höchstens 16 Stimmen, 2 je Cue. Wiederholte, nicht wichtige Cues variieren die Tonhöhe um ±5 % (deterministisch, ohne Zufall).
  - `fg_music_set` mit Überblendung, Lautstärken, Ton im Hintergrund
  - Musikabsenkung: in der Pause auf 45 %; solange eine Bossgefahr in der Warnphase ist, weich auf 72 % (`danger_duck`), damit Warntöne herausstechen ([[Bosse]]).
- Dateien: `sounds/` (registriert), `Audio/` (Quellen). Ambience: `amb_fg_swamp`, `amb_fg_ruins`.

- **Musik (seit 29.11., Prototypen von Codex):** `mus_fg_level1_main` (Hauptthema, Schleife 177 s) und `mus_fg_level1_phase25` (Variante, 87 s) als Ogg sind die einzige Musik; `mus_fg_menu`, `mus_fg_level` und `mus_fg_boss` sind entfernt (Nutzerentscheidung). `fg_music_set` spielt das Hauptthema im Titel und im Level und wechselt im Bosskampf nicht mehr; derselbe Titel läuft über den Wechsel Titel → Run ohne Neustart weiter. `level_music_asset` (`scripts/level_worlds`) wählt die Variante, sobald der Wald sich schließt (Minute 25), mit 2,5 s Überblendung (`fade_time`).
  - Bau: `python Audio/Sources/build_level1_music.py [--check]` aus `FirstGame_ArtPack/audio/level1_music_concept_2026-11/renders/GameMaker_Import_Review/`: Kreuzblende von 3 s zwischen Ende und Anfang für die Schleife, Pegel wie die übrige Musik, Ogg über das ffmpeg der GameMaker-Runtime.


## Klänge vom 01.12.2026
- `Audio/Sources/compose_cues_2026_12.py` erzeugt deterministisch neue Klänge (WAV, Sound-Ressource, Eintrag in `Audio/manifest.json`); geladen in `fg_audio_bank` (Liste „cues of 01.12.2026“). Bisher: `ui_place` (Editor des Talentbaums, kurz, dumpf, leise).

## Abhängigkeiten
[[Level & Welten]] (Musik und Ambience je Level) · [[Speichern & Einstellungen]] · [[UI, HUD & Menüs]]

## Bekannte Probleme
- Die Klänge sind programmatisch synthetisierte Prototypen; kein Hörtest.
- Lautstärken (Gesamt, Musik, Effekte) werden seit 26.11. in `firstgame_audio.ini` gespeichert und beim Start geladen (`fg_audio_init`, `fg_audio_cycle_volume`).
