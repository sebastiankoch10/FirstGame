---
tags: [design, verbindlich, leitbild]
updated: 2026-12-26
status: verbindlich (global, höchster Rang unter den Designdokumenten)
---
# Leitbild: globale Designphilosophie

Dieses Dokument ist die oberste verbindliche Designquelle für FirstGame. Es gilt für alle Klassen, Gegner, Bosse, Fähigkeiten, Grafiken, Animationen, Effekte und Klänge, auch für künftige. Fachdokumente regeln die Details; sie dürfen diesem Dokument nicht widersprechen.

## 1. Vorrang und Status der Dokumente

| Rang | Dokument | Status | Bedeutung |
|---|---|---|---|
| 1 | `docs/Design/Leitbild.md` (dieses Dokument) | verbindlich, global | Gewinnt bei jedem Widerspruch zwischen Designdokumenten. |
| 2 | übrige `docs/Design/*.md` | verbindlich, je Fachgebiet | Im eigenen Fachgebiet maßgeblich. Das spezifischere Dokument gilt im Detail, solange es Rang 1 nicht widerspricht. |
| 3 | `docs/DECISIONS.md` | verbindlich als Entscheidungsprotokoll | Eine neue Entscheidung gilt sofort. Das betroffene Designdokument wird im selben Auftrag nachgezogen. |
| 4 | `docs/Systeme/*.md`, `docs/Begriffe.md` | beschreibend (Ist-Zustand, Wörter) | Zeigt, wo etwas im Code steht. Keine Anforderungen. |
| 5 | `docs/HANDOFF.md`, `docs/LOG.md` | Stand und Verlauf | Keine Anforderungen. |
| 6 | `docs/Bugs & Ideen.md` | unverbindlich | Gesammelte Fehler und Ideen. |
| 7 | Root-`*_REPORT.md`, `docs/_archive/berichte/DEVELOPMENT_PROGRESS.md`, `docs/_archive/berichte/TODO.md`, `QA/*.md`, `FirstGame_ArtPack/**/*.md`, `docs/_archive/`, `docs/_export/` | historisch oder Momentaufnahme | Werte und Aussagen können veraltet sein. |

- **`AGENTS.md`** regelt die Arbeitsweise (Werkzeuge, Tests, Git, Übergabe). Es ist kein Designdokument, ist für die Arbeitsweise aber maßgeblich.
- **Soll und Ist:** Designdokumente beschreiben das Soll. Der Code ist die Wahrheit für das Ist. Weicht der Code vom Soll ab, ist das eine Lücke. Sie wird in [[Roadmap & Vertical Slice]] oder [[Bugs & Ideen]] erfasst, nie stillschweigend durch Umschreiben des Solls beseitigt.
- **Kennzeichnung in Designdokumenten:**
  - **Soll**: Anforderung.
  - **Ist (Datum)**: gemessener oder gelesener Stand.
  - **Offen**: wartet auf eine Entscheidung des Nutzers.
  - **Vorschlag**: Empfehlung eines Agenten, noch nicht bestätigt.
- **Neue Nutzeranforderungen** (Prompts) haben bei echten Widersprüchen Vorrang vor älteren Dokumenten. Sie werden im selben Auftrag mit Datum in das passende Designdokument übernommen, dazu eine Zeile in `DECISIONS.md`. Eine wesentliche Entscheidung darf nicht nur im Chat stehen.
- **Herkunft:** Wo eine Regel aus einem früheren Auftrag stammt, steht das Datum dabei (z. B. „Auftrag 22.11.“). Quellen waren die Codex-Aufträge vom 22./23.11. und die Claude-Aufträge vom 23.–25.11.2026. Nicht zugängliche Gespräche wurden nicht rekonstruiert.

## 2. Spielidentität

