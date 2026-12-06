"""Prepare forest materials from the current FirstGame art, without baking scene light."""

from pathlib import Path
from random import Random

import numpy as np
from PIL import Image, ImageDraw

LEVEL = Path(__file__).resolve().parents[1]
PACK = LEVEL.parents[1]
OLD = PACK / "environment" / "master_world" / "frames"
MAT = LEVEL / "materialien"


def save(name, image, variant="farbe"):
    folder = MAT / name
    folder.mkdir(exist_ok=True, parents=True)
    image.save(folder / f"{name}_{variant}.png", compress_level=7)


def native(name):
    return Image.open(OLD / (name + ".png")).convert("RGBA")


def seamless(array):
    a = array.astype(np.float32).copy()
    rim = 30
    for axis in (0, 1):
        x = np.moveaxis(a, axis, 0)
        edge = (x[0] + x[-1]) * .5
        for i in range(rim):
            t = (1 - i / rim)**2
            x[i] = x[i] * (1 - t) + edge * t
            x[-1 - i] = x[-1 - i] * (1 - t) + edge * t
    return np.uint8(np.clip(a, 0, 255))


def hard_alpha(image):
    a = np.array(image)
    a[a[..., 3] < 130] = 0
    a[a[..., 3] > 0, 3] = 255
    return Image.fromarray(a)


def leaf_slice(name, window=None):
    source = native(name)
    bounds = source.getbbox()
    if window:
        x, y, x1, y1 = window
        l, t, r, b = bounds
        patch = source.crop((round(l + (r-l)*x), round(t + (b-t)*y),
                             round(l + (r-l)*x1), round(t + (b-t)*y1)))
        # Cropped foliage forms a softly lobed, binary silhouette instead of a cut strip.
        a = np.array(patch)
        gy, gx = np.mgrid[0:patch.height, 0:patch.width]
        nx = gx/max(1, patch.width-1)*2-1
        ny = gy/max(1, patch.height-1)*2-1
        rim = nx*nx + ny*ny + np.sin(nx*16+ny*12)*.15 + np.cos(ny*22)*.09
        a[rim > 1.08] = 0
        source = Image.fromarray(a)
    else:
        source = source.crop(bounds)
    surface = Image.new("RGBA", (256, 256))
    # Full UV frame: keep 4 px at the edge for alpha-test and filtering.
    source = source.resize((248, 248), Image.Resampling.NEAREST)
    surface.paste(source, (4,4))
    return hard_alpha(surface)


def crown_material(name, leaf):
    a = np.array(leaf)
    base = a[a[...,3]>0,:3]
    median = np.quantile(base, .50, axis=0)
    canvas = Image.new("RGBA",(512,512),tuple(np.uint8(median*.81))+(255,))
    rng=Random(19948+len(name))
    for row in range(-1,11):
        for col in range(-1,11):
            size=rng.randrange(75,117)
            tuft=leaf.resize((size,size),Image.Resampling.NEAREST).rotate(rng.choice((0,90,180,270)))
            canvas.alpha_composite(tuft,(col*49+rng.randrange(-19,19),row*49+rng.randrange(-19,19)))
    save("laub_"+name,Image.fromarray(seamless(np.array(canvas.convert("RGB")))))


def grounds():
    original = native("ground").convert("RGB").resize((1024, 1024), Image.Resampling.NEAREST)
    rgb = np.array(original, dtype=np.float32)
    y,x = np.mgrid[0:1024,0:1024] * (2*np.pi / 1024)
    mottled = (np.sin(x*5+.9*np.cos(y*4))+np.cos(y*8+x*3))[:, :, None]
    moss = rgb*.91 + [1, 13, -2] + mottled * [1, 3.5, 1]
    leaves = rgb * [.96, .91, .88] + [4,2,1]
    leaf = native("leaves")
    leaf = leaf.crop(leaf.getbbox())
    leafstrew = Image.fromarray(np.uint8(leaves.clip(0,255))).convert("RGBA")
    rng = Random(9348)
    for _ in range(40):
        scale = rng.uniform(.26,.64)
        patch = leaf.resize((round(leaf.width*scale), round(leaf.height*scale)), Image.Resampling.NEAREST)
        patch = patch.rotate(rng.randrange(8)*45, expand=True)
        leafstrew.alpha_composite(patch,(rng.randrange(12,1010),rng.randrange(12,1010)))
    # The soil of the existing tile is the dominant texture. The path variant
    # has the same palette and surface scale; geometry/decals supply its stones.
    stone_soil = rgb * [.91,.94,.95] + [3,4,5]
    for name,pixels in (("waldboden_erde",rgb),("waldboden_moos",moss),
                        ("waldboden_laub",np.array(leafstrew.convert("RGB"))),
                        ("weg_platten",stone_soil)):
        save(name, Image.fromarray(seamless(pixels)))


