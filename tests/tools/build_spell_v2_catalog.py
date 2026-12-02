"""Single editable ability design source; emits the runtime catalog and reviewable JSON."""
from pathlib import Path
import json
ROOT=Path(__file__).resolve().parents[2]
import sys as _sys_ap; _sys_ap.path.insert(0, str(ROOT / 'tests' / 'tools' / 'assets')); import art_paths as AP  # noqa: E402
ACTIVE=[
 (101,'Fireball','projectile',1,18,105,64,'Explodiert am Projektilkopf und entzuendet Gegner im Radius.'),
 (102,'Iceball','projectile',2,15,96,0,'Ein schneller Eissplitter verletzt und verlangsamt sein Ziel.'),
 (103,'Lightning','chain',3,18,126,0,'Ein Einschlag verzweigt sich durch mehrere verschiedene Gegner.'),
 (104,'Frost Nova','nova',2,12,240,130,'Ein Frostkreis verletzt und verlangsamt Gegner um den Helden.'),
 (105,'Arcane Barrage','projectile',4,10,144,0,'Ein Faecher aus arkanen Geschossen mit eigenstaendigen Treffern.'),
 (106,'Healing Pulse','heal',6,18,480,62,'Ein gruener Impuls stellt tatsaechlich fehlende Lebenspunkte wieder her.'),
 (107,'Ember Field','field',1,8,300,100,'Eine brennende Bodenrune pulsiert drei Sekunden lang gegen Gegner in ihrem Bereich.'),
 (108,'Piercing Lance','lance',4,25,210,22,'Eine gerade magische Lanze durchdringt alle Gegner entlang ihrer Flugbahn.'),
 (109,'Orbit Blades','orbit',0,10,360,95,'Drei Klingen kreisen drei Sekunden um den Helden. Jedes Ziel hat eine Trefferschranke.'),
 (110,'Stone Spikes','spikes',5,22,285,62,'Drei angekuendigte Steinspitzen brechen nacheinander entlang der Zielrichtung hervor.'),
 (111,'Wisp Sentinel','summon',6,12,420,265,'Ein beschworener Lichtgeist begleitet den Helden und beschiesst nahe Gegner.'),
 (112,'Thunder Seal','seal',3,48,390,125,'Eine elektrische Rune laedt sich auf und entlaedt sich nach einer Sekunde.'),
 (113,'Starfall','meteor',1,32,450,80,'Drei zeitversetzte Sternsplitter schlagen auf erfasste Gegnerpositionen ein.'),
 (114,'Gravity Well','gravity',4,5,420,145,'Ein Wirbel zieht normale Gegner an und verursacht periodischen Schaden. Bosse widerstehen dem Zug.'),
 (115,'Ice Prison','prison',2,16,360,150,'Ein Frostgefaengnis haelt normale Gegner kurz fest und verlangsamt alle Getroffenen.'),
 (116,'Returning Glaive','glaive',0,20,270,24,'Eine Klinge trifft beim Hinflug und nochmals auf dem Rueckweg zur aktuellen Heldenposition.'),
 (117,'Prismatic Seed','seed',4,18,300,105,'Ein reisender Kern zerbricht am Ziel und verteilt zielsuchende Energiesplitter.'),
 (118,'Solar Verdict','verdict',7,84,780,230,'Ein langsam aufladender Sonnenstrahl entfesselt eine besonders starke Flaechenexplosion.'),
 # new abilities of 02.12.2026 (scripts/abilities_v3); elements: 0 is used where the base hit must not slow or burn by itself
 (119,'Blade Whirl','whirl',0,16,60,0,'Klingenwirbel.'),
 (120,'Quake Step','quake',5,38,90,0,'Bebenschritt.'),
 (121,'Soul Harvest','souls',4,120,60,0,'Seelenernte.'),
 (122,'Ember Trail','trail',1,6,60,0,'Glutspur.'),
 (123,'Frost Lance','flance',0,70,150,0,'Frostlanze.'),
 (124,'Storm Totem','totem',3,26,480,0,'Sturmtotem.'),
]
PASSIVE=[
 (201,'Orbit Shield',.1,'Kreisschild mit eigenem Trefferschaden. Schadensreduktion bis 60%; Orbit-Schaden steigt auf jeder Stufe.'),
 (202,'Power Up',2,'Additive Power fuer Klassenwaffe, direkte Zauber und Heilung. Kein erfundener eigener Schaden.'),
 (203,'Fleet Footed',.12,'Erhoeht das Bodentempo und die gerichtete Sprungbewegung additiv um 0.12 pro Stufe.'),
 (204,'Quick Hands',.05,'Erhoeht ausschliesslich die Angriffsgeschwindigkeit der Klassenwaffe um 5% pro Stufe.'),
 (205,'Vitality',12,'Erhoeht das Lebensmaximum um 12 pro Stufe und heilt genau den neu hinzugekommenen Betrag.'),
 (206,'Split Runes',1,'Fireball, Iceball und Barrage: Zusatzgeschoss auf Stufe 1/4/7. Ein Punkt Projektilschaden je Stufe gilt auch fuer die Klassenwaffen, deren feste Kombofolge erhalten bleibt.'),
 (207,'Keen Focus',.02,'Direkte Angriffe erhalten 2 Prozentpunkte kritische Trefferchance je Stufe. Kritische Treffer verursachen 160% Schaden.'),
 (208,'Swift Sigils',.055,'Fliegende Projektile bewegen sich 5.5% schneller je Stufe; ihre vorgesehene Reichweite bleibt gleich.'),
 (209,'Wide Glyphs',.035,'Erweitert Flaechenradien und Schwertreichweite um 3.5% je Stufe. Sichtbare Effekte und Trefferzone skalieren gemeinsam.'),
 (210,'Deep Rhythm',.035,'Reduziert aktive Zauber-Cooldowns um 3.5% der Basis je Stufe. Klassenwaffe bleibt davon unabhaengig.'),
 (211,'Ember Oath',.045,'Verstaerkt direkten Feuerschaden und Brennen um 4.5% je Stufe.'),
 (212,'Storm Conductor',.045,'Verstaerkt Blitzschaden um 4.5% je Stufe; Kettenblitz erhaelt auf Stufe 5 und 9 einen weiteren Sprung.'),
 (213,'Winter Heart',.045,'Verstaerkt Eisschaden um 4.5% je Stufe und verlaengert Kaeltewirkungen um 4% je Stufe.'),
 (214,'Iron Ward',.6,'Verringert einen eingehenden Treffer vor dem Kreisschild um 0.6 Schaden je Stufe, mindestens ein Punkt bleibt.'),
 (215,'Renewal',.12,'Heilt pro Sekunde 0.12 Lebenspunkte je Stufe, nur tatsaechlich fehlendes Leben wird erfasst.'),
 (216,'Scavenger',12,'Vergroessert den normalen Muenz-Sammelradius um 12 Pixel je Stufe. Aktiviert keine Magnet-Orbs aus der Ferne.'),
 (217,'Lingering Hex',.08,'Verlaengert Brennen, Schock und Verlangsamung um 8% je Stufe. Boss-Festhalten bleibt ausgeschlossen.'),
 (218,'Resonant Core',.025,'Direkte Treffer verursachen 2.5% mehr Schaden je Stufe gegen bereits brennende, geschockte oder verlangsamte Ziele.'),
]

