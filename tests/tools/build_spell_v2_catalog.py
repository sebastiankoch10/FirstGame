"""Single editable ability design source; emits the runtime catalog and reviewable JSON."""
from pathlib import Path
import json
ROOT=Path(__file__).resolve().parents[2]
import sys as _sys_ap; _sys_ap.path.insert(0, str(ROOT / 'tests' / 'tools' / 'assets')); import art_paths as AP  # noqa: E402
ACTIVE=[
 (101,'Fireball','projectile',1,18,105,64,'Explodiert am Projektilkopf und entzuendet Gegner im Radius.'),
 (103,'Lightning','chain',3,18,126,0,'Ein Einschlag verzweigt sich durch mehrere verschiedene Gegner.'),
 (104,'Frost Nova','nova',2,12,240,130,'Ein Frostkreis verletzt und verlangsamt Gegner um den Helden.'),
 (113,'Starfall','meteor',1,32,450,80,'Drei zeitversetzte Sternsplitter schlagen auf erfasste Gegnerpositionen ein.'),
 (114,'Gravity Well','gravity',4,5,420,145,'Ein Wirbel zieht normale Gegner an und verursacht periodischen Schaden. Bosse widerstehen dem Zug.'),
 (118,'Solar Verdict','verdict',7,84,780,230,'Ein langsam aufladender Sonnenstrahl entfesselt eine besonders starke Flaechenexplosion.'),
 # new abilities of 02.12.2026 (scripts/abilities_v3); elements: 0 is used where the base hit must not slow or burn by itself
 (119,'Blade Whirl','whirl',0,16,60,0,'Klingenwirbel.'),
 (123,'Frost Lance','flance',0,70,150,0,'Frostlanze.'),
]
# Pool since 28.11.2026 (user decisions), 12 + 12 since 02.12.2026, three slots each since 04.12.2026. The former 18 active
# and 18 stat passives (102, 105-112, 115-117, 201-218) and their legacy mode are gone since 05.12.2026 (user: "Altmodus
# komplett raus"); some of their icons stay as placeholders of the new abilities (icon_sprite_name below).
# Active values: longer cooldowns with more effect per cast (a key press should matter) and roughly the damage of the
# former six automatic slots carried by three (docs/_archive/berichte/QA_V3_SIMULATION_REPORT.md as the starting point). New, untested values.
# `final`: the big step every active ability takes at rank 6 at once (user order 01.12.2026, replaces the growth over
# ranks 7-9 of 29.11.: "jede Attacke ab Stufe 6 nochmal einen deutlichen Upgrade", half to nearly the whole screen;
# rank 9 has no extra stage since 05.12.2026). area / range / damage are factors, chain and hits are added counts, pierce lets the fireball
# fly through normal enemies, splash is the radius of the area hit at every target of the Kettenblitz (60 % damage,
# normal enemies only), spread lets the Sternenfall strike the enemies all over the screen. Bosses take no more damage
# per cast than without these values (spell_boss_factor). The view is 960 x 540 px: a circle of about 287 px radius
# covers half of it. First values, untested.
FINAL_NONE=dict(area=1,range=1,damage=1,chain=0,hits=0,pierce=0,splash=0,spread=0)
POOL_ACTIVE={
 101:dict(title='Feuerball',base_damage=42,cooldown=180,explosion_radius=72,power=2.9,final=dict(FINAL_NONE,area=2.6,pierce=1),
  desc='Ein Feuerball explodiert am Ziel und entzuendet alle Gegner im Radius. Ab Rang 6 fliegt er durch normale Gegner hindurch, trifft jeden auf seinem Weg und explodiert viel groesser.'),
 103:dict(title='Kettenblitz',base_damage=60,cooldown=210,chain_base=6,chain_range=190,power=3.3,final=dict(FINAL_NONE,chain=24,range=2.0,damage=1.5,splash=70), # damage: measured 29.11.2026, rank 9 at hero level 45-52 must fell a skeleton warrior of minute 25-30 (214-242 hp)
  desc='Ein Einschlag springt durch viele verschiedene Gegner und schockt sie. Ab Rang 6 springt er viel weiter durch rund dreissig Gegner und schlaegt an jedem in die Flaeche.'),
 104:dict(title='Frostnova',base_damage=45,cooldown=360,explosion_radius=165,power=1.9,slow_factor=.35,slow_time=150,freeze_time=.8,final=dict(FINAL_NONE,area=1.6),
  desc='Ein Frostkreis um den Helden: verletzt, friert normale Gegner kurz ein und verlangsamt sie danach. Ab Rang 6 erfasst er etwa das halbe Bild.'),
 113:dict(title='Sternenfall',base_damage=61,cooldown=540,power=1.9,final=dict(FINAL_NONE,area=1.4,hits=10,spread=1),
  desc='Zeitversetzte Sternsplitter schlagen auf erfasste Gegnerpositionen ein. Ab Rang 6 regnen sie auf die Gegner im ganzen Bild.'),
 114:dict(title='Gravitationsbrunnen',base_damage=9,cooldown=600,power=1.8,final=dict(FINAL_NONE,area=2.0),
  desc='Ein Wirbel zieht normale Gegner zusammen und schadet ihnen periodisch. Bosse widerstehen dem Zug. Ab Rang 6 doppelt so gross.'),
 # new 02.12.2026 (user: "simpel, aber viel Kontext"); first values, untested; rank 6 adds 40 % against normal enemies (ab3_dmg)
 119:dict(icon_sprite_name='icon_v2_109',title='Klingenwirbel',base_damage=16,cooldown=60,power=.9,
  desc='Drei Windklingen kreisen staendig um den Helden. Jeder Combo-Hit schleudert sie kurz nach aussen.'),
 123:dict(icon_sprite_name='icon_v2_108',title='Frostlanze',base_damage=70,cooldown=150,power=2.6,target_range=420,
  desc='Eine Eislanze durchbohrt alles in einer Linie zum staerksten Gegner. Verlangsamte und gefrorene Gegner nehmen doppelten Schaden.'),
 118:dict(title='Sonnenurteil',base_damage=165,cooldown=960,power=2.0,final=dict(FINAL_NONE,area=1.8),
  desc='Ein langsam aufladender, wirbelnder Sonnenstrahl entfesselt eine besonders starke Flaechenexplosion. Ab Rang 6 fast doppelt so gross.'),
}
# New passives (ids 301-306): healing, shields, control, companions. Numbers per level in scripts/passives_v3 (pv3_values).
PASSIVE_V3=[
 (301,'Erneuerung','regen','icon_v2_215','Heilt jede Sekunde. Wer einige Sekunden keinen Schaden nimmt, heilt deutlich schneller.'),
 (302,'Splitterschild','shield_burst','icon_v2_201','Ein Schild faengt Schaden ab und laedt sich ohne Treffer wieder auf. Zerbricht er, explodiert er gegen alle Gegner in der Naehe.'),
 (303,'Lebensschild','shield_heal','icon_v2_214','Ein zweiter, kleinerer Schild. Zerbricht er, heilt er den Helden.'),
 (304,'Frosthauch','frost_aura','icon_v2_213','Gegner in der Naehe werden verlangsamt. In Abstaenden stoesst ein Frostpuls normale Gegner zurueck.'),
 (305,'Hirschgeist','companion_stag','icon_v2_111','Begleiter des Waldes: stuermt in Abstaenden durch die Gegner, verletzt und verlangsamt sie.'),
 (306,'Lichtfee','companion_fairy','icon_v2_106','Begleiterin: heilt den verletzten Helden in Abstaenden; ist er gesund, schiesst sie auf Gegner.'),
 # new 02.12.2026 (scripts/abilities_v3, ab3_pv_values); icons: placeholders from the old catalog until Codex draws them
 (307,'Geisterschritt','ghost_step','icon_v2_203','Rollst du durch einen Treffer (perfektes Ausweichen), ist die Rolle sofort wieder bereit und du heilst ein wenig.'),
 (308,'Dornenwall','thorn_wall','icon_v2_217','Wer dich beruehrt, nimmt Schaden und wird zurueckgestossen (jeder Gegner hoechstens einmal je Sekunde).'),
 (309,'Kriegeratem','war_breath','icon_v2_205','Jeder Combo-Hit heilt dich je getroffenem Gegner in der Naehe.'),
 (310,'Bollwerk','bulwark','icon_v2_214','Stehst du kurz still, nimmst du weniger Schaden, bis du dich bewegst.'),
 (311,'Moosgolem','companion_golem','icon_v2_110','Ein Golem aus Moos und Stein zieht nahe normale Gegner auf sich. Faellt er, steht er nach zwoelf Sekunden wieder auf.'),
 (312,'Notwehr','last_stand','icon_v2_218','Bei wenig Leben laeufst du schneller und deine Abklingzeiten laufen doppelt so schnell.'),
]

