---
tags: [system, welt3d, karten, ereignisse]
updated: 2026-12-24
---
# Karten & Etagen

## Zweck
Erzeugte Karten der 3D-Welten (Auftrag K73 des Nutzers vom 17.12.2026, Mechanik nach den Karten von Path of Exile): Jeder Lauf setzt seine Karte aus den Bausatzteilen von Codex zusammen, in allen vier Welten, mit etwa dreimal der Fläche eines Grundrisses und mit Laufwegen. Auf der Karte liegen Ereignisse (Arenen, Wellenkreise) und der Weg zur nächsten Etage. Soll: [[Roadmap & Vertical Slice]] K73, [[Kampf & Begegnungen]]. Grundrisse und Darstellung: [[Welt 3D]].

## Stand (18.12.2026)
- **Godot-Fassung (22.12.2026, K81 Paket 5 Teil 5, nicht abgenommen):** übertragen nach `godot/scripts/sim/map_gen.gd` (`MapGen`) und `map_events.gd` (`MapEvents`; seit Paket 6 Teil 4 `resume` für den fortgesetzten Lauf), Zahlen und Zufallsfolge unverändert; im Spiel und in Aufnahmen ist jede Karte erzeugt, der Boss-Test und `nogen` behalten den Grundriss. Stand und Abweichungen: [[Godot-Fassung]]. Nicht übertragen: das Fortsetzen eines Laufs (Paket 6), Marken über ruhenden Ereignissen (`hud_cues`).
- **Im Spiel:** Im echten Spiel und in „Run ab Minute X“ ist jede Karte erzeugt. Tests, Bosstests, Testraum und Szenen behalten die festen Grundrisse, außer ein Test setzt `global.w3g_force`.
- **Aufbau einer Karte** (`scripts/w3_gen`, Präfix `w3g_`): 3 × 3 Zonen zu 2304 Einheiten, also 6912 × 6912 (der Raum `RoomWorld3D` hat diese Größe; ein Grundriss belegt davon 4096 × 4096, `w3_size`).
  - Die Zonen bilden ein Labyrinth: ein zufälliger Spannbaum ab der Startzone in der unteren Reihe, dazu zwei Verbindungen mehr (Schleifen). Jede Verbindung ist eine Öffnung in der Wand zwischen zwei Zonen (380 breit) mit einem Rahmen aus dem Bausatz.
  - Die Bosszone in der oberen Reihe trägt den Bossplatz des Grundrisses: Arena, Schaustück davor und ein Rand, kopiert mit allen Plätzen, Wänden, Toren, Lichtern, Flammen, Öffnungen im Boden und der Bodenkarte darunter. Ihre Öffnungen treffen die Tore des Bossplatzes; der Verlauf des Levels ab Minute 25 (Nebel, Endboss, [[Level & Welten]]) läuft dort wie im Grundriss.
  - Wege führen von jeder Öffnung zur Mitte ihrer Zone (auf die Bodenkarte gemalt, frei von Gestrüpp, mit Laternen oder Feuerschalen). Abseits der Wege liegen Lichtungen für die Fundorte des Laufs ([[Weltkarte & Laufziele]]), zwei Arenen, zwei Wellenkreise und den Weg nach unten.
  - Wände in Nord-Süd-Richtung sind hoch, Wände in Ost-West-Richtung niedrig (die Kamera blickt nach Norden über sie hinweg). Der Rand ist dicker.
  - Aussehen je Welt in `w3g_style`: Wald (Baumwände mit Wurzeln, Haine, Farne, Laub, Steinplatten am Weg), Tempel (Außenmauern, Säulen, Hoftore, Bruchstücke, Feuerschalen), Versunkener Tempel (Bodenplatten überall, Mauern, Felsen, Korallen und Blüten mit Leuchten), Nebelgrat (Mauern, Ringmauer am Rand, Torbögen, Birken, Gerät des Burghofs, Laternenpfähle).
  - Gleicher Lauf, gleiche Etage, gleiche Welt ergeben dieselbe Karte (Samen des Laufs, `run_progress().seed`).
