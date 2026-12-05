# Auftrag an Codex: Bilder der Elementreaktionen und der Zündmoment

Stand 05.12.2026, geschrieben von Claude für Codex. **Sofort beginnen.**
Format und Regeln wie im Technikbuch: `FirstGame_ArtPack/vfx/AUFTRAG_CODEX_STILREGELWERK_2026-12.md` (Abschnitt 2 „Format“).
Die Unterschiede stehen unten. Regelwerk: `docs/Design/Visuelles Leitbild & Animation.md` Abschnitt 8.
Nachschlagewerk der Techniken: `docs/Design/Techniken & Farben.md`.

## 0. Neu seit 05.12.2026: Haki ist ganz aus dem Spiel
- Der Nutzer hat Haki gestrichen: kein Haki-Kranz, keine Haki-Stufe auf Rang 9, kein rotes Zeichen.
- Rang 9 sieht jetzt aus wie Rang 6. **Neue Bögen brauchen keinen Block „Stufe 9“ mehr.**
- Der vorhandene Bogen `bausteine/haki_kranz/` bleibt im ArtPack liegen, als Idee für spätere Boss-Attacken (Nutzer: „die Blitze sehen cool aus“).
  Nicht weiter ausarbeiten und in keinen neuen Bogen einbauen.

## 1. Worum es geht (Spielablauf)
- **Zustand:** Ein Zauber setzt auf den getroffenen Gegner einen Zustand seines Elements: Brand (Feuer), Frost (Eis), Schock (Blitz), Aufwind (Wind), Erschütterung (Erde), Markierung (Licht), Fluch (Dunkel).
  - Der ganze Körper färbt sich dann im Element. Diese Färbung macht Claude per Shader; dafür ist nichts zu zeichnen.
- **Zünden:** Der **Abschluss** der Auto-Hits (Hit 3, 6 oder 9) mit einem anderen Element verbraucht den Zustand.
  - **Zündmoment:** Erst passiert am Gegner eine **kleine** Animation in Gegnergröße.
  - **Reaktion:** Direkt danach folgt die Reaktion des Paars (Tabelle unten).
- Der Nutzer will beides deutlich sehen: „eine kleine Animation, eine Reaktion, und dann zum Beispiel eine Gewitterwolke“.
- Heute sind die Reaktionen Vektorformen oder geliehene Techniken. Sie werden durch deine Bögen ersetzt.

## 2. Format (Abweichungen vom Technikbuch)
- **Graustufen, drei Ebenen** (`_ferne`, `_kern`, `_naehe`), transparenter Hintergrund, **8 Spalten Zeit**, Spalte 3 = Trefferbild.
  - Dauerhafte Formen sind eine nahtlose Schleife über 8 Bilder.
  - Dazu je ein kurzer Bogen `_an` (Aufbau, 4 Bilder) und `_aus` (Vergehen, 4 Bilder).
- **Keine Rangblöcke:** Reaktionen haben eine Größe. Das Spiel skaliert ganzzahlig auf die Trefferfläche.
- **Zeilen** nur, wo sich die Form je Element unterscheidet; sonst eine Zeile „neutral“.
- **Maßstab:** Eine Figur von 80 Welteinheiten ist im Bogen 160 px hoch, also 1 Welteinheit = 2 px.
  - Unten steht jeder Radius in Welteinheiten; im Bogen ist er doppelt so groß.
  - Zellen sind 512 × 512, für Große ab 200 Welteinheiten Durchmesser 1024 × 1024.
- **Ansicht:** Schräg von oben wie im Spiel.
  - Flächen am Boden sind flache Ellipsen mit dem Verhältnis 1 : 0,5.
  - Aufrechte Teile (Wolke, Säule, Flamme am Körper) stehen senkrecht.
- **Nicht einzeichnen:** Bodenschatten, Glühen um das Bild, Randlinien, flache Farbflächen, Zahlen, Schrift.
- **Ablage:** `FirstGame_ArtPack/vfx/stil_2026-12/reaktionen/<name>/`, je Ordner eine `README.md`.
  - Die README nennt Zellgröße, Spalten, Zeilen, Trefferbild, Ansatzpunkt in Bruchteilen der Zelle und Unsicheres.
  - Namen klein, ohne Umlaute.

## 3. Was zu zeichnen ist (Reihenfolge = Priorität)

