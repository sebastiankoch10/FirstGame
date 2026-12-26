---
tags: [design, verbindlich, vfx, audio, faehigkeiten, progression]
updated: 2026-12-26
status: verbindlich (Fachgebiet Fähigkeiten-Inszenierung, Effekte, visuelle Progression, Ton)
---
# Fähigkeiten, VFX & Audio

Rang 2 unter [[Leitbild]]. Darstellungsregeln (Pixelraster, Animation): [[Visuelles Leitbild & Animation]]. Lesbarkeit und Hierarchie: [[Kampf & Begegnungen]] Abschnitt 8. Technik: [[Technische Architektur]].

## 1. Fähigkeiten als mehrphasige audiovisuelle Ereignisse

**Ist:** Viele Fähigkeiten folgen dem Muster „auslösen, Sprite erscheint, fliegt in eine Richtung“.

**Soll:** Eine Fähigkeit ist ein zusammenhängendes Ereignis aus Phasen. Nicht jede braucht alle.

| Phase | Inhalt | Beispiel-Ton |
|---|---|---|
| 1 Vorbereitung | Körper bzw. Waffe richtet sich aus | Rascheln, Klick |
| 2 Aktivierung | Rune, Zeichen, Mechanik startet | Auslöseton |
| 3 Aufladung | Energie sammelt sich (wächst, pulsiert) | ansteigendes Summen |
| 4 Freisetzung | Entladung, Rückstoß, Mündungsblitz | Knall, Zischen |
| 5 Flug oder Ausbreitung | Projektil mit Spur, Welle, Strahl | Flug-Loop (leise) |
| 6 Einschlag | Treffer-Effekt, Licht, Materialreaktion | Einschlag nach Material |
| 7 Sekundäreffekte | Splitter, Brand, Kette, Bodenfeld | Knistern |
| 8 Abklingen | Nachglühen, Rauch, Verblassen | Ausklang |

**Pflichtphasen je Art:**

| Art | Pflicht | Regel |
|---|---|---|
| Automatischer Grundangriff (Pfeil, Kristallprojektil, Hieb) | 4, 5, 6 | Höchstens 1–2 Vorbereitungsframes, **kein zusätzlicher Verzug**. Der Angriffstakt bleibt unverändert. |
| Kombo-Finisher (Sternenorb, Pfeilhagel, 3. Hieb) | 1, 4, 6, 8 (+3/7 je nach Fähigkeit) | Die Inszenierung darf länger sein, solange der Gameplay-Takt gleich bleibt. Vorbereitung läuft parallel zur Bewegung. |
| Aktive Zauber (automatisch) | 2, 4, 6 (+5/7) | Sofort als **dieser** Zauber erkennbar (Form, Farbe, Ton) |
| Bossangriffe | 1, 3 (Warnung), 4, 6, 8 | Warnregeln aus [[Kampf & Begegnungen]] |

- **Synchronität (G1):**
  - Alle Phasen hängen an einer Zeitachse (Attack Timeline, siehe [[Technische Architektur]]).
  - Gameplay-Ereignisse (Hitbox an/aus, Projektil erzeugen), Effekte und Ton werden aus derselben Zeitachse ausgelöst.
  - Ein Effekt läuft nie „nebenher“ mit eigenem Timer.

**Beispiele zur Verdeutlichung** (keine Implementierungsaufträge):
- **Schusswaffe:** ausrichten, mechanischer Klick, kurzes sichtbares Laden, Energie an der Mündung, Freisetzung, kontrollierter Rückstoß, dezente Flugspur, Einschlag mit Partikeln, Licht und Ton.
- **Artillerie:** ballistische Bahn mit Bodenschatten, sichtbarer Einschlagszeitpunkt, danach ein Bodeneffekt.

## 2. VFX-Philosophie

**Ist:**
- Viele Zauber wirken zu groß, zu massiv und wie einzelne zusammenhängende Sprite-Blöcke.
- Technisch: ein 4-Frame-Sprite, das auf den Radius gestreckt wird (`spell_fx_draw`), dazu Vektorkreise und -linien.
- Die Partikel sind Vektorformen (`spell_vfx`).

**Soll:** feiner, lebendiger, dynamischer, hochwertiger, ohne die Pixel-Art-Identität zu verlieren.

1. **Effekte sind zusammengesetzt**, wirken aber als **ein** Pixel-Art-Element. Bausteine (Kombination je Effekt):
   - **Kern:** animiertes Sprite auf dem Sprite-Raster;
   - **Detail:** feine Pixelpartikel, Funken, Verästelungen in der Pixelgröße der Figuren;
   - **Licht:** additiver Lichtpuls bzw. Glühen auf der weichen Ebene, plus Weltlicht;
   - **Spur:** dynamische Trail-Linie aus Pixelsegmenten;
   - **Einschlag:** kurzer Blitz, Ring, Bodenkontakt;
   - **Nachglühen:** abklingende Partikel bzw. Bodenmal.
2. **Kohärenz:**
   - Alle Bausteine eines Effekts teilen Palette, Rhythmus und Richtung.
   - Partikel folgen der Bewegung des Kerns (keine beliebig verstreuten Punkte).
3. **Lebendigkeit durch Zeit, nicht durch Fläche:** Energiefluktuation, leuchtendes Vibrieren, wechselnde Intensität, Verformung über die Zeit.
4. **Pixel-Treue:**
   - Kein Strecken eines Sprites auf beliebige Größen. Ein Effekt hat **Größenvarianten** oder wird aus Bausteinen aufgebaut.
   - Vektorformen werden durch Pixel-Sprites ersetzt oder auf das Raster gelegt.
5. **Elementsprache** (Farben seit 03.12.2026 ersetzt durch [[Visuelles Leitbild & Animation]] 8.2; Form und Bewegung gelten weiter) (Auftrag 22.11.: Elemente sofort erkennbar, egal ob Schwert, Projektil oder Zauber):

   | Element | Farbe (Richtung) | Form | Bewegung |
   |---|---|---|---|
   | Feuer | Orange bis Gelb, dunkelroter Rand | Zungen, Funken | aufsteigend, flackernd |
   | Eis | Weiß bis Cyan | Kristalle, Splitter | starr, dann splitternd |
   | Blitz | Weiß bis Hellblau oder Violett | Zickzack, Verästelung | sprunghaft, extrem kurz |
   | Gift/Natur | Grün | Blasen, Ranken | wabernd |
   | Leere (Void) | Violett bis Schwarz | Sog, Ringe | nach innen |
   | Arkan | Blau bis Violett | Runen, Kreise | rotierend |
   | Physisch | Weiß bis Stahl | Verwischungsbogen, Staub | Schwung |

   Statuseffekte bleiben in der Monster-Silhouette. ~~Ohne deckenden Farbüberzug (Auftrag 22.11.)~~ **Seit 05.12. (Nutzer: „komplett blau … dass ich sehe, der Mob ist eingefroren, das muss viel deutlicher sein“):** Ein Zauberzustand färbt den ganzen Körper in seinem Element (Verlauf über die Helligkeit, Umriss bleibt dunkel), eingefrorene Gegner sind ganz hellblau und halten ihr Bild an. Blitz (in „Sternlicht“ ebenfalls blau-weiß) zuckt an und aus und unterscheidet sich so von Eis, Feuer glüht und atmet, Eis steht still. Der Abschlusstreffer, der den Zustand verbraucht, lässt den Körper kurz weiß aufblitzen und anschwellen, ein kleiner Funkenstoß im Element des Zustands springt ab ([[Progression & Builds]], Reaktionen).

### Bausteine des Grafik-Overhauls (seit 26.11. abends)
Aufbau eines Angriffs in fünf Phasen (Sammeln, Zünden, Tragen, Einschlagen, Nachglühen) nach [[Visuelles Leitbild & Animation]] 7.2. Gemeinsame Bausteine statt Einzelanfertigungen (Säule 8):
- **Pixelpartikel** (`scripts/fx_particles`): Pool 420 / 1.000 / 1.800 je Effektqualität; Farbverlauf über die Lebenszeit je Element (heißer Kern, Körper, dunkler Rand, Rauch); Formen Pixel, Speed-Line, Kristallsplitter, flackernde Glut, Rauchwolke, Kernblitz. Ebene „beleuchtet“ (Staub, Asche, Rauch, Bodenmale) oder „selbstleuchtend“ (Feuer, Funken, Magie).
- **Zusammengesetzte Bausteine:** `fxp_impact` (Einschlag), `fxp_trail` (Spur), `fxp_aura` (Aura), `fxp_gather` (Einströmen), `fxp_flame_line` (Flammen entlang eines Strahls), `fxp_decal` (Brand- und Frostmal).
- **Nachbearbeitung** (`scripts/render_fx`): `fx_shock` (Druckwelle), `fx_heat_line` / `fx_heat_disc` (Hitzeflimmern), `fx_scene_tint` (Farbumschlag), `fx_aberration` (Farbversatz). Alle rein visuell, skaliert über „Effektqualität“ und „Lichtblitze“.
- **Angriffsdekor** (`scripts/fx_attacks`) liegt auf der Weltebene; Funken in deckenden Gefahrenflächen liegen auf der Ebene `FXP_TOP` über der Füllung und unter jeder Warnung. ~~Die Gefahrenfläche selbst (Warnung, Strahl mit Rändern) bleibt unverändert.~~ Gefahrenflächen dürfen seit der Ergänzung vom 26.11. abends neu gestaltet werden (Feuerstrahl: `vfx_beam_fire_hd`); seit 27.11. gilt dafür [[Kampf & Begegnungen]] 5.0.

