"""Build the dry temple courtyard style sample in Blender 5.3."""

import importlib.util
import json
import math
from pathlib import Path
from random import Random
import sys

import bpy
from mathutils import Vector


ROOT=Path(__file__).resolve().parents[1]
WORLDS=ROOT.parent
SPEC=importlib.util.spec_from_file_location("schrein_werkbank",WORLDS/"level2/quellen/build_stilprobe.py")
kit=importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(kit)
kit.BASE=ROOT
RNG=Random(81206)
STONE="kalkstein_hoch"
DARK="kalkstein_dunkel"
TRIM="tempel_bronze"

for folder in ("bausatz","stilprobe","quellen"):
    (ROOT/folder).mkdir(exist_ok=True)


def plane(name,w,h,z,mat,n=1,texture_tile=1):
    verts=[(-w/2+x*w/n,-h/2+y*h/n,z) for y in range(n+1) for x in range(n+1)]
    faces=[(j,j+1,j+n+2,j+n+1) for i in range(n) for j in range(i*(n+1),i*(n+1)+n)]
    ob=kit.mesh_obj(name,verts,faces,mat)
    for loop in ob.data.loops:
        p=ob.data.vertices[loop.vertex_index].co
        uv=(p.x/8,p.y/8) if texture_tile is None else ((p.x/w+.5)*texture_tile,(p.y/h+.5)*texture_tile)
        ob.data.uv_layers.active.data[loop.index].uv=uv
    return ob


def materials():
    for name in (STONE,DARK,TRIM,"hofpflaster","siegel"):
        m=kit.material(name,(.32,.30,.24),image=Path("materialien")/name/(name+"_farbe.png"))
        if name=="siegel":
            tex=next(n for n in m.node_tree.nodes if n.type=="TEX_IMAGE")
            m.node_tree.links.new(tex.outputs["Alpha"],m.node_tree.nodes.get("Principled BSDF").inputs["Alpha"])


def altar_floor():
    kit.start_part()
    plane("Ebener Hofboden",24,14,0,"hofpflaster",8,None)
    kit.finish_part("hofprobe",False,note="Vorschaufläche, begehbarer Boden auf z=0.")
    kit.start_part()
    plane("Siegelgravur",6.4,6.4,0,"siegel",6)
    kit.finish_part("bodensiegel",False,note="Flache und bewusst gedämpfte Einlegearbeit. Eigenes Vogel- und Tormotiv.")


def shaft(x,y,h):
    kit.block("Sockel",(x,y,.15),(1.32,1.32,.30),DARK,wear=.056)
    kit.block("Fussprofil",(x,y,.37),(1.16,1.14,.14),STONE,wear=.042)
    kit.block("Untersims",(x,y,.5),(.96,.97,.12),STONE,wear=.025)
    sections=(.56,.63,h*.54,h-.67,h-.58)
    n=26
    verts=[]
    for i,z in enumerate(sections):
        for j in range(n):
            rad=(.47-i*.017)*(.88 if j%2 else 1)
            a=math.tau*j/n
            verts.append((x+rad*math.cos(a),y+rad*math.sin(a),z))
    faces=[(i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j)
           for i in range(len(sections)-1) for j in range(n)]
    kit.mesh_obj("Kannelierter Schaft",verts,faces,STONE)
    for j in range(5):
        px=x+(j-2)*.128
        kit.tube("Spiralkerbe",[(px-.081,y-.444,.78),(px+.074,y-.424,.94),
                                (px+.081,y-.42,1.11),(px-.069,y-.432,1.22)],
                 [.015,.017,.016,.009],TRIM,n=4)
    kit.block("Kapitell",(x,y,h-.44),(1.12,1.09,.30),STONE,wear=.057)
    kit.block("Gesims",(x,y,h-.18),(1.29,1.23,.25),DARK,wear=.036)