# K54 forms (user 09./10.12.2026, Progression & Builds "Formen und Elementkugeln"): neutral forms are the only offers; the
# element comes from the element orbs (scripts/forms). First values, untested: damage and cooldown of the form follow the
# ability that is its classic Fassung where one exists (Geschoss - Feuerball, Strahl - Frostlanze, Kette - Kettenblitz,
# Nova - Frostnova, Regen - Sternenfall, Flaeche - Gravitationsbrunnen, Beschwoerung - the former Sturmtotem).
# (id, key, title, damage, cooldown, radius, power, extra fields, description)
FORMS_ACTIVE=[
 (401,'geschoss','Geschoss',42,180,0,2.9,dict(target_range=480,base_count=1,count_every=4,final=dict(FINAL_NONE,pierce=1)),
  'Ein Geschoss fliegt zum naechsten Gegner. Ab Rang 5 zwei, ab Rang 9 drei Geschosse; ab Rang 6 fliegen sie durch normale Gegner hindurch.'),
 (402,'faecher','Faecher',18,180,0,1.3,dict(target_range=300,base_count=4,count_every=4,final=dict(FINAL_NONE,pierce=1)),
  'Vier Geschosse fliegen im Faecher auf die Gegner zu; jedes trifft den ersten auf seinem Weg. Mehr ab Rang 5 und 9; ab Rang 6 fliegen sie durch normale Gegner hindurch.'),
 (403,'strahl','Strahl',64,150,8,2.6,dict(target_range=420,final=dict(FINAL_NONE,area=2.0,range=1.3)),
  'Ein Strahl trifft alles in einer Linie zum naechsten Gegner. Ab Rang 6 mehr als doppelt so breit und viel weiter.'),
 (404,'kette','Kette',50,210,0,3.0,dict(chain_base=3,chain_range=170,target_range=420,final=dict(FINAL_NONE,chain=10,range=1.6)),
  'Ein Treffer springt von Gegner zu Gegner, ab Rang 4 und 7 auf einen mehr. Ab Rang 6 springt er viel weiter und oefter.'),
 (405,'nova','Nova',40,300,140,1.9,dict(final=dict(FINAL_NONE,area=1.6)),
  'Ein Ring laeuft vom Helden nach aussen und trifft jeden Gegner einmal. Ab Rang 6 erfasst er etwa das halbe Bild.'),
 (406,'regen','Regen',40,480,40,1.9,dict(target_range=360,base_count=3,count_every=4,final=dict(FINAL_NONE,hits=6,area=1.3)),
  'Geschosse fallen nacheinander auf Gegner um das Ziel. Ab Rang 6 fallen viel mehr.'),
 (407,'flaeche','Flaeche',12,420,80,.9,dict(duration=3,target_range=420,final=dict(FINAL_NONE,area=1.8)),
  'Eine Flaeche am Boden trifft drei Sekunden lang alle Gegner darin, jede halbe Sekunde. Ab Rang 6 mehr als doppelt so gross.'),
 (408,'wirbel','Wirbel',8,480,70,.8,dict(duration=3,target_range=420,final=dict(FINAL_NONE,area=2.0)),
  'Ein Wirbel dreht sich drei Sekunden lang am Ziel und trifft alle Gegner darin viermal je Sekunde. Ab Rang 6 mehr als doppelt so gross.'),
 (409,'welle','Welle',50,240,260,2.0,dict(target_range=300,final=dict(FINAL_NONE,area=1.6)),
  'Eine Welle laeuft im Bogen vom Helden auf die Gegner zu und trifft jeden einmal. Ab Rang 6 laeuft sie viel weiter.'),
 (410,'beschwoerung','Beschwoerung',20,480,200,1.0,dict(duration=8,base_count=1,count_every=99,final=dict(FINAL_NONE,hits=1)),
  'Ein Pfahl erscheint am Helden und trifft acht Sekunden lang den naechsten Gegner in Reichweite. Ab Rang 6 zwei Gegner zugleich und weiter.'),
]
FORMS_PASSIVE=[
 (501,'aura','Aura','Ein Ring am Boden um den Helden trifft jede Sekunde alle Gegner darin.'),
 (502,'schild','Schild','Ein Schild faengt Schaden ab und laedt sich ohne Treffer wieder auf. Zerbricht er, verletzt er nahe Gegner.'),
 (503,'begleiter','Begleiter','Ein Licht schwebt neben dem Helden und schiesst in Abstaenden auf den naechsten Gegner.'),
 (504,'schritt','Schritt','Nach jeder Ausweichrolle trifft die Rollstrecke alle Gegner darauf.'),
 (505,'wall','Wall','Stacheln um die Fuesse: Wer dich beruehrt, nimmt Schaden und wird zurueckgestossen (jeder Gegner hoechstens einmal je Sekunde).'),
]
# The abilities of today as Fassungen of a form (ability id: (form id, element)); elements in the order of
# scripts/reactions: 0 fire, 1 ice, 2 lightning, 3 wind, 4 earth, 5 light, 6 dark. The user named Feuerball, Kettenblitz,
# Frostnova, Frostlanze, Sturmtotem and Frosthauch (10.12.2026), the rest is the agent's mapping of the same day.
FASSUNG={101:(401,0),103:(404,2),104:(405,1),123:(403,1),113:(406,5),114:(408,6),119:(408,3),118:(407,5),
 304:(501,1),302:(502,1),303:(502,5),310:(502,4),305:(503,3),306:(503,5),311:(503,4),
 307:(504,6),308:(505,4)}
