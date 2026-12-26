---
tags: [design, geschichte]
updated: 2026-12-26
status: Richtung vom Nutzer bestätigt (23.12.2026); Schritte 1 bis 3 aus Abschnitt 6 gebaut, nicht abgenommen
---
# Geschichte & Welt

**Auftrag (Nutzer 23.12.2026):** eine tiefe Geschichte wie in Elden Ring oder Dark Souls, dazu etwas Game of Thrones. Man bekommt nur ganz selten einen Satz in altem Deutsch und muss die Teile selbst zusammensetzen. Die Welt ist alt, die Bosse sind alt, jeder trägt einen Groll, auch gegeneinander. Die Geschichte führt: Bosse dürfen dafür angepasst oder neu erfunden werden.

**Bestätigt (Nutzer 23.12.2026):** „ja die richtung ist ok, so stelle ich mir das vor, mach einfach mal“. Was davon im Spiel ist: [[Geschichte im Spiel]]. Aus den Tabellen in Abschnitt 5 entstehen die Texte des Spiels (`tests/tools/godot/build_story.py`): Wer dort einen Satz ändert, ändert das Spiel.

**Orte gehen vor (Nutzer 24.12.2026):** Erst entstehen Level, die dem Nutzer gefallen, dann wird diese Geschichte daran angepasst. Die Orte der Level 5 bis 9 in Abschnitt 4 sind verworfen, ihre Sätze und Bosse vorerst nicht ([[Roadmap & Vertical Slice]] „Levelorte“).

**Achtung:** Abschnitt 1 bis 4 verraten alles. Sie sind für den, der das Spiel baut. Im Spiel steht davon nur, was in Abschnitt 5 steht.

## 1. Die Wahrheit in zehn Sätzen

1. In diesem Land kam der Tod wie ein höflicher Besucher. Niemand sagte „Tod“, alle sagten **der Gast**.
2. Er holte immer nur einen, und immer den Nächsten in der Reihe. An der Tür fragte er nach dem Namen, und wer so hieß, ging mit.
3. Eines Nachts war die Tochter des Königs an der Reihe: **Isebrande**, sieben Jahre alt, krank.
4. Der König lud den Gast zu einer Hochzeit ein. Ein altes Recht sagt: Wer an deinem Tisch sitzt, nimmt dir nichts, solange das Fest dauert.
5. Während oben getanzt wurde, schnitt man unten das Kind in zwei Hälften, samt seinem Namen: **Ise**, kalt wie Eis, und **Brande**, heiß wie Feuer.
6. Als der Gast nach Isebrande fragte, antwortete niemand, denn niemand hieß mehr so.
7. Seitdem geht er durchs Haus und sucht sie, und solange die Erste in der Reihe fehlt, kommt keiner nach ihr dran. **Niemand im Land kann mehr sterben.** Es wird auch niemand mehr geboren.
8. Alle, die geholfen haben, leben noch, werden immer älter und geben einander die Schuld. Jeder sagt: „Ich habe doch **nur** …“
9. Beim Schnitt fiel etwas Drittes ab, das keiner bestellt hatte: der Tod des Kindes. Die Amme wickelte es in einen Streifen Rot vom Königsmantel und legte es vor das Tor.
10. **Das bist du.** Wen du triffst, der darf eine Weile schlafen. Mehr kannst du nicht, du bist nur der Tod eines einzigen Kindes.

### Was das am Spiel erklärt
Diese Dinge gibt es schon. Die Geschichte gibt ihnen einen Grund, ohne dass sich eine Regel ändert.

| Im Spiel | In der Geschichte |
|---|---|
| Hunderte rennen auf dich zu | Sie greifen nicht an. **Sie stehen an.** Du bist das Einzige im Land, das ihnen Schlaf geben kann, und jeder will zuerst. |
| Bosse kommen im nächsten Lauf und in anderen Leveln wieder | Sie waren müde, nicht tot. |
| Ein Lauf dauert 30 Minuten | Die halbe Stunde, die der Gast am Tisch saß. Sie ist nie zu Ende gegangen, denn die Glocke hat nie geschlagen. |
| Ab Minute 25 kommt der Nebel und zehrt | Der Gast steht vom Tisch auf und sucht. Er meint dich nicht. Er streift dich nur. |
| Wächter in Minute 5, 15 und 25 | Die drei Türen vor der Kinderstube, die in jener Nacht nacheinander zugingen. Man gab ihnen Arme. |
| Sieben Elemente, die du aufsammelst | Die sieben Leihgaben, aus denen ein Mensch besteht. Eigentlich sammelt der Gast sie ein. Du machst seine Arbeit. |
| Roter Umhang der Samurai | Der Streifen aus dem Königsmantel, in den du gewickelt warst. |
| Fuchs der Arkanistin | Isebrandes Fuchs. Er hat dich wiedererkannt. |

