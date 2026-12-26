---
tags: [design, verbindlich, progression, talente, ausruestung]
updated: 2026-12-26
status: verbindlich (Fachgebiet Progression); Talent- und Ausrüstungsteil bis 24.11. unter DESIGN/TALENTS_AND_EQUIPMENT.md
---
# Progression & Builds

Rang 2 unter [[Leitbild]]. Technik: [[Fortschritt & Ausrüstung]], [[Zauber & Runen]].

## Grundsätze der Progression (Soll)

- **Build-Tiefe nach dem Vorbild Path of Exile:**
  - Synergien zwischen aktiven Zaubern, Passiva, Talenten und Ausrüstung;
  - unterschiedliche Spezialisierungen;
  - bedeutsame Entscheidungen statt reiner Zahlenschritte.
  - Kein Talentsystem, das alle Klassen gleich macht (Auftrag 24.11.).
- **Zauber (seit 26.12.2026, Abschnitt „Runen in den Zaubern“):** drei aktive und ein Schutzzauber, Rang 1–9, mit bis zu fünf Runen je Zauber; angreifende wirft der Hieb, ausgelöst wird automatisch (Nutzer 28.11.). Der Spieler kann einen gewünschten Build gezielt verfolgen, ohne dass jeder Run gleich verläuft (Auftrag 22.11.). *Bis 26.12.2026 galten 3 + 3 Plätze, Wahlränge und Elementkugeln.*
- **Level-ups sind Ereignisse:**
  - **Ersetzt am 03.12. (Nutzer, Spieltest: in Minute 3 schon 16 Fähigkeitsränge): Nur die erste Minute ist schnell**, danach normale Kosten; Ziel etwa 6–8 Ränge in Minute 3, etwa 20 in Minute 10, alles auf 9 um Minute 25–30. Bisher:
  - ~~**Die ersten sechs kommen schnell**~~ (Nutzerauftrag 01.12.2026 nach dem ersten eigenen Spielen: „der Anfang ist langweilig“, Vorbild Vampire Survivors): zusammen 111 statt 275 Partikel, je zwei neue Fähigkeiten und ein Upgrade im Angebot. Danach geht die Kurve über sechs Stufen in die gewohnte über. Bots: Stufe 9–12 bei Minute 2 (vorher kam die sechste Stufe um Minute 4–5). Erste Werte (`progression_config`).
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
  - **[R]** im Talentbaum setzt alle Talente der Klasse zurück und erstattet die Punkte, im Titelmenü wie im Reiter Talente der Pause (seit K60; vom 30.11. bis K60 war der Baum im Lauf nur eine Übersicht).
  - Gilt nur im echten Spiel; umbenannte Test- und Simulationsbuilds bleiben pro Run, damit Tests und Bot-Statistiken reproduzierbar sind.
  - **Kampagne (Nutzerentscheidung 30.11.2026, umgesetzt am selben Tag):** Auch die Ausrüstung bleibt dauerhaft, je Spielstand und Klasse ([[Fortschritt & Ausrüstung]]). Fähigkeiten werden weiter in jedem Lauf neu gewählt (Lesart des Agenten: Der Nutzer nennt als Mitgenommenes nur Talentpunkte und Ausrüstung).
  - **Talentbaum für drei Akte (30.11., erste Fassung umgesetzt, [[Fortschritt & Ausrüstung]]):** Der Baum wächst mit den Akten. Kleine Knoten werden wie gewohnt weitergeführt; die großen Knoten mit den Auto-Hit-Stufen sind die großen Stärkesprünge. Der Agent legt dafür zunächst allgemeine Platzhalter-Knoten an, die endgültigen entwirft der Nutzer. Präzisiert am Abend: deutlich größer, nie ganz skillbar; die Größe folgt aus den Punkten über neun Level (Abschnitt „Gesamtplan“).
  - ~~**Offen (30.11.):** Sollen auch die Punkte aus Levelaufstiegen bleiben?~~ **Beantwortet am Abend:** Alle gesammelten Elementarpartikel werden am Lauf-Ende gutgeschrieben, auch bei Tod oder Abbruch; die Talentpunkte entstehen aus dieser Erfahrung (Abschnitt „Gesamtplan“).
  - ~~**Balancing-Hinweis:** Klassenbaum nach 2–3 Runs voll, eigene Meta-Punkte nötig.~~ Erledigt durch den Gesamtplan vom 30.11.: Baum deutlich größer, Punkte aus der Erfahrung des Spielstands, in Akt 1 Level 1 nur wenige.
- **Waffenstufen: entfallen vorerst (Nutzerentscheidung 28.11.).**
  - Die Karten „<Waffe> verbessern“ und die fünf Waffenstufen (25.11.) sind entfernt. Die Klassenwaffe bleibt auf ihrem Grundwert; Level-up und Truhe bieten nur noch aktive und passive Fähigkeiten an.
  - Ist der Build vollständig (alle Zauber auf Rang 9, alle Runenplätze voll), erscheint die Karte „Build vollständig“; das Angebot ist nie leer.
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
- Drei Akte mit je drei Leveln zu 30 Minuten; passt die Kurve, können später Akt 4 und 5 folgen. Die Themen von Level 2 und 3 entstehen mit der Geschichte; zum Testen sind sie Kopien des Walds mit eigener Skalierung. Seit 06.12.2026 (Nutzer) stehen die Themen von Akt 1 fest: Wald, Tempel, Versunkener Tempel ([[Leitbild]] „Kampagne und Laufkurve“).
- Einige Versuche je Level sind gewollt, langweilig darf es nicht werden. Spieldauer und Versuchszahl genau: offen. Beobachtung des Nutzers: Der Weg bis zu den Bossen wirkt eventuell etwas lang.
- Jeder Lauf soll sich wie ein Roguelike neu anfühlen (zufällige Angebote, neues Spielgefühl). Heute prägen die Angebote einen Lauf noch zu wenig, und drei Plätze geben wenig Abwechslung (Lesart des Agenten); das gehört zur Überarbeitung der Fähigkeiten durch den Nutzer.
- **Stufe im Lauf:** In Akt 1, Level 1 erreicht ein Lauf bis Minute 30 etwa Stufe 60–90 (heute rund 50). Einzelne Läufe dürfen durch Glück, gute Wahl oder starke Ausrüstung deutlich höher skalieren. Präzisiert „Level-ups weniger und größer“ vom 28.11.
- ~~**Schadensanteil:**~~ **Ersetzt am 02.12.:** kein fester Anteil; Auto-Hits sind das Können, Zauber der Build (Abschnitt „Fähigkeiten, Wahlränge und Kombo-Ladungen“). Frühere Fassung: Auto-Hits bleiben interessant, machen aber nur etwa 30–40 % des Schadens; den Großteil machen die Zauber (Messung 30.11.: 57–81 % Auto-Hits, `QA/data/career-2026-11-30/`). Die Zauber sind das Besondere jedes Laufs (Roguelike). Auto-Hits werden über große Knoten und Ausrüstung trotzdem stärker; weil die Gegner späterer Level mehr Leben haben, bleibt ihr Anteil dabei bei 30–40 %.
- **Schwierigkeit je Level:** spürbar schwerer; Talente und Ausrüstung aus den Läufen davor gleichen das großteils aus. Über alle Level entsteht eine Kurve, in der man stetig stärker wird, ohne am Anfang übermächtig zu sein.
- ~~**Mehr Plätze oder mehr Auswahl** gegen zu wenig Abwechslung: vielleicht später, nicht jetzt.~~ **Ersetzt am 02.12.:** vier Plätze, zwölf im Angebot, Wahlränge.
- **Rang 9 ohne Haki (Nutzer 05.12.2026: „Haki auf Stufe 9 soll weg. Die Fähigkeit soll auch nicht stärker werden … ich will den Haki-Effekt einfach komplett raus haben“; ersetzt die Haki-Stufe vom 01.12.):** Rang 9 ist ein Wahlrang wie 3 und 6 und bringt nur seine Werte und seine Wahl; kein Schadensfaktor, keine Zusatzstufen für Passive, kein rotes Zeichen, kein Haki-Kranz. Optisch zeigt Rang 9 die Stufe von Rang 6 ([[Techniken & Farben]]). Die Haki-Blitze von Codex bleiben als Idee für Boss-Attacken ([[Bugs & Ideen]]). Ein vollständiger Build bringt danach nur Stufen ohne Wahl. Der große Sprung liegt auf Rang 6 (Abschnitt „Großer Sprung auf Rang 6“).

**Fortschritt zwischen den Läufen**
- Elementarpartikel sind Erfahrung im Lauf und zugleich die Währung des Spielstands. Gutgeschrieben wird erst am Ende des Laufs. Sieg, Tod und Abbruch (Menü oder Alt+F4, etwa in Minute 15) zählen gleich: Alles Gesammelte kommt an, nichts ist umsonst.
- **Abschlussszene** (Vorbild Vampire Survivors): Die gesammelten Partikel fliegen sichtbar in die Kristalle der Elemente, die sich füllen. Daraus wird Erfahrung des Spielstands; je Stufe des Spielstands gibt es einen Talentpunkt.
- Akt 1, Level 1 bringt nur wenige Talentpunkte.
- ~~Talente verteilt man zwischen den Läufen im Titelmenü und nach einem verlorenen Leben im Pausemenü (seit 01.12.). Sonst zeigt der Reiter Talente im Lauf den Baum nur als Übersicht.~~ **Ersetzt am 10.12.2026 abends (Nutzer):** Talente verteilt und setzt man jederzeit zurück, auch im Lauf über die Pause.
- ~~Abbruch (Alt+F4 oder zurück ins Titelmenü) zählt wie ein Tod.~~ **Ersetzt am 17.12.2026 (Nutzer, K74):** Wer den Lauf verlässt (Titelmenü, Alt+F4, Fenster zu), setzt ihn später mit „Spiel fortsetzen“ fort; er zählt erst, wenn er endet. Alles Gesammelte steht schon während des Laufs auf dem Konto. Ein laufender Bosskampf beginnt beim Fortsetzen neu, die Horde ebenso. „Neues Spiel“ fragt nach, solange ein Lauf gespeichert ist ([[Titel & Spielstände]]).
- **Drei Leben je Lauf (Nutzerauftrag 01.12.2026, Antworten auf die Rückfragen am selben Abend):** Ein tödlicher Treffer mit einem Leben übrig beendet den Lauf nicht. Partikel, Erfahrung und Talentpunkte werden sofort gutgeschrieben, die Pause öffnet sich auf dem Reiter Talente und man darf dort verteilen. Mit „Weiter“ steht die Figur an derselben Stelle auf: volles Leben, 3 s Schutz, nahe normale Gegner verschwinden ohne Beute, Geschosse und Bossgefahren enden. Ein Boss behält sein Leben nicht, er beginnt seinen Kampf mit vollem Leben in Phase 1. Der dritte Tod beendet den Lauf; Spiel schließen zählt wie Abbruch. Drei Herzen über der Stufe zeigen die Leben.

**Talentbaum**
- Deutlich größer als heute, in der Komplexität wie Path of Exile 2: Man skillt nie den ganzen Baum. **Die Größe wird abgeleitet, nicht gesetzt** (Nutzer 30.11.: „zehnmal“ war nur ein Bild für „größer“): Maß ist, wie viele Talentpunkte ein Spielstand über drei Akte und neun Level bei der gewollten Spieldauer und Versuchszahl etwa verdient; der Baum bietet spürbar mehr Knoten, als diese Punkte kaufen. Zuerst für drei Akte, erweiterbar für Akt 4 und 5. Grundlage für den Zuschnitt sind die Bot-Messungen (Punkte je Lauf, Kaufreihenfolge).
- **Aufbau (Nutzer 30.11., stark nach Path of Exile 2):**
  - **Kleine Knoten** geben nur Werte (mehr Leben, mehr Angriffskraft …). Wege verzweigen sich und zwingen zur Wahl, z. B. links Angriffstempo, rechts Schaden.
  - **Mittlere Knoten** bringen besondere Fähigkeiten (eigene Mechanik, etwa einmal je Lauf einen tödlichen Treffer überleben).
  - **Große Knoten** sind immer Auto-Hit-basiert: neue Hit-Stufen und -Formen. Es gibt keine dritte Art großer Knoten. Je Akt kommen weitere große Knoten dazu (Zahl offen, Maßstab Path of Exile und die Skalierung über alle Level).
  - **Präzisiert 09.12.2026 (Nutzer):** ein richtiger Baum wie in Path of Exile 2, für alle Klassen; nicht je Richtung ein Weg mit großen Knoten hintereinander. **Umgesetzt 15.12.2026 (Plan des Agenten, vom Nutzer abgenickt):** Jede Klasse hat ein Netz. Die allgemeinen Bereiche Kampf, Magie, Bewegung und Überleben liegen in jeder Klasse an derselben Stelle, dazu kommt ein Bereich der Klasse. Ein Talentpunkt kauft einen Knoten; mehrere Ränge werden zu gleichwertigen Ketten, Rang 2 eines großen Knotens ist ein eigener Knoten daneben. Lernbar ist ein Knoten am Kompass oder neben einem erlernten; verlernen geht nur, wenn alles Übrige mit dem Start verbunden bleibt. Mittlere Knoten liegen am Ende eines Bereichs, große an Kreuzungen mit mindestens zwei Wegen. Die Reihenfolge der großen Knoten bleibt Pflicht (Hits 2–3, 4–6, Ladung, 7–9). Keine Schlüsselknoten mit Nachteil. Ein Spielstand mit dem alten Baum bekommt seine Talentpunkte einmal zurück; gekaufte Elementversionen bleiben. Die Bots lernen entlang des Netzes. Technik: [[Fortschritt & Ausrüstung]]. **Ersetzt am 20.12.2026 (Nutzer, K80; Soll):** ein gemeinsames Netz für alle Klassen wie in Path of Exile 2, jede Klasse beginnt an ihrem eigenen Startpunkt. Kleine Knoten mit Werten, besondere Knoten mit spürbarer Wirkung und Schlüsselknoten, die eine Regel ändern und einen Nachteil haben; die Auto-Hit-Stufen als kleiner Klassenbaum daneben (wie die Aufstiegsklassen), ihre Reihenfolge bleibt Pflicht; zoomen, verschieben, suchen, Weg planen vor dem Lernen. Aufbau und Bedienung wie dort, Knoten, Namen und Anordnung eigen. Vorhandene Werte bleiben, Werte neuer Knoten legt der Agent fest (Nutzer), als ungeprüft markiert. **Gebaut in Godot am 22.12.2026 (K81 Paket 4 Teil 4, technisch geprüft, nicht abgenommen):** 233 Knoten in vier Bereichen um eine Mitte, je Klasse ein Startpunkt (Samurai bei Kampf, Arkanistin bei Magie), sechs Schlüsselknoten außen, Klassenbaum mit sieben Stufen; vor jeder Stufe so viele Punkte im Netz wie früher kleine Knoten davor; Elementversionen der Stufen folgen mit dem Elementarkonto (Teil 5). Ist: [[Fortschritt & Ausrüstung]], Begründungen: [[DECISIONS]] 22.12.
  - **Elemente** verstärken alles: Mit genug Elementarpartikeln skillt man z. B. die Feuerversion einer Attacke, die sie weiter stärkt.

