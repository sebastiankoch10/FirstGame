---
tags: [system, gegner, kampf]
updated: 2026-12-10
---
# Kugelhagel

## Zweck
Gegner schießen mit einem gemeinsamen Grundgeschoss benannte Schussmuster: Eliten und Rare-Gegner große Muster, das Fußvolk kurze Salven und Fächer mit Pausen (Mischung nach Rang, Nutzer 10.12.2026). Soll: [[Kampf & Begegnungen]] 7 „Geschosse und Schussmuster“.

## Wichtige Dateien
- `scripts/bullet_patterns`: Bibliothek, Emitter, Feuer des Fußvolks, Bild der Geschosse, Trefferkern, Hiebe gegen Geschosse.
- `scripts/boss_combat`: `boss_hazards_step` bewegt die Geschosse (`bp_move` für Mustergeschosse) und trifft den Kern (`player_core_hit`). Seit 10.12. ist jedes feindliche Geschoss die Perle: die Fächer der Bosse (`boss_fan_pattern`), die Schüsse der Zwillinge und des Sumpfbehemoth (`bv2_bullet`) und des Drachen (`dragon_encounter_bullets`) tragen ebenfalls das Feld `bp`.
- `objects/ObjectController` Draw End: `bp_draw_all` und `bp_core_draw` als Letztes im Weltpass, über allen eigenen Effekten und Gefahren.
- `scripts/gameplay`: `player_core`, `player_core_hit`, `seg_seg_distance`, `PLAYER_CORE_R` (4 px), `PLAYER_CORE_H` (34 px, Höhe des Kerns und Flughöhe aller Geschosse).
- Sprites: `spr_fx_en_shot` (die „Perle“, 13 px, 4 Bilder in Graustufen für die Rampe), `spr_fx_en_shot_glow` (Leuchten), `spr_fx_en_core` (Kern des Helden).

## Funktionen
- **Bibliothek `bp_defs`:** fan, fan_small, fan_wide, ring, ring_double, spiral, wave, grid, salvo, flower; je Muster Anzahl, Breite, Tempo, Wellen, Takt, Drehung, Lücke, Biegung, Schwingen, Pause.
- **Emitter:**
  - `bp_fire(src, owner, name, dmg, mods, charge)` startet ein Muster; `charge` ist das Aufladen, in dem die Mündung in der Farbe der Familie aufleuchtet (`bp_charge_draw`, Standard 0,4 s; Rare-Gegner 0, ihre Pose ist das Ausholen).
  - `bp_step` feuert jede Welle zu ihrer Zeit, `bp_wave` baut sie, `bp_shot` legt ein Geschoss in `global.hostile_bullets` (Feld `bp` = Farbfamilie), höchstens `BP_CAP` 600. Jedes Geschoss startet `PLAYER_CORE_H` über den Füßen des Schützen und `BP_MUZZLE` (12 px) vor seiner Mitte; gezielte Muster zielen auf den Kern.
- **Wer schießt was:**
  - Rare-Gegner des Waldes jeden zweiten Angriff Blume, Ring oder Spirale, die Schlange eine Salve (`forest_enemies`).
  - Eliten ihre Liste reihum mit Pause (`elite_bp_step` in `survivor_balance`).
  - Das Fußvolk: `bp_crowd_step` wählt aus einem Takt (0,8 Salven je Sekunde am Anfang bis 2,4 in Minute 30) einen gewöhnlichen Gegner im Bild zwischen 60 und 380 px, dessen eigene Pause (5–7 s) vorbei ist; er schießt abwechselnd einen kleinen Fächer und eine Salve.
- **Farbe:** `bp_family` (Skelette Arkan, Waldwesen Natur, Irrlichter Blitz), gezeichnet über die Rampe der Gegnerseite; nie grau oder weiß.
- **Treffer:**
  - Alle feindlichen Geschosse treffen nur den kleinen Kern in der Körpermitte (`PLAYER_CORE_R` 4 px plus höchstens 4 px des Geschosses, [[Leitbild]] G4). Im Sprung zählt die Säule vom Kern im Stand bis zum angehobenen Kern (`player_core_hit`): Springen weicht nicht aus.
  - Danach fliegen alle Geschosse `BP_GUARD` 0,5 s lang durch den Helden, auch die Salven der Bosse (Entscheidung des Agenten, [[Kampf & Begegnungen]] 7 (5)).
  - Der Kern zeigt sich als heller Punkt, solange Geschosse nah sind (`global.bp_near`).
- **Hiebe:** `bp_cut_arc` / `bp_cut_sector` löschen Geschosse im Bogen des Helden (`ObjectSwordHitbox`) und der schweren Hiebe der Samurai (`samurai_heavy`); gezählt in `run_totals().shots_cut`.
- **Leiser (G5):** `global.bp_quiet` steigt mit der Zahl der Geschosse im Umkreis von 400 px (ab 20, voll bei 120). `style_ramp_begin` (`scripts/style_colors`) dämpft dann eigene Effekte der Rampe um bis zu ein Drittel.
- **Ton:** ein gemeinsamer Ton höchstens alle 0,12 s (`bp_sound`, vorläufig `dragon_void`).
- **Bild:**
  - `bp_draw_all` zeichnet erst alle Leuchten (additiv), dann die Geschosse Familie für Familie durch die Rampe.
  - Im 3D-Level steht jedes Geschoss aufrecht `PLAYER_CORE_H` über seinem Bodenpunkt (`w3_fx_up(x, y+PLAYER_CORE_H)`), das Aufladen auf dem Körper des Schützen, der Kern auf dem Helden.
  - Der Kern atmet in vier Bildern; das Geschoss dreht sich nicht.

## Abhängigkeiten
[[Gegner & Spawns]], [[Bosse]], [[Spieler & Bewegung]], [[Klassen & Startwaffen]], [[Techniken & Farben]].

## Probleme und Offenes
- **Werte:** alle Werte sind erste, ungetestete Designwerte (Takt, Pausen, Muster); Balancing erst nach dem Spieltest des Nutzers.
- **Posen und Ton:** Das Fußvolk hat keine eigene Schusspose, das Aufladen an der Mündung ersetzt sie; der gemeinsame Ton ist geliehen (`dragon_void`) ([[Bugs & Ideen]]).
- **Sichtprüfung 10.12. (`visual-qa`), offen:** Die Familie Arkan der Skelette ähnelt dem violetten Blitzeinschlag des Helden. Zwei von 44 Perlen lagen um einen Pixel versetzt (Billboard nicht auf ganzen Pixeln). Behoben: Höhe, Verdeckung durch eigene Effekte, Abstand zum Schützen.
- **Leistung:** Jedes Geschoss wird einzeln aufgerichtet (`w3_fx_up`), wie im Flug-Pfad der übrigen Effekte; die Bildzeit bei 600 Geschossen ist nicht gemessen.
- Tests: Suite `feature` (Muster, Elite, Kern und Schutzzeit, Hiebe, Feuer des Fußvolks).
