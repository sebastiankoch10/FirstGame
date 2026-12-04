"""Prepare approved Imagegen sources as deterministic offline technique-book PNGs.

No GameMaker import. Read one manifest per asset folder. --check validates existing output;
--build writes it; --preview writes contact sheets and animated layer composites.
Dependencies: Pillow, numpy. Source art paths are supplied by assets/art_paths.py.
"""
from __future__ import annotations

import argparse
import json
import sys
from collections import deque
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
# Optional task-local dependency cache, never a project dependency or committed payload.
sys.path.insert(0, str(ROOT / '.cache' / 'technikbuch-python'))
sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'assets'))
import art_paths as AP
import numpy as np
from PIL import Image, ImageDraw

BASE = AP.TECHNIQUE_BOOK_2026_12
LAYERS = ('ferne', 'kern', 'naehe')
RAMP = np.array([24, 48, 80, 112, 152, 188, 224, 255], dtype=np.uint8)
CC_CACHE = {}


def load_manifest(folder):
    m = json.loads((folder / 'lieferung.json').read_text(encoding='utf-8'))
    for source in m['sources']:
        p = (folder / source['file']).resolve()
        if not p.is_relative_to(folder.resolve()):
            raise ValueError('Source must stay inside its asset folder')
        if not p.exists():
            raise FileNotFoundError(p)
    return m