# Alternatives mean at least one equipped active; all can express combined prerequisites later.
PASSIVE_REQUIREMENTS={
 206:dict(any=[101,102,105],all=[]),
 211:dict(any=[101,107,113],all=[]),
 212:dict(any=[103,112],all=[]),
 213:dict(any=[102,104,115],all=[]),
 217:dict(any=[101,102,103,104,107,112,113,115],all=[]),
 218:dict(any=[101,102,103,104,107,112,113,115],all=[]),
}

# Pool since 28.11.2026 (user decisions): six active abilities (three slots, cast by key) and six new passive abilities
# (three slots) are offered. Everything else stays in the catalog with pool=False: switched off, not deleted.
# Active values: longer cooldowns with more effect per cast (a key press should matter) and roughly the damage of the
# former six automatic slots carried by three (docs/_archive/berichte/QA_V3_SIMULATION_REPORT.md as the starting point). New, untested values.
# `final`: the big step every active ability takes at rank 6 at once (user order 01.12.2026, replaces the growth over
# ranks 7-9 of 29.11.: "jede Attacke ab Stufe 6 nochmal einen deutlichen Upgrade", half to nearly the whole screen;
# rank 9 is the Haki stage). area / range / damage are factors, chain and hits are added counts, pierce lets the fireball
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
  desc='Drei Windklingen kreisen staendig um den Helden. Jeder Kombo-Abschluss schleudert sie kurz nach aussen.'),
 120:dict(icon_sprite_name='icon_v2_110',title='Bebenschritt',base_damage=38,cooldown=90,power=1.6,
  desc='Nach einer Ausweichrolle bricht der Boden auf der Rollstrecke auf; normale Gegner darauf taumeln. Hoechstens alle 1,5 s.'),
 121:dict(icon_sprite_name='icon_v2_117',title='Seelenernte',base_damage=120,cooldown=60,power=3.0,
  desc='Getoetete Gegner geben Seelen. Bei zwoelf fliegt ein Seelenschwarm auf das staerkste Ziel, Eliten und Bosse zuerst.'),
 122:dict(icon_sprite_name='icon_v2_107',title='Glutspur',base_damage=6,cooldown=60,power=.45,
  desc='Solange du laeufst, brennt der Boden hinter dir zwei Sekunden lang.'),
 123:dict(icon_sprite_name='icon_v2_108',title='Frostlanze',base_damage=70,cooldown=150,power=2.6,target_range=420,
  desc='Eine Eislanze durchbohrt alles in einer Linie zum staerksten Gegner. Verlangsamte und gefrorene Gegner nehmen doppelten Schaden.'),
 124:dict(icon_sprite_name='icon_v2_112',title='Sturmtotem',base_damage=26,cooldown=480,power=1.2,
  desc='Setzt einen Donnerpfahl an deine Stelle, der acht Sekunden lang nahe Gegner trifft.'),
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
 (309,'Kriegeratem','war_breath','icon_v2_205','Jeder Kombo-Abschluss heilt dich je getroffenem Gegner in der Naehe.'),
 (310,'Bollwerk','bulwark','icon_v2_214','Stehst du kurz still, nimmst du weniger Schaden, bis du dich bewegst.'),
 (311,'Moosgolem','companion_golem','icon_v2_110','Ein Golem aus Moos und Stein zieht nahe normale Gegner auf sich. Faellt er, steht er nach zwoelf Sekunden wieder auf.'),
 (312,'Notwehr','last_stand','icon_v2_218','Bei wenig Leben laeufst du schneller und deine Abklingzeiten laufen doppelt so schnell.'),
]