**Ausrüstung**
- Seltenheiten wie in Path of Exile: Weiß (gewöhnlich), Blau, Gelb, Legendär (ersetzt Gewöhnlich, Magisch, Selten, Episch). Am Anfang fast nur Weiß, höhere Seltenheit erst in späteren Leveln.
- Gegenstände werden viel seltener, dafür stärker und spürbar. Ein guter Fund ist die sofortige Belohnung im Lauf (Talente kommen erst am Ende): Eine bessere Waffe zeigt sich sofort am Auto-Hit (z. B. 16 statt 10 Schaden).
- Ausrüstung bleibt im Spielstand (30.11. morgens). Waffenfortschritt: ein Fund je Endboss.
- **Belohnung des Zwischenlevels (Nutzer 26.12.2026):** vorerst ein sicheres legendäres Ausrüstungsstück („als Belohnung vielleicht einfach erstmal ausrüsten“). Offen: was es auf Dauer gibt; der Nutzer nennt einen Talentpunkt als Möglichkeit, dazu eine Truhe, die der Rivale stehen lässt.
- **Präzisiert und teilweise ersetzt am 17.12.2026 (Nutzer, K71):** „viel, viel seltener. Vielleicht auch bei einem Endboss droppen … soll nie Stats geben, sondern immer sowas wie Cooldown Reduction, Prozent Schaden auf X Element“. Der Endboss eines Levels lässt sicher ein Stück fallen, die Hauptbosse der Minuten 10 und 20 und die Arenen (K73) selten, Gegner und Eliten nichts. Jeder Wert verändert den Build: Abklingzeit, Schaden mit einem Element, Reaktionsschaden, Wirkfläche, Dauer, +1 Geschoss einer Form, Schaden des Abschlusses (Hit 3, 6, 9), Heilung; keine Grundwerte (Leben, Rüstung, Tempo, Power, Krit, Waffenschaden). „Eine bessere Waffe zeigt sich sofort am Auto-Hit“ gilt damit nur noch für den Abschluss. Werte setzt der Agent (erste, ungetestete Werte, [[Fortschritt & Ausrüstung]]); alte Stücke entfernt das Spiel beim Laden.
- Eine vollständig erkundete Karte gibt nichts.

**Elemente: Kein Level und kein Boss bevorzugt ein Element (Nutzer 25.12.2026, Abschnitt „Kein Level hat ein Element“).** Bis dahin galt: ~~je Akt drei Elemente, je Level höchstens zwei~~ **ersetzt am 09.12.2026 (Nutzer):** Im ersten Akt erreicht man jedes Element, je Level gibt es 2–3, so dass man alles gesehen hat (umgesetzt 10.12.: Wald Feuer, Blitz, Wind; Tempel Erde, Licht; Versunkener Tempel Eis, Dunkelheit). **Ersetzt am 17.12.2026 (Nutzer: „Nur die Hauptelemente jedes Levels müssen miteinander reagieren“):** Jedes Paar der Hauptelemente eines Levels hat eine Reaktion, ebenso mit den Elementen seiner Bosse; weil Wind, Erde, Licht und Dunkelheit untereinander nicht reagieren, trägt ein Level höchstens eines davon als Hauptelement. Erde ist im ersten Akt deshalb kein Hauptelement (zuerst in Akt 2), fällt dort aber wie jedes Element als fremdes (Abschnitt „Elemente je Level“). Tempel Licht, Blitz (vorher Erde, Licht); Burg Nebelgrat Erde, Eis (vorher Wind, Erde); Akt 3 Level 1 Licht, Feuer (vorher Licht, Dunkelheit). Die Kugeln im HUD folgen den Elementen des Levels (Abschnitt „Formen und Elementkugeln“). Kosten der Elementarversionen entstehen aus dem Balancing.

**Klassen:** Alle kommen etwa gleich schnell durch; einzelne Level oder Bosse dürfen eine Klasse bevorzugen (z. B. schwerer für Nahkampf). Jede Klasse hat eigene Grundwerte ([[Klassen]]).

**Spielstände:** automatisches Speichern wie in modernen Spielen, ohne Speichern-Knopf; auch Alt+F4 verliert nichts. Mehrere Spielstände (1, 2, 3), damit der Nutzer selbst testen kann.

**Kollisionen mit älteren Festlegungen (vom Agenten gemeldet)**
1. ~~**Entschieden (Nutzer 30.11.):** Talente nur im Titelmenü; der Reiter Talente im Lauf ist eine Übersicht ohne Skillen.~~ Ersetzt am 10.12.2026 abends: Talente jederzeit.
2. **Entschieden (Nutzer 30.11.):** Kein Widerspruch: Große Knoten bringen weiter neue Auto-Hit-Stufen; die Auto-Hits machen trotzdem nur 30–40 % des Schadens.
3. Entschieden: Auto-Hits laufen im Sprung nicht mehr weiter ([[Kampf & Begegnungen]] 2, [[Klassen]] 2).
4. Entschieden: Die Seltenheiten heißen wie oben; ~~heute fallen Gegenstände ab Minute 0 häufig (normale Gegner 0,3 %), das wird seltener.~~ Umgesetzt 30.11.: normale Gegner 0,06 %, Seltenheit nach Level (Abschnitt „Ausrüstung“). Seit 17.12. (K71) lassen normale Gegner nichts mehr fallen.

## Runen in den Zaubern (Nutzer 26.12.2026, Soll; ganz ins Spiel gebaut und Film abgenommen am 26.12.2026)
**Anlass (Nutzer nach dem Spielen):** Drei aktive und drei passive Zauber spielen sich nicht gut: Die passiven sind egal, man will nur nicht sterben; der Build steht nach 20 Sekunden, danach gibt es 30 Minuten keine Progression. Vorbild sind die Runen von Path of Exile: Man findet eine Rune und entscheidet, in welchen Zauber sie kommt. Ein Feuerball mit Fächer geht in drei Richtungen, mit Fächer und Echo in drei Richtungen und wieder zurück.

**Entschieden (Nutzer, Klicks 26.12.2026):** Jeder Hieb wirft den nächsten Zauber mit allen seinen Runen. Ein Schutzplatz statt drei passiver Zauber, auch er mit Runen. ~~Zauberplätze über den Lauf, bis vier~~ (ersetzt noch am selben Tag nach dem ersten eigenen Spielen, siehe „Auswahl“). Zuerst eine spielbare Probe (sechs Runen, Film abgenommen: „Passt, ganz einbauen“), dann „Runen seltener“, dann der Plan für den Umbau („Ja, so bauen“). Damit sind die Zahlen der Runen und des einen Schutzzaubers freigegeben; Gegner, Bosse und alle übrigen Zahlen nicht.

**Zauber und Hiebe:**
- **Drei Plätze für aktive Zauber und einer für den Schutzzauber, alle von Anfang an offen (Nutzer 26.12.2026 nach dem ersten Spielen: „3 aktive Zauber“; ersetzt die vier Plätze, die über den Lauf aufgingen):** Der Schutzplatz bleibt, wie am selben Tag gewählt. Zur Wahl stehen dafür alle bisher passiven Zauber.
- **Auswahl (Nutzer 26.12.2026: „Ich will alle Zauber im Pool haben und 3 zufällige aus denen zur Auswahl“):** Jeder Stufenaufstieg zeigt drei zufällige Karten aus allen 112 Zaubern (seit 26.12.2026 ohne die 16 ohne Element, unten „Nur noch Zauber mit Element“), von der ersten Stufe an und in jedem Level. Solange ein Platz frei ist, sind darunter neue Zauber und Ränge der eigenen; **eigene kommen öfter als neue** (je Karte 60 zu 40, erster Wert), sonst könnte man vor dem letzten Platz nie aufwerten. Sind alle Plätze voll, kommen nur noch Ränge der eigenen Zauber, und wenn alle auf Rang 9 stehen, Runen. Nur der allererste Aufstieg hat eine Vorgabe: Mindestens eine der drei Karten ist ein Angriff. Derselbe Angriff darf in zwei Elementen dabei sein.
- **Elementkreis neben der Auswahl (Nutzer 26.12.2026: „immer bei der Zauberauswahl auch die Elemente sehen, die man hat … mit den Verbindungen zueinander. Und wenn man dann drüber hovert …, sieht man, wo man da eine Verbindung bekommen würde“):** Rechts neben den drei Karten steht derselbe Kreis der sieben Elemente wie im Reiter „Zauber“ der Pause. Zeigt man auf eine Karte, leuchten die Verbindungen auf, die sie neu brächte, und darunter stehen ihre Reaktionen; bringt sie keine neue, sagt der Kreis auch das. Neben Runen steht er nicht. Film abgenommen (Nutzer 26.12.2026, Klick „Passt so“).
- **Nur noch Zauber mit Element (Nutzer 26.12.2026: „müssen alle alten Zauber raus, die kein Element haben“):** Die 16 Formen ohne Element (Stahl) kommen im Spiel nirgends mehr vor, auch nicht im Testraum. Es bleiben 112 Zauber, 16 Formen in sieben Elementen: 70 angreifende und 42 Schutzzauber.
- **Folge:** Jeder Hieb wirft genau einen Zauber, reihum in der Folge der Plätze, mit allen seinen Runen. Zauber haben keine eigene Abklingzeit, der Hieb ist der Takt; nichts Angreifendes fliegt ohne Hieb. Der Schutzzauber und beschworene Wesen handeln von selbst. Reicht ein Zauber nicht bis zum Gegner, ist der nächste dran.
- **Tempo:** Die Dauer eines Hiebs folgt aus dem Gewicht seines Zaubers und liegt ganz im Ausholen: leicht 0,8 s (Abklingzeit in den Werten bis 1,5 s), mittel 1,2 s (bis 2,5 s), schwer 1,8 s, ohne Zauber 1 s. Was Abklingzeiten verkürzt, verkürzt das Ausholen.
- **Lufthieb:** Steht niemand in Reichweite der Waffe, aber jemand in der des Zaubers, schlägt sie in die Luft in seine Richtung, und der Zauber fliegt von dort.
- **Neun Hiebe als Bewegungen** (Nutzer 25.12.2026: Auto-Hits kommen von den Hauptbossen, nicht aus Talenten): 1 bis 3 von Anfang an, 4 bis 6 nach dem Boss von Minute 10, 7 bis 9 nach dem von Minute 20. Minibosse bringen keine. Ein Treffer an ihr setzt die Folge nicht mehr zurück. Jeder Hieb der Samurai trifft mit dem vollen Schaden der Klinge.
- **Jeder dritte Hieb (3, 6, 9) ist der starke.** An ihm hängt, was bis 26.12.2026 am Ladungshieb hing, mit denselben Zahlen: Klingenecho, der Ausrüstungswert, Kriegeratem und die Fähigkeiten, die auf den Abschluss hörten. Hieb 9 bringt der Samurai ihre Schwertkreise. Die Arkanistin bekommt ab Hieb 4 bis 6 je drittem Hieb eine Ladung der Arkanen Welle, mit Hieb 7 bis 9 dazu eine makellose für den Sternenstrahl; ein Treffer an ihr löscht nur die makellosen.
- **Klassenbaum (Nutzer: „Elemente bleiben“):** die Elementfassungen aus dem Elementarkonto für Hieb 1–3, 4–6, 7–9 und die Schwertkreise (Arkanistin: Arkane Welle), ohne Talentpunkt, und zwei Stufen mit +50 %.
- Gilt für Samurai und Arkanistin; Held und Waldläufer sind in Godot nicht gebaut.