def colonnade():
    kit.start_part()
    for x in (-2.72,2.72):
        shaft(x,0,3.98)
    # An upper arch courses along the wall line, open all the way through.
    inner,outer=2.27,2.73
    for i in range(13):
        a=i*math.pi/13+.012
        b=(i+1)*math.pi/13-.012
        verts=[(math.cos(t)*r,y,3.57+math.sin(t)*r) for y in (-.43,.43)
               for r,t in ((inner,a),(outer,a),(outer,b),(inner,b))]
        faces=[(0,3,2,1),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)]
        brick=kit.mesh_obj("Bogenkeil",verts,faces,STONE if i%3 else DARK)
        if i%2==0:
            kit.bevel(brick,.043)
    kit.block("Schlussstein",(0,-.06,5.87),(.58,1.02,.66),STONE,wear=.07)
    kit.finish_part("saeulengang",note="Lichte Weite 4,54 m am Bogen, offener Durchblick.")


def wall():
    kit.start_part()
    for side in (-1,1):
        for row in range(5):
            for col in range(2):
                x=side*(1.13+col*.70)+(row%2-.5)*.11
                kit.block("Nischenwange",(x,.10,.30+.56*row),(.80,.68,.59),STONE,wear=.056)
    for row in range(5):
        kit.block("Nischenrueckwand",(0,.42,.29+.57*row),(1.51,.27,.58),DARK,wear=0)
    kit.block("Sturz",(0,-.03,3.16),(3.96,.79,.43),STONE,wear=.058)
    kit.block("Obere Steinleiste",(0,0,3.43),(4.03,.82,.16),DARK,wear=.026)
    kit.block("Nischenbank",(0,-.12,.73),(1.68,.78,.21),STONE,wear=.041)
    kit.block("Nischenentwurf",(0,.26,1.65),(.68,.1,1.50),TRIM,wear=.08)
    kit.marker("kerze",(0,-.16,.98))
    kit.finish_part("nischenwand",note="Nische mit Metallplatte und Marker an der Kerzenbank.")


def stair():
    kit.start_part()
    for i in range(5):
        z=.18+i*.22
        kit.block("Treppentritt",(0,-.84+i*.46,z/2),(2.9,.75,z),STONE,wear=.048)
    for side in (-1,1):
        for i in range(3):
            z=.37+i*.40
            kit.block("Randwange",(1.62*side,-.63+i*.77,z/2),(.46,.79,z),DARK)
    kit.finish_part("treppenfront",note="Treppenfront als Kulisse außerhalb der begehbaren Ebene.")


def statue():
    kit.start_part()
    kit.block("Statue Sockel",(0,0,.18),(1.52,1.30,.36),DARK,wear=.086)
    kit.block("Sockelprofil",(0,0,.41),(1.21,1,.14),STONE)
    kit.tube("Verwitterter Mantel",[(0,0,.46),(-.07,0,.95),(-.06,.02,1.76),
                                   (0,.05,2.30)],[.51,.497,.364,.31],STONE,n=11)
    kit.tube("Mantelkragen",[(0,0,2.14),(.01,.05,2.34),(.03,.07,2.47)],
             [.43,.43,.27],DARK,n=11)
    kit.tube("Steinhelm",[(.03,.03,2.36),(.01,.03,2.66),(.03,.05,2.90),(.02,.07,2.98)],
             [.25,.33,.31,.10],STONE,n=12)
    kit.block("Schmale Visiernut",(0,-.279,2.691),(.39,.047,.052),DARK,wear=.009)
    for side in (-1,1):
        kit.tube("Unterarm des steinernen Waechters",[(side*.22,.01,2.26),(side*.46,-.08,1.96),
                                                     (side*.33,-.37,1.64),(side*.11,-.46,1.56)],
                  [.24,.21,.17,.13],STONE,n=8)
    kit.tube("Prozessionsstab",[(.04,-.48,.57),(.04,-.48,1.49),(.04,-.48,2.05)],[.07,.063,.078],TRIM,n=8)
    kit.block("Vogelmarke",(.04,-.48,2.16),(.38,.11,.21),TRIM,wear=.03)
    kit.finish_part("torwaechter",note="Verwandte Formensprache zur Statue des versunkenen Tempels.")


