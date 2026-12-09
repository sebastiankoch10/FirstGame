---
tags: [handoff, status]
updated: 2026-12-09
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 09.12.2026** · Spieltest 08.12., Paket B: Reaktionen als Gleichung (`[Feuer] + [Eis] = Dampf`), „Combo-Hit“ in allen Texten, Fusion entschlackt, Symbole bei Codex bestellt ([[Progression & Builds]] „Lesbar wie eine Sammelkarte“). Davor Paket D (Morgenstern entworfen) und Paket E: Der Held läuft nicht mehr durch normale Gegner (Rolle, Sprung und Slide gehen hindurch, Bosse sperren nicht), Gegner bleiben an seinem Körper stehen; Taumeln nur bei schweren Treffern, Eliten durch Treffer nie ([[Kampf & Begegnungen]] 9). Davor Paket A und Burg Nebelgrat (Level 4, Roadmap K50 **TESTED**, nicht abgenommen).

## Stand
- **Akt 1** (Nutzer 06.12.): Wald → Tempel → Versunkener Tempel, alle in `RoomWorld3D` ([[Welt 3D]]); der 2D-Wald bleibt bis zur Abnahme hinter `global.forest_2d`.
- **Akt 2 beginnt mit Burg Nebelgrat** (`w3_key` `nebelgrat`, [[Level & Welten]]). Werkzeuge in `FirstGame_ArtPack/world3d/nebelgrat/quellen/`: `build_grundriss.py`, `materialien_nebelgrat.py`, `build_bausatz_nebelgrat.py` (Blender), `ausgestalten_nebelgrat.py` (Platzierung, Bodenkarten), danach `tests/tools/world3d/build_kit.py --world nebelgrat` nach `datafiles/world3d/nebelgrat/`.
- **Licht der Burg** (`w3_light_profile`): kühles Tageslicht, Sonne aus Südost; die Räume ohne Dach bekommen weniger Sonne und Himmel und ein schwaches warmes Grundlicht (`inner_col`). Torrahmen, Birken, Brunnen, Tortürme und die Wand der Wachstube blenden um den Helden aus.
- **Hydra** ist Endboss von Level 3. Hydra A von Codex ist geliefert, der Einbau ist zurückgestellt (Nutzer 08.12.).
- **Balancing:** nichts geändert. Die Burg nutzt vorerst Gegner und Bosse von Akt 1.

## Tests (09.12., Paket B)
- **Stufe 3 PASS:** docs, effects, anchors, static, regression 628 (Absturzcode beim Beenden nach vollständigem Ergebnis, nach Regel PASS), feature 1220, boss 287, level 46, world 230.
- **Prüfer `qa`:** keine Laufzeitfehler; ein Textfehler (Makellos-Ladung bei „jedem Combo-Hit“ statt nur am Ende der Folge) vor dem Lauf behoben.
- **`visual-qa`:** Fusionskarte, Zauber-Reiter, Tooltip und Linienfenster (Kopie von `uishot` mit einer Klasse): Soll-Punkte von B erfüllt, Texte lesbar. Befunde an älteren Teilen (Farbe der eigenen Reaktionslinien, Lage von Linienfenster und Tooltip, Symbolgrößen) offen in [[Bugs & Ideen]] „Oberfläche nach Paket B“; der kleine Blitz ist bei Codex nachbestellt.
- **Davor E** (09.12.): Stufe 3 PASS im fünften Lauf; zum Absturz 0xC0000005 der Testprogramme siehe [[Bugs & Ideen]].

## Offen (Information)
- **Spieltest 08.12.** ([[Bugs & Ideen]] 28–35): Plan vom Nutzer abgenickt (08.12.). Fertig: A (Reaktion frisst den Zustand, Sturmtotem, Sprung der Eliten), E (Gegner sperren den Weg, Taumeln), D (Morgenstern entworfen, Bau nach Lieferung von Codex), B (Sammelkarte, „Combo-Hit“, Fusion). Als Letztes: C (Samurai: drei Combos mit Ladungen, erste Werte freigegeben: Combo 1 je Hieb 1,0 s Schaden 40, Combo 2 drei Schnitte in 0,5 s je ×0,6 Kreis 120 px, Finale zwei Hiebe, 2 s Aufladen, Rundumschnitt ×4 Radius 170, 5 s Schwertkreise alle 0,5 s bis 400 px ×1,5; ein Treffer setzt nur die laufende Combo zurück, das Finale ist geschützt).
- **Absturz 0xC0000005 der Testprogramme:** Ursache offen, nicht der Ton; kann bei jeder Codeänderung wieder auftauchen ([[Bugs & Ideen]]).
- **Perfektes Ausweichen:** öffnet weiter auch Eliten und Wächter (Auslegung des Agenten, [[DECISIONS]] „Paket E“); der Nutzer kann das kippen.
- **Nebelgrat:** eigene Gegner und Bosse für Akt 2, Musik, Silhouette verdeckter Gegner in 3D-Leveln (Idee), persönliche Abnahme ([[Bugs & Ideen]] „Burg Nebelgrat“).
- **Hydra:** [[Bugs & Ideen]] „Hydra Teil 1–3“: Kampf nicht gespielt, kleinere Sichtbefunde, Halle bleibt nach verlorenem Leben geschlossen.
- **Oberfläche:** GUI bei 1080p um 1,5 gestreckt (Paket F (1)).
- **Balancing:** Empfehlungen, nicht geändert (Samurai −29 %; Bosse × 6, Paket C).
- **Wartet auf Codex:** Symbole der Reaktionen, Fusion und Combo-Hit (Auftrag 08.12.), Morgenstern mit Kette (Auftrag 08.12.), Gegner des Versunkenen Tempels, Ausholpose, Aufstehen der Wächter, Waldböden, Video zur Ladung.
- **Aufräumen bei geschlossener IDE:** Samurai-Sprites `attack1–3`, Tafeln `spr_fx_atk_samurai_hit1–9`.
- **Persönliche Abnahme:** 3D-Level, Talentfenster, schwere Hiebe, Wächter, Marker und Minimap, Schrift, Hydra, Burg Nebelgrat.
- **GameMaker:** „Neu laden“ wählen. `ObjectSpawner/Step_0.gml` (Leerzeile der IDE) bleibt uncommittet; Commits sind lokal. Fremde unversionierte Ordner nicht anfassen.
