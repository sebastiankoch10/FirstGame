---
tags: [design, verbindlich, architektur, rendering, animation, performance]
updated: 2026-12-22
status: verbindlich als Zielarchitektur; Entscheidungen mit „Offen“ brauchen die Zustimmung des Nutzers
---
# Technische Architektur

Rang 2 unter [[Leitbild]]. Beschreibt, **wie** die Anforderungen aus [[Visuelles Leitbild & Animation]], [[Fähigkeiten, VFX & Audio]] und [[Kampf & Begegnungen]] in GameMaker 2024 (Runtime 2024.14.4.268) umgesetzt werden. Die Systemkarte im Detail steht in `docs/Systeme/`.

## 1. Ist-Architektur (Audit 25.11.2026)

| Bereich | Ist | Bewertung |
|---|---|---|
| Hauptschleife | `ObjectController` Step: Bosswelt, Zauber, Passiva, Talente/Ausrüstung. `Draw_73` zeichnet Zauber, Bossgefahren, Beute nach dem Licht | tragfähig |
| Bossgefahren | `bv2_zone/line/sector/ring/bullet` mit Warn- und Aktivzeit, **einer Uhr je Boss** (`v2_clock`); Choreografie `boss_choreo`; Darstellung `attack_telegraph` | **Kernstück einer Zeitachse**, nativ getestet. Erweitern statt ersetzen. |
| Spielerangriffe | Schwert: festes Zeitraster in `master_combat` (`timings=[0,4,16,22,34,42,56]` Frames), `ObjectSwordHitbox`. Stab/Bogen: Kombozähler in `class_weapons`, Projektile als Objekte (`ObjectLightningball`) | Zeitachsen existieren, aber je System anders |
| Zauber | `spell_v2`: Felder, Einschläge und Verbindungen als Structs; Darstellung als gestrecktes 4-Frame-Sprite (`spell_fx_draw`) plus Vektorformen | funktional, visuell der Hauptmangel |
| Partikel | `spell_vfx`: eigener Struct-Pool (Grenze 420), Sichtfeld-Culling, additive Vektorformen | Pool und Culling gut; Darstellung nicht auf dem Pixelraster |
| Licht | `atmosphere`: multiplikative Lichtfläche in halber Auflösung, Budget 72 Quellen | gut |
| Spieleranimation | Zustand → Sprite `spr_fg_<figur>_<aktion>_<richtung>`; Sprung, Fall, Slide und Ausweichen wählen Posen nach Fortschritt | einfach; keine Ereignisse, keine Übergänge, keine Sekundärbewegung |
| Ausrüstung | an der Figur unsichtbar (seit 29.11. auch die Waffe; `equipment_visual` und die Ebenen-Atlanten entfernt) | sichtbare Ausrüstung nur mit neuer Entscheidung und eigener Grafik je Figur |
| Gegneranimation | Sprite je Aktion und Richtung, Frame-Index nach Zeit | einfach |
| Bossanimation | Drache: Aktion → Sprite (2–4 Frames), Spiegeln, Atmen per Skalierung, Flug per Höhenversatz, **Maul-Anker** (`dragon_art_anchor`) | kein artikulierter Körper; Anker sind ein erster Ansatzpunkt |
| Audio | `audio_manager`/`fg_sfx`: 16 Stimmen, 2 je Cue, Musik-Überblendung | Grundlage für eine Ereignisschicht |
| Shader, Partikelsysteme, Sequenzen, Skelett-Animation | **nicht verwendet** | — |
| Rendering | Kamera 800×600, Viewport 1366×768, Fenster und App-Surface 1280×720, Texturfilter aus | **Fehler:** nicht-uniforme Skalierung (siehe R1); behoben am 25.11. (R1, R2 Variante B) |

**Gemessen (Testkopie, Minute 0, Wald):**
- 1.115 Instanzen, überwiegend Szenerie, dabei 23 Gegner.
- `fps_real` ≈ 380 ohne VSync-Grenze.
- Frühere Messung mit 150 Gegnern: 16,7 ms (VSync-gedeckelt, grob).

## 2. Architekturdefizite

| Nr. | Defizit | Art |
|---|---|---|
| A1 | Verzerrte, nicht-uniforme Skalierung (4:3-Kamera auf 16:9-Ausgabe) | fundamental, Rendering |
| A2 | Kein gemeinsames Pixelraster (Artpixel = 0,25–1,65 Welteinheiten; Vektoreffekte) | fundamental, Rendering/Assets |
| A3 | Keine gemeinsame Zeitachse für Animation, Gameplay, Effekt und Ton. Boss, Schwert und Klassenwaffen lösen das jeweils anders. | fehlendes System |
| A4 | Keine Animationsereignisse, keine Übergänge, keine Sekundärbewegung | fehlendes System |
| A5 | Große Bosse sind Einzelsprites, kein artikulierter Körper | fehlendes System |
| A6 | VFX ohne Profile oder Bänder; Größe = Radius-Streckung | bestehendes System verbessern |
| A7 | Audio ohne Ereignisschicht (Drosselung, Priorität, Varianten nur teilweise) | bestehendes System verbessern |
| A8 | Keine Qualitätsstufen (LOD) für Effekte *(Ist 25.11.: Einstellung Effektqualität Niedrig/Mittel/Hoch)* | bestehendes System verbessern |

## 3. Vergleich der Animationstechniken (GameMaker 2024)

Bewertung: ++ sehr gut, + gut, o mittel, − schwach, −− ungeeignet.

| Technik | Qualität | Machbarkeit GM 2024 | Leistung | Aufwand | Wiederverwendung | Eignung | Pixel-Treue | Einsatz in FirstGame |
|---|---|---|---|---|---|---|---|---|
| Frame-by-Frame | ++ (wenn gut gezeichnet) | ++ | ++ | −− (je Frame und Richtung) | − | kleine Gegner, Spielerposen | ++ | **ja**: Spieler-Grundposen, normale Gegner |
| Hierarchische Sprite-Teile (Parent-Child) | + | ++ (eigene GML-Struktur) | + | o | ++ | große Bosse, Waffen | o (Rotation bricht das Raster, siehe R3) | **ja**: Bosse, Waffen, Anhänge |
| Skelett-Animation mit Spine | ++ | + (Laufzeit eingebaut) | + | o | ++ | Bosse, Menschen | o | **nein**: Der Editor ist kostenpflichtig. Nutzerentscheidung 25.11.: immer kostenlose Werkzeuge |
| Eigenes Bone-System in GML | + | + | + | o bis − (einmalig) | ++ | Bosse | o | **ja (entschieden 25.11.)**: schlanker Cutout-Rig |
| Mesh-Verformung (Vertex-Buffer, `draw_sprite_pos`) | + | o | + | − | + | Flügelhäute, Stoff, Schleim | − | punktuell: Flügel, Umhang-Saum |
| Prozedurale Animation (Sinus, Federn) | + | ++ | ++ | ++ | ++ | Atmung, Wippen, Nachschwingen | + (auf ganze Pixel runden) | **ja, überall** als billige Lebendigkeit |
| Inverse Kinematik (2-Glied, analytisch) | + | ++ | ++ | o | + | Beine und Füße großer Bosse, Hals | o | **ja**: Drachenbeine, Hals mit Blick |
| Sprite-Layering | + | ++ (Ist bei Ausrüstung) | + | o | ++ | Spieler | ++ | **ja**: Erweiterung um Haar und Umhang als eigene Ebenen |
| Ankerpunkte | ++ (für Synchronität) | ++ (Ist: Maul-Anker) | ++ | + | ++ | Waffen, Projektile, Effekte, Hitboxen | ++ | **ja, Pflicht** für alle Angriffsquellen |
| Sekundäranimation (Federketten) | ++ | ++ | + | o | ++ | Haar, Umhang, Schweif, Flügel | o | **ja** |
| Animations-Blending | o | o | + | o | o | Pixel-Frames lassen sich nicht überblenden | −− (Überblendung verschmiert) | **nein** für Pixel-Frames; stattdessen **Übergangsposen**. Für Rig-Posen (Winkel) ja |
| Kontrollierte Rotation/Skalierung | o | ++ | ++ | ++ | + | Zieldrehung, Atmen, Squash | − ohne Raster-Rendering | nur nach R3 |
| Shader-Effekte | + | + (GLSL ES) | + | o | ++ | Trefferblitz, Kontur, Palette, Hitze, Auflösen | + | **ja**, gezielt (R4) |
| Vorgerenderte 3D-Animation als Pixel-Art | ++ (Bewegung) | o (Pipeline außerhalb, Blender kostenlos) | ++ | −− (Modelle nötig) | o | große Bosse | o (Stilbruch-Gefahr) | **Offen**, nur als Experiment; passt nicht zu den vorhandenen gezeichneten Assets |