### Dynamisches Licht für mächtige Angriffe (Phase 2A, seit 26.11.)
- **Seit 26.11. abends (Grafik-Overhaul) verstärkbares Weltlicht** ([[Visuelles Leitbild & Animation]] 7): Die Umgebung ist dunkler, und jede Flamme, jeder Zauber und jedes Projektil beleuchtet Boden und Figuren farbig. Besondere Angriffe heben sich zusätzlich durch Blitz, Farbumschlag, Glühen und Druckwelle ab. *Ersetzt: „Die normale Beleuchtung bleibt zurückhaltend“.*
- **`light_flash`** (`scripts/atmosphere`) wird immer am Schadensereignis ausgelöst. Er besteht aus drei Teilen:
  - einer starken, kurzen Lichtquelle;
  - einem additiven Glanz auf der Welt;
  - bei Bedarf einer kurzen Anhebung der Umgebungsdunkelheit (`lift`).
- **Zuordnung:**
  - Blitze: weiß-blauer Impuls mit Anhebung.
  - Große Bossflächen: Element-Blitz ohne bzw. mit wenig Anhebung.
  - Kleine Flächen: weiter `light_pulse`.
  - Feueratem: warmer Blitz am Maul beim Zünden, davor steigt das Licht am Maul mit der Aufladung.
  - Spieler-Kettenblitz: ab Band 1, Anhebung nur im Endgame-Band.
  - **Eigene Zauber bleiben unter Bossgefahren** (seit 27.11., Kampf & Begegnungen 8, Rang 7): kleinere, schwächere Blitze mit wenig Glanz (`light_flash(…, _glare)`); der Endgame-Kettenblitz überstrahlte den Boss weiß.
- **Zauber und Passiva als Pixelpartikel** (seit 27.11., Roadmap 16, `scripts/fx_spells`): Jeder Einschlag und jeder Feldtreffer bekommt Kernblitz, Element-Funken und Element-Zutat (Glut, Splitter, Funkenlinien, Staub), im Endgame einen Druckring. Lebende Zauber haben eigene Partikel (Glut über Ember Field, Sog in Gravity Well, Frostnebel in Ice Prison, Streifen hinter Orbit Blades und Returning Glaive, Spur hinter Wisp Sentinel und Prismatic Seed, Energie vor Thunder Seal und Solar Verdict, fallende Streifen bei Starfall). Sichtbar wirkende Passiva: Heilfunken (Regeneration, Vitalität, Healing Pulse), Schutzschimmer bei abgefangenem Schaden (Rüstung, Orbit Shield), Resonanzfunke (Resonant Core), Element-Schwüre als einzelne Funken am Fuß, Glanz am Orbit Shield. Reine Werte-Passiva (z. B. Power Up, Quick Hands, Wide Glyphs) haben kein eigenes Bild; sie zeigen sich in dem Zauber, den sie verändern. Stärke folgt dem Band (G17), Menge der Effektqualität.
- **Grenzen:**
  - höchstens 8 gleichzeitige Blitze, Dauer 0,2–0,35 s, quadratisches Abklingen;
  - Umgebungsanhebung höchstens 85 %;
  - kein dauerhaftes Überstrahlen.
- **Barrierefreiheit:** Einstellung „Lichtblitze: Normal/Reduziert“ (`firstgame_settings.ini` [Grafik] `blitze`) senkt Stärke, Glanz und Anhebung auf 35 %.

### Beispiel Blitz (Spezifikation des Vertical Slice)

| Baustein | Umsetzung |
|---|---|
| Kern | dynamischer Zickzack-Pfad aus Pixelsegmenten, jede 2–3 Frames neu erzeugt, 1–2 Artpixel breit |
| Verästelungen | 2–4 kurze Zweige in der Pixelgröße der Figuren, leben jeweils 1–2 Frames |
| Lichtimpuls | additiver Puls an Start und Ziel, 0,1 s, plus Weltlicht |
| Partikel | 6–12 Funken (1 Artpixel) am Einschlag, fallen und verglimmen |
| Einschlag | heller 2-Frame-Kreuzblitz, kleiner Bodenruß |
| Nachglühen | Zielgegner zuckt, kurzes bläuliches Glimmen in der Silhouette |
| Ton | trockener Knall (Freisetzung) plus Knistern (Einschlag), Tonhöhe variiert |

Jeder Baustein für sich ist unscheinbar. Erst zusammen und zur selben Zeit wirken sie wie ein Blitz.

**Ist (25.11.): umgesetzt für Lightning (Zauber 103)** in `scripts/gameplay_polish`.
- Funktionen: `cast_chain_lightning`, `chain_segment_add`, `chain_visual_draw`, `vfx_band`, `vfx_spell_band`.
- Der Kern wird alle 45 ms neu gezackt und liegt auf ganzen Welteinheiten.
- **Bänder:**
  - Basis: Kern 2 px, 1 Zweig, 3 Funken, kein gestrecktes Burst-Sprite, Licht 110.
  - Mittel: Glühen, 2 Zweige, 6 Funken, kleiner Burst, Licht 150.
  - Endgame: doppeltes Glühen, 4 Zweige, 10 Funken, Burst, Licht 185.
- Die Pixelfunken sind die neue Partikelart 4 in `spell_vfx`.
- Schaden, Ziele, Sprungweite und Takt sind unverändert.
- Ohne Zufallszahlen aus dem globalen RNG (deterministischer Hash), seeded Runs bleiben vergleichbar.

### Grundangriffe und Progression (Phase 2B, 26.11.)
- **Grundangriffe:**
  - Waldläufer: physischer Pfeil (`vfx_arrow_shot`) mit Holzschaft, kleiner Stahlspitze, Naturfedern und nur einer feinen Bewegungsspur. Eine höhere Optikstufe der Waffe (derzeit nicht erreichbar, [[Progression & Builds]]) fügt eine silberne Spur hinzu, keine Elementfarbe. Einschlag als Splitter und Staub (physische Palette).
  - Arkanistin: Ihr Grundangriff ist mechanisch arkan, die arkane Optik ist also richtig.
  - Held: physische Hiebe, Seltenheit nur am Rand.
- **Mehrphasige Spielerfähigkeiten** (G9): Vorführbeispiel sind Donnersiegel und Sonnenurteil, ohne Timing-Änderung.
  - Sammeln am Zielpunkt (`vfx_charge`), fallende Lichtsäule, Einschlag am Schadensereignis mit Licht nach Band (Basis Puls, Mittel Blitz, Endgame Blitz mit kurzer Aufhellung beim Siegel), danach Abklingen.
  - Schnelle automatische Angriffe bekommen keine künstliche Aufladung.
- **Review:** Stufe 1, 5 und 9 sind als eigene Szenarien registriert (`spell.seal.l1|l5|l9`).

### Effekte aus getrennten Lagen (Nutzerauftrag 29.11.2026)
- Ein Effekt entsteht nicht durch Umfärben eines Bildes, sondern aus eigenen Lagen: Kern, Zwischenlicht, Volumen, Schatten, Partikel.
- Deutlicher Leuchtkern, passende Farben, kontrollierte Pixelspiralen und -ströme; Licht auf Boden und nahen Figuren.
- Partikelsysteme sind ein Baustein, kein Ersatz für Effektlagen. Gefahrenflächen bekommen keine dauerhaften Randboxen.
- Trefferflächen bleiben von der Effektgrafik unabhängig.

### Stilregelwerk für Effekte (seit 03.12.2026, Nutzer K46)
Grundregeln: [[Visuelles Leitbild & Animation]] 8. Sie gehen dieser Datei vor, wo sie widersprechen: Die Farben der Elementsprache (Tabelle in Abschnitt 2) und die drei Bänder (Abschnitt 4) sind durch das Farbsystem 8.2 und das Rangmuster 8.7 ersetzt; Form und Bewegung der Elementsprache gelten weiter.
- **Technikbuch (seit 04.12.2026, ersetzt „je Fähigkeit ein Bogen“):** Codex liefert je Grundtechnik und Baustein einen Bogen in Graustufen mit den Stufen 1, 6 und 9 (Ebenen Ferne, Kern und Nähe getrennt, Element-Zeilen nur bei Formunterschieden). **Claude setzt** daraus jede Fähigkeit zusammen („nutzt Technik 1, 2, 3“, Zuordnung in [[Techniken & Farben]]) und bestimmt Ebenen, Teilchenzahl, Licht, Tiefe, Zeitablauf und Ton je Rang nach 8.7. Ohne Bogen bleibt die bisherige Darstellung (Eintrag „wartet auf Codex“ in [[Bugs & Ideen]]).
- **Reihenfolge der Überarbeitung:** 1. Licht und Grundlagen, 2. alle 24 Fähigkeiten im Angebot (12 aktive, 12 passive) mit Fusionen und Reaktionen, 3. Auto-Hits 1–9 der vier Klassen, Entladungen, Makellos-Formen, 4. alle Bossfähigkeiten (Behemoth, Zwillinge, Drache je 9, drei Minibosse, Kessel, Zwischenphasen, Enrage), 5. normale Gegner und Eliten.
- **Farbe:** Effekte holen jede Farbe aus der zentralen Tabelle (Rampe Kern, Licht, Körper, Schatten); Codex-Bögen werden über die Rampe des Elements eingefärbt, damit eine Farbänderung alle Bögen trifft.
- **Licht:** nach 8.5 (weich, Obergrenzen, kein Stapeln); die Grenzen in „Dynamisches Licht“ oben gelten weiter, soweit 8.5 nichts Strengeres sagt.

