# Auftrag an Codex: Attacken aller Klassen in 3D (Posen und Effekte)

Stand 02.12.2026. Auftrag des Nutzers: „Für alle Auto-Hits und die großen Kombo-Dinger coole eigene Animationen, und die sollen alle so 3D aussehen … bei allen, auch Samurai. Du (Claude) arbeitest die Attacken aus, Codex zeichnet sie.“ Claude hat die Attacken ausgearbeitet in `docs/Design/Klassen.md`, Abschnitt „Auto-Hits 1–9 und Entladungen aller Klassen“. **Lies diesen Abschnitt vollständig; er ist die Vorlage für jedes Bild.**

**Sofort ausführen**, ohne Rückfrage. Nur Bilder liefern: kein Spielcode, keine GameMaker-Ressourcen, kein Import, kein Git-Push. Claude baut alles danach ein, mit Mechanik, Trefferzeit und Ton.

**Verhältnis zum ersten Auftrag** (`FirstGame_ArtPack/characters/AUFTRAG_CODEX_HELD_UND_FUCHS_2026-12.md`): Figuren und Bewegung kommen aus dem ersten Auftrag. Für die Auto-Hits und Effekte gilt **dieser Auftrag und der Katalog in `Klassen.md`**; die kurze Hit-Liste dort ist dadurch ersetzt. Läuft der erste Auftrag schon, zuerst dessen Schritte 1 und 2 beenden, dann hier weitermachen.

## 1. Posen der Figuren für die Auto-Hits
Format wie die Bewegungsbögen: 8 Zeilen (unten, unten-links, links, oben-links, oben, oben-rechts, rechts, unten-rechts), Zellen 160 × 160, Füße auf Zeile 144, ein Maßstab je Bogen. Je Hit 4–6 Posen (Ausholen, Treffer, Nachschwingen). Keine Effekte im Körperbild, nur Schmierbilder an der Waffe.
- **Held mit Morgenstern:** Hits 1–9 (Ordner aus dem ersten Auftrag).
- **Arkanistin und Fuchs:** Hits 1–9 (Ordner aus dem ersten Auftrag).
- **Waldläufer:** Hits 7–9 neu. Stil und Maßstab wie die vorhandene Figur in `FirstGame_ArtPack/characters/entwuerfe_2026-11/waldlaeufer/`. Ablage `FirstGame_ArtPack/characters/hits_2026-12/waldlaeufer/hit7.png` bis `hit9.png`.
- **Samurai:** Hits 7–9 neu. Stil und Maßstab wie `FirstGame_ArtPack/characters/samurai_animation_drafts_2026-11/`. Ablage `.../hits_2026-12/samurai/hit7.png` bis `hit9.png`.
- **Entladungen:** je Klasse eine Pose für die Entladung der Ladung und eine für die Makellos-Entladung, 4–6 Posen, 8 Richtungen: `entladung.png`, `makellos.png`.

## 2. Effekte (das Wichtigste)
**Wie die 3D-Effekte des Drachen** (Feuertornado, Erdwelle, fliegender Flammenatem). Jeder Effekt hat:
- eine ferne Lage (klein, dunkel, langsam), einen leuchtenden Kern und eine nahe Lage (groß, hell, kurze Spuren);
- Höhe und einen Schatten am Boden;
- perspektivische Ellipsen statt flacher Kreise.

Der Morgenstern ist eine Kugel mit Glanzlicht und Stacheln. Orbs haben Kern, Hof und Funkenschweif. Wind läuft auch als liegender Tornado. Die Regeln dazu stehen im Katalog.
- **Je Klasse und Hit 1–9 ein Effektbogen:** Effekt ohne Figur, transparenter Hintergrund, Zellen 192 × 192 (größere Effekte 256 × 256), 6–10 Bilder über die Zeit.
  - **Gerichtete Effekte** (Schläge, Würfe, Schüsse, Schnitte) in 8 Zeilen für die 8 Richtungen.
  - **Runde Effekte** (Krater, Ringe, Säulen, Einschläge) in einer Zeile.
  - **Element:** zusätzlich zur neutralen Fassung je eine Zeile **Feuer, Eis, Blitz** (Farbe und Zusatz; die Form bleibt).
- **Entladungen:** je Klasse die Entladung der Ladung (neutral plus Feuer, Eis, Blitz) und die vier Makellos-Formen aus dem Katalog: Strahl, Klon, Begleiter (Falke, Phönix, Frostwolf, Sturmadler, Eisgolem), Meteorball, Titanenball, Zeitstillstand, Blitzschritt.
  - Begleiter und Klone als eigene Figur mit Laufen und Angriff in 8 Richtungen, Zellen 160 × 160.
  - Strahlen als Anfang-, Mittel- und Endstück, damit Claude sie in jede Länge setzen kann.
