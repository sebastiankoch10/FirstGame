"""Build the original Level 2 style sample in Blender 5.3 (offline art only).

Run: blender -b --factory-startup -P build_stilprobe.py -- [--quick]
The ground plan and all game resources are deliberately outside this script.
"""
import bpy
import math
import random
import json
import sys
from pathlib import Path
from mathutils import Vector

BASE=Path(__file__).resolve().parents[1]
RNG=random.Random(472026)
QUICK='--quick' in sys.argv
PARTS={}
MATERIALS={}
CURRENT=[]
MARKERS=[]
for sub in ('stilprobe','bausatz','materialien/kalkstein','quellen'):
    (BASE/sub).mkdir(parents=True,exist_ok=True)


def reset():
    bpy.context.preferences.filepaths.save_version=0
    if hasattr(bpy.context.preferences.filepaths,'file_preview_type'):
        bpy.context.preferences.filepaths.file_preview_type='NONE'
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete(use_global=False)
    for data in list(bpy.data.materials):bpy.data.materials.remove(data)


def material(name,color,roughness=.8,image=None,emission=0,metal=0):
    mat=bpy.data.materials.new(name)
    mat.use_nodes=True
    bs=mat.node_tree.nodes.get('Principled BSDF')
    bs.inputs['Base Color'].default_value=(*color,1)
    bs.inputs['Roughness'].default_value=roughness
    bs.inputs['Metallic'].default_value=metal
    if emission:
        bs.inputs['Emission Color'].default_value=(*color,1)
        bs.inputs['Emission Strength'].default_value=emission
    if image:
        tex=mat.node_tree.nodes.new('ShaderNodeTexImage')
        tex.image=bpy.data.images.load(str(BASE/image),check_existing=True)
        tex.extension='REPEAT'
        mat.node_tree.links.new(tex.outputs['Color'],bs.inputs['Base Color'])
        if emission:
            glow_path=BASE/str(image).replace('_farbe.png','_leuchten.png')
            glow=mat.node_tree.nodes.new('ShaderNodeTexImage')
            glow.image=bpy.data.images.load(str(glow_path),check_existing=True) if glow_path.exists() else tex.image
            mat.node_tree.links.new(glow.outputs['Color'],bs.inputs['Emission Color'])
    MATERIALS[name]=mat
    return mat


def mesh_obj(name,verts,faces,mat):
    me=bpy.data.meshes.new(name)
    me.from_pydata(verts,[],faces)
    me.update()
    ob=bpy.data.objects.new(name,me)
    bpy.context.collection.objects.link(ob)
    ob.data.materials.append(MATERIALS[mat])
    CURRENT.append(ob)
    uv=me.uv_layers.new(name='UVMap')
    images=[n.image for n in MATERIALS[mat].node_tree.nodes if n.type=='TEX_IMAGE']
    tex_side=images[0].size[0] if images else 1024
    # Axis projection at 96 texels/m onto a 1024px repeating painted texture.
    for poly in me.polygons:
        axis=max(range(3),key=lambda j:abs(poly.normal[j]))
        axes=((1,2),(0,2),(0,1))[axis]
        for li in poly.loop_indices:
            v=me.vertices[me.loops[li].vertex_index].co
            uv.data[li].uv=(v[axes[0]]*96/tex_side,v[axes[1]]*96/tex_side)
    return ob


def bevel(ob,width=.04):
    mod=ob.modifiers.new('Soft worn arris','BEVEL')
    mod.width=width
    mod.segments=2
    mod.affect='EDGES'
    bpy.context.view_layer.objects.active=ob
    bpy.ops.object.modifier_apply(modifier=mod.name)
    return ob


def block(name,center,size,mat='stein',wear=.03):
    x,y,z=center;a,b,c=[v/2 for v in size]
    v=[(x+sx*a,y+sy*b,z+sz*c) for sz in (-1,1) for sy in (-1,1) for sx in (-1,1)]
    f=[(0,2,3,1),(4,5,7,6),(0,1,5,4),(2,6,7,3),(0,4,6,2),(1,3,7,5)]
    ob=mesh_obj(name,v,f,mat)
    if wear:bevel(ob,wear)
    return ob


