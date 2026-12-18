# Auftrag an Codex: die sechs neuen Reaktionen (K72)

Stand 18.12.2026. Anlass ist der Auftrag des Nutzers vom 17.12. (K72, `docs/Design/Roadmap & Vertical Slice.md`). Jedes Element reagiert jetzt mit jedem anderen. Die sechs Paare aus Wind, Erde, Licht und Dunkelheit haben eine Reaktion und damit auch eine Fusion.

Der Nutzer hat für diese sechs eine Ausnahme gemacht. Claude baut sie zuerst selbst, einfach animiert, ohne Konzeptbilder („Mach du das einfach“). **Codex überarbeitet sie danach** in der Qualität der Reaktionen vom 05.12. (`FirstGame_ArtPack/vfx/stil_2026-12/reaktionen/`, `README.md` und `NACHTRAG.md` dort). Es gibt keine Frist. Der Auftrag beginnt erst, wenn der Nutzer ihn freigibt.

**Regeln:**
- `docs/Design/Visuelles Leitbild & Animation.md`, `docs/Design/Fähigkeiten, VFX & Audio.md` und `docs/Design/Techniken & Farben.md`.
- Drei Ebenen (fern, Kern, nah), eine Pixelgröße, keine Skalierung.
- Farben aus den Rampen von `scripts/style_colors`: Wind 6, Erde 5, Licht 7, Dunkelheit 4 bzw. die Materie „void“.
- Bilder wie bei den Reaktionen vom 05.12.: vier Spalten Ein- und Auslauf und eine Schleife mit 10 Bildern je Sekunde.
- Schaden, Klang und Licht fallen auf die Spalte 3. Das regelt Claude beim Einbau (`tech_fx_lead`).

## Die sechs Reaktionen

Die Stellen im Code: `rx_fire` und `rx_field_draw_k72` in `scripts/reactions/reactions.gml`. Die Werte sind erste Werte des Agenten.

| Paar | Name | Was passiert | Heute gezeichnet als | Wunsch an Codex |
|---|---|---|---|---|
| Wind + Erde | Sandhose | Eine Sandhose zieht 4 s vom Helden weg. Sie packt alle 0,35 s einen normalen Gegner, schleudert ihn 70 px hoch hinaus und schmettert ihn in seine Nachbarn (Radius 44 px). | Wirbel `hzd_tornado` in der Erdpalette mit kreisenden Körnern; der Gegner fliegt im Bogen (`fm_lift`), Erdkämme `welle_erde` beim Aufschlag | Sandhose mit Staubfahne; Aufschlag als Staubring mit Brocken |
| Wind + Licht | Lichtschwingen | Schwingen aus Licht tragen den Helden 4 s: 25 % schneller, seine Waffentreffer markieren (Zustand Licht). | Zwei Fächer aus Lichtstrichen am Rücken, die schlagen | Schwingen aus Licht in drei Ebenen, Ein- und Auslauf, Federfunken; muss zur Figur passen, ohne sie zu verdecken |
| Wind + Dunkelheit | Spuk | Schatten heulen um das Ziel; normale Gegner bis 150 px fliehen 3 s. | Kreisende Schattenpunkte mit Schweif, ein Ring beim Heulen, ein dunkles Zeichen über jedem Fliehenden | Heulende Schatten, die um das Ziel jagen; dazu ein Zeichen über dem Kopf (16 × 16) |
| Erde + Licht | Bergkristall | Ein leuchtender Kristall bricht aus dem Boden und lockt normale Gegner (170 px) bis zu 5 s an. Wer an ihm steht, schlägt ihn; nach etwa 6 s Schlägen oder am Ende zerspringt er, sein Licht trifft alle bis 110 px. | Kristall aus Dreiecken mit Sockel, Risse beim Verschleiß; Ring `ring_nova` in Licht beim Zerspringen | Kristall mit Steinsockel: Aufbrechen, Leuchten, Risse, Zerspringen |
| Erde + Dunkelheit | Erdgrab | Der Boden öffnet sich (100 px), schadet allen und verschlingt normale Gegner unter 30 % Leben. | Dunkle Spalte mit Rissen, Kämme `welle_erde`, kleine Gruben, wo Gegner verschwinden | Spalte, die sich öffnet und schließt; Gegner versinken darin |
| Licht + Dunkelheit | Finsternis | Ein Kreis aus Zwielicht (110 px) steht 4 s: Gegner darin nehmen 20 % mehr Schaden, der Held darin 25 % weniger. | Dunkle Bodenfläche mit Lichtpunkten am Rand, verfinsterte Sonne darüber | Zwielichtkreis am Boden, darüber eine Verfinsterung; kein Kreisindikator ohne Inhalt |

Die Namen und Wirkungen stehen seit 11.12.2026 im Design-Kanon (`docs/Design/Formen & Elemente.md` Abschnitt 5).

Befunde der technischen Bildprüfung (`visual-qa`, 18.12.2026) an der einfachen Fassung: Figuren müssen lesbar bleiben (ein Erdausbruch über der ganzen Gruppe wurde deshalb entfernt); Lichtschwingen und Spuk brauchen deutliche Formen mit hellem Kern; das Locken des Bergkristalls soll sichtbar sein; Ränder in der Pixelgröße der Figuren, nicht weich.

## Lieferung
- Je Reaktion ein Ordner unter `FirstGame_ArtPack/vfx/stil_2026-12/reaktionen/<name>/` mit Streifen je Ebene und `lieferung.json`, wie bei den Lieferungen vom 05.12.
- Nicht anfassen: `scripts/reactions` und die Zeichenwege. Den Einbau macht Claude.
