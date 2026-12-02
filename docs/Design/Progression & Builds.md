---
tags: [design, verbindlich, progression, talente, ausruestung]
updated: 2026-12-02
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
  - **Die ersten sechs kommen schnell** (Nutzerauftrag 01.12.2026 nach dem ersten eigenen Spielen: „der Anfang ist langweilig“, Vorbild Vampire Survivors): zusammen 111 statt 275 Partikel, je zwei neue Fähigkeiten und ein Upgrade im Angebot. Danach geht die Kurve über sechs Stufen in die gewohnte über. Bots: Stufe 9–12 bei Minute 2 (vorher kam die sechste Stufe um Minute 4–5). Erste Werte (`progression_config`).
  - Eine neue Fähigkeit soll man einige Sekunden erleben, bevor die nächste Wahl kommt (Ist: mindestens 6 s Abstand).
  - Danach dauern Level-ups zunehmend länger.
  - Keine automatische Heilung beim Level-up.
  - Die XP-Kurve zielt auf vollständige Builds gegen Ende eines erfolgreichen 30-Minuten-Runs (Aufträge 22.11.).
- **Fundstücke im Lauf (Nutzerauftrag 01.12.2026, erste Werte):** Heiltrank (ein Viertel des Lebens), Bombe (normale Gegner im Bild fallen, Eliten verlieren ein Viertel) und Magnet fallen selten von normalen Gegnern; eine Elite lässt immer etwas fallen, höchstens einmal je Minute eine Truhe (freie Wahl wie ein Level-up). Trank und Bombe haben eine Platzhalter-Grafik bis zum Entwurf des Nutzers.
- **Schwierigkeit steigt kontinuierlich.** Es soll nicht passieren, dass:
  - die ersten 15 Minuten trivial sind;
  - die Schwierigkeit plötzlich sprunghaft steigt;
  - der Spieler nach einigen Upgrades unbesiegbar ist;
  - Bosse unabhängig vom Build in Sekunden sterben (Auftrag 23.11.).
- **Fortschritt zwischen Runs (Nutzerentscheidung 25.11.: „beides“):**
  - Runs bleiben 30 Minuten.
  - Talentränge bleiben **je Klasse** zwischen den Runs erhalten. Die Talentpunkte kommen seit 30.11. aus der Erfahrung des Spielstands und gelten für alle Klassen (Abschnitt „Gesamtplan“; vorher Punkte je Klasse aus den Läufen).
  - **[R]** im Talentbildschirm des Titelmenüs setzt alle Talente der Klasse zurück und erstattet die Punkte (vorher im Charakterbildschirm des Laufs; dort ist der Baum seit 30.11. nur eine Übersicht).
  - Gilt nur im echten Spiel; umbenannte Test- und Simulationsbuilds bleiben pro Run, damit Tests und Bot-Statistiken reproduzierbar sind.
  - **Kampagne (Nutzerentscheidung 30.11.2026, umgesetzt am selben Tag):** Auch die Ausrüstung bleibt dauerhaft, je Spielstand und Klasse ([[Ausrüstung]]). Fähigkeiten werden weiter in jedem Lauf neu gewählt (Lesart des Agenten: Der Nutzer nennt als Mitgenommenes nur Talentpunkte und Ausrüstung).
  - **Talentbaum für drei Akte (30.11., erste Fassung umgesetzt, [[Talente]]):** Der Baum wächst mit den Akten. Kleine Knoten werden wie gewohnt weitergeführt; die großen Knoten mit den Auto-Hit-Stufen sind die großen Stärkesprünge. Der Agent legt dafür zunächst allgemeine Platzhalter-Knoten an, die endgültigen entwirft der Nutzer. Präzisiert am Abend: deutlich größer, nie ganz skillbar; die Größe folgt aus den Punkten über neun Level (Abschnitt „Gesamtplan“).
  - ~~**Offen (30.11.):** Sollen auch die Punkte aus Levelaufstiegen bleiben?~~ **Beantwortet am Abend:** Alle gesammelten Elementarpartikel werden am Lauf-Ende gutgeschrieben, auch bei Tod oder Abbruch; die Talentpunkte entstehen aus dieser Erfahrung (Abschnitt „Gesamtplan“).
  - ~~**Balancing-Hinweis:** Klassenbaum nach 2–3 Runs voll, eigene Meta-Punkte nötig.~~ Erledigt durch den Gesamtplan vom 30.11.: Baum deutlich größer, Punkte aus der Erfahrung des Spielstands, in Akt 1 Level 1 nur wenige.
- **Waffenstufen: entfallen vorerst (Nutzerentscheidung 28.11.).**
  - Die Karten „<Waffe> verbessern“ und die fünf Waffenstufen (25.11.) sind entfernt. Die Klassenwaffe bleibt auf ihrem Grundwert; Level-up und Truhe bieten nur noch aktive und passive Fähigkeiten an.
  - Ist der Build vollständig (sechs Plätze auf Stufe 9), erscheint die Karte „Build vollständig“; das Angebot ist nie leer.
  - **Geplant, nicht umgesetzt:** Der Waffenfortschritt wird neu gedacht: je Endboss ein Fund, der den Auto-Hit erweitert (Idee des Nutzers, bestätigt 30.11.). Bis dahin zeigt die Waffe immer ihre erste Optikstufe (`weapon_visual_tier`).
  - Folge für das Balancing (nicht ausgeglichen): Der Waffe fehlen gegenüber dem 25.11. bis zu +40 % Schaden, +8 % Tempo und die Zusätze der Stufen 2 und 4.
