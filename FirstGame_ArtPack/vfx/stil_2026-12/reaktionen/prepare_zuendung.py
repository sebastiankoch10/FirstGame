"""Prepare only the seven new reaction ignitions; never changes earlier VFX.

Imagegen supplies the individual shapes. Python normalizes scale, raster and alpha.
Run without flags for validation or with --build for offline preparation.
"""
import argparse
import json
import sys
from pathlib import Path
BASE=Path(__file__).resolve().parent
ROOT=BASE.parents[3]
sys.path.insert(0,str(ROOT/'.cache/technikbuch-python'))
import numpy as np
from PIL import Image,ImageDraw

NAMES=('feuer','eis','blitz','wind','erde','licht','dunkel')
LAYERS=('ferne','kern','naehe')
RAMP=np.array([24,48,80,112,152,188,224,255],dtype=np.uint8)
FOLDER=BASE/'zuendung'


def normalize(im):
    a=np.array(im.convert('RGBA'));a[a[...,3]<64]=0
    lum=a[...,:3].astype(float)@np.array([.2126,.7152,.0722])
    value=RAMP[np.abs(lum[...,None]-RAMP.astype(float)).argmin(axis=-1)]
    a[...,:3]=value[...,None]
    a[...,3]=np.where(a[...,3]>=64,np.minimum(255,np.rint(a[...,3]/64)*64),0).astype(np.uint8)
    a[a[...,3]==0]=0
    return Image.fromarray(a)


