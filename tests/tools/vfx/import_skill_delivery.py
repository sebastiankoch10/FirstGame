"""Import the K72 layers, reaction icons and Samurai combo sheets. Keep unrelated IDE ordering intact."""
import sys

import numpy as np
from PIL import Image

from import_techniques import K72, ROOT, art_paths as ap, reaction_plan
import gm_project

sys.path.insert(0, str(ROOT / 'tests/tools/art'))
from build_combo_art import samurai

# Triangular order of the seven elements, then the two link symbols and effects.
ICONS = ('dampf ueberladung feuersturm magma sonnenfeuer seelenbrand splitter blizzard gletscher '
         'prisma seelenfrost gewitterwolke erdung richtspruch leerenblitz sandhose lichtschwingen '
         'spuk bergkristall erdgrab finsternis fusion combo_hit begleiter betaeuben explosion '
         'festhalten flaeche geschosse heilen kette ueber_zeit verlangsamen zusammenziehen').split()


def cells(path, size):
    a = np.array(Image.open(path).convert('RGBA'))
    h, w = a.shape[:2]
    assert h % size == w % size == 0
    return [a[y:y+size, x:x+size] for y in range(0, h, size) for x in range(0, w, size)]


def layers(base, size):
    # Opaque grayscale layers are composited once per cell, before the runtime colour ramp.
    frames = [cells(base.parent / f'{base.name}_{suffix}.png', size) for suffix in ('fern', 'kern', 'nah')]
    for parts in zip(*frames, strict=True):
        image = Image.fromarray(parts[0])
        for top in parts[1:]:
            image.alpha_composite(Image.fromarray(top))
        yield np.array(image)


def delivery():
    errors = []
    plan = reaction_plan(errors, only=(*K72, 'sandhose_aufschlag', 'spuk_zeichen'))
    assert not errors and len(plan) == 78, errors
    for size in (16, 28):
        keys = ICONS + (['lightning'] if size == 16 else [])
        icons = [cells(ap.UI_REACTIONS / f'{k}_{size}.png', size)[0] for k in keys]
        plan.append((f'spr_uk_reaction_{size}', icons, (size // 2, size // 2)))
    poses, fx = ap.SAMURAI_COMBOS / 'posen', ap.SAMURAI_COMBOS / 'effekte'
    plan.append(('spr_uk_charge', cells(fx / 'ladepunkt/ladepunkt.png', 12), (6, 6)))
    plan.append(('spr_uk_way', cells(ap.UI_MARKER / 'wegweiser_24.png', 24), (22, 12)))
    keys = ('wirbel_a', 'wirbel_b', 'wirbel_c', 'blitzhieb', 'kreuzhieb', 'mondkreis', 'aufladen')
    for i, key in enumerate(keys, 4):
        name = f'spr_fg_samurai_combo{i}'
        plan.append((name, cells(poses / (key + '.png'), 160), (80, 145)))
        if i <= 6:
            moving = [np.array(samurai(key, row, n, running=True)[0]) for row in range(8) for n in range(8)]
            plan.append((name + '_run', moving, (80, 145)))
    glow = [a for k in (1, 2, 3) for a in layers(fx / f'klinge_leuchten_{k}', 160)]
    plan.append(('spr_heavy_charge', glow, (80, 145)))
    mantle = [a for key in ('feuer', 'reif', 'blitz') for a in layers(fx / ('mantel_' + key), 96)]
    plan.append(('spr_heavy_mantle', mantle, (48, 52)))
    # Same profile layout as import_samurai_heavy.band_atlas, with three independent forms.
    atlas = np.zeros((108, 64, 4), np.uint8)
    atlas[:, :, 2:] = 255
    for i, key in enumerate(('druckkamm_rundum', 'mondkreis', 'schwertkreis')):
        for j, layer in enumerate(('fern', 'kern', 'nah')):
            for k, kind in enumerate(('verlauf', 'profil')):
                a = np.array(Image.open(fx / f'{key}_{layer}_{kind}.png').convert('RGBA'))
                row = ((3*i+j)*2+k)*6
                atlas[row:row+6, :a.shape[1], :2] = a[:, :, (0, 3)]
    plan.append(('spr_heavy_combo_band', [atlas], (0, 0)))
    return plan


def main():
    project = gm_project.Project()
    yyp = ROOT / 'FirstGame.yyp'
    src = yyp.read_bytes()
    plan = delivery()
    check = '--check' in sys.argv
    total = 0
    for name, frames, origin in plan:
        folder = ROOT / 'sprites' / name
        if not check and not folder.exists():
            project.sprite(name, frames, origin, texgroup='UI' if name.startswith('spr_uk_') else 'Default')
        data = gm_project.read(f'sprites/{name}/{name}.yy')
        assert tuple(data['sequence'][axis + 'origin'] for axis in 'xy') == origin, name
        for fr, pixels in zip(data['frames'], frames, strict=True):
            with Image.open(folder / (fr['name'] + '.png')) as im:
                assert np.array_equal(np.array(im), pixels), name
        total += len(frames)
        if not check:
            project._register(name, f'sprites/{name}/{name}.yy')
    if project.added:
        assert src == yyp.read_bytes()
        marker = b'  "resources":['
        assert src.count(marker) == 1
        nl = b'\r\n' if b'\r\n' in src else b'\n'
        extra = [b'    {"id":{"name":"%s","path":"sprites/%s/%s.yy",},},' % ((n.encode(),)*3)
                 for n in sorted(project.added)]
        yyp.write_bytes(src.replace(marker, nl.join([marker, *extra])))
    registered = [r['id']['name'] for r in gm_project.read('FirstGame.yyp')['resources']]
    assert all(registered.count(name) == 1 for name, _, _ in plan)
    print(f'PASS {len(plan)} sprites, {total} frames, {len(project.added)} new')


if __name__ == '__main__':
    main()
