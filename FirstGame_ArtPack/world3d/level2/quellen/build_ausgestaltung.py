"""Dress the immutable Level 2 greybox with the authored kit, and render preview shots."""
from __future__ import annotations
import hashlib
import json
import math
import random
import sys
from pathlib import Path

BASE = Path(__file__).resolve().parents[1]
PLAN = BASE/'grundriss/grundriss.json'
PLAN_BYTES = PLAN.read_bytes()
plan = json.loads(PLAN_BYTES)
parts = {p.stem:json.loads(p.read_text(encoding='utf-8')) for p in (BASE/'bausatz').glob('*/*.json')}
rng = random.Random(4905)
placements = []
out = BASE/'ausgestaltung'
out.mkdir(exist_ok=True)


def add(part,x,y,z=0,angle=0,scale=1,source=None,role='dekor',**extra):
    if part not in parts:raise ValueError(part)
    if isinstance(scale,(int,float)):scale=[scale]*3
    entry=dict(teil=part,position_m=[round(v,5) for v in (x,y,z)],
               drehung_z_grad=round(angle,4),skalierung=[round(v,6) for v in scale],rolle=role)
    if source:entry['grundriss_id']=source
    placements.append(entry|extra)


def spans(lo,hi):
    n=math.ceil((hi-lo)/2)
    return [(lo+(i+.5)*(hi-lo)/n,(hi-lo)/n) for i in range(n)]


def floor():
    x0,y0,x1,y1=plan['bossarena']['rechteck']
    top=plan['bossarena']['bodenhoehe']
    for xa,xb,ya,yb,inside in [(-43,43,-43,y0,False),(-43,43,y1,43,False),
                                (-43,x0,y0,y1,False),(x1,43,y0,y1,False),(x0,x1,y0,y1,True)]:
        for x,w in spans(xa,xb):
            for y,d in spans(ya,yb):
                choices=['bodenplatte']*19+['bodenplatte_riss']*5+['bodenplatte_schief']*3+['bodenplatte_gravur']
                part='saalfliese' if inside else rng.choice(choices)
                h=parts[part]['masse_m'][2]
                add(part,x,y,top-h if inside else -h,rng.choice((0,180)) if not inside else 0,
                    [w/2,d/2,1],role='boden')
    # One low stone signature centered near the back wall. Paths and central combat space stay plain.
    add('bodenornament',-7.5,8.8,top-.045,role='belag')
    for i in range(-5,6):
        y=i*2
        part='teppich_ende' if abs(i)==5 else 'teppich_kreuzung' if i==0 else 'teppich_gerade'
        add(part,0,y,top+.006,180 if i==5 else 0,role='belag')
    for x in (-4,-2,2,4):add('teppich_gerade',x,0,top+.006,90,role='belag')


def wall(e):
    x,y=e['mitte'];w,d=e['masse'];rotate=w<d
    width,depth=(d,w) if rotate else (w,d)
    angle=90 if rotate else 0
    count=math.ceil(width/4)
    for i in range(count):
        size=width/count
        offset=(i+.5)*size-width/2
        broken=e['id'].startswith(('nw_','so_'))
        part=('bruestung' if e.get('niedrig') else
              'mauer_nische' if e['id']=='no_mauer' and i==0 else
              ('mauer_bruch_a','mauer_bruch_b')[i%2] if broken else
              'mauer_2' if size<=2.1 else 'mauer_4')
        w0,d0,h0=parts[part]['masse_m']
        px,py=(x,y+offset) if rotate else (x+offset,y)
        height=e['hoehe']*(.86 if broken and i%2 else 1)
        add(part,px,py,0,angle,[size/w0,depth/d0,height/h0],e['id'],'struktur')
        if part=='mauer_nische':
            add('wandlaterne',px,py-.19,.94,0,.7,e['id'],'anbau')


def fit_radius(part,radius):
    obj=BASE/'bausatz'/part/f'{part}.obj'
    coords=[tuple(map(float,line.split()[1:4])) for line in obj.read_text(encoding='utf-8').splitlines() if line.startswith('v ')]
    return radius*.998/max(math.hypot(x,y) for x,y,z in coords)


