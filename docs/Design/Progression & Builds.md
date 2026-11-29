---
tags: [design, verbindlich, progression, talente, ausruestung]
updated: 2026-11-29
status: verbindlich (Fachgebiet Progression); Talent- und Ausrüstungsteil bis 24.11. unter DESIGN/TALENTS_AND_EQUIPMENT.md
---
# Progression & Builds

Rang 2 unter [[Leitbild]]. Technik: [[Talente]], [[Ausrüstung]], [[Zauber & Passiva]], [[Progression & Level-up]].

## Grundsätze der Progression (Soll)

- **Build-Tiefe nach dem Vorbild Path of Exile:**
  - Synergien zwischen aktiven Zaubern, Passiva, Talenten und Ausrüstung;
  - unterschiedliche Spezialisierungen;
  - bedeutsame Entscheidungen statt reiner Zahlenschritte.
  - Kein Talentsystem, das alle Klassen gleich macht (Auftrag 24.11.).
- **Fähigkeiten (seit 28.11. umgesetzt):** 6 aktive und 6 passive im Angebot, Stufe 1–9, je 3 Plätze; aktive lösen automatisch aus (Nutzerentscheidung 28.11. nach dem ersten Spieltest, „per Taste“ vom selben Tag ist zurückgenommen), siehe Abschnitt „Elementarsystem, Talentknoten und Fähigkeiten“. Die früheren 18 + 18 mit je 6 automatischen Plätzen sind abgeschaltet. Der Spieler kann einen gewünschten Build gezielt verfolgen, ohne dass jeder Run gleich verläuft (Auftrag 22.11.).
  - **Vorgesehen, aber noch nicht umgesetzt:** Rerolls und weitere Auswahlmechaniken.
- **Level-ups sind Ereignisse:**
  - Der erste kommt schnell.
  - Eine neue Fähigkeit soll man einige Sekunden erleben, bevor die nächste Wahl kommt (Ist: mindestens 6 s Abstand).
  - Danach dauern Level-ups zunehmend länger.
  - Keine automatische Heilung beim Level-up.
  - Die XP-Kurve zielt auf vollständige Builds gegen Ende eines erfolgreichen 30-Minuten-Runs (Aufträge 22.11.).
- **Schwierigkeit steigt kontinuierlich.** Es soll nicht passieren, dass:
  - die ersten 15 Minuten trivial sind;
  - die Schwierigkeit plötzlich sprunghaft steigt;
  - der Spieler nach einigen Upgrades unbesiegbar ist;
  - Bosse unabhängig vom Build in Sekunden sterben (Auftrag 23.11.).
- **Fortschritt zwischen Runs (Nutzerentscheidung 25.11.: „beides“):**
  - Runs bleiben 30 Minuten.
  - Talentränge und Talentpunkte bleiben **je Klasse** zwischen den Runs erhalten.
  - **[R]** im Charakterbildschirm setzt alle Talente der Klasse zurück und erstattet die Punkte.
  - Gilt nur im echten Spiel; umbenannte Test- und Simulationsbuilds bleiben pro Run, damit Tests und Bot-Statistiken reproduzierbar sind.
  - **Balancing-Hinweis (Empfehlung, nichts geändert):** Mit den heutigen Punktequellen (ab Stufe 4 alle 4 Stufen plus Hauptbosse) ist der Klassenbaum nach etwa 2–3 erfolgreichen Runs voll. Für eine längere Meta-Progression wären eigene, seltenere Meta-Punkte nötig. Das ist eine Zahlenentscheidung für den Nutzer.
- **Waffenstufen: entfallen vorerst (Nutzerentscheidung 28.11.).**
  - Die Karten „<Waffe> verbessern“ und die fünf Waffenstufen (25.11.) sind entfernt. Die Klassenwaffe bleibt auf ihrem Grundwert; Level-up und Truhe bieten nur noch aktive und passive Fähigkeiten an.
  - Ist der Build vollständig (sechs Plätze auf Stufe 9), erscheint die Karte „Build vollständig“; das Angebot ist nie leer.
  - **Geplant, nicht umgesetzt:** Der Waffenfortschritt wird neu gedacht (Idee des Nutzers: je Endboss ein Fund, der den Auto-Hit erweitert). Bis dahin zeigt die Waffe immer ihre erste Optikstufe (`weapon_visual_tier`).
  - Folge für das Balancing (nicht ausgeglichen): Der Waffe fehlen gegenüber dem 25.11. bis zu +40 % Schaden, +8 % Tempo und die Zusätze der Stufen 2 und 4.
- **Mechanische und visuelle Progression gehören zusammen:**
  - Jede mechanische Stufe hat eine erkennbare, aber verdiente visuelle Entsprechung.
  - Qualitative Veränderungen (neue Phasen, Projektiltypen, Verkettungen, Elemente, Ton) sind ebenso Progression wie Größe.
  - Regeln und Stufenbänder: [[Fähigkeiten, VFX & Audio]] Abschnitt 4.
