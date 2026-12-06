"""Check every new temple export, moving part and framed contact view."""

import json
import os
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageOps


ROOT=Path(__file__).resolve().parents[1]
TEMP=Path(os.environ["TEMP"])/"FirstGame-TempelBausatz-Panels"


def validate_obj(key,info):
    folder=ROOT/"bausatz"/key
    lines=(folder/f"{key}.obj").read_text(encoding="utf-8").splitlines()
    xyz=np.array([list(map(float,row.split()[1:])) for row in lines if row.startswith("v ")])
    normals=np.array([list(map(float,row.split()[1:])) for row in lines if row.startswith("vn ")])
    tex=np.array([list(map(float,row.split()[1:])) for row in lines if row.startswith("vt ")])
    faces=np.array([[list(map(int,corner.split("/"))) for corner in row.split()[1:]] for row in lines if row.startswith("f ")])
    assert faces.shape==(info["dreiecke"],3,3),key
    maximum=8000 if key in ("tor_aussen","abstieg") else 3000
    assert 50<=len(faces)<=maximum and np.isfinite(xyz).all() and np.isfinite(tex).all(),key
    assert np.isfinite(normals).all() and np.allclose(np.linalg.norm(normals,axis=1),1,atol=.002),key
    assert np.all(faces>0) and np.all(faces.max(axis=(0,1))<=[len(xyz),len(tex),len(normals)]),key
    bounds=xyz[:,:3]
    assert abs(bounds[:,2].min())<1.e-5 and np.allclose(np.ptp(bounds,axis=0),info["masse_m"],atol=.0002),key
    assert np.allclose(bounds[:,:2].max(axis=0)+bounds[:,:2].min(axis=0),0,atol=.0002),key
    maps=[row.split(" ",1) for row in (folder/f"{key}.mtl").read_text(encoding="utf-8").splitlines() if row.startswith("map_")]
    assert all((folder/path).is_file() for _,path in maps) and all((ROOT/path).is_file() for path in info["texturen"]),key
    if key in ("abstieg","glimmbecken","fundort_quelle"):
        assert any(tag=="map_Ke" and path.endswith("_leuchten.png") for tag,path in maps),key
    if key in ("banner","wein"):
        weights=xyz[:,3]
        assert weights.max()>.95 and weights.min()==0 and weights[bounds[:,2]>bounds[:,2].max()-.065].max()<.10,key
        assert info["schwingt"],key
    if key=="wein":
        assert any(tag=="map_d" for tag,_ in maps),key
    if key.startswith("fundort_"):
        assert max(info["masse_m"][:2])<=4 and len(info["licht_marker"])==1,key
        assert not np.any((np.abs(bounds[:,0])<.46)&(np.abs(bounds[:,1])<.41)&(bounds[:,2]>.37)),key


def contact_sheet():
    panels=json.loads((TEMP/"panels.json").read_text(encoding="utf-8"))
    records=[(p["file"],t) for p in panels for t in p["parts"]]
    expected={p.stem for p in (ROOT/"bausatz").glob("*/*.json")}
    assert {t["name"] for _,t in records}==expected
    width,height=235,186
    cols=6
    sheet=Image.new("RGB",(width*cols,42+((len(records)+cols-1)//cols)*height),"#211f24")
    d=ImageDraw.Draw(sheet)
    d.text((14,13),"TEMPEL / BAUSATZ     ·     Jedes Teil ist einzeln eingepasst.",fill="#ede3d2")
    sources={}
    for i,(path,record) in enumerate(records):
        if path not in sources:
            sources[path]=Image.open(TEMP/path).convert("RGBA")
        crop=sources[path].crop(record["crop"])
        a=crop.getchannel("A").getbbox()
        assert a,record["name"]
        assert min(a[0],a[1],crop.width-a[2],crop.height-a[3])>=8,(record["name"],a)
        crop=ImageOps.contain(crop,(width-8,height-31),Image.Resampling.LANCZOS)
        x,y=i%cols*width,40+i//cols*height
        sheet.paste("#221e22",(x+4,y+2,x+width-4,y+height-29))
        sheet.paste(crop,(x+(width-crop.width)//2,y+2),crop)
        d.text((x+7,y+height-25),record["name"].replace("_"," "),fill="#efe4d5")
    sheet.save(ROOT/"bausatz/uebersicht.png",compress_level=7)
    return len(records)


def main():
    parts=json.loads((ROOT/"bausatz/teile_paket_2.json").read_text(encoding="utf-8"))
    for key,info in parts.items():
        validate_obj(key,info)
    for key,max_height in (("verschluss_a",3.35),("verschluss_b",3.4),("verschluss_sued",1.2)):
        w,d,h=parts[key]["masse_m"]
        assert abs(w-6)<.0002 and d<=.8 and h<=max_height,(key,parts[key]["masse_m"])
    assert abs(parts["tor_aussen"]["masse_m"][0]-12)<.001 and parts["tor_aussen"]["masse_m"][1]<=7.7
    assert parts["abstieg"]["masse_m"][0]<=14 and parts["abstieg"]["masse_m"][1]<=7.4
    assert parts["abstieg"]["einbau_z_m"]==-3.48
    assert len(parts["tor_aussen"]["fluegel"])==2 and all(t["teil"] in parts for t in parts["tor_aussen"]["fluegel"])
    for key in ("hallenfliesen","nassstein"):
        tile=np.array(Image.open(ROOT/f"materialien/{key}/{key}_farbe.png"))
        assert tile.shape==(1024,1024,3) and np.array_equal(tile[0],tile[-1]) and np.array_equal(tile[:,0],tile[:,-1])
    alpha=Image.open(ROOT/"materialien/wein_blatt/wein_blatt_farbe.png").getchannel("A")
    assert set(np.unique(np.asarray(alpha)))=={0,255}
    for key in ("aussentor_vorschau","abstieg_vorschau"):
        with Image.open(ROOT/f"bausatz/{key}.png") as im:
            assert im.size==(1440,810)
    print("PASS TEMPEL EXPORT",len(parts),"Neuteile",contact_sheet(),"Ansichten auf dem Kontaktbogen")


if __name__=="__main__":
    main()