- **Mechanische und visuelle Progression gehören zusammen:**
  - Jede mechanische Stufe hat eine erkennbare, aber verdiente visuelle Entsprechung.
  - Qualitative Veränderungen (neue Phasen, Projektiltypen, Verkettungen, Elemente, Ton) sind ebenso Progression wie Größe.
  - Regeln und Stufenbänder: [[Fähigkeiten, VFX & Audio]] Abschnitt 4.
- **Keine Zahlenänderungen ohne Auftrag.** Werte unten sind Designwerte vom 24.11., nicht ausbalanciert. Empfehlungen werden nur dokumentiert.

## Gesamtplan des Nutzers (30.11.2026 abends, Soll; Stand der Umsetzung: Roadmap K2–K11)
Antworten auf die Fragen zum Gesamtplan ([[Roadmap & Vertical Slice]], „Offene Fragen“). Zahlen sind Zielwerte für das Balancing, keine Designwerte im Code. Umsetzung und Reihenfolge: Roadmap, Schritte K2–K12.

**Lauf und Kampagne**
- Drei Akte mit je drei Leveln zu 30 Minuten; passt die Kurve, können später Akt 4 und 5 folgen. Die Themen von Level 2 und 3 entstehen mit der Geschichte; zum Testen sind sie Kopien des Walds mit eigener Skalierung.
- Einige Versuche je Level sind gewollt, langweilig darf es nicht werden. Spieldauer und Versuchszahl genau: offen. Beobachtung des Nutzers: Der Weg bis zu den Bossen wirkt eventuell etwas lang.
- Jeder Lauf soll sich wie ein Roguelike neu anfühlen (zufällige Angebote, neues Spielgefühl). Heute prägen die Angebote einen Lauf noch zu wenig, und drei Plätze geben wenig Abwechslung (Lesart des Agenten); das gehört zur Überarbeitung der Fähigkeiten durch den Nutzer.
- **Stufe im Lauf:** In Akt 1, Level 1 erreicht ein Lauf bis Minute 30 etwa Stufe 60–90 (heute rund 50). Einzelne Läufe dürfen durch Glück, gute Wahl oder starke Ausrüstung deutlich höher skalieren. Präzisiert „Level-ups weniger und größer“ vom 28.11.
- **Schadensanteil:** Auto-Hits bleiben interessant, machen aber nur etwa 30–40 % des Schadens; den Großteil machen die Zauber (Messung 30.11.: 57–81 % Auto-Hits, `QA/data/career-2026-11-30/`). Die Zauber sind das Besondere jedes Laufs (Roguelike). Auto-Hits werden über große Knoten und Ausrüstung trotzdem stärker; weil die Gegner späterer Level mehr Leben haben, bleibt ihr Anteil dabei bei 30–40 %.
- **Schwierigkeit je Level:** spürbar schwerer; Talente und Ausrüstung aus den Läufen davor gleichen das großteils aus. Über alle Level entsteht eine Kurve, in der man stetig stärker wird, ohne am Anfang übermächtig zu sein.
- **Mehr Plätze oder mehr Auswahl** gegen zu wenig Abwechslung: vielleicht später, nicht jetzt.
- **Haki-Stufe auf Rang 9 (Nutzerauftrag 01.12.2026; ersetzt die Karte „Erwachen“ des vollständigen Builds vom 30.11.):** Jede Fähigkeit ist auf Rang 9 sofort in ihrer Haki-Stufe: aktive ×1,5 Schaden, passive wie drei weitere Stufen, dasselbe rote Zeichen auf Symbol und Treffern. Ein vollständiger Build bringt danach nur Stufen ohne Wahl. Der große Sprung liegt auf Rang 6 (Abschnitt „Großer Sprung auf Rang 6“).

**Fortschritt zwischen den Läufen**
- Elementarpartikel sind Erfahrung im Lauf und zugleich die Währung des Spielstands. Gutgeschrieben wird erst am Ende des Laufs. Sieg, Tod und Abbruch (Menü oder Alt+F4, etwa in Minute 15) zählen gleich: Alles Gesammelte kommt an, nichts ist umsonst.
- **Abschlussszene** (Vorbild Vampire Survivors): Die gesammelten Partikel fliegen sichtbar in die Kristalle der Elemente, die sich füllen. Daraus wird Erfahrung des Spielstands; je Stufe des Spielstands gibt es einen Talentpunkt.
- Akt 1, Level 1 bringt nur wenige Talentpunkte.
- Talente verteilt man zwischen den Läufen im Titelmenü und nach einem verlorenen Leben im Pausemenü (seit 01.12.). Sonst zeigt der Reiter Talente im Lauf den Baum nur als Übersicht.
- Abbruch (Alt+F4 oder zurück ins Titelmenü) zählt wie ein Tod: Alles Gesammelte wird mitgenommen.
- **Drei Leben je Lauf (Nutzerauftrag 01.12.2026, Antworten auf die Rückfragen am selben Abend):** Ein tödlicher Treffer mit einem Leben übrig beendet den Lauf nicht. Partikel, Erfahrung und Talentpunkte werden sofort gutgeschrieben, die Pause öffnet sich auf dem Reiter Talente und man darf dort verteilen. Mit „Weiter“ steht die Figur an derselben Stelle auf: volles Leben, 3 s Schutz, nahe normale Gegner verschwinden ohne Beute, Geschosse und Bossgefahren enden. Ein Boss behält sein Leben nicht, er beginnt seinen Kampf mit vollem Leben in Phase 1. Der dritte Tod beendet den Lauf; Spiel schließen zählt wie Abbruch. Drei Herzen über der Stufe zeigen die Leben.

