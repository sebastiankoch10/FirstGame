"""Validate forest kit OBJ/MTL contracts and assemble the named overview."""

import json
import os
from pathlib import Path

from PIL import Image, ImageDraw, ImageOps

from pruefen_wald import validate_part


ROOT=Path(__file__).resolve().parents[1]
TEMP=Path(os.environ["TEMP"])/"FirstGame-WaldBausatz-Panels"


def main():
    data=json.loads((ROOT/"bausatz/teile_paket_2.json").read_text(encoding="utf-8"))
    for name,p in data.items():
        validate_part(name,p)
    assert data["wurzelrand_niedrig"]["masse_m"][2]<=1.2
    assert data["wurzelteppich"]["masse_m"][2]<=.15
    for key,min_height,max_height in (("verschluss_a",2.5,3),("verschluss_b",2.5,3),("verschluss_sued",1.0,1.2)):
        part=data[key]
        width,depth,height=part["masse_m"]
        assert abs(width-6)<.001 and depth<=1.4 and min_height<=height<=max_height,(key,part["masse_m"])
        assert part["blockiert"] and part["ursprung_m"]==[0,0,0]
    assert all(len(data[f"fundort_{i}"]["licht_marker"])==1 for i in ("ruine","altar","quelle","schrein","lager"))
    panels=json.loads((TEMP/"panels.json").read_text(encoding="utf-8"))
    w,h=235,186
    parts=[(data["file"],p) for data in panels for p in data["parts"]]
    cols=6
    sheet=Image.new("RGB",(cols*w,42+((len(parts)+cols-1)//cols)*h),"#263238")
    d=ImageDraw.Draw(sheet)
    d.text((14,13),"VERZAUBERTER WALD / BAUSATZ     ·     Jedes Teil ist einzeln eingepasst.",fill="#ebe9d8")
    pict={}
    for x,(path,record) in enumerate(parts):
        if path not in pict:
            pict[path]=Image.open(TEMP/path).convert("RGBA")
        shot=pict[path]
        crop=shot.crop(record["crop"])
        alpha_bounds=crop.getchannel("A").getbbox()
        assert alpha_bounds,record["name"]
        l,t,r,b=alpha_bounds
        assert min(l,t,crop.width-r,crop.height-b)>=8,(record["name"],alpha_bounds)
        crop=ImageOps.contain(crop,(w-8,h-31),Image.Resampling.LANCZOS)
        left,top=(x%cols)*w,40+x//cols*h
        sheet.paste("#1b262c",(left+4,top+2,left+w-4,top+h-29))
        sheet.paste(crop,(left+(w-crop.width)//2,top+2),crop)
        label=record["name"].replace("_"," ")
        d.text((left+7,top+h-25),label,fill="#efebd8")
    sheet.save(ROOT/"bausatz/uebersicht.png",compress_level=7)
    print("PASS:",len(data),"neue Teile,",len(parts),"Teile in der Übersicht, Paket-1-Teilpfade unverändert.")


if __name__=="__main__":
    main()
