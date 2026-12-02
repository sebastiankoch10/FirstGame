# Auftrag an Codex: Held mit Morgenstern und Arkanistin mit Fuchs

Stand 02.12.2026. Auftrag des Nutzers: „Den Schwertmeister mit dem Helden mit neuen Sprites und die Arkanistin mit dem Fuchs austauschen … alle Animationen, die noch nicht da sind … Sprites für alle Richtungen, Animationen, inklusive Auto-Attacks … vor allem der Held mit dem Morgenstern, da möchte ich coole [Auto-Attacks].“ Die Entwürfe gibt es noch nicht.

**Sofort ausführen.** Arbeite die Schritte nacheinander ab, ohne weitere Rückfrage. Einzige Ausnahme ist die Wahl des Entwurfs in Schritt 1, die trifft der Nutzer. Nur Bilder liefern. Kein Spielcode, keine GameMaker-Ressourcen, kein Import, kein Git-Push. Den Einbau macht Claude danach mit eigenen Werkzeugen.

## Maßstab und Stil (verbindlich, wie die Samurai)
- **Größenreferenz:** die Samurai in `FirstGame_ArtPack/characters/samurai_animation_drafts_2026-11/` (grüner Zopf, roter Umhang, Nodachi). Beide neuen Figuren stehen genauso groß (Standhöhe etwa 82–84 px in einer 160-px-Zelle) und wirken wie aus demselben Spiel: gleiches Pixelraster, gleiche Lichtrichtung (von oben links), dunkle Umrisslinie, 24–40 Farben je Figur.
- Keine Kopien fremder Figuren oder Spiele. Die GBA-Referenz in `references/` dient nur für die Qualität, nicht als Vorlage.
- **Körperbilder ohne Attackeneffekte:** keine Schwungbögen, Funken, Explosionen oder Staubwolken in den Figurenbildern. Effekte nur auf eigenen Bögen (Schritt 4). Bewegungsunschärfe an der Waffe selbst (Schmierbild) ist erlaubt.
- **Gewicht:** Bewegungsqualität wie gute 16-Bit-Action-RPGs: Ausholen, Schlag, Nachschwingen, Gewicht im Körper. Haare, Umhang, Kette und Fuchsschwanz schwingen nach.

## Schritt 1: Entwürfe (der Nutzer wählt)
- Je Figur **drei Entwürfe auf einem Bogen**, jeweils von vorn, von der Seite und von hinten, dazu eine Kampfpose.
  - **Held mit Morgenstern** (ersetzt den Schwertmeister): ein Held mit Morgenstern, also Kugel mit Stacheln an einer Kette. Klar lesbare Silhouette, die Kette deutlich sichtbar.
  - **Arkanistin mit Fuchs:** die Arkanistin mit einem Fuchs als ständigem Begleiter. Der Fuchs ist ein eigenes Wesen, etwa halb so hoch wie sie, und hat eine magische Note (Leuchten an Schwanz oder Ohren).
- Ablage:
  - `FirstGame_ArtPack/characters/held_fuchs_2026-12/entwuerfe/held_entwuerfe.png`
  - `FirstGame_ArtPack/characters/held_fuchs_2026-12/entwuerfe/arkanistin_fuchs_entwuerfe.png`
- Zeig beide Bögen dem Nutzer, lass ihn je Figur einen Entwurf wählen und mach dann ohne weitere Rückfrage weiter.

## Schritt 2: Bewegung (beide Figuren und der Fuchs)
- **Bogenformat**, gleich für jeden Bogen:
  - eine Animation je Bogen;
  - **8 Zeilen = 8 Richtungen** in dieser Reihenfolge: unten, unten-links, links, oben-links, oben, oben-rechts, rechts, unten-rechts;
  - Spalten = Posen;
  - jede Zelle 160 × 160 px, transparenter Hintergrund, Füße auf Zeile 144, Körpermitte in der Zellmitte;
  - **alle Zellen eines Bogens im selben Maßstab**, kein einzelnes Vergrößern auf Zellgröße.
  - Alle acht Richtungen zeichnen und nicht spiegeln: Waffe und Fuchs sind nicht symmetrisch.
- **Animationen und Posenzahl:**

  | Animation | Posen |
  |---|---|
  | Stehen | 4 |
  | Gehen | 8 |
  | Laufen | 8 |
  | Drehen | 2 |
  | Sprung | 3 |
  | Fallen | 2 |
  | Landen | 2 |
  | Ausweichrolle | 6 |
  | Hechtsprung | 3 |
  | Slide | 3 |
  | Treffer | 3 |
  | Tod | 5 |

