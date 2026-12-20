"""Scene recorder: plays one fixed scene in an isolated native build and writes an animated WebP (optionally GIF) plus a
contact sheet to %LOCALAPPDATA%/FirstGame-Tests/scene/<stamp>/. delta_time is fixed at 60 Hz in the copy, so every
saved frame is exactly one game frame (saving PNGs slows the game, the film does not).

  python tests/tools/record_scene.py walk   [--class Sword|Mage|Ranger] [--level 0|1|2|3]
  python tests/tools/record_scene.py combat [--class ...] [--level ...]
  python tests/tools/record_scene.py spell  --spell LIGHTNING [--spell-level 1..9]
  python tests/tools/record_scene.py boss   [--boss storm_warden|twins|behemoth] [--ability N]
  python tests/tools/record_scene.py horde  [--minute 10]
  python tests/tools/record_scene.py guardian [--level 0|1|2|3]   guard place: rest, waking, blows, heavy strike, fall
  python tests/tools/record_scene.py dragonsheet [--class ...]   every dragon attack in four moments (pictures in
         <work>/dragon, overview dragon_sheet_*.png) and four timed 60 s fights (damage per second, time to kill)
  python tests/tools/record_scene.py dragonfilm   films of the dragon attacks with depth effects (film_*.webp, film_sheet.png)
  python tests/tools/record_scene.py dragonult    the dragon's written fight in five minutes (ultimate_zeitraffer.webp, ultimate_sheet.png)
  python tests/tools/record_scene.py dragonult --boss hydra   the hydra's written fight in about three and a half minutes (same files)
  python tests/tools/record_scene.py w3tour [--minute N] [--hits 6] [--learn FIREBALL] [--full] [--level 3]   sunken temple (level 3): eight
         places; --level 3: twelve places of the castle Nebelgrat (level 4)
  python tests/tools/record_scene.py w3gates [--level 0|1|2] [--ability SEED] [--full]   3D levels: the gates of the boss place after minute 25
         with a fight at each, the hero behind a wall and the places of the run, two labelled pictures per place (pictures in <work>/dragon, overview dragon_sheet_*.png)
  Options: --start N (game frames after setup), --frames N, --every N (2 = 30 fps), --crop WxH (centred, 0 = full),
           --scale F (nearest)

A capture tool, not a test: it fails only when the build fails or no frame was saved.
"""
from __future__ import annotations

import argparse
import json
import os
import re
import sys
import time
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(Path(__file__).resolve().parent))
import run_native_harness as runner  # noqa: E402

