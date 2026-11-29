# Waldgegner – Bildtafeln von Codex, November 2026

Kopien der Referenztafeln aus dem Codex-Bilderordner (Nutzerauftrag 29.11.2026). Die Originale dort bleiben unverändert; diese Kopien sind die Quelle für `tests/tools/enemies/import_forest_enemies.py`.

| Datei | Inhalt | Raster | Richtungen (Spalten von links) | Hintergrund |
|---|---|---|---|---|
| `skeleton_warrior_8dir_6actions.png` | Skelettkrieger | 8 × 6 | oben, oben-rechts, rechts, unten-rechts, unten, unten-links, links, oben-links | transparent |
| `skeleton_scout_8dir_6actions.png` | Skelettspäher | 8 × 6 | unten, unten-rechts, rechts, oben-rechts, oben, oben-links, links, unten-links | transparent |
| `skeleton_guard_8dir_6actions.png` | Skelettwache | 8 × 6 | wie Späher | transparent |
| `skeleton_guard_hit_8dir.png` | ergänzende Trefferreaktion der Wache | 8 × 1 | wie Späher | transparent |
| `forest_fairy_8dir_6actions.png` | Waldfee | 8 × 6 | wie Späher | dunkel, Rasterlinien |
| `forest_snake_8dir_6actions.png` | Waldschlange | 8 × 6 | wie Späher | dunkel, Rasterlinien |
| `forest_wisp_8dir_6actions_and_elite.png` | Wald-Irrwisch, rechts die Eliteform (eine Pose) | 8 × 6 + 1 | wie Späher | dunkel, Rasterlinien |
| `attack_effects_reference.png` | Angriffseffekte der sechs Gegner, je drei Phasen | 3 × 2 Felder | – | dunkel |

Zeilen (von oben): Stand/Schweben, Bewegung, Ausholen, Angriffsgeste, Trefferreaktion, Tod/Auflösung. Körperbilder enthalten keine Attackeneffekte.

Status: Entwürfe, als Prototyp importiert (eine Pose je Aktion und Richtung, keine Zwischenbilder). Die dunklen Hintergründe werden beim Import herausgerechnet; Kanten sind deshalb unsauber.
