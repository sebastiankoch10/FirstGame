---
tags: [system, welt3d, karten, ereignisse]
updated: 2026-12-26
---
# Karten & Etagen

## Zweck
Jeder Lauf setzt seine Karte aus den Bausatzteilen seiner Welt zusammen (K73, Nutzer 17.12.2026, Mechanik nach den Karten von Path of Exile), etwa dreimal so groß wie ein Grundriss. Auf ihr liegen Arenen, Wellenkreise und der Weg zur nächsten Etage. Soll: [[Roadmap & Vertical Slice]] K73, [[Kampf & Begegnungen]]. Grundrisse und Modelle: [[Welt 3D]].

## Dateien
- `godot/scripts/sim/map_gen.gd` (`MapGen`): baut die Karte; `map_events.gd` (`MapEvents`): Arenen, Wellenkreise, Weg nach unten; `places.gd` (Fundorte), `course.gd` (Verlauf ab Minute 25). Einzelheiten: [[Godot-Fassung]].
- Im Spiel und in Aufnahmen ist jede Karte erzeugt; der Boss-Test und die Option `nogen` behalten den Grundriss.

## Aufbau
- 3 × 3 Zonen zu 2304 Einheiten, zusammen 6912 × 6912 (ein Grundriss: 4096 × 4096). Ohne eigene Kartenform bilden die Zonen ein Labyrinth: ein zufälliger Spannbaum ab der Startzone unten, dazu zwei Verbindungen mehr.
- Eine Zone der oberen Reihe trägt den Bossplatz des Grundrisses samt Toren, Lichtern und Bodenkarte.
- Wege führen von jeder Öffnung zur Mitte ihrer Zone. Wände in Nord-Süd-Richtung sind hoch, in Ost-West-Richtung niedrig, weil die Kamera nach Norden darüber hinwegblickt.
- Gleicher Startwert, gleiche Etage, gleiche Welt ergeben dieselbe Karte.
- **Goldene Stadt:** Wandart `chasm`, Klüfte mit Brücken statt Wänden. **Wüste aus Glas:** Wandart `waves`, Linien aus Glasbrechern mit Toren. Beides in [[Godot-Fassung]].
- **Eigene Kartenformen seit 25.12.2026** (Einzelheiten in [[Godot-Fassung]]): **Wald** mit Höhe und Schlucht, **Tempel** mit drei Terrassen über einer Zisterne (`map_temple.gd`), **Versunkener Tempel** als Inselring um eine Lagune (`map_isles.gd`), **Burg Nebelgrat** als Grate über dem Wolkenmeer (`map_ridge.gd`). Die Höhe gilt nur fürs Bild (`map_relief.gd`), die Logik rechnet flach.
- **Plätze gemessen (25.12.2026, je 12 Startwerte):** Wald, Tempel und Burg 22 bis 24 Plätze für die 16 Fundorte, Versunkener Tempel 19 bis 21; vier Ereignisse je Karte, beim Versunkenen Tempel auf 2 von 12 Karten nur drei.

## Ereignisse
- **Arena:** Ring aus Mauerstücken mit einer Tür. Wer darin steht, weckt einen Miniboss mit 60 % Leben; bis er fällt, ist die Tür zu und es kommt keine Horde. Lohn: eine Rune aus dreien, selten ein Gegenstand. Ab Minute 24 zu.
- **Wellenkreis:** acht Steine; drei Wellen (10, 14, 18 Gegner, die letzte mit einem gelben Pack), danach eine Rune aus dreien. Ab Minute 24 zu.
- **Weg nach unten:** offen, wenn beide Aufgaben der Etage erledigt sind. Wer 1,2 s darin steht, kommt auf eine neue Karte derselben Welt; Leben und Schaden der Gegner × (1 + 0,2 je weitere Etage). Nicht, solange ein Boss lebt oder ab Minute 25.

## Probleme / offen
- Abnahme im Spiel durch den Nutzer. Alle Zahlen sind erste Werte.
- Pfützen und Bachläufe der Wasserkarten fehlen auf erzeugten Karten; die Bodenkarte hat an den Kanten des Bossblocks harte Übergänge.
