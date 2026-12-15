---
tags: [design, verbindlich, roadmap, vertical-slice]
updated: 2026-12-15
status: verbindlich als Reihenfolge; einzelne Schritte brauchen die markierten Nutzerentscheidungen
---
# Roadmap & Vertical Slice

Rang 2 unter [[Leitbild]].

**Grundsatz:** zuerst ein kleiner, hochwertiger Vertical Slice auf vorhandenen Inhalten, dann die systematische Übertragung. Keine oberflächliche Überarbeitung von allem gleichzeitig.

## 1. Einordnung der offenen Arbeit

| Kürzel | Art | Punkte |
|---|---|---|
| **A** | fundamentale Architekturprobleme | A1 Verzerrung 4:3→16:9 · A2 Pixeldichte uneinheitlich · A3 keine gemeinsame Zeitachse · A4 keine Animationsereignisse, Übergänge, Sekundärbewegung · A5 Bosse ohne artikulierten Körper |
| **V** | visuelle Qualitätsprobleme | V1 Zauber-VFX als gestreckte Blöcke und Vektorformen · V2 Stufe 1 zu groß, keine visuellen Bänder · V3 Minibosse und Ersatz-Gegner mit 0.1-Streifen (Stilbruch) · V4 Idle 1 Frame, keine Landung und kein Richtungswechsel · V5 prozedurale Ausrüstung ohne künstlerische Abnahme |
| **S** | fehlende wiederverwendbare Systeme | S1 Attack Timeline · S2 Animation Controller und Federmodul · S3 Rig-System · S4 VFX-Profile, Pixelpartikel, Qualitätsstufen · S5 Audio-Ereignisschicht · S6 Art-Lint |
| **E** | bestehende Systeme verbessern | E1 `attack_telegraph`/`bv2` um Intensivierung, Ton und Priorität · E2 `spell_vfx` → Emitter · E3 `fg_sfx` → Ereignisse · E4 Spielerprojektile als Struct-Pool (erst messen) |
| **K** | kurzfristig, klein | K1 Kamera-Konstanten statt fester 800/600 · K2 Hörabnahme der Synthese-Klänge · K3 Hierarchie: Dämpfung eigener Effekte bei Bossgefahr |
| **L** | langfristige Migrationen | L1 Quell-Assets in die Zielstruktur ([[Assets & Pipeline]] 4) · L2 Neuimport aller Figuren mit einheitlicher Dichte · L3 Übertragung auf alle Klassen, Gegner, Bosse und Zauber · L4 Waffen-Upgrade-System · L5 Elitegegner |

## 2. Abhängigkeiten

```mermaid
graph LR
  R1[A1/R1 Verzerrung beheben] --> AB[A/B-Prototyp Pixeldichte R2]
  AB --> L2[L2 Neuimport Figuren]
  S1[S1 Attack Timeline] --> S3[S3 Rig-System]
  S2[S2 Anim-Controller + Federn] --> S3
  S1 --> S4[S4 VFX-Profile]
  S1 --> S5[S5 Audio-Ereignisse]
  S4 --> VS[Vertical Slice]
  S3 --> VS
  S2 --> VS
  AB --> VS
  VS --> L3[L3 Übertragung auf alle Inhalte]
```

## 3. Phasen und empfohlene Reihenfolge der nächsten Aufträge

| Nr. | Auftrag (je ein eigener Prompt bzw. eine Aufgabe) | Größe | Abhängig von | Nutzerentscheidung |
|---|---|---|---|---|
| 1 | ~~R1 Verzerrung beheben~~ **erledigt 25.11.:** 960×540, Makros `VIEW_W`/`VIEW_H`, 16:9-Viewports | M | — | entschieden (b) |
| 2 | *(erledigt 25.11. für Figuren, Ausrüstung, die 4 prozeduralen Kreaturen, Drache und Behemoth; Pixelraster R2 Variante B umgesetzt; Zwillingshexen ebenfalls; offen: gezeichnete Skelett-Gegner (braucht neue Grafik))* **Umsetzung Pixeldichte:** Schwertkämpfer mit Faktor 1,0 aus den Quellatlanten (160er-Leinwand) neben dem heutigen 1,65; Varianten A und B des Feinrasters; Aufnahmen bei 720p und 1080p | M | 1 | **ja:** Auswahl nach Bildvergleich |
| 3 | *(erledigt 25.11.: Kern, Schwertkette und Klassen-Kombos)* **S1 Attack Timeline (Kern)** plus Migration der Schwertkette ohne Wertänderung; Telemetrie-Anker anpassen | M | — | nein |
| 4 | *(teilweise 25.11.: prozedurale Lebendigkeit, Haar und Umhang gefedert über Rig-Knochen; 26.11.: Trefferstopp als Bild, Bewegungsidentität von Hexen und Behemoth beim Aufladen und Einschlag)* **S2 Animation Controller plus Federmodul**; Spieler: Übergangsposen (Landung, Richtungswechsel), Haar und Umhang als Ebenen (Segmentierung aus `tests/tools/characters/`) | L | 2, 3 | nein |
| 5 | *(teilweise 25.11.: Pixelpartikel, Kettenblitz in 3 Bändern, Intensitäts-Bänder aller Zauber, Tonvariation, Musikabsenkung; zusammengesetzte Effekte für alle 18 Zauber, Effektqualität Niedrig/Mittel/Hoch; offen: Talent-Merkmale, Lichtauflösung)* **S4 VFX-Profile** für alle Zauber, Qualitätsstufen; **S5** Band-Varianten und Musikabsenkung | M | 3 | nein |
| 6 | **Vertical Slice bauen** (Abschnitt 4) | L | 1–5 | Abnahme |
| 7 | *(Stufe 1 am 25.11.: Drachen-Skinning-Rig; abends ersetzt durch den Drachen als Verbund aus Teilen mit Kopf- und Hals-Trefferformen, siehe [[Boss-Design]] G2; offen: Schweif als Gliederkette, Flügel als Teile)* **S3 Ausbau:** Hitboxen an Knochen, Schweifschlag, Biss, Knochen für alle Posen | L | 3, 4 | entschieden: eigenes Rig in GML (kostenlos) |
| 8 | Auswertung des Slice, Anpassung der Standards, dann **L3 Übertragung** je Inhaltsgruppe (Klassen → Gegner → Bosse → Zauber) | XL | 6, 7 | Reihenfolge |
| 9 | V3 Minibosse (Anforderungen seit 26.11. in [[Assets & Pipeline]] 7.6); ~~L5 Elitegegner~~ und ~~L4 Waffen-Upgrades~~ umgesetzt am 25.11. | L | 8 | entschieden |
| 10 | ~~L1 Asset-Migration~~ **erledigt 26.11.:** Pfadtabelle, Probelauf, Verschieben in die Zielstruktur ([[Assets & Pipeline]] Abschnitt 4). `atmosphere_v2/` ist eine aktive Quelle und liegt jetzt unter `bosses/`. | M | — | nein |
| 11 | ~~Basemodel ohne Ausrüstung~~ **verworfen 26.11. abends (Nutzer):** Die heutigen Figuren bleiben, Rüstung ist unsichtbar, Waffen bleiben sichtbar ([[Visuelles Leitbild & Animation]] 5.5a). | – | – | entschieden |
| 12 | **Drache Stufe 2:** Schweif als Gliederkette mit Trefferfläche an der Spitze und Flügel als eigene Teile. Braucht eigene Quellsegmente; der Schweif liegt in der Dreiviertelansicht eingerollt zwischen den Beinen (Phase 2B, 4). Anforderungen für Schweif, Flügel und Kopf-Draufsicht: [[Assets & Pipeline]] 7.2–7.4. | L | neue Quellsegmente | offen |
| 13 | **Ankerpunkte nutzen:** Griffpunkte je Animationsbild für die neuen Figuren (die alten Daten `equipment_attach_data` sind mit den alten Figuren am 29.11. entfernt), dann Waffenleuchten, weitere Waffentypen, Nebenhand und Schilde. | M | 11 | offen |
| 14 | **Grafik-Overhaul HD-2D (Auftrag 26.11. abends):** Maßstab Octopath Traveler für Licht, Atmosphäre und Angriffseffekte ([[Visuelles Leitbild & Animation]] 7). *Umgesetzt 26.11.:* Grundlage (Nachbearbeitung, verstärkbares Licht, Pixelpartikel, Atmosphäre je Level, Figuren-Effekte) und Schaustück (Drachen-Feueratem, Feuerball, Kettenblitz, Eisball, Licht der drei Level). *27.11. (Nutzer):* Richtung bestätigt, Ausrollen beendet. Zauber/Passiva und alle Gegnerangriffe sind herausgelöst (Zeilen 15 und 16). *Umgesetzt 27.11.:* Startwaffen, Gegnertreffer und -tode, Münzen, Pickups, Level-up, pixelgenau wiegende Pflanzen, Figuren-Effekte von Arkanistin und Waldläufer geprüft (Trefferaufblitzen verkürzt). *Offen:* neue Figurengrafik nach [[Assets & Pipeline]] 7.8 (BLOCKED: Quelle entscheidet der Nutzer, hier kein Bildwerkzeug); Leistung im Münz-Belastungstest ([[Bugs & Ideen]]). *04.12. abends HD-2D-Probe (Nutzerauftrag „nur ausprobieren, noch keine Umstellung“):* Schalter „Darstellung: Pixel / HD-2D-Probe“ in Optionen und Testmenü (Standard Pixel). Welt und Figuren bleiben 960×540; Glühen, weiches Licht, Nebel, Farbgebung, Tiefenunschärfe und vier eigene Effekte (Einschlag, Frostnova, Kettenblitz, Klingenwirbel aus den Codex-Bögen) laufen in Ausgabeauflösung ([[Rendering & Pixelraster]]). Messung: +0,5 bis 1,9 ms je Bild; 60 Bilder/s hält der Testrechner mit 250 Gegnern schon im Pixelmodus nicht (25 ms je Bild). **05.12. vom Nutzer abgelehnt** („sieht eigentlich eher scheiße aus“, kein sichtbarer Unterschied); gemeint war eine echte 3D-Welt. **05.12. (Nutzer):** Filter-Probe ausgebaut; die Welt wird echtes 3D, zuerst Level 2 (Zeile K47). Figuren, Effekte und UI bleiben Pixel ([[Visuelles Leitbild & Animation]] 4.3). | L | — | **ja:** der Nutzer entscheidet, was als Nächstes kommt |
| 15 | **Gegner-, Miniboss- und Bossangriffe samt Gefahrenflächen** (herausgelöst 27.11., eigener Auftrag des Nutzers): HD-2D-Aufbau nach [[Visuelles Leitbild & Animation]] 7.2 und **„Die Attacke ist die Warnung“** ([[Kampf & Begegnungen]] 5.0, [[Boss-Design]] B2, Leitbild G19). Die Markerwarnungen (Grundfärbung, Füll-Countdown, Fokus-Umriss, Fächer mit Pfeilen) werden durch Vorzeichen der Attacke ersetzt; Ablauf, Timing und Trefferflächen bleiben. Je Gefahr Ausweich-Orakel und visual-qa-Zweitmeinung. Offene Fragen entschieden 27.11. (Kampf & Begegnungen 5.0, [[DECISIONS]]). *Stand 27.11.:* **Drache umgesetzt** (Pilot: Vorzeichen und aktive Darstellung aller 9 Attacken plus Biss und Schweif, `scripts/hazard_looks`; Boss-Suite mit Orakel PASS, zwei visual-qa-Runden). Zwillingshexen, Sumpfbehemoth, Minibosse und Gegner: **umgestellt am 30.11. (K12, erste Fassung aus den Bausteinen des Drachen).** Drachen-Restpunkte (Maul-Ursprung, Biss-Hals, Abbruch bei Navigation) in [[Bugs & Ideen]]. | XL | Auftrag des Nutzers | **ja:** Auftrag kommt vom Nutzer |
| 16 | **Zauber und Passiva im HD-2D-Aufbau** (herausgelöst 27.11., eigener Auftrag des Nutzers): die übrigen 15 aktiven Zauber und alle 18 Passiva; Feuerball, Eisball und Kettenblitz sind im Schaustück umgesetzt. *Stand 27.11.:* Pixelpartikel für Einschläge, lebende Zauber und sichtbar wirkende Passiva (`scripts/fx_spells`, [[Fähigkeiten, VFX & Audio]]), eigene Lichtblitze unter Bossgefahren gedämpft. Neue Zaubergrafik (Sprites) ist nicht Teil davon. | L | Auftrag des Nutzers | **ja:** Auftrag kommt vom Nutzer |
| 17 | **Dynamic World Progression, Prototyp Wald** (Nutzerauftrag 27.11.): offener Wald → ab Minute 25 schließender Wald mit Dornen → Tempelhof → Endboss ab Minute 30 → Level-Ende ([[Kampf & Begegnungen]] 10). *Stand 27.11.:* umgesetzt und mit der Suite `world` geprüft. *Offen:* Fähigkeiten-Staffel der drei Wald-Bosse, Sumpf und Aschenfrost, abschnittsweise Generierung, eigenes Ruinen-Level, Spieltest in Echtzeit, künstlerische Abnahme des Bausatzes. | XL | Auftrag des Nutzers | **ja:** nächste Schritte entscheidet der Nutzer |
| 18 | **Gameplay-Überarbeitung** (Nutzerauftrag 28.11.): Boss-Zeitplan, Bossattacken, Elementarpartikel, Talentknoten, Auto-Hit-Elemente, drei aktive Fähigkeiten, Passiva, Begleiter, Charaktermenü. Bestandsaufnahme und Plan in Abschnitt 6. | XL | 17 | Entscheidungen 28.11. getroffen, offene Fragen in Abschnitt 6 |

