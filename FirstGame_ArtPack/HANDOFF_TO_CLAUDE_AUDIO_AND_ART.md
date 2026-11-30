# Claude-Handover: Musik und ArtPack

Stand: 29.11.2026. Dieses Dokument bündelt die offenen und bereits erstellten Arbeiten ab der Musiküberarbeitung. Es ist ein Kontext-/Arbeitsauftrag, kein Nachweis für GameMaker-Integration.

## Prompt für die nächste Claude-Sitzung

> Lies `FirstGame_ArtPack/HANDOFF_TO_CLAUDE_AUDIO_AND_ART.md` zuerst vollständig. Prüfe danach den tatsächlichen Projektstand und bestehende, noch nicht committete Änderungen, bevor du etwas änderst. Wiederhole keine bereits abgeschlossenen Arbeiten und überschreibe keine bestehenden Ressourcen. Nutze die hier genannten Audio- und Grafikdateien als vorhandene Entwürfe, nicht als bereits freigegebene GameMaker-Ressourcen. Die nächste konkrete Nutzeranweisung bestimmt, was umgesetzt wird.
>
> Bei jeder neuen In-Game-Vorschau ist die bestätigte Samurai mit grünem Zopf, rotem Umhang, schlichter dunkler Kleidung und genau einem Nodachi die Spieler- und Größenbaseline. Der blonde Vergleichsheld ist keine Standardreferenz. Den echten Drachenboss unverändert erhalten. Den krötenartigen Mireheart als ausgewählte Sumpfbehemoth-Richtung verwenden; die drachenartige Behemoth-Zwischenversion ist ausdrücklich verworfen.
>
> Vor Audio- oder Sprite-Integration zuerst prüfen, was im Projekt bereits umgesetzt ist. Bei Integration neue Ressourcen neben den vorhandenen anlegen und Änderungen separat reviewbar halten. Die KI-Mockups nicht als echte Build-Screenshots ausgeben. Kompositionen und Bilder aus den Referenzen nicht eins zu eins kopieren; nur die beschriebenen allgemeinen Qualitätsmerkmale verwenden.

## Audio-Brief

### Gewünschte Richtung

- Musik soll ein wichtiger Teil von FirstGame sein. Das bisherige einfache 8-Bit-/08-15-Gefühl soll zu eigenständigen, vollwertig arrangierten JRPG-Stücken weiterentwickelt werden; es muss nicht nach 8-Bit klingen.
- Für Level 1: abenteuerlich, melodisch, leicht melancholisch und rhythmisch; starke, warme Trompeten-/Blechbläser-Leads mit Streichern, Holzbläsern, dynamischem Bass, präziser zurückhaltender Percussion und höchstens einem dezenten elektronischen Puls. Keine aggressive Dubstep-/EDM-Richtung. Auch in längeren Läufen angenehm.
- Für Läufe um 30 Minuten: einen stabilen, möglichst nahtlosen Hauptloop ausarbeiten. Nach ungefähr Minute 25 soll sich derselbe musikalische Gedanke an einem passenden Takt-/Loop-Punkt weiterentwickeln (mehr Gegenstimme, Bass/Perkussion, harmonische Öffnung), nicht abrupt zu einem fremden Track wechseln.
- Allgemeiner früherer Audioauftrag: geheimnisvolle, ruhige Menümusik; Level-1-Overworld; intensivere Bossmusik. Eigenständige Melodien und Harmonien. Keine Originalmusik, Remixes, heruntergeladenen Soundtracks oder erkennbar übernommenen Passagen. FFXIVs „Battle in the Dungeon #3“ aus *Jeuno: The First Walk* (Fafnir the Forgotten) ist nur eine allgemeine Referenz für Blechbläser-Energie und rhythmischen Vorwärtsdrang.
- Bereits vorhandene Lautstärkeeinstellungen respektieren, getrennte Musik-/Effektlautstärke anbieten, Schleifen und sanfte Musikwechsel, keine parallel gestartete Hintergrundmusik. Menü-Hover nur bei tatsächlichem Auswahlwechsel. Effekte ereignisgesteuert und passend zu Animation/Treffer, mit Begrenzung gleichzeitiger Stimmen.
- Früher gewünschte SFX-Gruppen bei einer Audioüberarbeitung mit prüfen: UI (Hover/Klick/Zurück/Charakterwahl/Start); Kampf (Schwert, Armbrust/Pfeil, Projektile, Feuer/Explosion, Blitz, Eis/Slow, Spielertreffer, Gegner-Tod); System (Münze, Level-up, Zauberwahl/-Upgrade, Sprung, Ausweichen, Slide, Game Over, Boss erscheint/Phasenwechsel/Sieg). Erst nach Projektprüfung neue Effekte erzeugen oder einbinden.

