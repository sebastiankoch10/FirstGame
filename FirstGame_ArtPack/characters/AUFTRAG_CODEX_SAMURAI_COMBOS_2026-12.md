# Auftrag an Codex: Samurai, drei Combos

Stand 08.12.2026, geschrieben von Claude für Codex. Anlass ist der Spieltest des Nutzers vom 08.12. (`docs/Bugs & Ideen.md`, Punkt 33). Soll: `docs/Design/Klassen.md` Abschnitt 3, „Samurai“, Unterpunkt „Drei Combos“.

**Sofort ausführen, ohne Stilprobe und ohne Rückfrage.** Der Nutzer urteilt am Ende im Spiel. Liefere nur Bilder: keinen Spielcode, keine GameMaker-Ressourcen, keinen Import und keinen Git-Push.

## 1. Worum es geht
Bisher war jeder Auto-Angriff der Samurai ein schwerer Hieb, Hit 1 bis 9 in einer Folge. Seit 08.12. sind die Hiebe in drei Combos geordnet. Die Spielregeln sind schon eingebaut. Bis zu deiner Lieferung leiht das Spiel deine Posen der schweren Hiebe (`FirstGame_ArtPack/characters/hits_2026-12/samurai_schwer/`).

- **Combo 1 (Hit 1–3)** bleibt: Schnitt, Stich, Fächer, je etwa 1 s. Hier ist nichts Neues zu zeichnen.
- **Combo 2 (Hit 4–6), „Wirbel“:** Das ist eine sehr schnelle Folge („zack, zack, zack“).
  - Es sind drei Schnitte rundum in einer halben Sekunde, also je etwa 10 Bilder bei 60 Hz.
  - Sie schlägt im Stehen und im Laufen: Die Beine gehen weiter, der Oberkörper dreht mit der Klinge.
- **Finale (Hit 7–9)** läuft in fünf Schritten:
  1. Zwei schnelle Hiebe, je etwa 0,35 s: Hit 7 ist ein Hieb nach vorn, Hit 8 ein Kreuz aus zwei Schnitten.
  2. Etwa 2 s Aufladen mit leuchtendem Schwert.
  3. Ein Schnitt ganz um sie herum (Hit 9).
  4. Danach laufen 5 s lang alle 0,5 s Schwertkreise von ihr aus über das Feld, bis etwa 400 px.
  5. Der Nutzer will dieses Finale „komplett overpowered“, und so soll es auch aussehen.
- **Arbeitsteilung:**
  - Claude macht Zeitablauf, Trefferflächen, Licht, Farben der Elemente, Ebenen und den Einbau.
  - Codex zeichnet alles Gestaltete: Posen, das Leuchten der Klinge, die Bänder der Rundumschnitte und die Schwertkreise.

## 2. Format
- **Posen:** wie bei den schweren Hieben (README dort).
  - Zellen 160 × 160 px, Ursprung 80/145, Standlinie y = 144, Standfigur 82–84 px.
  - 8 Zeilen = 8 Richtungen: unten, unten links, links, oben links, oben, oben rechts, rechts, unten rechts.
  - Je Bogen 8 Zeitspalten.
- **Keine gemalten Schwungbögen, Schmierbilder, Funken oder Staub** in den Figurenbildern. Die Schnitte zeigt das Spiel über das Band „Druckkamm“.
- **Effekte** in Graustufen auf deiner Grautreppe, je drei Lagen (`_fern`, `_kern`, `_nah`), wie beim Druckkamm (`FirstGame_ArtPack/vfx/stil_2026-12/schnitt/samurai/c/`). Die Farben setzt Claude.
- **Ablage:** `FirstGame_ArtPack/characters/samurai_combos_2026-12/`.
  - Unterordner `posen/` und `effekte/`.
  - Je Unterordner `README.md`, `lieferung.json` und ein Kontaktbogen.

## 3. Was zu zeichnen ist

