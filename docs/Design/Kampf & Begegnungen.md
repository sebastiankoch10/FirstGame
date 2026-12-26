---
tags: [design, verbindlich, kampf, gegner, bosse, lesbarkeit]
updated: 2026-12-26
status: verbindlich (Fachgebiet Kampf, Begegnungen, Lesbarkeit)
---
# Kampf & Begegnungen

Rang 2 unter [[Leitbild]]. Bossdetails stehen in [[Boss-Design]], die Darstellung der Effekte in [[Fähigkeiten, VFX & Audio]].

## 1. Der zentrale Gameplay-Loop: räumliche Entscheidungen unter Druck

Der Spieler soll sich regelmäßig fragen:
- Welche Fläche ist gerade sicher, welche wird als Nächstes gefährlich?
- Wo kann ich stehen bleiben und Schaden machen?
- Welche Gegner verfolgen mich, und wie viel freier Raum bleibt mir?
- Erreiche ich den sicheren Bereich rechtzeitig, oder muss ich springen, sliden oder ausweichen?
- Muss ich meine Position schon vor dem nächsten Angriff ändern?
- Verzichte ich kurz auf Schaden, um zu überleben?

**Das Zusammenspiel ist der Kern.** Beispiel: Ein Boss legt ein Schachbrettmuster, während die Horde den Spieler verfolgt. Der Spieler muss das Muster verstehen und zugleich entscheiden, wie er im verbleibenden sicheren Raum mit den Gegnern umgeht.

**Regel für Inhalte:** Jede neue Bossmechanik wird mit Horde gedacht und getestet, nicht nur isoliert.

**Herkunft:**
- Auftrag 22.11.: „die eigentliche Schwierigkeit von FirstGame“, Gegnergruppen schränken die sicheren Bewegungen ein.
- Bossphilosophie 23.11.
- Auftrag 25.11.

## 2. Bewegungswerkzeuge des Spielers

| Werkzeug | Ist (25.11.) | Soll |
|---|---|---|
| Laufen | Schwertkämpfer ca. 192, Zaubermeisterin 168, Waldläufer 252 px/s; freie Bewegung, Maussteuerung optional | Sichtbare Beschleunigung und Abbremsung **nur in der Darstellung**. Die Steuerung bleibt direkt (kein Rutschen, keine Eingabeverzögerung). |
| Sprung (Leertaste) | 0,66 s, Höhe nur visuell; schützt seit 28.11. vor keiner Attacke, ~~überspringt weiter die Berührung normaler Gegner~~ seit 17.12.2026 (Nutzer, K70) auch nicht mehr vor der Berührung normaler Gegner. Seit 30.11. (Nutzer, geplant): Im Sprung greift die Klassenwaffe nicht an, sonst wäre Dauerspringen ohne Nachteil und stärker als Ausweichen. Nach der Landung 0,2 s Pause bis zum nächsten Sprung (bis 28.11.: 0,35 s) | Werkzeug zur Positionierung mit begrenzter Weite, keine Endlosketten. Visuell: Vorbereitung, Flug, Landung (siehe [[Visuelles Leitbild & Animation]]). |
| Slide | nur durch eine zweite Eingabe im Sprung: zwischen 20 % und 85 % der Sprungdauer (bis 28.11.: 0,08 s am Scheitel). Eine Eingabe außerhalb kostet nichts. Zu Beginn 0,16 s unverwundbar (ungetesteter Designwert), unterläuft nichts mehr | nie automatisch nach einem Sprung |
| Ausweichrolle (Strg) | 1,1 s Abklingzeit (bis 28.11.: 1,5 s), während der Rolle (0,16 s) unverwundbar; Weite unverändert. Bild: Die Figur schnellt nach vorn und hinterlässt Nachbilder, verbunden durch Tempolinien | Zusammen mit dem Slide-Beginn der einzige Schutz, klar begrenzt. |
| Automatische Angriffe | laufen in allen zulässigen Bewegungszuständen, auch in Rolle und Slide (Nutzer 01.12.: „beim Ausweichen weiter angreifen“; der Hieb ist dann als Effekt sichtbar); nur im Sprung beginnt kein neuer Hit | Angriffe sperren die Bewegung nie. |

**Reaktion der Bewegung (Nutzer 19.12.2026, K76; die Tastenbelegung bleibt, wie sie ist, auch ohne freie Belegung im Menü):**
- **Eingabepuffer:** Ein Druck auf Rolle oder Sprung bis 0,15 s vor dem frühesten möglichen Zeitpunkt wird ausgeführt, sobald es geht, statt still zu verfallen.
- **Ausweichen hat Vorrang:** Die Rolle bricht die eigene Angriffsbewegung, die Landepause und die Erholung nach dem Slide ab. In der Luft bleibt sie gesperrt.
- Der Sturz (zweiter Druck in der Luft) wird nicht gepuffert (Entscheidung 19.12.2026): Ein Doppeltipp direkt nach dem Absprung bleibt ohne Wirkung, wie seit 28.11. festgelegt.
- **Bereitschaft sichtbar:** Unter dem Helden füllt sich ein kleiner Bogen, solange die Rolle abklingt; ist sie bereit, leuchtet er kurz auf, dazu ein leiser Ton.
- Keine zweite Ladung der Rolle (Balancing, Nutzer 19.12.: nein); Abklingzeit, Dauer und Weite bleiben.

**Treffer und Schutz** (G4, Nutzerentscheidung 28.11. nach dem ersten Spieltest; ersetzt die Trefferhöhen `ground` / `high` / `all`):
- **Keine Höhen.** Jede Attacke trifft, ob die Figur läuft, springt oder rutscht.
- **Flächen am Boden** (Schachbrett, Zonen, Ringe, Fächer, Strahlen): treffen, wenn die Füße in der Fläche stehen. Ragt nur der Kopf der Figur ins Nachbarfeld, zählt das nicht.
- **Fliegende Geschosse** treffen seit 25.12.2026 (Nutzer, per Klick „So breit wie ihr Körper“) den **Trefferkreis** unter ihren Füßen, so breit wie ihr Körper (14 Einheiten um die Mitte, der Rand eines Geschosses zählt mit). Gilt auch für die Geschosse der Bosse. Ersetzt den Kern in der Körpermitte vom 09.12. samt weißem Punkt: Geschosse zogen über Kopf und Brust und sahen aus wie Treffer, obwohl die Füße daneben standen. Springen weicht weiter nichts aus.
- **Man muss den Treffer lesen können (Nutzer 25.12.2026; Vorbild Path of Exile 2):** Geschosse sinken gleich nach dem Abschuss knapp über den Boden und werfen dort einen Schatten: Er liegt da, wo sie treffen. Was hinter ihr vorbeifliegt, verschwindet hinter ihr, was vor ihr vorbeifliegt, liegt davor. Ihr eigener Schatten ist genau so groß wie der Trefferkreis. Keine Ringe, keine Punkte.
- **Geschosse müssen auffallen (Nutzer 30.11.):** In späten Minuten wird man heute getroffen, ohne zu sehen, woher das Geschoss kam. Gegnerische Geschosse brauchen deutlich mehr Sichtbarkeit (z. B. starkes Leuchten, klare Silhouette, Kontrast zu Boden und Horde), auch in dichten Horden.
- **Schutz:** nur die Ausweichrolle (ganze Rolle) und der Beginn eines Slides, jeweils wenige Frames.
- **Berührung normaler Gegner (seit 17.12.2026, Nutzer, K70):** Nur die Rolle und der Beginn eines Slides schützen; eine Figur in der Luft wird berührt. Vorher schützten auch Sprung und Slide als Ganzes. Über den Körper eines Bosses trägt der Sprung weiter (der Auftrag nennt nur normale Gegner).
- **Gegner sperren den Weg (Nutzer 08.12.2026: „Gegner sperren den Weg“, man soll in Bedrängnis kommen):** Zu Fuß läuft der Held nicht durch Gegner. Der Teil des Schritts in einen Körper fällt weg, er gleitet an der Horde entlang, ein Ring aus Gegnern hält ihn fest. Nichts schiebt ihn, weg darf er immer. Rolle, Sprung, Hechtsprung und Slide gehen hindurch. Gegner bleiben an seinem Körper stehen (Abstand: beide Berührungsradien, etwas weniger, damit sie berühren). Bosse sind nicht betroffen.
- **Gruppen sind tödlich (Nutzer 17.12.2026, K70: „man kann nicht einfach durch eine Gruppe durchlaufen, dann muss man sofort sterben eigentlich“; ersetzt „Kein Sofort-Tod in der Gruppe“ vom 28.11.):** Die Berührungen normaler Gegner zusammen nehmen je 0,5 s höchstens 30 % des maximalen Lebens (`loot_config().contact_burst_*`; bis 09.12. 35 %, bis 17.12. 12,5 %, mit Untergrenze je Treffer, Abschnitt 7 „Schaden der Gegner“). Es gibt keine Unverwundbarkeit nach einem Treffer; wer durch eine Gruppe läuft oder darin stehen bleibt, stirbt in knapp zwei Sekunden. Der Sprung schützt nicht mehr. Attacken von Bossen und Gefahren der Welt sind nicht begrenzt.
- Im Code bleibt der Wert `height` an den Gefahren nur als Hinweis für die Darstellung (flacher oder hoher Effekt).

## 3. Kiting und Distanz

- **Kiting, Fernkampf und freie Bewegung sind legitim.** Kein Zwang in den Nahkampf, keine künstliche Reichweitengrenze.
- **Gegen das „Kreisen auf maximaler Distanz“** helfen interessantere Mechaniken:
  - weit reichende, schwenkende Strahlen (über den sichtbaren Bereich hinaus);
  - gezielt platzierte Bodenangriffe;
  - großflächige Muster;
  - seltene, klar angekündigte Aufhol- und Repositionierungsangriffe.
- **Bodenangriffe bleiben lokal und zeitlich präzise lesbar.**
- Details und Umsetzungsstand: [[Boss-Design]] A–C.

## 4. Physische und magische Angriffe

Diese Einteilung ist eine Richtlinie, keine starre Regel. Entscheidend sind Abwechslung, Lesbarkeit und eine passende Inszenierung.

| | Physisch (Hieb, Klaue, Biss, Ansturm, Schweif) | Magisch (Strahl, Feld, Meteor, Nova) |
|---|---|---|
| Typische Ankündigung | **Körperbewegung**: Ausholen, Gewichtsverlagerung, kurzer Ton-Cue. ~~Bodenmarkierung nur bei großer Reichweite.~~ Bei großer Reichweite zeigt die Attacke selbst ihre Bahn (seit 27.11., 5.0). | ~~Warnfläche mit Countdown~~ Vorzeichen aus dem Element in der späteren Trefferform (seit 27.11., 5.0), Aufladen, Lichtaufbau |
| Tempo | schnell, kurze aktive Fenster, verlangt Reaktion | oft mehrphasig, verzögert, verkettet; darf auch schnell sein |
| Fläche | klein bis mittel, folgt dem Körperteil (Schweifbahn, Klauenbogen) | mittel bis riesig, Muster, Zonen |
| Gegenspiel | rechtzeitig ausweichen, Sprung oder Slide nach Höhe | Position planen, sichere Fläche erreichen |
| Gefühl | kinetische Energie, Wucht, Trefferstopp | Energieaufbau, Entladung, Nachwirkung |

## 5. Warnungen (Telegraphs): globale Regeln

