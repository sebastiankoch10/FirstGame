"""K66 offline artwork delivery. No .yyp access or import. Run --prepare, then --check-export."""
import argparse
import hashlib
import json
import math
from pathlib import Path
import subprocess
import sys

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "assets"))
import art_paths as AP

ROOT = AP.PROBE_TEMPEL
ORDER = ["laubpavian","court_silk","court_glass","court_ash"]
MOTIONS = ["idle","walk","attack","hurt","death"]
DIRS = ["down","down_left","left","up_left","up"]
MIRROR = {"down_right":"down_left","right":"left","up_right":"up_left"}
MANIFEST = ROOT / "lieferung.json"
PACK = Path(__file__).with_name("temple_pack.ps1")
ELEMENTS = ("fire", "ice", "lightning", "wind", "earth", "light", "dark", "xp")
NAMES = ("Feuer", "Eis", "Blitz", "Wind", "Erde", "Licht", "Dunkelheit", "Erfahrung")
STATIC = {"chest": ["closed", "open"], "magnet": ["idle"], "heal": ["idle"],
          "bomb": ["idle"], "coin": ["idle"]}
FX = ("shine", "fuse")
SCALE = .5
ITEMS = "quellen/fundstuecke.png"
MOTES = "quellen/lichtkerne.png"
SPARKS = "quellen/funkeln.png"
B0 = [0, -3, -4, -3, 0, 3, 4, 3]
INVENTORY = {
    "chest": dict(name="Truhe", game="ObjectChest · spr_fg_chest", source_size=[64, 64],
        source_origin=[32, 52], visible_size=[43, 36], states=["closed"],
        note="Fundort, Wächter oder Boss. Bei Berührung sofort Auswahl und Entfernen. Offener Deckel und Glanz als zusätzliche Ansichten.",
        placement="Unterkante der Truhe zwei Einheiten über der Instanz. Für den Öffnungswechsel beide Bilder am selben Punkt verankern."),
    "magnet": dict(name="Magnetkugel", game="ObjectMagnetOrb · spr_fg_magnet_orb", source_size=[40, 40],
        source_origin=[20, 20], visible_size=[39.6, 39.6], states=["idle", "collected"], preview_y=B0,
        note="36 sichtbare Einheiten × 1,1. Der Maßstab ist im Export enthalten. Aufnahme zieht Partikel an und entfernt die Kugel.",
        placement="Mitte bei y − 12 + sin(current_time / 220) × 2."),
    "heal": dict(name="Heiltrank", game="ObjectRunPickup · heal", visible_size=[14, 19], states=["idle", "taken"],
        note="Roter Trank, heller Einsatz. Aufnahme entfernt ihn.", preview_y=B0,
        placement="Zeichenmitte y − 10 + round(sin(current_time / 260 + x × 0,05) × 2)."),
    "bomb": dict(name="Fundbombe", game="ObjectRunPickup · bomb", visible_size=[14, 19], states=["idle", "fuse", "taken"],
        note="Körper und Docht auf einem Bild. Spitze über Anker fuse. Der bisherige Punkt wechselt alle 70 ms zwischen Gelb, Orange und Weiß.",
        placement="Wie Trank. Für das Funkeln die drei bisherigen Farbtakte beibehalten, bei Bedarf frames [1, 5, 3] verwenden.", preview_y=B0),
    "coin": dict(name="Münze", game="spr_elem_pickup_mask", source_size=[32, 32], source_origin=[16, 16],
        visible_size=[22, 22], states=["mask"], note="Seit 28.11. kein eigenständiger Münzfund. Die frühere Münze dient als unsichtbare Maske. Zusätzliches Motiv für die Lieferung."),
    "xp": dict(name="Erfahrung", game="ObjectElementParticle · xp_value", states=["small", "big", "merge", "pull", "burst"],
        note="XP und Element sind ein Fund. Die neutralen weißen Punkte sind eine Reserve. Für den Tempel die Elementfarbe benutzen, keine zweite XP-Darstellung."),
    "elements": dict(name="Elementaufnahmen", game="element_particle_setup · element_clouds_draw",
        states=["small", "big", "merge", "pull", "burst"], colors=list(ELEMENTS[:-1]),
        source_sprites=["spr_elem_<id>", "spr_elem_<id>_big"], source_sizes=[[16, 16], [28, 28]],
        note="Je 6 historische Symbolbilder, sprite_index unsichtbar, image_speed 0. Tatsächlich kreisen 5 bzw. 14 Punkte um y − 6. Einzelpunkte für dynamische Bewegung und zwei Beispielschleifen je Farbe.",
        radius="4 + sqrt(n) × 2,2", point_sizes=[1, 2], merge_limit=40,
        motion="Beim Zusammenführen kurz bis Faktor 1,5 aufweiten. Beim Anziehen laufen die Punkte einzeln zum Spieler. Ab zehn Punkten setzt das Spiel ein weiches Licht. Positionen und Leuchten im Spiel belassen.")
}


