---
tags: [system, grafik, figuren, entwicklung]
updated: 2026-12-24
---
# Bild-KI (Figuren malen, lokal)

## Zweck
Malt Figuren auf dem PC des Nutzers, seit 23.12.2026 der eine Weg für neue Figuren (Regel: [[Visuelles Leitbild & Animation]] 4.7). Kostenlos, ohne Online-Dienst.

## Aufbau
- Programm außerhalb des Repos in `C:\BildKI` (ComfyUI, portable Fassung), Modell FLUX.2 klein 4B (Apache 2.0, gewerblich frei). Löschen des Ordners entfernt alles.
- Start: in `C:\BildKI\ComfyUI_windows_portable` `python_embeded\python.exe -s ComfyUI\main.py --windows-standalone-build --disable-auto-launch`; nach Gebrauch beenden (8 GB Grafikspeicher, wenig freier Arbeitsspeicher).
- `tests/tools/bildki/male.py AUFTRAG.json ORDNER`: malt die Aufträge (Text, Startwert, Vorlagebilder), etwa 20 s je Bild. Lässt vor jedem Bild die Grafikkarte abkühlen (Ziel 62 Grad, höchstens 160 s) und überspringt fertige Bilder (`--neu` malt sie neu). Laufen zwei Aufträge zugleich, wechseln sie sich ab (Sperre `C:\BildKI\malen.lock`), damit immer nur ein Bild entsteht; währenddessen keine Spielaufnahmen machen, sie heizen zusätzlich.
- `tests/tools/bildki/vorlagen.py ORDNER`: schneidet die alten Skelette als Vorlagen aus den Atlanten.
- `tests/tools/bildki/freistellen.py ORDNER BILD:HOEHE …`: stellt frei, bringt auf Spielgröße und stellt neben das Skelett.
- `tests/tools/bildki/nachmalen.py FIGUR ORDNER`, danach `male.py` (mit `auftrag.json`, dann `auftrag_zwei.json`), dann `atlas.py FIGUR ORDNER`: malt jedes Bild einer Figur im Spiel neu und baut den Atlas. Je Figur stehen Text, Startwerte und Korrekturen in `FIGURES`. Haltung, Blickrichtung, Lage und Größe kommen aus dem alten Bild (auf wenige Punkte genau), das Aussehen aus dem Auftragstext, die Farben aus einer gemeinsamen Tabelle zum gewählten Bild. Je Skelett 64 Bilder, etwa 13 Minuten. Die alten Atlanten (Haltungen) liegen in `FirstGame_ArtPack/skelette_2026-12/haltung/`, ins Spiel kommen die neuen mit `import_assets.py figures=…`.
- `tests/tools/bildki/laufen.py skizzen FIGUR ORDNER`, dann `male.py`, dann `laufen.py bilder FIGUR ORDNER` und `atlas.py FIGUR ORDNER LAUFORDNER`: acht Laufbilder je Richtung. Kopf, Umhang, Arme und Waffe sind je Richtung ein einziges Bild ohne Beine (`<richtung>_rumpf.png`, für die Skelette unter `FirstGame_ArtPack/skelette_2026-12/laufen/`), das mitwippt, schwingt und flattert, deshalb flimmert nichts. Die Beine zeichnet das Werkzeug als flache Skizze nach einem Schrittzyklus, dessen Schrittlänge zum Tempo im Spiel passt; die KI malt sie fertig, und nur die Beine kommen aus ihrem Bild. Maße je Figur in `WALKS`. `atlas.py` stellt die Füße auf die Höhe des Stands. Je Figur 64 Bilder, etwa 13 Minuten.
- `tests/tools/bildki/drache.py` (seit 23.12., der Drache Aschenflügel; Weg für große Figuren): aus einem gewählten Bild fünf Ansichten (`stand`), daraus je Ansicht acht Schlüsselhaltungen (`posen`), gemalt mit `male.py`. `blatt` legt ein Raster über die Bilder; daran werden je Bild 14 benannte Punkte abgelesen (Maul, Flügelspitzen, Füße …) und in `FirstGame_ArtPack/bosses/drache_2026-12/punkte.json` eingetragen. `atlas` stellt frei und schreibt Bildtafel und Punkte. Die Bewegung dazwischen entsteht im Spiel ([[Godot-Fassung]] `dragon_figure.gd`), es werden keine Zwischenbilder gemalt.
- `tests/tools/bildki/vorschlaege.py auftrag ORDNER`, dann `male.py`, dann `vorschlaege.py tafeln ORDNER ZIEL`: Vorschläge zur Wahl für alle offenen Figuren (A heute neu gemalt, B und C neue Entwürfe), neue Gegner je Level und Vorlagen der Level 5 bis 9 (Bilder des Orts, Grundriss, Bausteine, Licht, Farben). Texte nach [[Geschichte & Welt]]. `auftrag2` und `tafeln2` sind die zweite Runde für Abgelehntes (ruht). `orte ORDNER wueste`, dann `male.py`, dann `ortstafeln ORDNER wueste ZIEL`: Ideen für einen Levelort, je ein weites Bild und eines aus der steilen Spielkamera.
- Maßstab: `FirstGame_ArtPack/figuren_standard_2026-12/` (`art_paths.FIGURE_STANDARD`).

## Bekannte Probleme
- Das Modell übernimmt Haltung und Körperbau der Vorlage (Rippen beim Wurzelwesen): im Auftrag sagen, was nicht übernommen werden soll, oder nur eine Vorlage geben.
- Mit dem gewählten Bild als zweiter Vorlage kopiert das Modell dessen Haltung: beim Nachmalen nur das alte Bild geben.
- Liegende Haltungen ergeben ohne Zusatzsatz zwei Schädel, einzelne Bilder eine zweite Waffe: Zusatzsatz und anderer Startwert (`fixes`). Jedes Bild vergrößert ansehen.
- Wiederholt sich ein Fehler bei jedem Startwert, hilft ein zweiter Durchgang (`second`): das gemalte Bild ist die Vorlage, der Text nennt nur die eine Änderung. Danach zieht `male.py` (`match`) die Farben zurück. Weitere Hilfen: `erase` (Störendes aus dem alten Bild nehmen), `like` (Farben des Nachbarbilds), `even_bones` (gleicher Knochenton).
- Graue Klingen ähneln dem Hintergrund: `freistellen.py` unterscheidet sie am Farbstich (Hintergrund grünlich, Stahl bläulich).
- Laufen von vorn: Die KI stellt einen angehobenen Fuß gern auf den Boden. Der Auftrag sagt es deshalb ausdrücklich, und `seeds` in `WALKS` hält fest, welcher Versuch genommen wurde. Von hinten malt sie ohne Zusatz die Zehen nach vorn.
- Der Rumpf ohne Beine entsteht, indem die KI die Beine aus einem gemalten Laufbild nimmt; Reste der Oberschenkel und ein Farbstich bleiben leicht stehen und müssen vor dem Skizzieren weg.
- Ganz neue Figuren ohne alte Spielbilder haben noch keine Posenvorlage.