### Empfehlung: Hybrid je Inhaltstyp

| Inhalt | Technik |
|---|---|
| Spielerfiguren | Gezeichnete Grundposen (Ist) **plus** Übergangsposen (Landung, Richtungswechsel, Ausholen) **plus** eigene Ebenen für Haar und Umhang mit Federversatz (1–2 Artpixel, auf ganze Pixel gerundet) **plus** prozedurale Neigung und Atmung. Kein Rig, damit die gezeichnete Qualität erhalten bleibt. |
| Normale Gegner | Frame-Animation (Ziel: Lauf 6–8 Frames je Richtung), dazu prozedurales Wippen, Lehnen und Treffer-Wackeln, Anker für Angriffe |
| Elite und Minibosse | Frame-Animation plus Anker plus ein bis zwei getrennte Teile (Waffe, Schild, Kopf) |
| Hauptbosse | **Cutout-Rig in GML**: Teile als Pixel-Sprites je Körperregion, Bone-Hierarchie, Schlüsselposen mit Easing, IK für Beine und Hals, Federketten für Schweif und Flügel. Gerendert nach R3. Hitboxen an Bones. |
| Waffen und Ausrüstung | Ebenen (Ist) plus Anker an der Hand, Verwischungsbilder als eigene Effekt-Sprites |
| Effekte | VFX-Bausteine (siehe 4.4) |

## 4. Zielarchitektur: gemeinsame Bausteine

Prüfregel: zuerst Bestehendes erweitern, nur bei echtem Defizit neu bauen. Kein vorsorgliches Neuschreiben.

### 4.1 Attack Timeline (A3), Erweiterung des bv2-Prinzips
- **Daten:** Eine Fähigkeit oder ein Angriff ist eine Zeitachse aus Ereignissen auf **einer Uhr des Besitzers** (Spieler, Gegner, Boss):
  ```
  {length:0.9, events:[
    {t:0.00, ev:"pose", clip:"tail_windup"},
    {t:0.00, ev:"telegraph", shape:"sector", radius:260, span:120, warn:0.6, height:"ground"},
    {t:0.05, ev:"sfx", cue:"dragon_tail_windup"},
    {t:0.60, ev:"hitbox_on", bone:"tail_tip", radius:34, height:"ground"},
    {t:0.60, ev:"vfx", profile:"dust_sweep", bone:"tail_tip"},
    {t:0.82, ev:"hitbox_off"},
    {t:0.82, ev:"pose", clip:"tail_recover"}]}
  ```
- **Verarbeitung:** Gameplay, Animation, VFX und Audio lesen dieselbe Zeitachse. Pause hält die Uhr an. Bei variabler Bildrate werden Ereignisse nach Zeit ausgelöst, nicht nach Frames.
- **Bestehendes übernehmen:**
  - `bv2_*` sind die Ereignisse `telegraph`, `hitbox_on` und `hitbox_off` für Bossflächen.
  - Das `master_combat`-Raster wird zur Schwert-Zeitachse.
  - Die `class_weapons`-Kombos werden zur Zeitachse je Kombostufe.
  - **Migration schrittweise; Verhalten und Werte bleiben gleich.** Die Telemetrie-Anker in `QA/tools/telemetry_injections.py` werden mitgezogen.
- **Ist (25.11.), Kern:** `scripts/attack_timeline`.
  - Schwertkette (`sword_chain`) und alle Kombostufen von Arkanistin und Waldläufer laufen als Zeitachse, mit unveränderten Werten.
  - Uhr bleibt die des Besitzers (`sword_combo_clock` bzw. Countdown `class_release`); Einheit sind Spielschritte, wie bisher.
  - Offen: VFX- und Ton-Ereignisse als eigene Ereignisarten, Boss-Angriffe (`bv2_*`, Drache) auf dieselben Definitionen, Auslösung nach Zeit statt Schritt.

### 4.2 Animation Controller (A4)
- **Aufgabe:**
  - Zustand → Clip (Frames bzw. Rig-Pose, Wiedergabe nach Zeit oder nach Fortschritt);
  - Übergänge mit Übergangsposen;
  - **Ereignisse** je Frame bzw. Zeitpunkt (Fußaufsatz, Kontaktframe, Freigabe);
  - Abbruchregeln (Eingabe bricht jede rein visuelle Phase ab).
- **Gemeinsam genutzt** von Spieler, Gegnern und Bossen. Er ersetzt die verstreute Auswahl in `ObjectPlayer/Step_0`, `master_skeleton` und `dragon_animation`, schrittweise.
- **Sekundärbewegung:** ein Federmodul (Feder-Dämpfer je Ebene bzw. Kettenglied), aus dem Bewegungsvektor gespeist. Ausgabe auf ganze Artpixel gerundet.

### 4.3 Rig-System für große Bosse (A5)

**Ist (25.11.), erste Stufe für den Drachen:**
- 2D-Skinning statt Teilen: Ein 24-px-Gitter über dem Original-Frame wird durch Knochen mit weichen Distanzgewichten verformt (FK, Eltern-Kind). Gezeichnet als texturierte Dreiecksstreifen.
- Vorteile: Keine Zerlegung, keine verdeckten Lücken, keine Nähte, kein neues Artwork.
- Grenzen:
  - Knochenlage je Pose gemessen (Flügel links und Schweif überall, Kopf/Hals/Flügel rechts nur Ruhepose).
  - Große Winkel verzerren Pixel; deshalb kleine Amplituden.
  - Hitboxen hängen noch nicht an Knochen.