| # | Name (Ordner) | Wofür | Was im Spiel passiert | Zeichnen |
|---|---|---|---|---|
| 1 | `zuendung` | Zündmoment jeder Reaktion | Am Gegner, 0,22 s, Körper ca. 70 hoch und 40 breit | Kurzer Aufbruch des Zustands am Körper, nur 4 Bilder, nicht größer als 1,3 × Körper. Zeilen: Feuer (Flammen reißen ab), Eis (Eisschale springt), Blitz (Funken entladen sich), Wind (Wirbel löst sich), Erde (Kruste bricht), Licht (Glanzstoß), Dunkel (Schatten reißt auf). |
| 2 | `gewitterwolke` | Blitz + Wind | Wolke schwebt 150 über dem Spieler, folgt ihm 4 s und wirft Blitze auf Gegner im Umkreis 180 | Dunkle Wolke seitlich gesehen, etwa 160 breit, als Schleife, dazu `_an` und `_aus`. Dazu `gewitterwolke_schlag`: ein Blitz von der Wolke zum Boden (150 hoch) mit kleinem Einschlag, 8 Bilder. |
| 3 | `dampf` | Feuer + Eis | Wolke am Boden, Radius 70, 3 s, bremst und schadet | Niedrige, rollende Dampfwolke, Mitte und Rand getrennt wie bei `flaeche`, Schleife plus `_an`/`_aus`. |
| 4 | `zerspringen` | Eis + Blitz (Splitter) | Der Gegner zerspringt; sechs Splitter fliegen mit 340 je Sekunde nach außen | `zerspringen`: Eiskörper bricht auf, 8 Bilder, Körpergröße. `eissplitter`: ein Splitter, 16 lang, zeigt nach rechts, 4-Bilder-Schleife mit Glanz. |
| 5 | `ueberladung` | Feuer + Blitz | Explosion, Radius 80, sofort | Explosion mit knisternden Bögen, einmal 8 Bilder. Stärker verästelt als `einschlag`, aber nicht größer. |
| 6 | `richtspruch` | Blitz + Licht | Ein Blitz aus dem Himmel trifft jeden markierten Gegner im Bild | Senkrechter Licht-Blitz, 240 hoch, mit kleinem Einschlag am Boden, 8 Bilder, Zelle 1024 hoch. |
| 7 | `magma` | Feuer + Erde | Der Boden wird 4 s zu Lava, Radius 70 | Aufgerissener Boden mit glühenden Adern, Mitte und Rand getrennt, Schleife plus `_an`/`_aus`. |
| 8 | `schneesturm` | Eis + Wind (Blizzard) | Ein wandernder Sturm, Radius 60, 4 s, verlangsamt | Treibender Schnee als flaches Band um eine Mitte, Schleife. Der Wirbel selbst bleibt `wirbel` (vorhanden). |
| 9 | `seelenflamme` | Feuer + Dunkel (Seelenbrand) | Schwarze Flammen am Gegner; beim Tod springen sie auf Nachbarn | Dunkle Flamme am Körper als Schleife. `seelenflamme_sprung`: eine Flamme im Bogen, zeigt nach rechts, 8 Bilder. |
| 10 | `leerenriss` | Blitz + Dunkel (Leerenblitz) | Gegner im Umkreis 160 werden zum Ziel gezogen | Einsturz nach innen am Ziel, einmal 8 Bilder, Zelle 1024. |
| 11 | `sonnenfeuer` | Feuer + Licht | Der Brand heilt den Spieler | Helle Sonnenflamme am Gegner als Schleife. Kleine Lichtfunken, die zum Spieler fliegen, macht Claude. |
| 12 | `prisma` | Eis + Licht | Strahl bricht sich zu drei weiteren Gegnern | Kristallblitz am Ziel, einmal 8 Bilder. Die Strahlen selbst sind `kette` (vorhanden). |

**Nicht neu zeichnen, weil vorhanden und eingebaut:**
- Feuersturm (`wirbel`)
- Gletscher (`welle_boden` in Eis)
- Erdung (`ring_nova`)
- Seelenfrost (`formen/eisgeist`)

Wenn dir für eine davon eine deutlich bessere eigene Form einfällt: als Vorschlag in die README, nicht ersetzen.

## 4. Arbeitsteilung
- **Du** zeichnest alle Formen oben, in Graustufen.
- **Claude** übernimmt:
  - Farben je Element (zentrale Tabelle);
  - Licht, Ebenen und Zeichenreihenfolge;
  - Tiefe (Höhe, Schatten);
  - Zeitablauf (Zündmoment, dann Reaktion, Treffer synchron mit Schaden und Ton);
  - Import, Einbau und Tests.

## 5. Verbote
- Keine Spielwerte (Schaden, Radien, Zeiten), kein Spielcode, keine GameMaker-Ressourcen, kein Import, kein Push.
- Keine fremden Assets oder Stile kopieren.
- Vorhandene Bögen nicht überschreiben.
- Eigene Dateien auf `entwicklung` committen. Vorher `git status` prüfen; fremde, nicht committete Änderungen nie überschreiben.
- Je Lieferung eine Zeile oben in `docs/LOG.md`.

## 6. Bericht
- Nach jeder Lieferung kurz: was fertig ist, was unsicher ist, was als Nächstes kommt.
- Dazu einen Kontaktbogen `reaktionen/uebersicht.png` mit allen Bögen.
- Die künstlerische Abnahme macht der Nutzer.
