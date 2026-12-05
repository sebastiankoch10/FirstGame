"""Model and export the original modular shrine kit in Blender 5.3."""
from pathlib import Path
import json
import math
import random
import sys

sys.path.insert(0, str(Path(__file__).parent))
import bpy
from mathutils import Vector
import build_stilprobe as art

BASE = art.BASE
RNG = random.Random(4717)
block, ring, tube, mesh = art.block, art.ring, art.tube, art.mesh_obj
start = art.start_part


def end(name, blockiert=True, schwingt=False, note='', limit=3000):
    baseline = min(v.co.z for obj in art.CURRENT for v in obj.data.vertices)
    if abs(baseline)>.00001:
        for obj in art.CURRENT:
            for vertex in obj.data.vertices:
                vertex.co.z -= baseline
        for obj in art.MARKERS:
            obj.location.z -= baseline
    art.finish_part(name, blockiert, schwingt, note, limit)


def prism(name, outline, z0, z1, material='stein', wear=.018):
    count = len(outline)
    verts = [(x,y,z(x,y) if callable(z) else z) for z in (z0,z1) for x,y in outline]
    faces = [tuple(reversed(range(count))),tuple(range(count,count*2))]
    faces.extend((i,(i+1)%count,(i+1)%count+count,i+count) for i in range(count))
    result = mesh(name,verts,faces,material)
    return art.bevel(result,wear) if wear else result


