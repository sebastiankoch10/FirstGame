# Menü- und Fortschrittskonzept

Die Entwürfe verwenden die ausgewählte dritte Stilrichtung: helle Elfenbeinkarten im dunkelblauen Rahmen, blaue Auswahlflächen und zurückhaltende Goldkanten.

## Navigation

- Pause-Menü-Reiter in dieser Reihenfolge: Status, Ausrüstung, Zauber, Talente, Optionen.
- Die Karte ist kein Reiter. Tab öffnet bzw. schließt die separate Weltkarte.
- Status und Ausrüstung sind getrennte Ansichten.

## Status und Ausrüstung

- Status zeigt eine Laufübersicht: Gesamtschaden mit Zauberschaden und Autoschaden als Teilwerte, besiegte Monster, Zauberauslösungen, Auto-Hits und Heilung.
- Optionale Ziele können mit Fortschritt/Erledigt-Markierung erscheinen. Die große Charakterkarte links hält Klasse, Level und HP sichtbar.
- Die Statusseite enthält keine aktiven/passiven Zauberlisten.
- In der Ausrüstung bleibt links nur das kleine Heldenporträt; Level-/HP-Block und Kampfwertliste entfallen dort.
- Direkt unter dem Porträt stehen die Charakterwerte: Angriff, Leben/HP, Lebensregeneration, Angriffstempo, Kritisch, Rüstung und Reichweite.
- In der Mitte der Ausrüstung stehen ausschließlich die Slot-Icons, ohne menschliche Silhouette oder zweite Figur. Das Inventar rechts nutzt den freigewordenen Platz.
- Details und Vergleich für ein fokussiertes Item erscheinen als kompakter Tooltip statt als große dritte Spalte.
- Beispielwerte in den Konzeptbildern sind Platzhalter und keine Balancingvorgabe.

## Zauber

- Drei aktive und drei passive Plätze.
- Nur ein bereits gelernter Zauber lässt sich spezialisieren bzw. aufwerten.
- Auswahlablauf: Zauber wählen, über ein bekanntes Element hovern, Vorschau und Kosten ansehen, dann ausdrücklich bestätigen. Hovern kauft nichts.
- Die Vorschau zeigt Effektbeschreibung sowie benötigte und vorhandene Partikel. Bestätigen ist erst möglich, wenn genug Partikel vorhanden sind.
- Nicht gefundene Elemente bleiben als farbloser Kristall mit Fragezeichen verborgen. Kein Name, keine Farbe und keine Wirkungsbeschreibung vor dem Fund.
- Ob ein Zauber nur eine Element-Spezialisierung gleichzeitig tragen oder mehrere freischaltbare Varianten sammeln kann, ist noch offen.

## Talente

- Visuelles Mischprinzip aus verzweigtem ARPG-Knotenfeld und nachvollziehbaren Pfaden mit größeren Meilensteinen.
- Talentknoten erscheinen standardmäßig als leere, hochwertig gestaltete Orbs. Kein Schwert-, Buch- oder Klassensymbol bleibt dauerhaft auf jedem Knoten sichtbar.
- Beim Hover/Fokus wird das Symbol im Orb sichtbar und die Detailkarte erscheint, wie bei „Arkanes Wissen“.
- Beim Anklicken wird der restliche Baum abgedunkelt und ein Ring aus Elementorbs um den gewählten Talent-Orb eingeblendet. Klick außerhalb oder Escape schließt diese Auswahl.
- Beim fokussierten Talent bleiben Name und Beschreibung oberhalb einer Trennlinie sichtbar. Darunter zeigen zwei kompakte Felder die passende Währung und die Kosten des jeweiligen Schritts; fehlende Mengen werden ausdrücklich ausgewiesen.
- Jede Talentdetailkarte zeigt den ausgewählten Effekt in einem einzelnen, dauerhaft sichtbaren Loop-Video. „Arkanes Wissen“ ist hier ein passives Auto-Angriff-Talent, kein manuell gewirkter Zauber: Jeder vierte Auto-Angriff löst eine arkane Kugel aus.
- Vor dem Kauf zeigt links „Talentpunkte“ und rechts „Kosten für Arkanes Wissen“. Die Beispielkosten sind Platzhalter.
- Erst nach dem Kauf kann die Kugel eine Element-Spezialisierung erhalten. Bei Feuer zeigt links „Feuerpartikel“ und rechts die Kosten der Feuer-Aufwertung mit verfügbarer und fehlender Menge; die Basiskosten für Arkanes Wissen erscheinen dann nicht erneut.
- Die Feuer-Spezialisierung macht aus der arkanen Kugel eine Feuerkugel, die Gegner verbrennt. Partikelanzeige und Kostenüberschrift nennen jeweils das konkrete Element.
- Beispiel der Feuer-Aufwertung: 750 Feuerpartikel Kosten, 450 verfügbar, 300 fehlend. Alle Werte sind reine Layout-Platzhalter.
- Kleine Knoten bilden gut lesbare Schritte auf einem Pfad; größere Knoten markieren Meilensteine oder Abzweigungen.
- Eine Verbindungslinie zeigt, welche Knoten von der Startposition aus erreichbar sind. Beim Fokussieren erscheint rechts eine Vorschau mit Freischaltaktion.
- Bereiche können Kampf, Magie, Bewegung und Überleben gruppieren. Konkrete Talentwerte, Kosten, Punktquellen und Rücksetzen-Regeln sind noch nicht festgelegt.

