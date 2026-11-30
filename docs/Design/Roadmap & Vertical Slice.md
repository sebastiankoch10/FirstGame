---
tags: [design, verbindlich, roadmap, vertical-slice]
updated: 2026-11-30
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
| 14 | **Grafik-Overhaul HD-2D (Auftrag 26.11. abends):** Maßstab Octopath Traveler für Licht, Atmosphäre und Angriffseffekte ([[Visuelles Leitbild & Animation]] 7). *Umgesetzt 26.11.:* Grundlage (Nachbearbeitung, verstärkbares Licht, Pixelpartikel, Atmosphäre je Level, Figuren-Effekte) und Schaustück (Drachen-Feueratem, Feuerball, Kettenblitz, Eisball, Licht der drei Level). *27.11. (Nutzer):* Richtung bestätigt, Ausrollen beendet. Zauber/Passiva und alle Gegnerangriffe sind herausgelöst (Zeilen 15 und 16). *Umgesetzt 27.11.:* Startwaffen, Gegnertreffer und -tode, Münzen, Pickups, Level-up, pixelgenau wiegende Pflanzen, Figuren-Effekte von Arkanistin und Waldläufer geprüft (Trefferaufblitzen verkürzt). *Offen:* neue Figurengrafik nach [[Assets & Pipeline]] 7.8 (BLOCKED: Quelle entscheidet der Nutzer, hier kein Bildwerkzeug); Leistung im Münz-Belastungstest ([[Bugs & Ideen]]). | L | — | **ja:** der Nutzer entscheidet, was als Nächstes kommt |
| 15 | **Gegner-, Miniboss- und Bossangriffe samt Gefahrenflächen** (herausgelöst 27.11., eigener Auftrag des Nutzers): HD-2D-Aufbau nach [[Visuelles Leitbild & Animation]] 7.2 und **„Die Attacke ist die Warnung“** ([[Kampf & Begegnungen]] 5.0, [[Boss-Design]] B2, Leitbild G19). Die Markerwarnungen (Grundfärbung, Füll-Countdown, Fokus-Umriss, Fächer mit Pfeilen) werden durch Vorzeichen der Attacke ersetzt; Ablauf, Timing und Trefferflächen bleiben. Je Gefahr Ausweich-Orakel und visual-qa-Zweitmeinung. Offene Fragen entschieden 27.11. (Kampf & Begegnungen 5.0, [[DECISIONS]]). *Stand 27.11.:* **Drache umgesetzt** (Pilot: Vorzeichen und aktive Darstellung aller 9 Attacken plus Biss und Schweif, `scripts/hazard_looks`; Boss-Suite mit Orakel PASS, zwei visual-qa-Runden). Zwillingshexen, Sumpfbehemoth, Minibosse und Gegner zeigen noch Markerwarnungen; **ihre Umstellung entscheidet der Nutzer.** Drachen-Restpunkte (Maul-Ursprung, Biss-Hals, Abbruch bei Navigation) in [[Bugs & Ideen]]. | XL | Auftrag des Nutzers | **ja:** Auftrag kommt vom Nutzer |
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
| Ü5 | Dauerhafter Elementarstand, große Talentknoten mit Elementarversionen (Besitz und aktive Version) | **TESTED 28.11.** ([[Talente]]; Kauf, Besitz, Wechsel, Speichern) |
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
| S9 | Feste Bossreihenfolge im Wald; Drache wie die anderen Bosse geführt | **TESTED** (Level- und Welt-Suite); gemeinsamer [[Bosskatalog]] aus dem Code. Zusammenlegen der Abläufe von `dragon_encounter` und `boss_encounters_v2`: PLANNED |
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
| B5 | Abgeschaltete 12 + 18 Fähigkeiten samt Altmodus der Suiten `regression` und `classes` | **PLANNED** (Entscheidung des Nutzers, siehe „Offene Fragen“) |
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

**Seit 30.11. ist das Bot-Balancing pausiert (K1, K4, K5; Nutzer):** Es ergibt erst Sinn, wenn die Struktur des Spiels steht. Der Nutzer erarbeitet zuerst den Gesamtplan; die Fragen dazu stehen unter „Offene Fragen“. K2 und K3 setzen diesen Plan um und warten deshalb auf ihn. Das Gamepad (K6) hängt nicht daran.