def ring(name,z,radius,depth,mat='stein',n=16):
    verts=[]
    for h in (z,z+depth):
        for k in range(n):
            t=math.tau*k/n
            verts.append((radius*math.cos(t),radius*math.sin(t),h))
    faces=[tuple(reversed(range(n))),tuple(range(n,2*n))]
    faces += [(k,(k+1)%n,(k+1)%n+n,k+n) for k in range(n)]
    return bevel(mesh_obj(name,verts,faces,mat),.018)


def tube(name,points,radii,mat,n=6):
    verts=[]
    for i,(p,r) in enumerate(zip(points,radii)):
        tangent=Vector(points[min(i+1,len(points)-1)])-Vector(points[max(0,i-1)])
        tangent.normalize()
        side=tangent.cross(Vector((0,0,1)))
        if side.length<.05:side=tangent.cross(Vector((0,1,0)))
        side.normalize();up=tangent.cross(side).normalized()
        for k in range(n):
            q=Vector(p)+r*(math.cos(k*math.tau/n)*side+math.sin(k*math.tau/n)*up)
            verts.append(tuple(q))
    faces=[tuple(reversed(range(n))),tuple(range((len(points)-1)*n,len(points)*n))]
    for j in range(len(points)-1):
        for k in range(n):faces.append((j*n+k,j*n+(k+1)%n,(j+1)*n+(k+1)%n,(j+1)*n+k))
    return mesh_obj(name,verts,faces,mat)


def marker(kind,location):
    ob=bpy.data.objects.new('licht_'+kind,None)
    bpy.context.collection.objects.link(ob)
    ob.location=location
    MARKERS.append(ob)
    return ob


def start_part():
    CURRENT.clear();MARKERS.clear()


def finish_part(name,blockiert=True,schwingt=False,note='',limit=3000):
    objects=list(CURRENT);markers=list(MARKERS)
    all_coords=[v.co for ob in objects for v in ob.data.vertices]
    center=Vector(((min(v.x for v in all_coords)+max(v.x for v in all_coords))/2,
                   (min(v.y for v in all_coords)+max(v.y for v in all_coords))/2,0))
    for ob in objects:
        for v in ob.data.vertices:v.co-=center
    for ob in markers:ob.location-=center
    part_top=max(v.co.z for ob in objects for v in ob.data.vertices)
    for ob in objects:
        # Mesh vertices are already in part coordinates, origin stays at ground center.
        ob.location=(0,0,0)
        tri=ob.modifiers.new('Export triangles','TRIANGULATE')
        bpy.context.view_layer.objects.active=ob
        bpy.ops.object.modifier_apply(modifier=tri.name)
        if schwingt:
            col=ob.data.color_attributes.new(name='biegung',type='BYTE_COLOR',domain='POINT')
            for v in ob.data.vertices:
                weight=max(0,min(1,(v.co.z-.1)/max(.001,part_top-.1)))**1.5
                col.data[v.index].color=(weight,0,0,1)
    verts=[v.co for ob in objects for v in ob.data.vertices]
    mins=[min(v[j] for v in verts) for j in range(3)]
    maxs=[max(v[j] for v in verts) for j in range(3)]
    if abs(mins[2])>.0001:raise ValueError(f'{name}: origin is not on lowest point {mins}')
    tris=sum(len(ob.data.polygons) for ob in objects)
    if not 50<=tris<=limit:raise ValueError(f'{name}: triangle budget {tris}')
    folder=BASE/'bausatz'/name
    folder.mkdir(exist_ok=True)
    bpy.ops.object.select_all(action='DESELECT')
    for ob in objects:ob.select_set(True)
    bpy.context.view_layer.objects.active=objects[0]
    bpy.ops.wm.obj_export(filepath=str(folder/f'{name}.obj'),forward_axis='Y',up_axis='Z',
        export_triangulated_mesh=True,export_normals=True,export_uv=True,
        export_materials=True,export_selected_objects=True,apply_modifiers=True,
        export_colors=schwingt,path_mode='RELATIVE')
    used=sorted({m.name for ob in objects for m in ob.data.materials})
    textures=[]
    for mn in used:
        for node in MATERIALS[mn].node_tree.nodes:
            if node.type=='TEX_IMAGE':textures.append(str(Path(bpy.path.abspath(node.image.filepath)).relative_to(BASE)).replace('\\','/'))
    data=dict(name=name,masse_m=[round(maxs[i]-mins[i],4) for i in range(3)],
        dreiecke=tris,texturen=sorted(set(textures)),materialien=used,
        licht_marker=[dict(art=ob.name.split('.')[0],position_m=list(ob.location)) for ob in markers],
        schwingt=schwingt,blockiert=blockiert,ursprung_m=[0,0,0],
        achsen='Z oben, -Y Sueden, +X Osten',hinweis=note)
    (folder/f'{name}.json').write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    collection=bpy.data.collections.new(name)
    bpy.context.scene.collection.children.link(collection)
    for ob in objects+markers:
        for old in list(ob.users_collection):old.objects.unlink(ob)
        collection.objects.link(ob)
        ob.hide_render=True;ob.hide_set(True)
    PARTS[name]=(objects,markers,data)


