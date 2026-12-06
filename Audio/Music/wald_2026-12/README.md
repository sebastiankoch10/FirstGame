# Waldmusik · 06.12.2026

Zwei zusammengehörige Schleifen in E-Moll, 75 BPM, 3/4-Takt. Eine Klarinettenphrase aus E–Fis–G kehrt in tieferen Celli und einer entfernten Flötenantwort wieder. Harfe, leise Holzschläge und ein E/B-Grundton tragen die beiden Fassungen. Die Fassung für Minute 25 beginnt mit tiefen Klängen und nimmt das Motiv mit dichterer Bewegung wieder auf.

| Hördatei | Dauer | Einsatz und bestehende Ressource |
|---|---:|---|
| [Mondpilzpfad](mondpilzpfad.ogg) | 2:33,6 | Hauptthema · `mus_fg_level1_main` |
| [Das Tor im Nebel](das_tor_im_nebel.ogg) | 1:16,8 | Ab Minute 25 · `mus_fg_level1_phase25` |

Die Ogg-Vorbis-Dateien sind in Stereo bei 48 kHz gemastert. Der Raumklang reicht über die Schleifengrenze. Beim Einbau sind sie direkt als Ersatz für die Ogg-Dateien der jeweiligen Ressource verwendbar. Die Dauern in den beiden `.yy`-Dateien auf `153.6` und `76.8` Sekunden setzen. Die 2,5 s Überblendung des Spiels kann an beliebigen Stellen einsetzen. Der Anfang der späten Fassung lässt dafür die Holzbläser frei.

## Quelle und Prüfung

Komposition, Instrumenteneinsätze, Raumklang und Mischung stehen in [compose_wald_music.py](../../Sources/compose_wald_music.py). Harfe, Flöte, Klarinette und Cello-Sektion verwenden Aufnahmen aus der [VS Chamber Orchestra 2 Community Edition](https://versilian-studios.com/vsco-community/), Versilian Studios, CC0 1.0. Die genaue Revision und die aufgenommenen Töne stehen in [wald_samples.json](../../Sources/wald_samples.json). Die Holzschläge und der Grundton werden für dieses Stück synthetisiert.

Zum Rendern die in `wald_samples.json` aufgeführten WAVs aus der [festen Quellrevision](https://github.com/sgossner/VSCO-2-CE/tree/440300901dfe9275fd84e0b7763af1f8443ae62e) unter ihren Dateinamen in einem gemeinsamen Ordner ablegen. Python benötigt NumPy, SciPy und SoundFile. FFmpeg braucht den Vorbis-Encoder.

```powershell
python Audio/Sources/compose_wald_music.py --samples <WAV-Ordner> --ffmpeg <Pfad-zu-ffmpeg.exe>
python Audio/Sources/compose_wald_music.py --check
```

**PASS** für Ogg-Dekodierung mit dem FFmpeg der GameMaker-Runtime, Länge auf das Sample, Pegel (−19 und −18 LUFS), Schleifengrenze und rechnerische Überblendung an 768 Stellen des Hauptthemas in Schritten zu 0,2 s. **NOT RUN** für Wiedergabe im Spiel und persönliche Hörabnahme.
