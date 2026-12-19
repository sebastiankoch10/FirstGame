---
tags: [system, spieler]
updated: 2026-12-19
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
- **Reaktion der Bewegung (seit 19.12.2026, K76):** `movement_step` merkt sich einen Druck auf Rolle oder Sprung 0,15 s (`input_buffer`, Felder `dodge_buffer` / `jump_buffer`) und führt ihn aus, sobald es geht. Die Rolle am Boden setzt die Erholung nach Landung oder Slide (`mobility_cooldown`) auf 0, in der Luft bleibt sie gesperrt; eine eigene Angriffsbewegung, die sie abbrechen müsste, gibt es nicht (Angriffe sperren die Bewegung nie). Der Sturz (zweiter Druck in der Luft) wird nicht gepuffert, damit ein Doppeltipp direkt nach dem Absprung kein Sturz wird. Wird die Rolle wieder bereit (auch durch Geisterschritt), setzt `movement_step` `dodge_ready_flash` und spielt den leisen Ton `roll_ready`. `move_ready_draw` (aus `hud_draw`) zeichnet den Bogen am Boden unter dem Helden: füllt sich von der Mitte aus, solange die Rolle abklingt, und blitzt auf, wenn sie bereit ist. Prüfungen in der Suite `feature` (K76).
- **Gegner sperren den Weg (seit 08.12., Nutzer):** Beim Gehen ruft `movement_step` `horde_block` (`scripts/gameplay`): Der Teil des Schritts in einen Gegnerkörper (`horde_block_r`: beide Berührungsradien × 0,9) fällt weg, zwei Durchgänge, der Held gleitet an der Horde entlang und wird nie geschoben. Rolle, Sprung, Hechtsprung und Slide rufen es nicht auf und gehen hindurch. Bosse sind nicht betroffen.
- `scripts/fx_character`: `fx_dash_step` und `fx_dash_draw` (seit 28.11.): Bild der Ausweichrolle. Während der Rolle entsteht alle 0,03 s ein Nachbild der gezeichneten Figur (kühl getönt, verblasst in 0,26 s), dazu fünf Tempolinien vom Startpunkt zur Figur. Gezeichnet in `ObjectPlayer/Draw_0` vor der Figur.
- `scripts/gameplay`: `player_contact` mit Obergrenze für Berührungsschaden normaler Gegner (`contact_burst_left`, Werte in `loot_config`, `scripts/atmosphere`): höchstens 30 % des maximalen Lebens je 0,5 s (bis 09.12. 35 %, bis 17.12. 12,5 %, K70); Bosse und Gefahren sind ausgenommen. Seit K70 schützen vor normalen Gegnern nur Rolle und Slide-Beginn (`player_protected_from`), der Sprung nicht mehr; vor dem Körper eines Bosses schützt er weiter (`player_is_protected`). Jeder Treffer eines normalen Gegners nimmt mindestens 7 % des Lebens.
- `scripts/gameplay`:
  - `player_combat_init`
  - `player_receive_damage(_pl,_amount,_height,_floor,_src)`: seit 09.12. mit Untergrenze `_floor` als Anteil des Lebens nach Rüstung und Schadensminderung (`hurt_config`: normal 7 %, Geschoss 10 %, schwerer Schlag oder Sprung einer Elite 25 %, Einzelschlag eines Bosses 20 %) und Namen des Angriffs `_src` für die Todesanzeige ([[Spielablauf & Zustände]]); jeder Treffer spielt `player_hit` (wichtiger Ton) und lässt die Figur 0,6 s rot blinken (`hurt_blink`, `PLAYER_HURT_BLINK`, Uhr in `hud`; seit 10.12. als rote Silhouette über der Figur in `ObjectPlayer` Draw, der weiße Treffer-Blitz von `fx_char_begin` ruht solange). Seit 28.11. ohne Trefferhöhen; `player_protected_from` schützt nur während der Ausweichrolle und der ersten 0,16 s eines Slides (`slide_iframe_time`, `movement_config().slide_iframes`); `player_body_hit` ist der sichtbare Körper für fliegende Geschosse (Kapsel von den Füßen bis zum Kopf, im Sprung bis zum angehobenen Kopf). Danach Rüstung, Schadensreduktion, seit 28.11. Schilde der Passiva (`pv3_absorb`), Überlebenswille
  - **Kern (seit 10.12., K53):** `player_core(_pl)` in `scripts/gameplay` liefert die Mitte des Körpers (mit Sprunghöhe); Geschosse des Kugelhagels treffen nur diesen Kern mit Radius `PLAYER_CORE_R` (4 px) statt des ganzen Körpers. Nach einem Treffer schützt `bullet_guard_until` den Spieler `BP_GUARD` (0,5 s) vor weiteren Geschossen; der Kern leuchtet, wenn Geschosse nah sind (`bp_core_draw`, [[Kugelhagel]]).
  - `player_contact`