def column(name,broken=False):
    start_part()
    block('Plinth',(0,0,.12),(1.2,1.2,.24),wear=.045)
    block('Foot',(0,0,.3),(.95,.95,.16),wear=.035)
    ring('Lower torus',.38,.46,.13)
    height=1.5 if broken else 4
    if broken:
        n=16;verts=[]
        for k in range(n):
            t=k*math.tau/n;verts.append((.4*math.cos(t),.4*math.sin(t),.51))
        for k in range(n):
            t=k*math.tau/n;verts.append((.38*math.cos(t),.38*math.sin(t),height+RNG.uniform(-.11,.1)))
        faces=[tuple(reversed(range(n))),tuple(range(n,2*n))]+[(k,(k+1)%n,(k+1)%n+n,k+n) for k in range(n)]
        bevel(mesh_obj('Broken shaft',verts,faces,'stein'),.025)
    else:
        # Broad restrained facets and a few raised ribs, not copied classical ornament.
        ring('Shaft',.51,.4,2.9,n=20)
        for angle in (0,math.pi/2,math.pi,3*math.pi/2):
            for z in (1.3,2.45):
                # Shallow original split-chevron relief, not a copied ornamental motif.
                pts=[]
                for dt,dz in ((-.27,.11),(0,0),(.27,.11)):
                    pts.append((.404*math.cos(angle+dt),.404*math.sin(angle+dt),z+dz))
                tube('Tide notch',pts,[.012,.013,.012],'gravur',n=4)
        ring('Neck',3.41,.44,.12)
        block('Capital',(0,0,3.66),(1,1,.26),wear=.05)
        block('Crown',(0,0,3.895),(1.22,1.22,.21),wear=.045)
    finish_part(name,note='Schaftdurchmesser0.8m; Sockel/Kapitell stehen ueber. Keine Kollision geliefert.')


def arch():
    start_part()
    # Clear opening 4m. Low springing keeps a 4.5m total height.
    for x in (-2.48,2.48):
        block('Arch foot',(x,0,.13),(.96,.96,.26),wear=.04)
        for z in (.65,1.45,2.25):block('Pier course',(x,0,z),(.64,.7,.76),wear=.045)
        block('Impost',(x,0,2.65),(.96,.9,.16),wear=.03)
    n=13
    for k in range(n):
        a=k*math.pi/n+.012;b=(k+1)*math.pi/n-.012
        inner=2;outer=2.32
        v=[]
        for y in (-.36,.36):
            for rad,t in ((inner,a),(outer,a),(outer,b),(inner,b)):
                # Flattened arch with 1.65m rise, top 4.5m.
                v.append((rad*math.cos(t),y,2.65+rad/2.32*1.85*math.sin(t)))
        ob=mesh_obj('Voussoir',v,[(0,3,2,1),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],'stein')
        bevel(ob,.025)
    finish_part('bogen',note='Lichte Breite4m, obere freie Hoehe4.245m, Oberkante4.5m. Originales ruhiges Segmentmotiv.')


