# Auftrag an Codex: Fehlende Effektformen, im Raum aufgebaut

Stand 06.12.2026, geschrieben von Claude für Codex. Grund: Der Nutzer hat am 05. und 06.12. entschieden, wie alle Effekte im Spiel aussehen. Claude hat dazu jeden Effekt aufgenommen (`docs/Systeme/Effekt-Bestand.md`). Dieser Auftrag bestellt nur die Formen, die es von dir noch nicht gibt.

## 0. Entscheidungen des Nutzers (gelten ab jetzt für jede Lieferung)
1. **Eine Pixelgröße.** Jeder Effekt hat die Pixelgröße der Figuren: 1 Kunstpixel = 1 Welteinheit (in deinen Dateien 2 × 2 Dateipixel). Das gilt für eigene Effekte, Gegner und Bosse.
2. **Formen kommen nur von dir.** Per Code gezeichnete Flammen, Funken, Bolzen und Staub werden entfernt, sobald deine Form da ist.
3. **Nichts wird skaliert.** Das Spiel zeichnet jedes Stück in der Größe, in der du es geliefert hast. Eine größere Fläche füllt es mit **mehreren Stücken** nebeneinander.
4. **Im Raum aufgebaut.** Ein Effekt besteht aus getrennten Stücken, die das Spiel in den Raum stellt: Das Bodenstück liegt flach auf dem Boden, der Körper steht aufrecht darauf, Teilchen fliegen mit echter Höhe und verschwinden hinter Säulen. Die Stücke bleiben Pixelgrafik; es gibt keine 3D-Modelle.

Folgen für deine Zeichnungen:
- **Größer heißt mehr Teile, nie dickere Pixel.**
- **Stücke müssen sich aneinanderlegen lassen.** Ihr Rand läuft unregelmäßig aus, ohne Oval und ohne harte Kante. Je Stück gibt es Varianten, damit die Wiederholung nicht auffällt.
- **Boden und Aufrechtes getrennt.** Was auf dem Boden liegt, steht in einer eigenen Datei (Abschnitt 2).

## 1. Was schon da ist (nicht neu zeichnen)
Diese Lieferungen bleiben gültig. Claude baut jetzt auch die bisher nicht eingebauten ein:
- **Techniken:** `einschlag`, `fall`, `flaeche`, `flug`, `kette`, `strahl` (mit Anfang, kachelbarer Mitte und Ende), `wirbel` und `wirbel_sog`, `ring_band`, `ring_nova`, `welle_boden`, `welle_front`, `aura_schild`, `aura_koerper`, `beschwoerung`, `schlagbogen`, `schlagbogen_klein`.
- **Bausteine:** `bodenmal`, `brockenwurf`, `druckwelle`, `funkenkranz`, `glutwind`, `hitzeflimmern`, `kernblitz`, `krater`, `kristallsprung`, `lichtsaeule`, `nachgluehen`, `rauch`, `schweif`, `spiralstrang`, `splitter`, `staubkranz`, `veraestelung`.
- **Reaktionen** (alle Ordner unter `stil_2026-12/reaktionen/`), **Welt Level 2** (`feuerschale_flamme`, `wasser_ringe`, `nebel_schwaden`), **Figuren** (`formen/`).
- **Gelieferte Ordner nicht ändern.** Nur neue Ordner anlegen.

## 2. Format
Grundlage ist `AUFTRAG_CODEX_STILREGELWERK_2026-12.md`, Abschnitt 2. Kurz:
- Graustufen auf deiner Grautreppe (24/48/80/112/152/188/224/255), Deckkraft im Alphakanal, transparenter Hintergrund.
- 1 Kunstpixel = 2 × 2 Dateipixel, 1 Welteinheit = 2 Dateipixel. Alle Maße unten stehen in Welteinheiten (WE).
- Zellen 512 × 512, wo nichts anderes steht. Nichts ragt über die Zellgrenze.
- 8 Spalten Zeit. Einmalige Abläufe: Spalten 1–2 Aufbau, **Spalte 3 Trefferbild**, 4 Fortsetzung, 5–8 Nachklang. Dauerformen: nahtlose Schleife über 8 Bilder.
- Nicht einzeichnen: Bodenschatten, Glühen um das Bild, Randlinien, flache Farbflächen, Schrift. Farbe, Licht, Höhe und Bewegung setzt Claude.
- Je Ordner `README.md` (Zellgröße, Zeilen, Spalten, Trefferbild, Ansatzpunkt, Unsicheres) und `lieferung.json` wie bisher.

