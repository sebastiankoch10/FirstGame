# Auftrag an Codex: Technikbuch für alle Effekte (K46, ersetzt den Auftrag vom 03.12.)

Stand 04.12.2026. Ziel des Nutzers: Effekte werden nicht mehr Attacke für Attacke gezeichnet, sondern aus einem
**Technikbuch** zusammengesetzt. Es besteht aus **Grundtechniken** (Flug, Einschlag, Strahl …) und **Bausteinen**
(Schweif, Kernblitz, Krater …). Jede Attacke im Spiel ist eine Zusammensetzung daraus, zum Beispiel
„Feuerball = Flug + Schweif + Höhenschatten, Einschlag + Krater + Funkenkranz, ab Rang 6 Wirbel“.
Du zeichnest die Techniken und Bausteine einmal, Claude setzt daraus die Attacken zusammen.
Die Namen unten sind verbindlich und gelten genauso in der Doku (`docs/Design/Techniken & Farben.md`, legt Claude an),
im Code und im Glossar im Spiel. Regelwerk: `docs/Design/Visuelles Leitbild & Animation.md` Abschnitt 8,
Prüfliste `docs/Design/Qualitätsstandard.md` 3a. **Sofort beginnen**, die Farbwahl des Nutzers ist dafür nicht nötig.

## 1. Arbeitsteilung
- **Du zeichnest alles Gestaltete:** Formen, Partikelbilder, Einschläge, Strahlstücke, Schlagbögen, Figuren und Posen.
- **Claude macht die Technik:** Farben (zentrale Tabelle), Licht, Ebenen und Zeichenreihenfolge, Tiefe (Höhe, Schatten,
  Bogen und Fall), Zeitablauf (Treffer synchron mit Schaden und Ton), Rangmuster, Zusammensetzen, Einbau, Tests.
- **Abstimmung:** je Lieferung eine Zeile oben in `docs/LOG.md`; Stand in `docs/HANDOFF.md`. Eigene Dateien selbst auf
  `entwicklung` committen, **ohne Push**. Vorher `git status`; fremde, nicht committete Änderungen nie überschreiben.

## 2. Format (für jeden Bogen)
- **Graustufen statt Farbe:** Die Helligkeit kodiert die Farbrampe. Hellste Stellen werden zum Kern (fast weiß),
  helle zum Licht, mittlere zum Körper, dunkle zum Schatten (Grenzen etwa bei 70 % und 35 % Helligkeit).
  Nutze den ganzen Helligkeitsbereich; die Deckkraft steht getrennt im Alphakanal. Keine farbigen Pixel.
  Das Spiel färbt je Element und je Seite (eigen/feindlich) über die zentrale Tabelle.
- **Drei Ebenen als drei Dateien**, gleiches Raster, gleicher Ansatzpunkt:
  `<name>_ferne.png` (hinten: Dunst, Rauch, Bodenmal, Krater, der hintere Teil von Spiralen und Hüllen),
  `<name>_kern.png` (die Form selbst), `<name>_naehe.png` (vorn: Funken, Brocken, Splitter, der vordere Teil von Spiralen und Hüllen).
- **Raster:** Zellen 512 × 512 (große Formen 1024 × 1024), nichts über die Zellgrenze. Maßstab: Eine Figur von 80 px
  im Spiel ist in der Zelle 160 px hoch. Ein Maßstab im ganzen Bogen.
- **Spalten = Zeit, 8 Bilder:** 1–2 Aufbau, 3–4 Treffer (**Spalte 3 = Trefferbild**), 5–8 Nachklang.
  Dauerhafte Formen (Strahl-Mitte, Aura, Fläche) als nahtlose Schleife über 8 Bilder.
- **Zeilen = Formvarianten je Element**, nur wo sich die **Form** unterscheidet, sonst eine Zeile „neutral“.
  Elemente: Feuer (Zungen, Glut), Eis (Kristalle, Splitter, Frost), Blitz (Verästelung, Funken), Natur/Gift (Blätter,
  Sporen, Tropfen), Arkan (Runen, Sternstaub), Licht (Strahlen, Glanz), Erde (Brocken, Staub), Stahl (Klingenglanz).
- **Nicht einzeichnen** (macht das Spiel): Bodenschatten, Flughöhe, Flugbogen, Glühen um das Bild, Randlinien, flache Farbflächen.
- **Richtung:** Gerichtetes zeigt nach rechts; das Spiel dreht in der Bodenebene. Wo eine Seitenansicht mit Höhe beim
  Drehen falsch würde, zusätzlich `_oben` und `_unten`.
