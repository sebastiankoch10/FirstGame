---
tags: [handoff, status]
updated: 2026-12-14
agent: Claude
---
# Übergabe

**Zuletzt dran: Claude, 14.12.2026** · K63 „Klänge aus echten Aufnahmen“ ist **gebaut, nicht abgenommen**: Alle Effekte sind echte Aufnahmen aus den Sonniss GDC Bundles, die alten 8-Bit-Klänge sind entfernt. Die Hörabnahme macht der Nutzer.

## Stand K63
- **186 Klänge in 91 Bausteinen** mit je 1–3 Varianten, geschnitten und gepegelt: Waffen, Elemente (Auslöser, Treffer, groß), Formkörper, Tiere, Lauf, Oberfläche, Drache, Hydra, Sumpf. Quellenbuch: `Audio/Recorded/sources.json`.
- **Im Spiel** (`scripts/audio_manager`): Eine Formfähigkeit spielt den Körper der Form und ihr Element zusammen (`fg_form_cue`). Treffer klingen nach ihrem Element, Wesen mit ihrer Tierstimme. Die alten Cue-Namen bleiben und zeigen über `fg_audio_cues` auf die Bausteine.
- **Entfernt:** 115 `sfx_fg_*`, ihre WAVs in `Audio/` und sechs `compose_*`-Skripte. Die Musik ist unverändert.
- **Hörseite:** `python Audio/Sources/listen_page.py` → `%LOCALAPPDATA%\FirstGame-Tests\hoerprobe\index.html` (alt gegen neu, Quellen je Datei; nur lokal, Lizenz).
- **GameMaker** war beim Bau offen: Beim Wechsel ins Fenster „Neu laden“ wählen.

## Boss 02 · Die Seidenkönigin (Codex 14.12.)
- [[Boss-Design#02 · Die Seidenkönigin – Bauplan vom 14.12.2026|Bauplan]] für den ersten der fünf gewählten Bosse vorgelegt ([[Roadmap & Vertical Slice]] K64). Vor dem Bau steht das OK für den Plan samt Einsatzort und Startwerten aus. Noch nichts implementiert.

## Als Nächstes
- **Probelevel im neuen Standard (Nutzer 14.12., K66):** Plan freigegeben, Bau in einer neuen Sitzung („K66 bauen“). Soll in [[Visuelles Leitbild & Animation]] 4.4; Codex hat den Auftrag `FirstGame_ArtPack/AUFTRAG_CODEX_PROBELEVEL_TEMPEL_2026-12.md`. K65 ruht und geht darin auf.
- **Hörabnahme K63** durch den Nutzer (Hörseite oder im Spiel). Was nicht passt, mit Namen nennen; Aufnahmen tauschen geht in `Audio/Sources/recorded_picks.py`, dann `build_recorded_sfx.py build <baustein>`.
- **Abnahme K62** im Spiel: alle 15 Formen im Testraum.
- **Code aufräumen** (später, Nutzer 12.12.): nur tote Funktionen und Ressourcen; ein eigener Auftrag.

## Tests (14.12.)
- **Stufe 3 im Projektordner:** docs, effects, anchors und static PASS; regression 628, feature 1492, boss 287, level 46, visual 30 und world 169 PASS; GESAMT PASS. Danach wurden nur Doku-Dateien geändert; `docs` lief dafür noch einmal.
- **Werkzeuge:** Kompilieren PASS. `build_recorded_sfx.py check` PASS: jede Wahl ist aufgelöst, jeder Klang existiert, kein Cue des Codes bleibt stumm. Alle Spitzen liegen bei höchstens −1 dBFS.
- **`qa`** lief einmal auf dem günstigeren Modell: keine Befunde. **`visual-qa`:** nicht nötig, nichts Sichtbares geändert.
- **Hörtest:** NOT RUN. Der Agent kann nicht hören.

## Offen (Information)
- **K63** ([[Bugs & Ideen]]): Für Luchs, Kranich, Kröte, Hermelin und Wiesel gibt es keine Aufnahme; sie klingen ohne Tierstimme. Die Katze kann nur miauen, nicht fauchen. Kurze harte Schläge bleiben bis 7 dB unter ihrem Pegelziel. Der Morgenstern fehlt als Waffe. Die alten Musikquellen sind seit 29.11. ohne Ressource.
- **K62** ([[Bugs & Ideen]] 64): Die ersten Werte sind ungetestet, Aufnahmen auf Rang 9 fehlen ab Geschoss, manches ist im Gedränge schwer zu lesen. Die sechs fehlenden Reaktionen gehören nicht zum Bau.
- **Rechner:** zwei unerwartete Neustarts unter Testlast am 13.12., Ursache offen. Es läuft immer nur ein Testjob.
- **Wartet auf Codex:** Samurai-Combos, Symbole der Reaktionen, Morgenstern, Gegner des Versunkenen Tempels, Waldböden.
- **3D:** Drache 3D nicht abgenommen; in der Welt 3D liegt ein weicher dunkler Streifen jenseits des Südrands.
- **Nicht committet:** `ObjectSpawner/Step_0.gml` und die IDE-Sortierung in `FirstGame.yyp` bleiben so. Kein Push.
