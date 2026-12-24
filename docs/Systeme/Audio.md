---
tags: [system, audio]
updated: 2026-12-24
---
# Audio

## Zweck
Musik (seit K74, 18.12.: Titel, ein Stück je Welt, zwei Bossthemen im Wechsel, ein Endbossthema) und Soundeffekte mit zentralem Mixer.

## Wichtige Dateien
- `scripts/audio_manager`:
  - `fg_sfx`: höchstens 16 Cues gleichzeitig, 2 je Cue; wichtige Cues (seit 09.12. auch `player_hit`, vorher im Gedränge oft übersprungen) laufen immer. Wiederholte, nicht wichtige Cues variieren die Tonhöhe um ±5 % (deterministisch, ohne Zufall).
  - **Schichten (seit 14.12., K63):** Ein Cue nennt einen Baustein oder mehrere mit „+“ (`f_nova+e_fire_cast`); alle erklingen zusammen, jede Schicht mit `min(1, 1,2/√Schichten)`. Die Variante folgt der Zahl der Anfragen, Wiederholungen klingen also verschieden. 32 Audiokanäle.
  - `fg_audio_cues`: alte Cue-Namen der Aufrufstellen → Bausteine. `fg_rec_slot`: Varianten eines Bausteins (`sfx_rec_<baustein>_<n>`). `fg_cue_layers`: Schichten eines Cues, einmal aufgelöst und zwischengespeichert. Ein Cue ohne Baustein bleibt still.
  - `fg_form_cue(k, el, sid, cue)`: Auslöser einer Formfähigkeit (`forms.gml`) = Körper der Form + Element (`fg_el_slot`, ohne Element Stahl); Wesen der Beschwörung sprechen mit eigener Stimme. Die Treffer und Auslöser in den Formskripten (`scripts/form_*`) nennen ihren Elementbaustein direkt.
  - `fg_music_set` mit Überblendung, Lautstärken, Ton im Hintergrund
  - Musikabsenkung: in der Pause auf 45 %; solange eine Bossgefahr in der Warnphase ist, weich auf 72 % (`danger_duck`), damit Warntöne herausstechen ([[Bosse]]).
- Dateien: `sounds/` (registriert), `Audio/` (Quellen). Die Umgebungsklänge von Sumpf und Ruinen (`amb_fg_swamp`, `amb_fg_ruins`) sind seit 02.12. nicht mehr registriert; Quellen in `Audio/Ambience/`.

- **Musik (seit K74, 18.12.2026, Nutzer 17.12.: „Musik, mach alles neu“, nur freie Lizenzen, von Menschen gemacht; seit 24.12.2026 auch eigene Stücke aus dem lokalen Musikmodell, nächster Punkt):** acht Stücke von Kevin MacLeod (incompetech.com), Lizenz Creative Commons BY 4.0. Die Namensnennung steht im Titelmenü unter „Musik und Lizenzen“ (`music_credits`, `music_credit_line`).
  - `mus_fg_title` „Crusade“ (Titelmenü); je Welt `mus_fg_wald` „Willow and the Light“, `mus_fg_tempel` „Temple of the Manes“, `mus_fg_schrein` „Shadowlands 1 - Horizon“, `mus_fg_nebelgrat` „Lord of the Land“ (`level_music_asset`: `mus_fg_<w3_key>`, sonst der Wald).
  - Bosskämpfe: `mus_fg_boss_a` „Clash Defiant“ und `mus_fg_boss_b` „Volatile Reaction“ im Wechsel (`boss_music_asset`, `global.boss_music_n` zählt die Kämpfe in `boss_spawn`); der Endboss eines Levels (`dwp_final`) `mus_fg_endboss` „Five Armies“. Seit K74 hat der Bosskampf wieder eigene Musik (ersetzt die Entscheidung vom 29.11.).
  - Bau: `Audio/Sources/build_music.py build` lädt die MP3s in einen Zwischenspeicher außerhalb von Git, pegelt auf −16 LUFS und schreibt Ogg (q4, 44,1 kHz) nach `sounds/mus_fg_*` (IDE-Ordner Audio/Music); `check` vergleicht Stücke, Ressourcen und Namensnennung. Zusammen etwa 24 MB.
  - Entfernt mit K74: die Waldmusik von Codex (`mus_fg_level1_main`, `mus_fg_level1_phase25`, `Audio/Music/wald_2026-12/`, `compose_wald_music.py`, `wald_samples.json`) und die Reste der Musik vom November (`compose.py`, `import_sounds.py`, Partituren, `Audio/manifest.json`, `Audio/Music/*.wav`, `tests/tools/validate_audio.py`). Die Variante ab Minute 25 entfällt.
  - Gehört hat der Agent die Stücke nicht; Auswahl nach Titel, Stimmung und Länge, Pegel gemessen. Hörabnahme offen ([[Bugs & Ideen]] K74).