**Neu in diesem Auftrag:**
- **Vier Ebenen statt drei**, gleiches Raster, gleicher Ansatzpunkt:
  - `<name>_boden.png`: alles, was auf dem Boden liegt (Brandfleck, Glutbett, Riss, aufgebrochene Erde, Schleifspur). Nichts Aufrechtes.
  - `<name>_ferne.png`: hinterer aufrechter Teil (hintere Zungen, hintere Stränge, Rauch).
  - `<name>_kern.png`: die Form selbst, aufrecht.
  - `<name>_naehe.png`: vorderer Teil (vordere Stränge, Funken, die sich gerade lösen).
- **Das Bodenstück liegt im Verhältnis 1 : 0,8** (Breite zu Höhe). So flach erscheint der Boden im Spiel; das Spiel legt das Stück damit ohne Verzerrung auf den echten Boden.
- **Der Ansatzpunkt ist der Fußpunkt am Boden.** Aufrechte Teile stehen senkrecht darüber, in Seitenansicht wie die Figuren.
- **Keine weit fliegenden Teilchen in die Ebenen malen.** Was sich mehr als etwa 15 WE vom Körper löst, zeichnet das Spiel aus dem Teilchenbogen (Abschnitt 3, Nr. 10) mit echter Höhe.
- **Ablage:** `FirstGame_ArtPack/vfx/stil_2026-12/raum/<name>/`. Namen klein, ohne Umlaute.

## 3. Was zu zeichnen ist (Reihenfolge = Priorität)

### Paket 1: Flächen und Körper der Bosse
Heute zeichnet der Code diese Bilder aus Rechtecken. Sie tragen fast jeden Bossangriff.

**1. `flammenteppich`** (Bodenfeuer als Stück)
- Ein Stück bedeckt etwa 96 × 60 WE Boden. Flammen 20–45 WE hoch.
- Zeilen: 1 `glimmen` (Vorzeichen: Risse glühen, einzelne Zungen von 8–14 WE; Schleife) · 2–4 `brennen_a`, `brennen_b`, `brennen_c` (drei Varianten; Schleife).
- Dazu `flammenteppich_an` (4 Bilder: aus dem Glimmen schlägt das Feuer hoch, Spalte 3 = Trefferbild) und `flammenteppich_aus` (4 Bilder: sinkt zu Glut).
- Ebenen: Boden = Glutbett und Brandfleck · Ferne = hintere Zungen, Rauch · Kern = Flammenzungen · Nähe = vordere Zungenspitzen, Funken am Feuer.
- Verwendung: Flammenteppich, Feuermeer, brennende Bahnen, Atemkegel, Feuerwand der Arena und ihre Vorzeichen. Das Spiel färbt es auch für Leere und Gift.

**2. `feuersaeule`** (Säule und Eruption)
- Fuß 60 WE breit. Zeile 1: 70 WE hoch. Zeile 2: 130 WE hoch.
- Einmalig: 1–2 schießt hoch, **3 volle Höhe**, 4 steht, 5–8 fällt zusammen. Dazu `feuersaeule_schleife` (8 Bilder: steht und dreht).
- Das Volumen kommt aus Bändern, die um die Säule laufen: hinten in der Ferne, vorn in der Nähe.
- Boden: Glutring am Fuß.

