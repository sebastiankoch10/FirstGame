"""Read-only validation of the delivered 3D sample and its external exports."""
import json
import math
import struct
from pathlib import Path
BASE=Path(__file__).resolve().parents[1]
errors=[]
total=0
parts=list((BASE/'bausatz').glob('*/*.json'))
for path in parts:
    m=json.loads(path.read_text(encoding='utf-8'));folder=path.parent
    lines=(folder/f'{m["name"]}.obj').read_text(encoding='utf-8').splitlines()
    vertices=[list(map(float,l.split()[1:])) for l in lines if l.startswith('v ')]
    faces=[l.split()[1:] for l in lines if l.startswith('f ')]
    norms=[l for l in lines if l.startswith('vn ')];uvs=[l for l in lines if l.startswith('vt ')]
    if not vertices or not faces or not norms or not uvs:errors.append(m['name']+': missing geometry/UV/normals')
    if any(len(f)!=3 or any(len(v.split('/'))!=3 or not all(v.split('/')) for v in f) for f in faces):errors.append(m['name']+': nontriangle/unindexed face')
    if len(faces)!=m['dreiecke'] or not 50<=len(faces)<=3000:errors.append(m['name']+': triangles')
    lo=[min(v[j] for v in vertices) for j in range(3)];hi=[max(v[j] for v in vertices) for j in range(3)]
    if abs(lo[2])>.0001 or any(abs(lo[j]+hi[j])>.0002 for j in (0,1)):errors.append(m['name']+': ground-centered origin')
    if any(abs(hi[j]-lo[j]-m['masse_m'][j])>.0002 for j in range(3)):errors.append(m['name']+': dimensions')
    if any(not math.isfinite(x) for v in vertices for x in v):errors.append(m['name']+': nonfinite vertex')
    if m['schwingt'] and (any(len(v)!=6 for v in vertices) or max(v[3] for v in vertices)<.9 or min(v[3] for v in vertices)>.01):errors.append(m['name']+': bend-weight colors')
    if m['schwingt'] and any(v[3]>.005 for v in vertices if v[2]<=.1):errors.append(m['name']+': moving root')
    if m['name']=='bogen':
        opening=2*min(abs(v[0]) for v in vertices if v[2]<.26)
        if opening<3.999:errors.append(f'bogen: base opening {opening:.3f}m below4m')
    for l in lines:
        if l.startswith('mtllib '):
            material=folder/l.removeprefix('mtllib ')
            if not material.exists():errors.append(m['name']+': missing MTL');continue
            for ml in material.read_text(encoding='utf-8').splitlines():
                if ml.startswith(('map_Kd ','map_Ke ')) and not (material.parent/ml.split(' ',1)[1]).exists():errors.append(m['name']+': missing texture '+ml)
    total+=len(faces)
for path in (BASE/'materialien').glob('*/*.png'):
    with path.open('rb') as f:header=f.read(24)
    w,h=struct.unpack('>II',header[16:24])
    if w!=h or w<256 or w>2048 or (w&(w-1)):errors.append(str(path)+': texture dimensions')
scene=json.loads((BASE/'stilprobe/pruefung.json').read_text(encoding='utf-8'))
if scene['dreiecke_sichtbare_szene']>150000:errors.append('scene triangle budget')
for key,val in [('fov_vertikal_grad',28),('neigung_grad',52),('abstand_m',22.6)]:
    if abs(scene['kamera'][key]-val)>.0001:errors.append('camera '+key)
if not (BASE/'quellen/stilprobe.blend').exists():errors.append('missing blend source')
for n in ('vorschau_1.png','vorschau_2_scharf.png'):
    if not (BASE/'stilprobe'/n).exists():errors.append('missing preview '+n)
print(('FAIL' if errors else 'PASS')+f' style sample: {len(parts)} parts, {total} unique triangles, {scene["dreiecke_sichtbare_szene"]} scene triangles, OBJ/MTL/UV/normals/material paths/bend weights/origins/camera')
for error in errors:print(error)
raise SystemExit(bool(errors))