0. **Die Attacke ist die Warnung** (Designentscheidung des Nutzers, 27.11.2026). Ist seit 27.11.: umgesetzt für alle Drachenattacken (Pilot, `scripts/hazard_looks`). **Seit 30.11.2026 für alle Gegner (Nutzerentscheidung: alle Gefahrenmarkierungen weg):** Zwillingshexen, Behemoth, Minibosse, Elite- und Waldgegner zeigen ihre Attacken vorher in klein, den Marker-Renderer gibt es nicht mehr ([[Godot-Fassung|Telegraphs & Gefahrenflächen]]).
   - **Vorbild:** das Flair der Boss-, Dungeon- und Raidkämpfe aus Final Fantasy XIV, besonders der Ultimate-Kämpfe. Gemeint sind Prinzip und Gefühl, keine Kopie konkreter Kämpfe oder Assets.
   - **Die Attacke kündigt sich selbst an:** Körper (Kopf, Ausholen, Ansetzen) und Elemente, die sich in der späteren Trefferform aufbauen, steigern (vibrieren, verdichten, aufleuchten) und dann auslösen.
   - **Keine Marker, die genauso viel zeigen wie die Attacke selbst**, z. B. Kegel plus wanderndes Rechteck beim Drachenatem oder sich füllende Schachbrettfelder.
   - **Beispiele:**
     - Schachbrett: In den Feldern bauen sich kleine Flammen auf, vibrieren und explodieren gleich. Danach passiert dasselbe invertiert mit Eis.
     - Drachenatem: Man sieht den Kopf, das Ansetzen und die Flammen und weicht den Flammen aus.
   - **Fairness bleibt Bedingung:**
     - Form der Vorzeichen = Trefferfläche (G15, 3a).
     - Genug Vorlaufzeit; sichere Bereiche sind erkennbar.
     - Ablauf, Timing und Trefferflächen bleiben unverändert (eine Uhr je Besitzer, 1).
   - **Weiter gültig:** 1, 2, 3a, das Prinzip von 3b (nächste Mechanik oben, Sicheres sieht sicher aus), 4–6 und die Phasen in 8. **Ersetzt** sind die eigenständigen Markerformen in 3, 3b, 4, 7, 8 und Abschnitt 8 (jeweils durchgestrichen).
   - **Entschieden am 27.11.** (vorher offen, Begründung in [[DECISIONS]]):
     - **Strahlschwenk:** In der Startbahn läuft eine „Zündschnur“ aus Glut, die zum Zünden hin dichter wird und am Ende züngelt. Ab 40 % der Vorlaufzeit treiben Glutfunken über den Fächer, der überstrichen wird, und zwar in Schwenkrichtung. So sind Fläche und Richtung lesbar, ohne Fächer-Marker oder Pfeile.
     - **Blass, nicht brennend (Nutzerauftrag 28.11.):** Vorzeichen bleiben blass und zeigen vor der Zündung keine Flammen, nur Glut, Funken, Risse und eine feine Kontur. Das kräftige Bild gehört allein der Phase, die Schaden macht ([[Boss-Design]] B3). Trefferhöhen gibt es nicht mehr; ein Meteor fällt weiter sichtbar ein.
     - **Ebene:** Die Vorzeichen liegen scharf auf der unbearbeiteten Lesbarkeitsebene (`telegraph_flush`, Reihenfolge nach Zeit bis zum Einschlag, Späteres gedämpft). Ihr Glühen kommt über das Weltlicht (`hz_pre_lights`), das nachbearbeitet wird.
     - **Lesbarkeit der Fläche:** Elemente füllen die ganze Trefferfläche, der Rand bildet sich aus einem unregelmäßigen Saum von Elementen. Dazu kommt ein flackernder Hitzeschimmer genau über der Fläche (die Hitze der Attacke selbst, ohne Umriss und ohne Countdown). Grund: In der ersten Aufnahme waren Elemente allein bei Spielgröße zu schwach, um die sichere Fläche zu erkennen.
     - **Kein Ring aus gleichmäßigen Elementen:** Ein Saum aus gleich weit stehenden Flammen oder ein glühender Ringriss liest sich wie ein gestrichelter Marker, ein Speichenstern aus Rissen wie eine Zielscheibe (Aufnahmen 27.11.). Risse bilden deshalb ein unregelmäßiges Netz über die Fläche, die Kante entsteht aus Füllung und Elementen. Ringbänder haben keinen Elementsaum; ihre Kante ist die Füllung.
     - **Vorlauf von Beginn an lesbar:** Füllung und die meisten Elemente sind ab dem ersten Bild der Ankündigung da; zum Auslösen steigt nur die Intensität (visual-qa 27.11.: sonst war die erste Hälfte der Vorlaufzeit praktisch unsichtbar).
     - **Tiefe:** Elemente, die auf dem Körper des Drachen oder auf der Spielerfigur lägen, entfallen (Rang 1 in 8; der Drache steht davor); die Füllung bleibt, damit die Trefferfläche nie verdeckt ist. Über Baumkronen bleiben Gefahren sichtbar (Lesbarkeit vor Tiefe).
     - **Abklingen:** Eine Fläche, die nicht mehr trifft, wird sofort grau (3a, Sicheres sieht sicher aus).
     - **Aktive Darstellung:** Während die Attacke trifft, zeigt die Fläche die Attacke selbst: brennender Boden mit Flammenteppich, aufgebrochene Kruste mit glühenden Spalten, Staubwand, Hiebspur. Genau die Trefferfläche, ohne Umriss; das Licht der Fläche erhellt die Umgebung. Die frühere Darstellung (Füllung, heller Randstreifen, 1-px-Umriss, Zielscheiben-Kern) entfällt beim Drachen. Leuchtende Flächen dürfen das Bild nicht überstrahlen: höchstens ein Lichtblitz je Angriffsbild, weitere Felder desselben Bildes glimmen nur.
1. **Synchron (G1):** Warnung, Hitbox, Schaden, Effekt und Ton laufen über dieselbe Uhr des Besitzers.
   - Bei 100 % wird die Attacke im selben Update aktiv, ohne versteckte Wartezeit.
   - Vor 100 % gibt es keinen Schaden aus der angekündigten Fläche.
   - Pause hält alles gemeinsam an.
   - Ist: so umgesetzt für Bossgefahren (`v2_clock`, `attack_telegraph`, `bv2_*`), nativ getestet.
2. **Nicht jeder Angriff braucht eine Bodenwarnung.**
   - Normale Projektile haben eine sichtbare Flugbahn und Höhe (Schatten), aber keine Bodenwarnung.
   - Schnelle physische Angriffe werden über den Körper angekündigt.
3. **Flächen- und Spezialangriffe** (Formsprache seit 26.11., Phase 2A, Renderer `scripts/hazard_fx`; *als Soll ersetzt am 27.11. durch 0, bleibt Ist bis zur Umsetzung*):
   - ~~**Ganze Fläche ab 0 %:** eine dezente, transparente Grundfärbung zeigt den vollständigen künftigen Gefahrenbereich, dazu ein 1-px-Rand. Der Rand unterstützt, ist aber nie das einzige Element.~~
   - ~~**Integrierter Countdown statt Uhrzeiger:**~~
     - ~~Dieselbe Form füllt sich vom Ursprung aus: Kreis und Kegel vom Zentrum bzw. von der Spitze, Strahl und Rechteck entlang der Länge, Ring über die Bandbreite.~~
     - ~~Die Füllfront ist ein schmales, helleres Band.~~
     - ~~Weil die Grundfärbung von Anfang an die ganze Fläche zeigt, erzeugt die Füllung keine scheinbar sicheren Bereiche.~~
   - ~~**Zeitabhängige Intensität:** Grundfärbung und Sättigung nehmen mit dem Fortschritt zu.~~ Seit 27.11.: Die Vorzeichen selbst steigern sich bis zur Auslösung (0).
     - ~~In den letzten 25 % (Commitment) wird der Rand hell und pulsiert.~~
     - Bei 100 % löst die Attacke im selben Update wie der Schaden aus (bisher: die ganze Fläche blitzt auf).
   - **Innere Energie:** spärliche Elementpartikel innerhalb der Form, die zur Mitte hin driften, gegen Ende dichter (Verdichtung).
   - Keine großen, deckenden Vollflächen. Farben unterscheiden sich nach Element und Boss; die zeitliche Sprache ist überall gleich.
3a. **WYSIWYG – gemeinsame Schadensgeometrie (verbindlich):**
   - Sichtbare Gefahrenfläche = tatsächliche Schadensfläche.
   - Warnung, aktive Fläche, Partikel und Treffertest lesen dasselbe Geometrie-Struct `g` (`telegraph_make`/`telegraph_contains`): Kreis, Ring mit optionaler Lücke, Kegel, Linie bzw. Rechteck.
   - Bewegte, rotierende, schrumpfende oder wachsende Formen ändern `g` vor Zeichnung und Treffertest im selben Update.
   - **Aktive Flächen sind zusammenhängend** (`hz_area_draw`): transparente Elementgrundfläche über genau der Geometrie, heller Rand, dichte Pixelpartikel strikt innerhalb der Form (jede Position wird gegen `telegraph_contains` geprüft).
     - Keine aneinandergereihten oder gestapelten Einzelsprites mit Lücken.
     - Explosionseffekte dürfen zusätzlich auf der Fläche liegen, ersetzen sie aber nicht.
   - **Abklingen:** Nach der aktiven Zeit wird die Fläche entsättigt und grau, Partikel steigen auf und verblassen (etwa 0,3 s). So sieht eine abgeklungene Fläche nicht mehr gefährlich aus.
3b. **Überlappende Mechaniken, zeitliche Priorität** (wie in Final Fantasy XIV):
   - Alle Gegnerwarnungen eines Bildes werden gesammelt und nach verbleibender Zeit bis zum Einschlag sortiert gezeichnet (`telegraph_flush`). Die nächste Mechanik liegt immer oben.
   - Warnungen, die mehr als 0,45 s nach der nächsten einschlagen, erscheinen ~~nur als dünner Umriss: keine Füllung, kein Countdown, keine Partikel~~ gedämpft (seit 27.11.: ihre Vorzeichen bauen sich erst leise auf, Details im Umsetzungsauftrag zu 0). Was gerade sicher ist, sieht sicher aus. Sobald eine Mechanik an der Reihe ist, bekommt sie ihre volle Darstellung. So bleibt erkennbar, was zuerst und was danach kommt (Aufnahme 26.11.: Eine gefüllte Vorschau der zweiten Schachbrettwelle ließ die sicheren Felder der ersten unsicher wirken).
   - Große Muster (spielfeldweite Bretter, breite Ringe ab 160.000 px²) werden um 25–30 % schwächer gefüllt, damit der Bildschirm nicht überflutet.
   - Aufbau der Vorzeichen und Intensität laufen pro Mechanik unabhängig (seit 30.11. gibt es keinen Countdown mehr, 0).
   - Keine additive Mischung von Warnflächen.
   - Warnungen werden nach allen Spieler- und Welteffekten gezeichnet; eigene Effekte verdecken sie nicht.
4. **Strahlen:**
   - Konzeptionell unbegrenzte Reichweite (Geometrie, kein weltlanges Sprite).
   - ~~Der Schwenk-Sektor wird angekündigt;~~ Die Schwenkrichtung ist an Kopf und Ansetzen erkennbar (seit 27.11., 0; offen, siehe dort); der Schwenk ist erkennbar und nicht schneller als nötig.
   - Pro Überstreichen trifft ein Strahl höchstens einmal.