## 4. Vertical Slice: Spezifikation

**Ziel:** beweisen, dass die Architektur die gewünschte visuelle und spielerische Qualität erreicht. Alles baut auf vorhandenen Inhalten auf.

| Baustein | Inhalt | Abnahmekriterium (zusätzlich zum [[Qualitätsstandard]]) |
|---|---|---|
| Spielfigur | **Schwertkämpfer** im Wald, Pixeldichte nach Entscheidung 2 | Q1–Q4; Seite an Seite mit altem Stand aufgenommen |
| Bewegung | Laufen mit Neigung beim Beschleunigen und Abbremsen; Richtungswechsel mit Nachziehen von Umhang und Haar | Umhang erreicht seine Endlage 3–6 Frames nach dem Körper; Eingabe → Bewegung im selben Frame |
| Sprung | Einknicken (rein visuell), Flug, Scheitel, Fall, Landung mit Abfedern und Staub, Haar und Umhang reagieren | Sprungdauer unverändert 0,66 s; keine Eingabesperre; Aufnahme der Sequenz mit 30 Bildern/s |
| Schneller physischer Angriff | 1. Hieb der Kette: Körperrotation, Verwischungsbild, Trefferstopp beim Gegner (1–3 Frames, nur Gegner und Effekt), Materialklang | Angriffstakt und Schaden unverändert (Suite `classes`); Timeline-Ereignisse synchron |
| Mehrphasige magische Fähigkeit | **Kettenblitz** (aktiver Zauber): Aktivierung, Freisetzung, Sprung zwischen Zielen, Einschlag, Nachglühen | Phasen nach [[Fähigkeiten, VFX & Audio]] 1; Spezifikation Blitz 2 |
| Dynamischer Blitzeffekt | Bausteine Kern, Verästelung, Lichtpuls, Funken, Einschlag, Nachglühen, Ton | Auf dem Raster; wirkt als **ein** Blitz (Nutzerurteil) |
| Fähigkeit mit Progression | Kettenblitz in den Bändern Basis, Mittel und Endgame | Drei Aufnahmen nebeneinander; Basis kompakt, Endgame beeindruckend, **keine Wertänderung** |
| Normaler Gegner | **Skelettkrieger:** anatomiepassender Gang (klappernd), Ausholen vor dem Schlag, Trefferreaktion (Knochensplitter), Tod | Lauf ≥ 6 Frames je Richtung bzw. prozedural ergänzt; Kriterien des Gegnertyps |
| Artikulierter Boss | **Drache** als Rig aus der vorhandenen Grafik: Kopf und Hals (Blick, Biss), Rumpf (Gewicht), Flügel (Phasen), Beine (IK, Fußanker), Schweif (Federkette) | Bestehendes Modell erkennbar erhalten; keine sichtbaren Nähte; Hitboxen an Bones |
| Bossangriffe | **Schweifschlag** (neu, physisch, Sektor-Warnung, Hitbox an der Schweifspitze), **Biss** (Vorstoß), **Feueratem** (vorhanden, vom Körper vorbereitet) | Q5/Q6; Schweifschlag ist ausgeholt und räumlich nachvollziehbar |
| Mehrstufige räumliche Mechanik | **Magma-Schachbrett plus invertiertes Brett plus Schwenkstrahl**, während die Skeletthorde verfolgt | Erreichbarkeits-Orakel PASS mit Horde; keine Phase ohne sichere Fläche |
| Ton | Ereignisschicht für alle Slice-Ereignisse; Ankündigungston für Schweifschlag und Atem | Drosselung messbar; Hörabnahme |
| Leistung | Slice-Szene mit 150 Gegnern, Endgame-Kettenblitz, Drachenmechanik | Budget aus [[Technische Architektur]] 6 |

**Hinweis:** Der Schweifschlag ist ein **neuer Angriff in der Darstellung**. Ob er eine der neun Fähigkeiten ersetzt oder eine Variante einer vorhandenen wird, entscheidet der Nutzer. Neue Schadenswerte werden nicht ohne Auftrag festgelegt; für den Slice wird der Schaden einer vorhandenen Drachenfähigkeit wiederverwendet.

**Abnahme des Slice:** alle Kriterien „visuell geprüft“ durch die Agenten, danach **künstlerische Abnahme durch den Nutzer**. Erst dann beginnt L3.

## 5. Risiken

| Risiko | Gegenmaßnahme |
|---|---|
| R1 verändert Sichtbereich und Spawngefühl | Option b (ähnliche Fläche), Suiten `level`/`boss`, kurzer Spieltest |
| Neuimport mit neuer Pixeldichte verändert Figurengröße relativ zu Hitboxen | Hitboxen bleiben in Welteinheiten unverändert; Größe nur bei Bedarf und nach Nutzerentscheidung |
| Rig wirkt wie eine Papierpuppe | gemeinsame Render-Fläche (R3), Überlappungszonen gezeichnet, Rumpfreaktion, Abnahme durch den Nutzer |
| Timeline-Migration bricht Telemetrie-Anker | Anker im selben Auftrag anpassen, Regression mit 811 Prüfungen |
| Mehr Effekte kosten Leistung | Budgets, Qualitätsstufen, Messung im Slice |
| KI-generierte Quellen bleiben uneinheitlich | Pixeldichte-Standard, Art-Lint, Nutzerabnahme |

## 6. Gameplay-Überarbeitung (Nutzerauftrag 28.11.2026): Bestandsaufnahme und Umsetzungsplan

Soll und Begründungen stehen in den Fachdokumenten ([[Progression & Builds]], [[Boss-Design]] H und H3, [[Kampf & Begegnungen]] 7 und 10, [[Fähigkeiten, VFX & Audio]] 6). Hier stehen nur Ausgangslage, Reihenfolge und Status.

### Bestandsaufnahme (28.11., vor der Umsetzung)

| Thema | Vorgefunden | Folge |
|---|---|---|
| Weltverlauf Wald | Prototyp vom 27.11. umgesetzt und getestet (Suite `world`, 74 Prüfungen) | bleibt; der Miniboss in Minute 25 wird eingebunden |
| Boss-Zeitplan | je Level in `level_definitions` (`boss_times`); Minibosse in Minute 1 und 3; nur zwei Miniboss-Arten (Waldwächter, Runenwächter) mit einfacher Rotation | Zeitplan neu für alle Level, dritter Miniboss nötig |
| Bossattacken | alle Gefahren auf `bv2` mit einer Uhr je Boss; Schwenkstrahlen (`bc_sweep`) liegen auf dem Weltpunkt, an dem sie angelegt wurden | Ursprung an den Bosskörper binden |
| Münzen | sind die XP des Runs (`global.xp`), keine Währung; eine je Gegner; Culling und Magnet vorhanden | Partikel tragen XP und Element |
| Gegnertod | Todeseffekte aus `fx_world` (27.11.), für alle Gegner ähnlich | Zerfall je Körperform und Element |
| Talente | 9 allgemeine und 8 je Klasse im 3×4-Raster; dauerhaft je Klasse (`firstgame_talents.ini`); keine Knotengrößen, keine Elemente | große Knoten und Elementarstand ergänzen |
| Auto-Hits | Zeitachsen (`attack_timeline`), Werte über `talent_stat` | Elementarversionen hängen sich an diese Hooks |
| Zauber | 18 aktive (automatisch) und 18 passive, je 6 Plätze; Passiva erhöhen überwiegend Werte | drei, automatisch ausgelöst (per Taste am 28.11. umgesetzt und nach dem ersten Spieltest zurückgenommen); Passiva neu fassen |
| Bewegung | Sprung, Slide, Ausweichrolle; ein Talent („Zweiter Atem“) | weitere Bewegungstalente |
| Speichern | kein Spielstand; nur Talente je Klasse und Einstellungen | Elementarstand dauerhaft speichern |
| Tests | Suiten `regression`, `feature`, `boss`, `level`, `classes`, `visual`, `world`, `docs`; Bots und Regression setzen 6+6 automatische Zauber voraus | Suiten und Bots mit jedem Schritt anpassen |

### Plan und Status

Status: DESIGN (beschlossen) → PLANNED (vorgesehen) → IMPLEMENTED (umgesetzt) → TESTED (automatisch geprüft). Die Reihenfolge folgt den Abhängigkeiten.