### Die Nacht, Minute für Minute
Jeder Lauf ist dieselbe halbe Stunde.

| Minute | Damals | Im Lauf |
|---|---|---|
| 0 | Der Gast tritt ein. Hinter ihm verriegeln die Priester das Tor von innen. | Der Gong am Start ruft zu Tisch. |
| 5, 15, 25 | Die drei Türen vor der Kinderstube schließen sich. | die drei Wächter |
| 25 | Der Gast merkt etwas, legt die Hand der Braut ab und steht auf. | der Nebel |
| 30 | Der Schnitt. Die Glocke müsste schlagen und das Fest beenden. Sie schlägt nicht. | der Endboss |

## 2. Wer dabei war

Neun haben eine Hand gereicht, jeder nur eine kleine. Dazu kommen das Tier, das zum Gast gehört, und das Kind.

| Rolle in der Nacht | Figur | „Ich habe nur …“ | Heute |
|---|---|---|---|
| Der es wollte | **Der König** | gewollt, dass es die Nacht übersteht | Er bot dem Gast an der Tür seinen eigenen Namen an. Der Gast nahm den Namen, aber nicht den Mann, denn der war nicht dran. Ohne Namen vergaß sein Körper, wie er aussah. Er ging ins Moor. |
| Der es ausrechnete | **Der Grabastronom** | gerechnet | Er fand Nacht und Stunde. Und er zählte hinterher drei statt zwei und schwieg. Der Rat ließ ihn samt seinem Himmelsglobus einmauern. |
| Die den Gast hielt | **Die Aschebraut** | getanzt | Ein Mädchen ohne Familie, das niemand vermissen würde. Sie glaubte an die Hochzeit. Sie tanzte eine halbe Stunde mit dem Gast; wo seine Hand lag, wurde sie zu Asche. |
| Die das Tor schlossen | **Der Chor** | gesungen | Sieben Priester. Einer schloss ab, sechs sangen, damit man das Schloss nicht hörte. Aus Scham gingen sie ins Wasser, konnten nicht ertrinken und wuchsen zusammen. |
| Der schnitt | **Der Scherenschmied** | geschnitten, wo gezeichnet war | Der Rat nahm ihm die Hände, damit es keine zweite Schere gibt, und setzte ihm Klingen an, damit er nützlich bleibt. |
| Die nähte | **Die Amme** | genäht | Sie wickelt seither alles ein, was ihr zu nahe kommt, damit nichts mehr friert. Sie trägt die Krone des Kindes. |
| Der die Glocke hielt | **Der Glockenträger** | stillgehalten | Er durfte sie nicht schlagen lassen. Er hält sie noch und weiß als Einziger, was passiert, wenn er loslässt: Alle sind auf einmal an der Reihe. |
| Die zusah | **Die Glasheilige** | zugesehen | Sie wusste alles und schwieg. Als sie doch reden wollte, setzte der Chor sie in ein Fenster. Fällt Licht hindurch, sieht man am Boden, was war. |
| Die es abnickten | **Die Maskenprozession** | genickt | Drei Räte. Sie tragen seit jener Nacht einen leeren Mantel durch die Höfe und sagen, dem König gehe es gut. |
| Das Tier des Gastes | **Aschenflügel** | warten sollen | Der Gast ließ es vor dem Tor, wie man einen Hund anbindet. Es bewacht das Tor nicht. Es wartet. Das Volk hält es für einen Drachen; das Vogelsiegel im Tempel zeigt, was es war. |
| Das Kind | **Ise und Brande** | | Zwei Hälften, jede halb erwachsen. Jede hält sich für die Echte und die andere für den Abfall. Das Volk nennt sie Zwillingshexen und irrt sich zweimal. |

### Der Groll
Wer wen hasst, und was daran nicht stimmt. Kein Vorwurf ist ganz falsch, keiner ganz richtig.

