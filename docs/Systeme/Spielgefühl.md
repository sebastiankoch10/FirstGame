---
tags: [system, kampf, spielgefuehl]
updated: 2026-12-19
---
# Spielgefühl

## Zweck
Seit 19.12.2026 (K76, Nutzer: „Spielgefühl nach modernem Standard“; Soll in [[Kampf & Begegnungen]] 9): Kurzstopp des ganzen Bildes, ein gemeinsames Bildschirmwackeln mit Obergrenze und Einstellung, das Wegkippen besiegter Gegner. Nur Bild und Zeitablauf: keine Position, kein Schaden, kein Balancing-Wert.

## Dateien und Funktionen
- `scripts/game_feel` (Präfix `gf_`):
  - **Kurzstopp:** `gf_freeze(s)` hält die Welt höchstens 60 ms an (`GF_FREEZE_MAX`, Feld `global.gf_freeze_until` in `current_time`). Auslöser: eine Elite fällt (`ObjectMonster` Step), ein Boss fällt (`boss_reward_once`), ein schwerer Treffer am Spieler (`player_receive_damage`: Untergrenze ab 20 % oder ein Fünftel des Lebens). Nie bei normalen Kills.
  - Während des Kurzstopps verlassen die Steps der Welt ihr Bild sofort: `ObjectController` (vor `boss_world_step`, Menüs und HUD laufen weiter), `ObjectMonster`, `ObjectBossMonster`, Geschosse, Pickups, Partikel, Truhe, Spawner, Schwerthitbox, Knochenreste. `ObjectPlayer` schreibt in dieser Zeit gedrückte Rolle und Sprung in den Eingabepuffer ([[Spieler & Bewegung]]). Die Bossuhren stehen gemeinsam still (G1).
  - **Bildschirmwackeln:** `gf_shake_add(trauma)` ist die einzige Quelle. Die Summe bleibt ≤ 1, der Ausschlag ist `GF_SHAKE_MAX` (10 Welteinheiten) × Trauma², „Schwach“ die Hälfte; `gf_step` lässt es mit 1,8 je Sekunde abklingen. Es verschiebt nur die Kamera (`ObjectPlayer` Step im 2D-Bild, `w3_camera_follow` in der 3D-Welt), nie die Welt. Quellen: Treffer am Spieler (0,2 + 1,5 × Anteil des Lebens, höchstens 0,6; Gift- und Nebelticks ohne Untergrenze bleiben fast ruhig), Elite fällt 0,45, Boss fällt 0,8.
  - **Einstellung „Bildschirmwackeln“:** `gf_shake_level` / `gf_shake_cycle` / `gf_shake_label` (Aus, Schwach, Normal) → [[Speichern & Einstellungen]].
  - **Wegkippen:** `gf_corpse_add(e)` merkt sich beim Tod Sprite, Bild, Größe und Schlagrichtung; `gf_corpses_draw` (aus `feedback_draw`, `ObjectController` Draw_73) kippt das Bild in 0,2 s um bis zu 80° in Schlagrichtung, das erste Drittel weiß (Nebel), danach blendet es aus, während `fx_enemy_death` den Körper zerspringen lässt. Höchstens 14 zugleich. Nicht für Zwilling und Brut der Bosse und nicht für Skelette, die eigene Reste hinterlassen.
- `scripts/combat_feedback`: Trefferpause und Zucken (`hit_reaction`, `enemy_hitstop_begin`) → [[Gegner & Spawns]].
- `scripts/audio_manager`: Töne für Krit, Kill, Elite-Kill und die steigende Tonhöhe beim Aufsammeln → [[Audio]].

## Abhängigkeiten
- Wird von `ObjectController`, `ObjectPlayer`, `ObjectMonster`, `boss_combat`, `gameplay` (`player_receive_damage`), `combat_feedback` und `world3d` aufgerufen.
- Liest `hit_dir` der Gegner (`ObjectMonster` Create, gesetzt von `hit_reaction`).
- Tests: Harnesses, die einen Boss im selben Bild töten und gleich danach Steps ausführen, setzen `global.gf_freeze_until=0` (`feature_harness`, `world_harness`).

## Bekannte Probleme
- Ungetestet im Spiel: Stärke des Wackelns und Dauer des Wegkippens sind Gestaltungswerte vom 19.12.2026; Abnahme durch den Nutzer offen.
- Das umkippende Bild wird nach dem Licht gezeichnet und ist daher nicht vom Szenenlicht getönt (kurz und weiß, fällt kaum auf).
