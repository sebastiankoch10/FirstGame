---
tags: [handoff, status]
updated: 2026-12-08
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 08.12.2026** · Hydra A von Codex gesichtet. Der Nutzer stellt den Einbau zurück (Notiz in [[Bugs & Ideen]] und [[DECISIONS]]). Neuer Auftrag: Burg Nebelgrat als Level aus den Auswahltafeln. Claude baut auch die Modelle; der Plan liegt dem Nutzer vor, es gibt noch keinen Code. Davor Hydra Teil 3: geschriebener Kampf, Endboss von Level 3 ([[Boss-Design]] E4, [[Bosse]] „Hydra“).

## Stand
- **Akt 1** (Nutzer 06.12.): Wald → Tempel → Versunkener Tempel, alle in `RoomWorld3D` ([[Welt 3D]]); der 2D-Wald bleibt bis zur Abnahme hinter `global.forest_2d`.
- **Hydra** (eigener Boss ohne Codex, Figur als Pixel, Attacken als 3D-Körper, keine Bodenmarkierungen), seit 08.12. Endboss des Versunkenen Tempels (Minute 30).
  - Teil 1: Figur und Hälse. Teil 2: Arena mit Flut, acht Mechaniken, 18 Töne.
  - Teil 3 (`hydra_timeline`, gespielt von `scripts/dragon_ultimate`): Phase 1 einzeln; bei 70 % fällt ein Kopf, zwei wachsen nach; Phase 2 Kombinationen; bei 35 % „Sturmflut“ (abgetaucht, unangreifbar); Phase 3 mit fünf Köpfen, schrumpfender Arena und dichten Kombinationen; Enrage „Ertrinkender Saal“ nach 150 s.
  - Arena-Regel: Der erste Treffer schließt die Halle, Treffer von außen zählen nicht, die Strömung zieht hinein.
  - Start: Testmodus „Bosskampf“ → Hydra, oder Level 3 bis Minute 30.
- **Balancing:** nichts geändert. Hydra-Werte sind erste Werte; der Enrage nutzt das Maß des Drachen (34 % je Berührung).

## Tests (08.12., Hydra Teil 3)
- **Stufe 3 PASS:** docs, effects, anchors, static, regression 628, boss 287 (davon 52 im neuen Lauf `hydra`), level 46, world 210.
- **feature:** in der Runde einmal FAIL an einer wackelnden Prüfung (Lage der Orte mit Uhr-Seed, nicht betroffen), im Neulauf mit demselben Code PASS 1201 ([[Bugs & Ideen]]).
- **Lauf `hydra`:** Arena-Regel über echte Treffer, jede Mechanik gegen das Ausweich-Orakel (mit drei und fünf Köpfen), Biss mit echter Rolle, der ganze Kampf bis zum Enrage ohne Treffer. Das Orakel rollt nicht.
- **Aufnahme** `record_scene.py dragonult --boss hydra` PASS. `visual-qa`: zwei schwere Befunde (Köpfe auf dem Arenaboden; Brett verdeckt die Flutkante) und zwei mittlere (Hals über dem Körper, Nebel über dem Brett). Behoben, in einer Nachaufnahme selbst gesichtet, ohne zweite Prüfung.
- **Prüfer `qa`:** Seine zwei Befunde sind behoben, die Testlücke ist geschlossen.
- **NOT RUN:** `perf`, Hörabnahme, Lesbarkeit der Ansagen (Oberfläche nicht in Aufnahmen), volles Schrumpfen im Bild.

## Offen (Information)
- **Hydra:** [[Bugs & Ideen]] „Hydra Teil 1–3“: Kampf nicht gespielt, kleinere Sichtbefunde, Halle bleibt nach verlorenem Leben geschlossen.
- **Hydra A von Codex:** Elementköpfe und Schwanzschleife sind geliefert. Der Einbau ist auf Wunsch des Nutzers zurückgestellt (08.12.) und beginnt erst auf Auftrag.
- **Nebelgrat:** Es gibt nur die Auswahltafeln von Codex (24 Ausstattungsgruppen, 6 Böden). Grundriss, Bausatz, Böden und Einbau macht Claude nach dem Plan ([[Visuelles Leitbild & Animation]] 4.3).
- **Oberfläche:** GUI bei 1080p um 1,5 gestreckt (Paket F (1)).
- **Balancing:** Empfehlungen, nicht geändert (Samurai −29 %; Bosse × 6, Paket C).
- **Wartet auf Codex:** Gegner des Versunkenen Tempels, Ausholpose, Aufstehen der Wächter, Waldböden, Video zur Ladung.
- **Aufräumen bei geschlossener IDE:** Samurai-Sprites `attack1–3`, Tafeln `spr_fx_atk_samurai_hit1–9`.
- **Persönliche Abnahme:** 3D-Level, Talentfenster, schwere Hiebe, Wächter, Marker und Minimap, Schrift, Hydra (Figur, Attacken, Töne, Kampf).
- **GameMaker:** „Neu laden“ wählen. `ObjectSpawner/Step_0.gml` (Leerzeile der IDE) bleibt uncommittet; Commits sind lokal. Fremde unversionierte Ordner nicht anfassen.