**Talentbaum**
- Deutlich größer als heute, in der Komplexität wie Path of Exile 2: Man skillt nie den ganzen Baum. **Die Größe wird abgeleitet, nicht gesetzt** (Nutzer 30.11.: „zehnmal“ war nur ein Bild für „größer“): Maß ist, wie viele Talentpunkte ein Spielstand über drei Akte und neun Level bei der gewollten Spieldauer und Versuchszahl etwa verdient; der Baum bietet spürbar mehr Knoten, als diese Punkte kaufen. Zuerst für drei Akte, erweiterbar für Akt 4 und 5. Grundlage für den Zuschnitt sind die Bot-Messungen (Punkte je Lauf, Kaufreihenfolge).
- **Aufbau (Nutzer 30.11., stark nach Path of Exile 2):**
  - **Kleine Knoten** geben nur Werte (mehr Leben, mehr Angriffskraft …). Wege verzweigen sich und zwingen zur Wahl, z. B. links Angriffstempo, rechts Schaden.
  - **Mittlere Knoten** bringen besondere Fähigkeiten (eigene Mechanik, etwa einmal je Lauf einen tödlichen Treffer überleben).
  - **Große Knoten** sind immer Auto-Hit-basiert: neue Hit-Stufen und -Formen. Es gibt keine dritte Art großer Knoten. Je Akt kommen weitere große Knoten dazu (Zahl offen, Maßstab Path of Exile und die Skalierung über alle Level).
  - **Elemente** verstärken alles: Mit genug Elementarpartikeln skillt man z. B. die Feuerversion einer Attacke, die sie weiter stärkt.

**Ausrüstung**
- Seltenheiten wie in Path of Exile: Weiß (gewöhnlich), Blau, Gelb, Legendär (ersetzt Gewöhnlich, Magisch, Selten, Episch). Am Anfang fast nur Weiß, höhere Seltenheit erst in späteren Leveln.
- Gegenstände werden viel seltener, dafür stärker und spürbar. Ein guter Fund ist die sofortige Belohnung im Lauf (Talente kommen erst am Ende): Eine bessere Waffe zeigt sich sofort am Auto-Hit (z. B. 16 statt 10 Schaden).
- Ausrüstung bleibt im Spielstand (30.11. morgens). Waffenfortschritt: ein Fund je Endboss.
- Eine vollständig erkundete Karte gibt nichts.

**Elemente:** je Akt drei Elemente, je Level höchstens zwei. Kosten der Elementarversionen entstehen aus dem Balancing.

**Klassen:** Alle kommen etwa gleich schnell durch; einzelne Level oder Bosse dürfen eine Klasse bevorzugen (z. B. schwerer für Nahkampf). Jede Klasse hat eigene Grundwerte ([[Klassen]]).

**Spielstände:** automatisches Speichern wie in modernen Spielen, ohne Speichern-Knopf; auch Alt+F4 verliert nichts. Mehrere Spielstände (1, 2, 3), damit der Nutzer selbst testen kann.

**Kollisionen mit älteren Festlegungen (vom Agenten gemeldet)**
1. **Entschieden (Nutzer 30.11.):** Talente nur im Titelmenü; der Reiter Talente im Lauf ist eine Übersicht ohne Skillen.
2. **Entschieden (Nutzer 30.11.):** Kein Widerspruch: Große Knoten bringen weiter neue Auto-Hit-Stufen; die Auto-Hits machen trotzdem nur 30–40 % des Schadens.
3. Entschieden: Auto-Hits laufen im Sprung nicht mehr weiter ([[Kampf & Begegnungen]] 2, [[Klassen]] 2).
4. Entschieden: Die Seltenheiten heißen wie oben; ~~heute fallen Gegenstände ab Minute 0 häufig (normale Gegner 0,3 %), das wird seltener.~~ Umgesetzt 30.11.: normale Gegner 0,06 %, Seltenheit nach Level (Abschnitt „Ausrüstung“).

## Elementarsystem, Talentknoten und Fähigkeiten (Nutzerauftrag 28.11.2026)

Alle Teile hängen zusammen: Gegner zerfallen zu Elementarpartikeln → Partikel schalten Elementarversionen großer Talentknoten frei → große Knoten verändern die Auto-Hits → kleine Knoten stützen den Build → drei aktive Fähigkeiten und unterstützende Passiva ergänzen ihn. Neue Akte bringen neue Elemente, die bestehende Builds erweitern statt sie zu entwerten. Der Status je Punkt steht in [[Roadmap & Vertical Slice]] Abschnitt 6.

