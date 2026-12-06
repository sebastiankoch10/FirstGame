"""Reproduce the forest style sample in Blender 5.3 and export its art kit."""

import importlib.util
import json
import math
from pathlib import Path
from random import Random
import sys

import bpy
from mathutils import Vector


BASE = Path(__file__).resolve().parents[1]
FORGE = BASE.parent / "level2" / "quellen" / "build_stilprobe.py"
SPEC = importlib.util.spec_from_file_location("schrein_werkbank", FORGE)
kit = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(kit)
kit.BASE = BASE
RNG = Random(606482)
QUICK = "--quick" in sys.argv

for folder in ("bausatz", "stilprobe", "quellen"):
    (BASE / folder).mkdir(exist_ok=True)


def use_material(name, cutout=False, emission=0):
    p = Path("materialien") / name / f"{name}_farbe.png"
    mat = kit.material(name, (.25, .26, .21), image=p, emission=emission)
    if cutout:
        nodes = mat.node_tree.nodes
        image = next(x for x in nodes if x.type == "TEX_IMAGE")
        image.interpolation = "Closest"
        mat.node_tree.links.new(image.outputs["Alpha"], nodes.get("Principled BSDF").inputs["Alpha"])
    return mat


def card(name, center, width, height, angle, mat, tilt=0):
    x, y, z = center
    along = Vector((math.cos(angle), math.sin(angle), 0)) * (width / 2)
    across = Vector((-math.sin(angle)*math.sin(tilt), math.cos(angle)*math.sin(tilt), math.cos(tilt))) * (height / 2)
    mid = Vector((x,y,z))
    vertices = [mid + a*along + b*across for a,b in ((-1,-1),(1,-1),(1,1),(-1,1))]
    ob = kit.mesh_obj(name, vertices, [(0,1,2,3)], mat)
    for i, uv in enumerate(((0,0),(1,0),(1,1),(0,1))):
        ob.data.uv_layers.active.data[i].uv = uv
    return ob


def lump(name, center, size, material):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2, radius=1)
    ob = bpy.context.object
    verts = []
    for v in ob.data.vertices:
        f = RNG.uniform(.88,1.12)
        verts.append(tuple(center[i] + v.co[i]*size[i]*f for i in range(3)))
    faces = [tuple(f.vertices) for f in ob.data.polygons]
    bpy.data.objects.remove(ob, do_unlink=True)
    ob = kit.mesh_obj(name, verts, faces, material)
    for face in ob.data.polygons:
        face.use_smooth = material.startswith("laub_")
    return ob


def finish(name, blockiert=True, schwingt=False, note="", bottom=True):
    # Some shapes are asymmetric. Keep their geometry seated at the part origin.
    vertices = [v for ob in kit.CURRENT for v in ob.data.vertices]
    low = min(v.co.z for v in vertices)
    if bottom:
        for v in vertices:
            v.co.z -= low
        for item in kit.MARKERS:
            item.location.z -= low
    for ob in kit.CURRENT:
        if any(mat.name=="rinde" for mat in ob.data.materials):
            for poly in ob.data.polygons:
                poly.use_smooth=True
    kit.finish_part(name, blockiert, schwingt, note)


