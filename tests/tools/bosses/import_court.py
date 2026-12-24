"""Schneidet die 2×2-Bögen des Hofs (Grabastronom, Maskenprozession) für tests/tools/godot/import_assets.py zu.
Die Originale bleiben im ArtPack (art_paths.BOSS_COURT)."""
from pathlib import Path
import sys
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / 'tests/tools/assets'))
import art_paths as AP

# Body height, part longest sides, effect longest sides. Part order as in the figure (boss_court view).
SIZES = {
    'silk': (137, (109, 74, 76, 24), (36, 21, 21, 16)),
    'glass': (161, (120, 74, 53, 47), (25, 30, 22, 21)),
    'grave': (148, (198, 68, 54, 45), (24, 24, 19, 21)),
    'ash': (154, (98, 56, 32, 38), (31, 29, 21, 18)),
    'masks': (116, (64, 77, 65, 87), (24, 22, 20, 32)),
}


def cells(sheet):
    """Split at the transparent gutter nearest each midline. Discard stray subpixel alpha."""
    im = Image.open(AP.BOSS_COURT / (sheet + '.png')).convert('RGBA')
    alpha = np.asarray(im)[:, :, 3] >= 100

    def split(count):
        mid = len(count) // 2
        return min(range(mid - mid // 6, mid + mid // 6), key=lambda k: (count[k], abs(mid-k)))

    sy = split(alpha.sum(axis=1))
    for top, bottom in ((0, sy), (sy, im.height)):
        sx = split(alpha[top:bottom].sum(axis=0))
        for left, right in ((0, sx), (sx, im.width)):
            box = im.crop((left, top, right, bottom))
            mask = alpha[top:bottom, left:right]
            iy = np.flatnonzero(mask.sum(axis=1) > 3)
            ix = np.flatnonzero(mask.sum(axis=0) > 3)
            yield box.crop((ix[0], iy[0], ix[-1]+1, iy[-1]+1))


def bake(parts, sizes, body=False):
    frames = []
    for im, size in zip(parts, sizes):
        factor = size / (im.height if body else max(im.size))
        frame = im.resize((round(im.width*factor), round(im.height*factor)), Image.Resampling.LANCZOS)
        frame.putalpha(frame.getchannel('A').point(lambda a: 255 if a >= 109 else 0))
        frames.append(frame)
    w, h = max(i.width for i in frames), max(i.height for i in frames)
    w += w % 2
    h += h % 2
    out = []
    for frame in frames:
        canvas = Image.new('RGBA', (w, h))
        canvas.paste(frame, ((w-frame.width)//2, (h-frame.height)//2))
        out.append(np.asarray(canvas))
    return out, (w//2, h if body else h//2)
