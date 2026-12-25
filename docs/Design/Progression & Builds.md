---
tags: [design, verbindlich, progression, talente, ausruestung]
updated: 2026-12-25
status: verbindlich (Fachgebiet Progression); Talent- und Ausrüstungsteil bis 24.11. unter DESIGN/TALENTS_AND_EQUIPMENT.md
---
# Progression & Builds

Rang 2 unter [[Leitbild]]. Technik: [[Godot-Fassung|Talente]], [[Godot-Fassung|Ausrüstung]], [[Godot-Fassung|Zauber & Passiva]], [[Godot-Fassung|Progression & Level-up]].

## Grundsätze der Progression (Soll)

- **Build-Tiefe nach dem Vorbild Path of Exile:**
  - Synergien zwischen aktiven Zaubern, Passiva, Talenten und Ausrüstung;
  - unterschiedliche Spezialisierungen;
  - bedeutsame Entscheidungen statt reiner Zahlenschritte.
  - Kein Talentsystem, das alle Klassen gleich macht (Auftrag 24.11.).
- **Fähigkeiten (seit 02.12., Abschnitt „Fähigkeiten, Wahlränge und Kombo-Ladungen“):** 12 aktive und 12 passive im Angebot, Stufe 1–9, je 3 Plätze (seit 04.12. abends, Abschnitt „Spieltest 04.12. abends“; 02.–04.12. je 4), Wahlränge auf Rang 3, 6 und 9; aktive lösen automatisch aus (Nutzerentscheidung 28.11. nach dem ersten Spieltest, „per Taste“ vom selben Tag ist zurückgenommen), siehe Abschnitt „Elementarsystem, Talentknoten und Fähigkeiten“. Die früheren 18 + 18 mit je 6 automatischen Plätzen sind abgeschaltet. Der Spieler kann einen gewünschten Build gezielt verfolgen, ohne dass jeder Run gleich verläuft (Auftrag 22.11.).
  - **Vorgesehen, aber noch nicht umgesetzt:** Rerolls und weitere Auswahlmechaniken.
  - **Wird ersetzt (Nutzer 09.12.2026 abends):** Angebote als neutrale Formen, das Element kommt aus den Elementkugeln (Abschnitt „Formen und Elementkugeln“); bis zum Umbau gilt das Obige. **Seit 24.12.2026 (Nutzer):** Angebote sind fertige Fähigkeiten mit Element, die Kugeln schmieden nur noch um (Abschnitt „Elementarbehältnisse, Elementarkonto und Fusion“).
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
  - **Kampagne (Nutzerentscheidung 30.11.2026, umgesetzt am selben Tag):** Auch die Ausrüstung bleibt dauerhaft, je Spielstand und Klasse ([[Godot-Fassung|Ausrüstung]]). Fähigkeiten werden weiter in jedem Lauf neu gewählt (Lesart des Agenten: Der Nutzer nennt als Mitgenommenes nur Talentpunkte und Ausrüstung).
  - **Talentbaum für drei Akte (30.11., erste Fassung umgesetzt, [[Godot-Fassung|Talente]]):** Der Baum wächst mit den Akten. Kleine Knoten werden wie gewohnt weitergeführt; die großen Knoten mit den Auto-Hit-Stufen sind die großen Stärkesprünge. Der Agent legt dafür zunächst allgemeine Platzhalter-Knoten an, die endgültigen entwirft der Nutzer. Präzisiert am Abend: deutlich größer, nie ganz skillbar; die Größe folgt aus den Punkten über neun Level (Abschnitt „Gesamtplan“).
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
- ~~Abbruch (Alt+F4 oder zurück ins Titelmenü) zählt wie ein Tod.~~ **Ersetzt am 17.12.2026 (Nutzer, K74):** Wer den Lauf verlässt (Titelmenü, Alt+F4, Fenster zu), setzt ihn später mit „Spiel fortsetzen“ fort; er zählt erst, wenn er endet. Alles Gesammelte steht schon während des Laufs auf dem Konto. Ein laufender Bosskampf beginnt beim Fortsetzen neu, die Horde ebenso. „Neues Spiel“ fragt nach, solange ein Lauf gespeichert ist ([[Godot-Fassung|Spielstände & Titelmenü]]).
- **Drei Leben je Lauf (Nutzerauftrag 01.12.2026, Antworten auf die Rückfragen am selben Abend):** Ein tödlicher Treffer mit einem Leben übrig beendet den Lauf nicht. Partikel, Erfahrung und Talentpunkte werden sofort gutgeschrieben, die Pause öffnet sich auf dem Reiter Talente und man darf dort verteilen. Mit „Weiter“ steht die Figur an derselben Stelle auf: volles Leben, 3 s Schutz, nahe normale Gegner verschwinden ohne Beute, Geschosse und Bossgefahren enden. Ein Boss behält sein Leben nicht, er beginnt seinen Kampf mit vollem Leben in Phase 1. Der dritte Tod beendet den Lauf; Spiel schließen zählt wie Abbruch. Drei Herzen über der Stufe zeigen die Leben.

**Talentbaum**
- Deutlich größer als heute, in der Komplexität wie Path of Exile 2: Man skillt nie den ganzen Baum. **Die Größe wird abgeleitet, nicht gesetzt** (Nutzer 30.11.: „zehnmal“ war nur ein Bild für „größer“): Maß ist, wie viele Talentpunkte ein Spielstand über drei Akte und neun Level bei der gewollten Spieldauer und Versuchszahl etwa verdient; der Baum bietet spürbar mehr Knoten, als diese Punkte kaufen. Zuerst für drei Akte, erweiterbar für Akt 4 und 5. Grundlage für den Zuschnitt sind die Bot-Messungen (Punkte je Lauf, Kaufreihenfolge).
- **Aufbau (Nutzer 30.11., stark nach Path of Exile 2):**
  - **Kleine Knoten** geben nur Werte (mehr Leben, mehr Angriffskraft …). Wege verzweigen sich und zwingen zur Wahl, z. B. links Angriffstempo, rechts Schaden.
  - **Mittlere Knoten** bringen besondere Fähigkeiten (eigene Mechanik, etwa einmal je Lauf einen tödlichen Treffer überleben).
  - **Große Knoten** sind immer Auto-Hit-basiert: neue Hit-Stufen und -Formen. Es gibt keine dritte Art großer Knoten. Je Akt kommen weitere große Knoten dazu (Zahl offen, Maßstab Path of Exile und die Skalierung über alle Level).
  - **Präzisiert 09.12.2026 (Nutzer):** ein richtiger Baum wie in Path of Exile 2, für alle Klassen; nicht je Richtung ein Weg mit großen Knoten hintereinander. **Umgesetzt 15.12.2026 (Plan des Agenten, vom Nutzer abgenickt):** Jede Klasse hat ein Netz. Die allgemeinen Bereiche Kampf, Magie, Bewegung und Überleben liegen in jeder Klasse an derselben Stelle, dazu kommt ein Bereich der Klasse. Ein Talentpunkt kauft einen Knoten; mehrere Ränge werden zu gleichwertigen Ketten, Rang 2 eines großen Knotens ist ein eigener Knoten daneben. Lernbar ist ein Knoten am Kompass oder neben einem erlernten; verlernen geht nur, wenn alles Übrige mit dem Start verbunden bleibt. Mittlere Knoten liegen am Ende eines Bereichs, große an Kreuzungen mit mindestens zwei Wegen. Die Reihenfolge der großen Knoten bleibt Pflicht (Hits 2–3, 4–6, Ladung, 7–9). Keine Schlüsselknoten mit Nachteil. Ein Spielstand mit dem alten Baum bekommt seine Talentpunkte einmal zurück; gekaufte Elementversionen bleiben. Die Bots lernen entlang des Netzes. Technik: [[Godot-Fassung|Talente]]. **Ersetzt am 20.12.2026 (Nutzer, K80; Soll):** ein gemeinsames Netz für alle Klassen wie in Path of Exile 2, jede Klasse beginnt an ihrem eigenen Startpunkt. Kleine Knoten mit Werten, besondere Knoten mit spürbarer Wirkung und Schlüsselknoten, die eine Regel ändern und einen Nachteil haben; die Auto-Hit-Stufen als kleiner Klassenbaum daneben (wie die Aufstiegsklassen), ihre Reihenfolge bleibt Pflicht; zoomen, verschieben, suchen, Weg planen vor dem Lernen. Aufbau und Bedienung wie dort, Knoten, Namen und Anordnung eigen. Vorhandene Werte bleiben, Werte neuer Knoten legt der Agent fest (Nutzer), als ungeprüft markiert. **Gebaut in Godot am 22.12.2026 (K81 Paket 4 Teil 4, technisch geprüft, nicht abgenommen):** 233 Knoten in vier Bereichen um eine Mitte, je Klasse ein Startpunkt (Samurai bei Kampf, Arkanistin bei Magie), sechs Schlüsselknoten außen, Klassenbaum mit sieben Stufen; vor jeder Stufe so viele Punkte im Netz wie früher kleine Knoten davor; Elementversionen der Stufen folgen mit dem Elementarkonto (Teil 5). Ist: [[Godot-Fassung]], Begründungen: [[DECISIONS]] 22.12.
  - **Elemente** verstärken alles: Mit genug Elementarpartikeln skillt man z. B. die Feuerversion einer Attacke, die sie weiter stärkt.

**Ausrüstung**
- Seltenheiten wie in Path of Exile: Weiß (gewöhnlich), Blau, Gelb, Legendär (ersetzt Gewöhnlich, Magisch, Selten, Episch). Am Anfang fast nur Weiß, höhere Seltenheit erst in späteren Leveln.
- Gegenstände werden viel seltener, dafür stärker und spürbar. Ein guter Fund ist die sofortige Belohnung im Lauf (Talente kommen erst am Ende): Eine bessere Waffe zeigt sich sofort am Auto-Hit (z. B. 16 statt 10 Schaden).
- Ausrüstung bleibt im Spielstand (30.11. morgens). Waffenfortschritt: ein Fund je Endboss.
- **Präzisiert und teilweise ersetzt am 17.12.2026 (Nutzer, K71):** „viel, viel seltener. Vielleicht auch bei einem Endboss droppen … soll nie Stats geben, sondern immer sowas wie Cooldown Reduction, Prozent Schaden auf X Element“. Der Endboss eines Levels lässt sicher ein Stück fallen, die Hauptbosse der Minuten 10 und 20 und die Arenen (K73) selten, Gegner und Eliten nichts. Jeder Wert verändert den Build: Abklingzeit, Schaden mit einem Element, Reaktionsschaden, Wirkfläche, Dauer, +1 Geschoss einer Form, Schaden des Abschlusses (Hit 3, 6, 9), Heilung; keine Grundwerte (Leben, Rüstung, Tempo, Power, Krit, Waffenschaden). „Eine bessere Waffe zeigt sich sofort am Auto-Hit“ gilt damit nur noch für den Abschluss. Werte setzt der Agent (erste, ungetestete Werte, [[Godot-Fassung|Ausrüstung]]); alte Stücke entfernt das Spiel beim Laden.
- Eine vollständig erkundete Karte gibt nichts.

**Elemente:** ~~je Akt drei Elemente, je Level höchstens zwei~~ **ersetzt am 09.12.2026 (Nutzer):** Im ersten Akt erreicht man jedes Element, je Level gibt es 2–3, so dass man alles gesehen hat (umgesetzt 10.12.: Wald Feuer, Blitz, Wind; Tempel Erde, Licht; Versunkener Tempel Eis, Dunkelheit). **Ersetzt am 17.12.2026 (Nutzer: „Nur die Hauptelemente jedes Levels müssen miteinander reagieren“):** Jedes Paar der Hauptelemente eines Levels hat eine Reaktion, ebenso mit den Elementen seiner Bosse; weil Wind, Erde, Licht und Dunkelheit untereinander nicht reagieren, trägt ein Level höchstens eines davon als Hauptelement. Erde ist im ersten Akt deshalb kein Hauptelement (zuerst in Akt 2), fällt dort aber wie jedes Element als fremdes (Abschnitt „Elemente je Level“). Tempel Licht, Blitz (vorher Erde, Licht); Burg Nebelgrat Erde, Eis (vorher Wind, Erde); Akt 3 Level 1 Licht, Feuer (vorher Licht, Dunkelheit). Die Kugeln im HUD folgen den Elementen des Levels (Abschnitt „Formen und Elementkugeln“). Kosten der Elementarversionen entstehen aus dem Balancing.

**Klassen:** Alle kommen etwa gleich schnell durch; einzelne Level oder Bosse dürfen eine Klasse bevorzugen (z. B. schwerer für Nahkampf). Jede Klasse hat eigene Grundwerte ([[Klassen]]).

**Spielstände:** automatisches Speichern wie in modernen Spielen, ohne Speichern-Knopf; auch Alt+F4 verliert nichts. Mehrere Spielstände (1, 2, 3), damit der Nutzer selbst testen kann.

