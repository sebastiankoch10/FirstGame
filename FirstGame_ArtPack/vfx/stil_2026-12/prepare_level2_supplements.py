"""Prepare new Level 2 and reaction atlases from their authored transparent sources."""
from __future__ import annotations
import argparse
import json
import math
import sys
from pathlib import Path

BASE=Path(__file__).resolve().parent
sys.path.insert(0,str(BASE.parents[2]/'.cache/technikbuch-python'))
import numpy as np
from PIL import Image,ImageDraw

RAMP=np.array([24,48,80,112,152,188,224,255],dtype=np.uint8)
LAYERS=('ferne','kern','naehe')
SRC={}


def quantize(a,cut=40):
    a=np.array(a.convert('RGBA'))
    gray=a[...,:3].astype(float)@np.array([.2126,.7152,.0722])
    value=RAMP[np.abs(gray[...,None]-RAMP.astype(float)).argmin(axis=-1)]
    a[...,:3]=value[...,None]
    aa=a[...,3].astype(float)
    a[...,3]=np.where(aa>=cut,np.minimum(255,np.rint(aa/32)*32),0).astype(np.uint8)
    a[a[...,3]==0]=0
    return Image.fromarray(a)


def artwork(info,root):
    key=root/info['file']
    if key in SRC:return SRC[key]
    im=Image.open(key).convert('RGBA')
    a=np.array(im)
    alpha=a[...,3]
    threshold=info.get('alpha_cut',95)
    im=quantize(im,threshold)
    ink=(alpha>=threshold).astype(float)
    def cuts(signal,n):
        size=len(signal);edges=[0]
        for i in range(1,n):
            target=size*i/n;pad=int(size/n*.27)
            a=max(edges[-1]+1,int(target)-pad);b=min(size-1,int(target)+pad)
            vals=signal[a:b+1]
            weight=np.abs(np.arange(a,b+1)-target)/max(1,pad)
            edges.append(a+int(np.argmin(vals+weight*.04*max(1,signal.max()))))
        return edges+[size]
    xx=info.get('col_bounds') or cuts(ink.sum(axis=0),info['cols'])
    yy=info.get('row_bounds') or cuts(ink.sum(axis=1),info['rows'])
    matrix=[[im.crop((xx[c],yy[r],xx[c+1],yy[r+1])) for c in range(len(xx)-1)] for r in range(len(yy)-1)]
    if info.get('gutter_fade'):
        for r,plane in enumerate(matrix):
            for c,cell in enumerate(plane):
                pix=np.array(cell);n=info['gutter_fade']
                for edge in (pix,pix[:,::-1]):
                    touches=(edge[:,:4,3]>32).any(axis=1)
                    boundary=np.flatnonzero(np.diff(np.r_[False,touches,False]))
                    for first,last in boundary.reshape(-1,2):
                        if last-first<3:continue
                        rows=np.arange(first,last)
                        distance=np.abs((rows+.5-(first+last)/2)/max(1,(last-first)/2))
                        # Round off each truncated tongue individually, rather than fading along a straight crop.
                        tip=2+(n-10)*distance**1.8
                        fade=np.clip((np.arange(n)[None,:]-tip[:,None])/8,0,1)
                        edge[first:last,:n,3]=np.uint8(edge[first:last,:n,3]*fade)
                pix[pix[...,3]==0]=0
                matrix[r][c]=Image.fromarray(pix)
    SRC[key]=matrix
    return matrix


def mix(cells,weights):
    summed=np.zeros((cells[0].height,cells[0].width,4),float)
    for cell,weight in zip(cells,weights):
        a=np.array(cell,dtype=float);a[...,:3]*=a[...,3:4]/255
        summed+=a*weight
    summed[...,:3]=np.divide(summed[...,:3],summed[...,3:4]/255,
                            out=np.zeros_like(summed[...,:3]),where=summed[...,3:4]>0)
    return quantize(Image.fromarray(np.uint8(np.clip(summed,0,255))))