### Alle Attacken in Tiefe (Nutzerauftrag 02.12.2026)
- **Vorbild heißt Technik (Nutzer 03.12.2026):** Nennt der Nutzer einen Effekt als Vorbild („wie der Drachenatem“), meint er dessen Technik und Bewegung (Pixel, die sich bewegen und einen Schweif ziehen; Tiefe durch Bewegung), nicht sein Aussehen. Eigene Effekte nutzen keine Bausteine der Bosse.
- **Technik-Glossar (Nutzer 03.12.2026):** Im Pausemenü ein Glossar der Gegner, Bosse und Attacken, die man schon gesehen hat (sonst „?“), mit kurzer Beschreibung; daneben ein Dev-Fenster, das die Techniken einer Attacke einzeln nennt. Dazu ein Nachschlagewerk mit Bildern in `docs/`, damit Effekte mit festen Namen beschrieben werden können.
- **Waffen-Hits (Nutzer 03.12.2026):** Klassen mit Waffe (~~nicht die Arkanistin~~ seit 09.12. alle Klassen, nächster Punkt) zeigen ihre Hits neutral wie Stahl (weiß bis grau). Ein Element färbt die Hits seiner Zeile im Klassenbaum: Hits 1–3, 4–6 und 7–9 je ihre Reihe, Schwertkreise und Entladung ihre eigene. Die Samurai zeigt nur die neuen Bögen von Codex, keinen alten Schlagbogen darunter.
- **Auto-Hits aller Klassen schlicht (Nutzer 09.12.2026 abends):** So schlicht wie die schweren Hiebe der Samurai: je Hit eine klare Spur (Bogen, Kettenbahn, Pfeilspur, Orb-Kern), kurz, mit wenigen Partikeln; die Pose trägt den Hit. Ohne Element farblos: helles Stahlgrau mit weißem Kern und dem Material der Klasse, etwas gedämpfter als die Elementfassungen; reines Weiß bleibt Aufblitzen und kritischen Treffern. Erst das Element bringt Farbe und sein Merkmal (Glut, Reif, Funkenbögen …), die Form bleibt. **Farbe trägt in eigenen Effekten nur die Information „Element“.** Gilt auch für die Arkanistin: ihr Sternenlicht wird silberweiß statt blau. Die Klasse erkennt man an Form und Ton. Gilt ebenso für die neutralen Formen der Fähigkeiten ([[Progression & Builds]] „Formen und Elementkugeln“). Ersetzt für die Auto-Hits die reiche Spalte „Aussehen“ vom 02.12. ([[Klassen]] 3) und die eigene Effektfarbe je Klasse ([[Klassen]] 2). ~~Codex zeichnet die schlichten Formen je Klasse als Familie; bis dahin färbt der Agent die vorhandenen Tafeln neutral um (zentrale Farben, keine eigene Form).~~ **Gewählt am 10.12.2026 (Nutzer, Konzeptbild „Band wie die Samurai“; Zeichnung Claude, [[DECISIONS]]):** Jeder Hit ist ein Band in der Technik der Samurai-Hiebe: heller Kopf, auslaufender Schweif, Stahl; Waffe oder Geschoss (Morgenstern, Sternkern, Pfeil) bleibt sichtbar; Rauch, Runen, Schleier und Staub entfallen. Ein Element färbt das Band über seine Rampe.
- **Eigene Zauber haben keine Warnung (Nutzer 26.12.2026).** Weder ein Zeichen am Boden noch ein Satz wie „erst eine dünne Linie, dann der Schlag“; ein Zauber trifft, sobald er da ist. Warnungen gehören nur den Gegnern.
- **Spielerfähigkeiten (Nutzer 15.12.2026).** Leere Zielkreise und geschlossene Zierringe entfallen überall bei eigenen Fähigkeiten. Weiche Schatten markieren Flug und Landung. Schadensflächen füllen den Boden dezent bis zur tatsächlichen Wirkgrenze. Grenzsteine zeigen die vier einzelnen Bereiche. Der Schattenzwilling ist ein Köder mit Bodenschatten. Bewegte Klingenbögen und gegnerische Warnungen behalten ihre Funktion.
- **Größe und Bewegung.** Erdspalte wirbelt feinen Staub über einer durchgehenden Fuge auf. Klingenregen zeigt lange Klingen, Lichtspuren und den Einschlag jeder Spitze. Flammenwoge und Lawine füllen die Breite ihrer wandernden Front mit unterschiedlich hohen Flammen bzw. rollendem Gestein und Staub. Begleiter erscheinen etwas größer. Für Schilde gilt [[Techniken & Farben]] 2.9.
- **Formen aus Techniken (Nutzer 09.12., Bildrichtung erneuert 15.12.2026).** Jede Fähigkeit bekommt eine einfache, kräftige Hauptform mit eigenem Treffermoment. Codex darf das Bildmotiv neu interpretieren. Bei der Lunte zeigt die Zündspur die Reihenfolge an. Dann sprengen große, hell aufleuchtende Explosionen das Pflaster auf, eine nach der anderen. Licht und Partikel unterstützen diesen Ablauf. Die Serie und Rückmeldungen regelt [[Formen & Elemente]] 1. Für alle 120 Spielerfähigkeiten baut Codex auch die Techniken und bindet sie ein (K68, Nutzer 15.12.2026). Die Bilder dienen als Ziel für bewegte 3D-Formen nach [[Techniken & Farben]] 1. Die gesonderte Regel für Reaktionen bleibt bestehen.
- **Alte Effekte weichen neuen (Nutzer 03.12.2026: „entferne generell alte Effekte, wenn sie mit neuen überlappen“):** Zeigt ein neuer Effekt (Bogen von Codex) eine Attacke, zeichnet das Spiel die alte Darstellung derselben Attacke am selben Ort nicht mehr: keine getönte Einschlagscheibe, keine Pixelringe, keine Verzerrung, keine alten Bögen, Kreise, Pfeilregen oder Partikel darunter; Licht nur klein und weich. Was der neue Effekt nicht zeigt, bleibt (fliegende Geschosse, der Flug des Sterns, lange Formen der makellosen Entladung). Gilt für alle Klassen, auch die Arkanistin; Anlass war ein großer Kreis mit gepunktetem Rand und „gespiegeltem“ Boden bei ihren Kreis- und Sterntreffern.
- **Frostnova (Nutzer 03.12.2026):** sieht wie eine Gefahrenwarnung aus und wird neu gestaltet (Entwurf Codex); eigene Bodeneffekte nutzen nie die Formsprache gegnerischer Warnungen ([[Kampf & Begegnungen]] 8).
- Nutzer nach dem zweiten Spieltest: „So wie es da jetzt 3D ist, so möchte ich alles im Spiel haben von den Attacken.“ Gilt für alle Attacken: Bosse, Gegner, eigene Zauber und Entladungen.
- Vorbild sind die Drachenattacken vom 02.12. (`scripts/hazard_depth`: Feuertornado, Erdwelle, fliegender Flammenatem): Körper mit Höhe statt flacher Flächen, Schatten am Boden, getrennte Lagen fern, Kern und nah (29.11.); die Figur steht je nach Lage vor oder hinter dem Effekt.
- Neue Fähigkeiten und Entladungen entstehen gleich so; vorhandene Zauber und Gegnerangriffe werden umgestellt ([[Roadmap & Vertical Slice]] K35). Lesbarkeit geht vor (G5): Eigene Effekte verdecken keine Bossgefahr.
- **Glutwind für fast alle Attacken (Nutzer 02.12.2026 abends):** „Beim Feueratem des Drachen kommt so richtig Glutwind mit, und das bewegt sich … diesen Effekt möchte ich bei so gut wie allen Attacken, wo es Sinn macht.“ Der Strom aus wehenden Teilchen des Feueratems (Glut, Funken, Rauchfetzen, die mit der Bewegung ziehen; Baustein `fxp_flame_line`; `hzd_breath` ist seit 12.12. gelöscht, der Drache ist ein 3D-Körper) wird je Element angepasst (Feuer: Glut, Eis: Frostwind, Blitz: Funkenwind, Gift: Sporen, Licht: Sternstaub, Dunkelheit: Leerenschleier) und kommt an Strahlen, Wellen, Flächen und Geschosse. Beispiel des Nutzers: Das Schachbrett der Hexen ist „komplett voll“, die Felder sind ganz gefüllt und in Bewegung statt einzelner Punkte.

## 3. Größendisziplin

- **Sichtbare Schadensfläche = Hitbox (G6).** Hartes, deckendes Dekor (Partikel, Formen, Funken) bleibt innerhalb der Schadensfläche; Partikel eines Strahls starten innerhalb von 80 % seiner Breite. Weiches Licht (Bodenlicht, Glühen, Dunst) darf über den Rand reichen, muss aber deutlich weicher und schwächer sein als der Gefahrenrand und darf nie wie Schaden aussehen. *Seit 26.11. abends; vorher galt für jedes Glühen ein Richtwert von 10 % über den Rand.*
- **Kompaktheit ohne Balancing-Änderung (G12):** Radien und Werte bleiben unverändert. Gestaltet werden Füllung, Deckkraft, Rand, Partikelzahl und Licht.
  - Eine große Fläche auf Stufe 1 bekommt z. B. einen feinen Rand und eine schwache Füllung statt einer leuchtenden Vollfläche.
