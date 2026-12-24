---
tags: [design, vfx, technikbuch, farben]
updated: 2026-12-24
---
# Techniken & Farben (Technikbuch, K46)

*Seit 24.12.2026 (Nutzer): Codex zeichnet nichts mehr, Claude gestaltet und baut alles (`AGENTS.md` „Wer gestaltet“). Wo dieses Buch Codex nennt, ist das Geschichte der GameMaker-Vorlage.*

*Seit 20.12.2026 (Plan K81): Die Grundtechniken und Bausteine gelten nur für die GameMaker-Fassung. Für Godot gelten daraus die Farben der Elemente weiter; die Regeln der Effekte stehen in [[Fähigkeiten, VFX & Audio]] 3 „Wucht ohne Fülle“.*

Nachschlagewerk für alle Effekte (Nutzer 04.12.2026): Grundtechniken, Bausteine und Farben auf einen Blick, dazu die Zuordnung „Attacke → Techniken“. Beschreibt der Nutzer eine Attacke mit diesen Namen, ist eindeutig, was gemeint ist. Die Regeln dahinter stehen in [[Visuelles Leitbild & Animation]] Abschnitt 8 (Ebenen, Tiefe, Licht, Zeitablauf, Rangmuster, Lesbarkeit); das Lieferformat für Codex steht in `FirstGame_ArtPack/vfx/AUFTRAG_CODEX_STILREGELWERK_2026-12.md`. Die Namen gelten auch im Code und im Glossar im Spiel (K43).

**Bilder:** Aufnahmen aus dem Spiel vom 04.12.2026 (`record_scene.py techbook` und `techboss`). Sie zeigen den **heutigen Stand, nicht das Ziel**. Zusätzlich seit 04.12.: Graustufen-Referenzbögen von Codex mit Rangblöcken 1/6/9, drei Ebenen und Animationen. Diese Grafikquellen sind technisch aufbereitet, noch nicht im Spiel und nicht künstlerisch abgenommen. Liefervertrag und Grenzen: [Grafikpaket](../../FirstGame_ArtPack/vfx/stil_2026-12/README.md).

**Bewertung „heute“** (Agent nach Kanon, keine Freigabe des Nutzers): **gut** = bleibt, **brauchbar** = lesbar, aber flach, **überarbeiten** = verstößt gegen Abschnitt 8, **fehlt** = im Spiel nicht zu sehen.

## 1. So beschreibst du eine Attacke
- **Formel:** Attacke = Grundtechnik(en) + Bausteine + Rang. Element und Seite (eigen oder feindlich) bestimmen die Farbe von selbst (Abschnitt 4).
- **Beispiel:** „Feuerball: Flug mit Schweif, Einschlag mit Kernblitz, Krater und Funkenkranz; Rang 6 zusätzlich Glutwind und Brockenwurf; Rang 9 Haki-Kranz.“
- **Kurzform genügt:** „Frostlanze wie Flug gerade, Einschlag klein mit Kristallsprung“. Was fehlt, ergänzt der Agent nach dem Rangmuster (8.7).
- **Überarbeiten** heißt: Der Agent wählt für eine schwache Attacke die passenden Techniken aus diesem Buch und setzt sie neu zusammen. Was gut ist, bleibt. Neu gezeichnet wird nichts; Formen kommen von Codex (AGENTS „Arbeitsteilung mit Codex“).
- **Das macht das Spiel selbst, nicht der Bogen:** Höhenschatten, Bogenflug, Licht, Färbung, Zeitablauf (Abschnitt 3, letzte Tabelle).

### 3D-Rezepte für die 120 Spielerfähigkeiten (Nutzer 15.12.2026, K68)
- Ein Rezept verbindet mehrere wiederverwendbare Körper aus Blender mit Bewegung, Größe, Zeit und dem Farbverlauf des Elements. Es ordnet die Teile den Ebenen Ferne, Kern und Nähe und den Phasen Sammeln, Auslösen, Wirkung und Nachklang zu. Trefferort und Zeiten liefert die Fähigkeit selbst.
- Eine gemeinsame Shader-Familie bewegt kachelbare Graustufenmuster, löst die Oberfläche auf und betont Kanten. So werden aus denselben Körpern eine Flammenkrone, aufklappende Eisblätter oder ein verzweigter Lichtbogen. Eigene Bildfolgen und eigene Shader je Fähigkeit entfallen.
- Partikel, Licht und Nachbearbeitung des Spiels unterstützen den Treffermoment. Die Regeln in [[Visuelles Leitbild & Animation]] 8 gelten auch beim Zusammentreffen mehrerer Fähigkeiten.

### Wahlränge und Fusionen (18.12.2026)
Die Form zeigt auf Rang 3 einen hellen Kern oder laufende Querstreifen, auf Rang 6 zwei Adern oder wandernde Winkel, auf Rang 9 Doppelpulse oder kristalline Lichtpunkte. Die drei Entscheidungen bleiben zusammen sichtbar. Bei Fusionen wird die Spur des Partnerelements von Stufe 1 bis 9 breiter. Die Wahlränge bestimmen Richtung, weiche oder gestufte Bewegung und doppelte oder geteilte Spur. Das Muster bleibt innerhalb der vorhandenen Oberfläche. → [[Formen & Elemente]], [[Zauber & Passiva]]

## 2. Grundtechniken
Jede Grundtechnik hat drei Ebenen (**Ferne** hinten, **Kern**, **Nähe** vorn; 8.3), Tiefe (8.4) und drei Stufen: **Stufe 1** kompakt, **Stufe 6** groß mit einem zusätzlichen Bestandteil, ~~**Stufe 9** wie 6 plus Haki-Kranz (8.7).~~ *Seit 05.12.2026 (Nutzer: Haki komplett raus) zeigt Rang 9 die Stufe 6; die Stufe-9-Zeilen der Bögen und der Haki-Kranz bleiben ungenutzt im ArtPack (Haki-Blitze als Idee für Boss-Attacken).* Die Größe folgt immer der Trefferfläche. Die Angaben „9 dazu Haki-Kranz“ unten sind damit historisch.

### 2.1 Flug
- **Was:** ein Geschoss mit Kern und Schweif; gerade oder im Bogen (Scheitel, Fall). Das Leuchten bleibt eng um den Kern, kein großer Hof (Nutzer 04.12.).
- **Ebenen:** Ferne Rauch und Glutwind hinter dem Geschoss · Kern das Geschoss · Nähe Funken, die abreißen.
- **Phasen:** Abwurf mit kurzem Mündungsblitz → Flug → Übergang in den Einschlag.
- **Stufen:** 1 kompakt, kurzer Schweif · 6 größer, langer Schweif und Glutwind · 9 dazu Haki-Kranz.
- **Bausteine:** Schweif, Glutwind, Rauch, Funkenkranz (Abwurf). **Spiel:** Höhenschatten, Bogenflug.
- **Heute:** Feuerball **im Prinzip gut** (Nutzer 04.12.; seit 04.12. kleineres Leuchten: Halo ×0,7, Bodenlicht 85 statt 125); Void-Kugeln des Drachen **brauchbar** (lesbar, flacher Ring mit dunklem Kern); Void-Salven **brauchbar** (Kegel mit Mündungsfächer). Seit 04.12. (K46 Rest) fliegt der Bogen von Codex: Frostlanze (Eis, Stufe nach Rang) **brauchbar** (lesbar, klein; die Seelenernte ist seit 13.12. gelöscht); ~~jedes feindliche Geschoss als Flug in seinem Element, Stufe 1 (Zwillinge Feuer und Eis, Spucke des Behemoth Gift, Wurfkugel des Waldwächters im Bogen, Void-Kugeln des Drachen) **brauchbar**; Schüsse der Minibosse ohne eigene Art fliegen arkan wie bisher.~~ **Seit 10.12.2026** fliegt jedes feindliche Geschoss als „Perle“ des Kugelhagels in der Farbe seiner Familie ([[Kampf & Begegnungen]] 7 „Ein Grundgeschoss für alle“); die Wurfkugel des Waldwächters fliegt weiter im Bogen (eine Gefahr am Boden, kein Geschoss).
- **Referenz von Codex (04.12.):** [Bögen, Zeilen und Ansatz](../../FirstGame_ArtPack/vfx/stil_2026-12/techniken/flug/README.md); seit 04.12. eingebaut (Spalten 2–4 als Schleife, gedreht in Flugrichtung), keine persönliche Freigabe.