- **Keine Zahlenänderungen ohne Auftrag.** Werte unten sind Designwerte vom 24.11., nicht ausbalanciert. Empfehlungen werden nur dokumentiert.

## Elementarsystem, Talentknoten und Fähigkeiten (Nutzerauftrag 28.11.2026)

Alle Teile hängen zusammen: Gegner zerfallen zu Elementarpartikeln → Partikel schalten Elementarversionen großer Talentknoten frei → große Knoten verändern die Auto-Hits → kleine Knoten stützen den Build → drei aktive Fähigkeiten und unterstützende Passiva ergänzen ihn. Neue Akte bringen neue Elemente, die bestehende Builds erweitern statt sie zu entwerten. Der Status je Punkt steht in [[Roadmap & Vertical Slice]] Abschnitt 6.

**DESIGN (beschlossen)**
- **Elementarpartikel ersetzen die Münzen vollständig.** Es gibt nur ein Pickup.
  - Jeder Partikel gibt Erfahrung wie bisher die Münze **und** zählt dauerhaft für sein Element (Nutzerentscheidung 28.11.; Grund: Die Münze war nie eine Währung, sondern die XP des Runs).
  - Die Elementarzähler sind **keine allgemeine Währung:** Sie schalten ausschließlich Elementarversionen großer Knoten und (seit 29.11.) Element-Spezialisierungen gelernter Zauber frei, nie kleine Knoten oder gewöhnliche Upgrades.
  - Zähler und freigeschaltete Versionen bleiben dauerhaft erhalten, auch nach Tod, Neustart und Aktwechsel.
- **Elemente:** Feuer, Eis, Blitz, Wind, Erde, Licht, Dunkelheit. Jedes hat eigene Farbe, Partikeloptik und Einsammelanimation ([[Fähigkeiten, VFX & Audio]] 6).
  - Je Akt ein bis drei dominante Elemente, andere selten; besondere Gegner und Bosse liefern gezielte Elemente. Neue Elemente kommen schrittweise, alle bleiben langfristig erreichbar.
- **Talentbaum mit zwei Knotengrößen** (Vorbild Path of Exile: viele kleine, wenige große; vorerst keine mittleren):
  - **Kleine Knoten:** normale passive Verbesserungen (Angriff, Leben, Verteidigung, Tempo, Sprung, Ausweichen). Kosten Talentpunkte.
  - **Große Knoten:** bedeutende Spezialisierungen, vor allem der Auto-Hits. **Ein** großer Knoten kann jede Elementarversion annehmen; es gibt keine getrennten Feuer-, Eis- oder Blitzknoten.
  - **Besitz und aktive Version sind getrennt:** Jede einmal mit Partikeln erworbene Version bleibt dauerhaft. Aktiv ist je Knoten genau eine; der Wechsel kostet nichts, wirkt sofort und löscht nichts.
- **Auto-Hits sind das Zentrum des Elementarsystems.** Eine Elementarversion ändert die Mechanik (Rhythmus, Tempo, Trefferverhalten, Reichweite, Ausbreitung, Kontrolle, Animation, Wirkung), nie nur Farbe oder Zahl. Ausgangspunkte (noch nicht endgültig):

  | Element | Archetyp |
  |---|---|
  | Feuer | langsam, schwer, hohe Einzeltreffer, Verbrennung, Explosionen |
  | Wind | schnell, Mehrfachtreffer, zusätzliche Trefferchancen, Durchdringung |
  | Eis | Kontrolle, Verlangsamung, Einfrieren |
  | Blitz | Kettenangriffe, Überspringen zwischen Gegnern |
  | Dunkelheit | Flüche, Lebensentzug, Ausbreitung |
  | Erde | schwere Einschläge, Taumeln, Flächenschaden |
  | Licht | Markierungen und Folgeeffekte |

  - **Keine redundanten Muster:** nicht überall „mehr Projektile“, keine gleichen Ketten in anderer Farbe, keine bedeutungslosen Multiplikatoren. Keine Kombination darf alle anderen überflüssig machen.
- **Drei aktive Fähigkeiten, automatisch ausgelöst** (Nutzerentscheidung 28.11. nach dem ersten Spieltest; „per Taste“ vom selben Tag ist zurückgenommen): weniger, mit klarem Zweck und spürbarer Wirkung. Feuerball und Kettenblitz bleiben als Grundlage erhalten.
  - **Pool und Plätze (Nutzerentscheidung 28.11., zweite Runde):** insgesamt 12 Fähigkeiten, **6 aktive und 6 passive**; im Run belegt man **3 aktive und 3 passive Plätze**. Die übrigen Zauber und die alten Werte-Passiva werden abgeschaltet, nicht gelöscht.
  - **Level-ups: weniger und größer** (Nutzerentscheidung 28.11.): Die XP-Kurve wird gestreckt, sodass der volle Build (3 × 9 + 3 × 9 Stufen plus 5 Waffenkarten = 59 Wahlen statt 113) weiter gegen Minute 30 fertig ist; Talentpunkte kommen dafür in kürzeren Stufenabständen.
  - Die gesamte Kampfkraft eines vergleichbaren Builds bleibt etwa auf dem bisherigen Niveau; nicht pauschal verdoppeln, sondern Abklingzeit, Trefferzahl, Fläche, Einzelziel und Einsatzhäufigkeit berücksichtigen.