def tree(name, tall=1, twist=1, vineyard=False):
    kit.start_part()
    bend = [(.0,.0,.27),(-.28*twist,.06,.82),(-.54*twist,.10,1.48),
            (-.44*twist,.17,2.06),(-.07*twist,.25,2.69),(.18*twist,.28,3.32),(.46*twist,.34,4.0)]
    bend = [(x,y,z*tall) for x,y,z in bend]
    kit.tube("Gewundener Hauptstamm",bend,[.62,.49,.40,.34,.27,.15,.045],"rinde",n=10)
    for i in range(7):
        angle = math.tau*i/7+.25
        x,y = math.cos(angle), math.sin(angle)
        kit.tube("Wurzelfuss",[(.16*x,.15*y,.6),(.6*x,.57*y,.30),(x,y,.15),(x*1.52,y*1.22,.065)],
                 [.24,.22,.11,.027],"rinde",n=6)
        if i%2==0:
            lump("Stein im Wurzelfuss",(1.12*x,.8*y,.17),(.26,.26,.18),"ruinenstein")
    for i,(start,length,height) in enumerate(((2,1.36,1.4),(3,1.75,1.5),(3,1.62,1.37),
                                               (4,1.23,.99),(4,1.43,1.04),(5,1.06,.64))):
        az = i*2.41 + .7
        u,v = math.cos(az), math.sin(az)
        x,y,z = bend[start]
        branch = [(x,y,z),(x+length*.32*u,y+length*.32*v,z+.46),
                  (x+length*.71*u,y+length*.71*v,z+height*.57),
                  (x+length*u,y+length*v,z+height)]
        kit.tube("Astgabel",branch,[.25,.18,.11,.025],"rinde",n=7)
        px,py,pz = branch[2]
        kit.tube("Seitenast",[(px,py,pz),(px+u*.36-v*.26,py+v*.36+u*.26,pz+.41),
                               (px+u*.46-v*.43,py+v*.46+u*.43,pz+.68)],[.10,.062,.015],"rinde",n=6)
    if vineyard:
        for i in range(8):
            z=.43+i*.27
            card("Roter Wein am Urbaum",(-.42+.2*math.sin(i*.65),-.43,z),.61,.62,(-.17+i*.15),"strauch_blatt")
    finish(name+"_stamm",note="Gewundener Stamm mit Astgabeln. Passende Krone ist separat.")

    kit.start_part()
    positions = [(-.08,.32,1.67),(-.78,.41,1.39),(.82,.09,1.32),(-1.61,.18,1.0),
                 (1.60,.31,.98),(.22,.96,1.32),(-.91,-.73,.90),(.72,-.74,.89),
                 (-.10,-1.16,.97),(-1.46,1.04,1.0),(1.34,.9,1.1),(0,.2,2.08)]
    leaf = name+"_blatt"
    for i,(x,y,z) in enumerate(positions):
        x*=1.08 if vineyard else 1
        z*=tall
        height=RNG.uniform(.32,.54)
        width=RNG.uniform(.58,.98)
        lump("Kronenpolster",(x,y,z),(width*.95,width*.79,height*.85),"laub_"+name)
        lump("Kleinere Blattmasse",(x-.37*math.cos(i),y-.23,z+.13),
             (width*.72,width*.57,height*.72),"laub_"+name)
        for az in (RNG.uniform(-.45,.45), RNG.uniform(.86,2.35)):
            card("Freigestellte Laubkante",(x,y-.33,z+.135),2.02*width,2.6*height,az,leaf,tilt=.72)
        card("Liegende Blattspitzen",(x-.14,y,z+.32),1.88*width,1.50*width,.5*i,leaf,tilt=1.34)
        card("Kleines Blattbüschel",(x+width*.59,y-.19,z+.27),width*.91,height*1.76,.9*i,leaf,tilt=.85)
    finish(name+"_krone",blockiert=False,schwingt=True,
           note="Geschlossene Laubpolster mit harten Blattkanten. Separat ausblendbar. Lokaler Ansatz unten; Vorschau-Offsets siehe Platzierung.")


def plants(name, mat, width, height):
    kit.start_part()
    for i in range(25):
        choose=math.tau*i/25
        reach=RNG.uniform(.08,.47)
        x=width*reach*math.sin(choose)
        y=width*reach*math.cos(choose)
        h=height*(1.0 if i==0 else RNG.uniform(.43,.88))
        card("Blattgruppe",(x,y,h/2),width*RNG.uniform(.44,.67),h,choose,mat)
    finish(name,blockiert=False,schwingt=True,note="Schwingende Blattflächen mit hartem Alpha; keine Kollision vorgeschlagen.")