- **Obergrenzen eigener Effekte** (Richtwerte, Vorschlag):
  - Deckkraft von Bodenflächen ≤ 0,35 (Ausnahme seit 13.12.2026: Treibsand und Abgrund nach ihrem gewählten Konzeptbild, [[DECISIONS]]);
  - Kernsprites voll deckend nur im Kern;
  - additives Licht nie weiß übersättigt über dem Spieler.
- **Feiner und leiser (Nutzer 04.12. abends, Spieltest: „die Attacken sind zu fett … dezenter“; gewählt: „Feiner und leiser“):**
  - **Keine kreisenden Ringe** um eigene Flächen: keine Zonenringe und keine im Kreis fliegenden Pixel an Bomben, Feldern, Säulen, Sog und Fusionen („komplett weghaben“). *Ausnahme seit 13.12.2026: eigene Fähigkeiten der Formen (K62), wo ihr gewähltes Konzeptbild Rand oder kreisende Bänder zeigt, z. B. der Windkäfig ([[DECISIONS]]).*
  - **Eine Pixelgröße:** Eigene Effekte werden nie über ihre gezeichnete Größe vergrößert (seit 05.12.2026 gilt das für alle Effekte, auch feindliche: [[Visuelles Leitbild & Animation]] 8.3). Eine große Fläche bekommt mehrere Stücke (drei oder sechs um die Mitte) statt einer vergrößerten Form; Ringe, Hüllen, Säulen und Fronten bleiben eine Form in Originalgröße.
  - **Leuchten und Licht etwa halbiert** (Leuchtscheiben und Lichtquellen eigener Angriffe, Radius vier Fünftel).
  - Der Wirbelsturm des Klingenwirbels bleibt niedrig. Die Klingen haben eine schmale Spur. Die Frostlanze ist einen Pixel schmaler.
  - **Trefferflächen bleiben unverändert** (G12). Eigene Wirbel und Sog in eigenen Farben (Farbregel [[Visuelles Leitbild & Animation]] 8.2; bisher teils in der Gegnerfarbe).

### Feine Pixel statt Flächen (Nutzer 20.12.2026, K78; als Leitbild der Effekte am selben Tag ersetzt durch „Wucht ohne Fülle“ unten, bleibt der Stand in GameMaker)
- **Anlass:** Spieltest 20.12. (Bild mit Fusion Sonnenfeuer, Feuerstern und Gewitterwolke): Der Bildschirm ist so voll, dass man nichts mehr sieht, und Zauber bleiben zu lange stehen.
- **Soll für alle Fähigkeiten:** Effekte bestehen vor allem aus feinen Pixeln (Pixelregen, Pixelwolken, Schwärme), die sich nach ihrem Element bewegen, huschen und schnell verfliegen. Dezente, leichte Formen helfen nur nach, damit es fülliger wirkt. Keine großen deckenden Flächen oder Polygone.
- **Nach dem Aufprall** verschwindet das Bild schnell (Richtwert eine Viertelsekunde); was länger wirkt, etwa brennender Boden, bleibt nur schwach sichtbar.
- **Nur das Bild ändert sich:** Radius, Dauer und Schaden bleiben (Nutzer: „nur das Bild soll kürzer gehen“). G6 gilt weiter; die Reichweite zeigt ein feiner Rand.
- **Technik:** eine gemeinsame Pixeltechnik je Element für alle Formen (Bausteine aus [[Techniken & Farben]]) statt Einzellösungen je Fähigkeit. Claude gestaltet sie, zu allem vorher Konzeptbilder (Nutzer 20.12.2026).
- **Zuerst:** Feuerstern, Gewitterwolke, Fusion Sonnenfeuer und die Flächen, die eine Aufnahme in voller Horde als die deckendsten zeigt.
- **Wahl des Nutzers (20.12.2026, Aufnahme derselben Horde in drei Fassungen, `FirstGame_ArtPack/ui/konzepte_k78_2026-12-20/effekte_horde.png`):** Fassung A „Nur feine Pixel“. Die großen durchscheinenden 3D-Körper der Fähigkeiten (K68) werden nicht mehr gezeichnet; sie deckten in voller Horde rund die Hälfte des Bildes.
- **Nicht das andere Extrem (Nutzer 20.12.2026):** Ein Bild aus Linien ist genauso falsch wie eines aus Flächen. Deshalb:
  - **Keine Ringlinien.** Ein geschlossener Kreis am Boden ist nie eine durchgezogene Linie; die Reichweite zeigt ein schwacher Hauch der Farbe. Viele Fähigkeiten zugleich ergäben sonst ein Geflecht aus Kreisen über dem ganzen Bild.
  - **Keine Teppiche gleicher Zeichen.** Was länger wirkt (brennender Krater, Aura), zeigt wenige wandernde Pixel nach seinem Element (Glut steigt und verglüht), nicht Dutzende gleicher Flammen oder Symbole.
  - **Keine gestreiften oder gefüllten Wände und Klumpen.** Vorhänge, Kuppeln und Wolken bestehen aus losen Pixeln auf einem schwachen Hauch ihrer Form.
  - **Auch ein Pixelfeld in der Form eines großen Körpers ist eine Fläche** (verworfene Zwischenfassung): Die Größe des Bildes folgt nicht dem Wirkradius, sondern dem, was gerade geschieht (Einschlag, Treffer, Quelle).
  - **Gleiches am selben Ort zeigt sich einmal.** Mehrere gleiche Wirkungen übereinander (drei Wolken über dem Helden) zeichnen ein Bild, nicht drei; sonst wird aus durchscheinenden Pixeln wieder ein Klumpen.
- **Stand 20.12.2026:** Aus feinen Pixeln gebaut sind Feuerstern, Sturmwolke, Gewitterwolke samt Blitz, Sonnenfeuer, die Zündung der Reaktionen und der Windkäfig. Die übrigen Bilder der Reaktionen und die einzelnen Fähigkeiten folgen ([[Bugs & Ideen]] K78).

### Wucht ohne Fülle (Nutzer 20.12.2026, K81; ersetzt „Feine Pixel statt Flächen“ als Leitbild der Effekte)
- **Anlass:** Nach dem Spielen von K78 gefallen die Effekte dem Nutzer so wenig wie vorher die 3D-Körper. Harte Pixel und flache Bilder kennen nur zwei Zustände: deckende Fläche oder dünne Linie. Vorbild für die Wirkung ist Path of Exile, für Pixelfiguren in einer 3D-Welt mit solchen Effekten Octopath Traveler. Der Nutzer: „Ich möchte vor allem, dass Wert darauf gelegt wird, dass genau das umgesetzt wird.“
- **Stil:** Effekte sind weiche, leuchtende Partikel und Licht, keine Pixelkunst mehr. Figuren, Gegner und Bosse erscheinen in Bildschirmauflösung im Pixel-Look (seit 21.12.2026, [[Visuelles Leitbild & Animation]] 4.6).
- **Fünf Regeln, an denen jeder Zauber gemessen wird:**
  1. **Helligkeit statt Fläche.** Ein kleiner, sehr heller Kern mit weichem Schein; der Rest ist fast durchsichtig.
  2. **Das meiste liegt am Boden.** Risse, Glut und Lichtkreise unter den Figuren, kaum etwas davor.
  3. **Kurzer Höhepunkt.** Zwei bis vier Bilder Blitz und Einschlag, danach nur noch schwaches Nachglühen.
  4. **Die Welt reagiert.** Licht auf dem Boden, Hitzeflimmern, Trümmer, Ton; kein Bildschirmwackeln durch eigene Angriffe (Nutzer 23.12.2026). Die Wucht kommt aus der Reaktion der Welt, nicht aus der Größe des Bildes.
  5. **Weniger bei Masse.** Bei vielen gleichen Effekten wird jeder einzelne sparsamer.
