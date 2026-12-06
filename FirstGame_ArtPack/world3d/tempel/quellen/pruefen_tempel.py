#!/usr/bin/env python3
"""Verify the offline courtyard exports without touching game resources."""

import importlib.util
import json
from pathlib import Path

import numpy as np
from PIL import Image


ROOT=Path(__file__).resolve().parents[1]
path=ROOT.parent/"level1/quellen/pruefen_wald.py"
spec=importlib.util.spec_from_file_location("wald_pruefung",path)
check=importlib.util.module_from_spec(spec)
spec.loader.exec_module(check)
check.ROOT=ROOT


def main():
    info=json.loads((ROOT/"stilprobe/pruefung.json").read_text(encoding="utf-8"))
    assert info["kamera"]==dict(fov_vertikal_grad=28,neigung_grad=52,abstand_m=22.6)
    assert info["figurenmass_m"]==1.67 and info["dreiecke"]<=150000
    for name,p in info["teile"].items():
        check.validate_part(name,p)
    assert info["teile"]["wurzelbruch"]["masse_m"][2]<=.15
    assert info["teile"]["hofprobe"]["masse_m"][2]==0
    fires=[p for p in info["platzierungen"] if p["teil"]=="level1/feuerschale"]
    assert len(fires)==2
    for item in info["platzierungen"]:
        part=item["teil"]
        if "/" in part:
            world,name=part.split("/")
            assert (ROOT.parent/world/"bausatz"/name/(name+".obj")).is_file(),part
    a=np.asarray(Image.open(ROOT/"materialien/hofpflaster/hofpflaster_farbe.png"))
    assert a.shape==(1024,1024,3) and np.array_equal(a[:,0],a[:,-1]) and np.array_equal(a[0],a[-1])
    assert (ROOT/"quellen/stilprobe.blend").stat().st_size>10000
    im=Image.open(ROOT/"stilprobe/vorschau_1.png")
    assert im.size==tuple(info["format"]) and im.width*9==16*im.height
    print("PASS:",len(info["teile"]),"Teil-Exporte,",info["dreiecke"],"Dreiecke, Kamera, Texturen und verknüpfte Waldteile.")


if __name__=="__main__":
    main()