FirstGame ist ein eigenständiges **Action-RPG im Run-Format** (bis 24.12.2026 „Pixel-Art-Action-RPG“; seit der Godot-Fassung gemalte 2D-Figuren in 3D-Welten, Nutzer 24.12.2026):
- Top-down, Runs von 30 Minuten.
- Wachsende Gegnerhorden bilden die Survivors-Schicht, die Klassenwaffen greifen automatisch an.
- Bauen eines Builds aus drei aktiven Fähigkeiten (lösen automatisch aus) und einem Schutzzauber (seit 26.12., Nutzer; davor drei Passiva), alle mit Runen, Talenten mit elementaren großen Knoten und Ausrüstung (seit 28.11.).
- Als Höhepunkt jeder Runde: anspruchsvolle, lernbare Bosskämpfe.
- **Sauberes Spielen wird belohnt (Nutzer 02.12.2026):** Die Auto-Hits sind das Können des Spielers. Makellose Ladungen wachsen, solange man nicht getroffen wird, und perfektes Ausweichen löst Zauber mit der Rune Ausweichen aus (seit 26.12.2026, [[Progression & Builds]] „Runen in den Zaubern“). Auch wenn ein Lauf leicht ist, spielt man vorsichtig, und es baut sich Spannung auf. Die Zauber sind der Build ([[Progression & Builds]], „Fähigkeiten, Wahlränge und Kombo-Ladungen“).

Das langfristige Ziel (Auftrag 25.11.):
- hochwertige, lebendige und kohärente Grafik: gemalte 2D-Figuren aus einem Guss, 3D-Welten nach der Weltregel (G21), weiche, leuchtende Effekte (~~Pixel-Art~~, ersetzt 24.12.2026);
- anspruchsvolle Bosskämpfe;
- ausgeprägte Charakterprogression;
- überzeugende audiovisuelle Kampfinszenierung.

~~Nicht mehr Pixel-Art, sondern besser inszenierte Pixel-Art.~~ **Ersetzt (Nutzer 24.12.2026): kein Pixel-Art-Spiel mehr. Jede Welt soll überraschen; Maßstab ist die goldene Stadt (G21).**

- **Entschieden (Nutzer, 25.11.): beides.**
  - Das Run-Format bleibt (30 Minuten, automatische Angriffe).
  - **Dazu kommt Fortschritt zwischen den Runs:** Talentpunkte kommen aus der Erfahrung des Spielstands und gelten für alle Klassen; jede Klasse verteilt sie in ihrem eigenen Baum und kann ihn jederzeit zurücksetzen, im Titelmenü und seit 10.12. (Nutzer) auch mitten im Lauf über die Pause; ein Punkt ist sofort da, wenn das Konto eine Stufe aufsteigt (seit 30.11. Punkte aus dem Spielstand; vorher je Klasse aus den Läufen). Ausrüstung bleibt je Spielstand und Klasse. Details: [[Progression & Builds]].
  - ~~Manuelles Zielen ist weiterhin nicht vorgesehen.~~ **Ersetzt am 28.11. (Nutzerentscheidung):** Die Klassenwaffe (Auto-Hit) greift weiter automatisch an. ~~Die drei aktiven Fähigkeiten löst der Spieler per Taste aus~~ **Nach dem ersten Spieltest am selben Tag zurückgenommen (Nutzerentscheidung):** Auch die drei aktiven Fähigkeiten lösen automatisch aus, kein Tastendruck; Ziel ist der nächste Gegner ([[Progression & Builds]], Abschnitt „Elementarsystem“).