- **Fuchs als eigene Figur**, eigene Bögen im selben Format, Standhöhe etwa 40 px:

  | Animation | Posen |
  |---|---|
  | Stehen | 4 |
  | Laufen | 6 |
  | Sprung auf ein Ziel | 5 |
  | Zauber (Schwanz leuchtet) | 4 |
  | Rolle mit der Arkanistin | 4 |
  | Treffer | 2 |

- **Ablage:** `FirstGame_ArtPack/characters/held_fuchs_2026-12/<figur>/<animation>.png`. Ordner `held`, `arkanistin`, `fuchs`. Dateinamen wie `laufen.png` oder `ausweichrolle.png`.

## Schritt 3: Auto-Hits 1–9 (das Wichtigste)
Die Auto-Hits laufen als Folge 1–9: einmal 1–9, danach Schleife 7-8-9. Die Hits 1–3 sind schnell, 4–6 stärker, 7–9 die stärksten. Jeder Hit braucht 4–6 Posen: Ausholen, Schlag (die Trefferpose), Nachschwingen. Wiederum 8 Richtungen je Bogen, ein Bogen je Hit. Ablage: `.../<figur>/hit1.png` bis `hit9.png`.

- **Held mit Morgenstern** (Vorschlag von Claude; Codex darf die Bewegungen verbessern, die Wirkung muss erkennbar bleiben):
  1. Schwung: seitlicher Schlag mit der Kugel.
  2. Rückschwung: dieselbe Bahn zurück.
  3. Überkopfschlag: die Kugel kracht vor ihm in den Boden.
  4. Kettenwirbel: die Kugel kreist einmal ganz um ihn.
  5. Kettenwurf: die Kugel fliegt an der langen Kette weit nach vorn und kehrt zurück.
  6. Sprungschlag: er springt hoch und schlägt mit beiden Händen in den Boden (Finale).
  7. Doppelwirbel: zwei Kreise mit wachsender Kette.
  8. Kettenpeitsche: die Kette peitscht im großen Bogen vor ihm.
  9. Himmelsspalter: die Kugel glüht und reißt mit einem mächtigen Schlag den Boden auf.
- **Arkanistin mit Fuchs:** Bei jedem Hit hat der Fuchs eine eigene Rolle; er ist Teil der Attacke, nicht nur Begleiter. Die Hits nach Namen:
  1. Sternenbolzen
  2. Sternensichel (der Fuchs springt mit)
  3. Glyphenkreis (der Fuchs zeichnet ihn mit dem Schwanz)
  4. Sternenorb
  5. Sternenfächer
  6. Supernova (beide)
  7. Sternenlanze
  8. Doppelnova (sie und der Fuchs je eine)
  9. Kometenfall (der Fuchs ruft ihn)
  
  Die Posen des Fuchses je Hit kommen auf eigene Bögen: `.../fuchs/hit1.png` bis `hit9.png`.
- **Readme je Figur:** `.../<figur>/README.md` nennt je Bogen die Zahl der Posen und **welche Pose der Treffer ist**. Danach richtet Claude die Trefferzeit aus.

## Schritt 4: Effekte der Auto-Hits (eigene Bögen)
Je Hit ein Effektbogen ohne Figur, mit transparentem Hintergrund und Zellen von 192 × 192 px:
- **Held:** Schlagbogen der Kette, Bodenriss, Staub und Splitter. Hit 9 mit glühendem Riss.
- **Fuchs-Hits:** Sternenlicht, Glyphen, Fuchsfeuer.

Gebaut wie die 3D-Effekte des Drachen: eine ferne Lage (klein, dunkel), ein leuchtender Kern, eine nahe Lage (groß, hell) und Höhe über dem Boden statt flacher Flächen. Ablage: `.../effekte/<figur>_hit<n>.png`.

## Abschluss
Am Ende `FirstGame_ArtPack/characters/held_fuchs_2026-12/README.md` mit:
- der Liste aller Bögen;
- der gewählten Entwurfsnummer;
- Hinweisen, wo Posen fehlen oder unsicher sind.

Nichts im Spiel ändern. Kurzer Bericht an den Nutzer: was fertig ist und was fehlt.