- **Vorrang:** Das ist die erste Anforderung an die Godot-Fassung ([[Roadmap & Vertical Slice]] K81), vor Umfang und Tempo.
- **Gewählte Sprache der Effekte (Nutzer 20.12.2026 abends, mit der Freigabe des Plans „Alles nach Godot“):** Fassung A „Glutkern“ ist die Grundsprache aller eigenen Effekte: ein kleiner weißglühender Kern, flache Funken und Glut, dazu die Antwort der Welt (Risse glühen im Stein und kühlen ab, Wasser dampft und schlägt weiche Wellen). Die gebogene Luft aus Fassung B „Druckwelle“ gibt es nur bei großen Treffern (das Finale einer Hiebfolge, große Einschläge, Bosse). Festgelegt mit Paket 1 (20.12.2026): der Hieb, der eine Folge schließt (Hiebe 3 und 6 der Samurai), das Finale (Hieb 9) mit seinen Schwertkreisen, die große Explosion des Feuerballs ab Rang 6, die Landung eines Elite-Sprungs, ein schwerer gegnerischer Hieb, der die Heldin trifft, die Bombe; weitere Fähigkeiten und Bosse ordnen sich beim Bau nach demselben Maß ein (nur, was den Kampf wendet). Fassung C „Feuerblüte“ entfällt. Gewählt ist damit die Sprache; künstlerisch abgenommen ist das Muster noch nicht. Vergleichsbögen der drei Fassungen: `FirstGame_ArtPack/vfx/godot_muster_2026-12-20/`.
- **Gestalt vor Licht (Nutzer 22.12.2026, K83; ersetzt „Glutkern“, soweit es zu hellen Kernen und Linien führt):** Man erkennt jede Fähigkeit an ihrer Form (Klinge, Schere, Blüte, Fels, Welle, Wolke, Tier), nicht an einer Lichtkugel. Keine Linien; Ausnahmen: der Spiegelstrahl und gezackte Blitze bei Blitzfähigkeiten (Lesart von Claude). Keine überstrahlten Kerne (Ausnahme seit 25.12.2026: der Augenblick des Einschlags, unten „Vorbild Path of Exile“). Die Grundfähigkeiten ohne Element sind groß und ausgearbeitet.
- **Vorgehen (Plan K81, Nutzer 20.12.2026 freigegeben):** Zuerst ein Zauber als Muster (Feuerball und ein Hieb der Samurai in drei Fassungen), das der Nutzer im Spiel und in Aufnahmen sieht, erst danach die übrigen. Jeder Zauber wird in einer Aufnahme in voller Horde an allen fünf Regeln geprüft, bevor er als gebaut gilt.
- **Richtwerte (erste Werte, Plan K81; das vom Nutzer abgenommene Muster wird gemessen und ist dann die Referenz):**
  1. Helligkeit statt Fläche: Der Kern ist höchstens 15 % der Fläche eines Effekts; daneben bleibt die Welt zu mindestens 70 % sichtbar.
  2. Boden: Mindestens 70 % der Fläche eines Effekts liegen unter den Figuren.
  3. Kurzer Höhepunkt: höchstens 0,1 s; nach 0,3 s höchstens ein Viertel der Helligkeit, nach 1 s nichts mehr. Dauerwirkungen (Aura, Frostboden) zeigen nur schwaches Bodenlicht.
  4. Die Welt reagiert: Das Licht reicht mindestens doppelt so weit wie das Bild des Effekts; dazu Ton und mindestens zwei aus Flimmern, Trümmern, Bodenspur.
  5. Masse: Eigene Effekte decken im Schnitt höchstens 10 % des Bildes, außerhalb der Höhepunkte nie über 20 % (K78: die 3D-Körper deckten rund die Hälfte). Ab dem vierten gleichen Effekt zugleich halbe Partikelzahl und kein eigenes Licht.
  - Leistung: Ziel 60 Bilder je Sekunde bei 150 Gegnern.
- **Messverfahren:** Dieselbe Szene mit 150 Gegnern läuft zweimal mit gleichem Zufall, einmal mit und einmal ohne eigene Effekte; der Unterschied der Aufnahmen ist genau das, was die Effekte vom Bild nehmen.
- **Lesart der Messung (22.12.2026, K81 Paket 7 Teil 3; Werkzeug und Ergebnis: [[Tests & QA]] „Messung der fünf Regeln“):** Dazu laufen dieselben Szenen ohne das Licht der Effekte, ohne ihre Teile über dem Boden und nur mit den Effekten der anderen. Die Fläche eines Effekts ist sein Bild ohne sein Licht (Licht auf dem Boden ist gewollt, Regel 4); Kern heißt Helligkeit ab 0,85, sichtbar bleibt die Welt, wo sie sich um weniger als die Hälfte ändert. Regel 2 zählt, was von diesem Bild ohne die Teile über 0,3 m bleibt. Regel 3 gilt dem hellsten Ereignis einer Fähigkeit (ihrem Höhepunkt), gemittelt über seine Auslösungen und bis zur nächsten; Dauerwirkungen und Ereignisse in Folgen unter 0,5 s werden nicht beurteilt. Regel 4: das Licht zählt weich (ab 8 von 255, Bild und Licht gleich gezählt), die Reichweite ist die Wurzel des Flächenverhältnisses; Ton und Antwort der Welt gelten den Einschlägen (Explosion, Kette, Nova, Schildbruch, Einschlag von oben, Landung, Schnappen, Aufflammen, Beben), nicht kleinen Treffern und dem Auslösen. Regel 5 gilt den Effekten der Heldin (Gegnerangriffe bleiben nach G6 am deutlichsten); „decken“ heißt sichtbar verändert, das wirklich Verdeckte wird daneben genannt. Im Zweifel wird streng geurteilt.
- **Weiter gültig aus K78:** keine Ringlinien, keine Teppiche gleicher Zeichen, Gleiches am selben Ort zeigt sich einmal; nur das Bild ändert sich, Spielwerte bleiben; Gegnerangriffe bleiben am deutlichsten (G6).
- **Feuer und Rauch bewegen sich (Nutzer 25.12.2026: „dass alles verbessert wird“; Umsetzung Claude; Film mit Feuerball, Frostnova und Drache per Klick abgenommen, Nutzer 25.12.2026; Feuerball und Frostnova sind danach neu gebaut und am selben Tag erneut abgenommen, siehe „Vorbild Path of Exile“):** Feuer, Rauch, Staub und Explosionen sind bewegte Bildfolgen aus gerechneter Strömung, nie stehende Flecken, die nur wachsen und verblassen. Sie werden vom Licht der Welt und vom Feuer in ihnen beschienen. Was fliegt oder kreist, darf ein zerrissenes Band aus Licht hinter sich herziehen, nie eine glatte Linie. Die fünf Regeln und „Gestalt vor Licht“ gelten unverändert. Nur kostenlose, selbst erzeugte Bilder (Blender); EmberGen und Effekseer sind abgelehnt.
- **Die Heldin bleibt sichtbar (Nutzer 23.12.2026):** Auch im hellsten eigenen Einschlag ist sie zu erkennen. In Godot liegen ihre eigenen Effekte dafür hinter ihr; was ihr schadet, bleibt davor ([[DECISIONS]]).
- **Geltung älterer Regeln (Plan K81):** Die Regeln zum Pixelraster der Effekte in [[Visuelles Leitbild & Animation]] (8.3) und die Bausteine aus [[Techniken & Farben]] gelten nur noch für die GameMaker-Fassung. In Godot gelten daraus weiter: die Farben der Elemente, die drei Ebenen fern, Kern und nah als Gedanke (in Godot: Bodenlicht und Bodenspur, Kern, Funken) und alles zur Lesbarkeit der Gegnerangriffe.

### Vorbild Path of Exile (Nutzer 25.12.2026)
- **Auftrag:** „Ich möchte, dass immer geschaut wird, gibt es eine ähnliche Fähigkeit bei Path of Exile? Falls ja, wie haben die das animiert und gemacht und so viele Ideen davon anwenden.“ Gilt für jeden Zauber, der neu entsteht oder überarbeitet wird.
- **Vorgehen je Zauber:**
  1. Das Gegenstück suchen und sein Vorführvideo Bild für Bild ansehen (Path of Exile 2: poe2db.tw, Seite der Fähigkeit). Nur ansehen, nichts herunterladen oder ins Projekt legen.
  2. Aufschreiben, was dort geschieht: was sammelt sich, was fliegt, was geschieht beim Einschlag, was bleibt am Boden, wie lange dauert jedes davon.
  3. Aufbau, Ablauf und Technik übernehmen. Bilder, Farben und Figuren bleiben unsere; es wird nichts abgezeichnet.
  4. Das Vorbild in die Tabelle unten eintragen. Gibt es keines, gelten dieselben drei Momente: Ausholen oder Flug, Einschlag, Nachwirkung am Boden.
- **Was die Vorbilder gemeinsam haben (17 Videos, 25.12.2026):** Ein Zauber ist eine Masse aus vielen verschiedenen Stücken, nie dasselbe Bild dutzendfach. Ein Feuer ist ein geschlossener Körper. Der Boden selbst antwortet (Platten, Risse, Glut, Reif) und behält die Spur länger als der Zauber dauert. Was fliegt, zieht eine Fahne.
- **Heller Einschlag (Nutzer 25.12.2026, per Klick):** Im Augenblick des Einschlags darf es fast weiß aufblitzen, höchstens 0,1 Sekunden. Heldin und Gegnerangriffe bleiben sichtbar. Sonst gilt weiter: keine überstrahlten Kerne.
- **Unverändert:** Schaden, Reichweite und Tempo; die Richtwerte aus „Wucht ohne Fülle“, auch die Grenze, wie viel eigene Zauber vom Bild decken.
- **Vorgehen (Nutzer 25.12.2026, per Klick):** Zuerst fünf Muster und ein Film im Chat, nach dem Klick alle übrigen Zauber ohne weiteren Halt. **Die fünf Muster sind abgenommen (Nutzer 25.12.2026, „Passt, alle anderen auch“).** Sie sind damit der Maßstab für alle übrigen. **Alle übrigen Zauber und die Reaktionen sind abgenommen (Nutzer 26.12.2026, vier Filme, alle Gruppen angeklickt).**

- **Auch für die Fähigkeiten der blauen und gelben Packs (Nutzer 26.12.2026):** Tabelle und Regeln in [[Kampf & Begegnungen]] 7 „Blaue und gelbe Packs“.

