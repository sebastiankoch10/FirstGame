---
tags: [system, audio]
updated: 2026-12-09
---
# Audio

## Zweck
Musik (ein Thema mit Variante, seit 29.11.) und Soundeffekte mit zentralem Mixer.

## Wichtige Dateien
- `scripts/audio_manager`:
  - `fg_sfx`: höchstens 16 Stimmen, 2 je Cue; wichtige Cues (seit 09.12. auch `player_hit`, vorher im Gedränge oft übersprungen) laufen immer. Wiederholte, nicht wichtige Cues variieren die Tonhöhe um ±5 % (deterministisch, ohne Zufall).
  - `fg_music_set` mit Überblendung, Lautstärken, Ton im Hintergrund
  - Musikabsenkung: in der Pause auf 45 %; solange eine Bossgefahr in der Warnphase ist, weich auf 72 % (`danger_duck`), damit Warntöne herausstechen ([[Bosse]]).
- Dateien: `sounds/` (registriert), `Audio/` (Quellen). Die Umgebungsklänge von Sumpf und Ruinen (`amb_fg_swamp`, `amb_fg_ruins`) sind seit 02.12. nicht mehr registriert; Quellen in `Audio/Ambience/`.

- **Musik (seit 29.11., Prototypen von Codex):** `mus_fg_level1_main` (Hauptthema, Schleife 177 s) und `mus_fg_level1_phase25` (Variante, 87 s) als Ogg sind die einzige Musik; `mus_fg_menu`, `mus_fg_level` und `mus_fg_boss` sind entfernt (Nutzerentscheidung). `fg_music_set` spielt das Hauptthema im Titel und im Level und wechselt im Bosskampf nicht mehr; derselbe Titel läuft über den Wechsel Titel → Run ohne Neustart weiter. `level_music_asset` (`scripts/level_worlds`) wählt die Variante, sobald der Wald sich schließt (Minute 25), mit 2,5 s Überblendung (`fade_time`).
  - Bau: `python Audio/Sources/build_level1_music.py [--check]` aus `FirstGame_ArtPack/audio/level1_music_concept_2026-11/renders/GameMaker_Import_Review/`: Kreuzblende von 3 s zwischen Ende und Anfang für die Schleife, Pegel wie die übrige Musik, Ogg über das ffmpeg der GameMaker-Runtime.
  - **Ersatzlieferung, Revision vom 07.12., bereit zum Einbau:** `Audio/Music/wald_2026-12/` enthält „Mondpilzpfad“ (137,1429 s) und „Das Tor im Nebel“ (68,5714 s) als Ogg-Schleifen bei 112 BPM im 4/4-Takt für dieselben Ressourcennamen. Kick und Synthbass der späten Fassung setzen nach der 2,5-s-Überblendung ein. Reproduzierbar mit `Audio/Sources/compose_wald_music.py` und `wald_samples.json`. Klingende Prüfung im Spiel steht aus.


## Klänge vom 01.12.2026
- `Audio/Sources/compose_cues_2026_12.py` erzeugt deterministisch 30 Klänge im 8-Bit-Stil (Rechteck, Dreieck, gehaltenes Rauschen, grobe Stufen; WAV, Sound-Ressource, Eintrag in `Audio/manifest.json`). Neue Namen lädt `fg_audio_bank` (Liste „cues of 01.12.2026“): `ui_place` (Editor, kurz, dumpf, leise), `life_lost`, `dragon_roar`, `dragon_beam`, `dragon_volley`, `dragon_wall`. Ersetzt unter gleichem Namen: alle übrigen Drachenklänge, `mage_*`, `ranger_*`, `sword_swing`, `sword_hit`, `skill_101/103/104/113/114/118`.
- `compose.py` und `compose_spell_v2.py` überspringen diese Namen; `compose_class_dragon.py` ist entfernt (ganz ersetzt). Stimmung des Drachen nach Ridley und den Metroids aus Super Metroid, nichts übernommen; erste Fassung, Codex kann einzelne Klänge ersetzen.

## Klänge vom 07.12.2026 (schwere Hiebe und Schläge)
- `Audio/Sources/compose_samurai_heavy.py [--check]` erzeugt mit numpy/scipy sechs Klänge in voller Auflösung statt 8-Bit (WAV, Sound-Ressource, Eintrag in `Audio/manifest.json`): `heavy_swing`, `heavy_hit`, `heavy_ring` (drei Schichten des Samurai-Hiebs), `heavy_warn`, `heavy_slam` (Gegner, Kategorie Enemies), `heavy_counter` (perfektes Ausweichen). `fg_audio_bank` lädt sie (Liste in `scripts/audio_manager`). Erste Fassung des Agenten, Hörabnahme offen ([[Fähigkeiten, VFX & Audio]] 5).
- `Audio/Sources/compose_hydra.py [--check]` (07.12.) erzeugt ebenso 18 Klänge der Hydra (Kategorie Bosses, `sfx_fg_hydra_*`): `hydra_rise`, `hydra_slam`, `hydra_ice`, `hydra_bolt`, `hydra_dark`, `hydra_dive`, `hydra_swell`, `hydra_wave`, `hydra_bubble`, `hydra_geyser`, `hydra_burst`, `hydra_charge`, `hydra_beam`, `hydra_hiss`, `hydra_bite`, `hydra_roar`, `hydra_mist`, `hydra_flood`; Hilfen aus `compose_samurai_heavy.py`, Liste in `scripts/audio_manager`. Hörabnahme offen ([[Bosse]] „Hydra“).

## Abhängigkeiten
[[Level & Welten]] (Musik und Ambience je Level) · [[Speichern & Einstellungen]] · [[UI, HUD & Menüs]]

## Bekannte Probleme
- Die Klänge sind programmatisch synthetisierte Prototypen; kein Hörtest.
- Lautstärken (Gesamt, Musik, Effekte) werden seit 26.11. in `firstgame_audio.ini` gespeichert und beim Start geladen (`fg_audio_init`, `fg_audio_cycle_volume`).