### Kampagne und Laufkurve (Nutzerauftrag 29.11.2026)
- **Kampagnenziel:** drei Akte mit je drei Leveln zu 30 Minuten (bestätigt 30.11.). Passt die Kurve, können später Akt 4 und 5 folgen. Der Wald ist der Testfall; Systeme (Leveldefinition, Weltverlauf, Gegnerdruck je Begegnung) nehmen weitere Level und Akte als Daten auf.
- **Akt 1 als Weg (Nutzer 06.12.2026):** Level 1 Wald → Level 2 Tempel → Level 3 Versunkener Tempel (bisher Level 2, Arbeitstitel „Versunkener Schrein“). In jedem Level holt das Spiel den Spieler in Minute 10, 20 und 30 in die Bosshalle; ein Portal führt danach weiter, zweimal auf eine neue Etage, nach Minute 30 ans Ende des Levels (Nutzer 26.12.2026, [[Kampf & Begegnungen]] 10). Alle drei Welten sind 3D ([[Visuelles Leitbild & Animation]] 4.3).
- **Laufkurve:** Ein Run beginnt kontrolliert und spielbar. Gegnerdruck, Fähigkeiten und Effektumfang wachsen stetig und gehen gegen Ende deutlich ins Extreme. Die ersten Minuten sind nicht überladen.
- **Kampagne als Spielstand (Nutzerentscheidung 30.11.2026; Spielstände, Lauf-Ende, Titelmenü, das Kampagnen-Gerüst aus neun skalierten Wald-Leveln, dauerhafte Ausrüstung und der größere Talentbaum umgesetzt):**
  - Jedes der neun Level ist ein eigener Lauf von 30 Minuten. Das nächste Level wird frei, wenn der Endboss des Levels besiegt ist.
  - **Jedes Level ist betretbar (Nutzer 24.12.2026):** Die Levelwahl startet auch ein gesperrtes Level; es heißt weiter „gesperrt“, bis der Endboss davor besiegt ist. Ein vorab betretenes Level bewegt den Fortschritt der Kampagne nicht. Nach dem Bild der Levelwahl bestätigt (Nutzer 24.12.2026, „Passt so“).
  - **Zwischenlevel (Nutzer 26.12.2026):** Zwischen zwei Leveln liegt ein kleines: ein einziger Platz in der Welt des Levels davor, darin nur der Erzrivale ([[Boss-Design]] E7). Hinein kommt, wer den Endboss davor besiegt hat, mit genau dem Build, mit dem er ihn besiegt hat; Leben voll, zweite Leben „was übrig ist“. Danach endet der Build. Verlieren kostet nur die Belohnung: Das nächste Level ist in jedem Fall offen. Noch einmal versuchen geht mit einem neuen Build, also über einen neuen Sieg im Level davor. Ein vorzeitig verlassenes Zwischenlevel beginnt wieder am Anfang des Kampfes. Es zählt nicht zu den 30 Minuten; ein Lauf mit Zwischenlevel ist etwa fünf Minuten länger. „Jedes Level ist betretbar“ gilt hier nicht.
  - **Jeder Held geht den Weg für sich (Nutzer 26.12.2026):** Geschaffte Level, Zwischenlevel, Standort und ein gespeicherter Lauf gehören zum Helden, nicht zum Spielstand; auf der Weltkarte sieht man, wo der andere steht. Kontostufe, Talentpunkte und Elementarkonto bleiben gemeinsam. Was vorher geschafft war, gilt für beide.
  - Die Schwierigkeit wächst je Level. Talente und Ausrüstung bleiben dauerhaft und wachsen über die drei Akte mit.
  - **Rückkehr in ein früheres Level:** Mit der Stärke von etwa Level 3 sind die Gegner von Level 1 spürbar leichter, aber nicht geschenkt. Bossattacken muss man weiter ausweichen; Wegtanken geht nicht. In die andere Richtung gilt dasselbe: Ein zu frühes Level ist spürbar zu schwer.
  - **Große Stärkesprünge** kommen aus den Auto-Hit-Stufen der großen Talentknoten, nicht aus kleinen Werten. Dafür kommen je Akt weitere große Knoten dazu ([[Progression & Builds]]). ~~Auto-Hits machen dabei nur 30–40 % des Schadens, den Großteil die Zauber; große Knoten bringen trotzdem neue Hit-Stufen (Nutzer 30.11.; [[Progression & Builds]], „Gesamtplan“).~~ Ersetzt am 02.12.: kein fester Anteil; Auto-Hits sind das Können, Zauber der Build (Abschnitt 2).
  - **Roguelike-Gefühl (30.11. abends):** Jeder Lauf soll sich durch zufällige Angebote neu anfühlen. Einige Versuche je Level sind gewollt, langweilig darf es nicht werden.
  - **Spielstände (30.11. abends):** automatisches Speichern ohne Speichern-Knopf, auch Alt+F4 verliert nichts; mehrere Spielstände (1, 2, 3).
  - **Lauf-Ende:** Sieg, Tod und Abbruch (auch Alt+F4 oder zurück ins Titelmenü) zählen gleich: Alle gesammelten Elementarpartikel werden am Ende gutgeschrieben, nichts ist umsonst. Talente verteilt man jederzeit, auch im Lauf ([[Progression & Builds]]; bis 10.12. nur im Titelmenü).
  - **Spielstart:** Beim Start zeigt ein kurzer Vorspann bzw. Ladebildschirm („FirstGame“), während das Spiel lädt; so wirkt der Start nicht langsam und der erste Lauf ruckelt nicht (Nutzer 30.11.).
  - **Klassen:** Alle Klassen kommen etwa gleich schnell durch; einzelne Level oder Bosse dürfen eine Klasse bevorzugen.
  - Maßstab ist das Spielgefühl des Walds vom 30.11. (Nutzer: „fühlt sich gut an“). Es wird auf die übrigen Level übertragen; die Zahlen dafür entstehen aus Simulationen ganzer Spielstände, nicht aus Schätzungen ([[Tests & QA]]).
