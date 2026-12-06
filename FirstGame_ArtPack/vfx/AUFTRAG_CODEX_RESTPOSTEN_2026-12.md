# Auftrag an Codex: Restposten Effekte und Figuren

Stand 06.12.2026, geschrieben von Claude für Codex. Drei kleine Posten, die nach dem Aufräumen der Effekte (Teil B) und dem Spieltest des Nutzers fehlen. Der große Auftrag ist `FirstGame_ArtPack/world3d/AUFTRAG_CODEX_WELT3D_LEVEL1_2026-12.md`; dessen Paket 1 hat Vorrang.

Format und Verbote wie in `AUFTRAG_CODEX_EFFEKTE_RAUM_2026-12.md`, Abschnitte 2, 5 und 6 (Grautreppe, 1 Kunstpixel = 2 × 2 Dateipixel, nichts hochskalieren, gelieferte Ordner nicht ändern, keine Spieldateien).

## 1. Figur „Uralter Golem“
- **Grund:** Seit 06.12. wird keine Figur mehr vergrößert. Der Uralte Golem (Ausbau der Fähigkeit Golem: „Gross; Wurzeln halten Gegner um ihn fest“, wirft Felsen) sieht deshalb aus wie der normale Moosgolem. Vorher zeichnete ihn das Spiel 1,5-fach vergrößert.
- **Gebraucht:** eine eigene, größere Figur im Format von `stil_2026-12/formen/moosgolem/` (dieselben fünf Dateien und Zustände, acht Richtungen, Farbe, Alpha 0/255).
  - Standhöhe etwa **132 Pixel** (Moosgolem 88). Zellen so groß wie nötig, Fußpunkt bei (0,5; 0,9).
  - Erkennbar derselbe Golem, aber älter und schwerer: mehr Moos und Wurzelwerk, Wurzeln an den Füßen, die in den Boden greifen. In der Größe gezeichnet, nicht hochskaliert.
  - Angriff: Spalte 2 ist der Wurf (beide Arme oben, Fels verlässt die Hand). Den Fels selbst nicht einzeichnen.
- **Ablage:** `FirstGame_ArtPack/vfx/stil_2026-12/formen/urgolem/`.

## 2. Gewitterwolke: Schläge nach Norden
- **Grund:** `reaktionen/gewitterwolke_schlag_schraeg/` zeigt Schläge nach unten und zur Seite. Steht das Ziel nördlich der Wolke (im Bild über ihr), muss das Spiel einen Bogen stark drehen; das sieht falsch aus.
- **Gebraucht:** derselbe Bogen für Ziele über der Wolke: drei Schrägen (20°, 40°, 60° gegen die Senkrechte) in zwei Längen (150 und 280 WE) und ein senkrechter langer Schlag nach oben, im selben Format (Zellen 1024 × 1024, Spalte 3 = Kontaktbild, Wolkenpunkt je Zeile in der README).
  - Der Schlag beginnt an der Unterseite der Wolke und läuft hinter ihr nach oben zum Ziel; das Stück an der Wolke läuft in Alpha aus.
- **Ablage:** `FirstGame_ArtPack/vfx/stil_2026-12/reaktionen/gewitterwolke_schlag_nord/`.

## 3. Symbol „Elementarpartikel“ für den Talentbaum
- **Grund (Wunsch des Nutzers, Spieltest 05.12.):** Die Zahl der Elementarpartikel steht künftig in einer Ecke des Talentbaums, „mit einem schönen runden Symbol“.
- **Gebraucht:** ein rundes Symbol in Farbe, Pixel-Art im Stil der Elementsymbole (`sprites/spr_elem_*`, 16 × 16 und 28 × 28):
  - zwei Größen, **28 × 28** und **16 × 16**, je einzeln gezeichnet;
  - neutral für alle sieben Elemente (kein einzelnes Element, kein Buchstabe, keine Zahl);
  - dunkler Rand und heller Kern, damit es auf dem Hintergrund des Talentbaums lesbar ist;
  - optional eine ruhige Schleife von 6 Bildern (Glanz wandert), wie bei den Elementsymbolen.
- **Ablage:** `FirstGame_ArtPack/ui/elementarpartikel/` mit `README.md`.

## 4. Bericht
- Je Posten ein Commit `[Codex] …` auf `entwicklung`, kein Push; eine Zeile oben in `docs/LOG.md`.
- Formatprüfung als PASS / FAIL, Einbau und Laufzeit als NOT RUN. Unklares in die README des Ordners schreiben.
