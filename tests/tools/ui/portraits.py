"""The heroines large, for the menus: cut free from the paintings the user chose (A, 23.12.2026), with every gap between
hair, arm and cloak open (user 26.12.2026: "hinter den Haaren nicht ausgeschnitten").

    python tests/tools/ui/portraits.py        godot/assets/ui/hero_samurai.png, hero_mage.png (then run.py import)
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage as nd

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tests" / "tools" / "assets"))
import art_paths as AP  # noqa: E402

OUT = ROOT / "godot" / "assets" / "ui"
HEROES = {"samurai": ("samurai_A.png", True), "mage": ("arkanistin_A.png", False)}   # the picture, turned round
HEIGHT = 620


def cut(path):
    im = np.asarray(Image.open(path).convert("RGB")).astype(float)
    h, w, _ = im.shape
    yy, xx = np.mgrid[0:h, 0:w] / max(h, w)
    base = np.stack([np.ones_like(xx), xx, yy, xx * xx, yy * yy, xx * yy], -1)
    rim = np.zeros((h, w), bool)
    rim[:90] = rim[-60:] = rim[:, :60] = rim[:, -60:] = True
    ground = np.dstack([base @ np.linalg.lstsq(base[rim], im[rim][:, c], rcond=None)[0] for c in range(3)])
    far = np.sqrt(((im - ground) ** 2).sum(2))
    # the ground, also where it lies in the shade between hair, neck and legs: its hue stays; steel is bluer than it
    ratio = im / np.maximum(ground, 1)
    grey = ratio.max(2) - ratio.min(2)
    blue = (im[..., 2] - im[..., 1]) - (ground[..., 2] - ground[..., 1])
    shade = (grey < 0.1) & (ratio.mean(2) > 0.52) & (ratio.mean(2) < 1.08)
    clear = ((far < 13) | shade) & (blue < 5)
    lab, n = nd.label(clear & (nd.uniform_filter(clear.astype(float), 3) > 0.6))
    size = nd.sum(np.ones_like(lab), lab, range(n + 1))
    outside = lab[5, 5]
    # inside the figure only true gaps: as light as the ground (a shine in dark hair is darker) and flat
    light = nd.median(ratio.mean(2), lab, range(n + 1))
    rough = nd.standard_deviation(im.mean(2), lab, range(n + 1))
    keep = [i for i in range(1, n + 1) if i == outside or (size[i] > 40 and 0.8 < light[i] < 1.0 and rough[i] < 16)]
    solid = ~nd.binary_dilation(np.isin(lab, keep), iterations=1)
    lab, n = nd.label(solid)
    size = nd.sum(np.ones_like(lab), lab, range(n + 1))
    solid = lab == int(np.argmax(size[1:]) + 1)
    a = np.clip((nd.gaussian_filter(solid.astype(float), 0.8) - 0.3) / 0.5, 0, 1)
    # the rim takes the colour of the figure inside it, so no light edge of the ground stays
    inner = nd.binary_erosion(solid, iterations=2)
    idx = nd.distance_transform_edt(~inner, return_distances=False, return_indices=True)
    rgb = np.where(inner[..., None], im, im[idx[0], idx[1]])
    return np.dstack([rgb, a * 255]).clip(0, 255).astype(np.uint8)


def main():
    for name, (src, turn) in HEROES.items():
        p = Image.fromarray(cut(AP.HEROES_PAINTED / src), "RGBA")
        p = p.crop(p.getchannel("A").point(lambda v: 255 if v > 20 else 0).getbbox())
        if turn:
            p = p.transpose(Image.FLIP_LEFT_RIGHT)
        k = HEIGHT / p.height
        a = np.asarray(p).astype(np.float32)
        pre = np.dstack([a[..., :3] * a[..., 3:] / 255, a[..., 3]])
        ch = [np.asarray(Image.fromarray(pre[..., c]).resize((round(p.width * k), HEIGHT), Image.LANCZOS)) for c in range(4)]
        al = ch[3].clip(0, 255)
        o = Image.fromarray(np.dstack([np.dstack(ch[:3]) * 255 / np.maximum(al, 1)[..., None], al]).clip(0, 255).astype(np.uint8), "RGBA")
        o.save(OUT / f"hero_{name}.png", optimize=True)
        print(name, o.size)


if __name__ == "__main__":
    main()
