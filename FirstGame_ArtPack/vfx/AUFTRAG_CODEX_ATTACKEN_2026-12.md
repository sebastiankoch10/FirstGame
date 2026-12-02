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