| Schritt | Inhalt | Status |
|---|---|---|
| Ü1 | Bestandsaufnahme, Designentscheidungen, Plan | erledigt 28.11. |
| Ü2 | Boss-Zeitplan für alle Level (Minibosse 5/15/25, Hauptbosse 10/20/30), Freischaltung 3/6/9 nach Begegnung, dritter Miniboss, Einbindung in den Weltverlauf des Walds | **TESTED 28.11.** (Suiten `level`, `world`, `boss`, `regression`). Drei Minibosse mit eigenem Angriffssatz und abgeleiteten Modellen; ihr Kampfablauf selbst ist nur über Spawn und Zeitplan geprüft, nicht ausgespielt. Offen: eigene Miniboss-Grafik (9), Leben der Minibosse (neue Designwerte), Talentpunkte für Minibosse (heute 0). |
| Ü3 | Bossattacken: Ursprung am Körper (Anker), Tempo einzelner Attacken, dichtere Strahlen | **TESTED 28.11.** ([[Boss-Design]] H3; Boss-Suite 199 mit Orakel und Ankerprüfungen): Anker für Drachenstrahl und Giftatem, gekürzte Vorläufe und Pausen, dichterer Feuerstrahl. Spielgefühl der neuen Zeiten offen. |
| Ü4 | Elementarpartikel statt Münzen (XP und Element), Zerfall der Gegner, Bossbelohnung | **TESTED 28.11.** ([[Elemente]]; Feature-Suite Stufe 12, Regression) |
| Ü5 | ~~Dauerhafter Elementarstand, große Talentknoten mit Elementarversionen (Besitz und aktive Version)~~ ersetzt am 10.12. durch K54 (Element nur im Lauf aus einer Kugel) | ~~**TESTED 28.11.**~~ entfernt 10.12. ([[Talente]]) |
| Ü6 | Elementare Auto-Hits: Feuer, Eis, Blitz je Klasse | **TESTED 28.11.** ([[Elemente]]): eine gemeinsame Mechanik je Element für alle drei Klassen; Wirkung geprüft, Balance nicht |
| Ü7 | Drei aktive Fähigkeiten per Taste; Passiva neu (Heilung, Schilde, Kontrolle) | **TESTED 28.11.** ([[Zauber & Passiva]]; Feature-Suite Stufe 10): Pool 6 + 6, je 3 Plätze, Zielwahl am Mauszeiger, sechs neue Passiva, 59 statt 113 Level-ups. Mechanik geprüft, **Balance nicht** (erste Designwerte). |
| Ü8 | Begleiter, Bewegungstalente | Bewegungstalente **TESTED 28.11.** ([[Talente]]); Begleiter **TESTED 28.11.** als Passiva Hirschgeist und Lichtfee (prozedurale Grafik als Zwischenlösung) |
| Ü9 | Charaktermenü mit Elementarkugeln | **IMPLEMENTED 28.11.** ([[Talente]]); nur als Bildschirmfoto gesichtet, Klicks am großen Knoten nicht automatisch geprüft |
| Ü10 | Balancing und umfassende QA einschließlich Bots | PLANNED |

### Nach dem ersten Spieltest (Nutzerauftrag 28.11.2026, zweiter Auftrag des Tages)
| Schritt | Inhalt | Status |
|---|---|---|
| S1 | Flüssiges Spiel: messen, Ursache, beheben | **Teilweise.** Gemessen: Die Überarbeitung hat nichts verlangsamt (Horde vorher 17,4 ms je Bild, danach 17,1 ms); die Bildtaktung ist in mittlerer Last in Ordnung (16,67 ms, Streuung 0,5 ms). Über dem Budget liegen Horde (150 Gegner) und Drachenkampf. Umgesetzt: schnellere Szenerie-Kollision der Gegner, günstigere Warnungen. Ziel „stabil 60 Bilder in der Horde“ ist nicht nachgewiesen; die Ursache des Ruckelns am Run-Start ist offen (siehe „Offene Fragen“). |
| S2 | Aktive Fähigkeiten lösen automatisch aus | **TESTED** (Feature-Suite) |
| S3 | Pausemenü mit Reitern (Übersicht, Talente als verschiebbare Karte, Ausrüstung); T öffnet den Talent-Reiter | **Ersetzt 29.11.** durch das Menü von Codex (siehe unten) |
| S4 | Dauerhafte Lebensanzeige unten rechts mit Schilden | **IMPLEMENTED**, per Bildschirmfoto geprüft |
| S5 | Trefferhöhen entfernt; Geschosse gegen den Körper, Flächen gegen die Füße; Schutz nur Rolle und Slide-Beginn | **TESTED** (Feature-, Boss-, Regressions- und Klassen-Suite) |
| S6 | Warnung blass, Wirkung kräftig; Spiralpartikel um Strahlen; Feuerbogen mit längerer Warnung | **IMPLEMENTED**, per Aufnahme geprüft ([[Boss-Design]] B3) |
| S7 | Meteor-Schachbrett des Drachen (Einschlag, dann Brand) | **TESTED** (Boss-Suite, Aufnahme) |
| S8 | Durchflug der Hexen durch das Brett | **TESTED** (Boss-Suite, Aufnahme) |
| S9 | Feste Bossreihenfolge im Wald; Drache wie die anderen Bosse geführt | **TESTED** (Level- und Welt-Suite); gemeinsamer [[Bosskatalog]] aus dem Code. Zusammenlegen der Abläufe von `dragon_encounter` und `boss_encounters_v2`: **TESTED** 01.12. (K11b) |
| S10 | Testmodus „Run ab Minute X“ mit Regler | **TESTED** (Welt-Suite, Fall `run`) |
| S11 | Alte Berichte gekennzeichnet, Bossübersicht einheitlich | DONE |

### Spielgefühl, Aufräumen, neue Charaktermodelle (Nutzerauftrag 28.11.2026, dritter Auftrag des Tages)
| Schritt | Inhalt | Status |
|---|---|---|
| A1 | Zielmarker der Auto-Hits entfernt (alle Klassen) | **IMPLEMENTED** (kompiliert, Suiten grün; im Spiel nicht gesichtet) |
| A2 | Keine Karten „Klassenwaffe verbessern“, Waffenstufen entfallen | **TESTED** (Feature-Suite: 40 Angebote ohne Waffenkarte, vollständiger Build bekommt die Karte „Build vollständig“) |
| A3 | HUD: sechs Plätze mittig unten, ohne Beschriftung, keine Ausrüstungsleiste | **TESTED** (Feature-Suite: Lage und Überlappung; Bildschirmfoto) |
| A4 | Obergrenze für Berührungsschaden in der Gruppe | **TESTED** (Feature-Suite); Werte ungetestet im Spiel |
| A5 | Ausweichrolle: 1,1 s Abklingzeit, Nachbilder und Tempolinien | **TESTED** (Feature-Suite), Bild per Aufnahme gesichtet |
| A6 | Sprung: 0,2 s Landepause, Sturz zwischen 20 % und 85 % | **TESTED** (Feature-Suite) |
| B1 | Bestandsaufnahme mit Werkzeug (`tests/tools/assets/usage_audit.py`) | DONE |
| B2 | Umbenannt: `ObjectCoin` → `ObjectElementParticle`, `global.coins` → `global.xp`, Skript `hotbar_assign` → `spell_autocast` | **TESTED** (alle Suiten) |
| B3 | Gelöscht: 2 Räume, 2 Objekte, 1 Tileset, 72 Sprites, alter Gegnerpool, Vier-Richtungs-Zweige der Figur, Hotbar-Feld, 15 tote Funktionen, `tests/_legacy/`, 7 Werkzeuge | **TESTED** (alle Suiten); `usage_audit.py` meldet nichts Unbenutztes |
| B4 | Verbessert: Sequenznamen von 1149 Sprites, doppeltes Menüzeichnen in Weltkoordinaten entfernt, zwei Werkzeuge für künftiges Aufräumen | DONE |
| B5 | Abgeschaltete 12 + 18 Fähigkeiten samt Altmodus der Suiten `regression` und `classes` | **Entschieden 30.11.:** bleiben abgeschaltet (Nutzer); der Altmodus der beiden Suiten bleibt, bis sie mit dem Balancing neu geschrieben werden |
| C1 | Neue Modelle einbauen | **TESTED 29.11.** Alle Zustände in acht Richtungen (230 Sprites, fünf gezeichnet, drei gespiegelt), Maßstab, Farben und Seitenlage beim Import korrigiert ([[Charaktergrafik]]). Künstlerisch nicht abgenommen |
| C2 | „Modell: Neu / Alt“ in der Charakterauswahl | **Entfallen 29.11.** (Nutzerauftrag: alte Figuren entfernt; die Wahl ist mit ihnen weg) |
| C3 | Technische Prüfung, Vergleich, Aufnahme | `import_character_models.py --check`: 0 Befunde; Kopfbreite aller Bilder im Median 1,00 des Standbilds; Suiten siehe [[LOG]] 29.11.; Aufnahme im Spiel gesichtet |

### Menü von Codex, Auto-Hit-Pfad, Fundorte (Nutzerauftrag 29.11.2026, dritter Teil)
| Schritt | Inhalt | Status |
|---|---|---|
| M1 | Pausemenü im Stil von Codex: Reiter Status, Ausrüstung, Zauber, Talente, Optionen, Knopfleiste unten | **TESTED** (Feature-Suite, Bildschirmfotos aller Reiter) |
| M2 | Talentfeld mit Orbs in vier Bereichen, Detailkarte mit gezeichneter Vorschau, Ring der Elemente | **TESTED** (Feature-Suite: Orbs im Feld, Ring öffnet und schließt) |
| M3 | Auto-Hit-Pfad: Hit 1 frei, 2–4 je 1 Punkt, danach der Elementarknoten | **Ersetzt** am selben Tag durch N2 |
| M4 | Zauber-Spezialisierung mit Partikeln (Feuer, Eis, Blitz) | **Entfernt** am selben Tag (Nutzerentscheidung, N2) |
| M5 | Fundorte, Nebel, zwei optionale Ziele je Run; Weltkarte auf Tab; Laufstatistik | **TESTED** teilweise (Platzierung, Startwert, Karte, Statistik); Entdecken und Zielbelohnung nicht automatisch geprüft |
| M6 | Testmodus „Run ab Minute 24“ | bestand schon (Testmodus, Modus „Run ab Minute X“, Startminute 24 voreingestellt); Fundorte und Ziele laufen dort mit |

### Große Knoten, Zone, Samurai, Mireheart, ein Level (Nutzerauftrag 29.11.2026, vierter Teil)
| Schritt | Inhalt | Status |
|---|---|---|
| N1 | Absturz beim Klick auf den Reiter Zauber | **FIXED**, Klick-Test über alle Reiter (35.598 Klicks) ohne Fehler |
| N2 | Große Knoten = Auto-Hits 1–6 mit Schleife und Abbruch bei Schaden; kleine Knoten nur Werte; Element je großem Knoten; Zauber ohne Elemente | **TESTED** (Feature-Suite); im Spiel nicht gesichtet, Werte Platzhalter |
| N3 | Zone ab Minute 25: sofort, 55 s, Nebel statt Dornen, Hinweise, Miniboss im Tempelhof | **TESTED** (Welt-Suite 93); Spielgefühl in Echtzeit nur vom Nutzer |
| N4 | HUD: Passive über Aktiven, größer; Level-up-Wahl im Menüstil | **TESTED** (Feature-Suite: Lage); Level-up-Bild nicht gesichtet |
| N5 | Testhilfen im Reiter Optionen | **TESTED** (Feature-Suite) |
| N6 | Ring als siebter Platz; alte Gegenstandsbilder entfernt | **IMPLEMENTED** (Suiten grün; Ring im Spiel nicht gesichtet) |
| N7 | Level 2 und 3 entfernt | **TESTED** (Level-Suite 40); Laufzeitcode der erzeugten Level noch im Projekt |
| N8 | Samurai als vierte Klasse | **TESTED** (Feature 833, Sichtprüfung 30), Aufnahme im Wald gesichtet; fehlende Animationen sind Platzhalter |
| N9 | Mireheart als Sumpfbehemoth | **IMPLEMENTED**, Aufnahme des Kampfs gesichtet; Radien ungetestet |
| N10 | Musik Level 1 mit Variante ab Minute 25 | **IMPLEMENTED** (kompiliert, Suiten grün); nicht abgehört |
| N11 | Ruinen der Fundorte aus dem Waldbaukasten | **TESTED** (Feature-Suite); Platzhalter |

