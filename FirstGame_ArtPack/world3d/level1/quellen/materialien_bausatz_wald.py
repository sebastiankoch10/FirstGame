"""Ground and cut-out source textures for the approved forest kit."""

import math
from pathlib import Path
from random import Random

import numpy as np
from PIL import Image, ImageDraw

from materialien_wald import MAT, leaf_slice, save, seamless


def build():
    soil=np.asarray(Image.open(MAT/"waldboden_erde/waldboden_erde_farbe.png"),dtype=float)
    dark=(soil*.76+np.mean(soil,axis=(0,1))*.18+[2,2,1]).clip(0,255)
    save("bosslichtung_boden",Image.fromarray(seamless(dark)))
    save("kiefer_blatt",leaf_slice("pine",(.12,.07,.87,.51)))
    cones=Image.new("RGB",(512,512),(22,49,44))
    d=ImageDraw.Draw(cones)
    rng=Random(31147)
    for _ in range(5100):
        x,y=rng.randrange(512),rng.randrange(512)
        p=rng.choice(((36,66,57),(55,81,60),(30,62,55),(45,74,63),(71,91,67)))
        d.line([(x-3,y+1),(x,y),(x+3,y+2)],fill=p,width=1)
    save("laub_kiefer",Image.fromarray(seamless(np.asarray(cones))))

    for name in ("moos","wurzeln","erde","pfuetze","pilzring"):
        im=Image.new("RGBA",(256,256))
        paint=ImageDraw.Draw(im);rng=Random(99+len(name))
        if name=="wurzeln":
            for i in range(17):
                a=i*.753
                p=[(128+math.cos(a+t*.17)*r,128+math.sin(a+t*.17)*r*.77)
                   for t,r in enumerate((4,31,66,104))]
                paint.line(p,fill=(57,44,31,232),width=rng.randrange(2,7))
                paint.line([(x+.4,y-1) for x,y in p[1:]],fill=(99,78,43,199),width=2)
        elif name=="pfuetze":
            points=[(128+math.cos(t)*rng.uniform(82,110),128+math.sin(t)*rng.uniform(55,83))
                    for t in (math.tau*i/26 for i in range(26))]
            paint.polygon(points,fill=(34,55,60,159))
            for i in (0,8,17):
                paint.line(points[i:i+4],fill=(70,95,84,165),width=2)
        else:
            for i in range(86 if name!="pilzring" else 19):
                a=rng.uniform(0,math.tau)
                radius=rng.uniform(14,108) if name!="pilzring" else rng.uniform(75,108)
                x,y=128+math.cos(a)*radius,128+math.sin(a)*radius*.76
                w=rng.uniform(2,12)
                color=rng.choice({
                    "moos":((39,61,36,160),(51,77,44,216),(86,100,51,196)),
                    "erde":((69,48,30,168),(79,56,36,185),(92,68,39,165)),
                    "pilzring":((56,159,139,220),(69,181,137,197),(79,118,123,206)),
                }[name])
                paint.polygon([(x-w,y),(x-w*.44,y-3),(x+w*.18,y-w*.39),(x+w,y+2),(x+w*.2,y+w*.39)],fill=color)
        save("decal_"+name,im)


if __name__=="__main__":
    build()