def solid_material(name, dark, light, mode):
    size = 512
    yy,xx=np.mgrid[0:size,0:size]
    x,y=xx*(2*np.pi/size),yy*(2*np.pi/size)
    rng = np.random.default_rng(814+len(name))
    if mode == "rinde":
        flow = np.sin(x*44 + np.sin(y*3)*1.6 + np.sin(y*12)*.45)
        ridges = np.sin(x*93+1.6*np.cos(y*4)+.42*np.sin(x*6))*np.cos(y*7+x*3)
        signal = .44+.21*flow+.11*ridges+.14*np.sin(7*x+y*4)
    else:
        signal = .46 + .12*np.sin(7*x+3*y) + .13*np.sin(14*x-19*y) + .10*np.cos(23*y+x*10)
    signal += rng.uniform(-.13,.13,(size,size))
    signal = np.round(signal.clip(0,1)*18)/18
    base = np.asarray(dark)[None,None,:] + (np.asarray(light)-dark)[None,None,:] * signal[...,None]
    if mode in ("stein","rinde"):
        moss = np.sin(7*x-2*y)+np.sin(2*y-x*4)+.5*np.cos(9*x+7*y)
        amount = .22 * (moss>1.17)[:, :, None]
        base = base*(1-amount)+np.asarray([86,91,36])*amount
    save(name,Image.fromarray(seamless(base)))


def main():
    grounds()
    for kind,old,window in (
        ("eiche_blatt","oak",(.06,0,.76,.49)),
        ("ahorn_blatt","maple",(.22,.03,.77,.48)),
        ("urbaum_blatt","ancient",(.02,.04,.62,.34)),
        ("farn_blatt","ferns",None),
        ("blumen_blatt","blueflowers",None),
        ("strauch_blatt","redshrub",None),
        ("busch_blatt","goldbush",None),
    ):
        leaf=leaf_slice(old,window)
        save(kind,leaf)
        if window:
            crown_material(kind.removesuffix("_blatt"),leaf)
    save("laub_decal",leaf_slice("leaves"))
    solid_material("rinde",(35,26,19),(112,89,52),"rinde")
    solid_material("ruinenstein",(58,55,47),(137,129,109),"stein")
    solid_material("pflaster",(51,48,38),(116,106,84),"stein")
    solid_material("bronze",(54,36,19),(166,121,55),"stein")
    solid_material("schalenbronze",(24,18,12),(90,72,49),"stein")
    glow = Image.new("RGB",(256,256))
    draw = ImageDraw.Draw(glow)
    for i in range(105):
        r = Random(8453 + i)
        x,z = r.randrange(256),r.randrange(256)
        tone = r.randint(5,42)
        draw.rectangle((x,z,x+r.randrange(2,7),z+r.randrange(2,5)),(tone,tone//4,0))
    save("glut",glow)
    save("glut",glow,"leuchten")
    solid_material("pilzhaut",(28,44,66),(85,112,139),"stein")
    solid_material("pilzstiel",(37,63,59),(121,151,121),"stein")
    cap=Image.new("RGB",(256,256),(30,124,111))
    paint=ImageDraw.Draw(cap)
    for i in range(90):
        rng=Random(3509+i)
        x,y=rng.randrange(256),rng.randrange(256)
        green=rng.randint(115,188)
        paint.ellipse((x,y,x+rng.randint(2,7),y+rng.randint(3,8)),(43,green,151))
    save("pilzsaum",cap)
    save("pilzsaum",Image.fromarray(np.uint8(np.array(cap)*.66)),"leuchten")
    effect = PACK / "vfx/stil_2026-12/welt_level2/feuerschale_flamme"
    flash = Image.new("RGBA",(256,256))
    for layer in ("ferne","kern","naehe"):
        strip=Image.open(effect/f"feuerschale_flamme_{layer}.png").convert("RGBA")
        flash.alpha_composite(strip.crop((512,0,768,256)))
    flash=flash.crop(flash.getbbox())
    flash.save(LEVEL/"quellen/vorschau_flamme.png",compress_level=7)


if __name__ == "__main__":
    main()