### Aufräumen, astrale Hexen, Drachen-Effekte, dunkle Welt (Nutzerauftrag 29.11.2026, fünfter Teil)
| Schritt | Inhalt | Status |
|---|---|---|
| P1 | Laufzeitcode der entfernten Level gelöscht | **TESTED** (Level-Suite 39, alle Suiten) |
| P2 | Alte Behemoth-Figur gelöscht, Mireheart mit Prankenbogen | **TESTED** (Boss-Suite), Aufnahme gesichtet |
| P3 | Neue Musik durchgehend, alte Musik entfernt | **IMPLEMENTED** (Suiten grün); nicht abgehört |
| P4 | Astrale Zwillingshexen | **IMPLEMENTED**, Aufnahme gesichtet; alte Hexen bleiben umschaltbar |
| P5 | Drachen-Effekte der neun Fähigkeiten ohne Marker | **IMPLEMENTED**, Aufnahmen aller neun gesichtet; Lesbarkeit im Spiel nur vom Nutzer zu beurteilen |
| P6 | Welt dunkler und kontrastreicher | **IMPLEMENTED**, Aufnahmen gesichtet |
| P7 | Samurai: Abgleich mit den Bögen | bereits eingebaut, Import stimmt mit den Quellen überein (`import_samurai.py --check`: 0 Befunde) |

### Gesamtauftrag Run-Balancing, Talente, Bosse, Wald, HUD, Effekte (Nutzerauftrag 29.11.2026, sechster Teil)
Referenzen: sieben Review-Bilder des Nutzers (`FirstGame_ArtPack/reference/review_2026-11-29/bild_1…7.png`), Bildtafeln von Codex (Gegner, Icons, HUD-Entwurf G „schlicht, Karte im Eck“, Partikel).

| Schritt | Inhalt | Status |
|---|---|---|
| G1 | Welt wieder heller (Bild 3) | **IMPLEMENTED**, Aufnahmen gesichtet |
| G2 | Feuerstrahl ohne Außenlinien, Beginn an der Flamme, kein Ring am Maul (Bild 3) | **IMPLEMENTED**, Aufnahme gesichtet |
| G3 | Keine Flächen für eigene Auto-Hits (Bild 4) | **IMPLEMENTED**, Aufnahme gesichtet |
| G4 | Trefferlinie statt lila Punkten (Bild 5) | **IMPLEMENTED**, Aufnahme gesichtet |
| G5 | Drache: runder Halsansatz, Kopf folgt dem Spieler, abgebrochene Attacke gibt frei (Bild 5, 6) | **IMPLEMENTED**; Boss-Suite, kein eigener Test für das Nachführen |
| G6 | Windstöße als Wirbel (Bild 7) | **IMPLEMENTED**, Aufnahme gesichtet |
| G7 | Tempel: Wellen, Obergrenze, Weg frei; Hof ab Minute 5 | **TESTED** (Welt-Suite, Messung 131 → 33) |
| G8 | Zauber-Endstufen, Bossschaden begrenzt | **TESTED** (Feature-Suite, Messung 21–25 von 50) |
| G9 | Testhilfen-Knopf an der Minimap | **IMPLEMENTED**; Schalter in der Feature-Suite geprüft, der Knopf selbst nur auf dem Bildschirmfoto |
| G10 | Talente: Klicks, Feld, Infofeld, Live-Vorschau (Bild 1, 2) | **TESTED** (Feature-Suite), Vorschau auf Bildschirmfoto gesichtet |
| G11 | Samurai: Ausweichen als Phasenstoß | **IMPLEMENTED** (Sichtprüfung der Figuren), Platzhalter |
| G12 | Sechs Waldgegner | **IMPLEMENTED**, Aufnahme gesichtet; Verhalten ohne eigene Prüfung |
| G13 | Icons für Zauber, Passive, Talente, Ausrüstung | **IMPLEMENTED** (`import_icons.py --check`) |
| G14 | HUD nach Entwurf G | **IMPLEMENTED**, Bildschirmfoto gesichtet; Status- und Ausrüstungsreiter erfüllten den Auftrag schon |
| G15 | Elementarpartikel als Punktwolken | **IMPLEMENTED**; Suiten grün, im Bild nicht gezielt gesichtet |
| G16 | Wald: leuchtende Blüten, Lichttropfen | **IMPLEMENTED**; im Bild nicht gezielt gesichtet. Lichttropfen am 30.11. entfernt (Nutzer), die Blüten bleiben |
| G17 | Kampagnenziel, Laufkurve | Doku (Leitbild) |
| G18 | Musik: Bestand geprüft | nichts zu ergänzen (`build_level1_music.py --check` ohne Befund) |

### Kampagne, Spielstand-Balancing, Gamepad (Nutzerauftrag 30.11.2026)
Vorgaben in [[Leitbild]] („Kampagne als Spielstand“, „Eingabegeräte“) und [[Progression & Builds]]. Geschätzt fünf bis sechs Arbeitsblöcke von der Größe eines Gesamtauftrags; die Reihenfolge ist eine Empfehlung des Agenten.

**Seit 30.11. ist das Bot-Balancing pausiert (K1, K4, K5; Nutzer):** Es ergibt erst Sinn, wenn die Struktur des Spiels steht. **Am Abend des 30.11. hat der Nutzer die Fragen zum Gesamtplan beantwortet** ([[Progression & Builds]], „Gesamtplan“); die Schritte K7–K11 setzen ihn um. Das Balancing (K4, K5) folgt, wenn Spielstand, Ausrüstung und Talentbaum stehen.

**Empfohlene Reihenfolge (Agent):** K7 → K10 → K11a → K8 → K2 → K9 → K3 → K11b → K4/K5. Erst aufräumen und die kleinen Kampfregeln, dann der Spielstand (alles Weitere baut auf ihm auf), dann Kampagne, Ausrüstung und Baum, zuletzt der große Boss-Umbau und das Balancing. Grobe Größe: K7, K10, K11a je einige Stunden; K8, K3, K11b je etwa ein Arbeitstag; K2 und K9 je ein halber bis ganzer; K4 Läufe über Nacht.

| Schritt | Inhalt | Status |
|---|---|---|
| K1 | Bots auf den heutigen Stand, Spielstand-Simulation, Level 1 als Maßstab vermessen | **PAUSIERT** 30.11.: Werkzeuge fertig, Level 1 vermessen (Berichte und Befehle in `QA/data/career-2026-11-30/`, Befunde in [[Tests & QA]]) |
| K2 | Kampagnen-Gerüst: neun Level als Daten (vorerst skalierte Kopien des Walds), Freischaltung durch den Endboss, dauerhafte Ausrüstung, Gegenstandsstufe je Level; je Akt drei Elemente, je Level höchstens zwei | **TESTED** 30.11. (Suiten `level`, `world`); Faktoren sind erste Werte fürs Balancing. Ausrüstung im Spielstand und Gegenstandsstufe: K9 |
| K3 | Talentbaum für drei Akte, deutlich größer und nie ganz skillbar (Path of Exile 2); Größe abgeleitet aus den Talentpunkten, die ein Spielstand über neun Level verdient: kleine Knoten weitergeführt, allgemeine Platzhalter für große Knoten (endgültige entwirft der Nutzer) | **TESTED** 30.11. (Suite `feature`): 49–50 Knoten und 130–133 Punkte je Klasse bei etwa 75 verdienten; vier mittlere Knoten mit Mechanik, zwei Platzhalter-Stufen. Werte und Namen sind eine erste Fassung, Balancing K4 |
| K4 | Skalierung je Level einstellen: Spielstände über alle neun Level simulieren, nachstellen, wiederholen; Regel gegen Wegtanken bei Bossen. Ziele 30.11.: Auto-Hits 30–40 % des Schadens, Akt 1 Level 1 bis Minute 30 Stufe 60–90, alle Klassen etwa gleich schnell | **IN ARBEIT** 01.12.: Runden 0–2 in Level 1 mit unverwundbaren Bots (`QA/data/balance-2026-12-01/`). Stufenziel erreicht (Kontostufe 7: 63–72); Auto-Hit-Anteil nicht erreicht (16–24 % bei Kontostufe 7, 44–56 % bei 25; Kollision unter „Offene Fragen“); Startwaffen angeglichen. Spielstand-Simulation Akt 1: kein Bot schafft Level 1 in 6 Versuchen (Nahkampf scheitert am Drachen, Fernkampf stirbt in Minute 3–6 an Waldfee und Spucke). Offen: Einschätzung des Nutzers zur Schwierigkeit von Level 1, Spielstände über alle neun Level, Schwierigkeit je Level, Regel gegen Wegtanken |
| K5 | Auswertung je Level: Schaden je Fähigkeit, starke und schwache, Kombinationen | **IN ARBEIT** 01.12.: Abschnitte 5 und 6 der Auswertung für Level 1 (`QA/data/balance-2026-12-01/`); weitere Level folgen mit K4 |
| K6 | Gamepad: automatisch erkannt, gleichzeitig mit Maus und Tastatur, Spiel und Menüs | **TESTED** 30.11. mit einem simulierten Pad (Feature-Suite); mit einem echten Pad nicht geprüft. Belegung in [[UI, HUD & Menüs]] |
| K7 | Aufräumen: alte Berichte im Projektordner ins Archiv (Verweise anpassen), Designkanon auf Widersprüche durchgehen, alte Hexen-Sprites löschen, Icons immer Variante 1 | **IMPLEMENTED** 30.11.: 31 Berichte in `docs/_archive/berichte/`, Hexen und Umschalter gelöscht, Icons Variante 1. Durchsicht des Kanons auf Widersprüche am 01.12. (gezielt nach den Entscheidungen vom 28.–30.11.): Talentpunkte, Respec, Ausrüstung, Elemente je Level, Laufziele, Countdown und Pfeile bei Schwenks, Startwaffe und Plätze, Sumpf und Aschenfrost, B5 angepasst (Liste in [[DECISIONS]]) |
| K8 | Spielstände und Lauf-Ende: Speicherplätze 1–3 mit automatischem Speichern; Abschlussszene (Partikel fliegen in die Kristalle), Erfahrung des Spielstands, Talentpunkte daraus; Abbruch wie Tod; Talente im Titelmenü, im Lauf nur Übersicht; Hauptmenü im Stil des Spiels; Vorspann bzw. Ladebildschirm beim Start | **TESTED** 30.11. in Testkopien (Suiten, Bildschirmfotos); im echten Spiel nicht gesichtet. [[Spielstände & Titelmenü]] |
| K9 | Ausrüstung neu: Weiß, Blau, Gelb, Legendär; viel seltener und stärker, Seltenheit nach Level; Waffe sichtbar im Auto-Hit-Schaden; ein Waffenfund je Endboss | **TESTED** 30.11. (Suite `feature`), dazu dauerhaft je Spielstand und Klasse; Raten und Faktoren sind erste Werte, Balancing K4 |
| K10 | Kampfregeln: kein Auto-Hit im Sprung; gegnerische Geschosse deutlich sichtbarer; Slash-Sprite für eigene Angriffe (Platzhalter bis zur Grafik von Codex); eigene Grundwerte je Klasse (erste Werte des Agenten); Haki-Stufe für den vollständigen Build | **TESTED** 30.11. (Suiten), nicht im Spiel gesichtet; Werte und Optik sind erste Fassungen |
| K12 | Keine Gefahrenmarkierungen mehr (Nutzer 30.11.): bei Zwillingshexen, Sumpfbehemoth, Minibossen, Elite- und Waldgegnern zeigt nur noch die Attacke selbst ihre Fläche, vorher in klein (Vorbild Dornenkäfig); die Marker bleiben als unsichtbare Geometrie | **TESTED** 30.11. (Suiten `boss` mit Ausweich-Orakel, `classes`, `regression`, `world`; Aufnahmen gesichtet). Erste Fassung: Vorzeichen und aktive Bilder nach Element und Form aus den Bausteinen des Drachen; eigene Effekte je Boss entwirft der Nutzer. Lesbarkeit im Spiel beurteilt der Nutzer |
| K11 | Bosse: a) Übergang: jeder Hauptboss zieht je Lauf zufällig 3/6/9 seiner neun Fähigkeiten; b) Drachen-Ablauf mit `boss_encounters_v2` zusammenlegen | a) **TESTED** 30.11.; b) **TESTED** 01.12.: ein Ablauf `boss_encounter_step` für alle Hauptbosse, Werte unverändert ([[Bosse]]) |

