"""Render the modular kit and composed Level 2 using the agreed Blender camera."""
import json
import math
import sys
from pathlib import Path

import bpy
from mathutils import Matrix, Vector

BASE=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(Path(__file__).parent))
import build_stilprobe as art

scene=bpy.context.scene
kit={c['bauteil']:c for c in bpy.data.collections if 'bauteil' in c}
for collection in kit.values():
    # Keep whole asset collections in the source file without drawing their source copies.
    collection.use_fake_user=True
    if collection in list(scene.collection.children):scene.collection.children.unlink(collection)
    for obj in collection.objects:
        obj.hide_render=False;obj.hide_viewport=False
        if obj.name in bpy.context.view_layer.objects:obj.hide_set(False)

def instance(name,loc,angle=0,scale=(1,1,1)):
    obj=bpy.data.objects.new(name,None)
    scene.collection.objects.link(obj)
    obj.instance_type='COLLECTION';obj.instance_collection=kit[name]
    obj.location=loc;obj.rotation_euler.z=math.radians(angle);obj.scale=scale
    return obj

cam=bpy.data.objects.new('Spielkamera',bpy.data.cameras.new('Spielkamera'))
scene.collection.objects.link(cam);scene.camera=cam
cam.data.sensor_fit='VERTICAL';cam.data.sensor_height=24
cam.data.lens=12/math.tan(math.radians(14))
cam.data.clip_end=160
scene.render.engine='BLENDER_EEVEE'
scene.world.use_nodes=True
scene.world.node_tree.nodes['Background'].inputs['Color'].default_value=(.07,.12,.19,1)
scene.world.node_tree.nodes['Background'].inputs['Strength'].default_value=.44
scene.render.image_settings.file_format='PNG'
scene.view_settings.view_transform='AgX'
scene.view_settings.look='AgX - Medium High Contrast'
moon=bpy.data.objects.new('Breites Nachtlicht',bpy.data.lights.new('Breites Nachtlicht','SUN'))
scene.collection.objects.link(moon);moon.data.color=(.57,.76,1);moon.data.energy=.9
moon.data.angle=math.radians(24)
moon.rotation_euler=(.26,-.34,-.48)

def camera(x,y,z=0):
    target=Vector((x,y,z))
    cam.location=target+Vector((0,-22.6*math.cos(math.radians(52)),22.6*math.sin(math.radians(52))))
    cam.rotation_euler=(target-cam.location).to_track_quat('-Z','Y').to_euler()

def render(path,width,height):
    scene.render.resolution_x=width;scene.render.resolution_y=height;scene.render.resolution_percentage=100
    scene.render.filepath=str(path)
    bpy.ops.render.render(write_still=True)

if '--kit' in sys.argv:
    # Render one panel of components per view from the same 28°/52°/22.6m camera.
    target=BASE/'bausatz'
    names=sorted(kit)
    scene.eevee.taa_render_samples=16
    for i in range(0,len(names),6):
        nodes=[]
        for j,name in enumerate(names[i:i+6]):
            col,row=j%3,j//3
            nodes.append(instance(name,(-5.65+5.65*col,-2.1+5.2*row,0)))
        camera(0,0,1.05)
        render(target/f'_panel_{i//6}.png',1280,720)
        for node in nodes:bpy.data.objects.remove(node,do_unlink=True)
    (target/'_panel_namen.json').write_text(json.dumps(names),encoding='utf-8')
else:
    data=json.loads((BASE/'platzierung.json').read_text(encoding='utf-8'))
    water_z=data['wasser']['tiefe']
    for part in data['teile']:
        if not part.get('sichtbar_vorschau',True):continue
        obj=instance(part['teil'],part['position_m'],part['drehung_z_grad'],part['skalierung'])
        obj['rolle']=part['rolle']
        for source in kit[part['teil']].objects:
            if source.type=='EMPTY':
                art_name=source.name.split('.')[0]
                if art_name in ('licht_feuer','licht_kerze','licht_laterne','licht_koralle'):
                    scaled=Vector(tuple(source.location[i]*obj.scale[i] for i in range(3)))
                    p=obj.location+Matrix.Rotation(obj.rotation_euler.z,3,'Z') @ scaled
                    warm=art_name!='licht_koralle'
                    art.point(art_name,p,(1,.47,.21) if warm else (.34,.32,1),280 if warm else 19,.42)
    art.material('Vorschauwasser',(.011,.19,.25),.18,metal=.45)
    water=art.MATERIALS['Vorschauwasser'];bs=water.node_tree.nodes.get('Principled BSDF')
    bs.inputs['Alpha'].default_value=.27
    water.surface_render_method='DITHERED'
    nodes=water.node_tree.nodes;links=water.node_tree.links
    noise=nodes.new('ShaderNodeTexNoise');noise.inputs['Scale'].default_value=2.4
    geo=nodes.new('ShaderNodeNewGeometry');links.new(geo.outputs['Position'],noise.inputs['Vector'])
    bump=nodes.new('ShaderNodeBump');bump.inputs['Strength'].default_value=.21;bump.inputs['Distance'].default_value=.032
    links.new(noise.outputs['Fac'],bump.inputs['Height']);links.new(bump.outputs['Normal'],bs.inputs['Normal'])
    # Four rectangles around the dry hall. Flat preview water is independent from level placement.
    x0,y0,x1,y1=data['bossarena']['rechteck']
    for xa,xb,ya,yb in [(-43,43,-43,y0),(-43,43,y1,43),(-43,x0,y0,y1),(x1,43,y0,y1)]:
        art.mesh_obj('Vorschauwasser',[(xa,ya,water_z),(xb,ya,water_z),(xb,yb,water_z),(xa,yb,water_z)],[(0,1,2,3)],'Vorschauwasser')
    art.material('Massfigur',(.63,.68,.59),.9,emission=.22)
    verts=[(-.24,0,0),(.24,0,0),(.22,0,1.30),(.15,0,1.30),(.16,0,1.67),(-.16,0,1.67),(-.15,0,1.30),(-.22,0,1.30)]
    proxy=art.mesh_obj('Massfigur_1.67m',verts,[tuple(range(8))],'Massfigur')
    export=BASE/'ausgestaltung';export.mkdir(exist_ok=True)
    shots=[('suedtor',0,-16,0),('heiligtum',4,8,.30),('kolonnade',26,25,0),('ruinenbogen',-28.5,-22,0)]
    scene.eevee.taa_render_samples=32
    for name,x,y,z in shots:
        proxy.location=(x,y,z);camera(x,y,z)
        render(export/f'{name}.png',1280,720)
    proxy.hide_render=True
    bpy.context.preferences.filepaths.save_version=0
    camera(0,-19,0)
    bpy.ops.wm.save_as_mainfile(filepath=str(BASE/'quellen/ausgestaltung.blend'))
    print('PASS preview renders',len(shots),flush=True)