**3. `dornen`** (Dornen und Ranke, Element Natur)
- Zeile 1: Büschel klein, 40 WE breit, 30 hoch · Zeile 2: Büschel groß, 80 breit, 60 hoch · Zeile 3: Ranke, 50 hoch, schlingt sich um einen Körper von 40 × 70 WE.
- Einmalig: 1–2 bricht aus dem Boden, **3 ganz ausgefahren**, 4 steht, 5–8 sinkt zurück.
- Boden: aufgebrochene Erde.
- Verwendung: Dornenhüter, Dornen der Welt, Packende Wurzeln des Behemoth, Dornenwall.

**4. `meteor`** (Fels im Fall)
- Fels mit glühenden Rissen, der taumelt: Schleife über 8 Bilder. Zeile 1: Durchmesser 32 WE. Zeile 2: 56 WE.
- Er fällt von oben links nach unten rechts; die Gegenrichtung spiegelt das Spiel.
- Ebenen: Kern = Fels · Nähe = Glutfetzen am Fels · Ferne = Ansatz der Rauchfahne. Kein Boden.
- Schweif und Einschlag gibt es schon (`schweif`, `einschlag`).

**5. `runenmal`** und **`runenmal_gross`** (Bodenmal aus Runen)
- Einzelne Runen im Boden, unregelmäßig über die Fläche verteilt. **Kein Ring, kein Umriss, nichts dreht sich** (Regel des Nutzers vom 04.12.).
- `runenmal`: Fläche mit Radius 60 WE. `runenmal_gross`: Radius 110 WE, Zellen 1024 × 1024.
- Je `_an` (4 Bilder: Runen zeichnen sich, Spalte 3 = Trefferbild), Schleife (8 Bilder: Runen pulsieren nacheinander) und `_aus` (4 Bilder).
- Ebenen: nur Boden und Nähe (einzelne Lichtpunkte, die aus den Runen steigen).
- Verwendung: Runenwächter, Donnersiegel, Bodenmal des Sonnenurteils.

**6. `wirbel_gross`** (hoher Wirbel)
- Zellen 1024 × 1024. Zeile 1: 100 WE hoch, 70 breit. Zeile 2: 190 WE hoch, 120 breit.
- Schleife (8 Bilder), dazu `wirbel_gross_an` und `wirbel_gross_aus` (je 4 Bilder).
- Ebenen: Boden = Schleifspur · Ferne = hintere Stränge · Kern = Körper der Säule · Nähe = vordere Stränge.
- Dieselbe Formensprache wie `wirbel` Stufe 6, mit mehr Strängen statt dickeren Pixeln.
- Vorlage für die Wirkung: `docs/Design/Bilder/Techniken/tech_wirbel_feuerwirbel.webp` (der Feuertornado, den der Nutzer als Maßstab genannt hat).
- Verwendung: Magmaeruption und Feuerwirbel des Drachen, Feuersturm, Blizzard.

### Paket 2: Eigene Fähigkeiten

**7. `klinge`** (eine Klinge des Klingenwirbels)
- Eine einzelne geschwungene Klinge mit einer Spur von einem Pixel Breite. Zeile 1: 30 WE lang. Zeile 2: 42 WE lang.
- 8 Spalten = 8 Stellungen eines vollen Umlaufs um den Helden (alle 45°). Die Klinge liegt jeweils quer zur Bahn.
- Ansatzpunkt ist die Mitte der Klinge. Nur Kern und Nähe.
- Das Spiel setzt drei Klingen auf den Kreis und verdeckt die hinteren durch die Figur. Der Ordner `techniken/klingenwirbel` (zwei und vier Klingen als fester Kreis) passt nicht zur Fähigkeit und wird nicht eingebaut.

**8. `seele`** (kleines lebendes Licht)
- Zeile 1 `seele`: Kern 10–14 WE mit einem Schweif von 20–30 WE, fliegt nach rechts; Schleife.
- Zeile 2 `irrlicht`: gleiches Licht ohne Schweif, steht und flackert; Schleife.
- Verwendung: Seelenernte, Irrlicht-Wächter, Schüsse der Lichtfee.