- **Drei aktive Zauberplätze (Nutzer 04.12., am 26.12. bekräftigt: „3 aktive Zauber“):** Jeder aktive Zauber ist auf hohen Stufen mächtig. Der Schwerpunkt der höchsten Stufen ist Flächenabdeckung gegen viele schwache Gegner, nicht Bossschaden ([[Progression & Builds]]).

## 3. Die drei Inspirationsquellen und wie sie zusammenwirken

| Quelle | Das übernehmen wir | Das übernehmen wir nicht |
|---|---|---|
| **Soulslike** | Erkennbare Angriffsvorbereitung durch Körperbewegung, Bedeutung von Timing, Konsequenz bei Fehlern, lernbare Gegner, das Gefühl, einen Gegner zu meistern | Bestrafung durch Unlesbarkeit, lange Eingabesperren |
| **Final Fantasy XIV** | Räumlich strukturierte, mehrphasige Mechaniken, wechselnde sichere und gefährliche Flächen, überlappende Muster, Vorausplanung, klar kommunizierte Gefahrenbereiche; seit 27.11. das **Flair** der Boss-, Dungeon- und Raidkämpfe, besonders der Ultimate-Kämpfe: Die Attacke kündigt sich selbst an (G19) | Fremde Effekte oder Assets, Kopien konkreter Kämpfe, geschlossene Arena (unsere Welt ist offen), Gruppenrollen |
| **Path of Exile** | Build-Tiefe, Synergien, skalierende Fähigkeiten, bedeutsame Talente, spürbare mechanische und visuelle Progression | Bildschirmfüllende Spielereffekte, die Gegnerinformationen verdecken |
| **Survivors** (Basis) | Horden, Kiting, Flächenschaden, automatische Angriffe, kurze Runs | Gegnermassen als einzige Schwierigkeitsquelle |

**Synthese:** Der Kern des Spiels ist **räumliche Entscheidungsfindung unter Druck**. Jede Quelle liefert dazu einen Teil:
- Die Horde (Survivors) verengt den Bewegungsraum.
- Die Bossmuster (FFXIV) bestimmen, wo es sicher ist.
- Einzelne Angriffe (Soulslike) verlangen Timing.
- Der Build (PoE) bestimmt, wie viel Schaden man aus welcher Position machen kann.

Kein Teil steht für sich; Details in [[Kampf & Begegnungen]].

## 4. Säulen (Prüfsteine für jede Entscheidung)

1. **Räumliche Entscheidungen unter Druck:** Der Spieler fragt sich ständig, wo er stehen kann, wohin er muss und ob er jetzt Schaden machen oder überleben will.
2. **Lesbarkeit vor Spektakel:** Schwierigkeit entsteht aus Verständnis, Positionierung, Reaktion und Timing, nicht aus unlesbarem Chaos.
3. **Fairness:** Es gibt immer eine realistisch ausführbare Überlebensstrategie und keinen grundsätzlich unvermeidbaren Schaden.
4. **Lebendige, zusammenhängende Körper:** Figuren wirken wie physische Körper mit Gewicht. Bewegung kommuniziert Absicht und Gefahr.
5. **Verdiente Eskalation:** Visuelle und akustische Wucht spiegelt die tatsächliche Macht wider. Stufe 1 ist kompakt, das Endgame beeindruckend.
6. **Aus einem Guss:** Alle Assets wirken wie Teile desselben Spiels (Größenverhältnisse, Licht, Palette, Animationsqualität).
7. **Steuerung zuerst:** Keine Animation verzögert die Eingabe oder sperrt die Bewegung unnötig.
   - **Eingabegeräte (Nutzerentscheidung 30.11.2026, umgesetzt am selben Tag; präzisiert 02.12.):** Ein Gamepad wird automatisch erkannt und gilt gleichzeitig mit Maus und Tastatur. Es gibt keine Umschaltung in den Einstellungen. „Gleichzeitig“ heißt: beide funktionieren, jedes mit eigenem Zeiger; das Pad bewegt nie den Mauszeiger, und in Menüs mit vielen kleinen Zielen (Talentbaum) springt es von Ziel zu Ziel. Belegung: [[Oberfläche]], „Eingabe und Gamepad“.