**DESIGN (beschlossen)**
- **Elementarpartikel ersetzen die Münzen vollständig.** Es gibt nur ein Pickup.
  - Jeder Partikel gibt Erfahrung wie bisher die Münze **und** zählt dauerhaft für sein Element (Nutzerentscheidung 28.11.; Grund: Die Münze war nie eine Währung, sondern die XP des Runs).
  - Die Elementarzähler sind **keine allgemeine Währung:** Sie schalten ausschließlich Elementarversionen großer Knoten frei, nie kleine Knoten, Zauber oder gewöhnliche Upgrades.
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
- **Level-ups:** 59 statt 113 Wahlen bei gleicher Erfahrung über die Zeit; jede Stufe bringt zusätzlich Stufenwachstum (+0,15 Power, +1,2 Leben, +0,3 % Waffentempo), das den Durchschnitt der alten Werte-Passiva ersetzt; ~~Talentpunkte alle 2 Stufen~~ (seit 30.11. aus dem Spielstand).
- **Seit 01.12. (K4, Ziel des Nutzers Stufe 60–90 bis Minute 30 in Akt 1 Level 1):** Die Stufen kosten 45 % (erste Werte, Bot-Messung `QA/data/balance-2026-12-01/`). Ist der Build voll und alles erwacht (etwa ab Minute 25 bei Kontostufe 7), gehen die Stufen ohne Wahl weiter und bringen nur das Stufenwachstum.

**PLANNED (nicht umgesetzt)**
- Weitere große Knoten, Versionen für Wind, Erde, Licht und Dunkelheit, klassenspezifische Unterschiede der Kerne.
- Weitere Begleiter je Biom (z. B. Fee oder Geister anderer Gebiete), gezeichnete Begleiter-Grafik, eigene Klänge.
- Balancing aller neuen Werte mit Simulationen und Spieltests (Ü10).
- Dash oder Kurzteleport als große Bewegungs-Spezialisierung (optionale Idee, nicht geprüft).

**Vorschläge des Agenten (begründet, bis zur Bestätigung durch den Nutzer nicht „beschlossen“)**
- **Erste Auswahl für den Prototyp:** Feuer, Eis und Blitz mit vollständigen Elementarversionen (das Beispiel des Nutzers für Akt 1; zu allen dreien gibt es schon Mechaniken und Effekte: Brennen, Verlangsamen, Ketten). Wind, Erde, Licht und Dunkelheit sind als Daten mit Farbe und Partikeloptik angelegt, aber ohne Versionen.
- ~~**Gewichtung je Level:** Wald Feuer und Blitz häufig, Eis selten; Sumpf Blitz und Eis; Aschenfrost Eis und Feuer.~~ Ersetzt am 30.11. durch die Elemente der Kampagne (je Akt drei, je Level höchstens zwei; [[Elemente]]). Ein Gegner hinterlässt genau einen Partikel in einem Element (ruhiges Bild, keine bunte Streuung).
- **Ein großer Knoten je Klasse zuerst** („Elementarkern“ der Startwaffe), erreichbar über den Klassenbaum; die bestehenden Knoten bleiben vorerst als kleine Knoten bzw. Altbestand.
- **Dash oder Kurzteleport statt Rolle** als große Bewegungs-Spezialisierung: optionale Idee des Nutzers, technisch und optisch zu prüfen.

**Offene Fragen**
- Kosten der Elementarversionen und Tempo der dauerhaften Progression (neue Designwerte, ungetestet).
- Zuordnung der Elemente zu künftigen Akten.

## Große Knoten, Auto-Hits 1–6, Fundorte und Ziele (Nutzeraufträge 29.11.2026)

Zwei Aufträge am selben Tag. Der erste setzte das Menü von Codex um (`FirstGame_ArtPack/ui/menu_style_tests_2026-11/KONZEPT.md`; die Bilder sind nur Beispiele). Der zweite, nach dem Spieltest des Nutzers, ersetzt Teile davon; ersetzt sind der Talentpfad „Hit 1 frei, 2–4 kaufen“ mit kleinen Knoten und die Zauber-Spezialisierung ([[DECISIONS]]).

**DESIGN (beschlossen)**
- **Zwei Knotengrößen mit getrennten Aufgaben:**
  - **Kleine Knoten** sind nur Werte: Leben, Rüstung, Regeneration, Tempo, Sammelradius, Abklingzeit, Krit, Sprung, Rolle, Waffenschaden, Reichweite, Angriffstempo. Keine Mechanik, keine Vorschau.
  - **Große Knoten** verändern den Auto-Hit und sind die einzigen Knoten, die ein Element annehmen. Nur sie haben eine laufende Vorschau. Sie kosten Talentpunkte wie jeder Knoten.
- **Auto-Hits 1 bis 6:** Jede Klasse beginnt mit einem Hit.
  - **Erster großer Knoten** (2 Ränge, je 1 Punkt, etwa mit dem dritten Talentpunkt erreichbar): jeder Rang gibt einen weiteren Hit (2, dann 3).
  - **Zweiter großer Knoten** (1 Punkt, etwa mit dem achten Talentpunkt erreichbar): Hits 4, 5 und 6. Die Folge läuft einmal 1–6 und wiederholt dann 4-5-6, solange man keinen Schaden nimmt. **Schaden unterbricht:** Die Folge beginnt wieder bei 1.
  - Ohne den zweiten Knoten setzt Schaden die Folge nicht zurück.