# K62 (user choice 12.12.2026, docs/Design/Formen & Elemente.md 3, 4 and 7): every form and every pair of form and element
# is an ability of its own with its own name. OWN_FORM renames the form without an element (the catalog name stays the
# internal key). OWN lists the abilities built in scripts/form_<key>: (form id, element 0 fire ... 6 dark) -> title,
# description and the fields that differ from the form. Their ids: 600 + (form - 401) * 10 + element for the active
# forms, 700 + (form - 501) * 10 + element for the passive ones. They carry the values of their form (first values,
# untested) and have no choice ranks. Glutspur (122) is gone: Flaeche + Feuer is the Flaechenbrand. Seelenernte (121)
# and Sturmtotem (124) are gone: Beschwoerung + Dunkelheit are the Nachtraben, Beschwoerung + Blitz is the Donnerluchs.
# Bebenschritt (120) is gone: Welle + Erde is the Lawine.
OWN_FORM={
 505:dict(title='Vergeltung',desc='Jede Beruehrung eines Gegners laedt eine Klinge. Nach fuenf Beruehrungen wirbeln alle fuenf einmal um dich und treffen jeden in der Naehe. Mit dem Rang treffen sie haerter.'),
 504:dict(title='Riposte',desc='Rollst du knapp an einem Angriff vorbei, ist dein naechster Waffenhieb viel staerker. Er trifft alle, die dieser eine Hieb erwischt. Mit dem Rang wird er noch staerker.'),
 503:dict(title='Eisenhund',desc='Ein eiserner Hund laeuft neben dir. Er faellt den Gegner an, der dir am naechsten kommt, beisst zu und haelt ihn fest. Bosse haelt er nicht. Mit dem Rang beisst er haerter und ruht kuerzer.'),
 502:dict(title='Eisenhuelle',desc='Eine Huelle aus Stahl faengt Schaden ab und laedt sich ohne Treffer wieder auf. Zerbricht sie, trifft sie alle Gegner um dich. Mit dem Rang haelt sie mehr aus und trifft haerter.'),
 501:dict(title='Stahlkreis',desc='Ein Ring am Boden um dich trifft jede Sekunde alle Gegner darin. Mit dem Rang wird er groesser und trifft haerter.'),
 409:dict(title='Doppelwoge',desc='Zwei Wogen laufen dicht hintereinander von dir weg. Was die erste uebrig laesst, erwischt die zweite. Mit dem Rang treffen sie haerter, ab Rang 6 laufen sie viel weiter.'),
 408:dict(title='Klingenkreisel',desc='Ein Kreisel aus Klingen tanzt am Ziel, wandert zum naechsten Gegner und trifft alle in seinem Kreis immer wieder. Mit dem Rang trifft er haerter, ab Rang 6 ist sein Kreis doppelt so weit.'),
 406:dict(title='Klingenregen',desc='Klingen fallen nacheinander vom Himmel, jede auf einen Gegner um das Ziel. Jede trifft nur diesen einen, dafuer hart. Mit dem Rang fallen mehr, ab Rang 6 viel mehr.'),
 404:dict(title='Sprungklinge',desc='Eine Klinge fliegt zum naechsten Gegner und springt von dort weiter von Gegner zu Gegner. Jeder Treffer zaehlt voll. Mit dem Rang springt sie oefter, ab Rang 6 viel oefter und weiter.'),
 403:dict(title='Stahllanze',desc='Eine Lanze aus Stahl stoesst in einem Augenblick durch die ganze Linie und trifft jeden darauf. Ab Rang 6 doppelt so breit und weiter.'),
 402:dict(title='Klingenfaecher',desc='Vier Messer fliegen im Faecher; jedes trifft den ersten Gegner auf seiner Bahn. Ab Rang 5 fuenf, ab Rang 9 sechs Messer; ab Rang 6 fliegen sie durch normale Gegner hindurch.'),
 401:dict(title='Spuerklinge',desc='Eine Klinge sucht sich den staerksten Gegner in Reichweite und fliegt in Kurven an den kleinen vorbei. Ab Rang 5 zwei, ab Rang 9 drei Klingen; ab Rang 6 fliegt jede danach weiter zum naechsten Starken.'),
 405:dict(title='Klingenkranz',desc='Ein Kranz aus Klingen faehrt vom Helden nach aussen und trifft jeden Gegner einmal. Ab Rang 6 erfasst er etwa das halbe Bild.'),
 410:dict(title='Eisenwaechter',desc='Eine leere Ruestung stellt sich der Horde in den Weg. Normale Gegner in ihrer Naehe greifen sie an statt dich, und sie teilt schwere Hiebe aus. Ab Rang 6 erscheinen zwei.'),
 407:dict(title='Dornenfeld',desc='Stahlspitzen stossen drei Sekunden lang in einem Kreis aus dem Boden und treffen jede halbe Sekunde alle Gegner darin. Ab Rang 6 fast doppelt so gross.'),
}
OWN={
 (505,0):dict(title='Stichflamme',desc='Wer dich trifft, bekommt eine Stichflamme zurueck. Sie faehrt durch ihn hindurch und trifft auch alle, die hinter ihm stehen; alle Getroffenen brennen. Mit dem Rang trifft sie haerter.'),
 (505,1):dict(title='Eisigel',desc='Bei jeder Beruehrung schiessen Eisnadeln von dir nach allen Seiten. Jede trifft den ersten Gegner auf ihrem Weg und macht ihn langsamer. Mit dem Rang treffen sie haerter.'),
 (505,2):dict(title='Racheblitz',desc='Wer dich trifft, wird sofort von einem Blitz aus dem Himmel getroffen, egal wie weit weg er steht. Das trifft auch Schuetzen. Er zuckt und taumelt kurz. Mit dem Rang trifft der Blitz haerter.'),
 (505,3):dict(title='Hebewind',desc='Wer dich beruehrt, wird getroffen, hochgehoben und haengt zwei Sekunden hilflos in der Luft. Bosse werden nur getroffen. Mit dem Rang trifft der Wind haerter.'),
 (505,5):dict(title='Suehne',desc='Wer dich trifft, wird selbst getroffen und traegt ein Mal. Stirbt er, bekommst du das Leben zurueck, das er dir genommen hat. Mit dem Rang trifft das Mal haerter.'),
 (505,6):dict(title='Seelenpfand',desc='Wer dich beruehrt, wird getroffen und verliert ein Stueck seiner Seele an dich. Bis zu zwei Seelen kreisen um dich, und jede faengt den naechsten Treffer ganz ab. Mit dem Rang trifft die Beruehrung haerter.'),
 (504,0):dict(title='Glutrolle',desc='Du rollst als Feuerball. Jeder, durch den du rollst, wird getroffen und faengt Feuer, und hinter dir bleibt kurz eine Flammenspur. Mit dem Rang trifft und brennt sie haerter.'),
 (504,1):dict(title='Frostbild',desc='Wo die Rolle beginnt, bleibt ein Abbild von dir aus Eis stehen. Normale Gegner schlagen darauf ein; zerbricht es oder ist seine Zeit um, trifft es alle ringsum und friert sie ein. Mit dem Rang trifft es haerter.'),
 (504,2):dict(title='Kurzschluss',desc='Die Rolle wird ein Blitzsprung: Du bist sofort am Ziel, und die Strecke entlaedt sich in alle, die an ihr stehen. Sie zucken kurz. Mit dem Rang trifft die Entladung haerter.'),
 (504,3):dict(title='Luftsprung',desc='Die Rolle wird ein hoher, weiter Sprung ueber die Gegner hinweg. Wo du landest, trifft ein Windstoss alle ringsum und fegt normale Gegner weg. Mit dem Rang trifft er haerter.'),
 (504,4):dict(title='Felskugel',desc='Du rollst als schwere Felskugel. Wen du triffst, der wird getroffen, zur Seite geworfen und taumelt eine Sekunde. Bosse werden nur getroffen. Mit dem Rang trifft sie haerter.'),
 (504,5):dict(title='Dreigestirn',desc='Jede Rolle hinterlaesst einen Stern am Boden. Drei Sterne verbinden sich zu einem Dreieck, und alles darin wird von oben getroffen. Ein Stern bleibt zehn Sekunden. Mit dem Rang trifft das Licht haerter.'),
 (503,0):dict(title='Glutmotte',desc='Eine Motte aus Glut setzt sich auf einen Gegner und macht ihn zur Fackel: Er brennt, und jeder, der ihn beruehrt, faengt auch Feuer. Nach vier Sekunden sucht sie sich den naechsten. Mit dem Rang brennt die Fackel haerter.'),
 (503,1):dict(title='Schneehermelin',desc='Es huscht zu den Gegnern und beisst. Jeder Biss macht langsamer, der dritte friert den Gegner ein. Bosse werden nur gebissen. Mit dem Rang beisst es haerter und oefter.'),
 (503,2):dict(title='Blitzwiesel',desc='Man sieht es nicht, bis es zuschlaegt: Es erscheint bei dem Gegner, der dich gerade getroffen hat, auch bei Schuetzen in der Ferne, schlaegt zu und betaeubt ihn. Mit dem Rang schlaegt es haerter und oefter zu.'),
 (503,6):dict(title='Schattenkatze',desc='Sie schleicht um dich und springt Gegner an. Jeder Sprung verflucht den Gegner, so dass er mehr Schaden nimmt, und gibt dir etwas Leben. Mit dem Rang springt sie haerter und oefter.'),
 (502,0):dict(title='Flammenschild',desc='Wer deinen Schild trifft, faengt Feuer und brennt drei Sekunden. Zerbricht der Schild, explodiert er: Alle Gegner um dich werden getroffen und brennen. Mit dem Rang haelt er mehr aus und brennt haerter.'),
 (502,2):dict(title='Blitzableiter',desc='Jeder Treffer, den der Schild abfaengt, springt als Blitz auf den Angreifer zurueck und von dort auf zwei weitere Gegner. Zerbricht der Schild, zucken alle Gegner um dich. Mit dem Rang haelt er mehr aus und die Blitze treffen haerter.'),
 (502,3):dict(title='Gegenwind',desc='Eine Wand aus Wind steht vor dir, nicht hinter dir. Sie faengt Schaden von vorn ab, und Geschosse normaler Gegner fliegen von ihr zurueck zum Schuetzen. Zerbricht sie, wirft ein Windstoss alle Gegner um dich zurueck. Mit dem Rang haelt sie mehr aus.'),
 (502,6):dict(title='Schattenzwilling',desc='Zerbricht dein Schild, tritt dein Schatten aus dir heraus und bleibt vier Sekunden an der Stelle stehen. Normale Gegner in der Naehe greifen ihn an statt dich. Mit dem Rang haelt der Schild mehr aus und trifft beim Zerbrechen haerter.'),
 (501,0):dict(title='Funkenflug',desc='Von dir springen staendig Funken ab. Wo sie landen, brennt der Boden kurz: Wer dort steht, wird getroffen und faengt Feuer. Du ziehst kleine Brandherde hinter dir her. Mit dem Rang fliegen sie weiter und brennen haerter.'),
 (501,2):dict(title='Elmsfeuer',desc='Um dich knistert es. Jede Sekunde springt ein Funke auf einen Gegner in deinem Kreis und von dort zu den naechsten. Mit dem Rang trifft er haerter, ab Rang 4 einen Gegner mehr, ab Rang 8 noch einen.'),
 (501,3):dict(title='Windspiel',desc='Drei kleine Wirbel kreisen um dich. Wer in einen geraet, wird getroffen, ein Stueck im Kreis mitgetragen und woanders fallen gelassen. Bosse werden nur getroffen. Mit dem Rang kreisen sie weiter aussen und treffen haerter.'),
 (501,4):dict(title='Grenzsteine',desc='Vier Steine stehen im Kreis um dich und wandern mit dir. Normale Gegner kommen nicht durch sie hindurch, und wer gegen einen gedrueckt wird, wird getroffen und taumelt. Mit dem Rang stehen sie weiter aussen und treffen haerter.'),
 (501,5):dict(title='Himmelsauge',desc='Ein Auge aus Licht schwebt ueber dir und blickt auf den staerksten Gegner in deinem Kreis. Sein Blick brennt, solange der Gegner im Kreis bleibt. Mit dem Rang sieht es weiter und brennt haerter.'),
 (501,6):dict(title='Totenkranz',desc='Dein Kreis trifft jede Sekunde alle Gegner darin, anfangs schwach. Wer in deinem Kreis stirbt, laesst seine Seele bei dir: Bis zu acht Seelen kreisen um dich, und jede macht den Kreis staerker. Eine Seele bleibt zwoelf Sekunden.'),
 (409,0):dict(title='Flammenwoge',desc='Eine langsame Wand aus Feuer rollt vor und entzuendet jeden, den sie erreicht. Hinter ihr glimmt der Boden und verbrennt alle, die nachruecken. Mit dem Rang trifft sie haerter, ab Rang 6 rollt sie viel weiter.'),
 (409,1):dict(title='Erstarrte Woge',desc='Die Welle baeumt sich auf und gefriert mitten im Sturz. Normale Gegner, die sie erfasst hat, stecken zwei Sekunden im Eis fest; wenn es zerbricht, trifft es sie noch einmal. Mit dem Rang trifft sie haerter, ab Rang 6 laeuft sie viel weiter.'),
 (409,2):dict(title='Donnerschritt',desc='Die Front rueckt in vier Spruengen vor. Bei jedem Sprung schlaegt eine Reihe Blitze ein, immer ein Stueck weiter vorn; normale Gegner zucken kurz. Mit dem Rang trifft sie haerter, ab Rang 6 springt sie viel weiter.'),
 (409,3):dict(title='Mitreisser',desc='Die Welle hebt normale Gegner hoch und traegt sie mit sich fort. Am Ende ihrer Bahn laesst sie alle auf einen Haufen fallen; der Sturz trifft sie noch einmal. Mit dem Rang trifft sie haerter, ab Rang 6 traegt sie viel weiter.'),
 (409,4):dict(title='Lawine',desc='Eine Front aus rollenden Felsen. Sie wird breiter, je weiter sie rollt, und laesst jeden taumeln, den sie ueberrollt. Die Felsen bleiben drei Sekunden als Geroell liegen und bremsen. Mit dem Rang trifft sie haerter, ab Rang 6 rollt sie viel weiter.'),
 (409,5):dict(title='Gnadenwoge',desc='Die Welle laeuft als Schaden hinaus und kommt als Heilung zu dir zurueck. Je mehr Gegner sie getroffen hat, desto mehr Leben bringt sie mit. Mit dem Rang trifft sie haerter, ab Rang 6 laeuft sie viel weiter.'),
 (409,6):dict(title='Geisterritt',desc='Fuenf Schattenkrieger stuermen nebeneinander voran. Jeder rennt, bis er einen Gegner trifft, schlaegt hart zu und vergeht. Mit dem Rang treffen sie haerter, ab Rang 6 stuermen acht und viel weiter.'),
 (408,0):dict(title='Feuerteufel',desc='Eine schmale, hohe Feuersaeule wandert von selbst von Gegner zu Gegner. Wen sie beruehrt, den trifft und entzuendet sie; hinter ihr brennt ihre Spur noch zwei Sekunden weiter. Mit dem Rang trifft sie haerter, ab Rang 6 ist sie breiter.'),
 (408,1):dict(title='Splitterrose',desc='Eine Rose aus Eis dreht sich am Ziel. Bei jeder Umdrehung trifft sie alle bei sich und schiesst fuenf Splitter in gebogenen Bahnen weit ueber sich hinaus. Jeder Getroffene wird langsamer. Mit dem Rang trifft sie haerter, ab Rang 6 fliegen die Splitter weiter.'),
 (408,2):dict(title='Dynamo',desc='Zwei Pole kreisen um dich. Zwischen ihnen steht ein Balken aus Blitz, der mitten durch dich geht und sich wie ein Propeller dreht. Wen er ueberstreicht, der wird getroffen und zuckt kurz. Er zieht mit dir mit. Mit dem Rang trifft er haerter, ab Rang 6 ist der Balken doppelt so lang.'),
 (408,4):dict(title='Felsenmonde',desc='Drei Felsen umkreisen den staerksten Gegner am Ziel und haemmern auf ihn ein. Wer nah bei ihm steht, wird mit zermahlen. Stirbt er, fliegen sie zum naechsten Staerksten. Mit dem Rang treffen sie haerter, ab Rang 6 mahlen sie doppelt so weit.'),
 (408,5):dict(title='Sternenreigen',desc='Fuenf Sterne kreisen hoch ueber der Gruppe. Einer nach dem anderen stuerzt herab, jeder auf einen Gegner, den noch kein Stern getroffen hat. Mit dem Rang treffen sie haerter, ab Rang 6 schlagen sie doppelt so weit ein.'),
 (406,0):dict(title='Feuerstern',desc='Ein einziger grosser Meteor. Sein Schatten waechst gut eine Sekunde als Warnung, dann schlaegt er ein: eine riesige Explosion, und der Krater brennt drei Sekunden weiter. Mit dem Rang trifft er haerter, ab Rang 6 viel haerter und weiter.'),
 (406,1):dict(title='Hagelschlag',desc='Sehr viele kleine Hagelkoerner fallen auf das Gebiet. Wo sie liegen bleiben, wird der Boden glatt: Gegner rutschen und kommen kaum voran. Mit dem Rang fallen mehr, ab Rang 6 viel mehr auf groesserer Flaeche.'),
 (406,2):dict(title='Sturmwolke',desc='Die Wolke haengt sechs Sekunden ueber dir und zieht mit dir mit. Wer dir zu nahe kommt, bekommt einen Blitz ab und zuckt kurz. Mit dem Rang hat sie mehr Blitze, ab Rang 6 viel mehr und einen groesseren Kreis.'),
 (406,3):dict(title='Schraegregen',desc='Windsicheln segeln schraeg vom Himmel, setzen vor dem Ziel auf und gleiten flach weiter durch die Horde. Jede trifft alles auf ihrer Bahn. Mit dem Rang kommen mehr, ab Rang 6 viel mehr.'),
 (406,4):dict(title='Geroellhalde',desc='Die Felsen fallen am nahen Rand des Gebiets und rollen dann als Lawine quer hindurch. Wer im Weg steht, wird ueberrollt und taumelt. Mit dem Rang fallen mehr, ab Rang 6 viel mehr auf breiterer Front.'),
 (406,6):dict(title='Neumond',desc='Ein schwarzer Mond senkt sich langsam ueber das Gebiet. Je tiefer er sinkt, desto staerker zieht er normale Gegner unter sich; dann schlaegt er auf und trifft alle dort. Mit dem Rang trifft er haerter, ab Rang 6 viel haerter und weiter.'),
 (404,0):dict(title='Lunte',desc='Eine Zuendschnur kriecht am Boden von Gegner zu Gegner. Ist sie am Ende, explodieren alle Verbundenen nacheinander; wer daneben steht, wird mitgetroffen, und alle brennen. Mit dem Rang verbindet sie mehr Gegner, ab Rang 6 viel mehr.'),
 (404,1):dict(title='Kaeltebruecke',desc='Frost waechst als Kamm aus Kristallen von Gegner zu Gegner und trifft und bremst jeden. Der Kamm bleibt vier Sekunden als Eiswand stehen: normale Gegner prallen daran ab. Mit dem Rang waechst er weiter, ab Rang 6 viel weiter.'),
 (404,3):dict(title='Boeenwurf',desc='Eine Boe wirft den ersten Gegner gegen den zweiten, der fliegt gegen den dritten: Kegeln mit der Horde. Jeder Aufprall trifft beide. Bosse werden nur getroffen, nicht geworfen. Mit dem Rang fliegen mehr, ab Rang 6 viel mehr.'),
 (404,4):dict(title='Prellstein',desc='Ein Fels prallt schwer von Gegner zu Gegner und wird mit jedem Aufprall groesser und staerker. Sein letzter Einschlag erschuettert alle ringsum. Mit dem Rang prallt er oefter, ab Rang 6 viel oefter.'),
 (404,5):dict(title='Sternzeichen',desc='Lichtlinien verbinden die Getroffenen zu einem Sternbild. Dann leuchtet die ganze Flaeche dazwischen auf und trifft alle darin. Mit dem Rang bekommt das Bild mehr Sterne, ab Rang 6 viel mehr.'),
 (404,6):dict(title='Schicksalsband',desc='Ein dunkles Band verbindet fuenf Sekunden lang die Seelen von fuenf Gegnern: Was einen von ihnen trifft, trifft zum Teil auch die anderen. Ab Rang 6 bindet es viel mehr Gegner.'),
 (403,0):dict(title='Flammenpeitsche',desc='Eine Peitsche aus Feuer schlaegt ueber die Linie. Wo sie den Boden trifft, bleibt drei Sekunden ein brennender Streifen liegen, der alle darauf immer wieder trifft und entzuendet. Ab Rang 6 doppelt so breit und weiter.'),
 (403,2):dict(title='Blitzschneise',desc='Erst eine duenne Linie weit ueber das Bild als Vorwarnung, eine Sekunde spaeter ein gewaltiger Schlag entlang dieser Linie, der normale Gegner betaeubt. Ab Rang 6 doppelt so breit und weiter.'),
 (403,3):dict(title='Schnittwind',desc='Zehn duenne Windschnitte jagen dicht hintereinander ueber die Linie: viele kleine, schnelle Treffer statt eines grossen, und jeder schiebt die Gegner ein Stueck zurueck. Ab Rang 6 doppelt so breit und weiter.'),
 (403,4):dict(title='Erdspalte',desc='Der Boden reisst entlang der Linie auf. Normale Gegner stuerzen hinein und sitzen fest; dann schliesst sich die Spalte mit einem schweren Schlag. Ab Rang 6 doppelt so breit und weiter.'),
 (403,5):dict(title='Spiegelstrahl',desc='Der Strahl wird am Bildrand gespiegelt und kommt in neuem Winkel zurueck, zweimal. So zieht er im Zickzack durch die Horde. Ab Rang 6 doppelt so breit und ein drittes Mal gespiegelt.'),
 (403,6):dict(title='Schnitter',desc='Eine Sense faehrt ueber die Linie. Schwache normale Gegner sterben sofort, die anderen sind vier Sekunden verflucht. Jede Seele, die sie in dieser Zeit lassen, heilt den Helden. Ab Rang 6 doppelt so breit und weiter.'),
 (402,0):dict(title='Glutodem',desc='Kein Geschoss: Ein Kegel aus Feuer faucht einen Atemzug lang aus der Hand des Helden. Wer im Kegel steht, wird immer wieder getroffen und brennt. Ab Rang 5 und 9 wird der Kegel breiter; ab Rang 6 reicht er weiter.'),
 (402,1):dict(title='Kristallfaecher',desc='Eine kurze, breite Salve aus Kristallen. Wer nah steht, bekommt mehrere ab und friert beim dritten Treffer ein; weiter hinten bremst ein einzelner Kristall nur. Ab Rang 5 und 9 ein Kristall mehr; ab Rang 6 fliegen sie durch normale Gegner hindurch.'),
 (402,2):dict(title='Blitzschere',desc='Zwei Blitze stehen weit auseinander und klappen dann wie eine Schere zusammen. Jeder trifft, wen er ueberstreicht; wo sie zuschnappen, sind normale Gegner kurz betaeubt. Ab Rang 5 und 9 treffen die Klingen haerter; ab Rang 6 oeffnet sich die Schere noch einmal.'),
 (402,3):dict(title='Schwalbenflug',desc='Viele schnelle Windschwalben fliegen durch alle Gegner hindurch und druecken jeden ein Stueck zurueck. Ab Rang 5 und 9 eine Schwalbe mehr; ab Rang 6 kehren sie um und fliegen noch einmal hindurch.'),
 (402,4):dict(title='Geroellwurf',desc='Drei schwere Brocken statt vieler kleiner Geschosse. Sie schlagen hart auf und rollen dann weiter durch die Horde; wen sie ueberrollen, der taumelt. Ab Rang 5 und 9 treffen sie haerter; ab Rang 6 rollen sie weiter und sind groesser.'),
 (402,5):dict(title='Sternensaat',desc='Lichtkoerner fallen im Bogen zu Boden und bleiben sechs Sekunden als kleine Sterne liegen. Tritt ein Gegner auf einen, faehrt eine Lichtsaeule aus ihm hoch und trifft alle ringsum. Ab Rang 5 und 9 ein Stern mehr; ab Rang 6 zuendet jeder Stern zweimal.'),
 (402,6):dict(title='Nachtkrallen',desc='Drei Schattenkrallen reissen dicht vor dem Helden durch die Gegner. Jeder Riss nimmt ihnen Leben und gibt dem Helden etwas davon. Ab Rang 5 und 9 reissen sie tiefer; ab Rang 6 reichen sie weiter.'),
 (401,1):dict(title='Eisblume',desc='Das Geschoss schlaegt am Ziel ein und waechst dort zu einer Eisblume. Sie bleibt sechs Sekunden stehen und bremst alle in ihrer Naehe. Laeuft ein Gegner hinein, zerspringt sie und friert die Gegner ringsum ein. Ab Rang 5 zwei, ab Rang 9 drei Blumen; ab Rang 6 zerspringt sie weiter.'),
 (401,2):dict(title='Donnerkeil',desc='Kein Flug: Ein einzelner Blitz faehrt sofort aus dem Himmel in den staerksten Gegner und betaeubt ihn. Ab Rang 5 trifft er doppelt, ab Rang 9 dreifach so hart; ab Rang 6 erwischt er auch, wer direkt daneben steht.'),
 (401,3):dict(title='Rammwind',desc='Ein Luftstoss packt den ersten Gegner und schleudert ihn nach hinten durch die Horde. Wen er dabei trifft, der nimmt Schaden und wird zur Seite gestossen. Ab Rang 5 zwei, ab Rang 9 drei Stoesse; ab Rang 6 fliegt der Gepackte weiter.'),
 (401,4):dict(title='Walzstein',desc='Eine Steinkugel rollt langsam geradeaus und walzt alles nieder, was im Weg steht. Am Ende bleibt sie vier Sekunden als Fels liegen und versperrt den Weg. Ab Rang 5 zwei, ab Rang 9 drei Kugeln; ab Rang 6 sind sie groesser.'),
 (401,5):dict(title='Pilgerlicht',desc='Das Licht fliegt zum Gegner, trifft ihn und kehrt als heilender Funke zum Helden zurueck. Ab Rang 5 zwei, ab Rang 9 drei Lichter; ab Rang 6 trifft der Funke auch auf dem Rueckweg.'),
 (401,6):dict(title='Seelenfresser',desc='Ein Schattenmaul frisst sich durch eine Reihe von Gegnern. Mit jedem Biss wird es groesser und staerker, und der Held bekommt etwas Leben. Ab Rang 5 zwei, ab Rang 9 drei Maeuler; ab Rang 6 wachsen sie weiter.'),
 (405,0):dict(title='Feuerrad',desc='Acht Flammenzungen schiessen aus dem Helden und drehen sich wie die Speichen eines Rades einmal um ihn. Jede Speiche trifft und entzuendet, wen sie ueberstreicht. Ab Rang 6 viel laenger.'),
 (405,2):dict(title='Blitzkaefig',desc='Ein Ring aus Blitzen faehrt vom Helden nach aussen und schiebt die Gegner vor sich her. Dann bleibt er drei Sekunden in festem Abstand stehen und wandert mit dem Helden. Wer ihn beruehrt, wird getroffen, betaeubt und zurueckgeworfen. Ab Rang 6 viel weiter.'),
 (405,3):dict(title='Karussell',desc='Ein Ring aus Wind packt die Gegner und traegt sie im Kreis um den Helden. Nach zwei Sekunden fliegen sie in alle Richtungen davon. Ab Rang 6 erfasst er etwa das halbe Bild.'),
 (405,4):dict(title='Dreibeben',desc='Drei Ringe brechen nacheinander auf, jeder weiter aussen und schwerer als der davor; der dritte laesst taumeln. Der Boden zeigt vorher, wo der naechste aufbricht. Ab Rang 6 viel weiter.'),
 (405,5):dict(title='Strahlenkranz',desc='Ein Lichtring markiert alles, was er ueberlaeuft. Dann fallen die Lichtschlaege reihum im Kreis, einer nach dem anderen. Ab Rang 6 erfasst er etwa das halbe Bild.'),
 (405,6):dict(title='Seelensog',desc='Der Ring nimmt jedem Gegner ein Stueck Leben. Als kleine Seelenlichter fliegt es zum Helden zurueck und heilt ihn. Ab Rang 6 erfasst er etwa das halbe Bild.'),
 (407,0):dict(title='Flaechenbrand',desc='Ein Feuer brennt am Ziel und entzuendet alle Gegner darin. Jeder Gegner, der darin stirbt, laesst ein neues, kleineres Feuer zurueck. Ab Rang 6 fast doppelt so gross.'),
 (407,1):dict(title='Winterkreis',desc='Der Frost wandert vom Rand eines Kreises nach innen und bremst, wen er erreicht. Wer am Ende noch im Kreis steht, wird schwer getroffen und eingefroren. Ab Rang 6 fast doppelt so gross.'),
 (407,2):dict(title='Spannungsfeld',desc='Der Boden steht unter Strom. Zwischen allen Gegnern im Feld springen Funken: je mehr darin stehen, desto mehr Schaden fuer jeden. Ab Rang 6 fast doppelt so gross.'),
 (407,3):dict(title='Windkaefig',desc='Eine Mauer aus kreisendem Wind umschliesst die Flaeche. Normale Gegner kommen weder heraus noch hinein, und wer die Mauer beruehrt, wird getroffen. Ab Rang 6 fast doppelt so gross.'),
 (407,4):dict(title='Treibsand',desc='Der Boden wird zu Treibsand: Gegner sinken ein und kommen kaum voran. Am Ende schliesst sich der Sand mit einem schweren Schlag. Ab Rang 6 fast doppelt so gross.'),
 (407,6):dict(title='Abgrund',desc='Ein Loch im Boden schadet allen darin und verschlingt schwache normale Gegner. Mit jedem, den es schluckt, wird es groesser. Ab Rang 6 fast doppelt so gross.'),
 (410,0):dict(title='Lavakroete',desc='Eine Kroete aus Lava hockt bei dir und spuckt im hohen Bogen Lavapfuetzen in die dichteste Gruppe. Jede Pfuetze brennt eine Weile weiter. Ab Rang 6 erscheinen zwei.'),
 (410,1):dict(title='Winterwoelfe',desc='Drei Woelfe aus Frost hetzen gemeinsam einen Gegner, den staerksten zuerst. Sie verbeissen sich in ihm und halten ihn fest, bis er einfriert. Ab Rang 6 jagen zwei Rudel.'),
 (410,2):dict(title='Donnerluchs',desc='Ein Luchs aus Blitz springt in Zacken von Gegner zu Gegner. Jeder Sprung ist ein Blitzschlag, und er trifft nie zweimal hintereinander denselben. Ab Rang 6 erscheinen zwei.'),
 (410,3):dict(title='Sturmfalke',desc='Ein Falke kreist hoch ueber dir. Dann stoesst er auf den staerksten Gegner herab, reisst ihn in die Luft und laesst ihn fallen. Ab Rang 6 kreisen zwei.'),
 (410,4):dict(title='Sandwurm',desc='Ein Wurm bricht unter der dichtesten Gruppe aus dem Boden. Der Ausbruch trifft alle ringsum schwer und wirft sie zurueck; einen schwachen normalen Gegner verschlingt er dabei. Dann taucht er ab und bricht woanders hervor. Ab Rang 6 graben zwei.'),
 (410,5):dict(title='Lichtkranich',desc='Ein Kranich aus Licht tanzt neben dir. Sein Tanz heilt dich, solange du in seinem Kreis stehst, und seine Federn fliegen zu den Gegnern und markieren sie. Ab Rang 6 tanzen zwei.'),
 (410,6):dict(title='Nachtraben',desc='Ein Schwarm Raben jagt die Gegner, verflucht sie und nimmt ihnen Leben. Jeder verflucht Getoetete wird selbst ein Rabe mehr im Schwarm. Ab Rang 6 fliegen zwei Schwaerme.'),
}
def own_id(form,el):return (600 if form<500 else 700)+(form-(401 if form<500 else 501))*10+el
# Pure values that move to talents and equipment (Progression & Builds, decided with the plan 09.12.2026): no longer offered.
VALUE_PASSIVES=(301,309,312)

