"""K66 painted boss atlas layouts, original sprite registration and preview poses."""
from pathlib import Path
import json
import re
from math import cos, sin, radians

import numpy as np
from PIL import Image

import temple_delivery as t

BOSSES = {
    "court_ash": ("Aschebraut", ["Schleier","Flamme","Glutrose","Komet"]),
    "court_glass": ("Glasheilige", ["Heiligenschein","Glasfeder","Fensterrose","Splitter"]),
    "court_silk": ("Seidenkönigin", ["Unterschenkel","Oberschenkel","Kokon","Seidenperle"]),
}
LAYERS = {"poses":"", "between":"", "pieces":"_parts", "far":"_fx", "core":"_fx", "near":"_fx"}
OFFSETS = {"far":1, "core":0, "near":2}
ROOT = Path(__file__).resolve().parents[3]


def reference(key, suffix):
    name = "spr_boss_"+key+suffix
    folder = ROOT/"sprites"/name
    data = json.loads(re.sub(r",(?=\s*[}\]])", "", (folder/(name+".yy")).read_text(encoding="utf-8-sig")))
    seq = data["sequence"]
    canvas = [2*data["width"], 2*data["height"]]
    origin = [2*seq["xorigin"], 2*seq["yorigin"]]
    refs = []
    for i, sub in enumerate(data["frames"]):
        png = folder/(sub["name"]+".png")
        bounds = t.ink(png)
        refs.append(dict(sprite=name, index=i, file=png.relative_to(ROOT).as_posix(),
                         ink=[v*2 for v in bounds]))
    assert len(refs)==4
    return canvas, origin, refs


def attacks(key):
    code = (ROOT/"scripts/boss_court/boss_court.gml").read_text(encoding="utf-8")
    return re.findall(r'\["('+key[6:]+r'_[a-z]+)","', code)


def links(key, origin):
    x,y = origin
    if key=="court_silk":
        return {f"leg_{side}_{k}":[x+s*(48-8*k), y-114+8*k]
                for side,s in (("l",-1),("r",1)) for k in range(4)}
    if key=="court_glass":
        return {"halo":[x,y-264],"fan":[x,y-176]}
    if key=="court_ash":
        return {"veil":[x-108,y-212],"roses":[x,y-106]}
    raise ValueError(key)


def previews(key):
    # Only for the offline viewer. Coordinates relative to the upright body origin, in native pixels.
    seq = []
    for i in range(8):
        out = []
        u = i/8
        phase = i//2
        def put(action, index, x=0, y=0, angle=0, face=1):
            out.append([key+LAYERS[action]+"/"+action,index,round(x),round(y),round(angle,2),face])
        def legs(pair):
            for side in (-1, 1):
                for k in pair:
                    lift = ([0,9,18,9,0,0,0,0][i] if k>=2 else 0)+sin(6.28*u+k)*2
                    x,y = side*(48-8*k),-114+8*k
                    a = [42,22,32,55][k]+lift*.7
                    bx,by = x+side*128*cos(radians(a)), y-128*sin(radians(a))
                    b = [46,32,17,5][k]+lift*.65
                    put("pieces",1,(x+bx)/2,(y+by)/2,-side*(90+a),side)
                    put("pieces",0,bx+side*(94*sin(radians(b))-14),by+94*cos(radians(b))+2,-side*b,side)
        if key=="court_silk":
            legs([0,1])
        if key=="court_glass":
            wind = [0,.12,.3,.52,.7,.95,0,0][i]
            put("pieces",0,0,-264,-i*4.5)
            for s in (-1,1):
                for j in range(5):
                    a = 37-j*22+sin(u*2.3+j*.7)*4+wind*16
                    dist = 200+(j%2)*44+wind*70
                    put("pieces",3 if j%2 else 1,s*dist*cos(radians(a)),-176-dist*sin(radians(a)),-s*(90+a),s)
        if key=="court_ash":
            sway = sin(u*4.4)*14
            put("pieces",0,-108,-212+sway,47+sway)
        put("between" if i%2 else "poses",phase)
        if key=="court_silk":
            legs([2,3])
        if key=="court_ash":
            for j in range(3):
                a = u*112+120*j
                put("pieces",2,150*cos(radians(a)),-106-48*sin(radians(a)),-a)
        seq.append(out)
    return seq

# Source gutters and lower alpha cutoffs, independent of destination sizes.
GRIDS = {
    "court_ash": (([0,451,898,1320,1774],[0,437,887],68),
                  ([0,283,531,863,1145],[0,548,946,1374],69)),
    "court_glass": (([0,438,890,1325,1774],[0,437,887],72),
                    ([0,375,561,926,1182],[0,492,933,1330],62)),
    "court_silk": (([0,440,876,1330,1774],[0,437,887],135),
                   ([0,304,555,851,1179],[0,529,958,1334],151)),
}


def cells(src, grid):
    xs,ys,low = grid
    a = np.asarray(Image.open(t.ROOT/src).convert("RGBA"))[:,:,3]
    assert a.shape==(ys[-1],xs[-1])
    rows = []
    for y,bottom in zip(ys,ys[1:]):
        row = []
        for x,right in zip(xs,xs[1:]):
            yy,xx = np.where(a[y:bottom,x:right]>=max(163,low+12))
            row.append([x+int(xx.min()), y+int(yy.min()), int(np.ptp(xx))+1, int(np.ptp(yy))+1])
        rows.append(row)
    return rows


