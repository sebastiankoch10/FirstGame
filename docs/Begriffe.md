---
tags: [begriffe, glossar, nachschlagen]
updated: 2026-12-26
---
# Begriffe

Die Wörter des Projekts in einfachen Sätzen, so wie der Nutzer sie benutzt. Angelegt am 24.12.2026 (Nutzer).

- **Nur Wörter, keine Regeln.** Regeln und Zahlen stehen in den verlinkten Dokumenten. Bei einem Widerspruch gelten sie, nicht diese Liste.
- **Fett** steht das Wort, wie es in Plänen, Fragen und Berichten vorkommt. Namen aus dem Code stehen nur zum Wiederfinden dabei.
- Seit 24.12.2026 ersetzt diese Liste das frühere Glossar in [[Leitbild]] 7 (Nutzer). Agenten benutzen ihre Wörter in Plänen, Fragen und Berichten (`AGENTS.md` „Wörter des Nutzers“).
- Nicht gemeint ist das geplante Glossar im Pausemenü (K43); das ist eine Seite im Spiel.

## Spiel und Ablauf
- **Lauf** (auch Run): ein Durchgang durch ein Level, 30 Minuten. Sieg, Tod und Abbruch zählen gleich: Was gesammelt wurde, wird gutgeschrieben. → [[Leitbild]] 2
- **Level:** ein Ort der Reise, gespielt als eigener Lauf. Das nächste wird frei, wenn der Endboss besiegt ist.
- **Zwischenlevel:** ein kleiner Platz zwischen zwei Leveln, darin nur der Erzrivale. Man kommt mit dem Build hinein, mit dem man das Level davor geschafft hat. → [[Leitbild]] 2
- **Akt, Kampagne:** Drei Level sind ein Akt, drei Akte die Kampagne. → [[Leitbild]] 2
- **Reise:** die Folge der Orte: 1 Wald, 2 Tempel, 3 Versunkener Tempel, 4 Burg Nebelgrat, 5 Wüste aus Glas, 6 goldene Stadt. Level 7 bis 9 sind offen. → [[Roadmap & Vertical Slice]] „Levelorte“
- **Welt:** die 3D-Umgebung eines Levels. Im Code hat jede einen Schlüssel, etwa `glaswueste` oder `goldstadt`. → [[Welten]]
- **Weltregel:** Jede Welt wird an der goldenen Stadt gemessen. → [[Leitbild]] G21
- **Ausblick:** eine Stelle der Karte (ein Wahrzeichen, eine Kante über der Tiefe), an der die Kamera zurückfährt, solange kein Kampf ist. → [[Visuelles Leitbild & Animation]] 4.3a
- **Schlucht:** der tiefe Einschnitt quer durch die Waldkarte, unten ein leuchtender Bach; Stämme liegen als Brücken darüber. → [[Welten]] „Höhe und Tiefe der Welten“
- **Lagune:** das Wasser in der Mitte der Karte des Versunkenen Tempels; rundherum liegen acht Inseln, **Dämme** aus Stein verbinden sie. → [[Welten]] „Höhe und Tiefe der Welten“
- **Wolkenmeer:** die Wolken unter der Burg Nebelgrat, zu sehen über den Rand und in den Schluchten zwischen den Höfen. → [[Welten]] „Höhe und Tiefe der Welten“
- **Zisterne:** das Wasser unter dem Boden des Tempels, zu sehen durch Bodengitter und Einbrüche. → [[Welten]] „Höhe und Tiefe der Welten“
- **Wandel:** was sich in einer Welt über die 30 Minuten ändert (Licht, Wetter, Leuchten). → [[Visuelles Leitbild & Animation]] 4.3a
- **Antwort der Welt:** was die Welt zeigt, wenn jemand läuft oder etwas einschlägt (Fußspuren, Wellen, wackelnde Palmen); nur fürs Auge. → [[Visuelles Leitbild & Animation]] 4.3a
- **Weltverlauf:** Die Welt eines Levels verändert sich über die 30 Minuten. → [[Kampf & Begegnungen]] 10
- **Spielstand:** einer von dreien; er speichert von selbst. → [[Titel & Spielstände]]
- **Kontostufe:** die Stufe des Spielstands. Sie wächst mit der Erfahrung aller Läufe, und jede Stufe gibt einen Talentpunkt. Nicht zu verwechseln mit dem Elementarkonto.
- **Leben:** drei je Lauf.