### Vorhandene Audioentwürfe – noch keine Freigabe/Integration

Ordner: `audio/level1_music_concept_2026-11/`

- `MUSIKKONZEPT.md` – vollständige Klangrichtung, Hintergrund und Status.
- `renders/Level1_Overworld_Main_Prototype.wav` – 180-Sekunden-Hauptthema, Stereo 48 kHz FLOAT.
- `renders/Level1_Overworld_Phase25_Variation_Prototype.wav` – 90-Sekunden-Variation aus einem Ausschnitt des Hauptthemas.
- `renders/GameMaker_Import_Review/Level1_Overworld_Main_Prototype_PCM24.wav` und `Level1_Overworld_Phase25_Variation_Prototype_PCM24.wav` – 24-bit-PCM-Prüfkopien.
- `generate_level1.py` und `renders/sources/Level1_Phase25_Source_Excerpt.wav` – lokale Erzeugungs-/Quellmaterialien.

Das sind echte lokal generierte Audio-Prototypen, aber weder menschlich abgenommen noch final arrangiert, gemischt, geloopt oder in GameMaker importiert/getestet. Die Prototypen ergeben allein noch keinen 30-Minuten-Track. Vor einer Integration anhören und Übergänge/Loop prüfen. Vorhandene Dateien nicht ersetzen.

## Figuren- und Boss-Brief

### Samurai-Baseline

Bestätigte visuelle Referenz: `characters/fourth_samurai_comparison_2026-11/Samurai_B_InGame_Mockup_v5_RedCape_SingleNodachi.png`.

Die erwachsene Samurai hat dunkelgrünes Haar im hohen Zopf, einen roten Umhang (nicht rote Rüstung), schlichte dunkle Kleidung, keine auffällige Schulterplatte und genau ein langes, etwas breiteres Nodachi. Frühere Varianten mit zwei Schwertern, zusätzlicher Rüstung oder verändertem Kostüm nicht als aktuelle Baseline verwenden. Künftige Größen-/Gameplay-Vorschauen für Charaktere und Bosse an dieser Samurai ausrichten.

Rohatlanten liegen in `characters/samurai_animation_drafts_2026-11/`: Laufen, Springen, Rolle und drei Angriffe (Slash, Stich, Fächer), jeweils als KI-generierte 8-Richtungen-×-8-Frames-Bögen. Das sind keine importfertigen Sprites: Zellmaße, Transparenz, Fußanker, Richtungs- und Frame-Kontinuität müssen geprüft und bereinigt werden. Die Fächerfassung mit grauem Hintergrund ist verworfen; nur `attack3_fan_8dir_8frames.png` ist Kandidat.

### Hexen

Neue Qualitäts-/Designreferenzen in `bosses/quality_study_2026-11/`:

- `Witch_01_Starglass.png` – schwebende geisterhafte Hexe, kühles Cyanlicht.
- `Witch_02_ThornCrown.png` – ältere, breitere Schwester, Violett/Gold und schwebende Steine.