![Flug: Frostlanze Rang 6, heute|480](Bilder/Techniken/tech_flug_frostlanze.webp) ![Flug feindlich: Doppelte Salve der Zwillinge, heute|480](Bilder/Techniken/tech_flug_zwillinge.webp)

![Codex-Referenz flug, Stufen 1/6/9|720](../../FirstGame_ArtPack/vfx/stil_2026-12/techniken/flug/flug_kontakt.png)

![Flug: Feuerball, heute|480](Bilder/Techniken/tech_flug_feuerball.webp) ![Flug feindlich: Void-Kugeln, heute|480](Bilder/Techniken/tech_flug_voidkugeln.webp)
![Flug feindlich: Void-Salven, heute|480](Bilder/Techniken/tech_flug_voidsalven.webp)

### 2.2 Einschlag
- **Was:** der Moment des Treffers: Kernblitz, Funkenkranz, Krater, Staubkranz, Brocken, Nachglühen; klein, mittel, groß. Kompakt innerhalb der Trefferfläche und bewegt (wachsen, drehen, zerfallen); keine flache Farbscheibe darunter (Nutzer 04.12.).
- **Ebenen:** Ferne Krater, Bodenmal, Rauch · Kern Kernblitz und Feuerball der Explosion · Nähe Funken, Brocken, Splitter.
- **Phasen:** Kernblitz (zwei Bilder weiß, im Bild des Schadens) → Ausbreitung → Nachglühen und Rauch.
- **Stufen:** 1 klein (Kernblitz, Funkenkranz) · 6 groß, dazu Krater, Brockenwurf, Druckwelle · 9 dazu Haki-Kranz.
- **Bausteine:** Kernblitz, Funkenkranz, Krater, Staubkranz, Brockenwurf, Druckwelle, Rauch, Nachglühen.
- **Heute:** Feuerball seit 04.12. mit dem Einschlag von Codex (Stufe nach Rang 1/6/9, nie vergrößert: eine größere Trefferfläche bekommt mehrere Stücke in Originalgröße, eigene seit 04.12., feindliche seit 06.12.; beginnt im Bild des Schadens), **brauchbar**: kompakt und bewegt, Rang 9 aber kaum von Rang 6 zu unterscheiden (Haki-Kranz als eigener Baustein noch nicht eingebaut). Meteor und Magmaeruption des Drachen tragen denselben Einschlag feindlich. Bodeneinschlag des Drachen seit 06.12. als Gruppe von vier Stücken in Originalgröße statt doppelt vergrößert: feinere Pixel, aber kleiner und halb hinter dem Drachen; der Staubkranz liegt als ein Stück am Ursprung, während die Welle schon weiter ist, und die Stücke zeigen dasselbe Bild: **überarbeiten** ([[Bugs & Ideen]]). Die Explosion steht etwa 14 Bilder nach dem Schaden ([[Bugs & Ideen]]). Seit 04.12. (K46 Rest): Bodeneinschlag und Bebenschritt (seit 13.12. gelöscht) mit dem Staubkranz von Codex, Rang 9 mit Haki-Kranz; jeder kurze Kreisschlag aller Bosse zeigt den Einschlag in seinem Element (Hauptbosse Stufe 6, Minibosse und Eliten Stufe 1, höchstens sechs je Angriffsbild): Wurzeln und Stampfer des Behemoth (Erde), Pilzexplosion (Gift), Meteor- und Eisregen der Zwillinge (mit Fall), Dornen des Dornenhüters (Erde), Blitz des Runenwächters **brauchbar**. Seit 06.12. zeigen eigene Explosionen der höchsten Stufe statt des gemalten Burst-Sprites den Einschlag Stufe 1 als ein Stück (etwa 110 × 75 statt 155 × 175 Pixel): Pixelgröße einheitlich, Deckung der Trefferfläche nicht bewertet.
- **Referenz von Codex (04.12.):** [Bögen, Zeilen und Ansatz](../../FirstGame_ArtPack/vfx/stil_2026-12/techniken/einschlag/README.md); seit 04.12. **im Spiel** (`scripts/technique_fx`, [[Licht, Wetter & Effekte]]); keine persönliche Freigabe.

![Codex-Referenz einschlag, Stufen 1/6/9|720](../../FirstGame_ArtPack/vfx/stil_2026-12/techniken/einschlag/einschlag_kontakt.png)

![Einschlag: Feuerball Rang 1, heute|480](Bilder/Techniken/tech_einschlag_feuerball_r1.webp) ![Einschlag: Feuerball Rang 6, heute|480](Bilder/Techniken/tech_einschlag_feuerball_r6.webp)
![Einschlag mit Staubkranz: Bodeneinschlag des Drachen, heute|480](Bilder/Techniken/tech_einschlag_staubkranz.webp) ![Einschlag Erde, Stufe 1: Dornen des Dornenhüters, heute|480](Bilder/Techniken/tech_einschlag_dornenhueter.webp)

### 2.3 Strahl
- **Was:** Anfang (Mündung), Mitte (nahtlos kachelbar), Ende (Aufprall). **Spiralstränge** laufen um den Kern: der hintere Teil liegt in der Ferne, der vordere in der Nähe; so entsteht Tiefe. Darunter eine Bodenspur.
- **Ebenen:** Ferne hinterer Spiralstrang, Bodenspur, Hitzeflimmern · Kern das Band mit weißem Kern · Nähe vorderer Spiralstrang, Funken am Ende.
- **Phasen:** Ansetzen (Element sammelt sich in der Mündung) → Strahl → Ausklingen mit Nachglühen der Bodenspur.
- **Stufen:** 1 schmal mit einem Spiralstrang · 6 breit, zwei Stränge, Bodenspur und Einschlag am Ende · 9 dazu Haki-Kranz an der Mündung.
- **Variante gefächert:** mehrere Strahlen im Kegel (Feuerbogen).
- **Bausteine:** Spiralstrang, Bodenmal, Hitzeflimmern, Funkenkranz, Nachglühen.
- **Heute:** Feuerstrahl des Drachen **gut** laut Nutzer (04.12., Farbtafel); nach Abschnitt 8 noch flach (dünnes Band mit weißem Kern, keine Spiralstränge, keine Bodenspur; der überstrahlte Kopf am Ende war der allgemeine Zündblitz jedes der drei Durchgänge, seit 04.12. ein weicher Lichtpuls vor dem Maul); Feuerbogen **überarbeiten** (Kegel voller gleicher Flammenhütchen, flach).
- **Referenz von Codex (04.12.):** [Bögen, Zeilen und Ansatz](../../FirstGame_ArtPack/vfx/stil_2026-12/techniken/strahl/README.md); Grafikquelle, kein Einbau und keine persönliche Freigabe.

![Codex-Referenz strahl, Stufen 1/6/9|720](../../FirstGame_ArtPack/vfx/stil_2026-12/techniken/strahl/strahl_kontakt.png)

![Strahl: Feuerstrahl des Drachen, heute|480](Bilder/Techniken/tech_strahl_feuerstrahl.webp) ![Strahl, spät: Zündung des dritten Durchgangs, heute|480](Bilder/Techniken/tech_strahl_feuerstrahl_spaet.webp)
![Strahl gefächert: Feuerbogen, heute|480](Bilder/Techniken/tech_strahl_feuerbogen.webp)

### 2.4 Fall
- **Was:** etwas fällt von oben (Stern, Meteor, Lichtsäule) und kommt mit einem Einschlag an.
- **Ebenen:** Ferne Lichtsäule oder Rauchspur über dem Ziel · Kern der fallende Körper · Nähe Funken beim Aufprall.
- **Phasen:** Vorlauf (Licht am Boden wird heller) → Fall mit Schweif → Einschlag.
- **Stufen:** 1 ein Körper, kleiner Einschlag · 6 Lichtsäule als Vorlauf, großer Einschlag mit Krater · 9 dazu Haki-Kranz.
- **Bausteine:** Lichtsäule, Schweif, Krater, Staubkranz, Brockenwurf. **Spiel:** Höhenschatten (wächst beim Fallen).
- **Heute:** Sternenfall seit 04.12. mit dem Fall von Codex, der 0,15 s vor jedem Treffer beginnt, **brauchbar** (sichtbar, aber klein im Bild). Meteoritenregen des Drachen **brauchbar**: Einschlag von Codex im Moment des Schadens; der fallende Körper fehlt noch (nur Vorzeichen am Boden).
- **Referenz von Codex (04.12.):** [Bögen, Zeilen und Ansatz](../../FirstGame_ArtPack/vfx/stil_2026-12/techniken/fall/README.md); seit 04.12. **im Spiel** (`scripts/technique_fx`, [[Licht, Wetter & Effekte]]); keine persönliche Freigabe.

