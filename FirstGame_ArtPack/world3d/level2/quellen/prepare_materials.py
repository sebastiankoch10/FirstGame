"""Normalize the authored Imagegen albedo; no game code or external references."""
import sys
from pathlib import Path
BASE=Path(__file__).resolve().parents[1]
ROOT=BASE.parents[2]
sys.path.insert(0,str(ROOT/'.cache/technikbuch-python'))
import numpy as np
from PIL import Image

raw=Image.open(BASE/'quellen/kalkstein_imagegen.png').convert('RGB')
a=np.array(raw.resize((1024,1024),Image.Resampling.LANCZOS)).astype(float)
# Blend only the edge margins to a common periodic endpoint.
for axis in (0,1):
    v=np.swapaxes(a,0,axis)
    for k in range(64):
        weight=.25*(1+np.cos(np.pi*k/63))
        left=v[k].copy();right=v[-1-k].copy()
        v[k]=(1-weight)*left+weight*right
        v[-1-k]=(1-weight)*right+weight*left
    v[-1]=v[0]
    a=np.swapaxes(v,0,axis)
out=BASE/'materialien/kalkstein/kalkstein_farbe.png'
out.parent.mkdir(parents=True,exist_ok=True)
Image.fromarray(np.uint8(np.clip(a,0,255))).save(out)
assert np.array_equal(a[0],a[-1]) and np.array_equal(a[:,0],a[:,-1])
lum=a.mean(axis=2);variation=np.clip((lum-lum.mean())/255,-.15,.15)
for name,tint in [('bronze',(108,77,51)),('moos',(53,89,61)),('koralle',(133,78,180)),('koralle_fuss',(72,76,108))]:
    dest=BASE/'materialien'/name;dest.mkdir(parents=True,exist_ok=True)
    rgb=np.clip(np.array(tint)[None,None,:]*(1+variation[...,None]*.7),0,255).astype(np.uint8)
    tex=Image.fromarray(rgb).resize((512,512),Image.Resampling.LANCZOS)
    tex.save(dest/f'{name}_farbe.png')
    if name=='koralle':tex.save(dest/f'{name}_leuchten.png')
print('PASS periodic1024 albedo, built-in Imagegen source')