- **Elemente nur an großen Knoten:** Jeder große Knoten trägt seine eigene Elementarversion; sie wirkt auf die Hits dieses Knotens (erster Knoten 1–3, zweiter 4–6). Kauf mit Partikeln, Besitz dauerhaft, eine aktiv, Wechsel kostenlos (wie am 28.11.). Ein Knoten ohne Rang wirkt nicht, auch wenn seine Version schon gekauft ist.
- **Zauber tragen keine Elemente** (Nutzerentscheidung nach dem Spieltest). Die Zauber-Spezialisierung vom Vormittag ist entfernt.
- **Fundorte und optionale Ziele je Run, Weltkarte auf Tab, Pausenmenü mit fünf Reitern:** wie am Vormittag umgesetzt ([[Weltkarte & Laufziele]], [[UI, HUD & Menüs]]). Ruinen stehen als Kulisse aus dem Baukasten des Levels (`poi_kit`), damit jedes Level sie mit eigenen Teilen bekommt.
- **Ring** als siebter Ausrüstungsplatz.
- **Testhilfen im Reiter Optionen:** unverwundbar, jeder Treffer tötet, Talentpunkte geben (+10, +100) und wieder zurücknehmen. Nur für die laufende Sitzung, nie gespeichert; im HUD steht ein Hinweis, solange eine an ist.

**Die sechs Hits je Klasse (Namen im Spiel)**

| Klasse | 1 | 2 | 3 | 4 | 5 | 6 |
|---|---|---|---|---|---|---|
| Schwertmeister | Hieb | Rückhieb | Schwerer Hieb | Rundumhieb | Wellenhieb | Sturmfinale |
| Arkanistin | Sternenbolzen | Sternensichel | Glyphenkreis | Sternenorb | Sternenfächer | Supernova |
| Waldläufer | Pfeil | Dreierschuss | Fünferfächer | Pfeilhagel | Siebenerfächer | Sturmhagel |
| Samurai | Schnitt | Stich | Fächer | Doppelschnitt | Durchstoß | Fächersturm |

Große Knoten: Klingenfolge / Klingensturm, Sternenfolge / Sternensturm, Pfeilfolge / Pfeilsturm, Schwertfolge / Klingentanz. Voraussetzungen: erster Knoten 2 Ränge des Schadensknotens der Klasse; zweiter Knoten der erste Knoten voll und 3 Ränge des Tempo- bzw. Flächenknotens.

**Platzhalterwerte (neu, ungetestet, kein Balancing)**
- Hits 4–6: Schwert Rundumhieb ×1,5, Wellenhieb ×1,3 mit Welle 60 %, Sturmfinale ×1,4 mit Welle 80 %; Arkanistin Fächer 3 × 90 %, Supernova Radius 190; Waldläufer Pfeile im Dreier 75 %, sonst 65 % je Pfeil, Sturmhagel 7 Wellen; Samurai Doppelschnitt ×1,5, Durchstoß ×1,5 mit 1,5-facher Länge, Fächersturm ×1,4 mit Welle 70 %.
- Der Waldläufer feuert in der neuen Folge öfter Salven als in der alten Zwölferfolge; die Schleife 4-5-6 ist bei allen Klassen deutlich stärker als die Folge 1–3.
- Samurai: Grundwerte der Schwertklasse, Reichweite 136 statt 116, Kette Schnitt 0,5 / Stich 0,7 / Fächer 0,8.
- Ring: Wertepool Krit, Angriffstempo, Abklingzeit, Elementarbonus, Power, Bewegungstempo.
- Fundorte und Ziele: ~~2 Truhen, 1 Ruine, 1 Elitewächter~~ seit 01.12. zwölf Orte je Lauf (Nutzer: „auf der ganzen Map etwas zu erkunden … schlag eine Zahl vor“), je einer in 4 × 3 Bereichen der Karte: 2 Truhen, 2 Ruinen, 2 Elitewächter, 2 Altäre auf Lichtungen (Segen 60 s: Angriffs- und Lauftempo), 1 Quelle (volles Leben und ein Magnet), 1 Schrein der Elemente (16 Partikel eines Elements), 2 Vorratslager (Trank und Bombe). Die Arten sind Vorlagen für weitere Karten; Bilder sind Platzhalter aus dem Baukasten. 2 Ziele mit je 600 Erfahrung des Spielstands, neu auch „Erkunde vier Orte“.
- **Wald dünner (01.12., Nutzer: „teilweise zu viel Bäume auf einmal“):** je Quadrat von 224 px bleiben höchstens zwei Bäume; um die neuen Orte entsteht eine Lichtung.

**IMPLEMENTED (29.11., Ist in [[Talente]], [[Klassen & Startwaffen]], [[Ausrüstung]], [[Weltkarte & Laufziele]], [[UI, HUD & Menüs]])**
- Alles oben Genannte. Die Vorschau großer Knoten ist im Spiel gezeichnet (kein Video). Fundorte und Ziele laufen in normalen Runs und im Testmodus „Run ab Minute X“, nicht in Review-Szenarien, isolierten Bosstests und Testkopien.

