---
tags: [handoff, status]
updated: 2026-12-03
agent: Claude
---
# Übergabe (wird nach jeder Aufgabe überschrieben, max. ~40 Zeilen)

**Zuletzt dran:** Claude, 03.12.2026 nachts, großer Auftrag nach dem zweiten Spieltest (Roadmap K30–K39); dazwischen Codex, 03.12. 00:29 (Grafikentwürfe, keine Code-Änderung). **Alles lokal committet, nichts gepusht.** GameMaker war während der Arbeit offen: beim Öffnen „Neu laden“ wählen (neue Skripte `spell_variants`, `abilities_v3`, `combo_charges`, `reactions`).

## Stand (Reihenfolge der Arbeit)
- **Kanon:** Entscheidungen und Entwürfe in [[Progression & Builds]] (Fähigkeiten, Wahlränge, Kombo-Ladungen, Reaktionstabelle), [[Kampf & Begegnungen]] 7, [[Boss-Design]] E3, [[Fähigkeiten, VFX & Audio]] („Alle Attacken in Tiefe“, Glutwind), [[Klassen]] 3 (Auto-Hits 1–9 und Entladungen aller Klassen), [[Leitbild]] 2.
- **K32 Horde:** 100 Gegner bei Minute 5, 260 bei Minute 30 (Obergrenze 300), Schwarmwellen, Eliten mit Eigenschaften.
- **K30 Fähigkeiten:** 4 + 4 Plätze, 12 + 12 im Angebot, Wahlränge 3/6/9 für alle 24, Wahlfenster im Level-up.
- **K31 Kombo-Ladungen:** Knoten „Ladung“ und „Kombo 7–9 und Makellos“, Hits 7–9, 32 Entladungen.
- **K36:** festes Element je Fähigkeit, 15 Reaktionen (die Waffe zündet), Fusion auf Rang 9, Duo-Karten (`scripts/reactions`).
- **K34 Teil 1:** Sumpfbehemoth und Zwillingshexen spielen geschriebene Kämpfe (vier Phasen, Kessel in ihren Farben, Enrage); Glutwind über Durchflug und Spur der Zwillinge (ihr Schachbrett).
- **K35 Teil 1:** Glutschweif des Feuerballs, drehender Trichter im Schwerkraftbrunnen.
- **Leistung:** Kesselwand 7,5 → 4,1 ms je Bild (kleine Trichter mit einem Band).
- **Codex-Bildauftrag abgeschlossen (Codex, 03.12., Commit `178df618`):** Held Entwurf 1, Arkanistin/Fuchs Entwurf 3 gewählt (Nutzer, [[DECISIONS]]); 32 Figurenbilder, 30 Auto-Hit-/Sonderposenbilder und 44 Effektbilder liegen in `FirstGame_ArtPack/characters/held_fuchs_2026-12/`, `characters/hits_2026-12/` und `vfx/attacken_2026-12/`. Konzeptgrafik, keine GameMaker-Ressourcen; exakte 160×160-Zellen, 8 Richtungen und Framezuschnitte sind ausdrücklich noch nicht bestätigt. Dateien und offene Punkte stehen in den jeweiligen READMEs. Einbau bleibt K38/K39.

## Tests (03.12.)
- Docs, Anker, Static, Regression 841, Boss 199, Level 48, Klassen 151, Grafik 30, Welt 100: PASS.
- Feature 1126: zwei von drei Läufen brachen mit 0xC0000005 in Stufe 16 ab (Tonsystem, schon vor dieser Arbeit, siehe unten); mit dem Endstand Feature 1126, Regression 841, Klassen 151, Level 48 PASS.
- Aufnahmen geprüft: Durchflug der Zwillinge, Schwerkraftbrunnen, Feuerball.

## Offen (nur zur Information; was als Nächstes kommt, entscheidet der Nutzer)
- **Aus dem Auftrag:** K33 Stärke nach Bot-Messung einstellen; K34 übrige Attacken von Behemoth und Zwillingen in Tiefe, Minibosse, Länge der Drachenattacken; K35 übrige Zauber und Gegner; K37 gründlicher Durchgang über die Oberfläche (größere Ladungsrauten, Übersicht der Reaktionen im Pausemenü, Hinweis im Wahlfenster); K38/K39 Einbau der Codex-Bilder.
- **Leistung der Bosskämpfe:** Lastmessung 23–25 ms je Bild (27.11.: 17–18 ms), Posten in [[Bugs & Ideen]].
- **Sichten:** alles vom 02.12. im eigenen Spiel; Werte sind erste Werte.

## Bekannte Bugs / Risiken
- **GameMaker schreibt alte Fassungen zurück:** beim Öffnen „Neu laden“.
- Absturzcode 0xC0000005 der Testprogramme: beim Beenden und (03.12.) mitten im Lauf; eingegrenzt auf das Tonsystem (ohne Ton 0 von 9 Abstürzen, mit Ton 9 von 31), Ursache offen ([[Bugs & Ideen]]).
- Mehr als etwa 250 Gegner drücken die Bildrate unter 60; `runtime_cap` senkt dann den Bestand.
- Nicht von Claude: `.cache/` und Codex-Ordner im ArtPack liegen unversioniert; dort nichts überschreiben oder löschen.
