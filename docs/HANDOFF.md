---
tags: [handoff, status]
updated: 2026-12-06
agent: Codex
---
# Übergabe

**Zuletzt dran: Codex, 06.12.2026** · Drei Grafikpakete für Effekte im Raum geliefert. Claude hatte zuletzt Teil A „Arbeitsstruktur straffen“ und den Versunkenen Schrein abgeschlossen.

## Stand
- **Effekte im Raum (Teil B, Grafikquellen):** Bosskörper und -flächen, Einzelklinge, Seele, Pfeil, zwölf Teilchen und vier Auto-Hit-Tafeln unter `FirstGame_ArtPack/vfx/stil_2026-12/raum/` und `FirstGame_ArtPack/vfx/attacken_2026-12/nachtrag/`. Format und technische Sichtprüfung PASS. Import und Laufzeit NOT RUN.
- **Level 2 in 3D (K47, [[Welt 3D]]):** `RoomShrine` mit der Welt von Codex (44 Teile an 2337 Plätzen, 58 Lichter, Kaustik), Wasserfläche, Mondschatten, Tiefenunschärfe, Lichter über die Lichtkarte des 2D-Lichtsystems. Verlauf wie im Wald mit festem Bossplatz: Nebel ab Minute 25, Miniboss und Endboss im Saal, Level-Ende. Gegner und Bosse sind die des Waldes, Zahlen unverändert.
- **Pixeleffekte der Welt (`scripts/w3_pixfx`):** Flammen in Schalen, an Kerzen und Laterne; Wasserringe an Füßen (Schritt, Stand, Platscher, Horde, Bosse), im trockenen Saal keine; Nebelbänke an der Zonenfront und tief im Nebel (die gezeichneten Ovale des Waldes entfallen im 3D-Level).
- **Fundorte, Ziele, Karte, Gamepad:** gelten jetzt in jedem Raum eines Laufs. Im Schrein stehen die Orte aus Bausatzteilen (Platzhalter), die Karte (Tab) zeigt den Grundriss, Ziel ist der Saal. Der Held hinter einer Mauer zeigt sich als helle Silhouette.
- **Reaktionsnachtrag:** schräge Blitze der Gewitterwolke (Bogen nach Lage von Wolke und Ziel, nie skaliert), große Zündung an Bossen und Minibossen, große Formen für Dampf, Magma und Schneesturm bei aktiver Gabe ([[Zauber & Passiva]], [[Techniken & Farben]] 5.3).
- **Level zum Testen (05.12.):** In Entwicklungs-Builds ist jedes Level wählbar (Levelwahl zeigt „Test“); ein Sieg dort zählt nicht für den Spielstand. Level 2 steht in der Levelwahl als „Versunkener Schrein“, noch ohne Vorschaubild ([[Level & Welten]]).
- **Arbeitsstruktur (Teil A, 05.12.):** `AGENTS.md` enthält nur noch dauerhafte Regeln (116 statt 253 Zeilen). Neu: ein Auftrag, ein Commit; große Aufgaben mit einem Plan am Anfang, danach ohne Rückfragen; immer vorher fragen bei kostenpflichtigen Diensten, Balancing-Zahlen, Löschen unversionierter Dateien und Push; `qa` ist Prüfer vor dem Commit ([[DECISIONS]]).
- Keine Balancing-Zahlen geändert, keine Review-Einträge, keine persönliche Freigabe. `world3d_basic` bleibt gelöscht.

## Tests (05.12., Stufe 3, Endstand)
- PASS `docs`, `anchors`, `static`, `regression` 627, `feature` 1171, `boss` 235, `level` 48, `visual` 30, `world` 142.
- Im ersten Lauf FAIL `world` (3 von 142): ein Gegner pendelte vor der Saalwand (behoben in `w3_nav_dir`), die Nebelprüfung kam im Test zu früh (Test wartet jetzt auf die geschlossene Zone), eine Zeitmessung im Wald lag einmal über 4 ms (im zweiten Lauf nicht mehr, Ausreißer unter Last).
- NOT RUN: `review`, `perf`, Simulationen (Stufe 4).
- Danach „Level zum Testen“ und Levelwahl: Kompilieren PASS, Suiten NOT RUN (Nutzer: nicht groß testen). Teil A: `docs` PASS (nur Doku).

## Aufnahmen (angesehen, danach gelöscht)
- PASS `w3tour`: acht Orte mit Kampf, Tor mit Flammen, Held hinter einer Wand, fünf Fundorte.
- PASS `world --level 1 --minute 8`: Nebelbänke an der Zonenfront ab Minute 25, Saal, Miniboss, Endboss.
- PASS `techrx` (Wald) und `techrx --level 1`: Blitze treffen unter der Wolke und am Fuß des Ziels (Funken etwa 10 Pixel rechts davon), große Gabenformen, große Zündung am Boss.

## Offen (Information; nächste Arbeit entscheidet der Nutzer)
- Persönliche Abnahme von Level 2. Leistung des 3D-Levels ist nicht gemessen.
- [[Welt 3D]] „Probleme“: Torflügel ohne Kollision, zwei Bodenhöhen, Sichttrapez, Texturen ohne Mipmaps, kein Mondschatten von Torbogen und Fundorten, Silhouette nur für den Helden.
- Wartet auf Codex ([[Bugs & Ideen]]): Blitze für Ziele nördlich der Wolke, eigene Fundorte des Schreins, Normale an `bodenplatte_schief`, eigene Gegner und Bosse des Schreins, Windfarbe.
- **Teil B „Ein Aussehen für alle Effekte“:** Neue Raum- und Auto-Hit-Bögen sind bereit für Einbau und Laufzeitprüfung durch Claude. Danach die 13 Wünsche aus dem Spieltest ([[Bugs & Ideen]], erster Abschnitt). Posenlieferung separat in `59c65e482`.
- `tests/reports/` mit 113 alten Dateien (42 MB); Spiel verkleinern (eigener Auftrag).
- GameMaker: beim Öffnen „Neu laden“ wählen. Die IDE hat `FirstGame.yyp` (umsortiert) und `ObjectSpawner/Step_0.gml` (Leerzeile) selbst verändert; nicht committet. Die letzten Commits sind lokal (nicht gepusht).
- Fremde unversionierte Ordner (`.cache/`, `FirstGame_ArtPack/audio/`, Boss-Entwürfe, `preview-tools`) unverändert lassen.
