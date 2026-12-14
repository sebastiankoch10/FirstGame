---
tags: [system, audio]
updated: 2026-12-14
---
# Audio

## Zweck
Musik (ein Thema mit Variante, seit 29.11.) und Soundeffekte mit zentralem Mixer.

## Wichtige Dateien
- `scripts/audio_manager`:
  - `fg_sfx`: höchstens 16 Cues gleichzeitig, 2 je Cue; wichtige Cues (seit 09.12. auch `player_hit`, vorher im Gedränge oft übersprungen) laufen immer. Wiederholte, nicht wichtige Cues variieren die Tonhöhe um ±5 % (deterministisch, ohne Zufall).
  - **Schichten (seit 14.12., K63):** Ein Cue nennt einen Baustein oder mehrere mit „+“ (`f_nova+e_fire_cast`); alle erklingen zusammen, jede Schicht mit `min(1, 1,2/√Schichten)`. Die Variante folgt der Zahl der Anfragen, Wiederholungen klingen also verschieden. 32 Audiokanäle.
  - `fg_audio_cues`: alte Cue-Namen der Aufrufstellen → Bausteine. `fg_rec_slot`: Varianten eines Bausteins (`sfx_rec_<baustein>_<n>`). `fg_cue_layers`: Schichten eines Cues, einmal aufgelöst und zwischengespeichert. Ein Cue ohne Baustein bleibt still.
  - `fg_form_cue(k, el, sid, cue)`: Auslöser einer Formfähigkeit (`forms.gml`) = Körper der Form + Element (`fg_el_slot`, ohne Element Stahl); Wesen der Beschwörung sprechen mit eigener Stimme. Die Treffer und Auslöser in den Formskripten (`scripts/form_*`) nennen ihren Elementbaustein direkt.
  - `fg_music_set` mit Überblendung, Lautstärken, Ton im Hintergrund
  - Musikabsenkung: in der Pause auf 45 %; solange eine Bossgefahr in der Warnphase ist, weich auf 72 % (`danger_duck`), damit Warntöne herausstechen ([[Bosse]]).
- Dateien: `sounds/` (registriert), `Audio/` (Quellen). Die Umgebungsklänge von Sumpf und Ruinen (`amb_fg_swamp`, `amb_fg_ruins`) sind seit 02.12. nicht mehr registriert; Quellen in `Audio/Ambience/`.

- **Musik (seit 29.11., Prototypen von Codex):** `mus_fg_level1_main` (Hauptthema, Schleife 177 s) und `mus_fg_level1_phase25` (Variante, 87 s) als Ogg sind die einzige Musik; `mus_fg_menu`, `mus_fg_level` und `mus_fg_boss` sind entfernt (Nutzerentscheidung). `fg_music_set` spielt das Hauptthema im Titel und im Level und wechselt im Bosskampf nicht mehr; derselbe Titel läuft über den Wechsel Titel → Run ohne Neustart weiter. `level_music_asset` (`scripts/level_worlds`) wählt die Variante, sobald der Wald sich schließt (Minute 25), mit 2,5 s Überblendung (`fade_time`).
  - Bau: `python Audio/Sources/build_level1_music.py [--check]` aus `FirstGame_ArtPack/audio/level1_music_concept_2026-11/renders/GameMaker_Import_Review/`: Kreuzblende von 3 s zwischen Ende und Anfang für die Schleife, Pegel wie die übrige Musik, Ogg über das ffmpeg der GameMaker-Runtime.
  - **Ersatzlieferung, Revision vom 07.12., bereit zum Einbau:** `Audio/Music/wald_2026-12/` enthält „Mondpilzpfad“ (137,1429 s) und „Das Tor im Nebel“ (68,5714 s) als Ogg-Schleifen bei 112 BPM im 4/4-Takt für dieselben Ressourcennamen. Kick und Synthbass der späten Fassung setzen nach der 2,5-s-Überblendung ein. Reproduzierbar mit `Audio/Sources/compose_wald_music.py` und `wald_samples.json`. Klingende Prüfung im Spiel steht aus.


## Klänge aus echten Aufnahmen (K63, 14.12.2026)
- **Quelle:** Sonniss GDC Game Audio Bundles 2015–2024 (lizenzfrei, ohne Namensnennung; nicht als Einzeldateien öffentlich weitergeben, nicht für KI-Training). Kein Klang stammt aus einem anderen Spiel.
- **Werkzeuge** (`Audio/Sources/`, Ablauf in `Audio/README.md`):
  - `sonniss.py`: Verzeichnis aller 7366 Dateien der 69 Teile, lädt einzelne Dateien per Bereichsanfrage, Zwischenspeicher außerhalb von Git.
  - `recorded_slots.py` (was ein Baustein darstellen soll), `recorded_picks.py` (gewählte Aufnahmen, Takes, Länge, Pegel).
  - `build_recorded_sfx.py analyze|build|prune|check`: findet die Einzelschläge, schneidet, pegelt und registriert `sfx_rec_*` (IDE-Ordner Audio/Recorded); `check` meldet auch jeden Cue des Codes, der stumm bliebe.
  - `listen_page.py`: Hörseite alt gegen neu unter `%LOCALAPPDATA%\FirstGame-Tests\hoerprobe\`.
- **Quellenbuch:** `Audio/Recorded/sources.json`, je Datei Teil der Sammlung, Originaldatei, Take, Ausschnitt, Prüfsumme.
- **Bausteine (91, zusammen 186 Klänge, 1–3 Varianten):** Waffen `w_*`, Elemente `e_<steel|fire|ice|bolt|wind|earth|light|dark>_<cast|hit|big>`, Formen `f_*`, Tiere `b_*`, Lauf und Oberfläche, Drache, Hydra, Sumpf.
- **Ersetzt:** die berechneten Klänge `sfx_fg_*` vom 22.11., 01.12. (8-Bit) und 07.12. samt ihren Skripten (`compose_cues_2026_12.py`, `compose_samurai_heavy.py`, `compose_hydra.py`, `compose_boss_v2.py`, `compose_combat_cues.py`, `compose_spell_v2.py`) und Quell-WAVs. `compose.py` bleibt nur als Quelle der alten Musik.

## Abhängigkeiten
[[Level & Welten]] (Musik und Ambience je Level) · [[Speichern & Einstellungen]] · [[UI, HUD & Menüs]]

## Bekannte Probleme
- Die Klänge aus echten Aufnahmen hat der Agent nicht gehört; die Hörabnahme durch den Nutzer steht aus ([[Bugs & Ideen]]).
- Lautstärken (Gesamt, Musik, Effekte) werden seit 26.11. in `firstgame_audio.ini` gespeichert und beim Start geladen (`fg_audio_init`, `fg_audio_cycle_volume`).
