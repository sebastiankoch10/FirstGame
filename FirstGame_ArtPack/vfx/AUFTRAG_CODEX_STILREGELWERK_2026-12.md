# Auftrag an Codex: alle Effekte nach dem Stilregelwerk (K46)

Stand 03.12.2026. Auftrag des Nutzers: Ein verbindliches visuelles Regelwerk, danach wird **jede** Fähigkeit des Spielers und **jede** Fähigkeit jedes Bosses einmal komplett danach überarbeitet, mit Tiefe. Das Regelwerk steht in `docs/Design/Visuelles Leitbild & Animation.md`, **Abschnitt 8 (Stilregelwerk)**. **Lies Abschnitt 8 vollständig, bevor du zeichnest**, dazu die Prüfliste in `docs/Design/Qualitätsstandard.md` 3a.

**Erst nach der Wahl des Nutzers beginnen:** Der Nutzer wählt eine von drei Fassungen des Farbsystems (A „Sonne“, B „Sternlicht“, C „Arkan“). Die gewählte steht danach in `docs/DECISIONS.md` und in Abschnitt 8.2. Bis dahin nichts zeichnen. Danach **sofort ausführen**, ohne Rückfrage, in der Reihenfolge unten.

## 1. Zusammenarbeit
- **Codex zeichnet alles Gestaltete:** Formen der Effekte, Partikelbilder, Einschläge, Schlagbögen, Geschosse, Figuren und Posen (Begleiter, Klone), auf Wunsch des Nutzers ein neues Drachenmodell.
- **Claude baut alles Technische:** Licht (weich, Obergrenzen), zentrale Farben, Ebenen und Zeichenreihenfolge, Tiefe (Höhe, Schatten, Bogen und Fall), Zeitablauf (Treffer synchron mit Schaden und Ton), Rangmuster, Einbau, Aufräumen, Tests.
- **Abstimmung** über `docs/HANDOFF.md`, `docs/LOG.md` (je Lieferung eine Zeile oben) und `docs/DECISIONS.md`. Lieferungen committet Codex selbst auf `entwicklung`, **ohne Push**.
- **Fremde, nicht committete Änderungen nicht überschreiben.** Vor dem Commit `git status` prüfen; nur eigene Dateien aufnehmen.
- Fehlt ein Bogen, behält das Spiel die bisherige Darstellung; Claude zeichnet keine Ersatzform. Was noch fehlt, steht in `docs/Bugs & Ideen.md` unter „wartet auf Codex“.

