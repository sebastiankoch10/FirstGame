---
tags: [handoff, status]
updated: 2026-12-05
agent: Codex
---
# Übergabe

**Zuletzt dran: Codex, 05.12.2026** · 3D-Stilprobe Paket 1 und Reaktionsgrafiken; Claudes paralleler Stand bleibt unten erhalten.

## Codex-Lieferung 05.12.
- 3D-Paket 1 bereit: `FirstGame_ArtPack/world3d/level2/README.md` (neun Teile, zwei Eevee-Bilder). **Look-Entscheidung des Nutzers vor Paket 2/3**, keine künstlerische Abnahme.
- Reaktionsquellen bereit: `FirstGame_ArtPack/vfx/stil_2026-12/reaktionen/README.md` (alle zwölf Gruppen, 15 Ordner/81 Ebenen-PNGs, Zündung in sieben Elementen; kein Haki). Bestehende Bögen unverändert.
- **PASS:** docs, Export/Format/Maß/Loopheuristik und unabhängige technische Sicht-/Werkzeugprüfung. **NOT RUN:** Import/Laufzeit, Licht-/Treffer-/Tonsynchronität; Einbau bei Claude. Fremde laufende Änderungen unverändert erhalten.

## Stand
- **Zündregel:** Nur Hit 3, 6 und 9 mit dem Element ihres großen Knotens verbrauchen einen Zauberzustand und lösen die Reaktion aus. Ohne Element bleibt der Zustand stehen (Nutzerwahl). Geschosse und späte Flächen tragen ihren Hit als Stempel ([[Zauber & Passiva]] Reaktionen).
- **Sichtbarkeit:** Ein Zauberzustand färbt den ganzen Körper im Element. Eingefrorene sind ganz hellblau und halten ihr Bild an, Blitz zuckt an und aus, Feuer glüht. Beim Zünden blitzt der Körper auf und schwillt an, dazu ein kleiner Funkenstoß. Der Reaktionsname steht jetzt lesbar in Großbuchstaben; vorher war nur der erste Buchstabe zu sehen (Schriftfehler).
- **Zauber-Reiter:** Das Überfahren einer Verbindungslinie öffnet ein Fenster: Wirkung und Auslöser, „Deine Kombination“ und darunter die Fusion des Paars ([[UI, HUD & Menüs]]).
- **Testhilfen:** Spawn-Anzahl in Zehnern (1–100). Knopf „Stufenaufstieg (Test)“ über dem Testhilfen-Knopf: echter Stufenaufstieg mit Karten, auch Fusion und Gabe.
- **Entschieden (Nutzer 05.12.):** Fusion bleibt bei höchstens 2 + 1 bei 3 aktiven Plätzen ([[DECISIONS]]).
- Keine Balancing-Zahlen, keine Review-Einträge, keine persönliche Freigabe.

## Tests (05.12., Stufe 3, nach der letzten Änderung)
- **PASS:** docs, anchors, static, regression (841), feature (1171), boss (199), level (48), classes (151), world (100).
- **Aufnahmen** `record_scene.py combat --hits 3 --element 0 --learn LIGHTNING|FROST_NOVA`: PASS, keine Ausnahmen. 6 bzw. 7 Reaktionen in 10 s; Bilder geprüft und gelöscht.
- **NOT RUN:** Simulationen (Stufe 4 nur auf Auftrag), Leistungsmessung mit vielen Zuständen, Fenster und Knöpfe von Hand im laufenden Spiel (nur über Feature-Tests geprüft).

## Offen (Information; nächste Arbeit entscheidet der Nutzer)
- Bilder der Reaktionen selbst sind erste Fassungen. Ein Zündbogen in Gegnergröße **wartet auf Codex**.
- Fehler: Namen der Elite-Eigenschaften zeigen nur den ersten Buchstaben (gleiche Schriftursache, nicht behoben). Weitere Punkte: [[Bugs & Ideen]] oberste Zeile.
- **Nutzer 05.12. (früher genannt):**
  - Filter-Probe wieder ausbauen.
  - Spiel verkleinern (18–19 GB).
  - Später ein Level in echtem 3D ([[Roadmap & Vertical Slice]] Zeile 14).
- GameMaker: beim Öffnen „Neu laden“ wählen. Die IDE hat `FirstGame.yyp` und `get_spell_data.yy` umsortiert; das ist nicht von Claude und bleibt uncommittet.
- Fremde unversionierte Grafik-, Audio- und Vorschauordner sowie `.cache/` unverändert lassen.