Diese sind neue Konzeptbilder für Pixeldichte, Materialdetail, Silhouette und integrierte Leuchteffekte. Sie sind nicht animiert, nicht als endgültige Boss-Sprites freigegeben und noch nicht in GameMaker. Frühere Flug-/Richtungsbögen unter `bosses/directional_2026-11/zwillingshexen/` sind ältere Rohentwürfe und höchstens Bewegungsreferenz, nicht der neue Qualitätsmaßstab.

### Sumpfbehemoth und Drache

Aktuell ausgewählte Behemoth-Richtung ist der breite, krötenartige **Mireheart**:

- `bosses/quality_study_2026-11/Behemoth_03_Mireheart.png` – ausgewählter Konzeptentwurf.
- `bosses/mireheart_development_2026-11/mireheart_turnaround_4views.png` – Front, 3/4, Seite, Rückansicht als Konzepttafel; keine animierten Einzel-Sprites.
- `bosses/mireheart_development_2026-11/mireheart_in_game_mockup_samurai_baseline.png` – Größen-/Licht-Mockup mit der Samurai-Baseline.
- `bosses/mireheart_development_2026-11/mireheart_dragonlike_intermediate_REJECTED.png` – der in der Übergabe bislang fehlende, drachenähnliche Zwischenentwurf. Nur zur Dokumentation der verworfenen Richtung; nicht als Mireheart verwenden oder integrieren.

Das In-Game-Bild ist eine KI-generierte Vorschau und kein Screenshot aus einem laufenden Build. Der Behemoth ist noch kein sauberer Sprite-Satz.

Der bestehende echte Drachenboss unter `bosses/dragon_boss/` ist eine separate, vom Nutzer bereits akzeptierte Figur und soll unverändert bleiben. Den drachenähnlichen Mireheart-Zwischenentwurf nicht mit diesem Drachen verwechseln.

### Nutzerreferenzen für Bossqualität

Die vom Nutzer bereitgestellten Bilder liegen unter `C:/Users/sebas/OneDrive/Desktop/bossdesignideen/` (GIF/JPG/WEBP). Sie sind nur allgemeine Inspiration für Pixeldichte, reiche Materialtexturen, klare Boss-Silhouetten und starkes, integriertes Licht. Keine Figuren oder Bildkompositionen eins zu eins kopieren. Den bestehenden Drachen nur als Qualitätsvergleich verwenden, nicht verändern.

## Arbeitsgrenzen

- Alle oben genannten Audio- und ArtPack-Ausgaben sind Entwürfe/Arbeitsquellen. Derzeit ist durch diese Handover-Arbeit nichts in GameMaker importiert oder geändert worden.
- Projektstand und eventuelle Änderungen von Claude zuerst tatsächlich prüfen. Keine Prototypen blind neu generieren und keine bestehenden Ressourcen überschreiben/löschen.
- Keine kostenpflichtigen Audio-APIs oder geschützte Soundtrack-Downloads. Eigenständige Motive und Effekte verwenden.
- Diese Datei übergibt Kontext und Status; sie ist keine automatische Freigabe für einen globalen Art-/Code-Umbau. Die konkrete nächste Nutzeranweisung bestimmt die Umsetzung.

## Aktualisierung: astrale Hexenformen · 29.11.2026

Neue statische Richtungsstudien: `bosses/witch_astral_forms_2026-11/Witch_Ice_Astral_Form.png` und `Witch_Fire_Astral_Form.png`. Sie übertragen die zuvor bevorzugten schmalen/breiten Hexensilhouetten in gesichtslose Eis- bzw. Feuer-Lichtkörper ohne Kleidung oder feste Details. Die Bewegungsbögen sind noch nicht erstellt. Bei einer späteren Freigabe dieselben bisherigen Bewegungsabläufe und Silhouetten in der neuen Lichtform erhalten. Details in `bosses/witch_astral_forms_2026-11/README.md`.

## Vollständige Bossaktionsatlanten · 29.11.2026