**Runen:**
- **Runenplätze:** Jeder Zauber hat bis zu fünf; sie öffnen bei Rang 1, 3, 5, 7 und 9, zusammen 20. Dieselbe Rune geht nur einmal in einen Zauber.
- **Runen umsetzen (Nutzer 26.12.2026: „einfach per Drag und Drop die Rune auch eine andere Fähigkeit geben können“, Klick „Beides“; ersetzt „Eine Rune sitzt fest“):** Im Reiter „Zauber“ der Pause zieht man eine Rune mit der Maus auf einen anderen Zauber. Ist dort ein Platz frei, zieht sie um; lässt man sie auf einer Rune los, tauschen beide. Passt es nicht, bleibt alles, wie es war, und ein Satz sagt, warum. Kosten hat das keine. Wegwerfen kann man eine Rune nicht.
- **Vorher und nachher (Nutzer 26.12.2026: „Was sich geändert haben müsste, wenn man eine Rune eingesetzt hat“):** Beim Einsetzen, Überschreiben und Ziehen zeigen zwei bewegte Bilder nebeneinander den Zauber vorher und nachher, darunter jeder Wert, der sich ändert.
- **Vierzehn Runen.** Nur in angreifende Zauber: Fächer (drei Richtungen), Salve (dreimal kurz nacheinander), Rundum (in alle Richtungen), Splitter (wer getroffen wird, zerspringt in drei kleine Geschosse), Spur (der Boden brennt im Element des Zaubers weiter), Sprung (springt vom Getroffenen auf weitere Gegner). In alle Zauber, auch den Schutzzauber: Echo (kehrt zurück; was nicht fliegt, schlägt noch einmal ein), Sog (zieht Gegner zusammen, keine Eliten und Bosse), Zünder (wer daran stirbt, explodiert), Riese (größer und schwerer), Ausweichen (wirkt zusätzlich beim perfekten Ausweichen, höchstens einmal je Sekunde), Vergeltung (wirkt zusätzlich, wenn sie getroffen wird, höchstens alle 3 s), Blutrune (Treffer heilen ein wenig), Schutzrune (Treffer geben kurz einen kleinen Schild).
- **Auf dem Schutzzauber** gelten die acht für das, was er tut: Echo wiederholt es halb so stark, Zünder lässt explodieren, wer nahe bei ihr fällt, Blutrune und Schutzrune zählen auch, wenn er heilt oder schützt.
- **Runen findet man:** jeder Boss, jede Arena und jeder Wellenkreis eine aus drei; Eliten eine, höchstens alle drei Minuten. Ein Stufenaufstieg bringt Zauber und Ränge, nur jeder zehnte eine Rune aus dreien. Das Fenster fragt danach, in welchen Zauber sie kommt, und wenn kein Platz frei ist, welche Rune sie überschreibt; nehmen muss man nichts.
- **Eine Rune nimmt nie etwas weg:** Der Wurf auf das Ziel behält bei Fächer und Rundum seinen vollen Schaden. Zahlen der Runen: Tabelle in [[Zauber & Runen]] „Runen“.
- **Stärke (gemessen mit dem Bot, 26.12.2026):** Sie soll so lange leben wie vorher mit drei passiven Zaubern. Dafür heilt und schützt der eine Schutzzauber doppelt so stark wie der gleiche passive Zauber vorher (wer einen Teil eines Treffers zurückgibt, höchstens 70 %, nie alles) und nimmt dazu von jedem Treffer 25 % und 1,5 % je Rang weg, auf Rang 9 38,5 %; der Vernichtungsangriff eines Bosses bleibt davon unberührt. Der Bot stirbt mit der Samurai damit in den ersten 20 Minuten so oft wie vorher (Level 1 und 3 zusammen 70 gegen 69 Mal) und danach seltener; ihr Schaden liegt gleich oder höher, weil der Build jetzt bis zum Ende wächst. Die Arkanistin erreicht das Ziel noch nicht ([[Bugs & Ideen]] „Runen, offen“). Gegner und Bosse sind unverändert.
- **Jeder Schutzzauber heilt, jeder auf eigene Art (Nutzer 26.12.2026: „alles muss heilen … aber alles hat eine andere Strategie, wie es heilt. Und demnach muss man dann sein Gameplay anpassen“, Klicks „Jeder auf eigene Art“ und „Halb so viel“):** Zwölf der 42 heilten schon und bleiben, wie sie sind. Die übrigen 30 heilen jetzt durch das, was sie ohnehin tun, gemessen mit dem Bot halb so viel wie die sieben reinen Heilzauber; dass alle Schutzzauber dazu Schaden abziehen, bleibt. Film abgenommen (Nutzer 26.12.2026, Klick „Passt so“).

  | Form | Wodurch er heilt |
  |---|---|
  | Aura | Funkenflug: Gegner, die in deinen Flammen stehen · Frosthauch: jeder, den der Puls erfasst · Elmsfeuer: jeder Sprung des Funkens · Windspiel: wen ein Wirbel erfasst · Grenzsteine: wer gegen einen Stein läuft · Himmelsauge: solange der Blick auf jemandem ruht · Totenkranz: jede Seele bei jedem Schlag |
  | Schild | Flammenschild: wer daran Feuer fängt · Splitterschild: jeder, den er beim Zerbrechen trifft · Blitzableiter: jeder Sprung des Blitzes · Gegenwind: ein Teil dessen, was er von vorn abfängt · Bollwerk: stillstehen · Schattenzwilling: solange der Schatten steht |
  | Begleiter | Glutmotte: die Fackel stirbt · Schneehermelin: jeder dritte Biss · Blitzwiesel: bringt einen Teil des Treffers zurück · Hirschgeist: wen er umrennt · Moosgolem: dicht bei ihm stehen |
  | Schritt | Glutrolle: in der eigenen Flammenspur stehen · Frostbild: jeder, den es beim Zerspringen trifft · Kurzschluss: jeder auf dem Weg · Luftsprung: jeder bei der Landung · Felskugel: wen sie zur Seite wirft · Dreigestirn: im Dreieck stehen, wenn es einschlägt |
  | Wall | Stichflamme: jeder in der Flamme · Eisigel: jede Nadel, die trifft · Racheblitz: je weiter weg der Schütze, desto mehr · Hebewind: jeder Treffer auf den, der in der Luft hängt · Dornenwall: jeder Stich · Seelenpfand: jede Seele, die einen Treffer fängt |

  **Auch gegen einen Boss allein** heilt jeder außer Sühne (dort kommt das Leben erst zurück, wenn der Schläger stirbt; Nutzer 26.12., Klick „So lassen“): Ein Boss zählt dort wie vier Gegner, und sein Treffer gilt als Berührung (Bosse berühren sie sonst nie). Was er neu auslöst, heilt nur und kostet ihn kein Leben, damit kein Bosskampf kürzer wird. Lichtsamen: Ein Boss verliert im Kampf alle drei Sekunden ein Licht. Seelenmahl: dicht am Boss saugt sie ihm Leben ab. Was in einer Sekunde zusammenkommt, ist ein Herzschlag Heilung, dazu zieht ein Lichtfaden vom Auslöser zur Heldin.
- **Entfallen damit am 26.12.2026:** Pakete mit Ladungshieb, Finale und dem Fenster der Formen, Elementkugeln mit Rosette und Ziehmenü, beide Sockel der Zauber und der Sockel der Waffe, die Wahl auf Rang 3, 6 und 9, der zweite und dritte passive Zauber, der Titel-Eintrag „Runen-Probe“. Ein Lauf, der vorher gespeichert war, lässt sich nicht fortsetzen; Konto, Talente, Ausrüstung und Kampagne bleiben.

## Elementarkonto und Reaktionen (Nutzer 10.12.2026 abends, Soll; bis 25.12.2026 „Elementarbehältnisse, Elementarkonto und Fusion“)
Elementarbehältnisse und Elementkugeln sind seit 26.12.2026 weg (Abschnitt „Runen in den Zaubern“). Es bleiben:
- **Partikel** (Elementarpartikel): liegen in der Welt und werden gesammelt; sie sind die Erfahrung des Laufs und zählen zugleich auf das Elementarkonto ihres Elements. Alle sieben Elemente fallen gleich oft.
- **Elementarkonto:** je Element, dauerhaft im Spielstand. Damit kauft man im Talentbaum Elementversionen der großen Knoten: ein fertig gelernter großer Knoten lässt sich noch einmal anklicken (Ring der Elemente mit Vorschau, wie vor K54); eine Version kostet 500 Partikel ihres Elements, bleibt für immer und ist frei umschaltbar. „Knoten“ heißen nur die Talente.
- **Stufenaufstieg:** drei zufällige Karten aus allen 112 Zaubern, eigene (nächster Rang) öfter als neue, bei vollen Plätzen nur eigene; jeder zehnte bringt Runen (Abschnitt „Runen in den Zaubern“, „Auswahl“). Keine Talentknoten.
- **Fertige Zauber im Stufenaufstieg (Nutzer 24.12.2026, gewählt aus drei Wegen; ersetzt „Angebote sind neutrale Formen“ vom 09.12. und „Keine Elemente“ im Punkt davor):** Anlass: Der Stufenaufstieg kannte nur die 15 Formen, das Element kam frühestens mit dem ersten Boss in Minute 5 und danach etwa alle fünf Minuten; an die 120 Fähigkeiten kam man kaum heran, und es gab nichts zu planen. Jetzt ist jede neue Karte schon eine fertige Fähigkeit: die Fassung ihrer Form mit einem der sieben Elemente, alle gleich oft (die Form ohne Element ist seit 26.12.2026 draußen). **Alle Zauber im Pool (Nutzer 25.12.2026: „ich möchte alles im Pool“):** In jedem Level können alle Fähigkeiten kommen (16 Formen × 7 Elemente, seit 26.12.2026 ohne Stahl: 112); ersetzt „nur die Hauptelemente des Levels, die übrigen nur über Elementkugeln“ (erste Werte des Agenten vom 24.12.: 64 in Level 1, 48 in den übrigen). ~~Die Karte einer neuen Fähigkeit nennt, mit welcher eigenen Fähigkeit ihr Element reagiert~~ (entfallen am 25.12.2026: Fähigkeiten reagieren nicht mehr miteinander). Elementkugeln, Behältnisse und Ziehmenü bleiben, wie sie sind, schmieden aber nur noch um: Ein anderes Element macht aus einer Fähigkeit eine andere Fassung (seit K85 erweitert um Sockel, Punkt „Kugeln und Hits“). **Jeder Lauf zieht seine eigenen Karten (Nutzer 26.12.2026: „es kommen immer nur dieselben 3 Zauber“):** Die Auswahl hängt nie an einer festen Zahl, kein neuer Lauf beginnt mit derselben Auswahl wie der davor; dasselbe gilt für Funde, Elementkugeln und Horde. ~~Jede Form bleibt einmal je Lauf~~ (seit 26.12.2026 nicht mehr); Ränge und Neu würfeln sind unverändert, ebenso alle Zahlen. Der Auto-Hit bleibt, wie er ist (der Vorschlag „Zauber am Combo-Hit“ ist verworfen, [[DECISIONS]]). Gebaut in der Godot-Fassung am 24.12.2026 (technisch geprüft; Aussehen des Stufenaufstiegs per Klick abgenommen (Nutzer 24.12.2026, „Passt so“ zum Bild; gilt für das Gezeigte), Abnahme im Spiel offen; die GameMaker-Vorlage bleibt beim Alten). Die „Tauschkarte“ ist verworfen (Nutzer 24.12.2026, [[DECISIONS]]); was nach vollen Plätzen kommt, ist offen ([[Bugs & Ideen]]).
- **Neu würfeln (Nutzer 19.12.2026, K76):** Ein Knopf im Stufenaufstieg zieht drei neue Karten, 3 Mal je Lauf; bedient mit der Maus und einer bisher freien Taste, bestehende Tasten bleiben. Nicht bei der Truhenwahl.
- **Zauber verschmelzen nicht mehr (Nutzer 25.12.2026: „Die Zauber dürfen nicht mehr fusionieren ab Level 9. Die sollen einfach so bleiben.“; ersetzt „Fusion auf Rang 9“, „Fusion wie vor K54“, „Ränge der Fusion“ und „Eine Fusion ist ein Zauber“):** Auf Rang 9 bleibt jeder Zauber, was er ist, auf seinem eigenen Platz und mit eigenem Namen. Es gibt keine Fusionskarte, keine Fusionsränge und keinen Fusionsknopf im Testraum mehr. Zwei Elemente treffen nur noch in **einem** Zauber zusammen, über seine zweite Kugel. In einem gespeicherten Lauf mit einer Fusion kommt der zweite Zauber auf einen freien Platz zurück.
- **Zauber reagieren miteinander (Nutzer 25.12.2026 abends: „Zwischen allen Elementen“; ersetzt „Nur die Fähigkeit selbst reagiert“ vom selben Tag; abgenommen per Klick „Passt so“ zum Film, Samurai mit Feuerball, Kristallfächer und Spannungsfeld ab Minute 12, 25.12.2026):** Anlass: Ohne Fusion blieben zu wenige Verbindungen zwischen den Zaubern. Gegen „das wird dann irgendwann 90 % von dem Schaden“ (Nutzer nach dem Spieltest) helfen jetzt die halbe Stärke und „ohne Stapeln“ (unten).
  - Jeder Zauber hinterlässt sein Element 4 s lang auf dem Gegner. Trifft ihn dann ein Zauber mit einem **anderen** Element, zündet die Reaktion der beiden mit dem Schaden dieses Treffers. Das gilt für alle sieben Elemente untereinander, also alle 21 Paare, und auch für passive Zauber, die treffen.
  - Die Reaktion verbraucht das Element samt Brand, Verlangsamung, Schock und Eis (Regel vom 15.12.): Ein brennender Gegner verdampft, wenn ihn Eis trifft. Je Gegner höchstens eine Reaktion alle 1,5 s.
  - **Die Waffe zündet nichts** und hinterlässt kein Element, weder mit einem Element des Klassenbaums (der Auftrag nennt nur Zauber).
  - ~~**Gabe**~~ (seltene Karte, Reaktion +25 %): entfallen am 26.12.2026 (Nutzer: „Das möchte ich raushaben“). Die Reaktionen selbst bleiben.
  - **Lichtschwingen:** Unter den Schwingen hinterlässt die Waffe die Lichtmarke (15 % mehr Schaden, die Marke des Sonnenurteils) statt eines Zustands (Festlegung von Claude).
  - Die Karte eines neuen Zaubers nennt wieder, mit welchem deiner Zauber er reagiert, auch mit passiven, die treffen; die Pause verbindet im Kreis alle Elemente deiner aktiven Zauber (nur aktive: Nutzer 22.12.2026).
  - **Stärke: Reaktionen machen halb so viel Schaden wie bis 25.12.2026 (Nutzer nach der Messung, Klick „Halb so stark“);** Kontrolle, Heilung und das Verschlingen schwer verletzter Gegner (Erdgrab) bleiben gleich.
  - **Überall, ohne Stapeln (Nutzer 25.12.2026, Klick; ersetzt „Eine je Wurf“ vom selben Tag, bevor es gebaut war):** Einwand des Nutzers: In einer Feuerfläche, in der alle brennen, sähe eine einzelne Reaktion auf einer Seite falsch aus. Deshalb reagiert jeder Getroffene sichtbar, aber jeder Gegner nimmt immer nur den Schaden von **einer** Reaktion, auch wenn zehn Wolken übereinander liegen: seine eigene geht vor, wer selbst reagiert hat, nimmt 1,5 s lang keinen Schaden von den Reaktionen der Nachbarn. Bremsen, Betäuben, Ziehen und Heilen wirken wie bisher auf alle. Messung: [[Bugs & Ideen]] „Pakete und Reaktionen“.