def floor():
    start_part()
    block('Stone slab',(0,0,.06),(2,2,.12),wear=.045)
    # Small corner wear is modeled, broad stone painterly details come from albedo.
    finish_part('bodenplatte',False,note='2x2m Raster, Oberkante0.12m; nur Stilprobe, keine Kollision.')


def rock(name,scale):
    start_part()
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2,radius=1)
    ob=bpy.context.object;ob.name=name
    for v in ob.data.vertices:
        fac=RNG.uniform(.87,1.12)
        v.co.x*=scale[0]*.5*fac;v.co.y*=scale[1]*.5*fac;v.co.z*=scale[2]*.5*fac
    low=min(v.co.z for v in ob.data.vertices)
    for v in ob.data.vertices:v.co.z-=low
    ob.data.materials.append(MATERIALS['stein'])
    CURRENT.append(ob)
    # Explicit UVs for the real painted base color.
    uv=ob.data.uv_layers.new(name='UVMap')
    for poly in ob.data.polygons:
        axis=max(range(3),key=lambda j:abs(poly.normal[j]));axes=((1,2),(0,2),(0,1))[axis]
        for li in poly.loop_indices:
            v=ob.data.vertices[ob.data.loops[li].vertex_index].co
            uv.data[li].uv=(v[axes[0]]*96/1024,v[axes[1]]*96/1024)
    finish_part(name,note='Facettierte verwitterte Silhouette; keine gerichtete Beleuchtung in der Textur.')


def brazier():
    start_part()
    block('Base',(0,0,.1),(.85,.85,.2),wear=.05)
    ring('Pedestal',.2,.23,.7,n=12)
    ring('Collar',.87,.35,.1,'bronze',n=16)
    # Open bronze bowl with double wall, no modeled flame.
    n=20;verts=[]
    for rad,z in ((.25,.95),(.58,1.24),(.51,1.24),(.18,1.02)):
        for k in range(n):verts.append((rad*math.cos(k*math.tau/n),rad*math.sin(k*math.tau/n),z))
    faces=[]
    for ring_i in range(3):
        for k in range(n):faces.append((ring_i*n+k,ring_i*n+(k+1)%n,(ring_i+1)*n+(k+1)%n,(ring_i+1)*n+k))
    mesh_obj('Open fire bowl',verts,faces,'bronze')
    marker('feuer',(0,0,1.33))
    finish_part('feuerschale',note='Keine modellierte Flamme; Licht-Marker z1.33m, Effekt von Claude.')


def coral():
    start_part()
    ring('Coral root',0,.22,.07,'koralle_fuss',n=10)
    for branch in range(7):
        t=math.tau*branch/7;h=RNG.uniform(.35,.68)
        p0=(0,0,.05);p1=(.16*math.cos(t),.16*math.sin(t),h*.5);p2=(.35*math.cos(t),.35*math.sin(t),h)
        tube('Stem',[p0,p1,p2],[.045,.035,.021],'koralle',n=6)
        for side in (-1,1):
            angle=t+side*.9
            p3=(p1[0]+.16*math.cos(angle),p1[1]+.16*math.sin(angle),h*.86)
            tube('Fork',[p1,p3],[.03,.012],'koralle',n=5)
    marker('koralle',(0,0,.35))
    finish_part('koralle',False,True,'Rote Vertexfarbe=Hoehen-Biegegewicht; OBJ-RGB-Erweiterung und blend-Attribut biegung. Leuchten separat, keine Szene-Beleuchtung eingebacken.')


