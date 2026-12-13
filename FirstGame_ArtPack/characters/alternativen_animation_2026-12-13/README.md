# Alternative Spielfiguren – Animationslieferung

Auswahl: Held C **Aschenpilger**, Arkanistin A **Sternengärtnerin** mit passendem Fuchs, Waldläufer C **Grenzgänger**, Samurai C **Eisenregen**. Auftrag und Produktionsplan am 13.12.2026 bestätigt. Codex liefert Grafik und technische Exportdaten; Claude Code übernimmt den Einbau.

**Verbindlicher Lieferstatus und einzelne Sperren stehen in `lieferung.json`.** Vorläufige Exportdaten sind keine Freigabe zur ungeprüften Übernahme. Persönliche Abnahme erfolgt ausschließlich durch den Nutzer im Spiel.

## Umfang

| Figur | Folgen | Gezeichnete Bilder |
|---|---:|---:|
| Held | 20 | 800 |
| Arkanistin | 21 | 840 |
| Waldläufer | 21 | 840 |
| Samurai | 25 | 1.000 |
| Fuchs | 19 | 760 |
| Morgenstern-Kugel und zwei Kettenglieder | 8 + 1 + 1 | 10 |

Die Sollmatrix umfasst **4.250 gezeichnete Einzelbilder**. Vorhandensein und Exportprüfung sind separat im Manifest dokumentiert; diese Tabelle allein bescheinigt keinen bestandenen Test. Jede Figurenfolge hat acht zeitlich aufeinanderfolgende Posen in fünf gezeichneten Ansichten. Drei rechte Ansichten entstehen durch Laufzeitspiegelung und zählen nicht als zusätzliche Zeichnungen.

Gemeinsame Zustände der vier Menschen: `idle`, `walk`, `run`, `turn`, `jump`, `fall`, `landing`, `dodge`, `dive`, `slide`, `hurt`, `death`. Dazu die vorhandenen Klassenangriffe: Held `hit1–3`, `wirbel`, `hit7–9`, `wirbel_run`; Arkanistin und Waldläufer `hit1–9`; Samurai `hit1–9`, `charge`, `hit4_run`, `hit5_run`, `hit6_run`. Held `hit4–6` verwenden absichtlich dieselbe echte Wirbelschleife bei ihren jeweiligen Spieluhren. Fuchs: zehn Grundfolgen und neun eigene Begleitaktionen. Die exakten Dateinamen und Aliase stehen im Manifest.

## Dateien und Export

- `quellen/`: unveränderte mit dem Bildwerkzeug gezeichnete Quellen. Nur die im Manifest referenzierten Versionen sind für den Export bestimmt; frühere Quellversionen bleiben als Entstehungsnachweis erhalten. Keine Spielfiguren aus fremden Spielen übernommen.
- `frames/<actor>/<action>/<direction>/00.png` bis `07.png`: RGBA-Einzelbilder. Waffen unter `frames/weapon/`.
- `lieferung.json`: Quellen, gespeicherte Prompts, SHA-256, Zuschnitt jeder Pose, Leinwand, Ursprung, Maßstab, Phasenvorschläge, Prüfbefunde.
- `vorschau.html`: interaktive Wiedergabe der tatsächlich exportierten Einzelbilder; acht Ansichten im gleichen Weltmaßstab, Einzelbildwahl und Vorschaugeschwindigkeit.
- `vorschau/*.gif`: offline abspielbare technische Prüffilme. Die GIF-Palette betrifft ausschließlich die Vorschau, niemals die Produktions-PNGs.

Die meisten Quellen haben acht Spalten und fünf Richtungszeilen. **Geh- und Laufnachzeichnungen sowie der erste Bogenschuss können aus fünf getrennten einreihigen Streifen bestehen.** Maßgeblich sind `direction_sources` und die tatsächlichen `source_rect`-Angaben, niemals ein angenommenes 256er-Raster. Der Export erkennt getrennte Silhouetten und hält berührte äußere Bildgrenzen, fehlende Posen und mehrdeutige Körper zurück. Er zeichnet keine Ersatzposen und bewegt kein Standbild zu einer vermeintlichen Animation.

Werkzeug: `tests/tools/characters/alternate_delivery.py`; Quellwurzeln ausschließlich in `tests/tools/assets/art_paths.py`. Pillow wird benötigt (hier lokal in `.cache/animation_deps` vorhanden, nicht Bestandteil der Lieferung).