![Codex-Referenz fall, Stufen 1/6/9|720](../../FirstGame_ArtPack/vfx/stil_2026-12/techniken/fall/fall_kontakt.png)

![Fall: Sternenfall, heute|480](Bilder/Techniken/tech_fall_sternenfall.webp) ![Fall: Meteoritenregen des Drachen, heute|480](Bilder/Techniken/tech_fall_meteoritenregen.webp)

### 2.5 Fläche
- **Was:** ein Bodenfeld; Mitte und Rand getrennt (das Spiel setzt Flächen aus Teilen zusammen), dazu aufsteigende Teilchen.
- **Ebenen:** Ferne Bodenmal und Rand · Kern die Mitte (Lava, Eis, Gift) · Nähe aufsteigende Teilchen, Blasen, Glut.
- **Phasen:** Aufbau vom Rand nach innen (feindlich: Element sammelt sich in der Trefferform) → Dauer als Schleife → Erlöschen.
- **Stufen:** 1 Feld mit wenigen Teilchen · 6 dazu Rand mit Teilchen und Hitzeflimmern · 9 dazu Haki-Kranz am Rand.
- **Bausteine:** Bodenmal, Hitzeflimmern, Rauch, Nachglühen, Glutwind.
- **Heute:** Magmaeruption des Drachen seit 04.12. **brauchbar**: Einschlag und Wirbel von Codex statt der Säulen aus Spirallinien; die Fläche selbst (Bodenmal, Hitzeflimmern) ist noch die alte. Seit 04.12. (K46 Rest) zeigen die bleibenden Flächen der übrigen Bosse den Bogen von Codex als Schleife (1–8 Stellen nach Flächeninhalt, dunkler Grund): Säurepfützen, Giftatem und Pilzexplosion des Behemoth (Gift), Sumpfstampfer (Erde), Zonenflut und Froststoß der Zwillinge (Feuer, Eis) **brauchbar** (lesbar, Gift liest sich als Kristalle statt als Pfütze; Bodenmal fehlt). Blitzflächen, Ringe und Linien behalten ihr Bild.
- **Referenz von Codex (04.12.):** [Bögen, Zeilen und Ansatz](../../FirstGame_ArtPack/vfx/stil_2026-12/techniken/flaeche/README.md); seit 04.12. eingebaut (bleibende Flächen der Bosse), keine persönliche Freigabe.

![Fläche Gift: Säurepfützen des Behemoth, heute|480](Bilder/Techniken/tech_flaeche_saeurepfuetzen.webp) ![Fläche Feuer und Eis: Zonenflut der Zwillinge, heute|480](Bilder/Techniken/tech_flaeche_zonenflut.webp)

![Codex-Referenz flaeche, Stufen 1/6/9|720](../../FirstGame_ArtPack/vfx/stil_2026-12/techniken/flaeche/flaeche_kontakt.png)

![Fläche: Magmaeruption des Drachen, heute|480](Bilder/Techniken/tech_flaeche_magmaeruption.webp)

### 2.6 Welle/Ring
- **Was:** eine Front oder ein Ring, der sich ausbreitet (Nova, Bodenwelle); der hintere Bogen ist kleiner und dunkler (Tiefe). Bodenwelle: ein Kamm aus Brocken oder Kristallen bricht aus dem Boden und läuft nach außen, wie beim Bodeneinschlag des Drachen; die Frostnova ist diese Welle in Eis (Nutzer 04.12.). Keine flache Scheibe, die wie eine Warnung aussieht.
- **Ebenen:** Ferne hinterer Bogen, Staub · Kern die Front · Nähe vorderer Bogen, Splitter oder Funken.
- **Phasen:** Kernblitz in der Mitte → Ausbreitung → Zerfall in Teilchen.
- **Stufen:** 1 ein Ring · 6 zweiter Ring, Splitter oder Staubkranz · 9 dazu Haki-Kranz.
- **Bausteine:** Druckwelle, Staubkranz, Kristallsprung, Splitter, Funkenkranz.
- **Heute (seit 04.12., zweite Lieferung im Spiel):** Frostnova als **Bodenwelle in Eis** von Codex: Kristallkämme brechen in zwei Ringen (0,55 und 0,9 des Trefferradius) aus dem Boden, der innere auf dem Treffer, der äußere 0,1 s später; Rang 6 die größere Stufe, Rang 9 mit einem Haki-Kranz; brauchbar, auf Rang 6/9 sehr dicht (Urteil des Nutzers steht aus). Gletscher als Kristallkämme im Kreis, Riss aus Erdkämmen (bis 13.12. der Bebenschritt, seither nur noch der Ausbruch des Bollwerks), brauchbar. Feuerringe des Drachen, Feuer-Eis-Ring der Zwillinge (links Feuer, rechts Eis) und Giftring der Sumpfbrut mit dem **Ringband** auf der Innenkante, fern vor nah, hinten dunkler; das Band ist eine Seitenansicht und blendet aus, wo der Ring zum Betrachter läuft, dort zeigen die Flammen am Boden den Ring: brauchbar an den Bögen oben und unten, an den Seiten Lücke (Grenze der Seitenansicht). Nova-Ring als ein Stück in Originalgröße bei der Eis-Nova der Zwillinge, Erdung und Letzter Funke (Notwehr), brauchbar. Die beiden Ring-Novas der Zwillinge tragen seit 06.12. statt des vergrößerten Nova-Rings das Ringband auf ihrem echten Ring (Doppel-Nova links Feuer, rechts Eis): **überarbeiten** (Kartenstufen zwischen den Scheiben, die vordere Hälfte ragt in die sichere Mitte; die Risse zwischen den Scheiben sind seit 06.12. behoben, auch an den Feuerringen). Sumpfwelle als **wandernde Front** (Seitenansicht dreimal quer zur Bahn, Schlamm eine Stufe dunkler), brauchbar.
- **Referenz von Codex (04.12.):** [Bögen, Zeilen und Ansatz](../../FirstGame_ArtPack/vfx/stil_2026-12/techniken/welle_ring/README.md); Grafikquelle, kein Einbau und keine persönliche Freigabe.

![Codex-Referenz welle_ring, Stufen 1/6/9|720](../../FirstGame_ArtPack/vfx/stil_2026-12/techniken/welle_ring/welle_ring_kontakt.png)

![Ring: Frostnova, heute|480](Bilder/Techniken/tech_ring_frostnova.webp) ![Ring feindlich: Feuerringe des Drachen, heute|480](Bilder/Techniken/tech_ring_feuerringe.webp)
![Welle: Flügelsturm des Drachen, heute|480](Bilder/Techniken/tech_welle_fluegelsturm.webp)

- **Zweite Grafiklieferung (Codex, 04.12.; seit 04.12. im Spiel, Claude):** [Ringband](../../FirstGame_ArtPack/vfx/stil_2026-12/techniken/ring_band/README.md) (räumlich und zeitlich schleifbares Bandstück für wechselnde Radien), [Bodenwelle](../../FirstGame_ArtPack/vfx/stil_2026-12/techniken/welle_boden/README.md) (Stein-/Kristallkämme), [Nova-Ring](../../FirstGame_ArtPack/vfx/stil_2026-12/techniken/ring_nova/README.md) (ausbreitende Bodenellipse) und [Wandernde Front](../../FirstGame_ArtPack/vfx/stil_2026-12/techniken/welle_front/README.md) (seitlich/oben/unten, nur seitlich gespiegelt). Sie ersetzen für diese Verwendungen den ersten Entwurf `welle_ring`. Die Front für den **Flügelsturm** ist nicht eingebaut: der Flügelsturm sind einzelne Windgeschosse, keine Front (Widerspruch, [[Bugs & Ideen]]).

![Bodenwelle: Riss von Bebenschritt, heute|480](Bilder/Techniken/tech_welle_bebenschritt_riss.webp) ![Ringband: Feuer-Eis-Ring der Zwillinge, heute|480](Bilder/Techniken/tech_ring_zwillinge.webp)

![Nova-Ring: Duale Nova der Zwillinge, heute|480](Bilder/Techniken/tech_nova_duale.webp) ![Front: Sumpfwelle, heute|480](Bilder/Techniken/tech_front_sumpfwelle.webp)

