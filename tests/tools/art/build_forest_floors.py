"""Seamless, independently seeded 8 m terrain tiles for the forest kit."""
from pathlib import Path
import sys
import numpy as np
from PIL import Image, ImageDraw
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'assets'))
from art_paths import WORLD3D

ROOT = WORLD3D/'level1'/'materialien'
BASES = dict(waldboden_erde=(47,45,42),waldboden_moos=(43,53,36),waldboden_laub=(49,43,38),
             weg_platten=(45,46,45),bosslichtung_boden=(46,43,40))
N = 1024
Y,X = np.mgrid[:N,:N].astype('float32')


def tile(name, color, seed):
    rng = np.random.default_rng(seed)
    def noise(freq):
        field = rng.standard_normal((freq,freq)).astype('float32')
        f = np.arange(N,dtype='float32')*freq/N
        i = f.astype(int)
        j = (i+1)%freq
        w = f-i
        w = (w*w*(3-2*w)).astype('float32')
        band = field[:,i]*(1-w)+field[:,j]*w
        return band[i]*(1-w[:,None])+band[j]*w[:,None]
    earth = sum(noise(freq)*amp for freq,amp in [(4,3),(10,4),(27,3),(74,2.7),(186,2.1),(418,2)])
    base = np.array(color,dtype='float32')+earth[...,None]
    base += noise(35)[...,None]*[1.8,.4,-1.7]
    h = noise(112)*1.3+noise(409)*1.6
    if name=='weg_platten':
        # Staggered split flagstones with weathered edges and recessed joints.
        wy = Y+noise(17)*2.1+noise(77)*.95+noise(284)*.7+noise(5)*6
        row = np.floor(wy/128).astype(int)
        wx = X+noise(28)*3+noise(116)*1.3+row%2*104+noise(6)*7
        col = np.floor(wx/(N/5)).astype(int)
        joint = np.minimum(64-np.abs(wy%128-64),102.4-np.abs(wx%204.8-102.4))
        slab = rng.uniform(-5,6,(8,5))[row%8,col%5]
        base += (slab-18*np.exp(-joint*.21))[...,None]
        h += 17*np.minimum(1,joint/9)
        base[:,:,1] += 3*np.exp(-joint*.3)
    if name=='waldboden_moos':
        patches = noise(6)+.47*noise(17)+.25*noise(63)+.14*noise(281)
        velvet = np.clip(.62+patches*.75,0,1)
        h += velvet*(6+noise(336)*2.1)
        base += (velvet-.5)[...,None]*[3,18,-6]
    if name=='bosslichtung_boden':
        # Dark seams between broken basalt plates, broad enough to leave the centre quiet.
        u,v=X+noise(34)*2+noise(115),Y+noise(41)*2+noise(142)
        low,second = np.full_like(X,1e8),np.full_like(X,1e8)
        for j in range(6):
            for i in range(6):
                dx=(u-(i+rng.random())*N/6+512)%N-512
                dy=(v-(j+rng.random())*N/6+512)%N-512
                sq=dx*dx+dy*dy
                second=np.minimum(second,np.maximum(low,sq))
                low=np.minimum(low,sq)
        gap=np.sqrt(second)-np.sqrt(low)
        h+=np.minimum(gap*.73,9)
        base-=np.exp(-.3*gap)[...,None]*12
    h += noise(730)
    base += (np.roll(h,1,axis=1)-np.roll(h,-1,axis=0))[...,None]*1.18
    base += rng.normal(0,1.8,(N,N,1))
    canvas=Image.fromarray(np.uint8(np.clip(base,0,255)))
    d=ImageDraw.Draw(canvas)
    # Draw bevels and leaf veins in a single periodic domain, including the corners.
    for j in range({'waldboden_erde':2300,'waldboden_laub':1800,'waldboden_moos':5000}.get(name,520)):
        x,y=rng.integers(0,N,2)
        c=np.array(color)+rng.integers(-12,13)
        leaf=name=='waldboden_laub' and j%5!=0
        tuft=name=='waldboden_moos'
        if leaf:
            c=np.array([(93,59,32),(74,53,33),(67,42,29),(87,75,43),(48,50,31)])[j%5]+rng.integers(-9,6)
        if tuft:
            c+=np.array([6,14,-3])
        r=rng.uniform(5,15) if leaf else rng.uniform(1,4 if tuft else 7)
        a=rng.uniform(0,6.283)
        u,v=np.cos(a)*r,np.sin(a)*r
        for ox in ([0,N] if x<22 else ([0,-N] if x>N-22 else [0])):
            for oy in ([0,N] if y<22 else ([0,-N] if y>N-22 else [0])):
                def pt(t,b=0):
                    return (round(x+ox+t*u-b*v),round(y+oy+t*v+b*u))
                if tuft:
                    d.line([pt(0),pt(.7,.3),pt(1)],tuple(c))
                elif leaf:
                    d.polygon([pt(-1),pt(-.36,-.45),pt(.4,-.33),pt(1),pt(.25,.48),pt(-.3,.4)],tuple(c-13))
                    d.polygon([pt(-1),pt(-.36,-.45),pt(.4,-.33),pt(1)],tuple(c))
                    d.line([pt(-1.22),pt(.55)],tuple(c+9))
                else:
                    d.polygon([pt(-1),pt(-.2,-.68),pt(.8,-.4),pt(1,.41),pt(.14,.66)],tuple(c-10))
                    d.polygon([pt(-1),pt(-.2,-.68),pt(.8,-.4),pt(.15,.16)],tuple(c+6))
    arr=np.array(canvas,dtype=float)
    for axis in (0,1):
        dif=np.abs(arr-np.roll(arr,1,axis=axis)).mean(axis=(1-axis,2))
        assert .52 < dif[0]/np.median(dif) < 1.65,(name,axis,dif[0],np.median(dif))
    return canvas


if __name__=='__main__':
    for i,(name,base) in enumerate(BASES.items()):
        image=tile(name,base,1812+i)
        image.save(ROOT/name/(name+'_farbe.png'))
        print('PASS',name,'1024, X/Y periodic')