- **Kein Level hat ein Element (Nutzer 25.12.2026: „Dann möchte ich entfernen, dass jedes Level irgendwie ein Element hat oder so priorisierte Elemente … man soll alles gleich wahrscheinlich bekommen“; ersetzt die Hauptelemente und die Verteilung 80/20):** Alles kommt in jedem Level gleich oft: die Zauber im Stufenaufstieg, die Partikel der Gegner und Eliten, die Kugeln der Bosse. Auch die großen Partikel eines gefallenen Bosses fallen zufällig in allen sieben Elementen; vorher streuten Drache, Zwillingshexen und Runenwächter ihr eigenes Element, die übrigen die Hauptelemente des Levels. Die Levelwahl zeigt keine Elemente mehr. Die Farben, in denen Bosse kämpfen, bleiben.
- **Talente jederzeit:** Talente verteilt und setzt man überall zurück, auch mitten im Lauf über die Pause (ersetzt „zwischen den Läufen und nach einem verlorenen Leben“).
- **Umgesetzt am 11.12.2026 (K59, technisch geprüft, nicht abgenommen):** Ring der Elemente an fertigen großen Knoten wie vor K54, bezahlt aus dem Elementarkonto (500 Partikel je Version, dauerhaft, frei umschaltbar, Vorschau). Festlegung des Agenten ([[DECISIONS]]): Der Ring zeigt alle sieben Elemente, weil seit K54 jedes eine Wirkung auf den Auto-Hits hat (Wind, Erde, Licht, Dunkelheit den Archetyp der Formen); vor K54 waren es drei. Seit K60 kauft man Versionen auch im Lauf. Ist: [[Fortschritt & Ausrüstung]].
- **Godot-Fassung (K81, 22.12.2026, Paket 4 Teil 5, technisch geprüft, nicht abgenommen):** wie die Vorlage: Partikel je Element, Eliten und Bosse streuen große Partikel nur für das Konto, Fassungen der fertigen Stufen des Klassenbaums für 500 Partikel als sieben Edelsteine im Talentfenster (der Ring der Elemente als Reihe), Element der Waffe, Abschlüsse mit Zustand, Gabe (eine von acht Stufen, einmal je Lauf). ~~Die Kugel im HUD zeigt die Summe des Kontos~~ entfallen am 25.12.2026 ([[Fortschritt & Ausrüstung]], [[DECISIONS]] 22.12.).
- **Umgesetzt am 11.12.2026 (K60, technisch geprüft, nicht abgenommen):** Talente verteilt und setzt man jederzeit zurück, auch im Lauf über die Pause (T); Elementversionen kauft man dort ebenso. Festlegung des Agenten ([[DECISIONS]]): Steigt das Konto im Lauf eine Stufe auf, ist der Talentpunkt sofort da (Meldung „Kontostufe N: +1 Talentpunkt [T]“, Hinweis unten links im HUD); die Übersicht ohne Skillen ist ganz entfernt. Ist: [[Fortschritt & Ausrüstung]].
- **Formen mit Identität (K62; Entwurf des Agenten 11.12.2026, Grundsatz des Nutzers 12.12.2026; nicht gebaut):** Das Baukastenprinzip bleibt. Jede Kombination aus Form und Element wird eine eigenständige Fähigkeit mit eigenem Namen: Das Element behält sein Thema, tut aber in jeder Form etwas deutlich anderes; auch die Form ohne Element bekommt einen Fantasienamen. Der Nutzer hat am 12.12. je Fähigkeit einen von drei Vorschlägen gewählt (eine Zeile offen); die sechs fehlenden Reaktionen sind ein eigener Auftrag. Grundsatz, Vorschläge, Folgen und Regeln des Baus: [[Formen & Elemente]]. Die Figuren von K62 zeichnet der Agent (Nutzer 12.12.2026).

## Formen (Nutzer 09. und 10.12.2026, Soll)
Der Baukasten bleibt: Jeder Zauber ist eine Form (sein Ablauf) in einem Element; angeboten werden fertige Zauber mit Element (Abschnitt oben). Der Auftrag „Formen und Elementkugeln“ vom 09.12. ist mit den Elementkugeln am 26.12.2026 entfallen.
- **Formen (Nutzer 10.12.2026, Konzeptbild):** zehn aktive Formen (Geschoss, Fächer, Strahl, Kette, Nova, Regen, Fläche, Wirbel, Welle, Beschwörung) und fünf passive (Aura, Schild, Begleiter, Schritt, Wall). Die heutigen Fähigkeiten werden Fassungen davon (Feuerball = Geschoss + Feuer, Kettenblitz = Kette + Blitz, Frostnova = Nova + Eis, Frostlanze = Strahl + Eis, Donnerluchs = Beschwörung + Blitz (seit 13.12., ersetzt das Sturmtotem), Frosthauch = Aura + Eis); Erneuerung, Kriegeratem und Notwehr wandern als reine Werte zu Talenten und Ausrüstung. **Technik „Kern mit Schwarm“:** ein fester heller Kern trägt die Form, ein Pixelschwarm darum zeigt das Element (Feuer steigt und flackert, Eis steht im Raster mit kaltem Hauch, Blitz springt mit Zacken).

## Elementarsystem, Talentknoten und Fähigkeiten (Nutzerauftrag 28.11.2026)

~~**Teilweise ersetzt am 10.12.2026 (K54):** Der dauerhafte Elementvorrat und die mit Partikeln gekauften Versionen der großen Knoten entfallen.~~ **Wieder gültig seit 10.12.2026 abends (Nutzer):** Vorrat je Element als Elementarkonto und gekaufte, frei umschaltbare Versionen der großen Knoten (Abschnitt „Elementarbehältnisse, Elementarkonto und Fusion“).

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
  - **Pool und Plätze (seit 02.12.):** 12 aktive und 12 passive im Angebot, im Run je **3 Plätze** (seit 04.12. abends; 02.–04.12. je 4). Die übrigen Zauber und die alten Werte-Passiva sind abgeschaltet, nicht gelöscht.
  - **Level-ups: weniger und größer** (Nutzerentscheidung 28.11.): Die XP-Kurve wird gestreckt, sodass der volle Build (3 × 9 + 3 × 9 Stufen plus 5 Waffenkarten = 59 Wahlen statt 113) weiter gegen Minute 30 fertig ist; Talentpunkte kommen dafür in kürzeren Stufenabständen.
  - ~~Die gesamte Kampfkraft eines vergleichbaren Builds bleibt etwa auf dem bisherigen Niveau;~~ (galt für den Wechsel auf drei Plätze; seit 15.12. sind die Fähigkeiten bewusst stärker, Nutzer: „alle nicht mächtig genug“, Abschnitt „Fähigkeiten (Ü7)“) Nicht pauschal verdoppeln, sondern Abklingzeit, Trefferzahl, Fläche, Einzelziel und Einsatzhäufigkeit berücksichtigen.
- **Passive Fähigkeiten neu, auf Unterstützung und Überleben ausgerichtet:** Heilung (über Zeit, bedingt, nach Ereignissen), Schilde (absorbieren; zerbrechen mit Explosion oder Heilung), Kontrolle (verlangsamen, zurückstoßen), Begleiter.
  - **Begleiter** haben eine Identität und passen zum Biom (z. B. Hirschgeist im Wald, Fee anderswo); sie verursachen Schaden, verlangsamen, heilen oder schützen.
  - **Nichts davon darf das Spiel trivialisieren:** Abklingzeiten, begrenzte Mengen, bedingte Auslöser. Offensive Builds machen mehr Schaden und sind verwundbarer, defensive umgekehrt. Kontrolle und Begleiter umgehen keine Bossmechanik.
- **Sprung und Ausweichen im Talentbaum:** Weite, Kontrolle, Landung, Distanz, Erholung. Eine Rolle wird nicht unnatürlich gestreckt. Bewegungstalente hängen nicht an einem Zeitpunkt im Run.
- **Charaktermenü mit großen Elementarkugeln:** zeigt entdeckte Elemente, Partikelstand, freigeschaltete, aktive und noch erwerbbare Versionen; große Knoten sind hervorgehoben, der Elementwechsel ist sofort sichtbar. Eigene Gestaltung in der vorhandenen Oberfläche, keine kopierte fremde UI.

**IMPLEMENTED (28.11., Ist in [[Fortschritt & Ausrüstung]])**
- Elementarpartikel statt Münzen in allen drei Leveln, mit Erfahrung und dauerhaftem Bestand; ~~Anzeige des Bestands im HUD~~ (seit 25.12.2026 nur im Talentfenster); Bosse zerfallen in große Partikel.
- Sieben Elemente mit eigener Grafik; Versionen gibt es für Feuer, Eis und Blitz.
- Ein großer Knoten je Klasse (Waffenkern) mit erwerbbaren, dauerhaft besessenen und frei wechselbaren Elementarversionen.
- Drei Auto-Hit-Archetypen für alle Klassen: Glut (langsam, schwer, Entzünden, Explosion), Frost (Unterkühlen, Einfrieren, Zersplittern), Sturm (Überspringen auf zwei weitere Gegner).
- Bewegungstalente als kleine Knoten im allgemeinen Baum: „Weiter Sprung“ und „Gewandte Rolle“ (Sprungweite, Erholung, Ausweichdistanz); die Rolle wird nicht zeitlich gestreckt.
- Elementarkugeln im Charaktermenü: je Element eine große Kugel mit Bestand, Füllstand und dem Zustand der Version des Waffenkerns; der große Knoten leuchtet in der Farbe der aktiven Version, ein Wechsel ist sofort sichtbar.