| Zauber | Vorbild (Path of Exile 2) | Was übernommen ist | Stand |
|---|---|---|---|
| Feuerball | Fireball | Flug als Komet mit Glut und Ruß; beim Einschlag fliegen brennende Stücke mit Rauchfahne nach allen Seiten, schlittern und kühlen am Boden aus, die Mitte brennt nach | abgenommen (Nutzer, Klick 25.12.2026, Film) |
| Frostnova | Ice Nova | Eissplitter schießen strahlenförmig von der Mitte zum Rand aus dem Boden, wenige große zwischen vielen kleinen, mit Lücken, davor ein Hauch aus Frost; das Eis wird gleich matt und zerbricht von innen nach außen; Eingefrorene stecken mit den Füßen in echten Splittern | abgenommen (Nutzer, Klick 25.12.2026, Film) |
| Kettenblitz | Arc | verästelter Blitz, der in einem Augenblick dreimal auf neuem Weg einschlägt, nur im ersten Moment weiß, dann blau; er liegt über den Getroffenen, Funken kriechen über sie und laufen über den Boden ab, wo kurz eine Brandspur glüht | abgenommen (Nutzer, Klick 25.12.2026, Film) |
| Flammenwoge | Flame Wall | eine geschlossene, hohe Feuerwand statt Bändern, Glut und Rauch darüber, dahinter brennt der Boden niedrig weiter | abgenommen (Nutzer, Klick 25.12.2026, Film) |
| Dreibeben | Earthquake, Earthshatter | der Boden bricht in Platten auf, die sich nach außen stellen, darunter dunkle Erde, dazwischen Felszähne, Staub und Geröll; danach sinkt alles zurück. Die Platten sind aus dem Boden der Welt, in der Wüste aus Glas liegt schwarzes Glas unter dem Sand | abgenommen (Nutzer, Klick 25.12.2026, Film) |
| Eisblume | Glacial Bolt, Eye of Winter | Knospe aus Splittern, die beim Fliegen dreht und Splitter verliert; der Aufschlag öffnet sich als Eisblüte, die stehen bleibt | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Donnerkeil | Lightning Spear, Falling Thunder | verästelter Schlag vom Himmel, der in Blitzbüschel zerspringt, Stern aus Strahlen am Boden | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Rammwind | Wind Blast | Staub und Druck statt Licht: eine Luftwalze schiebt Staub und Laub vor sich her | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Walzstein | Rolling Magma | ein rollender Brocken mit Staubfahne, der Steine wirft und eine Spur zieht | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Pilgerlicht | Solar Orb, Lunar Blessing | Strahlenkern mit goldenen Fäden, der Aufschlag stellt Lichtschäfte auf | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Seelenfresser | Essence Drain | violettes Geschoss mit nachgezogenen Fäden und dunklem Rauch | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Glutodem | Incinerate | durchgehender Feuerstrahl statt einzelner Flammen | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Kristallfächer | Ice Shards, Glacial Lance | dichte Splitter mit Frostfahne, der Einschlag lässt Splitter stehen | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Blitzschere | Lightning Arrow | zwei verästelte Bahnen, die zuschnappen | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Schwalbenflug | Whirling Slash | gebogene Luftklingen mit gerissenen Streifen | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Geröllwurf | Boneshatter, Rolling Magma | einzelne Brocken verschiedener Größe, Staub und Splitter beim Aufprall | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Sternensaat | Lunar Blessing | Sterne aus Strahlen mit Goldstaub | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Nachtkrallen | Shred, Lunar Assault | breite dunkle Sicheln mit hellem Rand, drei auf einmal | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Flammenpeitsche | Incinerate, Flame Wall | ein Feuerband, das ausschwingt; der Boden darunter brennt nach | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Frostlanze | Glacial Lance | ein Speer aus einem langen Splitter mit zwei kleineren an der Seite, dahinter eine Fahne aus Frost und Eiskörnern | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Blitzschneise | Lightning Warp | Bahn aus Blitzen, Funken kriechen am Boden nach | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Schnittwind | Whirling Slash | breite Luftklinge mit Streifen und Staub | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Erdspalte | Volcanic Fissure | der Boden reißt der Länge nach auf, Platten stellen sich, Risse bleiben | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Spiegelstrahl | Solar Orb | gerader Strahl mit hellem Kern und Goldstaub (Ausnahme der Regel „keine Linien“) | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Schnitter | Shred | große dunkle Sichel mit Seelenfäden | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Lunte | Volcanic Fissure | Glut läuft am Boden entlang, dahinter züngeln Flammen | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Kältebrücke | Frost Wall | ein Kamm aus Eis wächst von Gegner zu Gegner | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Böenwurf | Tornado | kleiner Wirbel, der von einem zum nächsten springt | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Prellstein | Rolling Magma | ein Brocken springt weiter, jeder Aufprall wirft Staub | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Sternzeichen | Lunar Blessing | goldene Fäden verbinden die Getroffenen, dann laufen Strahlen über den Boden | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Schicksalsband | Soul Offering, Pain Offering | violette Fäden zwischen den Verbundenen | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Feuerrad | Flameblast | vier Arme aus einem Stück Feuer, nach hinten gerissen, Funken fliegen ab | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Blitzkäfig | Lightning Rod, Bone Cage | Stäbe aus Blitz schlagen im Kreis hoch, mal hier, mal dort | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Karussell | Whirling Slash, Tornado | Böen jagen sich im Kreis, Staub und Laub werden mitgerissen, dazwischen bleibt der Boden frei | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Strahlenkranz | Falling Thunder | Stern aus Lichtstrahlen, die nach außen laufen und sich am Ende aufstellen | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Seelensog | Siphoning Strike, Temporal Chains | Fäden und Seelenfeuer laufen vom Rand zu ihr | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Feuerstern | Comet, Firestorm | brennender Fels mit langem Schweif, weißer Blitz, aufgebrochener Boden, Staubring | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Hagelschlag | Comet, Ice Nova | lange Eissplitter fallen schräg und zerspringen | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Sturmwolke | Thunderstorm | schwere Wolke, die von innen flackert, Regen und Schläge darunter | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Schrägregen | Wind Blast | Luftsicheln kommen schräg herunter und werfen Staub auf | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Geröllhalde | Hammer of the Gods | Brocken fallen, jeder mit Splitterkranz und Staub | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Sternenfall | Firestorm, Falling Thunder | Lichtschaft vom Himmel, Strahlen laufen über den Boden | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Neumond | Dark Effigy | schwarze Scheibe, in die sich Licht und Fäden biegen | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Flächenbrand | Flame Wall, Flameblast | wenige breite Feuer verschiedener Höhe, Glut steigt auf, dunkler Boden | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Winterkreis | Ice Nova, Frost Bomb | Eis wächst von der Mitte, Splitter stehen darauf, Nebel liegt darüber | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Spannungsfeld | Lightning Rod | Blitze kriechen über den Boden und springen am Rand hoch | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Windkäfig | Tornado | wie das Karussell, kleiner und am Ort | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Treibsand | keins gefunden | der Boden dreht sich zur Mitte, Steine gehen darin unter | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Sonnenurteil | Solar Orb, Lunar Blessing | Strahlen sammeln sich im Kreis, dann fällt eine Säule aus vielen Schäften | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Abgrund | Contagion, Dark Effigy | ein Loch ohne Boden, der Rand läuft hinein, dunkle Fäden greifen heraus | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Feuerteufel | Tornado | gedrehte Feuersäule mit schmalem Fuß, Glut fliegt vom Kopf | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Splitterrose | Bonestorm, Eye of Winter | Ringe aus Splittern öffnen sich wie Blütenblätter und werden abgeschossen | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Dynamo | Lightning Rod | zwei Blitzarme, an deren Enden Strom in den Boden schlägt | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Klingenwirbel | Whirling Slash | kreisende Luftsicheln und Staub | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Felsenmonde | Rolling Magma | rollende Brocken im Kreis mit Staubfahne | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Sternenreigen | Lunar Blessing | Sterne aus Strahlen mit Goldstaub | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Gravitationsbrunnen | Dark Effigy, Profane Ritual | schwarzer Kern, Luft, Staub und Licht laufen hinein | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Erstarrte Woge | Glacial Cascade | ein Kamm aus wenigen hohen Eisblöcken wandert nach außen | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Donnerschritt | Lightning Warp | Blitze laufen mit der Woge über den Boden und schlagen hoch | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Mitreißer | Wind Blast | Luftwand mit Staub | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Lawine | Hammer of the Gods, Rolling Magma | rollende Brocken mit Staub | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Gnadenwoge | Lunar Blessing | Lichtschäfte steigen reihenweise auf | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Geisterritt | Bonestorm | der Reiter bleibt, dahinter Seelenfeuer und Fäden | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Funkenflug, Frosthauch, Elmsfeuer, Windspiel, Grenzsteine, Himmelsauge, Totenkranz | Eye of Winter, Lightning Rod, Tornado, Profane Ritual | das Element läuft niedrig am Rand der Aura um sie herum, Springendes trifft wie der Kettenblitz | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Flammenschild, Splitterschild, Blitzableiter, Gegenwind, Bollwerk, Lebensschild, Schattenzwilling | Shield Wall, Resonating Shield | Stücke des Elements kreisen um sie, je voller der Schild, desto mehr; ein Treffer reißt eine helle Sichel auf, beim Bruch zerspringt er | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Glutmotte, Schneehermelin, Blitzwiesel, Hirschgeist, Moosgolem, Lichtfee, Schattenkatze | keins (gemalte Tiere) | die Tiere bleiben, ihre Treffer und Fäden sind neu | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Glutrolle, Frostbild, Kurzschluss, Luftsprung, Felskugel, Dreigestirn, Geisterschritt | Lightning Warp, Frost Wall, Rolling Magma | was sie zurücklässt, ist ein Körper: brennende Spur, Eisgestalt, Schattengestalt, Sterne mit goldenen Fäden; der Kurzschluss entlädt ihren ganzen Weg als dicken Blitz, der Fels rollt hinter ihr mit | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Stichflamme, Eisigel, Racheblitz, Hebewind, Dornenwall, Sühne, Seelenpfand | Entangle, Soul Offering | eine Feuerzunge schlägt nach dem, der sie traf; Nadeln aus Eis, Blitz vom Himmel, eine Luftsäule hebt den Gegner, Dornen aus Fels schießen in Reihen neben ihm hoch, über dem Gezeichneten der Sühne hängt ein Mal aus Lichtstrahlen, die Seele des Seelenpfands wirft sich vor sie und zerreißt in Fäden | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Phönixfeder, Eisherz, Herzschlag, Aufwind, Heilquelle, Lichtsamen, Seelenmahl | Lunar Blessing | jede Heilung hat ihr eigenes Bild: Schwingen aus Feuer, Reif, der sich um sie schließt, zwei Herzschläge aus Blitz, Aufwind, grüne Tropfen, ein Lichtschaft, Seelenfäden, die in sie hineinlaufen | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Lavakröte, Winterwölfe, Donnerluchs, Sturmfalke, Sandwurm, Lichtkranich, Nachtraben | keins (gemalte Tiere) | die Tiere bleiben, Einschläge, Pfützen, Treibsand und Kreise sind neu | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Spürklinge, Klingenfächer, Stahllanze, Sprungklinge, Klingenkranz, Klingenregen, Dornenfeld, Klingenkreisel, Doppelwoge, Eisenwächter und die Passiven ohne Element | Whirling Slash, Bonestorm, Bone Cage | Stahl bleibt Stahl: Schnitte in der Luft, Funken, Staub, Dornen aus Eisen; kein buntes Licht | abgenommen (Nutzer, Klick 26.12.2026, Film) |
| Reaktionen (zwei Elemente treffen sich) | wie die beiden Elemente | der Einschlag zeigt beide Elemente zugleich, was liegen bleibt, ist aus demselben Stoff wie die Zauber | abgenommen (Nutzer, Klick 26.12.2026, Film) |

