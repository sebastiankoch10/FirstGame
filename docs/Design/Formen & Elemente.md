---
tags: [design, formen, elemente, faehigkeiten, reaktionen]
updated: 2026-12-12
---
# Formen & Elemente

**Designentwurf vom 11.12.2026 (K62, Agent), noch nicht gebaut und nicht abgenommen.** Auftrag: [[Bugs & Ideen]] 64 (Nutzer, 10.12.2026 abends): „Das Baukastenprinzip bleibt. Aber ‚Fläche‘, ‚Nova‘, ‚Beschwörung‘ sollen echte Fähigkeiten sein; Beispiel Beschwörung: ein Tier (Hirsch, Hase …), je Element ein anderes mit eigenem Verhalten (Feuer kleiner Phönix, Erde Steingolem). Heute gibt es keinen roten Faden … Es fehlen auch Kombinationen.“ Die Regeln des Baukastens (Angebote, Behältnisse, Fusion) stehen in [[Progression & Builds]] „Elementarbehältnisse, Elementarkonto und Fusion“; dieses Dokument ist der Katalog dazu: was jede Form und jedes Element ist und was aus jedem Paar wird. Ist heute: [[Zauber & Passiva]] „Formen und Fassungen“, [[Elemente]].

## 1. Grundsätze
- **Form = Faden, Element = Handschrift.** Die Form legt fest, *was* geschieht (Gestalt, Ort, Auslöser: ein Geschoss zum nächsten Gegner, ein Ring um den Helden). Das Element legt fest, *wie* es geschieht, und zwar in allen Formen gleich (Abschnitt 2). Eine Fassung ist Faden mal Handschrift plus **eine Eigenheit**, die sie zu einer eigenen Fähigkeit macht (der Findling rollt nach dem Aufprall weiter, der Phönix steht einmal wieder auf). Mehr als eine Eigenheit je Fassung nicht: Die Handschrift muss erkennbar bleiben.
- **Der Spieler soll vorhersagen können.** Wer weiß, was Erde tut, ahnt ohne Text, was der Steinschlag, der Prellstein und der Steinigel tun. Das ist der rote Faden, der heute fehlt; er ersetzt keine Überraschung, er macht sie lesbar.
- **Namen:** Jede Fassung hat einen eigenen Namen. Er trägt die Wurzel des Elements (Glut/Flammen, Frost/Eis, Donner/Funken, Wind/Sturm/Böen, Stein/Fels/Erd, Sonne/Stern/Licht, Schatten/Nacht/Seele) und ein Bild der Form. Die Formen selbst behalten ihre sachlichen Namen (Geschoss, Fächer …), weil sie im Stufenaufstieg der Baustein sind. Im Spiel ohne Umlaute (Geröllwurf → Geroellwurf). Alle Namen sind gegen die Namen im Projekt geprüft (Bosse, Gegner, Talente, Klassen, Effekte, Reaktionen).
- **Ohne Element** bleibt jede Form eine gute, schlichte Fähigkeit in Stahl ([[Progression & Builds]] „Formen und Elementkugeln“).
- **Lesbarkeit:** Das Element zeigt sich an Farbe und Bewegung des Schwarms (Technik „Kern mit Schwarm“), die Form an der Silhouette des Kerns ([[Fähigkeiten, VFX & Audio]] „Formen aus Techniken“, [[Techniken & Farben]]).
- **Werte** (Schaden, Abklingzeit, Größe, Dauer) entstehen beim Bau und nur mit Auftrag; dieser Entwurf legt Verhalten fest, keine Zahlen. Ränge: Die Form bestimmt, wie sie wächst (mehr Geschosse, größere Fläche); die 21 bestehenden Fassungen behalten ihre Wahlränge aus [[Progression & Builds]] „Fähigkeiten, Wahlränge und Kombo-Ladungen“, soweit dieser Entwurf sie nicht ändert (Abschnitt 6).