| Wer | gegen wen | Vorwurf | Was der Vorwurf übersieht |
|---|---|---|---|
| Aschebraut | König | Er kam nicht zu seiner eigenen Hochzeit. | Er stand unten und hielt seinem Kind die Hand. |
| Aschebraut | Rat | Sie haben mich ausgesucht. | Stimmt. Es ist der ehrlichste Groll im Spiel. |
| Astronom | Schmied | Der Schnitt saß schief, daher der Rest. | Die Rechnung war falsch, und er wusste es. |
| Schmied | Astronom | Ich schnitt genau auf seinem Strich. | Er sah, dass etwas abfiel, und fegte es weg. |
| Schmied | Rat | Sie nahmen mir die Hände. | Er hätte vorher Nein sagen können. |
| Amme | Schmied | Er hat ihr wehgetan. | Sie hielt das Kind dabei fest. |
| Rat | Amme | Sie hat die Krone gestohlen. | Es ist eine Kinderkrone. Sie passt keinem von ihnen. |
| Glasheilige | Chor | Sie haben mich zum Schweigen gebracht. | Geschwiegen hatte sie schon vorher, freiwillig. |
| Chor | Glasheilige | Ihr Licht zeigt es jedem. | Es zeigt nur, was sie getan haben. |
| Astronom | Rat | Sie haben mich lebendig eingemauert. | Er wusste vom Dritten und wollte dem Rat sein Schweigen verkaufen. |
| Aschenflügel | Chor | Sie haben ihn eingesperrt. | Sein Herr könnte gehen. Er ist zu höflich, um ohne Namen zu gehen. |
| Alle | Glockenträger | Lass sie endlich schlagen. | Keiner von ihnen will danach der Erste sein. |
| Ise | Brande | Du bist das, was abfiel. | Abgefallen ist etwas anderes. Es steht vor ihnen. |
| Brande | Ise | Du bist das, was abfiel. | Dasselbe. |
| König | niemand | | Er ist der Einzige ohne Groll. Er weiß nicht mehr, gegen wen. |

```mermaid
graph LR
  Braut[Aschebraut] --> Koenig[König]
  Braut --> Rat[Maskenprozession]
  Astronom[Grabastronom] <--> Schmied[Scherenschmied]
  Astronom --> Rat
  Schmied --> Rat
  Amme --> Schmied
  Rat --> Amme
  Heilige[Glasheilige] <--> Chor
  Tier[Aschenflügel] --> Chor
  Ise <--> Brande
```

**Das Machtspiel (der Teil nach Game of Thrones):** Zum König gehören drei Dinge: Krone, Mantel und Name. Die Amme hat die Krone, der Rat hat den Mantel, der Gast hat den Namen. Keiner kann ohne die anderen regieren, und keiner gibt seinen Teil her. So steht das Reich seit Menschengedenken still.

**Der Gruß des Landes:** „Spät möge er kommen.“ Man antwortet: „Und freundlich.“ Er steht auf dem ersten Altar und ist der letzte Satz des Spiels.

## 3. Die drei Geheimnisse

1. **Im ersten Lauf ist schon alles da.** Level 1 bringt in Minute 10 den Vater, in Minute 20 die Tochter und in Minute 30 das Tier, das vor dem Tor wartet. Für den Spieler sind es ein Sumpfmonster, zwei Hexen und ein Drache. Erst in Level 8 versteht man, wen man am ersten Abend erschlagen hat.
2. **Du bist kein Held.** Du bist das Dritte.
3. **Der Name.** Jeder der neun Endbosse sagt im Fallen einen Satz. Die neun Anfangsbuchstaben ergeben in der Reihenfolge der Level **I-S-E-B-R-A-N-D-E**. Wer das nicht sieht, kann ihn auch aus „Ise“ und „Brande“ zusammensetzen.

### Die zwei Enden
Nach dem Endboss von Level 9 zieht der Nebel in die Kammer, zum ersten Mal ohne wehzutun. Es klopft. Auf dem Bild steht „Wie heißt du?“ und darunter neun leere Stellen.
- **Leer gelassen oder falsch:** „Dann frage ich weiter.“ Die Nacht beginnt von vorn. Das ist das normale Ende, und es erklärt, warum man weiterspielt.
- **ISEBRANDE:** Die Glocke schlägt, zum ersten und einzigen Mal im Spiel. Draußen legt sich die Horde hin. Das Tier steht auf. Das Kind sagt: „Du kommst spät.“ Der Gast sagt: „Aber freundlich.“ Danach heißt der Spielstand nicht mehr „Spielstand 1“, sondern „Isebrande“.

