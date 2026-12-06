"""Paint repeatable temple surfaces and individual decal masks."""

import math
from random import Random

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

from materialien_tempel import ROOT, save


def build():
    tile=np.asarray(Image.open(ROOT/"materialien/hofpflaster/hofpflaster_farbe.png"),dtype=float)
    y,x=np.mgrid[:1024,:1024]
    phase=math.tau/1024
    soft=np.sin((x*3+y*5)*phase)+np.cos((x*6-y*3)*phase)*.6
    for name,color,bias,cell in (("hallenfliesen",(.98,.94,.87),9,256),
                                 ("nassstein",(.55,.74,.79),7,128)):
        u,v=x%cell,y%cell
        edge=np.minimum.reduce((u,cell-1-u,v,cell-1-v))
        f=tile*np.array(color)+bias+soft[...,None]*4
        f-=np.where(edge<4,20,np.where(edge<8,7,0))[...,None]
        f=np.uint8(np.clip(f,0,255));f[-1]=f[0];f[:,-1]=f[:,0]
        save(name,Image.fromarray(f))
    rng=Random(62168)
    for key in ("riss","moos","laub","wurzeln","rinne","russ"):
        layer=Image.new("RGBA",(256,256));d=ImageDraw.Draw(layer)
        if key in ("riss","wurzeln","rinne"):
            base={"riss":(29,25,20,124),"wurzeln":(66,43,29,220),"rinne":(45,99,104,144)}[key]
            for i in range({"riss":7,"wurzeln":8,"rinne":3}[key]):
                path=[(12+j*32,128+(i-3)*9+32*math.sin(j*.72+i)+rng.randrange(-7,8)) for j in range(8)]
                d.line(path,fill=base,width=rng.randrange(2,7) if key!="rinne" else rng.randrange(9,24),joint="curve")
                if key!="riss":
                    d.line([(x,y-2) for x,y in path[1:-1]],fill=(120,99,67,133) if key=="wurzeln" else (88,151,154,120),width=2)
        elif key=="russ":
            for i in range(21):
                r=94-i*4
                d.ellipse((128-r,128-r*.81,128+r,128+r*.81),fill=(28,23,19,10+i*7))
            layer=layer.filter(ImageFilter.GaussianBlur(8))
        else:
            for i in range(154):
                a=rng.uniform(0,math.tau);r=rng.uniform(12,104)
                u,v=128+r*math.cos(a),128+r*math.sin(a)*.70
                w=rng.uniform(1,8)
                colors=((54,67,39,158),(73,78,42,183),(90,94,58,150)) if key=="moos" else ((116,48,29,209),(143,69,32,220),(93,39,34,179))
                d.polygon([(u-w,v),(u-w*.32,v-w*.45),(u+w,v+.12*w),(u+w*.1,v+w*.52)],fill=rng.choice(colors))
        save("decal_"+key,layer)

    # Hard alpha for the individual vine leaves; the background carries no colour.
    leaf=Image.new("RGBA",(256,256));d=ImageDraw.Draw(leaf)
    d.line([(128,248),(119,149),(127,12)],fill=(90,61,41,255),width=5)
    for i in range(12):
        h=239-i*18
        for side in (-1,1):
            reach=rng.uniform(14,53)*(1-i*.044)
            tx=124+side*reach
            d.polygon([(124,h),(tx+side*6,h-12),(tx+side*13,h-8),(tx+side*13,h-.3),(tx,h+6)],fill=rng.choice(((104,46,34,255),(136,60,37,255),(73,69,45,255))))
            d.line([(124,h),(tx,h-6)],fill=(168,89,47,255),width=1)
    save("wein_blatt",leaf)

    banner=Image.new("RGB",(512,512),(87,49,39));d=ImageDraw.Draw(banner)
    for x in range(512):
        step=round(8*math.sin(x*.044)+3*math.sin(x*.36))
        d.line((x,0,x,512),fill=(87+step,49+step//2,39+step//3))
    for x in (38,52,460,474):
        d.line((x,0,x,512),fill=(142,108,66),width=4)
    outline=((256,117),(307,201),(374,229),(295,256),(256,378),(217,256),(138,229),(205,201),(256,117))
    d.line(outline,fill=(147,113,72),width=7)
    for x,y in ((70,92),(443,92),(70,421),(443,421)):
        d.polygon([(x,y-9),(x+9,y),(x,y+9),(x-9,y)],fill=(152,125,81))
    save("bannerstoff",banner)

    glow=Image.new("RGB",(256,256));d=ImageDraw.Draw(glow)
    for i in range(22):
        x,y=rng.randint(12,244),rng.randint(12,244)
        d.line(((x,y),(x-5,y-11),(x+1,y-22)),fill=rng.choice(((30,169,143),(81,208,184),(12,80,89))),width=rng.randint(2,6))
    save("abstieg_glimmstein",Image.blend(Image.new("RGB",glow.size,(30,65,68)),glow,.48))
    glow.save(ROOT/"materialien/abstieg_glimmstein/abstieg_glimmstein_leuchten.png")


if __name__=="__main__":
    build()