- **Geschichte (Godot, 23.12.2026):** `st_knock` (drei Schläge an eine schwere Tür) und `st_bell` (tiefe Glocke, eine verlangsamte Aufnahme) aus Sonniss-Aufnahmen, erzeugt von `Audio/Sources/build_godot_sfx.py`. Eine große Glocke klingt nur am wahren Ende ([[Geschichte & Welt]] 6), nirgends sonst. Nicht gehört, nicht abgenommen.
- **Stimmen des Chors (Godot, Nutzer 24.12.2026: „Ja, Chor und Schreie“):** echte Männerstimmen und ein Kirchenchor aus Sonniss-Aufnahmen, erzeugt von `Audio/Sources/build_godot_sfx.py chor_`. Fünf Schreie sind über ihr Tempo auf Töne des d-Moll-Akkords gestimmt, den der Kirchenchor singt. `chor_sing` (leiser Gesang, alle 8,8 s im Kampf), `chor_cry` (alle zusammen: Eintritt, Ankündigung großer Attacken), `chor_scream` (ein Kopf: Biss, Kreuzatem), `chor_whisper` (Atemholen, Nebel), `chor_groan` (ein Kopf wacht auf), `chor_drown` (Vernichtungsangriff und Tod: sechs nacheinander, dann der Siebte über allen). Sie ersetzen in Godot `hydra_roar` und `hydra_hiss`; die Vorlage behält ihre Klänge. Vom Agenten nicht gehört, Hörabnahme offen.
- **Eigene Musik aus dem lokalen Musikmodell (Nutzer 24.12.2026):** ACE-Step 1.5 (MIT-Lizenz, 10 GB, `C:\BildKI\ComfyUI_windows_portable\ComfyUI\models\checkpoints\ace_step_1.5_turbo_aio.safetensors`) läuft in der [[Bild-KI]] (derselbe Server; beide Modelle passen nicht zugleich in den Grafikspeicher, deshalb reiht sich das Werkzeug nur in eine leere Warteschlange ein oder mit `--warten`). `python tests/tools/musik/lied.py machen NAME --stil "…" [--text DATEI] [--sekunden 120] [--bpm 96] [--tonart "D minor"] [--varianten 2]` schreibt Original (FLAC), Hörfassung (MP3) und Herkunft (JSON: Stil, Text, Samen) nach `C:\BildKI\musik`; ohne `--text` ist das Stück instrumental, der Stil wird auf Englisch beschrieben. `lied.py einbauen NAME_SAMEN KEY` pegelt wie die übrigen Stücke auf −16 LUFS und schreibt `godot/assets/music/KEY.ogg`, die Herkunft nach `Audio/Music/ki/KEY.json`; danach `run.py import` und eine neue Welt in `WORLDS` von `godot/scripts/view/music.gd` eintragen. `lied.py liste` zeigt, was es gibt. Stand 24.12.: Werkzeug gebaut, ein Probestück von 40 s in 26 s erzeugt; im Spiel ist noch kein eigenes Stück, die beiden Wüstenlevel spielen das Stück des Walds.
- **Godot-Fassung (K81 Paket 7 Teil 1, 22.12.2026):** dieselben acht Stücke als `godot/assets/music/<name>.ogg` (`tests/tools/godot/import_assets.py music`), gespielt von `godot/scripts/view/music.gd` (`Music`, ein Knoten unter der Wurzel, der den Szenenwechsel überdauert) auf dem Kanal `Musik` der Einstellungen. Regeln wie `fg_music_set` und `fg_audio_tick`: Titel, Stück der Welt (sonst Wald), Bossthemen im Wechsel, Endbossthema für den Boss der Minute 30, nach Tod oder Sieg still; dasselbe Stück spielt über einen Wechsel weiter, ein neues blendet über (2,5 s im selben Zusammenhang, sonst 0,65 s); 45 %, solange ein Fenster oder die Pause den Lauf hält, weich 72 %, solange eine Bossgefahr warnt. Anders als die Vorlage zählt `Bosses.fights` die Kämpfe je Lauf (jeder Lauf beginnt mit „Clash Defiant“). Aufnahmen und Tests (`mute`) spielen keine Musik. Namensnennung im Titel unter „Musik und Lizenzen“ (`Music.CREDITS`, `CREDIT_LINE`, geprüft gegen `music_credits`).


