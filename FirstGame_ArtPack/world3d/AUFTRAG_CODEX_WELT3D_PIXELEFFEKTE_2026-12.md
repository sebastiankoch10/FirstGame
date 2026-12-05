# Auftrag an Codex: Pixel-Effekte der 3D-Welt von Level 2

Stand 05.12.2026, geschrieben von Claude für Codex. Ergänzt `AUFTRAG_CODEX_WELT3D_LEVEL2_2026-12.md` (dort bleibt alles gültig; Paket 2 und 3 haben Vorrang).

**Erledigt 05.12.2026:** Codex hat Flammen, Wasserringe und Nebelschwaden geliefert (`FirstGame_ArtPack/vfx/stil_2026-12/welt_level2/`), Claude hat sie eingebaut (`scripts/w3_pixfx`, `docs/Systeme/Welt 3D.md`). Dieser Auftrag ist abgeschlossen und bleibt als Nachweis des Formats stehen.

**Grund:** Level 2 „Versunkener Schrein“ läuft im Spiel in 3D. Licht, Wasseroberfläche, Nebel und Tiefenunschärfe sind Technik und fertig. Drei Dinge sind gezeichnete Formen und fehlen: die Flammen in den Feuerschalen, die Wasserringe an den Füßen und die Schwaden des Nebels, der das Level ab Minute 25 schließt. Bis deine Bögen da sind, zeigt das Spiel dort nichts Gezeichnetes (nur Licht, Glutpunkte und einfache Ellipsen).

## 0. Format (wie bei den Reaktionsbögen)
- Graustufen auf deiner Grautreppe, transparenter Hintergrund, Ebenen `_ferne`, `_kern`, `_naehe` (wo unten nicht anders genannt).
- 1 Kunstpixel = 2 × 2 Dateipixel, 1 Welteinheit = 2 Dateipixel. 1 m = 48 Welteinheiten; eine Figur ist 80 Welteinheiten hoch.
- Nicht einzeichnen: Bodenschatten, Glühen, Randlinien, flache Farbflächen, Schrift. Farbe, Licht, Höhe und Bewegung über den Boden setzt Claude.
- Ablage: `FirstGame_ArtPack/vfx/stil_2026-12/welt_level2/<name>/` mit `README.md` und `lieferung.json` wie bisher (Zeilen, Spalten, Zellgröße, Ansatzpunkt, Bildzeit).
- Keine Spieldateien anfassen (`sprites/`, `scripts/`, `objects/`, `datafiles/`, `FirstGame.yyp`); den Import macht Claude.

## 1. Flamme der Feuerschale (Priorität 1)
**Im Spiel:** Acht Feuerschalen stehen paarweise an den vier Toren des Saals (dein Teil `feuerschale`, 1,16 m breit, 1,24 m hoch, Licht-Marker bei 1,33 m). Sie sind die wärmsten Lichter des Levels und zeigen den Weg zum Saal. Die Flamme steht als aufrechtes Pixelbild auf dem Schalenrand.

**Gebraucht:** Ordner `feuerschale_flamme/`.

| Zeile | Inhalt | Spalten |
|---:|---|---:|
| 1 | ruhige Flamme, Schleife ohne Sprung | 8 |
| 2 | auflodernde Flamme (ein Stoß nach oben, endet in Bild 1 der Zeile 1) | 8 |
| 3 | kleine Flamme für Kerze und Laterne (`licht_kerze`, `licht_laterne`), Schleife | 6 |

- **Maß:** Zeile 1 etwa 34 breit und 44 hoch (Welteinheiten), Zeile 2 bis 64 hoch, Zeile 3 etwa 8 × 12.
- **Zellen:** 256 × 256, Ansatz (0,5; 0,85) = Mitte des Schalenrands. Zeile 3 im selben Raster.
- **Ebenen:** Ferne = hintere Zungen und dünner Rauch, Kern = Flammenkörper, Nähe = lösende Funken.
- **Aussehen:** eine Flamme mit Körper, die atmet (Zungen wandern, die Spitze reißt ab), kein Flackern zwischen zwei Bildern. Aus der Spielkamera gesehen (52° von oben): Man sieht leicht in die Schale hinein, der Fuß der Flamme ist ein flaches Oval.

## 2. Wasserringe an den Füßen (Priorität 2)
**Im Spiel:** Fast das ganze Level steht knöcheltief unter Wasser. Figuren, Gegner und Bosse laufen darin. Ohne Ringe wirken sie aufgeklebt.

**Gebraucht:** Ordner `wasser_ringe/`. Diese Bilder liegen **flach auf dem Wasser**: Zeichne sie **senkrecht von oben** (echte Kreise). Die Schrägsicht macht die Kamera.

| Zeile | Inhalt | Durchmesser am Ende | Spalten |
|---:|---|---:|---:|
| 1 | Schritt: ein Ring läuft auseinander und reißt auf | 44 | 6 |
| 2 | Stand: zwei langsame Ringe, Schleife | 36 | 8 |
| 3 | Platscher (Ausweichrolle, Landung, Tod eines Gegners): Ring mit Kranz | 96 | 8 |
| 4 | schwerer Schritt eines Bosses | 200 | 8 |

- **Zellen:** 512 × 512, Ansatz in der Mitte.
- **Ebenen:** nur `_kern` (Ringe, helle Kämme) und `_naehe` (einzelne Spritzer und Glanzpunkte). Keine Ferne.
- **Aussehen:** dünne, unterbrochene Kämme statt geschlossener Linien; nach außen schwächer. Kein Schaum als Fläche.

## 3. Schwaden des Nebels (Priorität 3)
**Im Spiel:** Ab Minute 25 zieht Nebel vom Rand über das Wasser und treibt den Spieler in den Saal (wie der Nebel im Wald). Die Welt darunter färbt Claude bereits violett ein. Es fehlen die Schwaden selbst, die über dem Wasser stehen und die Kante der Zone zeigen.

**Gebraucht:** Ordner `nebel_schwaden/`.

| Zeile | Inhalt | Maß (Welteinheiten) | Spalten |
|---:|---|---:|---:|
| 1–3 | drei verschiedene Schwaden, jede eine Schleife ohne Sprung | 170 × 70 | 8 |
| 4 | Schwade entsteht (endet in Bild 1 der Zeile 1) | 170 × 70 | 6 |

- **Zellen:** 512 × 256, Ansatz (0,5; 0,9) = Wasserlinie unter der Schwade.
- **Ebenen:** Ferne = breiter, dünner Schleier, Kern = dichter Körper, Nähe = einzelne Fetzen davor.
- **Aussehen:** liegende, zerfaserte Bänke knapp über dem Wasser, oben offen, unten weich auslaufend (kein harter Rand an der Wasserlinie). Figuren müssen dahinter lesbar bleiben: viel Lücke, keine geschlossene Wand.

## 4. Bericht
- Je Ordner kurz: was fertig ist, was unsicher ist.
- Die künstlerische Abnahme macht der Nutzer. Keine persönliche Freigabe simulieren, kein Push.