8. **Systeme statt Einzelanfertigungen:** Höhere Qualität entsteht über wiederverwendbare Bausteine, nicht über Sonderlösungen je Fähigkeit oder Gegner. **Ausnahme seit 24.12.2026 (Nutzer):** Welten und Bosse bekommen ausdrücklich Einzelstücke und eigene Einfälle (G21).

## 5. Globale Grundsätze

Diese Regeln gelten für alle Klassen, Gegner, Bosse und Fähigkeiten, auch künftige. Klassen- und Bossdokumente beschreiben nur ihre Besonderheiten.

| Nr. | Grundsatz | Detail |
|---|---|---|
| G1 | **Ankündigung = Wahrheit.** Animation, ~~Warnfläche~~ Vorzeichen (seit 27.11., G19), Hitbox, Schadenszeitpunkt, Effekt und Ton hängen an derselben Zeitquelle (eine Uhr je Besitzer). Am Ende der Vorlaufzeit (100 %) beginnt sofort die aktive Phase. Pause hält alles gemeinsam an. | [[Kampf & Begegnungen]], [[Technische Architektur]] |
| G2 | **Kein unvermeidbarer Schaden.** Keine zufälligen Kombinationen, die alle sicheren Positionen schließen. | [[Kampf & Begegnungen]] |
| G3 | **Kiting bleibt legitim**, aber keine einfache Strategie neutralisiert alle Mechaniken. | [[Boss-Design]] |
| G4 | **Treffer passen zum Bild, ohne Höhen (Nutzerentscheidung 28.11.):** Jede Attacke trifft, egal ob die Figur läuft, springt oder rutscht. Flächen am Boden treffen, wenn die Füße darin stehen; fliegende Geschosse treffen seit 25.12.2026 (Nutzer) den Kreis unter ihren Füßen, so breit wie ihr Körper; sie fliegen dicht über dem Boden und werfen Schatten, damit man es sieht ([[Kampf & Begegnungen]] 2). Schutz geben nur wenige unverwundbare Frames der Ausweichrolle und zu Beginn eines Slides. | [[Kampf & Begegnungen]] |
| G5 | **Eigene Effekte verdecken nie überlebenswichtige Informationen.** Es gilt die visuelle Hierarchie. | [[Kampf & Begegnungen]] |
| G6 | **Visuelle Intensität folgt der tatsächlichen Macht.** Hitbox und sichtbare Schadensfläche stimmen überein. | [[Fähigkeiten, VFX & Audio]] |
| G7 | **Jede Figur ist in jeder Animation dieselbe Figur:** gleiche Proportionen, Farben und Größe in allen Richtungen. Kleidung, Haare und Umhänge reagieren auf Bewegung. Früher nur für Zaubermeisterin und Waldläufer gefordert, gilt jetzt für alle. | [[Klassen]], [[Visuelles Leitbild & Animation]] |
| G8 | **Darstellung in Bildschirmauflösung für das ganze Spiel** (Nutzer, 15.12.2026). Die Darstellung aus „Tempel (Probe)“ wird auf alle Level und sichtbaren Ebenen übertragen. ~~Die vorhandenen Sprites einschließlich der Arkanistin A und der gemalten Optiken bleiben erhalten.~~ **Seit 21.12.2026 (Nutzer): Alle Figuren – Heldin, alle Klassen samt Arkanistin, Fuchs und Waldläufer, alle Gegner, alle Bosse – sind gemalte 2D-Bilder in Bildschirmauflösung nach der Standardtafel (seit 23.12.2026, [[Visuelles Leitbild & Animation]] 4.7; ersetzt den „Pixel-Look wie die neuen Skelette“ vom 21.12.); keine grobe Pixelgrafik, keine Ausnahme. Bossfähigkeiten sind 3D in der Welt.** Ihre Bildauflösung bestimmt nicht die Auflösung der gesamten Szene. Größenverhältnisse und Proportionen bleiben gewahrt. Die 3D-Welt bleibt in Ausgabeauflösung. Für die Konstruktion von Effekten und die 3D-Angriffe der Bosse gelten die Fachregeln. | [[Visuelles Leitbild & Animation]] 4.5 und 4.6, [[Boss-Design]] E3 |
| G9 | **Fähigkeiten sind audiovisuelle Ereignisse** mit Phasen (Vorbereitung bis Abklingen). Ton und Bild werden gemeinsam entworfen. | [[Fähigkeiten, VFX & Audio]] |
| G10 | **Nur freigegebene Grafikquellen:** FirstGame-ArtPack und daraus abgeleitete eigene Grafik. Keine alten Projektgrafiken als Ersatz, keine kopierten fremden Assets. **Grafikreferenzen ausschließlich aus modernen Spielen (Nutzer 10.12.2026):** neue Formen, Materialien, Silhouetten und Schattierung daran ausarbeiten. Ersetzt die alte Konsolenästhetik und die Bindung an das Masterbild; historische Bewegungsanalysen bleiben technische Dokumentation, keine aktuelle Grafikreferenz. **Octopath Traveler (HD-2D) ist die Qualitätsrichtung** (Nutzer 04.12.2026: so hochwertig und schön soll es werden), keine 1:1-Vorlage: nichts daraus kopieren oder nachbauen. **Seit 24.12.2026 (Nutzer) ist der Maßstab für Welten die eigene goldene Stadt (G21); Figuren entstehen seit 23.12.2026 in der lokalen [[Bild-KI]].** Verbindlich für Form, Farbe und Technik ist das Stilregelwerk ([[Visuelles Leitbild & Animation]] 8). | [[Visuelles Leitbild & Animation]], [[Assets & Pipeline]] |
| G11 | **Ehrlicher Status:** Ein Sprite, eine abspielende Animation oder verursachter Schaden heißt nicht „fertig“. Es gilt die Statusskala des [[Qualitätsstandard]]. | [[Qualitätsstandard]] |
| G12 | **Keine Balancing-Zahlenänderungen ohne Auftrag** (HP, Schaden, XP, Klassenwerte, Skalierung, Drop-Raten). Darstellung darf sich ändern, Hitbox-Radien und Werte nicht. | `AGENTS.md` |
| G13 | **Performance-Budgets** gelten für jede neue Funktion (Partikel, Lichter, Stimmen, Instanzen). | [[Technische Architektur]] |
| G14 | ~~Bestehendes Drachenmodell und Originalquellen bleiben erhalten. Erweitern statt ersetzen.~~ **Ersetzt 03.12.2026 (Nutzer, K46):** Der Drache ist nicht mehr geschützt; Modell, Teile, Farbe und Attacken dürfen überarbeitet oder ersetzt werden wie alles andere. Nicht mehr gebrauchte Assets dürfen gelöscht werden, auch Originale (nur in Git versionierte Dateien; unversionierte Codex-Lieferungen nach Rückfrage). | [[Assets & Pipeline]] |
| G15 | **Sichtbare Gefahr = Schadensfläche (WYSIWYG).** Warnung (seit 27.11.: die Vorzeichen der Attacke, G19), aktive Fläche, Partikel und Treffertest nutzen dieselbe Geometrie. Gefahrenflächen sind zusammenhängend, ohne scheinbar sichere Lücken; die nächste Mechanik liegt immer oben (Auftrag 26.11., Phase 2A). | [[Kampf & Begegnungen]] |
| G16 | **Grundangriffe sehen aus wie das, was sie mechanisch sind.** Ein Grundpfeil ist ein physischer Pfeil. Element- oder Spezialoptik entsteht erst durch echte Element- oder Spezialmechanik. Gilt für alle Klassen (Auftrag 26.11., Phase 2B). | [[Fähigkeiten, VFX & Audio]] |
| G17 | **Progression ist qualitativ.** Grundstufe kompakt und hochwertig; höhere Stufen bekommen neue Komponenten und Phasen, nicht nur Größe oder Partikelzahl. Gegnerische Gefahren bleiben auch im Endgame lesbar (Phase 2B). | [[Fähigkeiten, VFX & Audio]] |
| G18 | **Persönliche Freigabe nur durch den Nutzer**, per Klick auf „passt“ im Chat. Technische QA ist keine Freigabe; Freigegebenes ist Qualitätsreferenz. Ohne Klick entscheidet der Agent nach diesem Kanon (keine Freigabe). | `AGENTS.md`, [[Qualitätsstandard]] 4 |
| G19 | **Die Attacke ist die Warnung** (Designentscheidung des Nutzers 27.11.; seit 30.11. für alle Gegner umgesetzt, Gefahrenmarkierungen gibt es nicht mehr). Gegnerische Attacken kündigen sich durch sich selbst an: Körper, Ansetzen und Elemente, die sich in der späteren Trefferform aufbauen, steigern und auslösen. Keine zusätzlichen Marker, die genauso viel zeigen wie die Attacke selbst. Fairness bleibt Bedingung: Form der Vorzeichen = Trefferfläche, genug Vorlaufzeit, sichere Bereiche erkennbar; Ablauf, Timing und Trefferflächen bleiben unverändert. Vorbild ist das Flair von Final Fantasy XIV (Prinzip und Gefühl, keine Kopie). **Test seit 03.12.2026 (Nutzer: „die Grafik gefällt mir nicht … ausschalten, dann kann ich besser entscheiden, wo man es braucht“):** alle Vorzeichen gegnerischer Attacken sind ausgeschaltet (`global.hazard_warnings_shown`); es warnen nur Körper und Ansetzen der Gegner, Timing und Trefferflächen sind unverändert. Das widerspricht vorerst der Fairness-Bedingung dieser Regel; nach dem Spieltest legt der Nutzer fest, welche Attacken wieder ein Vorzeichen bekommen. | [[Kampf & Begegnungen]] 5.0, [[Boss-Design]] B2 |
| G20 | **Ein Stilregelwerk für alles Sichtbare an Angriffen** (Nutzer 03.12.2026, K46): Farbsystem mit festen Elementfarben und Akzenten für eigen und feindlich, drei Ebenen (Ferne, Kern, Nähe), Tiefe, weiches Licht mit Obergrenzen, fester Zeitablauf, Rangmuster 1/6/9, Lesbarkeit ohne Marker. ~~Codex zeichnet das Gestaltete, Claude setzt die Technik um.~~ Seit 24.12.2026 (Nutzer): Claude gestaltet und baut alles, kein Codex (`AGENTS.md` „Wer gestaltet“); das Regelwerk gilt in seiner Pixelfassung nur noch für die GameMaker-Vorlage. | [[Visuelles Leitbild & Animation]] 8 |
| G21 | **Weltregel: jede Welt wie die goldene Stadt** (Nutzer 24.12.2026). Jede Welt hat eine Raumidee, die nur sie hat, drei Tiefenebenen mit Bewegung, drei Wahrzeichen, einen Wandel über die 30 Minuten und antwortet auf den Kampf. Dafür erlaubt: Höhe fürs Auge (der Kampf bleibt flach, G4), Dächer und Höhlen mit freiem Ausschnitt um die Heldin, eigene Kartenformen, eine Kamera, die für Ausblicke zurückfährt (nie bei Bossen, Nutzer 25.12.2026). Gilt für alle Welten; die vier älteren werden nachgezogen. | [[Visuelles Leitbild & Animation]] 4.3a, [[Qualitätsstandard]] 3 |

