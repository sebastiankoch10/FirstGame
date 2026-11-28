---
tags: [system, spieler]
updated: 2026-11-28
---
# Spieler & Bewegung

## Zweck
Steuerung, Bewegung, Sprung, Sturz, Slide und Ausweichrolle, Treffer am Spieler, Klassensprites.

## Wichtige Dateien
- `objects/ObjectPlayer`:
  - Bewegung mit WASD oder Pfeiltasten, Sprung mit Leertaste, Ausweichrolle mit Strg, Maussteuerung nach Freigabe
  - Aktive Fähigkeiten lösen seit 28.11. automatisch aus, keine Tasten ([[Zauber & Passiva]])
  - Draw: Schatten, Ausrüstungsring, Sprite
- `scripts/gameplay_polish`: `movement_config` und `movement_step` (Sprung 0,66 s, Landepause 0,2 s; Sturz durch zweiten Tastendruck zwischen 20 % und 85 % des Sprungs, `dive_from` / `dive_to`; Slide; Ausweichrolle mit 1,1 s Abklingzeit), Lebensleiste über dem Kopf, Minimap. Werte seit 28.11., ungetestet.
- `scripts/fx_character`: `fx_dash_step` und `fx_dash_draw` (seit 28.11.): Bild der Ausweichrolle. Während der Rolle entsteht alle 0,03 s ein Nachbild der gezeichneten Figur (kühl getönt, verblasst in 0,26 s), dazu fünf Tempolinien vom Startpunkt zur Figur. Gezeichnet in `ObjectPlayer/Draw_0` vor der Figur.
- `scripts/gameplay`: `player_contact` mit Obergrenze für Berührungsschaden normaler Gegner (`contact_burst_left`, Werte in `loot_config`, `scripts/atmosphere`): höchstens 35 % des maximalen Lebens je 0,5 s; Bosse und Gefahren sind ausgenommen.
- `scripts/gameplay`:
  - `player_combat_init`
  - `player_receive_damage`: seit 28.11. ohne Trefferhöhen; `player_protected_from` schützt nur während der Ausweichrolle und der ersten 0,16 s eines Slides (`slide_iframe_time`, `movement_config().slide_iframes`); `player_body_hit` ist der sichtbare Körper für fliegende Geschosse (Kapsel von den Füßen bis zum Kopf, im Sprung bis zum angehobenen Kopf). Danach Rüstung, Schadensreduktion, seit 28.11. Schilde der Passiva (`pv3_absorb`), Überlebenswille
  - `player_contact`
- `scripts/player_artpack`: Sprites `swordsmanv3`, `magev3`, `rangerv3` in 8 Richtungen (`player_visual_asset`, `player_visual_direction`). Die Zweige für Figuren mit vier Richtungen (`knightv2`, `player_authored_actor`) sind seit 28.11. entfernt.
- **Charaktermodelle (seit 28.11.):** je Klasse „Alt“ (die Figuren `*v3`, vollständig animiert, Waffe als Ebene) und „Neu (Vorschau)“ (`*v4`, Entwurf von Codex aus `FirstGame_ArtPack/characters/entwuerfe_2026-11/`).
  - Funktionen: `player_models` (Wahl je Klasse, gespeichert in `firstgame_settings.ini`, Abschnitt `Figuren`; Standard „Alt“), `player_model_is_new`, `player_model_set`, `player_model_label`, `player_model_available`, `player_model_preview_asset`.
  - Die Vorschau besteht aus 5 Sprites je Klasse, `spr_fg_<actor>v4_idle_<down|down_left|left|up_left|up>` (160 × 160, Ursprung 80/145, Figur 80 px, 24 Farben); die drei rechten Richtungen werden gespiegelt. `player_visual_asset` liefert für **jede** Aktion das Standbild der Blickrichtung: Die Figur gleitet ohne Bewegungsanimation; beim Tod kippt das Standbild um (`ObjectPlayer/Draw_0`).
  - Grund: Die Lieferung enthält alle Bewegungen nur mit Blick nach unten, in anderen Proportionen (größerer Kopf) und in anderem, teils von Bild zu Bild wechselndem Maßstab (120–144 statt 80 Pixel). Sie sind nicht importiert ([[Roadmap & Vertical Slice]] 6).
  - Import und Prüfung: `python tests/tools/characters/import_preview_models.py [--check]`. Aufnahme: `record_scene.py walk --model new`.
- `scripts/spell_world_v2`: `scenery_resolve` und `scenery_point_blocked` (Kollision mit der Szenerie).
  - Seit 26.11. im Wald (`Room1`) über einen Zellindex (`scenery_grid_build`, Zellen 128 × 32 px, gebaut zusammen mit `global.master_collision_props` in `master_world_ground`). Jede Zelle enthält eine Obermenge der Requisiten, die eine Abfrage treffen kann (Abstand bis 16 px). Das Ergebnis ist identisch mit der Vollsuche, geprüft in der Level-Suite an 16.200 Punkten (615 davon blockiert, keine Abweichung). Größerer Abstand, Punkte außerhalb des Raums oder ein Index aus einer anderen Liste fallen auf die Vollsuche zurück. Sumpf und Ruinen nutzen weiter `level_point_blocked` mit eigenem Raster.

- **Bewegungstalente (seit 28.11.):** `movement_step` liest `talent_stat("jump_pct")` (Sprungweite bei gleicher Dauer und Höhe), `"dodge_pct"` (Rolle legt in derselben Zeit mehr Strecke zurück) und `"land_pct"` (kürzere Erholung nach Landung und Rolle). Knoten in [[Talente]].

## Abhängigkeiten
[[Klassen & Startwaffen]] · [[Talente]] (Ausweich-Abklingzeit, Überlebenswille) · [[Ausrüstung]] · [[Level & Welten]] (Schlamm und Eis bremsen) · [[Bosse]] (Wurzeln, Gift)

## Bekannte Probleme
- Ausrüstung ist seit 2026-11-24 als Ebenen sichtbar ([[Charaktergrafik & Ausrüstungs-Layer]]).
- Keine Sekundärbewegung (Haar, Umhang) und keine Übergangsposen; Idle ist ein Frame mit Atembewegung. Soll: [[Visuelles Leitbild & Animation]].
- Kamera seit 2026-11-25: `VIEW_W`×`VIEW_H` = 960×540 (16:9, Makros in `scripts/gameplay`). Vorher 800×600, horizontal um 33 % verzerrt. Siehe R1 in [[Technische Architektur]].
- Die Kamera steht seit 25.11. abends auf ganzen Weltpixeln (`round` in `ObjectPlayer` Step), damit Ebenen nicht gegeneinander flimmern. Ausgabe über [[Rendering & Pixelraster]].
- Die Treffer-Höhen (`ground`, `high`, `all`) entscheiden über Sprung, Slide und Ausweichen. Bei neuen Angriffen bewusst wählen.
