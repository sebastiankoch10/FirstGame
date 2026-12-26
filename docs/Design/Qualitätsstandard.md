---
tags: [design, verbindlich, qualitaet, abnahme, qa]
updated: 2026-12-26
status: verbindlich (Abnahme aller neuen und überarbeiteten Inhalte)
---
# Qualitätsstandard und Abnahme

Rang 2 unter [[Leitbild]]. Gilt für Entwickler-Agenten (Claude, Codex) und die QA-Prüfer (`.claude/agents/qa.md`, `.codex/agents/qa.toml`). Testwerkzeuge: [[Tests & QA]].

## 1. Statusskala (Pflicht in jedem Bericht)

| Status | Bedeutung | Wer darf ihn setzen |
|---|---|---|
| **nicht begonnen** | — | — |
| **technisch implementiert** | Code und Ressourcen existieren, der Build läuft | Entwickler-Agent |
| **funktional geprüft** | Native Tests bestehen (PASS), Gameplay-Werte stimmen (Treffer, Schaden, Timing) | Entwickler- oder QA-Agent mit Testnachweis |
| **visuell geprüft** | Laufzeitaufnahmen bzw. Kontaktbögen angesehen, die messbaren Kriterien unten erfüllt | Agent mit Bildnachweis |
| **nach Kanon entschieden** (seit 27.11.) | Der Agent hat den Inhalt nach [[Leitbild]], Fachdokument und diesem Standard beurteilt, mit technischer QA und bei sichtbaren Inhalten einer visual-qa-Zweitmeinung. **Keine Freigabe.** | Entwickler-Agent mit Nachweis |
| **künstlerisch abgenommen** (= persönlich freigegeben) | Der Nutzer hat Aussehen, Bewegung und Ton beurteilt und freigegeben: per Klick auf „passt“ zu einem Film, Bild oder Stück im Chat (seit 24.12.2026); gilt nur für das Gezeigte | **nur der Nutzer** (Klick im Chat) |
| **vollständig** | alle Punkte der Checkliste, inklusive künstlerischer Abnahme und Doku | **nur der Nutzer** |

- Testergebnisse immer als **PASS / FAIL / BLOCKED / NOT RUN**.
- Ein Build ist kein Gameplay-Test, ein Sprite ist keine Animation, Schaden ist keine Inszenierung.
- **Nicht als fertig gelten:** Platzhalter, eingefärbte Kopien, Strichfiguren, nur skalierte oder gedrehte Standbilder statt nötiger Einzelbilder, unscharf hochskalierte Sprites (Auftrag 24.11.).

## 2. Gemeinsame Kriterien (alle Inhalte)

| Nr. | Kriterium | Messbar über |
|---|---|---|
| Q1 | **Darstellung** gemäß [[Visuelles Leitbild & Animation]] 4.5. Vorhandene Sprites behalten ihre Proportionen und Weltgröße. | Zeichenflächen und Aufnahmen in Ausgabegröße prüfen. Keine Verzerrung, kein zusätzlicher Rasterzwang durch die 960×540-Fläche. Verhältnis der Skalierungen x/y = 1,00 ± 0,05. |
| Q2 | **Konsistenz der Figur:** Kopf- und Fußhöhe je Richtung und Zustand ±1 Artpixel; gleiche Palette (Farbanteile je Material ±10 %) | Kontaktbogen 8 Richtungen × Zustände; Bounding-Box-Auswertung |
| Q3 | **Stabiler Ursprung:** Fußpunkt springt nicht (≤ 1 Artpixel zwischen Frames, außer gewollt) | Ursprung bzw. Bodenlinie je Frame auswerten |
| Q4 | **Saubere Kanten:** keine halbtransparenten Säume, keine Farbränder, keine Weichzeichnung | Alpha-Histogramm (nur 0 bzw. 255 an Sprite-Kanten, außer Effekten) |
| Q5 | **Synchronität (G1):** Warnung, Hitbox, Schaden, Effekt und Ton auf einer Uhr; Schaden erst ab 100 %, sofort aktiv | `run.py test` (Prüfungen je Boss und Baustein in `godot/tests/`) |
| Q6 | **Hitbox = Sichtbares:** sichtbare Schadensfläche und Hitbox weichen ≤ 10 % ab (Radius bzw. Länge) | Prüfungen der Bausteine in `godot/tests/` plus Aufnahme |
| Q7 | **Lesbarkeit:** Hierarchie aus [[Kampf & Begegnungen]] 8; Gegnergefahren über eigenen Effekten; eigene Bodeneffekte mit Deckkraft ≤ 0,35 | Aufnahme mit Horde, Bossgefahr und Endgame-Build |
| Q8 | **Leistung:** innerhalb der Budgets ([[Technische Architektur]] „Leistung“) | `run.py perf` |
| Q9 | **Ton:** Cue je Phase nach Phasentabelle; Drosselung bei hoher Frequenz; keine Lautstärkespitzen | Hörabnahme durch den Nutzer |
| Q10 | **Dokumentation:** Designdokument bzw. Systemnotiz aktualisiert, Entscheidung in `DECISIONS.md` | Diff |
| Q11 | **Regression:** Godot-Tests und Doku-Prüfung ohne FAIL | `run.py test`, `vault_check.py` |