**Kollisionen mit älteren Festlegungen (vom Agenten gemeldet)**
1. ~~**Entschieden (Nutzer 30.11.):** Talente nur im Titelmenü; der Reiter Talente im Lauf ist eine Übersicht ohne Skillen.~~ Ersetzt am 10.12.2026 abends: Talente jederzeit.
2. **Entschieden (Nutzer 30.11.):** Kein Widerspruch: Große Knoten bringen weiter neue Auto-Hit-Stufen; die Auto-Hits machen trotzdem nur 30–40 % des Schadens.
3. Entschieden: Auto-Hits laufen im Sprung nicht mehr weiter ([[Kampf & Begegnungen]] 2, [[Klassen]] 2).
4. Entschieden: Die Seltenheiten heißen wie oben; ~~heute fallen Gegenstände ab Minute 0 häufig (normale Gegner 0,3 %), das wird seltener.~~ Umgesetzt 30.11.: normale Gegner 0,06 %, Seltenheit nach Level (Abschnitt „Ausrüstung“). Seit 17.12. (K71) lassen normale Gegner nichts mehr fallen.

## Elementarbehältnisse, Elementarkonto und Fusion (Nutzer 10.12.2026 abends, Soll; ersetzt Teile von „Formen und Elementkugeln“)
Nach dem Spieltest am 10.12. abends (Plan abgenickt am selben Abend, Umsetzung [[Roadmap & Vertical Slice]] K56–K62). Begriffe, streng getrennt:
- **Partikel** (Elementarpartikel): liegen in der Welt und werden gesammelt; sie sind weiter die Erfahrung des Laufs. Jedes Partikel zählt doppelt: für das Elementarbehältnis seines Elements und für das Elementarkonto seines Elements.
- **Elementarbehältnis** (vorher „Kugel“): je Element eines, nur im Lauf. Ist es voll, leuchtet es im HUD. Ein Klick (Pad: eigene Taste) pausiert das Spiel und öffnet ein Menü wie beim Stufenaufstieg: Man zieht das Element aus dem Behältnis und hält es über eine der sechs Fähigkeiten (drei aktive, drei passive); dabei zeigt eine Vorschau, was das Element aus ihr macht. Loslassen verknüpft es. Danach leert sich das Behältnis sichtbar und füllt sich mit neuen Partikeln wieder. Ein volles, unbenutztes Behältnis bleibt voll; weitere Partikel seines Elements gehen dann nur aufs Konto.
- **Elementarkonto:** je Element, dauerhaft im Spielstand. Damit kauft man im Talentbaum Elementversionen der großen Knoten: ein fertig gelernter großer Knoten lässt sich noch einmal anklicken (Ring der Elemente mit Vorschau, wie vor K54); eine Version kostet 500 Partikel ihres Elements, bleibt für immer und ist frei umschaltbar. „Knoten“ heißen nur die Talente.
- **HUD (Nutzer 25.12.2026, ersetzt den Bogen und die Gesamtzahl vom 10.12.):** Die aktiven Fähigkeiten stehen unten, die passiven darüber, seitlich daneben die Waffe mit ihrem Sockel, über der Leiste die Zeichen der drei Pakete (seit 25.12. abends, Punkt „Pakete: ein Zauber je Hieb“). Alle sieben Behältnisse bleiben sichtbar, rechts als Rosette im Rahmen der früheren Elementkugel. Die Partikelzahl entfällt dort: Sie sah aus wie eine Ressource zum Verbrauchen, ist aber nur das Elementarkonto; das steht im Talentfenster, wo man damit einkauft. Die Erfahrung zeigt allein die goldene Linie mit der Stufe über der Leiste. Das Ziehmenü hat dieselbe Anordnung wie die Leiste. **Abgenommen vom Nutzer am 25.12.2026 (Klick zum Bild: normales Spiel, Probe, Ziehmenü).** Das Elementarkonto bleibt und steht nur im Talentfenster (Nutzer, selber Klick).
- **Ersetzt am 17.12.2026 (Nutzer, K71: „Die Elementarbehältnisse … bekommt man da weiter als Aufladung, wenn man eins findet“):** Partikel füllen kein Behältnis mehr; sie sind Erfahrung und zählen aufs Konto, alle sieben Elemente fallen gleich oft. Jeder Boss (alle fünf Minuten) lässt eine **Elementkugel** eines zufälligen Elements fallen; aufgehoben gibt sie dem Behältnis ihres Elements eine **Aufladung**. Aufladungen zählen zusammen (das HUD zeigt die Zahl), jede gibt im Ziehmenü einer Fähigkeit ihr Element. Kugeln aus Ereignissen (K73) bieten drei Elemente zur Wahl, das eigene zuerst. Bogen im HUD und Ziehmenü bleiben.
- ~~**Ein Element je Fähigkeit**~~ (Festlegung des Agenten vom 10.12., [[DECISIONS]]): Zieht man ein anderes Element auf eine Fähigkeit, die schon eines trägt, ersetzt es das alte; die Vorschau zeigt den Tausch. **Seit 24.12.2026 (K85, Nutzer) gilt das nur noch für passive Fähigkeiten und für den ersten Sockel;** aktive Fähigkeiten haben zwei Sockel (Punkt „Kugeln und Hits“).
- **Stufenaufstieg wie vor K54:** drei Karten, nur neue Fähigkeiten für freie Plätze und Verbesserungen der drei aktiven und drei passiven Fähigkeiten. ~~Keine Elemente,~~ keine Talentknoten, kein Kugelschritt.
- **Fertige Zauber im Stufenaufstieg (Nutzer 24.12.2026, gewählt aus drei Wegen; ersetzt „Angebote sind neutrale Formen“ vom 09.12. und „Keine Elemente“ im Punkt davor):** Anlass: Der Stufenaufstieg kannte nur die 15 Formen, das Element kam frühestens mit dem ersten Boss in Minute 5 und danach etwa alle fünf Minuten; an die 120 Fähigkeiten kam man kaum heran, und es gab nichts zu planen. Jetzt ist jede neue Karte schon eine fertige Fähigkeit: die Fassung ihrer Form mit einem der sieben Elemente oder die Form ohne Element, alle gleich oft. **Alle Zauber im Pool (Nutzer 25.12.2026: „ich möchte alles im Pool“):** In jedem Level können alle 128 Fähigkeiten kommen (16 Formen × 7 Elemente und Stahl); ersetzt „nur die Hauptelemente des Levels, die übrigen nur über Elementkugeln“ (erste Werte des Agenten vom 24.12.: 64 in Level 1, 48 in den übrigen). Die Hauptelemente bestimmen weiter, welche Partikel überwiegen. ~~Die Karte einer neuen Fähigkeit nennt, mit welcher eigenen Fähigkeit ihr Element reagiert~~ (entfallen am 25.12.2026: Fähigkeiten reagieren nicht mehr miteinander). Elementkugeln, Behältnisse und Ziehmenü bleiben, wie sie sind, schmieden aber nur noch um: Ein anderes Element macht aus einer Fähigkeit eine andere Fassung (seit K85 erweitert um Sockel, Punkt „Kugeln und Hits“). Jede Form bleibt einmal je Lauf, Plätze, Ränge, Wahlränge, Neu würfeln, Fusion und Gabe sind unverändert, ebenso alle Zahlen. Der Auto-Hit bleibt, wie er ist (der Vorschlag „Zauber am Combo-Hit“ ist verworfen, [[DECISIONS]]). Gebaut in der Godot-Fassung am 24.12.2026 (technisch geprüft; Aussehen des Stufenaufstiegs per Klick abgenommen (Nutzer 24.12.2026, „Passt so“ zum Bild; gilt für das Gezeigte), Abnahme im Spiel offen; die GameMaker-Vorlage bleibt beim Alten). Die „Tauschkarte“ ist verworfen (Nutzer 24.12.2026, [[DECISIONS]]); was nach vollen Plätzen kommt, ist offen ([[Bugs & Ideen]]).
- **Neu würfeln (Nutzer 19.12.2026, K76):** Ein Knopf im Stufenaufstieg zieht drei neue Karten, 3 Mal je Lauf; bedient mit der Maus und einer bisher freien Taste, bestehende Tasten bleiben. Nicht bei der Truhenwahl.
- **Fusion wie vor K54:** ausschließlich aus zwei aktiven Fähigkeiten auf Rang 9, deren Elemente eine Reaktion haben (Fusionskarte im Stufenaufstieg wie vorher, [[Godot-Fassung|Elemente]]); nie durch ein Behältnis. Eine zweite Kugel auf derselben Fähigkeit als Fusion entfällt (seit K85 zündet die zweite Kugel die Reaktion der beiden Elemente, eine Fusion ist sie nicht).
- **Kugeln und Hits (K85, Nutzer 24.12.2026, Plan per Klick freigegeben; ersetzt für aktive Fähigkeiten „Ein Element je Fähigkeit“):** Anlass: Die Tauschkarte machte den Build beliebig; der Nutzer wollte, dass alles aus der Waffe kommt und man sich mit den Kugeln etwas aufbaut („so wie Path of Exile das mit den Attacken macht“). **Seit 25.12.2026 abends gelten davon noch die Sockel;** wann ein Zauber fliegt, regelt „Pakete: ein Zauber je Hieb“, wann etwas reagiert „Nur die Fähigkeit selbst reagiert“ (beide unten).
  - ~~**Hits lösen aus:** Ein Hit löst alle bereiten Fähigkeiten aus, ihre Wartezeit wird angerechnet, ohne Gegner in Reichweite der Waffe zünden sie nach 0,33 s von selbst.~~ **Ersetzt am 25.12.2026 (Nutzer: „Irgendwie die Sachen werden dann irgendwie trotzdem die ganze Zeit ausgelöst, auch nicht, wenn es nicht vom Auto-Hit ist“)** durch „Pakete: ein Zauber je Hieb“.
  - **Sockel:** Jede aktive Fähigkeit hat zwei Sockel, jede passive einen, der Auto-Hit einen. Die erste Kugel macht aus der Form ihre Fassung (wie bisher); eine Karte mit Element bringt diese Kugel schon mit. **Zweite Kugel, anderes Element:** Die Treffer der Fähigkeit zünden die Reaktion der beiden selbst (Schaden des Treffers als Basis, je Gegner höchstens alle 1,5 s; seit 25.12.2026 der einzige Weg zu einer Reaktion außer der Fusion), und ihr Ladungshieb mischt ihre zweite Fassung dazu. **Zweite Kugel, gleiches Element:** +25 % Schaden ihrer Treffer (neue Balancing-Zahl, vom Nutzer freigegeben; wie die Gabe). Kugeln sitzen fest: Eine neue Kugel kann eine alte ersetzen, die alte ist dann weg; frei umstecken geht nicht, damit man sich festlegt. Eine Fähigkeit mit zwei Kugeln sieht aus wie mit der ersten; die zweite erkennt man am Edelstein, am Band mit dem Namen der Reaktion unter ihrem Platz (seit 25.12. abends), an der Reaktion beim Treffer und am Ladungshieb.
  - **Sockel am Auto-Hit:** Seine Kugel gilt für diesen Lauf und für alle Hits, denen der Klassenbaum kein Element gibt, mit den bestehenden Wirkungen und Zahlen der Elemente auf der Waffe (etwa Glutkern); ein Element des Klassenbaums geht vor. Schwertkreise und Entladungen behalten ihr eigenes. Die Waffe selbst zündet keine Reaktion.
  - **Menü am Charakter:** Das Ziehmenü zeigt die drei aktiven Plätze unten, die drei passiven darüber und die Waffe an der Seite, wie die Leiste (seit 25.12.2026), auf jeder Kachel ihre Sockel. Die Kugel geht von selbst in den ersten freien Sockel (sind beide belegt, in den zweiten); mit Hoch/Runter oder dem Zeiger wählt man den anderen. Im HUD trägt jeder Platz seine Sockel als Edelsteine, auch der Platz der Waffe an der Seite.
  - **Unberührt:** der Auto-Hit selbst (er bleibt automatisch), die Fusion, alle Zahlen der Fähigkeiten und Reaktionen, die Quellen der Kugeln (jeder Boss, Ereignisse), die GameMaker-Vorlage.
  - Gebaut in der Godot-Fassung am 24.12.2026 (technisch geprüft; Film und Bild des Ziehmenüs per Klick abgenommen (Nutzer 25.12.2026, „Passt so“; gilt für das Gezeigte), Abnahme im Spiel offen).