- **Passive Fähigkeiten neu, auf Unterstützung und Überleben ausgerichtet:** Heilung (über Zeit, bedingt, nach Ereignissen), Schilde (absorbieren; zerbrechen mit Explosion oder Heilung), Kontrolle (verlangsamen, zurückstoßen), Begleiter.
  - **Begleiter** haben eine Identität und passen zum Biom (z. B. Hirschgeist im Wald, Fee anderswo); sie verursachen Schaden, verlangsamen, heilen oder schützen.
  - **Nichts davon darf das Spiel trivialisieren:** Abklingzeiten, begrenzte Mengen, bedingte Auslöser. Offensive Builds machen mehr Schaden und sind verwundbarer, defensive umgekehrt. Kontrolle und Begleiter umgehen keine Bossmechanik.
- **Sprung und Ausweichen im Talentbaum:** Weite, Kontrolle, Landung, Distanz, Erholung. Eine Rolle wird nicht unnatürlich gestreckt. Bewegungstalente hängen nicht an einem Zeitpunkt im Run.
- **Charaktermenü mit großen Elementarkugeln:** zeigt entdeckte Elemente, Partikelstand, freigeschaltete, aktive und noch erwerbbare Versionen; große Knoten sind hervorgehoben, der Elementwechsel ist sofort sichtbar. Eigene Gestaltung in der vorhandenen Oberfläche, keine kopierte fremde UI.

**IMPLEMENTED (28.11., Ist in [[Elemente]] und [[Talente]])**
- Elementarpartikel statt Münzen in allen drei Leveln, mit Erfahrung und dauerhaftem Bestand; Anzeige des Bestands im HUD; Bosse zerfallen in große Partikel.
- Sieben Elemente mit eigener Grafik; Versionen gibt es für Feuer, Eis und Blitz.
- Ein großer Knoten je Klasse (Waffenkern) mit erwerbbaren, dauerhaft besessenen und frei wechselbaren Elementarversionen.
- Drei Auto-Hit-Archetypen für alle Klassen: Glut (langsam, schwer, Entzünden, Explosion), Frost (Unterkühlen, Einfrieren, Zersplittern), Sturm (Überspringen auf zwei weitere Gegner).
- Bewegungstalente als kleine Knoten im allgemeinen Baum: „Weiter Sprung“ und „Gewandte Rolle“ (Sprungweite, Erholung, Ausweichdistanz); die Rolle wird nicht zeitlich gestreckt.
- Elementarkugeln im Charaktermenü: je Element eine große Kugel mit Bestand, Füllstand und dem Zustand der Version des Waffenkerns; der große Knoten leuchtet in der Farbe der aktiven Version, ein Wechsel ist sofort sichtbar.

- **Fähigkeiten (Ü7, Ist in [[Zauber & Passiva]]):** drei aktive Plätze, automatisch ausgelöst (Ziel: nächster Gegner, Feuerball: dichteste Gruppe); Pool Feuerball, Kettenblitz, Frostnova, Sternenfall, Gravitationsbrunnen, Sonnenurteil mit längeren Abklingzeiten und mehr Wirkung je Einsatz.
- **Passiva (Ü7):** Erneuerung (Heilung, bedingt schneller), Splitterschild (Schild, explodiert beim Zerbrechen), Lebensschild (Schild, heilt beim Zerbrechen), Frosthauch (Kontrolle), Hirschgeist und Lichtfee (Begleiter). Grenzen gegen Trivialisierung: kleine Schildmengen mit Aufladepause, Heilung in Abständen, Bosse werden nie eingefroren oder zurückgestoßen und nur schwach verlangsamt.
- **Level-ups:** 59 statt 113 Wahlen bei gleicher Erfahrung über die Zeit; jede Stufe bringt zusätzlich Stufenwachstum (+0,15 Power, +1,2 Leben, +0,3 % Waffentempo), das den Durchschnitt der alten Werte-Passiva ersetzt; Talentpunkte alle 2 Stufen.