- **Fähigkeiten (Ü7, Ist in [[Zauber & Runen]]):** drei aktive Plätze, automatisch ausgelöst (Ziel: nächster Gegner, Feuerball: dichteste Gruppe); Pool Feuerball, Kettenblitz, Frostnova, Sternenfall, Gravitationsbrunnen, Sonnenurteil ~~mit längeren Abklingzeiten und mehr Wirkung je Einsatz~~. **Seit 15.12.2026 (Nutzer nach dem Spieltest, ohne Gegner zu ändern: „Das Hauptproblem ist, dass die viel weniger Cooldown brauchen … Wenn die auf 9 sind, dann müssen die alle jeweils so fast einen halben Bildschirm treffen … Kettenblitz muss weitergehen, die Lawinen, Feuer, das muss alles weiterrollen, vor allem Fächer … Sachen, wo nur One-Time-Use sind … müssen dementsprechend auch viel mehr Schaden machen“):** kurze Abklingzeiten (meist etwa halbiert), damit die drei Plätze fast ständig kommen und sich zwei Elemente innerhalb der 4 s eines Zustands treffen; auf Rang 9 trifft jede Fläche etwa ein halbes Bild (270–320 px Radius, 287 px sind die Hälfte von 960 × 540); Kette, Welle, Fächer, Geschosse und Lanzen reichen weiter; ~~einmalige Treffer machen 1,5-mal so viel Schaden (Grundschaden und Kraftanteil), Dauerflächen behalten ihren Schaden je Takt;~~ (seit 16.12. gemessen, nächster Punkt) ein Boss nimmt von jeder Fähigkeit je Sekunde so viel wie vorher (`boss` im Katalog, `spell_boss_factor`), die Bosskämpfe bleiben, wie sie sind. Zahlen: Tabelle `TUNE` in `tests/tools/build_spell_v2_catalog.py`; Gegner unverändert.
- **Gleich stark (seit 16.12.2026, Nutzer: „Für balancing ausreichend testen mit botläufen. Alle Zauber messen und gucken, das alle ungefähr gleich stark sind, falls Zauber zu schwach, dann an den Schadenszahlen von den stärksten zaubern orientieren, trotzdem auf balancing achten, wenn etwas zb verlangsamt, darf es nicht so viel schaden machen, wie eine gleichwertige ähnliche Attacke, die nicht verlangsam usw. Drauf achten das alles einen kurzen Cooldown hat für schnelles Spiel trotz 3 Fähigkeiten“; Plan abgenickt: Bosse behalten ihren Schaden je Sekunde, reine Formen bekommen dasselbe Ziel wie ihre Fassungen):** Jede der 80 aktiven Fähigkeiten macht auf Rang 1 und Rang 9 etwa so viel Schaden wie die stärksten, an der Horde oder an einem Elitegegner, je nachdem, worin sie besser ist (gemessen mit Bots, [[Tests & QA]] „Messung der Fähigkeiten“). Nutzen kostet Schaden: leichte Kontrolle (Verlangsamen, Stoßen, Lähmen) −15 %, starke Kontrolle (Einfrieren, Festhalten, Ziehen) −25 %, Heilung oder Schild −20 %, zusammen höchstens −35 %. Abklingzeiten: Einzeltreffer 1–1,5 s, Nova 2 s, Regen 2,5 s, Flächen und Wirbel höchstens 3 s (Sonnenurteil 3 statt 7 s, Gravitationsbrunnen 3 statt 4,5 s); Wesen bleiben dauerhaft draußen (8 s Dauer, alle 6 s neu) und handeln alle 0,6 s. Die 40 passiven werden innerhalb ihrer Form angeglichen (Aura, Begleiter, Schritt, Wall; Schilde siehe [[Bugs & Ideen]]). Bosse nehmen je Sekunde so viel wie vorher. Wo mehr Schaden nichts ändert (ein Treffer tötet schon, wenige Ziele, auf Rang 9 eine Horde, in der ohnehin fast alles stirbt), entscheidet die Mechanik, nicht die Zahl: höchstens das Sechsfache der Werte vom 15.12.; solche Fähigkeiten stehen in [[Bugs & Ideen]] „Messung der Fähigkeiten“.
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
- ~~**Gewichtung je Level:** Wald Feuer und Blitz häufig, Eis selten; Sumpf Blitz und Eis; Aschenfrost Eis und Feuer.~~ Ersetzt am 30.11. durch die Elemente der Kampagne (je Akt drei, je Level höchstens zwei; [[Fortschritt & Ausrüstung]]). Ein Gegner hinterlässt genau einen Partikel in einem Element (ruhiges Bild, keine bunte Streuung).
- **Ein großer Knoten je Klasse zuerst** („Elementarkern“ der Startwaffe), erreichbar über den Klassenbaum; die bestehenden Knoten bleiben vorerst als kleine Knoten bzw. Altbestand.
- **Dash oder Kurzteleport statt Rolle** als große Bewegungs-Spezialisierung: optionale Idee des Nutzers, technisch und optisch zu prüfen.

**Offene Fragen**
- Kosten der Elementarversionen und Tempo der dauerhaften Progression (neue Designwerte, ungetestet).
- Zuordnung der Elemente zu künftigen Akten.

## Große Knoten, Auto-Hits 1–6, Fundorte und Ziele (Nutzeraufträge 29.11.2026)
**Teilweise ersetzt am 25.12.2026 (Nutzer):** Hiebe kommen nicht mehr aus großen Knoten, sondern von den Bossen der Minuten 10 und 20; Elementfassungen brauchen keinen Talentpunkt (oben „Runen in den Zaubern“).

Zwei Aufträge am selben Tag. Der erste setzte das Menü von Codex um (`FirstGame_ArtPack/ui/menu_style_tests_2026-11/KONZEPT.md`; die Bilder sind nur Beispiele). Der zweite, nach dem Spieltest des Nutzers, ersetzt Teile davon; ersetzt sind der Talentpfad „Hit 1 frei, 2–4 kaufen“ mit kleinen Knoten und die Zauber-Spezialisierung ([[DECISIONS]]).

**DESIGN (beschlossen)**
- **Zwei Knotengrößen mit getrennten Aufgaben:**
  - **Kleine Knoten** sind nur Werte: Leben, Rüstung, Regeneration, Tempo, Sammelradius, Abklingzeit, Krit, Sprung, Rolle, Waffenschaden, Reichweite, Angriffstempo. Keine Mechanik, keine Vorschau.
  - **Große Knoten** verändern den Auto-Hit und sind die einzigen Knoten, die ein Element annehmen. Nur sie haben eine laufende Vorschau. Sie kosten Talentpunkte wie jeder Knoten.
- **Auto-Hits 1 bis 6:** Jede Klasse beginnt mit einem Hit.
  - **Erster großer Knoten** (2 Ränge, je 1 Punkt, etwa mit dem dritten Talentpunkt erreichbar): jeder Rang gibt einen weiteren Hit (2, dann 3).
  - **Zweiter großer Knoten** (1 Punkt, etwa mit dem achten Talentpunkt erreichbar): Hits 4, 5 und 6. Die Folge läuft einmal 1–6 und wiederholt dann 4-5-6, solange man keinen Schaden nimmt. **Schaden unterbricht:** Die Folge beginnt wieder bei 1.
  - Ohne den zweiten Knoten setzt Schaden die Folge nicht zurück.
  - **Dritter und vierter großer Knoten (Soll seit 02.12.):** „Ladung“ und „Kombo 7–9 und Makellos“ ersetzen die Platzhalter „Stufe III“ und „Stufe IV“ vom 30.11. (Abschnitt „Fähigkeiten, Wahlränge und Kombo-Ladungen“).
- **Elemente nur an großen Knoten:** Jeder große Knoten trägt seine eigene Elementarversion; sie wirkt auf die Hits dieses Knotens (erster Knoten 1–3, zweiter 4–6). Kauf mit Partikeln, Besitz dauerhaft, eine aktiv, Wechsel kostenlos (wie am 28.11.). Ein Knoten ohne Rang wirkt nicht, auch wenn seine Version schon gekauft ist.
- **Zauber tragen keine Elemente** (Nutzerentscheidung nach dem Spieltest). Die Zauber-Spezialisierung vom Vormittag ist entfernt.
- **Fundorte und optionale Ziele je Run, Weltkarte auf Tab, Pausenmenü mit fünf Reitern:** wie am Vormittag umgesetzt ([[Karten & Etagen]], [[Oberfläche]]). Ruinen stehen als Kulisse aus dem Baukasten des Levels (`poi_kit`), damit jedes Level sie mit eigenen Teilen bekommt.
- **Ring** als siebter Ausrüstungsplatz.
- **Testhilfen im Reiter Optionen:** unverwundbar, jeder Treffer tötet, Talentpunkte geben (+10, +100) und wieder zurücknehmen. Nur für die laufende Sitzung, nie gespeichert; im HUD steht ein Hinweis, solange eine an ist.

**Die sechs Hits je Klasse (Namen im Spiel)**

| Klasse | 1 | 2 | 3 | 4 | 5 | 6 |
|---|---|---|---|---|---|---|
| Held | Hieb | Rückhieb | Schwerer Hieb | Rundumhieb | Wellenhieb | Sturmfinale |
| Arkanistin | Sternenbolzen | Sternensichel | Glyphenkreis | Sternenorb | Sternenfächer | Supernova |
| Waldläufer | Pfeil | Dreierschuss | Fünferfächer | Pfeilhagel | Siebenerfächer | Sturmhagel |
| Samurai | Schnitt | Stich | Fächer | Wirbel (seit 08.12.; vorher Doppelschnitt) | Gegenwirbel (vorher Durchstoß) | Sturmwirbel (vorher Fächersturm) |

Große Knoten: Klingenfolge / Klingensturm, Sternenfolge / Sternensturm, Pfeilfolge / Pfeilsturm, Schwertfolge / Klingentanz. Voraussetzungen: erster Knoten 2 Ränge des Schadensknotens der Klasse; zweiter Knoten der erste Knoten voll und 3 Ränge des Tempo- bzw. Flächenknotens.

**Platzhalterwerte (neu, ungetestet, kein Balancing)**
- Hits 4–6: Schwert Rundumhieb ×1,5, Wellenhieb ×1,3 mit Welle 60 %, Sturmfinale ×1,4 mit Welle 80 %; Arkanistin Fächer 3 × 90 %, Supernova Radius 190; Waldläufer Pfeile im Dreier 75 %, sonst 65 % je Pfeil, Sturmhagel 7 Wellen; ~~Samurai Doppelschnitt ×1,5, Durchstoß ×1,5 mit 1,5-facher Länge, Fächersturm ×1,4 mit Welle 70 %.~~ Samurai seit 08.12.2026: drei Schnitte rundum je ×0,6 ([[Klassen]] 3, „Drei Combos“).
- Der Waldläufer feuert in der neuen Folge öfter Salven als in der alten Zwölferfolge; die Schleife 4-5-6 ist bei allen Klassen deutlich stärker als die Folge 1–3.
- Samurai: Grundwerte der Schwertklasse, Reichweite 136 statt 116, Kette Schnitt 0,5 / Stich 0,7 / Fächer 0,8.
- Ring: Wertepool Krit, Angriffstempo, Abklingzeit, Elementarbonus, Power, Bewegungstempo.
- Fundorte und Ziele: ~~2 Truhen, 1 Ruine, 1 Elitewächter~~ seit 01.12. zwölf Orte je Lauf (Nutzer: „auf der ganzen Map etwas zu erkunden … schlag eine Zahl vor“), je einer in 4 × 3 Bereichen der Karte: 2 Truhen, 2 Ruinen, 2 Elitewächter, 2 Altäre auf Lichtungen (Segen 60 s: Angriffs- und Lauftempo), 1 Quelle (volles Leben und ein Magnet), 1 Schrein der Elemente (16 Partikel eines Elements), 2 Vorratslager (Trank und Bombe). Die Arten sind Vorlagen für weitere Karten; Bilder sind Platzhalter aus dem Baukasten. 2 Ziele mit je 600 Erfahrung des Spielstands, neu auch „Erkunde vier Orte“.
- **Wald dünner (01.12., Nutzer: „teilweise zu viel Bäume auf einmal“):** je Quadrat von 224 px bleiben höchstens zwei Bäume; um die neuen Orte entsteht eine Lichtung.

**IMPLEMENTED (29.11., Ist in [[Fortschritt & Ausrüstung]], [[Heldin & Klassen]], [[Karten & Etagen]], [[Oberfläche]])**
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
  - Ränge 7–9 steigern die Werte wie bisher (Rang 9 ohne Haki seit 05.12.). Ab Rang 6 zeigen die Effekte ihre stärkste Stufe. Erfahrung und Skalierung passt der Nutzer nach eigenem Testen an.
- **Bosse (Nutzerantwort 01.12.: „Bosse normal“):** Ein Wirken schadet einem Boss so viel wie ohne den großen Sprung (`spell_boss_factor` teilt Schadensfaktor und Zusatztreffer wieder heraus). ~~Die Haki-Stufe (×1,5) gilt wie bisher auch gegen Bosse.~~ *(Haki entfällt seit 05.12.)*
- **Talentbedienung:** Linksklick auf einen erlernbaren Knoten lernt sofort, Rechtsklick auf einen erlernten nimmt einen Rang zurück und erstattet den Punkt. Ein Rang geht nur, wenn kein erlernter Knoten ihn braucht. Keine Schaltfläche.
- **Elementwahl:** nur an den großen Knoten und erst, wenn alle ihre Ränge erlernt sind (ersetzt „ab dem ersten Rang“ vom 29.11. vormittags). Ein weiterer Klick öffnet den Ring; unbekannte Elemente sind ein neutraler Fragezeichen-Kristall; der Preis nennt die Partikelart; ein neues Element braucht einen zweiten Klick zur Bestätigung.
- **Vorschau:** zeigt die echte Fähigkeit mit Figur, Zeitleiste und Effektfunktionen des Spiels, nie Ersatzgrafik.
- **Elementarpartikel:** kleine Wolken aus Leuchtpunkten, keine Symbole. Wolken desselben Elements, die dicht beieinander liegen, verschmelzen (Erfahrung und Zählung addieren sich). Im Sammelradius strömen erst einzelne Punkte, dann alle zum Spieler.