- **Nur die Fähigkeit selbst reagiert (Nutzer 25.12.2026 nach dem Spieltest, Plan per Klick freigegeben; ersetzt „Reaktion durch Zauber und Waffe“ vom 15.12. und den Zustand als Auslöser):** Anlass: „Wenn alles miteinander reagiert … dann ist das zu krass. Das wird dann irgendwann 90 % von dem Schaden. … nur die Attacke reagiert mit dem Element.“
  - Eine Reaktion entsteht nur, wenn **eine** Fähigkeit zwei Kugeln verschiedener Elemente trägt (Feuerball mit Eis: Dampf), aus ihrem eigenen Treffer, mit dessen Schaden, je Gegner höchstens alle 1,5 s. Dazu die Fusion mit ihrem Paar.
  - Was auf dem Gegner liegt, spielt keine Rolle und wird nie verbraucht: Ein brennender Gegner brennt weiter, wenn ihn das Eis eines anderen Zaubers oder der Waffe trifft. Auch die Waffe zündet nichts mehr, weder mit einem Element des Klassenbaums noch mit ihrer Kugel.
  - **Gabe:** verstärkt die Reaktion einer Fähigkeit mit zwei Kugeln um 25 % (vorher Paare aus Fähigkeit und Waffe); ohne eine solche Fähigkeit kommt sie nicht.
  - **Lichtschwingen:** Weil die Waffe nichts mehr zündet, hinterlässt sie unter den Schwingen die Lichtmarke (15 % mehr Schaden, die Marke des Sonnenurteils) statt eines Zustands (Festlegung von Claude).
  - Die Karte einer neuen Fähigkeit nennt keine Reaktion mehr mit anderen Fähigkeiten. **Stärke: Reaktionen machen halb so viel Schaden wie bis 25.12.2026 (Nutzer nach der Messung, Klick „Halb so stark“),** auch die einer Fusion; Kontrolle, Heilung und das Verschlingen schwer verletzter Gegner (Erdgrab) bleiben gleich.
  - **Überall, ohne Stapeln (Nutzer 25.12.2026, Klick; ersetzt „Eine je Wurf“ vom selben Tag, bevor es gebaut war):** Einwand des Nutzers: In einer Feuerfläche, in der alle brennen, sähe eine einzelne Reaktion auf einer Seite falsch aus. Deshalb reagiert jeder Getroffene sichtbar, aber jeder Gegner nimmt immer nur den Schaden von **einer** Reaktion, auch wenn zehn Wolken übereinander liegen: seine eigene geht vor, wer selbst reagiert hat, nimmt 1,5 s lang keinen Schaden von den Reaktionen der Nachbarn. Bremsen, Betäuben, Ziehen und Heilen wirken wie bisher auf alle. Messung: [[Bugs & Ideen]] „Pakete und Reaktionen“.
- **Pakete: ein Zauber je Hieb (Nutzer 25.12.2026: erst Probe im Testraum, am selben Abend „Ja, ins Spiel“ per Klick; ersetzt „Hits lösen aus“ aus K85, die Hiebe im Klassenbaum, die drei Combos der Samurai und die Zauberfolge der Arkanistin):** Anlass: Zauber, die ohne Hieb von selbst zünden, gefallen dem Nutzer nicht; jeder Hieb soll einen Zauber werfen. Gilt für Samurai und Arkanistin gleich (bei ihr „nur mit dem Stab“); Held und Waldläufer sind in Godot nicht gebaut, offen.
  - **Auto-Hits kommen mit der Zeit, nicht aus Talenten (Nutzer: „die Autohits müssen aus den Talenten raus … am Anfang immer 3 … nach 10 Minuten … bis 6 und dann ab 20 … den 9er“):** Paket 1 (Auto-Hits 1 bis 3) von Anfang an, Paket 2 (4 bis 6) ab Minute 10, Paket 3 (7 bis 9 mit dem Finale) ab Minute 20.
  - **Folge:** Hieb 1, 2 und 3 eines Pakets werfen den Zauber von Platz 1, 2 und 3, immer genau einen (mit einem Zauber wirft ihn jeder Hieb, mit zweien 1-2-1). Zauber haben keine eigene Abklingzeit mehr, der Hieb ist der Takt. Nichts Aktives fliegt ohne Hieb; Passive und beschworene Wesen handeln weiter von selbst.
  - **Tempo:** Die Dauer eines Hiebs folgt aus dem Gewicht seines Zaubers und liegt ganz im Ausholen, es gibt keine Pause: leicht 0,8 s (Abklingzeit in den Werten bis 1,5 s), mittel 1,2 s (bis 2,5 s), schwer 1,8 s, Finale 2,5 s, ohne Zauber 1 s (freigegeben mit dem Plan). Was Abklingzeiten verkürzt, verkürzt das Ausholen; so steht es auch auf Karten und Talenten.
  - **Ladungshieb:** Jeder Hieb, der trifft, gibt einen Ladungspunkt. Drei Punkte ergeben einen eigenen vierten Hieb. Er wirft den Zauber des Pakets in dessen **Form**: Fächer (drei nebeneinander), Echo (noch zweimal gleich danach) oder Rundum (in alle Richtungen). Die Form gilt nur für diesen Hieb.
  - **Pakete:** Paket 1 lädt Zauber 1, Paket 2 Zauber 2, Paket 3 endet mit dem **Finale**: alle drei Zauber auf einmal zum Rundumhieb. Danach beginnt Paket 1. Erlittener Schaden setzt das laufende Paket auf den ersten Hieb zurück, volle drei Punkte bleiben.
  - **Formen wählen (Nutzer: „ich habe auch gar nicht irgendwie andere Formen bekommen … das muss viel sichtbarer sein“):** Paket 1 beginnt mit Fächer. Bei Minute 10 hält das Spiel an, ein Fenster mit drei großen, bewegten Karten fragt nach der Form für Paket 2; bei Minute 20 kommt das Finale, und man darf die Form von Paket 1 neu wählen.
  - **Lufthieb:** Steht niemand in Reichweite der Waffe, aber jemand in der des Zaubers, schlägt sie in die Luft in seine Richtung, und der Zauber fliegt von dort. Das gibt keinen Ladungspunkt. Reicht ein Zauber nicht bis zum Gegner, ist der nächste Platz dran. Bei der Arkanistin zählt ein Zauber des Stabs als Treffer, sobald sie auf jemanden in Reichweite des Stabs zielt.
  - **Schaden der Waffe:** Jeder Hieb der Samurai trifft mit dem vollen Schaden der Klinge (die schnellen Hiebe 4 bis 6 hatten 0,6; sie dauern jetzt so lange wie die anderen), der Rundumhieb des Finales weiter vierfach, die Schwertkreise wie vorher. Die Arkanistin behält ihre Zahlen je Zauber.
  - **Fusion:** Ein Hieb wirft beide Zauber, der zweite schlägt beim ersten Treffer des ersten ein; die Dauer ist die Mitte beider.
  - **„Abschluss“ heißt nur noch Ladungshieb und Finale:** Klingenecho, der Ausrüstungswert, Kriegeratem und die Fähigkeiten, die auf den Combo-Hit hörten, zählen sie. Für die Arkanistin gibt jeder Ladungshieb ab Paket 2 eine Ladung der Arkanen Welle, ab Paket 3 dazu eine makellose für den Sternenstrahl (Festlegungen von Claude).
  - **Klassenbaum (Nutzer: „Elemente bleiben“):** Die Stufen, die Hiebe freischalteten, sind weg, ihre Punkte sind zurück. Es bleiben die Elementfassungen aus dem Elementarkonto für Paket 1, Paket 2, Paket 3 und die Schwertkreise (Arkanistin: die Arkane Welle), ohne Talentpunkt, und zwei Stufen mit +50 % (Samurai: Schwertkreise, Rundumschnitt; Arkanistin: Arkane Welle, Sternenstrahl).
  - **Zwei Formen zugleich (Nutzer fragte 25.12.):** Die Form des Zaubers sagt, was fliegt; die Form des Pakets sagt nur, wie oft und wohin, und das allein beim Ladungshieb. Sie reagieren nicht miteinander: Glutodem mit Rundum sind sechs Feuerkegel in alle Richtungen, mit Fächer drei nebeneinander.
  - **Die zweite Kugel färbt den Ladungshieb (Nutzer 25.12., Klick „Ladungshieb färben“):** Hieb 1 bis 3 werfen den Zauber, wie er ist. Beim Ladungshieb wechselt er sich mit seiner **zweiten Fassung** ab, derselben Form im Element der zweiten Kugel: Feuerball mit Eis wirft im Fächer Feuerball, Eisblume, Feuerball, im Echo dasselbe nacheinander, im Rundum abwechselnd. Es fliegen nicht mehr Zauber als ohne Kugel. Im Finale fliegt je Zauber eine Fassung, mit zweiter Kugel die zweite. Zwei gleiche Kugeln machen den Zauber stärker, gemischt wird dann nichts. Anders als in der Probe zünden die Treffer beider Fassungen außerdem ihre Reaktion (Punkt darüber).
  - **Anzeige (Nutzer 25.12.: „alles doppelt gemoppelt“, danach „viel sichtbarer … alles verbunden sein mit der UI“):** Die drei Zauber stehen nur einmal da, auf ihren Plätzen in der Leiste; der Platz des laufenden Hiebs öffnet sich im Ausholen. Darüber stehen immer alle drei Pakete als Zeichen mit Namen der Form und drei Punkten: das laufende größer und hell, es füllt sich mit den Treffern und leuchtet, wenn der Ladungshieb bereit ist; gesperrte zeigen „ab 10:00“ und „ab 20:00“. Unter einer Fähigkeit mit zwei Kugeln steht der Name ihrer Reaktion. Während ein Fenster oder das Ziehmenü offen ist, warten die Zeichen.
  - **Zauber bleiben fertig (Nutzer 25.12.):** Man findet sie weiter mit Form und Element. Die Idee, sie elementlos zu finden und erst durch eine Kugel zu färben, hat der Nutzer noch am selben Tag zurückgenommen.
  - **Gemessen in der Probe (25.12., ohne Talente, drei Zauber auf Rang 6, 20 s, vier Builds gegen 1 und 8 Gegner):** Schaden der Zauber zwischen 27 % weniger und 31 % mehr als vorher, Schaden der Klinge 5 bis 47 % weniger (schwere Zauber, weniger Hiebe). Über ganze Läufe: [[Bugs & Ideen]] „Pakete und Reaktionen“.
  - Gebaut in der Godot-Fassung am 25.12.2026 (technisch geprüft; Film und Abnahme: [[Bugs & Ideen]]). Offen: ein eigenes Rundum für Beschwörungen, Held und Waldläufer.