### Wie tief man graben kann
| Wer … | … versteht |
|---|---|
| nur spielt | Hier stirbt keiner mehr, und alle hassen sich. |
| die Sätze liest | Es gab eine Hochzeit, eine falsche Braut und einen Gast, der keiner ist. Der König ist verschwunden. |
| die Sätze vergleicht | Das Sumpfmonster ist der König. Die Hexen sind ein einziges Kind. Der Drache ist kein Wächter. |
| alles zusammensetzt | Ich bin der Tod dieses Kindes, die Horde will nur schlafen, und der Name steht in den neun Sätzen. |

## 4. Was sich an den Bossen ändert

Die Rollen kamen zuerst, die Figuren danach. Von elf Rollen fanden neun eine vorhandene Figur, manche nur mit neuem Namen oder neuer Gestalt. Für zwei passte keine, sie sind neu. Fest ist nur die Rolle: Jede Figur darf auch ganz neu entworfen werden. Der erste Kandidat dafür ist die Hydra.

| Figur heute | In der Geschichte | Änderung im Spiel | Umfang |
|---|---|---|---|
| Aschenflügel | das Tier des Gastes | Er liegt vor dem Tor und sieht es an, nicht dich. Er dreht sich erst um, wenn du nahe bist. Später, wenn du willst: mehr Vogel als Drache. | klein |
| Seidenkönigin | **Die Amme** (neuer Name) | Die Krone wird eine zu kleine Kinderkrone. Die Kokons sind Wickelkinder. | klein |
| Hydra | **Der Chor** (neuer Name) | Mit den heutigen Schlangenköpfen passt es am schlechtesten von allen. Empfohlen: neue Köpfe, sieben Priester mit offenen Mündern. | groß |
| Glasheilige | die Zeugin | Ihr Licht wirft Bilder auf den Boden: Tisch, Schere, Tür. | mittel |
| Grabastronom | der Rechner | Einer seiner Monde trägt ein Kindergesicht. | klein |
| Aschebraut | der Köder | Eine Hand hält sie immer so, als hielte sie jemand. | klein |
| Maskenprozession | der Rat | Am Mantel fehlt unten ein Streifen. | klein |
| Sumpfbehemoth | **der König** | In Level 1 bleibt alles, wie es ist. In Level 8 eine zweite Gestalt: Er richtet sich auf, am Finger steckt ein Siegelring, und über seiner Lebensleiste **steht kein Name**. | groß |
| Zwillingshexen | **Ise und Brande** | In Level 9 heißen sie so. Fällt eine, bleibt die andere stehen und hört auf zu kämpfen. | mittel |
| Wald-, Runen-, Dornenwächter | **Die erste, zweite, dritte Tür** | nur neue Namen | klein |
| gibt es nicht | **Der Scherenschmied** | neuer Boss, versteckt: nur auf einer tieferen Etage. Ein Konzeptbild gibt es ([[Boss-Design]], Nr. 12). | sehr groß |
| gibt es nicht | **Der Glockenträger** | neuer Boss, versteckt wie der Schmied. Ein Konzeptbild gibt es ([[Boss-Design]], Nr. 01). | sehr groß |

- **Warum versteckt:** Ein Satz im Spiel sagt, dass neun ihre Hand gereicht haben. Wer mitzählt, kommt nur auf sieben und fängt an zu suchen. Ohne die zwei funktioniert die Geschichte trotzdem.
- **Nach Level 8 ändern sich die früheren Level:** Überall steht dann über dem Sumpfbehemoth kein Name mehr, und die Hexen heißen Ise und Brande.
- **Die Bossfolge kann bleiben**, wie sie im [[Bosskatalog]] steht. Dass das Tier in Level 2 und 4 wieder auftaucht, passt: Du hast das Tor geöffnet, und jetzt sucht es im Haus nach seinem Herrn.
- **Kein Kampf gegen den Gast.** Er ist der Einzige, der niemandem etwas getan hat.

### Die neun Orte
Man geht von draußen nach drinnen, und mit jedem Level näher an die Nacht. Die Orte 5 bis 9 gibt es noch nicht, dort steht heute der Wald; das sind Vorschläge für ihre Welten.

