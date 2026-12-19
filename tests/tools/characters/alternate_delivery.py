"""Audit and technically export drawn alternate-character cels; no pose synthesis."""
from __future__ import annotations

import argparse
import json
from pathlib import Path
import struct
import sys
import zlib
import hashlib
from statistics import median

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'assets'))
import art_paths as AP
sys.path.insert(0,str(AP.ROOT / '.cache' / 'animation_deps'))
try:
    from PIL import Image
except ImportError:
    Image = None


def png_rgba(path):
    if Image is not None:
        with Image.open(path) as probe:
            probe.verify()
        with Image.open(path) as source:
            source=source.convert('RGBA')
            return source.width,source.height,bytearray(source.tobytes())
    raw = path.read_bytes()
    if raw[:8] != b'\x89PNG\r\n\x1a\n':
        raise ValueError('not PNG')
    offset, packed, palette, transparency = 8, [], None, None
    while offset < len(raw):
        size = struct.unpack_from('>I', raw, offset)[0]
        kind = raw[offset + 4:offset + 8]
        data = raw[offset + 8:offset + 8 + size]
        crc = struct.unpack_from('>I', raw, offset + 8 + size)[0]
        if zlib.crc32(kind + data) & 0xffffffff != crc:
            raise ValueError('PNG checksum mismatch')
        if kind == b'IHDR':
            width, height, depth, colour, compression, filtering, interlace = struct.unpack('>IIBBBBB', data)
            if depth != 8 or interlace or colour not in (2, 3, 6):
                raise ValueError('unsupported PNG encoding')
        elif kind == b'IDAT':
            packed.append(data)
        elif kind == b'PLTE':
            palette = data
        elif kind == b'tRNS':
            transparency = data
        offset += size + 12
    channels = {2: 3, 3: 1, 6: 4}[colour]
    stride = width * channels
    stream = zlib.decompress(b''.join(packed))
    if len(stream) != height * (stride + 1):
        raise ValueError('PNG scanline size mismatch')
    previous = bytearray(stride)
    pixels = bytearray(width * height * 4)
    for y in range(height):
        start = y * (stride + 1)
        mode = stream[start]
        row = bytearray(stream[start + 1:start + 1 + stride])
        for i in range(stride):
            left = row[i - channels] if i >= channels else 0
            above = previous[i]
            upper = previous[i - channels] if i >= channels else 0
            if mode == 1:
                row[i] = (row[i] + left) & 255
            elif mode == 2:
                row[i] = (row[i] + above) & 255
            elif mode == 3:
                row[i] = (row[i] + ((left + above) // 2)) & 255
            elif mode == 4:
                p = left + above - upper
                distances = (abs(p - left), abs(p - above), abs(p - upper))
                predictor = (left, above, upper)[distances.index(min(distances))]
                row[i] = (row[i] + predictor) & 255
            elif mode != 0:
                raise ValueError('unknown PNG scanline filter')
        for x in range(width):
            i = x * channels
            if colour == 6:
                rgba = row[i:i + 4]
            elif colour == 2:
                rgba = row[i:i + 3] + b'\xff'
            else:
                index = row[i]
                alpha = transparency[index] if transparency and index < len(transparency) else 255
                rgba = palette[index * 3:index * 3 + 3] + bytes([alpha])
            dest = (y * width + x) * 4
            pixels[dest:dest + 4] = rgba
        previous = row
    return width, height, pixels


def inspect_atlas_grid(path, columns=8, rows=5):
    width, height, rgba = png_rgba(path)
    alpha = rgba[3::4]
    findings = []
    transparent = sum(a <= 8 for a in alpha) / len(alpha)
    if transparent < .25:
        findings.append('no usable transparent background')
    # Find transparent separators near the nominal grid without moving any art.
    row_ink = [sum(a >= 128 for a in alpha[y*width:(y+1)*width]) for y in range(height)]
    def cuts(length, count, profile):
        result = [0]
        for i in range(1, count):
            target = i * length / count
            radius = max(3, round(length / count * .17))
            lo, hi = max(result[-1]+1,round(target)-radius), min(length-1,round(target)+radius)
            cut = min(range(lo,hi+1),key=lambda p:(profile[p],abs(p-target)))
            result.append(cut)
        return result + [length]
    row_cuts = cuts(height,rows,row_ink)
    cells = []
    for r in range(rows):
        y0,y1=row_cuts[r:r+2]
        column_ink=[sum(alpha[y*width+x]>=128 for y in range(y0,y1)) for x in range(width)]
        column_cuts=cuts(width,columns,column_ink)
        for c in range(columns):
            x0,x1=column_cuts[c:c+2]
            xs, ys, edge, total = [], [], 0, 0
            for y in range(y0, y1):
                line = alpha[y * width + x0:y * width + x1]
                for local_x, a in enumerate(line):
                    if a < 128:
                        continue
                    x = x0 + local_x
                    xs.append(x); ys.append(y); total += 1
                    if x == x0 or x == x1 - 1 or y == y0 or y == y1 - 1:
                        edge += 1
            if not total:
                findings.append(f'empty cell r{r} c{c}')
            elif edge:
                findings.append(f'cell-edge ink r{r} c{c}: {edge}')
            bounds = [min(xs) - x0, min(ys) - y0, max(xs) - x0 + 1, max(ys) - y0 + 1] if xs else None
            cells.append(dict(row=r, column=c, rect=[x0,y0,x1-x0,y1-y0], bounds=bounds, opaque=total, edge=edge))
    return dict(width=width,height=height,transparent_fraction=round(transparent,4),cells=cells,findings=findings)


def inspect_atlas(path, columns=8, rows=5):
    """Recover actual cels by connected silhouettes; never force art into guessed grid cuts."""
    if Image is None:
        return inspect_atlas_grid(path,columns,rows)
    digest=hashlib.sha256(path.read_bytes()).hexdigest()
    cache=AP.ROOT/'.cache'/'alternate_atlas_audit'/f'v1-{columns}-{rows}-{digest}.json'
    if cache.exists():
        return json.loads(cache.read_text(encoding='utf-8'))
    with Image.open(path) as raw:
        source=raw.convert('RGBA')
    width,height=source.size
    alpha=source.getchannel('A')
    original=alpha.tobytes()
    ink=bytearray(1 if a>=128 else 0 for a in original)
    groups=[]
    for seed,occupied in enumerate(ink):
        if not occupied:
            continue
        queue=[seed];ink[seed]=0;points=[];xmin=xmax=seed%width;ymin=ymax=seed//width
        while queue:
            p=queue.pop();points.append(p);x=p%width;y=p//width
            xmin=min(xmin,x);xmax=max(xmax,x);ymin=min(ymin,y);ymax=max(ymax,y)
            for yy in range(max(0,y-1),min(height,y+2)):
                for xx in range(max(0,x-1),min(width,x+2)):
                    q=yy*width+xx
                    if ink[q]:
                        ink[q]=0;queue.append(q)
        if len(points)>=4:
            groups.append(dict(bounds=[xmin,ymin,xmax+1,ymax+1],points=points,area=len(points)))
    major=[g for g in groups if g['area']>=150]
    cells=[dict(row=r,column=c,rect=None,bounds=None,opaque=0,edge=0) for r in range(rows) for c in range(columns)]
    assigned=[[] for _ in cells];findings=[]
    for group in major:
        x0,y0,x1,y1=group['bounds'];cx=(x0+x1)/2;cy=(y0+y1)/2
        c=min(columns-1,max(0,int(cx/width*columns)));r=min(rows-1,max(0,int(cy/height*rows)))
        assigned[r*columns+c].append(group)
        if x1-x0>width/columns*1.65 or y1-y0>height/rows*1.65:
            findings.append(f'connected art spans several cels r{r} c{c}')
    for group in groups:
        if group['area']>=150:
            continue
        x0,y0,x1,y1=group['bounds'];cx=(x0+x1)/2;cy=(y0+y1)/2
        candidates=[]
        for i,parts in enumerate(assigned):
            for body in parts:
                if body['area']<150:
                    continue
                a,b,c,d=body['bounds'];distance=max(a-cx,0,cx-c)**2+max(b-cy,0,cy-d)**2
                candidates.append((distance,i))
        if candidates:
            assigned[min(candidates)[1]].append(group)
    for i,parts in enumerate(assigned):
        cell=cells[i]
        if not parts:
            findings.append(f"empty cel r{cell['row']} c{cell['column']}")
            continue
        major_count=sum(p['area']>=150 for p in parts)
        if major_count>1:
            # Detached bow/staff pieces are possible; flag ambiguity for visual inspection.
            substantial=sorted((p['area'] for p in parts),reverse=True)
            if substantial[1]>.35*substantial[0]:
                findings.append(f"multiple substantial bodies r{cell['row']} c{cell['column']}")
        x0=min(p['bounds'][0] for p in parts);y0=min(p['bounds'][1] for p in parts)
        x1=max(p['bounds'][2] for p in parts);y1=max(p['bounds'][3] for p in parts)
        cell['rect']=[max(0,x0-2),max(0,y0-2),min(width,x1+2)-max(0,x0-2),min(height,y1+2)-max(0,y0-2)]
        cell['bounds']=[x0,y0,x1,y1];cell['opaque']=sum(p['area'] for p in parts)
        cell['edge']=int(x0==0 or y0==0 or x1==width or y1==height)
        if cell['edge']:
            findings.append(f"source-image edge touched r{cell['row']} c{cell['column']}")
        band=[]
        for part in parts:
            band.extend(p%width for p in part['points'] if p//width>=y1-max(3,round((y1-y0)*.06)))
        cell['foot']=[round((min(band)+max(band))/2) if band else round((x0+x1)/2),y1-1]
    transparent=sum(a<=8 for a in original)/len(original)
    if transparent<.25:
        findings.append('no usable transparent background')
    result=dict(width=width,height=height,transparent_fraction=round(transparent,4),cells=cells,findings=findings)
    cache.parent.mkdir(parents=True,exist_ok=True)
    cache.write_text(json.dumps(result),encoding='utf-8')
    return result


DIRECTIONS=('down','down_left','left','up_left','up')


def prepare_actor(root,manifest,actor,preview=False,out=None,pixel=None):
    """Export existing drawn cels; never invent poses or normalise each pose's scale. out: write the frames below another
    root (sources still from root); pixel=False: export the pixel looks (Arkanistin, fox) as painted RGBA from their
    sources (K77, the finer Arkanistin of import_alternates.py)."""
    if Image is None:
        raise ValueError('Pillow required for lossless cel extraction and QA recordings')
    jobs=[j for j in manifest['jobs'] if j['actor']==actor]
    idle=next(j for j in jobs if j['action']=='idle')
    idle_path=root/idle['source_file']
    if not idle_path.exists():
        raise ValueError('idle calibration source missing')
    base=inspect_atlas(idle_path)
    base_height=median(c['bounds'][3]-c['bounds'][1] for c in base['cells'] if c['bounds'])
    pixel=actor in ('arcanist','fox') if pixel is None else pixel
    out=root if out is None else out
    world_height=manifest['world_standing_height'][actor]
    scale=world_height/base_height if pixel else 1.0
    native_to_world=1.0 if pixel else world_height/base_height
    palette=None
    if pixel:
        training=Image.open(idle_path).convert('RGBA')
        visible=[(r,g,b) for r,g,b,a in getattr(training,'get_flattened_data',training.getdata)() if a>=128]
        rgb=Image.new('RGB',(1024,(len(visible)+1023)//1024),(0,0,0))
        rgb.putdata(visible)
        palette=rgb.quantize(colors=128 if actor=='arcanist' else 64)
    prepared=[];left=right=above=below=0
    for job in jobs:
        directions=job.get('direction_sources')
        inputs=[(root/value,DIRECTIONS.index(direction)) for direction,value in directions.items()] if directions else [(root/job['source_file'],None)]
        audits=[]
        for path,row in inputs:
            if not path.exists():
                audits.append((path,row,None));continue
            audit=inspect_atlas(path,rows=1 if row is not None else 5)
            audits.append((path,row,audit))
        job['source_audits']=[dict(file=path.relative_to(root).as_posix(),sha256=hashlib.sha256(path.read_bytes()).hexdigest(),
            **{k:v for k,v in audit.items() if k!='cells'}) if audit else dict(file=path.relative_to(root).as_posix(),findings=['missing source']) for path,row,audit in audits]
        if any(audit is None or audit['findings'] for path,row,audit in audits):
            job['quality']='source_audit_failed'
            continue
        for path,row,audit in audits:
            source=Image.open(path).convert('RGBA')
            lut=[(255 if a>=128 else 0) if pixel else (0 if a<=8 else min(255,round((a-8)*255/240))) for a in range(256)]
            source.putalpha(source.getchannel('A').point(lut))
            resolution_scale=base_height/median(c['bounds'][3]-c['bounds'][1] for c in audit['cells']) if row is not None else 1.0
            cel_scale=scale*resolution_scale
            for original_cell in audit['cells']:
                cell=dict(original_cell,source_file=path.relative_to(root).as_posix(),source_resolution_scale=resolution_scale)
                if row is not None:
                    cell['row']=row
                x,y,w,h=cell['rect'];fx,fy=cell['foot']
                im=source.crop((x,y,x+w,y+h));origin=(round((fx-x)*cel_scale),round((fy-y)*cel_scale))
                if abs(cel_scale-1.0)>.0001:
                    im=im.resize((max(1,round(w*cel_scale)),max(1,round(h*cel_scale))),Image.Resampling.NEAREST if pixel else Image.Resampling.LANCZOS)
                if pixel:
                    alpha=im.getchannel('A');im=im.convert('RGB').quantize(palette=palette,dither=Image.Dither.NONE).convert('RGBA');im.putalpha(alpha.point(lambda a:255 if a>=128 else 0))
                left=max(left,origin[0]);right=max(right,im.width-origin[0]);above=max(above,origin[1]);below=max(below,im.height-origin[1])
                prepared.append((job,cell,im,origin))
        job['quality']='exported_not_visually_verified'
    if not prepared:
        raise ValueError('no source atlas passed validation')
    padding=12 if pixel else 16
    width=max(160 if pixel else 224,((max(left,right)+padding)*2+31)//32*32)
    height=max(160 if pixel else 224,(above+below+2*padding+31)//32*32)
    ox=width//2;oy=above+padding
    spec=dict(canvas=[width,height],origin=[ox,oy],native_to_world=native_to_world,source_standing_height=base_height,
              world_standing_height=world_height,pixel_art=pixel,normalisation='one scale per actor, never per pose',
              origin_method='opaque foot-band landmark; manual visual verification still required')
    manifest.setdefault('actors',{})[actor]=spec
    for job in jobs:
        job['frames_data']=[]
    boards={}
    for job,cell,im,origin in prepared:
        canvas=Image.new('RGBA',(width,height),(0,0,0,0));canvas.alpha_composite(im,(ox-origin[0],oy-origin[1]))
        direction=DIRECTIONS[cell['row']];index=cell['column']
        relative=Path('frames')/actor/job['action']/direction/f'{index:02}.png'
        dest=out/relative;dest.parent.mkdir(parents=True,exist_ok=True);canvas.save(dest)
        job['frames_data'].append(dict(direction=direction,index=index,file=relative.as_posix(),source_rect=cell['rect'],
            source_foot=cell['foot'],source_file=cell['source_file'],source_resolution_scale=cell['source_resolution_scale'],
            grip_anchor=None if actor=='hero' else 'not_required'))
        boards.setdefault(job['id'],{})[(cell['row'],index)]=canvas
    if preview:
        movie=[];segments=[];frame_counter=0
        for job in jobs:
            board=boards.get(job['id'])
            if board is None:
                continue
            start=frame_counter
            for frame in range(8):
                page=Image.new('RGB',(600,400),(225,229,233))
                for row in range(5):
                    im=board[(row,frame)].copy()
                    im.thumbnail((190,190),Image.Resampling.NEAREST if pixel else Image.Resampling.LANCZOS)
                    x=(row%3)*200+(200-im.width)//2;y=(row//3)*200+200-im.height
                    page.paste(im,(x,y),im)
                movie.append(page);frame_counter+=1
            segments.append(dict(action=job['action'],start_seconds=start/10,end_seconds=frame_counter/10))
        dest=root/'vorschau'/f'{actor}.gif';dest.parent.mkdir(parents=True,exist_ok=True)
        movie[0].save(dest,save_all=True,append_images=movie[1:],duration=100,loop=0,disposal=2,optimize=False)
        manifest.setdefault('previews',{})[actor]=dict(file=dest.relative_to(root).as_posix(),fps=10,segments=segments,
            note='QA preview only; GIF colour reduction does not change the RGBA production PNGs')
    return sum(len(j.get('frames_data',[])) for j in jobs),spec


def prepare_weapons(root,manifest):
    """Export the separate flail components, preserving their source artwork."""
    specs=(('ball_roll',4,2,22),('link_flat',1,1,8),('link_edge',1,1,8))
    weapons={}
    for name,columns,rows,world_size in specs:
        path=root/'quellen'/'weapon'/f'{name}.png'
        if not path.exists():
            weapons[name]={'quality':'missing_source'};continue
        audit=inspect_atlas(path,columns,rows)
        entry=dict(source_file=path.relative_to(root).as_posix(),source_sha256=hashlib.sha256(path.read_bytes()).hexdigest(),
                   source_audit={k:v for k,v in audit.items() if k!='cells'},world_max_dimension=world_size,
                   quality='source_audit_failed' if audit['findings'] else 'exported_not_visually_verified',frames_data=[])
        weapons[name]=entry
        if audit['findings']:
            continue
        source=Image.open(path).convert('RGBA')
        source.putalpha(source.getchannel('A').point([0 if a<=8 else min(255,round((a-8)*255/240)) for a in range(256)]))
        extents=[]
        for cell in audit['cells']:
            x,y,w,h=cell['rect'];extents.append(max(w,h))
        size=(max(extents)+31)//32*32+32
        entry.update(canvas=[size,size],origin=[size//2,size//2],native_to_world=world_size/median(extents))
        for index,cell in enumerate(audit['cells']):
            x,y,w,h=cell['rect'];im=source.crop((x,y,x+w,y+h))
            canvas=Image.new('RGBA',(size,size),(0,0,0,0));canvas.alpha_composite(im,((size-w)//2,(size-h)//2))
            relative=Path('frames')/'weapon'/name/f'{index:02}.png';dest=root/relative;dest.parent.mkdir(parents=True,exist_ok=True);canvas.save(dest)
            entry['frames_data'].append(dict(index=index,file=relative.as_posix(),source_rect=cell['rect']))
    weapons['ball_idle']={'alias':'ball_roll','frame':0}
    manifest['weapons']=weapons


def check_exports(root,manifest):
    """Check only format/completeness. Motion and hand landmarks need visual review."""
    findings=[];count=0
    for job in manifest['jobs']:
        for source in job.get('source_audits',[]):
            path=root/source['file']
            if source.get('findings') or not path.exists() or hashlib.sha256(path.read_bytes()).hexdigest()!=source.get('sha256'):
                findings.append(job['id']+': source audit or SHA-256 mismatch')
        frames=job.get('frames_data',[])
        expected={(d,i) for d in DIRECTIONS for i in range(8)}
        if {(f['direction'],f['index']) for f in frames}!=expected or len(frames)!=40:
            findings.append(job['id']+': incomplete frame matrix');continue
        spec=manifest['actors'][job['actor']]
        hashes={d:set() for d in DIRECTIONS}
        for frame in frames:
            path=root/frame['file']
            if not path.exists():
                findings.append(job['id']+': missing '+frame['file']);continue
            with Image.open(path) as raw:
                im=raw.convert('RGBA')
            if list(im.size)!=spec['canvas'] or im.getbbox() is None:
                findings.append(frame['file']+': wrong canvas or empty')
            alphas=set(im.getchannel('A').tobytes())
            if 0 not in alphas or (spec['pixel_art'] and not alphas<={0,255}):
                findings.append(frame['file']+': invalid alpha')
            hashes[frame['direction']].add(hashlib.sha256(im.tobytes()).hexdigest());count+=1
        if any(len(values)<2 for values in hashes.values()):
            findings.append(job['id']+': static or missing direction')
    for name in ('ball_roll','link_flat','link_edge'):
        entry=manifest.get('weapons',{}).get(name,{})
        expected=8 if name=='ball_roll' else 1
        if len(entry.get('frames_data',[]))!=expected:
            findings.append('weapon/'+name+': incomplete')
        else:
            count+=expected
    print(f'EXPORT FORMAT: {"FAIL" if findings else "PASS"} | FRAMES {count} | FINDINGS {len(findings)}',flush=True)
    for finding in findings:
        print('FAIL',finding,flush=True)
    return bool(findings)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--actor')
    parser.add_argument('--action')
    parser.add_argument('--details', action='store_true')
    parser.add_argument('--prepare', action='store_true')
    parser.add_argument('--preview', action='store_true')
    parser.add_argument('--weapons', action='store_true')
    parser.add_argument('--check-export', action='store_true')
    args = parser.parse_args()
    root = AP.CHARACTER_ALTERNATES_ANIMATION
    manifest = json.loads((root / 'lieferung.json').read_text(encoding='utf-8'))
    if args.check_export:
        return int(check_exports(root,manifest))
    if args.weapons:
        prepare_weapons(root,manifest)
        (root/'lieferung.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
        return int(any(v.get('quality') in ('source_audit_failed','missing_source') for v in manifest['weapons'].values()))
    if args.prepare:
        actors=[args.actor] if args.actor else list(manifest['world_standing_height'])
        failed=0
        for actor in actors:
            try:
                frames,spec=prepare_actor(root,manifest,actor,args.preview)
                print('EXPORTED',actor,frames,'frames',spec['canvas'],flush=True)
            except ValueError as error:
                failed+=1;print('FAIL',actor,str(error),flush=True)
        manifest['status']='in_production_not_ready_for_import'
        (root/'lieferung.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
        return int(bool(failed))
    checked = missing = failed = 0
    for job in manifest['jobs']:
        if args.actor and job['actor'] != args.actor:
            continue
        if args.action and job['action'] != args.action:
            continue
        paths=[root/value for value in job['direction_sources'].values()] if job.get('direction_sources') else [root/job['source_file']]
        if any(not path.exists() for path in paths):
            missing += 1
            continue
        checked += 1
        try:
            audits=[inspect_atlas(path,rows=1 if job.get('direction_sources') else 5) for path in paths]
            failures = sum(len(audit['findings']) for audit in audits)
            failed += bool(failures)
            print(('FAIL' if failures else 'PASS'), job['id'], 'sources',len(paths), 'findings', failures,flush=True)
            if args.details:
                print(json.dumps(audits))
        except (ValueError, KeyError, IndexError, struct.error, zlib.error) as error:
            failed += 1
            print('FAIL',job['id'],str(error))
    print(f'CHECKED {checked} | FAIL {failed} | MISSING {missing}')
    return 1 if failed or missing or not checked else 0


if __name__ == '__main__':
    raise SystemExit(main())
