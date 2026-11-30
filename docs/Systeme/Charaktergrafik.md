---
tags: [system, grafik, charaktere]
updated: 2026-11-29
---
# Charaktergrafik

## Zweck
Die vier Spielfiguren (Schwertmeister, Arkanistin, Waldläufer, seit 29.11. Samurai) als animierte Sprites in acht Blickrichtungen.

- **Seit 29.11. (Nutzerauftrag):** Die Figuren sind die Entwürfe von Codex (`FirstGame_ArtPack/characters/entwuerfe_2026-11/`). Die alten Figuren (`swordsmanv3`, `magev3`, `rangerv3`), die Vorschau vom 28.11. (`*v4`, Standbild) und das Ausrüstungs-Ebenensystem sind aus dem Projekt entfernt; die Quellgrafik bleibt im ArtPack, der Code in der Git-Historie.
- **Waffe:** Teil der Zeichnung. Ausrüstung ist an der Figur nicht zu sehen und wirkt nur über Werte ([[Visuelles Leitbild & Animation]] 5.5a).

## Wichtige Dateien
- **Sprites:** `spr_fg_<actor>_<zustand>_<richtung>`
  - Actor `swordsman`, `mage`, `ranger`.
  - 15 Zustände (Arkanistin 16 mit `attack4`): `idle`, `walk` 8, `run` 8, `turn`, `attack1`–`attack3`/`attack4`, `jump` 3, `fall` 2, `landing`, `hurt` 3, `dodge`, `dive`, `slide`, `death` 5. Bildzahlen wie bei den alten Figuren.
  - Gezeichnet sind die fünf Richtungen `down`, `down_left`, `left`, `up_left`, `up`; `right`, `down_right`, `up_right` werden beim Zeichnen gespiegelt.
  - Zelle 160 × 160, Ursprung 80/145, Füße auf Zeile 144, Standhöhe 80 px, 24 Farben je Klasse, harte Transparenz. 230 Sprites, 775 Bilder.
- **Laufzeit:** `scripts/player_artpack`
  - `player_actor(class)`, `player_actions(actor)`, `player_drawn_direction(dir)` (Richtung und Spiegelung), `player_visual_asset(actor, aktion, richtung, stufe)`, `player_visual_direction(winkel)`.
  - `player_motion_life`: Streckung beim Absprung, Stauchung bei der Landung, Neigung in die Bewegung (nur Darstellung).
- **Zeichenstellen:** `objects/ObjectPlayer/Draw_0` (Spielfigur, Tod mit der Todesanimation), `objects/ObjectMainMenu/Draw_64` (Figur in der Charakterauswahl, Maßstab 2).
- **Item-Icons:** `spr_item_icons_<actor>` (20 Bilder, Bild = Slot·4 + Stufe; 2026-11 aus den Ausrüstungsteilen der alten Figuren gerendert), `equipment_item_icon` und `equipment_item_tier` in `scripts/equipment`.
- **Import:** `python tests/tools/characters/import_character_models.py [--check] [--report] [--sheet PNG]`.
- **Tests:** Suite `visual` (`tests/visual_harness.gml`: alle Zustände in acht Richtungen, Standhöhe im Spiel gemessen, Kontaktbogen), Suite `feature` (Sprites, Spiegelung, Angriffsstufen), Suite `classes` (Ursprünge).

- **Samurai (seit 29.11., vierte Klasse):** 75 Sprites `spr_fg_samurai_<zustand>_<richtung>` aus sechs Bögen von Codex (`FirstGame_ArtPack/characters/samurai_animation_drafts_2026-11/`: Laufen, Springen, Rolle, Schnitt, Stich, Fächer; 8 Richtungen × 8 Posen).
  - Import: `python tests/tools/characters/import_samurai.py [--sheet PNG|--check]`. Es schneidet jede Pose mit allem, was am Körper hängt, aus ihrer Zelle, skaliert alle mit einem Faktor (Standhöhe 82–84 px), stellt die Füße auf die Fußlinie (die Klingenspitze darf darunter reichen) und den Körper auf die Zellmitte, 40 Farben.
  - Platzhalter aus Vorhandenem: Stehen, Drehen, Treffer = Bereitschaftspose; Gehen = Laufen; Fallen, Landen = Teile des Sprungs; Hechtsprung, Slide = Teile der Rolle; Tod = Hocke des Sprungs.