def moss():
    start_part()
    # Low overlapping leaf rosettes leave the travel plane visually quiet.
    for k in range(28):
        theta=RNG.uniform(0,math.tau);r=RNG.uniform(.05,.45);x=r*math.cos(theta);y=r*math.sin(theta)
        dx=.1*math.cos(theta);dy=.1*math.sin(theta)
        mesh_obj('Moss petal',[(x-dy,y+dx,0),(x+dx,y+dy,.035),(x+dy,y-dx,0),(x-dx,y-dy,.015)],[(0,1,2),(0,2,3)],'moos')
    finish_part('moos',False,False,'Flaches modelliertes Dekor, maximal0.035m hoch; begehbare Flaeche bleibt offen.')


def place(part,x,y,z=0,angle=0,scale=1):
    objects,markers,_=PARTS[part]
    parent=bpy.data.objects.new(part+'_instanz',None)
    bpy.context.collection.objects.link(parent)
    parent.location=(x,y,z);parent.rotation_euler.z=math.radians(angle);parent.scale=(scale,scale,scale)
    for src in objects:
        ob=src.copy();ob.data=src.data;ob.hide_render=False
        bpy.context.collection.objects.link(ob);ob.hide_set(False);ob.parent=parent
    for src in markers:
        ob=src.copy();bpy.context.collection.objects.link(ob);ob.parent=parent;ob.hide_render=False
        ob.hide_set(False)
    return parent


def point(name,location,color,energy,radius):
    data=bpy.data.lights.new(name,'POINT');data.color=color;data.energy=energy;data.shadow_soft_size=radius
    ob=bpy.data.objects.new(name,data);bpy.context.collection.objects.link(ob);ob.location=location