**Geltung (Nutzer 24.12.2026, „Prüfer umstellen“):** Q1 bis Q4 und der Punkt „Effekt-Baustein“ gelten in ihrer Pixelfassung nicht mehr (sie beschrieben die entfernte GameMaker-Fassung). Geprüft wird:
- **Figuren** nach der Grundregel ([[Visuelles Leitbild & Animation]] 4.7): gemacht wie die Standardtafel, keine groben Pixel, nichts gestreckt oder verwaschen, Fußpunkt ruhig, nichts flimmert zwischen den Bildern, dieselbe Figur in allen Richtungen.
- **Effekte** nach den fünf Regeln aus [[Fähigkeiten, VFX & Audio]] „Wucht ohne Fülle“ und nach „Gestalt vor Licht“.
- **Welten** nach den Kriterien W1 bis W8 in Abschnitt 3.
- Q5 bis Q11 gelten unverändert; gemessen wird in Godot mit `python tests/tools/godot/run.py test`, `shot`, `record`, `perf` ([[Tests & QA]]).

## 3. Zusätzliche Kriterien je Inhaltstyp

**Spielerfigur bzw. neue Klasse**
- 8 Richtungen, alle Zustände aus [[Klassen]] 2.
- Lauf mindestens 8 Frames je Richtung.
- Jeder Angriff hat mindestens 1 Vorbereitungs-, 1 Kontakt- und 2 Nachschwung-Frames, **ohne zusätzlichen Eingabeverzug**.
- Sekundärbewegung von Haar und Umhang sichtbar bei Richtungswechsel, Sprung und Landung (Kontaktbogen der Sequenz).
- Ausrüstungsebenen in allen Zuständen deckungsgleich (Suite `visual`).
- Steuerung:
  - Laufen beginnt im selben Frame wie die Eingabe;
  - Ausweichen und Sprung werden nicht durch Animationen blockiert.

**Normaler Gegner**
- Bewegung passt zur Anatomie (Beschreibung im Designdokument plus Aufnahme).
- Lauf mindestens 6 Frames je Richtung (bzw. begründet weniger bei kleinen Kreaturen).
- Trefferreaktion und Tod vorhanden.
- Eigener Angriff wird über den Körper angekündigt.
- Statuseffekte bleiben in der Silhouette.

**Hauptboss bzw. Bossangriff**
- Neun Fähigkeiten, lernbare Rotation, Fairness-Test (Erreichbarkeit nach [[Kampf & Begegnungen]] 6), Max-Range- und Kiting-Test ([[Boss-Design]] I).
- Angriff im Körper sichtbar; Hitbox folgt dem Körperteil.
- Lebendig zwischen den Angriffen.
- Hurtbox und Hitbox im Debug-Overlay prüfbar.

