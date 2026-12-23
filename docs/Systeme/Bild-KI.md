---
tags: [system, grafik, figuren, entwicklung]
updated: 2026-12-23
---
# Bild-KI (Figuren malen, lokal)

## Zweck
Malt Figuren auf dem PC des Nutzers, seit 23.12.2026 der eine Weg für neue Figuren (Regel: [[Visuelles Leitbild & Animation]] 4.7). Kostenlos, ohne Online-Dienst.

## Aufbau
- Programm außerhalb des Repos in `C:\BildKI` (ComfyUI, portable Fassung), Modell FLUX.2 klein 4B (Apache 2.0, gewerblich frei). Löschen des Ordners entfernt alles.
- Start: in `C:\BildKI\ComfyUI_windows_portable` `python_embeded\python.exe -s ComfyUI\main.py --windows-standalone-build --disable-auto-launch`; nach Gebrauch beenden (8 GB Grafikspeicher, wenig freier Arbeitsspeicher).
- `tests/tools/bildki/male.py AUFTRAG.json ORDNER`: malt die Aufträge (Text, Startwert, Vorlagebilder), etwa 20 s je Bild.
- `tests/tools/bildki/vorlagen.py ORDNER`: schneidet die alten Skelette als Vorlagen aus den Atlanten.
- `tests/tools/bildki/freistellen.py ORDNER BILD:HOEHE …`: stellt frei, bringt auf Spielgröße und stellt neben das Skelett.
- Maßstab: `FirstGame_ArtPack/figuren_standard_2026-12/` (`art_paths.FIGURE_STANDARD`).

## Bekannte Probleme
- Das Modell übernimmt Haltung und Körperbau der Vorlage (Rippen beim Wurzelwesen): im Auftrag sagen, was nicht übernommen werden soll, oder nur eine Vorlage geben.
- 8 Richtungen und Bewegungen derselben Figur sind noch nicht geprüft.