## 2. Technische Vorgaben (für jeden Bogen)
- **Ablage:** `FirstGame_ArtPack/vfx/stil_2026-12/<bereich>/<eintrag>/`, Bereiche `faehigkeiten`, `reaktionen`, `autohits`, `bosse`, `gegner`. Eintragsnamen klein, ohne Umlaute (`feuerball`, `held_hit3`, `drache_feuerstrahl`).
- **Drei Ebenen als drei Dateien** mit demselben Raster und demselben Ansatzpunkt: `<stufe>_ferne.png` (Dunst, Rauch hinten, Bodenmal, Krater), `<stufe>_kern.png` (die Form der Attacke), `<stufe>_naehe.png` (Funken, Brocken, Splitter, Glutwind vorn). `<stufe>` ist `stufe1`, `stufe6`, `stufe9` bei Fähigkeiten, sonst `bogen`.
- **Raster:** gleich große Zellen, jedes Bild in seiner Zelle, nichts über die Zellgrenze. **Zelle 512 × 512** (große Bossattacken 1024 × 1024). Maßstab: Eine Figur von 80 px Standhöhe im Spiel wäre in der Zelle 160 px hoch (doppelter Spielmaßstab, ein Maßstab im ganzen Bogen). Das Werkzeug verkleinert auf Spielgröße.
- **Spalten = Zeitablauf, 8 Bilder:** 1–2 Aufbau, 3–4 Treffer (**Spalte 3 ist das Trefferbild**), 5–8 Nachklang. Längen im Spiel nach Abschnitt 8.6.
- **Zeilen = Element**, Reihenfolge: neutral (Stahl), Feuer, Eis, Blitz, Natur/Gift, Arkan, Licht. Nur die Zeilen, die der Eintrag tragen kann; im README benennen. Farben nach der gewählten Fassung (Rampe Kern, Licht, Körper, Schatten je Element, Abschnitt 8.2). Das Spiel färbt über diese Rampe nach; helle Stellen werden Kern, dunkle Schatten.
- **Eigen und feindlich:** Eigene Effekte mit dem eigenen Akzent in Kern-Glanz und Funken; Gegner- und Bossattacken mit dem feindlichen Akzent in Schatten, Rauch und Funken. Eigene Bodeneffekte nie in der Formsprache gegnerischer Vorzeichen.
- **Nicht einzeichnen** (macht das Spiel): Bodenschatten, Flughöhe und Flugbogen, Lichtschein und Glühen um das Bild, Randlinien, flache Farbflächen.
- **Richtung:** gerichtete Effekte nach rechts; das Spiel dreht sie in der Bodenebene. Wo die Form beim Drehen falsch würde (Seitenansicht mit Höhe), zusätzlich `_oben` und `_unten`.
- **Figuren** (Begleiter, Klone, ein neuer Drache): Format der Bewegungsbögen, 8 Zeilen (unten, unten-links, links, oben-links, oben, oben-rechts, rechts, unten-rechts), Zellen 160 × 160, Füße auf Zeile 144; Stehen, Laufen (mindestens 6 Bilder), Angriff, Treffer, Tod.
- **Hintergrund wirklich transparent** (kein Weiß, kein Schachbrett, kein Schleier).
- **README je Ordner:** Zellgröße, Zahl der Spalten und Zeilen mit Element, Trefferbild, **Ansatzpunkt** (Bruchteile der Zelle: Abwurfpunkt, Mitte des Einschlags, Anfang des Strahls), was fehlt oder unsicher ist.

## 3. Lieferungen in der Reihenfolge der Überarbeitung
Für Fähigkeiten je Eintrag die Stufen 1, 6 und 9 (Rangmuster 8.7: Stufe 1 kompakt; Stufe 6 der große Sprung mit neuem Bestandteil; Stufe 9 die Haki-Fassung mit dunklen Blitzbögen und weißem Kern). Wirkung der Fähigkeiten: `docs/Systeme/Zauber & Passiva.md`.

**Block 2 – Fähigkeiten (24) und Reaktionen**
| Eintrag | Was zeichnen |
|---|---|
| Feuerball | Kugel mit Glutschweif; Einschlag mit Feuerzungen, Brandkrater, Glutfunken; Stufe 6 durchdringend mit Feuerwirbel beim Einschlag |
| Kettenblitz | Blitzbogen als Anfang-, Mittel- und Endstück; Einschlagstern; Stufe 6 Flächentreffer am Kettenglied |
| Frostnova | Eisring um die Figur, Kristalle brechen auf und kippen (darf nicht wie eine Gefahrenwarnung aussehen) |
| Sternenfall | fallender Stern, Einschlag mit Krater und Lichtsplittern; Stufe 6 viele Sterne im ganzen Bild |
| Gravitationsbrunnen | Sog: Wirbelboden, Trichter, einströmende Splitter |
| Sonnenurteil | Lichtsäule bzw. Lichtwirbel von oben, Einschlag |
| Klingenwirbel | kreisende Klingen, Wurf der Klingen beim Kombo-Abschluss |
| Bebenschritt | Bodenriss nach der Rolle mit aufsteigenden Steinen |
| Seelenernte | Seelen als kleine Lichter, Schwarm auf das Ziel |
| Glutspur | Feuerzungen der Spur, Brandmal |
| Frostlanze | Eislanze, Einschlag mit Splittern |
| Sturmtotem | Totempfahl mit Leuchtkopf, Blitzschläge vom Pfahl |
| Erneuerung | Heilschimmer an der Figur |
| Splitterschild | Barriere aus Splittern um die Figur |
| Lebensschild | Schildblase, Brechen des Schilds |
| Frosthauch | Frostaura um die Figur |
| Hirschgeist | Geisterhirsch als Begleiter (Figurformat) und sein Angriff |
| Lichtfee | Fee als Begleiterin (Figurformat) und ihr Zauber |
| Geisterschritt | Nachbild beim perfekten Ausweichen |
| Dornenwall | Dornen um die Figur |
| Kriegeratem | Aura beim Auslösen |
| Bollwerk | Schutzwall |
| Moosgolem | Golem aus Stein und Moos als Begleiter (Figurformat, mit Tod) und sein Schlag |
| Notwehr | Gegenschlag |
| Reaktionen (15) | je ein Bogen: Blizzard, Dampf, Erdung, Feuersturm, Gewitterwolke, Gletscher, Leerenblitz, Magma, Prisma, Richtspruch, Seelenbrand, Seelenfrost, Sonnenfeuer, Splitter, Überladung (Fusionen zeigen beide Fähigkeiten und ihre Reaktion, kein eigener Bogen) |

