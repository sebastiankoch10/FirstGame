---
tags: [system, speichern]
updated: 2026-11-30
---
# Speichern & Einstellungen

## Zweck
Es gibt **keinen Spielstand**. Jeder Run beginnt neu. Gespeichert wird nur wenig, im lokalen GameMaker-Ordner (`%LOCALAPPDATA%\FirstGame`).

## Was wird geschrieben (laut Code)
- `firstgame_audio.ini`: „Ton im Hintergrund“ und seit 26.11. Gesamt-, Musik- und Effektlautstärke (`master`, `music`, `effects`; `scripts/audio_manager`).
- `firstgame_settings.ini` (seit 25.11.): Effektqualität, Abschnitt `Grafik`, Schlüssel `effekte` (0 Niedrig, 1 Mittel, 2 Hoch). Menüeintrag „Effektqualitaet“ in beiden Einstellungsmenüs (`scripts/gameplay`, `ObjectMainMenu`).
  - Im selben Abschnitt `vollbild` (0/1), geschrieben von `render_set_fullscreen` und beim Start gelesen ([[Rendering & Pixelraster]]).
- **Spielstände (seit 30.11.):** je Platz `firstgame_slot<N>.ini` (Konto), `firstgame_slot<N>_talents.ini` (Talentränge je Klasse) und `firstgame_slot<N>_elements.ini` ([[Spielstände & Titelmenü]]). Die früheren Dateien `firstgame_talents.ini` und `firstgame_elements.ini` werden einmalig nach Platz 1 kopiert und bleiben liegen.
- `firstgame_elements.ini` (seit 28.11., nur im echten Spiel): Elementarbestand `[stock]`, entdeckte Elemente `[seen]`, erworbene Versionen großer Knoten `[owned]` und die aktive je Knoten `[active]`; gilt für alle Klassen gemeinsam ([[Elemente]]).
- `firstgame_progression_current.json`: Messpunkte des Runs (`scripts/progression_audit`); schreibt in jedem Run.
- `boss-dev-errors.log`: nur im Boss-Entwicklermodus.

- `review_approvals.json`, `review_approvals.log` (seit 26.11.): persönliche Freigaben aus dem [[Review-Center]], nur per Klick im Spiel geschrieben. Test- und Review-Sitzungen schreiben keine Talente und kein Fortschrittsprotokoll.

- `firstgame_settings.ini` [Grafik] `blitze` (0 normal, 1 reduziert), seit 26.11., Menüpunkt „Lichtblitze“ in beiden Einstellungsmenüs (`light_flash_toggle`).

## Abhängigkeiten
[[Audio]] · [[Talente]] · [[Progression & Level-up]] · [[Rendering & Pixelraster]] · [[Licht, Wetter & Effekte]] (Effektqualität)

## Bekannte Probleme
- Keine offenen Probleme bekannt (Lautstärken seit 26.11. gespeichert).