- **Ablage:** `FirstGame_ArtPack/vfx/attacken_2026-12/<klasse>/hit<n>.png`, `entladung_<element>.png`, `makellos_<element>.png`. Ordner `held`, `arkanistin`, `waldlaeufer`, `samurai`; Elemente `neutral`, `feuer`, `eis`, `blitz`.

## 3. Readme
`FirstGame_ArtPack/vfx/attacken_2026-12/README.md`, je Bogen:
- Zellgröße, Zahl der Bilder und Reihenfolge der Zeilen;
- **welches Bild der Treffer ist**;
- wo der Ursprung liegt (z. B. Hand der Figur, Mitte des Einschlags, Anfang des Strahls);
- was fehlt oder unsicher ist.

Kurzer Bericht an den Nutzer am Ende.

## 4. Nachlieferung (03.12.2026, nach dem Einbau durch Claude)
Die Lieferung vom 03.12. ist eingebaut (Held, Arkanistin mit Fuchs, Hit-Posen, Effekte mit Element-Zeilen). Folgende Bögen ließen sich nicht verwenden oder fehlen. **Sofort ausführen**, ohne Rückfrage; Regeln wie oben (nur Bilder, transparenter Hintergrund, kein Code, kein Push).

**Für alle Bögen gilt zusätzlich**, weil die Lieferung hier abwich:
- echtes Raster: jede Pose in ihrer Zelle, Zellen gleich groß, kein Bild über die Zellgrenze;
- ein Maßstab im ganzen Bogen (Zeilen nicht unterschiedlich groß);
- Zeilen in der vorgegebenen Richtungsfolge (unten, unten-links, links, oben-links, oben, oben-rechts, rechts, unten-rechts) und so beschriftet, wie sie gezeichnet sind;
- Hintergrund wirklich transparent (kein Weiß, kein Schachbrettmuster, kein Schleier);
- die gewählte Figur (Held Entwurf 1, Arkanistin mit Fuchs Entwurf 3), Waldläufer und Samurai im Spielaussehen.

| Bogen | Problem der Lieferung | Ablage |
|---|---|---|
| Effekt Arkanistin Hit 9 (Kometenfall) | weißer Hintergrund | `vfx/attacken_2026-12/arkanistin/hit9.png` |
| Effekt Waldläufer Hit 4 (Pfeilhagel) | weißer Hintergrund | `vfx/attacken_2026-12/waldlaeufer/hit4.png` |
| Waldläufer-Entladung | Landschaftsbild statt Effektbogen | `vfx/attacken_2026-12/waldlaeufer/entladung.png` |
| Samurai-Makellos | Figur und Schleier im Effekt | `vfx/attacken_2026-12/samurai/makellos.png` |
| Posen Arkanistin Hit 5 und 9 | zeigen Entwurf 2 statt Entwurf 3 | `characters/hits_2026-12/arkanistin/hit5.png`, `hit9.png` |
| Arkanistin Drehen | 4 × 6 statt 8 Zeilen × 2 Posen | `characters/held_fuchs_2026-12/arkanistin/drehen.png` |
| Arkanistin Landen | 5 × 4 statt 8 Zeilen × 2 Posen | `characters/held_fuchs_2026-12/arkanistin/landen.png` |
| Fuchs je Hit | fehlen (im Spiel Sprung und Schweifgeste als Ersatz) | `characters/held_fuchs_2026-12/fuchs/hit1.png` bis `hit9.png` |
| Waldläufer und Samurai Hits 1–6 | nur Übersichten, mit Kapuze bzw. rotem Gewand statt Spielaussehen | `characters/hits_2026-12/<klasse>/hit1.png` bis `hit6.png` |
| Entladung und Makellos aller Klassen als Posen | Übersichten zeigen andere Figuren | `characters/hits_2026-12/<klasse>/entladung.png`, `makellos.png` |
| Begleiter und Klone der Makellos-Formen | fehlen als eigene Figuren | `vfx/attacken_2026-12/begleiter/<name>/laufen.png`, `angriff.png` |

Die Liste steht auch in `docs/Bugs & Ideen.md` („Codex-Bögen, Lücken nach dem Einbau“). Am Ende die Readmes der Ordner ergänzen und kurz an den Nutzer berichten.