def structure():
    for e in plan['elemente']:
        x,y=e['mitte'];h=e['hoehe'];kind=e['art'];key=e['id']
        if kind in ('mauer','rand'):
            wall(e)
            if kind=='rand':
                w,d=e['masse'];large=w>d;span=max(w,d)
                for off in range(-int(span/2)+4,int(span/2)-3,7):
                    px,py=(x+off,y) if large else (x,y+off)
                    part='fels_gross'
                    # Axis-aligned at the strip, never cross onto the open water.
                    w0,d0,h0=parts[part]['masse_m']
                    add(part,px,py,0,0 if large else 90,[4.10/w0,3.35/d0,h*.95/h0],key,'struktur')
        elif kind in ('saeule','saeulenstumpf','sockel','trommel','fels'):
            part={'saeule':'saeule','saeulenstumpf':'saeule_bruch_hoch' if h>=2 else 'saeule_bruch',
                  'sockel':'feuerschale','trommel':'saeulen_trommel','fels':'fels_gross'}[kind]
            sx,sy,sz=parts[part]['masse_m']
            if kind in ('saeule','saeulenstumpf'):
                orient=rng.choice((0,90,180,270))
                scale=[fit_radius(part,e['radius'])]*2+[h/sz]
            elif kind=='sockel':
                # Preserve the authored flame marker height while fitting the bowl and base horizontally.
                orient=0;scale=[fit_radius(part,e['radius'])]*2+[1]
            else:
                # An inscribed footprint keeps irregular meshes inside their radius.
                orient=rng.randrange(360);cap=e['radius']*math.sqrt(2)
                if kind=='fels':
                    # Keep each rock's proportions, then make its own bounding diagonal fit.
                    f=2*e['radius']/math.hypot(sx,sy)
                    scale=[f,f,h/sz]
                else:scale=[cap/sx,cap/sy,h/sz]
            add(part,x,y,.30 if key.startswith('heiligtum_') else 0,orient,scale,key,'struktur')
        elif kind=='altar':
            add('altar',x,y,.30,source=key,role='struktur')
            add('waechterstatue',x,y+.12,1.47,source=key,role='anbau')
            for sign in (-1,1):
                add('kerzengruppe',x+sign*1.04,y-.12,1.47,scale=.65,source=key,role='anbau')
        elif kind!='pfeiler':
            raise ValueError(f'Undressed greybox entry {key}')
    piers=[e for e in plan['elemente'] if e['art']=='pfeiler']
    if len(piers)!=2 or piers[0]['mitte'][1]!=piers[1]['mitte'][1]:
        raise ValueError('Southwest arch pier anchors changed')
    x,y=piers[0]['mitte'];xx=piers[1]['mitte'][0]
    add('bogen',(x+xx)/2,y,0,0,[abs(xx-x)/4.96,1,1],
        [e['id'] for e in piers],'struktur')
    for gate in plan['tore']:
        x,y=gate['mitte'];direction=gate['richtung'];side=direction in ('O','W')
        angle={'S':0,'N':180,'W':-90,'O':90}[direction]
        add('tor_rahmen',x,y,0,angle,[gate['breite']/5,1,1],gate['id'],'tor')
        theta=math.radians(angle)
        add('saalstufe',x+math.sin(theta)*.52,y-math.cos(theta)*.52,0,angle,1,gate['id'],'schwelle')
        for sign,n in [(-1,'links'),(1,'rechts')]:
            offset=sign*(gate['breite']/2-1.22)
            add(f'tor_fluegel_{n}',x+math.cos(theta)*offset,y+math.sin(theta)*offset,.30,angle,1,
                gate['id'],'torfluegel',sichtbar_vorschau=False,zustand='geschlossen',drehpunkt_m=[sign*1.22,0,0])
    for x in (-6.5,6.5):
        add('banner',x,12.64,.70,source='heiligtum_nord_w' if x<0 else 'heiligtum_nord_o',role='anbau')


