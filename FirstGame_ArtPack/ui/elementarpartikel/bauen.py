"""Two independently drawn sizes of the neutral elemental currency icon."""

import json
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw


ROOT=Path(__file__).parent


def small():
    im=Image.new("RGBA",(16,16))
    d=ImageDraw.Draw(im)
    d.polygon([(6,1),(10,1),(13,3),(15,6),(15,10),(12,13),(10,15),(6,15),(3,13),(1,10),(1,6),(3,3)],fill="#191c2b")
    d.polygon([(6,2),(10,2),(13,5),(14,7),(14,10),(12,12),(9,14),(6,14),(2,10),(2,6)],fill="#465672")
    d.polygon([(6,3),(10,3),(12,5),(10,7),(8,6),(4,8),(3,6)],fill="#9fb6bf")
    d.polygon([(4,8),(8,6),(12,5),(13,8),(11,11),(8,12),(4,11)],fill="#789496")
    d.polygon([(8,6),(10,7),(9,10),(7,10),(6,8)],fill="#c5dbd2")
    d.line([(5,4),(7,3),(9,3)],fill="#edf5cf")
    d.polygon([(5,8),(7,8),(6,10),(5,11),(3,10)],fill="#617eb1")
    d.line([(11,9),(12,8),(12,10),(11,12),(8,13)],fill="#343e54")
    d.point((7,7),fill="#f8fbdf")
    d.point((10,10),fill="#726f9c")
    return im


def large():
    im=Image.new("RGBA",(28,28))
    d=ImageDraw.Draw(im)
    d.polygon([(10,1),(17,1),(22,4),(26,9),(27,14),(25,20),(21,24),(16,27),
               (11,27),(5,24),(2,20),(1,15),(1,10),(4,5)],fill="#191c2b")
    d.polygon([(10,3),(17,3),(22,6),(25,11),(25,16),(22,22),(17,25),(11,25),(6,22),(3,18),(3,10),(6,6)],fill="#465672")
    d.polygon([(10,4),(16,4),(21,7),(20,9),(15,10),(13,13),(8,13),(5,16),(4,11),(7,7)],fill="#9fb6bf")
    d.polygon([(15,10),(19,9),(23,11),(23,15),(21,19),(18,20),(14,20),(11,17),(13,13)],fill="#789496")
    d.polygon([(8,13),(13,13),(12,16),(11,18),(9,21),(5,19),(5,16)],fill="#617eb1")
    d.polygon([(12,17),(15,17),(18,20),(18,23),(15,24),(12,23),(9,21)],fill="#726f9c")
    d.polygon([(13,10),(16,11),(18,13),(16,17),(13,17),(11,15)],fill="#c5dbd2")
    d.polygon([(13,11),(16,11),(14,14),(12,14)],fill="#edf5cf")
    d.line([(20,10),(22,12),(22,16),(20,18)],fill="#69798f")
    d.line([(6,10),(8,7),(11,5),(15,5)],fill="#edf5cf")
    d.line([(6,22),(10,24),(14,25),(18,24),(21,22),(23,19),(25,15)],fill="#343e54")
    d.line([(11,5),(13,4),(15,4)],fill="#f8fbdf")
    d.point((13,12),fill="#f8fbdf")
    return im


def main():
    contact=Image.new("RGBA",(336,126),"#27313e")
    for size,art,y in [(16,small(),6),(28,large(),56)]:
        strip=Image.new("RGBA",(size*6,size))
        glints=((5,4),(6,3),(7,3),(8,3),(10,4),(10,5)) if size==16 else (
            (7,8),(9,6),(11,5),(13,5),(16,5),(17,6))
        for i,point in enumerate(glints):
            tile=art.copy()
            ImageDraw.Draw(tile).point(point,fill="#f8fbdf")
            assert tile.getbbox()==art.getbbox()
            strip.paste(tile,(size*i,0))
            enlarged=tile.resize((size*2,size*2),Image.Resampling.NEAREST)
            contact.alpha_composite(enlarged,(56*i+(56-size*2)//2,y))
        a=np.array(strip)
        assert set(np.unique(a[...,3]))=={0,255} and not np.any(a[a[...,3]==0])
        art.save(ROOT/f"elementarpartikel_{size}.png")
        strip.save(ROOT/f"elementarpartikel_{size}_schleife.png")
    contact.save(ROOT/"kontakt.png")
    meta=dict(formate_px=[16,28],spalten=6,zeilen=1,zeit="ruhige Vorschleife",groessen_einzeln_gezeichnet=True)
    (ROOT/"lieferung.json").write_text(json.dumps(meta,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    print("PASS: unabhängig gezeichnete 16er- und 28er-Symbole, harte RGBA-Transparenz, je sechs Phasen.")


if __name__=="__main__":
    main()
