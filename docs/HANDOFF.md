---
tags: [handoff, status]
updated: 2026-12-06
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 06.12.2026** · Teil B „Ein Aussehen für alle Effekte“ umgesetzt (Gruppe a, Skript-Prüfung, Checkliste für `visual-qa`, Aufräumen). Davor Codex: drei Grafikpakete für Effekte im Raum geliefert, noch nicht eingebaut.

## Stand
- **Regel (Nutzer 05.12., [[Visuelles Leitbild & Animation]] 8.3 und 8.4, [[DECISIONS]]):** Ein Artpixel ist eine Welteinheit, bei eigenen Effekten und denen der Gegner und Bosse. Formen kommen nur von Codex. Nichts wird auf einen Radius skaliert; eine größere Fläche bekommt mehrere Stücke in Originalgröße.
- **Umgesetzt:** Die Technik-Helfer haben keinen Größenfaktor mehr (`tech_fill`, Gruppen von 3 oder 6 Stücken, auch feindlich). Auto-Hit-Tafeln und Gegnertafel sind neu importiert, das Spiel zeichnet sie mit Faktor 1. Der Explosionskern ist der `einschlag` statt `spr_v2_fx_*`, Geschosse fliegen als `flug`, die Ring-Novas der Zwillinge tragen das Ringband.
- **Entfernt:** 37 alte Sprites (`spr_class_fx_*`, `spr_dragon_fx_*`, alte `spr_bv2_*`, `spr_comp_stag`), `vfx_fire_bolt`, `vfx_fire_cone`, die gezeichnete Schildhülle, der Rückfall der Wurfkugel, `build_companions.py`. `FirstGame.yyp` ist dadurch von den Werkzeugen neu geschrieben (dazu `spr_fx_en_wisp_big`).
- **Absicherung:** Suite `effects` (`tests/tools/vfx/effect_rules.py`, Ausnahmeliste `effect_exceptions.json`) läuft bei jedem `qa.py` mit: 84 Ausnahmen „bleibt“, 0 „wartet auf Codex“, 89 „Einbau offen“. `visual-qa` hat die feste Checkliste E1–E5. Jeder Effekt mit Status steht in [[Effekt-Bestand]].
- Trefferflächen, Schaden, Zeitablauf und Balancing-Zahlen sind unverändert. Keine Review-Einträge, keine persönliche Freigabe.

## Tests (06.12., Stufe 3, Endstand)
- PASS `docs`, `effects`, `anchors`, `static`, `regression` 627, `feature` 1171, `boss` 235, `level` 48, `visual` 30, `world` 142.
- Verlauf `feature`: erster Lauf nativer Absturz 0xC0000005 (bekannt, Audio), zweiter Lauf FAIL (der Test las das entfernte Feld `k`, Test angepasst), danach PASS.
- NOT RUN: `review`, `perf` (Leistung der Gruppen nicht gemessen), Simulationen (Stufe 4).

## Aufnahmen (vorher und nachher angesehen, danach gelöscht)
- Acht Szenen: Kampf Held, Arkanistin, Waldläufer; Zwillinge; Minibosse; Technikbuch mit Passiven; Horde; Drache.
- `visual-qa`: Pixelverdopplung in allen Gruppen weg, keine alten Burst-Sprites mehr; Risse im Ringband gefunden und behoben (Neuaufnahme von Zwillingen und Drache, vom Hauptagenten geprüft).
- Offen aus der Sichtprüfung ([[Bugs & Ideen]], „Befunde der Sichtprüfung zu Teil B“): Ringband an großen Ringen (Kartenstufen, ragt in die sichere Mitte), Bodeneinschlag des Drachen (kleiner, Staubkranz am Ursprung), gemalte Tafeln (weich, helles Rechteck), Elite-Irrlicht größer importiert.

## Offen (Information; nächste Arbeit entscheidet der Nutzer)
- **Einbau der Lieferungen von Codex** (eigener Auftrag): 42 Einträge aus den Paketen vom 06.12. und 47 aus früheren Lieferungen stehen als „Einbau offen“ in der Ausnahmeliste und in [[Bugs & Ideen]].
- **Abweichung vom abgenickten Vorschlag ([[DECISIONS]] 06.12., Punkt 12):** Wirbelsäule des Sonnenurteils, Streifen des Sternenfalls und `spr_v2_fx_0..5` (Kern des Gravitationsbrunnens) bleiben bis zum Einbau der Bögen.
- Danach die 13 Wünsche aus dem Spieltest ([[Bugs & Ideen]], erster Abschnitt); Bossleben ×10 braucht einen ausdrücklichen Auftrag.
- Persönliche Abnahme von Level 2; [[Welt 3D]] „Probleme“; `tests/reports/` mit alten Dateien.
- GameMaker: beim Öffnen „Neu laden“ wählen. `ObjectSpawner/Step_0.gml` (Leerzeile der IDE) ist nicht committet. Die Commits seit Teil A sind lokal (nicht gepusht).
- Fremde unversionierte Ordner (`.cache/`, `FirstGame_ArtPack/audio/`, Boss-Entwürfe, `preview-tools`) unverändert lassen.