| Level | Ort | Endboss | Was man dort begreift |
|---|---|---|---|
| 1 | Der Wald vor dem Tor | Aschenflügel | Etwas ist hineingegangen und nicht mehr herausgekommen. |
| 2 | Tempel | Die Amme | Die Lehre von den sieben Leihgaben und vom Gastrecht. |
| 3 | Versunkener Tempel | Der Chor | Das Tor wurde mit Absicht verriegelt. |
| 4 | Burg Nebelgrat | Die Glasheilige | Der König fehlt, und keiner darf es sagen. |
| 5 | Die Sternwarte über leeren Gräbern | Der Grabastronom | Man wusste, wann der Gast kommt. Und es blieb etwas übrig. |
| 6 | Der Festsaal, noch gedeckt | Die Aschebraut | Die Hochzeit war eine Falle. |
| 7 | Der leere Thronhof | Die Maskenprozession | Im Mantel ist niemand. |
| 8 | Das Moor | Der König | Wer er ist. |
| 9 | Die Kinderstube, riesig wie aus den Augen eines Kindes | Ise und Brande | Wer du bist. |

## 5. Was der Spieler zu lesen bekommt

### So klingt es
- **Echtes altes Deutsch versteht heute niemand mehr.** Deshalb: heutige Wörter, alter Satzbau, kurz und trocken. Der Klang entsteht durch das, was fehlt.
- **Regel für jeden Satz:** Danach will man etwas wissen. Man weiß es nicht schon.
- **Höchstens 90 Zeichen**, kein Ausrufezeichen, nie eine Erklärung, nie der Name des Sprechers.
- **Das Wort „Tod“ kommt nie vor**, es heißt immer „der Gast“. **„König“ und „Sumpf“ stehen nie im selben Satz.**
- **Sechs Stimmen, am Ton erkennbar.** Sie widersprechen sich, und die Kanzlei lügt.

| Stimme | Ton |
|---|---|
| Lehre | streng, wie in Stein gehauen |
| Wache | müde Soldaten, trocken, manchmal komisch |
| Kanzlei | Amtsdeutsch, höflich und verlogen |
| Rechner | Zahlen, Ausreden |
| Amme, Braut, Chor | leise, an jemanden gerichtet |
| Kind | ganz einfache Wörter |

### Die neun Sätze der Endbosse
Je einmal, wenn der Endboss eines Levels zum ersten Mal fällt. Die Anfangsbuchstaben ergeben den Namen, das Wort „nur“ zieht sich durch alle.

| Level | Endboss | Satz |
|---|---|---|
| 1 | Aschenflügel | Ich sollte nur warten. |
| 2 | Die Amme | Sie haben geweint. Ich habe nur genäht. |
| 3 | Der Chor | Einer hat abgeschlossen. Wir haben nur gesungen. |
| 4 | Die Glasheilige | Betet nicht zu mir. Ich habe nur zugesehen. |
| 5 | Der Grabastronom | Rest: eins. Ich habe nur gerechnet. |
| 6 | Die Aschebraut | Aber ich habe doch nur getanzt. |
| 7 | Die Maskenprozession | Niemand hat es befohlen. Wir haben nur genickt. |
| 8 | ohne Namen | Das Kind. Es sollte nur die Nacht überstehen. |
| 9 | Ise und Brande | Endlich. Nur noch eine. |

Versteckt: Scherenschmied „Ich habe nur geschnitten, wo gezeichnet war.“ · Glockenträger „Ich habe nur stillgehalten.“

### Fundsätze
An Ruine, Altar, Quelle und Lager. Die letzte Spalte sieht der Spieler nie.