- Schalter: `#macro DRAGON_RIG_ENABLED`.

Ausbaustufe (Soll):
- **Daten:**
  - Bones (Elternteil, Länge, Ruhewinkel), Teil-Sprites mit Drehpunkt;
  - Zeichenreihenfolge je Blickrichtung;
  - Schlüsselposen je Aktion, Easing.
- **Prozedural:**
  - Federketten für Schweif, Hals und Flügel;
  - 2-Glied-IK für die Beine mit Fußankern am Boden;
  - Blickrichtung des Kopfes.
- **Hitboxen und Hurtboxen** als Kapseln an Bones, auf der Uhr des Bosses aktiv. Debug-Anzeige über das vorhandene F10-Körperbox-Overlay.
- **Teile-Quelle:** Zerlegung der vorhandenen Drachen-Grafik in Regionen mit dem Werkzeugansatz aus `tests/tools/characters/` (Segmentierung). Fehlende verdeckte Bereiche werden ergänzt. **Die Originale bleiben unverändert.**

### 4.4 VFX-System (A6, A8): Erweiterung von `spell_vfx`
- **Emitter-Profile (Daten):** Element, Bausteine, Partikelzahl, Lebensdauer, Licht, Deckkraft, Ton-Variante; **je Band** (Basis, Mittel, Endgame) plus Talent-Zusatzmerkmale.
- **Partikel:**
  - Pixel-Sprites (1–4 Artpixel, kleiner Atlas) statt Vektorformen;
  - Position auf das Raster gelegt (Sprite- bzw. Feinraster nach R2);
  - Pool mit Budget (Ist: 420).
- **Ebenen:**
  - Bodenmale (unter Figuren);
  - Welt (mit Tiefe);
  - additives Licht (weiche Ebene);
  - Gegnergefahren darüber (Hierarchie).
- **Qualitätsstufen:**
  - Partikel-Multiplikator, Sekundärbewegung an/aus, Lichtauflösung;
  - *Ist 25.11.:* `vfx_quality()` (0 Niedrig, 1 Mittel, 2 Hoch = Standard) in `spell_vfx`. Partikelanteil 35/65/100 % über einen festen Zähler (kein Zufall), Pool 150/280/420, weiches Glühen erst ab Mittel, Sekundärbewegung (Haar, Umhang, Boss-Rigs) erst ab Mittel. Lichtauflösung noch nicht;
  - automatische Dämpfung eigener Effekte bei aktiven Bossgefahren (Vorschlag).

### 4.5 Telegraph-System (vorhanden: `attack_telegraph` + `bv2`)
- **Erweiterung:**
  - Regel für die Intensivierung zum Ende hin;
  - Ankündigungston-Ereignis;
  - Prioritätsebene;
  - Nutzung für Elite- und normale Gegner mit großen Flächen.
- Keine zweite, parallele Warnlogik (Auftrag 22.11.).
- **Ist seit 27.11.:** Alle Boss- und Minibossattacken laufen über `bv2` (Drache und Minibosse zusammengeführt); Darstellung und Zündung je Art an einer Stelle (`scripts/hazard_looks`).
- **Seit 27.11. (Drache), seit 30.11. für alle Gegner umgesetzt:** Die Darstellung wechselt von Markern zu den Vorzeichen der Attacke selbst ([[Kampf & Begegnungen]] 5.0, Leitbild G19). Uhr, Geometrie und Treffertest bleiben; die Vorzeichen lesen dieselbe Uhr und dasselbe Geometrie-Struct.

### 4.6 Projektile
- **Ist:** Spielerprojektile als Objekte, Bossprojektile als Structs (`bv2_bullet`).
- **Vorschlag:** Spielerprojektile langfristig ebenfalls als Struct-Pool. Das bringt Leistung bei Ranger-Salven und gleiche Trefferlogik.
- Erst messen, dann umbauen.

### 4.7 Audio-Ereignisse (A7): Schicht über `fg_sfx`
`audio_event(id, x, y, band)` mit:
- Mindestabstand je Cue;
- Priorität;
- Zufallsvariante, Tonhöhenstreuung;
- Band-Varianten;
- Bündelung gleichzeitiger gleicher Ereignisse;
- Absenken der Musik bei Bossankündigungen.

### 4.8 Bossmechanik-Sequenzen
Vorhanden (`boss_choreo`). Künftig als Folge von Zeitachsen (4.1), damit Körper (4.3), Warnungen (4.5), Effekte (4.4) und Ton (4.7) automatisch synchron sind.

### 4.9 Weltverlauf eines Levels (Dynamic World Progression, Prototyp 27.11.)
Soll in [[Kampf & Begegnungen]] 10, Ist in [[Level & Welten]].
- **Entscheidung: derselbe Raum mit dynamischer Schicht**, kein Raumwechsel.
  - Geprüft: `ObjectController` und `ObjectPlayer` sind nicht persistent; ein Raumwechsel mitten im Run würde Run-Zustand, Zauber, Bosse und HUD verlieren und verlangt einen eigenen Umbau.
  - Der Bossplatz steht deshalb im Grundriss des 3D-Levels von Anfang an (`dwp_prepare_fixed`); der je Lauf im 2D-Wald gebaute Tempelhof samt Texturgruppe `Level_Ruin` ist mit dem 2D-Wald entfernt (09.12.2026).
  - Für ein Level in einem eigenen Raum braucht es persistente Run-Daten.
- **Verantwortlichkeiten** (ein Skript `world_progression`, klar getrennte Funktionen statt eigener Systeme):
  - Verlauf: Nebelzone in Schichten von 128 px um den Bossplatz, ein offenes Tor je Lauf aus dem Run-Seed.
  - Gegner: `population_step` unverändert (Spawns am Bildrand, blockierte Punkte werden gemieden).
  - Bossbegegnung: Zeitplan je Level in `level_definitions` (`boss_times`); der Endboss-Slot gehört dem Weltverlauf (`dwp_owns_slot`), der Zeitplan pausiert während des Übergangs (`dwp_schedule_locked`).
- **Leistung:** Arbeit im 0,1-s-Takt (Tore, Nebel). Offen: Schließt ein Tor, baut `w3_gate_close` Puffer neu; im Zeitraffer der Tests kostete das bis 21,6 ms in einem Bild, in normaler Spielzeit etwa 21 ms (10.12., [[Bugs & Ideen]]).
- **Grenze:** kein abschnittsweiser Generator; jedes Level ist ein fester Grundriss.

## 5. Rendering-Entscheidungen

### R1: Verzerrung beheben (Priorität 1)
- **Ist:**
  - Kamera 800×600 auf 1280×720 ergibt x×1,6, y×1,2.
  - Kamera und Folgelogik nutzen feste Zahlen (`x-400`, `y-300`, `800`, `600` in `ObjectPlayer`).
- **Optionen:**

  | Option | Sichtbarer Weltausschnitt | Skalierung 720p / 1080p | Folgen |
  |---|---|---|---|
  | a) 1067×600 | +33 % Breite, gleiche Höhe | 1,2 / 1,8 | mehr Horizont, Spawnabstände ändern sich |
  | **b) 960×540 (Vorschlag)** | Fläche ≈ heute (518k statt 480k): +20 % Breite, −10 % Höhe | 1,333 / **2,0** (ganzzahlig bei 1080p) | geringe Gameplay-Änderung; Raster bei 1080p perfekt |
  | c) 1280×720 | fast doppelte Fläche | 1,0 / 1,5 | starke Gameplay-Änderung |