## 6. Aufgelöste Widersprüche (Audit 25.11.2026)

| Frühere Anforderung | Neue bzw. gültige Regel | Grund |
|---|---|---|
| „Angriffe optisch viel zu klein, mehr visuelle Präsenz“ (Auftrag 22.11.); Zaubermeisterin „größer, eindrucksvoller“ | **Präsenz durch Klarheit, Kontrast, Timing und Ton statt Fläche.** Stufe 1 ist kompakt, aber sofort erkennbar. Die Größe wächst mit der Progression. | Auftrag 25.11. hat Vorrang. Die Erkennbarkeit aus dem 22.11. bleibt Pflicht. |
| „Zeitweise ein Großteil des Bildschirms von Projektilen bedeckt“ (Auftrag 22.11.) | **Kurze Dichte-Spitzen erlaubt, nie dauerhaft.** Ein erreichbarer Weg bleibt immer sichtbar. | `Boss-Design` F und Auftrag 25.11. (keine Schwierigkeit aus unlesbarem Chaos) |
| „Während Sprung und Slide unverwundbar“ (Auftrag 22.11., früh) | ~~Trefferhöhen (Boden/hoch/alle)~~, siehe nächste Zeile | Auftrag 22.11. (später) |
| Trefferhöhen (Boden/hoch/alle; Sprung überspringt Bodenangriffe, Slide unterläuft hohe) | **Keine Höhen.** Jede Attacke trifft; nur Ausweichrolle und Slide-Beginn haben wenige unverwundbare Frames. Flächen prüfen die Füße, Geschosse seit 25.12.2026 den Kreis unter ihren Füßen (G4). | Nutzerentscheidung 28.11. nach dem ersten Spieltest |
| Drei aktive Fähigkeiten per Taste (Entscheidung 28.11. vormittags) | **Alle drei aktiven Fähigkeiten lösen automatisch aus.** | Nutzerentscheidung 28.11. nach dem ersten Spieltest |
| Warnfläche füllt sich vollständig radial (Auftrag 22.11., `docs/_archive/berichte/CLASS_DRAGON_REPORT.md`) | ~~**Dezente Warnung:** voller Umriss ab 0 %, Countdown am Rand, kontrollierte Intensivierung, Aufleuchten beim Einschlag.~~ *Ersetzt am 27.11. durch G19 (Die Attacke ist die Warnung).* Normale Projektile bekommen keine Bodenwarnung. | Boss-System-2.0-Auftrag („teilweise zu präsent“), Bossphilosophie 23.11., Auftrag 25.11.; Nutzerentscheidung 27.11. |
| Drache: „sehr viele Sprites und Animationen sind ausdrücklich gewünscht“ | **Artikulierter Körper statt immer mehr Sprites.** Mehr Frames sind nur dort erwünscht, wo sie Qualität bringen. | Auftrag 25.11. |
| Anforderungen an Kleidung, Haare und „dieselbe Figur in jeder Animation“ nur für Zaubermeisterin und Waldläufer | **Global** (G7), auch für den Schwertkämpfer und künftige Klassen | Auftrag 25.11. |
| Visuelle Waffenstufen nach Spielerstufe 1/34/68, bewusst getrennt vom Waffenschaden (Auftrag 22.11.) | **Entfällt vorerst.** Die Waffenstufen (Karten vom 25.11.) sind seit 28.11. entfernt; die Waffe zeigt ihre Grundoptik, bis der Waffenfortschritt neu entworfen ist. | Nutzerentscheidung 28.11. |
| `TALENTS_AND_EQUIPMENT.md`: „Ausrüstung am Charakter nicht sichtbar“; Systemnotiz Spieler | **Veraltet.** Seit 24.11. ist Ausrüstung als Ebenen sichtbar. Korrigiert. | Code-Stand |

