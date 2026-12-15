# Aufgehoben am 15.12.2026 · K67 · Umzeichnung der Sprites

**Dieser frühere Auftrag ist beendet.** Der Nutzer möchte die Bildschirmauflösung der Probe mit den vorhandenen Sprites auf das Spiel übertragen. Für den Probebogen steht kein OK mehr aus. Die folgenden Arbeitsschritte sind historisch. Aktuell gilt [Visuelles Leitbild & Animation, Abschnitt 4.5](../docs/Design/Visuelles%20Leitbild%20%26%20Animation.md).

## Frühere Fassung vom 14.12.2026

Stand 14.12.2026. Der Nutzer hat das Probelevel gespielt und sagt: „Der neue Sprite von der Arkanistin gefällt mir am besten. Ich glaube, zu dem Grafikstil möchte ich gehen, und ansonsten alles so, wie es im Probe-Level ist, auf die anderen Level angewendet.“ Auf Rückfrage hat er gewählt: Pixel-Art wie die Arkanistin, in ihrer Pixelgröße.

**Worum es geht:** Der gemalte Stil ohne Raster aus der Probe wird nicht übernommen. Das ganze Spiel bekommt die Machart der Arkanistin A „Sternengärtnerin“ mit Fuchs. Die neuen Gegner und Bosse der Probe kommen ins Spiel. Dafür setzt Codex alle gemalten Bilder in diese Machart um.
Maßgeblich sind `docs/Design/Visuelles Leitbild & Animation.md` 4.5, `docs/Design/Leitbild.md` G8 und `docs/Design/Roadmap & Vertical Slice.md` K67.

**Sofort ausführen.** Arbeite die Schritte nacheinander ab, ohne weitere Rückfrage.
- **Einzige Ausnahme:** Den Probebogen in Schritt 1 zeigst du dem Nutzer. Nach seinem OK läuft alles Weitere ohne Rückfrage.
- **Liefern:** nur Bilder und Lieferbeschreibung. Kein Spielcode, keine Änderung an `FirstGame.yyp`, kein Import. Den Einbau macht Claude.

## Die Machart (verbindlich)
- **Referenz:** Arkanistin A und Fuchs A in `FirstGame_ArtPack/characters/alternativen_animation_2026-12-13/` (`frames/arcanist/`, `frames/fox/`). Alles Neue muss neben ihr wie aus einem Guss wirken: gleiche Pixelgröße, gleiche Kantenhärte, gleiche Art von Licht und Farbtiefe.
- **Pixelgröße: ein Bildpixel je Spieleinheit** (`native_to_world: 1`), wie bei der Arkanistin. Jedes Bild wird in seiner Endgröße gezeichnet. Das Spiel skaliert nicht, weder hoch noch herunter, auch nicht je Gegnerrolle.
- **Feste Palette je Figur:** Eine Figur nutzt eine gemeinsame Palette über alle ihre Bilder.
  - Spielfiguren und Bosse: höchstens 128 Farben (wie die Arkanistin).
  - Gegner, Teile, Effektstücke und Kleinteile: höchstens 64 Farben (wie der Fuchs).
- **Harte Transparenz:** Alpha nur 0 oder 255. Keine weichen Kanten nach außen, keine halbtransparenten Säume.
- **Sauber gesetzt, nicht nur verkleinert:** Ein verkleinertes und auf eine Palette gerechnetes Gemälde reicht nur, wenn es neben der Arkanistin gleichwertig aussieht. Konturen, Gesichter, Hände, Waffen und Glanzlichter werden in der Endgröße sauber gesetzt. Es gibt keine Einzelpixel-Krümel, kein Rauschen und keine abgerissenen Linien.
- **Licht:** weiches Oberlicht wie bei der Arkanistin. Kein gemalter Bodenschatten und keine Bodenfläche; Licht und Schatten legt das Spiel darüber.
- **Lesbarkeit:** Das Bild braucht eine klare Silhouette mit genug Kontrast zum Boden. Der Laubpavian muss sich im Rudel vom Helden abheben (Befund der Probe: beide waren rotbraun). Die Aschebraut braucht genug Kontrast vor warmem Fackellicht.
- **Eigene Gestaltung:** Gestalt, Bewegung und Ausdruck jeder Figur bleiben die der gemalten Vorlage; es wird nichts neu erfunden. Keine Kopien fremder Spiele oder Figuren.

## Format
Wie die Lieferungen vom 13.12. und 14.12., mit denselben Bildmatrizen.

**Ordner** `FirstGame_ArtPack/pixel_umstellung_2026-12/` mit:
- `quellen/`,
- `frames/<actor>/<action>/<direction>/00.png` …,
- `lieferung.json`,
- `vorschau.html` (Wiedergabe neben der Arkanistin A im selben Maßstab),
- `README.md`.

Den Ordner in `tests/tools/assets/art_paths.py` eintragen.

