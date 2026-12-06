"""Model the upper temple kit. The style sample and other worlds are read-only."""

import json
import math
from pathlib import Path
from random import Random
import sys

import bpy

sys.path.insert(0,str(Path(__file__).parent))
import build_stilprobe_tempel as temple


ROOT=temple.ROOT
kit=temple.kit
STONE,DARK,TRIM=temple.STONE,temple.DARK,temple.TRIM
RNG=Random(620262)


def material(key,alpha=False,emission=0):
    mat=kit.material(key,(.32,.27,.20),image=Path("materialien")/key/(key+"_farbe.png"),emission=emission)
    if alpha:
        tree=mat.node_tree
        tex=next(n for n in tree.nodes if n.type=="TEX_IMAGE")
        tree.links.new(tex.outputs["Alpha"],tree.nodes["Principled BSDF"].inputs["Alpha"])


def end(key,block=True,wind=False,note="",limit=3000,**details):
    floor=min(v.co.z for ob in kit.CURRENT for v in ob.data.vertices)
    for ob in kit.CURRENT:
        for v in ob.data.vertices:
            v.co.z-=floor
    for marker in kit.MARKERS:
        marker.location.z-=floor
    kit.finish_part(key,block,wind,note,limit=limit)
    if details:
        info=kit.PARTS[key][2];info.update(details)
        (ROOT/"bausatz"/key/f"{key}.json").write_text(json.dumps(info,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")


def molding(name,x,y,z,width,depth,mat=STONE):
    kit.block(name,(x,y,z),(width,depth,.16),mat,wear=.035)


def brick_arch(cx,cy,spring,inner,thick,rise,depth,count=13,broken=False):
    for i in range(count):
        if broken and i in (count//2-1,count//2,count//2+1):
            continue
        angles=(math.pi*i/count+.009,math.pi*(i+1)/count-.009)
        outer=inner+thick
        verts=[(cx+r*math.cos(a),cy+y,spring+rise*r/inner*math.sin(a))
               for y in (-depth/2,depth/2) for r,a in ((inner,angles[0]),(outer,angles[0]),(outer,angles[1]),(inner,angles[1]))]
        faces=[(0,3,2,1),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)]
        ob=kit.mesh_obj("Verwitterter Bogenkeil",verts,faces,STONE if i%4 else DARK)
        if i%3==0:
            kit.bevel(ob,.031)


def bird(cx,cy,cz,scale):
    outline=((0,.96),(.40,.27),(.96,.10),(.62,-.13),(.65,-.51),(.28,-.35),(0,-.96),
             (-.28,-.35),(-.65,-.51),(-.62,-.13),(-.96,.10),(-.40,.27),(0,.96))
    pts=[(cx+scale*x,cy,cz+scale*z) for x,z in outline]
    kit.tube("Vogelwappen als flaches Metallband",pts,[scale*.043]*len(pts),TRIM,n=5)


def ivy(x,y,z,width,height,phase):
    rows=12
    vs=[(x+(u-.5)*width+.10*math.sin(j*.72+phase),y-.07*math.sin(j*.7+phase),z+j*height/rows)
        for j in range(rows+1) for u in (0,1)]
    ob=kit.mesh_obj("Roter Wein mit hartem Alpha",vs,[(2*i,2*i+1,2*i+3,2*i+2) for i in range(rows)],"wein_blatt")
    for loop in ob.data.loops:
        i=loop.vertex_index;ob.data.uv_layers.active.data[loop.index].uv=(i%2,(i//2)/rows)


def outer_gate():
    kit.start_part()
    for side in (-1,1):
        x=side*4.68
        kit.block("Ausladender Torfuß",(side*4.72,0,.24),(2.56,3.54,.48),DARK,wear=.10)
        kit.block("Mauerpfeiler",(x,0,2.77),(2.51,2.55,4.68),STONE,wear=.13)
        for i in range(5):
            h=.65+i*.83
            width=.81+.11*(i%2)
            kit.block("Versetzte Torquader",(side*(3.74+.04*(i%2)),-1.34,h),(width,.41,.76),STONE,wear=.046)
        molding("Kupfersims",x,0,5.08,2.57,2.7,DARK)
        kit.block("Kronenstück",(x,0,5.47),(2.39,2.52,.62),STONE,wear=.088)
        kit.block("Aufgesetzte Eckstele",(side*5.31,0,6.17),(.97,1.35,.90),DARK,wear=.081)
        kit.block("Kannelierter Vorpfeiler",(side*5.08,-1.37,2.08),(.67,.45,2.93),DARK,wear=.075)
        ivy(side*5.03,-1.63,.37,1.49,4.86,side)
        ivy(side*4.45,1.48,.61,.89,2.22,side+.7)
        kit.tube("Geschmiedeter Fackelarm am Portal",[(side*4.61,-1.36,2.12),(side*4.61,-1.54,2.28),
                                                        (side*4.61,-1.62,2.45)],[.083,.076,.059],TRIM,n=7)
        bowl(side*4.61,-1.57,2.41,.19,.15,TRIM)
        kit.marker("feuer",(side*4.61,-1.65,2.56))
    brick_arch(0,0,3.76,3.42,.78,2.16,1.76,17)
    for side in (-1,1):
        for i in range(4):
            x=side*(1.71+i*.55)
            z=6.45-.17*i
            kit.block("Staffelung über dem Portal",(x,0,z),(.59,1.85,.44),STONE,wear=.048)
    kit.block("Keil mit Vogelsiegel",(0,-.94,6.02),(1.4,.30,1.26),DARK,wear=.12)
    bird(0,-1.14,6.04,.53)
    end("tor_aussen",note="Schauseite nach Süden. Flügel sitzen getrennt am Scharnier.",limit=8000,
        lichte_breite_m=6.84,fluegel=[{"teil":"tor_aussen_fluegel_w","position_m":[-1.715,-.12,0],"drehpunkt_m":[-3.414,-.12,.13]},
                                     {"teil":"tor_aussen_fluegel_o","position_m":[1.715,-.12,0],"drehpunkt_m":[3.414,-.12,.13]}])
    for side,key in ((-1,"tor_aussen_fluegel_w"),(1,"tor_aussen_fluegel_o")):
        kit.start_part()
        for i in range(9):
            x=(i-4)*.37
            h=5.28-.9*((x*side+1.62)/3.24)**1.62
            kit.block("Dunkle vertikale Torfüllung",(x,0,h/2),(.372,.32,h),DARK,wear=.012)
        for side_y in (-1,1):
            for h in (.28,1.32,2.93,3.82):
                kit.block("Gealterte Querbeschläge",(0,side_y*.198,h),(3.43,.10,.12),TRIM,wear=.015)
        bird(0,-.248,2.1,.68)
        for height in (.81,3.12):
            kit.tube("Torband an der Außenseite",[(side*1.52,-.22,height),(side*.84,-.23,height)],
                     [.094,.064],TRIM,n=6)
        end(key,note="Geschlossene Pose. Scharnier im Objektkoordinatensystem.",
            drehpunkt_lokal_m=[side*1.699,0,.13])


def gateway(key,width,style):
    kit.start_part()
    for side in (-1,1):
        x=side*(width/2+.38)
        kit.block("Durchgangssockel",(x,0,.16),(.76,1.02,.32),DARK,wear=.057)
        for z in (.69,1.45,2.20):
            kit.block("Offene Torlaibung",(x,0,z),(.64,.74,.71),STONE,wear=.05)
        molding("Kämpfer",x,0,2.64,.76,.98,DARK)
        if style in ("schmuck","saeulen"):
            kit.block("Eingelassene Vogelmarke",(x,-.394,1.6),(.27,.066,.5),TRIM,wear=.035)
        if style=="saeulen":
            kit.tube("Kurze Vorhalbsäule",[(x,-.36,.33),(x,-.36,2.55)],[.18,.16],STONE,n=11)
    if style!="pfeiler":
        brick_arch(0,0,2.72,width/2,.27,1.19,.66,15,style=="bruch")
        if style=="schmuck":
            kit.block("Wappenkeil",(0,-.48,4.01),(.65,.39,.45),DARK,wear=.048)
            bird(0,-.69,4.02,.19)
    end(key,False,note=f"Offene Laibung mit {width:g} m Durchgang. Bodenpunkt in der Öffnungsmitte.",lichte_breite_m=width)


def gate_closure(key,style,height):
    kit.start_part()
    if style=="fluegel":
        for i in range(12):
            x=(i-5.5)*.49
            h=height-.11*(abs(x)/3)
            kit.block("Geschlossener steinerner Torflügel",(x,0,h/2),(.486,.44,h),DARK,wear=.023)
        for z in (.31,1.26,height-.31):
            kit.block("Querband aus Bronze",(0,-.244,z),(6,.13,.14),TRIM,wear=.023)
        bird(0,-.32,height*.59,.50)
    else:
        for i in range(15 if style=="gitter" else 13):
            count=15 if style=="gitter" else 13
            x=-2.83+i*5.66/(count-1)
            tip=height-.11*(abs(x)/3)
            kit.tube("Gitterstab",[(x,0,.13),(x,0,tip-.15),(x,0,tip)],[.079,.066,.013],TRIM,n=6)
        for z in (.16,height*.55,height*.82):
            kit.block("Gitterquerstange",(0,0,z),(6,.24,.14),DARK,wear=.017)
        if style=="gitter":
            bird(0,-.19,height*.53,.46)
    end(key,note="Separater Laufzeitverschluss, Öffnungsbreite entlang X.")


def descent():
    kit.start_part()
    for i in range(13):
        y=-3.403+i*.54
        z=3.48-i*.252
        for side in (-1,1):
            kit.block("Abgetretener Kalksteintritt",(side*1.8,y,z-.12),(3.58,.565,.24),
                      STONE if i<5 else "nassstein",wear=.029)
        kit.block("Stein unter der Mittelfuge",(0,y,z-.085),(.108,.545,.12),DARK,wear=.009)
        if i in (5,8,11):
            molding("Eingefasste Stufenkante",0,y-.20,z-.048,7.18,.18,DARK)
    for side in (-1,1):
        x=side*5.33
        kit.block("Massive seitliche Einfassung",(x,0,1.74),(3.34,7.38,3.48),DARK,wear=.062)
        kit.block("Südliche Schwellenwange",(x,-2.36,3.60),(3.34,2.61,.24),STONE,wear=.087)
        for i in range(4):
            kit.block("Pflaster über der Wange",(x,-.83+i*1.29,3.59),(3.32,1.27,.20),STONE,wear=.042)
        molding("Falz am Zugang",side*3.79,-2.88,3.75,.41,1.65,DARK)
        kit.block("Glimmender unterer Stein",(side*3.16,2.48,.38),(.34,1.15,.76),"abstieg_glimmstein",wear=.06)
        kit.marker("koralle",(side*2.92,2.2,.98))
    kit.block("Grundplatte am Ende der Treppe",(0,2.93,.11),(7.22,1.34,.22),"nassstein",wear=.035)
    kit.block("Unsichtbarer Sockel unter dem Treppenlauf",(0,2.72,.05),(4.9,.8,.1),DARK,wear=0)
    # A recessed dark portal closes the sightline below the northern edge of the floor cut.
    kit.block("Nordwand in der Tiefe",(0,3.555,1.81),(7.22,.25,3.34),DARK,wear=.035)
    for side in (-1,1):
        kit.block("Laibung des unteren Durchgangs",(side*1.17,3.40,1.03),(.39,.30,1.86),"nassstein",wear=.041)
    brick_arch(0,3.35,1.85,.99,.23,.69,.19,9)
    kit.block("Dunkle Fuge unter dem Hallenboden",(0,3.53,3.40),(7.20,.30,.15),STONE,wear=.021)
    end("abstieg",note="Mit Z = -3,48 m liegt der erste Tritt exakt bei Z = 0. Das Wasser liegt auf dem unteren Absatz.",
        limit=8000,einbau_z_m=-3.48,boden_oeffnung_m=[-3.60,-3.69,3.60,3.69],
        licht_vorschlag={"licht_koralle":{"farbe_rgb":[71,194,163],"radius_m":4.6}})
    kit.start_part()
    for side in (-1,1):
        kit.block("Siegelrahmen",(side*3.28,0,.42),(.62,.42,.84),DARK,wear=.044)
    kit.block("Riegel mit flachem Vogelsiegel",(0,0,.48),(7.19,.62,.65),STONE,wear=.064)
    kit.block("Bronzenes Mittelstück",(0,-.334,.48),(1.68,.22,.59),TRIM,wear=.043)
    for i in range(5):
        kit.block("Mit der Treppe verzahnter Siegelbolzen",((i-2)*1.13,.15,.17),(.28,.65,.34),DARK,wear=.028)
    end("abstieg_siegel",note="Beweglicher Sperrriegel am Treppenkopf. Lässt den unteren Schein sichtbar.")


def architecture():
    def wall(key,w,h,depth,damage):
        kit.start_part()
        cols=round(w/.83);rows=round(h/.55)
        for i in range(cols):
            count=rows-RNG.randrange(damage+1) if damage else rows
            for j in range(max(1,count)):
                kit.block("Verlegter Kalkstein",((i+.5)*w/cols-w/2,0,(j+.5)*h/rows),
                          (w/cols-.018,depth,h/rows-.019),STONE if (i+j)%5 else DARK,wear=.035 if j==count-1 else 0)
        if not damage:
            kit.block("Abschließendes Gesims",(0,0,h+.075),(w,depth+.12,.15),DARK,wear=.035)
        end(key)

    wall("aussenmauer",5.98,3.93,1.13,0)
    wall("hofmauer",3.99,2.86,.70,0)
    wall("hofmauer_bruch",4.0,2.87,.71,3)
    wall("bruestung",3.99,.84,.66,0)
    wall("mauerecke_niedrig",2.48,.86,.54,1)
    kit.start_part()
    for x in (-1.47,1.47):
        kit.block("Fensterwange",(x,0,1.52),(1.15,.72,3.04),STONE,wear=.07)
        molding("Rahmenfuß",x,0,.20,1.19,.83,DARK)
    kit.block("Brüstung unter dem Fenster",(0,0,.635),(1.82,.75,1.27),DARK,wear=.045)
    brick_arch(0,0,2.43,.96,.30,.87,.72,9)
    end("fenstermauer")

    kit.start_part();temple.shaft(0,0,4.8);end("saeule_ganz")
    for key,height in (("saeule_bruch",2.18),("saeule_vordergrund",1.09)):
        kit.start_part()
        kit.block("Unterteil des Sockels",(0,0,.16),(1.24,1.22,.32),DARK,wear=.047)
        kit.tube("Unregelmäßiger abgebrochener Schaft",[(0,0,.32),(.03,.02,height*.62),(-.16,.06,height*.96)],
                 [.47,.43,.33],STONE,n=16)
        kit.block("Bruchstück neben dem Sockel",(.44,-.26,.15),(.55,.41,.30),STONE,wear=.047)
        end(key)
    kit.start_part()
    kit.tube("Gefallene Säulentrommel",[(-.60,0,.54),(-.08,.04,.57),(.57,0,.53)],[.52,.56,.47],STONE,n=18)
    kit.tube("Gebrochener Ansatz",[(.48,-.17,.54),(.67,-.23,.54)],[.28,.21],DARK,n=12)
    end("saeulentrommel")
    kit.start_part()
    for x,y in ((0,-2.03),(0,0),(2.03,0)):
        kit.block("Niedriger Eckfuß",(x,y,.17),(1.11,1.11,.34),DARK,wear=.049)
        kit.tube("Ecksäule",[(x,y,.34),(x,y,3.24)],[.36,.28],STONE,n=14)
        molding("Kapitel",x,y,3.26,.91,.91,STONE)
    for x,y,dims in ((0,-1.03,(.81,2.76,.25)),(1.03,0,(2.76,.81,.25))):
        kit.block("Offenes Eckgesims",(x,y,3.47),dims,DARK,wear=.052)
    end("saeulengang_ecke",False)
    kit.start_part();temple.shaft(.37,0,4.1)
    kit.block("Abgebrochene Fortsetzung",(-.40,0,4.02),(1.27,1.02,.31),DARK,wear=.073)
    end("saeulengang_ende")
    kit.start_part()
    for j in range(4):
        x=(j-1.5)*.62
        kit.block("Gestürztes Profil",(x,.06,.22),(.64,.71,.44),STONE,wear=.068)
        molding("Kupfersteg",x,-.075,.45,.58,.21,TRIM)
    end("gebaelkrest")
    gateway("hoftor",5,"schmuck")
    gateway("hallentor_rahmen",6,"schmuck")
    gateway("hallentor_west",6,"saeulen")
    gateway("hallentor_nordwest",6,"bruch")
    gateway("hallentor_nordost",6,"pfeiler")
    gateway("bogen_ganz",4.3,"saeulen")
    gateway("bogen_gebrochen",4.3,"bruch")


def bowl(x,y,z,r,deep,mat):
    n=16
    rings=((0,.34),(deep*.51,.77),(deep,1),(deep,.78),(deep*.44,.44),(deep*.39,.10))
    verts=[(x+r*f*math.cos(j*math.tau/n),y+r*f*math.sin(j*math.tau/n),z+h)
           for h,f in rings for j in range(n)]
    faces=[tuple(reversed(range(n))),tuple(range((len(rings)-1)*n,len(rings)*n))]
    faces.extend((k*n+i,k*n+(i+1)%n,(k+1)*n+(i+1)%n,(k+1)*n+i) for k in range(len(rings)-1) for i in range(n))
    kit.mesh_obj("Offene Schale",verts,faces,mat)


def candles(x,y,rows,scale=1):
    for i in range(rows):
        a=i*2.13
        r=.16+.096*i
        u=x+r*math.cos(a)*scale;v=y+r*math.sin(a)*scale
        h=scale*RNG.uniform(.14,.37)
        kit.tube("Kerzenstumpf",[(u,v,.023),(u,v,.023+h)],[.051*scale,.048*scale],STONE,n=7)
    return (x,y,max(.18,.30*scale))


def light_props():
    kit.start_part()
    kit.block("Rauchgeschwärzter Steinsockel",(0,0,.165),(1.01,1.01,.33),DARK,wear=.056)
    kit.tube("Feuerstengel",[(0,0,.33),(0,0,.72)],[.38,.29],STONE,n=12)
    bowl(0,0,.69,.52,.33,TRIM)
    for side in (-1,1):
        kit.tube("Mondsichelgriff",[(side*.4,0,.91),(side*.56,0,.92),(side*.56,0,1.14)],
                 [.041,.043,.039],TRIM,n=7)
    kit.marker("feuer",(0,0,1.02))
    end("feuerschale_gross")

    kit.start_part()
    kit.block("Fackelplatte mit Vogelsiegel",(0,0,.27),(.51,.15,.54),DARK,wear=.038)
    kit.tube("Gebogener Fackelarm",[(0,-.05,.11),(0,-.37,.28),(0,-.39,.51)],[.068,.092,.057],TRIM,n=8)
    bowl(0,-.39,.49,.21,.17,TRIM);kit.marker("feuer",(0,-.39,.67))
    end("fackelhalter",False)
    for key,n,groups in (("kerzengruppe",6,((0,0),)),("kerzenfeld",10,((-.98,0),(0,.5),(.98,0)))):
        kit.start_part()
        for x,y in groups:
            kit.block("Rauchiges Kerzenbrett",(x,y,.035),(1.19,1.03,.07),DARK,wear=.041)
            fx,fy,fz=candles(x,y,n,.75 if n==10 else .86)
            kit.marker("kerze",(fx,fy,fz+.04))
        end(key,False)


def cloth_exports():
    for key,is_banner in (("banner",True),("wein",False)):
        kit.start_part()
        if is_banner:
            n=16
            coords=[((x/10-.5)*1.45,.065*math.sin(x*.96+y*.31)*(1-y/n),
                     y/n*2.16+(.19*abs(x/10-.5) if y==0 else .015*math.cos(x)))
                    for y in range(n+1) for x in range(11)]
            faces=[(q,q+1,q+12,q+11) for y in range(n) for q in range(y*11,y*11+10)]
            cloth=kit.mesh_obj("Zerknitterter Stoff mit Saum",coords,faces,"bannerstoff")
            for loop in cloth.data.loops:
                i=loop.vertex_index;cloth.data.uv_layers.active.data[loop.index].uv=((i%11)/10,(i//11)/n)
            kit.tube("Starre bräunierte Bannerstange",[(-.87,0,2.18),(.87,0,2.18)],[.047,.047],TRIM,n=8)
        else:
            ivy(-.25,0,0,.87,2.12,.1);ivy(.30,.055,.15,.67,2.24,2.4);ivy(.07,-.12,.01,.58,1.67,-.4)
        end(key,False,True,note="Oberer Ansatz fest, Biegegewicht am freien unteren Ende (Vertex-Rot).")

        objects=kit.PARTS[key][0]
        bpy.ops.object.select_all(action="DESELECT")
        for ob in objects:
            levels=[v.co.z for v in ob.data.vertices]
            top,low=max(levels),min(levels)
            colors=ob.data.color_attributes["biegung"].data
            for v in ob.data.vertices:
                weight=0 if is_banner and ob.data.materials[0].name==TRIM else ((top-v.co.z)/(top-low))**1.5
                colors[v.index].color=(weight,0,0,1)
            ob.hide_set(False);ob.select_set(True)
        bpy.ops.wm.obj_export(filepath=str(ROOT/"bausatz"/key/f"{key}.obj"),forward_axis="Y",up_axis="Z",
            export_triangulated_mesh=True,export_normals=True,export_uv=True,export_materials=True,
            export_selected_objects=True,apply_modifiers=True,export_colors=True,path_mode="RELATIVE")
        for ob in objects:
            ob.hide_set(True)


def furnishings():
    kit.start_part()
    for x in (-.68,.68):
        kit.block("Altarfuß",(x,0,.37),(.45,.69,.74),DARK,wear=.051)
    kit.block("Beriebene Opferplatte",(0,0,.83),(2.08,1.31,.21),STONE,wear=.065)
    bowl(0,0,.93,.36,.15,TRIM)
    end("altar")
    kit.start_part()
    bowl(0,0,.03,.43,.24,TRIM);kit.ring("Standfuß",0,.21,.065,DARK,n=12)
    end("opferschale",False)
    kit.start_part()
    for i in range(17):
        a=math.tau*i/17
        r=1.28
        x,y=r*math.cos(a),r*math.sin(a)
        kit.block("Niedriger Rand der Quellschale",(x,y,.17),(.49,.49,.34),"nassstein",wear=.051)
    end("beckenrand",False,note="Kleine Schale. Das Wasser ist ein separates Element.")
    kit.start_part()
    for x in (-.435,.435):
        for y in (-.68,0,.68):
            kit.block("Gefasster Uferstein",(x,y,.105),(.22,.69,.21),"nassstein",wear=.046)
    end("wasserrinne",False,note="Wasser zwischen den beiden seitlichen Einfassungen.")
    kit.start_part()
    kit.block("Zerbrochener Statuensockel",(0,0,.16),(1.31,1.17,.32),DARK,wear=.093)
    kit.tube("Rest eines schweren Mantels",[(0,0,.30),(.03,.02,.66),(-.17,.06,1.03)],
             [.51,.46,.39],STONE,n=15)
    kit.tube("Gebrochener Mantelsaum",[(-.49,-.13,.53),(-.29,-.40,.53),(.26,-.37,.42)],[.073,.062,.047],TRIM,n=6)
    end("statue_bruch")
    kit.start_part()
    kit.tube("Kopffragment mit braunem Visier",[(0,0,.18),(.02,.01,.45),(.01,.08,.67)],[.36,.40,.25],STONE,n=14)
    kit.block("Schmale Sehöffnung",(0,-.37,.39),(.49,.09,.08),TRIM,wear=.021)
    end("statue_fragment")
    kit.start_part()
    kit.block("Tiefes Steinbecken",(0,0,.21),(1.58,1.43,.42),DARK,wear=.075)
    for i in range(8):
        a=1.7*i
        h=RNG.uniform(.38,.93)
        x,y=.54*math.cos(a),.53*math.sin(a)
        kit.tube("Erste verzweigte Glimmkoralle",[(x,y,.31),(x+.09,y-.05,h*.8+.17),(x+.25,y-.15,h+.18)],
                 [.094,.068,.018],"abstieg_glimmstein",n=6)
    kit.marker("koralle",(0,0,.81))
    end("glimmbecken",note="Türkises Licht nur als Weltakzent.",licht_vorschlag={"licht_koralle":{"farbe_rgb":[69,179,156],"radius_m":3.6}})
    kit.start_part()
    for i in range(8):
        x=RNG.uniform(-.73,.73);y=RNG.uniform(-.55,.55);s=RNG.uniform(.12,.28)
        kit.block("Flacher Steinbruch",(x,y,s*.41),(s*1.6,s*1.05,s*.82),STONE if i%2 else DARK,wear=.04)
    end("truemmer",False)


def fund_sites():
    for key in ("ruine","altar","quelle","schrein","lager"):
        kit.start_part()
        if key=="ruine":
            for x,h in ((-1.10,1.24),(1.14,1.52)):
                kit.block("Unterteil des Bogens",(x,1.13,h/2),(.63,.62,h),STONE,wear=.072)
            kit.block("Heruntergefallener Keil",(.83,.44,.17),(.45,.32,.34),DARK,wear=.066)
        elif key=="altar":
            kit.block("Altarsockel",(0,1.24,.39),(1.47,.72,.78),DARK,wear=.061)
            kit.block("Opferplatte",(0,1.22,.84),(2.02,.92,.19),STONE,wear=.053)
            bowl(.63,1.2,.92,.22,.13,TRIM)
        elif key=="quelle":
            for i in range(7):
                a=.22+i*.40
                x,y=1.29*math.cos(a),.86+.80*math.sin(a)
                kit.block("Offene Quellfassung",(x,y,.16),(.54,.42,.32),"nassstein",wear=.045)
            kit.tube("Kleine Glimmkoralle",[(0,1.46,.12),(.04,1.48,.61),(.18,1.45,.83)],
                     [.12,.072,.013],"abstieg_glimmstein",n=8)
        elif key=="schrein":
            kit.block("Niedrige Bank",(0,1.30,.26),(2.33,.68,.52),DARK,wear=.054)
            kit.block("Hochgestellte Votivtafel",(0,1.53,1.09),(1.12,.31,1.21),STONE,wear=.078)
            bird(0,1.35,1.13,.42)
        else:
            for x,y in ((-.96,1.15),(1.10,.96)):
                kit.block("Alte hölzerne Feldtruhe",(x,y,.28),(.75,.71,.56),DARK,wear=.046)
                kit.block("Beschlagener Deckel",(x,y,.56),(.81,.75,.115),TRIM,wear=.031)
        kit.block("Flacher Streifen am Fuß",(0,.27,.023),(1.80,.70,.046),STONE,wear=.017)
        for side in (-1,1):
            for end_y in (-1,1):
                kit.block("Rest der flachen Fundamentmarke",(side*1.81,end_y*1.81,.035),(.34,.34,.07),STONE,wear=.033)
        marker="koralle" if key=="quelle" else "kerze"
        kit.marker(marker,(0,1.25,1.0 if key=="altar" else .72))
        end("fundort_"+key,False,note="Stellfläche 4 × 4 m. Auftritt in der Mitte flach. Ein Licht-Marker.")


def source_file():
    for name,(objects,_,_) in kit.PARTS.items():
        collection=objects[0].users_collection[0]
        collection["bauteil"]=name
        collection.use_fake_user=True
    for image in bpy.data.images:
        if image.source=="FILE":
            image.pack()
    bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/"quellen/bausatz_tempel.blend"),compress=True)
    data={name:p[2] for name,p in kit.PARTS.items()}
    (ROOT/"bausatz/teile_paket_2.json").write_text(json.dumps(data,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    print("PASS TEMPEL BAUSATZ",len(data),"Neuteile",sum(p["dreiecke"] for p in data.values()),"Dreiecke",flush=True)


def main():
    kit.reset()
    temple.materials()
    for name in ("hallenfliesen","nassstein","bannerstoff"):
        material(name)
    material("abstieg_glimmstein",emission=1.28)
    material("wein_blatt",alpha=True)
    outer_gate()
    gate_closure("verschluss_a","fluegel",3.25)
    gate_closure("verschluss_b","gitter",3.22)
    gate_closure("verschluss_sued","niedrig",1.14)
    descent()
    architecture()
    light_props()
    cloth_exports()
    furnishings()
    fund_sites()
    for key,dims in (("riss",(2.4,.95)),("moos",(1.43,1.16)),("laub",(1.6,1.16)),
                     ("wurzeln",(2.3,1.43)),("rinne",(3.2,.47)),("russ",(1.56,1.31))):
        name="decal_"+key
        material(name,alpha=True)
        kit.start_part();temple.plane("Flacher Aufleger",*dims,0,name,6)
        end(name,False,note="Liegt flach am Boden. Beim Einbau geringer Tiefenversatz.")
    source_file()


if __name__=="__main__":
    main()