**PLANNED (nicht umgesetzt)**
- Weitere große Knoten, Versionen für Wind, Erde, Licht und Dunkelheit, klassenspezifische Unterschiede der Kerne.
- Weitere Begleiter je Biom (z. B. Fee oder Geister anderer Gebiete), gezeichnete Begleiter-Grafik, eigene Klänge.
- Balancing aller neuen Werte mit Simulationen und Spieltests (Ü10).
- Dash oder Kurzteleport als große Bewegungs-Spezialisierung (optionale Idee, nicht geprüft).

**Vorschläge des Agenten (begründet, bis zur Bestätigung durch den Nutzer nicht „beschlossen“)**
- **Erste Auswahl für den Prototyp:** Feuer, Eis und Blitz mit vollständigen Elementarversionen (das Beispiel des Nutzers für Akt 1; zu allen dreien gibt es schon Mechaniken und Effekte: Brennen, Verlangsamen, Ketten). Wind, Erde, Licht und Dunkelheit sind als Daten mit Farbe und Partikeloptik angelegt, aber ohne Versionen.
- **Gewichtung je Level:** Wald Feuer und Blitz häufig, Eis selten; Sumpf Blitz und Eis; Aschenfrost Eis und Feuer. Ein Gegner hinterlässt genau einen Partikel in einem Element (ruhiges Bild, keine bunte Streuung).
- **Ein großer Knoten je Klasse zuerst** („Elementarkern“ der Startwaffe), erreichbar über den Klassenbaum; die bestehenden Knoten bleiben vorerst als kleine Knoten bzw. Altbestand.
- **Dash oder Kurzteleport statt Rolle** als große Bewegungs-Spezialisierung: optionale Idee des Nutzers, technisch und optisch zu prüfen.

**Offene Fragen**
- Kosten der Elementarversionen und Tempo der dauerhaften Progression (neue Designwerte, ungetestet).
- Zuordnung der Elemente zu künftigen Akten.

## Auto-Hit-Pfad, Zauber-Spezialisierung, Fundorte und Ziele (Nutzerauftrag 29.11.2026)

Auftrag: das Menü von Codex umsetzen (`FirstGame_ArtPack/ui/menu_style_tests_2026-11/KONZEPT.md`; die Bilder sind nur Beispiele). „Arkanes Wissen“ aus den Entwürfen ist ein Relikt der alten Passiva und entfällt; an seine Stelle tritt ein Talentpfad, der die Auto-Hits freischaltet. Umfang „alles jetzt, mit Platzhaltern“ (Nutzerentscheidung).

**DESIGN (beschlossen)**
- **Auto-Hit-Pfad (Nutzerentscheidung „Hit 1 frei, 2–4 kaufen“):** Jede Klasse beginnt mit dem ersten Glied ihrer Angriffskette. Glied 2, 3 und 4 sind drei kleine Knoten mit je 1 Talentpunkt, nacheinander. Erst mit Glied 4 öffnet sich der große Elementarknoten der Klasse; die Elementarversion verändert dann die ganze Kette.
  - Namen: Schwert „Zweiter Hieb“, „Dritter Hieb“, „Rundumhieb“; Magierin „Sternensichel“, „Glyphenkreis“, „Sternenorb“; Waldläufer „Dreierschuss“, „Fuenferfaecher“, „Pfeilhagel“. Große Knoten: Elementarklinge, Elementarstab, Elementarsehne.
  - Kleine Knoten, die ein Glied verstärken, setzen dieses Glied voraus (z. B. „Wellenfinale“ setzt „Dritter Hieb“ voraus).
- **Zauber-Spezialisierung:** Nur ein gelernter Zauber (in einem der sechs Plätze) kann ein Element annehmen. Ablauf: Zauber wählen, über einen Elementkristall fahren (Vorschau, Kosten, vorhandene Partikel), dann ausdrücklich bestätigen; Überfahren kauft nichts. Die Version wird einmal mit Partikeln ihres Elements gekauft, bleibt dauerhaft, je Zauber ist eine aktiv, der Wechsel ist kostenlos. Nicht gefundene Elemente bleiben farblose Kristalle mit Fragezeichen.
  - Damit schalten Elementarpartikel **große Knoten und Zauber-Spezialisierungen** frei, weiterhin nie kleine Knoten oder gewöhnliche Upgrades (ergänzt die Regel oben).