| Level | Ort | Stimme | Satz | Dahinter |
|---|---|---|---|---|
| 1 | Altar | Lehre | Spät möge er kommen. Und freundlich. | der Gruß |
| 1 | Ruine | Lehre | Sieben Dinge sind dir geliehen. Am Ende kommt einer und holt sie ab. | Elemente, Gast |
| 1 | Lager | Wache | Sag deiner Schwester, ich komme heim, sobald hier einer liegen bleibt. | niemand stirbt |
| 1 | Quelle | Wache | Das Tier frisst seit Wochen nicht. Es sieht nur das Tor an. | es wartet |
| 1 | Ruine | Wache | Der Riegel sitzt innen. Vor wem also bewacht es uns? | das Tor wurde von innen verschlossen |
| 2 | Ruine | Lehre | Feuer, Eis, Blitz, Wind, Erde, Licht und Dunkel. Nichts davon ist dein. | die sieben Leihgaben |
| 2 | Altar | Lehre | Wer an deinem Tisch sitzt, nimmt dir nichts, solange das Fest dauert. | das Gastrecht, der Kern des Plans |
| 2 | Quelle | Amme | Drei Tücher habe ich gewaschen. Zu wickeln waren nur zwei. | das Dritte |
| 2 | Lager | Wache | Unter dem Tisch der Amme schlief ein Fuchs. Seit jener Nacht ist er fort. | der Fuchs der Arkanistin |
| 2 | Ruine | Wache | Die Affen falten die Hände, wenn man hinsieht. Wer hat sie das gelehrt? | die Laubpaviane haben die Priester überdauert |
| 3 | Altar | Lehre | Er fragt nach dem Namen. Antworte wahr, sonst fragt er weiter. | die Regel hinter dem Ende |
| 3 | Ruine | Chor | Einer schloss ab, sechs sangen. So hörte keiner das Schloss. | sieben Priester |
| 3 | Quelle | Chor | Wir gingen ins Wasser, damit es aufhört. Das Wasser hat uns behalten. | was der Chor ist |
| 3 | Ruine | Chor | Er hat den Mantel anbehalten. Das tun nur Leute, die nicht bleiben wollen. | der Gast war arglos |
| 3 | Lager | Wache | Wer nicht schweigen will, den macht man durchsichtig. Befehl ist Befehl. | die Glasheilige |
| 4 | Ruine | Kanzlei | Der König ist wohlauf. Von Besuchen ist abzusehen. | gelogen |
| 4 | Lager | Wache | Seit der Hochzeit kam hier kein Kind mehr zur Welt. Wiegen geben gutes Holz. | keiner geht, also kommt keiner |
| 4 | Quelle | Wache | Drei Türen vor einer Kinderstube. Vor der Schatzkammer ist nur eine. | die drei Wächter |
| 4 | Altar | Lehre | Seht das Fenster an, wenn die Sonne tief steht. Dann erzählt sie es. | die Glasheilige als Zeugin |
| 4 | Ruine | Kanzlei | Wer die Glocke hört, melde es. Wer sie läutet, hängt. Und bleibt hängen. | Galgenhumor in einem Land ohne Tod |
| 5 | Ruine | Rechner | Er kommt in der siebten Nacht. Er bleibt eine halbe Stunde. | die 30 Minuten |
| 5 | Altar | Rechner | Zwei waren bestellt. Drei habe ich gezählt. Ich sagte es niemandem. | du |
| 5 | Lager | Wache | Gräber auf Vorrat ausgehoben. Bisher keins gebraucht. Weitergraben. | niemand stirbt |
| 5 | Quelle | Rechner | Der Schnitt saß schief. Fragt den Schmied, nicht mich. | Groll, erster Hinweis auf den Schmied |
| 5 | Ruine | Kanzlei | Dem Schmied sind die Hände zu nehmen. Er erhalte neue, die uns nützen. | Schicksal des Schmieds |
| 6 | Ruine | Kanzlei | Gesucht: eine Braut ohne Familie. Sie muss lange tanzen können. | der Köder |
| 6 | Altar | Kanzlei | Der Platz neben der Braut bleibt dem Gast. Der König lässt sich entschuldigen. | die Falle |
| 6 | Quelle | Braut | Ihr tanzt so leicht, mein Herr. Und Eure Hand ist so kalt. | mit wem sie tanzt |
| 6 | Lager | Wache | Ein Stuhl ist zurückgeschoben. Alle anderen sitzen noch. | Minute 25 |
| 6 | Ruine | Braut | Wo seine Hand lag, da glüht es noch. Sonst spüre ich nichts. | warum sie Asche ist |
| 7 | Ruine | Kanzlei | Beschlossen mit drei Stimmen. Der König enthielt sich. | er war nicht da |
| 7 | Altar | Kanzlei | Neun haben die Hand gereicht. Die Liste ist zu verbrennen. | Hinweis auf die zwei Versteckten |
| 7 | Lager | Wache | Ich habe dem König Meldung gemacht. Er hat nicht geantwortet. Nicht geatmet. | der leere Mantel |
| 7 | Quelle | Kanzlei | Am Saum fehlt ein Streifen, so lang wie ein Kind. Man rede nicht davon. | der rote Umhang |
| 7 | Ruine | Kanzlei | Die Krone hat die Amme. Sie passt ohnehin keinem, der älter ist als sieben. | Kinderkrone, Alter des Kindes |
| 7 | Ruine | Wache | Das Land hieß nach ihm. Seit er keinen Namen hat, sagen wir nur: ehedem. | der König gab seinen Namen her |
| 8 | Altar | Chor | Nimm meinen, sagte er an der Tür. Da war der andere schon im Gehen. | das Opfer des Königs |
| 8 | Lager | Wache | Es tut keinem was. Nur wenn einer weint, dann kommt es und bleibt stehen. | er sucht sein Kind |
| 8 | Quelle | Wache | Es baut Nester aus Schlamm und deckt sie zu. Es liegt nie etwas darin. | Betten |
| 8 | Ruine | Wache | Im Schlamm lag ein Siegelring. Der Finger daran war warm. | wer er ist |
| 8 | Ruine | Kind | Papa sagt, es tut nicht weh. Er hat dabei geweint. | der Schnitt |
| 9 | Altar | Kind | Ich war krank. Dann waren wir gesund. | aus „ich“ wird „wir“ |
| 9 | Ruine | Kind | Sie sagt, sie ist ich. Aber ich bin doch ich. | der Streit der Hälften |
| 9 | Lager | Amme | Das Dritte hat nicht geweint. Ich legte es vors Tor, in Rot gewickelt. | du |
| 9 | Quelle | Wache | Er hält die Glocke noch. Er sagt, er lässt los, sobald einer der Erste sein will. | der Glockenträger |
| 9 | Ruine | Kind | Es klopft. Keiner macht auf. Es klopft sehr höflich. | der Gast sucht noch |

