# Technikbuch — Grafikquellen K46

Lieferung vom 04.12.2026: elf neutrale Grundtechniken mit Rangblöcken 1/6/9, 18 einzelne Bausteine und neun farbige Formen. Imagegen plus genehmigte Python-Aufbereitung; keine API-/CLI-Bildgenerierung. Keine Spielwerte, Ressourcen, Importe oder Pushs. Das Design-Nachschlagewerk pflegt Claude in `docs/Design/Techniken & Farben.md`.

## Nachsehen

[Grundtechniken im Überblick](uebersicht_techniken.png) · [Bausteine](uebersicht_bausteine.png) · [Figuren](uebersicht_formen.png)

Die Ordner enthalten drei Ebenen-PNGs, Quellmaterial, maschinenlesbare Zuordnung mit vollständigen Prompts, README, Kontaktbögen und WebP-Vorschauen. Einzelbausteine belegen nur ihre sinnvolle Zeichenebene; unbenutzte Ebenen sind ausdrücklich transparent.

## Inhalt

| Ordner | Inhalt |
|---|---|
| [bausteine/bodenmal](bausteine/bodenmal/README.md) | Bodenmal |
| [bausteine/brockenwurf](bausteine/brockenwurf/README.md) | Brockenwurf |
| [bausteine/druckwelle](bausteine/druckwelle/README.md) | Druckwelle |
| [bausteine/funkenkranz](bausteine/funkenkranz/README.md) | Funkenkranz |
| [bausteine/glutwind](bausteine/glutwind/README.md) | Glutwind |
| [bausteine/haki_kranz](bausteine/haki_kranz/README.md) | Haki-Kranz |
| [bausteine/hitzeflimmern](bausteine/hitzeflimmern/README.md) | Hitzeflimmern |
| [bausteine/kernblitz](bausteine/kernblitz/README.md) | Kernblitz |
| [bausteine/krater](bausteine/krater/README.md) | Krater |
| [bausteine/kristallsprung](bausteine/kristallsprung/README.md) | Kristallsprung |
| [bausteine/lichtsaeule](bausteine/lichtsaeule/README.md) | Lichtsäule |
| [bausteine/nachgluehen](bausteine/nachgluehen/README.md) | Nachglühen |
| [bausteine/rauch](bausteine/rauch/README.md) | Rauch |
| [bausteine/schweif](bausteine/schweif/README.md) | Schweif |
| [bausteine/spiralstrang](bausteine/spiralstrang/README.md) | Spiralstrang |
| [bausteine/splitter](bausteine/splitter/README.md) | Splitter |
| [bausteine/staubkranz](bausteine/staubkranz/README.md) | Staubkranz |
| [bausteine/veraestelung](bausteine/veraestelung/README.md) | Verästelung |
| [techniken/aura_schild](techniken/aura_schild/README.md) | Aura/Schild |
| [techniken/beschwoerung](techniken/beschwoerung/README.md) | Beschwörung |
| [techniken/einschlag](techniken/einschlag/README.md) | Einschlag |
| [techniken/fall](techniken/fall/README.md) | Fall |
| [techniken/flaeche](techniken/flaeche/README.md) | Fläche |
| [techniken/flug](techniken/flug/README.md) | Flug |
| [techniken/kette](techniken/kette/README.md) | Kette |
| [techniken/schlagbogen](techniken/schlagbogen/README.md) | Schlagbogen |
| [techniken/strahl](techniken/strahl/README.md) | Strahl |
| [techniken/welle_ring](techniken/welle_ring/README.md) | Welle/Ring |
| [techniken/wirbel](techniken/wirbel/README.md) | Wirbel |
| [formen/eisgolem](formen/eisgolem/README.md) | Eisgolem |
| [formen/falke](formen/falke/README.md) | Falke |
| [formen/frostwolf](formen/frostwolf/README.md) | Frostwolf |
| [formen/hirschgeist](formen/hirschgeist/README.md) | Hirschgeist |
| [formen/lichtfee](formen/lichtfee/README.md) | Lichtfee |
| [formen/moosgolem](formen/moosgolem/README.md) | Moosgolem |
| [formen/phoenix](formen/phoenix/README.md) | Phönix |
| [formen/sturmadler](formen/sturmadler/README.md) | Sturmadler |
| [formen/sturmtotem](formen/sturmtotem/README.md) | Sturmtotem |

## Reproduzieren

Im Projektordner (Python 3, Pillow und NumPy; optional lokaler Cache `.cache/technikbuch-python`):

```text
python tests/tools/vfx/prepare_technique_book.py --build --preview
python tests/tools/vfx/prepare_technique_book.py --check
python tests/tools/vfx/prepare_technique_figures.py --build
python tests/tools/vfx/prepare_technique_figures.py
```

Format-PASS ist keine vollständige oder künstlerische Freigabe. Einbau, Waldkontrast, echte Figur-/Hitbox-Deckung, Spielzeiten, Licht und Sound bleiben bei Claude und sind hier NOT RUN. Unterschiedliche Elementformen werden aus den passenden Bausteinen zusammengesetzt; die neutralen Basisformen sind kein Satz acht elementeigener Hauptformen. Zusätzliche perspektivische Richtungsansichten und weitere elementeigene Kerne sind nicht als geliefert behauptet.