def flat_decor():
    anchors = [e for e in plan['elemente'] if e['art'] in ('saeule','saeulenstumpf','fels','mauer')]
    for e in anchors:
        x,y=e['mitte']
        if e['id'].startswith('heiligtum_'):continue
        for i in range(3):
            th=rng.uniform(0,math.tau);r=rng.uniform(.9,2.4)
            px,py=x+r*math.cos(th),y+r*math.sin(th)
            if abs(px)>38 or abs(py)>38 or any(abs(px-a)<4 and abs(py-b)<4 for a,b in [g['mitte'] for g in plan['tore']]):continue
            part=rng.choice(('koralle_klein','koralle_mittel','bluete_klein','bluete_mittel',
                             'wasserpflanze','schilf','geroell','kiesel','muscheln','decal_algen','decal_moos'))
            max_z=parts[part]['masse_m'][2]
            scale=min(rng.uniform(.70,1.05),.39/max_z) if max_z else rng.uniform(.72,1.10)
            add(part,px,py,.008,rng.uniform(0,360),scale,role='flachdekor')
    for i in range(34):
        x,y=rng.uniform(-36,36),rng.uniform(-36,36)
        if abs(x)<17 and abs(y)<16:continue
        parts_here=('decal_riss','decal_algen','decal_muscheln','decal_moos','decal_pfuetze')
        add(parts_here[i%len(parts_here)],x,y,.005,rng.choice((0,90,180,270)),role='flachdekor')
    for x,y in [(-7,-16),(7,-17),(-25,-20),(-32,-22),(-4,-30),(4,29),(26,24),(26,-19)]:
        for i in range(5):
            part=('koralle_klein','bluete_klein','schilf','decal_algen','geroell')[i]
            angle=i*math.tau/5
            add(part,x+math.cos(angle)*1.1,y+math.sin(angle)*.58,.008,
                rng.randrange(360),.85,role='flachdekor')


def write_layout():
    floor();structure();flat_decor()
    covered=set()
    for p in placements:
        ids=p.get('grundriss_id')
        covered.update(ids if isinstance(ids,list) else [ids] if ids else [])
        if p['rolle']=='flachdekor':
            assert parts[p['teil']]['masse_m'][2]*p['skalierung'][2]+p['position_m'][2]<=.4001
    assert {e['id'] for e in plan['elemente']+plan['tore']}==covered
    # An overestimated 28×24 m window plus asset bounds is used for preview scene budget.
    worst=0
    for x in range(-40,41,4):
        for y in range(-40,41,4):
            count=sum(parts[p['teil']]['dreiecke'] for p in placements if p.get('sichtbar_vorschau',True)
                      and abs(p['position_m'][0]-x)<=15+max(parts[p['teil']]['masse_m'][:2])*max(p['skalierung'][:2])/2
                      and abs(p['position_m'][1]-y)<=13+max(parts[p['teil']]['masse_m'][:2])*max(p['skalierung'][:2])/2)
            worst=max(worst,count)
    if worst>150000:raise ValueError(f'Sampled scene budget {worst}')
    m=dict(version=1,level=plan['level'],einheit='m',achsen=plan['achsen'],
           grundriss='grundriss/grundriss.json',grundriss_sha256=hashlib.sha256(PLAN_BYTES).hexdigest(),
           modellbasis='bausatz',sichtbare_dreiecke_fensterprobe_max=worst,
           wasser=plan['wasser'],spawnzonen=plan['spawnzonen'],start=plan['start'],
           bossarena=plan['bossarena'],tore=plan['tore'],teile=placements)
    (BASE/'platzierung.json').write_text(json.dumps(m,ensure_ascii=False,separators=(',',':'))+'\n',encoding='utf-8')
    print('PASS placement',len(placements),'instances;',len(covered),'greybox anchors;',worst,'triangles in sampled window',flush=True)


if __name__=='__main__':
    write_layout()
