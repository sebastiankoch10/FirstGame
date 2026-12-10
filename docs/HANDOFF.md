---
tags: [handoff, status]
updated: 2026-12-10
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 10.12.2026 (morgens)** · Nachtauftrag zum Spieltest 09.12. abends: Paket A (K51) mit Nachtrag nach der Sichtprüfung, danach der 2D-Wald entfernt (Nutzer: „die es nicht mehr geben soll“). Zwei Commits. Konzeptbilder zum Kugelhagel (K53) liegen dem Nutzer vor, gebaut ist davon nichts.

## Stand
- **Welt:** Nur noch 3D. `RoomMenu` und `RoomWorld3D`; Akt 1 Wald → Tempel → Versunkener Tempel, Akt 2 Burg Nebelgrat ([[Level & Welten]], [[Welt 3D]]). Der Einzelboss-Testmodus startet im 3D-Level, alle Suiten, Aufnahmen und Simulationen nutzen den 3D-Wald.
- **Paket A (K51):**
  - Rotes Treffer-Blinken als Silhouette ohne weißen Blitz.
  - Todesanzeige mit deutschen Namen (`hurt_hazard_name`); ist die Zeile zu lang, steht eine zweite Zeile darunter.
  - Lebensleisten, dritte Ladung, Untergrenzen des Gegnerschadens, Bosse ×0,7, mehr Gegner am Start ([[Kampf & Begegnungen]]).
- **Hydra A** von Codex ist geliefert, der Einbau bleibt zurückgestellt (Nutzer 08.12.).
- **Balancing:** nichts geändert.

## Tests (10.12.)
- **Stufe 3 PASS:** docs, static, anchors, effects, regression 628, feature 1234, boss 287, level 46, visual 30, world 165, review 23.
- Der Lauf in der Nacht brach ab, weil Windows um 02:00 ein Update installiert und den Rechner neu gestartet hat.
- **Prüfer `qa`:** Doku-Lücken, Makroreste und drei verlorene Prüfungen der Welt-Suite, alles behoben.
- **`visual-qa`:**
  - Blinken deckungsgleich und ohne weißen Blitz; Todeszeilen lesbar und innerhalb der Karte.
  - Die eingebackene Bodenlinie mancher Posen färbt sich beim Blinken rot. Ein Ausschnitt im Code wurde verworfen; Lösung sind Posen ohne die Linie.
  - Ältere Befunde stehen in [[Bugs & Ideen]] „Sichtprüfung Paket A“.
- **Simulationen** (Stufe 4) sind auf den 3D-Wald umgestellt, aber NOT RUN.

## Als Nächstes (wartet auf den Nutzer)
- **K53 Kugelhagel:** drei Fassungen und ein Größenvergleich im Scratchpad der Sitzung (`k53_A/B/C.png`, `k53_groesse.png`). Das heutige Gegnergeschoss („Flug“, etwa 64 px) ist für dichte Muster zu groß. Empfehlung: Mischung nach Rang und ein kleines Grundgeschoss bei Codex. Der Code der Muster liegt vorbereitet im Scratchpad (`bullet_patterns.gml`, `b_apply.py`), eingebaut wird erst nach dem OK.
- **Frage an den Nutzer:** Fehler bei Eliten beheben? `elite_make` wendet ×1,25 Schaden und ×1,2 Größe nicht an ([[Bugs & Ideen]]).
- **Danach:** K52 schlichte Auto-Hits und K54 Formen, jeweils erst mit Konzeptbildern; Elemente je Level; K55 HUD.

## Offen (Information)
- **Ruckler:** Der Weltverlauf kostet beim Schließen der Tore auch in normaler Spielzeit etwa 21 ms in einem Bild ([[Bugs & Ideen]]).
- **Reste des 2D-Walds** (tote Nachbearbeitung, Zweige `!w3_on()`, Blüten der Lichtungen) und Spieler im Gedränge verdeckt: [[Bugs & Ideen]].
- **Wartet auf Codex:** Samurai-Combos, Symbole der Reaktionen, Morgenstern, Gegner des Versunkenen Tempels, Waldböden, Grundgeschoss (falls bestellt).
- **GameMaker:** beim Öffnen „Neu laden“ wählen (`Room1`, drei Objekte, 22 Sprites entfernt). `ObjectSpawner/Step_0.gml` (Leerzeile der IDE) bleibt uncommittet; Commits sind lokal, kein Push. Fremde unversionierte Ordner nicht anfassen.