## 2. Die sieben Elemente
| Element | Zustand | Handschrift (gilt in jeder Form) | Tempo und Gewicht | Bewegung des Schwarms | In Reaktionen |
|---|---|---|---|---|---|
| Feuer | Brand | Treffer zünden; Einschläge platzen kurz auf; wo Feuer war, glimmt der Boden einen Moment | langsamer, größer | steigt und flackert, Glut und Rauch | verbrennt, sprengt |
| Eis | Frost | Treffer kühlen (langsamer); jeder dritte Treffer friert normale Gegner ein; Eis bleibt als Kristall oder Glätte stehen | gleichmäßig, genau | steht im Raster, kalter Hauch | hält fest, zerspringt |
| Blitz | Schock | ohne Flugzeit; jeder Treffer springt auf einen weiteren Gegner | sofort, kurz | springt mit Zacken, Nachleuchten | springt, betäubt |
| Wind | Aufwind | mehr, kleinere Treffer; fliegt durch Gegner hindurch; stößt normale Gegner weg | schnell, leicht | Bögen, Schlieren, Spiralen | trägt das andere Element als Sturm |
| Erde | Erschütterung | weniger, schwerere Treffer; erst eine kurze Vorwarnung, dann Wucht in einer kleinen Fläche; Getroffene taumeln | langsam, schwer | Brocken, Staub, Risse, fällt mit Gewicht | macht den Boden zur Waffe |
| Licht | Markierung | Treffer markieren; Markierte bekommen kurz danach einen Nachschlag von oben; schützende Formen heilen | zweiteilig: Treffer, dann Nachschlag | von oben, Strahlen, Ringe, Glanz | richtet, heilt |
| Dunkelheit | Fluch | Treffer verfluchen; Verfluchte geben dir etwas Leben; stirbt ein Verfluchter, springt der Fluch auf den nächsten | zieht nach innen, verweilt | Ranken und Rauch, nach innen gesogen | nimmt (Seelen, Tod, Sog) |

**Abweichung vom Ist** (`fm_el_hit`, [[Zauber & Passiva]] „Archetypen“): Feuer, Eis und Blitz stimmen. Wind stößt weg, fliegt aber noch nicht durch Gegner und trifft nicht öfter. Erde trifft ×1,2 mit Taumeln, ohne Vorwarnung und Fläche. Licht heilt heute 4 % des Schadens; im Soll heilen nur schützende Formen (Aura, Schild, Begleiter, Schritt), alle anderen bekommen den Nachschlag. Dunkelheit markiert und lässt beim Tod eine Seele weiterspringen; im Soll kommt der Lebensentzug dazu.

**Zusammenspiel ohne Reaktion:** Die Handschriften greifen ineinander, ohne eigene Regel: Wind schiebt Gegner in Feuer- und Eisflächen, Eis hält sie für Erde und Licht fest, Blitz und Dunkelheit tragen Treffer in die Breite. Das soll so bleiben; neue Sonderregeln zwischen Fassungen entstehen nicht.

## 3. Aktive Formen (zehn)
Markiert mit (heute): die Fassung gibt es schon, unter diesem Namen.

### Geschoss: der gezielte Wurf
Ein Geschoss fliegt zum nächsten Gegner.
| Element | Name | Was sie tut |
|---|---|---|
| Feuer | Feuerball (heute) | fliegt schwer, platzt im Einschlag, die Glut brennt kurz am Boden |
| Eis | Eiszapfen | bleibt im Gegner stecken; der dritte Zapfen im selben Gegner friert ihn ein |
| Blitz | Funkenpfeil | ohne Flug: trifft sofort und springt vom Ziel weiter |
| Wind | Sichelwind | eine Windsichel fliegt durch alle hindurch und kehrt zum Helden zurück |
| Erde | Findling | fliegt im hohen Bogen mit Schatten als Warnung, schlägt schwer auf und rollt ein Stück weiter |
| Licht | Sternschnuppe | markiert das Ziel; einen Moment später fährt ein Lichtstrahl von oben hinein |
| Dunkelheit | Nachtfalter | flattert langsam und sucht sein Ziel; stirbt es verflucht, sucht der Falter das nächste |