def catalog():
 out=[]
 for sid,name,mechanic,element,damage,cooldown,radius,desc in ACTIVE:
  d=dict(id=sid,name=name,type=1,max_level=9,implemented=True,mechanic=mechanic,element=element,desc=desc,
   base_damage=damage,scaling=dict(power=.5 if sid in (104,106) else (1.25 if sid==101 else 1),level=.16),
   cooldown=cooldown,cooldown_per_level=.012,projectile_speed=11,projectile_lifetime=60,projectile_count=3 if sid==105 else 1,
   explosion_radius=radius,radius_per_level=4 if radius else 0,target_range=650 if sid==108 else (380 if sid==116 else 480),
   duration=3,base_count=3,count_every=4,icon_sprite_name=f'icon_v2_{sid}',cue=f'skill_{sid}')
  d.update(ignite_dps=1,ignite_per_level=.2 if sid>=107 else 0,ignite_time=60,slow_factor=.4 if sid==104 else (.45 if sid==115 else .5),slow_time=90 if sid==104 else 60,slow_per_level=5 if sid>=107 else 0,shock_time=35 if sid>=107 else 24,chain_base=3,chain_range=160,
           shield_damage=2,shield_radius=50,shield_speed=4,shield_hit_interval=30)
  if sid==103:d['target_range']=450
  if sid==111:d['duration']=5
  if sid==114:d['duration']=3.5
  if sid==115:d['duration']=1.8
  if sid==116:d['duration']=1.1
  if sid==102:d.update(projectile_speed=10,projectile_lifetime=65)
  if sid==105:d.update(projectile_speed=13,projectile_lifetime=45)
  d['pool']=sid in POOL_ACTIVE;d['title']=name
  if sid in POOL_ACTIVE:
   o=dict(POOL_ACTIVE[sid]);d['scaling']['power']=o.pop('power')
   d.update(o)
  out.append(d)
 for sid,name,bonus,desc in PASSIVE:
  out.append(dict(id=sid,name=name,type=2,max_level=9,implemented=True,bonus_per_level=bonus,desc=desc,mechanic='passive',element=0,
    icon_sprite_name=f'icon_v2_{sid}',add_power=bonus if sid==202 else 0,add_move_speed=bonus if sid==203 else 0,
    shield_radius=50,shield_damage=2,shield_damage_per_level=1,shield_speed=4,shield_hit_interval=30,max_reduction=.6,
    projectile_interval=3,crit_multiplier=1.6,min_cooldown_factor=.6,base_radius=96,status_duration_per_level=.04,
    requirements_any=PASSIVE_REQUIREMENTS.get(sid,{}).get('any',[]),requirements_all=PASSIVE_REQUIREMENTS.get(sid,{}).get('all',[]),pool=False,title=name))
 for sid,name,mechanic,icon,desc in PASSIVE_V3:
  out.append(dict(id=sid,name=name,title=name,type=2,max_level=9,implemented=True,pool=True,bonus_per_level=1,desc=desc,mechanic=mechanic,element=0,
    icon_sprite_name=icon,add_power=0,add_move_speed=0,
    shield_radius=50,shield_damage=2,shield_damage_per_level=1,shield_speed=4,shield_hit_interval=30,max_reduction=.6,
    projectile_interval=3,crit_multiplier=1.6,min_cooldown_factor=.6,base_radius=96,status_duration_per_level=.04,
    requirements_any=[],requirements_all=[]))
 return out

def main():
 data=catalog();folder=AP.SPELL_V2;folder.mkdir(exist_ok=True)
 (folder/'catalog.json').write_text(json.dumps(data,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
 code='/// Generated from tests/tools/build_spell_v2_catalog.py. Execution and UI share this data.\nfunction spell_catalog() {\n static data='+json.dumps(data,ensure_ascii=False,separators=(',',':'))+';\n return data;\n}\n'
 target=ROOT/'scripts/spell_v2_catalog';target.mkdir(exist_ok=True);(target/'spell_v2_catalog.gml').write_text(code,encoding='utf-8')
 print('Emitted',len(data),'definitions:',sum(1 for d in data if d['pool'] and d['type']==1),'active and',sum(1 for d in data if d['pool'] and d['type']==2),'passive in the pool')

if __name__=='__main__':main()
