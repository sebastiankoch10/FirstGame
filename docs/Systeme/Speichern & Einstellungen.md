---
tags: [system, speichern]
updated: 2026-12-17
---
# Speichern & Einstellungen

## Zweck
Es gibt **keinen Spielstand**. Jeder Run beginnt neu. Gespeichert wird nur wenig, im lokalen GameMaker-Ordner (`%LOCALAPPDATA%\FirstGame`).

## Was wird geschrieben (laut Code)
- `firstgame_audio.ini`: „Ton im Hintergrund“ und seit 26.11. Gesamt-, Musik- und Effektlautstärke (`master`, `music`, `effects`; `scripts/audio_manager`).
- `firstgame_settings.ini` (seit 25.11.): Effektqualität, Abschnitt `Grafik`, Schlüssel `effekte` (0 Niedrig, 1 Mittel, 2 Hoch). Menüeintrag „Effektqualitaet“ in beiden Einstellungsmenüs (`scripts/gameplay`, `ObjectMainMenu`).
  - Im selben Abschnitt `vollbild` (0/1), geschrieben von `render_set_fullscreen` und beim Start gelesen ([[Rendering & Pixelraster]]).
- **Spielstände (seit 30.11.):** je Platz `firstgame_slot<N>.ini` (Konto), `firstgame_slot<N>_talents.ini` (Talentränge je Klasse) ([[Spielstände & Titelmenü]]). Die frühere Datei `firstgame_talents.ini` wird einmalig nach Platz 1 kopiert und bleibt liegen. Seit 10.12. (K54) wird `firstgame_slot<N>_elements.ini` nicht mehr geschrieben oder gelesen; Löschen eines Platzes entfernt eine alte Datei mit.
- Elementarkonto je Platz: `firstgame_slot<N>_elements.ini` (Abschnitte `stock` und `seen`, seit K59 auch `owned` und `active` für die Versionen der großen Knoten; mit K54 entfernt, seit K57 am 10.12. abends wieder gelesen und geschrieben, [[Elemente]] „Konto“). Die alte Datei `firstgame_elements.ini` übernimmt `savegame_adopt_old` in Platz 1.
- `firstgame_progression_current.json`: Messpunkte des Runs (`scripts/progression_audit`); schreibt in jedem Run.
- `boss-dev-errors.log`: nur im Boss-Entwicklermodus.

- `review_approvals.json`, `review_approvals.log` (seit 26.11.): persönliche Freigaben aus dem [[Review-Center]], nur per Klick im Spiel geschrieben. Test- und Review-Sitzungen schreiben keine Talente und kein Fortschrittsprotokoll.

- `firstgame_settings.ini` [Grafik] `blitze` (0 normal, 1 reduziert), seit 26.11., Menüpunkt „Lichtblitze“ in beiden Einstellungsmenüs (`light_flash_toggle`).
- `firstgame_settings.ini` [Anzeige] `schadensmesser` (0/1, Standard 1), seit 17.12. (K70): Taste M schaltet den kleinen Schadensmesser im HUD (`dmeter_toggle`, [[UI, HUD & Menüs]]); Testkopien schreiben ihn nicht.

## Abhängigkeiten
[[Audio]] · [[Talente]] · [[Progression & Level-up]] · [[Rendering & Pixelraster]] · [[Licht, Wetter & Effekte]] (Effektqualität)

## Bekannte Probleme
- Keine offenen Probleme bekannt (Lautstärken seit 26.11. gespeichert).
