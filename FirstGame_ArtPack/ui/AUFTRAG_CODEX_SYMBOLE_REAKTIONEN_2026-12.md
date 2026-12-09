# Auftrag an Codex: Symbole der Reaktionen, der Fusion und der Wirkungen

Stand 08.12.2026, geschrieben von Claude für Codex. Grund ist der Spieltest des Nutzers vom 08.12. (`docs/Bugs & Ideen.md` 28–32, Soll in `docs/Design/Progression & Builds.md` unter „Lesbar wie eine Sammelkarte“).

## 1. Worum es geht
- Der Nutzer will Reaktionen, Fusionen, Zauber und Talente **lesen wie eine Sammelkarte**: Symbole zuerst, der Text ergänzt nur.
  - Wer den Text einmal gelesen hat, soll später am Symbol erkennen, was passiert.
- Eine Reaktion ist eine Grundregel zweier Elemente. Im Spiel steht sie als Gleichung:
  - **[Feuer] + [Eis] = [Dampf]**, darunter eine kurze Zeile („Wolke, bremst und schadet“).
- Die sieben Elementsymbole gibt es schon (`spr_elem_<id>`, 16 und 28 px). **Sie werden nicht neu gezeichnet.** Einzige Ausnahme: der **Blitz in 16 px** (`spr_elem_lightning`, kleine Größe). Er liest sich in den Gleichungen kaum als Blitz, eher als schräge Feder ohne Zickzack (Sichtprüfung 09.12.); bitte nur diese kleine Fassung neu, die 28-px-Fassung bleibt.
- Bis zur Lieferung steht im Spiel an der Stelle jedes fehlenden Symbols der Name als Text.

## 2. Format
- **Zwei einzeln gezeichnete Größen:** 16 × 16 px und 28 × 28 px. Das ist dieselbe Größe wie bei den Elementsymbolen, damit die Gleichung in einer Zeile gleich hoch liest.
  - Das Kunstpixel ist ein Dateipixel. Nicht skalieren, die kleine Größe eigens zeichnen.
- **Graustufen auf deiner Grautreppe** wie bei den Kartenmarkern (`FirstGame_ArtPack/ui/marker/`). Die Farbe setzt das Spiel:
  - Reaktionen in der Mischfarbe ihrer beiden Elemente (wie die Linien im Elementfenster).
  - Wirkungen in einem neutralen Tintenton, im HUD hell.
- **Dunkler Rand, heller Kern**, damit das Symbol auf dem Elfenbein der Karten und auf dem dunklen HUD liest.
- **Statisch**, ein Bild je Symbol. Keine Animation (die Oberfläche bleibt ruhig).
- **Nicht einzeichnen:** Schrift, Zahlen, Rahmen, Glühen, Schatten.
- **Ablage:** `FirstGame_ArtPack/ui/symbole_reaktionen/` mit `README.md`, `lieferung.json` und einem Kontaktbogen auf Elfenbein und auf Dunkelblau.
  - Je Symbol eine Datei `<name>_16.png` und `<name>_28.png`, Namen klein, ohne Umlaute.
- Keine Spieldateien anfassen (`sprites/`, `scripts/`, `objects/`, `FirstGame.yyp`); den Import macht Claude.

## 3. Was zu zeichnen ist

### 3.1 Die 15 Reaktionen (Priorität 1)
Jedes Symbol zeigt das Bild der Reaktion, wie man es im Spiel sieht, auf eine Silhouette verdichtet. Die Bögen der Reaktionen (`FirstGame_ArtPack/vfx/stil_2026-12/reaktionen/`) sind die Vorlage für Form und Bewegung.

