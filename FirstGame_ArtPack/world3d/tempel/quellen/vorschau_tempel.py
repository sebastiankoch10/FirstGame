"""Render the gateway, stair and playable camera views of the authored temple."""

import json
import math
import os
from pathlib import Path
import sys

import bpy
from mathutils import Vector

sys.path.insert(0,str(Path(__file__).parent))
import build_stilprobe_tempel as temple


ROOT=temple.ROOT
TEMP=Path(os.environ["TEMP"])/"FirstGame-TempelBausatz-Panels"
FIGURE=[(-.23,0,0),(.23,0,0),(.24,0,.51),(.29,0,1.05),(.17,0,1.28),(.16,0,1.56),
        (.04,0,1.67),(-.15,0,1.57),(-.17,0,1.29),(-.29,0,1.05),(-.22,0,.53)]


def part_folder(key):
    world,separator,name=key.partition("/")
    return (ROOT.parent/world if separator else ROOT)/"bausatz"/(name if separator else world)


def surface_material(name,path,water=False):
    mat=bpy.data.materials.new(name);mat.use_nodes=True
    nt=mat.node_tree;bs=nt.nodes["Principled BSDF"]
    tex=nt.nodes.new("ShaderNodeTexImage")
    tex.image=bpy.data.images.load(str(path),check_existing=True)
    if water:
        opacity=nt.nodes.new("ShaderNodeMath");opacity.operation="MULTIPLY";opacity.inputs[1].default_value=.51
        nt.links.new(tex.outputs["Color"],opacity.inputs[0]);nt.links.new(opacity.outputs[0],bs.inputs["Alpha"])
        water_finish(nt,bs)
    else:
        bs.inputs["Roughness"].default_value=.88
        nt.links.new(tex.outputs["Color"],bs.inputs["Base Color"])
    return mat


def water_finish(nt,bs):
    bs.inputs["Base Color"].default_value=(.031,.137,.157,1)
    bs.inputs["Roughness"].default_value=.18
    bs.inputs["Metallic"].default_value=.27
    coord=nt.nodes.new("ShaderNodeTexCoord")
    noise=nt.nodes.new("ShaderNodeTexNoise");noise.inputs["Scale"].default_value=1.35
    nt.links.new(coord.outputs["Object"],noise.inputs["Vector"])
    bump=nt.nodes.new("ShaderNodeBump");bump.inputs["Strength"].default_value=.24;bump.inputs["Distance"].default_value=.06
    nt.links.new(noise.outputs["Fac"],bump.inputs["Height"]);nt.links.new(bump.outputs["Normal"],bs.inputs["Normal"])


def floor_patch(name,bounds,z,mat,uv_span):
    x0,y0,x1,y1=bounds
    pts=[(x0,y0,z),(x1,y0,z),(x1,y1,z),(x0,y1,z)]
    mesh=bpy.data.meshes.new(name);mesh.from_pydata(pts,[],[(0,1,2,3)])
    mesh.materials.append(mat)
    width,depth=uv_span
    uv=mesh.uv_layers.new()
    for i,(x,y,_) in enumerate(pts):
        uv.data[i].uv=(x/width+.5,y/depth+.5)
    ob=bpy.data.objects.new(name,mesh);bpy.context.scene.collection.objects.link(ob)


def point(name,location,color,energy,radius):
    data=bpy.data.lights.new(name,"POINT");data.energy=energy;data.color=color;data.shadow_soft_size=radius
    data.use_shadow=False
    obj=bpy.data.objects.new(name,data);bpy.context.scene.collection.objects.link(obj);obj.location=location
    return obj


def lights_and_flames(placed,add_flames=True):
    scene=bpy.context.scene
    library={}
    for key in sorted({p["teil"] for p in placed}):
        folder=part_folder(key);name=folder.name
        old=set(bpy.data.objects)
        bpy.ops.wm.obj_import(filepath=str(folder/(name+".obj")),forward_axis="Y",up_axis="Z")
        coll=bpy.data.collections.new(key);coll.use_fake_user=True
        for ob in set(bpy.data.objects)-old:
            for previous in list(ob.users_collection):
                previous.objects.unlink(ob)
            coll.objects.link(ob)
        library[key]=(coll,json.loads((folder/(name+".json")).read_text(encoding="utf-8")))
    lights=[]
    for p in placed:
        key=p["teil"]
        collection,info=library[key]
        ob=bpy.data.objects.new(key,None);scene.collection.objects.link(ob)
        ob.instance_type="COLLECTION";ob.instance_collection=collection
        ob.location=p["position_m"];ob.scale=p["skalierung"]
        angle=math.radians(p["drehung_z_grad"]);ob.rotation_euler.z=angle
        ob["krone"]=p.get("ausblendbar",False)
        for marker in info["licht_marker"]:
            mx,my,mz=[a*b for a,b in zip(marker["position_m"],ob.scale)]
            position=ob.location+Vector((mx*math.cos(angle)-my*math.sin(angle),mx*math.sin(angle)+my*math.cos(angle),mz))
            kind=marker["art"]
            lit={"licht_feuer":((1,.52,.23),410,.91),"licht_kerze":((1,.57,.28),35,.44),
                 "licht_koralle":((.22,.81,.65),360,.84),"licht_pflanze":((.29,.70,.61),94,.57)}[kind]
            lights.append(point(kind,position,lit[0],lit[1],lit[2]))
            if add_flames and kind in ("licht_feuer","licht_kerze"):
                before=set(bpy.data.objects)
                temple.flame(position)
                flame=(set(bpy.data.objects)-before).pop()
                scale=.36 if key=="tor_aussen" else .31 if kind=="licht_kerze" else .72
                for v in flame.data.vertices:
                    v.co=position+(v.co-position)*scale
    return lights