- **Fundorte und optionale Ziele je Run:** Bei jedem Run werden aus einem Startwert Fundorte gesetzt (Truhen, Ruinen, Elitewächter), die erst beim Näherkommen auf der Karte erscheinen. Der Nebel der Karte lichtet sich, wo der Spieler war. Zwei optionale Ziele je Run (aus Wächter, Truhe, Ruine, Gegnerzahl, Partikelzahl) geben bei Erfüllung einen Talentpunkt.
- **Weltkarte statt Reiter:** Tab öffnet und schließt die Karte (pausiert); Esc schließt sie auch. Sie zeigt Gelände, Nebel, gefundene Orte, das nächste Ziel des Weltverlaufs und die Laufstatistik.
- **Pausenmenü (Codex-Stil „helle Elfenbeinkarten im dunkelblauen Rahmen“):** Reiter Status, Ausrüstung, Zauber, Talente, Optionen in dieser Reihenfolge; die Aktionsknöpfe liegen in einer Leiste am unteren Rand. Status zeigt die Laufübersicht (Gesamtschaden mit Zauber- und Autoschaden, Monster, Zauberauslösungen, Auto-Hits, Heilung, Ziele) und keine Zauberlisten.
- **Talentfeld:** leere Orbs in vier Bereichen um den Helden (Kampf, Magie, Bewegung, Überleben); das Symbol erscheint erst bei Auswahl. Die Detailkarte zeigt Wirkung, Rang, fehlende Voraussetzungen und eine dauerhaft laufende Vorschau; darunter „Talentpunkte“ und „Kosten“. Ein großer Knoten öffnet einen Ring mit den gefundenen Elementen; der Kauf zeigt Partikel und Kosten des gewählten Elements.

**Platzhalterwerte (neu, ungetestet, kein Balancing)**
- Zauber-Spezialisierung 300 Partikel des Elements; Wirkung: Feuer Brennen 3 s mit 15 %, Eis Verlangsamen 2 s auf 60 % (Bosse 85 %), Blitz Überspringen 140 px mit 40 % und Schock 1,2 s.
- Fundorte: 2 Truhen, 1 Ruine (Erkunden 1,5 s im Radius 95, 8 Partikel), 1 Elitewächter (5-fache Lebenspunkte, 3 Begleiter); Abstand zum Start 700 px, untereinander 600 px; sichtbar ab 380 px, Nebel lichtet sich im Radius 520 px.
- Ziele: 2 je Run, je 1 Talentpunkt; Gegnerziel 400, Partikelziel 300.
- Der Start mit nur einem Glied der Kette ist schwächer als bisher; die drei Punkte bis Glied 4 fehlen anderen Knoten.

**IMPLEMENTED (29.11., Ist in [[Talente]], [[Zauber & Passiva]], [[Weltkarte & Laufziele]], [[UI, HUD & Menüs]])**
- Alles oben Genannte mit den Platzhalterwerten. Die Vorschau der Detailkarte ist im Spiel gezeichnet (kein Video). Fundorte und Ziele laufen in normalen Runs und im Testmodus „Run ab Minute X“, nicht in Review-Szenarien, isolierten Bosstests und Testkopien.

**Offene Fragen**
- Trägt ein Zauber nur eine Spezialisierung gleichzeitig (so umgesetzt) oder sammelt er mehrere wirksame Varianten?
- Eigene Vorschau-Animationen oder Videos je Talent; Ringplatz in der Ausrüstung (in den Entwürfen, im Spiel nicht vorhanden).
- Zahlen aller Platzhalter, Zahl und Art der Fundorte je Level, Belohnungen der Ruinen.

## Talentbäume und Ausrüstung (Stand 24.11.2026, Pflege laufend)

### Herkunft der Regeln (wichtig)

**Gefundene Vorgaben:** keine. Durchsucht wurden:
- alle Projekt- und QA-Dokumente
- die Git-Historie
- die 14 früheren Codex-Aufträge (`~/.codex/attachments`) und die Codex-Sitzungsprotokolle

Gesucht wurde nach Talentbaum, Skill Tree, Talentpunkten, Talenten, Freischaltungen, Meta-Progression und Ausrüstung. „Ausrüstung“ kam nur als Wort für die zwölf Zauberslots und in der Optik des Schwertkämpfers vor.

**Neu ergänzt** auf Basis des Auftrags vom 24.11.2026 und deines Wunsches „ohne Rüstung anfangen, Ausrüstung finden“:
- die gesamte technische Grundlage
- 33 Talente
- Punkteregeln
- das Ausrüstungssystem

Alle Zahlenwerte sind **neue, bewusst moderate Designwerte**. Sie sind nicht durch Simulationen ausbalanciert. Siehe „Offene Entscheidungen“.

### Architektur Talente (`scripts/talents/talents.gml`)

- **Daten:** `talent_definitions()` ist eine statische Liste. Jeder Eintrag hat:
  - `id` (eindeutig), `tree` (`general`, `Sword`, `Mage` oder `Ranger`), `name`, `icon` (Sprite-Name)
  - `col`/`row` für die Lage im 3×4-Raster, `max` als maximalen Rang
  - `req` als Voraussetzungen `[[id, Mindestrang], …]`
  - `fx` als `{Schlüssel: Wert pro Rang}`
  - `desc` mit Platzhaltern `{Schlüssel}`, die zur Anzeige mit dem tatsächlichen Wert gefüllt werden
