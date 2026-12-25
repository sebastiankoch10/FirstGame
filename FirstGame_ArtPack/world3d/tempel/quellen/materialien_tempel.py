"""Original albedo tiles for the upper temple. Preview lights live in Blender."""

from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter


ROOT = Path(__file__).resolve().parents[1]


PAINTED = {"kalkstein_hoch", "kalkstein_dunkel", "hofpflaster", "hallenfliesen", "nassstein", "tempel_bronze", "wein_blatt"}   # materialien_gemalt.py, 25.12.2026


def save(name, image):
    if name in PAINTED:
        return
    p=ROOT/"materialien"/name
    p.mkdir(parents=True,exist_ok=True)
    image.save(p/f"{name}_farbe.png",compress_level=7)


def build():
    size=1024
    y,x=np.mgrid[0:size,0:size]
    a,b=x*2*np.pi/size,y*2*np.pi/size
    wave=np.sin(a*7+b*10)*.10+np.cos(a*13-b*7)*.09+np.sin(a*24+b*19)*.035+np.cos(a*2-b*3)*.07
    rng=np.random.default_rng(12606)
    noise=rng.uniform(-.06,.06,(size,size))
    for name,dark,light in (
        ("kalkstein_hoch",(61,60,55),(154,143,119)),
        ("kalkstein_dunkel",(42,43,43),(106,99,83)),
        ("tempel_bronze",(48,34,22),(146,111,68)),
    ):
        g=(.5+wave+noise).clip(0,1)[...,None]
        rgb=np.uint8(np.array(dark)+(np.array(light)-dark)*g)
        rgb[-1,:]=rgb[0,:]
        rgb[:,-1]=rgb[:,0]
        save(name,Image.fromarray(rgb))

    tilex=(x+((y//128)%2)*64)%128
    tiley=y%128
    edge=np.minimum.reduce((tilex,127-tilex,tiley,127-tiley))
    clusters=(np.mod((x//128)*31+(y//128)*17,13)-6)*.021
    stone=(.55+wave*.74+noise*.56+clusters)[...,None]
    floor=np.array([45,43,39])+np.array([63,57,44])*stone
    wear=2*np.sin(a*41+b*7)+3*np.sin(a*17-b*37)
    floor-=np.where(edge+wear<3,14,np.where(edge+wear<6,5,0))[...,None]
    floor=np.uint8(floor.clip(0,255))
    floor[-1,:]=floor[0,:]
    floor[:,-1]=floor[:,0]
    pavement=Image.fromarray(floor)
    crack=ImageDraw.Draw(pavement)
    for i in range(80):
        cx,cy=rng.integers(24,1000,2)
        length=int(rng.integers(5,28))
        red,green,blue=pavement.getpixel((int(cx),int(cy)))
        points=[(int(cx),int(cy)),(int(cx+length//3),int(cy-2)),
                (int(cx+length//2),int(cy+2)),(int(cx+length),int(cy-4))]
        crack.line(points,fill=(max(0,red-12),max(0,green-12),max(0,blue-10)),width=int(rng.integers(1,3)))
    floor=np.array(pavement)
    floor[-1,:]=floor[0,:];floor[:,-1]=floor[:,0]
    save("hofpflaster",Image.fromarray(floor))

    seal=Image.new("RGBA",(1024,1024))
    draw=ImageDraw.Draw(seal)
    cx=cy=512
    for offset in range(4):
        radius=396-offset*18
        shade=(167-offset*16,139-offset*13,91-offset*7,180-offset*12)
        for start,end in ((8,72),(96,164),(187,254),(282,343)):
            draw.arc((cx-radius,cy-radius,cx+radius,cy+radius),start,end,shade,width=5)
    main=[(512,121),(672,372),(813,428),(700,480),(710,604),(586,557),(512,851),
          (438,557),(314,604),(324,480),(211,428),(352,372),(512,121)]
    draw.line(main,fill=(178,152,108,170),width=10,joint="curve")
    for scale in (.83,.60):
        contour=[(cx+(i-cx)*scale,cy+(j-cy)*scale) for i,j in main]
        draw.line(contour,fill=(140,121,90,132),width=6,joint="curve")
    for i in range(6):
        angle=np.pi*i/3
        p=(cx+310*np.sin(angle),cy+310*np.cos(angle))
        draw.polygon(((p[0],p[1]-17),(p[0]+13,p[1]),(p[0],p[1]+13),(p[0]-13,p[1])),
                     fill=(163,140,100,168))
    # Weathering interrupts the engraving rather than outlining the full floor.
    alpha=np.uint8(np.array(seal.getchannel("A")) * .77)
    visible=rng.random(alpha.shape)>=.072
    alpha[~visible]=0
    seal.putalpha(Image.fromarray(alpha))
    save("siegel",seal)


if __name__=="__main__":
    build()