**Offene Fragen**
- Zahlen aller Platzhalter; Ausgleich für den schwächeren Start mit einem Hit (Nutzer 29.11.: vorerst so lassen).
- Dritte Art großer Knoten (z. B. Überlebenswille, bis 29.11. ein kleiner Knoten mit eigener Mechanik) und weitere große Knoten je Klasse.
- Eigene Vorschau-Animationen je großem Knoten.

## Großer Sprung auf Rang 6 (Nutzerauftrag 01.12.2026), Talentbedienung, Partikelwolken (29.11.2026)
- **Rang 6 bringt den ganzen großen Sprung** (ersetzt das Wachstum über die Ränge 7–9 vom 29.11.; Katalogfeld `final`; Nutzer: „jede Attacke ab Stufe 6 nochmal einen deutlichen Upgrade … halbe Map, man muss nicht alles one-shotten, aber spürbar“; erste Werte des Agenten):
  - Feuerball: fliegt durch normale Gegner, trifft jeden einmal und explodiert am anvisierten Punkt viel größer (×2,6, etwa 240 px Radius).
  - Kettenblitz: etwa 30 Ziele, doppelte Sprungweite, Schaden ×1,5, an jedem Ziel ein Flächentreffer von 70 px (60 % Schaden, nur normale Gegner).
  - Frostnova ×1,6 (etwa das halbe Bild), Gravitationsbrunnen ×2, Sonnenurteil ×1,8.
  - Sternenfall: zehn Splitter mehr, die auf die Gegner im ganzen Bild fallen.
  - Ränge 7–8 steigern die Werte wie bisher, Rang 9 ist die Haki-Stufe. Ab Rang 6 zeigen die Effekte ihre stärkste Stufe. Erfahrung und Skalierung passt der Nutzer nach eigenem Testen an.
- **Bosse (Nutzerantwort 01.12.: „Bosse normal“):** Ein Wirken schadet einem Boss so viel wie ohne den großen Sprung (`spell_boss_factor` teilt Schadensfaktor und Zusatztreffer wieder heraus). Die Haki-Stufe (×1,5) gilt wie bisher auch gegen Bosse.
- **Talentbedienung:** Linksklick auf einen erlernbaren Knoten lernt sofort, Rechtsklick auf einen erlernten nimmt einen Rang zurück und erstattet den Punkt. Ein Rang geht nur, wenn kein erlernter Knoten ihn braucht. Keine Schaltfläche.
- **Elementwahl:** nur an den großen Knoten und erst, wenn alle ihre Ränge erlernt sind (ersetzt „ab dem ersten Rang“ vom 29.11. vormittags). Ein weiterer Klick öffnet den Ring; unbekannte Elemente sind ein neutraler Fragezeichen-Kristall; der Preis nennt die Partikelart; ein neues Element braucht einen zweiten Klick zur Bestätigung.
- **Vorschau:** zeigt die echte Fähigkeit mit Figur, Zeitleiste und Effektfunktionen des Spiels, nie Ersatzgrafik.
- **Elementarpartikel:** kleine Wolken aus Leuchtpunkten, keine Symbole. Wolken desselben Elements, die dicht beieinander liegen, verschmelzen (Erfahrung und Zählung addieren sich). Im Sammelradius strömen erst einzelne Punkte, dann alle zum Spieler.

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

**Seit 29.11. (Menü von Codex):** Escape öffnet das Pausenmenü mit den Reitern Status, Ausrüstung, Zauber, Talente, Optionen; Taste **T** öffnet es direkt im Reiter Talente, Tab die Weltkarte. Das Spiel pausiert. Ablauf und Gestaltung: Abschnitt „Große Knoten, Auto-Hits 1–6, Fundorte und Ziele“ oben und [[UI, HUD & Menüs]].
- **Knotenzustände:** gesperrt (dunkler Orb), verfügbar (Goldrand), investiert (Klassenfarbe). Große Knoten sind doppelt so groß, tragen einen zweiten Ring, ihre Ränge und die Aufschrift „Hit 2-3“ bzw. „Hit 4-6“ und leuchten in der Farbe der aktiven Version.
- **Verbindungen** nur innerhalb eines Bereichs; Voraussetzungen aus anderen Bereichen nennt die Detailkarte („Braucht: …“).
- **Detailkarte:** Name, Wirkung jetzt und im nächsten Rang, fehlende Voraussetzungen, Talentpunkte und Kosten; der Knopf nennt den Grund, wenn nicht gekauft werden kann. Große Knoten zeigen dazu ihre Hits und eine laufende Vorschau; im Ring der Elemente Partikel und Preis der gewählten Version.
- **HUD:**
  - „Talentpunkte: N [T]“ neben der Stufe
  - Einblendung „+1 Talentpunkt (Stufe 8) – [T]“