## Karte und Orte im Lauf
- **Fundort:** ein besonderer Ort auf der Karte: Truhe, Ruine, Altar, Quelle, Schrein der Elemente, Vorratslager oder Wachort. → [[Karten & Etagen]]
- **Laufziel:** eine freiwillige Aufgabe im Lauf. Sie gibt Erfahrung für den Spielstand. → [[Karten & Etagen]]
- **Wächter:** die Elite, die an einem Wachort ruht, bis man hingeht (im Wald der Wurzelwächter). → [[Kampf & Begegnungen]] 7
- **Truhe:** gibt eine freie Wahl wie ein Stufenaufstieg.
- **Etage:** eine der drei Karten eines Laufs, jede zehn Minuten lang. Zur nächsten führt das Portal nach dem Boss. → [[Karten & Etagen]]
- **Feld** (vom Nutzer auch „Square“): eines der neun Vierecke, aus denen eine erzeugte Karte besteht; Tore verbinden es mit den Nachbarn. → [[Karten & Etagen]]
- **Umrisskarte:** die Karte auf Tab. Sie liegt als Umriss über dem laufenden Spiel und zeigt nur das Erkundete, der Rest ist Nebel; links steht der Schadensmesser. → [[Oberfläche]]
- **Ereignis:** ein freiwilliger Kampf auf der Karte, etwa eine **Arena** (Kampf gegen ihren Wächter) oder ein **Wellenkreis** (einen Kreis über drei Wellen halten). Die Belohnung ist eine Rune aus dreien. → [[Karten & Etagen]]
- **Bosshalle:** der Raum einer Welt, in dem der Boss wartet (die „Arena für den Endboss“). In Minute 10, 20 und 30 springt der Lauf dorthin. → [[Kampf & Begegnungen]] 10
- **Sprung:** der Übergang in die Bosshalle: Das Bild zerspringt und wird in ein Portal gezogen. → [[Kampf & Begegnungen]] 10
- **Portal:** erscheint nach dem Boss, besteht aus seinem Stoff und führt zur nächsten Etage, nach Minute 30 zur Abschlusskarte. → [[Kampf & Begegnungen]] 10

## Figuren und Gegner
- **Heldin:** die Figur, die man spielt. In der Godot-Fassung ist damit meist die Klasse Samurai gemeint. Der **Held** ist dagegen eine eigene Klasse.
- **Klassen:** **Held** (im Code `Sword`), **Arkanistin** (`Mage`) mit ihrem **Fuchs**, **Waldläufer** (`Ranger`), **Samurai** (`Samurai`). → [[Klassen]] 3
- **Horde:** die Menge der normalen Gegner. Das **Fußvolk** sind die normalen Gegner darin.
- **Trupp:** eine Gruppe Fußvolk, die zusammen erscheint und zusammen läuft (nur Godot-Fassung). Zwischen zwei Trupps bleibt eine **Gasse** frei, durch die man laufen kann. Die **Front** ist die Richtung, aus der gerade die meisten Trupps kommen. → [[Kampf & Begegnungen]] „Halbes Tempo und Trupps“
- **Elite, Miniboss, Hauptboss:** die höheren Gegnerränge. Der Rang beschreibt die Rolle, nicht die Schwierigkeit. → [[Kampf & Begegnungen]] 7, Zeitplan in [[Boss-Design]] H
- **Namen der Bosse:** **Der Chor** (`hydra`, früher Hydra), **Die Amme** (`silk`, früher Seidenkönigin), **Aschenflügel** (der Drache, `dragon`), **Die erste, zweite, dritte Tür** (`sentinel`, `warden`, `thornkeeper`; früher Wald-, Runen- und Dornenwächter). → [[Geschichte im Spiel]], [[Bosskatalog]]
- **Der Gast:** eine Gestalt der Geschichte. → [[Geschichte & Welt]] (verrät alles)
- **Chronik:** die Seite im Titelmenü und in der Pause, auf der jeder gefundene Satz der Geschichte steht. → [[Geschichte im Spiel]]