# Balancing of the active abilities (user 15.12.2026, monsters stay as they are: "die brauchen viel weniger Cooldown,
# dass die oefter dran sind ... sonst schafft man es gar nicht, dass die Elemente miteinander reagieren ... Wenn die auf
# 9 sind, dann muessen die alle jeweils so fast einen halben Bildschirm treffen ... Kettenblitz muss weitergehen, die
# Lawinen, Feuer, das muss alles weiterrollen, vor allem Faecher ... Sachen, wo nur One-Time-Use sind ... muessen viel
# mehr Schaden machen"). Factors on the values above, per form (its own abilities follow it) or per older Fassung:
# cd cooldown (most about half, so the three places come round all the time and two elements meet within the 4 s of a
# state), dmg damage (one-time hits x1.5, lasting areas x1), r radius and its growth, area the step at rank 6, reach
# target_range (how far shots, fans and lances fly), frange the range step at rank 6, chain_r the jump distance,
# chain_n more jumps from rank 1, fchain more jumps at rank 6. Target: about 270-320 px radius at rank 9 (287 px cover
# half the 960 x 540 view). boss = cd/dmg: a boss takes the damage per second of before (spell_boss_factor), so the boss
# fights stay as they are. First values, untested.
TUNE={
 401:dict(cd=.5,dmg=1.5,reach=1.25),                              # Geschoss: 600 px
 402:dict(cd=.5,dmg=1.5,reach=1.6),                               # Faecher: 480 px
 403:dict(cd=.5,dmg=1.5,r=1.75,area=1.25,frange=1.6/1.3),         # Strahl: 35 px wide and 670 px long at rank 9
 404:dict(cd=.5,dmg=1.5,chain_r=220/170,chain_n=1,fchain=4,frange=1.8/1.6), # Kette: 5 jumps, 19 at rank 9, up to 450 px each
 405:dict(cd=.5,dmg=1.5,r=150/140),                               # Nova: 304 px at rank 9
 406:dict(cd=.44,dmg=1.5,r=1.5,area=1.6/1.3,reach=420/360),       # Regen: 3.5 s, 122 px per strike at rank 9
 407:dict(cd=.5,dmg=1,r=110/80,area=2.1/1.8),                     # Flaeche: 3.5 s for 3 s, 281 px at rank 9
 408:dict(cd=.44,dmg=1,r=100/70,area=2.2/2.0),                    # Wirbel: 3.5 s for 3 s, 273 px at rank 9
 409:dict(cd=.5,dmg=1.5,area=2.0/1.6),                            # Welle: the front runs 648 px at rank 9
 410:dict(cd=.75,dmg=1,r=1.2,area=1.3),                           # Beschwoerung: 6 s for 8 s, reaches 385 px at rank 9
 101:dict(cd=.5,dmg=1.5,reach=1.25),                              # Feuerball
 103:dict(cd=.5,dmg=1.5,chain_r=230/190,chain_n=2),               # Kettenblitz: 8 jumps from rank 1
 104:dict(cd=.5,dmg=1.5),                                         # Frostnova: 315 px at rank 9 already
 113:dict(cd=.44,dmg=1.5,area=1.6/1.4),                           # Sternenfall
 114:dict(cd=.45,dmg=1),                                          # Gravitationsbrunnen: 354 px at rank 9 already
 118:dict(cd=.44,dmg=1.3),                                        # Sonnenurteil: 16 s -> 7 s
 119:dict(cd=1,dmg=1),                                            # Klingenwirbel: 1 s already
 123:dict(cd=.5,dmg=1.5,reach=520/420),                           # Frostlanze
}
def tune(out):
 for d in out:
  t=TUNE.get(d['id']) or TUNE.get(d.get('form'))
  if d.get('type')!=1 or not t:continue
  if 'final' in d:d['final']=dict(d['final']) # own abilities share the dicts of their form
  d['scaling']=dict(d['scaling']);d['scaling']['power']=round(d['scaling']['power']*t.get('dmg',1),3) # the whole damage, power share too
  d['cooldown']=round(d['cooldown']*t.get('cd',1));d['base_damage']=round(d['base_damage']*t.get('dmg',1))
  if 'r' in t:d['explosion_radius']=round(d['explosion_radius']*t['r']);d['radius_per_level']=round(d['radius_per_level']*t['r'])
  if 'reach' in t:d['target_range']=round(d['target_range']*t['reach'])
  if 'chain_r' in t:d['chain_range']=round(d['chain_range']*t['chain_r'])
  d['chain_base']+=t.get('chain_n',0)
  if 'final' in d:
   d['final']['chain']+=t.get('fchain',0)
   for k,f in (('area','area'),('range','frange')):d['final'][k]=round(d['final'][k]*t.get(f,1),3)
  d['boss']=round(t.get('cd',1)/t.get('dmg',1),3)

