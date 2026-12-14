"""GameMaker-Import der zehn transparenten 2×2-Bögen für K64. Die Originale bleiben im ArtPack."""
from pathlib import Path
import sys
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / 'tests/tools/levels'))
from gm_project import Project
import art_paths as AP

# Body height, part longest sides, effect longest sides. Part order matches court_draw_actor.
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


def main():
    project = Project()
    paths = {}
    for key, (height, sizes, fx) in SIZES.items():
        name = 'spr_boss_court_' + key
        parts = list(cells(key + '_parts'))
        for suffix, pack in [('', bake(cells(key), [height]*4, True)),
                             ('_parts', bake(parts, sizes)), ('_fx', bake(parts, fx))]:
            project.sprite(name + suffix, *pack)
            paths[name + suffix] = 'sprites'
    for name in ('boss_court', 'boss_court_attacks', 'boss_court_draw'):
        code = (ROOT / 'scripts' / name / (name + '.gml')).read_text(encoding='utf-8')
        project.script(name, code)
        paths[name] = 'scripts'
    # Keep the IDE's resource order, including local user changes.
    file = ROOT / 'FirstGame.yyp'
    src = file.read_bytes()
    marker = b'  "resources":['
    rows = ['    {"id":{"name":"%s","path":"%s/%s/%s.yy",},},' % (n, kind, n, n)
            for n, kind in sorted(paths.items()) if ('"name":"'+n+'"').encode() not in src]
    if rows:
        assert src.count(marker) == 1
        newline = b'\r\n' if b'\r\n' in src else b'\n'
        file.write_bytes(src.replace(marker, marker+newline+newline.join(row.encode() for row in rows)))
    print('K64:', len(paths), 'Ressourcen,', len(rows), 'neu registriert')


if __name__ == '__main__':
    main()
