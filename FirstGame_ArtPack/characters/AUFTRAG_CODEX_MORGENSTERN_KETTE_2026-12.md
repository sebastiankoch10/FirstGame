# Auftrag an Codex: Held mit Morgenstern, Kugel an der Kette

Stand 08.12.2026, geschrieben von Claude für Codex. Anlass: Spieltest des Nutzers vom 08.12. (`docs/Bugs & Ideen.md` Punkt 34). Der Nutzer will den Entwurf nicht durchsprechen: Claude hat das Spiel entworfen, Codex gestaltet die Bilder. Soll: `docs/Design/Klassen.md` Abschnitt 3, „Held mit Morgenstern, neu (08.12.2026)“.

**Sofort ausführen, ohne Stilprobe und ohne Rückfrage.** Der Nutzer urteilt am Ende im Spiel. Nur Bilder liefern: kein Spielcode, keine GameMaker-Ressourcen, kein Import, kein Git-Push.

## 1. Worum es geht
- Der Held schlägt **langsam und sehr mächtig**. Die Kugel ist ein eigenes Ding in der Welt: Sie hängt an einer Kette, hat Gewicht und Schwung. Vorbild nur für Bewegung und Technik: Richter in Castlevania: Symphony of the Night. Keine Formen oder Figuren daraus übernehmen.
- **Nach einem Hieb bleibt die Kugel liegen.** Läuft der Held weiter, strafft sich die Kette, und er schleift die Kugel hinter sich her. Sie rollt und holpert und zieht eine Spur.
- **Der nächste Hieb beginnt dort, wo die Kugel liegt:** Er reißt an der Kette, die Kugel fliegt im Bogen um ihn herum und schlägt in die nächste Gegnergruppe.
- **Mit einem Element lädt sich die Kugel sichtbar auf:** Sie brennt, ist bereift oder knistert.
- **Arbeitsteilung:**
  - Claude macht die Physik der Kette, die Bahn der Kugel, Höhe und Schatten, Zeitablauf, Licht, Farben der Elemente und den Einbau.
  - Codex zeichnet alles Gestaltete: Figur, Posen, Kugel, Kettenglied, Mantel der Elemente, Spuren am Boden.

## 2. Format
- **Figur:** Maßstab und Stil wie der heutige Held (`FirstGame_ArtPack/characters/held_fuchs_2026-12/`, Entwurf 1 des Nutzers).
  - Zellen 160 × 160 px, Füße auf Zeile 144, Standhöhe 82–84 px.
  - 8 Zeilen = 8 Richtungen: unten, unten-links, links, oben-links, oben, oben-rechts, rechts, unten-rechts. Alle acht zeichnen, nicht spiegeln.
- **Der Held hält nur den Griff.** In keinem Figurenbild sind Kugel oder Kette zu sehen; beides setzt das Spiel.
  - Am Griff sitzt ein kurzer Kettenansatz von zwei Gliedern, dann endet das Bild.
- **Begleitdatei je Bogen** `<animation>.json`: für jede Zeile und Pose der Punkt, an dem die Kette den Griff verlässt, in Zellkoordinaten, und ob er vor oder hinter dem Körper liegt.
  - Daran hängt das Spiel die Kette an. Geht das nicht zuverlässig, im README sagen; Claude liest die Punkte dann aus dem Bild.
- **Keine gemalten Schwungbögen, Schmierbilder, Funken oder Staub** in den Figurenbildern.
- **Kugel und Kettenglied** in Farbe (Stahl), wie die Figur. Mantel der Elemente und Spuren am Boden in Graustufen auf deiner Grautreppe, drei Lagen (`_ferne`, `_kern`, `_naehe`), wie bei den Reaktionen. Die Farben setzt Claude.
- **Ablage:** `FirstGame_ArtPack/characters/morgenstern_2026-12/` mit Unterordnern `held/`, `kugel/`, `boden/`, je mit `README.md`, `lieferung.json` und Kontaktbogen.

## 3. Was zu zeichnen ist

### 3.1 Held ohne Kugel (Priorität 1)
| Animation | Posen | Hinweis |
|---|---|---|
| Stehen | 4 | Griff locker in einer Hand, die Kette hängt nach unten zum Boden. |
| Gehen | 8 | Der Arm zieht nach hinten, als schleife er ein Gewicht; der Oberkörper lehnt leicht nach vorn. |
| Laufen | 8 | wie Gehen, stärker nach vorn gelehnt, der Arm gestreckt nach hinten. |
| Drehen | 2 | |
| Sprung, Fallen, Landen | 3, 2, 2 | Griff fest an der Brust. |
| Ausweichrolle | 6 | Griff an der Brust. |
| Hechtsprung, Slide | 3, 3 | |
| Treffer | 3 | |
| Tod | 5 | Der Griff fällt aus der Hand. |

