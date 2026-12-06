"""Combine the terrain masks for the Blender preview only."""

import json
import os
from pathlib import Path

import numpy as np
from PIL import Image


ROOT=Path(__file__).resolve().parents[1]
TEMP=Path(os.environ["TEMP"])/"FirstGame-WaldBausatz-Panels"
SIZE=2048


def main():
    TEMP.mkdir(exist_ok=True)
    plan=json.loads((ROOT/"grundriss/grundriss.json").read_text(encoding="utf-8-sig"))
    ys,xs=np.mgrid[0:SIZE,0:SIZE]
    px=np.int32(xs/SIZE*plan["groesse"][0]*128)%1024
    py=np.int32(ys/SIZE*plan["groesse"][1]*128)%1024
    def tile(name):
        path=ROOT/"materialien"/name/(name+"_farbe.png")
        return np.asarray(Image.open(path).convert("RGB"))[py,px].astype(np.float32)
    def read(name):
        return np.asarray(Image.open(ROOT/name).resize((SIZE,SIZE),Image.Resampling.BILINEAR),dtype=np.float32)/255
    first=read("bodenkarte.png")
    second=read("bodenkarte_2.png")
    base=tile("waldboden_erde")
    for material,alpha in (("waldboden_moos",first[...,0]),("waldboden_laub",first[...,1]),
                           ("bosslichtung_boden",second[...,0]),("weg_platten",first[...,2])):
        a=alpha[...,None]
        base=base*(1-a)+tile(material)*a
    Image.fromarray(np.uint8(base)).save(TEMP/"platzierung_albedo.png",compress_level=7)


if __name__=="__main__":
    main()