### Gegenstände
Elf der vorhandenen Gegenstände tragen einen Satz, egal wie selten das Stück ist. Alle anderen bleiben stumm.

| Gegenstand | Satz | Dahinter |
|---|---|---|
| Drachenklinge | Kein Drache. Aber so nennt man, was Flügel hat und wartet. | Aschenflügel |
| Mondklinge | Geschmiedet, um zu trennen, was zusammengehört. | die Schere |
| Sternenzepter | Es misst genau eine halbe Stunde. Mehr kann es nicht. | die Rechnung |
| Leerenfokus | Er sah hindurch und zählte noch einmal. | der Rest |
| Phoenixamulett | Ein Vogel, der nicht stirbt. Damals hielt man das für Glück. | das Vogelsiegel |
| Knochenamulett | Vom Großvater. Er hat es zurückverlangt. | niemand stirbt |
| Silberring | Ein Brautring. Innen steht kein Name. | die Braut kannte ihren Mann nicht |
| Drachenring | Ein Siegelring. Das Siegel ist ausgekratzt. | der König |
| Klauenhandschuhe | Gemacht für einen, der seine Hände nicht mehr hatte. | der Schmied |
| Schattentreter | Weiche Sohlen. Man wollte ihn nicht stören. | die Diener am Festtisch |
| Schuppenpanzer | Die Wache trug ihn bis zuletzt. Zuletzt kam nie. | niemand stirbt |

### Das Seltenste
- **Flüstern:** Über einem einzelnen Skelett in der Horde steht kurz ein Wort: „Bitte.“ · „Ich war zuerst.“ · „Nur kurz.“ · „Jetzt ich.“ · „Ich stehe schon so lange.“
- **Leben verloren**, jeder Satz nur einmal je Spielstand: „Noch nicht.“ · „Er hat dich nicht gesehen.“ · „Zurück vor das Tor.“
- **Klassenwahl:** Samurai „Der Umhang war einmal ein Saum.“ · Arkanistin „Der Fuchs lief ihr zu. Er hatte lange gesucht.“ Kommen Held und Waldläufer zurück, brauchen auch sie ein Stück aus jener Nacht.

## 6. Wie es ins Spiel kommt