### 3.2 Hieb-Posen (Priorität 1)
Jeder Bogen hat 8 Posen je Zeile: 3 Ausholen (die dritte ist die gehaltene Spannung), 2 Reißen (Kraft geht in die Kette), 3 Nachziehen bis zur Grundhaltung. Das Ausholen ist lang und schwer, das Reißen sehr kurz.

| Bogen | Hit | Bewegung des Körpers |
|---|---|---|
| `reissen` | 1 Schwung | Er stemmt sich, reißt die Kette mit beiden Händen seitlich herum, der ganze Körper dreht mit. |
| `rueckschwung` | 2 Rückschwung | wie `reissen`, in die Gegenrichtung, Rückhand. |
| `ueberkopf` | 3 Überkopfschlag | Beide Arme reißen den Griff hoch über den Kopf und schlagen nach vorn unten. Breiter Stand, Gewicht nach vorn. |
| `wirbel` | 4–6 Kettenwirbel | **Schleife aus 8 Posen:** Er dreht sich um sich selbst, der Arm gestreckt, als kreise die Kugel an langer Kette um ihn. Er kann dabei laufen, der Oberkörper dreht, die Beine gehen weiter. |
| `hochwurf` | 7 Hochwurf | Er schleudert den Griff von unten nach oben, als werfe er die Kugel in den Himmel; der Blick geht nach oben. |
| `herabreissen` | 8 Meteor | Er reißt beide Hände nach unten zur Hüfte, in die Knie, als ziehe er die Kugel aus dem Himmel. |
| `kreisziehen` | 9 Erdspalter | Er zieht die Kette in einem ganzen Kreis um sich durch den Boden, tief gebückt, eine volle Drehung. |

### 3.3 Kugel und Kette (Priorität 1)
- **`kugel`:** Kugel mit Stacheln, etwa 22 px Durchmesser im Maßstab der Figur. 8 Bilder Drehung beim Rollen, dazu ein Bild „liegt still“.
  - Glanzlicht und Stacheln fangen das Licht, wie in den Regeln für Körper mit Volumen (`docs/Design/Klassen.md` „Regeln für das Aussehen“).
- **`kettenglied`:** ein Glied, 6 bis 8 px lang, in zwei Ansichten: flach und von der Kante.
  - Das Spiel reiht die Glieder entlang der Kette auf, abwechselnd flach und Kante.
- **`mantel_feuer`, `mantel_eis`, `mantel_blitz`:** je eine Schleife aus 8 Bildern, die über der Kugel liegt.
  - Feuer: Flammen schlagen hoch, beim Rollen nach hinten gezogen.
  - Eis: Reif und kleine Eiszacken auf den Stacheln.
  - Blitz: Funken springen zwischen den Stacheln und zum Boden.
  - Zellen 64 × 64 mit der Kugel in der Mitte. Eine zweite Fassung für die fliegende Kugel mit Schweif nach hinten, Zellen 128 × 64, die Kugel rechts.

### 3.4 Spuren am Boden (Priorität 2)
Alle Spuren liegen flach am Boden, als perspektivische Ellipse 1 : 0,5, schräg von oben wie im Spiel.

- **`schleifspur`:** kachelbares Stück einer Spur, 32 px lang, die Kugel zieht nach rechts. Dazu drei Fassungen mit Element: Glut, Reif, verbrannte Funkenspur.
- **`krater`:** Einschlag der Kugel, drei Größen (Radius 40, 70, 120 Welteinheiten), je 6 Bilder: Aufbruch, Brocken fliegen, Staub legt sich. Das letzte Bild bleibt kurz liegen.
- **`erdspalt_ring`:** Erdspitzen brechen in einem Ring aus dem Boden (Hit 9), Radius 170, 8 Bilder.
- Vorhandene Techniken (`welle_boden`, `einschlag`, `wirbel`) darf Codex nennen statt neu zu zeichnen, wenn sie passen. Im README sagen, welche.

## 4. Abnahme
- Format im README mit PASS/FAIL je Punkt wie bisher. Einbau, Physik und Laufzeit prüft Claude.
- Die künstlerische Abnahme macht nur der Nutzer, im Spiel.