### 2.7 Wirbel (Variante Sog)
- **Was:** Tornado oder Strudel mit Höhe, stehend oder wandernd; **Sog**: Teilchen spiralen nach innen.
- **Ebenen:** Ferne hintere Hälfte der Windungen, Staub am Fuß · Kern der Trichter · Nähe vordere Windungen, mitgerissene Teilchen.
- **Phasen:** Aufbau von unten → Drehen als Schleife → Auflösen nach oben.
- **Stufen:** 1 kleiner Wirbel · 6 hoch, mit Teilchen, die hineingezogen oder herausgeschleudert werden · 9 dazu Haki-Kranz.
- **Bausteine:** Spiralstrang, Staubkranz, Glutwind, Rauch.
- **Heute:** Feuerwirbel des Drachen seit 04.12. **brauchbar**: der Wirbel von Codex (Ferne hinter, Kern und Nähe vor dem Drachen) statt der Drahtfeder; Gravitationsbrunnen (Sog) **gut** (Nutzer 04.12.).
- **Referenz von Codex (04.12.):** [Bögen, Zeilen und Ansatz](../../FirstGame_ArtPack/vfx/stil_2026-12/techniken/wirbel/README.md); seit 04.12. **im Spiel** (`scripts/technique_fx`, [[Licht, Wetter & Effekte]]); keine persönliche Freigabe.

![Codex-Referenz wirbel, Stufen 1/6/9|720](../../FirstGame_ArtPack/vfx/stil_2026-12/techniken/wirbel/wirbel_kontakt.png)

![Wirbel: Feuerwirbel des Drachen, heute|480](Bilder/Techniken/tech_wirbel_feuerwirbel.webp) ![Sog: Gravitationsbrunnen, heute|480](Bilder/Techniken/tech_sog_gravitationsbrunnen.webp)

### 2.8 Kette
- **Was:** eine dehnbare Verbindung zwischen zwei Punkten: Verästelung, Band oder Ranke. Sie beginnt bei der Quelle (Held, Begleiter, Boss); ein Blitz von oben nur, wenn oben eine Quelle steht (Wolke, Säule, Himmelsschlag) (Nutzer 04.12.).
- **Ebenen:** Ferne Nachleuchten des Pfads · Kern der Zickzack-Kern · Nähe kurze Zweige und Funken an den Enden.
- **Phasen:** Sprung (ein bis zwei Bilder) → Zittern → Nachleuchten.
- **Stufen:** 1 dünne Verästelung · 6 dazu ein Einschlag an jedem Ziel · 9 dazu Haki-Kranz.
- **Bausteine:** Verästelung, Kernblitz, Funkenkranz, Nachglühen.
- **Heute:** Kettenblitz Rang 1 **okay** (Nutzer 04.12.); seit 04.12. kommt der Blitz vom Helden, kein Blitz mehr von oben (Blitze aus dem Himmel nur bei Wolke, Säule oder Himmelsschlag). Rang 6 seit 04.12. **gedämpft** (Bild 0,4-fach, Licht halb; Nutzer: „weniger leuchten“), die Form bleibt eine helle Wolke und wartet auf die Verästelung von Codex. Seit 04.12. (K46 Rest) knistert an jedem Ziel von Rang 6 und 9 der Bogen `kette` (Stufe nach Rang) **brauchbar**; Rang 9 legt den Haki-Kranz an jedes Ziel, bei sieben nahen Zielen ein dichtes schwarzes Geäst für 0,4 s (stark, aber laut).
- **Referenz von Codex (04.12.):** [Bögen, Zeilen und Ansatz](../../FirstGame_ArtPack/vfx/stil_2026-12/techniken/kette/README.md); seit 04.12. an jedem Ziel eingebaut, keine persönliche Freigabe.

![Codex-Referenz kette, Stufen 1/6/9|720](../../FirstGame_ArtPack/vfx/stil_2026-12/techniken/kette/kette_kontakt.png)

![Kette: Kettenblitz Rang 1, heute|480](Bilder/Techniken/tech_kette_kettenblitz_r1.webp) ![Kette mit Einschlag: Kettenblitz Rang 6, heute|480](Bilder/Techniken/tech_kette_kettenblitz_r6.webp)

### 2.9 Aura/Schild
- **Spielerschilde (Nutzer 15.12.2026).** Zwei leichte, oben und unten offene Lichtkanten halten die Mitte frei. Sie skalieren mit der Figur und lassen neben Kopf, Körper und Füßen Luft. Flammenschild gibt die visuelle Zurückhaltung vor.
- **Material.** Glut, Kristallsplitter, Funken oder Steinpartikel bewegen sich an den Seiten. Vollflächige Schildbilder und geschlossene Halbkreise über der Figur entfallen.
- **Phasen:** Aufbau → Halten (Schleife, ruhig) → Treffer auf die Hülle → Brechen.
- **Ladung.** Helligkeit und einzelne Akzente zeigen Ladung und Treffer. Auch auf hohem Rang bleibt die Figur frei.
- **Bausteine:** Splitter, Kristallsprung, Nachglühen, Kernblitz (Treffer).
- [Frühere Schildbögen vom 04.12.](../../FirstGame_ArtPack/vfx/stil_2026-12/techniken/aura_schild/README.md) bleiben als Quelle für den Bruch erhalten.

![Codex-Referenz aura_schild, Stufen 1/6/9|720](../../FirstGame_ArtPack/vfx/stil_2026-12/techniken/aura_schild/aura_schild_kontakt.png)

- **Körperaura (Nutzer, zweite Lieferung 04.12.):** Eliten erhalten eine ruhige körpernahe Schleife, Ferne hinter und Nähe vor der Figur, keine Schutzhülle. [Grafikquelle aufrecht/niedrig](../../FirstGame_ArtPack/vfx/stil_2026-12/techniken/aura_koerper/README.md) seit 04.12. **im Spiel** (`elite_aura_draw`): niedrig für die Schlange, sonst aufrecht, Farbe der ersten Eigenschaft (Frost Eis, Schild Stahl, Schnell Blitz, Rufer Arkan, Wächter Erde), Stufe 6 bei zwei Eigenschaften; eingebaut, neben dem goldenen Elite-Umriss schwer zu trennen (nicht bewertet). `aura_schild` bleibt dem Schild vorbehalten.

### 2.10 Schlagbogen
- **Was:** der Nahkampfbogen mit Spur, Kern und Funken. Zurückhaltend: Waffe und Pose bleiben durch den Bogen hindurch lesbar (Nutzer 04.12.).
- **Ebenen:** Ferne Spur und Staub · Kern der Bogen · Nähe Funken am Treffpunkt.
- **Phasen:** Ausholen (Pose) → Bogen im Bild des Schadens → Ausklingen der Spur.
- **Stufen:** Bei Auto-Hits folgt die Stufe den Talentknoten (Hits 1–3, 4–6, 7–9), bei Fähigkeiten dem Rang; 6 dazu Funkenkranz oder Druckwelle, 9 dazu Haki-Kranz.
- **Bausteine:** Funkenkranz, Druckwelle, Kernblitz, Staubkranz.
- **Heute (seit 10.12., K52):** Die Auto-Hits, Entladungen und der Ring der Makellos-Entladung von Held, Arkanistin und Waldläufer sind Bänder in der Technik der Samurai-Hiebe, schmal (5–10 px), Stahl oder die Rampe des Elements ([[Fähigkeiten, VFX & Audio]] „Auto-Hits aller Klassen schlicht“). Die Tafeln von Codex (`FirstGame_ArtPack/vfx/attacken_2026-12/`) sind aus dem Spiel entfernt; die Quellen bleiben.

![Schlagbogen: Held mit Blitz, seit 04.12. zurückhaltend|480](Bilder/Techniken/tech_schlagbogen_held_a.webp)

- **Referenz von Codex (04.12.):** [Bögen, Zeilen und Ansatz](../../FirstGame_ArtPack/vfx/stil_2026-12/techniken/schlagbogen/README.md); Grafikquelle, kein Einbau und keine persönliche Freigabe.

![Codex-Referenz schlagbogen, Stufen 1/6/9|720](../../FirstGame_ArtPack/vfx/stil_2026-12/techniken/schlagbogen/schlagbogen_kontakt.png)

