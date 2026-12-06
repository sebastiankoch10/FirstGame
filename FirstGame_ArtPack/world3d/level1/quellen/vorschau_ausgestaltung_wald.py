"""Reproduce the full forest layout in Blender for offline review."""

import json
import math
import os
from pathlib import Path
import sys

import bpy
from mathutils import Vector

sys.path.insert(0,str(Path(__file__).parent))
from build_stilprobe_wald import preview_flame


ROOT=Path(__file__).resolve().parents[1]
TEMP=Path(os.environ["TEMP"])/"FirstGame-WaldBausatz-Panels"
FIGURE=[(-.23,0,0),(.23,0,0),(.24,0,.51),(.29,0,1.05),(.17,0,1.28),(.16,0,1.56),
        (.04,0,1.67),(-.15,0,1.57),(-.17,0,1.29),(-.29,0,1.05),(-.22,0,.53)]


def textured(name,path,alpha=False):
    mat=bpy.data.materials.new(name);mat.use_nodes=True
    nt=mat.node_tree;bs=nt.nodes.get("Principled BSDF")
    tex=nt.nodes.new("ShaderNodeTexImage")
    tex.image=bpy.data.images.load(str(path),check_existing=True)
    if not alpha:
        nt.links.new(tex.outputs["Color"],bs.inputs["Base Color"])
        bs.inputs["Roughness"].default_value=.95
    else:
        opacity=nt.nodes.new("ShaderNodeMath");opacity.operation="MULTIPLY";opacity.inputs[1].default_value=.51
        nt.links.new(tex.outputs["Color"],opacity.inputs[0]);nt.links.new(opacity.outputs[0],bs.inputs["Alpha"])
        bs.inputs["Base Color"].default_value=(.036,.15,.17,1)
        bs.inputs["Roughness"].default_value=.18
        bs.inputs["Metallic"].default_value=.31
        coord=nt.nodes.new("ShaderNodeTexCoord")
        noise=nt.nodes.new("ShaderNodeTexNoise");noise.inputs["Scale"].default_value=1.6
        nt.links.new(coord.outputs["Object"],noise.inputs["Vector"])
        bump=nt.nodes.new("ShaderNodeBump");bump.inputs["Strength"].default_value=.23
        bump.inputs["Distance"].default_value=.085
        nt.links.new(noise.outputs["Fac"],bump.inputs["Height"]);nt.links.new(bump.outputs["Normal"],bs.inputs["Normal"])
    return mat


def plane(name,material,span,z):
    x,y=span
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata([(-x/2,-y/2,z),(x/2,-y/2,z),(x/2,y/2,z),(-x/2,y/2,z)],[],[(0,1,2,3)])
    mesh.materials.append(material)
    uv=mesh.uv_layers.new()
    for i,p in enumerate(((0,0),(1,0),(1,1),(0,1))):
        uv.data[i].uv=p
    ob=bpy.data.objects.new(name,mesh);bpy.context.scene.collection.objects.link(ob)


def linked_parts(placed):
    scene=bpy.context.scene
    library={}
    for key in sorted({p["teil"] for p in placed}):
        folder=ROOT/"bausatz"/key
        before=set(bpy.data.objects)
        bpy.ops.wm.obj_import(filepath=str(folder/(key+".obj")),forward_axis="Y",up_axis="Z")
        coll=bpy.data.collections.new(key)
        coll.use_fake_user=True
        for ob in set(bpy.data.objects)-before:
            for old in list(ob.users_collection):
                old.objects.unlink(ob)
            coll.objects.link(ob)
        library[key]=(coll,json.loads((folder/(key+".json")).read_text(encoding="utf-8")))
    lights=[]
    flame_material=bpy.data.materials[preview_flame()]
    flame_meshes={}
    for kind,w,h in (("feuerschale",.61,.62),("laternenpfeiler",.30,.31)):
        mesh=bpy.data.meshes.new("Pixel-Flamme "+kind)
        mesh.from_pydata([(-w/2,0,0),(w/2,0,0),(w/2,0,h),(-w/2,0,h)],[],[(0,1,2,3)])
        mesh.materials.append(flame_material)
        uv=mesh.uv_layers.new()
        for i,p in enumerate(((0,0),(1,0),(1,1),(0,1))):
            uv.data[i].uv=p
        flame_meshes[kind]=mesh
    for item in placed:
        part=item["teil"]
        coll,meta=library[part]
        ob=bpy.data.objects.new(part,None)
        scene.collection.objects.link(ob)
        ob.instance_type="COLLECTION";ob.instance_collection=coll
        ob.location=item["position_m"]
        angle=math.radians(item["drehung_z_grad"]);ob.rotation_euler.z=angle
        ob.scale=item["skalierung"]
        if item.get("ausblendbar"):
            ob["krone"]=True
        if item.get("grundriss_id"):
            ob["grundriss_id"]=item["grundriss_id"]
        for marker in meta["licht_marker"]:
            mx,my,mz=[v*s for v,s in zip(marker["position_m"],ob.scale)]
            m=Vector((mx*math.cos(angle)-my*math.sin(angle),mx*math.sin(angle)+my*math.cos(angle),mz))
            category=marker["art"]
            if max(ob.scale)>.59:
                light=bpy.data.lights.new(category,"POINT")
                light.color=(.25,.84,.69) if category=="licht_pflanze" else (1,.56,.27)
                light.energy=115 if category=="licht_pflanze" else 395
                light.shadow_soft_size=.9
                l=bpy.data.objects.new(category,light);scene.collection.objects.link(l);l.location=ob.location+m
                lights.append(l)
                if part in flame_meshes:
                    flame=bpy.data.objects.new("Vorschau-Flamme",flame_meshes[part])
                    scene.collection.objects.link(flame);flame.location=l.location+Vector((0,-.045,.055))
                    flame.scale=(ob.scale.x,1,ob.scale.z)
    return lights