- `scripts/player_artpack`: die Figuren von Codex (seit 29.11. die einzigen; alte Figuren und Vorschau entfernt), Sprites `spr_fg_<hero|arcanist|ranger|samurai>_<zustand>_<richtung>` in fünf gezeichneten Richtungen, die drei rechten gespiegelt (`player_visual_asset`, `player_drawn_direction`, `player_visual_direction`). Einzelheiten und Import: [[Charaktergrafik]].
  - Animation in `ObjectPlayer/Step_0`: seit 29.11. für alle Klassen gleich, also auch der Held mit Laufanimation nach 0,45 s Bewegung und weichem Drehen durch die Richtungen. **Ausnahme seit 19.12. (K77):** Die klassische Samurai und die neue Arkanistin gehen unter 55 % und laufen ab 65 % ihres Grundtempos; ihr Schritt folgt dem zurückgelegten Weg und bleibt bei Richtungswechseln erhalten ([[Charaktergrafik]] K77); Tod mit der Todesanimation der Blickrichtung (`Draw_0`).
  - Seit 14.12. (K65): Den Körper zeichnet `player_body_draw` ([[Charaktergrafik]], neue Optiken); `Draw_0` ruft ihn für alle Optiken, gemalte seit K67 gefiltert in derselben Fläche.
- `scripts/spell_world_v2`: `scenery_resolve` und `scenery_point_blocked` (Kollision mit der Szenerie).
  - Seit 09.12. nur noch das 3D-Level: `scenery_point_blocked` fragt `w3_blocked` (Rand, Mauern, Säulen, Stämme, Teile der Fundorte; [[Welt 3D]]); Zellindex und Requisitenliste des 2D-Walds sind entfernt.

- **Bewegungstalente (seit 28.11.):** `movement_step` liest `talent_stat("jump_pct")` (Sprungweite bei gleicher Dauer und Höhe), `"dodge_pct"` (Rolle legt in derselben Zeit mehr Strecke zurück) und `"land_pct"` (kürzere Erholung nach Landung und Rolle). Knoten in [[Talente]].

## Abhängigkeiten
[[Klassen & Startwaffen]] · [[Talente]] (Ausweich-Abklingzeit, Überlebenswille) · [[Ausrüstung]] · [[Level & Welten]] (Schlamm und Eis bremsen) · [[Bosse]] (Wurzeln, Gift)

## Bekannte Probleme
- Ausrüstung ist an der Figur nicht zu sehen (seit 29.11. auch die Waffe nicht: sie gehört zur Zeichnung, [[Charaktergrafik]]).
- Haar und Umhang bewegen sich nur in der Zeichnung, keine Übergangsposen; Idle ist ein Frame mit Atembewegung (Arkanistin, Waldläufer). Soll: [[Visuelles Leitbild & Animation]].
- Kamera seit 2026-11-25: `VIEW_W`×`VIEW_H` = 960×540 (16:9, Makros in `scripts/gameplay`). Vorher 800×600, horizontal um 33 % verzerrt. Siehe R1 in [[Technische Architektur]].
- Die Kamera steht seit 25.11. abends auf ganzen Weltpixeln (`round` in `ObjectPlayer` Step), damit Ebenen nicht gegeneinander flimmern. Ausgabe über [[Rendering & Pixelraster]].
- Die Treffer-Höhen (`ground`, `high`, `all`) entscheiden über Sprung, Slide und Ausweichen. Bei neuen Angriffen bewusst wählen.