## Kampf
- **Auto-Hit** (auch Hieb): der Angriff der Klassenwaffe. Er läuft von selbst und wirft jedes Mal genau einen aktiven Zauber. Drei hat man von Anfang an, sechs nach dem Boss von Minute 10, neun nach dem von Minute 20.
- **Jeder dritte Hieb:** der starke Hieb einer Reihe (3, 6 und 9). Was Talente und Ausrüstung für ihn geben, gilt nur dort. Er ersetzt seit 26.12.2026 den **Ladungshieb** (und davor „Combo-Hit“, „Kombo-Abschluss“).
- **Lufthieb:** ein Hieb ohne Gegner in Reichweite der Waffe. Der Zauber fliegt trotzdem.
- **Ladung, Entladung** (nur Arkanistin): Jeder dritte Hieb lädt ihre Arkane Welle und, ohne Treffer an ihr, den Sternenstrahl; drei Ladungen entladen sich von selbst.
- **Rolle:** das Ausweichen. Sie schützt für einen kurzen Moment.
- **Warnung** (auch Vorzeichen, Telegraph): alles, was eine Attacke vor dem Treffer ankündigt. Die Attacke zeigt es selbst, es gibt keine eigene Markierung. → [[Kampf & Begegnungen]] 5
- **Aktive Phase:** die Zeit, in der eine Attacke Schaden machen kann.
- **Gefahrenfläche:** eine Fläche am Boden, die Schaden macht. → [[Bosse]]
- **Trefferkreis:** der Kreis unter den Füßen der Heldin, so breit wie ihr Körper. Nur er kann getroffen werden, von Flächen und von Geschossen; ihr Schatten ist genau so groß. Früher: Trefferkern in der Körpermitte. → [[Kampf & Begegnungen]] 2
- **Blaues Pack:** eine Gruppe Monster, die blau leuchtet; alle haben dieselbe Fähigkeit (Feuerspur, Explosiv, Gewitter …). → [[Kampf & Begegnungen]] 7
- **Gelbes Pack:** ein starker Anführer (die Elite) mit mehreren Fähigkeiten und seine Gruppe, die eine davon teilt. Im Code heißen beide `FoePacks`.
- **Normaler Hieb** (eines Bosses): ein schneller Angriff ohne Namensleiste zwischen den großen Angriffen. → [[Boss-Design]] E6
- **Großer Angriff:** ein Angriff eines Bosses mit Namensleiste.
- **Aufgabe** (eines Bosses): ein großer Angriff, bei dem man etwas Bestimmtes tun muss, zum Beispiel wegsehen, hinter den Mond laufen oder Pilze austreten. → [[Boss-Design]] E6
- **Vernichtungsangriff:** der letzte Angriff eines Bosses, wenn seine Kampfzeit abgelaufen ist.
- **Erzrivale:** der Gegner aller Zwischenlevel, der Ritter ohne Gesicht. Er sieht jedes Mal etwas anders aus, kann jedes Mal einen Angriff mehr und geht, statt zu sterben. Im Code heißt ein Boss dort „entfesselt“ (`Unleashed`). → [[Boss-Design]] E7
- **Herzschlag, Sternensturz, Weltenrad:** die Angriffe des Erzrivalen, bei jedem Boss gleich und in den Farben des Levels. Ein **Siegelstein** ist der Stein, auf den man einen fallenden Stern lockt; bricht er, liegt der Rivale wehrlos da. → [[Boss-Design]] E7
- **Spur** (eines Bossangriffs): was nach dem Treffer am Boden bleibt, etwa Ruß, Reif oder Krater. Sie schadet nicht und hat keinen leuchtenden Rand.
- **Kurzstopp:** Das Bild hält für einen Wimpernschlag an, wenn eine Elite oder ein Boss fällt oder man selbst schwer getroffen wird. Er gehört wie das Bildschirmwackeln zum **Spielgefühl**. → [[Effekte]]

