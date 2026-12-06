"""Combine the upper temple's terrain masks for the Blender preview."""

import json
import os
from pathlib import Path

import numpy as np
from PIL import Image


ROOT=Path(__file__).resolve().parents[1]
TEMP=Path(os.environ["TEMP"])/"FirstGame-TempelBausatz-Panels"


def build():
    TEMP.mkdir(exist_ok=True)
    plan=json.loads((ROOT/"grundriss/grundriss.json").read_text(encoding="utf-8-sig"))
    size=3072
    y,x=np.ogrid[:size,:size]
    width,depth=plan["groesse"]
    u=(x*width*128/size).astype(np.int32)%1024
    v=(y*depth*128/size).astype(np.int32)%1024

    def tile(root,key):
        img=np.asarray(Image.open(root/"materialien"/key/f"{key}_farbe.png").convert("RGB"))
        return img[v,u].astype(np.float32)

    mask=Image.open(ROOT/"bodenkarte.png").resize((size,size),Image.Resampling.BILINEAR)
    floor=tile(ROOT,"hofpflaster")
    for channel,folder,key in (("R",ROOT,"hallenfliesen"),("G",ROOT,"nassstein"),
                               ("B",ROOT.parent/"level1","waldboden_erde")):
        a=np.asarray(mask.getchannel(channel),dtype=np.float32)[...,None]/255
        floor+=(tile(folder,key)-floor)*a
    Image.fromarray(np.uint8(floor)).save(TEMP/"tempel_albedo.png",compress_level=4)


if __name__=="__main__":
    build()