def main():
    d=json.loads((ROOT/"platzierung.json").read_text(encoding="utf-8"))
    plan=json.loads((ROOT/d["grundriss"]).read_text(encoding="utf-8-sig"))
    bpy.ops.object.select_all(action="SELECT");bpy.ops.object.delete(use_global=False)
    bpy.context.preferences.filepaths.save_version=0
    scene=bpy.context.scene
    forest=linked_parts(d["teile"])
    material=textured("Vorschauboden nach Lieferkarten",TEMP/"platzierung_albedo.png")
    plane("Wald – Boden, Spielhöhe 0",material,plan["groesse"],0)
    water=textured("Spiegelbach – vereinfachte Vorschau",ROOT/"wasserkarte.png",True)
    plane("Spiegelbach Vorschau",water,plan["groesse"],.035)
    camera=bpy.data.objects.new("Spielkamera",bpy.data.cameras.new("Spielkamera"))
    scene.collection.objects.link(camera);scene.camera=camera
    camera.data.sensor_fit="VERTICAL";camera.data.sensor_height=24
    camera.data.lens=12/math.tan(math.radians(14))
    theta=math.radians(52);offset=Vector((0,-22.6*math.cos(theta),22.6*math.sin(theta)))
    sun=bpy.data.objects.new("Diffuses Mondlicht",bpy.data.lights.new("Diffuses Mondlicht","SUN"))
    scene.collection.objects.link(sun);sun.data.energy=2.35;sun.data.color=(.71,.78,.85);sun.data.angle=.44
    sun.rotation_euler=(.39,-.27,.12)
    actor=bpy.data.meshes.new("Massfigur")
    actor.from_pydata(FIGURE,[],[tuple(range(len(FIGURE)))])
    ob=bpy.data.objects.new("Massfigur 1.67 m",actor);scene.collection.objects.link(ob)
    mat=bpy.data.materials.new("Maßfigur");mat.diffuse_color=(.54,.39,.25,1);actor.materials.append(mat)
    scene.render.engine="BLENDER_EEVEE";scene.eevee.taa_render_samples=24
    scene.render.resolution_x=1440;scene.render.resolution_y=810;scene.render.resolution_percentage=100
    scene.render.image_settings.file_format="PNG"
    scene.view_settings.view_transform="AgX"
    scene.world.use_nodes=True
    bg=scene.world.node_tree.nodes["Background"];bg.inputs["Color"].default_value=(.14,.20,.25,1);bg.inputs["Strength"].default_value=.36
    out=ROOT/"ausgestaltung"
    out.mkdir(exist_ok=True)
    targets={"pilzruine":(-1.3,1.8),"urbaum":(-2,1.9),"bach":(.7,-2.8),
             "waechter":(2.5,-4.1),"roter_hain":(.2,1.1),"laternenpfad":(0,0),"bosslichtung":(0,-10.0)}
    for place in plan["plaetze"]:
        name=place["id"].removeprefix("platz_")
        x,y=place["mitte"]
        dx,dy=targets[name]
        target=Vector((x+dx,y+dy,1.0 if name=="urbaum" else 0))
        ob.location=(x+dx,y+dy+(.7 if name!="waechter" else 3.05),0)
        camera.location=target+offset;camera.rotation_euler=(target-camera.location).to_track_quat("-Z","Y").to_euler()
        for light in forest:
            light.hide_render=(light.location-target).length>17
        for piece in scene.objects:
            if piece.get("krone"):
                delta=piece.location-target
                piece.hide_render=abs(delta.x)<2.45 and -4.4<delta.y<.8 and delta.z<5.0
        scene.render.filepath=str(out/(name+".png"))
        bpy.ops.render.render(write_still=True)
    for img in bpy.data.images:
        if img.source=="FILE":img.pack()
    bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/"quellen/ausgestaltung.blend"),compress=True)
    print("PASS WALD VORSCHAU",len(d["teile"]),"Teile",len(targets),"Ansaetze geliefert",flush=True)


if __name__=="__main__":
    main()