## Fähigkeiten und Elemente
- **Fähigkeit** (der Nutzer sagt auch **Zauber**): was man im Lauf wählt und verbessert. Drei **aktive** (angreifende) **Zauber** (jeder Auto-Hit wirft den nächsten) und ein **Schutzzauber** (wirkt von selbst; früher „Passive“).
- **Stufenaufstieg** (auch Level-up): drei Karten zur Wahl, eine neue Fähigkeit oder eine Verbesserung; jeder zehnte bringt eine Rune aus dreien. Eine neue Fähigkeit kommt in der Godot-Fassung als **fertiger Zauber**: schon mit einem der sieben Elemente (ohne Element gibt es seit 26.12.2026 keinen mehr); in jedem Level sind alle 112 möglich. **Neu würfeln** zieht drei andere Karten.
- **Rang:** die Stufe einer Fähigkeit, 1 bis 9. Mit Rang 1, 3, 5, 7 und 9 öffnet sich je ein Runenplatz; Rang 6 ist der **große Sprung**.
- **Form:** die Idee einer Fähigkeit. Es gibt zehn aktive (Geschoss, Fächer, Strahl, Kette, Nova, Regen, Fläche, Wirbel, Welle, Beschwörung) und fünf passive (Aura, Schild, Begleiter, Schritt, Wall). → [[Formen & Elemente]]
- **Element:** das Thema einer Fähigkeit: Feuer, Eis, Blitz, Wind, Erde, Licht oder Dunkelheit.
- **Fassung:** eine Form mit einem Element. Jede ist eine eigene Fähigkeit mit eigenem Namen (Kette und Blitz ergeben den Kettenblitz). Auch die Elementversion der Auto-Hits heißt Fassung.
- **Handschrift:** woran man ein Element erkennt, im Bild und in der Wirkung. → [[Formen & Elemente]] 2
- **Reaktion:** was geschieht, wenn auf einem Gegner zwei verschiedene Elemente zusammenkommen, etwa Dampf aus Feuer und Eis, von zwei Zaubern. Die Waffe löst keine aus. → [[Formen & Elemente]] 5
- **Fusion:** gibt es seit 25.12.2026 nicht mehr. Früher verschmolzen zwei aktive Fähigkeiten auf Rang 9 zu einer neuen.
- **Reiter Held:** die Seite der Pause mit Werten, Ausrüstung und Rucksack (früher „Status“ und „Ausrüstung“). → [[Oberfläche]]
- **Zauberbild:** das gemalte Bild eines Zaubers auf der Karte und in der Pause. Im Kampf steht dafür das kleine Leuchtlinien-Symbol. → [[Visuelles Leitbild & Animation]] 2
- **Schlüsselwort:** ein unterstrichenes Wort in einem Satz; liegt der Zeiger darauf, erklärt ein kleines Fenster die Regel.
- **Elementkreis:** die sieben Elemente im Kreis, mit Linien zwischen denen, die deine Zauber haben. Er steht im Reiter „Zauber“ der Pause und neben den Karten des Stufenaufstiegs. Im Code heißt er `ElementCircle`.
- **Gabe:** gibt es seit 26.12.2026 nicht mehr. Früher eine seltene Karte, die eine Reaktion verstärkte.
- **Partikel:** liegen in der Welt und werden eingesammelt. Sie sind die Erfahrung des Laufs (goldene Linie über der Leiste) und zählen zugleich auf das Elementarkonto ihres Elements.
- **Elementarkonto:** je Element eines, dauerhaft im Spielstand. Damit kauft man im Talentfenster Elementfassungen der Auto-Hits; der Stand steht nur dort, nicht im HUD (seit 25.12.).
- **Rune:** ein Stein, der in einen Zauber gesetzt wird und ihn verändert. Man findet Runen bei Bossen, Eliten, Arenen und Wellenkreisen. Vierzehn gibt es: **Fächer**, **Echo**, **Salve** (dreimal kurz nacheinander), **Rundum**, **Splitter** (Getroffene zerspringen in kleine Geschosse), **Spur** (der Boden wirkt weiter), **Sprung** (springt auf weitere Gegner), **Sog** (zieht zusammen), **Zünder** (wer stirbt, explodiert), **Riese**, **Ausweichen**, **Vergeltung**, **Blutrune**, **Schutzrune**. → [[Progression & Builds]] „Runen in den Zaubern“
- **Umsetzen** (einer Rune): sie in der Pause mit der Maus in einen anderen Zauber ziehen; auf einer Rune losgelassen, tauschen beide.
- **Runenplatz:** der Platz für eine Rune in einem Zauber, bis zu fünf. **Schutzplatz:** der eine Platz für den Schutzzauber.