def pillar():
    kit.start_part()
    stone = "ruinenstein"
    kit.block("Sockel",(0,0,.13),(1.24,1.12,.26),stone,wear=.056)
    kit.block("Untersims",(0,0,.34),(1.05,1,.16),stone)
    kit.ring("Profilring",.42,.51,.14,stone,n=18)
    kit.tube("Schaft bis zum Bruch",[(0,0,.56),(.01,0,1.64),(-.03,.01,2.57),(-.09,.03,2.86)],
             [.43,.39,.39,.36],stone,n=18)
    kit.ring("Oberer Ring",2.57,.46,.12,stone,n=16)
    kit.block("Bruchkeil",(-.22,.06,2.80),(.51,.56,.19),stone,wear=.035)
    for theta in (-math.pi/2, -math.pi*.16, math.pi*.08):
        points = []
        for i in range(23):
            t=i/22
            a=theta+.38*math.sin(t*math.tau*1.4)
            points.append((.401*math.cos(a),.401*math.sin(a),.81+1.53*t))
        kit.tube("Flaches Spiralrelief",points,[.022+.004*math.sin(i*.6) for i in range(23)],"pflaster",n=4)
    for i in range(4):
        card("Weinranke",(-.36-.04*i,-.435,.36+.34*i),.57,.65,.16,"strauch_blatt")
    finish("saeule_bruch",note="Drei-Meter-Bruch, umlaufendes Steinprofil und Spiralrelief.")


def ruin_wall():
    kit.start_part()
    rows = (4,4,4,3,2)
    for row,count in enumerate(rows):
        for col in range(count):
            if col==1 and 2<=row<=3:
                continue
            x = -1.08+col*.70+(row%2)*.08
            z = .29+row*.54
            size=(.70+RNG.uniform(-.06,.06),.61+RNG.uniform(-.09,.09),.55)
            kit.block("Verwitterter Mauerstein",(x,.02*math.sin(col+row),z),size,"ruinenstein",wear=.048)
    kit.block("Sturz fuer Fensternische",(-.34,0,2.42),(1.08,.73,.21),"ruinenstein",wear=.041)
    kit.block("Sohlbank der Fensternische",(-.36,-.09,1.08),(.81,.8,.18),"pflaster",wear=.034)
    for i in range(5):
        card("Rote Ranke an der Ruine",(1.10-.12*i,-.36,1.13+.23*i),.68,.64,.04,"strauch_blatt")
    finish("mauer_fenster",note="Unregelmäßiger Ruinenrand mit Fensternische und rotem Wein.")


def brazier():
    kit.start_part()
    stone="ruinenstein"
    kit.block("Fuss",(0,0,.13),(.96,.92,.26),stone,wear=.045)
    kit.block("Sockel",(0,0,.32),(.77,.74,.15),stone)
    kit.block("Wappentafel",(0,0,.80),(.66,.65,.86),stone,wear=.032)
    points=[(-.18,-.34,.90),(0,-.35,1.10),(.18,-.34,.90),(.13,-.34,.69),(0,-.35,.61),(-.13,-.34,.69),(-.18,-.34,.90)]
    kit.tube("Eigenes Rautenwappen",points,[.020]*len(points),"bronze",n=5)
    kit.block("Schalenstein",(0,0,1.27),(.84,.80,.16),stone)
    kit.ring("Schalenfuss",1.35,.33,.15,"bronze",n=16)
    n=24
    vertices=[]
    for z,rad in ((1.48,.29),(1.68,.58),(1.76,.67),(1.77,.61),(1.67,.51),(1.55,.18)):
        vertices += [(rad*math.cos(math.tau*j/n),rad*math.sin(math.tau*j/n),z) for j in range(n)]
    faces=[(i*n+j, i*n+(j+1)%n, (i+1)*n+(j+1)%n, (i+1)*n+j)
           for i in range(5) for j in range(n)]
    kit.mesh_obj("Offene Bronzeschale",vertices,faces,"schalenbronze")
    kit.ring("Glutbett",1.57,.28,.05,"glut",n=18)
    kit.marker("feuer",(0,0,2.12))
    finish("feuerschale",note="Wappensockel und offene Schale. Mit Pixel-Flamme etwa 2,5 m hoch.")