5. **Zielpunkte** werden zu einem nachvollziehbaren Zeitpunkt festgelegt (Zielerfassung, Ankündigung, Festlegung, Angriff).
   - Eine kontrollierte Nachführung ist nur erlaubt, wenn sie angekündigt und ausweichbar ist.
   - Felder springen nie ohne neue Warnung auf den Spieler.
6. **Warnzeiten-Richtwerte** (Ausgangswerte aus dem Auftrag vom 22.11., keine Balancing-Vorgabe):

   | Art | Richtwert |
   |---|---|
   | schneller Projektilangriff | 0,5 s |
   | gewöhnlicher Flächenangriff | 1,0 s |
   | großer Strahl | 1,2 s |
   | Meteoritenregen | 1,8 s |
   | besonders gefährlicher Spezialangriff | 2,5 s |

   Später kürzere Warnzeiten sind erlaubt, solange sie lesbar bleiben.
7. **Gegnerwarnung und Spielereffekt haben verschiedene Formsprachen.**
   - ~~Getönte Fläche mit Füll-Countdown ist ausschließlich Gegnern, Eliten, Minibossen, Bossen und Levelgefahren vorbehalten.~~ Seit 27.11.: Vorzeichen in der Trefferform (0) sind ausschließlich Gegnern, Eliten, Minibossen, Bossen und Levelgefahren vorbehalten.
   - Eigene Fähigkeiten zeigen nie solche Warnungen (seit 26.11.: Kegelwarnung des Magierbogens entfernt). Seit 28.11. gibt es auch keine Zielhilfen am Boden mehr (Nutzerauftrag: Die Runenmarke von Sternenorb und Pfeilhagel sah wie eine Gefahrenzone aus); Geschoss, Treffer und Einschlag bleiben.
8. **Mehrphasige Angriffe** (Phase 2A): Anticipation → Energy Gathering → Shape Formation → Commitment → Execution/Impact → Recovery/Dissipation.
   - **Zuordnung auf der Warnuhr:** Sammeln am Ursprung (`vfx_charge`: Partikel strömen zum Maul bzw. zur Hand, der Kern wächst, das Licht steigt), Formbildung ~~mit Füll-Countdown~~ durch die Vorzeichen selbst (seit 27.11., 0), Commitment in den letzten 25 %, Einschlag bei 100 % mit Lichtimpuls.
   - Nicht jede Fähigkeit braucht alle Phasen. Schnelle physische Angriffe (Biss, Hieb, Schweif) bleiben direkt und werden über den Körper angekündigt.
   - Elementprofile (`vfx_palette`, `hz_particles`): Feuer (aufsteigende Glut, Flackern, warmes Licht), Eis (Kristallfunken, kühle Lichtimpulse), Blitz (Funken, kurze verästelte Bögen, weiß-blauer Lichtblitz), Arkan (wirbelnde Punkte, Runen), Gift (aufsteigende Blasen, klar begrenzt).
9. **Strahlen** (`vfx_beam_stream`): zusammenhängender, flackernder Strom statt eines gestreckten Sprites.
   - Kern, Körper und Rand in Schichten; Partikel fließen vom Ursprung nach außen.
   - Die seitlichen Grenzen liegen genau auf der Trefferbreite (1-px-Linie).
   - Gezeichnet wird bis zum Bildrand, die Trefferlinie darf weiter reichen; Entfernung allein schützt nicht.
   - Schwenk und Kopfdrehung verändern Bild und Hitbox gemeinsam.

## 6. Fairness und Dichte

- **Realistisch erreichbar:** Für jede Sequenz muss eine sichere Position erreichbar sein, mit:
  - der langsamsten Klasse;
  - der tatsächlichen Hitbox;
  - Hindernissen;
  - gleichzeitig verfolgenden Gegnern;
  - ohne perfektes Vorwissen.
- **Vorschlag als Testkriterium:**
  - Weglänge geteilt durch die Laufgeschwindigkeit der langsamsten Klasse plus 0,3 s Reaktionszeit muss kürzer sein als die Warnzeit.
  - Zählt ein Sprung oder Slide mit, gelten dessen Dauer und Abklingzeit.
  - Die Boss-Suite prüft das bereits für die Muster (Orakel); neue Mechaniken nutzen dasselbe Verfahren.
- **Wechsel der Intensität:** freie Bewegung → Einzelangriffe → Spezialangriff → kurze Kombination → Erholung.
- **Dichte:**
  - Kurze Spitzen mit hoher Projektil- oder Flächendichte sind erlaubt.
  - Dauerhaft fast vollständig gefährliche Bildschirme sind es nicht.
- **Überlappende Phasen sind erwünscht:** A aktiv, B angekündigt, A endet, B aktiv.
  - Es dürfen nie versehentlich alle sicheren Positionen gleichzeitig verschwinden.
  - Ein zufälliges Zusammentreffen zweier Mechaniken muss diese Regel ebenfalls einhalten. Das ist ein Grund, Bossrotationen zu planen statt zu würfeln.
- **Ursachenanalyse vor Zahlen:**
  - Trifft ein Angriff unverhältnismäßig oft, werden zuerst Warnzeit, Fläche, Animation, Synchronität und Überlappung geprüft, nicht der Schaden.
  - Trifft ein schwerer Angriff praktisch nie, ist er bedeutungslos. Auch das ist ein Fehler.

## 7. Gegnerdesign

### Normale Gegner
- **Rolle:** Sie bilden Horden, lassen sich sammeln und kiten und verengen den Raum. Ihre Bewegung ist flüssig, mit dezenter Trennung, ohne Zittern und ohne Stapeln.
- **Individualität (Soll, Auftrag 25.11.):** Gegner unterscheiden sich durch Anatomie, Masse, Bewegungsweise und Angriffscharakter, nicht nur durch Sprite, Schaden und Tempo. Ein Wolf bewegt sich anders als ein Skelett, eine Spinne, ein Flieger oder eine magische Kreatur.
- **Bewegungsidentität** (Ist seit 26.11., Schalter `ENEMY_MOTION_ENABLED`; `enemy_motion_profile`/`enemy_motion_offset` in `scripts/level_worlds`):
  - Je Art eigene, ganzpixelige Körperversätze über der Bildanimation.
    - Sumpfkriecher: schnelles Huschen.
    - Pilzkreatur: Hüpfen.
    - Skelett und Verfluchte Rüstung: steifes Rucken.
    - Ritter, Rüstung und Konstrukt: schwerer Tritt mit langem Bodenkontakt.
    - Eisgeist: seitliches Schweben, steigt vor dem Angriff.
  - Beim Angriff: Ausholen weg vom Ziel, Vorstoß zum Ziel während der Trefferphase.
  - Keine Rotation oder Stauchung (würden Pixelzeilen verschlucken).
- **Angriffe:**
  - Kontaktschaden ist die Grundlage.
  - Gegner mit eigenem Angriff kündigen ihn über den Körper an (kurzes Ausholen).
- **Lesbarkeit:** Statuseffekte bleiben in der Silhouette des Monsters. ~~Die Grundfarbe bleibt erkennbar (Auftrag 22.11.)~~ Seit 05.12. (Nutzer) färbt ein Zauberzustand den ganzen Körper in seinem Element, Eingefrorene sind ganz hellblau; Form und Umriss bleiben lesbar ([[Fähigkeiten, VFX & Audio]] 3).
- **Druck der Horde (Nutzerauftrag 01.12.2026 nach dem ersten eigenen Spielen):** Es kommen ständig neue Gegner nach, unabhängig davon, wie viele leben (vorher wurde nur ein fester Bestand aufgefüllt). Etwa alle anderthalb Minuten ein Ereignis: Ring mit einer Lücke, Wand von einer Seite oder ein Pulk Späher. Viele Gegner, wenig Schaden je Gegner; das Fußvolk startet mit 30 % Leben und ist bei Minute 5 voll (Schaden unverändert). Im Bosskampf und am Tempel kein Zustrom, diese Kämpfe bleiben wie abgestimmt. Obergrenze 180. Erste Werte (`horde_config`); Bots haben bei Minute 5 74–86 lebende Gegner (vorher 60).
- **Viel mehr Gegner (Nutzerauftrag 02.12.2026 nach dem zweiten Spieltest: „Man braucht viel mehr Monster … vielleicht braucht man mehr Elite-Gegner, die da interessanter werden, und einfach man mehr zu tun hat“; Ausführung frei: „kannst du alles umsetzen, wie du willst“):**
  - Etwa doppelt so viele Gegner gleichzeitig; Ziel etwa 300 bei Minute 30 (bisher Obergrenze 180). Vorher wird die Leistung dafür gebaut: stabile 60 Bilder je Sekunde ([[Technische Architektur]]).
  - **Umgesetzt 02.12. (erste Werte):** 100 Gegner bei Minute 5 und 260 bei Minute 30 (bisher 60 und 150), Obergrenze 300. Nach der Leistungsarbeit trägt das Spiel etwa 250 Gegner bei 60 Bildern; mehr erst nach weiterer Leistungsarbeit ([[Godot-Fassung|Gegner & Spawns]]). Die Wellen am Tempel und die Bosskämpfe behalten ihren Bestand.
  - Schwarmwellen: zusätzlich zu den Ereignissen etwa alle zwei bis drei Minuten eine große Welle aus Fußvolk.
  - **Menge seit 03.12. (Nutzer, Spieltest: „man killt den Screen und wartet“):** eine feste Grundmenge im Bild (wird es leer, kommen sofort neue vom Bildrand), doppelt so viele in den ersten 10 Minuten, mehr Nachschub bei schnellem Töten; die Obergrenze richtet sich nach der Leistung.
  - **Ersetzt am 03.12. (Nutzer):** Fußvolk braucht schon am Anfang 2–3 Auto-Hits (die 30 % Leben bis Minute 5 vom 01.12. entfallen); Flächenzauber räumen Gruppen weiter ab; Gegner etwa 10 % schneller. Bisher: ~~Fußvolk darf mit einem Treffer sterben (Genregefühl).~~ Die Gefahr kommt aus Dichte, Eliten und Flächen; keine Phase des Laufs ist trivial ([[Progression & Builds]], „Schwierigkeit steigt kontinuierlich“).
  - **Seit 04.12. abends (Nutzer, Spieltest: „Monster kommen zu langsam nach, sterben zu schnell und kommen nicht nah“; Werte vom Nutzer gewählt):**
    - Gegner 35 % schneller (alle Arten); das schnellste Fußvolk bleibt langsamer als der langsamste Held. (In der Godot-Fassung laufen Krieger und Wache seit 24.12.2026 halb so schnell, siehe „Halbes Tempo und Trupps“.)
    - Wird das Bild leer, kommt der Nachschub sofort und kräftiger; Gegner außerhalb des Bildes laufen 1,8-fach schnell heran, Nachzügler weit draußen werden vor den Helden versetzt (in Blickrichtung). Gegner halten etwas Abstand voneinander (30 statt 24 px), damit die Horde nicht verklumpt.
    - Seltene Gegner ~~und Eliten~~ haben das **Fünffache** ihres Lebens (Eliten seit 07.12.: feste Lebensdauer, Abschnitt „Elitegegner“). Seltene Gegner ~~, Eliten~~ und Minibosse gewinnen **6 % Leben je Stufe** des Helden („Dichte + Leben nach Stufe“); Fußvolk und Hauptbosse bleiben, wie sie sind.
  - Werte: erste Werte des Agenten nach Bot-Messung; Gegnerzahl, Eliten und Gegnerstärke stellt der Agent ein (Freigabe 02.12.).