**Werte, Details, Testhilfen (Nutzerauftrag 01.12.2026, umgesetzt am selben Abend):**
- Links neben dem Baum stehen die Werte wie im Reiter Ausrüstung (im Lauf die Figur, darunter alles, was die Talente zusammen geben). Die Spalte lässt sich einklappen; dann füllt der Baum die ganze Fläche (Abgleich mit dem Konzept unten; vom Nutzer am 02.12. bestätigt, Standard offen).
- **Zoom (Nutzer 02.12.2026):** Man kann im Talentfenster hinein- und herauszoomen, für einen besseren Überblick: Mausrad bzw. RT / LT um den Zeiger, vom ganzen Baum bis dreifach; gezoomt verschiebt Ziehen auf einer freien Stelle die Karte.
- **Controller (Nutzer 02.12.2026):** Mit dem Controller lässt sich jedes Talent einzeln anwählen (Stick oder Steuerkreuz springen von Talent zu Talent, A erlernt, X verlernt). Controller und Maus funktionieren beide, jeder mit eigenem Zeiger; der Stick bewegt nie den Mauszeiger ([[Leitbild]] G7).
- **Shift hält das Fenster eines Knotens fest.** Die Maus kann hineinfahren; jede Zeile (Auto-Hits wie Doppelschnitt, Durchstoß, Fächersturm und jeder Wert) öffnet ein eigenes Fenster mit Beschreibung, Schaden und Bedingungen (etwa „ein Treffer setzt die Folge auf Hit 1 zurück“).
- **Testhilfen (nur in Entwicklungsbuilds):** Testpunkte geben und zurücknehmen stehen in der Werte-Spalte (nicht mehr im Reiter Optionen). Im Testmodus sind alle Elemente unbegrenzt und bekannt, und jeder Testmodus hat Talent-Voreinstellungen: Punkte am Ende von Akt 1, 2, 3 (25, 50, 75; Schätzung) oder alle Talente. Die großen Knoten kommen dabei immer zuerst.

**Entwurfsrichtung für den Talentbaum (Nutzerwahl 01.12.2026; erste Fassung am selben Abend umgesetzt, nicht persönlich abgenommen):** Der Baum füllt die gesamte Talentfläche; Detailinfos erscheinen als kompakte Karte direkt im Baumfeld statt in einer festen Seitenhälfte. Die Anordnung folgt Entwurf 1, Hintergrund und feine, verzweigte Verbindungslinien Entwurf 3. Kleine Knoten bleiben schlichte Orbs und zeigen beim Hover einen knappen Tooltip. Nur mittlere und große Knoten sind grafisch ausgearbeitet; die großen Orbs orientieren sich an Entwurf 1. Das Konzeptbild ist eine Stil- und Layoutreferenz, keine Vorlage für Text, Knotenbestand oder pixelgenaue Übernahme: [Talentbaum-Mix 1+3](../../FirstGame_ArtPack/ui/menu_style_tests_2026-11/talent_tree_mix_1_3_2026-12-01.png).

**Umsetzung des Baums (01.12.2026, `scripts/talent_tree_v4`):** dunkle Sternenkarte mit Kompass in der Mitte, feine geschwungene Goldlinien, kleine Knoten als Perlen, mittlere mit Symbol im Goldrand, große mit doppeltem Rand, vier Spitzen und Schein; die Anordnung ist strahlenförmig (jeder Bereich ein Viertel um den Kompass, tiefere Knoten weiter außen). Die Detailkarte ist dunkel und sitzt im Baumfeld. Ein vom Nutzer übergebenes Editor-Layout ersetzt die berechnete Anordnung seiner Klasse (`talent_layout_live`).

**Talentbaum-Editor (Nutzeranforderung 01.12.2026; erste Fassung am selben Abend umgesetzt, im Titelmenü „Talentbaum-Entwurf“, nur Entwicklungsbuilds):** Als separater Entwurfsmodus im Spiel soll er alle Klassenbäume bearbeiten können, ohne Talentwirkungen, Kosten oder den aktiven Spielbaum zu verändern. Jede Klasse ist aufklappbar. Eine Vorlage setzt alle vorhandenen Knoten zunächst auf „klein“; der Nutzer kann Knoten auf der Fläche frei verschieben und ihre Darstellungsgröße in klein, mittel oder groß ändern. Drei ein- und ausklappbare Leisten enthalten die vorhandenen Knoten nach Größe; beim Öffnen einer Leiste erscheinen Suchfeld und Filter nach Werten/Attributen. Die Fläche zeigt feine, zurückhaltende Hilfslinien des Vorlagenlayouts; als echte Verbindungen gelten nur die vom Nutzer ausgewählten Knotenpaare. Ein Übergabe-Button erzeugt eine lesbare, kopierbare Layoutbeschreibung samt strukturierten Daten (Klasse, Knoten-ID, Größe, Position, Verbindungen), die in den nächsten Claude-Code-Prompt übernommen werden kann. Er löst keinen externen Prompt selbst aus. Platzieren und Auswählen erhalten einen kurzen, dumpfen, leisen Klickton unter Beachtung der Effektlautstärke.

### Talentdefinitionen

Maßgeblich ist `talent_definitions()` in `scripts/talents/talents.gml` (Stand 29.11.): 10 allgemeine kleine Knoten, je Klasse 4–5 kleine Knoten und 2 große. Die Tabellen der 33 Talente vom 24.11. sind damit überholt; ihre Mechanik-Knoten (Wellenfinale, Sturmangriff, Blutrausch, Sternenkunde, Bannkreis, Supernova, Breite Salve, Dichter Hagel, Sturmköcher, Überlebenswille, Klingensturm) sind entfernt oder in den Hits 4–6 aufgegangen (Abschnitt „Große Knoten, Auto-Hits 1–6“).

