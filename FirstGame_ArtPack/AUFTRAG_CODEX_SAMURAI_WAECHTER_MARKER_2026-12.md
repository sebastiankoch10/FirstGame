# Auftrag an Codex: Schwere Hiebe der Samurai, Wächter der Kartenorte, Kartenmarker

Stand 06.12.2026. Anlass: zweiter Spieltest des Nutzers (`docs/Bugs & Ideen.md`, Punkte 18, 22, 23 und 26).

Der Nutzer zu den Auto-Hits: „Jetzt sind das einfach große, hässliche Sprites … man hat nicht ein Gefühl für die Hitboxen, wie man die Gegner trifft. Ich hätte ganz gerne dafür 3D-Animationen, die müssen nicht aufwendig sein, einfach nur der Schnitt. Und der soll sehr genau sein, wo man wirklich trifft.“ Zur Samurai: „viel langsamer, vielleicht nur halb so schnell … wie in einem Dark-Souls-Spiel jedes Mal einen mächtigen Slash. Und das visuell spürbar.“

**Arbeitsteilung.** Claude erzeugt den Schnitt im Spiel als Band aus der echten Trefferfläche (Geometrie im Raum, Reichweite und Winkel aus `master_hit_shape`), dazu Zeitablauf, Stillstand beim Treffer, Kamera, Farben und Einbau. Codex zeichnet alles Gestaltete: die Posen, das Aussehen des Bandes, Einschläge, die Wächterfigur, die Marker. Nur Bilder und Begleitdateien liefern: kein Spielcode, keine GameMaker-Ressourcen, kein Import, kein Push.

**Reihenfolge.** Zuerst Teil 1 Schritt A, Teil 3 und die Stilproben zu Teil 2. Danach **anhalten**: Der Nutzer wählt eine der drei Fassungen des Schnitts und urteilt über die Wächter. Erst dann Teil 1 Schritt B und die vollständigen Wächter.

**Regeln.** `docs/Design/Visuelles Leitbild & Animation.md`, `docs/Design/Fähigkeiten, VFX & Audio.md`, `docs/Design/Techniken & Farben.md` und das Stilregelwerk (`FirstGame_ArtPack/vfx/AUFTRAG_CODEX_STILREGELWERK_2026-12.md`). Kurz: eine Pixelgröße (ein Effektpixel ist so groß wie ein Figurenpixel, nichts skaliert), neutrale Grautreppe (Claude färbt über die Materialrampen), drei Lagen (fern, Kern, nah), transparenter Hintergrund. Andere Spiele sind nur Referenz für Bewegung und Wucht; nichts kopieren.

## Teil 1: Samurai, Auto-Hits 1–9 als schwere Hiebe

Die Samurai schlägt künftig halb so oft und doppelt so hart. Jeder Hieb hat drei klar getrennte Phasen: **Ausholen** (lang; die letzte Pose wird gehalten), **Hieb** (sehr kurz), **Nachschwingen** (lang; das Gewicht der Klinge zieht den Körper nach). Namen und Idee der neun Hits stehen in `docs/Design/Klassen.md`, Abschnitt „Auto-Hits 1–9 und Entladungen aller Klassen“, Tabelle Samurai. Neu sind das Gewicht und dass der Schnitt nicht mehr gemalt wird.

### 1.1 Posen
- **Format:** je Hit ein Bogen mit 8 Zeilen (unten, unten-links, links, oben-links, oben, oben-rechts, rechts, unten-rechts), Zellen 160 × 160, Füße auf Zeile 144. Figur und Maßstab wie `FirstGame_ArtPack/characters/samurai_animation_drafts_2026-11/` (Standhöhe 82–84 px).
- **8 Posen je Zeile:** 3 Ausholen (die dritte ist die gehaltene Spannung), 2 Hieb (Klinge am Anfang und am Ende des Schnitts), 3 Nachschwingen bis zur Grundhaltung. Bei den Hits mit zwei Schnitten (4 und 8): 2 Ausholen, 2 erster Hieb, 2 zweiter Hieb, 2 Nachschwingen.
- **Keine gemalten Schlagbögen, Wirbel oder Schmierbilder, auch nicht an der Waffe.** Die Klinge ist in jeder Pose ganz und scharf zu sehen. Die bisherigen Bögen trugen gemalte Hiebe; sie passen nicht zur Trefferfläche.
- **Klingenführung je Hit**, damit man die Hits unterscheidet (Vorgabe von Claude; Halbwinkel und Reichweite sind die echte Trefferfläche, Grundreichweite 136 px):