- **Zustand pro Run:** `global.talent_ranks` (id → Rang), `talent_points`, `talent_spent`, `talent_earned`. Der Cache `talent_cache` summiert Rang × Wert aller Knoten aus dem Allgemein-Baum und dem Baum der aktuellen Klasse.
- **Regeln:**
  - `talent_block_reason(id)` liefert `""` oder einen lesbaren Grund: fremde Klasse, maximaler Rang, Voraussetzung fehlt, keine Punkte.
  - `talent_invest` prüft diese Regeln immer, auch wenn die Bots investieren.
- **Wirkung:** `talent_equipment_apply()` läuft am Ende von `apply_passives` jeden Frame. Es baut auf den neu berechneten Zauberwerten auf, damit sich nichts aufaddiert.
  - Klassenmechaniken stecken in `master_combat` (Schwert) und `class_weapons` (Stab, Bogen).
  - Rang 0 ist überall neutral.
- **Punkte:** `talent_config()`
  - `first_point_level=4`, `level_interval=4`: Punkte auf Stufe 4, 8, 12 usw.
  - `boss_points=1` je Hauptboss, `miniboss_points=0`
  - `persistent=true` (seit 25.11.): Ränge, Punkte und ausgegebene Punkte werden je Klasse in `firstgame_talents.ini` gespeichert und geladen.
    - `talent_persistent()` schaltet das nur für das Projekt „FirstGame“ ein; `global.talent_persist_override` erlaubt Tests.
    - `talent_respec()` erstattet alle Punkte (Taste R).
    - Nativ getestet (Suite `feature`).
- **Bots:** `talent_bot_invest()` verteilt Punkte deterministisch, erst im Klassenbaum, dann im Allgemein-Baum. Das nutzen nur die QA-Simulationen.

### Oberfläche

**Seit 29.11. (Menü von Codex):** Escape öffnet das Pausenmenü mit den Reitern Status, Ausrüstung, Zauber, Talente, Optionen; Taste **T** öffnet es direkt im Reiter Talente, Tab die Weltkarte. Das Spiel pausiert. Ablauf und Gestaltung: Abschnitt „Auto-Hit-Pfad, Zauber-Spezialisierung, Fundorte und Ziele“ oben und [[UI, HUD & Menüs]].
- **Knotenzustände:** gesperrt (dunkler Orb), verfügbar (Goldrand), investiert (Klassenfarbe), große Knoten größer und in der Farbe der aktiven Version.
- **Verbindungen** nur innerhalb eines Bereichs; Voraussetzungen aus anderen Bereichen nennt die Detailkarte („Braucht: …“).
- **Detailkarte:** Name, Wirkung, Rang x/max, fehlende Voraussetzungen, laufende Vorschau, Talentpunkte und Kosten; der Knopf nennt den Grund, wenn nicht gekauft werden kann.
- **HUD:**
  - „Talentpunkte: N [T]“ neben der Stufe
  - Einblendung „+1 Talentpunkt (Stufe 8) – [T]“

### Talentdefinitionen

Die Wirkung ist pro Rang angegeben.

#### Allgemein (alle Klassen)

| Talent | Rang | Wirkung | Voraussetzung |
|---|---|---|---|
| Zähigkeit | 3 | +6 max. Leben | – |
| Leichtfüßig | 3 | +3 % Bewegung | – |
| Sammlerblick | 2 | +12 px Sammelradius | – |
| Schutzhaut | 3 | +0,4 flache Rüstung | Zähigkeit 2 |
| Zweiter Atem | 3 | Ausweichrolle 0,1 s schneller bereit; Untergrenze 0,6 s | Leichtfüßig 2 |
| Konzentration | 3 | −2 % Zauber-Abklingzeit | Sammlerblick 1 |
| Lebenskraft | 2 | +0,15 Leben/s | Schutzhaut 1 |
| Glückstreffer | 3 | +2 % Krit-Chance | Konzentration 2 |
| **Überlebenswille** | 1 | einmal pro Run ein tödlicher Treffer → 1 Leben und 1,5 s unverwundbar | Lebenskraft 1, Zweiter Atem 2 |
| Weiter Sprung (28.11.) | 3 | +6 % Sprungweite; Erholung nach Landung und Rolle 8 % kürzer | Zweiter Atem 1 |
| Gewandte Rolle (28.11.) | 3 | +6 % Ausweichdistanz | Zweiter Atem 1 |

#### Schwertkämpfer

| Talent | Rang | Wirkung | Voraussetzung |
|---|---|---|---|
| Klingenschärfe | 3 | +6 % Schwertschaden | – |
| Weiter Schwung | 3 | +6 % Hiebreichweite | – |
| Kampfrhythmus | 3 | +4 % Angriffstempo | – |
| Wellenfinale | 2 | der 3. Hieb löst eine Druckwelle aus (Radius 95, 35 % Schaden) | Klingenschärfe 2 |
| Eiserne Haltung | 2 | +0,5 Rüstung | Weiter Schwung 1 |
| Sturmangriff | 2 | +20 % auf die nächste Kette innerhalb 1,5 s nach einer Ausweichrolle | Kampfrhythmus 2 |
| Blutrausch | 2 | ein Finale, das trifft, heilt 2 Leben | Wellenfinale 1 |
| **Klingensturm** | 1 | jede 4. Kette endet mit einem 360°-Rundumhieb | Wellenfinale 2, Sturmangriff 1 |

