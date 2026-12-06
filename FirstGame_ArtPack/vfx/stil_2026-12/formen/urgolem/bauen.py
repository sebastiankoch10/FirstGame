"""Prepare five ancient golem atlases from original, separately drawn poses."""

import json
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageOps


ROOT=Path(__file__).parent
SIZE=240
FOOT=(120,216)
DIRS=("unten","unten_links","links","oben_links","oben","oben_rechts","rechts","unten_rechts")
STATES={"stehen":(0,),"angriff":(1,2),"treffer":(3,),"tod":(4,5),"laufen":tuple(range(6))}


def sanitize(im, threshold=169):
    a=np.array(im)
    red=(a[...,0]>150)&(a[...,1]<67)&(a[...,2]<62)
    grid_yellow=(a[...,0]>167)&(a[...,1]>161)&(a[...,2]<37)
    a[(a[...,3]<threshold)|red|grid_yellow]=0
    a[a[...,3]>0,3]=255
    return Image.fromarray(a)


def bounds(ink, n):
    fill=np.count_nonzero(ink,axis=0)
    run=[0]
    space=ink.shape[1]/n
    smooth=np.convolve(fill,np.ones(7),mode="same")
    for i in range(1,n):
        middle=i*space
        x=np.arange(round(middle-space*.24),round(middle+space*.24))
        idx=np.argmin(smooth[x]+abs(x-middle)*.12)
        run.append(int(x[idx]))
    return run+[ink.shape[1]]


def atlas_source(filename):
    im=sanitize(Image.open(ROOT/filename).convert("RGBA"))
    a=np.asarray(im)
    ys=bounds(a[...,3].T,5)
    rows=[]
    for y0,y1 in zip(ys,ys[1:]):
        zs=bounds(a[y0:y1,:,3],6)
        row=[]
        for x0,x1 in zip(zs,zs[1:]):
            crop=im.crop((x0,y0,x1,y1))
            box=crop.getbbox()
            if not box:
                raise ValueError(f"{filename}: source without pixels")
            row.append(crop.crop(box))
        rows.append(row)
    return rows


def color_table(source):
    pixels=np.concatenate([np.asarray(img)[np.asarray(img)[...,3]>0,:3] for row in source for img in row])
    n=min(len(pixels),65535)
    ix=np.linspace(0,len(pixels)-1,n,dtype=np.int32)
    ordered=pixels[ix]
    bank=Image.fromarray(ordered[:,None,:]).quantize(colors=48,method=Image.Quantize.MEDIANCUT)
    return np.asarray(bank.getpalette()[:144],dtype=np.int32).reshape(-1,3)


def prepare(img,mult,palette,x_bias=0):
    w,h=(round(i*mult) for i in img.size)
    if w >= SIZE-10 or h >= FOOT[1]-3:
        raise ValueError(f"pose too large: {w} {h}")
    raw=sanitize(img.resize((w,h),Image.Resampling.LANCZOS),160)
    a=np.array(raw)
    y,x=np.where(a[...,3]>0)
    rgb=a[y,x,:3].astype(np.int32)
    d=(rgb[:,None,:]-palette[None,:,:])**2
    a[y,x,:3]=palette[(d[...,0]*3+d[...,1]*4+d[...,2]*2).argmin(axis=1)]
    out=Image.new("RGBA",(SIZE,SIZE))
    out.paste(Image.fromarray(a),(FOOT[0]-w//2+x_bias,FOOT[1]-int(max(y))-1))
    return out


def make():
    pose=atlas_source("quelle_zustaende.png")
    walk=atlas_source("quelle_laufen.png")
    palette=color_table(pose+walk)
    body_scale=132/float(np.median([r[0].height for r in pose]))
    walk_scale=131/float(np.median([im.height for r in walk for im in r]))
    raw_front=sanitize(Image.open(ROOT/"quelle_wurf_front.png").convert("RGBA"),175)
    full=raw_front.crop(raw_front.getbbox())
    front_scale=160/full.height
    result={}
    panel=Image.new("RGB",(12*135,8*154),"#253342")
    labels=ImageDraw.Draw(panel)
    pos=0
    for name in ("stehen","laufen","angriff","treffer","tod"):
        indices=STATES[name]
        rows=[]
        for direction in range(8):
            if direction>=5:
                rows.append([ImageOps.mirror(im).transform((SIZE,SIZE),Image.Transform.AFFINE,(1,0,-1,0,1,0))
                             for im in rows[8-direction]])
                continue
            row=[]
            for col in indices:
                if name=="angriff" and direction==0 and col==2:
                    item,factor=full,front_scale
                elif name=="laufen":
                    item,factor=walk[direction][col],walk_scale
                else:
                    item,factor=pose[direction][col],body_scale
                row.append(prepare(item,factor,palette))
            rows.append(row)
        sheet=Image.new("RGBA",(SIZE*len(indices),SIZE*8))
        for r,row in enumerate(rows):
            for c,tile in enumerate(row):
                a=np.asarray(tile)
                assert set(np.unique(a[...,3]))=={0,255} and not np.any(a[a[...,3]==0])
                x0,y0,x1,y1=tile.getbbox()
                assert x0>0 and y0>0 and x1<SIZE and y1==FOOT[1]
                sheet.paste(tile,(c*SIZE,r*SIZE))
                sprite=tile.crop((16,30,224,225)).resize((132,124),Image.Resampling.NEAREST)
                panel.paste(sprite,((pos+c)*135,r*154+22),sprite)
                labels.text(((pos+c)*135+3,r*154+4),f"{DIRS[r]} {name} {c+1}",fill="#dbe4e6")
        filename=f"urgolem_{name}.png"
        sheet.save(ROOT/filename,compress_level=7)
        result[name]=dict(datei=filename,spalten=len(indices))
        pos+=len(indices)
    panel.save(ROOT/"kontakt.png",compress_level=7)
    heights=[round(x[0].height*body_scale) for x in pose]
    assert 129 <= np.median(heights) <= 136
    meta=dict(name="urgolem",cell=SIZE,foot=list(FOOT),directions=list(DIRS),standing_height=132,
              alpha=[0,255],palette_max=48,states=result,angriff_kontaktspalte_1basiert=2,
              source_log="bildentwuerfe.json",stehhoehen_gemessen=heights)
    (ROOT/"figur.json").write_text(json.dumps(meta,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    print("PASS: 96 Figurenbilder, 240er-Raster, Fuß 120/216, gemessene Standhöhen",heights)


if __name__=="__main__":
    make()
