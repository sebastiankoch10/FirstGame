---
tags: [handoff, status]
updated: 2026-12-14
agent: Codex
---
# Übergabe

**Zuletzt dran: Codex, 14.12.2026** · K64, fünf Endbosse aus [[Boss-Design]]. Der Nutzer hat den Bau aller fünf ohne weitere Planfreigaben beauftragt.

## Stand K64
- Level 2 Seidenkönigin, 4 Glasheilige, 5 Grabastronom, 6 Aschebraut, 7 Maskenprozession. Die ersten beiden Hauptbosse jedes Levels bleiben. Level 3 hat weiterhin die Hydra. Level 5 bis 7 nutzen vorläufig den Wald.
- Alle fünf im [[Boss-Testmodus]] über „Bosskampf“, Minute 30, mit neun Einzelangriffen oder dem ganzen Kampf in vier Phasen. Auch im Testraum wählbar. GameMaker bei geöffnetem Projekt neu laden, dann F5.
- [[Bosse]] erklärt Code und Grafik, [[Bosskatalog]] zeigt die Angriffsdaten. Die Startwerte folgen dem bisherigen Endboss. Für eine persönliche oder künstlerische Abnahme wurde kein Status gesetzt.

## Prüfstand
- PASS für Kompilieren, docs, effects, anchors, static, boss (423), world (175), regression (628), feature (1492), level (46) und visual (30). Die Boss-Suite prüft alle 45 Angriffe, 20 Phasen, den Riss in der Seide, Sieg, Truhe und Aufräumen. Im regulären Tempel und in der Burg wurden Auftritt und Abschluss zusätzlich geprüft.
- Feature zuerst FAIL mit 0xC0000005 bei der Fähigkeitswahl. Unveränderter Wiederholungslauf PASS, Ursache weiter offen ([[Bugs & Ideen]]).
- Technische Sichtprüfung an Stichproben aus dem Spiel ohne bestätigten Fehler. Vor- und Trefferbilder aller fünf sowie Bildfolgen zum neunten Angriff. Details in [[Tests & QA]].

## Offen (Information)
- [[Bugs & Ideen]] zu K64 enthält die offenen Punkte zu Lesbarkeit, Feinarbeit und Langzeittests. Keine Balanceänderung oder Simulation.
- **Probelevel im neuen Standard (Nutzer 14.12., K66):** Plan freigegeben, Bau in einer neuen Sitzung („K66 bauen“). Soll in [[Visuelles Leitbild & Animation]] 4.4; Codex hat den Auftrag `FirstGame_ArtPack/AUFTRAG_CODEX_PROBELEVEL_TEMPEL_2026-12.md`. K65 ruht und geht darin auf.
- K63 mit aufgenommenen Klängen ist eingebaut. Hörabnahme K63 und Spieltest K62 stehen aus.
- Zwei unerwartete Neustarts unter Testlast am 13.12., Ursache offen. Testläufe einzeln.
- Fremde Änderungen an `ObjectSpawner/Step_0.gml`, IDE-Sortierung der Projektdatei und lokale Berichte bleiben erhalten. Kein Push.