- **Elemente je Level (ersetzt „je Level 2–3“ vom 09.12.):** In jedem Level fallen alle sieben Elemente. Die Elemente des Levels überwiegen (etwa 80 % der Partikel), die übrigen fallen hier und da (etwa 20 %), damit man gegen Ende auch mit einem anderen Element noch eine Fähigkeit verändern kann. Eliten lassen beim Tod Partikel eines Elements fallen, das nicht zum Level gehört. (Eine Beschränkung der fremden auf reagierende Elemente galt am 17.12.2026 nur wenige Stunden; der Nutzer hat sie am selben Tag zurückgenommen, [[DECISIONS]].)
- **Talente jederzeit:** Talente verteilt und setzt man überall zurück, auch mitten im Lauf über die Pause (ersetzt „zwischen den Läufen und nach einem verlorenen Leben“).
- **Konzeptbilder gewählt (Nutzer 10.12.2026 abends; Bogen, Gesamtzahl und die Plätze in einer Reihe ersetzt am 25.12.2026, Punkt „HUD“ oben; die Vorschau steht seitdem neben den Plätzen):** Kreis „B Bogen“: die sieben Behältnisse auf einem Viertelbogen um die Ecke unten rechts, in der Ecke eine Platte mit der Gesamtzahl des Kontos. Ziehmenü „B Über dem Spiel“: das Spiel bleibt abgedunkelt sichtbar, die sechs Plätze wachsen unten in der Mitte, die Vorschau steht als Karte über der Fähigkeit und zeigt beim Tausch das ersetzte Element; das gehaltene Behältnis bleibt im Bogen als leere Fassung, eine gestrichelte Linie führt zum Element am Zeiger. Rechtsklick, Esc oder B schließen, das Behältnis bleibt voll. Pad: X öffnet, Steuerkreuz wählt, A verknüpft, LB/RB wechseln das Element ([[DECISIONS]] K57).
- **Umgesetzt am 10.12.2026 abends (K57, Stand siehe [[Roadmap & Vertical Slice]]):** Stufenaufstieg mit drei Karten, Bogen und Ziehmenü, ein Element je Fähigkeit mit Tausch, alle Elemente je Level (80/20), Eliten mit fremdem Element (erste Werte: drei große Partikel zu je 6), Elementarkonto im Spielstand (aus K59 vorgezogen, weil der Bogen die Summe zeigt). Ist: [[Godot-Fassung|Elemente]], [[Godot-Fassung|UI, HUD & Menüs]], [[Godot-Fassung|Progression & Level-up]].
- **Umgesetzt am 10.12.2026 abends (K58, technisch geprüft, nicht abgenommen):** Fusion wie vor K54 aus zwei aktiven Fähigkeiten auf Rang 9 mit Fusionskarte, eigenem Fusionssymbol (seit 18.12.2026) und Herkunft. Festlegung des Agenten ([[DECISIONS]]): Eine Fusion behält ihre beiden Elemente und nimmt kein Element aus einem Behältnis; das Ziehmenü zeigt sie mit beiden Elementzeichen und sagt das. Ist: [[Godot-Fassung|Zauber & Passiva]].
- **Umgesetzt am 11.12.2026 (K59, technisch geprüft, nicht abgenommen):** Ring der Elemente an fertigen großen Knoten wie vor K54, bezahlt aus dem Elementarkonto (500 Partikel je Version, dauerhaft, frei umschaltbar, Vorschau). Festlegung des Agenten ([[DECISIONS]]): Der Ring zeigt alle sieben Elemente, weil seit K54 jedes eine Wirkung auf den Auto-Hits hat (Wind, Erde, Licht, Dunkelheit den Archetyp der Formen); vor K54 waren es drei. Seit K60 kauft man Versionen auch im Lauf. Ist: [[Godot-Fassung|Talente]].
- **Godot-Fassung (K81, 22.12.2026, Paket 4 Teil 5, technisch geprüft, nicht abgenommen):** wie die Vorlage: Partikel je Element, Eliten und Bosse streuen große Partikel nur für das Konto, Fassungen der fertigen Stufen des Klassenbaums für 500 Partikel als sieben Edelsteine im Talentfenster (der Ring der Elemente als Reihe), Element der Waffe, Abschlüsse mit Zustand, Gabe (eine von acht Stufen, einmal je Lauf). ~~Die Kugel im HUD zeigt die Summe des Kontos~~ entfallen am 25.12.2026 ([[Godot-Fassung]], [[DECISIONS]] 22.12.).
- **Umgesetzt am 11.12.2026 (K60, technisch geprüft, nicht abgenommen):** Talente verteilt und setzt man jederzeit zurück, auch im Lauf über die Pause (T); Elementversionen kauft man dort ebenso. Festlegung des Agenten ([[DECISIONS]]): Steigt das Konto im Lauf eine Stufe auf, ist der Talentpunkt sofort da (Meldung „Kontostufe N: +1 Talentpunkt [T]“, Hinweis unten links im HUD); die Übersicht ohne Skillen ist ganz entfernt. Ist: [[Godot-Fassung|Talente]].
- **Formen mit Identität (K62; Entwurf des Agenten 11.12.2026, Grundsatz des Nutzers 12.12.2026; nicht gebaut):** Das Baukastenprinzip bleibt. Jede Kombination aus Form und Element wird eine eigenständige Fähigkeit mit eigenem Namen: Das Element behält sein Thema, tut aber in jeder Form etwas deutlich anderes; auch die Form ohne Element bekommt einen Fantasienamen. Der Nutzer hat am 12.12. je Fähigkeit einen von drei Vorschlägen gewählt (eine Zeile offen); die sechs fehlenden Reaktionen sind ein eigener Auftrag. Grundsatz, Vorschläge, Folgen und Regeln des Baus: [[Formen & Elemente]]. Die Figuren von K62 zeichnet der Agent (Nutzer 12.12.2026).

## Formen und Elementkugeln (Nutzerauftrag 09.12.2026 abends, Soll; Umsetzung nach einem Plan)
**Teilweise ersetzt am 10.12.2026 abends** (Abschnitt oben): Kugelschritt im Stufenaufstieg, Kugeln auf große Knoten, Fusion durch die zweite Kugel, „nur die Kugeln der Elemente des Levels“ und der Wegfall des dauerhaften Vorrats gelten nicht mehr.
Nutzer (sinngemäß): Bei jedem Levelaufstieg bekommt man eine Fähigkeit zur Wahl, etwa ein Geschoss, drei Geschosse, einen Strahl, eine Beschwörung oder eine Fläche. Die Partikel sind die Erfahrung; jedes zählt zusätzlich auf ein eigenes Konto, eine Kugel seines Elements. Ist sie voll, gibt man das Element einer Fähigkeit, aktiv oder passiv, und sie wird zur Feuer-, Blitz- usw. Fassung, die wie der Archetyp des Elements handelt. Ergänzungen des Agenten vom selben Abend, vom Nutzer nicht geändert, gelten mit.
- ~~**Angebote sind neutrale Formen.** Das Element kommt nie aus dem Angebot, sondern aus den Kugeln.~~ **Ersetzt am 24.12.2026 (Nutzer):** Angebote sind fertige Fähigkeiten mit Element (Abschnitt „Elementarbehältnisse, Elementarkonto und Fusion“, „Fertige Zauber im Stufenaufstieg“). Der Baukasten bleibt: Die heutigen Zauber werden Varianten einer Form, etwa Feuerball = Geschoss + Feuer, Kettenblitz = Kette + Blitz, Frostnova = Nova + Eis. So entstehen aus etwa 10 Formen und 7 Elementen viele Fassungen, ohne jede einzeln zu entwerfen.
- **Kugeln:** Jedes Partikel füllt die Kugel seines Elements. Eine volle Kugel leuchtet und wartet bis zum nächsten Levelaufstieg; dort folgt nach den drei Angeboten ein zweiter Schritt „Wohin geht das Element?“, die Karten zeigen vorher, was aus jeder Fähigkeit wird ([[Godot-Fassung|UI, HUD & Menüs]], Stil „Sammelkarte“). Leuchten zwei, kommen beide nacheinander. Danach ist die Kugel leer und füllt sich langsamer wieder.
- **Ziele einer Kugel:** aktive und passive Fähigkeiten und die großen Knoten der Auto-Hits ([[Godot-Fassung|Talente]]). Eine Regel für alles; die Partikel als eigene Währung der großen Knoten entfallen.
- **Zweite Kugel auf dieselbe Fähigkeit ergibt eine Fusion** (Reaktion der beiden Elemente, [[Godot-Fassung|Elemente]]); höchstens zwei Elemente je Fähigkeit. Ein Element bleibt für den ganzen Lauf, ohne Umhängen.
- **Formen (Nutzer 10.12.2026, Konzeptbild):** zehn aktive Formen (Geschoss, Fächer, Strahl, Kette, Nova, Regen, Fläche, Wirbel, Welle, Beschwörung) und fünf passive (Aura, Schild, Begleiter, Schritt, Wall). Die heutigen Fähigkeiten werden Fassungen davon (Feuerball = Geschoss + Feuer, Kettenblitz = Kette + Blitz, Frostnova = Nova + Eis, Frostlanze = Strahl + Eis, Donnerluchs = Beschwörung + Blitz (seit 13.12., ersetzt das Sturmtotem), Frosthauch = Aura + Eis); Erneuerung, Kriegeratem und Notwehr wandern als reine Werte zu Talenten und Ausrüstung. **Technik „Kern mit Schwarm“:** ein fester heller Kern trägt die Form, ein Pixelschwarm darum zeigt das Element (Feuer steigt und flackert, Eis steht im Raster mit kaltem Hauch, Blitz springt mit Zacken).
- **Ohne Element** sieht jede Form schon gut aus, farblos wie Stahl; ~~Codex zeichnet je Form eine neutrale Familie~~ (seit 10.12. Claude, Technik oben), die Elemente färben und verändern sie über ihre Rampen ([[Fähigkeiten, VFX & Audio]] „Auto-Hits aller Klassen schlicht“).
- **Tempo (Nutzer 09.12., Empfehlung angenommen):** die erste Kugel nach etwa 2,5 Minuten, danach immer langsamer, etwa 8 Kugeln je Lauf; gemessen mit Bots. Im Code seit 10.12. (K55) eine vorläufige Schätzung aus den Bot-Raten vom 01.12.: erste Kugel 60 Partikel ihres Elements, jede weitere ×1,8 (`element_orb_config`); die Messung folgt mit K54.
- **Mit dem Plan entschieden (Nutzer 09.12.):** Der dauerhafte Elementvorrat im Spielstand und gekaufte Elementfassungen entfallen; es gibt nur die Kugeln im Lauf. Passiva mit reinen Werten (etwa Tempo) wandern zu Talenten und Ausrüstung; passive Fähigkeiten sind Formen, die ein Element annehmen.
- **Anzeige:** Die Zahl der gesammelten Partikel entfällt. Das HUD zeigt nur die Kugeln der Elemente des Levels (Lesart des Agenten zu „die beiden Kugeln“: meist zwei, in einem Level mit drei Elementen drei), in der Mitte das Symbol des Elements, gefüllt wie ein Elixier, voll leuchtend. Das HUD wird dafür neu angeordnet (freie Hand des Agenten, Vorbild moderne Spiele nur für Anordnung und Technik). **Gewählt am 10.12.2026 (Nutzer, Konzeptbild A):** Fähigkeiten unten in der Mitte (~~drei aktive, drei passive in einer Leiste~~ seit 25.12.2026 aktive unten, passive darüber, Erfahrung als dünner Balken darüber), Leben als rote Kugel links mit Leben und Stufe darüber, die Elementkugeln rechts daneben; Zeit oben in der Mitte, Karte oben rechts. Alles auf dem Raster der Welt (ein HUD-Pixel = ein Weltpixel, bei 1080p 2 × 2), Symbole in ihren 64 px.
- **Umgesetzt am 10.12.2026 (K54, technisch geprüft, nicht abgenommen):** Formen als einziges Angebot, Fassungen über das erste Element, Archetypen für die übrigen Elemente, Fusion über die zweite Kugel, Kugelschritt nach der Karte des Stufenaufstiegs, große Knoten nur im Lauf, Kriegeratem und Notwehr als mittlere Talentknoten ([[DECISIONS]] 10.12.; Ist: [[Godot-Fassung|Zauber & Passiva]], [[Godot-Fassung|Elemente]], [[Godot-Fassung|Talente]]). Offen: Taktung der Kugeln mit Bots messen, Reaktionen der sechs Paare aus Wind, Erde, Licht und Dunkelheit, die Fassungen in die Technik der Formen holen, eigene Klänge der Formen ([[Bugs & Ideen]]).
- **Bleibt:** Partikel als Erfahrung des Laufs und ihre Gutschrift am Lauf-Ende (Abschnitt „Gesamtplan“). **Reaktionen und das Zusammenspiel der Zauber bleiben (Nutzer, Nachtrag am selben Abend):** Was heute zwischen zwei Elementen geschieht, geschieht im Baukasten genauso, mit denselben Reaktionen ([[Godot-Fassung|Elemente]], [[Godot-Fassung|Zauber & Passiva]]).
- **Ersetzt:** der Vorschlag des Agenten vom selben Abend „neue Zauber nur aus den Elementen des Levels, Stufen und Fusionen immer“ (vom Nutzer angenommen, dann durch die Kugeln ersetzt) und die Elementarversionen der großen Knoten über Partikel (Abschnitt „Elementarsystem“). Was der Plan klärt: Liste der Formen, Plätze (heute 3 + 3), Wahlränge, Übergang der heutigen 12 + 12 Fähigkeiten.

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

**IMPLEMENTED (28.11., Ist in [[Godot-Fassung|Elemente]] und [[Godot-Fassung|Talente]])**
- Elementarpartikel statt Münzen in allen drei Leveln, mit Erfahrung und dauerhaftem Bestand; ~~Anzeige des Bestands im HUD~~ (seit 25.12.2026 nur im Talentfenster); Bosse zerfallen in große Partikel.
- Sieben Elemente mit eigener Grafik; Versionen gibt es für Feuer, Eis und Blitz.
- Ein großer Knoten je Klasse (Waffenkern) mit erwerbbaren, dauerhaft besessenen und frei wechselbaren Elementarversionen.
- Drei Auto-Hit-Archetypen für alle Klassen: Glut (langsam, schwer, Entzünden, Explosion), Frost (Unterkühlen, Einfrieren, Zersplittern), Sturm (Überspringen auf zwei weitere Gegner).
- Bewegungstalente als kleine Knoten im allgemeinen Baum: „Weiter Sprung“ und „Gewandte Rolle“ (Sprungweite, Erholung, Ausweichdistanz); die Rolle wird nicht zeitlich gestreckt.
- Elementarkugeln im Charaktermenü: je Element eine große Kugel mit Bestand, Füllstand und dem Zustand der Version des Waffenkerns; der große Knoten leuchtet in der Farbe der aktiven Version, ein Wechsel ist sofort sichtbar.

