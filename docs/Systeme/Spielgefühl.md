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
  - **Einstellung „Schadenszahlen“:** `gf_dmg_mode` / `gf_dmg_cycle` / `gf_dmg_label` (Alle, Zusammengefasst, Aus); die Zahlen selbst → [[Licht, Wetter & Effekte]] `damage_numbers_draw`.
  - **Wegkippen:** `gf_corpse_add(e)` merkt sich beim Tod Sprite, Bild, Größe und Schlagrichtung; `gf_corpses_draw` (aus `feedback_draw`, `ObjectController` Draw_73) kippt das Bild in 0,2 s um bis zu 80° in Schlagrichtung, das erste Drittel weiß (Nebel), danach blendet es aus, während `fx_enemy_death` den Körper zerspringen lässt. Höchstens 14 zugleich. Nicht für Zwilling und Brut der Bosse und nicht für Skelette, die eigene Reste hinterlassen.
- `scripts/hud_cues` (Präfix `hc_`, seit 19.12.2026, Soll in [[Kampf & Begegnungen]] 8): Lesbarkeit, alles im GUI über dem Bodenpunkt (`map_marker_gui`).
  - **Eine Kennzeichnung für Benutzbares:** `hc_marks_draw` (aus `hud_draw`) gibt Truhe, Arena (Tür, solange sie wartet), Wellenkreis, erkundbarem Fundort (mit Ring des Fortschritts), Elementkugel (`hc_track_orb` aus `element_orb_drop`) und Ausrüstung am Boden einen weichen Lichtring (`hc_glow`); näher als `HC_NEAR` (170) stehen Name und Aktion auf einer dunklen Plakette (`hc_plate`). Der Weg nach unten nutzt dieselben Teile ([[Karten & Etagen]]).
  - **Pfeile am Bildrand nur für aktuelle Ziele:** `hc_goal_arrow(x,y,Farbe,Wort)` für den offenen Weg nach unten („ABSTIEG“, `mev_portal_hint_draw`) und das Bosstor („BOSS“, `dwp_goal_arrow_draw` in `world_progression`, ersetzt den Pfeil an der Figur); liefert `true`, wenn das Ziel im Bild ist.
  - **Trefferrichtung:** `player_receive_damage` ruft `hc_hurt_add`: ein roter Bogen am Bildrand zur Quelle, 0,75 s (`HC_HURT_TIME`), höchstens vier. Die Quelle nennen Bossgeschosse und der schwere Schlag eines Gegners (`global.hc_hit_from`, gilt 40 ms); sonst zählt der nächste Gegner oder Boss bis 360 Einheiten, ohne einen kein Bogen.
  - **Wenig Leben:** unter 30 % (`HC_LOW_LIFE`) pulsiert der Bildrand rot (`hc_edges_draw`, vor dem HUD), `hc_step` (Controller, nach dem Kurzstopp) spielt den Herzschlag, schneller je weniger Leben ([[Audio]] `heartbeat`).
- `scripts/combat_feedback`: Trefferpause und Zucken (`hit_reaction`, `enemy_hitstop_begin`) → [[Gegner & Spawns]].
- `scripts/audio_manager`: Töne für Krit, Kill, Elite-Kill und die steigende Tonhöhe beim Aufsammeln → [[Audio]].

## Abhängigkeiten
- Wird von `ObjectController`, `ObjectPlayer`, `ObjectMonster`, `boss_combat`, `gameplay` (`player_receive_damage`), `combat_feedback` und `world3d` aufgerufen; `hud_cues` von `hud`, `map_events`, `world_progression`, `elements`, `foe_heavy` und `boss_combat`.
- Liest `hit_dir` der Gegner (`ObjectMonster` Create, gesetzt von `hit_reaction`).
- Tests: Harnesses, die einen Boss im selben Bild töten und gleich danach Steps ausführen, setzen `global.gf_freeze_until=0` (`feature_harness`, `world_harness`).

## Bekannte Probleme
- Ungetestet im Spiel: Stärke des Wackelns und Dauer des Wegkippens sind Gestaltungswerte vom 19.12.2026; Abnahme durch den Nutzer offen.
- Das umkippende Bild wird nach dem Licht gezeichnet und ist daher nicht vom Szenenlicht getönt (kurz und weiß, fällt kaum auf).