### Zweites Spielen des Nutzers (Nutzeraufträge 01.12.2026 abends)
Vorgaben in [[Kampf & Begegnungen]] (Horde, Zielwahl, Nebel), [[Progression & Builds]] (Anfang, Fundstücke, drei Leben, Rang 6 / 9, Talentfenster, Editor), [[DECISIONS]]. Der Talentbaum im Stil des Konzepts und der Editor kamen als Übergabe von Codex dazu.

| Schritt | Inhalt | Status |
|---|---|---|
| K13 | Spielgefühl des Anfangs: Zustrom und Ereignisse der Horde, schwächeres Fußvolk bis Minute 5, schnelle erste sechs Stufen, Fundstücke | **TESTED** 01.12. (Suiten, Bot-Messung `QA/data/balance-2026-12-01/h1r0-start.md`: Stufe 74–84 bei Minute 30, 9–12 bei Minute 2); Grafik von Trank und Bombe ist Platzhalter |
| K14 | Drei Leben, Talente nach dem Tod, Boss beginnt neu | **TESTED** 01.12. (Feature-Suite); nicht selbst gespielt |
| K15 | Kampfregeln: Angriffe in der Rolle, Boss zuerst als Ziel, Neustart wiederholt den Test | **TESTED** 01.12. (Suiten `feature`, `boss`) |
| K16 | Testhilfen: Talent-Voreinstellungen, Testpunkte im Talentfenster, unbegrenzte Elemente im Testmodus, Direktstart Waldwandel | **TESTED** 01.12. (Feature-Suite) |
| K17 | Talentfenster: Werte-Spalte, Shift-Fenster mit Details je Zeile; Sternenkarten-Baum nach dem Konzept von Codex; Talentbaum-Editor | **TESTED** 01.12. (Feature-Suite: Vorlage, Verbindungen, Speichern, Übergabe, Baum im Feld); Optik erste Fassung, nicht abgenommen |
| K18 | HUD: Zeit unten, Bossleiste oben, Auto-Hit-Leiste doppelt so breit | **TESTED** 01.12. (Feature-Suite, Geometrie) |
| K19 | Fähigkeiten: großer Sprung auf Rang 6, Haki auf Rang 9; Sonnenurteil als Wirbel, Splitterschild als Barriere; eigener Effekt je Auto-Hit | **TESTED** 01.12. (Suiten); Optik und Werte erste Fassung des Agenten |
| K20 | Waldwandel: Nebel von außen Schicht für Schicht, Bäume schneller | **TESTED** 01.12. (Suite `world`); Spielgefühl nicht gesichtet |
| K21 | Karte erkunden (Orte mit Belohnung, Vegetation), Drache nach den fünf Bildern, 8-Bit-Klänge für Drache und Spielerangriffe | **TESTED** 02.12. (Suiten `feature`, `boss`, `world`; Aufnahmen von Labyrinth und Void-Mustern gesichtet). Erste Fassung des Agenten: Bilder der Orte, Werte des Drachen und Klänge nicht abgenommen. Nachtrag 02.12.: Der Bodeneinschlag zeigte noch eine flache Scheibe über seiner Reichweite; entfernt. Mehrere Attacken bleiben unter den gewünschten 10 s ([[Bugs & Ideen]]) |