## 4. Visuelle Progression und Power Scaling

**Ist:**
- Viele Fähigkeiten sind schon auf niedriger Stufe zu groß und zu auffällig.
- Zauber haben **keine** visuellen Stufen; die Darstellung wächst nur mit dem Radius.
- Klassenwaffen haben drei Stufen nach Spielerstufe (1/34/68).

**Soll: drei Bänder**, die zusätzlich durch Talente und Spezialisierungen verfeinert werden.

**Ist (25.11.):**
- **Lightning:** vollständig als zusammengesetzter Effekt (siehe oben).
- **Alle übrigen Zauberfelder und Einschläge:** bekommen das Band ihrer Stufe als **Intensität** (`vfx_band_alpha`: Basis 0,55, Mittel 0,8, Endgame 1,0). Das gilt für:
  - Deckkraft von Burst-Sprite, Feldumriss und Bodenglühen;
  - Lichtpuls;
  - Partikelzahl (Basis: halbe Emission).
- Radien bleiben die Hitbox.
- **Seit 25.11. eigene zusammengesetzte Effekte** für 7 weitere Zauber; gestreckte Sprites und Vektorlinien sind dort ersetzt:
  - Durchbohrende Lanze: schwaches Hitbox-Band, gestrichelte Pixelkanten, flackernder 2-px-Kern, Runen laufen zur Spitze.
  - Orbitklingen: Pixel-Sicheln in Laufrichtung mit Nachbildern (1/2/3 je Band).
  - Rückkehrende Gleve: vierarmige Pixelklinge mit Bewegungsspur.
  - Schwerkraftbrunnen: gestrichelter Rand, Pixelteilchen spiralen nach innen (Leere: Sog), kleiner Kern.
  - Donnersiegel und Sonnenurteil sammeln Energie vor dem Einschlag. Bei Sonnenurteil bündeln sich schmale Strahlen über einer dezent gefüllten Fläche.
  - Glutfeld: schwaches Bodenglühen, flackernder Rand, aufsteigende Glutpixel, im Endgame Flammenzungen.
- **Ebenfalls 25.11.:**
  - Eiskugel und Arkansalve behalten ihren kompakten Kern mit Glühen, Eissplittern bzw. Runenfunken. Der Feuerball hat eine große, runde Glutoberfläche und einen in Flugrichtung ausgerichteten Flammenschweif.
  - Frostnova, Heilpuls und Feuerball-Explosion zeigen ihre Wirkung mit weichen Flächen und Eissplittern, aufsteigenden Pluszeichen bzw. Glut.
  - Die Altaufrufe von `spell_fx_burst` übergeben jetzt das Band; vorher zeigten Nova, Heilung und Projektileinschläge auf jeder Stufe das Endgame-Sprite.
- Irrlicht (lebendes Licht mit Schweif) und Prismensamen (rotierendes Prisma mit Farbfunken) ebenfalls seit 25.11.; Zauber-Verbindungsstrahlen als Pixellinie. **Damit haben alle 18 aktiven Zauber einen eigenen zusammengesetzten Effekt.** Grafikoption **Effektqualität** (Niedrig/Mittel/Hoch) in beiden Einstellungsmenüs, siehe [[Technische Architektur]]. Offen: Talent-Zusatzmerkmale.

**Zielbild je Band:**

| Band | Zauberstufe (Vorschlag) | Charakter | Typische Merkmale |
|---|---|---|---|
| **Basis** | 1–3 | kompakt, dezent leuchtend, präzise | Kern plus wenig Partikel, kleines Licht, geringe Bildschirmabdeckung, sofort erkennbar, **nicht langweilig** |
| **Mittel** | 4–6 | sichtbar intensiver | zusätzliche Bausteine (Spur, Sekundäreffekt), stärkere Energie, erste qualitative Veränderung |
| **Endgame** | 7–9 | beeindruckend, Build-Identität | neue Phasen (Aufladung, Nachbeben), Verkettungen, eigener Ton-Layer, große Momente, aber Bossgefahren bleiben sichtbar |

- **Progression ist mehr als Größe:**
  - neue Angriffsphasen, zusätzliche Projektiltypen, neue Bewegungsmuster;
  - Verkettungen, Elementwechsel, neue Sekundäreffekte;
  - verändertes Audio, qualitativ neue visuelle Eigenschaften.
- **Talente und Ausrüstung** dürfen eigene visuelle Merkmale beisteuern, z. B. Supernova: zweite Explosion; Sturmköcher: Fächer. Die Ausrüstungsseltenheit färbt Waffenakzente (Ist).
- **Eskalation muss verdient wirken:** Sieht Stufe 1 schon wie ein Endgame-Effekt aus, fehlt der Raum für Fortschritt.
- **Datenmodell (Vorschlag):** Jede Fähigkeit bekommt ein **VFX-Profil** je Band (Bausteine, Partikelzahl, Lichtradius, Deckkraft, Ton-Variante). Talente setzen Zusatzmerkmale. Siehe [[Technische Architektur]].

## 5. Audio als Teil des Kampfgefühls

**Ist:**
- Zentraler Mixer `fg_sfx`: höchstens 16 Stimmen, 2 je Cue, Mindestabstand je Cue (70 ms, einige Cues eigene Werte), Vorrang für wichtige Ereignisse.
  - Seit 25.11. kommt eine deterministische Tonhöhen-Variation ±5 % für wiederholte Cues dazu.
  - Seit 25.11. senkt sich die Musik weich auf 72 %, solange eine Bossgefahr in ihrer Warnphase ist (`fg_audio_tick`).
  - Damit sind Drosselung, Priorität, Variation und Musikabsenkung vorhanden. Es fehlen noch Band-Varianten der Klänge und eine Hörabnahme.
- **Seit 14.12.2026 (K63) sind alle Effekte echte Aufnahmen** (Sonniss GDC Bundles, Quelle je Datei, [[Audio]]); die berechneten 8-Bit-Klänge sind ersetzt. Eine Hörabnahme durch den Nutzer steht aus.
- **Neue Musik nur von Menschen (Nutzer 25.12.2026):** freie Stücke von Komponisten, keine KI, im ganzen Spiel ohne Einschränkung nutzbar (CC0 oder CC BY mit Namensnennung im Titelmenü; keine Lizenz mit „nicht kommerziell“). Claude sucht mehrere Stücke, schickt Hörproben, der Nutzer wählt per Klick. Goldene Stadt: „Finding the Balance“ von Kevin MacLeod (Nutzer 25.12., Klick); Richtung für weitere Lieder: dunkel und elektronisch. Ersetzt für neue Stücke das Musikmodell; das gewählte Lied der Wüste aus Glas bleibt.
- **Musik (Nutzer 17.12.2026, K74: „Musik, mach alles neu“):** ~~nur Stücke mit freier Lizenz, von Menschen gemacht (keine KI, nichts Kostenpflichtiges), mit Namensnennung im Titelmenü.~~ **Seit 24.12.2026 (Nutzer):** Eigene Stücke dürfen aus einem Musikmodell kommen, wenn es kostenlos ist und die Stücke im Spiel verwendet werden dürfen. Gewählt ist das lokale Modell ACE-Step 1.5 (MIT-Lizenz) in der Bild-KI, Werkzeug `tests/tools/musik/lied.py` ([[Audio]]). Erstes eigenes Stück: Wüste aus Glas, dunkel und elektronisch, ohne Gesang (Nutzer 24.12., aus drei Fassungen per Klick gewählt). Gefällt eine Fassung, wird sie ausgearbeitet, statt immer neue Lieder zu versuchen (Nutzer 24.12.). Suno nicht: Die kostenlose Stufe erlaubt nur private Nutzung, die Rechte gäbe es erst im Bezahl-Abo. Weiter gilt: nichts Kostenpflichtiges; die Stücke von Kevin MacLeod (freie Lizenz, Namensnennung im Titelmenü) bleiben, bis eigene sie ersetzen. Ein Stück für den Titel, eines je Welt, zwei Bossthemen im Wechsel, ein Endbossthema. Erste Auswahl des Agenten (Nutzer: „mach erstmal irgendwas“), Hörabnahme offen ([[Audio]]).
  - Ersetzt: die Waldmusik von Codex (Richtung vom 06. und 07.12.: E-Moll, verwunschen, Takt mit elektronischem Bass; Variante ab Minute 25) und die Entscheidung vom 29.11., dass im Bosskampf die Levelmusik weiterläuft.