def build():
    manifest=json.loads((FOLDER/'quellen.json').read_text(encoding='utf-8'))
    out=[Image.new('RGBA',(2048,3584)) for _ in LAYERS]
    source_info=[]
    for r,name in enumerate(NAMES):
        info=manifest[name]
        with Image.open(FOLDER/info['file']) as image:source=image.convert('RGBA')
        cells=[]
        for layer in range(3):
            line=[]
            for c in range(4):
                ya,yb=info.get('row_bounds',[[round(k*source.height/3),round((k+1)*source.height/3)] for k in range(3)])[layer]
                box=(round(c*source.width/4),ya,round((c+1)*source.width/4),yb)
                line.append(normalize(source.crop(box)))
            cells.append(line)
        # A single physical scale per element across all authored layers/frames.
        boxes=[im.getbbox() for plane in cells for im in plane if im.getbbox()]
        width=max(b[2]-b[0] for b in boxes);height=max(b[3]-b[1] for b in boxes)
        factor=min(104/width,182/height)
        for layer,plane in enumerate(cells):
            # One registration per layer for all four poses, no independent frame recentering.
            ys=[]
            for im in plane:
                yy,xx=np.where(np.array(im)[...,3]>=128)
                ys.extend(yy.tolist())
            source_floor=float(np.percentile(ys,99))
            for c,im in enumerate(plane):
                w=max(2,round(im.width*factor/2)*2);h=max(2,round(im.height*factor/2)*2)
                small=im.resize((w//2,h//2),Image.Resampling.BOX)
                cell=normalize(small).resize((w,h),Image.Resampling.NEAREST)
                x=round((256-w/2)/2)*2;y=round((384-source_floor*factor)/2)*2
                out[layer].paste(cell,(c*512+x,r*512+y))
        # Bound the COMPOSITE, not each separated layer, by the body envelope.
        widths=[];heights=[]
        for c in range(4):
            union=Image.new('RGBA',(512,512))
            for plane in out:union=Image.alpha_composite(union,plane.crop((c*512,r*512,(c+1)*512,(r+1)*512)))
            b=union.getbbox()
            if b:widths.append(b[2]-b[0]);heights.append(b[3]-b[1])
        gain=min(1,102/max(widths),180/max(heights))
        if gain<1:
            side=round(512*gain/2)*2
            for plane in out:
                for c in range(4):
                    cell=plane.crop((c*512,r*512,(c+1)*512,(r+1)*512))
                    cell=normalize(cell.resize((side//2,side//2),Image.Resampling.BOX)).resize((side,side),Image.Resampling.NEAREST)
                    dest=Image.new('RGBA',(512,512));dest.paste(cell,(round((256-side/2)/2)*2,round((384-side*.75)/2)*2))
                    plane.paste(dest,(c*512,r*512))
            factor*=gain
        source_info.append(dict(element=name,file=info['file'],prompt=info['prompt'],grid=[4,3],row_bounds=info.get('row_bounds'),scale=factor))
    for layer,im in zip(LAYERS,out):im.save(FOLDER/f'zuendung_{layer}.png',optimize=True)
    m=dict(name='zuendung',tool='built-in image_gen',cell=512,art_pixel=2,columns=4,
        rows=list(NAMES),layers=list(LAYERS),anchor=[.5,.75],hit_column=3,
        maximum_art_bounds_px=[104,182],body_reference_world=[40,70],sources=source_info,
        loop=False,haki=False,imported=False)
    (FOLDER/'lieferung.json').write_text(json.dumps(m,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
    frames=[]
    sheet=Image.new('RGB',(1024,7*272),'#202936');d=ImageDraw.Draw(sheet)
    for r,name in enumerate(NAMES):
        d.text((8,r*272+5),name,fill='white')
        for c in range(4):
            cell=Image.new('RGBA',(512,512))
            for plane in out:cell=Image.alpha_composite(cell,plane.crop((c*512,r*512,(c+1)*512,(r+1)*512)))
            cell=cell.resize((256,256),Image.Resampling.NEAREST)
            sheet.paste(cell,(c*256,r*272+16),cell)
    sheet.save(FOLDER/'kontakt.png')
    for c in range(4):
        frame=Image.new('RGB',(7*160,192),'#202936');d=ImageDraw.Draw(frame)
        for r,name in enumerate(NAMES):
            cell=Image.new('RGBA',(512,512))
            for plane in out:cell=Image.alpha_composite(cell,plane.crop((c*512,r*512,(c+1)*512,(r+1)*512)))
            cell=cell.resize((160,160),Image.Resampling.NEAREST)
            frame.paste(cell,(r*160,24),cell);d.text((r*160+6,4),name,fill='white')
        frames.append(frame)
    frames[0].save(FOLDER/'animation.webp',save_all=True,append_images=frames[1:],duration=[70,55,55,120],loop=0,lossless=True)
    sheet.resize((768,1428),Image.Resampling.NEAREST).save(BASE/'uebersicht.png')


def check():
    m=json.loads((FOLDER/'lieferung.json').read_text(encoding='utf-8'));errors=[]
    for layer in LAYERS:
        with Image.open(FOLDER/f'zuendung_{layer}.png') as im:
            if im.mode!='RGBA' or im.size!=(2048,3584):errors.append(layer+': RGBA/size')
            a=np.array(im.convert('RGBA'))
        if (a[...,:3]!=a[...,0,None]).any():errors.append(layer+': color')
        if not np.isin(a[...,0][a[...,3]>0],RAMP).all():errors.append(layer+': ramp')
        if (a[a[...,3]==0]!=0).any():errors.append(layer+': hidden RGB')
        if any(not np.array_equal(a[::2,::2],a[dy::2,dx::2]) for dy,dx in ((1,0),(0,1),(1,1))):errors.append(layer+': art grid')
        for r in range(7):
            for c in range(4):
                cell=a[r*512:(r+1)*512,c*512:(c+1)*512]
                if not cell[...,3].any():errors.append(f'{layer}: empty {r+1}/{c+1}')
                if cell[[0,-1],:,3].any() or cell[:,[0,-1],3].any():errors.append(f'{layer}: border {r+1}/{c+1}')
    for r in range(7):
        for c in range(4):
            masks=[]
            for layer in LAYERS:
                with Image.open(FOLDER/f'zuendung_{layer}.png') as im:masks.append(np.array(im.crop((c*512,r*512,(c+1)*512,(r+1)*512)))[...,3]>0)
            yy,xx=np.where(np.logical_or.reduce(masks))
            if len(xx) and (xx.max()-xx.min()+1>108 or yy.max()-yy.min()+1>186):errors.append(f'{NAMES[r]}: exceeds1.3 body {c+1}')
    print(('FAIL' if errors else 'PASS')+' zuendung:7 elements,4 frames,3 layers,2px grid,gray8,alpha,body bounds')
    for error in errors:print(error)
    return bool(errors)


if __name__=='__main__':
    ap=argparse.ArgumentParser(description=__doc__);ap.add_argument('--build',action='store_true');args=ap.parse_args()
    if args.build:build()
    raise SystemExit(check())