### Antworten des Nutzers (02.12.2026)
| Schritt | Inhalt | Status |
|---|---|---|
| K22 | Zoom im Talentfenster (Mausrad, RT / LT, Ziehen) | **TESTED** 02.12. (Feature-Suite: Zoom um den Zeiger, Grenzen, Lernen auf der gezoomten Karte; Probebilder gesichtet) |
| K23 | Controller: eigener Zeiger statt Mausbewegung; im Talentbaum Sprung von Talent zu Talent | **TESTED** 02.12. (Feature-Suite mit simuliertem Pad); mit einem echten Pad nicht geprüft |
| K24 | Drachen-Testlauf: ein Bild je Attacke (14 Formen, je vier Momente) und Kampfdauer mit vier Aufbauten (`record_scene.py dragonsheet`) | **DONE** 02.12., Ergebnisse im LOG |
| K25 | Magmaeruption mit Feuerwirbel (Nutzer: „Wirbel, mehr Effekte und Pixel auf verschiedenen Ebenen“, Skizze); drei Versionen zur Wahl (Feuertornado, Flammenspiralen, Strudel) | **DONE** 02.12.: Nutzer wählt Version 1 (Feuertornado); 2 und 3 entfernt |
| K28 | Drache als Ultimate-Kampf: geschriebener Ablauf je Phase, Kombinationen, Kessel, Zwischenphase Himmelsbrand, Enrage Weltenbrand, Ansagen (`scripts/dragon_ultimate`) | siehe Tests 02.12.; Zeitraffer beim Nutzer; Werte erste Fassung |
| K27 | Schachbrett zurück (mit Schweif und Glut), Feuerringe als Kreis-Labyrinth (breit, schmal, schmal), Bodeneinschlag ohne Warnkreis, Bausteine Tornado und Strom mit Farbe auf Feuerringe, Meteore, Flügelsturm, Void | **TESTED** 02.12. (Suiten), Filme beim Nutzer; erste Fassung |
| K29 | Testraum: Trainingspuppe mit Schadenszähler, Fähigkeiten auf jedem Rang, Stufe hoch und runter, Talentpunkte ohne Grenze, Ausrüstung, Monster und Bosse rufen (Testmenü, Modus „Testraum“; `scripts/test_room`); dazu Aufräumen der Werkzeuge von Sumpf und Aschenfrost, Talentvorschau weicht Karte und Ring aus | **TESTED** 02.12. (Feature-Suite); im eigenen Spiel nicht gesichtet |
| K30 | Fähigkeiten neu: 4 + 4 Plätze, 12 + 12 im Angebot (sechs neue aktive, sechs neue passive), Wahlränge 3/6/9 für alle 24 ([[Progression & Builds]] „Fähigkeiten, Wahlränge und Kombo-Ladungen“) | **TESTED** 02.12. (Feature-Suite: Wahlfenster, alle 144 Veränderungen); Werte erste Werte, Symbole und Bilder erste Fassungen, im Spiel nicht gesichtet |
| K31 | Kombo-Ladungen: Stufe III „Ladung“, Stufe IV „Kombo 7–9 und Makellos“, Entladungen je Klasse und Element, Anzeige an der Auto-Hit-Leiste | **TESTED** 02.12. (Feature-Suite: Knoten, Hits 7–9, Ladung, Makellos, alle 32 Entladungen); Bilder erste Fassungen bis Codex (K39), Werte erste Werte, im Spiel nicht gesichtet |
| K32 | Horde: Leistung für etwa 300 Gegner, doppelte Dichte, Schwarmwellen, Eliten im Takt mit Eigenschaften ([[Kampf & Begegnungen]] 7) | **PLANNED** |
| K33 | Stärke nach Bot-Messung einstellen (Gegnerseite frei, Nutzer 02.12.; Spielerseite frei seit 03.12.) | **IMPLEMENTED** 03.12. (erste Runde T1–T4, `QA/data/balance-2026-12-03/README.md`); offen: Spieltest, Tempo bei Kontostufe 7 und 25; lange Spielstand-Messungen erst nach K34 und neuen Leveln (Nutzer 03.12.) |
| K34 | Alle Bosse als Ultimate-Kampf in 3D: Sumpfbehemoth, Zwillingshexen, drei Minibosse; Länge der Drachenattacken ([[Boss-Design]] E3) | **IN ARBEIT** 02.12.: geschriebene Abläufe von Behemoth und Zwillingen **TESTED** (Regression); Glutwind über dem Durchflug der Zwillinge **IMPLEMENTED** (Aufnahme geprüft); übrige Attacken, Minibosse, Drache offen |
| K35 | 3D für die übrigen Attacken: vorhandene Zauber, Gegnerangriffe ([[Fähigkeiten, VFX & Audio]] „Alle Attacken in Tiefe“) | **IN ARBEIT** 02.12.: Glutschweif des Feuerballs, Trichter im Schwerkraftbrunnen; übrige Zauber und Gegner offen |
| K36 | Elemente der Zauber, 15 Reaktionen (die Waffe zündet), Fusion auf Rang 9, Duo-Karten, Übersicht der Paare im Pausemenü ([[Progression & Builds]]) | **TESTED** 02.12. (Feature-Suite); Übersicht im Pausemenü offen (K37); Bilder von Codex eingebaut 05.12. (technisch geprüft, keine Freigabe), Nachträge warten auf Codex ([[Bugs & Ideen]]) |
| K37 | Gründlicher Durchgang über die ganze Oberfläche (Level-up, Pausemenü, HUD, Testraum, Talentbaum) nach den neuen Systemen (Nutzer 02.12.) | **IN ARBEIT** 03.12.: Talentbaum neu gestaltet (Sternbild-Baum, runde Medaillons, Nutzerauftrag); offen: Level-up-Auswahl, Testmenü und Titelmenü im alten Stil, Übersicht der Paare im Pausemenü, HUD, Testraum |
| K38 | Held mit Morgenstern (ersetzt den Schwertmeister) und Arkanistin mit Fuchs: Codex entwirft und zeichnet (Auftrag im ArtPack), danach Einbau mit Auto-Hits 1–9 und Effekten ([[Klassen]]) | **IMPLEMENTED** 03.12. (Bewegung, Hits 1–9, Fuchs als Begleiter; Feature-Suite); offen: Fuchs-Posen je Hit, Arkanistin Hit 5 und 9, Drehen und Landen der Arkanistin von Codex neu (Platzhalter), künstlerische Abnahme |
| K39 | Attacken aller Klassen in 3D: Auto-Hits 1–9, Entladungen, Makellos-Formen; Katalog in [[Klassen]] 3, Bilder von Codex (Auftrag im ArtPack), Einbau durch den Agenten | **IMPLEMENTED** 03.12. (Effekte aller Hits, Entladungen und Makellos-Formen mit Element-Zeilen, Drehung in jede Richtung; Hits 7–9 von Waldläufer und Samurai); offen: vier Bögen ohne transparenten Hintergrund (Arkanistin 9, Waldläufer 4 und Entladung, Samurai Makellos), Begleiter und Klone als eigene Figuren, Hits 1–6 von Waldläufer und Samurai im Spielaussehen, künstlerische Abnahme |
| K40 | Waffen-Hits neutral wie Stahl, Elementfarbe je großem Knoten; Samurai nur mit den neuen Bögen ([[Fähigkeiten, VFX & Audio]], Nutzer 03.12.) | **IMPLEMENTED** 03.12. (gemalte Schlagbögen aus den Samurai-Posen entfernt; Schlagspur, Funken und Tempolinien entfallen unter Codex-Bögen; Licht, Druckwelle und Entladung in Stahl oder Element des Knotens; Aufnahme und regression, classes, feature); offen: Blitzfarbe (K44), künstlerische Abnahme |
| K41 | Tempo und Gegner: nur erste Minute schnell, Fußvolk 2–3 Treffer, Gegner 10 % schneller, Grundmenge im Bild, früh doppelt, Nachschub nach Tötungstempo ([[Kampf & Begegnungen]], [[Progression & Builds]], Nutzer 03.12.) | **IMPLEMENTED** 03.12. (Stufen 1–3 kosten 3/10/16 Partikel, 4–6 gehen in die Kurve über; Fußvolk mit vollem Leben, Gegner ×1,1 schneller; Grundmenge 48–260 je Phase, unter 60 % im Bild bis 12 Nachschub je Schub; Zuschlag nach Tötungstempo bis 50 % der Grundmenge; Messung mit vier Klassen, je ein Lauf: Ränge in Minute 3 bei 3–8, in Minute 10 bei 12–42, alle auf 9 bei Held und Waldläufer schon in Minute 20, bei Arkanistin und Samurai bis Minute 30 nicht; feature, regression); offen: Unterschied der Klassen (Balancing, [[Bugs & Ideen]]), Spieltest |
| K42 | Seltene Gegner mit Eigenschaften, stärkere Eliten, erkennbare Angriffe je Gegnerart; Frostnova neu (Mechanik Agent, Aussehen Codex) | **PLANNED** |
| K43 | Glossar im Pausemenü mit Dev-Fenster der Techniken; Nachschlagewerk der Techniken mit Bildern in `docs/` | **PLANNED** |
| K44 | Farbkonzept eigen gegen feindlich: drei Fassungen als Bild, Nutzer wählt; dabei die Blitzfarbe klären (Nutzer nennt Blitz „gelb“, das Spiel zeichnet ihn blauweiß, die Blitz-Reihe der Codex-Bögen ist lila) | **in K46 aufgegangen** (Nutzer 03.12.) |
| K45 | Rucksack 99 Plätze; Fusion mit zusammengesetztem Icon und ausführlicher Karte; „Gabe“ (vorher Duo-Karte) einmal je Lauf | **IMPLEMENTED** 03.12. (Rucksack mit Scrollen; Fusions-Icon, Karte und Tooltip; Gabe einmal je Lauf, eine von acht Stufen, ×1,25 statt ×1,5; feature); offen: künstlerische Abnahme des Icons, Spieltest |
| K46 | Stilregelwerk und komplette Überarbeitung aller Effekte, vor K42 ([[Visuelles Leitbild & Animation]] 8): Regelwerk, drei Fassungen zur Wahl (einziger Halt), Auftrag an Codex, dann fünf Blöcke: Licht und Grundlagen, alle 24 Fähigkeiten, Auto-Hits aller Klassen, alle Bossfähigkeiten, Gegner. Codex zeichnet das Gestaltete, Claude baut Technik und Einbau (Nutzer 03.12. nachts) | **IN ARBEIT** 03.12.: Regelwerk geschrieben; technische Grundlage (zentrale Farben in drei Fassungen, weiches Licht mit Obergrenzen, Nachfärben der Codex-Bögen) eingebaut; drei Tafeln und Auftrag an Codex geliefert. 04.12.: Technikbuch statt Einzelattacken (Nachschlagewerk [[Techniken & Farben]] mit Bildern aus dem Spiel, Zuordnung aller Attacken), Farbtafeln an Techniken statt am Feuerball, neuer Auftrag an Codex (Technikbuch in Graustufen), Lieferung von Codex am 04.12. (11 Grundtechniken, 18 Bausteine, 9 Formen). 04.12.: **Fassung B gewählt**, A und C entfernt; Feedback zur Tafel umgesetzt (Kettenblitz vom Helden, Frostnova als Eiswelle, kompakter Einschlag, zurückhaltende Schlagbögen). 04.12.: **Block 1–4 eingebaut**: Licht und Farben aus der Tabelle (Feuerringe nicht mehr grün), Technikbögen von Codex im Spiel (Einschlag, Fall, Aura, Wirbel, Lichtsäule) und neun Figuren für die Begleiter; Drache mit Einschlag und Wirbel. 04.12.: **Rest eingebaut** (Auftrag „mach den rest fertig“): Flug für alle Geschosse, Kette, Fläche für bleibende Bossflächen, Einschlag für alle Bossschläge, Beschwörung und Vergehen aller Begleiter, Haki-Kranz auf Rang 9, Staubkranz; Zündblitz am Drachenkopf behoben; Elementfarben aus der Tabelle. 04.12.: **zweite Codex-Lieferung eingebaut** (Ringband, Bodenwelle, Nova-Ring, Front, kleine Schlagbögen, Körperaura der Eliten, Eisgeist). Offen: Klingenwirbel und Front für den Flügelsturm (Widerspruch zur Trefferform, Entscheidung beim Nutzer), Klon/Nachbild und Glutspur (nicht geliefert), 15 Bausteine (Zusammensetzen je Attacke, Entscheidung beim Nutzer) ([[Bugs & Ideen]]) |
| K47 | 3D-Welt für den Versunkenen Tempel (05.12. als Level 2 „Versunkener Schrein“, seit 06.12. Level 3; [[Visuelles Leitbild & Animation]] 4.3, [[Technische Architektur]] R5): Codex modelliert (Stilprobe, Bausatz, Ausgestaltung), Claude baut Renderer, Kamera, Licht, Wasser, Grundriss und Einbau | **IMPLEMENTED** 05.12.: Level 2 läuft in 3D mit der Welt von Codex (Bausatz an 2337 Plätzen, Lichter, Wasser, Mondschatten, Tiefenunschärfe), den Pixeleffekten (Flammen, Wasserringe, Nebelbänke), dem Verlauf (Nebel ab Minute 25, Saal als Bossplatz), Fundorten, Zielen und Karte. Look „passt“ bestätigt. Offen: persönliche Abnahme, Leistungsmessung, die Punkte in [[Welt 3D]] „Probleme“, eigene Gegner und Bosse des Schreins. |
| K48 | 3D-Welt für Level 1 „Verzauberter Wald“ (Nutzer 06.12., [[Visuelles Leitbild & Animation]] 4.3): gebaut wie der versunkene Tempel, mit kreativer Freiheit (neue Motive und Schauplätze), ohne Tempelhof, Bosslichtung vor dem Tor des Tempels. Codex: Stilprobe, Bausatz, Ausgestaltung (`FirstGame_ArtPack/world3d/AUFTRAG_CODEX_WELT3D_LEVEL1_2026-12.md`, zweite Fassung); Claude: Grundriss, Kronen ausblenden, Bodenmischung, flaches Wasser, Weltverlauf, Wetter, Einbau, Tests | **IN PROGRESS** 06.12.: Wald-Stilrichtung bestätigt, Grundriss mit fünf Zugängen zur Bosslichtung. Seit 06.12. ist Level 1 im Spiel der 3D-Wald mit Bausatz und Ausgestaltung von Codex: Boden aus fünf Materialien nach zwei Karten, Wasser nur im Bach, sperrende Stämme (Nutzer 06.12.), ausblendende Kronen, Außentor am Bossplatz, Verschlüsse in den geschlossenen Pfaden, Zufallszugang, Fundorte von Codex; Welt-Suite Fall `forest`. Seit 09.12. ist der 2D-Wald entfernt (Nutzer); Einzelboss-Testmodus, alle Suiten und Simulationen laufen im 3D-Wald. Offen: Bodentexturen mit gestreckten Rändern und gleichem Grundbild (wartet auf Codex), Wetter im 3D-Wald, Vorschaubild, Abnahme durch den Nutzer. |
| K49 | 3D-Welt für das neue Level 2 „Tempel“ (Arbeitstitel; Nutzer 06.12.: Wald → Tempel → Versunkener Tempel, [[Leitbild]] „Kampagne und Laufkurve“): offene Höfe, dachlose Hallen, im Norden der Abstieg als Bossarena. Codex: Stilprobe, Bausatz mit Außentor und Abstieg, Ausgestaltung (`FirstGame_ArtPack/world3d/AUFTRAG_CODEX_WELT3D_TEMPEL_2026-12.md`); Claude: Grundriss, Einbau, Levelfolge im Spiel umstellen (der Versunkene Tempel wird Level 3), Übergänge nach dem Endboss, 3D-Werkzeuge nach Welt statt nach Levelnummer | **IN PROGRESS** 06.12.: Grundriss liegt (fünf Zugänge zur Halle des Abstiegs). Im Spiel ist die Levelfolge umgestellt (Wald 1, Tempel 2, Versunkener Tempel 3); der Zugang zum Bossplatz wechselt je Lauf (Tempel und Versunkener Tempel). Tempel-Stilrichtung bestätigt. Bausatz und Ausgestaltung von Codex sind seit 06.12. im Spiel (Boden nach Karte, Becken, Kronen, Verschlüsse, Fundorte; Suite `world` PASS). Offen: Übergänge nach dem Endboss und Umbenennung der Quellordner im ArtPack ([[Bugs & Ideen]]). |
| K50 | 3D-Welt Burg Nebelgrat als Level 4, erstes Level von Akt 2 (Nutzer 08.12., [[Visuelles Leitbild & Animation]] 4.3): Schieferburg aus den Auswahltafeln von Codex, Claude baut alles selbst (Ausnahme). Vier Teile: (1) Grundriss, Graumodell, Licht, Innenräume, Level 4; (2) Materialien; (3) Bausatz in Blender; (4) Ausgestaltung und Einbau | **TESTED** 08.12.: Teile 1–4 umgesetzt, Stufe 3 PASS (world 230 mit Fall `castle`), Sichtprüfung `visual-qa` gelaufen, Befunde behoben oder in [[Bugs & Ideen]]; nicht abgenommen. Offen: eigene Gegner und Bosse für Akt 2, Musik, Abnahme durch den Nutzer |
| K51 | Spieltest 09.12. abends, A: rotes Blinken mit Ton, kein „R“ über Rare-Gegnern, Tod ohne Ursache, Lebensleiste bleibt, dritte Ladung der Samurai nur aus Combo-Hit 6, Schaden der Gegner, Bosse × 0,7, mehr Gegner am Start ([[Bugs & Ideen]] 39–57; die Gewitterwolke stellt der Nutzer zurück) | **IMPLEMENTED** 09.12.: alle Punkte umgesetzt; Ursache des Todes in Minute 13–14 im Code nicht gefunden, dafür eine Todesanzeige ([[DECISIONS]] 09.12. abends, Paket A); offen: Spieltest des Nutzers |
| K52 | Spieltest 09.12. abends, C: Auto-Hits aller Klassen schlicht und farblos ([[Fähigkeiten, VFX & Audio]]); Konzept gewählt 10.12.: Band wie die Samurai; seit 10.12. Bänder für Held, Arkanistin und Waldläufer (`scripts/hit_bands`), Tafeln von Codex entfernt, nicht abgenommen | **IMPLEMENTED** |
| K53 | Spieltest 09.12. abends, B: Kugelhagel mit Grundgeschoss, Schussmustern, Trefferkern, Hieben, die Geschosse zerschneiden ([[Kampf & Begegnungen]] 7); Konzept gewählt 10.12.: Perle, Mischung nach Rang | **IMPLEMENTED** 10.12. (Bibliothek `bp_*`, Bosse, Rare-Gegner, Eliten, Fußvolk, Kern, Hiebe; erste Werte, nicht im Spiel abgenommen, [[Kugelhagel]]) |
| K54 | Spieltest 09.12. abends, D: Formen und Elementkugeln, Formen aus Techniken, Reaktionen bleiben ([[Progression & Builds]]); vor jeder Form und Reaktion Konzeptbilder; Technik und Formenliste gewählt 10.12.; gebaut 10.12. (Formen, Fassungen, Archetypen, Fusion, Kugelschritt, Knoten im Lauf), offen: Kugeltaktung mit Bots, Reaktionen der Paare aus Wind/Erde/Licht/Dunkelheit | **IMPLEMENTED** |
| K55 | Spieltest 09.12. abends, E: neues HUD mit Elementkugeln, Oberfläche bei 1080p scharf; Anordnung A gewählt 10.12. ([[UI, HUD & Menüs]]; Menüs bleiben auf der GUI, [[Bugs & Ideen]]) | **IMPLEMENTED** 10.12. |
| K56 | Spieltest 10.12. abends: Ladepunkte der Samurai füllen sich von links, einer je Ladung (vor dem Finale nur noch einer, [[DECISIONS]]); Testmenü mit sieben Knöpfen für je 100 Partikel eines Elements | **IMPLEMENTED** (technisch geprüft, nicht abgenommen) |
| K57 | Spieltest 10.12. abends: Stufenaufstieg wieder nur drei Karten; Elementarbehältnisse aller sieben Elemente im Kreis unten rechts mit Gesamtzahl, voll leuchtend, Klick öffnet das Ziehmenü (Pause, Vorschau beim Halten, ein Element je Fähigkeit, ersetzbar); alle Elemente in jedem Level (80/20), Eliten mit fremdem Element; vorher drei Konzeptbilder ([[Progression & Builds]] „Elementarbehältnisse, Elementarkonto und Fusion“; gewählt: Kreis „B Bogen“, Ziehmenü „B Über dem Spiel“). Das Elementarkonto im Spielstand ist aus K59 vorgezogen | **IMPLEMENTED** (technisch geprüft, nicht abgenommen) |
| K58 | Spieltest 10.12. abends: Fusion wieder nur aus zwei aktiven Fähigkeiten auf Rang 9, keine Fusion durch Behältnisse; eine Fusion nimmt kein Element ([[Zauber & Passiva]]) | **IMPLEMENTED** 10.12. abends (Stufe 3, nicht abgenommen) |
| K59 | Spieltest 10.12. abends: Ring der Elemente an fertigen großen Knoten zurück, bezahlt aus dem Elementarkonto (das Konto selbst kam mit K57) (500 Partikel je Version, dauerhaft, umschaltbar, Vorschau) | **IMPLEMENTED** 11.12. (Stufe 3, nicht abgenommen; alle sieben Elemente, [[Talente]]) |
| K60 | Spieltest 10.12. abends: Talente jederzeit verteilen und zurücksetzen, auch im Lauf | **IMPLEMENTED 11.12.** (technisch geprüft, nicht abgenommen; Punkte kommen bei jedem Stufenaufstieg des Kontos sofort) |
| K61 | Spieltest 10.12. abends: Pflicht mindestens 30 FPS ([[Technische Architektur]] 6): Rare-Salve messen (perf-Suite, neues Szenario), Rares mit etwa halb so vielen Geschossen, Obergrenze 300, Geschosse gebündelt zeichnen | **IMPLEMENTED 11.12.**, Ziel **nicht** erreicht: alle Maßnahmen umgesetzt, dazu Raster für `w3_blocked` und Sortierung der Figuren; `horde` und `dragon_adds` halten 30 FPS, `rare_salvo`, `horde_coins` und `twins_adds` noch nicht (perf-Suite FAIL, Zahlen in [[Technische Architektur]] 6). Nächster Hebel: YYC oder seltenere Schritte ferner Gegner, eigener Auftrag. |
| K62 | Spieltest 10.12. abends: Designentwurf „Formen mit Identität“ für alle Formen × sieben Elemente mit Fantasienamen, Element-Identitäten und den fehlenden Reaktionen; Bau später, Figuren von Codex | **DONE 11.12.** Entwurf in [[Formen & Elemente]]: Handschriften der sieben Elemente, 105 Fassungen mit Namen, sechs neue Reaktionen, Kollisionen mit Empfehlung. **12.12.:** neuer Grundsatz des Nutzers (jede Kombination eine eigenständige Fähigkeit); Konzeptbögen aller 15 Formen (zehn aktive, fünf passive) mit je drei Vorschlägen liegen vor. **Auswahl des Nutzers 12.12.:** 119 von 120 Fähigkeiten stehen fest (17 gebaute bleiben, 102 neue gewählt, Strahl + Blitz offen); Sturmtotem, Seelenernte, Bebenschritt und Glutspur werden ersetzt. **Bauplan freigegeben 12.12.** ([[Formen & Elemente]] 7; ohne die Zeile „Form · Element“ auf der Karte; die 13 Figuren zeichnet der Agent, Codex bekommt keinen Auftrag). **Paket Fläche gebaut 12.12.** (Dornenfeld, Flächenbrand, Winterkreis, Spannungsfeld, Windkäfig, Treibsand, Abgrund; Glutspur gelöscht; erste Werte ungetestet, nicht abgenommen). **Paket Nova gebaut 13.12.** (Klingenkranz, Feuerrad, Blitzkäfig, Karussell, Dreibeben, Strahlenkranz, Seelensog; erste Werte ungetestet, nicht abgenommen). **Bau offen:** die übrigen 13 Formen, alle nacheinander in einer Sitzung und ohne Rückfragen (Nutzer 13.12.), als Nächstes Beschwörung ([[Bugs & Ideen]] 64) **13.12.:** Pakete Nova und Beschwörung gebaut (acht Wesen mit Figuren des Agenten; Sturmtotem und Seelenernte gelöscht). Paket Geschoss gebaut (sieben eigene Fähigkeiten, Feuer bleibt der Feuerball). Paket Fächer gebaut (acht eigene Fähigkeiten). Paket Strahl gebaut (sieben eigene Fähigkeiten, Eis bleibt die Frostlanze). Paket Kette gebaut (sieben eigene Fähigkeiten, Blitz bleibt der Kettenblitz). Paket Regen gebaut (sieben eigene Fähigkeiten, Licht bleibt der Sternenfall). Paket Wirbel gebaut (sechs eigene Fähigkeiten; Wind bleibt der Klingenwirbel, Dunkelheit der Gravitationsbrunnen). Paket Welle gebaut (acht eigene Fähigkeiten); Bebenschritt gelöscht (die Lawine ersetzt ihn). Paket Aura gebaut (sechs eigene Fähigkeiten und der Stahlkreis; Eis bleibt der Frosthauch). Paket Schild gebaut (vier eigene Fähigkeiten und die Eisenhülle; Eis, Erde und Licht bleiben). Paket Begleiter gebaut (fünf eigene Tiere mit Figuren des Agenten; Wind, Erde und Licht bleiben). Paket Schritt gebaut (sieben eigene Fähigkeiten auf der Ausweichrolle; Dunkelheit bleibt der Geisterschritt). Paket Wall gebaut (sieben eigene Fähigkeiten; Erde bleibt der Dornenwall). Damit sind alle 15 Pakete gebaut. |
| K63 | Nutzer 14.12.: alle Klänge neu aus **echten Aufnahmen** statt berechneter 8-Bit-Klänge. Jede Attacke soll nach ihrer Waffe, ihrem Element und ihrer Form klingen (Morgenstern, Schwert, Blitz, Feuerball …); die Richtung darf modern und dunkel sein. Jede Aufnahme mit belegtem Namen, Quelle und Lizenz. | **GEBAUT 14.12., nicht abgenommen (Hörabnahme durch den Nutzer fehlt).** 186 Klänge aus echten Aufnahmen der Sonniss GDC Bundles in 91 Bausteinen (Waffen, Elemente je Auslöser/Treffer/groß, Formkörper, Tierstimmen, Lauf, Oberfläche, Drache, Hydra, Sumpf), je 1–3 Varianten, geschnitten und gepegelt; Quellenbuch `Audio/Recorded/sources.json`. Formfähigkeiten spielen Körper der Form und Element zusammen, Treffer ihr Element, Wesen ihre Tierstimme. Die 115 alten 8-Bit-Klänge und ihre Skripte sind entfernt. Hörseite: `python Audio/Sources/listen_page.py`. Offen ([[Bugs & Ideen]]): Hörabnahme; keine Aufnahme für Luchs, Kranich, Kröte, Hermelin, Wiesel; Morgenstern fehlt als Waffe. Musik ist nicht Teil. |
| K64 | Die fünf ausgewählten Endbosse aus [[Boss-Design]] (Nutzer 14.12.). | **Eingebaut am 14.12.** Alle fünf in Level 2 und 4–7 mit je neun Angriffen, vier Phasen und eigenem Eintrag im Bosstest. Laufzeitprüfungen für alle fünf und Sichtprüfung an Stichproben. Stand und Tests in [[Bosse]] und [[HANDOFF]]. |
| K65 | Nutzer 14.12.: „Es gibt eine Menge neuer Bilder für neue Versionen der bestehenden Charaktere, alle Bewegungen sind ausgearbeitet; binde die alle in das Spiel ein.“ Lieferung von Codex vom 13.12. (`FirstGame_ArtPack/characters/alternativen_animation_2026-12-13/`): Held Aschenpilger, Arkanistin Sternengärtnerin mit Fuchs, Waldläufer Grenzgänger, Samurai Eisenregen, 106 Bewegungen in fünf gezeichneten Richtungen, 4250 Bilder, dazu Kugel und Kettenglied des Morgensterns. | **Eingebaut 14.12. in jedes Level, nicht abgenommen.** Nutzer 14.12. nachmittags: „alle sollen in jedes Level“, „nicht die Bilder auf das alte Pixelraster“. Das ersetzt „ruht, geht im Probelevel K66 auf“. In der Charakterauswahl ist die Optik je Klasse wählbar, die neue ist voreingestellt, die alten bleiben. Held, Waldläufer und Samurai (gemalt) liegen in einer scharfen Ebene in Ausgabeauflösung über der Pixelebene. Arkanistin und Fuchs (Pixel-Art A) bleiben im Raster ([[Visuelles Leitbild & Animation]] 4.4, [[Charaktergrafik]]). Antworten 14.12.: zusätzlich wählbar; Prüfer nur auf dem günstigen Modell. Für die weitere Darstellung gilt [[Visuelles Leitbild & Animation]] 4.5. Umgesetzt: eigene Sprites je Figur mit eigener Texturgruppe; die acht Bilder jeder Bewegung auf die bestehenden Spieluhren; Spielwerte, Trefferzeiten und Kollision unverändert; Griffpunkt des Morgensterns in 800 Bildern messen, Kette mit Physik, Kugel mit Gewicht. Unbestätigt: Morgenstern nur als Aussehen, die Spielweise „Held mit Morgenstern, neu“ ([[Klassen]] 3) als eigener Auftrag. |
| K66 | Nutzer 14.12.: „dass es kein Raster mehr gibt und quasi gemalt in Bildschirmauflösung … dafür ein neues Level mit neuen Monstern und allem und alles nach dem neuen Standard, und wenn das gut ist, alles dementsprechend ändern.“ Plan freigegeben: „Ja, dann machen wir es so mit dem Tempel Level 2, das wird das Testlevel mit den neuen Zaubern und vielleicht 3 ausgewählten aktiven und 3 ausgewählten passiven, die auf das Niveau gehoben werden.“ | **Eingebaut 14.12., ausgewertet 14.12. abends:** Am 15.12. präzisiert der Nutzer die Übernahme der Bildschirmauflösung in K67. Nutzer 14.12. abends: „Codex ist fertig. Ich möchte, dass du jetzt alles umsetzt.“ Gebaut ist „Tempel (Probe)“ als Level 10 in der Levelwahl und im Testmodus. Die Zeichenebene hat 1920×1080, alles wird gefiltert, die gemalten Bilder von Codex erscheinen im Maßstab 0,5. Dazu kommen der Laubpavian als Horde, die drei Hofbosse mit Posen, Übergängen und Effekten in drei Ebenen, Truhe, Magnet, Trank, Bombe und Lichtpunkte, eine glatte Schrift für Schadenszahlen und sechs Fähigkeiten als weiche Schwärme. Die Arkanistin, Elemente, Reaktionen und alle Pixelrollen sind dort aus. Ohne Halt für Konzeptbilder. Einzelheiten in [[Level & Welten]] „Tempel (Probe)“, offene Punkte in [[Bugs & Ideen]]. Danach entscheidet der Nutzer über die Umstellung. Soll: [[Visuelles Leitbild & Animation]] 4.4. Probe in einer eigenen Fassung des Tempels (Level 2), das normale Spiel bleibt unverändert. (1) Claude, sofort: Zeichenebene in Bildschirmauflösung nur im Probelevel, Eintrag „Tempel (Probe)“ in Levelwahl und Testmodus, die drei Optiken C mit dem Morgenstern als Aussehen, Leistung messen. (2) Claude: Startwaffen sowie drei aktive und drei passive Fähigkeiten im neuen Standard; Konzeptbilder einmal gesammelt, danach Bau ohne Stopp. (3) Nach der Lieferung von Codex (`FirstGame_ArtPack/AUFTRAG_CODEX_PROBELEVEL_TEMPEL_2026-12.md`): Kleinteile, ein Hordenmonster, Seidenkönigin, Glasheilige und Aschebraut mit der Spiellogik aus K64 einbauen, Tests, `visual-qa`. Danach entscheidet der Nutzer über die Umstellung. Die bisherigen Bilder der Arkanistin und des Fuchses bleiben erhalten. |
| K67 | Nutzer 15.12.2026 nach der Tempelprobe und dem Probebogen. Die vorhandenen Sprites bleiben, die Darstellung in Bildschirmauflösung soll für das ganze Spiel gelten ([[Visuelles Leitbild & Animation]] 4.5). | **Rendering offen. Kein ausstehender Grafikauftrag.** Der Auftrag zur Umzeichnung vom 14.12. ist aufgehoben. Claude kann die Ausgabe anhand von K66 planen. Die Ausrüstung bleibt aus K67 ausgeklammert und wird separat neu gestaltet. Zeichenauflösung und Probe-Inhalte trennen, die Ebenen der Kampagne einschließlich HUD und Menüs prüfen, Lesbarkeit und Leistung in mehreren Auflösungen testen. Die bestehenden Optiken bleiben wählbar. Aus K66 sind der Laubpavian für den Tempel und die drei Bossdarstellungen für ihre bestehenden Kämpfe als eigener Einbauschritt vorgesehen. Alle Fähigkeiten, Reaktionen, Wächter, Beute und Klassen bleiben verfügbar. 3D-Bossangriffe sind separat ([[Boss-Design]] E3). |
| K26 | 3D-Effekte nach dem Feuertornado: Bodeneinschlag als Erdwelle, fliegender Flammenatem, Feuerwirbel Phase 1 als wandernde Tornados (`scripts/hazard_depth`) | **TESTED** 02.12. (Suiten), Filme beim Nutzer; erste Fassung, nicht abgenommen |