- **Umsetzung:**
  - Kamerafläche aus einer Konstante, Folgelogik relativ zur Kameragröße;
  - Viewports aller Räume auf 16:9;
  - Prüfung aller Stellen, die die Sichtgröße nutzen (`survivor_balance` Spawnring, Boss-Notfallteleport außerhalb des Bildes, Minimap, Boss-Testmodus).
  - Tests: `level`, `boss`, `regression`, `visual`.
- **Entschieden und umgesetzt (25.11.):** Option b, 960×540.
  - `#macro VIEW_W/VIEW_H` in `scripts/gameplay`; Kamera und Folgelogik in `ObjectPlayer` nutzen die Konstanten.
  - Spiel-Räume haben 16:9-Viewports (1280×720).

### R2: Einheitliche Pixeldichte (bisherige Darstellung)

**Stand 15.12.2026.** R2 beschreibt die bisherige Kampagne. Für die Umstellung K67 gilt [[Visuelles Leitbild & Animation]] 4.5. Die Größe des Kameraausschnitts aus R1 ist unabhängig von der Anzahl der Pixel auf der Zeichenfläche.

- **Zielregel:** **1 Artpixel = 1 Welteinheit für alle Sprites**, so wie die Umgebung heute schon gezeichnet ist.
- **Machbarkeit:** Die Quellatlanten der Spielerfiguren haben bereits etwa 157 px je Zelle (1254/8). Das entspricht fast der heutigen Bildschirmgröße (96 × 1,65 ≈ 158).
  - Neu importiert mit Faktor 1,0 auf eine 160er-Leinwand werden sie **detailreicher und rastertreu**, ohne die Figur zu ändern.
  - Für Gegner und Bosse gilt dasselbe aus deren Quellen (Bosse: Export in Zielgröße statt 512er-Sprites mit Faktor 0,25–0,8).
- **Feinraster:**
  - **Variante A:** App-Surface in Ausgabeauflösung. Partikel dürfen auf halbe Welteinheiten (= 1 Bildschirmpixel bei 1080p).
  - **Variante B:** Welt in eine 960×540-Fläche rendern, ganzzahlig bzw. „sharp-bilinear“ hochskalieren, Effekte und Licht in Ausgabeauflösung darüber. Diese Variante ist rastertreuer bei 720p, kostet aber mehr Umbau.
  - **Entschieden und umgesetzt (25.11., Generalfreigabe des Nutzers): Variante B, abgewandelt.**
    - Befund vorher: Die 960×540-Welt wurde auf 1280×720 ausgegeben (Faktor 1,333), jede dritte Pixelspalte doppelt breit; beim Bewegen flimmerte es.
    - Welt, Effekte und Partikel liegen alle im Weltraster (App-Surface 960×540). Effekte in Ausgabeauflösung hätten wieder zwei Pixelgrößen gemischt; nur das Licht bleibt weich (eigene halbe Auflösung, gefiltert).
    - Ausgabe in `scripts/render_pipeline` über das persistente `ObjectRender` (Post-Draw): ganzzahlig mit Nearest, sonst sharp-bilinear (Nearest auf das nächste ganze Vielfache, dann ein bilinearer Schritt), zentriert mit schwarzem Rand.
    - Fenster: größtes ganzes Vielfaches, das auf den Desktop passt; auf 1080p-Desktops 1280×720 (sharp-bilinear), Vollbild dort exakt 2×. Vollbild wird in `firstgame_settings.ini` gespeichert.
    - GUI bleibt 1280×720 (scharfe Schrift). Kamera auf ganzen Weltpixeln (`round`), damit Ebenen nicht gegeneinander zittern.
    - **Oberfläche seit 18.12.2026 (K75, Nutzer: ohne Pixelraster erlaubt):** HUD und neue Menüs zeichnet der Baukasten `scripts/ui_kit` in Bildpunkten einer Fläche von 1920×1080 (`UK_W`×`UK_H`), die über eine Weltmatrix auf das Spielbild gelegt wird (`uk_map`, `render_out_rect`). Formen kommen aus einem Shader mit Abstandsfeldern (`sh_ui_shape`: Rechtecke mit Radius, Rauten, Ringe und Bögen, Flüssigkeit in einer Scheibe, Linien, Verläufe, weiche Schatten), die Kantenglättung rechnet mit Bildpunkten je Einheit. Schrift: TrueType-Dateien aus `datafiles/fonts`, zur Laufzeit mit `font_add` geladen und als SDF gezeichnet (`font_enable_sdf`); dafür braucht Igor die Prefab-Bibliothek von GameMaker (`/pf=…\GameMakerStudio2\Prefabs`, alle Bauwerkzeuge). Gezeichnete Teile (`spr_uk_*`, Texturgruppe `UI` mit Mipmaps) liegen in doppelter Größe vor und werden mit linearer Filterung halb gezeichnet. Menüs, die noch nicht umgebaut sind, bleiben auf der GUI 1280×720; ihr Text (`ui_type`) nimmt seit Paket 4 in GUI-Ereignissen die Schnitte des Baukastens, nur Text in der Welt bleibt Pixelschrift. Menüs nach C über dem Spiel (seit Paket 2: Stufenaufstieg und Truhe, seit Paket 4 auch Pause, Weltkarte, Ziehmenü, Kugelwahl und Laufende) zeigen es weichgezeichnet: Solange `uk_backdrop_wanted` gilt, setzt `render_present` das fertige Bild erst in eine Fläche in Fenstergröße, `uk_backdrop_from` verkleinert sie auf ein Viertel, zeichnet sie zweimal weich (`fx_blur`), dunkelt auf 38 % ab und legt sie leicht vergrößert ins Fenster; HUD, Etagenzeile und Banner ruhen dabei.
    - ~~**HUD des Laufs seit 10.12.2026 auf dem Raster der Welt (K55, Nutzer: „Oberfläche bei 1080p scharf“, Konzept A)**~~ ersetzt durch K75 (18.12.2026): Die GUI von 1280×720 wurde bei 1080p ×1,5 ausgegeben, Pixel waren ungleich breit. Das HUD wird deshalb in eine eigene Fläche von 960×540 gezeichnet (ein HUD-Pixel = ein Weltpixel) und wie die Welt ausgegeben: bei ganzen Faktoren mit Nearest, sonst sharp-bilinear (`hud_pass_begin`, `hud_pass_end` in `scripts/hud`). Bei 1080p ist jedes HUD-Pixel 2 × 2 Bildschirmpixel. Die Symbole der Fähigkeiten zeichnet ein eigener Schritt in ihren 64 px darüber, Ziffern und Ränder ein zweiter HUD-Durchgang. Menüs, Tooltips und Testhilfen bleiben auf der GUI 1280×720.
    - Folge für Grafik: Was im Spiel skaliert oder gedreht wird, rastet auf das Weltraster. Bosse und Effekte werden deshalb in Zielgröße gebacken bzw. als Drehstufen vorberechnet (RotSprite, `tests/tools/art/pixelize.py`).