- **Fähigkeiten (Ü7, Ist in [[Godot-Fassung|Zauber & Passiva]]):** drei aktive Plätze, automatisch ausgelöst (Ziel: nächster Gegner, Feuerball: dichteste Gruppe); Pool Feuerball, Kettenblitz, Frostnova, Sternenfall, Gravitationsbrunnen, Sonnenurteil ~~mit längeren Abklingzeiten und mehr Wirkung je Einsatz~~. **Seit 15.12.2026 (Nutzer nach dem Spieltest, ohne Gegner zu ändern: „Das Hauptproblem ist, dass die viel weniger Cooldown brauchen … Wenn die auf 9 sind, dann müssen die alle jeweils so fast einen halben Bildschirm treffen … Kettenblitz muss weitergehen, die Lawinen, Feuer, das muss alles weiterrollen, vor allem Fächer … Sachen, wo nur One-Time-Use sind … müssen dementsprechend auch viel mehr Schaden machen“):** kurze Abklingzeiten (meist etwa halbiert), damit die drei Plätze fast ständig kommen und sich zwei Elemente innerhalb der 4 s eines Zustands treffen; auf Rang 9 trifft jede Fläche etwa ein halbes Bild (270–320 px Radius, 287 px sind die Hälfte von 960 × 540); Kette, Welle, Fächer, Geschosse und Lanzen reichen weiter; ~~einmalige Treffer machen 1,5-mal so viel Schaden (Grundschaden und Kraftanteil), Dauerflächen behalten ihren Schaden je Takt;~~ (seit 16.12. gemessen, nächster Punkt) ein Boss nimmt von jeder Fähigkeit je Sekunde so viel wie vorher (`boss` im Katalog, `spell_boss_factor`), die Bosskämpfe bleiben, wie sie sind. Zahlen: Tabelle `TUNE` in `tests/tools/build_spell_v2_catalog.py`; Gegner unverändert.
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
- ~~**Gewichtung je Level:** Wald Feuer und Blitz häufig, Eis selten; Sumpf Blitz und Eis; Aschenfrost Eis und Feuer.~~ Ersetzt am 30.11. durch die Elemente der Kampagne (je Akt drei, je Level höchstens zwei; [[Godot-Fassung|Elemente]]). Ein Gegner hinterlässt genau einen Partikel in einem Element (ruhiges Bild, keine bunte Streuung).
- **Ein großer Knoten je Klasse zuerst** („Elementarkern“ der Startwaffe), erreichbar über den Klassenbaum; die bestehenden Knoten bleiben vorerst als kleine Knoten bzw. Altbestand.
- **Dash oder Kurzteleport statt Rolle** als große Bewegungs-Spezialisierung: optionale Idee des Nutzers, technisch und optisch zu prüfen.

**Offene Fragen**
- Kosten der Elementarversionen und Tempo der dauerhaften Progression (neue Designwerte, ungetestet).
- Zuordnung der Elemente zu künftigen Akten.

## Große Knoten, Auto-Hits 1–6, Fundorte und Ziele (Nutzeraufträge 29.11.2026)
**Teilweise ersetzt am 25.12.2026 (Nutzer):** Hiebe kommen nicht mehr aus großen Knoten, sondern mit der Zeit des Laufs; Elementfassungen brauchen keinen Talentpunkt (oben „Pakete: ein Zauber je Hieb“).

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
- **Fundorte und optionale Ziele je Run, Weltkarte auf Tab, Pausenmenü mit fünf Reitern:** wie am Vormittag umgesetzt ([[Godot-Fassung|Weltkarte & Laufziele]], [[Godot-Fassung|UI, HUD & Menüs]]). Ruinen stehen als Kulisse aus dem Baukasten des Levels (`poi_kit`), damit jedes Level sie mit eigenen Teilen bekommt.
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

**IMPLEMENTED (29.11., Ist in [[Godot-Fassung|Talente]], [[Godot-Fassung|Klassen & Startwaffen]], [[Godot-Fassung|Ausrüstung]], [[Godot-Fassung|Weltkarte & Laufziele]], [[Godot-Fassung|UI, HUD & Menüs]])**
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
**Teilweise ersetzt am 25.12.2026 (Nutzer):** Kombo-Abschluss, Kombo-Stufen A bis D, „Samurai seit 08.12.2026“ und die Ladungspunkte in der Auto-Hit-Leiste gelten nicht mehr; an ihre Stelle treten Ladungshieb, Pakete und ihre Zeichen (oben „Pakete: ein Zauber je Hieb“). Plätze, Wahlränge und die Fähigkeiten gelten weiter; wo unten „Kombo-Abschluss“ oder „Combo-Hit“ steht, sind Ladungshieb und Finale gemeint.

Anlass: zweiter eigener Spieltest. „Es spielt sich auf jeden Fall besser“, aber: bei Minute 6 alle Attacken auf Rang 9, alles stirbt mit einem Treffer, danach gibt es nichts mehr zu lernen; die Level-ups mit drei Plätzen sind langweilig, die Zauber noch nicht interessant genug; es braucht viel mehr Monster ([[Kampf & Begegnungen]] 7). Drei Leben bleiben. **Ersetzt:** 3 + 3 Plätze (28.11.), „mehr Plätze oder mehr Auswahl: vielleicht später“ (30.11.), die Platzhalter-Knoten „Stufe III“ und „Stufe IV“ (30.11.), der feste Auto-Hit-Anteil von 30–40 % (30.11.; Frage a/b vom 01.12.).

**DESIGN (beschlossen, Nutzer 02.12.)**
- **Plätze und Angebot:** ~~4 aktive und 4 passive Plätze~~ (**ersetzt am 04.12. abends:** je 3, Abschnitt „Spieltest 04.12. abends“); im Angebot je 12, also etwa dreimal so viele wie Plätze, damit sich Läufe unterscheiden. Die sechs vorhandenen aktiven und passiven bleiben, je sechs neue kommen dazu (Entwurf unten). Ein voller Build braucht 8 × 9 = 72 Aufstiege und ist damit erst gegen Ende eines Laufs fertig; das Ziel Stufe 60–90 bei Minute 30 bleibt. Vorher reichten 54, für drei aktive auf Rang 9 sogar 27 (Grund für „bei Minute 6 alles auf 9“, Lesart des Agenten).
- **Wahlränge 3, 6 und 9:** Die Ränge 1–9 bleiben. Auf Rang 3, 6 und 9 bietet die Karte zwei Veränderungen der Fähigkeit; man nimmt eine, sie gilt für den Rest des Laufs. Rang 6 bleibt der große Sprung; die Wahl bestimmt seine Form. Rang 9 hat seit 05.12. keine Haki-Stufe mehr, nur seine Wahl. Die übrigen Ränge steigern die Werte. Eine Veränderung ändert das Verhalten, nicht nur eine Zahl ([[Leitbild]] G17).
- **Wahlränge der Formen und Fusionen (Nutzer 17.12.2026, K72: „Wahlränge auf Rang 3, 6 und 9 … je Form“, „jede Fusion bekommt eigene Wahlränge“):** Jede der 15 Formen hat auf Rang 3, 6 und 9 je zwei Veränderungen; sie gelten für alle Fähigkeiten der Form, das Element färbt nur die Wirkung. Die Wahl gehört zur Form und bleibt, wenn eine Kugel das Element wechselt. Die 20 Fähigkeiten mit eigenen Wahlrängen behalten sie. Eine Fusion beginnt auf Rang 1 und steigt über Level-up-Karten bis Rang 9; jeder Rang macht ihre Reaktion 8 % stärker, Rang 3, 6 und 9 bieten je zwei Veränderungen, die zur Art der Reaktion passen (Fläche: größer, stärker, zäher Grund, Takt, Nachhall, Heilung; Ausbruch: Wucht, Weite, Überspringen, Takt, Nachbeben, Lähmung; Schlag: Takt, Wucht, Überspringen, Heilung, Doppelschlag, Weite). Erste Werte, ungetestet; Ist: [[Godot-Fassung|Zauber & Passiva]].
- **Einfach, aber mit viel Kontext** (Nutzer: „simpel, aber trotzdem viel Kontext haben, viel machen, aber simpel bleiben“): Die Grundwirkung passt in einen Satz. Jede Fähigkeit reagiert auf etwas, das im Spiel ohnehin passiert: Laufen, Rolle, Stillstehen, Kombo-Abschluss, Tötungen, Eliten, Zustände anderer Fähigkeiten (brennend, verlangsamt, gefroren, markiert, im Sog). Zauber tragen weiter kein wählbares Element (29.11.); ihr Thema (Feuer, Eis …) ist Optik und Zustand.
- **Kombo-Abschluss** heißt: der höchste freigeschaltete Hit (Hit 3 ohne große Knoten, Hit 6 mit dem zweiten, Hit 9 mit dem vierten).
  - **Seit 08.12.2026 heißt er im Spiel „Combo-Hit“** (Nutzer: keine Hit-Nummern in Texten, ein allgemeiner Begriff für den Abschlusstreffer). Das Wort ersetzt „Kombo-Abschluss“, „Abschluss“ und „Hit 3, 6, 9“ in allen Texten; „Kombo“ wird überall „Combo“ geschrieben. Die Regeln bleiben: Fähigkeiten und Ladungen hören auf den letzten Hit der Folge, Reaktionen zünden bei jedem Schlusshit eines Dreierblocks (3, 6, 9).
- **Auto-Hits sind das Können, Zauber der Build** (beantwortet die Frage a/b vom 01.12.; Vorschlag des Agenten, vom Nutzer mit dem Plan angenommen): kein fester Schadensanteil mehr. Wer sauber spielt, macht mit Kombo, Ladungen und Entladungen deutlich mehr Schaden; wer oft getroffen wird, lebt von den Zaubern.
- **Kombo-Stufen (Vorstellung des Nutzers):**

  | Stufe | Großer Knoten | Regel |
  |---|---|---|
  | A | Folge und Sturm (vorhanden, Hits 2–3 und 4–6) | einmal 1–6, dann Schleife 4-5-6; ein Treffer setzt auf 1 zurück |
  | B | **Ladung** (ersetzt den Platzhalter „Stufe III“) | Jeder Kombo-Abschluss gibt eine Ladung. Drei Ladungen entladen sich sofort und von selbst. Ein Treffer setzt nur die Kombo zurück, die Ladungen bleiben („verzeiht Treffer“) |
  | C + D | **Kombo 7–9 und Makellos** (ersetzt den Platzhalter „Stufe IV“; ein Knoten als starkes letztes Talent) | Hits 7, 8, 9, danach Schleife 7-8-9. Jeder Hit 9 gibt zusätzlich eine Makellos-Ladung, solange man seit der ersten nicht getroffen wurde; drei entladen sich groß. Jeder Treffer löscht die Makellos-Ladungen, auch einer auf den Schild |

  - **Warum (Nutzer):** Auch wenn ein Lauf leicht ist, spielt man vorsichtig, weil ein Treffer die größte Belohnung kostet; so baut sich Spannung auf.
  - **Kollision „Talente, die bei 4 anfangen“ (vom Nutzer gemeldet), so aufgelöst:** Die Schleife 4-5-6 bleibt die Grundlage; mit Stufe C rückt sie auf 7-8-9. Die Platzhalter „Stufe III“ (+10 %, Hits 1–3) und „Stufe IV“ (+12 %, Hits 4–6) entfallen. Es bleiben vier große Knoten je Klasse; die Sternenkarte von Codex behält ihre Lage.
- **Das Element bestimmt die Entladung** (Nutzer: „genial … es soll nicht einfach alles Schaden machen, nur mit einem anderen Element“): Beide neuen Knoten nehmen wie die ersten zwei ein Element an (Kauf mit Partikeln, Wechsel frei). Bei der Ladung (B) verändert das Element die Entladung; bei Makellos bestimmt es ihre Form: Begleiter, Klon, langer Strahl, Stillstand. Beispiele des Nutzers: ein kleiner Begleiter, der kurz mitkämpft; ein Klon bei der Samurai; bei der Arkanistin ein Strahl von etwa 10 s wie der Feuerstrahl des Drachen.
- **Lesbarkeit (Nutzer: „umsetzen“):** drei Ladungspunkte an der Auto-Hit-Leiste, darüber drei goldene für Makellos; ein eigener Ton je Ladung; die Figur leuchtet, bevor sich eine Ladung entlädt. Ein Treffer, der Makellos löscht, ist hör- und sichtbar.
- **Samurai seit 07.12.2026 (Nutzer: „Ladung und makellos. Beide baust in die eine Schleife ein, statt sie zu streichen“; ersetzt für die Samurai die Schleifen 4-5-6 und 7-8-9 und „Kombo-Abschluss = höchster Hit“):** *Ersetzt am 08.12.2026 durch „Samurai seit 08.12.2026“ unten.*
  - ~~Die Folge läuft 1 bis zum höchsten freigeschalteten Hit, dann wieder 1; jeder eingesteckte Treffer setzt auf 1 ([[Klassen]] 3, „Schwere Hiebe“).~~
  - ~~**Eine Schleife:** Zauber markieren Gegner (Reaktionen unten), die Abschlüsse Hit 3, 6 und 9 zünden die Marken mit ihrem Element und geben je eine Ladung (B). Hit 9 gibt dazu eine Makellos-Ladung (C + D); weil ein Treffer die Folge zurücksetzt, erreicht Hit 9 nur, wer seit Hit 1 nicht getroffen wurde. Ein Konter nach perfektem Ausweichen zählt als Abschluss.~~