| Schritt | Inhalt | Status |
|---|---|---|
| K1 | Bots auf den heutigen Stand, Spielstand-Simulation, Level 1 als Maßstab vermessen | **PAUSIERT** 30.11.: Werkzeuge fertig, Level 1 vermessen (Berichte und Befehle in `QA/data/career-2026-11-30/`, Befunde in [[Tests & QA]]) |
| K2 | Kampagnen-Gerüst: neun Level als Daten (vorerst skalierte Kopien des Walds), Freischaltung durch den Endboss, dauerhafte Ausrüstung, Gegenstandsstufe je Level | WARTET auf den Gesamtplan des Spiels |
| K3 | Talentbaum für drei Akte: kleine Knoten weitergeführt, allgemeine Platzhalter für große Knoten (endgültige entwirft der Nutzer) | WARTET auf den Gesamtplan des Spiels |
| K4 | Skalierung je Level einstellen: Spielstände über alle neun Level simulieren, nachstellen, wiederholen; Regel gegen Wegtanken bei Bossen | **PAUSIERT** 30.11. (Bot-Balancing erst nach dem Gesamtplan; braucht K2 und K3) |
| K5 | Auswertung je Level: Schaden je Fähigkeit, starke und schwache, Kombinationen | **PAUSIERT** 30.11. (Bot-Balancing, fällt aus K4 ab) |
| K6 | Gamepad: automatisch erkannt, gleichzeitig mit Maus und Tastatur, Spiel und Menüs | **TESTED** 30.11. mit einem simulierten Pad (Feature-Suite); mit einem echten Pad nicht geprüft. Belegung in [[UI, HUD & Menüs]] |

### Offene Fragen

**Gesamtplan des Spiels (30.11., vor K2–K5; erarbeitet der Nutzer, ein Vorschlag des Agenten nur auf Wunsch):**
- **Spiellänge:** Wie viele Stunden bis zum Ende der Kampagne, und wie viele Versuche je Level sind gewollt (beim ersten Durchgang und beim Wiederholen)?
- **Akte und Level:** Bleibt es bei drei Akten mit je drei Leveln und 30 Minuten je Level? Gibt es Wiederspielwert nach dem Abschluss (Endlos, höhere Schwierigkeit, Bestzeiten)?
- **Talentpunkte:** Wofür gibt es Punkte (Stufe im Lauf, Bosse, erstes Mal, Level-Abschluss), wie viele je Level, und sinkt der Ertrag beim Wiederholen eines leichteren Levels? Heute bringt ein Lauf etwa einen Punkt je zwei Stufen, ein langer Lauf durch Level 1 also 20–27.
- **Größe des Baums:** Wie viele Punkte soll der volle Baum am Ende von Akt 3 kosten, und wie viele davon sind große Knoten (Auto-Hit-Stufen) je Akt? Heute ist er mit 42–45 Punkten nach drei Versuchen voll.
- **Ausrüstung:** Wie viele Teile und welche Seltenheit je Level, ab wann ist ein Platz voll, und ersetzt besseres Gear älteres (Gegenstandsstufe je Level)? Heute sind die sieben Plätze nach drei Versuchen belegt.
- **Regel beim Tod:** Was bleibt nach einem gescheiterten Lauf (alle Punkte, ein Teil, nur Bosse, Ausrüstung ja oder nein)? Die Regel im Spiel heute (nur Punkte von Hauptbossen) bringt einen Spielstand nicht voran (Messung 30.11.).
- **Schwierigkeit je Level:** Wie viel schwerer ist Level n + 1, und wie viel leichter soll ein früheres Level mit späterer Stärke sein (Leitbild: spürbar leichter, Bossen muss man trotzdem ausweichen)?
- **Klassen:** Sollen alle vier Klassen gleich schnell durchkommen? Die Bots kommen mit Arkanistin und Waldläufer kaum über Minute 5–7 (Befund Bot oder Spiel offen).

**Nach dem sechsten Auftrag vom 29.11., zu entscheiden vom Nutzer:**
- **Icon-Varianten:** Die drei Bilder je Fähigkeit und Talent dienen als Stufen. Richtig so, oder ist je eine Variante die gewählte?
- **Neue Gegner:** Verhalten und Werte von Fee, Schlange und Irrwisch sind Vorschläge des Agenten. Abnahme im Spiel.
- **Bossmusik:** Der Auftrag nennt Menü-, Level- und Boss-Musikwechsel, die Entscheidung vom selben Tag war „keine Bossmusik“. Welche gilt?
- **Wellen am Tempel:** Anteile 50 / 40 / 25 % sind erste Werte; spielt sich der Abschnitt jetzt richtig?
- **Marker:** Hexen, Behemoth, Minibosse und Elitegegner zeigen weiter gerahmte Warnflächen.
- **Kampagne:** Level 2 und 3 des ersten Akts: wann und mit welchen Themen?