# Older recordings are pruned automatically (newest 2 stay, clean_test_artifacts.py).
SCENES = {
    # Captures are the 960x540 world surface (render_pipeline): close-ups are cropped and shown at 2x, nearest.
    'walk': dict(start=0, frames=140, every=2, crop='480x270', scale=2.0),
    'combat': dict(start=20, frames=150, every=2, crop='480x270', scale=2.0),
    # heavy hits (07.12.2026): the hits of --hits on three dummies, then a skeleton guard's heavy strike twice, the second
    # one dodged at the last moment with the Samurai's counter (scripts/samurai_heavy, scripts/foe_heavy)
    'heavy': dict(start=0, frames=700, every=2, crop='480x270', scale=2.0, timeout=1600),
    # guardian of a map place (07.12.2026, scripts/guardians): the group rests, a blow wakes it, the guardian rises, walks,
    # strikes and strikes heavily, then falls; --level 0 the root guardian of the forest, 1 or 2 the shrine guardian
    'guardian': dict(start=0, frames=330, every=2, crop='640x360', scale=1.5, timeout=1200),
    'skillbook': dict(start=0, frames=120, every=76, crop='760x440', scale=1.0, timeout=1800),
    'skill3d': dict(start=0, frames=168, every=2, crop='960x540', scale=1.0, timeout=1000),
    'spell': dict(start=0, frames=150, every=2, crop='560x315', scale=2.0),
    'boss': dict(start=90, frames=180, every=2, crop='0', scale=1.0),
    'horde': dict(start=60, frames=150, every=2, crop='0', scale=1.0),
    # forest world progression in fast motion (--minute = time factor): closing forest, thorns, way, temple court, boss
    'world': dict(start=0, frames=200, every=8, crop='0', scale=1.0),
    # the 12 active abilities of the pool at --spell-level in one build: 3 frames each (0.25 / 0.75 / 1.25 s after the cast)
    'spellsheet': dict(start=20, frames=36, every=30, crop='560x315', scale=1.0),
    # K54: the ten active and five passive forms at --spell-level with element --element (-1 steel), 3 frames each
    'formsheet': dict(start=20, frames=45, every=30, crop='560x315', scale=1.0),
    # K62: the abilities of their own of one form (--ability = id of the form, default 407 Flaeche) at --spell-level: the
    # form without an element, then one per element; four moments each (0.18 / 1.25 / 2.32 / 3.38 s after the cast, so
    # the half second hits are met at different moments)
    'ownsheet': dict(start=16, frames=28, every=64, crop='640x360', scale=1.0, timeout=1500),
    # every attack of the dragon, four moments each, then four timed fights (user 02.12.2026); the scene ends itself
    'dragonsheet': dict(start=0, frames=60, every=1, crop='0', scale=1.0, timeout=1500),
    # films of the reworked dragon attacks with depth effects, each from its announcement to its end (user 02.12.2026)
    'dragonfilm': dict(start=0, frames=60, every=1, crop='0', scale=1.0, timeout=1200),
    # the dragon's written fight from the start to the enrage, four pictures a second (user 02.12.2026)
    'dragonult': dict(start=0, frames=60, every=1, crop='0', scale=1.0, timeout=1800),
    # K46: the techniques the user judged on the colour plate (Flug, Einschlag, Kette, Ring, Sog, Schlagbogen); ends
    # itself, pictures in <work>/dragon
    'techplate': dict(start=0, frames=60, every=1, crop='0', scale=1.0, timeout=900),
    'techbook': dict(start=0, frames=60, every=1, crop='0', scale=1.0, timeout=900),
    'techrx': dict(start=0, frames=80, every=1, crop='0', scale=1.0, timeout=1500),  # reactions of Codex (05.12.2026) and their addendum
    'techboss': dict(start=0, frames=60, every=1, crop='0', scale=1.0, timeout=1200),
    # K46: the nine abilities of the main boss of --minute (10 Sumpfbehemoth, 20 Zwillingshexen), four moments each
    'techfoe': dict(start=0, frames=60, every=1, crop='0', scale=1.0, timeout=1200),
    # K46: the three minibosses on their own rotation, a picture every 40 frames
    'techmini': dict(start=0, frames=60, every=1, crop='0', scale=1.0, timeout=900),
    # 3D levels (06.12.2026): the gates of the boss place after minute 25, one picture in front of each and one inside
    'w3gates': dict(start=0, frames=8, every=1, crop='0', scale=1.0, timeout=900),
    # sunken temple (05.12.2026): eight places with a fight at each, two labelled pictures per place; the scene ends itself.
    # --minute 0 (set by the recorder unless given): no horde; --minute N: horde and boss of that minute
    'w3tour': dict(start=0, frames=28, every=1, crop='0', scale=1.0, timeout=1200),
}


def dragon_sheet(frames: list[Path], out: Path, shots: list[dict]) -> dict:
    """Labelled pictures of the dragonsheet scene: one file per shot in out/dragon and overview sheets, one row per attack."""
    from PIL import ImageDraw
    pics = out / 'dragon'
    pics.mkdir(exist_ok=True)
    rows: dict[str, list[tuple[dict, Image.Image]]] = {}
    for shot, p in zip(shots, frames):
        im = Image.open(p).convert('RGB')
        name = f"{int(shot['i']):02d} {shot['label']} - {shot['moment']}.png"  # GML numbers arrive as floats
        im.save(pics / name)
        rows.setdefault(shot['label'], []).append((shot, im))
    tw, th, head = 320, 180, 16
    labels, sheets = list(rows), []
    for part in range(0, len(labels), 7):
        chunk = labels[part:part + 7]
        sheet = Image.new('RGB', (tw * 4, (th + head) * len(chunk)), (20, 20, 20))
        d = ImageDraw.Draw(sheet)
        for r, label in enumerate(chunk):
            y = r * (th + head)
            for c, (shot, im) in enumerate(rows[label][:4]):
                sheet.paste(im.resize((tw, th), Image.LANCZOS), (c * tw, y + head))
                d.text((c * tw + 4, y + 2), f"{label} - {shot['moment']} ({shot['t']} s)", fill=(240, 220, 150))
        p = out / f'dragon_sheet_{part // 7 + 1}.png'
        sheet.save(p)
        sheets.append(str(p))
    (pics / 'shots.json').write_text(json.dumps(shots, indent=1, ensure_ascii=False), encoding='utf-8')  # state per picture
    return {'pictures': str(pics), 'sheets': sheets}