- **Halbes Tempo und Trupps (Nutzer 24.12.2026: „die sind zu schnell … vielleicht echt wirklich nur halb so schnell. Der Rest kann so bleiben, aber so diese Grundunits“; „was mich am meisten stört, ist, dass man nicht so richtig Lücken findet … anders spawnen, in Gruppen anders laufen“; 25.12.2026 zum Film: „überall halbes Tempo, aber nur von der Horde, also diese Skelettspäher können schneller sein, die schweren großen Skelette, mehr Leben als normaler und langsamer“; nur Godot-Fassung, die Vorlage bleibt; Filme per Klick abgenommen, Nutzer 25.12.2026 „Passt so“, gilt für das Gezeigte):**
  - **Tempo:** Krieger und Wache (egal welche Figur das Level ihnen gibt) laufen halb so schnell wie bisher, die Beine gehen entsprechend langsamer. Späher laufen mit ihrem alten Tempo (etwa 150 je Sekunde, fast dreimal so schnell wie der Krieger mit 54; Nutzer 25.12.2026 per Klick, am 24.12. waren auch sie halbiert). Die Wache bleibt, wie sie ist (Nutzer 25.12.2026 per Klick): gut doppelt so viel Leben wie der Krieger (165 gegen 78) und ein Viertel langsamer. Eliten, Wächter, Bosse und ihre Brut behalten ihr Tempo. Das ersetzt für Krieger und Wache „etwa 10 % schneller“ (03.12.) und „35 % schneller“ (04.12.).
  - **Trupps:** Der Zustrom wird gesammelt, bis ein Trupp voll ist (etwa 7 Gegner am Anfang, 16 ab Minute 25), und erscheint dann als Haufen an einer Stelle außerhalb des Bildes. Die Menge je Sekunde bleibt die alte.
  - **Front:** Die meisten Trupps kommen aus einer Richtung, die alle 14 bis 22 s weiterwandert. Die Seite gegenüber bleibt so lange offen.
  - **Gasse:** Ein Trupp bleibt zusammen und fließt nicht um die Heldin herum; zum Trupp neben sich hält er etwa 70 frei, breit genug zum Durchlaufen. Wie schnell jemand näher kommt, ändert das nicht.
  - Späher laufen allein voraus (außer im Pulk des Ereignisses), ebenso Eliten. Ring, Wand und Schwarm der Ereignisse bestehen aus Trupps mit Gassen; der Ring lässt weiter eine Seite offen. Nachzügler kommen als Trupp vor der Heldin wieder. Im Trupp erscheinen die Gegner mit etwa 32 Abstand, jeder ein Stück verschoben (kein Raster), und jede Figur beginnt ihren Schritt für sich (kein Gleichschritt); der Mindestabstand der Horde (30) gilt weiter.
  - **Gemessen (Bot, je 4 Minuten ab Start, drei Läufe, am 25.12. auf demselben Stand des Projekts; vorher → jetzt mit schnellen Spähern):** freie Laufwege um die Heldin (300 lang, 36 Richtungen) 36–48 % → 49–55 %, breiteste freie Seite 90–113° → 151–165°, Treffer auf die Heldin 126–207 → 98–148. Folgen des halben Tempos: mehr Gegner gleichzeitig unterwegs (115–158 → 203–266), weniger besiegte Gegner (2744–2945 → 2119–2645) und damit weniger Erfahrung (Stufe nach 4 Minuten 15 → 12–14), mehr Zeit ohne Gegner in Reichweite; ganz ohne freien Laufweg stand der Bot 5–10 % → 7–13 % der Zeit. Steht die Heldin still und kämpft nicht, schließt sich die Horde weiterhin um sie (freie Laufwege 6 % → 17 %). Die erste Fassung vom 24.12. mit halbierten Spähern ließ mehr Wege frei (55–63 %), brachte aber weniger Erfahrung (1903–2607 besiegte Gegner, Stufe 11–13).
  - **Fassung B, nur gemessen und gefilmt, nicht eingebaut (Nutzer 25.12.2026: „überall halbes Tempo“, Fassung B entfällt):** Das Fußvolk läuft von weitem wie früher und wird zwischen 380 und 200 Abstand zur Heldin halb so schnell. Gleiche Messung (mit halbierten Spähern): freie Laufwege 55–65 %, breiteste freie Seite 187–206°, Treffer 76–165, Gegner gleichzeitig 121–224, besiegte Gegner 2322–3085, Stufe 13–15, ohne freien Laufweg 4–11 %.
  - **Menge am Anfang halbiert (Nutzer 25.12.2026: „es kommen irgendwie zu viele Monster … vor allem am Anfang“, Zahlen per Klick):** Grundmenge der Horde bei Minute 0 / 1 / 3 / 5 / 10 / 20 / 30: 36 / 60 / 90 / 130 / 180 / 220 / 260 (vorher 72 / 108 / 140 / 200 / 240 / 250 / 260). Der Nachschub je Sekunde ist ein Zwölftel davon und sinkt mit; Ereignisse, Schwarm und die Obergrenze 300 bleiben. Gemessen (Bot; vorher zwei Läufe, jetzt drei): in Minute 1 im Schnitt 131–220 → 95–150 Gegner gleichzeitig, in Minute 3 239–258 → 151–203, Stufe nach 3 Minuten 9–12 → 8–9. Die Messwerte darüber und darunter stammen von vor dieser Änderung.
  - **Zuschlagen erst in Reichweite (Nutzer 26.12.2026, per Klick „Näher herantreten“):** Krieger, Späher, Wache und Eliten gehen bis auf 40 an die Heldin heran, bevor sie zum normalen Hieb ausholen (vorher 48); der Hieb reicht bis 43. Wer stehen bleibt, wird vom ersten Hieb getroffen; wer beim Ausholen zurückgeht, nicht. Schaden, Leben, Tempo und Takt des Hiebs sind gleich. Gemessen (vorher → jetzt): erster Treffer auf eine stehende Heldin Krieger 18,3 → 2,3 s, Späher 6,8 → 1,0 s, Wache 27,8 → 3,0 s nach dem Loslaufen aus 150 Abstand; stehend in der Horde von Minute 3 ohne Fähigkeiten bis zum Tod 9,4 → 7,2 s (sechs Läufe); Heldin in Bewegung (Bot, acht Läufe zu 3 Minuten) 92 → 93 Treffer durch Hiebe, 8 → 8 Tode.
  - **Verworfen nach Messung (24.12.2026):** Trupps, die auch hinter dem Trupp vor sich warten (Reihen). Der Bot besiegte damit bis zu 40 % weniger Gegner, freier wurden die Wege nicht.

### Die sechs Waldgegner (Nutzerauftrag 29.11.2026)
- **Horde:** Skelettkrieger, Skelettspäher, Skelettwache. Sie bleiben die häufigen Gegner. Die Skelettwache hat seit 07.12.2026 den schweren Schlag (Abschnitt „Elitegegner“).
- **Ergänzungen, selten und andersartig:** Waldfee (hält Abstand, Blätterwirbel unter dem Spieler), Waldschlange (schnell, Biss und Giftspucke aus mittlerer Entfernung), Wald-Irrwisch (schwebt heran, entlädt sich um sich selbst; selten eine große Eliteform).
- **Regeln:** Jeder Angriff ist angekündigt, durch die Ausholpose und bei Flächen durch Lichtpunkte in der Farbe des Gegners, die sich im Trefferkreis sammeln (seit 30.11.; vorher ein dünner Ring mit Countdown). Körperbilder enthalten keine Attackeneffekte; die Effekte sind eigene Bilder.

### Normale Gegner der Godot-Fassung (Nutzer 21.12.2026)
- **Soll:** „Bei den normalen Gegnern werden nur die Skelette und diese Paviane verwendet. Ich habe keinen Bock auf alte hässliche Sprites, alle raus.“ In der Godot-Fassung gibt es als normale Gegner nur die drei Rollen der Horde (Krieger, Späher, Wache), gezeigt als Skelett oder als gemalter Laubpavian. Waldfee, Waldschlange, Wald-Irrwisch und seine Eliteform entfallen samt ihren Angriffen. Wo sie erschienen wären, erscheint ein Gegner der drei Rollen; keine andere Zahl ändert sich. Geschossmuster kommen weiter von der Horde und den Eliten, Gefahrenflächen von den Eliten.
- **Im Tempel (Auswahl des Agenten 21.12., bis zur Abnahme offen):** Der Laubpavian trägt die Rolle des Kriegers, Späher und Wache bleiben Skelette. So hat jede Rolle ihre eigene Gestalt, und beide genannten Arten sind zu sehen. In GameMaker trägt der Pavian im Tempel alle drei Rollen; in Godot ist das eine Zeile (`WorldView.HORDE_FIGURE`).
- **Alle in Bildschirmauflösung (Nutzer 21.12.2026: „die anderen Skelettmobs [sehen] auch ok aus, mach die einfach auch hd bildschirmauflösend“):** Auch die Skelette sind gemalte Figuren, ein Bildpixel ist ein Bildpunkt bei 1080 Zeilen, wie beim Laubpavian. Grobe Pixelfiguren gibt es in der Horde nicht mehr; seit 21.12.2026 ist dieser Look die Regel für alle Figuren ([[Visuelles Leitbild & Animation]] 4.6). Sie kommen aus den gemalten Tafeln im Bestand, eine Pose je Aktion und Richtung wie bisher.
- **Folge:** Die Zuordnung unten (Wasserspeier, Laternenseele, Strudel, Tiefenpriesterin für die Waldrollen) hat in Godot kein Ziel mehr. 

### Gegner des Versunkenen Tempels (Nutzer 06.12.2026, Spieltest 20; Auswahl des Agenten 07.12.)
- **Soll:** Der Versunkene Tempel hat eigene Gegner, nicht die des Waldes. Sie sind, was das Wasser aus dem Tempel gemacht hat: ertrunkene Diener und Wachen, Wesen aus Stein, Muschel und Strömung. Dunkle oder satte Körper mit klarer Silhouette, damit sie sich vom hellen, nassen Stein abheben.
- **Je Figur eine Rolle des Waldes,** damit Verhalten und Werte gleich bleiben und der Einbau nur die Figuren je Level tauscht:
  - Ertrunkener Diener → Skelettkrieger;
  - Muschelläufer → Skelettspäher;
  - Korallenwache → Skelettwache, mit dem schweren Schlag und eigener Ausholpose;
  - Wasserspeier → Waldschlange;
  - Laternenseele → Waldfee;
  - Strudel → Wald-Irrwisch;
  - Tiefenpriesterin → Eliteform des Irrwischs.
- **Verworfen:** die ungenutzten Sätze im Projekt (Schleim, Golem, Pflanze, Eber, Fuchs). Sie haben 64 px, eine Blickrichtung und den runden Stil des ersten Prototyps; der Fuchs ist der Begleiter der Arkanistin.
- **Ist:** Alle drei Level zeigen die Waldgegner. Auftrag an Codex: `FirstGame_ArtPack/enemies/AUFTRAG_CODEX_GEGNER_VERSUNKENER_TEMPEL_2026-12.md` (Stilprobe, dann Urteil des Nutzers, dann die Sätze); wartet auf Codex. Der Tempel (Level 2) behält die Waldgegner; eigene Gegner dort sind nicht bestellt.