- **Zweite Grafiklieferung (Codex, 04.12.):** [Kleine Schlagbögen](../../FirstGame_ArtPack/vfx/stil_2026-12/techniken/schlagbogen_klein/README.md) seit 04.12. **im Spiel**: Skelettkrieger (Stufe 1) und -wache (Stufe 6, weiter mit Bodenschlag) in Stahl feindlich, Geweihbogen beim Treffer des Hirschgeists; brauchbar. [Klingenwirbel](../../FirstGame_ArtPack/vfx/stil_2026-12/techniken/klingenwirbel/README.md) **nicht eingebaut**: Codex zeichnet zwei bzw. vier Klingen als festen Kreis, die Fähigkeit trifft mit drei Klingen auf 42/62/90 px und schleudert sie bis 230 px (Widerspruch, [[Bugs & Ideen]]). Die eingebauten Hit-Bögen unter `vfx/attacken_2026-12/` bleiben unverändert.

![Schlagbogen klein: Skelette, Körperaura der Eliten, heute|480](Bilder/Techniken/tech_schlag_skelette.webp)

### 2.11 Beschwörung
- **Was:** Erscheinen und Vergehen von Begleitern und Klonen.
- **Ebenen:** Ferne Bodenmal · Kern Lichtsäule oder Formwerdung · Nähe Funken, Blätter, Sternstaub.
- **Phasen:** Ruf (Bodenmal) → Erscheinen → Dasein (Figur) → Vergehen in Teilchen.
- **Stufen:** 1 kleine Lichtsäule · 6 dazu Funkenkranz und Rauch · 9 dazu Haki-Kranz.
- **Bausteine:** Lichtsäule, Bodenmal, Funkenkranz, Rauch, Nachglühen.
- **Heute:** seit 04.12. die Figuren von Codex in acht Richtungen (Stehen, Laufen, Angriff): Hirschgeist, Lichtfee, Moosgolem und die Begleiter der Entladungen (Eisgolem, Frostwolf, Phönix, Sturmadler, Falke), **brauchbar**; die Lichtfee bleibt klein. Seit 04.12. (K46 Rest) erscheinen alle Begleiter mit dem Bogen `beschwoerung` und gehen mit `vergehen` (Hirschgeist, Lichtfee, Moosgolem nach Rang; Begleiter der Entladungen Stufe 1) **brauchbar**; Ritter und Klon haben noch keine Figur.
- **Referenz von Codex (04.12.):** [Bögen, Zeilen und Ansatz](../../FirstGame_ArtPack/vfx/stil_2026-12/techniken/beschwoerung/README.md); seit 04.12. eingebaut (Erscheinen und Vergehen), keine persönliche Freigabe.

![Beschwörung: Erscheinen der Begleiter, heute|480](Bilder/Techniken/tech_beschwoerung_erscheinen.webp)

![Codex-Referenz beschwoerung, Stufen 1/6/9|720](../../FirstGame_ArtPack/vfx/stil_2026-12/techniken/beschwoerung/beschwoerung_kontakt.png)

![Aura und Beschwörung: Splitterschild, Hirschgeist, Lichtfee, heute|480](Bilder/Techniken/tech_aura_beschwoerung.webp) ![Beschwörung: Begleiter der Entladungen und Sturmtotem, Stand 04.12. (das Sturmtotem ist seit 13.12. gelöscht)|480](Bilder/Techniken/tech_beschwoerung_begleiter.webp)

- **Eisgeist für Seelenfrost (zweite Lieferung, 04.12.):** [Neutrale Figur](../../FirstGame_ArtPack/vfx/stil_2026-12/formen/eisgeist/README.md) mit acht Richtungen und Stehen/Laufen/Angriff/Treffer/Tod; seit 04.12. **im Spiel** statt des Rechtecks, 1:1 (84 px wie die Samurai) über die Eis-Rampe mit dunklem Fuß; im Bild klein und blass, weil die Begleiter der Reaktionen mit der Rangdeckkraft gezeichnet werden (nicht bewertet).

![Form: Eisgeist (Seelenfrost), heute|480](Bilder/Techniken/tech_form_eisgeist.webp)

## 3. Bausteine
Wiederverwendbare Teile, die in mehreren Grundtechniken vorkommen. Codex zeichnet sie einmal in Graustufen; das Spiel färbt sie je Element und Seite.

**Codex-Lieferung 04.12.:** [18 Bausteine mit Einzelverträgen und Prompts](../../FirstGame_ArtPack/vfx/stil_2026-12/README.md), jeweils acht Zeitbilder. Einzelbausteine belegen ihre semantisch passende Ebene, die anderen Ebenen-Dateien sind transparent; Grundtechniken enthalten drei unterschiedliche Zeichnungen. [Neun farbige Formen](../../FirstGame_ArtPack/vfx/stil_2026-12/uebersicht_formen.png) mit acht Richtungen und fünf Zuständen liegen unter `formen/`; Sturmtotem mit separatem Graustufen-Leuchtkopf. Seit 04.12. im Spiel: die Grundtechniken Einschlag, Fall, Aura (mit Bruch), Wirbel, der Baustein Lichtsäule und alle neun Formen (`tests/tools/vfx/import_techniques.py`); die übrigen Bögen warten auf ihren Einbau.

![Codex-Bausteine, Grafikquellen|720](../../FirstGame_ArtPack/vfx/stil_2026-12/uebersicht_bausteine.png)

| Baustein | Was | Gebraucht in | Heute im Spiel |
|---|---|---|---|
| Schweif | Spur aus abklingenden Pixeln hinter einem Geschoss | Flug, Fall | Glutschweif des Feuerballs |
| Kernblitz | zwei Bilder weißer Kern im Bild des Schadens | Einschlag, Kette, Aura (Treffer), Schlagbogen | jeder Einschlag |
| Funkenkranz | radiale Funken mit Speed-Lines | Einschlag, Flug (Abwurf), Strahl (Ende), Kette | Feuerball-Einschlag |
| Krater | Bodenmal mit dunklem Rand und hellem Grund, verblasst | Einschlag, Fall | Überkopfschlag des Helden (Hit 3) |
| Staubkranz | Ring aus Staub, der sich ausbreitet und sinkt | Einschlag, Fall, Welle, Wirbel | Bodeneinschlag des Drachen, Bebenschritt, Erdschläge der Bosse (Bogen von Codex, seit 04.12.) |
| Brockenwurf | Erdbrocken springen hoch und fallen mit Schatten | Einschlag (Stufe 6), Fall | Erdwelle des Drachen |
| Splitter | Scherben, die wegfliegen und liegen bleiben | Einschlag, Welle, Aura (Bruch) | Splitter der Frostnova |
| Druckwelle | heller, kurzer Verzerrungsring ohne dunklen Saum | Einschlag, Welle, Schlagbogen | Entladung der Ladung |
| Hitzeflimmern | Pixelversatz über heißen Flächen (als Maske) | Strahl, Fläche | Glutbett des Drachen |
| Glutwind | Strom wehender Teilchen, der mit der Bewegung zieht | Flug (Stufe 6), Fläche, Wirbel | Feueratem des Drachen |
| Spiralstrang | Strang, der sich um einen Kern windet (hinten und vorn getrennt) | Strahl, Wirbel | fehlt (Feuerstrahl ohne Stränge) |
| Lichtsäule | senkrechter Lichtstrahl mit Kern | Fall, Beschwörung | Sonnenurteil (Bogen von Codex, seit 04.12.) |
| Bodenmal | Brand-, Frost- oder Giftmal, das verblasst | Einschlag, Strahl, Fläche, Beschwörung | Glutfeld |
| Verästelung | Zickzack-Kern mit kurzen Zweigen | Kette | Kettenblitz (dünn, überarbeiten) |
| Kristallsprung | Kristalle brechen starr auf und kippen | Welle, Aura | Frostnova (Scheibe, überarbeiten) |
| Rauch | dunkler, langsamer Dunst, der aufsteigt und vergeht | Einschlag, Flug, Wirbel, Beschwörung | kein eigener Baustein |
| Nachglühen | glimmender Rest, der langsam erlischt | Einschlag, Strahl, Fläche, Kette | kein eigener Baustein |
| Haki-Kranz | dunkle Blitzbögen mit weißem Kern | Stufe 9 jeder Technik | seit 04.12. über jeder eigenen Technik auf Rang 9 (Bogen von Codex, eigene Rampe, am Anker der Technik ausgerichtet) |