**Der wichtigste Unterschied zu Dark Souls:** Dort steht man still und liest. Hier sind 200 Gegner hinter einem her. Ein Satz, den man im Kampf verpasst, wäre für immer weg. Deshalb zwei Regeln:
1. **Ein Satz unterbricht nie.** Er erscheint klein am unteren Rand, bleibt sieben Sekunden und kommt nie während eines Bosskampfs.
2. **Jeder gefundene Satz landet in der Chronik**, einer Seite im Titelmenü und in der Pause. Dort stehen die Sätze ohne Sprecher, ohne Erklärung und ohne Zähler „12 von 46“. Die neun Sätze der Endbosse stehen untereinander, ihr erster Buchstabe groß und verziert. So kann man den Namen finden, ohne dass jemand darauf hinweist.

| Was | Wie oft | Wo im Spiel |
|---|---|---|
| Satz des Endbosses | immer beim ersten Sieg | In den zehn Sekunden zwischen Endboss und Abschlussbild, wo heute „Der Wald ist bezwungen.“ steht (`course.gd`, `CLEAR_SECONDS`). |
| Fundsatz | höchstens einer je Lauf, etwa in jedem zweiten Lauf | statt „Ruine erkundet“ (`places.gd`, `DONE`) |
| Flüstern | etwa in jedem dritten Lauf, ein einziges Skelett | neu, Schrift über der Figur |
| Gegenstand | elf bestimmte Namen | unten im Hinweis des Gegenstands (`gear.gd`) |
| Leben verloren | dreimal im ganzen Spielstand | Fenster „Leben verloren“ |

In den meisten Läufen sieht man also höchstens ein bis zwei Sätze in 30 Minuten.

**Reihenfolge beim Bauen, jeder Schritt für sich spielbar:**
1. **Sätze und Chronik (gebaut 23.12.2026):** alle Texte in eine Datei, Anzeige, Speichern je Spielstand, Seite „Chronik“. Damit steht die Geschichte schon, ohne eine neue Grafik.
2. **Namen (gebaut 23.12.2026):** Amme, Chor, die drei Türen, der namenlose König, Ise und Brande, dazu die Änderung der früheren Level nach Level 8.
3. **Die Frage und die zwei Enden (gebaut 23.12.2026)** nach Level 9.
4. **Kleine Änderungen an den Bossen, offen, zuerst als Bild** (Blick zum Tor, Hand der Braut, Streifen am Mantel, Kindermond).
5. **Große Teile, offen, jeder ein eigener Auftrag:** (die Köpfe des Chors sind seit 24.12. fertig) zweite Gestalt des Königs, die Welten 5 bis 9, Scherenschmied, Glockenträger.

**Zu beachten:**
- **Umlaute:** Die Oberfläche schreibt heute „ae“ und „ue“ ([[Bugs & Ideen]], K75). „Es sollte nur die Nacht ueberstehen“ zerstört die Stimmung. Die Sätze brauchen echte Umlaute.
- **Glocke:** Kurze Glöckchen klingen schon beim Stufenaufstieg und bei Lichtzaubern, das stört nicht. Eine große Turmglocke darf es bis zum Ende nirgends geben, auch nicht in der Musik.
- **Übersetzung:** In einer anderen Sprache müssen die neun Anfangsbuchstaben wieder den Namen ergeben.
- **Aussehen der Figuren:** Jede Änderung an einer Figur wird erst als Bild vorgeschlagen ([[Visuelles Leitbild & Animation]] 4.7).

## 7. Entschieden und offen
Entschieden (Nutzer 23.12.2026, ja zu den Empfehlungen): die Richtung; die Seidenkönigin heißt „Die Amme“ und die Hydra „Der Chor“; echte Umlaute in Sätzen und Bossnamen, die übrige Oberfläche bleibt vorerst bei ae/oe/ue; gebaut werden zuerst die Schritte 1 bis 3.

Entschieden (Nutzer 23.12.2026, abends): Neue Level und ihre Gegner richten sich nach den neun Orten (Abschnitt 4). Zu den Bossfiguren, den versteckten Bossen und den Orten 5 bis 9 bekommt er Vorschläge und wählt aus ([[Roadmap & Vertical Slice]] „Figuren neu nach dem Standard“).

Offen: seine Wahl und wann die Schritte 4 und 5 gebaut werden.

Offen (Nutzer 26.12.2026, „für später … mit der Story abgleichen“): wer der Erzrivale der Zwischenlevel ist ([[Boss-Design]] E7). Es passt bereits, dass er nie stirbt: Niemand im Land kann mehr sterben (Abschnitt 1, Satz 7).
