# Vorschläge zur Wahl (24.12.2026)

Gemalt mit der lokalen Bild-KI, Texte nach `docs/Design/Geschichte & Welt.md`. **Erste Runde vom Nutzer gewählt (24.12.2026):** Ergebnis in `docs/Design/Visuelles Leitbild & Animation.md` 4.7, die gewählten Einzelbilder (1024 Punkte) in `gewaehlt/`. Krötenspießer (Level 3) und Baumstumpf (Level 8) liegen nicht dort, sondern in `FirstGame_ArtPack/figuren_standard_2026-12/`. Die Vorlagen der Level 5 bis 9 hat er am selben Tag verworfen; die Orte entstehen neu, Level für Level (`ort_*.jpg`).

- `figur_*.jpg`: heute, A, B, C je offener Figur (A ist die heutige Figur im Figurenstandard). Zusammen gewählt werden die drei Türen, die beiden Irrlichter sowie Ise und Brande.
- `level3_gegner.jpg` bis `level9_gegner.jpg`: je sechs neue Gegner zur Wahl, gedacht sind drei je Level.
- `level5_vorlage.jpg` bis `level9_vorlage.jpg`: Vorlage je Ort mit drei Bildern zur Wahl, Grundriss, Bausteinen, Licht, Farben, Besonderheiten, Gegnern und Endboss.
- `wueste_stadt_*.jpg` und `wueste_glas_*.jpg` (24.12.): je Wüstenlevel der Ort (drei Bilder und der Aufbau im Prinzip), Gegner, Bosse und Bausteine; `wueste_stadt_boss_neu.jpg` zeigt sechs Vorschläge für den dritten Boss. Gewählt für die goldene Stadt: Schakalwache, Krokodilbrecher, Tempelskorpion, Goldener Stadtwächter, Die Sphinx, Der Falkenkönig, Der Schakalfürst; für die Wüste aus Glas: Glasskorpion, Blitzechse, Glutschürer und Der Glutwal. Herstellung: `tests/tools/bildki/wueste.py`, Einzelbilder in `C:\BildKI\bilder\wueste\`.

Alle Einzelbilder liegen in `C:\BildKI\bilder\vorschlaege\`. Herstellung: `tests/tools/bildki/vorschlaege.py`, Regeln: `docs/Design/Visuelles Leitbild & Animation.md` 4.7.