### Fächer: die Salve
Viele kleine Geschosse im Bogen auf nahe Gegner.
| Element | Name | Was sie tut |
|---|---|---|
| Feuer | Glutsaat | Glutkörner fliegen auseinander; wo sie landen, keimen kleine Flammen |
| Eis | Kristallfächer | Kristalle bremsen jeden Getroffenen; wer drei abbekommt, friert ein |
| Blitz | Funkenschauer | kurze Funken, jeder springt einmal weiter |
| Wind | Schwalbenflug | viele schnelle Windschwalben, fliegen durch und drücken die Gegner zurück |
| Erde | Geröllwurf | drei schwere Brocken statt vieler kleiner; sie rollen aus, Getroffene taumeln |
| Licht | Strahlenfächer | Strahlen markieren alles im Bogen; die Nachschläge fallen nacheinander |
| Dunkelheit | Nachtkrallen | drei Schattenkrallen reißen im Bogen; jeder Riss nimmt etwas Leben |

### Strahl: die Linie
Trifft alles auf einer Linie zum nächsten Gegner.
| Element | Name | Was sie tut |
|---|---|---|
| Feuer | Flammenpeitsche | schlägt langsam über die Linie und lässt einen brennenden Streifen |
| Eis | Frostlanze (heute) | eine Eislanze durchbohrt die Linie; Verlangsamte und Gefrorene nehmen doppelten Schaden |
| Blitz | Donnerkeil | ein Schlag in gerader Linie, am Ende springt er auf weitere Gegner |
| Wind | Windgasse | schneidet eine Gasse: stößt alle auf der Linie zur Seite und öffnet einen Weg |
| Erde | Felsgrat | ein Grat aus Steinspitzen bricht nacheinander entlang der Linie auf |
| Licht | Sonnenspeer | dünn und schnell; jeder Getroffene bekommt seinen Nachschlag |
| Dunkelheit | Seelenfaden | ein Faden bindet sich an das Ziel und saugt Leben, bis es stirbt; dann springt er weiter |

### Kette: der Sprung
Ein Treffer springt von Gegner zu Gegner.
| Element | Name | Was sie tut |
|---|---|---|
| Feuer | Lauffeuer | springt langsam, zündet jeden; wenige, aber brennende Sprünge |
| Eis | Eisfessel | eine Eiskette bindet die Getroffenen aneinander; gefesselt sind sie langsam, das dritte Glied friert |
| Blitz | Kettenblitz (heute) | schnell und weit, viele Sprünge |
| Wind | Böenkette | viele schnelle Sprünge mit kleinen Treffern, jeder stößt weg |
| Erde | Prellstein | ein Stein prallt schwer von Gegner zu Gegner; wenige Sprünge, jeder lässt taumeln |
| Licht | Sternbild | zieht Linien zwischen den Getroffenen; dann leuchtet das ganze Bild auf und alle bekommen den Nachschlag |
| Dunkelheit | Fäulnis | kriecht von Gegner zu Gegner; stirbt einer, kriecht sie von dort weiter |

### Nova: der Ausbruch
Ein Ring vom Helden nach außen.
| Element | Name | Was sie tut |
|---|---|---|
| Feuer | Flammenring | ein langsamer Feuerring; der Boden in ihm brennt kurz nach |
| Eis | Frostnova (heute) | eine Bodenwelle aus Eis, Kristalle springen auf, normale Gegner frieren |
| Blitz | Donnerschlag | sofort und überall im Kreis, dann springt er nach außen |
| Wind | Sturmstoß | wirft alles weit weg: der Befreiungsschlag |
| Erde | Erdstoß | du stampfst, der Boden bricht im Ring auf, alle taumeln |
| Licht | Strahlenkranz | markiert alles im Ring; die Nachschläge fallen kreisförmig nacheinander |
| Dunkelheit | Schwarze Sonne | der Ring läuft von außen nach innen, zieht die Gegner zu dir und verflucht sie |

### Regen: vom Himmel
Treffer fallen nacheinander auf Gegner um das Ziel.
| Element | Name | Was sie tut |
|---|---|---|
| Feuer | Glutregen | wenige große Brocken aus Glut, jeder lässt eine kleine Brandstelle |
| Eis | Hagelschlag | viele Körner; wo sie liegen, wird der Boden glatt |
| Blitz | Wetterleuchten | Schläge kurz hintereinander, jeder springt am Boden weiter |
| Wind | Fallwind | viele kleine Böen von oben, drücken die Gegner auseinander |
| Erde | Steinschlag | wenige Felsen mit Schatten als Warnung, schwer, Getroffene taumeln |
| Licht | Sternenfall (heute) | Lichtsäulen als Vorlauf, dann fallen die Sterne |
| Dunkelheit | Schwarzer Regen | schwarze Tropfen verfluchen; wer verflucht stirbt, zieht den Regen zum nächsten |

