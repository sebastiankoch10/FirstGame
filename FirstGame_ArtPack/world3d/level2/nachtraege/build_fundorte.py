"""Export five new exploration locations in the submerged temple art style."""

import importlib.util
import json
import math
from pathlib import Path

import bpy
from mathutils import Vector


ROOT=Path(__file__).resolve().parents[1]
HERE=Path(__file__).parent
spec=importlib.util.spec_from_file_location("werkbank",ROOT/"quellen/build_stilprobe.py")
kit=importlib.util.module_from_spec(spec)
spec.loader.exec_module(kit)
STONE, WALL, TILE, METAL="fundort_kalkstein","fundort_mauerstein","fundort_fliesen","fundort_bronze"


def materials():
    for key,source in ((STONE,"kalkstein"),(WALL,"mauerstein"),(TILE,"fliesen"),(METAL,"bronze"),
                       ("fundort_tuch","teppich"),("fundort_bluete","bluete"),("fundort_koralle","koralle")):
        image=ROOT/"materialien"/source/(source+"_farbe.png")
        glows=source in ("bluete","koralle")
        kit.material(key,(.20,.26,.28),image=image.relative_to(ROOT),emission=.8 if glows else 0)


def plate(name,x,y,width,depth,z=.025):
    kit.block(name,(x,y,z/2),(width,depth,z),TILE,wear=.009)


def ring_segment(name,r0,r1,edge,angle0,angle1,height,mat,steps=6):
    vertices=[]
    for z in (0,height):
        for i in range(steps+1):
            phi=math.radians(angle0+(angle1-angle0)*i/steps)
            for rad in (r0,r1):
                vertices.append((rad*math.cos(phi),rad*math.sin(phi)+edge,z))
    count=(steps+1)*2
    faces=[]
    for i in range(steps):
        a=i*2;b=a+1;c=a+3;d=a+2
        faces.extend(((a,d,c,b),(a+count,b+count,c+count,d+count),(b,c,c+count,b+count),
                      (d,a,a+count,d+count)))
    faces.extend(((0,1,1+count,count),(count-1,count-2,2*count-2,2*count-1)))
    kit.bevel(kit.mesh_obj(name,vertices,faces,mat),.020)