#### Zaubermeisterin

| Talent | Rang | Wirkung | Voraussetzung |
|---|---|---|---|
| Arkane Macht | 3 | +1 Power | – |
| Weite Glyphen | 3 | +5 % Wirkfläche | – |
| Arkaner Schild | 2 | −4 % erlittener Schaden (Gesamtgrenze 60 %) | – |
| Sternenkunde | 2 | Sternenorb (Kombo 4): +12 % Radius und Schaden | Arkane Macht 2 |
| Zauberfluss | 3 | −3 % Zauber-Abklingzeit | Weite Glyphen 1 |
| Bannkreis | 2 | Magiekreis (Kombo 3) verlangsamt 1,2 s um 30 % | Weite Glyphen 2 |
| Elementarfokus | 3 | +5 % Feuer-, Kälte- und Blitzbonus | Zauberfluss 2 |
| **Supernova** | 1 | Implosion zieht normale Gegner an, zweite Explosion mit 50 % Schaden | Sternenkunde 2, Elementarfokus 1 |

#### Waldläufer

| Talent | Rang | Wirkung | Voraussetzung |
|---|---|---|---|
| Scharfe Spitzen | 3 | +8 % Pfeilschaden | – |
| Schnelle Sehne | 3 | +4 % Angriffstempo | – |
| Falkenauge | 2 | +10 % Waffenreichweite | – |
| Breite Salve | 2 | 3er- und 5er-Salven: +1 Pfeil | Schnelle Sehne 2 |
| Jägerinstinkt | 3 | +3 % Bewegung | Falkenauge 1 |
| Dichter Hagel | 2 | Pfeilhagel: +1 Einschlagwelle | Scharfe Spitzen 2 |
| Präzision | 3 | +3 % Krit-Chance | Jägerinstinkt 1 |
| **Sturmköcher** | 1 | jeder Pfeilhagel feuert zusätzlich einen Fächer aus 7 Pfeilen | Breite Salve 1, Dichter Hagel 1 |

**Klassenidentität:**
- Schwert: Nahkampf, Bewegung (Sturmangriff) und kontrollierte Fläche (Druckwelle, Rundumhieb).
- Zaubermeisterin: langsame, wuchtige Kombos und große Effekte.
- Waldläufer: Tempo, Salven und Pfeilhagel.

Die 12er-Kombo des Waldläufers bleibt ohne Talente exakt: 1, 1, 3, 1, 1, 1, 1, 1, 5, 1, 1, Hagel.

### Ausrüstung (`scripts/equipment/equipment.gml`)

- **Start:** Jeder Run beginnt ohne Ausrüstung.
- **Slots:** Waffe, Kopf, Brust, Hände, Füße, Talisman.
- **Seltenheit:**

  | Seltenheit | Werte | Faktor |
  |---|---|---|
  | Gewöhnlich | 1 | ×1,00 |
  | Magisch | 2 | ×1,10 |
  | Selten | 3 | ×1,22 |
  | Episch | 4 | ×1,38 |

- **Werte je Slot:** Der erste ist fest.
  - Waffe: Waffenschaden %, Krit, Tempo, Power
  - Kopf: Rüstung, Leben, Abklingzeit, Regeneration
  - Brust: Rüstung, Leben, Schadensreduktion, Regeneration
  - Hände: Rüstung, Tempo, Krit, Power
  - Füße: Rüstung, Bewegung, Ausweich-Abklingzeit, Sammelradius
  - Talisman: Regeneration, Power, Fläche, Elementarbonus, Sammelradius, Leben
- **Gegenstandsstufe:** 1 + Spielminute / 2,5. Wert = (Basis + Stufe × Zuwachs) × Seltenheit × Zufall (0,88–1,12) aus einem eigenen deterministischen RNG.
- **Quellen:**
  - Hauptboss: 2 Gegenstände, einer mindestens selten (30 % episch)
  - Miniboss: 1 Gegenstand, mindestens magisch
  - normale Gegner: 0,3 % (75 % gewöhnlich, 20 % magisch, 5 % selten)
