"""Offline preparation/validation of original reaction art; no GameMaker imports.

Run --build to construct all available authored sources, or --check for validation.
Only folders named in quellen_liste.json can be written. Earlier techniques stay intact.
"""
import argparse
import json
import sys
from pathlib import Path
BASE=Path(__file__).resolve().parent
sys.path.insert(0,str(BASE))
from prepare_zuendung import normalize,Image,ImageDraw,np,RAMP
LAYERS=('ferne','kern','naehe')


def premult_blend(cells,weights):
    result=np.zeros(np.array(cells[0]).shape,float)
    for cell,w in zip(cells,weights):
        a=np.array(cell).astype(float);a[...,:3]*=a[...,3:4]/255
        result+=a*w
    result[...,:3]=np.divide(result[...,:3],result[...,3:4]/255,out=np.zeros_like(result[...,:3]),where=result[...,3:4]>0)
    return normalize(Image.fromarray(np.uint8(np.clip(result,0,255))))


def build(s):
    name=s['name'];folder=BASE/name;size=s['cell'];cols=s.get('columns',8)
    phases=('loop','an','aus') if s['loop'] and cols==8 else ('loop',) if s['loop'] else ('einmal',)
    with Image.open(folder/s['file']) as im:source=im.convert('RGBA')
    rows=6 if len(phases)>1 else 3
    raw=[]
    for row in range(rows):
        raw.append([normalize(source.crop((round(c*source.width/cols),round(row*source.height/rows),round((c+1)*source.width/cols),round((row+1)*source.height/rows)))) for c in range(cols)])
    boxes=[im.getbbox() for plane in raw for im in plane if im.getbbox()]
    factor=min(s['width']/max(b[2]-b[0] for b in boxes),s['height']/max(b[3]-b[1] for b in boxes))
    art={}
    for phase in phases:
        count=cols if phase in ('einmal','loop') else 4
        planes=[]
        for layer in range(3):
            rr=layer+(3 if phase in ('an','aus') else 0)
            src_cols=list(range(count)) if phase!='aus' else list(range(4,8))
            ys=[]
            for im in raw[rr]:
                yy,xx=np.where(np.array(im)[...,3]>=128);ys.extend(yy.tolist())
            if not ys:raise ValueError(f'{name} layer{rr} source empty')
            # One registration per authored layer, all its poses share the same transform.
            floor=float(np.percentile(ys,99))
            cells=[]
            for c in src_cols:
                cell=raw[rr][c];w=max(2,round(cell.width*factor/2)*2);h=max(2,round(cell.height*factor/2)*2)
                small=normalize(cell.resize((w//2,h//2),Image.Resampling.BOX))
                scaled=small.resize((w,h),Image.Resampling.NEAREST)
                dest=Image.new('RGBA',(size,size))
                dest.paste(scaled,(round((size*.5-w*.5)/2)*2,round((size*.75-floor*factor)/2)*2))
                cells.append(dest)
            if phase=='loop' and count==8:
                original=list(cells)
                if s.get('wrap_bridge'):
                    weight=s['wrap_bridge']
                    original[-1]=premult_blend([original[-1],original[0]],[1-weight,weight])
                cells=[premult_blend([original[(c-1)%count],original[c],original[(c+1)%count]],[.125,.75,.125]) for c in range(count)]
            planes.append(cells)
        art[phase]=planes
    # One shared additional fit for the entire asset, never per-cell rescaling.
    widths=[];heights=[]
    for planes in art.values():
        for c in range(len(planes[0])):
            union=Image.new('RGBA',(size,size))
            for plane in planes:union=Image.alpha_composite(union,plane[c])
            b=union.getbbox()
            if b:widths.append(b[2]-b[0]);heights.append(b[3]-b[1])
    gain=min(1,(s['width']-2)/max(widths),(s['height']-2)/max(heights))
    if gain<1:
        side=round(size*gain/2)*2
        for phase,planes in art.items():
            for layer in range(3):
                for c,cell in enumerate(planes[layer]):
                    small=normalize(cell.resize((side//2,side//2),Image.Resampling.BOX)).resize((side,side),Image.Resampling.NEAREST)
                    dest=Image.new('RGBA',(size,size));dest.paste(small,(round((size*.5-side*.5)/2)*2,round((size*.75-side*.75)/2)*2));planes[layer][c]=dest
    sheets=[]
    contact=Image.new('RGB',(1280,len(phases)*184),'#202936');d=ImageDraw.Draw(contact)
    for pi,(phase,planes) in enumerate(art.items()):
        count=len(planes[0]);prefix=name+('_'+phase if phase in ('an','aus') else '')
        for layer,cells in zip(LAYERS,planes):
            strip=Image.new('RGBA',(size*count,size))
            for c,cell in enumerate(cells):strip.paste(cell,(c*size,0))
            file=f'{prefix}_{layer}.png';strip.save(folder/file,optimize=True)
            sheets.append(dict(file=file,phase=phase,layer=layer,columns=count,rows=['neutral']))
        frames=[];d.text((8,pi*184+3),phase,fill='white')
        for c in range(count):
            cell=Image.new('RGBA',(size,size))
            for plane in planes:cell=Image.alpha_composite(cell,plane[c])
            cell=cell.resize((160,160),Image.Resampling.NEAREST)
            contact.paste(cell,(c*160,pi*184+24),cell)
            frame=Image.new('RGB',(320,320),'#202936');full=cell.resize((320,320),Image.Resampling.NEAREST);frame.paste(full,(0,0),full);frames.append(frame)
        frames[0].save(folder/f'{prefix}_animation.webp',save_all=True,append_images=frames[1:],duration=100,loop=0,lossless=True)
    contact.save(folder/'kontakt.png')
    manifest=dict(name=name,cell=size,art_pixel=2,strict_ramp=True,anchor=[.5,.75],hit_column=3,
        neutral_rows=True,rank_blocks=False,haki=False,loop=s['loop'],size_bound_px=[s['width'],s['height']],
        source=s['file'],source_grid=[cols,rows],source_scale=factor*gain,prompt=s['prompt'],tool='built-in image_gen',sheets=sheets,wrap_bridge=s.get('wrap_bridge',0),
        description=s['desc'],imported=False)
    (folder/'lieferung.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')


def check(s):
    folder=BASE/s['name'];m=json.loads((folder/'lieferung.json').read_text(encoding='utf-8'));errors=[];size=m['cell'];images={}
    for sheet in m['sheets']:
        with Image.open(folder/sheet['file']) as im:
            if im.mode!='RGBA' or im.size!=(size*sheet['columns'],size):errors.append(sheet['file']+': format')
            a=np.array(im.convert('RGBA'));images[(sheet['phase'],sheet['layer'])]=a
        if (a[...,:3]!=a[...,0,None]).any():errors.append(sheet['file']+': color')
        if not np.isin(a[...,0][a[...,3]>0],RAMP).all():errors.append(sheet['file']+': gray8')
        if (a[a[...,3]==0]!=0).any():errors.append(sheet['file']+': hidden RGB')
        if any(not np.array_equal(a[::2,::2],a[dy::2,dx::2]) for dy,dx in ((1,0),(0,1),(1,1))):errors.append(sheet['file']+': grid')
        for c in range(sheet['columns']):
            cell=a[:,c*size:(c+1)*size]
            if cell[[0,-1],:,3].any() or cell[:,[0,-1],3].any():errors.append(sheet['file']+f': boundary c{c+1}')
    for phase in sorted({k[0] for k in images}):
        count=next(sheet['columns'] for sheet in m['sheets'] if sheet['phase']==phase)
        for c in range(count):
            masks=[images[(phase,l)][:,c*size:(c+1)*size,3]>0 for l in LAYERS]
            yy,xx=np.where(np.logical_or.reduce(masks))
            if not len(xx):errors.append(f'{phase} c{c+1}: completely empty')
            elif xx.max()-xx.min()+1>s['width']+4 or yy.max()-yy.min()+1>s['height']+4:errors.append(f'{phase} c{c+1}: physical size')
        if phase=='loop':
            signal=[]
            for c in range(count):
                # Luma-times-alpha catches both shape displacement and glint discontinuity.
                combined=np.zeros((size,size),float)
                for layer in LAYERS:
                    a=images[(phase,layer)][:,c*size:(c+1)*size]
                    combined+=a[...,0].astype(float)*a[...,3]/65025
                signal.append(combined)
            distances=[float(np.abs(signal[c]-signal[(c+1)%count]).sum()) for c in range(count)]
            if distances[-1]>max(distances[:-1])*1.35+1:errors.append('loop: wrap discontinuity exceeds normal adjacent change')
    print(('FAIL' if errors else 'PASS')+' '+s['name']+' RGBA/gray8/grid/origin margins/physical bounds')
    for error in errors:print(' ',error)
    return len(errors)


def overview(specs):
    entries=[('zuendung',BASE/'zuendung/kontakt.png')]+[(s['name'],BASE/s['name']/'kontakt.png') for s in specs]
    width=1024;height=((len(entries)+3)//4)*224
    image=Image.new('RGB',(width,height),'#202936');draw=ImageDraw.Draw(image)
    for i,(name,path) in enumerate(entries):
        x=i%4*256;y=i//4*224;draw.text((x+8,y+5),name,fill='white')
        if name=='zuendung':
            with Image.open(path) as src:cell=src.crop((512,560,768,816)).resize((208,208),Image.Resampling.NEAREST)
        else:
            with Image.open(path) as src:cell=src.crop((320,24,480,184)).resize((208,208),Image.Resampling.NEAREST)
        image.paste(cell,(x+24,y+16))
    image.save(BASE/'uebersicht.png')


def main():
    ap=argparse.ArgumentParser(description=__doc__);ap.add_argument('names',nargs='*');ap.add_argument('--build',action='store_true');ap.add_argument('--check',action='store_true');args=ap.parse_args()
    specs=json.loads((BASE/'quellen_liste.json').read_text(encoding='utf-8'))
    if args.names:
        unknown=set(args.names)-{s['name'] for s in specs}
        if unknown:raise ValueError('Unknown reaction '+','.join(unknown))
    total=0
    for s in specs:
        if args.names and s['name'] not in args.names:continue
        if Path(s['name']).name!=s['name'] or not (BASE/s['name']).resolve().is_relative_to(BASE.resolve()):raise ValueError('Unsafe asset name')
        if Path(s['file']).name!=s['file']:raise ValueError('Unsafe source path')
        if args.build:build(s)
        total+=check(s)
    if args.build:overview(specs)
    return bool(total)


if __name__=='__main__':raise SystemExit(main())