## Fähigkeiten, Wahlränge und Kombo-Ladungen (Nutzerauftrag 02.12.2026)
**Ersetzt am 26.12.2026 (Nutzer, Abschnitt „Runen in den Zaubern“):** Plätze, Wahlränge 3, 6 und 9, Kombo-Abschluss, Kombo-Stufen, Ladungen der Samurai und Ladungspunkte gelten nicht mehr. Es gelten weiter: „Einfach, aber mit viel Kontext“, die Grundwirkung der Fähigkeiten in den Tabellen, festes Element je Zauber, Zustände und die Tabelle der Reaktionen; wo unten „Kombo-Abschluss“ oder „Combo-Hit“ steht, ist jeder dritte Hieb gemeint. Verlauf in Git.

Anlass: zweiter eigener Spieltest. „Es spielt sich auf jeden Fall besser“, aber: bei Minute 6 alle Attacken auf Rang 9, alles stirbt mit einem Treffer, danach gibt es nichts mehr zu lernen; die Level-ups mit drei Plätzen sind langweilig, die Zauber noch nicht interessant genug; es braucht viel mehr Monster ([[Kampf & Begegnungen]] 7). Drei Leben bleiben. **Ersetzt:** 3 + 3 Plätze (28.11.), „mehr Plätze oder mehr Auswahl: vielleicht später“ (30.11.), die Platzhalter-Knoten „Stufe III“ und „Stufe IV“ (30.11.), der feste Auto-Hit-Anteil von 30–40 % (30.11.; Frage a/b vom 01.12.).

**DESIGN (beschlossen, Nutzer 02.12.)**
- **Einfach, aber mit viel Kontext** (Nutzer: „simpel, aber trotzdem viel Kontext haben, viel machen, aber simpel bleiben“): Die Grundwirkung passt in einen Satz. Jede Fähigkeit reagiert auf etwas, das im Spiel ohnehin passiert: Laufen, Rolle, Stillstehen, Kombo-Abschluss, Tötungen, Eliten, Zustände anderer Fähigkeiten (brennend, verlangsamt, gefroren, markiert, im Sog). Zauber tragen weiter kein wählbares Element (29.11.); ihr Thema (Feuer, Eis …) ist Optik und Zustand.
- **Auto-Hits sind das Können, Zauber der Build** (beantwortet die Frage a/b vom 01.12.; Vorschlag des Agenten, vom Nutzer mit dem Plan angenommen): kein fester Schadensanteil mehr. Wer sauber spielt, macht mit Kombo, Ladungen und Entladungen deutlich mehr Schaden; wer oft getroffen wird, lebt von den Zaubern.
- **Bosse:** Entladungen treffen Bosse mit vollem Schaden, weil man sie sich durch sauberes Spielen verdient (Entscheidung des Agenten). Kontrolle (Einfrieren, Stillstand, Anlocken, Verlangsamen über die bekannten Grenzen hinaus) wirkt auf Bosse nicht.

**ENTWURF DES AGENTEN (02.12.2026; Grundlage der Umsetzung, Korrekturen des Nutzers gehen vor; Werte entstehen bei der Umsetzung)**

„Normale Gegner“ heißt ohne Eliten und Bosse.

*Aktive Fähigkeiten (lösen automatisch aus)*

| Fähigkeit (Thema) | Grundwirkung |
|---|---|
| Feuerball (Feuer) | Feuerkugel auf die dichteste Gruppe, Explosion |
| Kettenblitz (Blitz) | Ein Blitz springt von Gegner zu Gegner |
| Frostnova (Eis) | Eisring um dich, sobald Gegner nahe sind; friert normale Gegner kurz ein |
| Sternenfall (Licht) | Sternsplitter fallen auf Gegner in der Nähe |
| Gravitationsbrunnen (Dunkelheit) | Zieht Gegner zu einem Punkt zusammen |
| Sonnenurteil (Licht) | Nach kurzer Ladung schlägt eine Lichtsäule auf ein Ziel |
| **Klingenwirbel** (Wind, neu) | Drei Windklingen kreisen um dich; jeder Kombo-Abschluss schleudert sie kurz nach außen |
| **Frostlanze** (Eis, neu) | Eine Eislanze durchbohrt alles in einer Linie zum stärksten Gegner; Verlangsamte und Gefrorene nehmen doppelten Schaden |

*Passive Fähigkeiten (Überleben)*

| Fähigkeit (Art) | Grundwirkung |
|---|---|
| Erneuerung (Heilung) | heilt laufend; dreifach nach 4 s ohne Schaden |
| Splitterschild (Schild) | Schild; zerbricht er, explodiert er |
| Lebensschild (Schild) | Schild; zerbricht er, heilt er dich |
| Frosthauch (Kontrolle) | Kälte um dich verlangsamt; ein Frostpuls stößt zurück |
| Hirschgeist (Begleiter) | Sturmlauf durch die Gegner |
| Lichtfee (Begleiter) | heilt in Abständen; bei vollem Leben schießt sie |
| **Geisterschritt** (Ausweichen, neu) | Rollst du durch einen Treffer (perfektes Ausweichen), ist die Rolle sofort wieder bereit und du heilst ein wenig |
| **Dornenwall** (Kontrolle, neu) | Wer dich berührt, nimmt Schaden und wird zurückgestoßen (jeder Gegner höchstens einmal je Sekunde) |
| **Kriegeratem** (Heilung, neu) | Jeder Kombo-Abschluss heilt 1 Leben je getroffenem Gegner (höchstens 6) |
| **Bollwerk** (Stellung, neu) | Stehst du 0,8 s still, nimmst du 30 % weniger Schaden, bis du dich bewegst |
| **Moosgolem** (Begleiter, neu) | Ein Golem aus Moos und Stein zieht nahe normale Gegner auf sich; fällt er, steht er nach 12 s wieder auf |
| **Notwehr** (Lage, neu) | Unter 35 % Leben läufst du 20 % schneller, und deine Abklingzeiten laufen doppelt so schnell |