| Hit | Name | Klingenführung | Trefferfläche |
|---|---|---|---|
| 1 | Schnitt | waagrecht von rechts nach links, Hüfthöhe | Grundwinkel, Reichweite × 1 |
| 2 | Stich | gerade nach vorn aus der Hüfte, der Körper folgt | Grundwinkel, Reichweite × 1 |
| 3 | Fächer | weiter Rückhandhieb von links nach rechts, Abschluss der ersten Kette | Grundwinkel, Reichweite × 1 |
| 4 | Doppelschnitt | zwei schräge Hiebe kurz nacheinander, abwärts und aufwärts | Halbwinkel 78°, × 1,1 |
| 5 | Durchstoß | langer Stich mit Ausfallschritt | Halbwinkel 13°, × 1,5 |
| 6 | Fächersturm | Rundhieb fast um den ganzen Körper | Halbwinkel 150°, × 1,2, danach eine Welle |
| 7 | Iai | Ziehschnitt aus der Scheide; Ausholen ist die tiefe Haltung mit der Hand am Griff | Halbwinkel 12°, × 1,9 |
| 8 | Kreuzschnitt | zwei Hiebe als X | Halbwinkel 90°, × 1,15 |
| 9 | Mondsichel | beidhändiger, weit ausholender Sichelhieb über die ganze Front, der schwerste Hieb | Halbwinkel 160°, × 1,3, danach eine Welle |

- **Begleitdatei** je Bogen `hitN.json`: für jede Zeile und Pose die Bildpunkte von Klingenspitze und Griff in Zellkoordinaten. Daran setzt das Spiel das Band an. Geht das nicht zuverlässig, weglassen und im README sagen; Claude liest die Punkte dann aus dem Bild.
- **Ablage:** `FirstGame_ArtPack/characters/hits_2026-12/samurai_schwer/hit1.png` bis `hit9.png`, dazu `hitN.json`. Die vorhandenen Bögen bleiben liegen.

### 1.2 Aussehen des Schnitts (das Wichtigste)
Das Spiel zieht ein Band entlang des Wegs der Klinge. Die Außenkante des Bandes ist genau der Rand der Trefferfläche. Das Band ist kein Sprite und wird nicht gestreckt: Das Spiel setzt es Pixel für Pixel aus den folgenden Bausteinen zusammen, 1:1 in Originalpixeln.

- **Querprofil** `<lage>_profil.png`, 32 × 6 Pixel: jede Zeile ein Zeitbild (1 Aufblitzen, 2–3 voll, 4–6 Zerfall), jede Spalte ein Pixel Abstand von der Außenkante nach innen (Spalte 0 ist die Kante an der Reichweite). Helligkeit in Stufen der Grautreppe, Deckkraft im Alphakanal.
- **Längsverlauf** `<lage>_verlauf.png`, 64 × 6 Pixel: jede Zeile ein Zeitbild, die Spalten vom Kopf an der Klinge (0) bis zum Ende des Schweifs (63). Er legt fest, wie der Schweif entlang des Schnitts ausläuft, in Stufen, nicht weich.
- **Zerfallsmaske** `zerfall.png`, 64 × 64, kachelbar, vier Graustufen: das Muster, nach dem Kante und Schweif in Pixel zerfallen.
- **Drei Lagen** je Fassung: `fern` (dunkles Nachbild, breiter, langsamer), `kern` (die Kante selbst), `nah` (helle kurze Splitter vor der Kante). Also `fern_profil.png`, `fern_verlauf.png`, `kern_…`, `nah_…` und eine gemeinsame `zerfall.png`.
- **Tafel** `tafel.png`: das zusammengesetzte Aussehen, wie Codex es meint, in Originalpixeln im Maßstab der Figur (Bildfläche des Spiels 960 × 540). Drei Beispiele mit je 6 Zeitbildern und der Samurai daneben: weiter Hieb (Hit 1), Stich (Hit 5), Rundhieb (Hit 6). Blick wie im Spiel schräg von oben: Das Band liegt auf Klingenhöhe im Raum und erscheint perspektivisch gestaucht (Ellipse statt Kreis). Die Tafel ist die Vorlage, gegen die Claude baut.
- **Drei Fassungen** A, B und C, deutlich verschieden im Charakter (zum Beispiel hauchdünne kalte Stahlkante mit kurzem Nachbild; Kante mit langem, zerreißendem Schweif; Kante mit Druck aus Staub und Luft). Welche drei, entscheidet Codex. Der Nutzer wählt.

### 1.3 Einzelbilder, die das Spiel an ihren Platz setzt
- **Einschlag am Gegner** `einschlag.png`: Schnittmarke mit Funken in Schnittrichtung, 8 Zeilen (Richtungen wie bei den Posen), 6 Bilder, Zellen 96 × 96.
- **Aufblitzen der Klinge** `glanz.png`: am Ende des Ausholens, kündigt den Hieb an; 1 Zeile, 4 Bilder, Zellen 48 × 48.
- **Bodenwirkung** `boden.png` für die schweren Hiebe 3, 6 und 9: Staub und Druck am Boden, von senkrecht oben gesehen (rund; das Spiel legt das Bild selbst perspektivisch auf den Boden), 1 Zeile, 6 Bilder, Zellen 128 × 128.
- **Rand der Reichweite** `rand.png`: das Muster, mit dem das Spiel während des Ausholens den Rand der Trefferfläche am Boden andeutet. Dezent: Der Spieler soll sehen, wen der Hieb treffen wird, ohne dass es wie die Warnfläche eines Bosses wirkt. Kachel 32 × 8, in der Länge kachelbar, 4 Bilder.