### Offene Fragen

**Stand 30.11. abends.** Der Nutzer hat die Fragenliste beantwortet; die Antworten stehen im Kanon ([[Progression & Builds]] „Gesamtplan“, [[Leitbild]], [[Kampf & Begegnungen]], [[Klassen]], [[Boss-Design]]) und in [[DECISIONS]]. Offen bleibt:

**Zum Gesamtplan**
- **Kollision (Agent, 01.12., Balancing K4): Auto-Hits 30–40 % gegen große Stärkesprünge aus den Auto-Hit-Stufen.** Gemessen wachsen die Auto-Hits mit dem Spielstand etwa um das 20-Fache (Kontostufe 0 → 25), vor allem durch die Auto-Hits 4–6 der großen Knoten, die ganze Gruppen treffen; die Zauber wachsen nur im Lauf. Darum liegt der Anteil bei neuem Konto bei 4–12 %, bei Kontostufe 7 bei 16–24 % und bei 25 schon bei 44–56 %, später noch höher. Beides zugleich geht nur, wenn auch die Zauber mit dem Spielstand wachsen. Vorschlag des Agenten: (a) starke Zauber-Knoten im allgemeinen Baum, je Bereich ein mittlerer Knoten für Zauber, und (b) die Flächentreffer der Auto-Hits 4–6 etwas kleiner; Alternative: ein fester Zauberbonus je Kontostufe. Entscheidung des Nutzers.
- **Spieldauer und Versuche je Level:** Richtung steht („einige Versuche, nicht langweilig“); die Laufdauer bleibt 30 Minuten (Nutzer 01.12.), seit 01.12. mit drei Leben je Lauf.
- **Auto-Hit-Frage: beantwortet am 02.12.** (kein fester Anteil; Auto-Hits sind das Können, Zauber der Build, [[Progression & Builds]] „Fähigkeiten, Wahlränge und Kombo-Ladungen“). Frühere Fassung: Am Drachen (Minute 30, Fähigkeiten Rang 9) machen die Auto-Hits ohne Talente 6–8 % des Schadens, mit 25 Talentpunkten 62 %, mit allen 61 %; Talente stärken fast nur die Auto-Hits. a) fester Anteil von etwa einem Drittel, dann brauchen die Fähigkeiten eigene Talentknoten, die mit dem Spielstand wachsen; b) früh tragen die Fähigkeiten, später die Auto-Hits, dann fällt das Ziel 30–40 % weg.
- ~~**Drachenattacken auf 10–20 s (02.12.):** Mehrere Attacken sind kürzer ([[Bugs & Ideen]]); verlängern oder so lassen?~~ Nutzer 02.12.: Der Agent entscheidet (K34).
- ~~**Fähigkeiten verschmelzen (02.12., Frage an den Nutzer)**~~ Beantwortet am Abend: Reaktionen (die Waffe zündet), Fusion auf Rang 9, Duo-Karten, festes Element je Zauber (K36).
- **Schwierigkeit je Level:** Wie viel schwerer ist jedes nächste Level, wie viel leichter ein früheres mit späterer Stärke? (Qualitativ im Leitbild, Zahlen offen.)
- **Mehr Plätze oder mehr Auswahl** gegen zu wenig Abwechslung: vielleicht später (Nutzer 30.11.).
- **Zahl der großen Knoten je Klasse:** „mehr“, Maßstab Path of Exile und die Skalierung über alle Level; genaue Zahl offen.