**Gleiche Matrix wie die Vorlage:** Es gelten dieselben Figuren, Folgen, Richtungen, Bildzahlen und Bildnummern wie in der jeweiligen gemalten Lieferung. So bleiben Trefferbilder, Übergänge und Spiellogik gleich. In `lieferung.json` steht je Bild, welches gemalte Bild es ersetzt.

**Leinwand, Ursprung, Anker:**
- Je Figur gibt es eine gemeinsame Leinwand und einen gemeinsamen Ursprung.
- Ursprung, Trefferbilder (`windup`, `contact`, `recovery`) und Anker übernimmst du aus der Vorlage, umgerechnet auf `native_to_world: 1`. Nach dem Zeichnen misst du sie neu nach (`origin_measured`, `contact_checked`, Anker nie `null`).

**Prüfung:** ein Formatprüfer für diesen Ordner nach dem Muster von `tests/tools/characters/alternate_delivery.py --check-export`. Er prüft:
- die vollständige Matrix gegen die Vorlage;
- gemeinsame Leinwände;
- Alpha nur 0/255;
- Farbzahl je Figur höchstens 128 bzw. 64;
- `native_to_world` 1;
- die Vollständigkeit von Ursprung, Trefferbildern und Ankern.

Das Ergebnis steht im README als PASS / FAIL.

## Schritt 1: Probebogen (dem Nutzer zeigen)
- Auf einem Bogen neben der Arkanistin A im selben Maßstab: Held C, Laubpavian und Seidenkönigin, je Standbild unten und ein Angriffsbild.
- Ablage: `FirstGame_ArtPack/pixel_umstellung_2026-12/probebogen.png`, dazu eine Fassung in 400 % ohne Glättung.
- Nach dem OK des Nutzers geht es ohne weitere Rückfrage weiter.

## Schritt 2: Spielfiguren
- Vorlage: Held C (mit Griff), Waldläufer C und Samurai C aus `FirstGame_ArtPack/characters/alternativen_animation_2026-12-13/`, alle Folgen, alle fünf gezeichneten Richtungen.
- Standhöhen wie bisher: Held 84, Waldläufer 80, Samurai 84 Spieleinheiten, also genau so viele Bildpixel.
- Morgenstern: Kugel (acht Drehbilder) und zwei Kettenglieder in derselben Machart. Der Griffanker wird je Bild gemessen.
- Arkanistin und Fuchs bleiben, wie sie sind.

## Schritt 3: Laubpavian
- Vorlage: Entwurf 02 aus `FirstGame_ArtPack/probe_tempel_2026-12/`, alle Folgen und Richtungen, acht Bilder Schlag mit Kontakt in Bild 04.
- Größe: die Weltgröße der Probe-Lieferung, also jedes Maß in Bildpixeln halbiert. Es gibt eine Größe für alle Rollen.
- Farbe so wählen, dass er sich vom Helden abhebt (siehe Lesbarkeit).

## Schritt 4: Hofbosse
- Seidenkönigin, Glasheilige und Aschebraut aus `FirstGame_ArtPack/probe_tempel_2026-12/`: je vier Hauptposen, vier Übergänge, vier Teile und vier Effektstücke mit den Ebenen fern, Kern und nah.
- Weltgröße wie in der Probe-Lieferung (Maße halbiert).
- Die Effektstücke bleiben am Bosskörper. **Die Angriffe selbst** (Fäden, Strahlen, Bögen, Gefahrenflächen) sind nicht Teil des Auftrags. Boss-Attacken werden 3D (`docs/Design/Boss-Design.md` E3).

## Schritt 5: Kleinteile
- Vorlage: die Kleinteile der Probe (Truhe zu und offen, Magnet, Trank, Bombe, Erfahrung, Funkeln, Elementaufnahmen).
- Größen wie in der Probe-Lieferung (Maße halbiert), dieselben Zustände.

## Nicht Teil dieses Auftrags
- Arkanistin und Fuchs: sind schon fertig.
- Boss-Attacken: werden 3D, gemacht vom Nutzer.
- Fähigkeiten, Startwaffen-Effekte, Menüs, Anzeigen, die 3D-Welt, Spielcode, Import: Das macht Claude bzw. es bleibt, wie es ist.
- Abbau der Probe und der gemalten Bilder: macht Claude nach dem Einbau.

## Reihenfolge und Abgabe
1. Probebogen,
2. Spielfiguren,
3. Laubpavian,
4. Hofbosse,
5. Kleinteile.

**Abgabe je Schritt:**
- Jeder Schritt wird einzeln geliefert und committet (`[Codex] Pixel-Umstellung: …`).
- Im README stehen das Ergebnis des Formatprüfers (PASS / FAIL) und was technisch geprüft wurde.
- Die Doku nach AGENTS.md „Schreiben“ nachziehen.

**Prüfer:** `visual-qa` sieht die bewegten Vorschauen neben der Arkanistin durch, auf dem günstigen Modell. Eine künstlerische Freigabe gibt nur der Nutzer.