Regel für Partikel, Konto und Reaktionen: [[Progression & Builds]] „Elementarkonto und Reaktionen“. Was davon in Godot gebaut ist, steht in [[Fortschritt & Ausrüstung]] und [[Zauber & Runen]].

## Talente und Ausrüstung
- **Talent:** eine dauerhafte Verbesserung einer Klasse, bezahlt mit Talentpunkten. Man kann sie jederzeit zurücksetzen.
- **Knoten:** ein Talent im Talentnetz. Das Wort gilt nur für Talente.
- **Talentnetz** (auch Talentbaum): alle Knoten einer Klasse. → [[Fortschritt & Ausrüstung]]
- **Kleiner, mittlerer Knoten:** Kleine geben Werte, mittlere eine besondere Mechanik. Große Knoten, die Auto-Hits freischalteten, gibt es seit 25.12. nicht mehr.
- **Klassenbaum:** die Spalte links im Talentfenster: die Elementfassungen der Auto-Hits und zwei Stufen mit mehr Schaden.
- **Ausrüstung:** Gegenstände. Sie bleiben je Spielstand und Klasse. → [[Fortschritt & Ausrüstung]]
- **Stufe** kann fünf Dinge meinen: Spielerstufe im Lauf, Rang einer Fähigkeit, Rang eines Talents, Gegenstandsstufe oder Kontostufe.

## Bild und Ton
- **Figur:** alles, was lebt: Heldin, Gegner, Bosse. Figuren sind gemalte 2D-Bilder. → [[Visuelles Leitbild & Animation]] 4.7
- **Relief einer Figur:** eine unsichtbare Zusatzkarte zu jedem Bild, die sagt, wohin die Oberfläche geneigt ist. Damit fällt Licht auf ein flaches Bild wie auf einen Körper. Nicht zu verwechseln mit dem Relief der Welt (Höhen des Bodens). → [[Visuelles Leitbild & Animation]] 4.7
- **Standardtafel:** die Bildtafel, die den gemeinsamen Stil aller Figuren zeigt. An ihr wird jede neue Figur gemessen.
- **Bildtafel:** mehrere Vorschläge nebeneinander auf einem Bild, aus denen der Nutzer wählt.
- **Bild-KI:** das Malprogramm auf dem eigenen PC, das die Figuren malt. → [[Bild-KI]]
- **Musikmodell:** das Programm auf dem eigenen PC, das eigene Musikstücke erzeugt; es läuft in der Bild-KI. Eine **Grundlage** ist ein fertiges Stück, auf dem ein neues aufbaut (Ablauf und Akkorde bleiben). → [[Audio]]
- **Kontaktbogen:** alle Bilder einer Figur oder eines Effekts auf einem Blatt, zum Prüfen.
- **Relief:** ein zweites Bild je Material, das sagt, was vorsteht, was tief liegt und was glänzt. Damit streift Licht über Fugen und Risse. → [[Welt 3D]]
- **Bildfolge:** ein bewegtes Bild aus vielen Einzelbildern, etwa eine Rauchwolke, die sich beim Aufsteigen dreht. → [[Effekte]]
- **Leuchtspur:** das zerrissene Band aus Licht hinter einem Geschoss oder einer kreisenden Klinge.
- **Effekt:** alles Sichtbare an einem Angriff. Er hat drei **Ebenen**: fern, Kern und nah. → [[Visuelles Leitbild & Animation]] 8
- **Technik, Baustein:** die Namen aus dem Technikbuch, mit denen man eine Attacke beschreibt (etwa Flug, Einschlag, Strahl). Sie stammen aus der entfernten GameMaker-Fassung; heute gelten daraus nur die Farben. → [[Techniken & Farben]]
- **Welteinheit:** die Maßeinheit für Orte und Größen in der Welt. **Artpixel:** ein Pixel der Quellgrafik. → [[Visuelles Leitbild & Animation]]
- **Symbol:** das kleine Bild einer Fähigkeit. Der Stil heißt **Leuchtlinien**: leuchtende Linien auf fast schwarzem Grund. → [[Visuelles Leitbild & Animation]] 2