def sample():
    placements=[]
    def p(part,x,y,z=0,angle=0,scale=1):
        place(part,x,y,z,angle,scale)
        placements.append(dict(teil=part,position_m=[x,y,z],drehung_z_grad=angle,skalierung=scale))
    for ix in range(12):
        for iy in range(7):p('bodenplatte',-11+2*ix,-6+2*iy,0,0,1)
    p('bogen',2.8,1.7,.12)
    for x,y in ((-6,1.8),(-7,-1),(7,0)):p('saeule',x,y,.12)
    p('saeule_bruch',-4,-2,.12,18)
    p('feuerschale',-2.6,.6,.12)
    for x,y,sc in ((-5.3,3.8,1.2),(5.5,3.7,1),(7,-2.3,.8),(-6.3,-1.3,1.1),(-4.4,-3,.75),(3.8,1.8,.8)):
        p('koralle',x,y,.12,RNG.uniform(0,360),sc)
    p('fels_gross',-6.7,-5.7,.12,27)
    for x,y,sc in ((7,4,.9),(-5,5,.7),(5.9,-4,.55),(-4.7,-2.1,.35)):
        p('fels_klein',x,y,.12,RNG.uniform(0,360),sc)
    for x,y in ((-6,3),(-4,-2),(-7,-1),(7,0),(5,3),(-5,-5),(2.8,4)):
        p('moos',x+.6,y,.125,RNG.uniform(0,360),1.4)
    (BASE/'stilprobe/platzierung.json').write_text(json.dumps(dict(nur_stilprobe=True,flaeche_m=[24,14],teile=placements),indent=2)+'\n',encoding='utf-8')
    # Preview-only water approximation; not exported as a gameplay asset.
    # A quiet painted stone substrate continues beyond the cutout only in the preview.
    mesh_obj('NUR_VORSCHAU_Untergrund',[(-30,-30,-.02),(30,-30,-.02),(30,30,-.02),(-30,30,-.02)],[(0,1,2,3)],'stein')
    water=material('Vorschau_Wasser',(.025,.25,.28),.10,metal=.35)
    bs=water.node_tree.nodes.get('Principled BSDF')
    bs.inputs['Transmission Weight'].default_value=0
    bs.inputs['Alpha'].default_value=.22
    bs.inputs['Coat Weight'].default_value=.7
    bs.inputs['IOR'].default_value=1.333
    water.surface_render_method='DITHERED'
    geo=water.node_tree.nodes.new('ShaderNodeNewGeometry')
    tex=water.node_tree.nodes.new('ShaderNodeTexNoise');tex.inputs['Scale'].default_value=3.5
    water.node_tree.links.new(geo.outputs['Position'],tex.inputs['Vector'])
    tex.inputs['Detail'].default_value=2
    bump=water.node_tree.nodes.new('ShaderNodeBump');bump.inputs['Strength'].default_value=.24;bump.inputs['Distance'].default_value=.045
    water.node_tree.links.new(tex.outputs['Fac'],bump.inputs['Height']);water.node_tree.links.new(bump.outputs['Normal'],bs.inputs['Normal'])
    mesh_obj('NUR_VORSCHAU_Wasser',[(-30,-30,.23),(30,-30,.23),(30,30,.23),(-30,30,.23)],[(0,1,2,3)],'Vorschau_Wasser')
    # Preview-only moving-light-net approximation, added AFTER all base-color exports.
    stone=MATERIALS['stein'];nodes=stone.node_tree.nodes;links=stone.node_tree.links
    sb=nodes.get('Principled BSDF');geo=nodes.new('ShaderNodeNewGeometry')
    vor=nodes.new('ShaderNodeTexVoronoi');vor.feature='DISTANCE_TO_EDGE';vor.inputs['Scale'].default_value=2.2
    links.new(geo.outputs['Position'],vor.inputs['Vector'])
    ramp=nodes.new('ShaderNodeValToRGB');ramp.color_ramp.elements[0].position=.006;ramp.color_ramp.elements[0].color=(.012,.05,.05,1)
    ramp.color_ramp.elements[1].position=.04;ramp.color_ramp.elements[1].color=(0,0,0,1)
    links.new(vor.outputs['Distance'],ramp.inputs['Fac'])
    sep=nodes.new('ShaderNodeSeparateXYZ');links.new(geo.outputs['Position'],sep.inputs['Vector'])
    submerged=nodes.new('ShaderNodeMath');submerged.operation='LESS_THAN';submerged.inputs[1].default_value=.235
    links.new(sep.outputs['Z'],submerged.inputs[0])
    tint=nodes.new('ShaderNodeVectorMath');tint.operation='SCALE'
    links.new(ramp.outputs['Color'],tint.inputs[0]);links.new(submerged.outputs[0],tint.inputs[3])
    links.new(tint.outputs['Vector'],sb.inputs['Emission Color']);sb.inputs['Emission Strength'].default_value=.6
    # Neutral flat scale proxy, not a new character asset.
    material('Massfigur',(.63,.68,.59),.9,emission=.35)
    verts=[(-.24,0,0),(.24,0,0),(.22,0,1.30),(.15,0,1.30),(.16,0,1.67),(-.16,0,1.67),(-.15,0,1.30),(-.22,0,1.30)]
    verts=[(x,y,z+.12) for x,y,z in verts]
    proxy=mesh_obj('Massfigur_1.67m',verts,[tuple(range(8))],'Massfigur')
    for x,y,z,kind in [(-2.6,.6,1.45,'feuer')]:point(kind,(x,y,z),(1,.40,.12),650,1)
    for x,y in ((-5.3,3.8),(5.5,3.7),(7,-2.3),(-6.3,-1.3),(-4.4,-3),(3.8,1.8)):
        point('Korallenlicht',(x,y,.6),(.27,.18,1),24,.55)
    # Broad moon key, no local albedo highlights baked into exports.
    light=bpy.data.lights.new('Moon softbox','AREA');light.energy=1900;light.color=(.33,.58,1);light.shape='DISK';light.size=10
    ob=bpy.data.objects.new('Moon softbox',light);bpy.context.collection.objects.link(ob);ob.location=(-4,1,12)
    # Sparse floating dust in preview only, no game effects exported.
    material('Vorschau_Funken',(.65,.8,1),emission=1.2)
    for k in range(30):
        bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1,radius=RNG.uniform(.006,.016),location=(RNG.uniform(-9,9),RNG.uniform(-5,6),RNG.uniform(.2,3)))
        bpy.context.object.name='NUR_VORSCHAU_Funke';bpy.context.object.data.materials.append(MATERIALS['Vorschau_Funken'])
    camera_data=bpy.data.cameras.new('Spielkamera_28grad')
    camera=bpy.data.objects.new('Spielkamera',camera_data);bpy.context.collection.objects.link(camera)
    target=Vector((0,0,.12));dist=22.6;theta=math.radians(52)
    camera.location=target+Vector((0,-dist*math.cos(theta),dist*math.sin(theta)))
    camera.rotation_euler=(target-camera.location).to_track_quat('-Z','Y').to_euler()
    camera_data.sensor_fit='VERTICAL';camera_data.sensor_height=24
    camera_data.lens=12/math.tan(math.radians(14))
    camera_data.dof.use_dof=True;camera_data.dof.focus_distance=dist;camera_data.dof.aperture_fstop=.65
    scene=bpy.context.scene;scene.camera=camera
    scene.render.engine='BLENDER_EEVEE'
    scene.render.resolution_x=1280 if QUICK else 1920
    scene.render.resolution_y=720 if QUICK else 1080
    scene.render.resolution_percentage=100
    scene.world.color=(.045,.065,.09)
    scene.world.use_nodes=True
    scene.world.node_tree.nodes['Background'].inputs['Color'].default_value=(.06,.105,.17,1)
    scene.world.node_tree.nodes['Background'].inputs['Strength'].default_value=.35
    scene.view_settings.view_transform='AgX'
    scene.view_settings.look='AgX - Medium High Contrast'
    scene.render.image_settings.file_format='PNG'
    scene.render.film_transparent=False
    # Style sample and a second identical-camera ungraded technical view.
    scene.render.filepath=str(BASE/'stilprobe/vorschau_1.png')
    for image in bpy.data.images:
        if image.source=='FILE':image.pack()
    bpy.ops.wm.save_as_mainfile(filepath=str(BASE/'quellen/stilprobe.blend'))
    bpy.ops.render.render(write_still=True)
    camera_data.dof.use_dof=False
    scene.render.filepath=str(BASE/'stilprobe/vorschau_2_scharf.png')
    bpy.ops.render.render(write_still=True)
    scene_triangles=sum(len(poly.vertices)-2 for ob in scene.objects if ob.type=='MESH' and not ob.hide_render for poly in ob.data.polygons)
    info=dict(blender=bpy.app.version_string,engine=scene.render.engine,view='Feste Spielkamera; zweites Bild ohne DOF',
        kamera=dict(fov_vertikal_grad=28,neigung_grad=52,abstand_m=22.6,position_m=list(camera.location),ziel_m=list(target)),
        format=[scene.render.resolution_x,scene.render.resolution_y],dreiecke_sichtbare_szene=scene_triangles,
        figurenmass_m=1.67,teile={k:v[2] for k,v in PARTS.items()},wasser='Nur Vorschau, kein Produktionsshader',
        keine_spielressourcen=True)
    if scene_triangles>150000:raise ValueError('Scene exceeds150k triangles')
    (BASE/'stilprobe/pruefung.json').write_text(json.dumps(info,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    print('PASS STYLE_SAMPLE',len(PARTS),'parts',scene_triangles,'triangles')


def setup_materials():
    material('stein',(.34,.4,.42),image='materialien/kalkstein/kalkstein_farbe.png')
    material('bronze',(.22,.13,.065),.5,image='materialien/bronze/bronze_farbe.png',metal=.65)
    material('gravur',(.09,.16,.17))
    material('koralle_fuss',(.15,.16,.28),image='materialien/koralle_fuss/koralle_fuss_farbe.png')
    material('koralle',(.25,.13,.55),.55,image='materialien/koralle/koralle_farbe.png',emission=.35)
    material('moos',(.11,.23,.13),image='materialien/moos/moos_farbe.png')


if __name__=="__main__":
    reset();setup_materials()
    floor();column('saeule');column('saeule_bruch',True);arch()
    rock('fels_gross',(4.2,2.7,2.5));rock('fels_klein',(1.4,1.1,.7))
    brazier();coral();moss();sample()