- **Laden** (`w3_room_start`, `w3_kit_load`): `w3g_world` liefert den Grundriss in der Form von `w3_world_data` mit dem Feld `gen`. `w3g_kit_place` setzt die Plätze (Bossblock verschoben, dann die erzeugten), `w3g_kit_marks` Lichter und Flammen, `w3g_ground` malt die Bodenkarte (2048 Texel über die Karte: Flecken und Wege in den Kanälen der Welt, der Bossblock aus der Karte von Codex). Pfützen der Wasserkarte gibt es auf erzeugten Karten nicht; der Versunkene Tempel steht wie im Grundriss überall im Wasser.
- **Ereignisse** (`scripts/map_events`, Präfix `mev_`), erste Werte in `mev_config`:
  - Arena: Ring aus Mauerstücken (Radius 470, wo der Platz fehlt kleiner bis 350) mit einer Tür zum nächsten Weg. Wer im Ring steht, weckt den Wächter (die drei Minibosse der Reihe nach, 60 % Leben für einen Kampf von etwa einer Minute). Die Tür schließt sich (Verschluss des Bausatzes und Sperrkreise), es kommt keine Horde (`mev_population` über `population_encounter`), die Bosse des Zeitplans warten. Sein Fall öffnet die Tür und lässt eine Elementkugel mit Wahl aus drei Elementen fallen, dazu selten ein Gegenstand (`equipment_arena_drop`). Ab Minute 24 bleibt jede Arena zu; solange ein Boss lebt, erwacht keine.
  - Wellenkreis: acht Steine um eine Lichtung. Wer darin steht, ruft drei Wellen (10, 14, 18 Gegner, die letzte mit einer Elite); nach dem letzten Treffer bleibt eine Kugel mit Wahl aus drei. Ab Minute 24 nicht mehr.
  - Weg nach unten: ein Bogen des Bausatzes. Er erwacht, wenn beide Aufgaben der Etage erledigt sind (die Laufziele, gezählt ab Beginn der Etage; „Bezwinge eine Arena“ und „Halte einen Wellenkreis“ kommen dazu). Sobald er offen ist (seit 19.12.2026, im Spiel war er nicht zu finden): kräftiges violettes Licht im Bogen, außerhalb des Bildes ein violetter Pfeil am Bildrand mit „ABSTIEG“, im Bild „WEG NACH UNTEN / hineintreten“ auf einer dunklen Plakette vor dem Bogen, beim Hineinstellen ein Ring an den Füßen, der sich über die Wartezeit füllt (`mev_portal_hint_draw` aus `mev_hud_draw`; seit K76 mit `hc_goal_arrow`, `hc_glow` und `hc_plate` der gemeinsamen Kennzeichnung, [[Spielgefühl]]). Wer 1,2 s darin steht, kommt auf die nächste Etage: neue Karte derselben Welt, Gegner der Etage n mit Faktor 1 + 0,2 × (n − 1) auf Leben und Schaden (`w3g_stage_factor`). Nicht, solange ein Boss lebt oder sobald der Verlauf des Levels begonnen hat (Minute 25: Endboss und Nebel auf der Etage, auf der der Held ist).
  - Etagenwechsel (`mev_stage_next`): Gegner und ihre Geschosse gehen ohne Beute, Truhen, Gegenstände am Boden und Elementkugeln kommen mit zum neuen Start. Fundorte, erkundete Fläche, Marker und Aufgaben beginnen neu.
- **Anzeige:** Unter der Minikarte „ETAGE n ◆ AUFGABEN x/2“ bzw. „Der Weg nach unten ist offen“, Meldungen der Ereignisse als Band unter den Toasts (`mev_hud_draw`, seit K75 im Baukasten, [[UI, HUD & Menüs]]). Weltkarte und Minikarte zeigen die erzeugte Karte mit ihren Wegen und, sobald gefunden, Arena, Wellenkreis und Weg nach unten (`mev_map_icons`, Symbole in `world_map_icon`).
- **Tests:** Suite `world`, Fälle `gen_wald`, `gen_tempel`, `gen_schrein`, `gen_nebelgrat` (Karte, Wege vom Start zu allen Toren, Ereignissen und Fundorten, Arena, Wellenkreis, Etage 2, Aufnahmen `gen-<welt>-start/-boss/-arena/-wave/-portal/-map`), dazu 80 Karten ohne Zeichnen (20 je Welt) mit Flutung.
- **Goldene Stadt (24.12.2026, nur Godot, nicht abgenommen):** Wandart `chasm`: Klüfte mit Brücken statt Wänden, ein Riss am Rand, große Öffnungen und begehbare Bodenfenster über der Tiefe. Einzelheiten: [[Godot-Fassung]] „Die goldene Stadt“.

## Abhängigkeiten
[[Welt 3D]] (Laden, Kollision, Wegfeld, Licht), [[Weltkarte & Laufziele]] (Fundorte, Aufgaben, Karte), [[Level & Welten]] (Verlauf des Levels ab Minute 25), [[Bosse]] (Minibosse, Zeitplan), [[Elemente]] (Kugeln mit Wahl), [[Ausrüstung]] (Fund aus Arenen), [[Gegner & Spawns]] (Horde, Etagenfaktor).

## Probleme / offen
- Abnahme im Spiel durch den Nutzer (Aussehen je Welt, Größe, Wege, Ereignisse, Etagen).
- Alle Zahlen sind erste Werte: Arena-Leben 60 %, Wellen 10/14/18, Etagenfaktor +20 %, Anzahl der Fundorte und Ereignisse.
- Pfützen und Bachläufe der Wasserkarten fehlen auf erzeugten Karten; die Bodenkarte hat an den Kanten des Bossblocks harte Übergänge.
- Weitere Ereignisarten (Höhlen, Schreine mit Prüfung) sind nicht gebaut.