# Short cooldowns for a fast game with three places (user 16.12.2026: "Drauf achten, dass alles einen kurzen Cooldown hat
# fuer schnelles Spiel trotz 3 Faehigkeiten"): seconds at rank 1 per form or Fassung, never longer than before. A cast
# loses as much damage as its cooldown shrinks, so the damage per second stays and bosses take what they took; the bot
# bench then sets the damage (BENCH). Creatures (Beschwoerung) stay longer than their cooldown and act every 1-2 s.
CD_SECONDS={404:1.5,409:1.5,405:2,104:2,406:2.5,113:2.5,407:3,118:3,408:3,114:3}
# Damage of every active ability after the bot bench (user 16.12.2026: all about equally strong, weak ones raised to the
# strongest, control and healing paid for with damage): QA/tools/run_spell_bench.py measures, analyze_spell_bench.py
# writes tests/tools/spell_balance.json. dmg scales the damage of a cast at every rank (base and power share), r9 the
# damage from rank 6 on (hi_k, spell_hi_k; independent of the choice of rank 6). Bosses take per second what they took before
# (user: bosses stay as they are): boss is divided by dmg, and spell_boss_factor divides hi_k out.
BENCH_FILE=Path(__file__).resolve().parent/'spell_balance.json'
def bench(out):
 B=json.loads(BENCH_FILE.read_text(encoding='utf-8')) if BENCH_FILE.exists() else {}
 for d in out:
  if d.get('type')==2 and str(d['id']) in B.get('pv',{}):d['pv_k']=B['pv'][str(d['id'])] # passives: their damage values (fm_pv_k, pv3_k)
  if d.get('type')!=1:continue
  s=CD_SECONDS.get(d['id']) or CD_SECONDS.get(d.get('form'))
  c=min(1,s*60/d['cooldown']) if s else 1
  k=B.get('dmg',{}).get(str(d['id']),1);k9=B.get('r9',{}).get(str(d['id']),1)
  if c==1 and k==1 and k9==1:continue
  d['scaling']=dict(d['scaling'])
  d['cooldown']=max(18,round(d['cooldown']*c))
  d['base_damage']=max(1,round(d['base_damage']*c*k));d['scaling']['power']=round(d['scaling']['power']*c*k,3)
  if k9!=1:d['hi_k']=round(k9,3)
  d['boss']=round(d.get('boss',1)/k,3)

