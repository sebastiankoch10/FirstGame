# Auto-Hit-Posen und Sonderposen

Stand: 03.12.2026. 30 PNGs für Held, Arkanistin mit eigenständigem Fuchs, Waldläufer und Samurai. Quelle der Zuordnung ist `docs/Design/Klassen.md`, Abschnitt „Auto-Hits 1–9 und Entladungen aller Klassen“; visuelle Aufgabenbeschreibung: `../vfx/AUFTRAG_CODEX_ATTACKEN_2026-12.md`.

| Klasse | Bildzahl | Zuordnung | Treffer / Auswahl |
|---|---:|---|---|
| Held | 10 | `hit1.png`–`hit9.png`, `entladung_makellos_pose_overview.png` | `hitN.png` zeigt den jeweiligen Schlag. Kein Nutzerurteil. |
| Arkanistin | 10 | `hit1.png`–`hit9.png`, `entladung_makellos_pose_overview.png` | `hitN.png` zeigt den jeweiligen Auto-Hit mit Fuchs. Kein Nutzerurteil. |
| Waldläufer | 5 | `hit1-6_poses_overview.png`, `hit7.png`–`hit9.png`, `entladung_makellos_pose_overview.png` | Die Übersicht enthält Treffer 1–6 als Matrix; kein Nutzerurteil. |
| Samurai | 5 | `hit1-6_poses_overview.png`, `hit7.png`–`hit9.png`, `entladung_makellos_pose_overview.png` | Die Übersicht enthält Treffer 1–6 als Matrix; kein Nutzerurteil. |

Die Held- und Arkanistin-Bilder sind je ein Bewegungs-/Poseentwurf pro Auto-Hit. Für Waldläufer und Samurai sind Auto-Hits 1–6 nur als Sammelübersicht vorhanden; 7–9 liegen einzeln vor. Sonderaktionen sind je Klasse in einer gemeinsamen Richtungs-/Posenübersicht angeordnet.

ImageGen-Ziel war ein 8-Richtungsraster, für Körperbilder 160×160 px je Zelle, 82–84 px Figurenhöhe und Füße auf y=144. Tatsächliche Canvasmaße variieren (1586×992 bis 992×1586 px); Zellgrenzen, Richtungsfolge, Maßstab und Fußanker sind nicht technisch verifiziert. Die PNGs sind daher Konzeptmaterial und nicht importfertig. Bei Effekten sind keine Trefferflächen im Körperbild enthalten. Fuchs bleibt eine eigenständige Figur.

Ursprung: eigens erzeugte ImageGen-Entwürfe nach der gewählten Held-Identität 1, Arkanistin/Fuchs-Identität 3 und den Klassenbeschreibungen. Es wurde kein Einzelbild als künstlerisch freigegeben bewertet.

## Noch offen

- Auto-Hits 1–6 für Waldläufer und Samurai als je eigene vollständige 8-Richtungs-Animationsbögen.
- Exakter gemeinsamer 160×160-Zuschnitt, Richtungsreihenfolge, Fußanker, Farbsauberkeit und Animationskonsistenz für alle Bögen.
- Echte Animationsfolgen für Entladung und Makellos statt Übersichtstafeln.