- **A/B-Vergleich (25.11., aus dem Schwertmeister-Quellatlas):**
  - Heute: 52-px-Figur ×1,65; bei 1080p sind die Pixel 3,3 px breit und 1,65-mal gröber als der Boden.
  - Mit Dichte 1,0: 86-px-Figur aus derselben Quelle, Pixel so groß wie der Boden, mehr Detail.
  - **Empfehlung: Dichte 1,0. Nutzerentscheidung 25.11.: umstellen. Umgesetzt am 25.11.** für Spielerfiguren und Ausrüstung:
    - Frames 160×160, Ursprung (80,145), `player_scale` 1,0.
    - Frame-Spezifikation in `tests/tools/characters/atlas.py` (`DENSITY`, `FRAME`, `OX`, `OY`); die Laufzeit liest sie aus den generierten Daten (`eqv_frame()`).
    - Gegner und Bosse folgen in eigenen Schritten (andere Quellen).
  - Umgesetzte Schritte:
    - Leinwand 96 → 160 px, Ursprung (48,88) → (80,147);
    - `atlas.py`/`render.py`/`build_characters.py` und alle Ausrüstungs-Atlanten neu bauen;
    - `eqv_piece_draw`-Konstanten und `player_scale` 1,65 → 1,0 anpassen;
    - Suite `visual` anpassen.
  - Hitboxen bleiben in Welteinheiten unverändert.

### R3: Rotation von Pixel-Art (Rig, Waffen)
Teile großer Rigs werden:
- (a) als vorgedrehte Varianten erzeugt (Pipeline, RotSprite-artig, 16–32 Schritte); oder
- (b) in ein eigenes Render-Ziel in Artpixel-Auflösung gezeichnet und als Ganzes auf das Raster gebracht.

**Vorschlag:** (b) für Bosse, weil einmal eine Fläche je Boss genügt; (a) für Waffen-Verwischungsbilder.

### R4: Shader (gezielt)
Trefferblitz (statt Farbmultiplikation), Kontur bzw. Randlicht zur Lesbarkeit des Spielers, Paletten- und Elementtausch, Auflösen beim Tod, Hitzeflimmern beim Feueratem, Windbewegung der Vegetation.

Alles optional und einzeln abschaltbar (Qualitätsstufen).

**Ist (17.12.2026):** Die Nachbearbeitung der Weltebene des 2D-Levels (`fx_post_world` in `scripts/render_fx`, Shader `sh_fx_bright`, `sh_fx_blur`, `sh_fx_composite`; seit 26.11.) lief nur ohne 3D-Welt und ist entfernt; `sh_fx_blur` bleibt. Im 3D-Level bearbeitet `w3_present` (Shader `sh_w3_post`) die 3D-Fläche mit Tiefenunschärfe und Vignette; seit 17.12. bekommen 3D-Fläche und Pixelebene (`fx_post_layer`, Shader `sh_fx_layer`) dieselben Druckwellen, Hitzeflimmern, Farbumschlag und Farbversatz ([[Rendering & Pixelraster]]). Glühen und Farbgebung fehlen im 3D-Level. Die Lesbarkeitsebene (Warnungen, Gefahren) bleibt unbearbeitet.

### R5: 3D-Welt je Level (Entscheidung 05.12.2026, Nutzer; Umsetzung läuft)
- **Ziel:** Die Welt eines Levels wird echtes 3D, alles andere bleibt 2D-Pixel ([[Visuelles Leitbild & Animation]] 4.3). Schalter je Level (`world3d` in der Level-Definition); Level ohne ihn bleiben unverändert.
- **Kamera:** perspektivisch über View- und Projektionsmatrix, vertikal 28°, Neigung 52°, Abstand 22,6 m; 1 m = 48 Welteinheiten. Die Spiellogik bleibt in der Bodenebene (x, y); 2D-Zeichnungen der Welt (Bodeneffekte, Warnflächen, Schatten) landen auf z = 0 und liegen damit richtig auf dem Boden.
- **Aufrechte Bilder** (Figuren, Geschosse, aufrechte Effekte): Billboards mit Abstandsausgleich, damit ein Artpixel überall gleich groß bleibt (G8), Tiefe aus dem Fußpunkt.
- **Modelle:** Codex liefert OBJ mit Texturen aus Blender; ein Python-Werkzeug wandelt sie in fertige Vertex-Puffer unter `datafiles/`, das Spiel lädt sie mit `buffer_load` und `vertex_create_buffer_from_buffer` und friert sie ein (`vertex_freeze`).
- **Licht und Bild:** Shader mit Punktlichtern an den Licht-Markern der Modelle, Wasseroberfläche mit Spiegelung, Lichtnetz und Nebel, Tiefenunschärfe in voller Ausgabeauflösung.
- **Folgen:** Mausrichtung, Spawn-Rand und Sichtrechteck rechnen mit dem Trapez der Perspektive statt mit einem Rechteck; die Testkopien übernehmen `datafiles/`.

## 6. Leistungsbudgets (Vorschlag, gemessen und angepasst im Vertical Slice)

| Budget | Ist | Ziel |
|---|---|---|
| Bildzeit bei 150 Gegnern und Bosskampf | 16,7 ms (VSync) | ≤ 12 ms CPU+GPU ohne VSync auf dem Entwicklungsrechner |
| **Mindestbildrate (Pflicht, Nutzer 10.12.2026 abends)** | K61 (11.12., Entwicklungsrechner, VM, Mittel / 95 % der Bilder): `horde` 26 / 32 ms (vorher 41 / 52); `rare_salvo` 33 / 43 ms (vorher 44 / 60, schlechtestes Bild 5,7 FPS); `horde_coins` 34 / 41; `twins_adds` 27 / 43; `dragon_adds` 22 / 33. Die Pflicht halten `horde` und `dragon_adds`; die perf-Suite meldet FAIL für die übrigen drei. | **immer mindestens 30 FPS** (Bildzeit ≤ 33 ms), auch im schlimmsten Fall; geprüft in der perf-Suite (Szenario Rare-Salve, K61) |
| Partikel gleichzeitig | 420 (Grenze); seit 26.11. abends zusätzlich `fx_particles` 420 / 1.000 / 1.800 (Niedrig / Mittel / Hoch) | Messung in der perf-Suite |
| Lichtquellen | 72 | unverändert |
| Stimmen | 16 (2 je Cue) | unverändert plus Ereignisschicht |
| Gegner (technische Grenze) | 180 | unverändert |
| Rig-Teile je Boss | — | ≤ 40 Teile, eine Render-Fläche |
| Draw-Aufrufe | nicht gemessen | Messung im Vertical Slice; Ausrüstung und Effekte in eigenen Texturgruppen |

