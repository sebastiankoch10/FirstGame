"""Blender workbench for the approved forest kit. Existing style parts are read-only."""

import json
import math
from pathlib import Path
from random import Random
import sys

import bpy

sys.path.insert(0,str(Path(__file__).parent))
import build_stilprobe_wald as forest


ROOT=Path(__file__).resolve().parents[1]
kit=forest.kit
RNG=Random(102606)
STONE,WALK,WOOD="ruinenstein","pflaster","rinde"


def install_materials():
    for key in ("waldboden_erde","waldboden_moos","waldboden_laub","weg_platten","bosslichtung_boden",
                "rinde","laub_eiche","laub_ahorn","laub_urbaum","laub_kiefer",
                "ruinenstein","pflaster","bronze","schalenbronze","glut","pilzsaum","pilzstiel","pilzhaut"):
        forest.use_material(key,emission={"glut":.8,"pilzsaum":.86}.get(key,0))
    for key in ("eiche","ahorn","urbaum","kiefer","strauch","blumen","farn","busch"):
        forest.use_material(key+"_blatt",True)
    forest.use_material("laub_decal",True)
    for key in ("moos","wurzeln","erde","pfuetze","pilzring"):
        forest.use_material("decal_"+key,True)


def end(key,block=True,wind=False,note=""):
    forest.finish(key,blockiert=block,schwingt=wind,note=note)


def stone(key,parts):
    kit.start_part()
    for name,(x,y,z),(sx,sy,sz) in parts:
        forest.lump(name,(x,y,z),(sx,sy,sz),STONE)
    end(key)


def pine(key,height,spread,diagonal):
    kit.start_part()
    kit.tube("Kiefernhauptstamm",[(0,0,.2),(-.13,0,1.3),(-.11,.05,height*.64),(diagonal,.1,height*.89)],
             [.42,.31,.16,.032],WOOD,n=9)
    for index in range(6):
        a=index*math.tau/6
        x,y=math.cos(a),math.sin(a)
        kit.tube("Wurzel",[(0,0,.52),(.54*x,.55*y,.18),(x,y,.039)],[.18,.13,.017],WOOD)
        kit.tube("Dünne Astgabel",[(0,0,1.4+index*.4),(.77*x,.76*y,1.6+index*.4),
                                  (1.13*x,1.1*y,1.82+index*.39)],[.14,.073,.02],WOOD)
    end(key+"_stamm")
    kit.start_part()
    for k in range(4):
        rad=spread*(1-k*.19)
        for i in range(5):
            theta=i*math.tau/5+k*.51
            x,y=math.cos(theta)*rad*.53,math.sin(theta)*rad*.53
            z=.43+k*height*.161
            forest.lump("Geschlossene Kiefernetage",(x+diagonal*k*.22,y,z),
                        (rad*.68,rad*.62,.35+k*.02),"laub_kiefer")
            forest.card("Harter Kiefernumriss",(x,y-.21,z+.12),rad*1.35,.72,
                        i*.75,"kiefer_blatt",.91)
    end(key+"_krone",False,True,"Separater Ursprung, Standardposition z=1,75 m.")


def trees():
    for name,base,h,twist,ivy in (
        ("eiche_b","eiche",1.14,-.91,False),("eiche_c","eiche",.94,.69,False),
        ("ahorn_b","ahorn",1.08,-1.23,False),("urbaum_b","urbaum",1.07,1.45,True),
        ("urbaum_riese","urbaum",2.32,1.62,True),
    ):
        kit.MATERIALS["laub_"+name]=kit.MATERIALS["laub_"+base]
        kit.MATERIALS[name+"_blatt"]=kit.MATERIALS[base+"_blatt"]
        forest.tree(name,h,twist,ivy)
    pine("kiefer_a",4.86,1.93,.34)
    pine("kiefer_b",5.23,2.1,-.60)