def camera_scene():
    temple.kit.reset()
    temple.kit.MATERIALS.clear()
    scene=bpy.context.scene
    camera=bpy.data.objects.new("Spielkamera",bpy.data.cameras.new("Spielkamera"))
    scene.collection.objects.link(camera);scene.camera=camera
    camera.data.sensor_fit="VERTICAL";camera.data.sensor_height=24
    camera.data.lens=12/math.tan(math.radians(14))
    moon=bpy.data.objects.new("Diffuses Mondlicht",bpy.data.lights.new("Diffuses Mondlicht","SUN"))
    scene.collection.objects.link(moon);moon.data.energy=2.24;moon.data.color=(.73,.80,.94);moon.data.angle=.55
    moon.rotation_euler=(.39,-.27,.12)
    actor=bpy.data.meshes.new("Maßfigur 1,67 m");actor.from_pydata(FIGURE,[],[tuple(range(len(FIGURE)))])
    scale=bpy.data.objects.new("Maßfigur 1,67 m",actor);scene.collection.objects.link(scale)
    mat=bpy.data.materials.new("Maßfigur");mat.diffuse_color=(.62,.50,.31,1);actor.materials.append(mat)
    scene.render.engine="BLENDER_EEVEE";scene.eevee.taa_render_samples=24
    scene.render.resolution_x=1440;scene.render.resolution_y=810;scene.render.resolution_percentage=100
    scene.render.image_settings.file_format="PNG"
    scene.view_settings.view_transform="AgX"
    scene.view_settings.look="AgX - Medium High Contrast"
    scene.world.use_nodes=True
    bg=scene.world.node_tree.nodes["Background"];bg.inputs["Color"].default_value=(.13,.185,.24,1);bg.inputs["Strength"].default_value=.43
    return scene,camera,scale


def image(scene,camera,actor,target,foot,lights,file):
    target=Vector(target);actor.location=foot
    theta=math.radians(52);camera.location=target+Vector((0,-22.6*math.cos(theta),22.6*math.sin(theta)))
    camera.rotation_euler=(target-camera.location).to_track_quat("-Z","Y").to_euler()
    for light in lights:
        light.hide_render=(light.location-target).length>14.2
    for piece in scene.objects:
        if piece.get("krone"):
            delta=piece.location-Vector(foot)
            piece.hide_render=abs(delta.x)<2.35 and -3.2<delta.y<.8 and delta.z<5
    scene.render.filepath=str(file)
    bpy.ops.render.render(write_still=True)


def subterranean_water(bounds,z):
    mat=bpy.data.materials.new("Wasser am Treppenfuß");mat.use_nodes=True
    nt=mat.node_tree;bs=nt.nodes["Principled BSDF"]
    water_finish(nt,bs)
    bs.inputs["Alpha"].default_value=.77
    bs.inputs["Emission Color"].default_value=(.03,.22,.17,1)
    bs.inputs["Emission Strength"].default_value=.28
    floor_patch("Unteres Wasser",bounds,z,mat,(85.333,85.333))