## Klänge aus echten Aufnahmen (K63, 14.12.2026)
- **Quelle:** Sonniss GDC Game Audio Bundles 2015–2024 (lizenzfrei, ohne Namensnennung; nicht als Einzeldateien öffentlich weitergeben, nicht für KI-Training). Kein Klang stammt aus einem anderen Spiel.
- **Werkzeuge** (`Audio/Sources/`, Ablauf in `Audio/README.md`):
  - `sonniss.py`: Verzeichnis aller 7366 Dateien der 69 Teile, lädt einzelne Dateien per Bereichsanfrage, Zwischenspeicher außerhalb von Git.
  - `recorded_slots.py` (was ein Baustein darstellen soll), `recorded_picks.py` (gewählte Aufnahmen, Takes, Länge, Pegel).
  - `build_recorded_sfx.py analyze|build|prune|check`: findet die Einzelschläge, schneidet, pegelt und registriert `sfx_rec_*` (IDE-Ordner Audio/Recorded); `check` meldet auch jeden Cue des Codes, der stumm bliebe.
  - `listen_page.py`: Hörseite alt gegen neu unter `%LOCALAPPDATA%\FirstGame-Tests\hoerprobe\`.
- **Quellenbuch:** `Audio/Recorded/sources.json`, je Datei Teil der Sammlung, Originaldatei, Take, Ausschnitt, Prüfsumme.
- **Töne für das Treffergefühl (seit 19.12.2026, K76):** Cues `crit_hit` (`k_crit`, in `apply_attack_damage` bei einem Krit), `enemy_kill` (`k_kill`, jeder normale Kill; vorher `enemy_death`), `elite_kill` (`k_elite+enemy_death`, wichtig), `roll_ready`, `heartbeat` (seit Paket 4 bei wenig Leben aus `hc_step`). Schnelles Aufsammeln steigt in der Tonhöhe: `fg_sfx` zählt `pickup` innerhalb von 0,5 s hoch (`pick_streak`, je Schritt +3 %, höchstens +36 %).
- **Bausteine (96, zusammen 195 Klänge, 1–3 Varianten):** Waffen `w_*`, Elemente `e_<steel|fire|ice|bolt|wind|earth|light|dark>_<cast|hit|big>`, Formen `f_*`, Tiere `b_*`, Lauf und Oberfläche, Drache, Hydra, Sumpf; seit 19.12.2026 (K76) `roll_ready` (Rolle wieder bereit), `k_crit`, `k_kill`, `k_elite` (Krit, Kill, Elite-Kill) und `heartbeat` (wenig Leben). Gebaut mit dem Python, in dem `soundfile` und `scipy` liegen (auf diesem Rechner `C:\Program Files\Python310\python.exe`).
- **Ersetzt:** die berechneten Klänge `sfx_fg_*` vom 22.11., 01.12. (8-Bit) und 07.12. samt ihren Skripten (`compose_cues_2026_12.py`, `compose_samurai_heavy.py`, `compose_hydra.py`, `compose_boss_v2.py`, `compose_combat_cues.py`, `compose_spell_v2.py`) und Quell-WAVs. `compose.py`, die Quelle der alten Musik, ist seit K74 entfernt.

## Abhängigkeiten
[[Level & Welten]] (Musik und Ambience je Level) · [[Speichern & Einstellungen]] · [[UI, HUD & Menüs]]

## Bekannte Probleme
- Die Klänge aus echten Aufnahmen hat der Agent nicht gehört; die Hörabnahme durch den Nutzer steht aus ([[Bugs & Ideen]]).
- Lautstärken (Gesamt, Musik, Effekte) werden seit 26.11. in `firstgame_audio.ini` gespeichert und beim Start geladen (`fg_audio_init`, `fg_audio_cycle_volume`).
- Godot: Wird das Programm beendet, während ein Stück spielt, meldet Godot in der Konsole „resources still in use at exit“ (die Wiedergabe des Stücks ist noch nicht abgebaut); ohne Folgen.