![Lichtsäule: Sonnenurteil, heute|480](Bilder/Techniken/tech_lichtsaeule_sonnenurteil.webp) ![Haki-Kranz: Feuerball Rang 9, heute|480](Bilder/Techniken/tech_haki_feuerball_r9.webp)
![Haki-Kranz: Sternenfall Rang 9, heute|480](Bilder/Techniken/tech_haki_sternenfall_r9.webp) ![Einschlag mit Staubkranz: Bebenschritt, heute|480](Bilder/Techniken/tech_einschlag_bebenschritt.webp)

**Macht das Spiel selbst (Claude, kein Bogen):**

| Technik | Was | Wo |
|---|---|---|
| Höhenschatten | weicher Schatten am Boden unter allem, was fliegt oder fällt | Flug, Fall, Brockenwurf |
| Bogenflug | Wurf mit Scheitel und Fall statt geradem Gleiten | Flug im Bogen, Lob des Waldwächters |
| Licht | weiches Licht mit Obergrenze, kein Stapeln (8.5) | alle |
| Färbung | Rampe je Element und Seite aus der zentralen Tabelle (Abschnitt 4) | alle |
| Zeitablauf | Kernblitz im Bild des Schadens, Ton synchron (8.6) | alle |

**Vorschlag (nicht entschieden):** Baustein **Nachbild** (Abbild der Figur, das zurückbleibt und verblasst) für Geisterschritt, Blitzschritt und den Phasenstoß der Samurai. Er fehlt in der Liste des Auftrags; ob er hinzukommt, entscheidet der Nutzer.

## 4. Farben
Alle Farben kommen aus einer Tabelle (`scripts/style_colors`, [[Licht, Wetter & Effekte]]); kein Effekt setzt eigene Werte (8.2). Jede Farbe ist eine **Rampe aus vier Tönen: Kern · Licht · Körper · Schatten**. Codex zeichnet in Graustufen, die Helligkeit wählt den Ton der Rampe (Grenzen bei etwa 35 % und 70 %).

- **Eigen gegen feindlich:** Die Elementfarbe ist auf beiden Seiten gleich. Eigene Effekte ziehen den Lichtton zum eigenen Akzent (30 %), feindliche den Schatten zum feindlichen Akzent (55 %).
- **Fassung B „Sternlicht“** (Nutzer 04.12.2026); A und C sind entfallen (8.2).

![Farbrampen, eigen und feindlich|440](Bilder/Techniken/tech_farben.webp)

| Element | Kern | Licht | Körper | Schatten |
|---|---|---|---|---|
| Feuer | `#FFF6D8` | `#FFD36A` | `#FF8A2A` | `#B8341A` |
| Eis | `#F4FEFF` | `#BFF3FF` | `#5FC8F0` | `#2A6FB0` |
| Blitz | `#FFFFFF` | `#D8ECFF` | `#8EC3FF` | `#3E5FD8` |
| Arkan | `#FFF0FF` | `#E7B8FF` | `#B070FF` | `#5A2AA8` |
| Natur/Gift | `#F2FFD8` | `#B8F27A` | `#6CCB3A` | `#2E7A2A` |
| Licht (heilig) | `#FFFFF0` | `#FFF0B0` | `#FFD070` | `#B07A20` |
| Erde | `#FAE8BE` | `#D5AE65` | `#8C683E` | `#503C28` |
| Blut (nur die Geschosse der Waldwesen, seit 17.12.2026, K70: das Grün gefiel dem Nutzer nicht, Fassung A von drei) | `#FFE4E0` | `#FF8A84` | `#D8243A` | `#6E0A1E` |
| Stahl (ohne Element) | `#FFFFFF` | `#E6E9EE` | `#AEB6C2` | `#5E6672` |

| Seite | Akzent |
|---|---|
| eigen | Türkisweiß `#C8FFF6` |
| feindlich | Magenta `#FF2E9A` |

- **Die sieben Elemente** (`element_definitions`, `rx_spell_element`) auf den Rampen: Feuer, Eis, Blitz, Erde und Licht auf ihren eigenen, **Wind auf Natur/Gift** (grün), **Dunkelheit auf Arkan**. **Offen:** Wind teilt die grüne Rampe mit dem Gift der Bosse; ob Wind eine eigene (etwa weißgrün) bekommt, entscheidet der Nutzer.
- **Klassenfarben** nur für Oberfläche, Begleiter und Auren, nie für Attacken: Held Gold `#E8B84A`, Arkanistin Violett `#B07AFF`, Waldläufer Moosgrün `#8FD06A`, Samurai Indigo `#6C8CFF`.
- **Seltenheit** nur für Ausrüstung (`equipment_rarity_color`): Weiß `#E8ECF0` (gewöhnlich), Blau `#68A2FF` (magisch), Gelb `#F6D054` (selten), Orange `#FF8C2E` (legendär).

## 5. Attacke → Techniken
**Soll** ist die Zusammensetzung aus diesem Buch; **heute** ist die Bewertung der Aufnahmen vom 04.12. („nicht geprüft“ = noch nicht aufgenommen). Die Rangstufen folgen 2.x; Rang 9 zeigt seit 05.12. die Stufe 6 (Haki ist entfernt). **Maßstab (seit 05./06.12.):** Jeder Bogen wird 1 : 1 gezeichnet, größere Flächen bekommen mehrere Stücke, alles steht im Raum ([[Visuelles Leitbild & Animation]] 8.3, 8.4); was heute noch per Code gezeichnet ist, nennt [[Effekt-Bestand]].

**Zweite Lieferung (04.12.):** im Spiel, außer Klingenwirbel und der Front für den Flügelsturm (Widerspruch zur Trefferform, Entscheidung beim Nutzer). Der vorgeschlagene Klon/Nachbild ist nicht geliefert (die Glutspur gibt es seit 12.12. nicht mehr).

### 5.1 Aktive Fähigkeiten (12)
| Fähigkeit | Element | Soll | Heute |
|---|---|---|---|
| Feuerball | Feuer | Flug (Schweif) → Einschlag (Kernblitz, Funkenkranz, Krater); 6 Glutwind, Brockenwurf, durchdringend | Flug gut (Nutzer); Einschlag von Codex auf Rang 1/6/9 brauchbar (04.12.), Rang 9 mit Haki-Kranz |
| Kettenblitz | Blitz | Kette (Verästelung) vom Helden aus, Kernblitz an jedem Ziel; 6 Einschlag an jedem Ziel | Rang 1 okay (Nutzer), kein Blitz von oben (04.12.); Rang 6 gedämpft, Form wartet; Kette von Codex an jedem Ziel, Rang 9 mit Haki |
| Frostnova | Eis | Welle/Ring als Bodenwelle wie der Bodeneinschlag des Drachen (Nutzer 04.12.), mit Kristallsprung und Splittern; 6 zweite Welle | Bodenwelle Eis von Codex in zwei Ringen (04.12.), brauchbar, auf Rang 6/9 sehr dicht; Urteil steht aus |
| Sternenfall | Licht | Fall (Schweif, Lichtsäule als Vorlauf) → Einschlag; 6 Fall im ganzen Bild | Fall von Codex, brauchbar (klein); Rang 9 mit Haki-Kranz |
| Gravitationsbrunnen | Dunkelheit | Wirbel, Variante Sog (Spiralstrang); Ende Druckwelle | gut (Nutzer 04.12.) |
| Sonnenurteil | Licht | Fall als Lichtsäule → Einschlag (Kernblitz, Bodenmal) | Lichtsäule und Einschlag von Codex, brauchbar (Bodenmal fehlt) |
| Klingenwirbel | Wind | Aura (kreisende Klingen als Schlagbögen); Abschluss Flug | Quelle `klingenwirbel` nicht eingebaut (zwei/vier Klingen gegen drei im Spiel, Widerspruch); bisherige Zeichnung |
| Bebenschritt | Erde | Welle (Bodenriss) mit Brockenwurf und Staubkranz | Faust: Fall und Einschlag mit Staubkranz von Codex, brauchbar; Riss als Bodenwelle Erde von Codex (04.12.), brauchbar |
| Frostlanze | Eis | Flug gerade (Schweif) → Einschlag klein mit Kristallsprung | Flug von Codex, brauchbar (klein); Kristallsprung fehlt |