**Ablage:** `FirstGame_ArtPack/vfx/stil_2026-12/schnitt/samurai/a/`, `b/`, `c/` (je Bausteine, Einzelbilder und `tafel.png`), dazu `README.md` und `lieferung.json`.

### Schritte
- **Schritt A (Stilprobe, dann Halt):** Posen der Hits 1, 2 und 3; 1.2 und 1.3 in den drei Fassungen.
- **Schritt B (nach der Wahl des Nutzers):** Posen der Hits 4–9; in der gewählten Fassung eigene Bausteine, wo die Tafel sie braucht: Stich (5, 7), zwei Schnitte (4, 8), Welle (6, 9; eigenes Profil `welle_profil.png` und `welle_verlauf.png`).

## Teil 2: Wächter der Kartenorte
Der Nutzer: „Elite-Gegner auf der Karte … die müssen deutlich größer sein und vielleicht auch mit irgendwas visuell markiert. Der steht da einfach nur rum, und wenn ich ihn angreife, geht er auf mich los. Aber ansonsten nicht.“ Heute stehen an diesen Orten normale Elitegegner.

- **Eine eigene große Figur je Welt**, zuerst für den Versunkenen Tempel, dann für den Verzauberten Wald. Gestalt frei, passend zur Welt (Vorschlag: ein steinerner Tempelwächter, der wie eine Statue ruht und erwacht; im Wald ein bemooster Stein- oder Wurzelwächter). Etwa doppelt so hoch wie die Samurai (Standhöhe 160–170 px), in derselben Pixelgröße gezeichnet, nicht hochskaliert.
- **Zustände**, 8 Richtungen (Zeilen wie oben), Zellen 256 × 256, Füße auf Zeile 232: Ruhen (4–6 Bilder, fast still), Erwachen (6–8), Laufen (8), Angriff (8: Ausholen, Treffer, Nachschwingen; schwer und gut lesbar), Treffer (3), Tod (8). Ruhen und Erwachen genügen in der Richtung unten.
- **Wächterzeichen:** ein Zeichen, das über dem ruhenden Wächter schwebt (Schleife aus 6 Bildern, Zellen 48 × 48), und dasselbe Zeichen als Kartensymbol in 16 × 16 und 12 × 12. Neutral in der Grautreppe.
- **Stilprobe, dann Halt:** je Welt eine Tafel mit Ruhen, einer Angriffspose und dem Zeichen (Richtung unten), die Samurai zum Größenvergleich daneben. Nach dem Urteil des Nutzers die vollständige Figur.
- **Ablage:** `FirstGame_ArtPack/enemies/waechter_2026-12/schrein/` und `…/wald/`, je `README.md`, `figur.json` (Zellmaße, Fußpunkt, Trefferbild des Angriffs) und `lieferung.json`.

## Teil 3: Marker für Weltkarte und Minimap
Der Nutzer setzt auf der Weltkarte und der Minimap mit Linksklick bis zu fünf Marker und entfernt sie mit Rechtsklick; im Spiel zeigt je ein Pfeil am Bildrand dorthin.

- `marker.png`: das Markersymbol in 24 × 24 (Weltkarte) und 12 × 12 (Minimap), dazu eine Setz-Animation aus 4 Bildern in 24 × 24. Neutral in der Grautreppe; Claude färbt die fünf Marker.
- Der Pfeil am Bildrand ist der vorhandene Zielpfeil des Spiels; dafür ist kein neues Bild nötig.
- **Ablage:** `FirstGame_ArtPack/ui/marker/` mit `README.md` und `lieferung.json`. Kein Halt nötig.

## Lieferung
- **README je Ordner:** was geliefert ist, Zellmaße, Abweichungen vom Auftrag, was fehlt. `lieferung.json` wie bei den früheren Lieferungen (Quellen und Prompts).
- **Vor der Abgabe prüfen:** transparenter Hintergrund; keine Figuren und kein Boden in Effektbildern; Zellen exakt; eine Pixelgröße; keine gemalten Schlagbögen in den Posen.
- **Abschluss nach AGENTS.md:** Commit auf `entwicklung` mit `[Codex] …`, Eintrag in `docs/LOG.md`, `docs/HANDOFF.md`. Kein Push. Was auf das Urteil des Nutzers wartet (Schritt B, die vollständigen Wächter), steht im HANDOFF als „wartet auf den Nutzer“.