def catalog():
 out=[]
 for sid,name,mechanic,element,damage,cooldown,radius,desc in ACTIVE:
  d=dict(id=sid,name=name,type=1,max_level=9,implemented=True,mechanic=mechanic,element=element,desc=desc,
   base_damage=damage,scaling=dict(power=.5 if sid==104 else (1.25 if sid==101 else 1),level=.16),
   cooldown=cooldown,cooldown_per_level=.012,projectile_speed=11,projectile_lifetime=60,projectile_count=1,
   explosion_radius=radius,radius_per_level=4 if radius else 0,target_range=480,
   duration=3,base_count=3,count_every=4,icon_sprite_name=f'icon_v2_{sid}',cue=f'skill_{sid}')
  d.update(ignite_dps=1,ignite_per_level=.2 if sid>=107 else 0,ignite_time=60,slow_factor=.4 if sid==104 else .5,slow_time=90 if sid==104 else 60,slow_per_level=5 if sid>=107 else 0,shock_time=35 if sid>=107 else 24,chain_base=3,chain_range=160)
  if sid==103:d['target_range']=450
  if sid==114:d['duration']=3.5
  d['pool']=True;d['title']=name
  o=dict(POOL_ACTIVE[sid]);d['scaling']['power']=o.pop('power')
  d.update(o)
  out.append(d)
 for sid,name,mechanic,icon,desc in PASSIVE_V3:
  out.append(dict(id=sid,name=name,title=name,type=2,max_level=9,implemented=True,pool=True,bonus_per_level=1,desc=desc,mechanic=mechanic,element=0,
    icon_sprite_name=icon))
 for d in out:
  d['pool']=False if (d['id'] in FASSUNG or d['id'] in VALUE_PASSIVES) else d['pool']
  if d['id'] in FASSUNG:d['form'],d['form_el']=FASSUNG[d['id']]
 for fid,key,title,damage,cooldown,radius,pw,extra,desc in FORMS_ACTIVE:
  d=dict(id=fid,name=title,title=title,type=1,max_level=9,implemented=True,pool=True,mechanic='form_'+key,form_key=key,element=0,desc=desc,
   base_damage=damage,scaling=dict(power=pw,level=.16),cooldown=cooldown,cooldown_per_level=.012,projectile_speed=9,projectile_lifetime=60,
   projectile_count=1,explosion_radius=radius,radius_per_level=round(radius*.03) if radius else 0,target_range=480,duration=3,base_count=1,
   count_every=4,chain_base=3,chain_range=160,icon_sprite_name='icon_form_'+key,cue='skill_101')
  d.update(extra);d['fassung']=[next((a for a,(f,e) in FASSUNG.items() if f==fid and e==el),-1) for el in range(7)]
  out.append(d)
 for fid,key,title,desc in FORMS_PASSIVE:
  out.append(dict(id=fid,name=title,title=title,type=2,max_level=9,implemented=True,pool=True,bonus_per_level=1,desc=desc,mechanic='form_'+key,
   form_key=key,element=0,icon_sprite_name='icon_form_'+key,fassung=[next((a for a,(f,e) in FASSUNG.items() if f==fid and e==el),-1) for el in range(7)]))
 forms={d['id']:d for d in out if 'form_key' in d}
 for (fid,el),o in OWN.items():
  assert forms[fid]['fassung'][el]==-1,(fid,el)
  d=dict(forms[fid]);d.update(o);d.update(id=own_id(fid,el),name=o['title'],pool=False,form=fid,form_el=el,own=True,icon_frame=el+1);d.pop('fassung')
  out.append(d);forms[fid]['fassung'][el]=d['id']
 for fid,o in OWN_FORM.items():forms[fid].update(o)
 tune(out);bench(out)
 assert len({d['name'] for d in out})==len(out) and len({d['id'] for d in out})==len(out)
 return out

def main():
 data=catalog();folder=AP.SPELL_V2;folder.mkdir(exist_ok=True)
 (folder/'catalog.json').write_text(json.dumps(data,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
 code='/// Generated from tests/tools/build_spell_v2_catalog.py. Execution and UI share this data.\nfunction spell_catalog() {\n static data='+json.dumps(data,ensure_ascii=False,separators=(',',':'))+';\n return data;\n}\n'
 target=ROOT/'scripts/spell_v2_catalog';target.mkdir(exist_ok=True);(target/'spell_v2_catalog.gml').write_text(code,encoding='utf-8')
 print('Emitted',len(data),'definitions:',sum(1 for d in data if d['pool'] and d['type']==1),'active and',sum(1 for d in data if d['pool'] and d['type']==2),'passive in the pool')

if __name__=='__main__':main()
