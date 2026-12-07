# Auftrag an Codex: Gegner des Versunkenen Tempels

Stand 07.12.2026. Anlass: Spieltest des Nutzers, Punkt 20 in `docs/Bugs & Ideen.md`: „Andere Gegner im Versunkenen Tempel: nicht dieselben wie im Wald; welche, entscheidet der Agent.“ Bisher kämpft der Held in allen drei Leveln gegen dieselben Figuren: die Skelette (Krieger, Späher, Wache) und die Sonderformen des Waldes (Fee, Schlange, Irrwisch, Elite-Irrwisch).

**Geprüft und verworfen:** Die ungenutzten Sätze im Projekt (Schleim, Golem, Pflanze, Eber aus dem ArtPack 0.1, dazu der Fuchs) taugen nicht. Sie haben 64 px, nur eine Blickrichtung und den runden Stil des ersten Prototyps, der nicht zu den Skeletten und Wächtern passt. Der Fuchs ist der Begleiter der Arkanistin. Der blaue Schleim mit Gesicht liegt zu nah an einer bekannten Figur eines anderen Spiels.

**Arbeitsteilung.** Codex zeichnet die Figuren und ihre Angriffsbilder. Claude macht Regelwerk, Werte, Farben der Effekte, Einbau und Tests. Nur Bilder und Begleitdateien liefern: kein Spielcode, keine GameMaker-Ressourcen, kein Import, kein Push.

**Regeln.** Es gelten `docs/Design/Visuelles Leitbild & Animation.md`, `docs/Design/Fähigkeiten, VFX & Audio.md` und das Stilregelwerk `FirstGame_ArtPack/vfx/AUFTRAG_CODEX_STILREGELWERK_2026-12.md`.
- Eine Pixelgröße; nichts hochskaliert.
- Transparenter Hintergrund, keine Rasterlinien.
- Körperbilder ohne Angriffseffekte.
- Andere Spiele dienen nur als Referenz für Bewegung; nichts kopieren.
- Maßstab sind die Wächter (`FirstGame_ArtPack/enemies/waechter_2026-12/`), nicht die Entwurfstafeln der Waldgegner (eine Pose je Aktion, dunkler Grund).

## Die Welt
Ein überfluteter Tempel:
- blasse Steinplatten unter knöcheltiefem Wasser, Nebel über dem Wasser;
- ein trockener Saal mit vier Toren, in dem der Endboss wartet;
- der Schreinwächter aus hellem Stein mit grünem Tuch.

Die Gegner sind, was das Wasser aus dem Tempel gemacht hat: ertrunkene Diener und Wachen, und Wesen aus Stein, Muschel und Strömung. Sie sollen sich auf hellem, nassem Stein gut abheben, also eher dunkle oder satte Körper mit klarer Silhouette.

## Die sieben Figuren
Jede Figur übernimmt im ersten Schritt die Rolle und das Verhalten einer Waldfigur. Der Einbau tauscht dann nur die Figuren je Level aus, und die Werte bleiben gleich. Namen, Gestalt und Einzelheiten sind Vorschläge; Codex darf sie ändern, wenn die Rolle lesbar bleibt.