| Baum | Kleine Knoten (Wert je Rang) |
|---|---|
| Allgemein | Zähigkeit (+6 Leben), Leichtfüßig (+3 % Tempo), Sammlerblick (+12 px), Schutzhaut (+0,4 Rüstung), Zweiter Atem (Rolle 0,1 s früher), Konzentration (−2 % Abklingzeit), Lebenskraft (+0,15 Leben/s), Glückstreffer (+2 % Krit), Weiter Sprung, Gewandte Rolle |
| Schwertmeister | Klingenschärfe (+6 % Schaden), Weiter Schwung (+6 % Reichweite), Kampfrhythmus (+4 % Tempo), Eiserne Haltung (+0,5 Rüstung) |
| Arkanistin | Arkane Macht (+1 Power), Weite Glyphen (+5 % Fläche), Arkaner Schild (4 % weniger Schaden), Zauberfluss (−3 % Abklingzeit), Elementarfokus (+5 % Elementarbonus) |
| Waldläufer | Scharfe Spitzen (+8 % Schaden), Schnelle Sehne (+4 % Tempo), Falkenauge (+10 % Reichweite), Jägerinstinkt (+3 % Tempo), Präzision (+3 % Krit) |
| Samurai | Geschliffene Klinge (+6 % Schaden), Langer Arm (+6 % Reichweite), Fließender Schritt (+4 % Tempo), Ruhige Mitte (+0,5 Rüstung) |

### Ausrüstung (`scripts/equipment/equipment.gml`)

- **Start:** Die Ausrüstung bleibt seit 30.11. je Spielstand und Klasse (vorher begann jeder Run ohne).
- **Slots (seit 29.11. sieben):** Waffe, Kopf, Brust, Hände, Füße, Talisman, Ring.
- **Seltenheit (seit 30.11., erste ungetestete Werte):**

  | Seltenheit | Farbe | Werte | Faktor |
  |---|---|---|---|
  | Gewöhnlich | weiß | 1 | ×1,00 |
  | Magisch | blau | 2 | ×1,25 |
  | Selten | gelb | 3 | ×1,6 |
  | Legendär | orange | 4 | ×2,1 |

  Dazu ein Faktor 2,2 auf jeden Wert (weniger Funde, die man spürt). ~~Gewöhnlich, Magisch, Selten, Episch mit ×1,00 / 1,10 / 1,22 / 1,38~~ (bis 30.11.).

- **Werte je Slot:** Der erste ist fest.
  - Waffe: Waffenschaden %, Krit, Tempo, Power
  - Kopf: Rüstung, Leben, Abklingzeit, Regeneration
  - Brust: Rüstung, Leben, Schadensreduktion, Regeneration
  - Hände: Rüstung, Tempo, Krit, Power
  - Füße: Rüstung, Bewegung, Ausweich-Abklingzeit, Sammelradius
  - Talisman: Regeneration, Power, Fläche, Elementarbonus, Sammelradius, Leben
- **Gegenstandsstufe:** 1 + 4 je Kampagnen-Level + 1 je 7,5 Spielminuten (seit 30.11.; vorher 1 + Spielminute / 2,5). Wert = (Basis + Stufe × Zuwachs) × Seltenheit × Zufall (0,88–1,12) aus einem eigenen deterministischen RNG.
- **Quellen:**
  - Seit 30.11.: jeder Boss genau ein Gegenstand; Minibosse würfeln die Seltenheit, als wäre das Level eins höher, Hauptbosse zwei. Der Endboss eines Levels lässt zusätzlich eine Waffe der Klasse fallen, mindestens blau.
  - Elitegegner 10 % mit einem Level Glück, normale Gegner 0,06 %.
  - Die Seltenheit folgt den Gewichten des Levels: Level 1 nur weiß, Gelb ab Level 3, Legendär ab Level 5 (`equipment_config`, [[Ausrüstung]]).
  - ~~Hauptboss 2 Gegenstände, einer mindestens selten; Miniboss 1, mindestens magisch; normale Gegner 0,3 %~~ (bis 30.11.).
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
1. **Punktevergabe:** dauerhafte Talente entschieden (25.11.); seit 30.11.: Punkte aus der Erfahrung des Spielstands am Lauf-Ende, wenige in Akt 1 Level 1, Baum deutlich größer, Größe aus den Punkten über neun Level abgeleitet (Abschnitt „Gesamtplan“). Offen sind die genauen Zahlen.
2. **Respec:** umgesetzt (Taste R, volle Erstattung).
3. **Zahlenwerte von Talenten und Gegenständen:** Sie brauchen menschliche Spieltests und gezielte Simulationen.
4. **Ausrüstungsoptik am Charakter:** seit 24.11. umgesetzt (prozedural abgeleitet). Offen sind die künstlerische Feinabnahme und handgezeichnete Varianten.
5. **Weitere Talentquellen:** Stand 30.11.: Die einzige Quelle ist die Erfahrung des Spielstands; Laufziele geben Erfahrung statt Punkten. Ob weitere Quellen kommen (etwa Truhen), ist offen.
