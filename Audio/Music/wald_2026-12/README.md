# Waldmusik · 07.12.2026

Zwei zusammengehörige Schleifen in E-Moll im 4/4-Takt bei 112 BPM. Die Klarinettenphrase aus E–Fis–G kehrt in den Celli und einer entfernten Flötenantwort wieder. Harfe und Melodie sitzen auf einem Sechzehntelraster. Die Kick zählt die Viertel, der dunkle Synthbass antwortet auf den Achtel-Offbeats. Die Fassung für Minute 25 zieht die Bassfigur mit kurzen zusätzlichen Sechzehnteln an.

| Hördatei | Dauer | Einsatz und bestehende Ressource |
|---|---:|---|
| [Mondpilzpfad](mondpilzpfad.ogg) | 2:17,14 | Hauptthema · `mus_fg_level1_main` |
| [Das Tor im Nebel](das_tor_im_nebel.ogg) | 1:08,57 | Ab Minute 25 · `mus_fg_level1_phase25` |

Die Ogg-Vorbis-Dateien sind in Stereo bei 48 kHz gemastert. Der Raumklang reicht über die Schleifengrenze. Beim Einbau sind sie direkt als Ersatz für die Ogg-Dateien der jeweiligen Ressource verwendbar. Die Dauern in den beiden `.yy`-Dateien auf `137.1429` und `68.5714` Sekunden setzen. Die 2,5 s Überblendung des Spiels kann an beliebigen Stellen einsetzen. Die erste Kick der späten Fassung kommt nach 2,68 s, der erste Synthbass nach 2,95 s. So überlagern sich während der Überblendung keine beiden Kickmuster.

## Quelle und Prüfung

Komposition, Instrumenteneinsätze, Raumklang und Mischung stehen in [compose_wald_music.py](../../Sources/compose_wald_music.py). Harfe, Flöte, Klarinette und Cello-Sektion verwenden Aufnahmen aus der [VS Chamber Orchestra 2 Community Edition](https://versilian-studios.com/vsco-community/), Versilian Studios, CC0 1.0. Die genaue Revision und die aufgenommenen Töne stehen in [wald_samples.json](../../Sources/wald_samples.json). Kick, Synthbass, Hi-Hat, Holzschläge und Grundton werden für dieses Stück synthetisiert.

Zum Rendern die in `wald_samples.json` aufgeführten WAVs aus der [festen Quellrevision](https://github.com/sgossner/VSCO-2-CE/tree/440300901dfe9275fd84e0b7763af1f8443ae62e) unter ihren Dateinamen in einem gemeinsamen Ordner ablegen. Python benötigt NumPy, SciPy und SoundFile. FFmpeg braucht den Vorbis-Encoder.

```powershell
python Audio/Sources/compose_wald_music.py --samples <WAV-Ordner> --ffmpeg <Pfad-zu-ffmpeg.exe>
python Audio/Sources/compose_wald_music.py --check
```

**PASS** für Ogg-Dekodierung mit dem FFmpeg der GameMaker-Runtime, erwartete Länge, Pegel, Kick-Raster, Bass-Offbeats, Schleifengrenze und rechnerische Überblendung. **NOT RUN** für Wiedergabe im Spiel und persönliche Hörabnahme.
