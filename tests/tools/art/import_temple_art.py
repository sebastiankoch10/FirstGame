"""Import the delivery of Codex for the probe level "Tempel (Probe)" (K66, 14.12.2026) into GameMaker.

Source: art_paths.PROBE_TEMPEL (FirstGame_ArtPack/probe_tempel_2026-12, lieferung.json). Everything is painted in the
new standard of 2 image pixels per world unit (docs/Design/Visuelles Leitbild & Animation.md 4.4): the game draws these
sprites at scale 0.5 into the full-resolution surface of the probe level (scripts/probe_level), never into a pixel grid.

Sprites (texture group Probe_Tempel, mipmaps, colour bled into the transparent border):
- spr_probe_baboon_<idle|walk|attack|hurt|death>_<8 directions>: the Laubpavian; the right-hand views are the mirrored
  left-hand ones (mirrored around the stand point, which sits in the middle of the canvas).
- spr_probe_chest (closed, open), spr_probe_magnet, spr_probe_heal, spr_probe_bomb (the coin of the delivery has no
  place in the game: no coins drop), spr_probe_shine (8, loop), spr_probe_fuse (8, loop), spr_probe_point (8 kinds x 2 sizes: fire, ice, lightning, wind,
  earth, light, dark, xp; frame = kind * 2 + size).
- spr_probe_court_<silk|glass|ash>: 8 frames, main pose n at 2n, the transition after it at 2n + 1;
  spr_probe_court_<id>_parts (4 pieces as in K64), spr_probe_court_<id>_fx (12: far 0-3, core 4-7, near 8-11).
- spr_probe_dot: a soft round dot (technique primitive of the agent, generated here) for particles in the probe level.
- spr_probe_font: digits and capitals for numbers in the world (damage numbers), smooth with a dark rim, drawn at
  scale 0.5 (generated here from Aileron Regular, the CC0 font built into Pillow; scripts/combat_feedback world_font).
- scripts/probe_art (generated, do not edit): anchors of the pickups in world units relative to the sprite origin.

Usage:
  python tests/tools/art/import_probe_temple.py           # import, register, write scripts/probe_art
  python tests/tools/art/import_probe_temple.py --check   # verify that every sprite exists and is registered
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageOps

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'levels'))
sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'assets'))
import art_paths  # noqa: E402

SRC = art_paths.PROBE_TEMPEL
GROUP = 'Probe_Tempel'
DIRS = ['down', 'down_left', 'left', 'up_left', 'up']
MIRROR = {'down_right': 'down_left', 'right': 'left', 'up_right': 'up_left'}
ACTIONS = ['idle', 'walk', 'attack', 'hurt', 'death']
POINTS = ['fire', 'ice', 'lightning', 'wind', 'earth', 'light', 'dark', 'xp']
COURTS = ['silk', 'glass', 'ash']
PICKUPS = [('chest', ['closed', 'open']), ('magnet', ['idle']), ('heal', ['idle']), ('bomb', ['idle']), ('shine', ['loop']),
           ('fuse', ['loop'])]
SCRIPT = 'probe_art'
FONT_GLYPHS = '0123456789.,+-%ABCDEFGHIJKLMNOPQRSTUVWXYZ'  # the map of world_font (scripts/combat_feedback)


def manifest():
    return json.loads((SRC / 'lieferung.json').read_text(encoding='utf-8'))


def frames_of(actor, action, d='none'):
    folder = SRC / 'frames' / actor / action / d
    return [Image.open(p).convert('RGBA') for p in sorted(folder.glob('*.png'))]


def bleed(im, steps=6):
    """Colour of covered pixels spread into the transparent border (alpha stays 0) for filtering and mipmaps."""
    a = np.asarray(im).astype(np.float32)
    rgb, alpha = a[..., :3].copy(), a[..., 3]
    have = alpha > 0
    for _ in range(steps):
        acc = np.zeros_like(rgb)
        cnt = np.zeros(alpha.shape, np.float32)
        for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            sh = np.roll(have, (dy, dx), (0, 1))
            acc += np.roll(rgb, (dy, dx), (0, 1)) * sh[..., None]
            cnt += sh
        new = ~have & (cnt > 0)
        rgb[new] = acc[new] / cnt[new][:, None]
        have = have | new
    return np.dstack([np.clip(rgb, 0, 255), alpha]).astype(np.uint8)


def soft_dot(size=32):
    """White dot with a smooth falloff: alpha = (1 - r^2)^2 inside the unit circle."""
    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32)
    c = (size - 1) / 2
    r2 = ((xx - c) ** 2 + (yy - c) ** 2) / (c * c)
    a = np.clip(1 - r2, 0, 1) ** 2
    out = np.zeros((size, size, 4), np.uint8)
    out[..., :3] = 255
    out[..., 3] = np.round(a * 255).astype(np.uint8)
    return out


def font_frames(size=18, rim=3):
    """One frame per glyph, left-aligned on a common canvas (a proportional sprite font takes each glyph's own width):
    white fill, made a little heavier by a white stroke of one pixel, on a dark rim."""
    font = ImageFont.load_default(size=size)
    top = min(font.getbbox(c)[1] for c in FONT_GLYPHS)
    bottom = max(font.getbbox(c)[3] for c in FONT_GLYPHS)
    h = bottom - top + 2 * rim + 2
    frames = []
    for c in FONT_GLYPHS:
        l, _, r, _ = font.getbbox(c)
        im = Image.new('RGBA', (r - l + 2 * rim + 2, h), (0, 0, 0, 0))
        d = ImageDraw.Draw(im)
        at = (rim + 1 - l, rim + 1 - top)
        d.text(at, c, font=font, fill=(255, 255, 255, 255), stroke_width=rim, stroke_fill=(24, 18, 26, 255))
        d.text(at, c, font=font, fill=(255, 255, 255, 255), stroke_width=1, stroke_fill=(255, 255, 255, 255))
        frames.append(im)
    w = max(f.width for f in frames)
    out = []
    for f in frames:
        c = Image.new('RGBA', (w, h), (0, 0, 0, 0))
        c.paste(f, (0, 0))
        out.append(c)
    return out


def sprite_list(man):
    names = [f'spr_probe_baboon_{a}_{d}' for a in ACTIONS for d in DIRS + list(MIRROR)]
    names += [f'spr_probe_{p}' for p, _ in PICKUPS] + ['spr_probe_point', 'spr_probe_dot', 'spr_probe_font']
    for c in COURTS:
        names += [f'spr_probe_court_{c}', f'spr_probe_court_{c}_parts', f'spr_probe_court_{c}_fx']
    return names


def anchor_script(man):
    """World offsets (units) of the painted anchors from each sprite's origin."""
    rows = []
    for actor, key in (('chest', 'shine'), ('magnet', 'shine'), ('heal', 'shine'), ('bomb', 'fuse')):
        job = next(j for j in man['jobs'] if j['actor'] == actor)
        ax, ay = job['frames_data'][0]['anchors'][key]
        ox, oy = man['actors'][actor]['origin']
        rows.append(f'        {actor}:[{(ax - ox) * .5:g},{(ay - oy) * .5:g}]')
    return ('// Generated by tests/tools/art/import_probe_temple.py from the delivery of Codex (K66). Do not edit.\n'
            '/// Anchor of a painted pickup in world units from its sprite origin (shine or fuse).\n'
            'function probe_anchor(_name) {\n    static a={\n' + ',\n'.join(rows) + '\n    };\n'
            '    return variable_struct_exists(a,_name) ? a[$ _name] : [0,0];\n}\n')


def build(man):
    import gm_project
    proj = gm_project.Project()
    proj.ensure_texture_group(GROUP)
    for g in proj.yyp['TextureGroups']:
        if g['name'] == GROUP:
            g['mipsToGenerate'] = 2
            g['border'] = 4
    count = 0

    def put(name, imgs, origin):
        nonlocal count
        proj.sprite(name, [bleed(i) for i in imgs], origin, texgroup=GROUP)
        count += 1

    org = man['actors']['laubpavian']['origin']
    w = man['actors']['laubpavian']['canvas'][0]
    for a in ACTIONS:
        for d in DIRS:
            put(f'spr_probe_baboon_{a}_{d}', frames_of('laubpavian', a, d), org)
        for d, src in MIRROR.items():
            put(f'spr_probe_baboon_{a}_{d}', [ImageOps.mirror(i) for i in frames_of('laubpavian', a, src)], (w - org[0], org[1]))
    for actor, states in PICKUPS:
        imgs = [i for s in states for i in frames_of(actor, s)]
        put(f'spr_probe_{actor}', imgs, man['actors'][actor]['origin'])
    put('spr_probe_point', [frames_of(k, s)[0] for k in POINTS for s in ('point_1', 'point_2')], man['actors']['xp']['origin'])
    for c in COURTS:
        body = f'court_{c}'
        poses, between = frames_of(body, 'poses'), frames_of(body, 'between')
        put(f'spr_probe_court_{c}', [x for n in range(4) for x in (poses[n], between[n])], man['actors'][body]['origin'])
        put(f'spr_probe_court_{c}_parts', frames_of(body + '_parts', 'pieces'), man['actors'][body + '_parts']['origin'])
        fx = frames_of(body + '_fx', 'far') + frames_of(body + '_fx', 'core') + frames_of(body + '_fx', 'near')
        put(f'spr_probe_court_{c}_fx', fx, man['actors'][body + '_fx']['origin'])
    proj.sprite('spr_probe_dot', [soft_dot()], (16, 16), texgroup=GROUP)
    put('spr_probe_font', font_frames(), (0, 0))
    count += 1
    code = anchor_script(man)
    if not (ROOT / 'scripts' / SCRIPT / f'{SCRIPT}.yy').exists():
        proj.script(SCRIPT, code)
    else:
        (ROOT / 'scripts' / SCRIPT / f'{SCRIPT}.gml').write_text(code, encoding='utf-8')
    proj.save()
    print(f'imported {count} sprites, {len(proj.added)} new resources')


def check(man):
    yyp = (ROOT / 'FirstGame.yyp').read_text(encoding='utf-8-sig')
    missing = [n for n in sprite_list(man) if f'"{n}"' not in yyp or not (ROOT / 'sprites' / n / f'{n}.yy').exists()]
    gml = ROOT / 'scripts' / SCRIPT / f'{SCRIPT}.gml'
    stale = not gml.exists() or gml.read_text(encoding='utf-8') != anchor_script(man)
    print(f'sprites {len(sprite_list(man))}, missing {len(missing)}, texture group {"ok" if GROUP in yyp else "missing"}, script stale {stale}')
    for n in missing[:10]:
        print('  missing', n)
    return not missing and GROUP in yyp and not stale


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--check', action='store_true')
    args = ap.parse_args()
    man = manifest()
    if args.check:
        return 0 if check(man) else 1
    build(man)
    return 0


if __name__ == '__main__':
    sys.exit(main())
