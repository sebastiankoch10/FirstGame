"""K67 pixel export. Prepare and independently verify the trial matrix before approval."""
import argparse
import json
from pathlib import Path
import subprocess
import sys

import numpy as np
from PIL import Image
from scipy import ndimage

sys.path.insert(0,str(Path(__file__).resolve().parents[1]/"assets"))
import art_paths as ap

ROOT = ap.PIXEL_UMSTELLUNG
SOURCE = {"characters":ap.CHARACTER_ALTERNATES_ANIMATION, "temple":ap.PROBE_TEMPEL}
MANIFEST = ROOT/"lieferung.json"
# Each pair of poses uses one atlas scale. All units in the packed frames are world units.
TRIAL = {
    "hero": [
        ("idle","down",0,[236,144,414,624],[50,28,56,84]),
        ("hit1","down",3,[1028,186,493,586],[75,33,66,79])],
    "laubpavian": [
        ("idle","down",0,[423,63,468,583],[29,25,46,58]),
        ("attack","down",4,[1250,189,486,451],[28,38,48,45])],
    "court_silk": [
        ("poses","none",0,[24,24,672,725],[23,5,122,132]),
        ("poses","none",3,[716,95,820,632],[10,22,149,115])],
    "court_silk_parts": [
        ("pieces","none",0,[1571,85,179,602],[3,1,32,108]),
        ("pieces","none",1,[1797,164,124,443],[9,18,20,74])]
}
REFS = {"arcanist": ["idle/down/00","hit1/down/03"],"fox":["idle/down/00","hit1/down/03"]}
RINGS = [[53,80],[78,60]]


def read(path):
    return json.loads(path.read_bytes())


def source_data():
    return {k:read(folder/"lieferung.json") for k,folder in SOURCE.items()}


def definition():
    sources = source_data()
    queen = sources["temple"]["encounters"]["court_silk"]
    d = dict(schema="firstgame.pixel.1",step=1,status="Probebogen · Auswahl offen",date="2026-12-15",
             native_to_world=1,frame_numbering="zero_based",actors={},jobs=[],references={},
             assembly=[queen["preview"][i] for i in [0,6]],assembly_units="K66, je Versatz × 0,5")
    for actor,ids in REFS.items():
        d["references"][actor] = [f"frames/{actor}/{i}.png" for i in ids]
    for actor,items in TRIAL.items():
        key = "characters" if actor=="hero" else "temple"
        src = sources[key]
        spec = src["actors"][actor]
        scale = spec["native_to_world"]
        meta = dict(canvas=[round(x*scale) for x in spec["canvas"]],origin=[round(x*scale) for x in spec["origin"]],
                    native_to_world=1,pixel_art=True,limit=128 if actor in ("hero","court_silk") else 64)
        d["actors"][actor] = meta
        for seq,(action,dir_,i,crop,dest) in enumerate(items):
            name = actor+"/"+action
            original = next(j for j in src["jobs"] if j["id"]==name)
            ref = next(f for f in original["frames_data"] if f["direction"]==dir_ and f["index"]==i)
            job = next((j for j in d["jobs"] if j["id"]==name),None)
            if job is None:
                job = dict(id=name,actor=actor,action=action,directions=[dir_],frames=original["frames"],frames_data=[])
                d["jobs"].append(job)
            anchors = {a:[round(v*scale) for v in xy] for a,xy in ref.get("anchors",{}).items()}
            if actor=="hero":
                anchors.update(grip=RINGS[seq],ground=meta["origin"])
            if action=="hit1":
                job.update(windup=0,contact=original["contact_frame"],recovery=4)
            if action=="attack":
                job.update({k:original[k] for k in ("windup","contact","recovery")})
            art = actor.removesuffix("_parts")
            f = dict(file=ref["file"],replaces=dict(delivery=key,file=ref["file"]),
                     direction=dir_,index=i,anchors=anchors,source=f"quellen/pixel_{art}.png",
                     source_rect=crop,destination=dest)
            job["frames_data"].append(f)
    d["encounters"] = {"court_silk":dict(attacks=queen["attacks"],phase_order=queen["phase_order"],
                                        phases_shown=[0,6])}
    return d