**Nach dem fünften Auftrag vom 29.11., zu entscheiden vom Nutzer:**
- **Marker bei den übrigen Bossen:** Zwillingshexen, Sumpfbehemoth und Minibosse zeigen weiter gerahmte Flächen. Eigene Effekte wie beim Drachen?
- **Geschosse aus dem ArtPack** (Eislanze, Feuerprojektil, Sporensamen): als Bild für vorhandene Geschosse der Hexen und des Behemoth einsetzen?
- **Alte Hexen** (`spr_boss_fire_*`, `spr_boss_ice_*`, 112 Sprites): nach Abnahme der astralen Formen löschen?
- **Titelmusik:** eigenes Stück oder das Hauptthema behalten?
- **Mireheart-Größe:** In Spieldichte hält die Lieferung ihn bei 124 px; für 250 px ohne doppelte Pixel braucht es eine größere Lieferung von Codex.
- **Samurai:** eigene Bilder für Stehen, Treffer, Tod, Slide und Hechtsprung von Codex; eigene Grundwerte?
- **Musik:** Abhören und Freigabe; Wechsel auf einen Taktpunkt.
- **Talentvorschau, Fundorte, schwächerer Start:** wie am Nachmittag (Platzhalter; Start vorerst so lassen).

**Nach dem Auftrag „Spielgefühl, Aufräumen, neue Charaktermodelle“ (28.11.), zu entscheiden vom Nutzer:**
- ~~**Neue Figuren:** Animationen fehlen~~ erledigt 29.11. (alle Animationen eingebaut, acht Richtungen, alte Figuren entfernt).
- **Ausweichstufen** (Codex, Bildentwürfe: Rückschritt mit Abwehr, Phasendash, Phasenlauf): Wie werden sie freigeschaltet, wie weit tragen sie, was bewirkt die Abwehr? Bis dahin nur im ArtPack (Nutzerentscheidung 29.11.).
- **Boss-Figuren (29.11.):** Behemoth größer nachliefern lassen (etwa 330 px statt 170 px), damit er die Pixeldichte der Welt hat? Eigene Figuren für die drei Minibosse? Grünen Drachen später als eigene Acht-Richtungs-Figur statt Umfärbung?
- **Waffenleuchten und sichtbare Waffengegenstände:** mit den alten Figuren entfallen. Zurückholen braucht Griffpunkte je Bild (Roadmap 13) bzw. eigene Waffengrafik je Figur.
- **Abgeschaltete Fähigkeiten:** 12 aktive Zauber und 18 alte Passiva laufen nur noch im Altmodus der Suiten `regression` und `classes`. Behalten als Vorrat oder löschen? Löschen heißt, beide Suiten auf die 6 + 6 neu aufzubauen (mehrere Stunden).
- **Alte Berichte im Projektordner** (15 Dateien mit dem Hinweis „ALTER BERICHT“): bleiben nach der Entscheidung vom selben Tag am Ort. Ein Umzug ins Archiv wäre möglich (rund 70 Verweise anzupassen).
- **Waffenfortschritt:** neu zu entwerfen (Idee: je Endboss ein Fund). Bis dahin folgt das Bild der Geschosse von Arkanistin und Waldläufer weiter der Spielerstufe (`sword_visual_tier`), das der Schwerthiebe steht fest auf Stufe 1.
- **Vollständiger Build:** Die Karte „Build vollständig“ gibt nichts. Soll sie etwas geben (Heilung, Erfahrung)?

**Nach dem ersten Spieltest (28.11.), zu entscheiden vom Nutzer:**
- **Fähigkeiten der Bosse bei fester Reihenfolge:** Im Wald zeigt der Behemoth immer nur die Fähigkeiten 1–3, die Hexen 1–6. Vorschlag: Jeder Boss zieht seine 3 bzw. 6 je Run zufällig aus seinen neun. Nicht beantwortet, daher unverändert.
- **Berührung normaler Gegner im Sprung:** bleibt vorerst ohne Schaden (Agent). Soll auch sie immer treffen?
- **Ruckeln am Run-Start:** Messungen zeigen dort keine Last und saubere Bildtaktung. Mögliche Ursachen außerhalb des gemessenen Bereichs: Bildschirme mit 120 und 144 Hz bei 60 Bildern des Spiels, Bildausgabe über einen USB-Adapter (DisplayLink), ruckartige Kamera durch ganze Pixelschritte. Dafür braucht es die Beobachtung des Nutzers (wo, wann, auf welchem Bildschirm).
- **Titelmenü und Level-up-Auswahl** im Stil des neuen Pausemenüs (seit 29.11. Stil von Codex): später (Lesart der Antwort des Nutzers).
- **Zusammenlegen von `dragon_encounter` und `boss_encounters_v2`:** Der Drache hat weiter einen eigenen Ablauf (eigene Zustände, Körperteile, Rotation als Namen statt Nummern). Daten und Doku sind angeglichen; ein gemeinsamer Ablauf wäre ein eigener Umbau.
Siehe „Offene Fragen“ und „Vorschläge des Agenten“ in [[Progression & Builds]]; dazu: Identität und eigene Grafik der Minibosse (Roadmap 9), abschnittsweise Welterweiterung über den festen Raum hinaus ([[Kampf & Begegnungen]] 10, PLANNED).