- **Culling:** Effekte außerhalb des Bildes werden nicht gezeichnet. Ist: Partikel ja.
- **Was K61 gebracht hat (11.12.):** Raster für den Kollisionstest der 3D-Welt (`w3_blocked`, vorher ein Drittel der Bildzeit bei 200 Gegnern), Sortierung der Figuren über Zahlenschlüssel, Geschosse gebündelt gezeichnet, Rares mit etwa halb so vielen Geschossen, höchstens 300 Geschosse. **Was bleibt** (gemessen mit `profile_perf.py`): Schritt der Gegner etwa 45 µs je Gegner, ihr Zeichnen in 3D und die Effektebene, verteilt auf viele kleine Posten. Größter Hebel danach ist der YYC-Compiler (GML als C++, laut Nutzer später), dann seltenere Schritte ferner Gegner; offen in [[Roadmap & Vertical Slice]] K61.
- **Pooling** über Structs statt Instanzen für Massenobjekte.

## 7. Verträglichkeit mit GameMaker 2024
Alle oben genannten Mittel stehen in GM 2024.14 unter Windows zur Verfügung:
- Surfaces, Shader (GLSL ES), Vertex-Buffer, `draw_sprite_pos`, Texturgruppen;
- Spine-Laufzeit, Partikelsysteme, Sequenzen.

**Einschränkungen:**
- Spine braucht einen kostenpflichtigen Editor (Freigabe nötig).
- Neue Ressourcen müssen in `FirstGame.yyp` registriert werden (`tests/tools/levels/gm_project.py`).
- Generierte Daten (`equipment_visual_data`, `level_layout_*`, `spell_v2_catalog`) werden nur über ihre Werkzeuge erzeugt.

## 8. Godot-Fassung (K81, Plan vom Nutzer am 20.12.2026 freigegeben)
Gilt für die Godot-Fassung ([[Roadmap & Vertical Slice]] K81). **Seit 20.12.2026 abends (Nutzer) ist Godot das Ziel für das ganze Spiel**, nicht nur für einen Ausschnitt; das GameMaker-Projekt bleibt die Vorlage. Die Abschnitte 1–7 beschreiben die GameMaker-Fassung und bleiben für sie gültig. Ist der Godot-Fassung: [[Godot-Fassung]].
- **Ort:** Ordner `godot/` im selben Repository, Projektdatei `godot/project.godot`. Sprache GDScript (Textdateien, kein Übersetzungsschritt, Läufe ohne Fenster).
- **Gleicher Takt, gleiche Maße:** Die Spiellogik rechnet in denselben Welteinheiten wie GameMaker auf der Bodenebene (x, y) mit 60 Schritten je Sekunde; Zahlen und Zeiten werden unverändert übernommen. Die Darstellung bildet die Bodenebene auf die 3D-Welt ab.
- **Wiederholbar:** Jeder Lauf hat einen festen Zufallsstart; dieselbe Szene lässt sich bildgleich zweimal aufnehmen (Messverfahren der fünf Regeln, Tests, Bots).
- **Darstellung:** 3D-Welt aus den vorhandenen Bausatzteilen (OBJ) mit echtem Licht und Schatten; Figuren, Gegner und Bosse als Bilder aufrecht in der Welt, in Bildschirmauflösung im Pixel-Look (seit 21.12.2026, [[Visuelles Leitbild & Animation]] 4.6; ~~Pixelbilder, ungefiltert~~); Effekte als Partikel auf der Grafikkarte, Lichter, Bodenspuren und Leuchten über helle Werte (HDR mit Glow).
- **Horde als Liste:** Gegner sind Einträge in Feldern, kein Objekt je Gegner; gezeichnet wird je Gegnerart in einem Zug. Anlass: Der Lasttest mit 150 Gegnern fiel in GameMaker durch ([[Bugs & Ideen]] K68).
- **Bosse:** Mechaniken werden übernommen, ihre Bilder neu gebaut. Die gemeinsame Uhr je Boss (Warnung und Treffer aus derselben Zeit, 4.1) bleibt das Prinzip.
- **Bossfähigkeiten aus gemeinsamen Bausteinen (Nutzer 21.12.2026, Paket 3):** Jede Fähigkeit eines Bosses oder Minibosses setzt sich aus gemeinsamen Gefahrenarten zusammen: Kreis, Ring, Kegel, Linie, Kreuz, Fläche, Turm (darin stehen), Blick (wegschauen), Markierung auf der Heldin, Rückstoß (Baukasten aus [[Boss-Design]] E5). Jeder Boss hat eine Uhr; Warnung und Treffer jedes Bausteins kommen aus ihr.
  - Ein Boss legt nur fest, was ihn ausmacht: Ablauf (sein Drehbuch), Zahlen und Aussehen. Treffertest, Warnzeit, Wirkzeit und Ende gehören dem Baustein.
  - Ein neuer Baustein entsteht nur, wenn keiner der vorhandenen passt, und steht dann allen Bossen und Minibossen zur Verfügung; nie ein eigener Sonderweg für einen Boss. Bisher dazugekommen: das geworfene Geschoss mit Einschlag (21.12.2026, Sumpfbehemoth; legt am Ziel einen Kreis), die Brut als Einträge der Horde (`bv2_summon`), Streifen und Viertel (`BossDef.stripes`, `quarters`, 21.12.2026, Zwillingshexen) und im Bild die Körper Frost, Feuer-und-Eis und Verbindungsstrahl (`BossView`, 21.12.2026, Zwillingshexen). Mit der Seidenkönigin (21.12.2026): die wandernde Mitte eines Bausteins (`Hazards.orbit`, `slide`, auch als Pendel), das Zerreißen von Linien bei einer Landung (`Hazards.tear`), der Klang eines Bausteins beim Treffer (`cue`), das Geschoss mit gebogenem Flug (`Shots.single(…, bend)`), der gemeinsame Rahmen der fünf Hofbosse (`bosses/boss_court.gd`: Züge, Drehbuch aus Nummern, Sprung und Weg, Wut der letzten Phase) und im Bild die Schicht der Stränge (`fx_strand`) mit den Körpern Faden, Stich, Ballen und Schleier. Die Glasheilige (21.12.2026) kam ohne neuen Baustein der Spiellogik aus (neu nur die Geschossfamilie Glas als Aussehen, `BossCourt.shot_family`); im Bild kamen die Körper Lichtstrahl, Spiegel und Scherbe dazu und eine gemeinsame Abtastung von Linie und Ringband (`BossView._trace`). Der Grabastronom (21.12.2026) ebenso ohne neuen Baustein der Spiellogik (neu die Geschossfamilie Stern und `Hazards.path_point`, aus der wandernden Mitte herausgezogen, damit das Bild den Weg voraus zeigt); im Bild wurden vorhandene Körper für alle erweitert statt neue gebaut: Ballen als rollender Mond, Scherbe als fallender Stein, Erdring mit Band in der Warnung, Schleier als Finsternis, gemalte Geschosse als Tabelle. Die Aschebraut (21.12.2026) ebenso ohne neuen Baustein der Spiellogik (ihr Tanz ist der Weg des Hofrahmens mit Linien darauf; neu nur die Geschossfamilie Rose und die Angabe, wann eine Linie gelegt wird, `trace_start`, `trace_duration`, die nur das Bild liest); im Bild kam ein Körper für alle dazu, die Schleppe (`BossView._cinder`: verkohlte Spur mit Glut, die beim Treffer brennt), und die Scherbe kann sich entzünden (`kindle`). Die Maskenprozession (21.12.2026) kam ganz ohne neuen Baustein aus, auch im Bild: ihre Angriffe sind Lichtstrahl, Schleier und Scherbe in eigenen Farben; die führende Maske ist ein Wert des Hofrahmens (`lead`), den nur das Bild liest. Die drei Minibosse (21.12.2026) teilen einen eigenen Rahmen (`boss_mini.gd`) wie die Hofbosse den ihren; ihre Angriffe sind Kreis, Bahn und Einzelschuss. Neu und für alle nutzbar: `BossDef.life` (das Leben eines Bosses, wenn es anders wächst als nach der Stufe seiner Begegnung) und `Shots.drop_own` (alle Geschosse eines Schützen enden); im Bild die Körper Blitz (`bolt`), Wurf im Bogen (`lob`) und Bahn eines Ansturms (`lane`), dazu für Wurzeln ein heller Warnrand (`rim`), wo ihre Farben zu dunkel sind. Der Bossplatz (Miniboss der Minute 25 und Endboss im Saal) und die Tasten des Boss-Testmodus sind Teile des Bossrahmens (`Bosses.hall_*`, `test_*`), kein Boss legt dafür etwas fest; nur ein Boss mit einem Aufholzug beantwortet `BossDef.test_catch`.
  - Die Bausteine liegen in der Spiellogik ohne Bild (`godot/scripts/sim/`); ihr Aussehen (3D in der Welt, [[Visuelles Leitbild & Animation]] 4.6) liest Uhr und Form nur. Die vorhandenen runden Gefahrenflächen (`Zones`) und Geschosse (`Shots`) gehen darin auf; es gibt keine zweite Warnlogik daneben (4.5).