- **Samurai seit 08.12.2026 (Nutzer, Spieltest [[Bugs & Ideen]] 33; Werte freigegeben):** Ihre Ladungen gehören zu drei Combos ([[Klassen]] 3, „Drei Combos“).
  - Combo 1 (1–3) wiederholt sich; jeder Combo-Hit, der trifft, gibt ab dem zweiten großen Knoten eine Ladung.
  - Mit zwei Ladungen folgt Combo 2 (4–6), ihr Combo-Hit gibt eine weitere. Mit drei Ladungen und dem vierten Knoten folgt das Finale (7–9) und verbraucht sie; sonst folgt wieder Combo 2, ohne vierten Knoten Combo 1 (die Ladungen sind dann weg).
  - Zauber markieren Gegner, die Combo-Hits (3, 6, 9) zünden die Marken, die Schwertkreise des Finales ebenso; ein Konter nach perfektem Ausweichen zählt als Combo-Hit.
  - Ein Treffer setzt nur die laufende Combo zurück, das Finale ist geschützt. Keine Entladung, keine Makellos-Ladungen.
  - Knoten: „Ladung“ gibt den Schwertkreisen des Finales sein Element, Rang 2 +50 %; „Finale“ (statt „Combo 7-9 und Makellos“) bringt die Hits 7–9, Rang 2 Rundumschnitt +50 %.
  - Die Ladepunkte stehen in der Auto-Hit-Leiste zwischen den Combos, nicht rechts daneben: ein Punkt je Ladung, von links gefüllt, zwei vor Combo 2 und einer vor dem Finale (seit 10.12.2026 abends, [[Klassen]]).
  - Die anderen Klassen behalten die Tabelle oben, bis der Nutzer sie einzeln umstellt.
- **Bosse:** Entladungen treffen Bosse mit vollem Schaden, weil man sie sich durch sauberes Spielen verdient (Entscheidung des Agenten). Kontrolle (Einfrieren, Stillstand, Anlocken, Verlangsamen über die bekannten Grenzen hinaus) wirkt auf Bosse nicht.

**ENTWURF DES AGENTEN (02.12.2026; Grundlage der Umsetzung, Korrekturen des Nutzers gehen vor; Werte entstehen bei der Umsetzung)**

Schreibweise: Rang 3, 6 und 9 jeweils A oder B. „Normale Gegner“ heißt ohne Eliten und Bosse.

*Aktive Fähigkeiten (lösen automatisch aus)*

| Fähigkeit (Thema) | Grundwirkung | Rang 3 | Rang 6 (großer Sprung) | Rang 9 |
|---|---|---|---|---|
| Feuerball (Feuer) | Feuerkugel auf die dichteste Gruppe, Explosion | **A Glutboden:** die Explosion lässt 3 s brennenden Boden zurück<br>**B Zwillinge:** zwei kleinere Kugeln auf die zwei dichtesten Gruppen | **A Durchschlag:** der bisherige Sprung (fliegt durch alles, riesige Explosion am Ziel)<br>**B Meteor:** fällt in 3D vom Himmel, größter Radius, normale Gegner taumeln | **A Glutkern:** nach der Explosion springen drei kleine Kugeln zu nahen Gruppen<br>**B Kleine Sonne:** die Kugel bleibt 3 s als Sonne stehen, zieht normale Gegner an und brennt sie |
| Kettenblitz (Blitz) | Ein Blitz springt von Gegner zu Gegner | **A Gabelung:** jeder Sprung teilt sich einmal (mehr Ziele, weniger je Ziel)<br>**B Leiter:** springt zuerst auf brennende, verlangsamte, gefrorene oder markierte Gegner und trifft sie doppelt | **A Sturmnetz:** der bisherige Sprung (etwa 30 Ziele, Flächentreffer)<br>**B Gewitterzelle:** eine Wolke über der dichtesten Gruppe wirft 4 s lang Blitze | **A Kugelblitz:** am letzten Ziel entsteht ein Kugelblitz, der 3 s zum nächsten Pulk rollt<br>**B Himmelsschlag:** jeder dritte Kettenblitz endet in einer großen Blitzsäule |
| Frostnova (Eis) | Eisring um dich, sobald Gegner nahe sind; friert normale Gegner kurz ein | **A Splitter:** Eingefrorene zerspringen beim Tod und treffen ihre Nachbarn<br>**B Schockwelle:** stößt weit zurück statt einzufrieren (Platz schaffen) | **A Eiszeit:** der bisherige Sprung (etwa das halbe Bild)<br>**B Eisgefängnis:** kleiner Ring, aber normale Gegner 3 s und Eliten 1,5 s eingefroren | **A Permafrost:** der Boden bleibt 4 s gefroren, alles darin ist langsam<br>**B Eissäulen:** sechs Säulen bleiben 5 s als Wände stehen |
| Sternenfall (Licht) | Sternsplitter fallen auf Gegner in der Nähe | **A Schauer:** doppelt so viele, halb so stark<br>**B Komet:** ein großer Einschlag statt vieler kleiner | **A Himmelszelt:** der bisherige Sprung (Splitter im ganzen Bild)<br>**B Sternenkreis:** die Splitter fallen als Ring um dich; wer hindurchläuft, wird getroffen | **A Sternenregen:** das Muster fällt 5 s lang immer wieder<br>**B Polarstern:** ein Stern bleibt 6 s über dir und schießt auf das stärkste Ziel |
| Gravitationsbrunnen (Dunkelheit) | Zieht Gegner zu einem Punkt zusammen | **A Implosion:** zum Schluss eine Explosion in der Mitte<br>**B Fluch:** Gegner im Sog nehmen 20 % mehr Schaden von allem | **A Schlund:** der bisherige Sprung (doppelt so groß)<br>**B Zwillingsbrunnen:** zwei Brunnen, zwischen ihnen ein Strahl | **A Schwarzes Loch:** verschlingt normale Gegner unter 25 % Leben<br>**B Gegenpol:** zum Schluss schleudert er alle nach außen, sie taumeln 1 s |
| Sonnenurteil (Licht) | Nach kurzer Ladung schlägt eine Lichtsäule auf ein Ziel | **A Markierung:** Getroffene sind 4 s markiert und nehmen 15 % mehr Schaden von allem<br>**B Echo:** die Säule schlägt 1 s später noch einmal ein | **A Sonnenzorn:** der bisherige Sprung (×1,8)<br>**B Wandernde Säule:** die Säule zieht 3 s eine Linie durch den Pulk | **A Jüngstes Gericht:** nach dem Einschlag fallen kleine Säulen auf die fünf stärksten Gegner im Bild<br>**B Heiliger Boden:** um die Säule ein Lichtkreis, der dich 4 s heilt, solange du darin stehst |
| **Klingenwirbel** (Wind, neu) | Drei Windklingen kreisen um dich; jeder Kombo-Abschluss schleudert sie kurz nach außen | **A Weiter Kreis:** großer, langsamer Kreis<br>**B Enger Kreis:** dicht und schnell, für den Nahkampf | **A Bumerang:** der Kombo-Abschluss wirft sie durchs halbe Bild und zurück<br>**B Geschossfänger:** die Klingen zerstören Geschosse normaler Gegner | **A Wirbelsturm:** jeder dritte Kombo-Abschluss macht aus ihnen einen Tornado (3D), der 3 s durch die Gegner zieht<br>**B Schleier:** bei jeder Rolle ziehen die Klingen eine Schneise hinter dir her |
| **Frostlanze** (Eis, neu) | Eine Eislanze durchbohrt alles in einer Linie zum stärksten Gegner; Verlangsamte und Gefrorene nehmen doppelten Schaden | **A Frostspitze:** jeder Getroffene ist danach verlangsamt<br>**B Rückkehr:** die Lanze fliegt zu dir zurück und trifft erneut | **A Gletscher:** die Lanze lässt eine Eisspur zurück, die verlangsamt<br>**B Dreizack:** drei Lanzen im Fächer | **A Zersplittern:** wen sie tötet, zerspringt in Splitter, die weiterfliegen<br>**B Eiswand:** die Lanze bleibt am Ende 4 s als Eiswand stehen |

*Passive Fähigkeiten (Überleben)*

| Fähigkeit (Art) | Grundwirkung | Rang 3 | Rang 6 | Rang 9 |
|---|---|---|---|---|
| Erneuerung (Heilung) | heilt laufend; dreifach nach 4 s ohne Schaden | **A Ruhe:** dreifach schon nach 2,5 s<br>**B Kampfheilung:** immer 50 % mehr, aber nie dreifach | **A Überfluss:** Heilung über volles Leben wird Schild (bis 20 % des Lebens)<br>**B Partikelheilung:** jeder eingesammelte Partikel heilt ein wenig | **A Zähigkeit:** unter 30 % Leben doppelte Heilung<br>**B Lebensquelle:** alle 20 s entsteht unter dir eine Quelle, die 4 s stark heilt |
| Splitterschild (Schild) | Schild; zerbricht er, explodiert er | **A Schneller Kristall:** lädt nach 4 statt 7 s<br>**B Großer Bruch:** die Explosion ist doppelt so groß | **A Splitterhagel:** die Explosion schießt Splitter weit hinaus<br>**B Zwei Schichten:** zwei Schichten, jede explodiert | **A Kristallregen:** solange er hält, fallen alle 2 s Splitter auf nahe Gegner<br>**B Kristallkörper:** zerbricht er, bist du 1,5 s unverwundbar |
| Lebensschild (Schild) | Schild; zerbricht er, heilt er dich | **A Schnell:** lädt nach 6 statt 10 s<br>**B Tiefe Wurzeln:** halber Schild, doppelte Heilung | **A Dornenschild:** nimmt der Schild einen Treffer, nehmen Gegner in deiner Nähe Schaden (statt „Geteilt“, 02.12.: Begleiter haben kein Leben)<br>**B Schwächung:** zerbricht er, machen nahe Gegner 3 s 30 % weniger Schaden | **A Phönixschild:** zerbricht er, lodert 3 s ein Feuerkreis um dich<br>**B Kombo-Schild:** jeder Kombo-Abschluss lädt ihn sofort wieder |
| Frosthauch (Kontrolle) | Kälte um dich verlangsamt; ein Frostpuls stößt zurück | **A Weite Kälte:** größerer Kreis<br>**B Frostfährte:** deine Rolle hinterlässt ein Eisfeld | **A Einfrieren:** der Puls friert normale Gegner 1 s ein<br>**B Eispanzer:** je verlangsamtem Gegner in der Nähe 2 % weniger Schaden (höchstens 20 %) | **A Schneesturm:** die Kälte schadet laufend<br>**B Kältekette:** Verlangsamte verlangsamen ihre Nachbarn |
| Hirschgeist (Begleiter) | Sturmlauf durch die Gegner | **A Hüter:** bleibt bei dir und stößt zurück, wer zu nahe kommt<br>**B Doppelsturm:** zwei Sturmläufe nacheinander | **A Herde:** ein zweiter Hirsch<br>**B Dornenfährte:** der Sturmlauf lässt Ranken zurück, die festhalten | **A Großer Hirsch:** Sturmlauf durch das ganze Bild<br>**B Geisterpakt:** steht er neben dir, nimmst du 20 % weniger Schaden |
| Lichtfee (Begleiter) | heilt in Abständen; bei vollem Leben schießt sie | **A Fürsorge:** heilt doppelt unter 40 % Leben<br>**B Kampffee:** schießt immer, heilt halb so oft | **A Zweite Fee**<br>**B Lichtschild:** gibt alle 15 s einen Schild | **A Lichtkreis:** jede Heilung hinterlässt 3 s einen Kreis, in dem Gegner langsamer sind<br>**B Sternenband:** ein Lichtstrahl zwischen ihr und dir trifft alles, was ihn kreuzt |
| **Geisterschritt** (Ausweichen, neu) | Rollst du durch einen Treffer (perfektes Ausweichen), ist die Rolle sofort wieder bereit und du heilst ein wenig | **A Konter:** danach 2 s 30 % mehr Schaden<br>**B Nachbild:** ein Nachbild bleibt 2 s stehen und zieht normale Gegner auf sich | **A Zeitriss:** perfektes Ausweichen verlangsamt 1 s alle normalen Gegner und Eliten<br>**B Zweite Rolle:** du kannst zweimal hintereinander rollen | **A Gegenschlag:** perfektes Ausweichen gibt eine Ladung (Stufe B)<br>**B Phantom:** perfektes Ausweichen macht dich 1,5 s unverwundbar |
| **Dornenwall** (Kontrolle, neu) | Wer dich berührt, nimmt Schaden und wird zurückgestoßen (jeder Gegner höchstens einmal je Sekunde) | **A Spitze Dornen:** doppelter Schaden<br>**B Weiter Stoß:** doppelter Rückstoß, sie taumeln | **A Ranken:** wer dich berührt, hängt 1,5 s fest<br>**B Gift:** Gift über 4 s, springt beim Tod über | **A Dornenwelle:** alle 8 s eine Dornenwelle um dich<br>**B Spiegeldornen:** Geschosse normaler Gegner, die dich treffen, fliegen als Dornen zurück |
| **Kriegeratem** (Heilung, neu) | Jeder Kombo-Abschluss heilt 1 Leben je getroffenem Gegner (höchstens 6) | **A Tiefer Atem:** höchstens 12<br>**B Zweiter Wind:** jeder Kombo-Abschluss gibt 2 s 15 % mehr Lauftempo | **A Blutrausch:** unter 50 % Leben doppelte Heilung<br>**B Ruhiger Atem:** jeder Kombo-Abschluss macht die Rolle 0,5 s früher bereit | **A Kampfschrei:** der Kombo-Abschluss stößt nahe Gegner zurück<br>**B Makelloser Atem:** solange du Makellos-Ladungen hast, heilt jeder Abschluss doppelt |
| **Bollwerk** (Stellung, neu) | Stehst du 0,8 s still, nimmst du 30 % weniger Schaden, bis du dich bewegst | **A Schnell fest:** schon nach 0,3 s<br>**B Wanderndes Bollwerk:** die halbe Wirkung auch im Gehen | **A Wall:** solange du stehst, prallen Geschosse normaler Gegner ab<br>**B Erdung:** Stehen heilt laufend | **A Fels:** nach 3 s Stehen stößt eine Erdwelle alle nahen Gegner weg<br>**B Ausbruch:** läufst du nach mindestens 1 s Stehen los, rollt eine Erdwelle in Laufrichtung |
| **Moosgolem** (Begleiter, neu) | Ein Golem aus Moos und Stein zieht nahe normale Gegner auf sich; fällt er, steht er nach 12 s wieder auf | **A Dicke Rinde:** doppeltes Leben<br>**B Dornenrinde:** wer ihn schlägt, nimmt Schaden | **A Zweiter Golem**<br>**B Steinregen:** fällt er, zerbricht er in Steine, die Gegner treffen | **A Uralter Golem:** groß, Wurzeln halten Gegner um ihn fest<br>**B Felswurf:** wirft alle 5 s einen Felsen auf die dichteste Gruppe |
| **Notwehr** (Lage, neu) | Unter 35 % Leben läufst du 20 % schneller, und deine Abklingzeiten laufen doppelt so schnell | **A Früher Alarm:** schon unter 50 %<br>**B Adrenalin:** beim Eintreten 1,5 s unverwundbar (höchstens alle 30 s) | **A Zweite Luft:** beim Eintreten heilt dich 15 % (höchstens alle 60 s)<br>**B Raserei:** 30 % mehr Schaden | **A Letzter Funke:** beim Eintreten eine Flammenexplosion, normale Gegner fliehen 2 s<br>**B Blut und Ehre:** in Notwehr gibt jeder Kombo-Abschluss zwei Ladungen |

