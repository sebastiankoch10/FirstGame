"""Prepare the authored albedo, decals and 16 cyclic caustic masks offline."""
import math
import sys
from pathlib import Path

BASE = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(BASE.parents[2] / '.cache/technikbuch-python'))
import numpy as np
from PIL import Image


def save(name, image, suffix='farbe'):
    directory = BASE / 'materialien' / name
    directory.mkdir(parents=True, exist_ok=True)
    image.save(directory / f'{name}_{suffix}.png', optimize=True)


def periodic(image, side, margin=32):
    a = np.array(image.resize((side, side), Image.Resampling.LANCZOS), dtype=float)
    for axis in (0, 1):
        view = np.swapaxes(a, 0, axis)
        for i in range(margin):
            w = .25 * (1 + math.cos(math.pi * i / (margin - 1)))
            first, last = view[i].copy(), view[-1-i].copy()
            view[i], view[-1-i] = (1-w)*first+w*last, (1-w)*last+w*first
        view[-1] = view[0]
    return Image.fromarray(np.uint8(np.clip(a, 0, 255)))


for name in ('fliesen', 'teppich', 'mauerstein'):
    source = Image.open(BASE / 'quellen' / f'{name}_imagegen.png').convert('RGB')
    save(name, periodic(source, 1024))

atlas = Image.open(BASE / 'quellen/decal_atlas_imagegen.png').convert('RGBA')
for index, name in enumerate(('decal_moos', 'decal_riss', 'decal_algen',
                              'decal_pfuetze', 'decal_gravur', 'decal_muscheln')):
    x, y = index % 3, index // 3
    cell = atlas.crop((round(x*atlas.width/3), round(y*atlas.height/2),
                       round((x+1)*atlas.width/3), round((y+1)*atlas.height/2)))
    a = np.array(cell.resize((512, 512), Image.Resampling.LANCZOS))
    # Keep authored alpha but trim extremely low matte and softly clear the patch margin.
    border = np.minimum(np.arange(512), np.arange(511, -1, -1))
    fade = np.minimum(1, np.minimum(border[None, :], border[:, None]) / 14)
    a[..., 3] = np.uint8(np.maximum(0, a[..., 3].astype(float)-14)/241 * 255 * fade)
    a[a[..., 3] == 0] = 0
    save(name, Image.fromarray(a))

for name, tint in [('koralle_blau', (100, 145, 195)), ('bluete', (154, 119, 191)),
                   ('schilf', (76, 115, 93)), ('banner', (54, 91, 105))]:
    base = np.array(Image.open(BASE/'materialien/teppich/teppich_farbe.png')
                    .convert('L').resize((512, 512)), dtype=float)
    rgb = np.uint8(np.clip(np.array(tint)[None, None, :]*(.77+base[..., None]/510), 0, 255))
    save(name, Image.fromarray(rgb))
    if name in ('koralle_blau', 'bluete'):
        save(name, Image.fromarray(rgb), 'leuchten')

source = Image.open(BASE/'quellen/kaustik_imagegen.png').convert('L')
a = np.array(periodic(source, 511))
y, x = np.indices(a.shape, dtype=float)
tau = math.tau
directory = BASE/'materialien/kaustik'
directory.mkdir(exist_ok=True)
for frame in range(16):
    t = tau*frame/16
    dx = 6*np.sin(t+tau*y/511) + 2.5*np.cos(t*2+tau*x/511)
    dy = 6*np.cos(t+tau*x/511) + 2.5*np.sin(t*2+tau*y/511)
    sx, sy = x+dx, y+dy
    fx, fy = np.floor(sx).astype(int), np.floor(sy).astype(int)
    u, v = sx-fx, sy-fy
    warped = (a[fy%511,fx%511]*(1-u)*(1-v)+a[(fy+1)%511,fx%511]*(1-u)*v
              +a[fy%511,(fx+1)%511]*u*(1-v)+a[(fy+1)%511,(fx+1)%511]*u*v)
    tile = np.pad(np.uint8(warped), ((0,1),(0,1)), mode='wrap')
    Image.fromarray(tile).save(directory/f'kaustik_{frame:02d}.png', optimize=True)
print('PASS material preparation and 16 periodic caustic frames')
