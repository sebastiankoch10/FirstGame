# Auftrag an Codex: Probelevel „Tempel (Probe)“ im neuen Grafikstandard

Stand 14.12.2026. Auftrag des Nutzers: „dass es kein Raster mehr gibt und quasi gemalt in Bildschirmauflösung … Tempel Level 2, das wird das Testlevel … dafür will ich 3 der neuen Bosse drin haben … und vielleicht noch 1 neues ausgearbeitetes Monster.“

**Worum es geht:** Der Nutzer erprobt einen neuen Grafikstandard. Alles wird gemalt und in Bildschirmauflösung gezeichnet, ohne Pixelraster. Die Probe läuft in einer eigenen Fassung des Tempels (Level 2). Überzeugt sie den Nutzer, wird das ganze Spiel umgestellt; dann folgen weitere Aufträge für alle übrigen Bilder.
Maßgeblich sind `docs/Design/Visuelles Leitbild & Animation.md` 4.4, `docs/Design/Leitbild.md` G8 und `docs/Design/Roadmap & Vertical Slice.md` K66.

**Sofort ausführen.** Arbeite die Schritte nacheinander ab, ohne weitere Rückfrage.
- **Einzige Ausnahme:** die Wahl des Monsterentwurfs in Schritt 2; die trifft der Nutzer.
- **Liefern:** nur Bilder und Lieferbeschreibung. Kein Spielcode, keine Änderung an `FirstGame.yyp`, kein Import.
- **K64 läuft weiter wie geplant:** Die fünf Bosse im Pixel-Standard braucht das normale Spiel weiter. Diese Lieferung kommt zusätzlich.

## Der neue Standard (verbindlich)
- **Malweise:** gemalt, malerisch-körperhaft.
  - **Referenz für Qualität, Licht und Malweise:** die Zusatzoptiken C vom 13.12. (Held, Waldläufer, Samurai in `FirstGame_ArtPack/characters/alternativen_animation_2026-12-13/`). Sie sind die Spielfiguren der Probe. Alles Neue muss neben ihnen wie aus einem Guss wirken.
  - RGBA mit weichen Kanten. Keine Palettenreduktion, kein Pixelraster, kein Nearest-Skalieren.
- **Ein Maßstab für alles: genau 2 Bildpixel je Spieleinheit** (`native_to_world: 0.5`).
  - Das gilt für jede Figur, jedes Teil, jeden Effekt und jedes Kleinteil, ohne Ausnahme je Figur.
  - Größenunterschiede entstehen nur durch die Größe in der Welt. Eine Figur, die heute 56 Einheiten hoch steht, ist etwa 112 Bildpixel hoch.
- **Licht und Schatten:**
  - Weiches Oberlicht wie bei den C-Optiken, keine harten farbigen Lichtkanten.
  - Kein gemalter Bodenschatten und keine Bodenfläche: Licht, Schatten und Farbstimmung legt das Spiel darüber.
- **Lesbarkeit auf dem Tempelboden:** Der Boden ist warm, steinern und grün überwachsen (`FirstGame_ArtPack/world3d/`, Tempel).
  - Klare Silhouette und genug Kontrast zum Boden. Gegner dürfen im Gedränge nicht im Boden verschwinden.
  - Körperbilder ohne Angriffseffekte: keine Schwungbögen, Funken oder Staubwolken in den Figurenbildern. Effekte nur auf eigenen Bildern.
- **Eigene Gestaltung:** Keine Kopien fremder Spiele oder Figuren. Referenzen gelten nur für Bewegung und Technik.

## Format
Wie die Lieferung vom 13.12., mit drei Verschärfungen.

**Ordner** `FirstGame_ArtPack/probe_tempel_2026-12/` mit:
- `quellen/` (Quellen und gespeicherte Prompts),
- `frames/<actor>/<action>/<direction>/00.png` …,
- `lieferung.json`,
- `vorschau.html`,
- `README.md`.

Den Ordner in `tests/tools/assets/art_paths.py` eintragen.

**Leinwand und Ursprung:**
- Je Figur eine gemeinsame Leinwand und ein gemeinsamer Ursprung für alle Bilder.
- Kein Bild einzeln an seine Bounding Box anpassen; innerhalb einer Folge bleibt der Maßstab gleich.

**Richtungen:**
- Gezeichnet werden unten, unten-links, links, oben-links und oben.
- Rechts, unten-rechts und oben-rechts spiegelt das Spiel als ganzes Bild um den Ursprung.
- Wer asymmetrisch ist (Waffe in einer Hand, einseitiger Schleier), bekommt alle acht Richtungen gezeichnet.

**Bildzahl:** 8 Bilder je Bewegung, wo unten nichts anderes steht.

**Verschärfungen gegenüber dem 13.12.:**
1. **Fußpunkte vermessen, nicht vorschlagen.** Der Ursprung ist der Bodenkontakt der Standpose. In `lieferung.json` steht dafür `origin_measured: true`.
2. **Trefferbilder festlegen.** Je Angriff stehen `windup`, `contact` und `recovery` als Bildnummern in der Datei, gegen die Bewegung geprüft (`contact_checked: true`).
3. **Ankerpunkte messen.** Wo Teile getrennt gezeichnet sind (Waffe, Glieder, Schleier, Einzelteile der Bosse), steht je Bild ein gemessener Anker in `anchors`. Nie `null` liefern.