### Fläche: der Boden wird zur Waffe
Eine Fläche am Boden trifft einige Sekunden alles darin.
| Element | Name | Was sie tut |
|---|---|---|
| Feuer | Glutspur (heute) | die Fläche folgt dir: wo du gehst, brennt der Boden |
| Eis | Eisspiegel | glatter Boden; Gegner rutschen und werden langsam, jeder dritte Treffer friert |
| Blitz | Spannungsfeld | der Boden knistert; Funken springen zwischen allen Gegnern darin hin und her |
| Wind | Böenfeld | Böen werfen die Gegner darin hin und her, viele kleine Treffer |
| Erde | Treibsand | Gegner sinken ein und taumeln; am Ende schließt sich der Sand mit einem schweren Schlag |
| Licht | Sonnenurteil (heute) | nach kurzer Ladung schlägt eine Lichtsäule ein und brennt als Fläche nach; wer darin steht, ist markiert |
| Dunkelheit | Schattenpfuhl | ein Pfuhl, der verflucht und dir das Leben der Gegner darin gibt |

### Wirbel: der Strudel
Dreht sich einige Sekunden und trifft vielfach, meist am Ziel.
| Element | Name | Was sie tut |
|---|---|---|
| Feuer | Flammenstrudel | ein langsamer, großer Strudel; was er streift, brennt |
| Eis | Eisstrudel | Splitter kreisen und bremsen; je länger ein Gegner darin bleibt, desto eher friert er |
| Blitz | Gewitterkern | ein Kern aus Blitzen schwebt am Ziel und schießt Zacken nach außen |
| Wind | Klingenwirbel (heute) | der Wind trägt den Wirbel mit dir: Klingen kreisen um den Helden, der Kombo-Abschluss schleudert sie hinaus |
| Erde | Mahlstein | ein schwerer Steinring mahlt; wenige, harte Treffer, alle taumeln |
| Licht | Sonnenrad | ein Lichtrad dreht sich am Ziel und markiert; dann bricht es und alle Markierten bekommen den Nachschlag |
| Dunkelheit | Gravitationsbrunnen (heute) | ein Sog zieht die Gegner zusammen; am Ende eine Druckwelle |

### Welle: die Front
Eine Front läuft im Bogen vom Helden auf die Gegner zu.
| Element | Name | Was sie tut |
|---|---|---|
| Feuer | Flammenwoge | eine langsame Feuerwand, hinter ihr glimmt der Boden |
| Eis | Raureif | Frost kriecht über den Boden, Kristallkämme wachsen und halten fest |
| Blitz | Wetterfront | läuft sofort durch, an ihrem Ende springt sie auf weitere |
| Wind | Orkan | schiebt alles weit zurück: die Welle, die Platz schafft |
| Erde | Erdwoge | ein Riss läuft auf die Gegner zu, Brocken fliegen auf, alle taumeln |
| Licht | Morgenröte | ein Lichtband markiert alles, worüber es läuft; die Nachschläge folgen ihm |
| Dunkelheit | Schattenflut | läuft hinaus und zieht sich wieder zurück; was sie trifft, nimmt sie ein Stück mit |

### Beschwörung: Tiergeister
Ohne Element ein Wächterpfahl, der einige Sekunden den nächsten Gegner trifft (heute „Pfahl“). Ein Element weckt im Pfahl ein großes Tier, das für einige Sekunden selbst kämpft und dann vergeht. Jedes Tier bewegt sich anders, damit man es in der Horde erkennt: fliegt, gleitet, springt, stürmt, steht, brüllt, schwärmt.
| Element | Name | Was sie tut |
|---|---|---|
| Feuer | Glutphönix | ein kleiner Phönix stößt im Sturzflug durch die Gegner und zieht eine Feuerspur; vergeht er, steht er einmal aus seiner Glut wieder auf |
| Eis | Schneeeule | gleitet langsam über die Gegner; wer in ihrem Schatten steht, wird langsam, dann friert er |
| Blitz | Donnerluchs | springt in Zacken von Gegner zu Gegner, jeder Sprung ein Blitz (statt Sturmtotem, Abschnitt 6) |
| Wind | Hirschgeist | stürmt in einer Linie durch die Horde, wirft sie zur Seite, wendet und stürmt zurück (bisher Begleiter, Abschnitt 6) |
| Erde | Steingolem | fällt mit einem Stoß vom Himmel (alle taumeln), zieht nahe Gegner auf sich und schlägt schwer (aus dem Moosgolem, Abschnitt 6) |
| Licht | Sonnenlöwe | brüllt in einem Kegel und markiert alles darin; die Nachschläge fallen, während er zum nächsten Brüllen ansetzt |
| Dunkelheit | Nachtraben | ein Rabenschwarm jagt, verflucht und nimmt Leben; jeder verflucht Getötete wird ein Rabe mehr (statt Seelenernte, Abschnitt 6) |