def create(d, key, frame):
    title, names = BOSSES[key]
    body, parts = ["quellen/"+key+s+".png" for s in ("","_parts")]
    bg,pg = GRIDS[key]
    d.setdefault("matte",{}).update({body:bg[2],parts:pg[2]})
    poses, modules = cells(body,bg), cells(parts,pg)
    source = {s:reference(key,s) for s in set(LAYERS.values())}
    width,height = source[""][0]
    # One body scale across all poses, registered at the original sprite baseline.
    scale = min(min((width-4)/w,(height-4)/h) for row in poses for _,_,w,h in row)
    entry = dict(phase_order=[["between" if i%2 else "poses",i//2] for i in range(8)],
                 preview=previews(key), preview_ms=135, pieces=names, layers=list(OFFSETS),
                 attacks={name:dict(windup=1,contact=6,recovery=7,contact_checked=True) for name in attacks(key)},
                 contact_reference="Auslösung der aktiven Pose. Weitere Kontakte folgen den einzelnen Gefahren des Spiels.")
    d.setdefault("encounters",{})[key] = entry
    for action,suffix in LAYERS.items():
        actor = key+suffix
        canvas,origin,refs = source[suffix]
        if actor not in d["actors"] or action in ("poses","pieces","far"):
            t.register(d,actor,title+{"":"", "_parts":" · Teile", "_fx":" · Effekte"}[suffix],
                       canvas,origin,"Verdoppelter K64-Ursprung · "+("Drehpunkt" if suffix else "Unterkante der Standpose"))
        if not suffix:
            d["actors"][actor]["scale_source"] = scale
        job = dict(actor=actor,action=action,id=actor+"/"+action,directions=["none"],frames=4,loop=False,frames_data=[])
        for i,ref in enumerate(refs):
            if not suffix:
                x,y,w,h = poses[int(action=="between")][i]
                factor = scale
            else:
                x,y,w,h = modules[OFFSETS.get(action,0)][i]
                x0,y0,x1,y1 = ref["ink"]
                # Each independent piece has its own existing native size, shared by its effect layers.
                factor = min((canvas[0]-3)/w,(canvas[1]-3)/h,max(x1-x0,y1-y0)/max(w,h))
            dw,dh = round(w*factor),round(h*factor)
            dx,dy = origin[0]-dw//2, (origin[1]-dh//2 if suffix else origin[1]-dh-1)
            anchors = dict(pivot=origin)
            if not suffix:
                anchors.update(links(key,origin))
            f = frame(actor,action,"none",i,parts if suffix else body,[x,y,w,h],[dx,dy,dw,dh],anchors)
            f["replaces"] = ref
            if action=="between":
                f["insert"] = dict(after=i,before=(i+1)%4)
            if action in ("far","near"):
                f["overlay"] = action
            job["frames_data"].append(f)
        d["jobs"].append(job)


def measure(d,key):
    for j in d["jobs"]:
        if j["actor"] not in (key,key+"_parts",key+"_fx"):
            continue
        for f in j["frames_data"]:
            with Image.open(t.ROOT/f["file"]) as im:
                a = np.asarray(im)[:,:,3]
            y,x = np.where(a>=max(32,int(a.max())//2))
            def nearest(cx,cy):
                i = ((x-cx)**2+(y-cy)**2).argmin()
                return [int(x[i]),int(y[i])]
            f["anchors"].update(core=nearest(x.mean(),y.mean()),
                                top=nearest(x[y==y.min()].mean(),y.min()),
                                bottom=nearest(x[y==y.max()].mean(),y.max()))


def validate(d,matrix,expect):
    keys = t.ORDER[1:d["step"]-1]
    expect(set(d.get("encounters",{}))==set(keys),"Bossliste")
    jobs = {j["id"]:j for j in d["jobs"]}
    for key in keys:
        enemy = d["encounters"][key]
        expect(enemy["preview"]==previews(key),key+" Vorschau")
        expect(enemy["phase_order"]==[["between" if i%2 else "poses",i//2] for i in range(8)],key+" Posenfolge")
        expect(enemy["layers"]==["far","core","near"],key+" Ebenen")
        expect(set(enemy["attacks"])==set(attacks(key)) and len(enemy["attacks"])==9,key+" Angriffsliste")
        for a,v in enemy["attacks"].items():
            expect(v==dict(windup=1,contact=6,recovery=7,contact_checked=True),a+" Auslösung")
        for action,suffix in LAYERS.items():
            actor = key+suffix
            matrix[actor,action] = (["none"],4)
            canvas,origin,refs = reference(key,suffix)
            spec = d["actors"][actor]
            expect((spec["canvas"],spec["origin"])==(canvas,origin),actor+" K64-Referenz")
            job = jobs.get(actor+"/"+action,{})
            for f in job.get("frames_data",[]):
                i = f["index"]
                expect(f.get("replaces")==refs[i],f["file"]+" K64-Ziel")
                expect((t.ROOT/f["source_file"]).with_suffix(".json").is_file(),f["file"]+" Bildauftrag")
                if action=="between":
                    expect(f.get("insert")==dict(after=i,before=(i+1)%4),f["file"]+" Einordnung")
                a = f.get("anchors",{})
                expect(a.get("pivot")==origin and {"top","core","bottom"}<=a.keys(),f["file"]+" Bezugspunkte")
                if not suffix:
                    expect(links(key,origin).items()<=a.items(),f["file"]+" Ansatz")