| Name (Datei) | Paar | Was im Spiel passiert | Kurze Zeile im Spiel |
|---|---|---|---|
| `dampf` | Feuer + Eis | Dampfwolke am Boden, bremst und schadet einige Sekunden | Wolke, bremst und schadet. |
| `ueberladung` | Feuer + Blitz | Der Gegner explodiert und trifft seine Nachbarn | Explodiert, trifft Nachbarn. |
| `splitter` | Eis + Blitz | Der Gegner zerspringt, sechs Splitter fliegen nach außen | Zerspringt, Splitter fliegen. |
| `feuersturm` | Feuer + Wind | Ein Feuertornado zieht durch die Gegner | Feuertornado zieht durch. |
| `blizzard` | Eis + Wind | Ein wandernder Schneesturm verlangsamt alles darin | Schneesturm wandert, bremst. |
| `gewitterwolke` | Blitz + Wind | Eine Wolke folgt dem Helden und wirft Blitze | Wolke folgt dir, wirft Blitze. |
| `magma` | Feuer + Erde | Der Boden wird einige Sekunden zu Lava | Boden wird zu Lava. |
| `gletscher` | Eis + Erde | Eisstacheln brechen im Kreis hervor und halten fest | Eisstacheln halten fest. |
| `erdung` | Blitz + Erde | Ein Entladungsring betäubt normale Gegner kurz | Ring betäubt kurz. |
| `sonnenfeuer` | Feuer + Licht | Der Brand heilt den Helden, solange er brennt | Brand heilt dich. |
| `prisma` | Eis + Licht | Ein Lichtstrahl bricht sich zu drei weiteren Gegnern | Strahl bricht sich dreifach. |
| `richtspruch` | Blitz + Licht | Ein Blitz trifft jeden markierten Gegner im Bild | Blitz auf alle Markierten. |
| `seelenbrand` | Feuer + Dunkel | Schwarze Flammen; stirbt der Gegner, springen sie über | Schwarze Flammen springen beim Tod über. |
| `seelenfrost` | Eis + Dunkel | Gefrorene kämpfen nach dem Tod kurz für den Helden | Gefrorene kämpfen für dich. |
| `leerenblitz` | Blitz + Dunkel | Der Blitz zieht die Gegner um das Ziel zusammen | Zieht Gegner zusammen. |

- **Seelenbrand** muss der Nutzer ohne Text verstehen („zu komplex“): eine schwarze Flamme, die von einem fallenden Körper auf den nächsten springt. Bitte zwei Fassungen zur Wahl in den Kontaktbogen.

### 3.2 Fusion und Combo-Hit (Priorität 1)
| Name (Datei) | Bedeutung |
|---|---|
| `fusion` | Zwei Fähigkeiten werden eine. Steht auf der Fusionskarte und als Abzeichen am Icon. |
| `combo_hit` | Der Abschlusstreffer einer Combo (bisher „Hit 3, 6, 9“). Er zündet die Reaktion. |

### 3.3 Wirkungen (Priorität 2)
Ein festes Vokabular für Karten von Zaubern, Talenten und Reaktionen. Später stehen diese Symbole neben der kurzen Zeile.

| Name (Datei) | Bedeutung | Beispiele |
|---|---|---|
| `flaeche` | trifft alles in einem Bereich | Dampf, Magma, Blizzard |
| `kette` | springt von Ziel zu Ziel | Prisma, Richtspruch, Kettenblitz |
| `explosion` | ein Schlag nach außen | Überladung, Splitter |
| `ueber_zeit` | Schaden oder Wirkung über einige Sekunden | Dampf, Magma, Brand |
| `verlangsamen` | Gegner werden langsamer | Dampf, Blizzard, Frost |
| `betaeuben` | Gegner stehen kurz still | Erdung |
| `festhalten` | Gegner kommen nicht vom Fleck | Gletscher |
| `zusammenziehen` | Gegner werden zu einem Punkt gezogen | Leerenblitz, Gravitationsbrunnen |
| `heilen` | heilt den Helden | Sonnenfeuer, Kriegeratem |
| `begleiter` | etwas kämpft oder folgt für dich | Seelenfrost, Gewitterwolke, Lichtfee |
| `geschosse` | etwas fliegt nach außen weiter | Splitter, Feuerball |

## 4. Abnahme
- Format im README mit PASS/FAIL je Punkt wie bisher. Einbau, Kontrast im Spiel und Laufzeit prüft Claude.
- Die künstlerische Abnahme macht nur der Nutzer.
