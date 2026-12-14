# Tempel (Probe) · K66

[Animierte Gesamtvorschau](vorschau.html) · [Lieferdaten](lieferung.json)

**Formatprüfer PASS** für alle fünf Lieferungen. 438 RGBA-Bilder in 63 Folgen, davon 166 Kleinteilbilder, 200 Bewegungsbilder des Laubpavians und je 24 Bilder für Seidenkönigin, Glasheilige und Aschebraut. Die gemeinsamen Einbauhinweise stehen unter Lieferung 3. Im Spiel steht der Test nach dem Einbau noch aus.

## Lieferung 1 · Fundstücke und Monsterentwürfe

[Animierte Vorschau öffnen](vorschau.html) · [Drei Entwürfe vergleichen](entwuerfe/monster_entwuerfe.png) · [Lieferdaten](lieferung.json) · [Bildfolge](quellen/kleinteile_bildfolge.png)

Die Vorschau öffnet sich lokal ohne Server. Sie bietet helle und dunkle Untergründe, eine Pausenfunktion und Einzelbilder. Der Spieltest folgt erst nach dem Einbau durch Claude. Alle Inhalte sind zusätzlich zur normalen Kampagne abgelegt.

### Übergabe an den Einbau

- `lieferung.json` enthält den Bestand unter `inventory`, die Leinwände und Bezugspunkte unter `actors` und die einzelnen Bilder unter `jobs[].frames_data`. Die Zählung beginnt bei 0. `none` bezeichnet richtungslose Gegenstände. Unter `ink` stehen die sichtbaren Grenzen ab Alpha 32, rechts und unten jeweils exklusiv.
- Pro Spieleinheit gelten zwei Bildpixel. Alle Ursprünge und Anker sind in Bildpixeln ab der linken oberen Ecke der jeweiligen Leinwand angegeben. Bezugspunkt am Ziel beibehalten, die Bildmaße mit 0,5 in Spieleinheiten übersetzen. Die gemalte Magnetkugel enthält bereits den früheren Faktor 1,1.
- `chest` behält beim Deckelwechsel seine Bodenlinie. Die offene Ansicht, der aufsetzbare Reflex `shine`, die Münze und die weiße XP-Fassung sind Ergänzungen. Die bisherigen Aufnahmebedingungen bleiben unberührt.
- Die Glut `fuse` sitzt am gleichnamigen Anker der Fundbombe. Licht, Schatten, Schweben und die Bewegung zum Spieler bleiben beim Spiel. Die beiden Achtbildfolgen für Reflex und Glut sind einzeln gemalt.
- Im Tempel gibt es sieben Elementfarben. XP und Element teilen sich denselben Fund. Die bisherigen Punktegrößen von einer und zwei Spieleinheiten entsprechen `point_1` und `point_2`. Die Beispielschleifen `small` und `big` zeigen fünf bzw. vierzehn Punkte. Für Verschmelzung, Streuung und Anziehung die einzelnen Motive mit dem bestehenden Ablauf in `element_clouds_draw` verwenden. Die 32er-Münzmaske und die 16er- und 28er-Symbole sind heute im Spiel unsichtbar.
- Die Originalbögen aus Imagegen und die zugehörigen Bildaufträge mit Referenzpfaden liegen unter `quellen/`. Der Entwurfsbogen liegt unter `entwuerfe/`.

### Technische Prüfung

**Formatprüfer PASS** für Schritt 1 mit 166 RGBA-Bildern in 40 Folgen. Prüfumfang sind vollständige Dateimatrix, gemeinsame Leinwände pro Motiv, weiche Alphakanten, maßstäbliche Grenzen, gemessene Ursprünge und Anker, verschiedene Phasen und vorhandene Quellen. Dieser Teil enthält keine Angriffe. Trefferprüfungen beginnen mit dem Monster.

```powershell
python tests/tools/art/temple_delivery.py --check-export
```

Der Schalter `--prepare` packt die gemalten Bögen der ersten Teillieferung neu und erstellt die Vorschau. Er benötigt Pillow und PowerShell 7 unter Windows. Keine Registrierung oder Änderung im Spiel. Die Vorschau und Bildfolgen dienen der technischen Kontrolle. Eine künstlerische Abnahme liegt nicht vor.

## Lieferung 2 · Laubpavian

[Bewegungsstudie](quellen/laubpavian_bildfolge.png) · [Schlag aus fünf Richtungen](quellen/laubpavian_kontakt.png)

- Entwurf 02, ausgewählt am 14.12.2026. Die fünf Bewegungen `idle`, `walk`, `attack`, `hurt` und `death` bestehen aus je acht Bildern in fünf Richtungen. Stand und Gang laufen in Schleife. Die Vorschau wiederholt auch die Einzelaktionen zum Vergleich. `frame_ms` steuert nur die Vorschau.
- Leinwand 208 × 184, Standpunkt (104, 166). Die Standhöhe liegt bei rund 56 Spieleinheiten. Alle fünf Bögen haben denselben Verkleinerungsfaktor. Die rechte Seite um den Standpunkt spiegeln, auch beim Handanker. Der Körper hat keine separat anzusetzenden Teile.
- Beim Schlag gehen beide Hände bis Bild 03 hoch. In 04 setzt der Pavian die Hände auf, in 05 bleibt er tief, ab 06 richtet er sich wieder auf. `anchors.contact` kennzeichnet die Kontaktstelle am Motiv. Das ist keine Festlegung der Trefferfläche.
- **Formatprüfer PASS** für 366 Bilder in 45 Folgen einschließlich 200 neuer Bilder. Fußkante, Standhöhe, Messwerte, Drehrichtungen, weiche Kanten und fünf Kontaktbilder geprüft. Neu packen mit `python tests/tools/art/temple_actors.py laubpavian` (zusätzlich NumPy und SciPy).