def decal(key,width,depth,mat,angle=0):
    kit.start_part()
    n=5
    c,s=math.cos(angle),math.sin(angle)
    vertices=[]
    for j in range(n+1):
        for i in range(n+1):
            x,y=width*(i/n-.5),depth*(j/n-.5)
            vertices.append((c*x-s*y,s*x+c*y,0))
    faces=[(j,j+1,j+n+2,j+n+1) for k in range(n) for j in range(k*(n+1),k*(n+1)+n)]
    ob=kit.mesh_obj("Flacher Bodenaufleger",vertices,faces,mat)
    for item in ob.data.loops:
        i=item.vertex_index
        ob.data.uv_layers.active.data[item.index].uv=((i%(n+1))/n,(i//(n+1))/n)
    end(key,False,note="Z=0. Beim Einbau ein kleiner polygon-offset über dem Boden.")


def roots(key,length,height,bend,thin=False):
    kit.start_part()
    n=6 if thin else 8
    for i in range(4 if thin else 6):
        stride=(i-2)*.13
        points=[]
        for j in range(7):
            t=j/6
            x=(-.5+t)*length
            y=stride+math.sin(t*math.tau+i*.63)*(.13+bend*.28)
            z=(.04+math.sin(t*math.pi)**2*height*(.73+.06*i))
            points.append((x,y,z))
        radii=[(.12+.021*i)*(.18+.82*math.sin(math.pi*j/6)) for j in range(7)]
        kit.tube("Gewundener Wurzelstrang",points,radii,WOOD,n=n)
    if thin:
        vertices=[v for ob in kit.CURRENT for v in ob.data.vertices]
        low=min(v.co.z for v in vertices);span=max(v.co.z for v in vertices)-low
        for v in vertices:
            v.co.z=(v.co.z-low)*.11/span
    end(key,not thin,note="Niedrige Einfassung für Bosslichtung oder Wurzelinsel.")


def wood():
    roots("wurzelrand_niedrig",3.9,.63,.36)
    roots("wurzelrand_hoch",3.9,1.30,.72)
    roots("wurzelteppich",3.8,.042,.32,True)
    kit.start_part()
    kit.tube("Gestuerzter gewundener Stamm",[(-2.2,-.12,.47),(-1.3,-.17,.54),(-.4,.03,.62),
                                             (.8,.10,.55),(2.28,.25,.48)],[.41,.57,.53,.42,.26],WOOD,n=11)
    for k in range(6):
        x=-1.9+k*.66;sign=(-1)**k
        kit.tube("Gebrochener Zweig",[(x,0,.49),(x+.36,.49*sign,.80),(x+.48,.87*sign,.88)],
                 [.13,.076,.02],WOOD,n=6)
    end("stamm_umgestuerzt")
    kit.start_part()
    for i in range(3):
        pts=[(math.cos(a)*2.65,.3*math.sin(i+3*a)+.24*(i-1),.08+math.sin(a)*(2.86+i*.15))
             for a in [math.pi*j/11 for j in range(12)]]
        kit.tube("Bogen nach einem Wurzelwuchs",pts,[.16+.04*math.sin(j*.7+i) for j in range(12)],WOOD,n=9)
    end("wurzelbogen",False,note="Natürlicher Bogen. Fußbereiche getrennt behandeln; lichte Durchfahrt ca. 5 m.")
    for alt in (0,1):
        kit.start_part()
        for i in range(15+4*alt):
            x=RNG.uniform(-1.43,1.43);y=RNG.uniform(-.42,.42)
            height=RNG.uniform(.77,1.91)
            kit.tube("Dornenhauptstiel",[(x,y,.09),(x+.23,y-.19,height*.6),(x-.18,y+.09,height)],
                     [.11,.082,.021],WOOD,n=5)
            for z in (.40,.74):
                side=(-1)**i
                kit.tube("Dorn",[(x,y,height*z),(x+side*.17,y+.09,height*z+.15),
                                  (x+side*.34,y+.04,height*z+.04)],[.052,.036,.009],WOOD,n=4)
        end("dornendickicht_"+("a","b")[alt],note="Bauteil für geschlossene Zugänge ab Minute 25.")


def closure(key,height,twist):
    kit.start_part()
    for band in range(3):
        points=[]
        for i in range(12):
            t=i/11
            x=(t-.5)*5.8
            y=.16*(band-1)+.22*math.sin(math.tau*t+twist+band)
            z=.18+height*(.18+.16*band+.11*math.sin(t*math.tau*1.35+band*2))
            points.append((x,y,z))
        kit.tube("Quer verflochtene Wurzel",points,[.14]*12,WOOD,n=6)
    for i in range(16):
        x=-2.72+i*.36
        y=(-1)**i*.19
        top=height*(.62+.35*math.sin(i*1.6+twist)**2)
        tip=(-1)**(i//2)*.24
        kit.tube("Aufrechter Dornentrieb",[(x,y,.11),(x-tip*.47,y+.15,top*.59),(x+tip,y-.20,top)],
                 [.13,.09,.015],WOOD,n=5)
        kit.tube("Seitendorn",[(x,y,top*.38),(x-tip*.75,y-.14,top*.55),(x-tip*1.55,y-.22,top*.63)],
                 [.062,.032,.006],STONE,n=4)
    vertices=[v for ob in kit.CURRENT for v in ob.data.vertices]
    lower=[min(v.co[axis] for v in vertices) for axis in range(3)]
    span=[max(v.co[axis] for v in vertices)-lower[axis] for axis in range(3)]
    for v in vertices:
        v.co.x=6*((v.co.x-lower[0])/span[0]-.5)
        v.co.y=1.28*((v.co.y-lower[1])/span[1]-.5)
        v.co.z=height*(v.co.z-lower[2])/span[2]
    end(key,note="Laufzeitverschluss für einen 6 m breiten Zugang, Ursprung mittig am Boden, Breite entlang X.")


def column(key,height,broken):
    kit.start_part()
    kit.block("Sockel",(0,0,.13),(1.2,1.06,.26),STONE,wear=.056)
    kit.ring("Profilring",.27,.49,.11,STONE,n=16)
    top=height-.11 if broken else height-.26
    kit.tube("Spiralschaft",[(0,0,.36),(-.06,.01,(top+.36)/2),(-.04,.02,top)],
             [.43,.39,.33],STONE,n=18)
    for phase in (-math.pi/2, .15):
        path=[]
        for i in range(19):
            t=i/18;a=phase+.32*math.sin(t*math.tau*1.2)
            path.append((.401*math.cos(a),.401*math.sin(a),.47+(top-.52)*t))
        kit.tube("Spiralrelief",path,[.019]*19,WALK,n=4)
    if not broken:
        kit.block("Kapitell",(0,0,height-.14),(1.15,1.06,.28),STONE,wear=.065)
    else:
        kit.block("Bruchkeil",(-.13,.02,height-.14),(.48,.44,.28),STONE,wear=.046)
    end(key)


def wall(key,length,levels,damage):
    kit.start_part()
    slots=round(length/.64)
    for y in range(levels):
        for i in range(slots):
            if y>=1 and damage and RNG.random()<(y/levels)*damage:
                continue
            x=(i-(slots-1)/2)*.64+(y%2)*.08
            wear=0 if levels==5 and y==0 else .049
            kit.block("Alter Mauerstein",(x,.035*math.sin(i+y),.25+y*.49),(.635,.51+RNG.uniform(-.06,.10),.5),
                      STONE,wear=wear)
    end(key)


def arch(key,breakage):
    kit.start_part()
    for x in (-2.40,2.40):
        kit.block("Bogensockel",(x,0,.155),(1.19,.88,.31),STONE,wear=.052)
        kit.block("Bogenpfeiler",(x,0,1.17),(.61,.71,1.79),STONE,wear=.060)
        kit.block("Kämpfer",(x,0,2.04),(.92,.9,.22),WALK,wear=.041)
    for i in range(14):
        if breakage and 7<=i<=9:continue
        a=i*math.pi/14+.012;b=(i+1)*math.pi/14-.012
        vs=[(r*math.cos(t),y,2.04+r*math.sin(t)) for y in (-.34,.34)
            for r,t in ((2.08,a),(2.47,a),(2.47,b),(2.08,b))]
        fs=[(0,3,2,1),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)]
        ob=kit.mesh_obj("Verwitterter Bogenstein",vs,fs,STONE)
        if i%2==0:kit.bevel(ob,.031)
    end(key,False,note="Durchgang in der Mitte; mögliche Blockierung je Pfeiler.")


def ruins():
    column("saeule_ganz",3.52,False)
    column("saeule_bruch_klein",1.15,True)
    column("saeule_bruch_mittel",2.02,True)
    kit.start_part()
    kit.tube("Säulentrommel",[(-.53,0,.35),(.07,0,.35),(.47,.02,.35)],[.32,.37,.31],STONE,n=14)
    end("saeulentrommel")
    for (name,width,levels,chipped) in (
        ("mauer_2",2,4,0),("mauer_4",4,5,0),("mauer_zerbrochen_a",4,4,.7),("mauer_zerbrochen_b",2.8,4,.83)):
        wall(name,width,levels,chipped)
    arch("ruinenbogen",False);arch("ruinenbogen_zerbrochen",True)
    stone("fels_gross",[("Gneisblock",(0,0,.72),(1.61,1.12,.84)),("Splitter",(.97,.3,.2),(.48,.51,.27))])
    stone("fels_klein",[("Feldstein",(0,0,.23),(.51,.42,.24)),("Splitter",(.43,.11,.08),(.20,.15,.13))])
    stone("geroell",[("Geröll",(RNG.uniform(-.49,.49),RNG.uniform(-.48,.48),.083),
                         (RNG.uniform(.07,.22),RNG.uniform(.07,.21),.09)) for _ in range(9)])
    stone("stehender_stein",[("Stele",(-.08,0,.71),(.49,.37,.82)),("Gebrochener Fuß",(.19,.13,.14),(.43,.43,.20))])
    kit.start_part()
    for i in range(5):
        x=i*.49-.98
        kit.block("Flaches Ufertrittstück",(x,.15*math.sin(i*1.7),.052),(.42,.60,.104),WALK,wear=.038)
    end("trittsteine",False)
    kit.start_part()
    kit.tube("Gebrochener Sockel und Rockpanzer",[(-2.36,0,.61),(-1.69,0,.7),(-1.04,0,.76),(-.55,0,.79)],
             [.63,.78,.70,.51],STONE,n=10)
    kit.tube("Rüstungsbrust",[(-.75,0,.73),(.05,0,.89),(1.04,0,1.02),(1.67,0,.87),(2.07,0,.72)],
             [.53,.72,.90,.70,.39],STONE,n=10)
    for sign in (-1,1):
        kit.tube("Gebrochene steinerne Armgelenke",[(1.16,.63*sign,1.03),(.51,.91*sign,.74),(-.59,1.02*sign,.46)],
                 [.40,.34,.23],STONE,n=9)
        forest.lump("Verzierte Schulterplatte",(1.35,.73*sign,1.19),(.52,.38,.28),WALK)
        forest.lump("Steinhandschuh",(-.72,1.02*sign,.41),(.31,.28,.21),STONE)
        kit.tube("Saum des Harnischs",[(-.39,.40*sign,1.31),(.14,.46*sign,1.56),(.83,.46*sign,1.80),
                                       (1.57,.30*sign,1.48)],[.075,.066,.059,.042],WALK,n=6)
    kit.block("Eingelassene verwitterte Gürtelschnalle",(-.65,0,1.34),(.37,.45,.16),"bronze",wear=.045)
    crest=[(.17,0,1.64),(.65,-.27,1.82),(1.12,0,1.97),(.65,.27,1.82)]
    kit.tube("Zerbrochenes Wappen auf der Brust",crest,[.069,.058,.068,.011],"bronze",n=6)
    end("waechter_gefallen",note="Liegendes Körperfragment des alten Torwächters.")
    kit.start_part()
    forest.lump("Kantiger Helm des Wächters",(0,.09,.63),(.59,.51,.67),STONE)
    kit.block("Dunkle Augenöffnung",(0,-.441,.76),(.73,.09,.153),"bronze",wear=.020)
    kit.tube("Abgesplittertes Visier",[(-.55,-.33,.87),(-.29,-.48,.87),(.21,-.51,.92),(.49,-.40,.89)],
             [.074,.091,.076,.022],WALK,n=6)
    kit.tube("Verwitterter senkrechter Nasensteg",[(.04,-.48,.93),(.04,-.53,.67),(-.02,-.48,.44)],
             [.074,.083,.061],WALK,n=6)
    for sign in (-1,1):
        kit.tube("Wangenplatte",[(.49*sign,-.34,.86),(.38*sign,-.44,.50),(.23*sign,-.36,.34)],
                 [.14,.16,.09],STONE,n=8)
    end("waechter_kopf")


def lights():
    kit.start_part()
    kit.block("Laternenpfeiler-Fuß",(0,0,.15),(.81,.81,.30),STONE)
    kit.tube("Wetterstein",[(0,0,.28),(-.03,.004,1.32),(.03,.01,1.48)],[.27,.23,.26],STONE,n=10)
    kit.ring("Bronzenes Lampendach",1.65,.34,.14,"bronze",n=10)
    for i in range(4):
        a=math.tau*i/4
        x,y=.23*math.cos(a),.23*math.sin(a)
        kit.tube("Laternensteg",[(x,y,1.40),(x,y,1.71)],[.029,.025],"bronze",n=5)
    kit.marker("feuer",(0,0,1.58))
    end("laternenpfeiler",note="Eigener Laternentyp für den Prozessionsweg.")


def plants():
    for k,m,w,h in (
        ("farn_klein","farn",1.34,.77),("farn_gross","farn",1.99,1.46),
        ("blumen_b","blumen",1.62,1.04),("strauch_b","strauch",1.89,1.34),
        ("busch_b","busch",1.79,1.17),("ufergras","farn",1.42,.37),("krautbueschel","farn",1.30,.36)):
        forest.plants(k,m+"_blatt",w,h)
    kit.start_part()
    for x,y,z in ((-.40,.16,.51),(.04,.04,.68),(.42,-.20,.44)):
        kit.tube("Dunkler Blütenstiel",[(x*.55,y,.005),(x-.10,y,z*.66),(x,y,z)],[.032,.024,.021],WOOD,n=5)
        for petal in range(5):
            a=petal*math.tau/5
            forest.lump("Kühle Blütenspitze",(x+.086*math.cos(a),y+.086*math.sin(a),z+.033),
                        (.081,.059,.038),"pilzsaum")
    kit.marker("pflanze",(0,.01,.58))
    end("mondblueten",False,note="Kleine Blüteninseln mit Licht-Marker für den Waldrand.")


def pickups():
    for i,key in enumerate(("ruine","altar","quelle","schrein","lager")):
        kit.start_part()
        if key=="quelle":
            for j in range(7):
                a=(j-3)*.33+math.pi*.5
                x,y=math.cos(a)*1.71,math.sin(a)*1.36
                forest.lump("Offene Quellfassung",(x,y,.18),(.4,.36,.25),STONE)
        elif key=="lager":
            for x in (-1.24,1.17):
                kit.block("Trockene Kiste",(x,1.11,.27),(.63,.65,.54),WOOD,wear=.051)
                kit.block("Brettdeckel",(x,1.11,.57),(.72,.72,.10),WOOD)
        elif key=="altar":
            for x in (-.58,.58):
                kit.block("Altarfuß",(x,1.14,.36),(.44,.55,.72),STONE,wear=.052)
            kit.block("Breite Opferplatte",(0,1.14,.79),(1.96,.79,.18),WALK,wear=.043)
            for x in (-.71,.66):
                kit.tube("Bronzener Votivhalter",[(x,1.27,.87),(x,1.27,1.16)],[.11,.047],"bronze",n=7)
        else:
            for x,h in ((-1.10,1.33),(.92,1.61)):
                kit.block("Waldreststein",(x,1.15,h/2),(.62,.67,h),STONE,wear=.068)
            kit.block("Nordbank",(0,1.47,.33),(1.45,.59,.65),WALK,wear=.067)
            if key=="schrein":
                kit.block("Steinerne Votivtafel",(0,1.52,1.14),(.81,.31,1.07),STONE,wear=.10)
        kit.block("Ein flacher Schritt",(0,.15,.019),(1.58,.65,.038),WALK)
        kit.marker("pflanze" if key=="quelle" else "feuer",(0,1.15,.78+i*.06))
        end("fundort_"+key,False,note="4 × 4 m Stellfläche. Freier südlicher Zugang.")


def surfaces():
    for key,mat,sizes in (
        ("laubhaufen","laub_decal",((1.45,1.16),(1.88,1.63),(2.02,1.76))),
        ("moosfeld","decal_moos",((1.87,1.62),(2.72,2.12))),
        ("wurzeldecal","decal_wurzeln",((2.12,1.32),(3.1,1.74))),
        ("erdfleck","decal_erde",((2.34,1.83),)),
        ("pfuetze","decal_pfuetze",((2.04,1.32),)),
        ("pilzring","decal_pilzring",((1.48,1.12),)),
    ):
        for i,(w,h) in enumerate(sizes):
            decal(f"{key}_{'abc'[i]}" if len(sizes)>1 else key,w,h,mat,.47*i)
    for i in range(3):
        kit.start_part()
        for j in range(3+i):
            x=RNG.uniform(-.99,.99);y=RNG.uniform(-.56,.56)
            kit.block("Flacher abgebrochener Pflasterrest",(x,y,.025),(.41,.37,.05),WALK,wear=.022)
        end("plattenreste_"+"abc"[i],False)


def source_file():
    scene=bpy.context.scene
    for name,(objects,markers,_) in kit.PARTS.items():
        collection=objects[0].users_collection[0]
        collection["bauteil"]=name
        collection.use_fake_user=True
    for image in bpy.data.images:
        if image.source=="FILE":
            image.pack()
    bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/"quellen/bausatz_wald.blend"))
    data={name:p[2] for name,p in kit.PARTS.items()}
    (ROOT/"bausatz/teile_paket_2.json").write_text(json.dumps(data,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    print("PASS WALD BAUSATZ",len(data),"neue Teile",sum(x["dreiecke"] for x in data.values()),"Dreiecke",flush=True)


if __name__=="__main__":
    kit.reset()
    install_materials()
    trees()
    surfaces()
    plants()
    wood()
    closure("verschluss_a",2.73,.12)
    closure("verschluss_b",2.91,2.1)
    closure("verschluss_sued",1.14,1.34)
    ruins()
    lights()
    pickups()
    source_file()