**Block 3 – Auto-Hits aller Klassen** (Katalog: `docs/Design/Klassen.md` 3): Held, Arkanistin (mit Fuchs), Waldläufer, Samurai je Hit 1–9 als Effektbogen mit Element-Zeilen; je Klasse die Entladung der Ladung und die Makellos-Formen (Strahl, Klon, Begleiter Falke, Phönix, Frostwolf, Sturmadler, Eisgolem, Meteorball, Titanenball, Zeitstillstand, Blitzschritt). Begleiter und Klone im Figurformat. Ersetzt die Bögen in `vfx/attacken_2026-12/`.

**Block 4 – Bosse** (Liste aus dem Code: `docs/Systeme/Bosskatalog.md`)
- Sumpfbehemoth: Giftgespucke, Säurepfützen, Packende Wurzeln, Pilzexplosion, Sumpfstampfer, Sumpfbrut, Giftatem, Sumpfwelle, Verfallsblüte.
- Zwillingshexen: Doppelte Geschosssalve, Rotierender Feuer-Eis-Ring, Meteoriten und Eissplitterregen, Verbindungsstrahl, Dualer Spiralwirbel, Kreuzschlag-Strahlen, Brennender Froststoß, Vereinigte Zonenflut, Duale Nova.
- Drache: Feuerstrahl (mit Geteiltem Atem), Feuerbogen, Magmaeruption (mit Flammenlabyrinth), Meteoritenregen, Bodeneinschlag, Flügelsturm, Void-Kugeln, Feuerwirbel (mit Feuerringen), Void-Salven. Der Drache ist nicht mehr geschützt: Ein neues Modell aus Teilen (Kopf, Hals, Körper, Flügel, Schweif, Beine) zeichnest du **nur auf Wunsch des Nutzers**.
- Minibosse: Waldwächter (Blitz, Lob), Runenwächter (Fächer, Ansturm, Ring, Blitz), Dornenhüter (Dornen, Fächer, Käfig).
- Je Hauptboss Kessel, Zwischenphase und Enrage (Behemoth Moorgift und „Moorgrab“, Zwillinge Feuer und Eis und „Ewige Sonnenwende“, Drache Feuer).
- Strahlen als Anfang-, Mittel- und Endstück; Flächen als Teile, die das Spiel aneinandersetzt (Mitte und Rand getrennt).

**Block 5 – Gegner:** Skelettkrieger (Hieb), Skelettspäher (Stich), Skelettwache (Bodenstoß), Waldfee, Waldschlange, Wald-Irrwisch mit Eliteform, Eliten (Sprungangriff, Giftlache).

## 4. Verbote
- Keine fremden Assets oder Stile kopieren. Terranigma nur als Vorbild für Bewegungsqualität; keine Octopath-Referenzen.
- Keine Spielwerte ändern (Schaden, Radien, Zeiten, Trefferflächen); kein Spielcode, keine GameMaker-Ressourcen, kein Import, kein Push.

## 5. Entscheidungen
Die Fassung wählt der Nutzer. Die künstlerische Abnahme macht nur der Nutzer. Kurzer Bericht an den Nutzer nach jedem Block.