## Lieferung 3 · Seidenkönigin

[Posenfolge](quellen/court_silk_bildfolge.png) · [Effektstücke](quellen/court_silk_ebenen.png)

Die Seidenkönigin webt mit beiden Händen und streckt beim Auslösen die Arme nach vorne. Acht Beine bestehen aus jeweils zwei beweglichen Segmenten. Vorder- und Hinterbeine, Kokon und Seidenperle in der Posen- und Ebenenfolge geprüft.

### Einbau aller gemalten Bosse

- Die Sprite-Namen und Indizes der bestehenden Fassung stehen mit PNG und verdoppelten sichtbaren Grenzen in `replaces`. Die Leinwände und Ursprünge aller drei Sprite-Typen sind exakt verdoppelt. `poses`, `pieces` und `core` ersetzen die je vier Unterbilder in derselben Reihenfolge. Der Körper hat je Boss einen gemeinsamen Maßstab. Abweichende Silhouetten beim Ausholen bleiben erhalten.
- `between` ergänzt je ein Bild nach jeder Hauptpose. `insert` nennt die beiden Nachbarn, auch beim Rückweg von 3 nach 0. `encounters` führt pro Angriff die Phasen der Vorschau mit Zählung ab 0. Bild 01 beginnt das Ausholen, 06 löst aus und 07 führt zurück. Der Zeitpunkt einzelner Treffer, Mehrfachtreffer und Flugzeiten ergibt sich weiterhin aus dem Spiel. Die Vorschau zeigt eine Posenstudie, keine Simulation der Angriffe.
- `pivot` ist der Drehpunkt aus K64. Die weiteren Bezugspunkte am Motiv sind an den exportierten Alphadaten vermessen. Die Ansätze beweglicher Teile am Körper sind die verdoppelten lokalen Koordinaten von `court_draw_actor` und `court_legs`. Den Versatz des schwebenden Körpers zum Boden wie bisher im Spiel anwenden.
- Jedes Effektstück hat drei getrennte Ebenen mit demselben Ursprung. `far` hinter dem Kern bewegt sich langsamer, `near` davor schneller. In Spielgröße wiederholen. Materialfarbe der Stücke, Gefahrenfarbe, Licht, Spur und Warnflächen wie in K64 behandeln. Die Spielwelt bestimmt die Tiefe. Die lokale Vorschau trennt die Ebenen zur Kontrolle über eine kurze Pendelbewegung.
- Die Quellbögen werden vor dem Verkleinern mit einer durchgängigen Alphakurve vom Restschleier befreit. `matte` enthält den unteren Grenzwert je Bogen. Der Export übernimmt die Farbe ohne Palettenreduktion.

**Formatprüfer PASS** für insgesamt 390 Bilder in 51 Folgen. Für `court_silk` sind vier Hauptposen, vier Übergänge, vier Teile und zwölf Effektbilder enthalten. Geprüft sind die Zuordnung aller 24 Bilder, Leinwände, Drehpunkte, Anker und neun Auslösefolgen. Neu packen mit `python tests/tools/art/temple_actors.py court_silk`.

## Lieferung 4 · Glasheilige

[Posenfolge](quellen/court_glass_bildfolge.png) · [Effektstücke](quellen/court_glass_ebenen.png)

Die Glasheilige hebt die Arme, zeigt zur Seite und öffnet die Hände. Der Heiligenschein dreht sich hinter dem Kopf. Fünf Glasspitzen auf jeder Seite bilden den Fächer. Drehpunkt, Fächer, Fensterrose und Glassplitter in der Posen- und Ebenenfolge geprüft.

**Formatprüfer PASS** für insgesamt 414 Bilder in 57 Folgen. Für `court_glass` sind vier Hauptposen, vier Übergänge, vier Teile und zwölf Effektbilder enthalten. Geprüft sind die Zuordnung aller 24 Bilder, Leinwände, Drehpunkte, Anker und neun Auslösefolgen. Neu packen mit `python tests/tools/art/temple_actors.py court_glass`.

## Lieferung 5 · Aschebraut

[Posenfolge](quellen/court_ash_bildfolge.png) · [Effektstücke](quellen/court_ash_ebenen.png)

Die Aschebraut dreht sich aus der Arabeske über die Pirouette in die offene Haltung. Ein Schleierteil schwingt hinter der Figur und drei Glutrosen kreisen davor. Drehung, Schleier, Rosen und Flammen in der Posen- und Ebenenfolge geprüft.

**Formatprüfer PASS** für insgesamt 438 Bilder in 63 Folgen. Für `court_ash` sind vier Hauptposen, vier Übergänge, vier Teile und zwölf Effektbilder enthalten. Geprüft sind die Zuordnung aller 24 Bilder, Leinwände, Drehpunkte, Anker und neun Auslösefolgen. Neu packen mit `python tests/tools/art/temple_actors.py court_ash`. Bei der laufenden Tanzbewegung bleibt der eigene Posenwechsel der Aschebraut in K64 maßgeblich.