**9. `pfeil`**
- Zeile 1: Pfeil im Flug nach rechts, 34 WE lang (Schaft, Spitze, Befiederung); Schleife mit leichtem Zittern.
- Zeile 2: derselbe Pfeil steil von oben fallend (60° gegen den Boden), für den Pfeilregen; Schleife.
- Zeile 3: Pfeil steckt im Boden und zittert aus; einmalig, Spalte 3 = Einschlag.
- Kern, dazu in der Nähe ein Luftstreif von einem Pixel. Boden nur in Zeile 3 (kleiner Staubfleck).

### Paket 3: Teilchen und fehlende Tafeln

**10. `teilchen`** (Einzelteilchen, die das Spiel fliegen lässt)
- Eine Datei `teilchen_kern.png`. Zellen **64 × 64 Dateipixel** (32 WE), 4 Spalten je Zeile (Taumeln oder Flackern).
- Jedes Teilchen ist 2–8 WE groß und steht in der Mitte der Zelle.
- Zeilen: 1 Funke (kurzer Strich) · 2 Glutflocke · 3 Asche · 4 Staubflocke · 5 Brocken · 6 Eissplitter · 7 Tropfen · 8 Blatt · 9 Spore · 10 Rauchballen · 11 Lichtpunkt · 12 Heilfunke.

**11. Vier Tafeln der Auto-Hits ohne Hintergrund**
- `arkanistin/hit9`, `waldlaeufer/hit4`, `waldlaeufer/entladung`, `samurai/makellos` konnten nicht eingebaut werden: Hintergrund fast weiß (Hit 9, Hit 4), eine gemalte Landschaft (Entladung) oder die Figur mit Schleier im Bild (Makellos).
- Gebraucht: dieselben vier Effekte **allein, auf echtem transparentem Hintergrund**, im Format der übrigen Tafeln (`FirstGame_ArtPack/vfx/attacken_2026-12/README.md`: 4 Zeilen Element × 6 Zeitspalten).
- Ablage: `FirstGame_ArtPack/vfx/attacken_2026-12/nachtrag/<klasse>_<name>.png` mit einer `README.md`.

## 4. Arbeitsteilung
- **Codex:** die Formen oben, ihre Aufbereitung, README und `lieferung.json`, Kontaktbögen.
- **Claude:** Import, Lage im Raum (Boden, Höhe, Tiefe, Verdeckung), Farbe je Element und Seite, Licht, Zeitablauf, Trefferflächen, Tests.
- Trefferflächen, Schaden und Zeiten ändern sich nicht. Deine Maße sind Bildmaße, keine Spielwerte.

## 5. Verbote
- Keine Spieldateien anfassen (`sprites/`, `scripts/`, `objects/`, `shaders/`, `FirstGame.yyp`); den Import macht Claude.
- Gelieferte Ordner nicht ändern oder überschreiben.
- Keine Farbe, kein eingebautes Licht, kein Bodenschatten, keine Schrift, kein Raster im Bild.
- Keine hochskalierten Fassungen kleinerer Formen. Keine weichgezeichneten oder gemalten Ebenen in Paket 1 und 2: Pixelgrafik auf der Grautreppe.
- Claude arbeitet zur selben Zeit im Projekt: fremde, nicht committete Änderungen weder überschreiben noch mitcommitten.

## 6. Bericht
- Je Paket ein Commit `[Codex] …` auf `entwicklung`, kein Push.
- Eine Zeile je Ordner in `FirstGame_ArtPack/vfx/stil_2026-12/README.md` (neuer Abschnitt „Raum, 12.2026“), dazu ein Kontaktbogen je Paket.
- Formatprüfung als PASS / FAIL, Einbau und Laufzeit als NOT RUN. Unklares nicht raten: in die README des Ordners schreiben und weiterzeichnen.