def film_sheet(frames: list[Path], out: Path, shots: list[dict]) -> dict:
    """dragonfilm: one animated WebP per attack (whole picture, 15 frames per second) and a sheet, a row of five moments each."""
    from PIL import ImageDraw
    by: dict[str, list[tuple[dict, Path]]] = {}
    for shot, p in zip(shots, frames):
        by.setdefault(shot['label'], []).append((shot, p))
    webps, rows = {}, []
    for k, (label, items) in enumerate(by.items()):
        imgs = [Image.open(p).convert('RGB') for _, p in items]
        w = out / f"film_{k + 1}_{label.split(' ')[1].lower()}.webp"
        imgs[0].save(w, save_all=True, append_images=imgs[1:], duration=67, loop=0, quality=80, method=4)
        webps[label] = str(w)
        pick = [items[min(len(items) - 1, round(i * (len(items) - 1) / 4))] for i in range(5)]
        rows.append((label, [(sh, Image.open(p).convert('RGB').resize((384, 216), Image.LANCZOS)) for sh, p in pick]))
    tw, th, head = 384, 216, 16
    sheet = Image.new('RGB', (tw * 5, (th + head) * len(rows)), (20, 20, 20))
    d = ImageDraw.Draw(sheet)
    for r, (label, picks) in enumerate(rows):
        y = r * (th + head)
        for c, (sh, im) in enumerate(picks):
            sheet.paste(im, (c * tw, y + head))
            d.text((c * tw + 4, y + 2), f"{label} - {sh['t']} s", fill=(240, 220, 150))
    sp = out / 'film_sheet.png'
    sheet.save(sp)
    return {'webps': webps, 'sheet': str(sp)}


def ult_film(frames: list[Path], out: Path, shots: list[dict]) -> dict:
    """dragonult: a time-lapse WebP of the whole fight (half size, twice as fast) and a sheet of 30 moments."""
    from PIL import ImageDraw
    imgs = [Image.open(p).convert('RGB').resize((480, 270), Image.LANCZOS) for p in frames]
    w = out / 'ultimate_zeitraffer.webp'
    imgs[0].save(w, save_all=True, append_images=imgs[1:], duration=125, loop=0, quality=78, method=4)
    n = len(imgs); pick = [round(i * (n - 1) / 29) for i in range(30)]
    tw, th, head = 320, 180, 16
    sheet = Image.new('RGB', (tw * 5, (th + head) * 6), (20, 20, 20)); d = ImageDraw.Draw(sheet)
    for c, i in enumerate(pick):
        x, y = (c % 5) * tw, (c // 5) * (th + head)
        sheet.paste(imgs[i].resize((tw, th), Image.LANCZOS), (x, y + head))
        sh = shots[i] if i < len(shots) else {}
        d.text((x + 3, y + 2), f"{sh.get('t', '')} s  P{int(sh.get('phase', 0))}  {sh.get('say', '')}"[:52], fill=(240, 220, 150))
    sp = out / 'ultimate_sheet.png'
    sheet.save(sp)
    return {'webp': str(w), 'sheet': str(sp)}


# the active abilities of the pool in the order of the spellsheet scene (sc_drive in tests/scene_harness.gml)
SPELL_SHEET = [(101, 'Feuerball'), (103, 'Kettenblitz'), (104, 'Frostnova'), (113, 'Sternenfall'), (114, 'Gravitationsbrunnen'),
               (118, 'Sonnenurteil'), (119, 'Klingenwirbel'), (123, 'Frostlanze')]


# the forms in the order of the formsheet scene (K54, scripts/forms)
FORM_SHEET = [(401, 'Geschoss'), (402, 'Faecher'), (403, 'Strahl'), (404, 'Kette'), (405, 'Nova'), (406, 'Regen'), (407, 'Flaeche'),
              (408, 'Wirbel'), (409, 'Welle'), (410, 'Beschwoerung'), (501, 'Aura'), (502, 'Schild'), (503, 'Begleiter'), (504, 'Schritt'),
              (505, 'Wall')]


def own_sheet(form: int) -> list:
    """The form and its own abilities (K62) in the order of the ownsheet scene: [(id, title), ...] from the catalogue."""
    sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'assets'))
    import art_paths  # the one table of art paths
    cat = json.loads(art_paths.SPELL_CATALOG.read_text(encoding='utf-8'))
    cat = cat if isinstance(cat, list) else cat.get('spells', cat.get('definitions'))
    by = {e['id']: e for e in cat}
    ids = [form] + [f for f in by[form].get('fassung', []) if f > 0 and by.get(f, {}).get('own')]
    return [(i, by[i].get('title', by[i]['name'])) for i in ids]


