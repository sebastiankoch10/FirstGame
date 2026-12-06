"""Author and check seven northbound cloud strikes on the two-contact pixel grid."""

import json
from math import cos, radians, sin
from pathlib import Path
from random import Random

import numpy as np
from PIL import Image, ImageDraw


ROOT=Path(__file__).parent
KEY="gewitterwolke_schlag_nord"
SIDE=512
TARGET=(384,102)
LAYERS=("ferne","kern","naehe")
SPECS=((0,280),(20,150),(20,280),(40,150),(40,280),(60,150),(60,280))
TONE=(24,48,80,112,152,188,224,255)


def rgba(level,alpha):
    return (level,level,level,alpha)


def geometry(angle,length,frame):
    phi=radians(angle)
    target=np.array(TARGET,dtype=float)
    cloud=target+np.array([-sin(phi),cos(phi)])*length
    up=(target-cloud)/length
    cross=np.array([-up[1],up[0]])
    rng=Random(1700+angle*7+length+(27 if frame==4 else 0))
    count=round(length/8)
    z=np.linspace(0,1,count+1)
    line=[cloud+up*t*length+cross*sin(np.pi*t)*(rng.uniform(-7,7)+sin(t*19)*9)
          for t in z]
    return cloud,line,up,cross,z


def frame_set(angle,length,f):
    cloud,guide,up,cross,z=geometry(angle,length,f)
    im={key:Image.new("RGBA",(SIDE,SIDE)) for key in LAYERS}
    draws={k:ImageDraw.Draw(v) for k,v in im.items()}
    reach=(.22,.65,1,1,.95,.77,.53,.27)[f]
    power=(79,144,255,194,147,108,71,42)[f]
    peak=f in (2,3)
    width=(2,3,7,5,4,3,2,1)[f]
    for i,(a,b) in enumerate(zip(guide,guide[1:])):
        t=z[i]
        if t>=reach or (f>=5 and i%6==5):
            continue
        maximum=min(1,(t+.004)*8)
        alpha=round(power*maximum)
        segment=[tuple(a),tuple(b)]
        draw=draws["kern"]
        draw.line(segment,rgba(80,alpha),width=width+2)
        draw.line(segment,rgba(224 if peak else 152,alpha),width=max(1,width-1))
        if peak and i%5!=0:
            p=a-cross*.45
            q=b-cross*.45
            draw.line([tuple(p),tuple(q)],rgba(255,alpha),width=1)
    for n,pos in enumerate((.17,.29,.45,.57,.72,.86)):
        if pos>reach or (n%2 and f not in (2,3,4)):
            continue
        start=guide[round(pos*(len(z)-1))]
        bow=(12+(n*13)%31)*(1 if n%2==0 else -1)
        path=[tuple(start+off*cross+dt*up) for off,dt in (
            (0,0),(.38*bow,10),(.25*bow,21),(.86*bow,24),(bow,31))]
        alpha=round(power*(.52 if peak else .33))
        draws["ferne"].line(path,rgba(80,alpha),width=3 if peak else 2)
        draws["ferne"].line(path,rgba(152,alpha),width=1)
    if f in (2,3,4,5,6):
        rng=Random(length+angle)
        for i in range(13):
            x,y=TARGET
            dx,dy=rng.uniform(-1,1),rng.uniform(-1,1)
            travel=(f-1)*rng.uniform(1,3)
            arm=[(x+dx*travel*.42,y+dy*travel*.35),(x+dx*travel,y+dy*travel),
                 (x+dx*(travel+3),y+dy*(travel+2))]
            draws["naehe"].line(arm,rgba(224 if i%4==0 else 152,round(power*.85)),width=2 if peak and i%4==0 else 1)
    return cloud,im


def main():
    rows=[]
    sources=[]
    for angle,length in SPECS:
        frames=[frame_set(angle,length,f) for f in range(8)]
        cloud=frames[0][0]
        rows.append(dict(label=f"{angle} Grad {length} WE nord",phase="einmal",columns=8,
                         neigung_grad=angle,laenge_welteinheiten=length,
                         wolkenkontakt=[round(float(t)/SIDE,6) for t in cloud]))
        sources.append(frames)
    for layer in LAYERS:
        atlas=Image.new("RGBA",(SIDE*16,SIDE*14))
        for r,frames in enumerate(sources):
            for f,(_,planes) in enumerate(frames):
                image=planes[layer]
                a=np.asarray(image)
                ink=a[...,3]>0
                assert np.isin(a[ink,0],TONE).all() and not np.any(a[~ink])
                assert not any((ink[0,:].any(),ink[-1,:].any(),ink[:,0].any(),ink[:,-1].any()))
                atlas.paste(image.resize((SIDE*2,SIDE*2),Image.Resampling.NEAREST),
                            (f*SIDE*2,r*SIDE*2))
        atlas.save(ROOT/f"{KEY}_{layer}.png",compress_level=7)
    index=Image.new("RGB",(1760,7*155+22),"#202e3a")
    draw=ImageDraw.Draw(index)
    for r,frames in enumerate(sources):
        draw.text((10,r*155+55),rows[r]["label"],fill="#edf2f2")
        for f,(_,planes) in enumerate(frames):
            view=Image.new("RGBA",(SIDE,SIDE))
            for layer in LAYERS:
                view=Image.alpha_composite(view,planes[layer])
            cut=view.crop((117,75,421,394)).resize((139,144),Image.Resampling.NEAREST)
            index.paste(cut,(155+f*179,12+r*155),cut)
    index.save(ROOT/"kontakt.png",compress_level=7)
    manifest=dict(name=KEY,cell=[1024,1024],art_pixel=2,anchor=[TARGET[0]/SIDE,TARGET[1]/SIDE],
                  columns=8,hit_column=3,sheets=[dict(file=f"{KEY}_{p}.png",layer=p) for p in LAYERS],
                  rows=rows,notes="Ansatz bezeichnet das nördliche Ziel. Wolke unterhalb davon registrieren; von dort alpha-auslaufend.",
                  sources={"herkunft":"Von Codex gezeichnet. Südlicher Bogen als Formreferenz."})
    (ROOT/"lieferung.json").write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    print("PASS: sieben Lagen, drei RGBA-Ebenen, 2x2-Raster, Ziel- und Wolkenpunkt")


if __name__=="__main__":
    main()
