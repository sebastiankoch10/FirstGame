"""Offline preparation of colored technique-book companions. No GameMaker import.

Reads figur.json, cuts individually drawn poses, preserves one scale per creature,
normalizes the foot origin, and writes five directional animation PNGs plus previews.
Dependencies and source root follow prepare_technique_book.py.
"""
from __future__ import annotations

import argparse
import json
import sys
from collections import deque
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0,str(ROOT/'.cache'/'technikbuch-python'))
sys.path.insert(0,str(ROOT/'tests'/'tools'/'assets'))
import art_paths as AP
import numpy as np
from PIL import Image, ImageDraw

BASE = AP.TECHNIQUE_BOOK_2026_12/'formen'


def separate_lantern(sheet,size):
    a=np.array(sheet);head=np.zeros_like(a)
    for r in range(sheet.height//size):
        for c in range(sheet.width//size):
            cell=a[r*size:(r+1)*size,c*size:(c+1)*size]
            rgb=cell[...,:3].astype(int)
            active=(cell[...,3]>0)&(rgb.max(2)-rgb.min(2)<36)&(rgb.mean(2)>=64)
            visited=np.zeros(active.shape,dtype=bool);components=[]
            for sy,sx in zip(*np.where(active)):
                if visited[sy,sx]:continue
                q=deque([(int(sy),int(sx))]);visited[sy,sx]=True;pts=[]
                while q:
                    y,x=q.popleft();pts.append((y,x))
                    for dy,dx in ((-1,0),(1,0),(0,-1),(0,1),(-1,-1),(-1,1),(1,-1),(1,1)):
                        yy,xx=y+dy,x+dx
                        if 0<=yy<size and 0<=xx<size and active[yy,xx] and not visited[yy,xx]:
                            visited[yy,xx]=True;q.append((yy,xx))
                components.append(pts)
            if not components:raise ValueError('Missing lantern head')
            pts=np.array(max(components,key=len));yy,xx=pts[:,0],pts[:,1]
            lum=np.rint(rgb[yy,xx].mean(1)/32)*32;lum=np.clip(lum,24,255).astype(np.uint8)
            target=head[r*size:(r+1)*size,c*size:(c+1)*size]
            target[yy,xx,:3]=lum[:,None];target[yy,xx,3]=cell[yy,xx,3]
            cell[yy,xx]=0
    return Image.fromarray(a),Image.fromarray(head)


def extract(im, col, row, grid, warm_matte=False):
    w,h=im.width/grid[0],im.height/grid[1]
    a=np.array(im.crop((round(col*w),round(row*h),round((col+1)*w),round((row+1)*h))).convert('RGBA'))
    # Imagegen sometimes supplies an opaque matte despite the transparency request.
    # Estimate only the local matte from corners; keep RGB and alpha independent.
    if warm_matte:
        # Reviewed warm-beige source matte. Remove only border-connected matte colors;
        # enclosed pale skin/dress highlights remain untouched.
        rgb=a[...,:3].astype(int);rg=rgb[...,0]-rgb[...,1];gb=rgb[...,1]-rgb[...,2]
        candidate=(rg>=0)&(rg<55)&(gb>=0)&(gb<45)&((rgb[...,0]-rgb[...,2])<80)
        hh,ww=candidate.shape;bg=np.zeros_like(candidate);q=deque()
        for y in range(hh):
            for x in (0,ww-1):
                if candidate[y,x] and not bg[y,x]:bg[y,x]=True;q.append((y,x))
        for x in range(ww):
            for y in (0,hh-1):
                if candidate[y,x] and not bg[y,x]:bg[y,x]=True;q.append((y,x))
        while q:
            y,x=q.popleft()
            for dy,dx in ((-1,0),(1,0),(0,-1),(0,1)):
                yy,xx=y+dy,x+dx
                if 0<=yy<hh and 0<=xx<ww and candidate[yy,xx] and not bg[yy,xx]:
                    bg[yy,xx]=True;q.append((yy,xx))
        keep=~bg&(a[...,3]>=144)
    elif (a[...,3]==0).mean()<.1:
        edge=max(2,min(a.shape[:2])//18)
        colors=[np.median(a[:edge,:edge,:3],axis=(0,1)),np.median(a[:edge,-edge:,:3],axis=(0,1)),
                np.median(a[-edge:,:edge,:3],axis=(0,1)),np.median(a[-edge:,-edge:,:3],axis=(0,1))]
        yy,xx=np.mgrid[0:a.shape[0],0:a.shape[1]]
        tx,ty=xx/max(1,a.shape[1]-1),yy/max(1,a.shape[0]-1)
        bg=colors[0]*(1-tx[...,None])*(1-ty[...,None])+colors[1]*tx[...,None]*(1-ty[...,None])+colors[2]*(1-tx[...,None])*ty[...,None]+colors[3]*tx[...,None]*ty[...,None]
        dist=np.linalg.norm(a[...,:3].astype(float)-bg,axis=2)
        keep=dist>=28
    else:
        keep=a[...,3]>=144
    a[...,3]=np.where(keep,255,0)
    a[~keep]=0
    return Image.fromarray(a)


def prepare(folder,m):
    im=Image.open(folder/m['source']).convert('RGBA')
    grid=m['source_grid']
    cells=[[extract(im,c,r,grid,m.get('warm_matte',False)) for c in range(grid[0])] for r in range(8)]
    if m.get('recover_components'):
        recovered=[]
        common_side=max(int(np.ceil(im.width/grid[0])),int(np.ceil(im.height/grid[1])))+32
        for row in cells:
            h=max(c.height for c in row);widths=[c.width for c in row]
            starts=np.cumsum([0]+widths[:-1]);full=Image.new('RGBA',(sum(widths),h))
            for x,c in zip(starts,row):full.paste(c,(int(x),0))
            a=np.array(full);active=a[...,3]>0;labels=np.full(active.shape,-1,dtype=np.int16)
            components=[];hh,ww=active.shape
            for sy,sx in zip(*np.where(active)):
                if labels[sy,sx]>=0:continue
                idx=len(components);q=deque([(int(sy),int(sx))]);labels[sy,sx]=idx
                pts=[]
                while q:
                    y,x=q.popleft();pts.append((y,x))
                    for dy,dx in ((-1,0),(1,0),(0,-1),(0,1),(-1,-1),(-1,1),(1,-1),(1,1)):
                        yy,xx=y+dy,x+dx
                        if 0<=yy<hh and 0<=xx<ww and active[yy,xx] and labels[yy,xx]<0:
                            labels[yy,xx]=idx;q.append((yy,xx))
                pts=np.array(pts);cy,cx=pts[:,0],pts[:,1]
                owner=min(grid[0]-1,max(0,int(np.mean(cx)/(ww/grid[0]))))
                components.append(dict(owner=owner,area=len(pts),box=(int(cx.min()),int(cy.min()),int(cx.max()+1),int(cy.max()+1))))
            cleaned=[]
            for col in range(grid[0]):
                owned=[(idx,c) for idx,c in enumerate(components) if c['owner']==col]
                if not owned:raise ValueError('Missing creature after component recovery')
                primary=max(owned,key=lambda v:v[1]['area'])[1];main=primary['box'];allowed=[]
                for idx,c in owned:
                    box=c['box'];gap=max(main[0]-box[2],box[0]-main[2],main[1]-box[3],box[1]-main[3],0)
                    if c['area']<max(4,primary['area']*.03) and gap>3:continue
                    allowed.append(idx)
                part=a.copy();part[~np.isin(labels,allowed)]=0
                square=Image.new('RGBA',(common_side,common_side));square.paste(Image.fromarray(part),(16-int(starts[col]),16))
                cleaned.append(square)
            recovered.append(cleaned)
        cells=recovered
    heights=[row[0].getbbox()[3]-row[0].getbbox()[1] for row in cells if row[0].getbbox()]
    factor=m['standing_height']/float(np.median(heights))
    # One physical scale for every direction, state and frame; never normalize individual heights.
    size=m['cell']; foot=m['foot']; output={}
    for state in m['states']:
        cols=state['columns']
        sheet=Image.new('RGBA',(len(cols)*size,8*size))
        for row in range(8):
            for idx,col in enumerate(cols):
                cell=cells[row][col]
                box=cell.getbbox()
                if box is None:
                    raise ValueError(f'{folder.name} empty source r{row+1} c{col+1}')
                crop=cell.crop(box)
                width,height=max(1,round(crop.width*factor)),max(1,round(crop.height*factor))
                crop=crop.resize((width,height),Image.Resampling.NEAREST)
                # Downsampling can drop a one-pixel hoof at the original bounding-box edge.
                # Rebound only transparent padding; the shared physical scale stays unchanged.
                resized_box=crop.getbbox()
                if resized_box:
                    crop=crop.crop(resized_box)
                    width,height=crop.size
                if width>size-8 or height>foot[1]-4:
                    raise ValueError(f'{folder.name} pose r{row+1} c{col+1} exceeds cell at shared scale')
                sheet.paste(crop,(idx*size+foot[0]-width//2,row*size+foot[1]-height+1))
        # A single shared 48-color palette, derived below from all outputs, preserves identity.
        output[state['name']]=sheet
    for edit in m.get('output_erase',[]):
        sheet=output[edit['state']];x=edit['col']*size;y=edit['row']*size;b=edit['box']
        sheet.paste((0,0,0,0),(x+b[0],y+b[1],x+b[2],y+b[3]))
    color_source=Image.new('RGB',(size*12,size*8))
    for state in m['states']:
        sheet=output[state['name']]
        color_source.paste(sheet.convert('RGB'),(state['columns'][0]*size,0))
    palette=color_source.quantize(colors=48,method=Image.Quantize.MEDIANCUT)
    for name,sheet in output.items():
        alpha=sheet.getchannel('A')
        rgb=sheet.convert('RGB').quantize(palette=palette,dither=Image.Dither.NONE).convert('RGBA')
        rgb.putalpha(alpha)
        a=np.array(rgb); a[a[...,3]==0]=0
        output[name]=Image.fromarray(a)
        if m.get('separate_lantern'):
            body,head=separate_lantern(output[name],size)
            body.save(folder/f'{folder.name}_{name}.png',optimize=True)
            head.save(folder/f'{folder.name}_{name}_leuchtkopf.png',optimize=True)
        else:output[name].save(folder/f'{folder.name}_{name}.png',optimize=True)
    contact=Image.new('RGB',(12*128,8*144),'#202936');draw=ImageDraw.Draw(contact)
    xoff=0
    for state in m['states']:
        sheet=output[state['name']]
        for row in range(8):
            for idx in range(len(state['columns'])):
                cell=sheet.crop((idx*size,row*size,(idx+1)*size,(row+1)*size)).resize((128,128),Image.Resampling.NEAREST)
                contact.paste(cell,((xoff+idx)*128,row*144+16),cell)
                draw.text(((xoff+idx)*128+2,row*144+2),f'{m["directions"][row]} {state["name"]} {idx+1}',fill='white')
        xoff+=len(state['columns'])
    contact.save(folder/'kontakt.png')
    run=output['laufen']; n=len(next(s['columns'] for s in m['states'] if s['name']=='laufen'))
    frames=[]
    for c in range(n):
        frame=Image.new('RGB',(size*4,size*2),'#202936')
        for r in range(8):
            cell=run.crop((c*size,r*size,(c+1)*size,(r+1)*size))
            frame.paste(cell,((r%4)*size,(r//4)*size),cell)
        frames.append(frame)
    frames[0].save(folder/'laufen_animation.webp',save_all=True,append_images=frames[1:],duration=120,loop=0,lossless=True)


def check(folder,m):
    errors=[];size=m['cell']
    for state in m['states']:
        p=folder/f'{folder.name}_{state["name"]}.png'
        if not p.exists(): errors.append(f'{p.name}: fehlt');continue
        with Image.open(p) as im:
            if im.mode!='RGBA' or im.size!=(size*len(state['columns']),size*8):
                errors.append(f'{p.name}: Format');continue
            a=np.array(im)
        if m.get('separate_lantern'):
            head_path=folder/f'{folder.name}_{state["name"]}_leuchtkopf.png'
            with Image.open(head_path) as hi:
                head=np.array(hi.convert('RGBA'))
            if head.shape!=a.shape:errors.append(f'{head_path.name}: Format');continue
            if ((head[...,0]!=head[...,1])|(head[...,1]!=head[...,2])).any():errors.append(f'{head_path.name}: keine Graustufen')
            if ((head[...,3]>0)&(a[...,3]>0)).any():errors.append(f'{head_path.name}: doppelte Pixel')
            a=np.maximum(a,head)
        if not set(np.unique(a[...,3])).issubset({0,255}): errors.append(f'{p.name}: Alpha')
        for r in range(8):
            for c in range(len(state['columns'])):
                alpha=a[r*size:(r+1)*size,c*size:(c+1)*size,3]
                ys,xs=np.where(alpha>0)
                if not len(xs): errors.append(f'{p.name} {r+1}/{c+1}: leer');continue
                if int(ys.max())!=m['foot'][1]: errors.append(f'{p.name} {r+1}/{c+1}: Fusslinie')
                if min(xs.min(),ys.min())<=0 or xs.max()>=size-1: errors.append(f'{p.name} {r+1}/{c+1}: Zellrand')
    return errors


def main():
    ap=argparse.ArgumentParser(description=__doc__);ap.add_argument('names',nargs='*');ap.add_argument('--build',action='store_true');a=ap.parse_args()
    folders=[BASE/n for n in a.names] if a.names else sorted(p.parent for p in BASE.glob('*/figur.json'))
    failures=0
    for folder in folders:
        if not folder.resolve().is_relative_to(BASE.resolve()): raise ValueError('Asset escapes root')
        m=json.loads((folder/'figur.json').read_text(encoding='utf-8'))
        if a.build: prepare(folder,m)
        errors=check(folder,m);failures+=len(errors)
        print(f'{"FAIL" if errors else "PASS"} {folder.name}: 5 states, 8 directions, 6 run frames')
        for error in errors[:16]: print('  '+error)
    return bool(failures)


if __name__=='__main__':raise SystemExit(main())