def skill_pages(frames: list[Path], out: Path, crop: str, ids: list[int]) -> list[str]:
    """Preserve the first twenty concept numbers, then follow catalogue order."""
    from PIL import ImageDraw, ImageFont
    sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'assets'))
    import art_paths
    cat = json.loads(art_paths.SPELL_CATALOG.read_text(encoding='utf-8'))
    cat = cat if isinstance(cat, list) else cat.get('spells', cat.get('definitions'))
    names = {s['id']: s.get('title', s['name']) for s in cat}
    first = [630,601,612,624,686,118,693,640,671,652,631,606,610,625,406,704,716,722,730,741]
    forms = {sid: (401 + i//8 if i < 80 else 501 + (i-80)//8) for i, sid in enumerate(ids)}
    order = first + [sid for sid in ids if sid not in first]
    if len(set(ids)) != 120 or len(order) != 120:
        raise ValueError('Expected all 120 distinct catalogue IDs')
    frames = [frames[ids.index(sid)] for sid in order]
    ids = order
    w, h = map(int, crop.split('x'))
    font = ImageFont.truetype('segoeuib.ttf', 20)
    tw, th = w // 2, h // 2
    pages = []
    for start in range(0, 120, 20):
        sheet = Image.new('RGB', (4*(tw+8)+8, 5*(th+42)+8), '#0e1724')
        labels = ImageDraw.Draw(sheet)
        for n in range(20):
            i = start+n
            x, y = 8+(n % 4)*(tw+8), 8+(n // 4)*(th+42)
            with Image.open(frames[i]) as src:
                # The native camera follows the player. Frame long casts further ahead than self-centred skills.
                sid, form = ids[i], forms[ids[i]]
                zoom, dx, dy = {
                    401: (.94, 146, -42), 402: (1.18, 152, -60), 403: (1.22, 234, -48),
                    404: (1.18, 90, -44), 405: (1.64, 0, -42), 406: (1.52, 282, -130),
                    407: (1.62, 236, -80), 408: (1.32, 192, -60), 409: (1.46, 187, -50),
                    410: (1.16, 106, -68), 501: (1.42, 0, -62), 504: (1.08, -64, -48)
                }.get(form, (.94, 0, -46))
                zoom, dx, dy = {
                    625: (1.86, 0, -36), 630: (1.14, 176, -62), 652: (1.4, 0, -108),
                    119: (1.1, 0, -52), 118: (1.22, 240, -82), 680: (1.14, 105, -78), 684: (1.39, 170, -60), 672: (1.42, 0, -55),
                    650: (1.67, 292, -155), 656: (1.67, 280, -170), 741: (1.2, 0, -55),
                    640: (1.95, 0, -32), 104: (1.86, 0, -30), 114: (1.68, 182, -65),
                }.get(sid, (zoom, dx, dy))
                cw, ch = min(src.width, round(w*zoom)), min(src.height, round(h*zoom))
                a = max(0, min(src.width-cw, (src.width-cw)//2+dx))
                b = max(0, min(src.height-ch, (src.height-ch)//2+dy))
                shot = src.crop((a, b, a+cw, b+ch)).resize((tw, th), Image.Resampling.LANCZOS)
                sheet.paste(shot, (x, y))
            labels.text((x+4, y+th+3), f'{i+1:03d}', fill='#64d2cd', font=font)
            labels.text((x+56, y+th+3), names[ids[i]], fill='#fff3d4', font=font)
        dest = out / f'Faehigkeiten-{1+start//20:02d}.jpg'
        sheet.save(dest, quality=94, subsampling=0)
        pages.append(str(dest))
    return pages


def spell_grid(frames: list[Path], out: Path, crop: str, level: int, sheet_list=None, name='spellsheet', tag='', per=3, cols=2, shrink=2) -> str:
    """Labelled grid for the spellsheet, formsheet and ownsheet scenes: `cols` entries per row, `per` moments each."""
    from PIL import ImageDraw
    SPELL_SHEET = sheet_list or globals()['SPELL_SHEET']
    w, h = (int(v) for v in crop.split('x'))
    tw, th = w // shrink, h // shrink
    sheet = Image.new('RGB', (tw * per * cols, (th + 14) * ((len(SPELL_SHEET) + cols - 1) // cols)), (20, 20, 20))
    d = ImageDraw.Draw(sheet)
    for i, p in enumerate(frames[:per * len(SPELL_SHEET)]):
        im = Image.open(p).convert('RGB')
        x0, y0 = max(0, (im.width - w) // 2), max(0, (im.height - h) // 2)
        im = im.crop((x0, y0, x0 + w, y0 + h)).resize((tw, th), Image.NEAREST)
        k, m = i // per, i % per
        x, y = ((k % cols) * per + m) * tw, (k // cols) * (th + 14)
        sheet.paste(im, (x, y + 14))
        if m == 0:
            d.text((x + 3, y + 1), f'{SPELL_SHEET[k][0]} {SPELL_SHEET[k][1]} L{level}{tag}', fill=(240, 220, 150))
    p = out / f'{name}.png'
    sheet.save(p)
    return str(p)
CLASSES = {'sword': 'Sword', 'schwertmeister': 'Sword', 'mage': 'Mage', 'arkanistin': 'Mage', 'ranger': 'Ranger', 'waldlaeufer': 'Ranger'}


def spell_id(name: str) -> int:
    if name.isdigit():
        return int(name)
    text = (ROOT / 'scripts/spell/spell.gml').read_text(encoding='utf-8-sig')
    m = re.search(r'\b' + re.escape(name.upper()) + r'\s*=\s*(\d+)', text)
    if not m:
        raise SystemExit(f'Unknown spell {name!r} (see enum SPELL in scripts/spell/spell.gml)')
    return int(m.group(1))


def assemble(frames: list[Path], out: Path, crop: str, scale: float, every: int, want_gif: bool = False) -> dict:
    imgs = []
    for p in frames:
        im = Image.open(p).convert('RGB')
        if crop not in ('0', ''):
            w, h = (int(v) * max(1, im.width // 960) for v in crop.lower().split('x'))  # --full: the same part of the picture
            x0, y0 = max(0, (im.width - w) // 2), max(0, (im.height - h) // 2)
            im = im.crop((x0, y0, x0 + min(w, im.width), y0 + min(h, im.height)))
        if scale != 1.0 and im.width <= 960:  # the 3D level saves the full output resolution: not enlarged again
            im = im.resize((round(im.width * scale), round(im.height * scale)), Image.NEAREST)
        imgs.append(im)
    ms = 1000 * every / 60
    # GIF stores 10 ms steps: round the running total so the average matches the game speed (30/30/40 ms at 30 fps).
    durations, shown = [], 0
    for i in range(len(imgs)):
        d = round((i + 1) * ms / 10) * 10 - shown
        durations.append(d); shown += d
    gif, webp, sheet = out / 'scene.gif', out / 'scene.webp', out / 'sheet.png'
    # Lossy WebP (q80) keeps a 5 s clip at a few MB for the phone; GIF is 5-8x larger on the noisy ground (opt-in).
    if want_gif:
        pal = [im.convert('P', palette=Image.ADAPTIVE, colors=255) for im in imgs]
        pal[0].save(gif, save_all=True, append_images=pal[1:], duration=durations, loop=0, disposal=1)
    imgs[0].save(webp, save_all=True, append_images=imgs[1:], duration=round(ms), loop=0, quality=80, method=4)
    pick = [imgs[i] for i in range(0, len(imgs), max(1, len(imgs) // 8))][:8]
    tw, th = pick[0].width, pick[0].height
    s = Image.new('RGB', (tw * 4, th * ((len(pick) + 3) // 4)), (20, 20, 20))
    for i, im in enumerate(pick):
        s.paste(im, ((i % 4) * tw, (i // 4) * th))
    s.save(sheet)
    return {'webp': str(webp), 'webp_mb': round(webp.stat().st_size / 1e6, 1),
            'gif': str(gif) if want_gif else None, 'gif_mb': round(gif.stat().st_size / 1e6, 1) if want_gif else None, 'sheet': str(sheet),
            'frames': len(imgs), 'size': f'{imgs[0].width}x{imgs[0].height}', 'fps': round(60 / every, 1)}


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('scene', choices=sorted(SCENES))
    ap.add_argument('--class', dest='cls', default='Sword')
    ap.add_argument('--level', type=int, default=None, help='0 Wald (3D), 1 Tempel (3D), 2 Versunkener Tempel (3D), 3 Burg Nebelgrat (3D); default 0, w3gates 2')
    ap.add_argument('--spell', default='LIGHTNING')
    ap.add_argument('--spell-level', type=int, default=9)
    ap.add_argument('--boss', default='storm_warden')
    ap.add_argument('--minute', type=int, default=None, help='minute of the run (horde, boss scenes; default 10). w3tour: 0 (default) no horde, N horde and boss of that minute')
    ap.add_argument('--ability', type=int, default=-1, help='boss: force ability 1-9 (dragon: 1 beam, 2 arc, 3 stomp ...)')
    ap.add_argument('--orbit', type=int, default=300, help='boss: radius the scripted player circles at (140 provokes bite and tail sweep)')
    ap.add_argument('--boss-hp', type=float, default=1.0, help='boss: start HP fraction (phase 2 below .75, phase 3 below .5)')
    ap.add_argument('--element', type=int, default=-1, help='elemental weapon core of the class: 0 fire, 1 ice, 2 lightning (-1 plain weapon)')
    ap.add_argument('--element2', type=int, default=-1, help='element of the second large node (hits 4-6), as --element')
    ap.add_argument('--passives', type=int, default=0, help='level 1-9 of the passives Splitterschild, Hirschgeist and Lichtfee (0 = none)')
    ap.add_argument('--learn', default='', help='combat: an active ability the hero carries at --spell-level and casts on his own (reactions, 05.12.2026)')
    ap.add_argument('--build', default='', help='ids of the abilities the hero carries at --spell-level, comma separated (actives and passives; K78)')
    ap.add_argument('--fuse', action='store_true', help='with --build: take the fusion the game offers (two actives of different elements at level 9)')
    ap.add_argument('--patch', action='append', default=[], help='REGEX=>TEXT, applied to every GML file of the copy: variants for concept pictures (K78), repeatable')
    ap.add_argument('--swap', action='append', default=[], help='REL=FILE: a file of the copy (e.g. a shader) replaced by FILE, for variants in concept pictures, repeatable')
    ap.add_argument('--hits', type=int, default=0, help='combat/walk: auto hits unlocked through the large talent nodes (3, 6 or 9; 0 = as in a new run)')
    for k in ('start', 'frames', 'every'):
        ap.add_argument('--' + k, type=int)
    ap.add_argument('--classic', action='store_true', help='the class in its classic look instead of the new one (K77)')
    ap.add_argument('--crop')
    ap.add_argument('--scale', type=float)
    ap.add_argument('--gif', action='store_true', help='also write a (large) GIF')
    ap.add_argument('--at', default='', help='X,Y: the scene plays at this place of the level instead of the start (walk, combat, spell, horde)')
    ap.add_argument('--full', action='store_true', help='3D level: frames in the full output resolution (sharp world, slow); default is the size of the pixel layer')
    a = ap.parse_args()
    cfg = dict(SCENES[a.scene])
    for k in ('start', 'frames', 'every', 'crop', 'scale'):
        if getattr(a, k) is not None:
            cfg[k] = getattr(a, k)
    if a.scene == 'ownsheet' and a.frames is None:
        cfg['frames'] = 4 * len(own_sheet(a.ability if a.ability > 0 else 407))  # four moments each; a form has seven or eight abilities of its own
    cls = CLASSES.get(a.cls.lower(), a.cls)
    at = [int(v) for v in a.at.split(',')] if a.at else [-1, -1]
    if a.minute is None:
        a.minute = 0 if a.scene == 'w3tour' else 10
    if a.scene == 'w3tour':
        a.level = 3 if a.level == 3 else 2  # the tour of the sunken temple, or of the castle with --level 3
    if a.level is None:
        a.level = 2 if a.scene == 'w3gates' else 0  # the gates: the sunken temple unless a level is named
    macros = {'SC_SCENE': f'"{a.scene}"', 'SC_CLASS': f'"{cls}"', 'SC_LEVEL_INDEX': a.level, 'SC_SPELL': spell_id(a.spell),
              'SC_SPELL_LEVEL': max(1, min(9, a.spell_level)), 'SC_BOSS': f'"{a.boss}"', 'SC_MINUTE': a.minute, 'SC_ABILITY': a.ability, 'SC_BOSS_HP': a.boss_hp, 'SC_ORBIT': a.orbit, 'SC_ELEMENT': a.element, 'SC_ELEMENT2': a.element2, 'SC_LEARN': spell_id(a.learn) if a.learn else 0, 'SC_PASSIVES': max(0, min(9, a.passives)), 'SC_HITS': a.hits,
              'SC_BUILD': '[' + ','.join(str(spell_id(s)) for s in a.build.split(',') if s) + ']', 'SC_FUSE': 1 if a.fuse else 0,
              'SC_CLASSIC': 1 if a.classic else 0,
              'SC_FULL': 1 if a.full else 0, 'SC_AT_X': at[0], 'SC_AT_Y': at[1], 'SC_START': cfg['start'], 'SC_FRAMES': cfg['frames'], 'SC_EVERY': max(1, cfg['every'])}
    base = Path(os.environ['LOCALAPPDATA']) / 'FirstGame-Tests' / 'scene'
    base.mkdir(parents=True, exist_ok=True)
    harness = base / f'_harness_{a.scene}_{os.getpid()}.gml'  # per process: two recordings at once (two working copies) shared one file and mixed their macros
    harness.write_text(''.join(f'#macro {k} {v}\n' for k, v in macros.items()) +
                       (ROOT / 'tests/scene_harness.gml').read_text(encoding='utf-8-sig'), encoding='utf-8')
    total = 21 + cfg['start'] + cfg['frames'] * max(1, cfg['every'])
    runner.SUITES['scene'] = (str(harness), 'sc', 'SCENE', 'FirstGameScene', cfg.get('timeout', 240 + total // 2))
    runner.EXTRA_REPLACEMENTS = [(r'\bdelta_time\b', '16667')]
    for patch in a.patch:
        runner.EXTRA_REPLACEMENTS.append(tuple(patch.split('=>', 1)))
    runner.EXTRA_FILES = dict(s.split('=', 1) for s in a.swap)
    if a.scene == 'skillbook':
        runner.EXTRA_REPLACEMENTS.append((r'(?=vertex_submit\(_k\.mesh\[)', 'if(variable_global_exists("sc_expected") && global.sc_expected==_k.row.sid)global.sc_seen[$ string(_k.row.sid)]=true; '))
    sys.argv = ['run_native_harness.py', 'scene']
    started = time.time()
    try:
        runner.main()
    except SystemExit:
        pass
    report = ROOT / 'tests/reports/scene-harness-result.json'
    result = json.loads(report.read_text(encoding='utf-8')) if report.exists() else {}
    report.unlink(missing_ok=True)
    harness.unlink(missing_ok=True)
    work = Path(result.get('logs', ''))
    frames = sorted(p for p in work.glob('[0-9][0-9][0-9][0-9].png')) if work.is_dir() else []
    if a.scene == 'skillbook' and len(frames) == 120:
        ids = result['metrics']['ids']
        paths = skill_pages(frames, work, cfg['crop'], ids)
        print(json.dumps(dict(scene=a.scene, status='PASS' if result['passed'] else 'FAIL',
                              missed=result['failures'], pages=paths), indent=2))
        raise SystemExit(0 if result['passed'] else 1)
    if a.scene == 'techrx' and a.ability == 72 and (not result.get('passed') or len(frames) != 48):
        print(json.dumps(dict(scene=a.scene, status='FAIL', frames=len(frames), missed=result.get('failures')), indent=2))
        raise SystemExit(1)
    if a.scene in ('skill3d', 'skillbook') and (not result.get('passed') or len(frames) != cfg['frames']):
        print(json.dumps({'scene': a.scene, 'status': 'FAIL', 'reason': 'missing impact or incomplete recording', 'result': result}, indent=2))
        raise SystemExit(1)
    if not frames:
        print(json.dumps({'scene': a.scene, 'status': 'FAIL', 'reason': 'no frames', 'result': result}, indent=2))
        raise SystemExit(1)
    if a.scene == 'dragonult':
        metrics = result.get('metrics') or {}
        info = ult_film(frames, work, metrics.get('shots', []))
        info['says'] = metrics.get('says', [])
        for p in frames:
            p.unlink()
        info.update(scene=a.scene, seconds=round(time.time() - started), status='PASS', exceptions=result.get('exceptions'))
        print(json.dumps(info, indent=2, ensure_ascii=False))
        return
    if a.scene == 'dragonfilm':
        metrics = result.get('metrics') or {}
        info = film_sheet(frames, work, metrics.get('shots', []))
        for p in frames:
            p.unlink()
        info.update(scene=a.scene, seconds=round(time.time() - started), status='PASS', exceptions=result.get('exceptions'))
        print(json.dumps(info, indent=2, ensure_ascii=False))
        return
    if a.scene in ('dragonsheet', 'techplate', 'techbook', 'techrx', 'techboss', 'techfoe', 'techmini', 'w3tour', 'w3gates'):
        metrics = result.get('metrics') or {}
        info = dragon_sheet(frames, work, metrics.get('shots', []))
        info['fights'] = metrics.get('fights', [])
        for p in frames:
            p.unlink()
        info.update(scene=a.scene, seconds=round(time.time() - started), status='PASS', exceptions=result.get('exceptions'))
        print(json.dumps(info, indent=2, ensure_ascii=False))
        return
    info = assemble(frames, work, cfg['crop'], cfg['scale'], max(1, cfg['every']), a.gif)
    if a.scene == 'skill3d':
        info['first_impacts'] = result['metrics']['first_impacts']
    if a.scene == 'spellsheet':
        info['spellsheet'] = spell_grid(frames, work, cfg['crop'], max(1, min(9, a.spell_level)))
    if a.scene == 'formsheet':
        els = ['Feuer', 'Eis', 'Blitz', 'Wind', 'Erde', 'Licht', 'Dunkel']
        info['formsheet'] = spell_grid(frames, work, cfg['crop'], max(1, min(9, a.spell_level)), FORM_SHEET, 'formsheet',
                                       ' ' + (els[a.element] if 0 <= a.element < 7 else 'Stahl'))
    if a.scene == 'ownsheet':
        form = a.ability if a.ability > 0 else 407
        info['ownsheet'] = spell_grid(frames, work, cfg['crop'], max(1, min(9, a.spell_level)), own_sheet(form), 'ownsheet', per=4, cols=1, shrink=1)
    for p in frames:
        p.unlink()
    info.update(scene=a.scene, macros=macros, seconds=round(time.time() - started), status='PASS', exceptions=result.get('exceptions'))
    print(json.dumps(info, indent=2))
    from clean_test_artifacts import clean
    clean(quiet=True)


if __name__ == '__main__':
    main()