## Übergabe für die Umsetzung

- Das Talentbeispiel ist ein passiver Auto-Angriff-Effekt, kein manuell gewirkter Zauber. Bei der Arkanistin treffen die ersten drei Auto-Hits normal; der vierte löst „Arkanes Wissen“ aus und feuert eine arkane Kugel. Danach beginnt der Zähler erneut.
- Die Feuerspezialisierung ist erst nach dem Kauf von „Arkanes Wissen“ anwählbar. Sie verwandelt genau diesen vierten Treffer in eine Feuerkugel und verbrennt getroffene Gegner. Die Basiskosten werden nach dem Kauf nicht erneut gezeigt.
- Jede Talentdetailansicht hat stets genau ein sichtbares, endlos laufendes Vorschauvideo des ausgewählten Effekts. Beim Wechsel der Talent-Auswahl wechselt der Clip. Keine Nummern, Einzelbilder, Storyboard-Kacheln oder Player-Timeline im fertigen UI.
- In der Basiskaufansicht stehen Talentpunkte und „Kosten für Arkanes Wissen“. Bei einer Element-Aufwertung stehen stattdessen die Partikel des gewählten Elements sowie Gesamtkosten, verfügbarer Bestand und Fehlmenge. Für Feuer lauten die Platzhalterwerte 750, 450 und 300 Feuerpartikel.
- Arkanistin-Referenzgrafiken liegen in `characters/entwuerfe_2026-11/arkanistin/A/`; besonders `animationen/attack1.png` und `animationen/attack4.png` zeigen den Angriff. `characters/class_overhaul/sources/mage_orb.png` dient als Referenz für die arkane Kugel.
- Alle Beispielwerte in den Mockups bleiben Platzhalter und setzen weder Balancing noch Talentkosten fest.

## Karte und Laufstatistik

- Tab öffnet eine eigenständige Weltkarte; sie erscheint nicht in der Pause-Reiterleiste.
- Kartenform und Routen spiegeln die prozedural generierten Wege und Abzweigungen des aktuellen Laufs; der Entwurf zeigt nur einen Beispiel-Seed.
- Das Hauptziel ist ein eigener Kartenpunkt. Zusätzlich gibt es optionale POI-Typen wie Ruinen und Minibosse; ihre gültigen Positionen variieren mit dem Lauf-Seed, bleiben innerhalb desselben Laufs stabil und werden erst nach Entdeckung markiert.
- Die Arten der Fixpunkte bleiben wiedererkennbar, ihre konkreten Positionen unterscheiden sich von Lauf zu Lauf.
- Das Statistikfeld bleibt unten rechts an seiner bisherigen Position.
- Unter Gesamtschaden stehen Zauberschaden und Autoschaden als eingerückte Teilwerte, keine Tabs. Dazu kommen Laufwerte wie besiegte Monster, Auto-Hits, Zauberauslösungen und Heilung. Der Status übernimmt diese Laufstatistik und ergänzt optionale Ziele.
- Dashes in der Karte sind dynamische Platzhalter.

## Bild- und Balancinggrenzen

- Zahlen in den Mockups sind ausschließlich Platzhalter für die Anordnung und Lesbarkeit.
- Die v5-Talentbilder verwenden nummerierte Posen und eine Timeline nur als Erklärhilfe für den vierten Treffer. Im Spiel bleibt davon ein einzelnes laufendes Video ohne Schrittzahlen, Storyboard-Kacheln oder sichtbare Timeline.
- Die Bilder legen keine Talentboni, Elementeffekte, Upgrade-Kosten, Partikelraten oder Freischaltbedingungen fest.
- Der ausgewählte Elementkristall zeigt nach Hover eine Vorschau. Unentdeckte Elemente bleiben neutral und spoilerfrei.

## Konzeptbilder

