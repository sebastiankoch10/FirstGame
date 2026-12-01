---
tags: [design, verbindlich, klassen]
updated: 2026-11-30
status: verbindlich (Fachgebiet Spielerklassen)
---
# Klassen

Rang 2 unter [[Leitbild]]. Technischer Ist-Stand: [[Klassen & Startwaffen]], [[Charaktergrafik]].

## 1. Warum die Anforderungen bisher getrennt waren

- **Grund:** Der Auftrag vom 22.11. („Zaubermeisterin, Waldläufer, Drachenboss …“) überarbeitete nur Zaubermeisterin und Waldläufer, weil der Schwertkämpfer kurz vorher eigene Aufträge hatte (Master-Style, neues Modell). Deshalb standen dort für nur zwei Klassen Anforderungen, die für alle gelten müssten:
  - „in jeder Animation dieselbe Figur“;
  - „Robe, Haare und Umhang schwingen mit“;
  - „Kleidung zieht beim Richtungswechsel nach“;
  - „mindestens acht Richtungen“;
  - „Kombo mit Finisher“;
  - „eigene Sounds und Licht“;
  - „gleiche Logik für die visuelle Waffenentwicklung“.
- **Fundstellen:** `docs/_archive/berichte/CLASS_DRAGON_REPORT.md` (Abschnitte Zaubermeisterin, Waldläufer) und `FirstGame_ArtPack/characters/class_overhaul/CHARACTER_ART.md`.
- **Neu (Auftrag 25.11.):** Diese Anforderungen gelten jetzt global (Abschnitt 2). Die Klassenprofile in Abschnitt 3 enthalten nur noch die echten Besonderheiten.

## 2. Anforderungen an jede Klasse (auch künftige)

### Identität und Spiel
- **Rolle:** eine klare Kampfrolle, z. B. Nahkampf/Bewegung, langsame Wucht oder schnelle Salven. Klassen spielen sich verschieden, sind aber über viele Runs ähnlich konkurrenzfähig (Auftrag 22.11.). Seit 30.11.: Alle kommen in der Kampagne etwa gleich schnell durch; einzelne Level oder Bosse dürfen eine Klasse bevorzugen. **Jede Klasse hat eigene Grundwerte.**
- **Startwaffe:**
  - eine eigene automatische Startwaffe, die keinen der drei Plätze für aktive Fähigkeiten belegt (seit 28.11. drei statt sechs);
  - eine feste, wiedererkennbare Kombofolge mit Finisher;
  - keine übersprungenen Schritte, keine Rücksetzung bei Richtungswechsel;
  - Schaden nur bei echtem Treffer.
- **Weitere Fortschrittsquellen:**
  - ein eigener Talentbaum, der die Identität vertieft statt die Klassen anzugleichen;
  - Ausrüstung wirkt nur über Werte und ändert das Aussehen nicht; seit 29.11. gehört auch die Waffe zur Zeichnung der Figur ([[Visuelles Leitbild & Animation]] 5.5a).
- **Angriffe sperren nie die Bewegung.** Automatische Angriffe laufen beim Laufen und Sliden weiter; ~~beim Springen~~ seit 30.11. (Nutzer, geplant) nicht mehr im Sprung ([[Kampf & Begegnungen]] 2).

### Darstellung (G7, G8)
- **Richtungen:** acht Blickrichtungen. Die Figur ist in jeder Richtung und jedem Zustand **dieselbe Figur**: gleiche Proportionen, Größe, Farben und Details. Abweichungen höchstens 1 Artpixel bei Kopf- und Fußhöhe, siehe [[Qualitätsstandard]].
- **Zustände:**
  - Bewegung: Idle mit Atmung, Gehen, Laufen, Drehen/Richtungswechsel;
  - Sprung: Vorbereitung, Flug, Fall, Landung;
  - Ausweichen, Slide, Treffer, Tod;
  - jede Kombostufe mit Vorbereitung, Treffer und Nachschwung.
- **Sekundärbewegung:** Haare, Kleidung, Umhang und angelegte Ausrüstung reagieren zeitversetzt auf Bewegung, Richtungswechsel, Sprung und Landung.
- **Waffe:** Teil der Zeichnung der Figur (seit 29.11.; vorher eigene Ebene). Ein Waffengegenstand ändert das Aussehen nicht.
- **Schatten:** ein passender Bodenschatten, der sich bei Sprunghöhe anpasst.
- **Klassenfarbe:** eine eigene Licht- und Effektfarbe als Akzent (siehe Profile).

### Ton
- Eigene Cues je Kombostufe und Finisher, dazu Bewegungsgeräusche (Sprung, Landung, Ausweichen).
- Bei hoher Angriffsfrequenz gilt die Drosselung aus [[Fähigkeiten, VFX & Audio]].