def average_origin(frames,center_y):
    # All time samples share one layer origin. Do not recenter new fragments each frame.
    b=[cell.getbbox() for cell in frames if cell.getbbox()]
    if not b:return (frames[0].width/2,frames[0].height*.75)
    x=float(np.median([(v[0]+v[2])/2 for v in b]))
    if center_y:y=float(np.median([(v[1]+v[3])/2 for v in b]))
    else:y=float(np.percentile([v[3] for v in b],65))
    return x,y


def sized(packets,box,anchor,envelope,center_y=False,mode='once',layer_alpha=None,fade=None,round_pool=False,split_at=None):
    if round_pool:
        # Correct the source's mild oblique view. The authored crest lies on the 3D water plane.
        l,t,r,b=packets[0][-1].getbbox()
        ratio=(r-l)/max(1,b-t)
        packets=[[im.resize((im.width,max(1,round(im.height*ratio))),Image.Resampling.BICUBIC)
                  for im in plane] for plane in packets]
    # Position and normalize all layers and frames against a single physical size.
    origins=[]
    for plane in packets:
        if split_at is None:
            origins.append([average_origin(plane,center_y)]*len(plane))
        else:
            origins.append([average_origin(plane[:split_at],center_y)]*split_at+
                           [average_origin(plane[split_at:],center_y)]*(len(plane)-split_at))
    bounds=[]
    for plane,coordinates in zip(packets,origins):
        bounds.extend((b[0]-x,b[1]-y,b[2]-x,b[3]-y) for cell,(x,y) in zip(plane,coordinates) if (b:=cell.getbbox()))
    if not bounds:raise ValueError('empty group')
    # Separate near/far rows rejoin the silhouette around the same anchor.
    minx=min(b[0] for b in bounds);maxx=max(b[2] for b in bounds)
    miny=min(b[1] for b in bounds);maxy=max(b[3] for b in bounds)
    width,height=box
    factor=min(envelope[0]/max(1,maxx-minx),envelope[1]/max(1,maxy-miny))
    target=(width//2,height//2)
    result=[]
    for i,(plane,coordinates) in enumerate(zip(packets,origins)):
        line=[]
        for col,(im,(x,y)) in enumerate(zip(plane,coordinates)):
            w,h=max(1,round(im.width*factor/2)),max(1,round(im.height*factor/2))
            dest=Image.new('RGBA',target)
            small=im.resize((w,h),Image.Resampling.BOX)
            if layer_alpha or fade:
                alpha=np.array(small.getchannel('A'),dtype=float)*(layer_alpha[i] if layer_alpha else 1)*(fade[col] if fade else 1)
                small.putalpha(Image.fromarray(np.uint8(alpha)))
            dest.paste(small,(round(width*anchor[0]/2-x*w/im.width),round(height*anchor[1]/2-y*h/im.height)))
            line.append(quantize(dest,22 if layer_alpha or fade else 40))
        if mode=='loop':line=close_loop(line)
        result.append(line)
    return result


def close_loop(line):
    # Distribute seam correction across the adjacent phases and requantize.
    raw=list(line);raw[-1]=mix([raw[-1],raw[0]],[.44,.56])
    return [mix([raw[(i-1)%len(raw)],frame,raw[(i+1)%len(raw)]],[.125,.75,.125])
            for i,frame in enumerate(raw)]


def bolt_origin(im):
    yy,xx=np.where(np.asarray(im)[...,3]>=64)
    if len(xx)<10:raise ValueError('bolt source has no anchored stroke')
    floor=np.percentile(yy,98);top=np.percentile(yy,4)
    x0=float(np.median(xx[yy<=top+max(2,(floor-top)*.09)]))
    x1=float(np.median(xx[yy>=floor-max(2,(floor-top)*.09)]))
    return np.array([x0,top]),np.array([x1,floor])


def bolt(packets,angle,length):
    # Align the authored contact and cloud endpoints with a similarity transform.
    start,end=bolt_origin(packets[1][2])
    destination=np.array([768,819.2])/2
    theta=math.radians(angle)
    upper=destination-length*np.array([math.sin(theta),math.cos(theta)])
    vec=end-start;desired=destination-upper
    source_angle=math.atan2(vec[1],vec[0]);dest_angle=math.atan2(desired[1],desired[0])
    phi=dest_angle-source_angle;k=np.linalg.norm(desired)/np.linalg.norm(vec)
    a=np.array([[math.cos(phi),-math.sin(phi)],[math.sin(phi),math.cos(phi)]])*k
    ai=np.linalg.inv(a)
    out=[]
    for layer,plane in enumerate(packets):
        row=[]
        orig=average_origin(plane,False)
        p_end=end if layer==1 else np.array(orig)
        if layer==2:
            p_end=np.array(orig)+[0,-3]
            transform=np.eye(2)/min(1.0,k)
        else:
            transform=ai
        if layer==0:
            branch_top,_=bolt_origin(plane[2])
            # Start the rear branches at the same cloud pocket as the main stroke.
            offset=branch_top-transform@(upper+np.array([3,5]))
        else:
            offset=p_end-transform@destination
        params=(*transform[0],offset[0],*transform[1],offset[1])
        for col,im in enumerate(plane):
            im=im.transform((512,512),Image.Transform.AFFINE,params,Image.Resampling.BICUBIC)
            pix=np.array(im)
            if layer!=2:
                yy,xx=np.indices((512,512))
                along=((xx-upper[0])*desired[0]+(yy-upper[1])*desired[1])/np.dot(desired,desired)
                fade=np.clip((along+.015)/.10,0,1)
                if layer==0:
                    fade*=np.clip((1.02-along)/.24,0,1)*.70
                pix[...,3]=np.uint8(pix[...,3]*fade)
                pix[:2,:,3]=0;pix[-2:,:,3]=0;pix[:,:2,3]=0;pix[:,-2:,3]=0
            row.append(quantize(Image.fromarray(pix)))
        out.append(row)
    return out,[round(upper[0]/512,6),round(upper[1]/512,6)]


def aligned_last(planes,target):
    for plane,end in zip(planes,target):
        plane[-2]=mix([plane[-2],end[0]],[.68,.32])
        plane[-1]=end[0].copy()


def opacity(cell,value):
    a=np.array(cell)
    a[...,3]=np.uint8(a[...,3]*value)
    return quantize(Image.fromarray(a),24)


def mist_ends(plane):
    line=[]
    for frame,cell in enumerate(plane):
        bounds=cell.getbbox()
        if not bounds:
            line.append(cell);continue
        x0,y0,x1,y1=bounds
        a=np.array(cell)
        yy,xx=np.indices(a.shape[:2])
        # Feather thin straggling threads into the last few art pixels of each end.
        # Vary the taper with height so a prior atlas cut cannot survive as a vertical wall.
        width=min(22,(x1-x0)*.20)
        notch=width*(.32+.22*np.sin(yy*.34+frame*.13)+.10*np.cos(yy*.83))
        right=np.clip((x1-xx-notch-3)/max(1,width*.57),0,1)
        left=np.clip((xx-x0-notch-1)/max(1,width*.52),0,1)
        a[...,3]=np.uint8(a[...,3]*right*left)
        line.append(quantize(Image.fromarray(a),24))
    return line


def assemble(folder,name,box,anchor,phases,source_log,notes):
    folder.mkdir(parents=True,exist_ok=True)
    max_cols=max(len(g['planes'][0]) for g in phases)
    sheets=[];w,h=box
    for layer_i,layer in enumerate(phases[0]['layers']):
        out=Image.new('RGBA',(w*max_cols,h*len(phases)))
        for row,g in enumerate(phases):
            for col,cell in enumerate(g['planes'][layer_i]):
                out.paste(cell.resize(box,Image.Resampling.NEAREST),(col*w,row*h))
        basename=f'{name}_{layer}.png'
        out.save(folder/basename,optimize=True)
        sheets.append(dict(file=basename,layer=layer))
    manifest=dict(name=name,cell=list(box),art_pixel=2,anchor=list(anchor),columns=max_cols,
                  hit_column=3,sheets=sheets,rows=[{k:v for k,v in g.items() if k not in ('planes','layers')}|{'columns':len(g['planes'][0])} for g in phases],
                  preview_frame_ms=105,notes=notes,sources=source_log)
    (folder/'lieferung.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    preview(folder,name,phases)
    return manifest


def preview(folder,name,phases):
    # Use a fixed crop per line, shared by every pose in the contact sheet and WebP.
    rows=[];width=146
    for g in phases:
        cells=[]
        for sequence in zip(*g['planes']):
            image=Image.new('RGBA',sequence[0].size)
            for layer in sequence:image=Image.alpha_composite(image,layer)
            cells.append(image)
        bounds=[c.getbbox() for c in cells if c.getbbox()]
        if not bounds:raise ValueError(name+': empty row '+g['label'])
        l=min(b[0] for b in bounds);t=min(b[1] for b in bounds)
        r=max(b[2] for b in bounds);b=max(b[3] for b in bounds)
        side=max(r-l,b-t)+14;mx=(r+l)//2;my=(b+t)//2
        rows.append([c.crop((mx-side//2,my-side//2,mx-side//2+side,my-side//2+side))
                     .resize((width,width),Image.Resampling.NEAREST) for c in cells])
    max_cols=max(map(len,rows))
    contact=Image.new('RGB',(width*max_cols,(width+22)*len(rows)),'#202936');draw=ImageDraw.Draw(contact)
    for r,line in enumerate(rows):
        y=r*(width+22)
        draw.text((6,y+4),phases[r]['phase'] if phases[r]['label']=='neutral' else phases[r]['label'],fill='white')
        for c,cell in enumerate(line):contact.paste(cell,(c*width,y+22),cell)
    contact.save(folder/'kontakt.png',optimize=True)
    pages=[]
    for c in range(max_cols):
        page=Image.new('RGB',(width*min(4,len(rows)),(width+22)*math.ceil(len(rows)/4)),'#202936');d=ImageDraw.Draw(page)
        for r,line in enumerate(rows):
            x,y=r%4*width,r//4*(width+22)
            cell=line[c%len(line)] if phases[r]['phase']=='loop' else line[min(c,len(line)-1)]
            page.paste(cell,(x,y+22),cell);d.text((x+3,y+3),phases[r]['label'],fill='white')
        pages.append(page)
    pages[0].save(folder/f'{name}_animation.webp',save_all=True,append_images=pages[1:],duration=105,loop=0,lossless=True)


def row(label,phase,planes,layers=LAYERS,**extra):
    return dict(label=label,phase=phase,planes=planes,layers=layers,**extra)


def packet(assets,root,index,begin,count,depth=3):
    source=artwork(assets,root)
    return [plane[begin:begin+count] for plane in source[index:index+depth]]


def build(spec,folder):
    name=spec['name'];sources={n:v for n,v in spec['sources'].items() if v.get('selected',True)}
    phases=[];notes=''
    if name=='gewitterwolke_schlag_schraeg':
        box=(1024,1024);anchor=(.75,.8)
        for angle,length in [(0,280),(20,150),(20,280),(40,150),(40,280),(60,150),(60,280)]:
            # The vertical raw draft included a painted cloud. Use the clean long
            # stroke drawing and realign its endpoints for the vertical row.
            key=f'bolt{angle or 20}';offset=3 if length==280 else 0
            frames,cloud=bolt(packet(sources[key],folder,offset,0,8),angle,length)
            phases.append(row(f'{angle} Grad {length}', 'einmal',frames,wolkenkontakt=cloud,neigung_grad=angle,laenge_welteinheiten=length))
        notes='Wolkenkontakt im Zeilenmanifest, Einschlag bei (0,75; 0,8). Gegenrichtung um den Einschlag spiegeln.'
    elif name=='zuendung_gross':
        box=(1024,1024);anchor=(.5,.75)
        for i,e in enumerate(('feuer','eis','blitz','wind','erde','licht','dunkel')):
            key='ignition_boss_a' if i<4 else ('boss_'+e if 'boss_'+e in sources else 'ignition_boss_b')
            info=sources[key]
            index=0 if key.startswith('boss_') else (i if i<4 else i-4)*3
            raw=packet(info,folder,index,0,info['cols'])
            if info.get('frame_order'):
                raw=[[cells[c] for c in info['frame_order']] for cells in raw]
            frames=sized(raw,box,anchor,(300,350))
            phases.append(row(e,'einmal',frames))
        notes='Körperbezug 120 × 140 Welteinheiten, sichtbare Ebenen zusammen höchstens 312 × 364 Dateipixel.'
    elif name.endswith('_gross'):
        box=(512,512);anchor=(.5,.75)
        size=(300,150) if name=='schneesturm_gross' else (350,175)
        loop=packet(sources[name],folder,0,0,8)
        bookends=packet(sources[name],folder,3,0,8)
        fitted=sized([a+b for a,b in zip(loop,bookends)],box,anchor,size,split_at=8)
        for label,a,b in [('loop',0,8),('an',8,12),('aus',12,16)]:
            frames=[close_loop(line[a:b]) if label=='loop' else line[a:b] for line in fitted]
            if name=='magma_gross' and label!='loop':
                core=(.03,.38,.76,1) if label=='an' else (1,.62,.20,0)
                pieces=(.38,.68,.85,1) if label=='an' else (1,.79,.55,.35)
                frames=[[opacity(im,w) for im,w in zip(line,core if layer==1 else pieces)]
                        for layer,line in enumerate(frames)]
            phases.append(row('neutral',label,frames))
        notes='Neu gezeichnete Gabenform, 1,25-faches Bezugsmaß, gleicher Ansatz wie die Grundform.'
        # Match the persistent small-form delivery contract: separate loop/start/end strips.
        original=None
        for g in phases:
            suffix='' if g['phase']=='loop' else '_'+g['phase']
            m=assemble(folder,name+suffix,box,anchor,[g],sources,notes)
            if original is None:original=m
            else:original['sheets']+=m['sheets']
        original['rows']=[{k:v for k,v in g.items() if k not in ('planes','layers')}|{'columns':len(g['planes'][0])} for g in phases]
        for sheet in original['sheets']:
            sheet['phase']='an' if '_an_' in sheet['file'] else 'aus' if '_aus_' in sheet['file'] else 'loop'
        (folder/'lieferung.json').write_text(json.dumps(original,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
        preview(folder,name,phases)
        return
    elif name=='feuerschale_flamme':
        box=(256,256);anchor=(.5,.85)
        for i,(label,n,w,h,mode) in enumerate([('ruhig',8,68,88,'loop'),('auflodern',8,74,128,'einmal'),('kerze',6,16,24,'loop')]):
            info=sources.get('flammengust') if i==1 else None
            frames=sized(packet(info or sources[name],folder,0 if info else i*3,0,n),box,anchor,(w,h),mode=mode)
            if i==1:aligned_last(frames,phases[0]['planes'])
            phases.append(row(label,mode,frames))
        notes='Schalenrand als Fußpunkt. Die Aufloderphase endet exakt in Bild 1 der ruhigen Flamme.'
    elif name=='wasser_ringe':
        box=(512,512);anchor=(.5,.5)
        for i,(label,n,d,mode) in enumerate([('schritt',6,88,'einmal'),('stand',8,72,'loop'),('platscher',8,192,'einmal'),('bossschritt',8,400,'einmal')]):
            raw=packet(sources[name],folder,i*2,0,n,2)
            if mode=='loop':
                raw=[[cells[c] for c in (3,4,5,6,7,6,5,4)] for cells in raw]
                fade=(.65,.71,.83,.94,1,.92,.79,.69)
            else:
                fade=(.72,.92,1,.84,.59,.35) if n==6 else (.55,.77,1,.92,.76,.61,.45,.32)
            frames=sized(raw,box,anchor,(d,d),center_y=True,mode=mode,fade=fade,round_pool=True)
            phases.append(row(label,mode,frames,('kern','naehe'),durchmesser_dateipixel=d))
        notes='Echte Draufsicht. Ringe auf die Wasserfläche legen und durch die 3D-Kamera projizieren.'
    elif name=='nebel_schwaden':
        box=(512,256);anchor=(.5,.9)
        for i in range(4):
            mode='loop' if i<3 else 'an'
            frames=sized(packet(sources[name],folder,i*3,0,8 if i<3 else 6),box,anchor,(340,140),mode=mode,
                         layer_alpha=(.40,.64,.50))
            frames=[mist_ends(line) for line in frames]
            if i==3:aligned_last(frames,phases[0]['planes'])
            phases.append(row(f'schwade {i+1}' if i<3 else 'entstehen',mode,frames))
        notes='Wasserlinie als Ansatz. Drei Schleifen, der Aufbau endet exakt in Bild 1 der ersten Schwade.'
    else:raise ValueError(name)
    assemble(folder,name,box,anchor,phases,sources,notes)


def check(folder):
    m=json.loads((folder/'lieferung.json').read_text(encoding='utf-8'))
    w,h=m['cell'];errors=[]
    phase_separate=any('phase' in s for s in m['sheets'])
    unions={}
    loop_energy={}
    for sheet in m['sheets']:
        with Image.open(folder/sheet['file']) as image:
            a=np.array(image)
            if image.mode!='RGBA':errors.append('mode '+sheet['file'])
        if a.shape[0]!=(h if phase_separate else h*len(m['rows'])) or a.shape[1]%w:
            errors.append('grid dimensions '+sheet['file']);continue
        if any(not np.array_equal(a[::2,::2],a[dy::2,dx::2]) for dy,dx in ((1,0),(0,1),(1,1))):
            errors.append('2px grid '+sheet['file'])
        if not np.all(a[...,0]==a[...,1]) or not np.all(a[...,0]==a[...,2]) or not np.isin(a[...,0][a[...,3]>0],RAMP).all():
            errors.append('ramp '+sheet['file'])
        if (a[a[...,3]==0]!=0).any():errors.append('nonzero hidden RGB '+sheet['file'])
        rows=[(ri,r) for ri,r in enumerate(m['rows']) if not phase_separate or r['phase']==sheet['phase']]
        small=a[::2,::2];hh,ww=h//2,w//2
        for ri,r in rows:
            rr=0 if phase_separate else ri
            if r['columns']*ww>small.shape[1]:errors.append('missing columns '+r['label']);continue
            for col in range(r['columns']):
                c=small[rr*hh:(rr+1)*hh,col*ww:(col+1)*ww]
                if c[[0,-1],:,3].any() or c[:,[0,-1],3].any():errors.append(f'border {sheet["file"]} {ri+1}/{col+1}')
                key=(ri,col)
                unions[key]=unions.get(key,False)|(c[...,3]>0)
                if r['phase']=='loop':
                    energy=c[...,0].astype(float)*c[...,3]/65025
                    loop_energy[key]=loop_energy.get(key,0)+energy
    for k,u in unions.items():
        if not u.any():errors.append(f'empty composite {k[0]+1}/{k[1]+1}')
        if m['name']=='zuendung_gross':
            y,x=np.where(u)
            if len(x) and (np.ptp(x)+1>156 or np.ptp(y)+1>182):errors.append(f'boss body bounds {k}')
    for ri,r in enumerate(m['rows']):
        if r['phase']!='loop':continue
        n=r['columns']
        d=[np.abs(loop_energy[ri,i]-loop_energy[ri,(i+1)%n]).sum() for i in range(n)]
        if d[-1]>max(d[:-1])*1.35+1:errors.append(f'loop seam {r["label"]}')
    print(('FAIL' if errors else 'PASS'),m['name'],len(m['rows']),'rows',flush=True)
    for e in errors[:20]:print(' ',e)
    return len(errors)


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('names',nargs='*')
    parser.add_argument('--build',action='store_true')
    args=parser.parse_args()
    errors=0
    spec=json.loads((BASE/'level2_ergaenzungen.json').read_text(encoding='utf-8'))
    for item in spec:
        if args.names and item['name'] not in args.names:continue
        folder=BASE/item['family']/item['name']
        if args.build:build(item,folder)
        errors+=check(folder)
    raise SystemExit(bool(errors))


if __name__=='__main__':main()
