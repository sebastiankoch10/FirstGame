---
tags: [handoff, status]
updated: 2026-11-28
agent: Claude
---
# Übergabe (wird nach jeder Aufgabe überschrieben, max. ~40 Zeilen)

**Zuletzt dran:** Claude, 2026-11-28. Auftrag „Große Gameplay-, Progression-, Welt- und Kampfsystem-Überarbeitung“. Plan und Status je Schritt: [[Roadmap & Vertical Slice]] Abschnitt 6. **Ü1–Ü9 umgesetzt und lokal committet; laut Auftrag nicht gepusht.** Offen ist Ü10 (Balancing mit Bots und Spieltests).

## Stand
- **Boss-Zeitplan, alle Level:** Minibosse Minute 5/15/25 (Waldwächter, Runenwächter, Dornenhüter), Hauptbosse Minute 10/20/30 mit 3/6/9 Fähigkeiten nach Begegnung ([[Bosse]]). Wald: Der Übergang beginnt mit dem Tod des Minibosses der Minute 25.
- **Bossattacken:** Ursprung am Körper (`bv2_anchor`), gezielt gekürzte Vorläufe und Pausen, dichterer Feuerstrahl ([[Boss-Design]] H3).
- **Elementarpartikel statt Münzen** ([[Elemente]]): Erfahrung plus dauerhafter Bestand je Element; große Talentknoten mit Glut, Frost, Sturm verändern den Auto-Hit ([[Talente]]); Elementarkugeln und Bewegungstalente im Charaktermenü.
- **Fähigkeiten** ([[Zauber & Passiva]]): 6 aktive und 6 passive im Angebot, je 3 Plätze. Aktive per Taste **Q / E / F** oder **1 / 2 / 3** (auch gehalten), Ziel am Mauszeiger. Passiva: Erneuerung, Splitterschild, Lebensschild, Frosthauch, Hirschgeist, Lichtfee.
- **Level-ups:** 59 statt 113 bei gleicher Erfahrung über die Zeit; je Stufe zusätzlich Stufenwachstum; Talentpunkte alle 2 Stufen.
- **Ausprobieren:** F5, normales Spiel. Zum schnellen Testen: Hauptmenü → Testmodus → Freie Szene (5.000 Partikel je Element, fertiger Build mit drei aktiven und drei passiven Fähigkeiten), Taste T für Talente und große Knoten.
- **Tests 28.11.:** Regression 817 und Klassen 151 (beide im Altmodus, siehe unten), Feature 459, Boss 199, Level 198, Welt 75, docs, anchors, static PASS. `visual` und `perf` nicht gelaufen; keine visual-qa-Runde, Aufnahmen nur selbst gesichtet.

## Offen (nur zur Information, nicht ungefragt abarbeiten)
- **Ü10 Balancing:** Alle Zahlen der Überarbeitung sind erste, ungetestete Designwerte (Fähigkeiten, Passiva, Stufenwachstum, Elementkosten, Minibosse, Boss-Zeiten). Kein Spieltest in Echtzeit.
- **Altmodus:** `regression` und `classes` prüfen weiter das alte System (18 + 18, sechs automatische Plätze, `global.spell_legacy_mode`). Sie auf das neue System umzuschreiben und die Bot-Simulationen anzupassen gehört zu Ü10 ([[Bugs & Ideen]]).
- Review-Szenarien und Freie Szene mit „Zauber dazu“: Der Zauber liegt auf dem letzten aktiven Platz und wird per Taste gewirkt, nicht mehr automatisch.
- Begleiter und Minibosse haben abgeleitete bzw. prozedurale Grafik (Zwischenlösung); keine eigenen Klänge für Elemente und Passiva.
- Aus früheren Aufträgen: übrige Bosse mit Markerwarnungen, neue Figurengrafik BLOCKED.

## Bekannte Bugs / Risiken
- GML: Instanz-IDs sind Referenzen (`id mod 6` bricht zur Laufzeit ab); `pi` ist eine Konstante, kein Variablenname; ein `//`-Kommentar in einer Einzeilen-Anweisung schluckt den Rest. Nach jeder Änderung `compile_check.py`.
- `qa.py` mit umgeleiteter Ausgabe braucht `PYTHONIOENCODING=utf-8`. `record_scene` nie parallel starten.
- **GameMaker schreibt alte Fassungen zurück (zweimal am 28.11.):** Ist ein Objekt in der IDE geöffnet, während Agenten seine Event-Dateien ändern, speichert die IDE beim Schließen oder nach „Speichern“ im Änderungsdialog ihren alten Stand. Betroffen war `objects/ObjectCoin/*` (Stand 24.11., Absturz „ObjectCoin.element not set“). Erkennen: `git status` zeigt Event-Dateien, die bytegleich mit einem alten Commit sind. Beheben: `git checkout -- <Dateien>`, in GameMaker „Neu laden“ wählen.
