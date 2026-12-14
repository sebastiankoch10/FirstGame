---
tags: [handoff, status]
updated: 2026-12-14
agent: Codex
---
# Übergabe

**Zuletzt dran: Codex, 14.12.2026** · K66, Tempel (Probe), Grafiklieferung 5 von 5.

## Stand
- Die Aschebraut dreht sich aus der Arabeske über die Pirouette in die offene Haltung. Ein Schleierteil schwingt hinter der Figur und drei Glutrosen kreisen davor. [Vorschau](../FirstGame_ArtPack/probe_tempel_2026-12/vorschau.html) und [Lieferdaten](../FirstGame_ArtPack/probe_tempel_2026-12/lieferung.json). Siehe [[Assets & Pipeline]] 2.7 und [[Tests & QA]].
- Alle fünf Grafiklieferungen sind abgelegt. Für den Einbau sind Kleinteile, der Laubpavian (Entwurf 02), Seidenkönigin, Glasheilige und Aschebraut bereit. Claude übernimmt den Einbau in die Probe. Plan in [[Roadmap & Vertical Slice]] K66. Keine Änderung am Spiel und kein Import durch Codex.

- **Claude, 14.12.:** Die Waldmusik von Codex („Mondpilzpfad“, ab Minute 25 „Das Tor im Nebel“) ersetzt die alte Musik. Die Hörprobe im Spiel steht aus; die Musik ist rund 5 dB leiser als vorher ([[Audio]]).

## Übergabe für den Einbau
- `FirstGame_ArtPack/probe_tempel_2026-12/README.md` erläutert die Zuordnung. Maßstab 0,5. Monster mit fünf gezeichneten Richtungen, rechte Seite spiegeln, Schlagkontakt in Bild 04. Je Boss vier Hauptposen, vier Übergänge, vier Teile und vier Effektstücke mit je drei Ebenen. `replaces` verweist auf K64, `insert` kennzeichnet Übergänge. Zeiten und Trefferflächen bleiben beim Spiel.
- `python tests/tools/art/temple_delivery.py --check-export` prüft die komplette Lieferung. Die Aufnahmen der Posen und Ebenen liegen in `quellen/`.

## Prüfstand
- Formatprüfung PASS für Schritt 5 mit 438 RGBA-Bildern in 63 Folgen. Drehung, Schleier, Rosen und Flammen in der Posen- und Ebenenfolge geprüft. Persönliche Abnahme offen.
- Spieltests für diese reine Grafiklieferung NOT RUN. Die fünf K64-Bosse sind im bisherigen Standard eingebaut. Zuletzt Stufe 3 PASS nach Wiederholung des Feature-Tests ([[Bugs & Ideen]]).

## Offen (Information)
- Der Rechner startete unter paralleler Testlast zweimal unerwartet neu. Testläufe einzeln.
- Fremde Änderungen an Projektdatei, Spawner, Berichten und dem Einbau der Spielfiguren bleiben erhalten. Kein Push.