def root_break():
    # Paint the walkable break as a low roofless relief including real cracks.
    kit.start_part()
    for i in range(7):
        x=-.94+i*.26
        y=-.35+.3*math.sin(i*.62)
        p=[(x-.19,y+.14,0),(x+.18,y+.15,0),(x+.23,y-.10,0),(x+.03,y-.21,0),
           (x-.188,y+.143,.056),(x+.18,y+.15,.032),(x+.23,y-.10,.068),(x+.03,y-.21,.018)]
        kit.mesh_obj("Loser Pflasterbruch",p,[(0,2,1),(0,3,2),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],DARK)
    # Tapered cross-sections, flattened after modeling to stay within the walkable relief.
    ob=kit.tube("Flache freigelegte Wurzel",[(-1.3,-.17,.08),(-.73,.14,.10),(-.34,.09,.13),
                                            (.2,.17,.12),(.63,.05,.058),(1.21,.22,.031)],
                [.16,.14,.104,.079,.047,.018],TRIM,n=8)
    for v in ob.data.vertices:
        v.co.z=max(0,min(.145,v.co.z))
    kit.finish_part("wurzelbruch",False,note="Kein Podest. Das Relief bleibt insgesamt unter 0,15 m.")


def stump():
    kit.start_part()
    kit.block("Stumpfsockel",(0,0,.13),(1.22,1.10,.26),DARK,wear=.071)
    kit.tube("Saulenbruch",[(0,0,.25),(.025,0,.64),(-.14,.01,1.12)],[.47,.40,.36],STONE,n=18)
    kit.block("Abgesplittertes Fragment",(.53,-.42,.18),(.37,.45,.36),STONE,wear=.078)
    kit.finish_part("saeulenstumpf",note="Niedriges Vordergrundteil unter 1,2 m.")


def import_part(world, key, location, angle=0, scale=1):
    folder=WORLDS/world/"bausatz"/key
    old=set(bpy.data.objects)
    bpy.ops.wm.obj_import(filepath=str(folder/(key+".obj")),forward_axis="Y",up_axis="Z")
    incoming=set(bpy.data.objects)-old
    pivot=bpy.data.objects.new(world+"/"+key,None)
    bpy.context.collection.objects.link(pivot)
    pivot.location=location;pivot.rotation_euler.z=math.radians(angle);pivot.scale=(scale,)*3
    for ob in incoming:
        ob.parent=pivot
    return json.loads((folder/(key+".json")).read_text(encoding="utf-8"))


def flame(loc):
    mat=kit.MATERIALS.get("Vorschauflamme")
    if not mat:
        mat=kit.material("Vorschauflamme",(1,.33,.024),emission=2.5)
        nt=mat.node_tree
        pic=nt.nodes.new("ShaderNodeTexImage")
        pic.image=bpy.data.images.load(str(WORLDS/"level1/quellen/vorschau_flamme.png"),check_existing=True)
        pic.interpolation="Closest"
        mix=nt.nodes.new("ShaderNodeMixRGB");mix.blend_type="MULTIPLY";mix.inputs[0].default_value=1
        mix.inputs[2].default_value=(1,.45,.034,1)
        bs=nt.nodes.get("Principled BSDF")
        nt.links.new(pic.outputs["Color"],mix.inputs[1]);nt.links.new(mix.outputs[0],bs.inputs["Base Color"])
        nt.links.new(mix.outputs[0],bs.inputs["Emission Color"]);nt.links.new(pic.outputs["Alpha"],bs.inputs["Alpha"])
    x,y,z=loc
    ob=kit.mesh_obj("Vorhandener Pixeleffekt Feuer",[(x-.37,y-.15,z-.04),(x+.37,y-.15,z-.04),
                                                   (x+.37,y-.15,z+.9),(x-.37,y-.15,z+.9)],[(0,1,2,3)],mat.name)
    for i,p in enumerate(((0,0),(1,0),(1,1),(0,1))):
        ob.data.uv_layers.active.data[i].uv=p


