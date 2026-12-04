"""Offline preparation for K46 delivery 2. Never imports or rewrites existing game assets.

Imagegen supplies the shapes. This module normalizes only the explicitly listed new
folders, periodic band joins, grayscale ramps and source-space figure format.
Run with --build for construction or --check for read-only validation.
"""
from __future__ import annotations

import argparse
import json
import sys
from collections import deque
from pathlib import Path

ROOT=Path(__file__).resolve().parents[3]
sys.path.insert(0,str(ROOT/'.cache'/'technikbuch-python'))
import numpy as np
from PIL import Image,ImageDraw,ImageFilter
import prepare_technique_book as book
import prepare_technique_figures as figures

BASE=book.BASE
EFFECTS=('ring_band','welle_boden','ring_nova','welle_front','schlagbogen_klein','klingenwirbel','aura_koerper')
LAYERS=('ferne','kern','naehe')
ALLOWED={BASE/'techniken'/n for n in EFFECTS}|{BASE/'formen'/'eisgeist'}
LOOPS={'ring_band','klingenwirbel','aura_koerper'}
TITLES=dict(ring_band='Ringband',welle_boden='Bodenwelle',ring_nova='Nova-Ring',welle_front='Wandernde Front',schlagbogen_klein='Kleiner Schlagbogen',klingenwirbel='Klingenwirbel',aura_koerper='Körperaura',eisgeist='Eisgeist')
VARIANT_ORDER=dict(ring_band=['band'],welle_boden=['erde','eis'],ring_nova=['nova'],welle_front=['seitlich','oben','unten'],schlagbogen_klein=['skelett','hirschgeist'],klingenwirbel=['klingen'],aura_koerper=['aufrecht','niedrig'])


def assert_new(folder):
    if folder.resolve() not in {p.resolve() for p in ALLOWED}:
        raise ValueError('Delivery 2 cannot write an older asset folder')


def asset_path(folder,name):
    p=(folder/name).resolve()
    if not p.is_relative_to(folder.resolve()):raise ValueError(f'Asset path escapes new folder: {name}')
    return p


def validate_paths(folder,m):
    assert_new(folder)
    for source in m.get('sources',[]):asset_path(folder,source['file'])
    for s in m.get('sheets',[])+m.get('derived_checks',[]):asset_path(folder,s['file'])
    for family in m.get('families',[]):
        for file in family['files']:asset_path(folder,file)
    for edit in m.get('cell_edits',[]):asset_path(folder,edit['file'])
    for group in m.get('composites',[]):
        asset_path(folder,f'{group["name"]}_kontakt.png');asset_path(folder,f'{group["name"]}_animation.webp')
    if m.get('asset_type')=='figure':
        fm=json.loads(asset_path(folder,m['figure_manifest']).read_text(encoding='utf-8'))
        asset_path(folder,fm['source']);asset_path(folder,fm['raw_source'])
        if fm.get('attack_source'):asset_path(folder,fm['attack_source'])
        for state in fm['states']:asset_path(folder,f'eisgeist_{state["name"]}.png')