**Prüfung:** ein Formatprüfer für diesen Ordner (nach dem Muster von `tests/tools/characters/alternate_delivery.py --check-export`). Er prüft die vollständige Bildmatrix, gemeinsame Leinwände, Transparenz, den Maßstab 0,5 und die Vollständigkeit von Ursprung, Trefferbildern und Ankern. Das Ergebnis steht im README als PASS / FAIL.

## Schritt 1: Kleinteile
- **Bestandsaufnahme selbst machen:** alles, was im Tempel liegt, fällt oder aufgesammelt wird. Das sind Truhen (`ObjectChest`, `spr_fg_chest`), die Magnetkugel (`ObjectMagnetOrb`), Laufaufnahmen (`ObjectRunPickup`), Erfahrung, Münzen und Elementaufnahmen (`spr_elem_pickup_mask`). Die Liste mit heutiger Größe und heutigen Zuständen kommt in `lieferung.json`.
- **Neu zeichnen:** jedes Kleinteil im neuen Standard, in derselben Weltgröße und mit denselben Zuständen wie heute (zum Beispiel Truhe zu und offen, Funkeln).

## Schritt 2: ein neues Hordenmonster (der Nutzer wählt)
- **Rolle:** ein neuer Nahkämpfer, der in Gruppen kommt.
- **Ort:** Er gehört in den Tempel. Der ist warm und trocken, offene Höfe, vom Wald zurückerobert, gleiche Baukunst wie die Ruinen im Wald.
- **Größe:** Standhöhe etwa 56 Spieleinheiten wie die heutigen Skelette, also etwa 112 Bildpixel.
- **Entwürfe:** drei Entwürfe auf einem Bogen, je von vorn, von der Seite, von hinten und in einer Angriffspose.
  - Ablage: `FirstGame_ArtPack/probe_tempel_2026-12/entwuerfe/monster_entwuerfe.png`.
  - Dem Nutzer zeigen und ihn einen wählen lassen. Danach ohne weitere Rückfrage ausarbeiten.
- **Bewegungen:**
  - `idle` und `walk`;
  - `attack` mit Ausholen, Schlag und Nachschwingen;
  - `hurt` und `death`.
- **Gewicht:** Körper, Stoff und Anhänge schwingen nach, so wie bei den C-Optiken.

## Schritt 3: drei Bosse im neuen Standard
**Bosse:** die Seidenkönigin (`court_silk`), die Glasheilige (`court_glass`) und die Aschebraut (`court_ash`).
- Gestalt und Angriffe sind die aus `docs/Design/Boss-Design.md` und K64.
- Mit einem Boss erst beginnen, wenn seine K64-Fassung fertig ist.
- Weltgröße wie in K64.

**Gleicher Aufbau wie die K64-Fassung**, damit die Spiellogik unverändert bleibt:
- dieselben Posen, Einzelteile und Effektbilder (`spr_boss_court_<key>`, `_parts`, `_fx`);
- dieselbe Reihenfolge der Unterbilder;
- dieselben Ursprünge und Anker, nur im neuen Maßstab.

In `lieferung.json` steht je Bild, welches K64-Bild es ersetzt.

**Mehr Bewegung ist erwünscht:**
- Wo die K64-Fassung zwischen wenigen Posen springt und das im neuen Standard steif wirkt, liefere Zwischenbilder.
- Schreibe in `lieferung.json`, wohin sie gehören. Zeiten und Trefferflächen der Spiellogik ändern sich dadurch nicht.

**Angriffsformen (`_fx`):**
- im neuen Standard, aus Stücken im Raum mit den Ebenen fern, Kern und nah (Visuelles Leitbild 8.3, 8.4);
- Farbgebung nach derselben Konvention wie in K64, damit die Gefahrenfarben aus `docs/Systeme/Telegraphs & Gefahrenflächen.md` weiter gelten;
- die Warnflächen am Boden zeichnet das Spiel selbst, nicht malen.

## Nicht Teil dieses Auftrags
- **Spielfiguren:** liegen seit dem 13.12. vor. Griffanker des Morgensterns misst Claude beim Einbau.
- **Arkanistin und Fuchs:** eine gemalte Fassung kommt erst nach der Probe.
- **Startwaffen, Fähigkeiten und ihre Effekte:** baut Claude.
- **Menüs und Anzeigen, die 3D-Welt, Spielcode, Import:** gehören nicht dazu.

## Reihenfolge und Abgabe
1. Kleinteile und Monsterentwürfe,
2. Monster ausarbeiten,
3. Seidenkönigin,
4. Glasheilige,
5. Aschebraut.

**Abgabe je Schritt:**
- Jeder Schritt wird einzeln geliefert und committet (`[Codex] Probelevel: …`).
- Im README stehen das Ergebnis des Formatprüfers (PASS / FAIL) und was technisch geprüft wurde.
- Die Doku nach AGENTS.md „Schreiben“ nachziehen.

**Prüfer:** `visual-qa` sieht die bewegten Vorschauen durch, auf dem günstigen Modell (AGENTS.md „Vor dem Commit“). Eine künstlerische Freigabe gibt nur der Nutzer.