**DESIGN (beschlossen, Nutzer 02.12.2026 abends): Elemente der Zauber, Reaktionen, Fusion, Duo-Karten**
- Anlass: Nutzer: „Model Reaktion finde ich gut, will ich haben. Und Fusion mag ich eigentlich auch … die Ideen mit den Paaren quasi keine neuen Zauber, sondern Kombinationen, wenn der Schaden aufeinander trifft … wenn die Gegner eingefroren, geschockt oder verbrannt sind, dann die Affinität von der Waffe draufkommt, soll es immer den Effekt von einem Paar haben.“ Antworten auf die Rückfragen am selben Abend: jeweils die Empfehlung des Agenten.
- **Festes Element je Zauber** (ersetzt „Zauber tragen keine Elemente“ vom 29.11.; ein Wahlsystem an Zaubern gibt es weiter nicht): das Thema ist das Element. Feuer: Feuerball, Flächenbrand (seit 12.12., ersetzt die Glutspur). Eis: Frostnova, Frostlanze. Blitz: Kettenblitz, Donnerluchs (seit 13.12., ersetzt das Sturmtotem). Licht: Sternenfall, Sonnenurteil. Dunkelheit: Gravitationsbrunnen, Nachtraben (seit 13.12., ersetzen die Seelenernte). Erde: Lawine (seit 13.12., ersetzt den Bebenschritt). Wind: Klingenwirbel.
- **Zustände:** Ein Zaubertreffer hinterlässt den Zustand seines Elements: Brand (Feuer), Frost (verlangsamt oder eingefroren, Eis), Schock (Blitz), Markierung (Licht), Fluch (Dunkelheit), Erschütterung (Erde), Aufwind (Wind). Sie stehen sichtbar an der Silhouette (Leitbild G5, Kampf & Begegnungen 7); seit 05.12. färbt der Zustand den ganzen Körper in seinem Element, Eingefrorene sind ganz hellblau (Nutzer).
- **Ersetzt am 25.12.2026 (Nutzer): Zauber reagieren miteinander, die Waffe zündet nichts (oben „Zauber reagieren miteinander“).** Bis dahin galt: **Reaktion durch Zauber und Waffe (seit 15.12.2026, Nutzer nach dem Spieltest: „Die Elementreaktionen, die soll es ja immer geben. Die sollen ja doch nicht an Knoten geknüpft sein. Das ist nur 'ne Grundmechanik von meinem Spiel.“):** Trifft ein Zauber einen Gegner mit dem Zustand eines anderen Elements, geht die Reaktion des Paars mit dem Schaden dieses Treffers los und verbraucht den Zustand. Ein Gegner reagiert höchstens alle 1,5 s auf Zauber (neuer, ungetesteter Wert des Agenten, derselbe Abstand wie bei der Fusion); Paare ohne Reaktion überschreiben nur den Zustand. Der Abschluss mit Element zündet weiter wie im Folgenden. ~~Reaktion nur durch die Waffe:~~ ~~Trifft ein Auto-Hit mit der Element-Affinität seines großen Knotens …~~ **Seit 05.12. (Nutzer: „mit meinem nächsten Auto-Hit am besten immer der Dreier oder der Sechser, der Endabschluss, der muss das auslösen“):** Nur der Abschlusstreffer eines großen Knotens (Hit 3, 6, mit dem vierten Knoten auch 9) mit dessen Element löst auf einem Gegner mit dem Zustand eines anderen Elements die Reaktion des Paars aus und verbraucht den Zustand. **Seit 08.12.2026 (Nutzer: „der Mob hat den Zustand nicht mehr“, „die Färbung soll raus“):** Mit dem Zustand enden alle Element-Wirkungen auf dem Gegner (Brand, Verlangsamung, Schock, Einfrieren, auch was der auslösende Treffer selbst hinterlässt), und mit ihnen jede Färbung. Was die Reaktion danach selbst bewirkt (Dampf verlangsamt), bleibt. Eine Verlangsamung allein zeigt den Körper nicht mehr als Eis, nur das Einfrieren und der Frost-Zustand. Andere Hits und Abschlüsse ohne Element (Knoten nicht voll oder ohne Elementversion) lassen den Zustand stehen; er verfällt nach 4 s (Nutzer 05.12.: „nur mit Element, wie heute“). Der Moment des Zündens ist sichtbar: Körper blitzt auf und schwillt an, ein kleiner Funkenstoß springt ab, ~~der Name der Reaktion schwillt an~~ (seit 06.12. kein Name als Text, Nutzer) ([[Fähigkeiten, VFX & Audio]] 3). ~~Zauber zünden sich nicht gegenseitig. So werden die Talente (Element der großen Knoten) für die Zauber wichtig.~~ (ersetzt am 15.12., siehe oben) ~~Der Name der Reaktion steht kurz über dem Gegner;~~ Seit 06.12. erscheint kein Name als Text, man sieht die Reaktion an ihrem Effekt (Nutzer, Spieltest 17); eine Übersicht aller Paare steht im Pausemenü.
- **Reaktionen (Paare ungeordnet; Waffen-Elemente heute Feuer, Eis, Blitz):**

  | Paar | Reaktion | Wirkung |
  |---|---|---|
  | Feuer + Eis | Dampf | Eine Wolke bremst und schadet über einige Sekunden |
  | Feuer + Blitz | Überladung | Der Gegner explodiert und trifft seine Nachbarn |
  | Eis + Blitz | Splitter | Der Gegner zerspringt, Splitter fliegen weiter |
  | Feuer + Wind | Feuersturm | Ein Feuertornado (3D wie beim Drachen) zieht durch die Gegner |
  | Eis + Wind | Blizzard | Ein wandernder Schneesturm verlangsamt alles darin |
  | Blitz + Wind | Gewitterwolke | Eine Wolke folgt dir einige Sekunden und wirft Blitze |
  | Feuer + Erde | Magma | Der Boden wird für einige Sekunden zu Lava |
  | Eis + Erde | Gletscher | Eisstacheln brechen im Kreis aus dem Boden und halten fest |
  | Blitz + Erde | Erdung | Ein Entladungsring betäubt alle normalen Gegner in der Nähe kurz |
  | Feuer + Licht | Sonnenfeuer | Der Brand heilt dich, etwa so viel wie ein reiner Heilzauber (Nutzer 26.12., Klick „Schwächer machen“): in der Menge höchstens einmal je Sekunde |
  | Eis + Licht | Prisma | Lichtstrahlen brechen sich am Gegner zu drei weiteren |
  | Blitz + Licht | Richtspruch | Ein Blitz springt auf jeden markierten Gegner im Bild |
  | Feuer + Dunkelheit | Seelenbrand | Schwarze Flammen; stirbt der Gegner, springen sie auf Nachbarn |
  | Eis + Dunkelheit | Seelenfrost | Gefrorene kämpfen nach dem Tod einige Sekunden für dich |
  | Blitz + Dunkelheit | Leerenblitz | Der Blitz zieht die Gegner um das Ziel zusammen |
  | Wind + Erde | Sandhose | Eine Sandhose schleudert normale Gegner in ihre Nachbarn |
  | Wind + Licht | Lichtschwingen | Du wirst einige Sekunden schneller, deine Waffentreffer markieren |
  | Wind + Dunkelheit | Spuk | Normale Gegner in der Nähe fliehen einige Sekunden |
  | Erde + Licht | Bergkristall | Ein Kristall lockt normale Gegner an und zerspringt in Licht |
  | Erde + Dunkelheit | Erdgrab | Der Boden verschlingt schwer verletzte normale Gegner |
  | Licht + Dunkelheit | Finsternis | Gegner im Kreis nehmen mehr Schaden, du darin weniger |

  Die sechs Paare ohne Feuer, Eis oder Blitz sind seit 18.12.2026 gebaut (K72; Entwurf vom 11.12.: [[Formen & Elemente]] Abschnitt 5). Bosse: Reaktionen schaden ihnen, Kontrolle (Betäuben, Zusammenziehen, Festhalten) wirkt auf sie nicht.
- ~~**Fusion auf Rang 9 (Vorbild HoloCure):**~~ **Entfallen am 25.12.2026 (Nutzer, oben „Zauber verschmelzen nicht mehr“).** Bis dahin galt: Stehen zwei Zauber verschiedener Elemente auf Rang 9, kann im Level-up eine Fusionskarte kommen. Präzisiert 05.12. (Nutzerfrage): Die Karte liegt bei jedem Stufenaufstieg auf dem letzten Platz, solange ein solches Paar da ist; nimmt man sie nicht, kommt sie wieder. Jedes Paar fusioniert einmal und bleibt den Lauf über fusioniert; eine fusionierte Fähigkeit fusioniert nicht noch einmal. Es braucht ein Paar mit Reaktion (heute mit Feuer, Eis oder Blitz). Mit 3 aktiven Plätzen sind höchstens 2 Fusionen und eine einzelne Fähigkeit möglich; die Idee „3 × 2 Fusionen“ (Fusionsplatz oder 4 Plätze) hat der Nutzer am 05.12. nicht gewählt („so lassen“). Die Fusion vereint beide in einem Platz (der zweite wird frei), wirkt wie beide zusammen und löst ihre Paar-Reaktion selbst aus, ohne Waffe. Gilt für aktive Zauber. **Seit 03.12. (Nutzer):** Das Icon setzt sich aus beiden Zauber-Icons zusammen (links und rechts, goldener Strich in der Mitte, Elementzeichen); ~~die Karte nennt Herkunft („aus Kettenblitz + Feuerball“), beide Elemente und die Reaktion, Einzelheiten erscheinen beim Überfahren mit der Maus.~~ ~~Seit 08.12.2026 (Nutzer: „Nach der Fusion zeigt die Karte nur die neue Fähigkeit“): Die Fusion ist eine neue Fähigkeit und heißt wie ihre Reaktion („Überladung“, Art „Fusion“). Ihre Karte zeigt das Icon, die Gleichung der Reaktion und deren kurze Zeile; die zwei alten Fähigkeiten stehen nur klein als Herkunft darunter. Zeigt man auf eine davon, erscheint ihre eigene Karte (Spieltest 05.12., Punkt 12). Keine Erklärung, wie eine Fusion entsteht, keine Beispiele, kein Satz zum geteilten Platz.~~ (gilt nur noch in der GameMaker-Vorlage). **Seit 22.12.2026 (Nutzer, Godot-Fassung):** Eine Fusion heißt nach ihren beiden Zaubern („Feuerball + Hagelschlag“), überall gleich (Karten, Pause, Meldung, Schadensmesser), denn die Reaktion gibt es auch ohne Fusion. Die Karte sagt, was die Fusion bringt; die Reaktion steht klein darunter („Zuendet: Dampf“ mit ihrer kurzen Wirkung). **Eine Fusion ist ein Zauber (Nutzer 22.12.2026, Godot-Fassung):** Beide lösen zusammen aus, mit einer gemeinsamen Abklingzeit in der Mitte beider („Mittelmaß“). (1) Zauber, die um die Heldin fliegen oder rund um sie wirken, bleiben immer bei ihr und sind der erste; an ihrem ersten Treffer löst der andere aus. (2) Wirken beide um sie, starten sie gleichzeitig bei ihr. (3) Sonst fliegt der erste wie gewohnt und der zweite entfaltet sich dort, wo er trifft. (4) Ist niemand in der Nähe, löst der andere nach kurzer Zeit von ihr aus. Beide behalten ihren vollen Schaden; der schnellere löst zwischendurch einmal mehr mit aus, damit er so oft kommt wie allein (keine Fusion soll deutlich schlechter sein als beide Zauber getrennt). **Ränge der Fusion** (+8 % Reaktionsschaden, Wahlen auf 3, 6, 9) kommen erst, wenn alle Plätze belegt und alle anderen Zauber auf Rang 9 sind.
- ~~**Gabe** (vorher „Duo-Karte“, Vorbild Hades)~~ entfallen am 26.12.2026 (Nutzer, oben „Zauber reagieren miteinander“).
- **Lesbarkeit (Nutzer: „ob es irgendwann zu viel wird“):** Plätze ~~bleiben 4 + 4~~ seit 04.12. 3 + 3; Zustände an der Silhouette, ~~Reaktionsname über dem Gegner~~ **seit 06.12. kein Name als Text, die Reaktion zeigt sich nur am Effekt** (Nutzer, Spieltest 4 und 17), Übersicht im Pausemenü. Danach gründlicher Durchgang über die ganze Oberfläche (Nutzer: „die ganze UI mit allen Sachen nochmal anpassen … auf hohem Niveau“), sobald alle neuen Systeme stehen.
- **Lesbar wie eine Sammelkarte (Nutzer, Spieltest 08.12.2026):** Symbole zuerst, der Text ergänzt nur; wer den Text einmal gelesen hat, erkennt später am Symbol, was passiert. Gilt für Zauber, Reaktionen, Fusion und Talente.
  - **Reaktion als Gleichung:** Eine Reaktion ist eine Grundregel zweier Elemente, unabhängig von der Fähigkeit. Sie steht überall gleich: `[Feuer] + [Eis] = [Dampf]` mit den Elementsymbolen, darunter eine kurze Zeile („Wolke, bremst und schadet“). Manches soll der Spieler selbst herausfinden; das Bild der Reaktion erklärt den Rest. Die Wirkungen der Tabelle oben bleiben.
  - **Elementfenster:** unter dem Kreis der Elemente eine Regel in zwei Sätzen (seit 15.12.: „Zauber hinterlassen ihr Element. Trifft ein Zauber oder Combo-Hit mit einem anderen Element, zündet die Reaktion.“), darunter die eigenen Reaktionen als Gleichungen. Die Linie zwischen zwei Elementen zeigt beim Überfahren nur die Gleichung und die kurze Zeile, ohne „Deine Kombination“ und ohne Fusionsteil.
  - **Symbole:** 21 Reaktionen, Fusion, Combo-Hit und ein festes Vokabular der Wirkungen (Fläche, Kette, Explosion, über Zeit, Verlangsamen, Betäuben, Festhalten, Zusammenziehen, Heilen, Begleiter, Geschosse) zeichnet Codex (`FirstGame_ArtPack/ui/AUFTRAG_CODEX_SYMBOLE_REAKTIONEN_2026-12.md`). Bis zum Einbau der gelieferten Symbole steht an ihrer Stelle der Name. Jede Fähigkeit und jede Fusion hat ihr eigenes Symbol in 64 × 64 px (Nutzer 18.12.2026). Seelenbrand soll ohne Text verständlich werden (Nutzer: „zu komplex“); seine Wirkung bleibt.

**Stand der Umsetzung:** vier Plätze (seit 04.12. drei), die zwölf neuen Fähigkeiten und die Wahlränge aller 24 sind seit 02.12. im Spiel ([[Zauber & Runen]]; seit 12.12. ohne die Glutspur: elf und 23); die Kombo-Ladungen folgen (Roadmap K31). Abweichung vom Entwurf: Lebensschild Rang 6 A ist „Dornenschild“ statt „Geteilt“.

### Spieltest 04.12. abends (Nutzer)
Anlass: dritter eigener Spieltest. Bei Minute 11 schon 2,48 Mio. Schaden, „der Held ist viel zu stark“; das Tempo der Stufen ist bei Minute 14 in Ordnung. Gegner kommen zu langsam nach und sterben zu schnell (Folgen für Gegner: [[Kampf & Begegnungen]] 7).
- **Plätze:** je **3 aktive und 3 passive** (ersetzt 4 + 4 vom 02.12.). Ein voller Build braucht damit 6 × 9 = 54 Aufstiege.
- ~~**Haki bleibt** auf Rang 9 (das Entfernen hat der Nutzer im selben Gespräch zurückgenommen).~~ *Ersetzt 05.12.2026: Haki ist ganz raus (oben „Rang 9 ohne Haki“).*
- ~~**Reaktionen bleiben beim Auto-Hit**~~ (ersetzt am 15.12. und 25.12.2026, oben „Zauber reagieren miteinander“; Nutzerentscheidung auf die Frage, ob Zauber untereinander reagieren): Zauber markieren ihr Ziel mit ihrem Element, nur ein Auto-Hit mit dem Element seines großen Knotens löst die Reaktion aus; Fusionen lösen ihr eigenes Paar aus.
- **Begleiter mit Abstand und eigenem Weg:** Begleiter laufen eigenständig zu wechselnden Plätzen rund um den Helden (nie vor ihm) und kommen zurück, wenn er sich entfernt. Der Hirschgeist hält 80–150 px Abstand, wandert ständig und ist zwei Drittel so groß wie bisher („der muss nicht bei mir sein“); Lichtfee, Moosgolem und Fuchs halten ebenfalls mehr Abstand. „Großer Hirsch“ wird nicht mehr vergrößert gezeichnet (eine Pixelgröße, [[Fähigkeiten, VFX & Audio]] 3); die Wahl wirkt über den Sturmlauf.
- **Anzeige der Wahl:** Beim Überfahren einer Fähigkeit im HUD stehen die gewählten Wahlränge im Hinweis.
- **Zauber-Reiter (Nutzer: „das kann man eigentlich halbieren“):** Die Beschreibung belegt die halbe Breite. Daneben ein **Elementfenster**: die sieben Elemente im Kreis, eigene leuchten (Zauber und Auto-Hit), Linien für die Reaktionen (kräftig für die eigenen), eine Liste der Reaktionen und beim Überfahren eine Erklärung je Element. Jede aktive und passive Fähigkeit trägt ihr Elementzeichen. Gestaltung im Stil des Menüs durch den Agenten (Nutzerwahl), keine persönliche Freigabe.
- **HUD:** ~~Der Elementvorrat unten rechts zeigt die Elementzeichen statt loser Pixel~~ ersetzt am 10.12.2026 durch die Elementkugeln (Abschnitt „Formen und Elementkugeln“, Anzeige). Die Auto-Hit-Leiste zeigt nur die freigeschalteten Hits und wächst mit jedem großen Knoten.
- **Ausrüstung:** Ein kleiner grüner Pfeil nach oben unten rechts an einem Gegenstand im Beutel, der besser ist als der getragene (gleiche Bewertung wie der automatische Tausch).
- **Optionen:** Anzeige mit drei Stufen: Fenster, Vollbild, Vollbild im Fenstermodus (randloses Vollbild).
- **Frage Vampire Survivors / Hades** (Nutzer: Gegner stärker, je mehr man getötet hat): beide Spiele steigern die Gegner über Zeit und Wahl (Fluch, Hitze), nicht über getötete Gegner, weil das gutes Spielen bestraft. Gewählt: mehr Dichte und Leben nach Stufe des Helden ([[Kampf & Begegnungen]] 7).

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
- **Zustand pro Run:** seit 15.12. die erlernten Knoten des Netzes (`global.talent_nodes`), daraus abgeleitet `global.talent_ranks` (id → Rang), `talent_points`, `talent_spent`, `talent_earned`. Der Cache `talent_cache` summiert Rang × Wert aller Knoten aus dem Allgemein-Baum und dem Baum der aktuellen Klasse.
- **Regeln:**
  - `talent_block_reason(id)` liefert `""` oder einen lesbaren Grund: fremde Klasse, maximaler Rang, Voraussetzung fehlt, keine Punkte. Seit 15.12. statt „Voraussetzung fehlt“: nicht mit dem Kompass verbunden oder der große Knoten davor fehlt.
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
- **Bots:** `talent_bot_invest()` verteilt Punkte deterministisch, erst im Klassenbaum, dann im Allgemein-Baum; seit 15.12. entlang des Netzes, zuerst die großen Knoten in ihrer Reihenfolge, jeweils über den kürzesten Weg. Das nutzen nur die QA-Simulationen.

### Oberfläche

**Seit 29.11. (Menü von Codex):** Escape öffnet das Pausenmenü mit den Reitern Status, Ausrüstung, Zauber, Talente, Optionen; Taste **T** öffnet es direkt im Reiter Talente, Tab die Weltkarte (seit 26.12.2026 die Umrisskarte, bei ihr läuft das Spiel weiter). Das Spiel pausiert. Ablauf und Gestaltung: Abschnitt „Große Knoten, Auto-Hits 1–6, Fundorte und Ziele“ oben und [[Oberfläche]].
- **Marker und Minimap (Nutzer, Spieltest 22 und 23, Soll seit 07.12.):** Auf der Umrisskarte (Tab) setzt ein Rechtsklick einen Marker oder nimmt den unter dem Zeiger weg, auf der Minimap ein Linksklick und ein Rechtsklick; am Pad zeigt der rechte Stick, sein Druck setzt oder entfernt (seit 26.12.2026; bis dahin Linksklick auf die Weltkarte). Bis zu fünf Marker, jeder in eigener Farbe; ein sechster verdrängt den ältesten. Im Lauf steht ein Marker im Bild an seinem Platz, für einen außerhalb zeigt ein Pfeil in seiner Farbe am Bildrand dorthin. Marker gelten für den Lauf und das Level, in dem sie gesetzt wurden. Die Minimap (seit 10.12.2026 oben rechts, HUD nach Konzept A) ist die Umrisskarte im Kleinen, der Held in der Mitte ([[Visuelles Leitbild & Animation]] 2 „Umrisskarte“).
- **Knotenzustände:** gesperrt (dunkler Orb), verfügbar (Goldrand), investiert (Klassenfarbe). Große Knoten sind doppelt so groß, tragen einen zweiten Ring, ~~ihre Ränge~~ (seit 15.12. ist Rang 2 ein eigener Knoten daneben) und die Aufschrift „Hit 2-3“ bzw. „Hit 4-6“ und leuchten in der Farbe der aktiven Version.
- ~~**Verbindungen** nur innerhalb eines Bereichs; Voraussetzungen aus anderen Bereichen nennt die Detailkarte („Braucht: …“).~~ Seit 15.12. verbinden die Linien des Netzes auch die Bereiche; die Detailkarte nennt „Braucht: einen erlernten Nachbarn“ oder den großen Knoten davor.
- **Detailkarte:** Name, Wirkung jetzt und im nächsten Rang, fehlende Voraussetzungen, Talentpunkte und Kosten; der Knopf nennt den Grund, wenn nicht gekauft werden kann. Große Knoten zeigen dazu ihre Hits und eine laufende Vorschau; im Ring der Elemente Partikel und Preis der gewählten Version.
- **HUD:**
  - „Talentpunkte: N [T]“ neben der Stufe
  - Einblendung „+1 Talentpunkt (Stufe 8) – [T]“
- **Schadensmesser (Nutzer 17.12.2026, K70, Vorbild: die Schadensmesser-Add-ons in World of Warcraft):** je Quelle eine Zeile mit Gesamtschaden, Schaden pro Sekunde (seit ihrem ersten Treffer) und Anteil: Waffe, jede Fähigkeit, Entladungen, Reaktionen. Seiten Schaden, Heilung und Schutz (abgewehrter Schaden). ~~Klein im HUD oben links (die fünf stärksten, Taste M).~~ Seit 26.12.2026 (Nutzer) nicht mehr im Spiel, sondern nur links auf der Umrisskarte, dort schöner und ausführlicher, ohne Text beim Darüberfahren; außerdem groß im Reiter Status der Pause und neben dem Abschlussbild.

**Werte, Details, Testhilfen (Nutzerauftrag 01.12.2026, umgesetzt am selben Abend):**
- Links neben dem Baum stehen die Werte wie im Reiter Ausrüstung (im Lauf die Figur, darunter alles, was die Talente zusammen geben). Die Spalte lässt sich einklappen; dann füllt der Baum die ganze Fläche (Abgleich mit dem Konzept unten; vom Nutzer am 02.12. bestätigt, Standard offen).
- **Zoom (Nutzer 02.12.2026):** Man kann im Talentfenster hinein- und herauszoomen, für einen besseren Überblick: Mausrad bzw. RT / LT um den Zeiger, vom ganzen Baum bis dreifach; gezoomt verschiebt Ziehen auf einer freien Stelle die Karte.
- **Controller (Nutzer 02.12.2026):** Mit dem Controller lässt sich jedes Talent einzeln anwählen (Stick oder Steuerkreuz springen von Talent zu Talent, A erlernt, X verlernt). Controller und Maus funktionieren beide, jeder mit eigenem Zeiger; der Stick bewegt nie den Mauszeiger ([[Leitbild]] G7).
- **Shift hält das Fenster eines Knotens fest.** Die Maus kann hineinfahren; jede Zeile (Auto-Hits wie Doppelschnitt, Durchstoß, Fächersturm und jeder Wert) öffnet ein eigenes Fenster mit Beschreibung, Schaden und Bedingungen (etwa „ein Treffer setzt die Folge auf Hit 1 zurück“).
- **Testhilfen (nur in Entwicklungsbuilds):** Testpunkte geben und zurücknehmen stehen in der Werte-Spalte (nicht mehr im Reiter Optionen). Im Testmodus sind alle Elemente unbegrenzt und bekannt, und jeder Testmodus hat Talent-Voreinstellungen: Punkte am Ende von Akt 1, 2, 3 (25, 50, 75; Schätzung) oder alle Talente. Die großen Knoten kommen dabei immer zuerst.

**Entwurfsrichtung für den Talentbaum (Nutzerwahl 01.12.2026; erste Fassung am selben Abend umgesetzt, nicht persönlich abgenommen):** Der Baum füllt die gesamte Talentfläche; Detailinfos erscheinen ~~als kompakte Karte direkt im Baumfeld statt in einer festen Seitenhälfte~~ **seit 06.12. (Nutzer, Spieltest 14) in einem festen Fenster am rechten Rand des Feldes: was der Knoten macht oben, das Video darunter, nicht mehr am Knoten; liegt der Knoten selbst dort, steht das Fenster links.** Unter dem Feld stehen Talentpunkte, Kontostufe mit der Erfahrung bis zum nächsten Talentpunkt und die Elementarpartikel je Element mit dem runden Partikelsymbol (Nutzer, Spieltest 2 und 15). Im Lauf ist das Fenster eine Übersicht und sagt, dass Talente und Elemente im Titelmenü gewählt werden. Die Anordnung folgt Entwurf 1, Hintergrund und feine, verzweigte Verbindungslinien Entwurf 3. Kleine Knoten bleiben schlichte Orbs und zeigen beim Hover einen knappen Tooltip. Nur mittlere und große Knoten sind grafisch ausgearbeitet; die großen Orbs orientieren sich an Entwurf 1. Das Konzeptbild ist eine Stil- und Layoutreferenz, keine Vorlage für Text, Knotenbestand oder pixelgenaue Übernahme: Talentbaum-Mix 1+3.

**Umsetzung des Baums (01.12.2026, `scripts/talent_tree_v4`):** dunkle Sternenkarte mit Kompass in der Mitte, feine geschwungene Goldlinien, kleine Knoten als Perlen, mittlere mit Symbol im Goldrand, große mit doppeltem Rand, vier Spitzen und Schein; die Anordnung ist strahlenförmig (jeder Bereich ein Viertel um den Kompass, tiefere Knoten weiter außen). Die Detailkarte ist dunkel und sitzt im Baumfeld. ~~Ein vom Nutzer übergebenes Editor-Layout ersetzt die berechnete Anordnung seiner Klasse (`talent_layout_live`).~~ Seit 15.12. kommen Anordnung und Linien aus dem Netz (oben „Talentbaum“); eine Übergabe aus dem Editor arbeitet der Agent dort ein.

**Überarbeitung des Baums (Nutzerauftrag 03.12.2026, freie Hand beim Aussehen, Funktion unverändert):** „Die großen Knoten haben das Bild so viereckig drin … alle Sachen zu nah beieinander, unübersichtlich.“ Seitdem:
- **Medaillons:** Mittlere und große Knoten zeigen ihr Bild kreisrund zugeschnitten (der gemalte Rahmen des Icons bleibt außen vor), gefasst von einem Goldrand; gesperrte Knoten grau und gedämpft, erlernte mit hellem Innenrand und Schein, große mit Zierring, vier Spitzen und Element-Farbe. Das Bild in der Infokarte ist ebenfalls rund.
- **Anordnung als Sternbild-Baum (seit 15.12. ersetzt durch das Netz):** Jeder Bereich ist ein Sektor um den Kompass, so breit, wie seine Äste es brauchen, und zu seiner Ecke gedreht (Kampf oben links, Magie oben rechts, Bewegung unten links, Überleben unten rechts). Jeder Ast behält seinen eigenen Winkelbereich (der schwerste in der Mitte), damit sich Linien nicht kreuzen; entlang eines Asts halten die Knoten nach ihrer Größe Abstand, und jeder Ast reicht bis an den Rand des Felds. Die Kette der vier großen Knoten läuft wie im Konzept in die Kampf-Ecke hinaus.
- ~~Ein vom Nutzer übergebenes Editor-Layout ersetzt die berechnete Anordnung weiterhin.~~ Seit 15.12. nicht mehr (Netz).

**Talentbaum-Editor (Nutzeranforderung 01.12.2026; erste Fassung am selben Abend umgesetzt, im Titelmenü „Talentbaum-Entwurf“, nur Entwicklungsbuilds):** Als separater Entwurfsmodus im Spiel soll er alle Klassenbäume bearbeiten können, ohne Talentwirkungen, Kosten oder den aktiven Spielbaum zu verändern. Jede Klasse ist aufklappbar. Eine Vorlage setzt alle vorhandenen Knoten zunächst auf „klein“ (seit 15.12. ist die Vorlage das Netz der Klasse mit Linien und Größen); der Nutzer kann Knoten auf der Fläche frei verschieben und ihre Darstellungsgröße in klein, mittel oder groß ändern. Drei ein- und ausklappbare Leisten enthalten die vorhandenen Knoten nach Größe; beim Öffnen einer Leiste erscheinen Suchfeld und Filter nach Werten/Attributen. ~~Die Fläche zeigt feine, zurückhaltende Hilfslinien des Vorlagenlayouts;~~ als echte Verbindungen gelten nur die vom Nutzer ausgewählten Knotenpaare (seit 15.12. sind die Linien des Netzes vorausgewählt). Ein Übergabe-Button erzeugt eine lesbare, kopierbare Layoutbeschreibung samt strukturierten Daten (Klasse, Knoten-ID, Größe, Position, Verbindungen), die in den nächsten Claude-Code-Prompt übernommen werden kann. Er löst keinen externen Prompt selbst aus. Platzieren und Auswählen erhalten einen kurzen, dumpfen, leisen Klickton unter Beachtung der Effektlautstärke.

### Talentdefinitionen

Maßgeblich ist `talent_definitions()` in `scripts/talents/talents.gml` (Stand 29.11.): 10 allgemeine kleine Knoten, je Klasse 4–5 kleine Knoten und 2 große. Die Tabellen der 33 Talente vom 24.11. sind damit überholt; ihre Mechanik-Knoten (Wellenfinale, Sturmangriff, Blutrausch, Sternenkunde, Bannkreis, Supernova, Breite Salve, Dichter Hagel, Sturmköcher, Überlebenswille, Klingensturm) sind entfernt oder in den Hits 4–6 aufgegangen (Abschnitt „Große Knoten, Auto-Hits 1–6“).

| Baum | Kleine Knoten (Wert je Rang) |
|---|---|
| Allgemein | Zähigkeit (+6 Leben), Leichtfüßig (+3 % Tempo), Sammlerblick (+12 px), Schutzhaut (+0,4 Rüstung), Zweiter Atem (Rolle 0,1 s früher), Konzentration (−2 % Abklingzeit), Lebenskraft (+0,15 Leben/s), Glückstreffer (+2 % Krit), Weiter Sprung, Gewandte Rolle |
| Held | Klingenschärfe (+6 % Schaden), Weiter Schwung (+6 % Reichweite), Kampfrhythmus (+4 % Tempo), Eiserne Haltung (+0,5 Rüstung) |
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
  - Die Seltenheit folgt den Gewichten des Levels: Level 1 nur weiß, Gelb ab Level 3, Legendär ab Level 5 (`equipment_config`, [[Fortschritt & Ausrüstung]]).
  - ~~Hauptboss 2 Gegenstände, einer mindestens selten; Miniboss 1, mindestens magisch; normale Gegner 0,3 %~~ (bis 30.11.).
- **Aufnahme:**
  - Man läuft darüber (34 px). Ein leerer Slot wird angelegt. Ist der Fund **klar besser** als das Angelegte (höhere Seltenheit oder mindestens 20 % höhere Wertsumme), wird er direkt angelegt und das alte Teil kommt in den Rucksack. Ein gewöhnliches altes Teil wird bei vollem Rucksack verworfen. Alles andere geht in den Rucksack (8 Plätze). Ist der voll, bleibt der Gegenstand liegen und es erscheint ein Hinweis.
  - **Rucksack 99 Plätze** (Nutzer 03.12., vorher 18), als Raster mit Scrollen.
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
  - Ausrüstung im Reiter „Held“ der Pause (seit 26.12.2026, vorher „Ausrüstung“). Die HUD-Leiste mit den sechs Plätzen ist seit 28.11. entfernt (Nutzerauftrag).
- **Sichtbarkeit am Charakter (seit 24.11.2026):**
  - Ausrüstung ändert das Aussehen der Figur nicht, seit 29.11. auch die Waffe nicht (sie gehört zur Zeichnung der neuen Figuren); alle Teile wirken über ihre Werte ([[Visuelles Leitbild & Animation]] 5.5a).
  - Der Talisman ist nicht sichtbar.
  - Details und Grenzen: [[Heldin & Klassen]].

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