def clean_cell(im, output_size, pixel, threshold, colored=False, palette=None):
    """Quantize on a square art grid; never stretch a non-square source cell."""
    if im.width != im.height:
        raise ValueError(f'Non-square source cell: {im.size}')
    if output_size % pixel:
        raise ValueError('Output size must be divisible by art pixel size')
    # BOX integrates the source into the intended art grid; NEAREST reproduces square pixels.
    a = np.array(im.convert('RGBA').resize((output_size // pixel,) * 2, Image.Resampling.BOX))
    keep = a[..., 3] >= threshold
    if colored:
        rgb = a[..., :3]
        if palette:
            pal = np.asarray(palette, dtype=np.int16)
            dist = ((rgb.astype(np.int32)[..., None, :] - pal) ** 2).sum(axis=-1)
            rgb = pal[dist.argmin(axis=-1)].astype(np.uint8)
        a[..., :3] = rgb
    else:
        lum = np.rint(a[..., 0] * .2126 + a[..., 1] * .7152 + a[..., 2] * .0722)
        level = RAMP[np.abs(lum[..., None] - RAMP.astype(float)).argmin(axis=-1)]
        a[..., :3] = level[..., None]
    # Effects retain discrete alpha independently of the grayscale ramp.
    a[..., 3] = np.where(keep, np.clip(np.rint(a[..., 3] / 64) * 64, 64, 255), 0).astype(np.uint8)
    if colored:
        a[..., 3] = np.where(keep, 255, 0)
    a[~keep] = 0
    result = Image.fromarray(a).resize((output_size,) * 2, Image.Resampling.NEAREST)
    return result


def source_cell(folder, source, col, row):
    with Image.open(folder / source['file']) as im:
        cols, rows = source['grid']
        # Explicit source rect permits an inspected atlas to have padded outer margins.
        x0, y0, x1, y1 = source.get('rect', [0, 0, im.width, im.height])
        w, h = (x1 - x0) / cols, (y1 - y0) / rows
        box = (round(x0 + col * w), round(y0 + row * h), round(x0 + (col+1) * w), round(y0 + (row+1) * h))
        if 'row_bounds' in source:
            ya, yb = source['row_bounds'][row]
            box = (box[0], ya, box[2], yb)
        if 'col_bounds' in source:
            xa,xb=source['col_bounds'][col]
            box=(xa,box[1],xb,box[3])
            if source.get('recover_overflow'):
                raise ValueError('Irregular column cuts must be reviewed without uniform-column CC ownership')
        if source.get('recover_overflow'):
            key=(str(folder/source['file']),row)
            if key not in CC_CACHE:
                full=np.array(im.convert('RGBA').crop((x0,box[1],x1,box[3])))
                active=full[...,3]>=144
                labels=np.full(active.shape,-1,dtype=np.int16)
                owner=[];hh,ww=active.shape
                for sy,sx in zip(*np.where(active)):
                    if labels[sy,sx]>=0:continue
                    idx=len(owner);q=deque([(int(sy),int(sx))]);labels[sy,sx]=idx
                    count=0;summed_x=0
                    while q:
                        y,x=q.popleft();count+=1;summed_x+=x
                        for dy,dx in ((-1,0),(1,0),(0,-1),(0,1),(-1,-1),(-1,1),(1,-1),(1,1)):
                            yy,xx=y+dy,x+dx
                            if 0<=yy<hh and 0<=xx<ww and active[yy,xx] and labels[yy,xx]<0:
                                labels[yy,xx]=idx;q.append((yy,xx))
                    owner.append(min(cols-1,max(0,int((summed_x/count)/w))))
                owners=np.array(owner,dtype=np.int16)
                assignment=np.full(labels.shape,-1,dtype=np.int16)
                assignment[active]=owners[labels[active]]
                CC_CACHE[key]=(full,assignment)
            full,assignment=CC_CACHE[key]
            # Recover complete connected parts from adjacent time cells; one common scale.
            pad=source.get('recovery_padding',48)
            side=source['cell_side']
            square=Image.new('RGBA',(side,side))
            region=full.copy();region[assignment!=col]=0
            # Source x remains unchanged relative to the original cell origin.
            dx=pad-round(col*w);dy=pad+(side-2*pad-full.shape[0])//2
            square.paste(Image.fromarray(region),(dx,dy))
            return square
        cell = im.convert('RGBA').crop(box)
        for fade in source.get('edge_fades',[]):
            if fade['row']!=row or fade['col']!=col:continue
            a=np.array(cell);lo=max(0,fade['y'][0]-box[1]);hi=min(cell.height,fade['y'][1]-box[1]);n=min(fade['width'],cell.width)
            if hi<=lo or n<2:continue
            weights=np.linspace(0,1,n)
            if fade['side']=='left':a[lo:hi,:n,3]=np.rint(a[lo:hi,:n,3]*weights[None,:]).astype(np.uint8)
            else:a[lo:hi,-n:,3]=np.rint(a[lo:hi,-n:,3]*weights[::-1][None,:]).astype(np.uint8)
            a[a[...,3]==0]=0;cell=Image.fromarray(a)
        if source.get('white_matte'):
            cell=remove_white_matte(cell,source['white_matte'],source.get('edge_fringe',False) and col not in source.get('preserve_edge_columns',[]))
        # One-pixel rounding at rational grid boundaries: pad, never distort.
        side = source.get('cell_side',max(cell.size))
        square = Image.new('RGBA', (side, side))
        square.paste(cell, ((side-cell.width)//2, (side-cell.height)//2))
        return square


def remove_white_matte(im,threshold,edge_fringe=False):
    """Remove reviewed white paper reachable from a cell edge, retaining enclosed highlights."""
    a=np.array(im.convert('RGBA'));candidate=a[...,:3].min(axis=2)>=threshold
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
    a[bg]=0
    if edge_fringe:
        # Explicitly reviewed isolated remnants of the matte at the crop boundary.
        active=a[...,3]>0;seen=np.zeros_like(active);q=deque()
        for y in range(hh):
            for x in (0,ww-1):
                if active[y,x] and not seen[y,x]:seen[y,x]=True;q.append((y,x))
        for x in range(ww):
            for y in (0,hh-1):
                if active[y,x] and not seen[y,x]:seen[y,x]=True;q.append((y,x))
        while q:
            y,x=q.popleft()
            for dy,dx in ((-1,0),(1,0),(0,-1),(0,1)):
                yy,xx=y+dy,x+dx
                if 0<=yy<hh and 0<=xx<ww and active[yy,xx] and not seen[yy,xx]:
                    seen[yy,xx]=True;q.append((yy,xx))
        a[seen]=0
    return Image.fromarray(a)


def resolve_source_rows(folder, m):
    """Find whitespace bands in uneven Imagegen layouts; store inspected bounds for reproducibility."""
    for source in m['sources']:
        if source.get('auto_trim') and 'rect' not in source:
            with Image.open(folder / source['file']) as im:
                a = np.array(im.convert('RGBA'))
            ys = np.where((a[..., 3] >= 144).any(axis=1))[0]
            if not len(ys):
                raise ValueError('Source contains no opaque artwork')
            source['rect'] = [0, max(0, int(ys.min())-8), a.shape[1], min(a.shape[0], int(ys.max())+9)]
        if not source.get('auto_rows') or 'row_bounds' in source:
            continue
        with Image.open(folder / source['file']) as im:
            a = np.array(im.convert('RGBA'))
        h = a.shape[0]
        n = source['grid'][1]
        weight = (a[..., 3] >= 144).sum(axis=1).astype(float)
        yy = np.arange(h)
        centers = (np.arange(n) + .5) * h / n
        for _ in range(50):
            labels = np.abs(yy[:, None] - centers).argmin(axis=1)
            updated = np.array([np.average(yy[labels==k], weights=weight[labels==k]+.01) for k in range(n)])
            if np.max(np.abs(updated-centers)) < .1:
                break
            centers = updated
        bounds = [0]
        for i in range(n-1):
            middle = (centers[i] + centers[i+1]) / 2
            radius = (centers[i+1]-centers[i]) * .15
            lo, hi = max(bounds[-1]+1, round(middle-radius)), min(h-1, round(middle+radius))
            # A little preference for the middle prevents a long whitespace band bias.
            score = weight[lo:hi+1] + np.abs(yy[lo:hi+1]-middle)*.02
            bounds.append(lo + int(score.argmin()))
        bounds.append(h)
        source['row_bounds'] = [[bounds[i], bounds[i+1]] for i in range(n)]
    # One physical sampling scale for ALL rows of each source, including irregular row spacing.
    for source in m['sources']:
        with Image.open(folder/source['file']) as im:
            x0,y0,x1,y1=source.get('rect',[0,0,im.width,im.height])
        width=int(np.ceil((x1-x0)/source['grid'][0]))
        if 'col_bounds' in source:width=max(b-a for a,b in source['col_bounds'])
        heights=[b-a for a,b in source.get('row_bounds',[])] or [int(np.ceil((y1-y0)/source['grid'][1]))]
        source['cell_side']=max(width,max(heights))+(2*source.get('recovery_padding',48) if source.get('recover_overflow') else 0)
    (folder / 'lieferung.json').write_text(json.dumps(m, indent=2, ensure_ascii=False)+'\n', encoding='utf-8')


def build(folder, m):
    CC_CACHE.clear()
    size, pixel = m['cell'], m['art_pixel']
    for sheet in m['sheets']:
        canvas = Image.new('RGBA', (size * 8, size * len(sheet['rows'])))
        for ry, row in enumerate(sheet['rows']):
            source = m['sources'][row['source']]
            for col in range(8):
                if row.get('blank'):
                    continue
                source_col = row.get('columns', m.get('columns', list(range(8))))[col]
                cell = source_cell(folder, source, source_col, row['row'])
                for exclusion in row.get('exclude', []):
                    if exclusion['col'] == source_col:
                        box = tuple(round(v*cell.width) for v in exclusion['box'])
                        cell.paste((0,0,0,0), box)
                content_side = m.get('content_side', size)
                cell = clean_cell(cell, content_side, pixel, row.get('alpha_cut', 96), m.get('colored', False), m.get('palette'))
                if 'ramp_ceiling' in row:
                    a=np.array(cell);a[...,:3]=np.minimum(a[...,:3],row['ramp_ceiling']);cell=Image.fromarray(a)
                if content_side != size:
                    padded = Image.new('RGBA', (size, size))
                    padded.paste(cell, ((size-content_side)//2, (size-content_side)//2))
                    cell = padded
                # Optional symmetric crop removes only reviewed intercell padding/artifacts.
                inset = row.get('inset', 0)
                if inset:
                    a = np.array(cell)
                    a[:inset] = a[-inset:] = 0
                    a[:, :inset] = a[:, -inset:] = 0
                    cell = Image.fromarray(a)
                canvas.paste(cell, (col * size, ry * size))
        canvas.save(folder / sheet['file'], optimize=True)
    if m.get('align') == 'projectile_head':
        align_projectile(folder, m)
    if m.get('align') == 'ground_cavity':
        align_ground(folder, m)
    for edit in m.get('output_erase', []):
        path = folder / edit['file']
        with Image.open(path) as src:
            im = src.convert('RGBA')
        x,y = edit['col']*size,edit['row']*size
        box = edit['box']
        im.paste((0,0,0,0),(x+box[0],y+box[1],x+box[2],y+box[3]))
        im.save(path,optimize=True)
    apply_overlays(folder,m)
    derive_sheets(folder, m)


def apply_overlays(folder,m):
    size=m['cell']
    for spec in m.get('overlays',[]):
        path=(folder/spec['source']).resolve()
        if not path.is_relative_to(BASE.resolve()):raise ValueError('Overlay escapes technique book')
        with Image.open(path) as src:overlay=src.convert('RGBA')
        target=folder/spec['file']
        with Image.open(target) as src:out=src.convert('RGBA')
        for row in spec['rows']:
            for col in range(8):
                c=spec.get('columns',list(range(8)))[col]
                cell=overlay.crop((c*size,0,(c+1)*size,size))
                old=out.crop((col*size,row*size,(col+1)*size,(row+1)*size))
                out.paste(Image.alpha_composite(old,cell),(col*size,row*size))
        out.save(target,optimize=True)


def derive_sheets(folder, m):
    """Split authored pieces without stretching; tile only an explicitly selected beam strip."""
    size=m['cell'];pixel=m['art_pixel']
    for d in m.get('derivatives',[]):
        with Image.open(folder/d['base']) as im:
            src=im.convert('RGBA')
        out=Image.new('RGBA',src.size)
        for row in range(src.height//size):
            for col in range(8):
                source_col=d.get('columns',list(range(8)))[col]
                if d.get('cyclic_scroll'):source_col=2
                cell=src.crop((source_col*size,row*size,(source_col+1)*size,(row+1)*size))
                mode=d['mode']
                if mode=='reverse':
                    c=7-col
                    cell=src.crop((c*size,row*size,(c+1)*size,(row+1)*size))
                elif mode=='crop':
                    a=np.array(cell);x0,y0,x1,y1=d['box']
                    keep=np.zeros((size,size),dtype=bool);keep[y0:y1,x0:x1]=True
                    a[~keep]=0;cell=Image.fromarray(a)
                elif mode=='outside':
                    a=np.array(cell);x0,y0,x1,y1=d['box'];a[y0:y1,x0:x1]=0;cell=Image.fromarray(a)
                elif mode=='tile':
                    x0,x1=d['strip'];strip=cell.crop((x0,0,x1,size))
                    pair=Image.new('RGBA',(strip.width*2,size));pair.paste(strip,(0,0));pair.paste(strip.transpose(Image.Transpose.FLIP_LEFT_RIGHT),(strip.width,0))
                    cell=Image.new('RGBA',(size,size))
                    for x in range(0,size,pair.width):cell.paste(pair,(x,0))
                    if d.get('cyclic_scroll'):
                        # Exact full texture period in eight equal art-grid steps.
                        shift=(col*pair.width//8)//pixel*pixel
                        a=np.array(cell);cell=Image.fromarray(np.roll(a,-shift,axis=1))
                    a=np.array(cell);a[:,-pixel:]=a[:,:pixel];cell=Image.fromarray(a)
                elif mode=='upper':
                    a=np.array(cell);a[d['split_y']:]=0;cell=Image.fromarray(a)
                elif mode=='lower':
                    a=np.array(cell);a[:d['split_y']]=0;cell=Image.fromarray(a)
                out.paste(cell,(col*size,row*size))
        out.save(folder/d['file'],optimize=True)


def align_projectile(folder, m):
    groups=m.get('alignment_groups',[[s['file'] for s in m['sheets']]])
    for group in groups:
        sub=dict(m);sub['sheets']=[s for s in m['sheets'] if s['file'] in group]
        _align_projectile_group(folder,sub)


def _align_projectile_group(folder, m):
    """Apply one translation to all three authored layers, using the core nucleus as anchor."""
    size, pixel = m['cell'], m['art_pixel']
    files = {s['file']: Image.open(folder / s['file']).convert('RGBA') for s in m['sheets']}
    core_name = next(s['file'] for s in m['sheets'] if s['file'].endswith('_kern.png'))
    core = np.array(files[core_name])
    out = {k: Image.new('RGBA', v.size) for k,v in files.items()}
    for row in range(core.shape[0]//size):
        for col in range(8):
            a = core[row*size:(row+1)*size, col*size:(col+1)*size]
            mask = (a[..., 0]>=188)&(a[..., 3]>=128)
            ys,xs = np.where(mask)
            if not len(xs):
                ys,xs = np.where(a[..., 3]>0)
            if len(xs):
                right = int(np.percentile(xs, 95))
                ey = int(np.median(ys[xs>=right-8]))
                dx = round((m['anchor'][0]*size-right)/pixel)*pixel
                dy = round((m['anchor'][1]*size-ey)/pixel)*pixel
            else:
                dx=dy=0
            for name, sheet in files.items():
                cell = sheet.crop((col*size,row*size,(col+1)*size,(row+1)*size))
                shifted = Image.new('RGBA', (size,size))
                shifted.paste(cell,(dx,dy))
                out[name].paste(shifted,(col*size,row*size))
    for name,im in out.items():
        im.save(folder/name,optimize=True)
        files[name].close()


def align_ground(folder, m):
    """Lock the low crater bed, not the airborne dust's changing center of mass."""
    size, pixel = m['cell'], m['art_pixel']
    files = {s['file']: Image.open(folder / s['file']).convert('RGBA') for s in m['sheets']}
    ground_name = next(s['file'] for s in m['sheets'] if s['file'].endswith('_ferne.png'))
    ground = np.array(files[ground_name])
    out = {k: Image.new('RGBA', v.size) for k,v in files.items()}
    for row in range(ground.shape[0]//size):
        for col in range(8):
            a = ground[row*size:(row+1)*size, col*size:(col+1)*size]
            opaque = a[..., 3]>=128
            ys,xs = np.where(opaque)
            dx=dy=0
            if len(xs):
                bottom = int(np.percentile(ys,98))
                cavity = opaque & (a[...,0]>=24) & (a[...,0]<=112)
                cavity[:max(0,bottom-56)] = False
                cy,cx = np.where(cavity)
                if len(cx):
                    dx = round((m['anchor'][0]*size-np.median(cx))/pixel)*pixel
                    dy = round((m['anchor'][1]*size-np.median(cy))/pixel)*pixel
            for name, sheet in files.items():
                cell = sheet.crop((col*size,row*size,(col+1)*size,(row+1)*size))
                shifted = Image.new('RGBA',(size,size))
                shifted.paste(cell,(dx,dy))
                out[name].paste(shifted,(col*size,row*size))
    for name,im in out.items():
        im.save(folder/name,optimize=True)
        files[name].close()


def check(folder, m):
    if m.get('asset_type')=='figure':
        from prepare_technique_delivery2 import strict_check_figure
        return strict_check_figure(folder,m)
    errors = []
    size, pixel = m['cell'], m['art_pixel']
    for sheet in m['sheets'] + m.get('derived_checks',[]):
        p = folder / sheet['file']
        if not p.exists():
            errors.append(f'{p.name}: missing')
            continue
        with Image.open(p) as im:
            if im.mode != 'RGBA' or im.size != (size * 8, size * len(sheet['rows'])):
                errors.append(f'{p.name}: wrong size or mode')
                continue
            a = np.array(im)
        if not m.get('colored') and ((a[..., 0] != a[..., 1]) | (a[..., 1] != a[..., 2])).any():
            errors.append(f'{p.name}: colored pixels')
        if m.get('strict_ramp') and not np.isin(a[...,0][a[...,3]>0],RAMP).all():
            errors.append(f'{p.name}: outside grayscale ramp')
        if (a[a[..., 3] == 0] != 0).any():
            errors.append(f'{p.name}: hidden RGB')
        # Every output art pixel is an exact square, including alpha.
        small = a[::pixel, ::pixel]
        if not np.array_equal(a, np.repeat(np.repeat(small, pixel, 0), pixel, 1)):
            errors.append(f'{p.name}: irregular art grid')
        for ry in range(len(sheet['rows'])):
            for cx in range(8):
                cell = a[ry*size:(ry+1)*size, cx*size:(cx+1)*size]
                alpha = cell[..., 3]
                border = np.concatenate((alpha[0],alpha[-1])) if sheet.get('tile_x') else np.concatenate((alpha[0], alpha[-1], alpha[:, 0], alpha[:, -1]))
                if border.any():
                    errors.append(f'{p.name}: touches cell border r{ry+1} c{cx+1}')
                if sheet.get('tile_x') and not np.array_equal(cell[:,:pixel],cell[:,size-pixel:size]):
                    errors.append(f'{p.name}: non-matching horizontal tile edges r{ry+1} c{cx+1}')
                allow_late = cx>=sheet.get('allow_empty_after',99)
                allow_column = cx in sheet['rows'][ry].get('empty_columns',[])
                if not alpha.any() and not sheet.get('allow_empty', False) and not allow_late and not allow_column:
                    errors.append(f'{p.name}: empty cell r{ry+1} c{cx+1}')
        if sheet.get('loop'):
            # Per-row warning heuristic, NOT a proof of natural movement or a seamless loop.
            for ry in range(len(sheet['rows'])):
                frames=[a[ry*size:(ry+1)*size,k*size:(k+1)*size].astype(float) for k in range(8)]
                union=np.logical_or.reduce([f[...,3]>0 for f in frames])
                if not union.any():continue
                diffs=[float(np.abs(frames[(k+1)%8][union]-frames[k][union]).mean()) for k in range(8)]
                if diffs[-1] > max(1,np.median(diffs[:7]))*2:
                    errors.append(f'{p.name}: loop-seam heuristic r{ry+1} exceeds adjacent-frame changes')
    return errors


def previews(folder, m):
    size = m['cell']
    sheets = {s['file']: Image.open(folder / s['file']).convert('RGBA') for s in m['sheets']+m.get('derived_checks',[])}
    # One row per authored variation, composited from all three genuinely separate layers.
    for group in m.get('composites', []):
        rows = group['rows']
        contact = Image.new('RGB', (8 * 192, len(rows) * 216), '#202936')
        draw = ImageDraw.Draw(contact)
        frames = []
        for col in range(8):
            frame = Image.new('RGB', (len(rows)*256, 280), '#202936')
            fd = ImageDraw.Draw(frame)
            for ry, row in enumerate(rows):
                cell = Image.new('RGBA', (size, size))
                for layer in row['layers']:
                    src = sheets[layer['file']]
                    y = layer['row'] * size
                    cell = Image.alpha_composite(cell, src.crop((col*size, y, (col+1)*size, y+size)))
                contact.paste(cell.resize((192,192), Image.Resampling.NEAREST), (col*192, ry*216+24), cell.resize((192,192), Image.Resampling.NEAREST))
                draw.text((col*192+4, ry*216+4), f'{row["label"]} | {col+1}', fill='white')
                mini = cell.resize((256,256), Image.Resampling.NEAREST)
                frame.paste(mini, (ry*256,24), mini)
                fd.text((ry*256+4,4), f'{row["label"]} | {col+1}', fill='white')
            frames.append(frame)
        contact.save(folder / f'{group["name"]}_kontakt.png')
        frames[0].save(folder / f'{group["name"]}_animation.webp', save_all=True, append_images=frames[1:], duration=120, loop=0, lossless=True)
    for im in sheets.values():
        im.close()


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('assets', nargs='*', help='relative asset folders, for example techniken/flug')
    ap.add_argument('--build', action='store_true')
    ap.add_argument('--check', action='store_true')
    ap.add_argument('--preview', action='store_true')
    args = ap.parse_args()
    if not (args.build or args.check or args.preview):
        ap.error('Use --build, --check or --preview; nothing was checked')
    folders = [BASE / a for a in args.assets] if args.assets else sorted(p.parent for p in BASE.rglob('lieferung.json'))
    failures = 0
    for folder in folders:
        if not folder.resolve().is_relative_to(BASE.resolve()):
            raise ValueError('Asset folder escapes technique book')
        m = load_manifest(folder)
        if args.build:
            if m.get('preparer')=='delivery2':
                from prepare_technique_delivery2 import prepare_asset
                prepare_asset(folder,m)
            else:
                resolve_source_rows(folder, m)
                build(folder, m)
        errors = check(folder, m)
        failures += len(errors)
        print(f'{"FAIL" if errors else "PASS"} {folder.relative_to(BASE)} ({len(m["sheets"])} sheets)')
        for error in errors[:16]:
            print('  ' + error)
        if args.preview and m.get('asset_type')!='figure':
            previews(folder, m)
    return bool(failures)


if __name__ == '__main__':
    raise SystemExit(main())
