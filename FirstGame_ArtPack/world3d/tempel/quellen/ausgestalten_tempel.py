"""Dress the authored upper temple blockout and export its world-space masks."""

import hashlib
import json
import math
from pathlib import Path
from random import Random

ROOT=Path(__file__).resolve().parents[1]
PLAN=ROOT/"grundriss/grundriss.json"
ENTRANCES={
    "tor_s":("hallentor_rahmen","verschluss_sued",0),
    "tor_w":("hallentor_west","verschluss_b",90),
    "tor_o":("hallentor_rahmen","verschluss_a",-90),
    "tor_nw":("hallentor_nordwest","verschluss_a",180),
    "tor_no":("hallentor_nordost","verschluss_b",180),
}
COLONNADES={"saeulengang_w_3":"saeulengang_w_4","saeulengang_o_3":"saeulengang_o_4"}
SIZE=1024


def read(path):
    return json.loads(path.read_text(encoding="utf-8-sig"))


def part_folder(key):
    if "/" in key:
        world,name=key.split("/",1)
        return ROOT.parent/world/"bausatz"/name
    return ROOT/"bausatz"/key


class Scene:
    def __init__(self):
        self.plan=read(PLAN)
        self.width,self.depth=self.plan["groesse"]
        self.sha=hashlib.sha256(PLAN.read_bytes()).hexdigest()
        self.anchors={e["id"]:e for e in self.plan["elemente"]}
        self.parts={}
        self.placed=[]
        self.closures=[]
        self.rng=Random(621630)

    def info(self,key):
        if key not in self.parts:
            folder=part_folder(key)
            self.parts[key]=read(folder/(folder.name+".json"))
        return self.parts[key]

    def add(self,key,x,y,z=0,turn=0,scale=1,role="dekor",anchor=None,**extra):
        self.info(key)
        if not isinstance(scale,(tuple,list)):
            scale=(scale,)*3
        record=dict(teil=key,position_m=[round(v,5) for v in (x,y,z)],drehung_z_grad=round(turn,3),
                    skalierung=[round(s,6) for s in scale],rolle=role)
        if anchor:
            record["grundriss_id"]=anchor
        self.placed.append(record|extra)

    def block_line(self,e):
        key=e["id"]
        x,y=e["mitte"]
        w,d=e["masse"]
        vertical=w<d
        length=max(w,d)
        depth=min(w,d)
        low=e.get("niedrig",False)
        if e["art"]=="rand":
            model="bruestung" if low else "aussenmauer"
        elif low:
            model="bruestung"
        elif key.startswith(("garten","bannerhalle")):
            model="hofmauer_bruch"
        elif key=="nordost_wand":
            model="nischenwand"
        elif "nord" in key and "boss" in key:
            model="fenstermauer"
        else:
            model="hofmauer"
        intervals=[(-length/2,length/2)]
        if key=="rand_sued":
            intervals=[(-length/2,-6.02),(6.02,length/2)]
        model_w,model_d,model_h=self.info(model)["masse_m"]
        for start,end in intervals:
            count=max(1,round((end-start)/model_w))
            step=(end-start)/count
            for i in range(count):
                t=start+(i+.5)*step
                px,py=(x,y+t) if vertical else (x+t,y)
                self.add(model,px,py,turn=90 if vertical else 0,
                         scale=(step/model_w,depth/model_d*.89,min(e["hoehe"],1.2 if low else 6)/model_h),
                         role="occluder" if not low else "insel",anchor=key)

    def build_anchors(self):
        for e in self.plan["elemente"]:
            key=e["id"];x,y=e["mitte"];art=e["art"]
            if art in ("rand","bruestung","mauer"):
                self.block_line(e)
            elif art=="abstieg":
                self.add("abstieg",x,y,z=self.info("abstieg")["einbau_z_m"],role="kulisse",anchor=key)
                self.add("abstieg_siegel",x,y-3.57,role="beweglich",anchor=key,zustand="geschlossen")
            elif art=="baum":
                self.add("level1/ahorn_b_stamm",x,y,turn=16,scale=.82,role="stamm",anchor=key,baum_id=key)
                self.add("level1/ahorn_b_krone",x,y,2.58*.82,turn=16,scale=.82,role="krone",anchor=key,
                         baum_id=key,ausblendbar=True)
            elif key in COLONNADES:
                target=COLONNADES[key];end=self.anchors[target]["mitte"][1]
                self.add("saeulengang",x,(y+end)/2,turn=90,scale=(abs(y-end)/5.44,.67,.78),role="ueberhang",
                         anchor=key,grundriss_ids=[key,target])
            elif key in COLONNADES.values():
                continue
            else:
                model={"saeule":"saeule_ganz","saeulenstumpf":"saeule_bruch","statue":"torwaechter",
                       "sockel":"feuerschale_gross","wurzel":"wurzelbruch"}[art]
                if key.startswith("nordost_insel"):
                    model="glimmbecken" if key.endswith(("1","3")) else "statue_bruch"
                if key=="becken_figur":
                    model="torwaechter"
                if "becken_stumpf" in key:
                    model="saeule_vordergrund"
                mw,md,mh=self.info(model)["masse_m"]
                s=min(1.,e["radius"]*2/max(mw,md))
                z=min(e["hoehe"]/mh,1.20 if art!="wurzel" else 1.)
                self.add(model,x,y,turn=0,scale=(s,s,z),role="insel",anchor=key)

    def gates_and_landmarks(self):
        for gate in self.plan["tore"]:
            key=gate["id"];x,y=gate["mitte"]
            frame,closure,turn=ENTRANCES[key]
            self.add(frame,x,y,turn=turn,role="ueberhang",tor_id=key)
            self.closures.append(dict(tor_id=key,teil=closure,position_m=[x,y,0],
                                      drehung_z_grad=turn,skalierung=[1,1,1]))
        # A bare/open inside of the outer gate frames the arrival at the south edge.
        self.add("tor_aussen",0,-40.833,role="ueberhang",anchor="rand_sued")
        for x in (-24.0,0.0,24.0):
            self.add("hoftor",x,-24,scale=(1.6,.72,.69),role="ueberhang")
        self.add("bodensiegel",0,-7.5,.008,scale=(1.34,1.34,1),role="flachdekor")
        self.add("wurzelbruch",-2.95,-5.58,.015,turn=36,scale=.77,role="flachdekor")
        self.add("wurzelbruch",-29.7,-8.77,.013,turn=-38,scale=1.38,role="flachdekor")
        for side in (-1,1):
            for y in (-10.9,-6.8,-3.8):
                self.add("kerzengruppe",side*6.9,y,.008,turn=side*37,scale=.86,role="flachdekor")
                self.add("decal_russ",side*6.9,y,.006,turn=83,scale=.77,role="flachdekor")
        for x,y,turn in ((-.82,28.2,68),(.64,30,109),(-.38,31.0,126)):
            self.add("decal_rinne",x,y,.014,turn=turn,scale=.47,role="flachdekor")
        for x in (24.5,33.5):
            for j in range(10):
                self.add("wasserrinne",x,-17.05+1.9*j,.008,scale=(.74,.94,.62),role="flachdekor")
        for x in (23.3,34.65):
            for y in (-13.6,-7.6,-2.5):
                self.add("kerzengruppe",x,y,.011,turn=65,scale=.92,role="flachdekor")
        for x in (25.1,28.36,31.65):
            self.add("decal_rinne",x,-18.5,.010,turn=4,scale=.67,role="flachdekor")
        for x,y,turn in ((-25.75,28.75,90),(-25.78,31.45,90),(-32.8,27.75,0),(-29.5,28.0,0)):
            anchor="bannerhalle_wand" if turn else ("bannerhalle_saeule_1" if x<-31 else "bannerhalle_saeule_2")
            self.add("banner",x,y,1.34,turn,scale=.87,role="wanddekor",anchor=anchor)
        self.add("fackelhalter",-25.70,30.05,1.90,turn=90,role="wanddekor",anchor="bannerhalle_wand")
        for j in range(17):
            column=j%3
            x=(-36.6,-26.5,-35.4+((j//3)*1.76))[column]
            y=27.8 if column==2 else 15.0+j//3*2.2
            self.add("kerzenfeld",x,y,.011,turn=(37*j)%360,scale=.75,role="flachdekor")
            self.add("decal_russ",x+.25,y-.23,.007,turn=j*30,scale=.71,role="flachdekor")
        for x,y,z,turn,anchor in ((-30,-1.58,.37,0,"garten_wand_nord"),(-29,-1.56,0,0,"garten_wand_nord"),
                                   (25.59,29.3,.24,-90,"nordost_wand"),(25.57,31.3,.31,-90,"nordost_wand"),
                                   (-18.52,25.9,.45,90,"boss_west_n"),(18.53,26.8,.34,-90,"boss_ost_n")):
            self.add("wein",x,y,z,turn=turn,scale=.86,role="wanddekor",anchor=anchor)
        for x,y,angle in ((32.3,28.0,72),(34,29.6,24),(33.5,21.3,164),(28.7,14.4,87),(34.9,13.4,212)):
            self.add("decal_rinne",x,y,.014,turn=angle,scale=.74,role="flachdekor")
        for x,y,turn in ((-32,-12.1,12),(-27.2,-4,-27),(-33.8,-8,56),(-26.1,-13.1,-48)):
            self.add("level1/laubhaufen_a",x,y,.012,turn=turn,scale=.84,role="flachdekor")

    def scatter(self):
        names=("decal_riss","decal_moos","decal_laub","decal_wurzeln","truemmer","decal_russ", "level1/laubhaufen_b")
        for i in range(184):
            x=self.rng.uniform(-38.3,38.3)
            y=self.rng.uniform(-38.3,38.3)
            if abs(x)<4 and -33<y<9 or (-16<x<16 and 9<y<30) or (22<x<35 and -19<y<2):
                continue
            if abs(x)<4 and y>31.5:
                continue
            key=names[i%len(names)];scale=self.rng.uniform(.49,.9)
            self.add(key,x,y,.012,turn=self.rng.randrange(360),scale=scale,role="flachdekor")

    def pixel(self,point):
        x,y=point
        return (round((x/self.width+.5)*(SIZE-1)),round((.5-y/self.depth)*(SIZE-1)))

    def rect(self,bounds):
        x0,y0,x1,y1=bounds
        return (*self.pixel((x0,y1)),*self.pixel((x1,y0)))

    def maps(self):
        from PIL import Image, ImageDraw, ImageFilter

        hall,wet,garden=(Image.new("L",(SIZE,SIZE)) for _ in range(3))
        d=ImageDraw.Draw(hall)
        for bounds,alpha in (([-18.4,7.8,18.4,39],233),([-37.6,14.8,-24.4,32.8],192),([-15,-19,15,7.9],108)):
            d.rounded_rectangle(self.rect(bounds),20,fill=alpha)
        d=ImageDraw.Draw(wet)
        d.rounded_rectangle(self.rect([23,-19.2,35.8,2.9]),24,fill=149)
        d.rounded_rectangle(self.rect([24,12.4,38.4,34.8]),28,fill=215)
        d.rounded_rectangle(self.rect([-8.5,27.8,8.5,40.5]),23,fill=225)
        d=ImageDraw.Draw(garden)
        d.ellipse(self.rect([-37.7,-17.4,-23.2,-.7]),fill=192)
        d.ellipse(self.rect([-34.2,-32.2,-19.3,-25.5]),fill=71)
        Image.merge("RGB",(hall.filter(ImageFilter.GaussianBlur(14)),wet.filter(ImageFilter.GaussianBlur(18)),
                            garden.filter(ImageFilter.GaussianBlur(18)))).save(ROOT/"bodenkarte.png")
        water=Image.new("L",(SIZE,SIZE));d=ImageDraw.Draw(water)
        for shape in self.plan["wasserflaechen"]:
            d.rectangle(self.rect(shape["rechteck"]),fill=255)
        water.save(ROOT/"wasserkarte.png")

    def verify(self):
        covered=set()
        for part in self.placed:
            anchor=part.get("grundriss_id")
            if anchor:
                covered.add(anchor)
            covered.update(part.get("grundriss_ids",[]))
            meta=self.info(part["teil"])
            x,y,z=part["position_m"]
            assert abs(x)<=self.width/2 and abs(y)<=self.depth/2,part
            height=meta["masse_m"][2]*part["skalierung"][2]+z
            if part["rolle"]=="flachdekor":
                assert height<=.42,part
            if anchor and (anchor.startswith("boss_sued_") or anchor.startswith("vorhof_bruestung")):
                assert height<=1.2+1e-4,part
            if meta["blockiert"] and part["rolle"]!="flachdekor":
                assert anchor and self.anchors[anchor]["blockiert"],part
            folder=part_folder(part["teil"])
            assert (folder/(folder.name+".obj")).exists(),part
        assert covered==set(self.anchors),(set(self.anchors)-covered,covered)
        for gate,closure in zip(self.plan["tore"],self.closures):
            assert gate["id"]==closure["tor_id"] and gate["mitte"]==closure["position_m"][:2]
            assert self.info(ENTRANCES[gate["id"]][0])["lichte_breite_m"]==gate["breite"]
            w,d,h=self.info(closure["teil"])["masse_m"]
            assert abs(w-gate["breite"])<.001 and d<=.8
            if gate["richtung"]=="S":
                assert h<=1.2
        assert hashlib.sha256(PLAN.read_bytes()).hexdigest()==self.sha

    def save(self):
        self.maps()
        poses=[(p["position_m"],self.info(p["teil"])["dreiecke"]) for p in self.placed]
        max_tri=max(sum(n for (px,py,_),n in poses if abs(px-x)<14 and abs(py-y)<12)
                    for x in range(-39,40,3) for y in range(-39,40,3))
        assert max_tri<=150000,max_tri
        down=self.anchors["boss_schaustueck"]["mitte"]
        x,y=down
        lo_x,lo_y,hi_x,hi_y=self.info("abstieg")["boden_oeffnung_m"]
        hole=[x+lo_x,y+lo_y,x+hi_x,y+hi_y]
        plan=self.plan
        data=dict(version=1,level="tempel",einheit="m",achsen=plan["achsen"],grundriss="grundriss/grundriss.json",
                  grundriss_sha256=self.sha,modellbasis="bausatz",sichtbare_dreiecke_fensterprobe_max=max_tri,
                  start=plan["start"],bossarena=plan["bossarena"],tore=plan["tore"],torverschluesse=self.closures,
                  spawnzonen=plan["spawnzonen"],wasser=plan["wasser"],bodenkarten=["bodenkarte.png"],
                  wasserkarte="wasserkarte.png",bodenoeffnungen=[dict(rechteck=hole,grundriss_id="boss_schaustueck")],
                  abstieg=dict(siegel="abstieg_siegel",schwelle_m=[x,y-3.57,0],
                               wasser_rechteck_m=[-3.50,y+2.55,3.50,y+3.45],wasser_z_m=-3.11),
                  fundort_teile={k:"fundort_"+k for k in ("ruine","altar","quelle","schrein","lager")},teile=self.placed)
        (ROOT/"platzierung.json").write_text(json.dumps(data,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
        print("PASS TEMPEL AUSGESTALTUNG",len(self.placed),"Plätze",len(self.anchors),"Grundrissanker",max_tri,"Dreiecke",flush=True)


if __name__=="__main__":
    scene=Scene()
    scene.build_anchors()
    scene.gates_and_landmarks()
    scene.scatter()
    scene.verify()
    scene.save()