## Arbeit am Projekt
- **Auftrag:** eine Bitte des Nutzers an einen Agenten. Ein Auftrag endet mit einem Commit.
- **Plan:** bei großen Aufträgen die Vorschau, die der Nutzer einmal abnickt.
- **Paket:** ein Teil eines großen Auftrags.
- **K-Nummer** (etwa K81): die laufende Nummer eines Vorhabens in der Roadmap. → [[Roadmap & Vertical Slice]]
- **Godot-Fassung:** das Spiel, gebaut in Godot. Die **Vorlage** war das ältere GameMaker-Projekt, aus dem Regeln und Zahlen stammen; sie ist seit 25.12.2026 entfernt. → [[Godot-Fassung]]
- **Agent:** die KI, die am Projekt arbeitet (Claude oder Codex). Ein **Chat** ist eine Sitzung mit einem Agenten; mehrere arbeiten nebeneinander, etwa Figuren-Chat und Boss-Chat. → [[HANDOFF]]
- **Prüfer:** ein zweiter, günstiger Agent, der vor dem Commit gegenliest (`qa` für Code, `visual-qa` für Bilder).
- **Suite:** eine Gruppe von Tests. → [[Tests & QA]]
- **PASS, FAIL, BLOCKED, NOT RUN:** bestanden, durchgefallen, konnte nicht laufen, nicht gelaufen.
- **Soll, Ist, Offen, Vorschlag:** Soll ist die Anforderung, Ist der Stand im Code, Offen wartet auf den Nutzer, Vorschlag ist eine Empfehlung eines Agenten. → [[Leitbild]] 1
- **Abnahme:** Der Nutzer klickt im Chat auf „passt“ zu einem Film, Bild oder Stück. Technisch geprüft ist keine Abnahme. → [[Qualitätsstandard]] 1
- **Übergabe, Log, Entscheidungen:** [[HANDOFF]] sagt den Stand, [[LOG]] den Verlauf, [[DECISIONS]] das Warum, [[Bugs & Ideen]] das Offene.

## Alte Wörter
Sie stehen noch in älteren Texten und im Code. In neuen Texten gilt die rechte Spalte.

| Alt | Heute |
|---|---|
| Kugel, Elementkugel, Elementarbehältnis, Rosette, Ziehmenü, Sockel | entfallen (Runen) |
| Kugelschritt | entfallen |
| Kombo-Abschluss, Abschluss, Combo-Hit, Ladungshieb, Finale | jeder dritte Hieb |
| Paket (drei Hiebe der Heldin), Form des Pakets, Wahlrang | entfallen (Runen) |
| Kombo | Combo |
| Warnfläche, Marker | Warnung, Vorzeichen |
| Trefferhöhe, Trefferart, Trefferkern | Trefferkreis |
| Kugelhagel (der Horde) | Angriff der Horde |
| Duo-Karte, Gabe | entfallen |
| Haki-Stufe | entfallen |
| Schwertkämpfer, Schwertmeister | Held |
| Zaubermeisterin | Arkanistin |
| Hydra | Der Chor |
| Seidenkönigin | Die Amme |
| Wald-, Runen-, Dornenwächter | Die erste, zweite, dritte Tür |
| Versunkener Schrein | Versunkener Tempel |
| Sturmtotem | Donnerluchs |
| Pixel-Art-Spiel | gilt seit 24.12.2026 nicht mehr |