**Fähigkeit bzw. Zauber**
- Pflichtphasen nach [[Fähigkeiten, VFX & Audio]] 1.
- VFX-Profil je Band (Basis, Mittel, Endgame) mit erkennbarem Unterschied **ohne Wertänderung**.
- Sofort als diese Fähigkeit erkennbar (Form, Farbe, Ton).
- Aufnahme aller drei Bänder nebeneinander.

**Welt bzw. Level (seit 24.12.2026, Nutzer; Maßstab ist die goldene Stadt, [[Visuelles Leitbild & Animation]] 4.3a)**
- W1 **Raumidee:** eine räumliche Idee, die nur diese Welt hat, in einem Satz benannt und im Film zu sehen.
- W2 **Tiefe:** drei Ebenen (unten, hinten, oben), in jeder bewegt sich etwas.
- W3 **Wahrzeichen:** drei, von weitem sichtbar, aus verschiedenen Zonen zu erkennen.
- W4 **Wandel:** Licht, Wetter oder die Welt selbst ändern sich über die 30 Minuten; belegt mit Aufnahmen von Minute 1, 15 und 29.
- W5 **Antwort:** Die Welt reagiert auf Schritte, Treffer und Einschläge (mindestens zwei Arten).
- W6 **Lesbarkeit:** Heldin, Gegner und Gefahren heben sich überall vom Boden ab; nichts verdeckt die Heldin ohne freien Ausschnitt; keine leeren, gleichförmigen Flächen.
- W7 **Wege:** Jeder Punkt der Karte ist erreichbar, kein Gegner bleibt hängen, die Horde kommt bei der Heldin an (Prüfung wie bei den Wüstenleveln: `godot/tests/gen_tests.gd`).
- W8 **Leistung:** 60 Bilder je Sekunde bei 150 Gegnern (`run.py perf`).
- Nachweis: ein Film (Gang durch alle Zonen, Kampf, Wahrzeichen) im Chat mit Frage zum Anklicken.

**Effekt-Baustein** (Pixelfassung, gilt nicht mehr; es gelten die fünf Regeln, Abschnitt 2 „Geltung“)
- Auf dem Raster der Figuren (ein Artpixel = eine Welteinheit; [[Visuelles Leitbild & Animation]] 8.3).
- Element-Sprache eingehalten.
- Kein Strecken auf beliebige Größen.

**Icon bzw. UI**
- Lesbar bei Zielgröße.
- Gleicher Rahmen- und Lichtstil wie das vorhandene Set.
- UI-Texte auf Deutsch, im Code mit ae/oe/ue; die Anzeige setzt die Umlaute (`Words.de`).

## 4. Abnahme

1. **Entwickler-Agent:** liest [[Leitbild]], das passende Designdokument und diesen Standard; setzt um; macht die nötigen Aufnahmen und sieht sie selbst an; lässt die betroffenen Tests laufen (`AGENTS.md` „Starten und Testen“); berichtet je Inhalt den **Status** (Abschnitt 1) und die offenen Kriterien.
2. **Prüfer** (nur lesend, wann sie laufen, steht in `AGENTS.md`): prüfen die Kriterien gegen die Nachweise und melden Befunde mit Datei, Zeile bzw. Bild. Sie setzen höchstens „visuell geprüft“.
3. **Ohne Klick des Nutzers** entscheidet der Entwickler-Agent nach dem Kanon und berichtet „nach Kanon entschieden“ mit den Nachweisen.
4. **Nutzer:** Film, Bild oder Stück kommt in den Chat, dazu eine Frage zum Anklicken; „passt“ ist die Abnahme des Gezeigten, eine zweite Abnahme im Spiel gibt es nicht (Nutzer 26.12.2026). Korrekturen fließen als Entscheidung in das Designdokument ein.
5. **Abweichungen vom Standard** sind erlaubt, wenn sie begründet und im Designdokument als Ausnahme vermerkt sind.

## 5. Werkzeuge für messbare Prüfungen
[[Tests & QA]].