```powershell
python tests/tools/characters/alternate_delivery.py
python tests/tools/characters/alternate_delivery.py --prepare --preview
python tests/tools/characters/alternate_delivery.py --weapons
python tests/tools/characters/alternate_delivery.py --check-export
```

Aus dem Lieferordner kann die HTML-Vorschau mit einem lokalen HTTP-Server geöffnet werden, beispielsweise `python -m http.server 8873 --bind 127.0.0.1`; anschließend `http://127.0.0.1:8873/vorschau.html`. Direktes `file:` kann das Laden der JSON-Datei blockieren.

## Vertrag für Claude Code

1. Neue kosmetische Varianten unter eigenem Namensraum importieren, etwa `spr_alt_hero_c_*`, `spr_alt_arcanist_a_*`, `spr_alt_ranger_c_*`, `spr_alt_samurai_c_*`, `spr_alt_fox_a_*`. Bestehende Optiken bleiben auswählbar. Kein automatischer Import dieser Lieferung; `FirstGame.yyp` ist dafür noch nicht geändert.
2. `actors.<actor>.canvas` und `.origin` gelten gemeinsam für alle Bilder einer Figur. `native_to_world` beim Zeichnen berücksichtigen. Zielstandhöhen sind die bestehenden Größen: Held 84, Arkanistin 88, Waldläufer 80, Samurai 84, Fuchs 40 Welteinheiten. Keine Spielwerte ändern.
3. **C bleibt malerisch:** RGBA-Farben und Kantenglättung erhalten, weder auf 24/48 Farben reduzieren noch mit dem alten Pixel-Importer halbieren. A und Fuchs haben eine gemeinsame Palette je Figur, harte Transparenz und Nearest-Skalierung. Transparente Niedrigalpha-Reste werden technisch bereinigt; Quellen bleiben unverändert.
4. Kein einzelnes Bild an seine Bounding Box anpassen. Getrennt erzeugte Streifen haben einen protokollierten gemeinsamen Auflösungsfaktor pro Streifen; innerhalb einer Folge bleibt der Maßstab gleich. Die Kalibrierung und Übergänge sind im Spiel zu prüfen. Für `right/down_right/up_right` das gesamte Bild um den Ursprung spiegeln; dabei spätere Handanker ebenfalls spiegeln.
5. Die **Fußursprünge sind automatisch vorgeschlagene Landmarken**, keine manuell vermessenen Bodenprojektionen. Besonders Sprung, Fall, Slide und Tod dürfen beim Einbau nicht am jeweils tiefsten Körperpixel künstlich am Boden festgehalten werden. Vertikale Bewegung und Übergänge gegen die Spielbewegung prüfen.
6. Heldkörper enthalten ausschließlich den Griff. Kugel und Kette sind separat gezeichnet; `ball_idle` verweist auf Rotationsbild 0. Die Kettenglieder liegen horizontal, Ursprung mittig. Maßstab und Ursprung jedes Waffenteils stehen in `weapons`. **`grip_anchor: null` bedeutet noch nicht vermessen**, niemals `(0,0)` einsetzen oder als geprüften Anker ausgeben. Die Verbindung muss am tatsächlichen Griffende sitzen.
7. `contact_frame` sind zunächst Vorschläge. **Nicht ungeprüft als Trefferzeit übernehmen.** Bestehende Spieluhren und Schadenszeitpunkte erhalten; Ausholen, Kontakt/Freigabe und Nachschwingen passend darauf abbilden. Die zehn Bilder pro Sekunde der Vorschau sind keine neue Kampftaktung. Neue Sprites ändern keine Kollisionsmasken.
8. Zauberformen, Geschosse, Licht, Bodenschatten und Morgensternphysik gehören zum Einbau. Keine zweite Waffe oder zusätzliche VFX in die Körper-PNGs hineinzeichnen. Nach Import die vollständigen Zustandswechsel, acht Richtungen, Trefferbezug und Morgensternverbindung aufnehmen und prüfen.

## Prüfung und Grenzen

Der Formatprüfer kontrolliert die vollständige Bildmatrix, PNG-Lesbarkeit, gemeinsame Leinwände, Transparenz und nicht vollständig statische Folgen. Er kann keinen richtigen Schrittzyklus, keine Anatomie, Zielrichtung oder Handposition beweisen. Dafür wurden Quellen und bewegte Exportvorschauen durch Codex und `visual-qa` gesichtet; konkrete letzte Befunde stehen im Manifest. **Spielintegration, Laufzeitprüfung und persönliche Abnahme sind nicht erfolgt.**