def grid_patch(name, w, h, material, wall=False, subdivisions=6, bottom=0):
    verts = []
    for j in range(subdivisions+1):
        y = j/subdivisions
        for i in range(subdivisions+1):
            x = i/subdivisions
            verts.append(((x-.5)*w,0,y*h+bottom) if wall else ((x-.5)*w,(y-.5)*h,bottom))
    n = subdivisions+1
    faces = [(j*n+i,j*n+i+1,(j+1)*n+i+1,(j+1)*n+i) for j in range(n-1) for i in range(n-1)]
    obj = mesh(name,verts,faces,material)
    for poly in obj.data.polygons:
        for li in poly.loop_indices:
            i = obj.data.loops[li].vertex_index
            obj.data.uv_layers.active.data[li].uv = (i%n/subdivisions,i//n/subdivisions)
    return obj


def floors():
    start()
    seam = [(0,-1),(.11,-.39),(-.08,.12),(.04,.65),(-.04,1)]
    left = [(-1,-1)]+[(x-.023,y) for x,y in seam]+[(-1,1)]
    right = [(x+.023,y) for x,y in reversed(seam)]+[(1,-1),(1,1)]
    prism('West slab',left,0,.115)
    prism('East slab',right,0,.111)
    end('bodenplatte_riss',False)
    start()
    prism('Settled slab',[(-1,-1),(1,-1),(1,1),(-1,1)],0,lambda x,y:.08+.035*x+.011*y)
    end('bodenplatte_schief',False)
    start()
    block('Engraved slab',(0,0,.057),(2,2,.114),wear=.035)
    grid_patch('Inlay',1.64,1.64,'decal_gravur',bottom=.116)
    end('bodenplatte_gravur',False)
    start()
    block('Inlaid tile',(0,0,.055),(2,2,.11),'fliesen',.022)
    end('saalfliese',False)
    start()
    for j in range(3):
        for i in range(3):
            block('Inlay stone',(-2+i*2,-2+j*2,.028),(2,2,.056),'fliesen',.012)
    # Offset lozenges formed from colored stone strips, flush with the surrounding floor.
    for size in (2.70,2.52,1.44):
        for i,(x,y) in enumerate(((0,-size),(size,0),(0,size),(-size,0))):
            nx,ny=((size,0),(0,size),(-size,0),(0,-size))[i]
            tube('Tide inlay',[(x,y,.057),(nx,ny,.057)],[.018,.018],'metall',n=4)
    end('bodenornament',False)
    start();block('Coping',(0,0,.14),(2,.48,.28),wear=.04);end('randstein',False)
    for name,w,h in [('treppe',2,.50),('wassertreppe',2,.30),('saalstufe',5,.30)]:
        start()
        for i in range(3):
            height=h*(i+1)/3
            block('Step',(0,(i-1)*.52,height/2),(w,.52,height),wear=.014)
        end(name,False,note='Anstieg nach +Y.')
    start()
    block('Podium foot',(0,0,.13),(4,4,.26),wear=.055)
    block('Podium top',(0,0,.38),(3.86,3.86,.24),wear=.045)
    end('podest',False)
    start()
    block('Water coping',(0,0,.13),(2,.65,.26),'mauerstein',.04)
    block('Eroded lid',(0,-.10,.28),(2,.45,.06),'stein',.018)
    end('uferkante',False)


def masonry(length, z=0, rows=5, depth=.59, x0=0, y0=0, broken=None):
    for j in range(rows):
        n=max(2,round(length/1.05))
        cuts=[-length/2]+[-length/2+(i+(.35 if j%2 else 0))*length/n for i in range(1,n)]+[length/2]
        for i,(a,b) in enumerate(zip(cuts,cuts[1:])):
            if broken and j>=broken[i%len(broken)]:
                continue
            gap=.016
            block('Ashlar',(x0+(a+b)/2,y0,z+j*.54+.27),(b-a-gap,depth,.537),'mauerstein',.028)


def walls():
    for name,length,rows,broken in [
        ('mauer_2',2,5,None),('mauer_4',4,5,None),('mauer_bruch_a',4,5,[2,4,5,3]),
        ('mauer_bruch_b',4,5,[5,3,2,4]),('bruestung',4,2,None),('mauer_ende',2,5,[5,4])]:
        start()
        masonry(length,rows=rows,broken=broken)
        if not broken:
            block('Cap',(0,0,rows*.54+.15),(length,.60,.30),wear=.035)
        end(name)
    start()
    masonry(2,y0=.7)
    for i in range(5):
        block('Return',(0,-.27,.27+i*.54),(.59,1.35,.537),'mauerstein',.035)
    end('mauer_ecke')
    start()
    # Niche lip and backing are separate stones; lamp fits inside the recess.
    block('Backing',(0,.17,1.50),(2,.25,3),'mauerstein',.025)
    for x in (-.79,.79):
        block('Niche pier',(x,-.12,1.44),(.42,.36,2.88),'mauerstein',.035)
    block('Niche crown',(0,-.07,2.86),(2,.60,.28),'stein',.035)
    for i in range(7):
        t=i*math.pi/6
        block('Niche rim',(.57*math.cos(t),-.26,1.64+.57*math.sin(t)),(.19,.12,.19),'stein',.016)
    end('mauer_nische')
    start()
    block('Sill',(0,0,.52),(2,.60,1.04),'mauerstein',.035)
    block('Lintel',(0,0,2.70),(2,.60,.60),'mauerstein',.035)
    for x in (-.8,.8):
        block('Jamb',(x,0,1.81),(.40,.60,1.54),'mauerstein',.026)
    for x in (-.48,-.24,0,.24,.48):
        tube('Grille',[(x,0,1.04),(x,0,2.40)],[.025,.025],'bronze',n=6)
    end('mauer_gitter')


def radial_arch(name, opening, height, broken=False):
    start()
    inside = opening/2
    thickness = .42 if opening>=5 else .36
    spring = height-1.6
    for sign in (-1,1):
        x = sign*(inside+thickness/2)
        block('Pier base',(x,0,.13),(thickness,.82,.26),wear=.028)
        for z in (.61,1.34,2.07):
            block('Pier', (x,0,z),(thickness,.60,.72),'mauerstein',.028)
        block('Pier spring',(x,0,(2.43+spring)/2),(thickness,.72,spring-2.43),wear=.025)
    for k in range(13):
        if broken and 4<=k<=8:
            continue
        a,b=k*math.pi/13+.012,(k+1)*math.pi/13-.012
        coords = [(inside,a),(inside+thickness,a),(inside+thickness,b),(inside,b)]
        v=[(r*math.cos(t),y,spring+1.6*r/(inside+thickness)*math.sin(t)) for y in (-.34,.34) for r,t in coords]
        art.bevel(mesh('Arch stone',v,[(0,3,2,1),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],'stein'),.023)
    end(name,note=f'Lichte Weite {opening:g} m. Rahmen ohne bewegliche Flügel.',limit=8000 if opening>=5 else 3000)


def structures():
    start()
    block('Pedestal',(0,0,.17),(1.2,1.2,.34),wear=.045)
    ring('Raised seat',.34,.47,.12)
    end('saeule_sockel')
    start()
    ring('Lower collar',0,.43,.15)
    block('Shoulder',(0,0,.28),(.96,.96,.26),wear=.047)
    block('Abacus',(0,0,.49),(1.18,1.18,.16),wear=.041)
    end('saeule_kapitell')
    start()
    block('Pedestal',(0,0,.14),(1.14,1.14,.28),wear=.039)
    ring('Collar',.28,.45,.16)
    n=16
    outline=[(.39*math.cos(i*math.tau/n),.39*math.sin(i*math.tau/n)) for i in range(n)]
    prism('Fractured long shaft',outline,.44,lambda x,y:2.39+.22*x+.13*math.cos(10*y),wear=.022)
    end('saeule_bruch_hoch')
    start()
    obj=ring('Fallen drum',0,.40,1.15,n=16)
    for v in obj.data.vertices:
        x,y,z=v.co
        v.co=(z-.575,y,.4-x)
    end('saeulen_trommel')
    radial_arch('bogen_bruch',4,4.5,True)
    radial_arch('arkade',4,4.5)
    radial_arch('tor_rahmen',5,4.75)
    for name in ('tor_fluegel_links','tor_fluegel_rechts'):
        start()
        for j in range(6):
            block('Door board',((j-2.5)*.406,0,1.32),(.402,.16,2.64),'mauerstein',.014)
        for z in (.33,1.82,2.43):
            block('Bronze brace',(0,-.087,z),(2.44,.055,.10),'bronze',.016)
        sign=1 if name.endswith('rechts') else -1
        tube('Ring pull',[(sign*-.8,-.16,1.2),(sign*-.8,-.18,.96)],[.055,.042],'bronze',n=8)
        end(name,note=f'Einzelflügel; Drehpunkt lokal x={sign*1.22:g} m, z=0. Bewegungszustand bestimmt der Einbau.',limit=8000)


def textiles():
    for name in ('teppich_gerade','teppich_ende','teppich_kreuzung'):
        start()
        grid_patch('Woven cloth',2,2,'teppich')
        for x in (-.93,.93):
            tube('Selvedge',[(x,-1,.014),(x,1,.014)],[.014,.014],'metall',n=4)
        if name=='teppich_ende':
            for i in range(17):
                x=-.88+i*.11
                tube('Fringe',[(x,-.92,.014),(x,-1.05,.014)],[.009,.008],'metall',n=3)
        if name=='teppich_kreuzung':
            for x in (-.47,.47):
                for y in (-.47,.47):
                    tube('Corner stitch',[(x,y,.015),(x*.6,y*.6,.015)],[.018,.014],'metall',n=4)
        end(name,False)
    start()
    cloth=grid_patch('Woven banner',1.45,2.35,'banner',wall=True)
    for v in cloth.data.vertices:
        x,y,z=v.co
        v.co.y=.055*math.sin(x*11)+.04*math.sin(x*5+z*2)
        if z<.01:
            v.co.z=.19*(1-abs(x)/.725)
    tube('Crossbar',[(-.85,0,2.35),(.85,0,2.35)],[.045,.045],'bronze',n=8)
    end('banner',False,True,'Biegewert der Textilie wächst vom Träger oben nach unten.')
    folder=BASE/'bausatz/banner'
    # Correct the generic plant weight: lock the bar and all top vertices in both source and OBJ.
    for obj in art.PARTS['banner'][0]:
        col=obj.data.color_attributes['biegung']
        for vertex in obj.data.vertices:
            weight=max(0,min(1,(2.25-vertex.co.z)/2.25)) if obj==cloth else 0
            col.data[vertex.index].color=(weight,0,0,1)
    bpy.ops.object.select_all(action='DESELECT')
    for obj in art.PARTS['banner'][0]:
        obj.hide_set(False);obj.select_set(True)
    bpy.ops.wm.obj_export(filepath=str(folder/'banner.obj'),forward_axis='Y',up_axis='Z',
        export_triangulated_mesh=True,export_normals=True,export_uv=True,export_materials=True,
        export_selected_objects=True,apply_modifiers=True,export_colors=True,path_mode='RELATIVE')
    for obj in art.PARTS['banner'][0]:
        obj.hide_set(True);obj.select_set(False)


def fixtures():
    start()
    block('Altar base',(0,0,.16),(2.93,1.24,.32),'mauerstein',.047)
    block('Altar body',(0,0,.63),(2.76,1.09,.62),'stein',.048)
    block('Altar slab',(0,0,1.05),(3,1.3,.24),'fliesen',.034)
    for i in (-1,0,1):
        tube('Tide relief',[(i*.73-.17,-.55,.65),(i*.73,-.56,.80),(i*.73+.17,-.55,.65)],[.02]*3,'metall',n=6)
    end('altar')
    start()
    ring('Guardian plinth',0,.46,.17)
    # Abstract guardian: open stone mantles lean toward a floating faceted central wedge.
    for side in (-1,1):
        tube('Guardian mantle',[(side*.17,0,.15),(side*.37,.02,.48),(side*.42,0,.91),
            (side*.30,-.04,1.31),(side*.16,-.02,1.55)],[.17,.19,.16,.12,.045],'stein',n=8)
    prism('Guardian keystone',[(-.20,-.12),(.22,-.12),(.24,.08),(0,.22),(-.23,.08)],.66,
          lambda x,y:1.75-abs(x)*1.4,'fliesen',.026)
    end('waechterstatue',note='Abstraktes einteiliges Hauptstück auf dem Altar.',limit=8000)
    for name, count, height in [('kerzenleuchter',4,1.05),('kerzengruppe',3,.37)]:
        start();ring('Foot',0,.24,.10,'bronze')
        for i in range(count):
            a=i*math.tau/count
            x,y=.18*math.cos(a),.18*math.sin(a)
            h=height-.11*(i%2)
            tube('Bronze arm',[(0,0,.10),(x*.4,y*.4,h*.58),(x,y,h-.13)],[.045,.03,.021],'bronze',n=6)
            obj=ring('Wax',h-.13,.055,.13,'wachs',n=10)
            for v in obj.data.vertices:v.co.x+=x;v.co.y+=y
            art.marker('kerze',(x,y,h+.015))
        end(name,False)
    start()
    block('Wall mount',(0,.13,.36),(.23,.12,.68),'bronze',.03)
    ring('Lantern dish',0,.18,.07,'bronze',n=12)
    ring('Lantern cap',.41,.19,.09,'bronze',n=12)
    for a in range(6):
        x,y=.15*math.cos(a*math.tau/6),.15*math.sin(a*math.tau/6)
        tube('Cage',[(x,y,.05),(x,y,.42)],[.018,.018],'bronze',n=6)
    art.marker('laterne',(0,0,.22))
    end('wandlaterne',False)


def plants():
    for size,r,h in [('klein',.24,.27),('mittel',.36,.40),('gross',.54,.66)]:
        for name,mat in [('koralle','koralle_blau'),('bluete','bluete')]:
            start()
            ring('Root rosette',0,r*.26,.044,'koralle_fuss',n=10)
            for i in range(7):
                t=i*math.tau/7
                x,y=r*math.cos(t),r*math.sin(t)
                zz=h*RNG.uniform(.52,.98)
                p=[(0,0,.04),(x*.36,y*.36,zz*.50),(x,y,zz)]
                tube('Living stem',p,[.026,.018,.009],mat,n=6)
                for side in (-1,1):
                    u=t+side*.85
                    if name=='koralle':
                        q=(x*.58+r*.34*math.cos(u),y*.58+r*.34*math.sin(u),zz*.85)
                        tube('Coral fork',[p[1],q],[.016,.008],mat,n=5)
                    else:
                        petal=[p[-1],(x+.06*math.cos(u),y+.06*math.sin(u),zz+.015),
                              (x+.11*math.cos(t+side*.42),y+.11*math.sin(t+side*.42),zz+.062)]
                        mesh('Flared petal',petal,[(0,1,2)],mat)
            art.marker('koralle',(0,0,h*.73))
            end(f'{name}_{size}',False)
    for name,length in [('wasserpflanze',.31),('schilf',.38),('ranke',1.45)]:
        start()
        for i in range(9):
            t=i*math.tau/9
            x,y=.19*math.cos(t),.13*math.sin(t)
            h=length*RNG.uniform(.60,1)
            tube('Leaf',[(x*.3,y*.3,0),(x*.7,y*.7,h*.48),(x,y,h)],[.020,.012,.002],'schilf',n=5)
        end(name,False,True)
    for name,models in [('geroell',7),('kiesel',9),('muscheln',5)]:
        start()
        for i in range(models):
            x,y=RNG.uniform(-.45,.45),RNG.uniform(-.36,.36)
            r=RNG.uniform(.045,.13)
            points=[(x+r*math.cos(a*math.tau/7),y+r*.75*math.sin(a*math.tau/7)) for a in range(7)]
            prism('Shell' if name=='muscheln' else 'Shingle',points,0,r*.48,'wachs' if name=='muscheln' else 'stein',.009)
        end(name,False)


def decals():
    for name in ('decal_moos','decal_riss','decal_algen','decal_pfuetze','decal_gravur','decal_muscheln'):
        start();grid_patch(name,1.8,1.8,name);end(name,False,note='Flaches Alpha-Decal, im Einbau minimal über die Zielfläche setzen.')


def import_old():
    for path in sorted((BASE/'bausatz').glob('*/*.json')):
        name=path.stem
        if name in art.PARTS:
            continue
        old=set(bpy.data.objects)
        bpy.ops.wm.obj_import(filepath=str(path.with_suffix('.obj')), forward_axis='Y',up_axis='Z')
        objects=[o for o in bpy.data.objects if o not in old and o.type=='MESH']
        m=json.loads(path.read_text(encoding='utf-8'));markers=[]
        collection=bpy.data.collections.new(name)
        bpy.context.scene.collection.children.link(collection)
        for o in objects:
            for c in list(o.users_collection):c.objects.unlink(o)
            collection.objects.link(o);o.hide_set(True);o.hide_render=True
        for mark in m['licht_marker']:
            o=bpy.data.objects.new(mark['art'],None);collection.objects.link(o);o.location=mark['position_m'];markers.append(o)
        art.PARTS[name]=(objects,markers,m)


def build():
    art.reset();art.setup_materials()
    for name in ('fliesen','teppich','mauerstein','koralle_blau','bluete','schilf','banner',
                 'decal_moos','decal_riss','decal_algen','decal_pfuetze','decal_gravur','decal_muscheln'):
        mat=art.material(name,(.3,.4,.45),image=f'materialien/{name}/{name}_farbe.png',
                         emission=.30 if name in ('koralle_blau','bluete') else 0)
        if name.startswith('decal_'):
            tex=next(n for n in mat.node_tree.nodes if n.type=='TEX_IMAGE')
            bs=mat.node_tree.nodes.get('Principled BSDF')
            mat.node_tree.links.new(tex.outputs['Alpha'],bs.inputs['Alpha'])
            mat.surface_render_method='DITHERED'
    art.material('metall',(.29,.19,.09),.55,metal=.38)
    art.material('wachs',(.66,.62,.48),.82)
    floors();walls();structures();textiles();fixtures();plants();decals();import_old()
    for name,(objects,markers,info) in art.PARTS.items():
        for obj in objects+markers:
            obj['bauteil']=name
        bpy.data.collections[name]['bauteil']=name
    for image in bpy.data.images:
        if image.source=='FILE' and not image.packed_file:image.pack()
    bpy.ops.wm.save_as_mainfile(filepath=str(BASE/'quellen/bausatz.blend'))
    print('PASS kit exported',len(art.PARTS),'parts')


if __name__=='__main__':
    build()