(Am 30.11. spät beantwortet: Talente nur im Titelmenü, im Lauf nur Übersicht; große Knoten bringen weiter Auto-Hit-Stufen bei 30–40 % Schadensanteil; Abbruch wie Tod; Schwierigkeit spürbar, durch Wachstum ausgeglichen; keine dritte Art großer Knoten, besondere Mechaniken sind mittlere Knoten; Karte „Build vollständig“ wird die Haki-Stufe; Vorspann beim Spielstart. Einzelheiten: [[Progression & Builds]] „Gesamtplan“.)

**Weitere**
- **Ausweichstufen** (Rückschritt mit Abwehr, Phasendash, Phasenlauf): Freischaltung, Reichweite, Wirkung der Abwehr. Bis dahin nur im ArtPack.
- **Sichtbare Waffen und Waffenleuchten:** mit den alten Figuren entfallen; zurückholen braucht Griffpunkte je Bild bzw. eigene Waffengrafik.
- **Beobachtungen im Spiel (testet der Nutzer später):** Gamepad mit echtem Pad; Wellen am Tempel; wie weit der Nutzer selbst mit einem neuen Spielstand kommt (sinnvoll, sobald K8 Spielstände bringt). Langsamer Start und Ruckeln beim Run-Start: Antwort ist der Vorspann bzw. Ladebildschirm (K8).
- **Ruht bis später (Nutzer):** Musik (Bossmusik, Titelmusik, Abhören, Taktpunkt), Titelmenü und Level-up-Auswahl im neuen Stil.

**Geklärt am 30.11. abends (Kurzfassung):** Icons: drei Entwürfe zur Wahl, bis dahin Variante 1. Alte Hexen-Sprites löschen. Abgeschaltete Fähigkeiten bleiben abgeschaltet. Alte Berichte aufräumen. Bossfähigkeiten je Lauf zufällig (Übergang). Sprung: Berührung weiter ohne Schaden, aber kein Auto-Hit im Sprung. ArtPack-Geschosse höchstens Platzhalter. Drachen-Ablauf zusammenlegen. Alle Bosse eigene Effekte wie der Drache, nach der Überarbeitung durch den Nutzer; Gegner, Bossattacken und Effekte entwirft der Nutzer. Bossfiguren größer, eigene Minibossfiguren, Drache bleibt umgefärbt. Samurai eigene Grundwerte und Bilder. Waffenfortschritt: ein Fund je Endboss. Hauptmenü darf im Stil des Spiels neu werden. Lieferungen von Codex organisiert der Nutzer selbst; dazu fragt der Agent nicht nach.

Siehe auch „Vorschläge des Agenten“ in [[Progression & Builds]], abschnittsweise Welterweiterung ([[Kampf & Begegnungen]] 10, PLANNED).