def quantize(a,pixel=2):
    """Quantize premultiplied-safe image results back onto the contractual art grid."""
    im=Image.fromarray(np.asarray(a,dtype=np.uint8),'RGBA')
    im=im.resize((im.width//pixel,im.height//pixel),Image.Resampling.BOX)
    v=np.array(im);lum=v[...,0]*.2126+v[...,1]*.7152+v[...,2]*.0722
    ramp=book.RAMP[np.abs(lum[...,None]-book.RAMP.astype(float)).argmin(axis=-1)]
    v[...,:3]=ramp[...,None]
    v[...,3]=np.where(v[...,3]>=48,np.minimum(255,np.rint(v[...,3]/64)*64),0).astype(np.uint8)
    v[v[...,3]==0]=0
    return np.array(Image.fromarray(v).resize((im.width*pixel,im.height*pixel),Image.Resampling.NEAREST))


def periodic_band(cell):
    """Uniform square crop; long unique painted motif, not repeated short flame cones."""
    cell=cell.crop((96,128,416,448)).resize((512,512),Image.Resampling.NEAREST)
    a=np.array(cell).astype(float);alpha=a[...,3:4]/255
    rgb=a[...,:3]*alpha
    # Symmetric overlap at the cut only. The middle 384 pixels are unreflected original art.
    for i in range(64):
        j=511-i;w=.25*(1+np.cos(np.pi*i/63))
        ca,cb=rgb[:,i].copy(),rgb[:,j].copy();aa,ab=alpha[:,i].copy(),alpha[:,j].copy()
        rgb[:,i]=(1-w)*ca+w*cb;rgb[:,j]=(1-w)*cb+w*ca
        alpha[:,i]=(1-w)*aa+w*ab;alpha[:,j]=(1-w)*ab+w*aa
    out=np.concatenate((np.divide(rgb,alpha,out=np.zeros_like(rgb),where=alpha>0),alpha*255),axis=2)
    return Image.fromarray(quantize(np.clip(out,0,255).astype(np.uint8)))


def configure(folder):
    assert_new(folder)
    if folder.name=='eisgeist':return
    paths={p.stem.removeprefix('quelle_'):p for p in folder.glob('quelle_*.json')}
    wanted=VARIANT_ORDER[folder.name]
    if any(n not in paths for n in wanted):raise ValueError(f'{folder.name}: source still pending')
    old={}
    if (folder/'lieferung.json').exists():old=json.loads((folder/'lieferung.json').read_text(encoding='utf-8'))
    sources=[]
    for variant in wanted:
        raw=json.loads(paths[variant].read_text(encoding='utf-8'))
        previous=next((s for s in old.get('sources',[]) if s['file']==raw['file']),{})
        source=dict(file=raw['file'],grid=raw['grid'],auto_rows=True,prompt=raw['prompt'],variant=variant)
        for key in ('row_bounds','col_bounds','rect','white_matte','recover_overflow','recovery_padding','edge_fades'):
            if key in previous:source[key]=previous[key]
        if folder.name=='welle_front':source.setdefault('recover_overflow',True)
        sources.append(source)
    name=folder.name;loop=name in LOOPS
    anchor=[.5,.75] if name in ('welle_front','aura_koerper') else [.5,.625] if name=='klingenwirbel' else [.5,.5]
    if name=='ring_band':anchor=[0,.75]
    if name=='welle_boden':anchor=[.5,.7]
    if name=='schlagbogen_klein':anchor=[.6,.5]
    m=dict(name=TITLES[name],preparer='delivery2',cell=512,art_pixel=2,strict_ramp=True,content_side=(224 if name=='schlagbogen_klein' else 400),anchor=anchor,sources=sources,sheets=[],composites=[],families=[])
    if name=='ring_nova':m['alpha_envelope']=[.4,.65,1,1,.8,.6,.4,.25]
    # Main sheet uses rank blocks, each containing the named form variations.
    families=[(name,[(rank,var) for rank in (1,6,9) for var in wanted])]
    if len(wanted)>1:families += [(f'{name}_{var}',[(rank,var) for rank in (1,6,9)]) for var in wanted]
    for prefix,entries in families:
        files=[]
        for j,layer in enumerate(LAYERS):
            rows=[dict(label=f'neutral Stufe {rank} {var}',source=wanted.index(var),row=(1,6,9).index(rank)*3+j,alpha_cut=(112 if j==0 else 144)) for rank,var in entries]
            if name=='schlagbogen_klein' and layer=='naehe':
                for r,(_,variant) in zip(rows,entries):
                    if variant=='skelett':r['empty_columns']=[0]
            sheet=dict(file=f'{prefix}_{layer}.png',rows=rows,loop=loop)
            if name=='ring_band':sheet['tile_x']=True
            if not loop:sheet['allow_empty_after']=5
            m['sheets'].append(sheet);files.append(sheet['file'])
        m['families'].append(dict(prefix=prefix,files=files))
        m['composites'].append(dict(name=prefix,rows=[dict(label=f'{var} Stufe {rank}',layers=[dict(file=f,row=i) for f in files]) for i,(rank,var) in enumerate(entries)]))
    # Preserve explicit reviewed corrections only; never carry modifications from older folders.
    for key in ('cell_edits','loop_order','foot_lock','frame_orders'):
        if key in old:m[key]=old[key]
    (folder/'lieferung.json').write_text(json.dumps(m,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')


def prepare_effect(folder,m):
    validate_paths(folder,m);book.resolve_source_rows(folder,m);book.build(folder,m)
    size=m['cell']
    for group in m['families']:
        files=group['files'];images=[Image.open(folder/f).convert('RGBA') for f in files]
        results=[Image.new('RGBA',im.size) for im in images]
        for row in range(images[0].height//size):
            cells=[[im.crop((c*size,row*size,(c+1)*size,(row+1)*size)) for c in range(8)] for im in images]
            if folder.name=='welle_front':
                for c in range(8):
                    a=np.array(cells[1][c]);yy,xx=np.where(a[...,3]>=128)
                    if len(xx):
                        floor=float(np.percentile(yy,98));base=yy>=np.percentile(yy,90)
                        dx=round((256-float(np.median(xx[base])))/2)*2;dy=round((384-floor)/2)*2
                        boxes=[cell.getbbox() for cell in (cells[j][c] for j in range(3))];boxes=[b for b in boxes if b]
                        if boxes:
                            left=min(b[0] for b in boxes);top=min(b[1] for b in boxes);right=max(b[2] for b in boxes);bottom=max(b[3] for b in boxes)
                            # Dissipating fragments may float away from the floor; never clip them to force a foot.
                            dx=int(np.clip(dx,2-left,510-right)/2)*2;dy=int(np.clip(dy,2-top,510-bottom)/2)*2
                        for j in range(3):
                            shifted=Image.new('RGBA',(size,size));shifted.paste(cells[j][c],(dx,dy));cells[j][c]=shifted
            if folder.name=='ring_band':
                cells=[[periodic_band(cell) for cell in plane] for plane in cells]
                # All three drawn strips share the same local floor, not their atlas row center.
                for j,plane in enumerate(cells):
                    ys=[]
                    for cell in plane:
                        alpha=np.array(cell)[...,3];yy,_=np.where(alpha>=128);ys.extend(yy.tolist())
                    if ys:
                        dy=round((384-float(np.percentile(ys,98)))/2)*2
                        shifted=[]
                        for cell in plane:
                            dst=Image.new('RGBA',(512,512));dst.paste(cell,(0,dy));shifted.append(dst)
                        cells[j]=shifted
            row_label=next(s for s in m['sheets'] if s['file']==files[1])['rows'][row]['label']
            order=m.get('loop_order',list(range(8))) if folder.name in LOOPS else m.get('frame_orders',{}).get(row_label,list(range(8)))
            for col in range(8):
                c=order[col]
                for j in range(3):
                    a=np.array(cells[j][c])
                    if folder.name in LOOPS:
                        # Periodic temporal filtering of authored poses, no game timing change.
                        seq=[]
                        for k in ((col-1)%8,col,(col+1)%8):
                            v=np.array(cells[j][order[k]],dtype=float);v[...,:3]*=v[...,3:4]/255;seq.append(v)
                        v=.125*seq[0]+.75*seq[1]+.125*seq[2]
                        v[...,:3]=np.divide(v[...,:3],v[...,3:4]/255,out=np.zeros_like(v[...,:3]),where=v[...,3:4]>0)
                        a=np.clip(v,0,255).astype(np.uint8)
                    a=quantize(a)
                    if folder.name=='ring_nova':
                        a[...,3]=np.rint(a[...,3].astype(float)*m['alpha_envelope'][col]).astype(np.uint8)
                        a=quantize(a)
                    if j==0 and folder.name in ('welle_boden','ring_nova','welle_front','klingenwirbel'):
                        a[...,:3]=np.minimum(a[...,:3],152)
                    if folder.name=='ring_band':a[:,-2:]=a[:,:2]
                    results[j].paste(Image.fromarray(a),(col*size,row*size))
        for im,file in zip(results,files):im.save(folder/file,optimize=True)
        for im in images:im.close()
    if folder.name=='ring_nova':align_nova(folder,m)
    for edit in m.get('cell_edits',[]):
        p=folder/edit['file'];im=Image.open(p).convert('RGBA');x=edit['col']*size;y=edit['row']*size;b=edit['box']
        im.paste((0,0,0,0),(x+b[0],y+b[1],x+b[2],y+b[3]));im.save(p,optimize=True)
    if folder.name=='klingenwirbel':orbit_blades(folder,m)
    (folder/'lieferung.json').write_text(json.dumps(m,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
    book.previews(folder,m)


def align_nova(folder,m):
    """Align drawn arch/bowl endpoints to the side facets, retaining the empty ground center."""
    size=512;files=m['families'][0]['files'];images=[Image.open(folder/f).convert('RGBA') for f in files]
    out=[Image.new('RGBA',im.size) for im in images]
    for row in range(3):
        for col in range(8):
            for j,im in enumerate(images):
                cell=im.crop((col*size,row*size,(col+1)*size,(row+1)*size));a=np.array(cell)
                yy,xx=np.where(a[...,3]>=48)
                if len(xx):
                    xc=(np.percentile(xx,2)+np.percentile(xx,98))/2
                    if j==1:yc=np.median(yy)
                    else:
                        low,high=np.percentile(xx,[2,98]);edge=(xx<=low+.12*(high-low))|(xx>=high-.12*(high-low))
                        yc=np.median(yy[edge]) if edge.any() else np.median(yy)
                    dx=round((256-xc)/2)*2;dy=round((256-yc)/2)*2
                    shifted=Image.new('RGBA',(size,size));shifted.paste(cell,(dx,dy));cell=shifted
                out[j].paste(cell,(col*size,row*size))
    for file,im in zip(files,out):im.save(folder/file,optimize=True)
    for im in images:im.close()
    m['nova_alignment']='Ground center256/256; rear arch and foreground bowl endpoints meet side facets. All planes retain a common source scale.'


def largest_piece(a):
    active=a[...,3]>=128;seen=np.zeros(active.shape,dtype=bool);pieces=[];hh,ww=active.shape
    for sy,sx in zip(*np.where(active)):
        if seen[sy,sx]:continue
        q=deque([(int(sy),int(sx))]);seen[sy,sx]=True;pts=[]
        while q:
            y,x=q.popleft();pts.append((y,x))
            for dy,dx in ((-1,0),(1,0),(0,-1),(0,1),(-1,-1),(-1,1),(1,-1),(1,1)):
                yy,xx=y+dy,x+dx
                if 0<=yy<hh and 0<=xx<ww and active[yy,xx] and not seen[yy,xx]:seen[yy,xx]=True;q.append((yy,xx))
        pieces.append(pts)
    if not pieces:raise ValueError('Missing authored blade')
    pts=np.array(max(pieces,key=len));yy,xx=pts[:,0],pts[:,1];out=np.zeros_like(a);out[yy,xx]=a[yy,xx]
    im=Image.fromarray(out);return im.crop(im.getbbox())


def orbit_blades(folder,m):
    """Bake a full eight-pose orbit from authored blade images, split by camera depth."""
    prefix='klingenwirbel';size=512
    with Image.open(folder/f'{prefix}_naehe.png') as im:source=im.convert('RGBA')
    outputs=[Image.new('RGBA',source.size) for _ in range(3)]
    for row in range(3):
        poses=[largest_piece(np.array(source.crop((c*size,row*size,(c+1)*size,(row+1)*size)))) for c in range(8)]
        count=2 if row==0 else 4;length=70 if row==0 else 86
        for col in range(8):
            cells=[Image.new('RGBA',(size,size)) for _ in range(3)]
            for k in range(count):
                phase=(col+k*8//count)%8;theta=-np.pi/2+phase*np.pi/4
                # Distinct authored blade silhouettes keep the orbit readable despite rotational symmetry.
                blade=poses[(col+3*k)%8];identity_scale=(1,.86,.96,.8)[k];factor=length*identity_scale/max(blade.size)
                blade=blade.resize((max(2,round(blade.width*factor)),max(2,round(blade.height*factor))),Image.Resampling.NEAREST)
                alpha=np.array(blade)[...,3];yy,xx=np.where(alpha>0)
                covariance=np.cov(np.stack((xx,yy)));_,vec=np.linalg.eigh(covariance);axis=vec[:,-1]
                ba=np.array(blade);bright=(ba[...,0]>=188)&(ba[...,3]>0);dark=(ba[...,0]<=112)&(ba[...,3]>0)
                if bright.any() and dark.any():
                    by,bx=np.where(bright);dy,dx=np.where(dark)
                    if np.dot(axis,[bx.mean()-dx.mean(),by.mean()-dy.mean()])<0:axis=-axis
                original=np.degrees(np.arctan2(axis[1],axis[0]));tangent=np.degrees(theta+np.pi/2)
                blade=blade.rotate(float(original-tangent),resample=Image.Resampling.NEAREST,expand=True)
                front=np.sin(theta)>1e-6 or (abs(np.sin(theta))<=1e-6 and np.cos(theta)>0)
                if not front:
                    blade=blade.resize((max(2,round(blade.width*.82)),max(2,round(blade.height*.82))),Image.Resampling.NEAREST)
                a=np.array(blade)
                if not front:a[...,:3]=np.minimum(a[...,:3],152)
                blade=Image.fromarray(a)
                x=round((256+128*np.cos(theta)-blade.width/2)/2)*2;y=round((320+56*np.sin(theta)-blade.height/2)/2)*2
                cells[2 if front else 0].alpha_composite(blade,(x,y))
                if abs(np.cos(theta))>.8:
                    # Tangency glint is an authored blade-tip crop, not another whole blade.
                    ba=np.array(blade);weight=ba[...,0]*ba[...,3].astype(float);gy,gx=np.unravel_index(weight.argmax(),weight.shape)
                    tip=blade.crop((max(0,gx-2),max(0,gy-2),min(blade.width,gx+3),min(blade.height,gy+3)))
                    cells[1].alpha_composite(tip,(x+max(0,gx-2),y+max(0,gy-2)))
            for j in range(3):outputs[j].paste(Image.fromarray(quantize(np.array(cells[j]))),(col*size,row*size))
    for layer,out in zip(LAYERS,outputs):out.save(folder/f'{prefix}_{layer}.png',optimize=True)
    next(s for s in m['sheets'] if s['file']==f'{prefix}_kern.png')['allow_empty']=True
    m['orbit_art']=dict(poses=8,blade_counts=[2,4,4],identity_scales=[1,.86,.96,.8],rear_scale=.82,rear_luma_max=152,center=[256,320],radius=[128,56],note='Offline pose layout only; game timing remains with Claude.')
    haki_path=BASE/'bausteine'/'haki_kranz'/'haki_kranz_naehe.png'
    with Image.open(haki_path) as hi:haki=hi.convert('RGBA')
    phases=[0,1,2,3,4,3,2,1]
    for col,c in enumerate(phases):
        a=np.array(haki.crop((c*size,0,(c+1)*size,size)))
        for j in (0,2):
            half=a.copy()
            if j==0:half[size//2:]=0
            else:half[:size//2]=0
            piece=Image.new('RGBA',(size,size));piece.paste(Image.fromarray(half),(0,64))
            old=outputs[j].crop((col*size,2*size,(col+1)*size,3*size))
            outputs[j].paste(Image.fromarray(quantize(np.array(Image.alpha_composite(old,piece)))),(col*size,2*size))
    for layer,out in zip(LAYERS,outputs):out.save(folder/f'{prefix}_{layer}.png',optimize=True)
    m['components_read_only']=['bausteine/haki_kranz/haki_kranz_naehe.png']
    m['haki_baked']=True


def strict_check_figure(folder,m):
    validate_paths(folder,m)
    fm=json.loads((folder/m['figure_manifest']).read_text(encoding='utf-8'))
    errors=figures.check(folder,fm)
    for state in fm['states']:
        with Image.open(folder/f'eisgeist_{state["name"]}.png') as im:a=np.array(im.convert('RGBA'))
        visible=a[...,3]>0
        if ((a[...,0]!=a[...,1])|(a[...,1]!=a[...,2])).any():errors.append('Figure contains color')
        if not np.isin(a[...,0][visible],book.RAMP).all():errors.append('Figure is outside the grayscale ramp')
        if (a[a[...,3]==0]!=0).any():errors.append('Figure has hidden RGB')
    return errors


def prepare_figure(folder,m):
    validate_paths(folder,m)
    fm=json.loads((folder/m['figure_manifest']).read_text(encoding='utf-8'))
    raw=Image.open(folder/fm['raw_source']).convert('RGBA');cols,rows=fm['source_grid']
    cleaned=Image.new('RGBA',raw.size)
    for row in range(rows):
        for col in range(cols):
            cell=figures.extract(raw,col,row,(cols,rows),fm.get('warm_matte',False))
            if fm.get('restore_enclosed_pixels'):
                # Restore matte-colored armor inside the closed authored silhouette.
                mask=cell.getchannel('A').filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.MinFilter(3))
                inside=np.array(mask)>0;hh,ww=inside.shape;outside=np.zeros_like(inside);q=deque()
                for y in range(hh):
                    for x in (0,ww-1):
                        if not inside[y,x] and not outside[y,x]:outside[y,x]=True;q.append((y,x))
                for x in range(ww):
                    for y in (0,hh-1):
                        if not inside[y,x] and not outside[y,x]:outside[y,x]=True;q.append((y,x))
                while q:
                    y,x=q.popleft()
                    for dy,dx in ((-1,0),(1,0),(0,-1),(0,1)):
                        yy,xx=y+dy,x+dx
                        if 0<=yy<hh and 0<=xx<ww and not inside[yy,xx] and not outside[yy,xx]:outside[yy,xx]=True;q.append((yy,xx))
                original=np.array(raw.crop((round(col*raw.width/cols),round(row*raw.height/rows),round((col+1)*raw.width/cols),round((row+1)*raw.height/rows))))
                keep=~outside&(original[...,3]>=144);original[...,3]=np.where(keep,255,0);original[~keep]=0;cell=Image.fromarray(original)
            a=quantize(np.array(cell),1);a[...,3]=np.where(a[...,3]>0,255,0);a[a[...,3]==0]=0
            cleaned.paste(Image.fromarray(a),(round(col*raw.width/cols),round(row*raw.height/rows)))
    cleaned.save(folder/fm['source'],optimize=True)
    figures.prepare(folder,fm)
    if (folder/'quelle_angriff.json').exists():
        info=json.loads((folder/'quelle_angriff.json').read_text(encoding='utf-8'));attack_path=asset_path(folder,info['file'])
        fm['attack_source']=info['file'];fm['attack_grid']=info['grid'];fm['attack_prompt']=info['prompt']
        prepare_directional_attack(folder,fm,attack_path)
        if not any(s['file']==info['file'] for s in m['sources']):m['sources'].append(dict(file=info['file'],grid=info['grid'],prompt=info['prompt']))
        (folder/m['figure_manifest']).write_text(json.dumps(fm,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
        (folder/'lieferung.json').write_text(json.dumps(m,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
        figure_contact(folder,fm)


def prepare_directional_attack(folder,fm,path):
    raw=Image.open(path).convert('RGBA');grid=tuple(fm['attack_grid'])
    poses=[[figures.extract(raw,c,r,grid) for c in range(2)] for r in range(8)]
    heights=[row[0].getbbox()[3]-row[0].getbbox()[1] for row in poses]
    factor=(fm['standing_height']*.98)/float(np.median(heights))
    sheet=Image.new('RGBA',(320,1280))
    for r,row in enumerate(poses):
        for c,pose in enumerate(row):
            box=pose.getbbox();pose=pose.crop(box)
            pose=pose.resize((max(1,round(pose.width*factor)),max(1,round(pose.height*factor))),Image.Resampling.NEAREST)
            box=pose.getbbox();pose=pose.crop(box);a=quantize(np.array(pose),1);a[...,3]=np.where(a[...,3]>0,255,0);a[a[...,3]==0]=0;pose=Image.fromarray(a)
            # The low boot band, not the asymmetric sword-inclusive bounding box, defines x origin.
            alpha=a[...,3];ys,xs=np.where(alpha[max(0,a.shape[0]-max(3,round(a.shape[0]*.05))):]>0)
            foot_x=(np.percentile(xs,5)+np.percentile(xs,95))/2
            x=80-round(foot_x);y=145-pose.height
            if x<1 or y<1 or x+pose.width>159:raise ValueError(f'Attack pose {r+1}/{c+1} exceeds cell at shared scale')
            sheet.paste(pose,(c*160+x,r*160+y))
    sheet.save(folder/'eisgeist_angriff.png',optimize=True)
    fm['attack_source_scale']=factor;fm['attack_origin']='Boot-center x80 and bottom y144; one physical scale for all16 attack poses.'


def figure_contact(folder,fm):
    out=Image.new('RGB',(1536,1152),'#202936');draw=ImageDraw.Draw(out);offset=0
    for state in fm['states']:
        with Image.open(folder/f'eisgeist_{state["name"]}.png') as src:im=src.convert('RGBA')
        for r in range(8):
            for c in range(len(state['columns'])):
                cell=im.crop((c*160,r*160,(c+1)*160,(r+1)*160)).resize((128,128),Image.Resampling.NEAREST)
                out.paste(cell,((offset+c)*128,r*144+16),cell)
                draw.text(((offset+c)*128+2,r*144+2),f'{fm["directions"][r]} {state["name"]} {c+1}',fill='white')
        offset+=len(state['columns'])
    out.save(folder/'kontakt.png')


def prepare_asset(folder,m):
    if m.get('asset_type')=='figure':prepare_figure(folder,m)
    else:prepare_effect(folder,m)


def main():
    ap=argparse.ArgumentParser(description=__doc__);ap.add_argument('names',nargs='*');ap.add_argument('--build',action='store_true');ap.add_argument('--check',action='store_true');a=ap.parse_args()
    folders=[BASE/('formen' if n=='eisgeist' else 'techniken')/n for n in a.names] if a.names else [BASE/'techniken'/n for n in EFFECTS]+[BASE/'formen'/'eisgeist']
    failures=0
    for folder in folders:
        assert_new(folder)
        if a.build and folder.name!='eisgeist':configure(folder)
        m=book.load_manifest(folder)
        if a.build:prepare_asset(folder,m)
        errors=book.check(folder,m);failures+=len(errors)
        print(f'{"FAIL" if errors else "PASS"} {folder.relative_to(BASE)}')
        for error in errors[:20]:print('  '+error)
    return bool(failures)


if __name__=='__main__':raise SystemExit(main())
