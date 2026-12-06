"""Place the forest kit over Claude's authored blockout and bake its terrain maps."""

import hashlib
import json
import math
from pathlib import Path
from random import Random

import numpy as np
from PIL import Image, ImageDraw, ImageFilter


ROOT=Path(__file__).resolve().parents[1]
PLAN=ROOT/"grundriss/grundriss.json"
N=1024
RNG=Random(620261)
RANGES={
    "eiche":2.39,"eiche_b":2.58,"eiche_c":2.25,"ahorn":2.31,"ahorn_b":2.58,
    "urbaum":2.31,"urbaum_b":2.55,"urbaum_riese":7.47,"kiefer_a":1.75,"kiefer_b":1.81,
}
ENTRANCES={
    "tor_s":("verschluss_sued",0), "tor_w":("verschluss_a",90),
    "tor_o":("verschluss_b",90), "tor_nw":("verschluss_b",0), "tor_no":("verschluss_a",0),
}


class Forest:
    def __init__(self):
        source=PLAN.read_bytes()
        self.plan=json.loads(source.decode("utf-8-sig"))
        self.sha=hashlib.sha256(source).hexdigest()
        self.w,self.h=self.plan["groesse"]
        self.parts={p.stem:json.loads(p.read_text(encoding="utf-8"))
                    for p in (ROOT/"bausatz").glob("*/*.json")}
        self.placed=[]
        self.anchors={p["id"]:p for p in self.plan["elemente"]}
        self.reserved=[]

    def add(self,key,x,y,z=0,turn=0,scale=1,role="dekor",anchor=None,**extra):
        if key not in self.parts:
            raise ValueError(f"Unknown part {key}")
        if not isinstance(scale,(tuple,list)):
            scale=[scale]*3
        if abs(x)>self.w/2+.001 or abs(y)>self.h/2+.001:
            raise ValueError((key,x,y))
        record=dict(teil=key,position_m=[round(x,4),round(y,4),round(z,4)],
                    drehung_z_grad=round(turn,3),skalierung=[round(s,5) for s in scale],rolle=role)
        if anchor:
            record["grundriss_id"]=anchor
        self.placed.append(record|extra)

    def tree(self,key,x,y,turn,scale,anchor,base_width=1):
        token=f"{anchor}_{len(self.placed):04d}"
        self.add(key+"_stamm",x,y,turn=turn,scale=(scale*base_width,scale*base_width,scale),
                 role="stamm",anchor=anchor,baum_id=token)
        self.add(key+"_krone",x,y,RANGES[key]*scale,turn,scale,role="krone",anchor=anchor,
                 baum_id=token,ausblendbar=True)

    def guide(self):
        forms=("eiche","eiche_b","eiche_c","kiefer_a","kiefer_b","ahorn","ahorn_b","urbaum","urbaum_b")
        for i,e in enumerate(self.plan["elemente"]):
            key=e["id"]
            x,y=e["mitte"]
            angle=e.get("drehung",0)
            art=e["art"]
            if art=="torbau":
                gate="tempel/bausatz/tor_aussen/tor_aussen.obj"
                self.reserved.append(dict(grundriss_id=key,position_m=[x,y,0],zone_m=e["masse"],
                                          vorgesehene_quelle=gate))
            elif art=="rand":
                self.edge(key,x,y,e["masse"],forms)
            elif art=="baum":
                right_key=key.startswith("hain_rot")
                tree=("ahorn","ahorn_b")[i%2] if right_key else forms[i%len(forms)]
                sc=RNG.uniform(.91,1.05)
                narrow=.64
                if key=="urbaum_stamm":
                    tree,sc,narrow="urbaum_riese",1,1
                self.tree(tree,x,y,RNG.randrange(360),sc,key,narrow)
            elif art=="hain":
                for j in range(3):
                    a=i+j*2.39
                    r=.95+j*.17
                    self.tree(forms[(i+j*3)%len(forms)],x+r*math.cos(a),y+r*math.sin(a),
                              RNG.randrange(360),RNG.uniform(.72,.93),key)
                self.add("farn",x,y,turn=i*33,scale=.65,role="insel",anchor=key)
            elif art=="wurzel":
                if "masse" in e:
                    along=max(e["masse"])
                    vertical=e["masse"][1]>e["masse"][0]
                    count=max(1,math.ceil(along/3.6))
                    for j in range(count):
                        t=((j+.5)/count-.5)*along
                        asset="wurzelrand_niedrig" if "sued" in key else "wurzelrand_hoch"
                        self.add(asset,x+(0 if vertical else t),y+(t if vertical else 0),turn=90 if vertical else 0,
                                 scale=(along/count/3.9,.65,.76 if "sued" in key else .96),role="insel",anchor=key)
                else:
                    self.add("wurzelrand_hoch",x,y,turn=(37*i)%360,scale=(.38,.68,.85),role="insel",anchor=key)
                    self.add("wurzelbogen",x,y,turn=(37*i)%360,scale=.46,role="ueberhang",anchor=key)
            elif art=="mauer":
                along=max(e["masse"])
                angle=0 if e["masse"][0]>=e["masse"][1] else 90
                self.add("mauer_zerbrochen_a",x,y,turn=angle,scale=(along/3.93,1,.92),role="insel",anchor=key)
                if key.startswith("pilzruine"):
                    shift=(-1.5,0,1.48)
                    for j,t in enumerate(shift):
                        px,py=(x+t,y-.37) if angle==0 else (x+.36,y+t)
                        self.add("mondpilze",px,py,turn=19+47*j,scale=.55+.18*j,role="insel",anchor=key)
            elif art=="fels":
                self.add("fels",x,y,turn=RNG.randrange(360),scale=RNG.uniform(.74,.97),role="insel",anchor=key)
                if key.startswith("pilzruine"):
                    self.add("mondpilze",x-.24,y-.32,turn=15,scale=.94,role="insel",anchor=key)
            elif art=="statue":
                name="waechter_gefallen" if "koerper" in key else "waechter_kopf"
                self.add(name,x,y,turn=angle,scale=1.28 if "koerper" in key else 1,role="insel",anchor=key)
            else:
                name={"sockel":"feuerschale","laterne":"laternenpfeiler","saeulenstumpf":"saeule_bruch_klein"}[art]
                self.add(name,x,y,turn=angle,scale=.91 if art=="sockel" else 1,role="insel",anchor=key)

    def dress_entrances(self):
        frames={
            "boss_sued_w":("laternenpfeiler",-4,.65), "boss_sued_o":("laternenpfeiler",4,.65),
            "boss_west_s":("stehender_stein",-3.7,.89), "boss_west_n":("stehender_stein",3.7,1.0),
            "boss_ost_s":("saeule_bruch_mittel",-3.7,1.0), "boss_ost_n":("saeule_bruch_klein",3.7,1.0),
            "boss_nord_west_aussen":("wurzelbogen",-3.7,.42), "boss_nord_west_innen":("wurzelbogen",3.7,.43),
            "boss_nord_ost_aussen":("feuerschale",3.9,.78), "boss_nord_ost_innen":("mondblueten",-3.9,1.0),
        }
        for gate in self.plan["tore"]:
            x,y=gate["mitte"]
            prefix={"tor_s":"boss_sued_","tor_w":"boss_west_","tor_o":"boss_ost_",
                    "tor_nw":"boss_nord_west_","tor_no":"boss_nord_ost_"}[gate["id"]]
            for anchor,(part,offset,scale) in frames.items():
                if not anchor.startswith(prefix):
                    continue
                side=gate["richtung"] in ("O","W")
                self.add(part,x+(0 if side else offset),y+(offset if side else 0),
                         turn=90 if side or part=="wurzelbogen" else 0,scale=scale,role="insel",anchor=anchor)
        for i in range(10):
            x=.74*math.sin(1.7*i)
            self.add("plattenreste_"+"abc"[i%3],x,7.8+i*2.85,.012,turn=21*i,
                     scale=.88,role="flachdekor",platz_id="platz_bosslichtung")

    def entrance_closures(self):
        placements=[]
        for gate in self.plan["tore"]:
            key,turn=ENTRANCES[gate["id"]]
            width,depth,height=self.parts[key]["masse_m"]
            assert abs(width-gate["breite"])<.001 and depth<=1.4
            if gate["richtung"]=="S":
                assert height<=1.2
            placements.append(dict(tor_id=gate["id"],teil=key,position_m=[*gate["mitte"],0],
                                   drehung_z_grad=turn,skalierung=[1,1,1]))
        return placements

    def edge(self,key,x,y,dims,forms):
        a=max(dims)
        vertical=dims[1]>dims[0]
        for i in range(math.ceil(a/4.2)):
            t=(i+.5)*4.2-a/2
            px=x+(0 if vertical else t)
            py=y+(t if vertical else 0)
            if key=="rand_nord" and abs(px)<7.2:
                continue
            if abs(px)>self.w/2-.6 or abs(py)>self.h/2-.6:
                continue
            tree=forms[(i*3+len(key))%len(forms)]
            self.tree(tree,px,py,RNG.randrange(360),RNG.uniform(.79,1.0),key)
            self.add("farn_gross",px,py,turn=73*i,scale=.77,role="insel",anchor=key)

    def decor(self):
        spots={q["id"]:q for q in self.plan["plaetze"]}
        floor_deco=("laubhaufen_a","laubhaufen_b","laubhaufen_c","erdfleck","moosfeld_a","moosfeld_b",
                    "plattenreste_a","wurzeldecal_a","krautbueschel","farn_klein","ufergras","pfuetze")
        # Small plants in open areas keep the planned traversable centre usable.
        for name,spot in spots.items():
            x,y=spot["mitte"]
            r=spot["radius"]
            for j in range(18):
                a=math.tau*j/18+.16
                d=r*(.84+RNG.random()*.56)
                px,py=x+math.cos(a)*d,y+math.sin(a)*d
                if abs(px)>self.w/2-.6 or abs(py)>self.h/2-.6:
                    continue
                if "bosslichtung" in name:
                    key=("moosfeld_a","erdfleck","wurzeldecal_b","laubhaufen_b")[j%4]
                    rr=RNG.uniform(.47,.80)
                elif "pilzruine" in name and j%4==0:
                    key,rr="mondpilze",.22
                else:
                    key=floor_deco[(j+len(name))%len(floor_deco)]
                    rr=RNG.uniform(.44,.77)
                max_height=self.parts[key]["masse_m"][2]
                rr=min(rr,.37/max(.001,max_height))
                self.add(key,px,py,.008,turn=RNG.randrange(360),scale=rr,role="flachdekor",platz_id=name)
        for x,y in ((31.15,7.1),(28.7,.50),(28.8,-7.7),(32.4,-20.4),(36.5,-28.3)):
            self.add("trittsteine",x,y,.015,turn=RNG.randrange(65,118),scale=.69,role="flachdekor",
                     wasserpass=True)
            self.add("ufergras",x+.91,y-.52,.03,turn=RNG.randrange(360),scale=.92,role="flachdekor")
        for route in self.plan["wege"]:
            for begin,end in zip(route["punkte"],route["punkte"][1:]):
                dx,dy=end[0]-begin[0],end[1]-begin[1]
                line=math.hypot(dx,dy)
                for j in range(max(1,round(line/2.6))):
                    t=(j+.6)/max(1,round(line/2.6))
                    margin=RNG.uniform(-.45,.45)*route["breite"]
                    x=begin[0]+t*dx-margin*dy/line
                    y=begin[1]+t*dy+margin*dx/line
                    self.add(("plattenreste_a","plattenreste_b","plattenreste_c")[j%3],x,y,.011,
                             turn=RNG.randrange(360),scale=RNG.uniform(.65,1.0),role="flachdekor")
        for i in range(265):
            x=RNG.uniform(-39.8,39.8)
            y=RNG.uniform(-39.8,39.8)
            if -.4<x<.4 and -36<y<30:
                continue
            if -16<x<16 and 7<y<30 and RNG.random()<.77:
                continue
            key=floor_deco[i%len(floor_deco)]
            height=self.parts[key]["masse_m"][2]
            scale=min(RNG.uniform(.55,1.18),.37/max(height,.001))
            self.add(key,x,y,.012,turn=RNG.randrange(360),scale=scale,role="flachdekor")

    def pixel(self,p):
        return (round((p[0]/self.w+.5)*(N-1)),round((.5-p[1]/self.h)*(N-1)))

    def soft_line(self,paths,blur):
        canvas=Image.new("L",(N,N))
        paint=ImageDraw.Draw(canvas)
        for area in paths:
            width=round(area["breite"]/self.w*N)
            coords=[self.pixel(p) for p in area["punkte"]]
            paint.line(coords,fill=255,width=width,joint="curve")
            for x,y in coords:
                r=width/2
                paint.ellipse((x-r,y-r,x+r,y+r),fill=255)
        return canvas.filter(ImageFilter.GaussianBlur(blur)) if blur else canvas

    def maps(self):
        rng=np.random.default_rng(7633)
        rough=[]
        for size in (23,43):
            rough.append(np.asarray(Image.fromarray(rng.integers(10,210,(size,size),dtype=np.uint8))
                .resize((N,N),Image.Resampling.BICUBIC),dtype=float))
        moos,laub=rough
        moos=np.uint8(np.clip((moos-41)*.96,0,180))
        laub=np.uint8(np.clip((laub-83)*.83,0,138))
        autumn=Image.fromarray(laub)
        draw=ImageDraw.Draw(autumn)
        cx,cy=self.pixel((-29.5,30.5));r=round(6.6/self.w*N)
        draw.ellipse((cx-r,cy-r,cx+r,cy+r),fill=214)
        path=self.soft_line(self.plan["wege"]+[{"breite":5.3,"punkte":[[0,6],[0,9],[0,27],[0,34]]}],8)
        Image.merge("RGB",(Image.fromarray(moos),autumn.filter(ImageFilter.GaussianBlur(7)),path)).save(ROOT/"bodenkarte.png")
        area=Image.new("L",(N,N))
        p1=self.pixel((-17.25,31.25));p2=self.pixel((17.25,6.75))
        ImageDraw.Draw(area).rounded_rectangle((*p1,*p2),radius=22,fill=222)
        blank=Image.new("L",(N,N))
        Image.merge("RGB",(area.filter(ImageFilter.GaussianBlur(13)),blank,blank)).save(ROOT/"bodenkarte_2.png")
        self.soft_line(self.plan["wasserflaechen"],0).save(ROOT/"wasserkarte.png")

    def verify(self):
        touched={p["grundriss_id"] for p in self.placed if "grundriss_id" in p}
        assert touched|{p["grundriss_id"] for p in self.reserved}==set(self.anchors)
        assert all(self.anchors[p["grundriss_id"]]["blockiert"] for p in self.placed if p["rolle"] in ("stamm","insel"))
        for p in self.placed:
            height=self.parts[p["teil"]]["masse_m"][2]*p["skalierung"][2]+p["position_m"][2]
            if p["rolle"]=="flachdekor":
                assert height<=.4+1e-4,p
            if "boss_sued" in p.get("grundriss_id",""):
                assert height<=1.2,p
            if p.get("ausblendbar"):
                assert p["rolle"]=="krone"
        assert hashlib.sha256(PLAN.read_bytes()).hexdigest()==self.sha

    def max_triangles(self):
        counts=[]
        for i in range(-39,43,3):
            for j in range(-39,43,3):
                counts.append(sum(self.parts[p["teil"]]["dreiecke"] for p in self.placed
                                  if abs(p["position_m"][0]-i)<13 and abs(p["position_m"][1]-j)<11))
        return max(counts)


def main():
    plan=Forest()
    plan.guide()
    plan.dress_entrances()
    plan.decor()
    plan.verify()
    plan.maps()
    count=plan.max_triangles()
    assert count <= 150000, count
    data=dict(version=1,level="level1",einheit="m",achsen=plan.plan["achsen"],
              grundriss="grundriss/grundriss.json",grundriss_sha256=plan.sha,
              modellbasis="bausatz",sichtbare_dreiecke_fensterprobe_max=count,
              start=plan.plan["start"],bossarena=plan.plan["bossarena"],tore=plan.plan["tore"],
              torverschluesse=plan.entrance_closures(),
              spawnzonen=plan.plan["spawnzonen"],wasser=plan.plan["wasser"],
              bodenkarten=["bodenkarte.png","bodenkarte_2.png"],wasserkarte="wasserkarte.png",
              reservierte_teile=plan.reserved,teile=plan.placed)
    (ROOT/"platzierung.json").write_text(json.dumps(data,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    print("PASS WALD AUSGESTALTUNG",len(plan.placed),"Platzierungen",len(plan.anchors),
          "Grundrissanker,",count,"Dreiecke in der Fensterprobe")


if __name__=="__main__":
    main()