*Hits 7–9 (Namen und Optik vorläufig, aus den Hits 1–6 abgeleitet, bis Codex sie entwirft)*

| Klasse | 7 | 8 | 9 |
|---|---|---|---|
| Held | Doppelwelle | Kreuzhieb | Himmelsspalter (Schlag mit Erdwelle nach vorn) |
| Arkanistin | Sternenlanze (durchbohrt) | Doppelnova | Kometenfall |
| Waldläufer | Durchschuss (durchbohrender Pfeil) | Neunerfächer | Sternenpfeil (zerbirst in Splitter) |
| Samurai | ~~Iai~~ Blitzhieb (seit 08.12., Finale) | ~~Kreuzschnitt~~ Kreuzhieb | ~~Mondsichel~~ Mondkreis: Aufladen, Rundumschnitt, drei Schwertkreise (bis 17.12.: 5 s) |

*Entladung der Ladung (Stufe B): die Klasse gibt die Form, das Element verändert sie*

| Klasse | ohne Element | Feuer | Eis | Blitz |
|---|---|---|---|---|
| Held | Klingensturm: 1 s Wirbel um dich | hinterlässt 3 s einen Brandring | friert normale Gegner 1,5 s ein | wirft sechs Blitze auf Gegner im Umkreis |
| Arkanistin | Arkane Welle: ein Ring läuft vom Körper nach außen | der Ring brennt nach | der Ring verlangsamt, Gefrorene zerspringen | ein Kugelblitz kreist 3 s um dich |
| Waldläufer | Pfeilregen auf die dichteste Gruppe | der Boden brennt | ein Eisfeld bleibt | die Pfeile verketten |
| Samurai | *entfällt seit 08.12.2026: die Ladungen führen in ihre Combos, das Finale verbraucht sie ([[Klassen]] 3)* | | | |

*Makellos-Entladung (Stufe C + D): das Element bestimmt die Form*

| Klasse | ohne Element | Feuer | Eis | Blitz |
|---|---|---|---|---|
| Held | Klingenkaiser: sechs Geisterschwerter kreisen 8 s und stoßen auf Gegner | Flammenschwert: ein riesiges Schwert fällt vom Himmel (3D), danach 5 s Feuerkreis | Frostritter: ein Ritter aus Eis kämpft 10 s neben dir | Donnerklinge: 8 s lang ruft jeder Auto-Hit einen Blitz auf sein Ziel |
| Arkanistin | Sternenstrahl: 6 s Strahl auf das stärkste Ziel | Drachenatem: 10 s Feuerstrahl wie der des Drachen, schwenkt durch den dichtesten Pulk | Frostsphäre: alles im großen Kreis friert 3 s ein und zerspringt dann (Bosse nicht) | Gewitterkrone: 8 s fallen Blitze nacheinander auf alles im Bild |
| Waldläufer | Falke: Begleiter für 10 s, stößt auf Ziele | Phönix: fliegt 10 s Kreise und brennt alles darunter | Frostwolf: kämpft 10 s, jeder Biss verlangsamt | Sturmadler: 10 s Blitze aus der Luft |
| Samurai | *entfällt seit 08.12.2026 (keine Makellos-Ladungen; [[Klassen]] 3)* | | | |

Wind, Erde, Licht und Dunkelheit folgen, sobald diese Elemente Versionen bekommen.

