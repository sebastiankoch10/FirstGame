# Tempel (Probe) · K66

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
