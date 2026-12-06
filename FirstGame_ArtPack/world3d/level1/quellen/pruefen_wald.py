#!/usr/bin/env python3
"""Verify the offline kit and make the side-by-side style review."""

import json
from pathlib import Path

import numpy as np
from PIL import Image


ROOT = Path(__file__).resolve().parents[1]
SAMPLE = ROOT / "stilprobe"


def validate_part(name, part):
    p = ROOT / "bausatz" / name
    obj = (p / (name + ".obj")).read_text(encoding="utf-8").splitlines()
    mtl = (p / (name + ".mtl")).read_text(encoding="utf-8").splitlines()
    v = [list(map(float,x.split()[1:])) for x in obj if x.startswith("v ")]
    f = [x.split()[1:] for x in obj if x.startswith("f ")]
    coords = np.array([x[:3] for x in v])
    assert 50 <= len(f) <= 3000 and len(f) == part["dreiecke"], name
    assert abs(coords[:,2].min()) < 2e-5, name
    assert np.allclose(np.ptp(coords,axis=0),part["masse_m"],atol=2e-4), name
    assert all(len(tri)==3 and all(len(idx.split("/"))==3 and "//" not in idx for idx in tri) for tri in f), name
    assert any(line.startswith("vn ") for line in obj) and any(line.startswith("vt ") for line in obj), name
    assert all((ROOT / x).is_file() for x in part["texturen"]), name
    for line in mtl:
        if line.startswith(("map_Kd ","map_Ke ","map_d ")):
            assert (p/line.split(" ",1)[1]).exists(), (name,line)
    if any(n.endswith("_blatt") for n in part["materialien"]):
        assert any(line.startswith("map_d ") for line in mtl), name
    if part["schwingt"]:
        weights = [x[3] for x in v]
        assert min(weights) == 0 and max(weights) > .85, name
        assert all(coords[i,2] > .1 or weight == 0 for i,weight in enumerate(weights)), name


def main():
    info = json.loads((SAMPLE/"pruefung.json").read_text(encoding="utf-8"))
    assert info["kamera"]["fov_vertikal_grad"]==28
    assert info["kamera"]["neigung_grad"]==52 and info["kamera"]["abstand_m"]==22.6
    assert info["figurenmass_m"]==1.67
    assert info["teile"]["mondpilze"]["licht_marker"][0]["art"] == "licht_pflanze"
    assert info["dreiecke_pro_ansicht"][1] < info["dreiecke_pro_ansicht"][0] <= 150000
    assert (ROOT/"quellen/stilprobe.blend").stat().st_size>10000
    for name,p in info["teile"].items():
        validate_part(name,p)
    for name in ("waldboden_erde","waldboden_moos","waldboden_laub","weg_platten"):
        a = np.array(Image.open(ROOT/f"materialien/{name}/{name}_farbe.png"))
        assert a.shape==(1024,1024,3) and np.array_equal(a[:,0],a[:,-1]) and np.array_equal(a[0],a[-1]), name
    for x in (ROOT/"materialien").glob("*_blatt/*.png"):
        a = np.array(Image.open(x))
        assert set(np.unique(a[...,3]))=={0,255}, x
    a,b=(Image.open(SAMPLE/f"vorschau_{i}.png").convert("RGB") for i in (1,2))
    assert a.size==b.size==tuple(info["format"]) and a.width*9==a.height*16
    change = np.abs(np.asarray(a,dtype=np.int16) - np.asarray(b,dtype=np.int16)).max(axis=2)
    assert .004 < np.mean(change > 5) < .42
    print("PASS:",len(info["teile"]),"Teil-Exporte,",info["dreiecke_pro_ansicht"],"Dreiecke, Kamerapaar und Bodenkacheln.")


if __name__=="__main__":
    main()