def finish(key,note):
    key="fundort_"+key
    for x,turn in ((-1.42,.012),(1.39,-.017)):
        kit.block("Niedriger Stein am Zugang",(x,-1.34+turn,.027),(.32,.23,.054),WALL,wear=.02)
    kit.finish_part(key,False,note=note)
    record=kit.PARTS[key][2]
    record["stellflaeche_m"]=[4,4]
    record["freiraum"]="Mitte aus südlicher Richtung frei. Kollisionsinseln erst beim Einbau festlegen."
    assert max(record["masse_m"][:2])<=4.001 and len(record["licht_marker"])==1
    (ROOT/"bausatz"/key/(key+".json")).write_text(json.dumps(record,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")


def ruin():
    kit.start_part()
    for x in (-1.28,1.28):
        kit.block("Ruinenfuss",(x,1.05,.14),(.95,.90,.28),STONE)
        end=1.40 if x<0 else 1.03
        kit.tube("Gebrochener Schaft",[(x,1.05,.29),(x+.07,1.09,end*.8),(x-.12,1.0,end)],
                 [.26,.22,.21],WALL,n=9)
    kit.block("Liegender Schlussstein",(-1.37,.30,.15),(.55,.53,.30),STONE,wear=.049)
    kit.block("Verstreuter Fliesenkreis",(1.42,.51,.055),(.63,.76,.11),TILE)
    for x in (-.43,.44):
        plate("Frei begehbarer Steinrest",x,1.42,.48,.54)
    kit.marker("kerze",(-1.20,.98,1.48))
    finish("ruine","Zwei unterschiedlich gebrochene Pfeiler mit liegendem Schlussstein.")


def altar():
    kit.start_part()
    kit.block("Altarplatte",(0,1.34,.10),(2.65,.91,.20),STONE)
    kit.block("Gestufter Altarsockel",(0,1.30,.42),(2.32,.75,.50),WALL,wear=.052)
    kit.block("Oberplatte",(0,1.28,.73),(2.56,.84,.15),STONE,wear=.044)
    for x in (-1.01,1.01):
        kit.tube("Bronzene Doppelschale",[(x,1.20,.79),(x,1.20,.94),(x,1.20,1.01)],
                 [.133,.095,.23],METAL,n=12)
    kit.block("Relief",(0,.90,.52),(.71,.08,.23),TILE,wear=.028)
    plate("Freier Fußbereich",0,0,1.60,1.18)
    kit.marker("kerze",(0,1.18,1.08))
    finish("altar","Flacher Prozessionsaltar mit doppelt eingefasster bronzener Schale.")


def source():
    kit.start_part()
    for a,b in ((-18,38),(46,87),(93,137),(145,198)):
        ring_segment("Offene Quellfassung",1.17,1.59,.01,a,b,.30,TILE)
    ring_segment("Innere Quellkante",.94,1.20,.01,24,158,.084,STONE)
    for a in (24,72,105,159):
        phi=math.radians(a)
        x,y=1.37*math.cos(phi),1.37*math.sin(phi)
        kit.tube("Herabhängender Korallentrieb",[(x,y,.27),(x-.06,y,.49),(x+.13,y+.09,.60)],
                 [.065,.081,.017],"fundort_bluete",n=5)
        kit.tube("Dichte Korallenknospe",[(x,y,.30),(x+.08,y-.04,.51)],
                 [.067,.030],"fundort_koralle",n=6)
    kit.marker("koralle",(0,1.16,.52))
    finish("quelle","Seitlich geöffnete Quellfassung. Wasserfläche und Spiegelung beim Einbau ergänzen.")


def shrine():
    kit.start_part()
    kit.block("Schreinsockel",(0,1.27,.12),(2.52,1.06,.24),TILE)
    kit.block("Mittelsteg",(0,1.37,.41),(1.60,.78,.32),STONE,wear=.062)
    kit.tube("Schräger Votivstein",[(0,1.40,.53),(.02,1.41,1.24),(-.04,1.43,1.70)],
             [.50,.43,.27],STONE,n=7)
    kit.block("Petrolfarbene Votivtafel",(0,1.035,1.16),(.60,.11,.84),TILE,wear=.05)
    for side in (-1,1):
        kit.block("Schreinwange",(side*.83,1.43,.55),(.39,.55,.72),WALL)
        kit.tube("Zierstück",( (side*.82,1.22,.47),(side*.82,1.21,.85),(side*.81,1.20,1.09)),
                 [.075,.055,.049],METAL,n=7)
    kit.marker("laterne",(0,.93,1.29))
    finish("schrein","Eigenständiger Votivstein, klare Silhouette hinter einem freien Zugang.")


def camp():
    kit.start_part()
    plate("Teppich des Lagers",0,.45,2.52,1.51,.031)
    kit.block("Feuchtes Tuch",(0,.44,.037),(2.40,1.38,.05),"fundort_tuch",wear=.018)
    for x,y,z in ((-1.11,1.17,.48),(-.53,1.47,.36),(1.35,.86,.37)):
        kit.block("Steinkiste",(x,y,z*.5),(.66,.62,z),WALL,wear=.051)
        kit.block("Kistendeckel",(x+.02,y,z),(.73,.65,.099),STONE)
    kit.tube("Metallschale des Lagers",[(1.31,1.37,.033),(1.31,1.37,.29),(1.31,1.37,.39)],
             [.27,.18,.38],METAL,n=12)
    kit.marker("feuer",(1.31,1.37,.62))
    finish("lager","Abgelegtes Tuch und Kisten an der Rückseite. Gepäck lässt den Fußbereich frei.")


def preview():
    for index,key in enumerate(kit.PARTS):
        x,y=((-6.15,1.95),(0,1.95),(6.0,1.95),(-3.12,-2.62),(3.1,-2.62))[index]
        kit.place(key,x,y)
        m=kit.PARTS[key][2]["licht_marker"][0]
        a,b,c=m["position_m"]
        warm=m["art"]!="licht_koralle"
        kit.point(m["art"],(x+a,y+b,c),(1,.57,.27) if warm else (.33,.79,.87),190 if warm else 56,1.0)
    kit.mesh_obj("Vorschau Steinboden",[(-21,-18,-.021),(21,-18,-.021),(21,18,-.021),(-21,18,-.021)],
                 [(0,1,2,3)],TILE)
    c=bpy.data.cameras.new("Spielkamera");cam=bpy.data.objects.new("Spielkamera",c)
    bpy.context.collection.objects.link(cam);theta=math.radians(52)
    cam.location=(0,-22.6*math.cos(theta),22.6*math.sin(theta))
    cam.rotation_euler=(-cam.location).to_track_quat("-Z","Y").to_euler()
    c.sensor_fit="VERTICAL";c.sensor_height=24;c.lens=12/math.tan(math.radians(14))
    scene=bpy.context.scene
    scene.camera=cam;scene.render.engine="BLENDER_EEVEE"
    scene.render.resolution_x=1440;scene.render.resolution_y=810;scene.render.resolution_percentage=100
    scene.world.use_nodes=True;scene.world.node_tree.nodes["Background"].inputs["Color"].default_value=(.24,.32,.41,1)
    scene.world.node_tree.nodes["Background"].inputs["Strength"].default_value=.39
    lamp=bpy.data.lights.new("Kühles Streiflicht","AREA");lamp.energy=1600;lamp.color=(.57,.79,1);lamp.size=13
    ob=bpy.data.objects.new("Kühles Streiflicht",lamp);bpy.context.collection.objects.link(ob)
    ob.location=(-3,-1,8);ob.rotation_euler=(-ob.location).to_track_quat("-Z","Y").to_euler()
    scene.render.filepath=str(HERE/"fundorte_vorschau.png")
    for img in bpy.data.images:
        if img.source=="FILE":img.pack()
    bpy.ops.wm.save_as_mainfile(filepath=str(HERE/"fundorte.blend"))
    bpy.ops.render.render(write_still=True)
    print("PASS FUNDORTE",[(k,data[2]["dreiecke"]) for k,data in kit.PARTS.items()])


if __name__=="__main__":
    kit.reset()
    materials()
    ruin()
    altar()
    source()
    shrine()
    camp()
    preview()