- pause_menu_stilrichtungen.png: ursprünglicher Stiltest; die dritte Variante ist ausgewählt.
- status_ausruestung_konzept.png: frühere Fassung; Kampfwerte sind inzwischen zur Ausrüstung verschoben.
- zauber_element_spezialisierung.png
- talente_konzept.png: frühere Fassung; maßgeblich ist die Orb-Interaktion in der v2.
- karte_mit_laufstatistik.png: frühere Fassung; maßgeblich ist die prozedurale Beispielkarte in der v2.
- status_uebersicht_v2.png: Status ohne Kampfwerttabelle.
- ausruestung_stats_unter_held_v2.png: Kampfwerte unter dem Helden, Inventar rechts, kompaktes Item-Tooltip.
- talente_orb_interaktion_v2.png: Hover-Symbol und abgedunkelte Elementauswahl.
- karte_prozedurale_punkte_v2.png: Beispiel-Seed mit optionaler Ruine und Miniboss, Schadensaufschlüsselung.
- status_laufstatistik_ausruestung_v3.png: frühere Fassung; noch mit Helden-/Kampfwertblock und Papierpuppen-Silhouette im Ausrüstungsbereich.
- status_ausruestung_v4.png: frühere Ausrüstungsfassung mit Porträt links, Slot-Icons ohne Figur in der Mitte und breiterem Inventar; die Werte unter dem Porträt kamen danach hinzu.
- status_ausruestung_stats_v5.png: aktuelle Ausrüstungsversion mit Angriff, Leben, Regeneration, Angriffstempo, Kritisch, Rüstung und Reichweite unter dem Porträt.
- talente_kosten_v3.png: frühere Elementvorschau; Kostenbeschriftung und Partikelname sind inzwischen getrennt nach Basisfreischaltung und Element-Aufwertung.
- talente_basisfreischaltung_v4.png: frühere Fassung der Basiskaufansicht; aktueller ist die spezifische Arkanistin-Vorschau in v5.
- talente_feuer_spezialisierung_v4.png: frühere Fassung der Feuer-Aufwertung; aktueller ist die spezifische Arkanistin-Vorschau in v5.
- talente_arkanistin_basis_loop_v5.png: aktueller Basiskauf mit der Arkanistin und Vorschau-Sequenz, in der nur Auto-Hit 4 die arkane Kugel auslöst.
- talente_arkanistin_feuer_loop_v5.png: aktuelle Feuer-Aufwertung mit kurzer Effektbeschreibung und Vorschau, in der Auto-Hit 4 zur brennenden Feuerkugel wird.

Die v5-Talentbilder sind die aktuellen Stil- und Layoutreferenzen. Ihre Viererfolge und Timeline erklären den Effekt, sind aber ausdrücklich keine Vorgabe für mehrere UI-Kacheln.

## Claude-Startprompt

> Bitte beginne mit der Umsetzung des freigegebenen Pause-Menüs, Talentbildschirms, Ausrüstungsbildschirms und der Kartenanzeige nach dieser Konzeptnotiz. Lies die relevanten Projektanweisungen und prüfe den aktuellen Stand, bevor du Code oder Ressourcen änderst; erhalte bestehende Änderungen und überschreibe keine älteren Assets.
>
> Verwende `pause_menu_stilrichtungen.png` (dritte Variante) für den Stil, `status_ausruestung_stats_v5.png` für Ausrüstung, `talente_arkanistin_basis_loop_v5.png` und `talente_arkanistin_feuer_loop_v5.png` für Talente sowie `karte_prozedurale_punkte_v2.png` für die Karte. `talente_orb_interaktion_v2.png` zeigt die Orb-Auswahl. Die Konzeptbilder zeigen Stil und Layout, nicht fertige UI-Elemente.
>
> Besonders wichtig: Jede Talentkarte zeigt im Spiel ein einzelnes dauerhaft loopendes Video ohne Schrittzahlen, Storyboard-Kacheln oder Timeline. Setze „Arkanes Wissen“ als passiven Effekt um: drei normale Auto-Hits der Arkanistin, der vierte feuert die arkane Kugel; nach dem Kauf kann die Feuer-Aufwertung denselben Treffer in eine verbrennende Feuerkugel ändern. Die passenden Arkanistin-Angriffsreferenzen und Kugelgrafik sind in dieser Konzeptnotiz verlinkt.
>
> Auf der Karte bleibt das Hauptziel sichtbar. Ruinen und optionale Minibosse liegen je nach Lauf-Seed an anderen gültigen Positionen und werden erst beim Entdecken markiert. Die Karte spiegelt die prozeduralen Wege des aktuellen Laufs und zeigt unten rechts Gesamtschaden mit Zauber- und Autoschaden als eingerückten Werten. Status, Ausrüstung, Talentkosten und Laufstatistik folgen den übrigen Punkten dieser Notiz. Alle Zahlen in den Bildern sind Platzhalter, keine Balancingvorgabe.

Alle Bilder sind UI-Konzepte, keine implementierten GameMaker-Ressourcen. Die Elementeffekte, Talentregeln und Kosten müssen vor Implementierung spielmechanisch festgelegt werden.