## 4. Passive Formen (fünf)

### Aura: der Kreis
Ein Ring um den Helden trifft jede Sekunde alle darin.
| Element | Name | Was sie tut |
|---|---|---|
| Feuer | Flammenmantel | Flammen lecken nach außen und zünden alles im Ring |
| Eis | Frosthauch (heute) | Kälte bremst; ein Frostpuls stößt zurück |
| Blitz | Elmsfeuer | Entladungen knistern um dich und springen auf Gegner im Ring |
| Wind | Windmantel | drückt Gegner, die in den Ring kommen, wieder hinaus |
| Erde | Erdpuls | jede Sekunde ein schwerer Stoß aus dem Boden, alle im Ring taumeln |
| Licht | Heiligenschein | markiert alles im Ring; für jeden Nachschlag heilst du ein wenig |
| Dunkelheit | Seelenzehrer | zehrt an allen im Ring und gibt dir das Leben |

### Schild: die Hülle
Fängt Schaden ab, lädt sich wieder auf; zerbricht er, wirkt er.
| Element | Name | Was sie tut |
|---|---|---|
| Feuer | Flammenschild | wer ihn trifft, brennt; zerbricht er, explodiert er |
| Eis | Splitterschild (heute) | zerbricht er, explodiert er in Eissplitter |
| Blitz | Blitzableiter | jeder abgefangene Treffer springt als Blitz zum Angreifer und weiter |
| Wind | Wirbelschild | lenkt einen Teil der Geschosse ab und stößt nahe Gegner weg |
| Erde | Bollwerk (heute) | stehst du still, wird die Hülle zu Fels und du nimmst weniger Schaden |
| Licht | Lebensschild (heute) | zerbricht er, heilt er dich |
| Dunkelheit | Seelenpanzer | was er abfängt, wird zum Fluch auf den Angreifer; zerbricht er, nimmt er allen nahen Gegnern Leben |

### Begleiter: kleine Gefährten
Ein kleines Tier ist immer an deiner Seite und handelt in Abständen (Abgrenzung zur Beschwörung: klein, dauerhaft, unterstützt; Abstand und eigener Weg nach [[Progression & Builds]] „Begleiter mit Abstand“). Ohne Element ein schwebendes Licht.
| Element | Name | Was sie tut |
|---|---|---|
| Feuer | Glutsalamander | läuft mit und spuckt Glut, die kurz am Boden brennt |
| Eis | Schneehermelin | huscht zu Gegnern und beißt; jeder Biss kühlt, der dritte friert |
| Blitz | Funkenkäfer | schwebt über dir; seine Funken springen von Gegner zu Gegner |
| Wind | Windhase | schlägt Haken um dich; jeder Sprung ist eine Böe, die Gegner wegstößt |
| Erde | Steinigel | rollt sich ein und prallt schwer in den nächsten Gegner, dann rollt er zurück |
| Licht | Lichtfee (heute) | heilt in Abständen; bei vollem Leben schießt sie |
| Dunkelheit | Schattenkatze | schleicht und springt Gegner an; jeder Sprung verflucht und gibt dir etwas Leben |