| Figur (Vorschlag) | Rolle wie im Wald | Verhalten, das die Figur lesbar machen muss | Standhöhe |
|---|---|---|---|
| **Ertrunkener Diener**: aufgequollenes Tempelgewand, Algen, ein Bronzehaken als Waffe | Skelettkrieger (Nahkampf, Masse) | geht auf den Helden zu, schlägt zu | etwa 90 px |
| **Muschelläufer**: kleines, schnelles Wesen, das eine zerbrochene Tempelurne oder Glocke als Gehäuse trägt | Skelettspäher (schnell, wenig Leben) | huscht heran, kurzer Biss oder Stoß | etwa 60 px |
| **Korallenwache**: schwere Tempelwache, von Korallen und Seepocken überwachsen, mit Steintafel als Schild oder Hammer | Skelettwache (zäh, schwerer Schlag) | langsam; holt sichtbar zum schweren Schlag aus | etwa 110 px |
| **Wasserspeier**: kleine steinerne Tempelfratze mit Fischzügen, hüpft auf Flossen | Waldschlange (schnell, spuckt ein Geschoss) | bleibt kurz stehen, reißt das Maul auf, spuckt einen Wasserstrahl | etwa 60 px |
| **Laternenseele**: schwebender Geist eines Tempeldieners mit Laterne | Waldfee (hält Abstand, wirkt eine Fläche am Ort des Helden) | schwebt auf Abstand, hebt die Laterne, über dem Helden fällt ein Tropfen oder Lichtkegel | etwa 86 px |
| **Strudel**: lebender Wirbel aus Wasser mit Tempelscherben darin | Irrwisch (kommt heran, Ausbruch um sich) | dreht sich auf, entlädt sich ringsum | etwa 74 px |
| **Tiefenpriesterin** (Elite): große Priesterin aus Wasser und Tuch mit Ring aus Strömung | Elite-Irrwisch (großer Ausbruch) | sammelt den Ring, entlädt ihn weit | etwa 130 px |

## Bilder je Figur
- **8 Richtungen**, Zeilenfolge wie bei den Wächtern; Zellen 128 × 128 (Tiefenpriesterin 192 × 192), Füße auf einer festen Zeile, die `figur.json` nennt.
- **Zustände:**
  - Stehen: 4 Bilder.
  - Laufen bzw. Schweben: 6–8 Bilder.
  - Angriff: 6–8 Bilder (Ausholen, Treffer, Nachschwingen); das Trefferbild nennt `figur.json`.
  - Treffer: 3 Bilder.
  - Tod: 6–8 Bilder.
- **Korallenwache zusätzlich: Ausholen zum schweren Schlag**, 3 Bilder je Richtung: Heben, gehaltene Spannung mit leichtem Zittern, Loslassen. Diese Pose muss sich klar vom schlichten Angriff unterscheiden: höher, breiter, länger gehalten. Das Spiel hält das zweite Bild bis zu 1 s.
- **Angriffsbilder** (Effekt, ohne Figur), je drei Phasen wie in `attack_effects_reference.png` des Waldes, nach dem Stilregelwerk in der neutralen Grautreppe mit drei Lagen; Claude färbt sie:
  - Hieb des Dieners;
  - Biss des Muschelläufers;
  - Wasserstrahl des Speiers (Geschoss und Aufprall);
  - Tropfen oder Lichtkegel der Laternenseele (Fläche mit 50 px Halbmesser);
  - Ausbruch des Strudels (66 px);
  - Ausbruch der Priesterin (116 px).

## Reihenfolge
1. **Stilprobe, dann Halt:** eine Tafel mit allen sieben Figuren in der Richtung unten (Stehen und eine Angriffspose), daneben die Samurai und der Schreinwächter zum Größenvergleich, vor einem Stück nassem Tempelboden. Der Nutzer urteilt.
2. Nach dem Urteil die vollständigen Sätze, zuerst die drei Grundfiguren (sie machen den Großteil der Horde aus), dann die vier Sonderformen.

## Ablage und Lieferung
- `FirstGame_ArtPack/enemies/versunkener_tempel_2026-12/<figur>/` je mit:
  - `README.md`: was geliefert ist, Zellmaße, Abweichungen, was fehlt;
  - `figur.json`: Zellmaße, Fußpunkt, Trefferbild des Angriffs, Zeilen- und Richtungsfolge;
  - `lieferung.json`: Quellen und Prompts wie bisher.
- Die Stilprobe liegt als `tafel_stilprobe.png` im Ordner `versunkener_tempel_2026-12/`.
- **Vor der Abgabe prüfen:**
  - transparenter Hintergrund, Zellen exakt, eine Pixelgröße;
  - keine Effekte in den Körperbildern, kein Boden außer auf der Tafel.
- **Abschluss nach AGENTS.md:**
  - Commit auf `entwicklung` mit `[Codex] …`;
  - Eintrag in `docs/LOG.md` und `docs/HANDOFF.md`;
  - kein Push;
  - was auf das Urteil des Nutzers wartet, steht im HANDOFF als „wartet auf den Nutzer“.