def main_views():
    scene,camera,actor=camera_scene()
    data=json.loads((ROOT/"platzierung.json").read_text(encoding="utf-8"))
    plan=json.loads((ROOT/data["grundriss"]).read_text(encoding="utf-8-sig"))
    w,h=plan["groesse"];span=(w,h)
    surface=surface_material("Platzierte Bodenmischung",TEMP/"tempel_albedo.png")
    x0,y0,x1,y1=data["bodenoeffnungen"][0]["rechteck"]
    for bounds in ((-w/2,-h/2,x0,h/2),(x1,-h/2,w/2,h/2),(x0,-h/2,x1,y0),(x0,y1,x1,h/2)):
        floor_patch("Begehbare Ebene",bounds,0,surface,span)
    water=surface_material("Flachwasser Beckenhof",ROOT/"wasserkarte.png",True)
    floor_patch("Wassermaske",(-w/2,-h/2,w/2,h/2),.044,water,span)
    subterranean_water(data["abstieg"]["wasser_rechteck_m"],data["abstieg"]["wasser_z_m"])
    lights=lights_and_flames(data["teile"])
    out=ROOT/"ausgestaltung";out.mkdir(exist_ok=True)
    targets={"vorhof":((0,-29.4,0),(0,-31,0)),"haupthof":((0,-7.2,0),(0,-8.6,0)),
             "garten":((-28.75,-8.1,.4),(-27.3,-9.6,0)),"beckenhof":((28.9,-8.9,0),(27.3,-11.2,0)),
             "bannerhalle":((-30.0,23.7,0),(-31.4,22,0)),"nordost":((30.7,20.8,0),(30.1,19.5,0)),
             "abstieg":((0,31.0,.32),(0,28.5,0))}
    for key,(target,foot) in targets.items():
        image(scene,camera,actor,target,foot,lights,out/f"{key}.png")
    for item in bpy.data.images:
        if item.source=="FILE":item.pack()
    bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/"quellen/ausgestaltung.blend"),compress=True)
    print("PASS TEMPEL VORSCHAU",len(data["teile"]),"Platzierungen",len(targets),"Ansichten",flush=True)


def showcase():
    out=ROOT/"bausatz"
    scene,camera,actor=camera_scene()
    file=ROOT.parent/"level1/materialien/waldboden_erde/waldboden_erde_farbe.png"
    mat=surface_material("Waldboden",file)
    floor_patch("Schauseite am Waldrand",(-40,-40,40,40),0,mat,(10,10))
    def piece(name,x,y,z=0,turn=0,scale=1):
        return dict(teil=name,position_m=(x,y,z),drehung_z_grad=turn,skalierung=(scale,)*3)
    gate=json.loads((out/"tor_aussen/tor_aussen.json").read_text(encoding="utf-8"))
    assets=[piece("tor_aussen",0,1.12)]
    for leaf in gate["fluegel"]:
        x,y,z=leaf["position_m"]
        assets.append(piece(leaf["teil"],x,y+1.12,z))
    for x,y,turn in ((-7.9,.9,45),(8.5,1.75,16)):
        assets+= [piece("level1/ahorn_b_stamm",x,y,turn=turn,scale=.77),
                  piece("level1/ahorn_b_krone",x,y,1.99,turn,.77)]
    for x,y,turn in ((-4.9,-3.3,25),(5.5,-3.1,-43),(-7.12,-2.61,-9),(6.66,-3.8,22)):
        assets.append(piece("level1/wurzelrand_niedrig",x,y,turn=turn,scale=.71))
    assets+= [piece("level1/mondpilze",-5.6,-2.5,scale=.75),piece("level1/mondpilze",6.85,-.7,scale=.63),
              piece("level1/plattenweg",0,-3.9,.012,turn=10,scale=1.38),piece("level1/feuerschale",-4,-1.9,scale=.66),
              piece("level1/feuerschale",4,-1.9,scale=.66)]
    lights=lights_and_flames(assets)
    image(scene,camera,actor,(0,0,1.48),(0,-3.2,0),lights,out/"aussentor_vorschau.png")

    scene,camera,actor=camera_scene()
    floor=surface_material("Fliesen der Halle",ROOT/"materialien/hallenfliesen/hallenfliesen_farbe.png")
    for bounds in ((-30,-26,-3.6,22),(3.6,-26,30,22),(-3.6,-26,3.6,-3.69),(-3.6,3.69,3.6,22)):
        floor_patch("Hallenboden",bounds,0,floor,(8,8))
    subterranean_water((-3.5,2.55,3.5,3.45),-3.11)
    assets=[piece("abstieg",0,0,-3.48),piece("abstieg_siegel",0,-3.57),piece("torwaechter",-7.55,-3.2,scale=1.1),
            piece("torwaechter",7.55,-3.2,scale=1.1),piece("hofmauer",0,4.52,scale=1.55),
            piece("saeule_ganz",-5.55,.02,scale=.86),piece("saeule_ganz",5.55,.02,scale=.86)]
    lights=lights_and_flames(assets)
    lights.append(point("Lichtreflex vom tieferen Tempel",(0,2.24,-.54),(.16,.76,.61),368,.72))
    image(scene,camera,actor,(0,-2.4,.15),(0,-5.22,0),lights,out/"abstieg_vorschau.png")


if __name__=="__main__":
    if "--bausatz" in sys.argv:
        showcase()
    else:
        main_views()