### Schritt: die Rolle
Nach jeder Ausweichrolle.
| Element | Name | Was sie tut |
|---|---|---|
| Feuer | Glutsprung | am Ende der Rolle platzt eine Glutwolke |
| Eis | Eisbahn | die Rolle lässt eine Eisbahn; Gegner darauf rutschen und frieren |
| Blitz | Kurzschluss | die Rolle wird ein Blitzsprung; die Strecke entlädt sich und springt auf Nahe |
| Wind | Rückenwind | nach der Rolle bist du kurz schneller, die Strecke schiebt Gegner auseinander |
| Erde | Bebenschritt (heute) | der Boden bricht auf der Rollstrecke auf; alles darauf taumelt (bisher Welle, Abschnitt 6) |
| Licht | Lichtecho | ein Nachbild aus Licht bleibt stehen und markiert, wer es berührt; du heilst ein wenig |
| Dunkelheit | Geisterschritt (heute) | rollst du durch einen Treffer, ist die Rolle sofort wieder bereit und du heilst |

### Wall: die Haut
Wer dich berührt, bereut es.
| Element | Name | Was sie tut |
|---|---|---|
| Feuer | Feuerhaut | wer dich berührt, brennt lange |
| Eis | Eiskruste | wer dich berührt, wird langsam; beim dritten Mal friert er |
| Blitz | Hochspannung | die Berührung entlädt sich und springt auf Nachbarn |
| Wind | Sturmwand | stößt jeden, der dich berührt, weit weg |
| Erde | Dornenwall (heute) | Dornen verletzen und stoßen zurück |
| Licht | Blendlicht | wer dich berührt, ist geblendet (markiert) und bekommt den Nachschlag |
| Dunkelheit | Schattendornen | Dornen verfluchen und geben dir das Leben des Angreifers |

## 5. Reaktionen: alle 21 Paare
Regel und Zündung wie bisher ([[Progression & Builds]] „Elemente der Zauber, Reaktionen, Fusion“): Der Abschlusstreffer eines großen Knotens zündet auf einem Gegner mit dem Zustand eines anderen Elements die Reaktion. **Seit K59 tragen große Knoten alle sieben Elemente**; die sechs Paare ohne Reaktion sind damit heute eine Lücke im Spiel (der Abschluss trifft, aber nichts geschieht). Die Rollen der Elemente (Abschnitt 2, letzte Spalte) gelten auch hier: Wind trägt das andere Element als Sturm, Erde macht den Boden zur Waffe, Licht richtet, Dunkelheit nimmt. Jede Reaktion hat eine eigene Wirkungsart, keine zwei gleichen.

| Paar | Reaktion | Wirkung | Neue Wirkungsart (Symbol von Codex) |
|---|---|---|---|
| Wind + Erde | Sandhose | eine Sandhose reißt normale Gegner hoch und schmettert sie in ihre Nachbarn | Hochschleudern |
| Wind + Licht | Lichtschwingen | Schwingen aus Licht tragen dich einige Sekunden: du bist schneller, und deine Treffer markieren | Tempo |
| Wind + Dunkelheit | Spuk | Schatten heulen um das Ziel; normale Gegner in der Nähe fliehen einige Sekunden | Furcht |
| Erde + Licht | Bergkristall | ein leuchtender Kristall bricht aus dem Boden; normale Gegner greifen ihn an statt dich; zerspringt er, trifft sein Licht alle um ihn | Ablenken |
| Erde + Dunkelheit | Erdgrab | der Boden öffnet sich und verschlingt schwer verletzte normale Gegner in der Nähe | Hinrichtung |
| Licht + Dunkelheit | Finsternis | ein Kreis aus Zwielicht: Gegner darin nehmen mehr Schaden, du darin weniger (Entwurf vom 02.12.) | Schwächen und Schützen |

Die 15 bestehenden Reaktionen bleiben, wie sie sind. Bosse und Minibosse: Reaktionen schaden ihnen, Kontrolle (Hochschleudern, Furcht, Ablenken, Hinrichtung) wirkt nicht; Lichtschwingen und Finsternis wirken auch im Bosskampf.

**Fusion:** unverändert (zwei aktive Fähigkeiten auf Rang 9, beide Techniken in einer Attacke, Treffer zünden die Reaktion). Mit 21 Reaktionen kann jedes Paar verschiedener Elemente fusionieren; zwei Fassungen desselben Elements nicht. Eigene Namen für Fusionen gibt es nicht (bei 45 Formpaaren mal 21 Reaktionen nicht pflegbar); die Karte zeigt die beiden Namen und die Gleichung der Reaktion.

