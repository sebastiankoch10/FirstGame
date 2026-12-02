---
tags: [handoff, status]
updated: 2026-12-02
agent: Claude
---
# Übergabe (wird nach jeder Aufgabe überschrieben, max. ~40 Zeilen)

**Zuletzt dran:** Codex, 03.12.2026 (Grafikentwürfe; keine Code- oder GameMaker-Änderung). Claude-Dateien im Arbeitsbaum blieben unangetastet. Claude: großer Auftrag nach dem zweiten Spieltest (Roadmap K30–K39); beim Öffnen in GameMaker „Neu laden“ wählen (neue Skripte `spell_variants`, `abilities_v3`, `combo_charges`, später `reactions`).

## Stand (02.12., Reihenfolge der Arbeit)
- **Kanon:** Entscheidungen und Entwürfe in [[Progression & Builds]] („Fähigkeiten, Wahlränge und Kombo-Ladungen“, Reaktionstabelle), [[Kampf & Begegnungen]] 7, [[Boss-Design]] E3, [[Fähigkeiten, VFX & Audio]] („Alle Attacken in Tiefe“, Glutwind), [[Klassen]] 3 (Katalog der Auto-Hits 1–9 und Entladungen aller Klassen), [[Leitbild]] 2.
- **K32 Horde:** 100 Gegner bei Minute 5, 260 bei Minute 30 (Obergrenze 300), Schwarmwellen, Eliten im Takt mit Eigenschaften; Leistung für die dichtere Horde (Grenze etwa 250 Gegner bei 60 Bildern).
- **K30 Fähigkeiten:** 4 + 4 Plätze, 12 + 12 im Angebot (sechs neue aktive, sechs neue passive, `scripts/abilities_v3`), Wahlränge 3/6/9 für alle 24 (`scripts/spell_variants`), Wahlfenster im Level-up, Testraum-Knopf je Fähigkeit.
- **K31 Kombo-Ladungen:** Knoten „Ladung“ und „Kombo 7–9 und Makellos“, Hits 7–9 aller Klassen, 32 Entladungen (`scripts/combo_charges`), Anzeige an der Auto-Hit-Leiste. Der Kombo-Abschluss wird jetzt auch im Nahkampf gemeldet (vorher nur Fernkampf).
- **K36 Reaktionen, Fusion, Duo:** vorbereitet bzw. in Arbeit (siehe LOG).
- **Codex-Bildauftrag abgeschlossen (03.12.):** Held Entwurf 1, Arkanistin/Fuchs Entwurf 3 gewählt; 32 Figurenbilder, 30 Auto-Hit-/Sonderposenbilder und 44 Effektbilder liegen in `FirstGame_ArtPack/characters/held_fuchs_2026-12/`, `characters/hits_2026-12/` und `vfx/attacken_2026-12/`. Konzeptgrafik, keine GameMaker-Ressourcen; exakte 160×160-Zellen, 8 Richtungen und Framezuschnitte sind ausdrücklich noch nicht bestätigt. Dateien und offene Punkte stehen in den jeweiligen READMEs. Einbau bleibt K38/K39.

## Tests
- Phase 2–4: alle Suiten PASS (Feature 1111, Regression 835, Boss 199, Level 48, Klassen 151, Grafik 30, Welt 100; Welt einmal knapp über 4 ms im Dickicht-Schritt, Wiederholung PASS).
- Phase 5: Feature 1117 PASS; volle Reihe siehe LOG.

## Offen (nur zur Information; was als Nächstes kommt, entscheidet der Nutzer)
- **Noch zu tun aus dem Auftrag:** K33 Stärke nach Bot-Messung einstellen; K34 alle Bosse als Ultimate in 3D mit Glutwind (Schachbrett der Hexen „komplett voll“), Länge der Drachenattacken; K35 3D für vorhandene Zauber und Gegner; K37 gründlicher Durchgang über die ganze Oberfläche (u. a. größere Ladungsrauten, Übersicht der Reaktionen im Pausemenü); K38/K39 Einbau der Codex-Bilder.
- **Sichten:** alles vom 02.12. im eigenen Spiel (Wahlfenster, neue Fähigkeiten, Ladungen, Eliten, Horde); Werte sind erste Werte.
- Weiter offen von früher: Schwierigkeit von Level 1 im eigenen Spiel, K4 über alle neun Level, Regel gegen Wegtanken.

## Bekannte Bugs / Risiken
- **GameMaker schreibt alte Fassungen zurück:** beim Öffnen „Neu laden“.
- Sporadischer Absturzcode 0xC0000005 beim Beenden der Testprogramme, nach vollständigem Ergebnis als PASS gewertet.
- Mehr als etwa 250 Gegner drücken die Bildrate unter 60; `runtime_cap` senkt dann den Bestand.
- Nicht von Claude: `.cache/` und Codex-Ordner im ArtPack liegen unversioniert; dort nichts überschreiben oder löschen.