### Elitegegner (Nutzerentscheidung 25.11., umgesetzt)
- **Seltene Gegner, stärkere Eliten, erkennbare Angriffe (Nutzer 03.12.2026, Vorbild Diablo und Path of Exile; Mechanik vom Agenten, Aussehen von Codex):**
  - Eliten sind ernsthafte Gegner: ein bis zwei zugleich im Bild, ein Vielfaches des Lebens (seit 07.12. so viel, dass jede etwa 20 s lebt, Abschnitt „Werte“), eigene Leiste mit Namen. Daneben treten die übrigen Gegner zurück.
  - Seltene Gegner tragen eine Eigenschaft mit festem, wiedererkennbarem Zeichen (Aura und Symbol): ~~etwa explodiert beim Tod mit Ankündigung, zieht heran, Gewitter um sich, Frostspur, beschwört oder schirmt ab, rast bei Verletzung.~~ **Seit 26.12.2026 (Nutzer, Klick „So lassen“):** Es bleibt bei den fünf Eigenschaften der Eliten unten (Schnell, Schild, Rufer, Frostspur, Wächter); ganze Gruppen mit einer Eigenschaft wie in Diablo und Path of Exile kommen nicht.
  - Jede Gegnerart bekommt einen erkennbaren Angriff mit sichtbarem Ausholen (springt an, stürmt, schnellt vor). Seit 25.12.2026 hat jede Gegnerart genau einen solchen Angriff (Abschnitt „Angriffe der Horde“).
- ~~**Auftreten:** Ab Minute 3 wird **jeder 60. neue Gegner** zur Elite (fester Zähler statt Zufall, Simulationen bleiben vergleichbar). Das gilt für alle Level.~~ **Ersetzt am 02.12. (Nutzer: mehr Eliten, die interessanter sind):** Eliten kommen im Takt, etwa alle 40–60 s ab Minute 2 (feste Uhr statt Zufall), und tragen eine Eigenschaft, ab Minute 15 zwei. Gilt für alle Level.
- **Eigenschaften (02.12., erste Fassung des Agenten):** Schnell (läuft deutlich schneller), Schild (eine sichtbare Hülle fängt das erste Drittel des Lebens ab), Rufer (ruft in Abständen einige Skelette), Frostspur (hinterlässt verlangsamenden Boden), Wächter (nahe Gegner nehmen weniger Schaden; eine Linie zeigt, wen er schützt). Name und Zeichen über der Elite nennen die Eigenschaften. Sprungangriff und Giftfläche bleiben als Fähigkeiten.
- **Werte (neue, ungetestete Designwerte, `elite_config` in `scripts/survivor_balance`):**
  - ~~3-fache Lebenspunkte~~ **Lebensdauer (Nutzer 06./07.12.2026: „bis zu 20 Sekunden“, auf Rückfrage „alle etwa 20 s“, die Kurve gemessen):** Jede Elite, gleich welche Gegnerart darunter steckt, hat so viel Leben, dass sie beim Schaden des Nutzers etwa **20 s** lebt; ein Schild zählt mit. Bezug ist der Schaden je Sekunde an einer Elite nach Spielminute, mit Bots gemessen und auf den Schaden des Nutzers skaliert: 650 / 770 / 890 / 1.170 / 1.520 / 3.090 / 4.660 / 5.660 bei Minute 2 / 5 / 8 / 11 / 15 / 20 / 25 / 30, linear dazwischen, mal das Gegnerleben des Levels. Messung: `QA/data/elite-life-2026-12-07/`;
  - 1,25-facher Schaden;
  - 1,2-fache Größe;
  - 10 % Chance auf Ausrüstung, mindestens magisch.
- **Erkennbarkeit:** goldener, pulsierender Silhouettenrand (Fog-Umriss).
- **Fähigkeit,** abwechselnd eine von zwei:
  - **Sprungangriff:** In 120–360 px Abstand wird ein Zielkreis (70 px) auf deine Position angekündigt. Die Elite springt im Bogen dorthin; bei der Landung entsteht eine Bodenwelle, die ein Sprung überwindet. Danach 5 s Pause. **Seit 08.12.2026 (Nutzer: „deutlichere und längere Ankündigung, wo der hingeht“):** Die Elite holt zuerst 0,5 s auf der Stelle aus: Über ihrem Kopf blitzt es wie vor einem schweren Schlag, und eine Bahn zeigt den Weg zur Landestelle. Die Landestelle trägt die volle Warnfläche wie bei Bossen, mit dem wachsenden Schatten darin, für Ausholen und Flug zusammen 1,4 s (vorher 0,9 s, nur der Schatten). Der Schaden bleibt.
  - **Giftfläche beim Tod:** Ein Kreis (85 px) wird 0,6 s angekündigt und bleibt 3 s giftig.
- **Technik:** Beides läuft über das gemeinsame bv2-Gefahrensystem mit denselben Warn-, Treffer- und Pausenregeln wie bei Bossen. Uhrgeber ist der Spawner.
- **Schwerer Schlag und Rhythmus (Nutzer 07.12.2026: „einen Schlag, den man … im letzten Moment ausweichen muss und man nur sieht, oh, okay, der macht gleich irgendwas … Nicht bei jedem Auto-Hit“; Ausführung des Agenten):**
  - Wer: jede Elite, die Skelettwache und die Wächter der Kartenorte; nicht das Fußvolk.
  - Ankündigung über den Körper (5.0): Der Gegner bleibt stehen, zieht zurück (ganze Pixel, nie ein gestrecktes Bild), nimmt seine Ausholpose ein (die Skelettwache hat nur zwei Angriffsbilder; eine eigene Ausholpose wartet auf Codex, [[Bugs & Ideen]]), zittert im letzten Fünftel, über dem Kopf blitzt es auf; dazu ein eigener Warnton und als „Attacke in klein“ nur der gestrichelte Rand seiner Reichweite (Bild von Codex), keine gefüllte Fläche. Ausholen 0,8 s (Elite 0,9 s, Wächter 1,0 s).
  - Schlag: ein schneller Schnitt im Band „Druckkamm“ in Gegnerfarben; Schaden, wenn der Kopf des Bands den Helden erreicht (1,6-facher Gegnerschaden, Wächter 1,8-fach).
  - **Perfektes Ausweichen:** Trifft der Schutz einer Rolle den Schlag, oder verlässt der Held die Fläche mit einer Rolle, die höchstens 0,3 s vor dem Ende des Schnitts begann: Der Gegner taumelt offen (1,2 s, Wächter 0,6 s), ein klarer Doppelton erklingt, die Hit-Folge bleibt, und der nächste Hieb der Samurai kommt sofort als Konter.
  - **Rüstung:** Taumeln durch Treffer unterbricht das Ausholen nicht; Einfrieren und lange Fesseln (Frostnova) brechen es ab. Nach dem Schlag steht der Gegner 0,45 s.
  - **Takt:** Im ganzen Kampf beginnt höchstens alle 3 s ein schwerer Schlag; je Gegner danach 5–7 s Pause (Wächter 5, Eliten 6, Skelettwache 7). So entsteht ein Rhythmus, kein Dauerfeuer. Alle Zahlen sind erste Werte des Agenten (`scripts/foe_heavy`).

### Wächter der Kartenorte (Nutzer 06.12.2026, umgesetzt 07.12.)
- **Auftrag:** „deutlich größer und sichtbar markiert; sie stehen still und greifen erst an, wenn man sie angreift.“ Aussehen: [[Visuelles Leitbild & Animation]] 5.3 (Figuren von Codex).
- **Ruhe:** Die Elite eines Wachorts ist der Wächter des Levels (Wald: Wurzelwächter; Tempel und Versunkener Tempel: Schreinwächter). Er ruht mit seinen drei Begleitern am Ort, sein Zeichen schwebt über ihm. Die Gruppe geht nicht zum Helden und greift nicht an.
- **Erwachen:** Der erste Schaden oder Zustand (Brand, Verlangsamung, Schock, Frost) an einem der Gruppe weckt alle: die Begleiter sofort, der Wächter steht 0,9 s lang auf (eigene Animation, ein Weckton), dann greift er an. Auto-Angriffe, die ihn erreichen, zählen als Angriff; wer Abstand hält, wählt den Zeitpunkt.
- **Kampf:** keine Eigenschaften und kein Sprung; langsam (0,82); bleibt 90 px vor dem Helden stehen (sein breiter Körper und der Ausfall seines Schlags verdeckten ihn sonst); ein schlichter Schlag mit acht Bildern (Treffer im fünften, 110 px Reichweite: so weit, wie er im Bild trifft) und der schwere Schlag (Abschnitt „Elitegegner“, Wächterwerte). Leben wie jede Elite (etwa 20 s). Er fällt mit seiner Todesanimation; der Ort gibt die Truhe.
- **Leine:** Ist der Held mehr als 900 px von seinem Ort entfernt und der Wächter außer Sicht, steht er wieder ruhend an seinem Platz, mit dem Leben, das er noch hat.
- Alle Zahlen sind erste Werte des Agenten (`scripts/guardians`).

### Angriffe der Horde (Nutzer 25.12.2026; Plan, Trefferkreis und Häufigkeit per Klick freigegeben)
- **Abgenommen (Nutzer 26.12.2026, Klick „Passt so“):** der Film mit allen 13 Angriffen, den Eliten und zweimal der Horde im Spiel; gilt für das Gezeigte.
- **Auftrag:** „… alle Monster, vor allem die normalen Monster, nicht die Bosse, die tun ja diese Bälle werfen … diese glühenden Kugeln. Und die sehen jetzt auch ein bisschen zu scheiße aus. Vielleicht gibt's auch ein paar verschiedene Attacken. Und nicht so scheiß Bälle.“ Ersetzt den Kugelhagel vom 09.12. für normale Gegner und Eliten. Bosse und Minibosse behalten ihre Geschosse ([[Boss-Design]]).
- **Regel:** Jede Gegnerart hat einen eigenen Angriff, der zu ihrem Körper passt. Sie bleibt stehen, holt sichtbar aus, schlägt dorthin, wo die Heldin eben stand, und steht danach einen Moment offen da. Im letzten Viertel des Ausholens steht das Ziel fest: Wer dann zur Seite geht, wird nicht getroffen. Ein harter Treffer verzögert das Ausholen, langes Festhalten bricht es ab. Wer keine freie Bahn zu ihr hat, schlägt nicht; nur hohe Würfe gehen über Hindernisse.
- **Nichts wird aufgemalt:** Der Körper holt aus, was hoch geworfen ist, wirft seinen Schatten dorthin, wo es einschlägt (er schließt sich zum Trefferkreis des Einschlags), was über den Boden läuft, sieht man laufen. Zu sehen ist genau, was trifft. Körper aus Stein, Stahl, Glas, Laub und Sand statt Licht.
- **Vorbild Path of Exile 2** (Seiten der Monster auf poe2db.tw, unter anderem Bramble Ape, Quill Crab, Slitherspitter, Skeletal Cobra, Searot Harpooner, Firebreather): Dort hat jedes Monster ein oder zwei Angriffe aus vier Bauarten: Sprung mit dem Körper, flacher Wurf mit kurzer Reichweite, hoher Wurf mit Einschlag und Rest am Boden, Schlag, der über den Boden läuft. Übernommen sind Bauart und Ablauf, keine Bilder.

