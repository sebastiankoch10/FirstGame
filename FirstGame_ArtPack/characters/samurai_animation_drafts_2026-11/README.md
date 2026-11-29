# Samurai-Animationsentwürfe – November 2026

## Inhalt

Rohatlanten der grünen Samurai-Figur aus dem bestätigten Konzept: erwachsene Kämpferin mit dunkelgrünem Zopf, rotem Umhang, schlichter dunkler Kleidung und genau einem langen Nodachi. Keine Schulterplatte und kein zweites Schwert sind Teil der Vorgabe.

- `run_8dir_8frames.png` – Laufen
- `jump_8dir_8frames.png` – Sprung
- `roll_8dir_8frames.png` – Ausweichrolle
- `attack1_slash_8dir_8frames.png` – einfacher Slash
- `attack2_thrust_8dir_8frames.png` – geradliniger Stich nach vorn
- `attack3_fan_8dir_8frames.png` – Fächerangriff

Jeder Bogen ist als 8 Richtungen × 8 Posen angelegt. Reihenfolge der Richtungszeilen wie im bestehenden Samurai-ArtPack: rechts, rechts-oben, oben, links-oben, links, links-unten, unten, rechts-unten.

## Status und Übergabe

Dies sind KI-generierte Bildentwürfe, keine spielfertigen oder bereits importierten GameMaker-Sprites. Alle sechs Dateien sind transparente PNGs mit 1254×1254 Pixeln (RGBA). Die Größe teilt sich nicht exakt in acht ganzzahlige Zellen; außerdem müssen Zellgrenzen, Fußanker, Maßstab, Transparenzsäume und Richtungs-/Posenkontinuität vor einem Import geprüft und bereinigt werden. Es wurden keine GameMaker-Ressourcen, Skripte oder bestehenden Figuren geändert.

`attack3_fan_8dir_8frames_rejected_gray_background.png` ist aus Gründen der Nachvollziehbarkeit erhalten, aber verworfen: die erste Fassung hatte einen störenden grauen Hintergrund. Für die Übergabe ist ausschließlich `attack3_fan_8dir_8frames.png` vorgesehen.

### Nächste Schritte für die Implementierung

1. Die sechs Bögen visuell und zellenweise prüfen; misslungene oder uneinheitliche Frames bereinigen.
2. Auf die vorhandene Figurengröße und den Fußursprung des Samurai-Pipelineschemas normalisieren.
3. Erst nach Review als neue Figur-Ressourcen importieren und die alten Sprites erhalten.
4. Bewegungs- und Angriffsanimationen im Spiel testen; diese ArtPack-Entwürfe selbst wurden nicht in GameMaker importiert oder gebaut.