def fallen_leaves(x,y,size,angle):
    key="Vorhandenes Herbstlaub"
    mat=kit.MATERIALS.get(key)
    if not mat:
        mat=kit.material(key,(.12,.09,.04))
        nt=mat.node_tree
        pic=nt.nodes.new("ShaderNodeTexImage")
        pic.image=bpy.data.images.load(str(WORLDS/"level1/materialien/laub_decal/laub_decal_farbe.png"),check_existing=True)
        pic.interpolation="Closest"
        bs=nt.nodes.get("Principled BSDF")
        nt.links.new(pic.outputs["Color"],bs.inputs["Base Color"])
        nt.links.new(pic.outputs["Alpha"],bs.inputs["Alpha"])
    points=[]
    v=math.radians(angle)
    for u,w in ((-.5,-.5),(.5,-.5),(.5,.5),(-.5,.5)):
        points.append((x+size*(u*math.cos(v)-w*math.sin(v)),y+size*(u*math.sin(v)+w*math.cos(v)),.014))
    ob=kit.mesh_obj("Vorschau Laub",points,[(0,1,2,3)],key)
    for i,p in enumerate(((0,0),(1,0),(1,1),(0,1))):
        ob.data.uv_layers.active.data[i].uv=p


def render():
    placements=[]
    def at(name,x,y,z=0,turn=0,scale=1,world=None):
        if world:
            data=import_part(world,name,(x,y,z),turn,scale)
        else:
            kit.place(name,x,y,z,turn,scale)
            data=kit.PARTS[name][2]
        placements.append(dict(teil=f"{world}/{name}" if world else name,
                               position_m=[x,y,z],drehung_z_grad=turn,skalierung=[scale]*3))
        for m in data["licht_marker"]:
            mx,my,mz=m["position_m"]
            cos,sin=math.cos(math.radians(turn)),math.sin(math.radians(turn))
            point=(x+(mx*cos-my*sin)*scale,y+(mx*sin+my*cos)*scale,z+mz*scale)
            fire=m["art"]=="licht_feuer"
            kit.point("Feuer" if fire else "Kerzenlicht",point,(1,.48,.15),535 if fire else 78,1.6 if fire else .58)
            if fire:
                flame(point)
    at("hofprobe",0,0)
    kit.start_part()
    plane("Hof-Grund weitergeführt",70,70,-.012,"hofpflaster",1,None)
    at("bodensiegel",0,-.76,.008)
    at("wurzelbruch",2.02,.92,.012,27)
    at("saeulengang",-5.59,.66,turn=17)
    at("nischenwand",1.45,4.42,turn=-6)
    at("treppenfront",5.55,3.29,turn=-14)
    at("torwaechter",-3.25,2.18,turn=13)
    at("saeulenstumpf",-5.10,-4.55,turn=27)
    at("saeulenstumpf",6.83,-2.16,turn=-31,scale=.9)
    at("feuerschale",2.50,-.29,world="level1")
    at("feuerschale",-3.67,-1.58,world="level1")
    at("ahorn_stamm",6.85,3.68,turn=5,scale=.91,world="level1")
    at("ahorn_krone",6.85,3.68,2.12,turn=5,scale=.91,world="level1")
    at("strauch",4.72,4.60,turn=-9,scale=.72,world="level1")
    at("farn",-5.17,3.08,turn=12,scale=.65,world="level1")
    at("fels",5.42,2.35,turn=24,scale=.85,world="level1")
    for anchor_x,anchor_y in ((-6.2,1.55),(-4.4,-3.96),(5.75,2.40),(4.5,4.24),(6.0,-2.62)):
        for i in range(7):
            fallen_leaves(anchor_x+RNG.uniform(-.88,.88),anchor_y+RNG.uniform(-.89,.90),
                          RNG.uniform(.35,.76),RNG.randrange(360))
    mat=kit.material("Massfigur",(0.55,.44,.30),emission=.14)
    fig=[(-.22,0,0),(.22,0,0),(.23,0,.53),(.28,0,1.04),(.16,0,1.30),(.15,0,1.59),
         (.02,0,1.67),(-.15,0,1.58),(-.17,0,1.29),(-.27,0,1.04),(-.21,0,.56)]
    kit.mesh_obj("Flache Massfigur 1.67m",fig,[tuple(range(len(fig)))],mat.name)
    for name,pos,energy,radius,color in (
      ("Kühles Nachtlicht",(-1,-1,12),2350,18,(.61,.66,.77)),
      ("Hoflicht von Norden",(6,7,8),790,10,(.51,.64,.92)),
    ):
        data=bpy.data.lights.new(name,"AREA");data.energy=energy;data.color=color;data.size=radius
        ob=bpy.data.objects.new(name,data);bpy.context.collection.objects.link(ob)
        ob.location=pos;ob.rotation_euler=(-ob.location).to_track_quat("-Z","Y").to_euler()
    c=bpy.data.cameras.new("Spielkamera");cam=bpy.data.objects.new("Spielkamera",c)
    bpy.context.collection.objects.link(cam)
    theta=math.radians(52);cam.location=(0,-22.6*math.cos(theta),22.6*math.sin(theta))
    cam.rotation_euler=(-cam.location).to_track_quat("-Z","Y").to_euler()
    c.sensor_fit="VERTICAL";c.sensor_height=24;c.lens=12/math.tan(math.radians(14))
    c.dof.use_dof=True;c.dof.focus_distance=22.6;c.dof.aperture_fstop=1.5
    scene=bpy.context.scene
    scene.camera=cam;scene.render.engine="BLENDER_EEVEE"
    scene.render.resolution_x=960 if "--quick" in sys.argv else 1920
    scene.render.resolution_y=540 if "--quick" in sys.argv else 1080
    scene.render.resolution_percentage=100
    scene.world.use_nodes=True
    bg=scene.world.node_tree.nodes.get("Background")
    bg.inputs["Color"].default_value=(.16,.19,.25,1)
    bg.inputs["Strength"].default_value=.31
    scene.view_settings.view_transform="AgX"
    scene.view_settings.look="AgX - Medium High Contrast"
    scene.render.image_settings.file_format="PNG"
    scene.render.filepath=str(ROOT/"stilprobe/vorschau_1.png")
    for img in bpy.data.images:
        if img.source=="FILE":img.pack()
    bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/"quellen/stilprobe.blend"))
    bpy.ops.render.render(write_still=True)
    count=sum(len(p.vertices)-2 for ob in scene.objects if ob.type=="MESH" and not ob.hide_render for p in ob.data.polygons)
    assert count <= 150000
    info=dict(blender=bpy.app.version_string,kamera=dict(fov_vertikal_grad=28,neigung_grad=52,abstand_m=22.6),
              figurenmass_m=1.67,dreiecke=count,teile={k:v[2] for k,v in kit.PARTS.items()},platzierungen=placements,
              format=[scene.render.resolution_x,scene.render.resolution_y])
    (ROOT/"stilprobe/pruefung.json").write_text(json.dumps(info,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    print("PASS TEMPEL STILPROBE",len(kit.PARTS),count)


if __name__=="__main__":
    kit.reset()
    materials()
    altar_floor()
    colonnade()
    wall()
    stair()
    statue()
    root_break()
    stump()
    render()