**Soll:**
1. **Gemeinsam entworfen:** Ton und Bild einer Fähigkeit werden zusammen spezifiziert (Phasentabelle oben) und aus derselben Zeitachse ausgelöst.
2. **Bausteine:**
   - mechanische Geräusche, Aufladung, Waffenbewegung;
   - Energieaufbau und Freisetzung;
   - Einschlag mit **Materialreaktion** (Knochen, Metall, Stein, Fleisch, Schleim);
   - Bossvorbereitung als **Hinweis**.
3. **Informativ:** Gefährliche Bossangriffe haben einen eigenen, wiedererkennbaren Ankündigungston zum Warnbeginn. Er ist Teil der Warnung und läuft auf der Uhr.
4. **Gewicht:** Schwere Angriffe klingen tief und lang, schnelle hoch und kurz. Die Intensität wächst mit dem Band.
5. **Keine Überlastung:**
   - Drosselung je Cue (Mindestabstand), Variation (Tonhöhe ±, 2–3 Varianten);
   - Priorität: Bossgefahr > eigener Treffer > eigene Fähigkeit > Gegnergeräusch;
   - Absenken der Musik bei Bossankündigungen.
   - Gleichzeitige gleiche Ereignisse (z. B. 5 Pfeile, 3 Magmafelder) lösen **einen** Cue aus. Ist: bei Magma schon so.
6. **Fortschritt hörbar:** Endgame-Varianten bekommen zusätzliche Schichten statt nur mehr Lautstärke.
7. **Hörabnahme** durch den Nutzer ist Teil der Abnahme ([[Qualitätsstandard]]).
8. **Echte Aufnahmen mit belegter Quelle (Nutzer 14.12.2026, K63):** Jeder Klang ist eine echte Aufnahme, deren Name sagt, was sie ist (Schwert, Blitz, Feuerstoß, Krähe …); Bibliothek, Originaldatei und Lizenz stehen im Quellenbuch. Keine berechneten 8-Bit-Klänge mehr. Die Richtung darf modern und dunkel sein (wie Dark Souls oder Elden Ring), Klänge aus diesen oder anderen Spielen werden nie verwendet.
   - **Schichten:** Eine Attacke klingt nach Waffe oder Form, Element und Einschlag. Der Auslöser einer Formfähigkeit spielt Körper der Form und Element zusammen (ohne Element Stahl); Treffer klingen nach ihrem Element (`hit`, groß `big`). Wesen sprechen mit eigener Tierstimme.
   - **Varianten:** 2–3 je Baustein, kurz geschnitten und gleich laut gepegelt; Bosse und große Schläge lauter als Oberfläche.
   - **Lücken** behalten eine nahe Aufnahme und stehen in [[Bugs & Ideen]], bis eine bessere gefunden ist.

### Musik: Bestand geprüft (29.11.2026, überholt durch K74)
- Vorhanden und unverändert: Hauptthema und Variante ab Minute 25 als Schleifen (Prototypen von Codex), Überblendung, getrennte Lautstärken, Schutz vor doppelter Musik, Hover-Ton nur bei Auswahlwechsel.
- Nichts ergänzt: Für Menü- und Bossstücke gibt es keine Quelle; laut Nutzerentscheidung vom selben Tag läuft im Wald durchgehend die Levelmusik.

### Effekte und Klänge vom 01.12.2026 (Nutzerauftrag; erste Fassungen des Agenten, Codex kann einzelne ersetzen)
- **Eigener Effekt je Auto-Hit:** Was ein neuer Hit bringt, muss man sehen (Nutzer: „beim Doppelschnitt sieht man nicht, was man Neues bekommt“). Samurai: Stich als Lichtlanze, Fächer als drei gestaffelte Bögen, Doppelschnitt als Kreuz zweier Klingenspuren, Durchstoß als lange Lanze mit Spirale und Knall an der Spitze, Fächersturm als Kranz aus fünf Klingen. Held: Rundumhieb als voller Kreis, Wellenhieb als fliegende Klingenwelle, Sturmfinale mit goldenen Strahlen. Arkanistin: Glyphe beim Sternenfächer. Waldläufer: Windfächer je Pfeil, Pfeile in den Himmel beim Sturmhagel.
- **Ab Rang 6** zeigen die Fähigkeiten ihre stärkste Effektstufe (großer Sprung).
- **Klänge im 8-Bit-Stil (ersetzt 14.12.2026 durch echte Aufnahmen, Soll 8):** jede Attacke des Drachen ein eigener Klang und ein Schrei zu Beginn (Stimmung Ridley und Metroids aus Super Metroid, nichts übernommen), alle Angriffe des Spielers neu, ein Ton für ein verlorenes Leben, ein leiser dumpfer Klick im Talentbaum-Editor. `Audio/Sources/compose_cues_2026_12.py`.

### Schwere Hiebe und schwere Schläge (Nutzerauftrag 07.12.2026; Klänge und Mantel vom Agenten, Bänder von Codex)
- **Ton in drei Schichten statt eines 8-Bit-Klicks** (Soll 4 „Gewicht“; seit 14.12.2026 echte Aufnahmen, Soll 8): `heavy_swing` (Zug der Klinge, rauschend, fallend), `heavy_hit` (tiefer Schlag mit Körper und kurzem Knirschen, ein Cue je Schnitt, nicht je Gegner), `heavy_ring` (metallischer Nachklang der Abschlüsse 3, 6, 9 und der Konter). Gegner: `heavy_warn` (aufsteigendes Ziehen zu Beginn des Ausholens, Teil der Ankündigung), `heavy_slam` (dumpfer Schlag beim Schnitt). `heavy_counter` (heller Doppelton) bestätigt ein perfektes Ausweichen. Synthese mit numpy/scipy: `Audio/Sources/compose_samurai_heavy.py`; Hörabnahme offen.
- **Element als Mantel:** Das Element ändert nicht die Form des Bands, es liegt darüber: Feuer als züngelnde Flammen an der Außenkante, Eis als Reif, der nach dem Schlag kurz am Boden liegen bleibt, Blitz als kurze Bögen zwischen Punkten der Kante. Farben aus den Rampen der Elemente ([[Techniken & Farben]]), Gegner in Gegnerfarben.
- **Lagen:** Das Band hat eine ferne, eine mittlere und eine nahe Lage; der Mantel liegt in der nahen Lage. Die eigenen Hiebe liegen unter allen Gefahren (G5); die schweren Schläge der Gegner sind Angriffe, die jetzt treffen, und liegen über den Bosswarnungen ([[Kampf & Begegnungen]] 8).

## 6. Elementarpartikel und Zerfall (Nutzerauftrag 28.11.2026)

- **Normale Gegner zerfallen beim Tod sichtbar in magische Partikel:** Fragmente, Energieentladung oder Wolke, passend zu Körperform und Identität des Gegners; nicht jeder Gegner stirbt gleich.
  - Der Zerfall endet im Elementarpartikel am Boden, der eingesammelt wird. Drops bleiben gut sichtbar; die Effekte verdecken das Kampfgeschehen nicht (G5) und halten das Budget auch in großen Gruppen (G13).
- **Jedes Element ist auf einen Blick erkennbar:** eigene Farbe, eigene Partikelform und Bewegung, eigene Einsammelanimation. Partikel wirken magisch und wertvoll.
- **Keine Überladung:** nie alle Elemente gleichzeitig in Mengen; je Gebiet dominieren ein bis drei ([[Progression & Builds]]).
- **Bosse zerfallen eindrucksvoller:** große Entladung, deutlich mehr und größere Fragmente, die sich am Boden verteilen. Die Belohnung passt zur Identität des Bosses und zeigt sichtbar Fortschritt in der Elementarprogression.

**IMPLEMENTED (28.11.)**
- Sieben Partikel mit eigener Silhouette und Bewegung: Flamme (züngelt), Kristall (Glanz wandert), Blitz (springt), Sichel (dreht sich), Stein (Funkeln wandert), Stern (pulsiert), Kugel (Kern treibt). Dunkler Rand und heller Kern halten sie auf jedem Boden lesbar.
- Zerfall nach Körpertyp in der Farbe des Partikels; die Glut sammelt sich sichtbar am Partikel. Der tödliche Treffer (Brand, Kälte, Schock) färbt nur noch den Blitz.
- Bosse: große Entladung mit Lichtblitz, Fragmente und aufsteigende Glut in ihren Elementen, dazu 10 bzw. 24 große Partikel, die im Bogen herausfliegen.
- Nicht umgesetzt: eigene Klänge je Element (heute der Münzklang), handgezeichnete Zerfallsanimationen je Gegnerart.

### Partikel als Punktwolken (Nutzerauftrag 29.11.2026)
Ersetzt die Elementarsymbole: Ein Partikel ist eine kleine Wolke aus Leuchtpunkten in den Farben seines Elements, die sich in gegenläufigen Kreisen dreht. Regeln in [[Progression & Builds]].
