"""Verify kit exports, placement references and the periodic caustic image data."""
import hashlib
import json
import math
import sys
from pathlib import Path

BASE=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(BASE.parents[2]/'.cache/technikbuch-python'))
from PIL import Image,ImageDraw
import numpy as np

parts={};vertices={}
errors=[]
for path in sorted((BASE/'bausatz').glob('*/*.json')):
    m=json.loads(path.read_text(encoding='utf-8'));name=m['name'];parts[name]=m
    counts={'v':0,'vt':0,'vn':0};points=[];faces=0
    for line in path.with_suffix('.obj').read_text(encoding='utf-8').splitlines():
        fields=line.split()
        if not fields:continue
        kind=fields[0]
        if kind in counts:counts[kind]+=1
        if kind=='v':points.append(tuple(float(v) for v in fields[1:]))
        elif kind=='f':
            faces+=1
            valid=len(fields)==4
            for corner in fields[1:]:
                a=corner.split('/')
                if len(a)!=3 or any(not v for v in a):valid=False;continue
                valid=valid and all(0<int(v)<=counts[k] for v,k in zip(a,('v','vt','vn')))
            if not valid:errors.append(f'{name}: invalid triangle/vertex attributes')
    if not (50<=faces<=(8000 if name.startswith('tor_') or name=='waechterstatue' else 3000) and m['dreiecke']==faces):
        errors.append(name+': triangle count')
    a=np.array(points)
    vertices[name]=a[:,:3]
    if not np.isfinite(a).all() or abs(a[:,2].min())>1e-4 or (abs(a[:,:2].max(0)+a[:,:2].min(0))>.0003).any():
        errors.append(name+': ground origin or coordinates')
    if not np.allclose(a[:,:3].max(0)-a[:,:3].min(0),m['masse_m'],atol=.0002):
        errors.append(name+': dimensions')
    if m['schwingt']:
        if a.shape[1]!=6 or a[:,3].max()<.7:errors.append(name+': red bend weight missing')
        elif name=='banner' and a[a[:,2]>2.30,3].max()>.01:errors.append(name+': moving crossbar')
        elif name!='banner' and a[a[:,2]<=.10,3].max()>.01:errors.append(name+': moving root')
    for line in path.with_suffix('.mtl').read_text(encoding='utf-8').splitlines():
        if line.startswith(('map_Kd ','map_Ke ','map_d ')) and not (path.parent/line.split(' ',1)[1]).exists():
            errors.append(name+': missing material image')

for path in (BASE/'materialien').glob('*/*.png'):
    with Image.open(path) as im:
        if im.width!=im.height or im.width not in (256,512,1024,2048):
            errors.append(path.name+': texture size')
        if path.parent.name in ('kaustik','mauerstein','fliesen','teppich'):
            a=np.array(im)
            if not np.array_equal(a[0],a[-1]) or not np.array_equal(a[:,0],a[:,-1]):errors.append(path.name+': periodic margins')

frames=sorted((BASE/'materialien/kaustik').glob('kaustik_*.png'))
if len(frames)!=16:errors.append('caustics frame count')
else:
    data=[np.array(Image.open(f),dtype=float) for f in frames]
    steps=[np.abs(data[i]-data[(i+1)%16]).mean() for i in range(16)]
    if min(steps)<=0 or steps[-1]>max(steps[:-1])*1.15:errors.append('caustics seam')

layout=json.loads((BASE/'platzierung.json').read_text(encoding='utf-8'))
plan_bytes=(BASE/layout['grundriss']).read_bytes()
plan=json.loads(plan_bytes)
if layout['grundriss_sha256']!=hashlib.sha256(plan_bytes).hexdigest():
    errors.append('Placement greybox revision drift')
if layout['sichtbare_dreiecke_fensterprobe_max']>150000:errors.append('triangle window budget')
if len([p for p in layout['teile'] if p['rolle']=='tor'])!=4:errors.append('gate frame count')
if len([p for p in layout['teile'] if p['rolle']=='torfluegel'])!=8:errors.append('gate wing count')
circles={e['id']:e for e in plan['elemente'] if e['form']=='kreis'}
for p in layout['teile']:
    if p['teil'] not in parts or not all(math.isfinite(s) and s>0 for s in p['skalierung']):errors.append('invalid placement')
    if p['rolle']=='flachdekor' and p['position_m'][2]+p['skalierung'][2]*parts[p['teil']]['masse_m'][2]>.401:
        errors.append('height on open floor')
    key=p.get('grundriss_id')
    if p['rolle']=='struktur' and isinstance(key,str) and key in circles:
        e=circles[key];v=vertices[p['teil']]*p['skalierung']
        angle=math.radians(p['drehung_z_grad'])
        rotation=np.array([[math.cos(angle),math.sin(angle)],[-math.sin(angle),math.cos(angle)]])
        xy=v[:,:2]@rotation+np.array(p['position_m'][:2])-np.array(e['mitte'])
        if np.linalg.norm(xy,axis=1).max()>e['radius']+.001:
            errors.append(key+': model exceeds blocking footprint')
if '--contact' in sys.argv and not errors:
    kit=BASE/'bausatz'
    names=json.loads((kit/'_panel_namen.json').read_text(encoding='utf-8'))
    panels=math.ceil(len(names)/6)
    sheet=Image.new('RGB',(960,math.ceil(panels/2)*292),'#182432')
    draw=ImageDraw.Draw(sheet)
    for p in range(panels):
        with Image.open(kit/f'_panel_{p}.png') as image:
            x,y=(p%2)*480,(p//2)*292
            sheet.paste(image.resize((480,270),Image.Resampling.LANCZOS),(x,y))
            for i,n in enumerate(names[p*6:p*6+6]):
                row=i//3
                # The north row is rendered higher on screen.
                ty=239 if row==0 else 111
                tx=50+i%3*153
                draw.text((x+tx,y+ty),n,fill='#f0e2c7',stroke_width=1,stroke_fill='#13202a')
    sheet.save(kit/'uebersicht.png',optimize=True)
print(('FAIL' if errors else 'PASS'),len(parts),'model exports;',len(layout['teile']),'placements;',len(frames),'caustic frames')
for error in errors[:35]:print(error)
raise SystemExit(bool(errors))