- **Übernahme von Grafik und Ton:** aus den fertigen GameMaker-Ressourcen (`sprites/`, `sounds/`) und den Quellen der Welt (`FirstGame_ArtPack/world3d/`) über Werkzeuge unter `tests/tools/godot/`; nichts wird von Hand kopiert.
- **Leistung:** Ziel 60 Bilder je Sekunde bei 150 Gegnern mit allen Effekten. Geprüft mit `run.py perf` (Paket 7 Teil 2, 22.12.2026): bestanden, wenn das Mittel mindestens 60 Bilder je Sekunde ist und 95 % der Bilder höchstens 1/60 s brauchen (dieselbe Form wie die 30 Bilder des Lasttests der Vorlage). Der teuerste Posten war der Schatten des gerichteten Lichts: in der Draufsicht genügt eine Schattenkarte bis knapp hinter den sichtbaren Boden (36 m); Stufen bis weit hinaus zeichnen nur Unsichtbares.
- **Logik ohne Bild (20.12.):** Die Spiellogik liegt in reinen Klassen ohne Knoten und meldet Ereignisse; Darstellung, Effekte und Ton lesen sie nur. So laufen Tests ohne Fenster, und derselbe Lauf lässt sich mit und ohne Effekte aufnehmen.
- **Figuren (20.12.):** Tafeln parallel zum Bild mit fester Pixelgröße (wie in GameMaker), Tiefe am Fußpunkt; Effekte werden um denselben Betrag zur Kamera gezogen, damit sie an einer Figur vor ihr liegen. Eine Figur mit mehr Bildern, als ein Atlas fasst, liegt auf mehreren Seiten (`FigurePages`, seit 21.12.2026, Arkanistin), im Grafikspeicher als BPTC komprimiert.
- **Klassen (21.12.2026, Paket 4):** Jede Klasse ist eine eigene Waffe der Spiellogik (`Heavy` für die Samurai, `Arcane` für die Arkanistin), die `Sim.set_class` an- und abschaltet; Grundwerte der Klasse stehen in `Hero.CLASSES`. HUD und Bild lesen die Waffe über dieselben Felder (Folge, Ladung, Konter, Pose), damit eine neue Klasse nur ihre Waffe und ihre Figur mitbringt.
- **Ausrüstung (22.12.2026, Paket 4):** `Gear` hält Plätze, Rucksack, Funde am Boden und die Summe der getragenen Werte; was davon die Heldin selbst betrifft (Fläche, Abklingzeit), schreibt `Sim.refresh_stats` in `Hero.spell_area` und `Hero.spell_cdr`, wie `talent_equipment_apply` der Vorlage (später kommen dort die Talente dazu). Jede Fähigkeit übernimmt Fläche, Abklingzeit, Felddauer und „eins mehr“ ihrer Form in jedem Schritt (`Form.tune`), die Werte gehen in den Schlüssel von `AbilityData.values` ein. Element-, Reaktions-, Abschluss- und Heilwerte wirken dort, wo der Schlag oder die Heilung entsteht (`Form.dmg`, `Reactions`, `Heavy`, `Arcane`). Das Fenster ändert nur über `Gear.tx_*` (ganz oder gar nicht).
- **Kontostufe (22.12.2026, Paket 4):** `Account` hält die Erfahrung aller Läufe und zählt Läufe und Spielzeit; `Progress` gibt ihm beim Aufsammeln die Erfahrung mit dem Faktor des Levels (`Sim.level_xp`), `Sim` und `main.gd` schließen den Lauf (`end_run`, einmal je Lauf). Talentpunkte sind `Account.points_total`; das Talentnetz zieht davon nur ab, was die Klasse ausgegeben hat (wie `talent_account_sync`). Geschrieben wird es wie die Ausrüstung nur in einem echten Spiel, bis Paket 6 die Spielstände bringt.
- **Talentnetz (22.12.2026, Paket 4):** Lage, Knoten und Werte stehen als Daten in `godot/data/talent_net.json`, geschrieben und geprüft von einem Werkzeug (`tests/tools/godot/talent_net.py`); `Talents` hält je Klasse die gelernten Knoten, die Stufen des Klassenbaums und eine Summe der Werte. `Sim.refresh_stats` gibt die Summe an die Heldin und an Waffe, Formen und Reaktionen weiter; Waffen fragen den Klassenbaum (`Talents.hits`), statt selbst eine Stufe zu kennen. Das Fenster liest nur und ruft die Regeln von `Talents`. Neue Knoten oder Werte: im Werkzeug, nicht im Spielcode.
- **Elementarkonto und Element der Waffe (22.12.2026, Paket 4):** `ElementBank` hält Vorrat und Fassungen für alle Klassen, `Talents` sagt nur, welche Gruppe fertig ist und welchem Hieb sie gehört; `Sim.hit_element` und `Sim.charge_element` verbinden beides, Waffen fragen nur dort. Jeder Treffer einer Waffe geht über `Sim.weapon_landed` (Wirkung in `WeaponElements`, Abschluss in `Reactions.finisher`), damit Samurai und Arkanistin dieselben Regeln haben. Geschrieben wird das Konto wie die Ausrüstung nur in einem echten Spiel.
- **Level und Welten (22.12.2026, Paket 5):** Ein Level ist ein Eintrag der Kampagne (`Campaign.LEVELS`, Zahlen aus `campaign_config`); `Sim.new(level)` liest daraus Welt, Faktoren, Bosse und Hauptelemente, kein System hält mehr feste Werte eines Levels. Eine Welt ist nur Daten (`godot/assets/world/<welt>/stage.json` mit Bauteilen, Lichtern je Art, Grundriss, Toren, Verschlüssen, Plätzen, Wegen, Bodenlagen und Wasserraster), erzeugt vom Übernahmewerkzeug mit den Werkzeugen der Vorlage (`build_kit.py`); `WorldMap` und `StageBuilder` kennen keine einzelne Welt. Was je Welt anders aussieht, steht in Tabellen des Bilds (`WorldView.LIGHT_PROFILES`, `HORDE_FIGURES`, `StageBuilder.LIGHTS`); was für alle Materialien gleich sein muss (die Lichtung um die Heldin), sind globale Shaderwerte in `project.godot`. Der Weltverlauf (Paket 5 Teil 2) ist ein eigener Teil der Spiellogik (`Course`), der nach den Bossen läuft und nur liest, was Karte und Bossrahmen anbieten: er sperrt Tore als Kästen der Karte (`WorldMap.add_box`, `Nav.refresh`), gibt der Horde ihre Wellen vor (`Course.population`), dem Bossrahmen das Zeichen zum Erwachen (`active`) und dem Bild nur Ereignisse und Werte (Zone, Band, Pfeil, Siegel). Die Fundorte (Paket 5 Teil 3) sind ebenso ein eigener Teil (`Places`), der nach den Funden läuft: er stellt seine Stücke als Kreise in die Karte (`WorldMap.add_circles`), setzt die Wache über die Horde (`Horde.make_guardian`), den Segen über Werte der Heldin (`bless_haste`, `bless_move`) und gibt dem Bild nur Ereignisse und den Zustand der Orte. Karte und Minikarte (Teil 4) lesen nur: das Land einer Welt wird einmal in ein eigenes Bild gezeichnet (`MapLand`, neu nur, wenn ein Tor schließt), Nebel, Orte und Ziel kommen aus der Spiellogik (`Places`, `Course`, `Bosses`); nur die Marker (`MapMarkers`) und die Summen des Laufs gehören dafür neu zum Lauf. Erzeugte Karten (Teil 5) sind eine Bühne wie die eines Grundrisses: `MapGen` baut aus dem Grundriss der Welt, dem Samen und der Etage dieselben Daten wie `stage.json` (Teile, Lichter, Grundriss für das Spiel, Plan), `WorldMap.from_data` liest beide gleich, und `U.size` sagt allen Teilen, wie groß das Feld ist. Die Ereignisse der Karte (`MapEvents`) laufen wie die Fundorte als eigener Teil nach dem Plan; der Wechsel der Etage tauscht in der Spiellogik nur die Karte, das Bild baut seine Bühne neu (`rebuild_stage`). Wetter und Luft (Teil 6) sind nur Bild: `Atmos` rechnet ohne Spiellogik mit eigenem Zufall und steht mit dem Spiel, `AtmosView` zeichnet sie.
- **Spielstände und Titel (22.12.2026, Paket 6):** Erste Szene ist der Titel (`title.tscn`); er wählt Spielstand, Klasse und Level und übergibt sie über `Saves` (statische Werte) an die Szene des Laufs, die am Ende zurückwechselt. Alles Geschriebene geht durch `Saves` (ein Ordner je Spielstand); Tests und Bilder lenken dessen Wurzel um und berühren nie echte Spielstände. Mit Optionen des Spiels überspringt der Titel sich selbst, damit Werkzeuge und Aufnahmen unverändert bleiben. Die Einstellungen sind ein statischer Ort (`Settings`) mit einer Datei für alle Spielstände; Ansichten fragen ihn beim Zeichnen ab (oder vergleichen seinen Zähler), statt Werte zu kopieren, und Aufnahmen laufen immer mit den Standardwerten. Die Pause ist ein Menü über den Fenstern: ihre Leiste bekommt die Eingabe zuerst, Ausrüstung und Talente bleiben eigene Fenster und werden nur als Reiter geöffnet, damit es je Inhalt genau eine Ansicht gibt. Was jede Quelle im Lauf getan hat, bucht die Logik an einer Stelle (`RunStats`; die Quelle ist ein Argument des Treffers und des Brandes, keine globale Marke), die Ansichten lesen nur. Ebenso sind die Buffs eine Liste, die die Oberfläche aus dem Zustand der Logik baut (`Buffs.list`), ohne eigene Uhren. Der gespeicherte Lauf (`RunSave`) schreibt und liest nur diesen Zustand; was die Ansichten zeigen, bauen sie beim Start daraus neu.
- **Testmodus (22.12.2026, Paket 6 Teil 5a):** Der Titel übergibt einen Test als Optionen des Spiels (`Saves.launch["opts"]`), die `main.gd` zu seinen Befehlszeilenoptionen mischt: Menü, Befehlszeile und Bilder gehen denselben Weg, ein Neustart spielt denselben Test, und mit Optionen ist es nie ein echtes Spiel (kein Spielstand). Was der Test am Lauf ändert, steht als statische Funktionen in `TestMenu` (`setup_game`, `run_from`), damit Tests es ohne die Szene prüfen.
- **Testraum (22.12.2026, Paket 6 Teil 5b):** `Sim.room` (`TestRoom`) läuft nach allen Teilen eines Schritts: die Uhr des Laufs läuft weiter, weil Abklingzeiten, Zustände und Bosse mit ihr rechnen; nur die Stärke der Gegner wird auf die der Minute zurückgesetzt. Die Puppe ist ein Eintrag der Horde mit `F_BOSS | F_DUMMY`: alle Teile behandeln sie wie einen Bosskörper, ohne Sonderfälle in Wellen, Schüssen, Tod und Aufräumen. Bild und Eingabe (`TestRoomUi`, `DummyView`) lesen nur.
- **Review-Center (22.12.2026, Paket 6 Teil 6):** eine Quelle für beide Fassungen: `review/registry.json`, daraus erzeugt `review.py build` die GML-Daten und `godot/data/review_registry.json`; beide Spiele schreiben Urteile in dieselben Dateien unter `%LOCALAPPDATA%\FirstGame\`, `sync` liest sie einmal. Ein Szenario ist ein Test des Titels (Optionen von `main.gd`), keine eigene Startpipeline.
- **Musik (22.12.2026, Paket 7 Teil 1):** Godot hat keine Autoloads; die Musik ist ein Knoten (`Music`) direkt unter der Wurzel des Baums, beim ersten Gebrauch am Ende des Bildes angehängt, damit dasselbe Stück vom Titel in den Lauf weiterspielt. Die Szenen sagen ihm jedes Bild Zusammenhang, Stück, Pause und Warnung; er hält zwei Spieler auf dem Kanal `Musik` und blendet zwischen ihnen über. Die Regeln (`track_for`, `want`, `step`) laufen auch außerhalb des Baums, damit die Tests sie ohne Klang prüfen.
- **Gebogene Luft (20.12.):** als Nachbearbeitung des fertigen Bilds. Eine Fläche in der Welt, die das Bild hinter sich liest, sieht keine durchsichtigen Dinge und blendete das Wasser aus.