### 5.2 Passive Fähigkeiten (12)
| Fähigkeit | Soll | Heute |
|---|---|---|
| Erneuerung | Aura ruhig, Heilung als aufsteigende Teilchen | nicht geprüft |
| Splitterschild | Offene Eiskanten, Bruch mit Splittern | 3D-Kanten und Bruchbogen |
| Lebensschild | Offene Lichtkanten, Bruch mit Kernblitz | 3D-Kanten und Bruchbogen |
| Frosthauch | Aura mit Frostteilchen, Bodenmal Frost | nicht geprüft |
| Hirschgeist | Beschwörung, Figur; Angriff als Schlagbogen | Figur von Codex, Erscheinen mit Beschwörung, brauchbar; Geweihbogen beim Treffer (04.12.), nicht aufgenommen |
| Lichtfee | Beschwörung, Figur; Angriff als Flug | Figur von Codex, klein; Erscheinen mit Beschwörung |
| Geisterschritt | Nachbild (Vorschlag) bei perfektem Ausweichen | nicht geprüft |
| Dornenwall | Aura mit Dornen, Treffer als Splitter | nicht geprüft |
| Kriegeratem | Aura (Glutwind um die Figur) | nicht geprüft |
| Bollwerk | Offene Kanten mit Steinpartikeln | 3D-Kanten im Stillstand |
| Moosgolem | Beschwörung, Figur; Angriff als Einschlag mit Staubkranz | Figur von Codex, Erscheinen und Vergehen mit Beschwörung (04.12.), nicht aufgenommen |
| Notwehr | Welle/Ring (Druckwelle) beim Treffer | Letzter Funke mit dem Nova-Ring in Feuer (04.12.), brauchbar (klein) |

### 5.3 Reaktionen (15) und Fusion

**Grafikquellen von Codex, eingebaut 05.12. (technisch geprüft, keine Bewertung):** [Elementreaktionen, Kontaktübersicht und Einzelverträge](../../FirstGame_ArtPack/vfx/stil_2026-12/reaktionen/README.md). Alle zwölf beauftragten Gruppen, inklusive sieben Körper-Zündvarianten und Zusatzformen für Wolkenschlag, Eissplitter und Seelenflammensprung. Keine Rangblöcke und kein Haki; die folgende Ist-Tabelle wird durch Quellen allein nicht zum Laufzeitnachweis. Vorhandene Formen für Feuersturm, Gletscher, Erdung und Seelenfrost bleiben unverändert.

| Reaktion | Soll | Heute |
|---|---|---|
| Dampf | Fläche als Wolke (Rauch) | Dampf von Codex (05.12.), Materialrampe „steam“, alle Ebenen nehmen das Weltlicht; mit Gabe die größere Fassung |
| Überladung | Einschlag mittel (Kernblitz, Funkenkranz) am Gegner, Kette zu Nachbarn | Explosion von Codex (05.12.), Ferne und Kern Feuer, Nähe Blitz |
| Splitter | Einschlag mit Splittern, die als Flug weiterfliegen | Zerspringen am Körper und Eissplitter im Flug von Codex (05.12.), Eis, Nähe Blitz |
| Feuersturm | Wirbel wandernd (Glutwind) | nicht geprüft |
| Blizzard | Wirbel wandernd (Splitter, Rauch weiß) | Wirbel unverändert, Schneeband von Codex darum (05.12.), Eis; mit Gabe die größere Fassung |
| Gewitterwolke | Fläche oben (Rauch) mit Kette nach unten | Seit 20.12.2026 (K78) aus feinen Pixeln: lose Pixel in den Farben der Materialrampe „storm“ auf einem schwachen Hauch, 165 über dem Boden, ohne Schatten; der Schlag ist eine dünne Zackenlinie von der Wolke zum Ziel, nur er ist hell. Vorher Wolke und Blitze von Codex (05.12.) |
| Magma | Fläche (Bodenmal, Hitzeflimmern, Nachglühen) | Kruste von Codex (05.12.), Materialrampe „crust“ (dunkler Fels, glühende Adern), Ferne nimmt das Weltlicht; mit Gabe die größere Fassung |
| Gletscher | Welle/Ring aus Kristallsprung | Kristallkämme der Bodenwelle im Kreis (04.12.), brauchbar |
| Erdung | Welle/Ring (Druckwelle, Verästelung am Boden) | Nova-Ring in Blitz (04.12.), brauchbar |
| Sonnenfeuer | Aura (Licht) mit Heilteilchen | Seit 20.12.2026 (K78) aus feinen Pixeln: kurze Lichtstrahlen beim Ausbruch, danach steigende Glut am Körper; Heilfunken fliegen zum Helden. Vorher Sonnenflamme am Körper von Codex (05.12.) |
| Prisma | Strahl dünn, bricht sich als Kette zu drei Zielen | Kristallblitz von Codex am Ziel (05.12.), Eis, Nähe Licht; Strahlen bleiben die Kette (jetzt in Licht) |
| Richtspruch | Fall als Lichtsäule auf jedes markierte Ziel | Himmelsblitz von Codex je Ziel (05.12.), Ferne Blitz, Kern und Nähe Licht |
| Seelenbrand | Einschlag klein (schwarze Flammen) mit Kette zu Nachbarn | Seelenflamme am Körper und Sprung im Bogen von Codex (05.12.), Materialrampe „soulfire“, Nähe mit Feuerglanz |
| Seelenfrost | Beschwörung (Eisgeist aus dem Gefrorenen) | Eisgeist von Codex (04.12.), klein und blass, nicht bewertet |
| Leerenblitz | Kette mit Sog am Ziel | Leerenriss von Codex am Boden (05.12.), Materialrampe „void“, Nähe mit Blitzkanten |
- **Zündung seit 20.12.2026 (K78):** ein Ausbruch feiner Pixel im Element des Zustands statt des Zündbogens von Codex; Ablauf, Zeiten und Aufblitzen des Körpers unverändert. [[Fähigkeiten, VFX & Audio]] 3 „Feine Pixel statt Flächen“.
- **Regeln des Einbaus (05.12.):** Zündbogen in der Farbe des Zustands am Körper (Ferne hinter dem Körper), Trefferbild der Zündung nach 0,18 s; dort startet die Reaktionsform, Schaden, Ton und Licht kommen auf ihrem Trefferbild. Farben je Ebene: Ferne und Kern tragen das Material, die Nähe die Funken des zweiten Elements. Dunkle Massen (Sturmwolke, Leere, Seelenfeuer, Kruste, Dampf) nehmen Materialrampen (`style_material` in `scripts/style_colors`): dunkle Graustufen bleiben dunkel, nur Risse, Adern und Kanten leuchten; Elementrampen sind für Energie gedacht und machten aus ihnen flache helle Farbflächen. Materie nimmt das Weltlicht (vor dem Licht gezeichnet), Glühendes nicht. Der Zündbogen „Dunkel“ nimmt die Leere. Wind hat keine eigene Rampe in diesen Formen (Grün passt weder zu Schnee noch Wolke). Bodenformen sind flache Ellipsen mit dem Ansatz am Vorderrand (0,3 Radius unter der Mitte gezeichnet). Alles in einer Pixelgröße.
- **Nachtrag von Codex, eingebaut 05.12.** ([Übersicht](../../FirstGame_ArtPack/vfx/stil_2026-12/reaktionen/NACHTRAG.md)): Bosse und Minibosse zünden mit der großen Zündung (Ferne hinter dem Bosskörper). Eine größere Trefferfläche bekommt eine eigene, größere Zeichnung, nie eine skalierte. Formen mit zwei Kontaktpunkten (Wolkenblitz) werden gewählt, gespiegelt und um ihren Bodenpunkt gedreht.
- **Pixel-Effekte der 3D-Welt, eingebaut 05.12.** ([Übersicht](../../FirstGame_ArtPack/vfx/stil_2026-12/welt_level2/README.md), `scripts/w3_pixfx`, [[Welt 3D]]): Flammen in der Feuerrampe; Wasserringe mit der Materialrampe „water“ flach auf der Wasserfläche; Nebelbänke mit der Materialrampe „mist“ an der Zonenfront. Ringe und Nebel nehmen das Weltlicht.
- **Fusion:** die Techniken beider Fähigkeiten in einer Attacke, Farbe der ersten mit Funken der zweiten; Treffer zünden die Reaktion.

