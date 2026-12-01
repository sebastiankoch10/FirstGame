---
tags: [handoff, status]
updated: 2026-12-01
agent: Codex
---
# Übergabe (wird nach jeder Aufgabe überschrieben, max. ~40 Zeilen)

**Zuletzt dran:** Codex, 01.12.2026 (Talentbaum-Konzept und Editoranforderung für Claude vorbereitet; keine Spielcodeänderung). Davor: Claude, 30.11.–01.12.2026, Gesamtauftrag „alles abarbeiten, was ansteht“.

## Stand
- **Umgesetzt und getestet (Suiten PASS):** K7 Aufräumen samt Durchsicht des Kanons · K10 Kampfregeln, Haki-Stufe · K11a zufällige Bossfähigkeiten · K8 drei Spielstände, Kontostufe, Lauf-Ende, Titelmenü mit Ladebildschirm · K2 Kampagne (neun Level, drei Akte) · K9 Ausrüstung (vier Seltenheiten nach Level, dauerhaft) · K3 Talentbaum für drei Akte (49–50 Knoten, 130–133 Punkte je Klasse) · **K12 keine Gefahrenmarkierungen** (alle Attacken kündigen sich durch sich selbst an) · **K11b ein Boss-Ablauf** für alle Hauptbosse · **K4 Runden 0–2** (Level 1).
- **K4 Balancing:** Stufen kosten 45 %, nach vollem Build gehen Stufen ohne Wahl weiter (Bots: Stufe 63–72 bei Minute 30 mit Kontostufe 7, Ziel 60–90); Startwaffen +40 %, Arkanistin 46 / 72. Daten, Befehle, Seeds: `QA/data/balance-2026-12-01/`.
- **Spielstand-Simulation Akt 1 (01.12., ohne Unverwundbarkeit, 48 Läufe):** kein Bot schafft Level 1 in 6 Versuchen. Nahkampf wird besser und scheitert ab Versuch 4 am Drachen; Fernkampf stirbt in Minute 3–6 (Waldfee-Flächen, Spucke) und kommt nicht voran. Bericht `QA/data/balance-2026-12-01/k4-act1.md`.
- **Tests zuletzt (01.12.):** docs, anchors, static, Regression 820, Feature 984, Boss 199, Level 48, Klassen 151, Welt 100 PASS; Review 23 und Visual 30 PASS mit K11b. Perf NOT RUN.
- **Neue Designübergabe:** Talentbaum-Entwurf und Editoranforderungen stehen in [[Progression & Builds]] unter „Oberfläche“; Bild: `FirstGame_ArtPack/ui/menu_style_tests_2026-11/talent_tree_mix_1_3_2026-12-01.png`. Konzept noch nicht umgesetzt oder persönlich abgenommen.

## Offen (nur zur Information; was als Nächstes kommt, entscheidet der Nutzer)
- **Entscheidung nötig:** Auto-Hits 30–40 % gegen große Sprünge aus den Auto-Hit-Stufen ([[Roadmap & Vertical Slice]] „Offene Fragen“, Vorschlag dort). Heute 16–24 % bei Kontostufe 7, 44–56 % bei 25.
- **Einschätzung nötig:** Ist Level 1 beim eigenen Spielen zu schwer (Waldfee, Drache als Endboss, kaum Fortschritt nach frühem Tod)? Davon hängt die nächste K4-Runde ab.
- K4 weiter: Schwierigkeit je Level über alle neun Level, Regel gegen Wegtanken, Waldläufer ab Kontostufe 7 am langsamsten; frisches Konto: Bosse der offenen Waldphase stehen in der vollen Horde.
- Neue Optik ohne Marker (Vorzeichen, Bilder der Hexen, des Behemoth, der Minibosse und Gegner) ist eine erste Fassung des Agenten; eigene Effekte je Boss entwirft der Nutzer. Lesbarkeit im Spiel nicht vom Nutzer gesehen.
- Nur in Testkopien geprüft: Spielstände, Ausrüstung im Spielstand, Gamepad (simuliert), Übernahme alter Stände (`savegame_adopt_old` nie ausgeführt).
- Erste, ungetestete Werte: Kampagnenfaktoren, Ausrüstung, neue Talentknoten, Kontostufen, Startwaffen.
- Slash-Grafik, Icons (Variante 1 bis zur Wahl), Musik und Titelstil kommen vom Nutzer.

## Bekannte Bugs / Risiken
- **GameMaker schreibt alte Fassungen zurück:** Beim Öffnen „Neu laden“ wählen; geändert sind viele Skripte, `ObjectBossMonster/Step_0`, `ObjectController/Draw_73`.
- Sporadischer Absturzcode 0xC0000005 beim Beenden der Testprogramme, nach vollständigem Ergebnis als PASS gewertet.
- Die IDE meldet in `scripts/gameplay` einen Parse-Fehler bei `default: { … }` (Fehlalarm, kompiliert).
- Nicht von Claude: `.cache/` und Codex-Ordner im ArtPack liegen unversioniert; dort nichts überschreiben oder löschen.