## 6. Kollisionen mit Bestehendem (Empfehlung des Agenten)
- **Beschwörung und Begleiter überschneiden sich** (beides Tiere, beides handelt von selbst). Schärfung: Beschwörung ist groß, kurz und tut eine starke Sache; Begleiter ist klein, dauerhaft und unterstützt. Daraus folgt: **Hirschgeist** (Sturmlauf) und **Moosgolem** (zieht Gegner auf sich) wechseln von Begleiter zur Beschwörung (Wind und Erde, der Moosgolem als Vorlage des Steingolems); ihre Wahlränge werden beim Bau neu gefasst. Die beiden Beispiele des Nutzers (Hirsch, Steingolem) landen so genau in der Beschwörung, der Hase als Windhase im Begleiter.
- **Sturmtotem** (Nutzer 10.12., Beschwörung + Blitz) widerspricht „je Element ein Tier“ (Wunsch 64, später am selben Tag): Der Pfahl bleibt als Form ohne Element, Blitz weckt in ihm den Donnerluchs. Die Wahlränge des Totems („Zwei Pfähle“, „Überladung“) gehen beim Bau im Luchs auf oder entfallen.
- **Seelenernte** (Beschwörung + Dunkelheit, Zuordnung des Agenten) wird zu den Nachtraben; ihre Mechanik (Getötete werden zu Seelen, der Schwarm jagt das stärkste Ziel) lebt darin weiter.
- **Phönix des Waldläufers** (Kombo-Ladung Feuer: großer Phönix, 10 s Kreise) gegen den Glutphönix: anderes Verhalten (ein Sturzflug, Wiedergeburt) und klein; Codex zeichnet ihn klar unterscheidbar.
- **Licht heilt heute bei jedem Treffer** (`fm_el_hit`, 4 %); im Soll nur in schützenden Formen, sonst Nachschlag (Abschnitt 2). Beim Bau ändern, nicht vorher.
- **Bebenschritt** (heute Welle + Erde, Zuordnung des Agenten) tut genau, was die Form Schritt tut (die Rolle bricht den Boden auf): Er wechselt zu Schritt + Erde, die Welle + Erde heißt Erdwoge. Damit wird er passiv; seine Wahlränge ziehen mit.
- **Glutspur** und **Klingenwirbel** passen nicht wörtlich zu ihrer Form (Spur statt Fläche am Ziel, Kreis um den Helden statt am Ziel); sie bleiben als Eigenheit ihrer Fassung.

## 7. Bau (später, eigener Auftrag)
Empfohlene Reihenfolge, jeder Schritt mit Konzeptbildern vor dem Bau (AGENTS.md „Ausnahme Techniken“); Figuren und Tiere zeichnet Codex.
**Auswahl (Nutzer 12.12.2026):** Jede Kombination aus Form und Element wird eine eigene, echte Fähigkeit (die Form ist nicht nur ein Name). Für jede noch nicht gebaute Kombination zeigt der Agent **drei Konzeptbilder**, der Nutzer wählt eins; erst dann wird sie gebaut. Empfehlung des Agenten: eine Tafel je Form mit allen ihren Elementen, Auswahl per Buchstabe.
1. **Die sechs Reaktionen**: schließen die Lücke seit K59; laufen durch die bestehende Reaktionskette (`scripts/reactions`).
2. **Handschriften der Elemente** als gemeinsame Schicht (`fm_el_hit`): Licht-Nachschlag, Fluch mit Lebensentzug, Wind durch Gegner, Erde mit Vorwarnung. Wirkt sofort auf alle Formen ohne eigene Fassung.
3. **Fläche, Nova, Beschwörung** (vom Nutzer genannt): je sieben Fassungen mit ihrer Eigenheit.
4. **Die übrigen Formen** in der Reihenfolge, in der Spieler sie wählen (Bot-Daten).

**Für Codex** (wenn gebaut wird): Tiere der Beschwörung: Glutphönix, Schneeeule, Donnerluchs, Steingolem (Vorlage Moosgolem, größer), Sonnenlöwe, Nachtraben; Hirschgeist gibt es. Begleiter: Glutsalamander, Schneehermelin, Funkenkäfer, Windhase, Steinigel, Schattenkatze; Lichtfee gibt es. Symbole der sechs neuen Wirkungsarten (Abschnitt 5) zum Vokabular der Symbole ([[Progression & Builds]] „Symbole“).