### 5.4 Auto-Hits der Klassen
| Klasse | Soll | Heute |
|---|---|---|
| Held (Morgenstern) | Schlagbogen je Hit, zurückhaltend, die Waffe bleibt sichtbar; Hit 3 Einschlag mit Krater; Entladung Welle/Ring (Druckwelle); Makellos Beschwörung | Bänder seit 10.12. (Bogen über den Sektor, Ring beim Einschlag von Hit 3, Druckwelle als Ring, Entladung drei Kreise); nicht abgenommen |
| Arkanistin (Fuchs) | Flug je Hit (Sternenlanze, Kometenfall als Fall, Doppelnova als Ring) | Bänder seit 10.12. (Bolzen und Stern als `flug` in Stahl mit Band, Bogen, Säule, Ringe); nicht abgenommen |
| Waldläufer | Flug gerade (Pfeil mit Schweif), Durchschuss als Strahl dünn | Bänder seit 10.12. (Pfeil mit Band, Regen als fallende Pfeile mit Ringen); nicht abgenommen |
| Samurai | Schlagbogen je Hit (Iai, Kreuzschnitt, Mondsichel); Phasenstoß mit Nachbild (Vorschlag) | Band „Druckkamm“ seit 07.12. (ihre Bögen von Codex seit 09.12. entfernt); Makellos entfällt seit 08.12. (drei Combos, [[Klassen]] Abschnitt 3), Posen und Effekte der Combos 2 und 3 bei Codex bestellt |

Die gemalten Auto-Hit-Tafeln von Codex (seit 03.12., ab 06.12. mit Faktor 1) sind seit 10.12. durch die Bänder ersetzt (Konzeptbild „Band wie die Samurai“, [[DECISIONS]] 10.12.); damit entfallen auch die nachgelieferten Tafeln vom 06.12. und das helle Rechteck am Zellenrand.

### 5.5 Bosse
Feindliche Attacken: Seite feindlich (Akzent im Schatten), Vorzeichen in der Trefferform ohne Marker (8.8).

| Boss | Attacke | Soll | Heute |
|---|---|---|---|
| Drache | Feuerstrahl | Strahl (Spiralstränge, Bodenspur) | gut (Nutzer 04.12.), Spiralstränge fehlen noch; Zündung der Durchgänge seit 04.12. ohne Blitz am Maul |
| Drache | Feuerbogen | Strahl gefächert | überarbeiten |
| Drache | Magmaeruption | Fläche (Bodenmal, Hitzeflimmern) mit Wirbel | Einschlag und Wirbel von Codex, brauchbar; Fläche alt |
| Drache | Meteoritenregen | Fall (Schweif, Höhenschatten) → Einschlag mit Krater | Einschlag von Codex, brauchbar; Fall fehlt |
| Drache | Bodeneinschlag | Einschlag groß (Staubkranz, Brockenwurf, Druckwelle) | seit 06.12. Gruppe in Originalgröße; überarbeiten (kleiner als vorher, Staubkranz am Ursprung statt an der Welle; Einbau von `druckwelle` und `brockenwurf` offen) |
| Drache | Flügelsturm | Welle (Glutwind) mit Splittern | brauchbar; Front von Codex nicht eingebaut (einzelne Geschosse, keine Front) |
| Drache | Feuerringe | Ring (Ringband) | Ringband von Codex (04.12.), brauchbar oben und unten, an den Seiten Lücke |
| Drache | Void-Kugeln | Flug (Leere, Rauch) | brauchbar |
| Drache | Feuerwirbel | Wirbel (Spiralstrang, Glutwind) | Wirbel von Codex, brauchbar |
| Drache | Void-Salven | Flug Salve mit Mündungsfächer | brauchbar |
| Drache, Ablauf | Kessel, Zwischenphase, Enrage | Fläche (Kessel), Welle/Ring (Zwischenphase), Aura am Drachen (Enrage) | nicht geprüft |
| Sumpfbehemoth | Giftgespucke · Säurepfützen · Packende Wurzeln | Flug im Bogen → Fläche · Fläche · Kette als Ranke | Flug (Gift) brauchbar · Fläche von Codex brauchbar · Einschlag Erde brauchbar, Ranke fehlt |
| Sumpfbehemoth | Pilzexplosion · Sumpfstampfer · Sumpfbrut | Einschlag (Rauch, Sporen) · Welle (Staubkranz) · Beschwörung | Einschlag und Fläche Gift brauchbar · Fläche Erde brauchbar, Welle wartet · Giftring mit Ringband (04.12.), brauchbar |
| Sumpfbehemoth | Giftatem · Sumpfwelle · Verfallsblüte | Strahl gefächert (Rauch) · Welle wandernd · Fläche groß mit Bodenmal | Fläche Gift brauchbar · wandernde Front von Codex (04.12.), brauchbar · Kegel blass, überarbeiten (Bodenmal fehlt) |
| Zwillingshexen | Doppelte Salve · Feuer-Eis-Ring · Meteor- und Eisregen | Flug Salve · Welle/Ring kreisend · Fall | Flug Feuer und Eis brauchbar · Ringband Feuer und Eis (04.12.), brauchbar · Fall und Einschlag brauchbar |
| Zwillingshexen | Verbindungsstrahl · Spiralwirbel · Kreuzstrahlen | Kette als Band · Wirbel doppelt · Strahl | Strahl wie der Feuerstrahl, brauchbar · Eisfläche und Feuerring, brauchbar · Strahl, brauchbar |
| Zwillingshexen | Brennender Froststoß · Zonenflut · Duale Nova | Strahl mit Kristallsprung · Fläche · Welle/Ring dreistufig | Eisfläche von Codex brauchbar · Fläche Feuer und Eis brauchbar · seit 06.12. Ringband auf dem echten Ring (links Feuer, rechts Eis) statt des vergrößerten Nova-Rings, Eis-Nova mit dem Nova-Ring als ein Stück; Flammen der Trefferfläche bleiben; überarbeiten (Kartenstufen, Band ragt in die sichere Mitte) |
| Minibosse | Waldwächter · Runenwächter · Dornenhüter | Flug im Bogen (Lob), Einschlag · Fläche mit Runen (Bodenmal) · Kette als Ranke, Splitter | Wurfkugel als Flug im Bogen, Einschlag Stufe 1, brauchbar · Blitz mit Einschlag, Runen fehlen · Dornen mit Einschlag Erde (seit 04.12. statt Feuer), brauchbar |

### 5.6 Gegner im Wald
| Gegner | Soll | Heute |
|---|---|---|
| Skelettkrieger, -wache | Schlagbogen klein (Stahl) | Schlagbild der Gegnertafel von Codex (`spr_fx_en_slash`); seit 04.12. kleiner Schlagbogen von Codex (Stahl, feindlich), brauchbar |
| Skelettspäher | Flug gerade (Pfeil) | Pfeil der Gegnertafel (`dart`); nicht neu aufgenommen |
| Waldfee | Flug (Licht), Beschwörung beim Erscheinen | Blätter der Gegnertafel (`leaves`); sie erscheint wie die Horde außerhalb des Bildes, eine Beschwörung wäre nie zu sehen (entfällt); nicht neu aufgenommen |
| Waldschlange | Flug im Bogen (Gift) → Fläche klein | Spucke der Gegnertafel (`spit`); nicht neu aufgenommen |
| Wald-Irrwisch | Aura (Leuchten), Kette kurz | Irrlicht der Gegnertafel (`wisp`); nicht neu aufgenommen |
| Eliteformen | Aura am Körper im feindlichen Akzent | Gefahren der Eliten (Frost, Stampfen) seit 04.12. mit Einschlag Stufe 1; Körperaura von Codex seit 04.12. in der Farbe der ersten Eigenschaft, neben dem Goldumriss nicht bewertet |

Seit 06.12. zeichnet das Spiel die Bilder der Gegnertafel ohne freien Faktor in der Größe des Imports (Trefferdurchmesser × 1,1); für das Elite-Irrlicht ist dasselbe Feld größer importiert (`spr_fx_en_wisp_big`, keine eigene Zeichnung, [[DECISIONS]]). In der Aufnahme geprüft: Irrlicht und Pfeil, unverändert in Größe und Lage; Blätter, Spucke und Elite-Irrlicht nicht aufgenommen.

## 6. Pflege
- Neue Techniken und Bausteine bekommen hier einen Namen, eine Zeile und ein Beispiel; Codex und Glossar übernehmen die Namen.
- Kommt ein Bogen von Codex, ersetzt sein Referenzbild „Referenz von Codex: ausstehend“ und die Bewertung „heute“ wird nach der neuen Aufnahme aktualisiert.
- Bilder liegen unter `docs/Design/Bilder/Techniken/` (`tech_<technik>_<beispiel>.webp`, aus `record_scene.py techbook|techboss`).