Neue Rohatlanten für die aktuellen astralen Hexen und den krötenartigen Mireheart liegen in `bosses/full_action_atlas_drafts_2026-11/`; deren README enthält Richtungsreihenfolge, Aktionsbelegung und Grenzen. Körperframes enthalten ausschließlich Haltungen/Gesten. Angriffsobjekte sind auf drei separate Geschosse beschränkt (Eislanze, Feuerprojektil, Mireheart-Sporensamen); keine Slash-/Flächen-/Bodenstoß-Effekte und keinerlei Hitbox-/Gameplaymechanik. Die mit eingeblendeten Attackeffekten erzeugten Pose-Atlanten sind pro Figur als `pose_atlas_v1_SUPERSEDED_embedded_attack_effects.png` archiviert und nicht zu verwenden. Alles bleibt Roh-ArtPack-Material ohne GameMaker-Import. Samurai-v5 bleibt Größenbaseline; der echte Drachenboss bleibt unverändert.

## Integrationsstand im Spiel · Claude · 29.11.2026

Stand der GameMaker-Integration der hier beschriebenen Quellen. Maßgeblich für Details: `docs/HANDOFF.md`, `docs/Systeme/Bosse.md`, `docs/Systeme/Charaktergrafik.md`, `docs/Systeme/Audio.md`. Alle ArtPack-Dateien sind unverändert; nichts wurde überschrieben oder gelöscht.

| Bereich | Im Spiel | Quelle | Noch offen |
|---|---|---|---|
| Samurai | vierte Klasse, 75 Sprites `spr_fg_samurai_*` (`tests/tools/characters/import_samurai.py`, Abgleich mit den Bögen: 0 Befunde) | `characters/samurai_animation_drafts_2026-11/` (sechs Bögen; die graue Fächerfassung ist nicht verwendet) | eigene Bilder für Stehen, Treffer, Tod, Slide, Hechtsprung |
| Astrale Zwillingshexen | 112 Sprites `spr_boss_astralice_*` / `spr_boss_astralfire_*`, Umschalter `BV2_WITCH_ASTRAL`; die früheren Hexen bleiben | `bosses/full_action_atlas_drafts_2026-11/eishexe|feuerhexe/` (Pose, Flug, Dash, Geste, Treffer/Phase/Niederlage) | Geschosse aus `vfx/` nicht importiert; weicher Lichtsaum nur über eine additive Lage |
| Mireheart | einzige Figur des Sumpfbehemoth, 72 Sprites `spr_boss_mireheart_*`; die frühere Figur ist auf Nutzerwunsch gelöscht | `.../mireheart/` (Pose, Lauf, Sporen, Pranke); roter Freistellrand wird beim Import entfernt | in Spieldichte 124 px, deshalb ×2 in ganzen Pixeln; Sporensamen aus `vfx/` nicht importiert; `hit_phase_defeat` gleicht dem Pose-Bogen und wird nicht gesondert genutzt |
| Drache | Modell unverändert (grün). Neun Fähigkeiten mit im Spiel gezeichneten Effektlagen nach den vier Tafeln, ohne Marker | Tafeln im Codex-Bilderordner (nur Stilreferenz, nicht importiert) | Feinschliff; Hexen, Behemoth und Minibosse haben noch gerahmte Flächen |
| Welt | dunkler, härterer Kontrast, stärkeres Leuchten | – | Abnahme im Spiel |
| Musik | Hauptthema und Variante als einzige Musik (Ogg, `Audio/Sources/build_level1_music.py`) | `audio/level1_music_concept_2026-11/renders/GameMaker_Import_Review/` | Abhören, Taktpunkt-Wechsel, eigene Titelmusik |