## 7. Glossar

**Ersetzt am 24.12.2026 (Nutzer):** Die Begriffe des Projekts stehen in [[Begriffe]], in einfachen Sätzen und mit den älteren Wörtern. Das frühere Glossar an dieser Stelle war in Teilen überholt (drei statt vier Klassen, alte Elite-Regel, Trefferart ohne Trefferkern). Regeln und Zahlen stehen in den Fachdokumenten: Gegnerränge in [[Kampf & Begegnungen]] 7, ihr Zeitplan in [[Boss-Design]] H, Warnungen in [[Kampf & Begegnungen]] 5.

## 8. Die Designdokumente

| Dokument | Fachgebiet |
|---|---|
| [[Kampf & Begegnungen]] | Kampfphilosophie, räumliche Entscheidungen, Warnungen, Fairness, Gegner- und Bossprinzipien, visuelle Hierarchie |
| [[Boss-Design]] | Bossregeln im Detail und Umsetzungsstand je Hauptboss |
| [[Klassen]] | Anforderungen an jede Klasse und Klassenprofile |
| [[Progression & Builds]] | Level-ups, Zauber, Talente, Ausrüstung, Waffenentwicklung |
| [[Formen & Elemente]] | Katalog der Fähigkeiten: Formen, Handschriften der Elemente, Fassungen, Reaktionen |
| [[Visuelles Leitbild & Animation]] | Art Direction, moderne Grafikreferenzen, Pixelraster, Animationsanforderungen |
| [[Fähigkeiten, VFX & Audio]] | Fähigkeiten als Ereignisse, VFX, visuelle Progression, Ton |
| [[Technische Architektur]] | Ist-Architektur, Technikvergleich, Zielarchitektur, Budgets |
| [[Assets & Pipeline]] | Asset-Bestand, Struktur, Namen, Arbeitsablauf, Migrationsplan |
| [[Qualitätsstandard]] | Statusskala, Abnahmekriterien, Review-Prozess |
| [[Roadmap & Vertical Slice]] | Priorisierte Schritte und Vertical-Slice-Spezifikation |