- **Transparenter Hintergrund** (kein Weiß, kein Schachbrett, kein Schleier).
- **README je Ordner:** Zellgröße, Spalten, Zeilen mit Element, Trefferbild, Ansatzpunkt (Bruchteile der Zelle:
  Abwurfpunkt, Mitte des Einschlags, Anfang des Strahls), was unsicher ist.
- **Ablage:** `FirstGame_ArtPack/vfx/stil_2026-12/techniken/<name>/`, `…/bausteine/<name>/`, `…/formen/<name>/`.
  Namen klein, ohne Umlaute.

## 3. Grundtechniken (je ein Bogen, Reihenfolge = Priorität)
Je Technik drei Stufen als eigene Zeilenblöcke: **Stufe 1** kompakt, **Stufe 6** groß mit einem zusätzlichen Bestandteil,
**Stufe 9** wie 6 plus Haki-Kranz (Baustein). Es geht um die Technik, nicht um eine bestimmte Attacke.
1. **Flug:** Geschoss mit Kern und Schweif; Variante gerade und im Bogen (Scheitel, Fall).
2. **Einschlag:** Kernblitz, Funkenkranz, Krater, Staubkranz, Brocken, Nachglühen; klein, mittel, groß.
3. **Strahl:** Anfang (Mündung), Mitte (nahtlos kachelbar), Ende (Aufprall). Spiralstränge laufen um den Kern:
   der hintere Teil in `ferne`, der vordere in `naehe` (das ist die Tiefe). Darunter eine Bodenspur.
4. **Fall:** etwas fällt von oben (Stern, Meteor, Lichtsäule), Ankunft mit Einschlag.
5. **Fläche:** Bodenfeld, Mitte und Rand getrennt (das Spiel setzt Flächen aus Teilen zusammen); aufsteigende Teilchen.
6. **Welle/Ring:** Front oder Ring, der sich ausbreitet (Nova, Bodenwelle); der hintere Bogen kleiner und dunkler.
7. **Wirbel:** Tornado oder Strudel mit Höhe; Variante **Sog** nach innen.
8. **Kette:** Verbindung zwischen zwei Punkten (Verästelung, Band, Ranke), dehnbar.
9. **Aura/Schild:** Hülle um eine Figur, hinterer und vorderer Teil getrennt; dazu das Brechen.
10. **Schlagbogen:** Nahkampfbogen mit Spur, Kern und Funken (die vorhandenen Hit-Bögen in `vfx/attacken_2026-12/`
    bleiben; zeichne die Technik als Referenz, nichts davon ersetzen).
11. **Beschwörung:** Erscheinen und Vergehen von Begleitern, Totems und Klonen.

## 4. Bausteine (je ein Bogen, wiederverwendbar)
Schweif, Kernblitz, Funkenkranz, Krater, Staubkranz, Brockenwurf, Splitter, Druckwelle, Hitzeflimmern (als Maske),
Glutwind, Spiralstrang, Lichtsäule, Bodenmal, Verästelung, Kristallsprung, Rauch, Nachglühen,
**Haki-Kranz** (dunkle Blitzbögen mit weißem Kern, für jede Stufe 9).

## 5. Einmalige Formen (Figurformat)
Figuren: 8 Zeilen (unten, unten-links, links, oben-links, oben, oben-rechts, rechts, unten-rechts), Zellen 160 × 160,
Füße auf Zeile 144; Stehen, Laufen (mindestens 6 Bilder), Angriff, Treffer, Tod. **Ausnahme Graustufen:** Figuren
in echten Farben.
- Begleiter: Hirschgeist, Lichtfee, Moosgolem; Makellos-Formen Falke, Phönix, Frostwolf, Sturmadler, Eisgolem.
- Sturmtotem (Pfahl mit Leuchtkopf, Graustufen für den Leuchtkopf als eigene Ebene).
- Ein neues Drachenmodell **nur auf ausdrücklichen Wunsch des Nutzers**.

## 6. Verbote
- Keine fremden Assets oder Stile kopieren. Octopath Traveler ist nur die Qualitätsrichtung („so hochwertig“),
  keine 1:1-Vorlage. Terranigma nur als Vorbild für die Bewegungsqualität.
- Keine Spielwerte (Schaden, Radien, Zeiten, Trefferflächen), kein Spielcode, keine GameMaker-Ressourcen, kein Import, kein Push.

## 7. Bericht
Nach jeder Lieferung kurz: was fertig ist, was unsicher ist, was als Nächstes kommt. Die künstlerische Abnahme macht
nur der Nutzer.