## Wie der Import arbeitet
Codex lieferte je Klasse, Richtung und Zustand einen Streifen aus 160er-Zellen. Der Import korrigiert drei Mängel der Lieferung:
1. **Maßstab:** Außer nach unten hat Codex jedes Bild einzeln so vergrößert, dass es die Zelle füllt. Ein geduckter Angriff war dadurch größer als ein Gehbild.
   - Der Import liest die Figurenhöhe jedes Bildes aus den Rohquellen (`quellen/<klasse>_animation_<richtung>_atlas.png`). Dort steht je Richtung alles in einem Maßstab, eine Zeile je Zustand.
   - Das Standbild wird 80 px hoch, jedes andere Bild behält seine Höhe im Verhältnis dazu.
   - Blätter ohne Standbild (nach unten: `atlas_02`) werden über die Pixeldichte geeicht.
   - **Pixeldichte:** Die mittlere Länge gleichfarbiger Pixelreihen wächst mit dem Vergrößerungsfaktor. Gegen die Rohquellen geprüft, sagt sie den Maßstab eines Bildes auf ±5 % voraus, unabhängig von der Pose.
   - Zeigt ein gelieferter Streifen eine andere Pose als die Rohquelle (liegend statt geduckt), weichen Quelle und Dichte um mehr als 10 % voneinander ab; dann entscheidet die Dichte.
   - Ausnahme von Hand: Das nachgelieferte Ausweichen des Waldläufers von hinten (eigenes Blatt mit gröberen Pixeln) bekommt den Faktor des Standbilds.
2. **Farben:** Die Richtung „unten“ hatte 24 Farben mehr als die übrigen. Jedes Bild wird auf die 24 Farben der Seiten- und Rückansichten abgebildet.
3. **Seitenversatz:** Codex hat jedes Bild nach seinem Umriss zentriert; ein ausgestellter Umhang schob den Körper zur Seite, Gehen → Laufen sprang um etwa 10 px. Aufrechte Zustände werden am Kopf ausgerichtet (Kopf an der Stelle des Standbilds). Ausweichen, Hechtsprung, Slide und Tod behalten die Lage von Codex.

Kontrolle: `--report` zeigt die Zielhöhe jedes Bildes und markiert Dichte-Fälle (`d`) und Handfälle (`s`). Die Kopfbreite aller Bilder liegt im Median bei 1,00 der Kopfbreite des Standbilds.

## Seit 29.11. (sechster Auftrag)
- Samurai: Ausweichen ohne die Purzelposen (Rollen-Bogen Posen 1, 2, 2, 5, 6) und blasse Figur während des Stoßes (`ObjectPlayer` `Draw_0`); Nachbilder wie bei allen Klassen.
- `player_hit_outline_draw` (`scripts/gameplay`): dünne Trefferlinie um die Füße, trägt den Schildanteil.

## Abhängigkeiten
[[Spieler & Bewegung]] (Animationszustände, Bildtakt) · [[Klassen & Startwaffen]] (Angriffsbilder je Kombostufe) · [[Ausrüstung]] (Icons, Stufe) · [[UI, HUD & Menüs]] (Charakterauswahl) · [[Licht, Wetter & Effekte]] (Randlicht, Nachbilder der Rolle) · [[Tests & QA]] (Suiten `visual`, `feature`, `classes`)

## Bekannte Probleme / Grenzen
- **Künstlerisch nicht abgenommen.** Die Figuren sind KI-Entwürfe; kleine Schwankungen der Kopfgröße (bis etwa ±10 %) in Posen mit erhobener Waffe oder ausgebreiteten Haaren sind möglich.
- **Kein Waffenleuchten mehr:** Es brauchte Handanker je Bild, die es nur für die alten Figuren gab.
- **Keine Haar- und Umhangfedern mehr:** Haar und Umhang bewegen sich nur noch in der Zeichnung.
- **Seitenlage von Ausweichen, Hechtsprung, Slide und Tod** stammt von Codex (Umrissmitte); dort kann die Figur zwischen Bildern leicht seitlich springen.
- **Ausweichstufen** (`bewegungsstufen/`: Rückschritt, Phasendash, Phasenlauf) sind nur im ArtPack, nicht importiert; Mechanik offen (Nutzerentscheidung 29.11.).
- **Kollisionsmaske:** `combat_mask()` (`scripts/gameplay`) dupliziert `spr_fg_swordsman_idle_down`; die Box kommt aus dessen Ursprung und ist für alle Klassen gleich.