### 3.1 Posen (Priorität 1)
| Bogen | Hit | Bewegung | Spalten |
|---|---|---|---|
| `wirbel_a` | 4 | Schnitt rundum aus der Drehung, Klinge flach auf Hüfthöhe, der Umhang fliegt mit | 1–3 kurzer Ansatz, 4–5 die Drehung, 6–8 Übergang in den nächsten Schnitt (nicht in die Grundhaltung) |
| `wirbel_b` | 5 | Gegenschnitt rundum in die andere Richtung, Rückhand | wie `wirbel_a` |
| `wirbel_c` | 6 | dritter Schnitt rundum, tiefer und weiter, endet in einer festen Haltung (Combo-Hit) | 1–3 Ansatz, 4–5 Drehung, 6–8 Nachzug bis zur Grundhaltung |
| `wirbel_lauf` | 4–6 | **Beine allein**, Laufen in 8 Bildern, ohne Oberkörper | So kann das Spiel Laufen und Schnitt verbinden. Geht das nicht sauber, im README sagen; dann bleiben die Beine aus `wirbel_a–c`. |
| `blitzhieb` | 7 | sehr schneller Hieb nach vorn aus tiefer Haltung, kurzer Ausfallschritt | 1–3 Ansatz, 4–5 Hieb, 6–8 Nachzug |
| `kreuzhieb` | 8 | zwei schnelle diagonale Schnitte als X | 1–2 Ansatz, 3–4 erster, 5–6 zweiter Schnitt, 7–8 Nachzug |
| `aufladen` | 9 | Klinge senkrecht vor dem Körper oder über dem Kopf, breiter Stand, Spannung; als **Schleife aus 4 Bildern** (Atmen, Umhang, Haare), weil sie 2 s gehalten wird | 4 Spalten |
| `mondkreis` | 9 | der Schnitt ganz um sie herum aus dem Aufladen, eine volle Drehung, tiefer Stand | 1–3 Lösen aus dem Aufladen, 4–5 volle Drehung, 6–8 Nachzug |

### 3.2 Effekte (Priorität 1)
- **`klinge_leuchten`:** Leuchten entlang der Klinge während des Aufladens.
  - Eine Schleife aus 6 Bildern je Richtung, passend zu `aufladen` (gleiche Zellen, gleiche Klingenlage).
  - Es wird zum Ende stärker: Liefere die Schleife in drei Stärken (`_1`, `_2`, `_3`). Das Spiel blendet über.
- **`druckkamm_rundum`:** Das Band des Druckkamms für einen vollen Kreis (360 Grad), für die Hits 4–6 und 9.
  - Im Format der bestehenden Profile und Verläufe (`*_profil.png`, `*_verlauf.png`).
  - Eine Fassung schmal und schnell für Combo 2, eine breit und schwer für den Mondkreis.
- **`schwertkreis`:** Ein Ring, der von ihr aus über den Boden läuft, als perspektivische Ellipse 1 : 0,5.
  - Er soll nach Klingen aussehen, nicht nach Wasser: viele kurze Schnittkanten im Kreis, vorn heller als hinten.
  - 6 Zeitbilder vom Aufbrechen bis zum Verlöschen.
  - Das Spiel zieht ihn von etwa 24 bis 400 px auf. Zeichne ihn deshalb so, dass er in jeder Größe hält: als Profil und Verlauf wie der Druckkamm oder als Kachel des Rings.

### 3.3 Ladepunkte (Priorität 2)
- Bisher zeichnet das Spiel die Ladepunkte als kleine Rauten zwischen den Combos der Auto-Hit-Leiste.
- Bitte liefere ein eigenes Symbol in 12 × 12 px: leer, voll, und voll mit „bereit“ (die nächste Combo kommt).
  - Graustufen, ohne Text.
  - Ablage `effekte/ladepunkt/`.

## 4. Abnahme
- Format im README mit PASS/FAIL je Punkt, wie bisher. Einbau und Laufzeit prüft Claude.
- Die künstlerische Abnahme macht nur der Nutzer, im Spiel.