def pack(preview=False):
    cmd = ["pwsh", "-NoProfile", "-File", str(PACK), "-Base", str(ROOT)]
    subprocess.run(cmd + (["-Preview"] if preview else []), check=True)


def save(d):
    MANIFEST.write_text(json.dumps(d, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def ink(path):
    with Image.open(path) as im:
        a = im.getchannel("A")
        return list(a.point(lambda x: x if x >= 32 else 0).getbbox() or ())


def sheet(file, cx, cy, w, h, out_w, out_h, x, y):
    return [file, cx-w//2, cy-h//2, w, h, x-out_w//2, y-out_h//2, out_w, out_h]


def register(d, actor, name, size, origin, role):
    d["actors"][actor] = dict(name=name, canvas=list(size), origin=list(origin), pixel_art=False,
                              native_to_world=SCALE, origin_reference=role, origin_measured=True)


def add(d, actor, action, parts, anchors, **kw):
    name = f"{actor}/{action}"
    frames = [dict(direction="none", index=i, file=f"frames/{name}/none/{i:02}.png",
                   anchors=anchors, pack=stack) for i, stack in enumerate(parts)]
    d["jobs"].append(dict(id=name, actor=actor, action=action, frames=len(parts), loop=len(parts)>1,
                          directions=["none"], frames_data=frames, **kw))


def item_jobs(d):
    register(d,"chest","Tempeltruhe",(128,128),(64,104),"Fußkante der geschlossenen Truhe")
    # Both states use 0.265 exported pixels per source pixel. The lid grows upwards.
    add(d,"chest","closed",[[sheet(ITEMS,226,240,348,300,92,78,64,68)]],{"shine":[95,49]})
    add(d,"chest","open",[[sheet(ITEMS,628,221,348,350,92,91,64,61)]],{"shine":[81,67]},optional=True)
    register(d,"magnet","Magnetkugel",(88,88),(44,44),"Kugelmitte")
    add(d,"magnet","idle",[[sheet(ITEMS,1029,236,300,304,84,84,44,44)]],{"shine":[24,21]})
    register(d,"heal","Heiltrank",(40,48),(20,27),"Mitte am Flaschenkörper")
    add(d,"heal","idle",[[sheet(ITEMS,238,628,252,348,30,39,20,24)]],{"shine":[13,22]})
    register(d,"bomb","Fundbombe",(48,56),(24,32),"Mitte am Körper")
    add(d,"bomb","idle",[[sheet(ITEMS,632,619,304,356,30,38,24,29)]],{"fuse":[37,12]})
    register(d,"coin","Goldmünze",(64,64),(32,32),"Münzmitte")
    add(d,"coin","idle",[[sheet(ITEMS,1028,627,308,328,46,46,32,32)]],{"shine":[22,16]},optional=True)
    for k, label in enumerate(("Lichtreflex","Glut")):
        actor = FX[k]
        register(d,actor,label,(32,32),(16,16),"Lichtkern")
        frames = []
        for i in range(8):
            # Measured location of each flare, including the offset of a flickering tip.
            if k:
                cx,cy=[(155,818),(472,815),(781,815),(1074,811),(133,1120),(455,1122),(772,1117),(1087,1118)][i]
                x0,y0=round(i%4*313.5),round((i//4+2)*313.5)
                frames.append([[SPARKS,x0,y0,313,313,16-round((cx-x0)*.05),16-round((cy-y0)*.05),16,16]])
            else:
                cx,cy=[157,471,784,1098][i%4],(160 if i<4 else 472)
                frames.append([sheet(SPARKS,cx,cy,310,306,26,26,16,16)])
        add(d,actor,"loop",frames,{"core":[16,16]},frame_ms=70 if k else 90)
    for k,actor in enumerate(ELEMENTS):
        register(d,actor,NAMES[k],(56,56),(28,28),"Wolkenmitte, versetzt um −6 Spieleinheiten")
        cx,cy=[231,669,1105,1541][k%4],(223 if k<4 else 662)
        def point(x,y,w):
            return sheet(MOTES,cx,cy,288,288,w,w,x,y)
        for size in (1,2):
            add(d,actor,"point_"+str(size),[[point(28,28,2*size)]],{"core":[28,28]},optional=actor=="xp")
        for action,count in (("small",5),("big",14)):
            series=[]
            for i in range(8):
                stack=[]
                for n in range(count):
                    theta=math.tau*(n*.618+(-1 if n%2 else 1)*i/8)
                    r=(4+2.2*math.sqrt(count))*(.2+.8*((n*.618*3.7+.3)%1))
                    stack.append(point(round(28+2*r*math.cos(theta)),round(28-1.4*r*math.sin(theta)),4 if n%3==0 else 2))
                series.append(stack)
            add(d,actor,action,series,{"core":[28,28]},frame_ms=160,preview_loop=True,optional=actor=="xp")


def prepare():
    d=dict(schema="firstgame.temple.1",date="2026-12-14",step=1,native_to_world=SCALE,
           origin_units="Bildpixel ab linker oberer Ecke, Bezugspunkt der Standpose oder Objektmitte",
           frame_numbering="zero_based",inventory=INVENTORY,actors={},jobs=[],
           concepts=dict(file="entwuerfe/monster_entwuerfe.png",choices=["Scherbenwächter","Laubpavian","Sonnenskarabäus"]))
    item_jobs(d)
    if MANIFEST.is_file():
        prior=json.loads(MANIFEST.read_text(encoding="utf-8"))
        if prior.get("step",0)>1:
            raise ValueError("Für weitere Lieferungen nur die neuen Bögen packen")
    save(d)
    pack()
    for job in d["jobs"]:
        for f in job["frames_data"]:
            parts=f.pop("pack")
            f["source_file"]=parts[0][0]
            f["source_rect"]=parts[0][1:5]
            f["ink"]=ink(ROOT/f["file"])
    for actor,info in d["actors"].items():
        still=next(j for j in d["jobs"] if j["actor"]==actor)["frames_data"][0]
        info["origin_evidence"]=dict(file=still["file"], ink=still["ink"])
    save(d)
    pack(True)
    build_preview(d)


def build_preview(d):
    html=Path(__file__).with_name("temple_preview.html").read_text(encoding="utf-8")
    (ROOT/"vorschau.html").write_text(html.replace("/*DATA*/",json.dumps(d,ensure_ascii=False,separators=(",",":"))),encoding="utf-8")


def check(d):
    errors=[]
    def expect(ok,msg):
        if not ok:
            errors.append(msg)
    expect(d.get("native_to_world")==SCALE,"Maßstab")
    matrix={(k,s):(["none"],1) for k,v in STATIC.items() for s in v}
    matrix.update({(k,"loop"):(["none"],8) for k in FX})
    matrix.update({(k,s):(["none"],1 if s.startswith("point") else 8) for k in ELEMENTS for s in ["small","big","point_1","point_2"]})
    expect(1<=d["step"]<=len(ORDER)+1,"Lieferstufe")
    if d["step"]>=2:
        matrix.update({("laubpavian",k):(DIRS,8) for k in MOTIONS})
        expect(d["concepts"].get("selected")=="02","Monsterwahl")
        expect(d["actors"]["laubpavian"].get("mirror")==MIRROR,"Spiegelrichtungen")
    if d["step"]>=3:
        import temple_court
        temple_court.validate(d,matrix,expect)
    expect(set(INVENTORY)<=set(d.get("inventory",{})),"Bestandsliste")
    expect((ROOT/d["concepts"]["file"]).is_file(),"Entwurfsbogen")
    preview=ROOT/"vorschau.html"
    expect(preview.is_file() and json.dumps(d,ensure_ascii=False,separators=(",",":")) in preview.read_text(encoding="utf-8"),"Vorschau oder Datenstand")
    for src in [ITEMS,SPARKS,MOTES,d["concepts"]["file"]]:
        prompt=ROOT/"quellen"/(Path(src).stem+".json")
        expect(prompt.is_file() and json.loads(prompt.read_text(encoding="utf-8"))["file"]==src,src+" Bildauftrag")
    expected=set()
    jobs={(job["actor"],job["action"]):job for job in d["jobs"]}
    expect(len(jobs)==len(d["jobs"]),"Doppelte Bildfolge")
    expect(set(jobs)==set(matrix),f"Fehlende oder überzählige Bewegungen {set(jobs)^set(matrix)}")
    expect(set(d["actors"])=={a for a,_ in matrix},"Figurenliste")
    for actor,spec in d["actors"].items():
        ref=spec.get("origin_evidence",{})
        path=ROOT/ref.get("file","")
        expect(path.is_file() and ref.get("ink")==ink(path),actor+" Ursprungsbeleg")
        if actor=="laubpavian" and ref.get("ink"):
            with Image.open(path) as still:
                solid=still.getchannel("A").point(lambda x: x if x>=128 else 0).getbbox()
                expect(solid and spec["origin"][1]==solid[3],"Standpunkt")
            expect(abs(ref["ink"][3]-ref["ink"][1]-112)<=6,"Standhöhe")
        if actor=="chest" and ref.get("ink"):
            expect(spec["origin"][1]==ref["ink"][3],actor+" Fußkante")
    for key,(directions,n) in matrix.items():
        if key not in jobs:
            continue
        actor,action=key
        job=jobs[key]
        spec=d["actors"][actor]
        w,h=spec["canvas"]
        def coord(pt):
            return isinstance(pt,list) and len(pt)==2 and all(isinstance(v,int) and 0<=v<=lim for v,lim in zip(pt,(w,h)))
        expect(coord(spec.get("origin")) and spec.get("origin_measured") is True,key[0]+" Ursprung")
        expect(spec.get("native_to_world")==SCALE and spec.get("pixel_art") is False,key[0]+" Maßstab")
        expect(job["frames"]==n and job["directions"]==directions and len(job["frames_data"])==n*len(directions),job["id"]+" Bildmatrix")
        if action=="attack" or "contact" in job:
            expect(job.get("contact_checked") is True and 0<=job["windup"]<job["contact"]<job["recovery"]<n,job["id"]+" Trefferfolge")
        for direction in directions:
            cells={f["index"]:f for f in job["frames_data"] if f["direction"]==direction}
            expect(set(cells)==set(range(n)),job["id"]+" "+direction+" Indexfolge")
            hashes=set()
            for i,f in cells.items():
                rel=f"frames/{actor}/{action}/{direction}/{i:02}.png"
                path=ROOT/rel
                expected.add(rel)
                expect(f["file"]==rel and path.is_file(),rel+" fehlt")
                required={"fuse"} if actor=="bomb" else ({"shine"} if actor in STATIC else {"core"})
                if actor=="laubpavian":
                    required.add("ground")
                    if action=="attack" and i==job["contact"]:
                        required.add("contact")
                anchors=f.get("anchors",{})
                expect(required<=set(anchors) and all(coord(pt) for pt in anchors.values()),rel+" Anker")
                src=ROOT/f["source_file"]
                expect(src.is_file(),rel+" Quelle")
                if actor=="laubpavian":
                    expect(src.with_suffix(".json").is_file(),rel+" Bildauftrag")
                    expect(anchors.get("ground")==spec["origin"],rel+" Bodenkontakt")
                if not path.is_file():
                    continue
                with Image.open(path) as im:
                    expect(im.mode=="RGBA" and im.size==(w,h),rel+" RGBA/Leinwand")
                    if im.mode!="RGBA":
                        continue
                    a=im.getchannel("A")
                    if "contact" in anchors:
                        x,y=anchors["contact"]
                        expect(0<=x<w and 0<=y<h and a.getpixel((x,y))>=128,rel+" Handkontakt")
                    lo,hi=a.getextrema()
                    expect(lo==0 and hi>=32 and any(a.histogram()[1:255]),rel+" Alpha")
                    b=ink(path)
                    expect(b and b==f["ink"],rel+" sichtbare Grenzen")
                    if b:
                        if actor in STATIC and action!="open":
                            ref=INVENTORY[actor]["visible_size"]
                            expect(max(abs((b[m+2]-b[m])*.5-ref[m]) for m in (0,1))<=1.1,rel+" Weltmaß")
                        expect(0<b[0]<b[2]<w and 0<b[1]<b[3]<h,rel+" Beschnitt")
                hashes.add(sha(path))
            expect(len(hashes)==n,job["id"]+" "+direction+" doppelte Bilder")
    real={p.relative_to(ROOT).as_posix() for p in (ROOT/"frames").rglob("*.png")}
    expect(real==expected,f"Dateimatrix {list(real^expected)[:4]}")
    for error in errors[:20]:
        print("FAIL",error)
    print("FAIL" if errors else "PASS",f"Schritt {d['step']} · {len(jobs)} Folgen · {len(real)} RGBA-Bilder · {len(errors)} Fehler")
    return not errors


if __name__=="__main__":
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--prepare",action="store_true",help="Pack the item atlases and rebuild the preview")
    parser.add_argument("--check-export",action="store_true",help="Validate every entry and frame")
    args=parser.parse_args()
    if args.prepare:
        prepare()
    if not check(json.loads(MANIFEST.read_text(encoding="utf-8"))):
        sys.exit(1)
