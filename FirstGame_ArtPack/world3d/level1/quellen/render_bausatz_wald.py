"""Render six individually framed kit parts per panel at the game camera angle."""

import json
import math
import os
from pathlib import Path

import bpy
from mathutils import Vector


ROOT=Path(__file__).resolve().parents[1]
TEMP=Path(os.environ["TEMP"])/"FirstGame-WaldBausatz-Panels"
WIDTH,HEIGHT=1440,810
COLS,ROWS=3,2
VIEW_WIDTH=20
VIEW_HEIGHT=VIEW_WIDTH*HEIGHT/WIDTH


def frame_part(objects, camera, column, row):
    rotation=camera.rotation_euler.to_quaternion()
    inverse=rotation.inverted()
    vertices=[ob.matrix_world @ vertex.co for ob in objects for vertex in ob.data.vertices]
    plane=[inverse @ point for point in vertices]
    low_x,high_x=min(v.x for v in plane),max(v.x for v in plane)
    low_y,high_y=min(v.y for v in plane),max(v.y for v in plane)
    cell_width,cell_height=VIEW_WIDTH/COLS,VIEW_HEIGHT/ROWS
    scale=.84/max((high_x-low_x)/cell_width,(high_y-low_y)/cell_height)
    x=cell_width*(column+.5-COLS/2)
    y=cell_height*(ROWS/2-row-.5)
    offset=rotation @ Vector((x-scale*(low_x+high_x)/2,y-scale*(low_y+high_y)/2,0))
    for ob in objects:
        ob.location=scale*ob.location+offset
        ob.scale*=scale
    return scale


def main():
    TEMP.mkdir(exist_ok=True)
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    scene=bpy.context.scene
    c=bpy.data.cameras.new("Spielkamera");cam=bpy.data.objects.new("Spielkamera",c)
    scene.collection.objects.link(cam);scene.camera=cam
    theta=math.radians(52);cam.location=(0,-22.6*math.cos(theta),22.6*math.sin(theta))
    cam.rotation_euler=(-cam.location).to_track_quat("-Z","Y").to_euler()
    c.type="ORTHO";c.ortho_scale=VIEW_WIDTH
    data=bpy.data.lights.new("Diffuses Licht","SUN");data.energy=2.2;data.color=(.75,.85,1);data.angle=.26
    ob=bpy.data.objects.new("Diffuses Licht",data);scene.collection.objects.link(ob);ob.rotation_euler=(.32,-.37,.6)
    scene.world.use_nodes=True
    bg=scene.world.node_tree.nodes["Background"];bg.inputs["Color"].default_value=(.084,.123,.14,1)
    bg.inputs["Strength"].default_value=.60
    scene.view_settings.view_transform="AgX"
    scene.render.engine="BLENDER_EEVEE";scene.eevee.taa_render_samples=16
    scene.render.resolution_x=WIDTH;scene.render.resolution_y=HEIGHT;scene.render.resolution_percentage=100
    scene.render.image_settings.file_format="PNG"
    scene.render.film_transparent=True
    data={}
    for path in (ROOT/"bausatz").glob("*/*.json"):
        memo=json.loads(path.read_text(encoding="utf-8"))
        data[memo["name"]]=memo
    keys=sorted(data)
    panels=[]
    for i in range(0,len(keys),6):
        pieces=[]
        records=[]
        panel=f"teile_{i//6:02d}.png"
        for j,key in enumerate(keys[i:i+6]):
            old=set(bpy.data.objects)
            path=ROOT/"bausatz"/key/(key+".obj")
            bpy.ops.wm.obj_import(filepath=str(path),forward_axis="Y",up_axis="Z")
            imported=set(bpy.data.objects)-old
            bpy.context.view_layer.update()
            column,row=j%COLS,j//COLS
            scale=frame_part(imported,cam,column,row)
            pieces.extend(imported)
            records.append(dict(name=key,scale=scale,crop=(
                column*WIDTH//COLS,row*HEIGHT//ROWS,
                (column+1)*WIDTH//COLS,(row+1)*HEIGHT//ROWS,
            )))
        scene.render.filepath=str(TEMP/panel)
        bpy.ops.render.render(write_still=True)
        panels.append(dict(file=panel,parts=records))
        for ob in pieces:
            bpy.data.objects.remove(ob,do_unlink=True)
    (TEMP/"panels.json").write_text(json.dumps(panels,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    print("PASS WALD KIT KONTAKT",len(keys),"Teile",len(panels),"Ansichten",flush=True)


if __name__=="__main__":
    main()