| Figur | Angriff | Was man sieht | Elite |
|---|---|---|---|
| Skelettkrieger, Laubpavian (Krieger) | Sprunghieb | duckt sich, springt und schlägt ein, wo sie stand | drei Sprünge nacheinander |
| Skelettspäher | Wurfmesser | ein kreiselndes Messer, flach und schnell; es bleibt im Boden stecken | fünf Messer im Fächer |
| Skelettwache, Laubpavian (Wache), Wächter | Bodenriss | der Boden reißt in einer Bahn auf, Steinzähne brechen heraus | drei Risse |
| Laubpavian (Späher) | Steinwurf | ein Felsbrocken im hohen Bogen | drei Brocken |
| Schakalwache | Sandklinge | eine flache Sichel aus Sand über den Boden | drei nacheinander, breiter |
| Tempelskorpion | Dornenreihe | der Stachel fährt in den Boden, türkise Dornen laufen auf sie zu, am Ende ein Busch | drei Reihen |
| Krokodilbrecher | Hammerschlag | Bodenplatten brechen im Fächer nach außen auf | zwei Schläge, größer |
| Glasskorpion | Splitterstoß | fünf Glassplitter, kurze Reichweite; sie bleiben im Boden stecken | neun Splitter |
| Blitzechse | Kriechblitz | ein Blitz kriecht im Zickzack über den Boden | fünf Blitze |
| Glutschürer | Glutwurf | ein brennender Brocken im Bogen; der Boden brennt 1,8 s | drei Brocken |
| Waldfee | Blattklingen | drei flache Blätter, die auseinanderlaufen und zurückbiegen; ihr Wirbel am Boden bleibt | (keine) |
| Waldschlange | Giftspucke | Gift im Bogen, eine Pfütze bleibt 2,2 s | (keine) |
| Irrlichter | Geisterflammen | blaue Flammen kriechen nach allen Seiten, dazwischen Lücken; ihre Entladung bleibt | (keine) |

- **Häufigkeit (Nutzer, per Klick „Gleich oft wie heute“):** Ein Angriff ersetzt eine Salve aus drei Kugeln: anfangs 0,8, am Ende 2,4 Angriffe je Sekunde für die ganze Horde, jeder Gegner ruht danach 5 bis 7 s, eine Elite schlägt alle 4,8 s. Schaden je Treffer gleich (mindestens 10 % ihres Lebens, danach 0,5 s Schutz). Brennender Boden und Pfütze: je 0,5 s ein Fünftel (Wert der Frostspur).
- **Abwehr bleibt:** Die Hiebe der Samurai zerschneiden, was flach fliegt; Gegenwind und Bollwerk wirken gegen alles, was fliegt oder über den Boden läuft, wie gegen Geschosse. Sprunghieb und Hammerschlag sind Hiebe mit dem Körper, die halten sie nicht auf (wie bisher den Sprung einer Elite).
- **Ein Vorrat, kein Entwurf je Monster:** Die 13 Angriffe sind ein gemeinsamer Vorrat aus vier Bauarten. Eine neue Figur bekommt einen davon zugeteilt, entworfen werden muss nichts. Wer eine Figur malt oder tauscht, trägt ihren Angriff in `FoeAttacks.BY_WORLD` und `BY_FIGURE` ein; ein Test prüft, dass beides zusammenpasst.

### Geschosse und Schussmuster (Nutzer 09.12.2026 abends; seit 25.12.2026 nur noch für Bosse und Minibosse)
- ~~**Kugelhagel als Grundrichtung aller Monster**~~ Ersetzt am 25.12.2026 durch „Angriffe der Horde“ (oben).
- **Schussmuster als Baukasten** (freie Hand des Agenten): eine Sammlung benannter Grundmuster (etwa Fächer, Ring, Spirale, Welle, Gitter, gezielte Salve, Blume), die sich kombinieren lassen und deren Werte (Anzahl, Tempo, Drehung, Lücke, Takt) je Gegner, Rare-Gegner, Elite und Boss gesetzt werden. Muster und Werte stehen in einer Liste, damit jeder Auftrag sie benennen kann.
- **Ein Grundgeschoss für alle** (Vorbild die dunklen Geschosse des Drachen und die rot-blauen Kugeln der Hexe): vorerst schießen alle damit; Abwandlungen vor allem über die Farbe der Familie. Form ~~von Codex~~ **seit 10.12.2026 von Claude** (Nutzer: „kein codex, für diesen auftrag machst du das“, [[DECISIONS]]). Dazu ein gemeinsamer Ton für Geschosse. **Gewählt am 10.12.2026 (Nutzer, Konzeptbild):** die „Perle“, etwa 13 px: heller Kern, Farbring der Familie, dunkler Rand, der Kern atmet; sie dreht sich nicht. **Choreografie (Nutzer 10.12.):** Mischung nach Rang; das Fußvolk schießt kurze Salven und Fächer mit Pausen, Eliten und Rare-Gegner die großen Muster.
- **Rare-Gegner** ~~arbeiten vor allem mit Geschossen, Salven und Mustern~~ (seit 25.12.2026: der Angriff ihrer Art, größer und mehrfach). Über ihnen steht kein „R“.
- **Entschieden mit dem Plan (Nutzer 09.12.2026, Empfehlungen des Agenten):** (1) ~~Geschosse treffen einen kleinen Kern in der Körpermitte~~ seit 25.12.2026 den Trefferkreis unter ihren Füßen (Abschnitt 2, [[Leitbild]] G4). (2) Eigene Effekte werden leiser, wenn viele Geschosse fliegen (G5). (3) Nahkampf: die Hiebe von Samurai und Held zerschneiden feindliche Geschosse in ihrem Bogen. (4) Gegnergeschosse sind nie grau oder weiß, damit man sie nicht mit eigenen Hits verwechselt (Abschnitt 8 „Farben haben Bedeutung“). (5) **Schutzzeit nach einem Geschosstreffer (Agent 10.12.2026, erster ungetesteter Wert, [[DECISIONS]]):** Nach einem Treffer durch ein Geschoss fliegen weitere Geschosse 0,5 s durch den Helden hindurch. Gilt für alle Geschosse, auch die Salven der Bosse. Sonst kosten drei gleichzeitige Treffer eines dichten Musters mit der Untergrenze von 10 % schon 30 % Leben. Das Gegenstück zur Grenze der Berührungen (12,5 % je halbe Sekunde). Gilt seit 25.12.2026 auch für alle Angriffe der Horde.
- **Schaden der Gegner (Nutzer 09.12.2026, Spieltest: man konnte in der Horde stehen bleiben):** fester Wert mit prozentualer Untergrenze (der höhere zählt, nach Rüstung und Schadensminderung, vor Schilden), damit mehr Leben ihn nicht wirkungslos macht. Untergrenzen: normaler Treffer 7 % des Lebens, Geschoss 10 %, schwerer Schlag oder Sprung einer Elite 25 %, Einzelschlag eines Bosses 20 % (`hurt_config`); normale Gegner zusammen ~~höchstens 12,5 % je halbe Sekunde~~ seit 17.12.2026 höchstens 30 % je halbe Sekunde (K70), also etwa 60 % je Sekunde im Gedränge. Umgesetzt 09.12. (Paket A; Untergrenze statt Summe: [[DECISIONS]] 09.12. abends).

### Minibosse
- **Zeitplan (seit 28.11.):** Minute 5, 15 und 25, in allen Leveln ([[Boss-Design]] H).
- **Rolle:** eigene Identität, eigene Angriffe und eine fordernde Mechanik; kein größerer Elitegegner. Minibosse bereiten auf spätere Bossmechaniken vor und sind nicht automatisch schwächer als Hauptbosse.
- **IMPLEMENTED (28.11.):** drei Minibosse mit je eigenem Angriffssatz ([[Godot-Fassung|Bosse]]): Waldwächter (Zonen lesen), Runenwächter (Sturmlauf: Bahn verlassen oder überspringen, danach Angriffsfenster), Dornenhüter (Dornenfolge und Dornenkäfig: erst innen, dann raus). Die beiden späteren haben eine zweite Phase.
- **PLANNED:** eigene Grafik je Miniboss mit Blickrichtungen ([[Assets & Pipeline]]); heute drei aus dem Golem abgeleitete Modelle. Warnungen sind seit 30.11. Vorzeichen der Attacke (Funken, Schatten, Risse, Sammeln am Boss), keine Markerflächen mehr.
- **Größe:** deutlich größer als normale Gegner.
- **Angriff:** ein eigener automatischer Grundangriff plus Spezialangriffe.
- **Ist:** Sie nutzen teils noch die Gegnerstreifen aus ArtPack 0.1 (64×64, ohne Blickrichtungen). Das ist ein Stilbruch; siehe [[Roadmap & Vertical Slice]].

### Zielwahl (Nutzerauftrag 01.12.2026)
- Auto-Hits, automatische Fähigkeiten und Begleiter wählen einen Boss in ihrer Reichweite vor jedem näheren normalen Gegner (Hauptbosse, Minibosse, beide Zwillingshexen, nicht ihre Diener). Vorher kam man in voller Horde nicht an den Boss heran, Fernkämpfer schossen in die Horde.

### Hauptbosse (Prinzipien; Details in [[Boss-Design]])
- **Fähigkeiten:**
  - genau neun je Hauptboss;
  - Freischaltung 3/6/9 nach Begegnung (erster, zweiter, dritter Hauptboss des Levels; seit 28.11.);
  - früh freigeschaltete Fähigkeiten dürfen später komplexere Varianten bekommen.
- **Rotationen:** lernbare Abfolgen, keine Zufallsfolgen. Jeder Boss hat eine eigene spielerische Identität.
- **Körper als Kommunikation (Soll, Auftrag 25.11.):**
  - Große Bosse haben artikulierte Körper.
  - Der Angriff ist im Körper sichtbar: Ausholen, Gewichtsverlagerung, das Körperteil, das trifft.
  - Die Hitbox folgt dem sichtbaren Körperteil (z. B. der Schweifspitze).
- **Größe:**
  - Hauptbosse dominieren das Feld.
  - Besonders große Bosse dürfen etwa ein Viertel der sichtbaren Fläche einnehmen (Auftrag 22.11.).
- **Präsenz:** Der Spieler darf den Boss nicht dauerhaft aus dem Bild ziehen.
  - Aufholattacken haben Vorrang vor dem Teleport.
  - Der Teleport ist nur ein Notfall.

## 8. Visuelle Hierarchie und Lesbarkeit

Rangfolge, was bei Konflikten sichtbar bleiben muss (1 = höchste):

1. **Spielerfigur und ihr Bodenkreis/Schatten:** immer erkennbar, auch unter Effekten.
2. **Tödliche Bossmechaniken:** aktive Gefahrenflächen, Strahlen, Einschläge.
3. **Angekündigte Gefahren:** ~~Warnumrisse, Countdown-Rand~~ Vorzeichen der Attacken (seit 27.11., 5.0), nächste Gefahr.
4. **Angriffsvorbereitung von Gegnern:** Ausholen, Aufladen, Augenleuchten.
5. **Gegnerprojektile.**
6. **Gegner:** Silhouetten, Lebensleisten nur bei Bedarf (seit 09.12.2026, Nutzer: Hat ein Gegner einmal Schaden genommen, bleibt seine Leiste dauerhaft stehen).
7. **Eigene Fähigkeiten:** Kern und Einschlag.
8. **Sekundäre Partikel**, Nachglühen, eigene Lichter.
9. **Umgebung und Hintergrund.**