**Varianten und Duplikate (alle erhalten):** je Figur `pose_atlas_v1_SUPERSEDED_embedded_attack_effects.png`, `mireheart/maul_attack_body_v1_SUPERSEDED_wrong_grid.png`, `attack3_fan_8dir_8frames_rejected_gray_background.png`, `mireheart_dragonlike_intermediate_REJECTED.png` (verworfen, nicht verwendet); `bosses/directional_2026-11/` (ältere Hexen- und Behemoth-Bögen: die Hexen daraus sind als umschaltbare frühere Figuren im Projekt, der Behemoth daraus ist aus dem Projekt gelöscht, die Quelle bleibt). Byte-gleiche Dateien gibt es in den geprüften Ordnern nicht (84 Dateien, 162 MB).

## Integrationsstand im Spiel · Claude · 29.11.2026, abends (Gesamtauftrag)

Ergänzt den Abschnitt darüber. Quellen sind Kopien der Tafeln aus dem Codex-Bilderordner; die Originale dort und alle ArtPack-Dateien sind unverändert.

| Bereich | Im Spiel | Quelle | Noch offen |
|---|---|---|---|
| Skelettkrieger, -späher, -wache | neue Figuren in acht Richtungen, je fünf Aktionen (`spr_master_skeleton_<rolle>_*`), 92 / 76 / 110 px | `enemies/forest_enemies_2026-11/skeleton_*` | nur eine Pose je Aktion und Richtung, Laufen aus zwei Posen; die Trefferzeile der Wache kommt aus `skeleton_guard_hit_8dir.png` |
| Waldfee, Waldschlange, Wald-Irrwisch | neue Gegner mit eigenem Angriff (`spr_en_fairy_*`, `spr_en_snake_*`, `spr_en_wisp_*`), Elite-Irrwisch `spr_en_wispelite` | `enemies/forest_enemies_2026-11/forest_*` | dunkler Hintergrund herausgerechnet, Kanten unsauber: transparente Fassungen wären besser; Elite nur eine Pose |
| Angriffseffekte der Gegner | sechs Effekte mit je drei Phasen (`spr_fx_en_*`): Hieb, Stich, Bodenstoß, Blätterwirbel, Giftspucke, Entladung | `enemies/forest_enemies_2026-11/attack_effects_reference.png` | Helligkeit dient als Deckkraft; echte Transparenz und mehr Phasen wären besser |
| Icons Fähigkeiten | 12 Fähigkeiten × 3 Bilder (`icon_ab_<id>`), die drei Varianten je Zeile als Stufenbänder 1–3 / 4–6 / 7–9 | `ui/icons_2026-11/abilities_*` | Zuordnung der Varianten zu Stufen ist eine Annahme |
| Icons Talente | 36 Knoten × 3 Bilder (`icon_tal_<knoten>`), Varianten als Ränge | `ui/icons_2026-11/talents_*` | wie oben |
| Icons Ausrüstung | 10 Arten × 4 Stufen, freigestellt (`spr_eqi_<art>`) | `ui/icons_2026-11/equip_*` | Bodenbilder der Beute nicht genutzt; die Tafel mit drei Katanas ist durch die mit vier ersetzt |
| HUD | Entwurf G (schlicht, Karte im Eck) im Spiel gezeichnet | Bild nur als Vorlage | – |
| Elementarpartikel | Wolken aus Leuchtpunkten, im Spiel gezeichnet | Konzeptbilder nur als Vorlage | – |
| Drache | Modell unverändert; Halsansatz am Körper gerundet (Werkzeug), Strahl ohne Linien, Windwirbel | – | Feinschliff der Effekte |
| Samurai | Ausweichen ohne Purzelposen aus dem vorhandenen Rollen-Bogen | `characters/samurai_animation_drafts_2026-11/roll_8dir_8frames.png` | eigener Bogen für den Phasenstoß, eigene Standpose |

Nicht verwendet, weil keine eindeutige Auswahl erkennbar war oder kein Bedarf bestand: die sechs übrigen HUD-Entwürfe, die frühere Fee-Fassung mit Transparenz, die Größentafeln der Gegner (nur als Maßstab gelesen).