### Visuelle Waffenentwicklung
- **Ist:** drei visuelle Stufen ab Spielerstufe 1, 34 und 68, gleich für alle Klassen (`sword_visual_tier`). Sie sind bewusst ohne Schadenswirkung (Auftrag 22.11.).
- **Seit 28.11.:** Die Waffenstufen sind vorerst entfernt (Nutzerentscheidung); die Waffe zeigt immer die erste Optikstufe (`weapon_visual_tier`). Kommt ein neuer Waffenfortschritt, folgt die Optik wieder ihm. Details: [[Progression & Builds]].
  - Die Regeln der visuellen Progression gelten auch für Klassenwaffen.

### Checkliste für eine neue Klasse
Abnahme nach [[Qualitätsstandard]]:
- Rolle, Kombofolge, Finisher, Klassenfarbe und Talentbaum-Richtung sind schriftlich in diesem Dokument festgelegt.
- Figur in acht Richtungen (fünf gezeichnet, drei gespiegelt) mit allen Zuständen, Standhöhe 80 px, ein Maßstab für alle Bilder; Import mit `import_character_models.py --check` ohne Befund.
- Für jede Kombostufe ist die Zeitachse (Attack Timeline) mit Gameplay-, Effekt- und Ton-Ereignissen definiert.
- Die Suiten `classes` und `visual` sind um die neue Klasse erweitert.

## 3. Klassenprofile (nur Besonderheiten)

### Schwertmeister (`Sword`, Figur `swordsman`; früher „Schwertkämpfer“)
- **Rolle:** Nahkampf, Bewegung, kontrollierte Fläche. Robust (Ist: 120 HP, Tempo 3,2, Power 2).
- **Startwaffe:** Kette aus drei Hieben mit festem Ablauf (`master_combat`, `ObjectSwordHitbox`). Slash-Effekte mit drei visuellen Stufen.
- **Talentrichtung:** Druckwelle am Finale, Rundumhieb, Sturmangriff nach Ausweichrolle, Heilung beim Finale.
- **Aussehen** (die heutige Figur, [[Visuelles Leitbild & Animation]] 5.5a): blondes Haar, navyblauer Waffenrock, roter Umhang und Schal. Angelegte Rüstung ändert das Aussehen nicht, die Waffe schon. Klassenfarbe warm (Stahl, Glut).
- **Soll (Auftrag 25.11.):**
  - Hiebe mit sichtbarer Körperrotation und Gewichtsverlagerung.
  - Ausholen, Treffer und Nachschwung mit Verwischungsbild (Smear) statt eines einzelnen Slash-Sprites.
  - Trefferstopp bei Gegnern.
  - Erste Klasse des Vertical Slice.

### Arkanistin (`Mage`, Figur `mage`; früher „Zaubermeisterin“)
- **Rolle:** langsame, wuchtige Kombos. Zerbrechlich (Ist: 70 HP, Tempo 2,8, Power 4).
- **Startwaffe:** Vierer-Kombo, danach wieder von vorn:
  1. Kristallprojektil
  2. aufsteigender Stabbogen
  3. Runenkreis
  4. ballistischer Sternenorb mit Implosion
- **Talentrichtung:** Fläche (Weite Glyphen), Sternenorb, Bannkreis, Elementarfokus, Supernova.
- **Aussehen** (Figur von Codex, seit 29.11.): lavendelfarbenes Haar mit langen Zöpfen und Mondspange, dunkle Robe mit hellem Rock, Sternenstab. Klassenfarbe violett-blau.
- **Soll (Auftrag 25.11.):**
  - „Wuchtig“ heißt **Macht durch Phasen und Klarheit**: Aufladen, Entladung, Implosion. Bildschirmfläche ist kein Maßstab.
  - Auf niedriger Stufe sind die Effekte kompakt, der Sternenorb wird mit der Entwicklung sichtbar größer.
  - Robe und Haare schwingen spürbar nach (lange Stoffflächen sind ihr Hauptmerkmal für Sekundärbewegung).

### Waldläufer (`Ranger`, Figur `ranger`)
- **Rolle:** schneller Fernkampf, viele kleine Treffer, Gruppenkontrolle. Beweglich (Ist: 82 HP, Tempo 4,2, Power 1).
- **Startwaffe:** fester Zwölf-Schuss-Zyklus:

  | Schuss | 1 | 2 | 3 | 4–8 | 9 | 10 | 11 | 12 |
  |---|---|---|---|---|---|---|---|---|
  | Angriff | Pfeil | Pfeil | 3er-Salve | je ein Pfeil | 5er-Salve | Pfeil | Pfeil | Pfeilhagel |

  - Eine Salve zählt als ein Schritt.
  - Ein Pfeil trifft dasselbe Ziel nur einmal.