def floor_and_debris():
    kit.start_part()
    verts=[(-12+x*3,-7+y*1.75,0) for y in range(9) for x in range(9)]
    faces=[(j,j+1,j+10,j+9) for y in range(8) for j in range(y*9,y*9+8)]
    ob=kit.mesh_obj("Ebener Waldboden",verts,faces,"waldboden_erde")
    for loop in ob.data.loops:
        p=ob.data.vertices[loop.vertex_index].co
        ob.data.uv_layers.active.data[loop.index].uv=(p.x/8,p.y/8)
    finish("bodenprobe",False,note="Bodenausschnitt z=0. Das Spiel legt später seine eigene Materialkarte auf.")
    kit.start_part()
    for j in range(6):
        for i in range(5):
            if RNG.random()<.19 and (i in (0,4) or j in (0,5)):
                continue
            x=(i-2)*.60+(j%2)*.26+RNG.uniform(-.12,.12)
            y=(j-2.5)*.49+RNG.uniform(-.085,.085)
            hx=RNG.uniform(.22,.38)
            hy=RNG.uniform(.19,.28)
            v=[(x+cos*hx,y+sin*hy,z) for z in (0,RNG.uniform(.012,.036))
               for cos,sin in ((-.92,-.42),(-.65,-.95),(.49,-.91),(1,-.38),(.65,.94),(-.43,1))]
            faces=[(6,7,8,9,10,11)]+[(k,(k+1)%6,(k+1)%6+6,k+6) for k in range(6)]
            ob=kit.mesh_obj("Gebrochene flache Wegplatte",v,faces,"pflaster")
            kit.bevel(ob,.012)
    finish("plattenweg",False,note="Überreste gebrochener Platten im Erdweg, maximal 0,08 m hoch.")
    kit.start_part()
    lump("Schiefer Feldstein",(-.13,0,.52),(.93,.65,.53),"ruinenstein")
    lump("Bruchstück",(.55,-.33,.23),(.42,.34,.24),"ruinenstein")
    finish("fels",note="Kleinere gebrochene Steininsel.")
    kit.start_part()
    kit.tube("Ausgebrochener Stumpf",[(0,0,.10),(-.05,0,.44),(.06,-.02,.92)],[.42,.36,.33],"rinde",n=9)
    for i in range(5):
        a=i*math.tau/5
        x,y=math.cos(a),math.sin(a)
        kit.tube("Stumpfwurzel",[(x*.15,y*.2,.36),(x*.59,y*.53,.18),(x*.87,y*.72,.055)],[.17,.09,.019],"rinde",n=6)
    finish("baumstumpf",note="Flacher Stumpf mit Wurzelansätzen.")


def preview_flame():
    # Preview-only stand-in using the delivered pixel flame.
    proxy=bpy.data.images.load(str(BASE/"quellen/vorschau_flamme.png"),check_existing=True)
    mat=kit.material("Vorschau_pixel_flame",(1,.44,.07),emission=2.2)
    nodes=mat.node_tree.nodes
    tex=nodes.new("ShaderNodeTexImage");tex.image=proxy;tex.interpolation="Closest"
    mix=nodes.new("ShaderNodeMixRGB");mix.blend_type="MULTIPLY";mix.inputs[0].default_value=1
    mix.inputs[2].default_value=(1,.40,.035,1)
    links=mat.node_tree.links
    transparent=nodes.new("ShaderNodeBsdfTransparent")
    emitter=nodes.new("ShaderNodeEmission")
    emitter.inputs["Strength"].default_value=4.0
    cover=nodes.new("ShaderNodeMixShader")
    links.new(tex.outputs["Color"],mix.inputs[1])
    links.new(mix.outputs[0],emitter.inputs["Color"])
    links.new(tex.outputs["Alpha"],cover.inputs[0])
    links.new(transparent.outputs[0],cover.inputs[1])
    links.new(emitter.outputs[0],cover.inputs[2])
    links.new(cover.outputs[0],nodes.get("Material Output").inputs["Surface"])
    return mat.name