**DESIGN (beschlossen, Nutzer 02.12.2026 abends): Elemente der Zauber, Reaktionen, Fusion, Duo-Karten**
- Anlass: Nutzer: „Model Reaktion finde ich gut, will ich haben. Und Fusion mag ich eigentlich auch … die Ideen mit den Paaren quasi keine neuen Zauber, sondern Kombinationen, wenn der Schaden aufeinander trifft … wenn die Gegner eingefroren, geschockt oder verbrannt sind, dann die Affinität von der Waffe draufkommt, soll es immer den Effekt von einem Paar haben.“ Antworten auf die Rückfragen am selben Abend: jeweils die Empfehlung des Agenten.
- **Festes Element je Zauber** (ersetzt „Zauber tragen keine Elemente“ vom 29.11.; ein Wahlsystem an Zaubern gibt es weiter nicht): das Thema ist das Element. Feuer: Feuerball, Flächenbrand (seit 12.12., ersetzt die Glutspur). Eis: Frostnova, Frostlanze. Blitz: Kettenblitz, Donnerluchs (seit 13.12., ersetzt das Sturmtotem). Licht: Sternenfall, Sonnenurteil. Dunkelheit: Gravitationsbrunnen, Nachtraben (seit 13.12., ersetzen die Seelenernte). Erde: Lawine (seit 13.12., ersetzt den Bebenschritt). Wind: Klingenwirbel.
- **Zustände:** Ein Zaubertreffer hinterlässt den Zustand seines Elements: Brand (Feuer), Frost (verlangsamt oder eingefroren, Eis), Schock (Blitz), Markierung (Licht), Fluch (Dunkelheit), Erschütterung (Erde), Aufwind (Wind). Sie stehen sichtbar an der Silhouette (Leitbild G5, Kampf & Begegnungen 7); seit 05.12. färbt der Zustand den ganzen Körper in seinem Element, Eingefrorene sind ganz hellblau (Nutzer).
- **Ersetzt am 25.12.2026 (Nutzer): Nur eine Fähigkeit mit zwei verschiedenen Kugeln reagiert, und nur mit sich selbst (oben „Nur die Fähigkeit selbst reagiert“).** Bis dahin galt: **Reaktion durch Zauber und Waffe (seit 15.12.2026, Nutzer nach dem Spieltest: „Die Elementreaktionen, die soll es ja immer geben. Die sollen ja doch nicht an Knoten geknüpft sein. Das ist nur 'ne Grundmechanik von meinem Spiel.“):** Trifft ein Zauber einen Gegner mit dem Zustand eines anderen Elements, geht die Reaktion des Paars mit dem Schaden dieses Treffers los und verbraucht den Zustand. Ein Gegner reagiert höchstens alle 1,5 s auf Zauber (neuer, ungetesteter Wert des Agenten, derselbe Abstand wie bei der Fusion); Paare ohne Reaktion überschreiben nur den Zustand. Der Abschluss mit Element zündet weiter wie im Folgenden. ~~Reaktion nur durch die Waffe:~~ ~~Trifft ein Auto-Hit mit der Element-Affinität seines großen Knotens …~~ **Seit 05.12. (Nutzer: „mit meinem nächsten Auto-Hit am besten immer der Dreier oder der Sechser, der Endabschluss, der muss das auslösen“):** Nur der Abschlusstreffer eines großen Knotens (Hit 3, 6, mit dem vierten Knoten auch 9) mit dessen Element löst auf einem Gegner mit dem Zustand eines anderen Elements die Reaktion des Paars aus und verbraucht den Zustand. **Seit 08.12.2026 (Nutzer: „der Mob hat den Zustand nicht mehr“, „die Färbung soll raus“):** Mit dem Zustand enden alle Element-Wirkungen auf dem Gegner (Brand, Verlangsamung, Schock, Einfrieren, auch was der auslösende Treffer selbst hinterlässt), und mit ihnen jede Färbung. Was die Reaktion danach selbst bewirkt (Dampf verlangsamt), bleibt. Eine Verlangsamung allein zeigt den Körper nicht mehr als Eis, nur das Einfrieren und der Frost-Zustand. Andere Hits und Abschlüsse ohne Element (Knoten nicht voll oder ohne Elementversion) lassen den Zustand stehen; er verfällt nach 4 s (Nutzer 05.12.: „nur mit Element, wie heute“). Der Moment des Zündens ist sichtbar: Körper blitzt auf und schwillt an, ein kleiner Funkenstoß springt ab, ~~der Name der Reaktion schwillt an~~ (seit 06.12. kein Name als Text, Nutzer) ([[Fähigkeiten, VFX & Audio]] 3). ~~Zauber zünden sich nicht gegenseitig. So werden die Talente (Element der großen Knoten) für die Zauber wichtig.~~ (ersetzt am 15.12., siehe oben) ~~Der Name der Reaktion steht kurz über dem Gegner;~~ Seit 06.12. erscheint kein Name als Text, man sieht die Reaktion an ihrem Effekt (Nutzer, Spieltest 17); eine Übersicht aller Paare steht im Pausemenü.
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
  | Feuer + Licht | Sonnenfeuer | Der Brand heilt dich, solange er brennt |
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
- **Fusion auf Rang 9 (Vorbild HoloCure):** Stehen zwei Zauber verschiedener Elemente auf Rang 9, kann im Level-up eine Fusionskarte kommen. Präzisiert 05.12. (Nutzerfrage): Die Karte liegt bei jedem Stufenaufstieg auf dem letzten Platz, solange ein solches Paar da ist; nimmt man sie nicht, kommt sie wieder. Jedes Paar fusioniert einmal und bleibt den Lauf über fusioniert; eine fusionierte Fähigkeit fusioniert nicht noch einmal. Es braucht ein Paar mit Reaktion (heute mit Feuer, Eis oder Blitz). Mit 3 aktiven Plätzen sind höchstens 2 Fusionen und eine einzelne Fähigkeit möglich; die Idee „3 × 2 Fusionen“ (Fusionsplatz oder 4 Plätze) hat der Nutzer am 05.12. nicht gewählt („so lassen“). Die Fusion vereint beide in einem Platz (der zweite wird frei), wirkt wie beide zusammen und löst ihre Paar-Reaktion selbst aus, ohne Waffe. Gilt für aktive Zauber. **Seit 03.12. (Nutzer):** Das Icon setzt sich aus beiden Zauber-Icons zusammen (links und rechts, goldener Strich in der Mitte, Elementzeichen); ~~die Karte nennt Herkunft („aus Kettenblitz + Feuerball“), beide Elemente und die Reaktion, Einzelheiten erscheinen beim Überfahren mit der Maus.~~ ~~Seit 08.12.2026 (Nutzer: „Nach der Fusion zeigt die Karte nur die neue Fähigkeit“): Die Fusion ist eine neue Fähigkeit und heißt wie ihre Reaktion („Überladung“, Art „Fusion“). Ihre Karte zeigt das Icon, die Gleichung der Reaktion und deren kurze Zeile; die zwei alten Fähigkeiten stehen nur klein als Herkunft darunter. Zeigt man auf eine davon, erscheint ihre eigene Karte (Spieltest 05.12., Punkt 12). Keine Erklärung, wie eine Fusion entsteht, keine Beispiele, kein Satz zum geteilten Platz.~~ (gilt nur noch in der GameMaker-Vorlage). **Seit 22.12.2026 (Nutzer, Godot-Fassung):** Eine Fusion heißt nach ihren beiden Zaubern („Feuerball + Hagelschlag“), überall gleich (Karten, Pause, Meldung, Schadensmesser), denn die Reaktion gibt es auch ohne Fusion. Die Karte sagt, was die Fusion bringt; die Reaktion steht klein darunter („Zuendet: Dampf“ mit ihrer kurzen Wirkung). **Eine Fusion ist ein Zauber (Nutzer 22.12.2026, Godot-Fassung):** Beide lösen zusammen aus, mit einer gemeinsamen Abklingzeit in der Mitte beider („Mittelmaß“). (1) Zauber, die um die Heldin fliegen oder rund um sie wirken, bleiben immer bei ihr und sind der erste; an ihrem ersten Treffer löst der andere aus. (2) Wirken beide um sie, starten sie gleichzeitig bei ihr. (3) Sonst fliegt der erste wie gewohnt und der zweite entfaltet sich dort, wo er trifft. (4) Ist niemand in der Nähe, löst der andere nach kurzer Zeit von ihr aus. Beide behalten ihren vollen Schaden; der schnellere löst zwischendurch einmal mehr mit aus, damit er so oft kommt wie allein (keine Fusion soll deutlich schlechter sein als beide Zauber getrennt). **Ränge der Fusion** (+8 % Reaktionsschaden, Wahlen auf 3, 6, 9) kommen erst, wenn alle Plätze belegt und alle anderen Zauber auf Rang 9 sind.
- **Gabe (bis 03.12. „Duo-Karte“; Nutzer 03.12.: zu stark und „zu viel“): höchstens eine je Lauf, selten angeboten, schwächere Werte** (umgesetzt 03.12.: etwa eine von acht Stufen, Reaktion ×1,25 statt ×1,5; erste Werte). Bisheriger Entwurf:
- **Duo-Karten (Vorbild Hades):** Hast du einen Zauber mit Element A und eine Waffen-Affinität B, kann im Level-up eine Duo-Karte zu dieser Reaktion kommen. Sie verstärkt genau diese Reaktion (größer, stärker, eine Zusatzwirkung) und belegt keinen Platz.
- **Lesbarkeit (Nutzer: „ob es irgendwann zu viel wird“):** Plätze ~~bleiben 4 + 4~~ seit 04.12. 3 + 3; Zustände an der Silhouette, ~~Reaktionsname über dem Gegner~~ **seit 06.12. kein Name als Text, die Reaktion zeigt sich nur am Effekt** (Nutzer, Spieltest 4 und 17), Übersicht im Pausemenü. Danach gründlicher Durchgang über die ganze Oberfläche (Nutzer: „die ganze UI mit allen Sachen nochmal anpassen … auf hohem Niveau“), sobald alle neuen Systeme stehen.
- **Lesbar wie eine Sammelkarte (Nutzer, Spieltest 08.12.2026):** Symbole zuerst, der Text ergänzt nur; wer den Text einmal gelesen hat, erkennt später am Symbol, was passiert. Gilt für Zauber, Reaktionen, Fusion und Talente.
  - **Reaktion als Gleichung:** Eine Reaktion ist eine Grundregel zweier Elemente, unabhängig von der Fähigkeit. Sie steht überall gleich: `[Feuer] + [Eis] = [Dampf]` mit den Elementsymbolen, darunter eine kurze Zeile („Wolke, bremst und schadet“). Manches soll der Spieler selbst herausfinden; das Bild der Reaktion erklärt den Rest. Die Wirkungen der Tabelle oben bleiben.
  - **Elementfenster:** unter dem Kreis der Elemente eine Regel in zwei Sätzen (seit 15.12.: „Zauber hinterlassen ihr Element. Trifft ein Zauber oder Combo-Hit mit einem anderen Element, zündet die Reaktion.“), darunter die eigenen Reaktionen als Gleichungen. Die Linie zwischen zwei Elementen zeigt beim Überfahren nur die Gleichung und die kurze Zeile, ohne „Deine Kombination“ und ohne Fusionsteil.
  - **Symbole:** 21 Reaktionen, Fusion, Combo-Hit und ein festes Vokabular der Wirkungen (Fläche, Kette, Explosion, über Zeit, Verlangsamen, Betäuben, Festhalten, Zusammenziehen, Heilen, Begleiter, Geschosse) zeichnet Codex (`FirstGame_ArtPack/ui/AUFTRAG_CODEX_SYMBOLE_REAKTIONEN_2026-12.md`). Bis zum Einbau der gelieferten Symbole steht an ihrer Stelle der Name. Jede Fähigkeit und jede Fusion hat ihr eigenes Symbol in 64 × 64 px (Nutzer 18.12.2026). Seelenbrand soll ohne Text verständlich werden (Nutzer: „zu komplex“); seine Wirkung bleibt.

**Stand der Umsetzung:** vier Plätze (seit 04.12. drei), die zwölf neuen Fähigkeiten und die Wahlränge aller 24 sind seit 02.12. im Spiel ([[Godot-Fassung|Zauber & Passiva]]; seit 12.12. ohne die Glutspur: elf und 23); die Kombo-Ladungen folgen (Roadmap K31). Abweichung vom Entwurf: Lebensschild Rang 6 A ist „Dornenschild“ statt „Geteilt“.

### Spieltest 04.12. abends (Nutzer)
Anlass: dritter eigener Spieltest. Bei Minute 11 schon 2,48 Mio. Schaden, „der Held ist viel zu stark“; das Tempo der Stufen ist bei Minute 14 in Ordnung. Gegner kommen zu langsam nach und sterben zu schnell (Folgen für Gegner: [[Kampf & Begegnungen]] 7).
- **Plätze:** je **3 aktive und 3 passive** (ersetzt 4 + 4 vom 02.12.). Ein voller Build braucht damit 6 × 9 = 54 Aufstiege.
- ~~**Haki bleibt** auf Rang 9 (das Entfernen hat der Nutzer im selben Gespräch zurückgenommen).~~ *Ersetzt 05.12.2026: Haki ist ganz raus (oben „Rang 9 ohne Haki“).*
- ~~**Reaktionen bleiben beim Auto-Hit**~~ (ersetzt am 15.12. und 25.12.2026, oben „Nur die Fähigkeit selbst reagiert“; Nutzerentscheidung auf die Frage, ob Zauber untereinander reagieren): Zauber markieren ihr Ziel mit ihrem Element, nur ein Auto-Hit mit dem Element seines großen Knotens löst die Reaktion aus; Fusionen lösen ihr eigenes Paar aus.
- **Begleiter mit Abstand und eigenem Weg:** Begleiter laufen eigenständig zu wechselnden Plätzen rund um den Helden (nie vor ihm) und kommen zurück, wenn er sich entfernt. Der Hirschgeist hält 80–150 px Abstand, wandert ständig und ist zwei Drittel so groß wie bisher („der muss nicht bei mir sein“); Lichtfee, Moosgolem und Fuchs halten ebenfalls mehr Abstand. „Großer Hirsch“ wird nicht mehr vergrößert gezeichnet (eine Pixelgröße, [[Fähigkeiten, VFX & Audio]] 3); die Wahl wirkt über den Sturmlauf.
- **Anzeige der Wahl:** Beim Überfahren einer Fähigkeit im HUD stehen die gewählten Wahlränge im Hinweis; bei einer Fusion ~~beide Fähigkeiten mit Namen, Elementen, Reaktion und ihren Wahlrängen~~ seit 08.12. die Fusion unter dem Namen ihrer Reaktion mit ihrer kurzen Zeile, der Herkunft und den Wahlrängen beider Fähigkeiten.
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

**Seit 29.11. (Menü von Codex):** Escape öffnet das Pausenmenü mit den Reitern Status, Ausrüstung, Zauber, Talente, Optionen; Taste **T** öffnet es direkt im Reiter Talente, Tab die Weltkarte. Das Spiel pausiert. Ablauf und Gestaltung: Abschnitt „Große Knoten, Auto-Hits 1–6, Fundorte und Ziele“ oben und [[Godot-Fassung|UI, HUD & Menüs]].
- **Marker und Minimap (Nutzer, Spieltest 22 und 23, Soll seit 07.12.):** Ein Linksklick auf die Weltkarte oder die Minimap setzt einen Marker, ein Rechtsklick auf einen Marker entfernt ihn (Pad auf der Karte: A und X). Bis zu fünf Marker, jeder in eigener Farbe; ein sechster verdrängt den ältesten. Im Lauf steht ein Marker im Bild an seinem Platz, für einen außerhalb zeigt ein Pfeil in seiner Farbe am Bildrand dorthin. Marker gelten für den Lauf und das Level, in dem sie gesetzt wurden. Die Minimap (seit 10.12.2026 oben rechts, HUD nach Konzept A) ist die Weltkarte im Kleinen: Gelände, unerkundetes Gebiet dunkel, gefundene Orte, Ziel, Beute, der Zeiger des Helden mit seinem Sichtfeld und die Marker.
- **Knotenzustände:** gesperrt (dunkler Orb), verfügbar (Goldrand), investiert (Klassenfarbe). Große Knoten sind doppelt so groß, tragen einen zweiten Ring, ~~ihre Ränge~~ (seit 15.12. ist Rang 2 ein eigener Knoten daneben) und die Aufschrift „Hit 2-3“ bzw. „Hit 4-6“ und leuchten in der Farbe der aktiven Version.
- ~~**Verbindungen** nur innerhalb eines Bereichs; Voraussetzungen aus anderen Bereichen nennt die Detailkarte („Braucht: …“).~~ Seit 15.12. verbinden die Linien des Netzes auch die Bereiche; die Detailkarte nennt „Braucht: einen erlernten Nachbarn“ oder den großen Knoten davor.
- **Detailkarte:** Name, Wirkung jetzt und im nächsten Rang, fehlende Voraussetzungen, Talentpunkte und Kosten; der Knopf nennt den Grund, wenn nicht gekauft werden kann. Große Knoten zeigen dazu ihre Hits und eine laufende Vorschau; im Ring der Elemente Partikel und Preis der gewählten Version.
- **HUD:**
  - „Talentpunkte: N [T]“ neben der Stufe
  - Einblendung „+1 Talentpunkt (Stufe 8) – [T]“
- **Schadensmesser (Nutzer 17.12.2026, K70, Vorbild: die Schadensmesser-Add-ons in World of Warcraft):** je Quelle eine Zeile mit Gesamtschaden, Schaden pro Sekunde (seit ihrem ersten Treffer) und Anteil: Waffe, jede Fähigkeit, eine Fusion als eine Zeile aus beiden Fähigkeiten, Entladungen, Reaktionen. Seiten Schaden, Heilung und Schutz (abgewehrter Schaden). Klein im HUD oben links (die fünf stärksten, Taste M schaltet ihn ein und aus, die Wahl bleibt gespeichert), groß im Reiter Status der Pause und neben dem Abschlussbild. Vorher zeigte die Übersicht den Schaden einer fusionierten Fähigkeit nicht.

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
  - Die Seltenheit folgt den Gewichten des Levels: Level 1 nur weiß, Gelb ab Level 3, Legendär ab Level 5 (`equipment_config`, [[Godot-Fassung|Ausrüstung]]).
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
  - Ausrüstung im Reiter „Ausrüstung“ des Pausemenüs. Die HUD-Leiste mit den sechs Plätzen ist seit 28.11. entfernt (Nutzerauftrag).
- **Sichtbarkeit am Charakter (seit 24.11.2026):**
  - Ausrüstung ändert das Aussehen der Figur nicht, seit 29.11. auch die Waffe nicht (sie gehört zur Zeichnung der neuen Figuren); alle Teile wirken über ihre Werte ([[Visuelles Leitbild & Animation]] 5.5a).
  - Der Talisman ist nicht sichtbar.
  - Details und Grenzen: [[Godot-Fassung|Charaktergrafik]].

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