**Regeln:**
- **Zeichenreihenfolge folgt der Rangfolge.** Gegnerwarnungen und Bossgefahren liegen über den eigenen Effekten.
  - Ist: `ObjectController/Draw_73` zeichnet Zauber vor den Bossgefahren. Bossgefahren liegen also schon darüber.
  - Ist seit 27.11.: Aktive Bossgefahren werden nach allen Ankündigungen gezeichnet (`bv2_hazards_draw(2)` nach `telegraph_flush`), Rang 2 liegt also über Rang 3.
  - Ist seit 07.12.: Holt ein Gegner zum schweren Schlag aus, zeichnen sich die schweren Hiebe der Samurai mit 45 % Deckkraft; sein Rand liegt über allen eigenen Effekten und ist vom ersten Moment an deutlich.
- **Verdeckte Spielerfigur (Nutzer 20. und 21.12.2026, Godot):** Wo eine nähere Figur oder eine Wand die Spielerfigur verdeckt, erscheint sie als heller Schattenriss mit einer Linie um ihn (Rang 1; Fassung „Schattenriss“ vom Nutzer gewählt). Gegnerprojektile und Effekte liegen darüber (Rang 5 bleibt lesbar); wo sie ohnehin zu sehen ist, wird nichts zusätzlich gezeichnet. Ist: [[Godot-Fassung]].
- **Eigene Bodeneffekte** bleiben halbtransparent und unter einer Deckkraft-Obergrenze (Richtwerte in [[Fähigkeiten, VFX & Audio]]). Sie benutzen nie die Formsprache gegnerischer Warnungen.
- **Offen seit 03.12. (Nutzer):** Eigene und feindliche Effekte sind so nicht klar genug zu unterscheiden (Wirbel des Klingenwirbels gegen die des Drachen); gewünscht sind einheitlichere Bossattacken mit eigener Farbe je Boss und eigenständige Spielereffekte. Der Agent zeigt drei Farbkonzepte als Bild, der Nutzer wählt; bis dahin gilt:
- **Farben haben Bedeutung.** Elementfarben gelten für Freund und Feind. Unterschieden werden beide durch die Formsprache (~~Umriss plus Rand-Countdown = Gefahr~~ seit 27.11.: Vorzeichen in der Trefferform = Gefahr) und die Intensität, nicht nur durch die Farbe.
- **Endgame-Effekte** dürfen beeindrucken, aber sichere Flächen bleiben erkennbar.
  - **Vorschlag:** Bei aktiven Bossgefahren werden eigene Effekte automatisch gedämpft (Deckkraft, Partikelzahl).
- **Ist-Mangel:** Die Darstellung ist derzeit horizontal um 33 % gestreckt. Kreise erscheinen als Ellipsen, und Entfernungen in x und y wirken verschieden.
  - Das verfälscht die Einschätzung von Abständen und sicheren Flächen.
  - Behebung: R1 in [[Technische Architektur]].
- **Benutzbares und Kamera (Nutzer 19.12.2026, K76, Soll):** Alles, was man benutzen kann (Truhe, Arena, Wellenkreis, Fundort, Elementkugel, Ausrüstung am Boden, Weg nach unten), trägt dieselbe Kennzeichnung: leichtes Leuchten, beim Näherkommen Name und Aktion („öffnen“, „hineintreten“, „aufnehmen“) auf dunkler Plakette. Einen Pfeil am Bildrand bekommen nur aktuelle Ziele (offener Weg nach unten, Bosstor). Die Kamera bleibt fest auf der Figur, ohne Vorausschau in Lauf- oder Blickrichtung (Nutzer 19.12.2026); nur das Bildschirmwackeln (Abschnitt 9) und ein Ausblick in Ruhe ([[Visuelles Leitbild & Animation]] 4.3a) verschieben sie. **Auch bei Bossen (Nutzer 25.12.2026: „das muss wieder weg“):** Die Kamera richtet sich nie auf einen Boss und fährt bei seinem Auftritt nicht zurück; sonst sieht man nicht, was von der anderen Seite kommt und wohin man laufen kann. Sollte sie je weiter weg stehen, dann mit der Heldin in der Mitte. Filme vom Chor und vom Drachen per Klick abgenommen (Nutzer 25.12.2026, „Passt so“; gilt für das Gezeigte); Ausblicke an Wahrzeichen ohne Kampf bleiben (derselbe Klick).

### Eigene Angriffe und Trefferfläche des Spielers (Nutzerauftrag 29.11.2026)
- Eigene Auto-Hits zeigen ihre Animation und ihren Effekt, aber keine Warnsektoren und keine gefüllten Flächen. ~~Der Schwung ist eine dünne Klingenspur, die Druckwelle lose Striche.~~ **Seit 30.11. (Nutzer):** Jeder Angriff bekommt ein aufgesetztes Schlag-Sprite (Slash) an der Stelle, die er trifft, sodass man sieht, wo er hingeht, ohne Gefahrenmarkierung. Die Grafik liefert der Nutzer mit Codex; bis dahin bleibt die Klingenspur.
- Die Trefferfläche des Spielers am Boden ist eine dünne, durchgehende Linie um die Füße, ohne Punkte, Leuchten oder Partikel. Der Anteil, den ein Schild noch deckt, liegt als Farbe auf derselben Linie.
- Gegnerische Warnungen bleiben, klar und sparsam.

## 9. Trefferrückmeldung

- **Treffer sind spürbar:** Trefferreaktion des Gegners, Einschlagseffekt, Ton, Schadenszahlen.
- **Vorschlag für physische Treffer:**
  - kurzer Trefferstopp (Hitstop) von 1–3 Frames nur für Gegner und Effekt, nie für die Spielersteuerung (einzige Ausnahme seit 19.12.2026: der Kurzstopp unten). Ist seit 26.11.: 2 Frames, nur das Gegnerbild bei physischen Grundwaffen-Treffern, Spielwerte unverändert ([[Godot-Fassung|Gegner & Spawns]]);
  - ~~kleiner Rückstoß;~~ **Kein Rückstoß (Nutzer 07.12.2026, alle Klassen):** „nichts darf die Gegner zurückwerfen“. Getroffene Gegner taumeln auf der Stelle. Schieben oder Ziehen dürfen nur Fähigkeiten, deren Text es ausdrücklich sagt (etwa Gegenpol, Hüter, Kampfschrei, Fels, Dornenwall, die Sog-Reaktion, die Entladung mit Sog);
  - **Taumeln nur bei schweren Treffern (Nutzer 08.12.2026, die Horde war zu harmlos):** Es taumeln nur Gegner, die ein Ladungshieb oder das Finale (bis 25.12.2026 der Combo-Hit 3, 6, 9), ein schwerer Hieb der Samurai oder eine Entladung trifft. Normale Treffer, Zauber, ihre Ticks und Reaktionsfelder halten Gegner nicht mehr an; Fähigkeiten, deren Text Betäuben oder Einfrieren nennt, bleiben. Eliten taumeln durch Treffer nie (ersetzt „Eliten halb so lang“ unten). Ausnahme ist das perfekte Ausweichen vor einem schweren Schlag: Es öffnet auch Eliten und Wächter, weil es eine Belohnung für die Rolle ist und keine Reaktion auf einen Treffer. Grund: Ein taumelnder Gegner läuft nicht und berührt nicht; vorher taumelte fast jeder Gegner fast immer.
  - Materialklang (Knochen, Rüstung, Fleisch, Stein).
- **Schwere Hiebe (Nutzer 06./07.12.2026, zuerst die Samurai, [[Klassen]] 3):** Gewicht durch Zeit statt durch Wegstoßen: langes Ausholen mit gehaltener Pose, ein sehr kurzer Schlag, Nachschwingen. Beim ersten Kontakt stehen Schlag, Band und getroffene Gegner 4–8 Frames still (Abschlüsse länger), die Gegner zittern stärker und taumeln 0,3–0,6 s auf der Stelle (~~Eliten halb so lang~~ seit 08.12. Eliten gar nicht, Bosse nur das Zittern). Ein Aufprallton je Schnitt, nicht je getroffenem Gegner. Erste Werte des Agenten.
- **Spielgefühl nach modernem Standard (Nutzer 19.12.2026, K76, Soll):**
  - **Trefferpause** für alle Klassen: auch Krits und schwere Treffer von Zaubern frieren das Bild des getroffenen Gegners kurz ein; Spielwerte und Position bleiben. Schwer ist ein Zaubertreffer ab einem Viertel des Lebens des Gegners; Bosse bekommen keine Trefferpause, ihr Rhythmus bleibt (G1) (Festlegung 19.12.2026).
  - **Kurzstopp des ganzen Bildes** höchstens 60 ms, nur wenn eine Elite oder ein Boss fällt und bei einem schweren Treffer gegen den Spieler; nie bei normalen Kills. Eingaben in dieser Zeit gehen in den Eingabepuffer und nicht verloren.
  - **Bildschirmwackeln** als ein System mit Obergrenze, Einstellung „Bildschirmwackeln: Aus / Schwach / Normal“. Eigene Angriffe und Fähigkeiten wackeln nie (Nutzer 23.12.2026).
  - **Sichtbare Reaktion ohne Rückstoß:** Treffer lassen das Bild des Gegners kurz in Schlagrichtung zucken, ein Toter kippt in Schlagrichtung weg und blitzt auf. Die Position ändert sich nie (Regel vom 07.12. bleibt).
  - **Töne:** Krit, Kill und Elite-Kill klingen verschieden, schnelles Aufsammeln steigt leicht in der Tonhöhe; nur echte Aufnahmen (K63).
  - **Treffer am Spieler:** ein roter Bogen am Bildrand zeigt die Richtung des Treffers; bei wenig Leben pulsiert der Bildrand rot, dazu ein Herzschlag, wenn es eine passende Aufnahme gibt.
  - **Schadenszahlen** in der Schrift der Oberfläche (K75): Krits größer und bernsteinfarben, Elementschaden in der Farbe des Elements, in der Horde zusammengefasst; Einstellung „Schadenszahlen: Alle / Zusammengefasst / Aus“. **Gegnerleisten** schmal, dunkel gerahmt, mit goldener Spur des gerade verlorenen Lebens.
  - **Heilzahlen (Nutzer 20.12.2026, K78):** Jede Heilung des Spielers zeigt eine grüne Zahl über der Figur, ob aus einer Fähigkeit (Gnadenwoge), einem Talent (Kriegeratem) oder der Ausrüstung. Kurz aufeinander folgende Heilungen werden zu einer Zahl zusammengefasst; die Einstellung der Schadenszahlen gilt mit.
  - **Buffs und Debuffs (Nutzer 20.12.2026, K78, wie in WoW):** oben rechts eine Reihe Symbole für alles, was gerade auf den Spieler wirkt: zeitlich begrenzte mit ablaufender Zeit und Stapelzahl, dauerhafte aus Talenten und Ausrüstung (z. B. Kriegeratem) ohne Uhr; darunter Debuffs rot umrandet (Brennen, Verlangsamung, Markierungen eines Bosses). In der Pause erklärt ein Hinweis jedes Symbol.
    - **Aussehen (Wahl des Nutzers 20.12.2026, Fassung A „Reihe wie in WoW“):** Quadrate links neben der Minimap; die ablaufende Zeit dunkelt das Symbol im Uhrzeigersinn ab, die Restzeit steht darunter, Stapel in der Ecke; dauerhafte grau gerahmt dahinter; Debuffs rot in einer eigenen zweiten Reihe. Vorlagen: `FirstGame_ArtPack/ui/konzepte_k78_2026-12-20/buffs_A_*.png`.
    - **Was als dauerhaft erscheint (Claude 20.12.2026):** getragene passive Fähigkeiten, gelernte mittlere Talentknoten (Verhalten wie Kriegeratem, keine reinen Wertknoten), die Summe der Regeneration und die Heilkraft der Ausrüstung. Feste Zuschläge auf Werte bleiben auf der Statusseite, sonst wäre die Leiste voll und sagte nichts.
    - **Hinweis in der Pause:** Das Pausemenü deckt das ganze Bild, deshalb stehen die Symbole dort auf der Statusseite unter dem Helden („Wirkt auf dich“); der Zeiger auf einem Symbol zeigt Name, Wirkung und Quelle.