def measure(path):
    with Image.open(path) as im:
        if im.mode!="RGBA":
            raise ValueError(f"{path.name} · RGBA")
        a=np.asarray(im)
    mask=a[:,:,3]>0
    y,x=np.where(mask)
    colors=set(map(tuple,a[mask,:3].tolist()))
    return mask,colors,[int(x.min()),int(y.min()),int(x.max()+1),int(y.max()+1)],a


def build():
    d=definition()
    subprocess.run(["pwsh","-NoProfile","-File",str(Path(__file__).with_name("pixel_sheet.ps1")),
                    "-Base",str(ROOT),"-Characters",str(SOURCE["characters"])],
                   input=json.dumps(d).encode("ascii"),check=True)
    for job in d["jobs"]:
        actor=job["actor"]
        spec=d["actors"][actor]
        for f in job["frames_data"]:
            mask,colors,box,_=measure(ROOT/f["file"])
            f["ink"]=box
            spec.setdefault("origin_evidence",dict(file=f["file"],ink=box))
            spec["origin_measured"]=True
            y,x=np.where(mask)
            def nearest(cx,cy):
                k=np.argmin((x-cx)**2+(y-cy)**2)
                return [int(x[k]),int(y[k])]
            anchors=f["anchors"]
            if actor.startswith("court_silk"):
                for k in ("core","top","bottom"):
                    anchors[k]=nearest(*anchors[k])
            else:
                anchors["core"]=nearest(x.mean(),y.mean())
                if "contact" in anchors:
                    anchors["contact"]=nearest(*anchors["contact"])
            if "contact" in job:
                job["contact_checked"]=job["contact"]==f["index"]
    for actor,spec in d["actors"].items():
        colors=set()
        for job in d["jobs"]:
            if job["actor"]==actor:
                for f in job["frames_data"]:
                    colors.update(measure(ROOT/f["file"])[1])
        spec["palette"]=sorted("#%02x%02x%02x"%rgb for rgb in colors)
    MANIFEST.write_text(json.dumps(d,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")

def check():
    d=read(MANIFEST)
    expected=definition()
    errors=[]
    def expect(ok,what):
        if not ok:
            errors.append(what)
    for k in ("schema","step","native_to_world","references","assembly","encounters"):
        expect(d.get(k)==expected[k],k)
    expect(d["actors"].keys()==expected["actors"].keys(),"Figurenliste")
    jobs={j["id"]:j for j in d["jobs"]}
    expect(len(jobs)==len(d["jobs"])==len(expected["jobs"]),"Folgen")
    palette={a:set() for a in TRIAL}
    files=set()
    for template in expected["jobs"]:
        actor=template["actor"]
        job=jobs[template["id"]]
        for k,v in template.items():
            if k!="frames_data":
                expect(job.get(k)==v,template["id"]+" "+k)
        if "contact" in template:
            expect(job.get("contact_checked") is True and
                   0<=job["windup"]<job["contact"]<job["recovery"]<job["frames"],job["id"]+" Trefferfolge")
        spec=d["actors"][actor]
        for k,v in expected["actors"][actor].items():
            expect(spec.get(k)==v,actor+" "+k)
        expect(spec.get("origin_measured") is True,actor+" Ursprung")
        expect(len(job["frames_data"])==len(template["frames_data"]),job["id"]+" Bildzahl")
        for f,ref in zip(job["frames_data"],template["frames_data"]):
            rel=ref["file"]
            files.add(rel)
            for k,v in ref.items():
                if k!="anchors":
                    expect(f.get(k)==v,rel+" "+k)
            source=f["replaces"]
            expect((SOURCE[source["delivery"]]/source["file"]).is_file(),rel+" Vorlage")
            art=ROOT/f["source"]
            expect(art.is_file() and read(art.with_suffix(".json"))["file"]==f["source"],rel+" Bildauftrag")
            mask,colors,ink,rgba=measure(ROOT/rel)
            expect(mask.shape==tuple(reversed(spec["canvas"])),rel+" Leinwand")
            expect(set(np.unique(rgba[:,:,3]))=={0,255},rel+" Alpha")
            expect(ndimage.label(mask,np.ones((3,3)))[1]==1,rel+" lose Pixel oder Unterbrechungen")
            expect(f.get("ink")==ink,rel+" Bildgrenzen")
            palette[actor].update(colors)
            anchors=f.get("anchors",{})
            expect(anchors.keys()==ref["anchors"].keys()|{"core"},rel+" Ankerliste")
            for key,pt in anchors.items():
                if not isinstance(pt,list) or len(pt)!=2 or not all(type(v) is int for v in pt):
                    errors.append(rel+" "+key)
                    continue
                x,y=pt
                w,h=spec["canvas"]
                expect(0<=x<=w and 0<=y<=h,rel+" "+key)
                if key in ("grip","top","bottom","core","contact"):
                    expect(0<=x<w and 0<=y<h and mask[y,x],rel+" Anker neben Motiv "+key)
                if key not in ("top","bottom","core","contact"):
                    expect(pt==ref["anchors"][key],rel+" versetzter Anker "+key)
            if job["action"]=="idle":
                expect(ink[3]==spec["origin"][1],rel+" Bodenkontakt")
                expect(ink[3]-ink[1]==(84 if actor=="hero" else 58),rel+" Standhöhe")
    for actor,colors in palette.items():
        spec=d["actors"][actor]
        evidence=spec["origin_evidence"]
        expect(evidence["file"]==next(j for j in d["jobs"] if j["actor"]==actor)["frames_data"][0]["file"]
               and evidence["ink"]==measure(ROOT/evidence["file"])[2],actor+" Ursprungsbeleg")
        expect(0<len(colors)<=spec["limit"] and sorted("#%02x%02x%02x"%rgb for rgb in colors)==spec["palette"],actor+" Palette")
    actual={p.relative_to(ROOT).as_posix() for p in (ROOT/"frames").rglob("*.png")}
    expect(files==actual,"Dateimatrix")
    sheet=np.asarray(Image.open(ROOT/"probebogen.png"))
    zoom=np.asarray(Image.open(ROOT/"probebogen_400.png"))
    expect(np.array_equal(zoom,np.repeat(np.repeat(sheet,4,0),4,1)),"400 % ohne Glättung")
    source_origins={a:spec['origin'] for a,spec in read(SOURCE['characters']/'lieferung.json')['actors'].items()}
    for i in range(2):
        row=np.asarray(Image.open(ROOT/f"quellen/reihe_{i}.png"))
        expect(set(np.unique(row[:,:,3]))=={0,255},"Vergleichsreihe Alpha")
        top=73+i*184
        m=row[:,:,3]>0
        expect(np.array_equal(sheet[top:top+len(row)][m],row[m]),"Bogen und Vorschau")
        for actor,center in [("arcanist",94),("fox",141)]:
            ref=np.asarray(Image.open(SOURCE["characters"]/d["references"][actor][i]))
            oy,ox=np.where(ref[:,:,3]>0)
            x,y=source_origins[actor]
            expect(np.array_equal(row[oy+152-y,ox+center-x],ref[oy,ox]),actor+" Referenzpixel")
    expect((ROOT/"vorschau.html").is_file(),"Vorschau fehlt")
    if errors:
        raise ValueError(", ".join(errors[:14]))
    print("PASS K67 Probebogen: %d Bilder, 2 Reihen, 4x pixelgenau" % len(files))
    print("Farben je Figur:",{k:len(v) for k,v in palette.items()})


if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--prepare",action="store_true",help="Pack the source layouts into a trial sheet")
    parser.add_argument("--check-export",action="store_true",help="Check the exported trial matrix")
    args=parser.parse_args()
    try:
        if args.prepare:
            build()
        check()
    except (ValueError,TypeError,KeyError,IndexError,OSError) as exc:
        sys.exit("FAIL K67 "+str(exc))