def mushrooms():
    kit.start_part()
    bunch = ((-.21,.06,1.30,.43),(.52,.12,.87,.35),(-.57,-.27,.68,.26),
             (.15,-.43,.59,.22),(.61,-.31,.45,.17),(-.82,.33,.50,.20))
    for index,(x,y,height,rad) in enumerate(bunch):
        sway=(-1)**index*rad*.28
        kit.tube("Gebogener Pilzstiel",[(x,y,.047),(x+sway*.37,y+.035,height*.60),
                                     (x+sway,y,height*.88)],[rad*.16,rad*.10,rad*.20],"pilzstiel",n=8)
        ring=16
        pts=[]
        for z,r in ((.83,.42),(.88,.97),(.93,1),(1.02,.72),(1.06,.29),(1.075,.032)):
            for i in range(ring):
                a=i*math.tau/ring
                flare=1+.09*math.sin(5*a+index)+.03*math.sin(3*a)
                pts.append((x+sway+math.cos(a)*rad*r*flare,y+math.sin(a)*rad*r*flare,
                            height*z+.055*math.cos(3*a)*rad))
        faces=[tuple(range(5*ring,6*ring))]
        for j in range(5):
            for i in range(ring):
                a,b=j*ring+i,j*ring+(i+1)%ring
                faces.append((a,b,b+ring,a+ring))
        ob=kit.mesh_obj("Asymmetrischer Mondpilzhut",pts,faces,"pilzhaut")
        ob.data.materials.append(kit.MATERIALS["pilzsaum"])
        for poly in ob.data.polygons:
            poly.material_index=1 if 1<=poly.index<=2*ring or poly.index in (55,69,76) else 0
            poly.use_smooth=True
        for i in range(8):
            a=i*math.tau/8
            px=x+sway+math.cos(a)*rad*.76
            py=y+math.sin(a)*rad*.76
            kit.tube("Leuchtende Lamelle",[(x+sway,y,height*.84),(px,py,height*.91)],
                     [.013,.015],"pilzsaum",n=4)
    kit.marker("pflanze",(-.2,-.18,.85))
    finish("mondpilze",False,note="Neue Landmarke. Groesse der Pilzgruppe nur am Rand einer Freiflaeche.")
    info=kit.PARTS["mondpilze"][2]
    info["licht_marker"][0].update(farbe_srgb=[.28,.82,.67],reichweite_m=2.5)
    p=BASE/"bausatz/mondpilze/mondpilze.json"
    p.write_text(json.dumps(info,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")


def setup():
    kit.reset()
    for name in ("waldboden_erde","waldboden_moos","waldboden_laub","weg_platten","rinde","laub_eiche",
                 "laub_ahorn","laub_urbaum","ruinenstein","pflaster","bronze","schalenbronze","glut",
                 "pilzhaut","pilzstiel","pilzsaum"):
        use_material(name,emission={"glut":.8,"pilzsaum":.86}.get(name,0))
    for name in ("eiche","ahorn","urbaum","farn","blumen","strauch","busch"):
        use_material(name+"_blatt",cutout=True)
    use_material("laub_decal",cutout=True)
    tree("eiche")
    tree("ahorn",.94,-1)
    tree("urbaum",.99,.85,True)
    for item in (("farn",1.82,1.26),("blumen",1.72,1.22),("strauch",1.87,1.48),("busch",1.88,1.29)):
        name,w,h=item
        plants(name,name+"_blatt",w,h)
    floor_and_debris()
    pillar()
    ruin_wall()
    brazier()
    mushrooms()


def render():
    placements = []
    hidden = []

    def at(name,x,y,z=0,turn=0,scale=1,hide=False):
        instance=kit.place(name,x,y,z,turn,scale)
        placements.append(dict(teil=name,position_m=[x,y,z],drehung_z_grad=turn,skalierung=[scale]*3,
                               krone_aus=hide))
        if hide:
            hidden.extend(ob for ob in instance.children if ob.type=="MESH")
        return instance

    at("bodenprobe",0,0)
    # Keep the far frame and the foreground margin on the same flat tile.
    kit.start_part()
    ground=kit.mesh_obj("Waldboden Umgebung",[(-32,-32,-.008),(32,-32,-.008),(32,32,-.008),(-32,32,-.008)],
                        [(0,1,2,3)],"waldboden_erde")
    for loop in ground.data.loops:
        p=ground.data.vertices[loop.vertex_index].co
        ground.data.uv_layers.active.data[loop.index].uv=(p.x/8,p.y/8)
    for x,y,z,d,scale in ((-.9,-5.46,.006,-30,.58),(.5,-2.55,.006,24,.82),(-.18,.34,.006,-19,1),
                          (-1.16,2.75,.006,19,.93),(-1.85,5.46,.006,-9,.76)):
        at("plattenweg",x,y,z,d,scale)
    at("saeule_bruch",-2.75,1.49,turn=7)
    at("mauer_fenster",1.54,3.83,turn=-9)
    at("feuerschale",1.67,.44,turn=-7)
    for kind,x,y,theta,hide in (("eiche",-5.4,1.5,13,False),("eiche",4.45,-1.14,-28,True),
                              ("ahorn",6.35,2.77,-11,False),("urbaum",-7.35,4.49,8,False)):
        at(kind+"_stamm",x,y,turn=theta)
        at(kind+"_krone",x,y,2.39 if kind=="eiche" else 2.31,theta,hide=hide)
    at("eiche_stamm",-6.54,-6.27,turn=115)
    for x,y,s in ((-3.54,-1.77,1),(3.04,2.45,.81),(-7,1.8,.57),(5.45,3.9,.63),(5,-4.65,.76)):
        at("fels",x,y,turn=RNG.randrange(360),scale=s)
    at("baumstumpf",3.42,-3.3,turn=18)
    for x,y,turn,scale in ((-4.81,-2.11,-8,1),(-4.42,-.50,35,.55),
                           (3.53,2.38,-11,.66),(6.1,-.28,7,.55)):
        at("mondpilze",x,y,turn=turn,scale=scale)
        p=kit.PARTS["mondpilze"][2]["licht_marker"][0]
        u,v,w=p["position_m"]
        a=math.radians(turn)
        light=(x+(u*math.cos(a)-v*math.sin(a))*scale,
               y+(u*math.sin(a)+v*math.cos(a))*scale,w*scale)
        kit.point("Mondpilz – kühles Licht",light,
                  (.23,.85,.67),80*scale,.92)
    for item,x,y,s in (("farn",-3.63,-3,.82),("farn",2.54,-1.98,.83),("farn",-3.99,2.05,.81),
                     ("farn",5.2,.9,.80),("blumen",-3.02,.42,.71),("blumen",3.33,-.55,.69),
                     ("blumen",6.09,4.47,.73),("strauch",-2.09,1.48,1),("strauch",2.66,1.34,.84),
                     ("strauch",5.58,2.33,.81),("busch",-3.46,-.04,.81),("busch",4.53,1.55,1),
                     ("busch",-5.64,4,.75),("busch",3.44,-4,.71)):
        at(item,x,y,turn=RNG.randrange(-65,65),scale=s)
    for i in range(40):
        x,y=RNG.uniform(-9.8,9.8),RNG.uniform(-6.4,6.45)
        a=RNG.uniform(.24,.74)
        card("Vorhandenes Herbstlaub",(x,y,.018+i*.00008),a,a,RNG.uniform(0,math.tau),"laub_decal",math.pi/2)
    flame=preview_flame()
    card("Vorschau Flamme, vorhandenes Sprite",(1.67,.15,2.49),.69,1.08,0,flame)
    marker=kit.PARTS["feuerschale"][2]["licht_marker"][0]["position_m"]
    kit.point("Warmes Feuer",(1.67+marker[0],.44+marker[1],marker[2]),(1,.51,.19),372,1.35)

    material=kit.material("Massfigur",(0.55,.44,.30),emission=.14)
    verts=[(-.22,0,0),(.22,0,0),(.24,0,.55),(.29,0,1.04),(.16,0,1.29),(.14,0,1.60),
           (.03,0,1.67),(-.15,0,1.58),(-.17,0,1.29),(-.28,0,1.04),(-.22,0,.56)]
    kit.mesh_obj("Flache Massfigur 1.67m",verts,[tuple(range(len(verts)))],material.name)
    for name,pos,energy,radius,color in (
        ("Diffuse Nacht",(-1,-.8,13),3160,22,(.67,.73,.77)),
        ("Sanftes Wald-Gegenlicht",(7,5,8),490,10,(.51,.64,.77)),
    ):
        data=bpy.data.lights.new(name,"AREA");data.energy=energy;data.color=color;data.size=radius
        obj=bpy.data.objects.new(name,data);bpy.context.collection.objects.link(obj)
        obj.location=pos;obj.rotation_euler=(Vector((0,0,0))-obj.location).to_track_quat("-Z","Y").to_euler()
    cx=bpy.data.cameras.new("Spielkamera 28 Grad")
    camera=bpy.data.objects.new("Spielkamera",cx);bpy.context.collection.objects.link(camera)
    theta=math.radians(52)
    camera.location=Vector((0,-22.6*math.cos(theta),22.6*math.sin(theta)))
    camera.rotation_euler=(-camera.location).to_track_quat("-Z","Y").to_euler()
    cx.sensor_fit="VERTICAL";cx.sensor_height=24;cx.lens=12/math.tan(math.radians(14))
    cx.dof.use_dof=True;cx.dof.focus_distance=22.6;cx.dof.aperture_fstop=1.4
    scene=bpy.context.scene
    scene.render.engine="BLENDER_EEVEE";scene.camera=camera
    scene.render.resolution_x=960 if QUICK else 1920
    scene.render.resolution_y=540 if QUICK else 1080
    scene.render.resolution_percentage=100
    scene.render.image_settings.file_format="PNG"
    scene.world.use_nodes=True
    bg=scene.world.node_tree.nodes.get("Background")
    bg.inputs["Color"].default_value=(.165,.199,.21,1)
    bg.inputs["Strength"].default_value=.33
    scene.view_settings.view_transform="AgX"
    scene.view_settings.look="AgX - Medium High Contrast"
    scene.render.filepath=str(BASE/"stilprobe/vorschau_1.png")
    for image in bpy.data.images:
        if image.source=="FILE":
            image.pack()
    bpy.ops.wm.save_as_mainfile(filepath=str(BASE/"quellen/stilprobe.blend"))
    counts=[]
    for i in (1,2):
        if i==2:
            for obj in hidden:
                obj.hide_render=True
        counts.append(sum(len(poly.vertices)-2 for ob in scene.objects if ob.type=="MESH" and not ob.hide_render
                          for poly in ob.data.polygons))
        scene.render.filepath=str(BASE/f"stilprobe/vorschau_{i}.png")
        bpy.ops.render.render(write_still=True)
    info=dict(blender=bpy.app.version_string,kamera=dict(fov_vertikal_grad=28,neigung_grad=52,abstand_m=22.6,
                 position_m=list(camera.location),ziel_m=[0,0,0]),figurenmass_m=1.67,
              dreiecke_pro_ansicht=counts,teile={k:p[2] for k,p in kit.PARTS.items()},
              platzierungen=placements,krone_aus_objekte=len(hidden),format=[scene.render.resolution_x,scene.render.resolution_y])
    (BASE/"stilprobe/pruefung.json").write_text(json.dumps(info,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    assert max(counts)<=150000
    print("PASS WALD STILPROBE",len(kit.PARTS),counts)


if __name__=="__main__":
    setup()
    render()