- **Der Spieler** bekommt beim eigenen Treffer klares rotes Feedback. Ist: Trefferblitz und HUD. **Soll seit 09.12.2026 (Nutzer):** Die Figur blinkt rot, so lange wie ihre Unverwundbarkeit oder länger, dazu ein eigener Trefferton.

## 10. Weltverlauf eines Levels (Dynamic World Progression, Nutzerauftrag 27.11.2026)
Ein Level erzählt seinen Verlauf über die Welt: erst frei, dann gelenkt, am Ende der Bosskampf an einem Ort. Prototyp ist Level 1 (Wald); seit 05.12. läuft derselbe Verlauf in den 3D-Leveln mit festem Bossort (seit 06.12.: Tempel als Level 2, Versunkener Tempel als Level 3).

**DESIGN (Soll, gilt für jedes Level, das den Weltverlauf bekommt)**
- **Phase A, offene Welt:** freie Bewegung in alle Richtungen, keine vorgegebene Richtung, Gegner erscheinen unabhängig von der Position des Spielers.
- **Phase B, Übergang als Zone** (Wald: ab Minute 25, sofort; Nutzerauftrag 29.11.): Die Umgebung schließt sich wie eine Zone und treibt in etwa einer Minute zu einem Ziel (Wald: Tempelruine). Was hinter dem Spieler liegt, wächst zu, sobald es aus dem Bild ist. Ein Hinweis mit Restzeit und Entfernung sowie ein Pfeil am Bildrand (seit 19.12.2026, K76; vorher an der Figur) zeigen jederzeit, wohin es geht. Der Weg wird relativ zu Position und Laufrichtung des Spielers gelegt, nie zu einer festen Weltkoordinate.
- **Bossort:** Das Bossereignis wird zu seiner Zeit freigeschaltet (Wald: Minute 30). Der Kampf beginnt erst, wenn der Spieler den Ort betritt; es gibt keinen erzwungenen Sprint auf eine Spielminute. Nach dem Endboss endet das Level.
- **Ziel ist der Übergang ins nächste Level (Nutzer 06.12.2026):** Phase B führt zu dem Ort, an dem das nächste Level beginnt: im Wald zum Tor des Tempels (Bossplatz ist die Lichtung davor), im Tempel zum Abstieg in den versunkenen Tempel. Der Tempelhof gehört nicht mehr zum Wald, er ist Teil von Level 2. Offen: wie der Übergang nach dem Endboss gezeigt wird (Tor öffnet sich, Abstieg wird frei).
- **Der Zugang zum Bossplatz wechselt je Lauf (Nutzer 06.12.2026):** „Das soll nicht immer gleich sein. Also das soll man von oben rein, mal von unten, mal von links, rechts, je nachdem was man sieht, das soll random sein. Dementsprechend müssen auch die Eingänge anders sein. Das gilt für jedes Level und jedes Mal, wenn das passiert. Also wenn ich in die neue Zone übergehe ab Minute 25.“
  - Jeder Bossplatz der 3D-Level hat Zugänge auf allen Seiten, die verschieden aussehen. Bis Minute 25 sind alle offen.
  - Ab Minute 25 bleibt genau einer offen. Das Spiel würfelt aus dem Seed des Laufs erst die Seite, dann den Zugang dieser Seite. Hinweis und Pfeil führen dorthin.
  - Die anderen Zugänge verschließt das Spiel, sobald sie außerhalb des Bildes sind (Fairness unten: Sichtbares wird nie umgeschrieben). Wer bei 25:00 an einem anderen Zugang steht, kommt dort noch hinein.
  - Ersetzt „der Weg führt zum nächstgelegenen Tor“ (der 2D-Wald mit seinem je Lauf gebauten Hof ist seit 09.12. entfernt).
- **Fairness** (ergänzt 6):
  - Sichtbare Bereiche werden nie umgeschrieben: Neue Hindernisse entstehen nur außerhalb des Bildes.
  - Keine unsichtbaren Schadensquellen, keine Schadenszone ohne Vorwarnung unter dem Spieler, kein Sofort-Tod, kein verschwindender Boden.
  - Es gibt immer einen erreichbaren sicheren Weg nach vorn; eine Sackgasse ohne Ausweg ist ein Fehler.
  - **Die Zone selbst ist nichts zum Ausweichen** (Nutzerauftrag 29.11., ersetzt die Dornenausbrüche): Im Nebel zehrt nach kurzer Schonfrist ein gleichmäßiger Verlust am Leben. Keine Einzelangriffe, nichts zu lesen.
  - **Der Nebel kommt von außen (Nutzerauftrag 01.12.2026 nach dem eigenen Spielen; vorher lag er sofort überall außerhalb eines Tals am Weg):** Er rückt Schicht für Schicht vom Rand des Walds zum Tempel vor und erreicht den Hof in etwa einer Minute; wer zum Tempel läuft, bleibt vor ihm. Die Bäume schließen dagegen viel schneller (etwa 20 s), immer außerhalb des Bildes.
- **Bewegungsdruck:** Die Welt treibt vorwärts und nervt nicht. Druck entsteht aus Wegeführung und Zone, ergänzend aus Gegnern.
- **Aufbau zum Endboss:** Der Miniboss vor dem Endboss wartet am Bossort und erscheint, wenn der Spieler ankommt; danach hält die Horde den Hof bis zum Endboss (Nutzerentscheidung 29.11.). **Seit 20.12.2026 (Nutzer, K79):** Bei den großen Bossen (Minute 10, 20 und 30) verschwindet die Horde mit dem Bossbeginn und kommt erst danach wieder ([[Boss-Design]] E5); bei Minibossen läuft sie weiter.

**IMPLEMENTED (Ist seit 27.11., seit 09.12. nur die 3D-Level, `scripts/world_progression`; Dateien und Funktionen in [[Godot-Fassung|Level & Welten]])**
- **Beginn (seit 29.11.):** Bei 25:00 schließt sich das Level sofort. Läuft dann noch ein Bosskampf, wird er zuerst beendet. Der Miniboss der Minute 25 erscheint erst im Bossplatz.
- **Nebel (seit 01.12.):** ein Kreis um den Bossplatz, der vom fernsten Rand des Levels Schicht für Schicht (128 px je Schritt) bis vor den Platz schrumpft; der letzte Schritt fällt auf 55 s. Nach 1,2 s darin kostet er alle 0,5 s 3 % des maximalen Lebens.
- **Endboss und Ende:** Ab Minute 30 erwacht der Endboss im Bossplatz, sobald kein Miniboss mehr lebt, und bleibt dort. 10 s nach seinem Tod folgt der Abschluss-Bildschirm des Levels.
- **Testmodus:** „Run ab Minute X“ hat einen Direktstart „Waldwandel“ (Start 24:50).
- **Entfallen mit dem 2D-Wald (Nutzer 09.12.):** Tal und Dickicht, die außerhalb des Bildes Zellen sperrten, der je Lauf gebaute Tempelhof mit Siegel, Feuerschalen am Weg und die Schleier des Nebels auf dem Boden (Ist bis 09.12. in der Git-Historie).
- **3D-Level mit festem Bossort (seit 05.12., `dwp_prepare_fixed`; Stand 06.12.):** Der Bossplatz des Grundrisses ist der Bossort von Anfang an: im Versunkenen Tempel (Level 3) der trockene Saal mit vier Toren, im Tempel (Level 2) die Halle des Abstiegs mit fünf Toren. Nichts wird gebaut, kein Dickicht wächst. Ab 25:00 schließt der Nebel vom Rand zum Bossplatz, und das Spiel würfelt den Zugang dieses Laufs (Regel oben): Die übrigen Tore schließen, sobald sie außerhalb des Bildes liegen; Meldung, Pfeil, Entfernung und Karte führen um den Bossplatz herum zum offenen Tor. Miniboss und Endboss erscheinen im Bossplatz, danach „Tempel bezwungen“ bzw. „Versunkener Tempel bezwungen“. Geprüft in der Suite `world` (Fälle `temple`, `shrine`, `shrineway`).

**TESTED (Suite `world`; seit 09.12. nur 3D: Run ab Minute 24, stehen, Zickzack, Gedränge, dazu je Level Wald, Tempel, Burg, Versunkener Tempel, Hydra)**
- In jedem Bild geprüft: jeder Treffer ist ein Nebel-Tick nach der Schonfrist, keiner größer als ein Tick. Die Fälle der 3D-Level prüfen Zugang, Schließen außerhalb des Bildes, Weg hinein ohne Schaden, Miniboss, Endboss und Level-Ende.
- Nicht automatisch geprüft: Spielgefühl und Tempo des Übergangs.

**PLANNED (nicht umgesetzt)**
- Abschnittsweise Weltgenerierung für eine sehr große oder endlose Welt; der Wald bleibt ein fester Raum von 4.096 px.
- Gegnerdruck als zusätzliche Lenkung; eigene Klänge und eigene Grafik für Übergang und Nebel (jetzt vorhandene Klänge, gezeichnete Schleier).

### Tempel ab Minute 5 und Gegnerdruck am Tempel (Nutzerauftrag 29.11.2026)
- **Tempel früh:** Der Hof wird in Minute 5 außerhalb der Sicht gebaut, hat Tore auf allen vier Seiten, steht auf Karte und Minimap und kann erkundet werden. Ab 25:00 führt der Weg zum nächstgelegenen Tor.
- **Kein Dauernachschub am Tempel:** Während der Wald sich schließt und im Hof kommen Gegner in begrenzten Wellen. Eine Welle folgt erst, wenn das Feld auf ein Drittel der Obergrenze ausgedünnt ist und mindestens 6 s vergangen sind. Gegner außerhalb der Sicht über der Obergrenze verschwinden ohne Beute.
- **Obergrenzen** als Anteil der normalen Gegnerzahl: 50 % im schließenden Wald, 40 % im Hof, 25 %, solange Wächter oder Endboss leben.
- **Weg zum Boss frei:** Solange ein Boss lebt, erscheint kein Gegner näher als 220 px an der Linie zwischen Spieler und Boss.
- **Gemessen (Welt-Suite):** alter Nachschub 131 Gegner im Hof, mit der Regel höchstens 33.
- **Erweiterbar:** `population_encounter()` ist die eine Stelle, an der ein Level oder Akt seine Regel liefert.