- **Aufnahme:**
  - Man läuft darüber (34 px). Ein leerer Slot wird angelegt. Ist der Fund **klar besser** als das Angelegte (höhere Seltenheit oder mindestens 20 % höhere Wertsumme), wird er direkt angelegt und das alte Teil kommt in den Rucksack. Ein gewöhnliches altes Teil wird bei vollem Rucksack verworfen. Alles andere geht in den Rucksack (8 Plätze). Ist der voll, bleibt der Gegenstand liegen und es erscheint ein Hinweis.
  - **Inventarbedienung (Soll, Auftrag 26.11., umgesetzt in `scripts/equipment_ui`):**
    - **Ziehen und Ablegen mit Linksklick:**
      - Inventar ↔ Ausrüstungsplatz und Tausch angelegter Gegenstände; der alte Gegenstand nimmt den frei gewordenen Rucksackplatz ein.
      - Verschieben zwischen Rucksackplätzen (Tausch).
      - Gültige Ziele werden dezent hervorgehoben; der gezogene Gegenstand folgt der Maus.
      - Ein einfacher Klick ohne Ziehen legt an bzw. legt in den Rucksack.
    - **Transaktionen:** Jede Aktion gelingt vollständig oder ändert nichts.
      - Während des Ziehens wird nichts verändert. Ungültige Ziele, Ablegen außerhalb, Rechtsklick oder Esc brechen ab.
      - Kein Verlust, keine Duplikation: Die Gesamtzahl der Gegenstände bleibt gleich (Feature-Suite).
      - Geprüft werden kompatible Plätze (`equipment_compatible_slots`, vorbereitet für Ringe und Nebenhand) sowie Anforderungen (`req_level`, `req_class`; vorbereitet, noch ohne Gegenstand).
    - **Rechtsklick:**
      - Auf einen angelegten Gegenstand: ablegen in einen freien Rucksackplatz. Bei vollem Rucksack wird die Aktion mit Hinweis abgelehnt; der Gegenstand wird nie gelöscht oder fallen gelassen.
      - Im Rucksack: wegwerfen (bestehende Funktion).
    - **Tooltip:** Name, Seltenheit, Platz, Gegenstandsstufe, Aussehen-Stufe, Anforderungen und alle Werte, immer aus den echten Gegenstandsdaten.
    - **Shift-Vergleich** (wie in World of Warcraft):
      - Beim Überfahren eines Rucksack-Gegenstands mit gehaltener Shift-Taste erscheint daneben der angelegte Gegenstand desselben Platzes.
      - Unterschiede sind farbig mit Differenz markiert; wegfallende Eigenschaften heißen „entfaellt“, neue „(neu)“.
      - Beide Tooltips überlappen sich nicht und bleiben im Bild.
      - Bei mehreren kompatiblen Plätzen zählt der erste belegte in der Reihenfolge von `equipment_compatible_slots`.
    - **Konsistenz:** Nach jeder Aktion `equipment_rebuild_cache` und `apply_passives`. Werte, Darstellung am Charakter und Tooltips kommen aus demselben Zustand.
- **Darstellung:**
  - Drops mit Lichtsäule in Rarity-Farbe, eigener Lichtquelle und Punkt auf der Minimap
  - Ausrüstung im Reiter „Ausrüstung“ des Pausemenüs. Die HUD-Leiste mit den sechs Plätzen ist seit 28.11. entfernt (Nutzerauftrag).
- **Sichtbarkeit am Charakter (seit 24.11.2026):**
  - Ausrüstung ändert das Aussehen der Figur nicht, seit 29.11. auch die Waffe nicht (sie gehört zur Zeichnung der neuen Figuren); alle Teile wirken über ihre Werte ([[Visuelles Leitbild & Animation]] 5.5a).
  - Der Talisman ist nicht sichtbar.
  - Details und Grenzen: [[Charaktergrafik]].

### Tests

`python tests/tools/run_native_harness.py feature` prüft nativ für alle drei Klassen:
- Startzustand
- Punktevergabe auf Stufe 3, 4, 5 und 8 sowie für Haupt- und Miniboss
- fremde Klasse gesperrt, Voraussetzungen, maximaler Rang
- Wirkungen auf Leben, Tempo und Power
- Klassenmechaniken: Druckwelle, Sternradius, 3→5- und 5→7-Salven
- Überlebenswille
- Anlegen, Rucksack, Tausch, Waffenmultiplikator
- Boss- und Miniboss-Drops, Aufnahme durch Darüberlaufen
- Charakterbildschirm per T, Mausklick und Esc
- Partikel

### Offene Entscheidungen
1. **Punktevergabe:** dauerhafte Talente entschieden (25.11.). Offen ist nur das Tempo der Meta-Progression (siehe Balancing-Hinweis oben).
2. **Respec:** umgesetzt (Taste R, volle Erstattung).
3. **Zahlenwerte von Talenten und Gegenständen:** Sie brauchen menschliche Spieltests und gezielte Simulationen.
4. **Ausrüstungsoptik am Charakter:** seit 24.11. umgesetzt (prozedural abgeleitet). Offen sind die künstlerische Feinabnahme und handgezeichnete Varianten.
5. **Weitere Talentquellen:** Ob es zusätzliche Quellen geben soll, etwa Truhen, ist offen.