- **Talentrichtung:** Tempo, Salvenbreite, Pfeilhagel, Sturmköcher.
- **Aussehen** (Figur von Codex, seit 29.11.): helles Haar, olivgrüner Kapuzenmantel, Lederkleidung, Köcher, Bogen. Klassenfarbe grün mit Naturakzenten.
- **Soll (Auftrag 25.11.):**
  - Hohe Frequenz verlangt **kleine, präzise Projektile** mit feiner Spur.
  - Die Wucht steckt in Salve und Hagel, nicht im Einzelpfeil.
  - Ton gedrosselt und variiert, damit Dauerfeuer nicht ermüdet.

### Samurai (`Samurai`, Figur `samurai`; vierte Klasse seit 29.11.2026, Nutzerentscheidung)
- **Figur:** erwachsene Schwertkämpferin mit dunkelgrünem Zopf, rotem Umhang, schlichter dunkler Kleidung und genau einem Nodachi (bestätigte Vorlage: `FirstGame_ArtPack/characters/fourth_samurai_comparison_2026-11/Samurai_B_InGame_Mockup_v5_RedCape_SingleNodachi.png`). Sie ist der **Größenmaßstab** für künftige Figuren und Bosse; der blonde Schwertmeister ist es nicht mehr.
- **Spiel:** Nahkampf mit weiter Reichweite: langer Schnitt, schmaler weiter Stich, breiter Fächer; Hits 4–6 Doppelschnitt, Durchstoß, Fächersturm ([[Progression & Builds]]). Grundwerte der Schwertklasse (neue Zahlen nur für Reichweite und Kette, ungetestet); **Soll seit 30.11.: eigene Grundwerte** wie jede Klasse. Fehlende Bilder (Stehen, Treffer, Tod, Slide, Hechtsprung) liefert der Nutzer mit Codex.
- **Platzhalter:** Stehen, Drehen und Treffer sind die Bereitschaftspose; Gehen ist das Laufen; Fallen und Landen sind Teile des Sprungs; Hechtsprung und Slide Teile der Rolle; Tod ist die Hocke des Sprungs. Standhöhe 82–84 px. Künstlerische Abnahme durch den Nutzer; die endgültige Grafik entsteht mit Codex.

### Neue Charaktermodelle (Nutzeraufträge 28. und 29.11.)
- **Urteil des Nutzers (28.11.):** Die alten Figuren sahen schlecht aus und lagen unter dem Niveau der Gegner; sie werden komplett neu gestaltet.
- **Stand 29.11. (Nutzerauftrag):** Die Lieferung von Codex (`FirstGame_ArtPack/characters/entwuerfe_2026-11/`, alle Zustände in acht Richtungen) ist eingebaut, die alten Figuren und die Standbild-Vorschau vom 28.11. sind entfernt ([[Charaktergrafik]]).
  - **Acht Richtungen**, davon fünf gezeichnet (unten, unten links, links, oben links, oben), die rechten gespiegelt. Damit ist die Frage „vier oder acht“ entschieden.
  - **Die Figur der Bewegungsbögen** (größerer Kopf, Chibi-Proportion) ist die Spielfigur; der schlankere Drehbogen vom 28.11. ist nicht mehr im Spiel, weil es zu ihm keine Animationen gibt.
  - **Standhöhe 80 px**, ein Maßstab für alle Bilder einer Klasse; der Import gleicht den von Bild zu Bild wechselnden Maßstab der Lieferung aus.
- **Für künftige Lieferungen** (aus der Prüfung vom 29.11.): jedes Bild im selben Maßstab wie das Standbild abgeben (nicht einzeln auf die Zelle vergrößern), eine Palette für alle Richtungen, Figur am Körper ausrichten (nicht an der Umrissmitte).
- **Ausweichstufen** (Rückschritt, Phasendash, Phasenlauf; `bewegungsstufen/`): nur Bildentwürfe im ArtPack, nicht im Spiel. Mechanik offen (Nutzerentscheidung 29.11.).

## 4. Offene Entscheidungen
1. ~~Klassennamen~~: entschieden am 25.11.: Schwertmeister, Arkanistin, Waldläufer (im Spiel umgesetzt).
2. **Waffenfortschritt:** Die Karten vom 25.11. sind seit 28.11. entfernt. Neues System bestätigt 30.11.: je Endboss ein Fund, der den Auto-Hit erweitert; Einzelheiten offen.
3. ~~Umhang-Slot / neue Ausrüstungsplätze~~: entfällt am 26.11. abends. Umhänge gehören zur Figur, Rüstung ist unsichtbar ([[Visuelles Leitbild & Animation]] 5.5a).
