"""Scene recorder: plays one fixed scene in an isolated native build and writes an animated WebP (optionally GIF) plus a
contact sheet to %LOCALAPPDATA%/FirstGame-Tests/scene/<stamp>/. delta_time is fixed at 60 Hz in the copy, so every
saved frame is exactly one game frame (saving PNGs slows the game, the film does not).

  python tests/tools/record_scene.py walk   [--class Sword|Mage|Ranger] [--level 0|1|2]
  python tests/tools/record_scene.py combat [--class ...] [--level ...]
  python tests/tools/record_scene.py spell  --spell LIGHTNING [--spell-level 1..9]
  python tests/tools/record_scene.py boss   [--boss storm_warden|twins|behemoth] [--ability N]
  python tests/tools/record_scene.py horde  [--minute 10]
  python tests/tools/record_scene.py dragonsheet [--class ...]   every dragon attack in four moments (pictures in
         <work>/dragon, overview dragon_sheet_*.png) and four timed 60 s fights (damage per second, time to kill)
  python tests/tools/record_scene.py dragonfilm   films of the dragon attacks with depth effects (film_*.webp, film_sheet.png)
  python tests/tools/record_scene.py dragonult    the dragon's written fight in five minutes (ultimate_zeitraffer.webp, ultimate_sheet.png)
  python tests/tools/record_scene.py hd2d [--boss behemoth]   HD-2D probe: the same moment today (pixel) and in the probe,
         composed at 1920x1080 (calm forest also 2560x1440); vergleich_*.png (side by side) and ausschnitt_*.png (1:1 crops)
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
    'spell': dict(start=0, frames=150, every=2, crop='560x315', scale=2.0),
    'boss': dict(start=90, frames=180, every=2, crop='0', scale=1.0),
    'horde': dict(start=60, frames=150, every=2, crop='0', scale=1.0),
    # forest world progression in fast motion (--minute = time factor): closing forest, thorns, way, temple court, boss
    'world': dict(start=0, frames=200, every=8, crop='0', scale=1.0),
    # all 18 active spells at --spell-level in one build: 3 frames each (0.25 / 0.75 / 1.25 s after the cast)
    'spellsheet': dict(start=20, frames=54, every=30, crop='560x315', scale=1.0),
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
    'techboss': dict(start=0, frames=60, every=1, crop='0', scale=1.0, timeout=1200),
    # K46: the nine abilities of the main boss of --minute (10 Sumpfbehemoth, 20 Zwillingshexen), four moments each
    'techfoe': dict(start=0, frames=60, every=1, crop='0', scale=1.0, timeout=1200),
    # K46: the three minibosses on their own rotation, a picture every 40 frames
    'techmini': dict(start=0, frames=60, every=1, crop='0', scale=1.0, timeout=900),
    # HD-2D probe (user order 04.12.2026): pairs of the same moment, pixel today and the probe; ends itself
    'hd2d': dict(start=0, frames=1, every=1, crop='0', scale=1.0, timeout=900),
}


def hd2d_sheet(work: Path, shots: list[dict]) -> dict:
    """Comparison pictures of the hd2d scene: per moment the whole picture side by side (both halved with the same box
    filter) and a 1:1 crop around the hero (the true detail at 1080p and, where taken, 1440p). Left today, right the probe."""
    from PIL import ImageDraw, ImageFont
    try:
        font = ImageFont.truetype('C:/Windows/Fonts/arial.ttf', 26)
    except OSError:
        font = ImageFont.load_default()
    out = {}

    def pair(left: Image.Image, right: Image.Image, title: str, path: Path):
        bar = 44
        sheet = Image.new('RGB', (left.width + right.width + 8, max(left.height, right.height) + bar), (16, 16, 18))
        sheet.paste(left, (0, bar)); sheet.paste(right, (left.width + 8, bar))
        d = ImageDraw.Draw(sheet)
        d.text((12, 8), 'heute (Pixel) - ' + title, fill=(240, 228, 190), font=font)
        d.text((left.width + 20, 8), 'Probe (HD-2D) - ' + title, fill=(170, 220, 255), font=font)
        sheet.save(path)
        out[path.stem] = str(path)

    for shot in shots:
        name = shot['name']
        for suffix, size, label in (('', (1920, 1080), '1080p'), ('1440', (2560, 1440), '1440p')):
            a, b = work / f'hd2d_{name}_pixel{suffix}.png', work / f'hd2d_{name}_hd{suffix}.png'
            if not (a.exists() and b.exists()):
                continue
            pa, pb = Image.open(a).convert('RGB'), Image.open(b).convert('RGB')
            if not suffix:  # whole picture, both halved the same way
                half = (pa.width // 2, pa.height // 2)
                pair(pa.resize(half, Image.BOX), pb.resize(half, Image.BOX), f'{name}, ganzes Bild (verkleinert)', work / f'vergleich_{name}.png')
            cw, ch = (720, 540) if not suffix else (960, 720)
            cx = int(shot.get('x', .5) * pa.width); cy = int(shot.get('y', .5) * pa.height)
            x0 = max(0, min(pa.width - cw, cx - cw // 2)); y0 = max(0, min(pa.height - ch, cy - ch // 2))
            box = (x0, y0, x0 + cw, y0 + ch)
            pair(pa.crop(box), pb.crop(box), f'{name}, Ausschnitt 1:1 {label}', work / f'ausschnitt_{name}{suffix}.png')
    return out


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


def spell_grid(frames: list[Path], out: Path, crop: str, level: int) -> str:
    """Labelled grid for the spellsheet scene: one row per two spells, three moments each (ids 101-118)."""
    from PIL import ImageDraw
    w, h = (int(v) for v in crop.split('x'))
    tw, th = w // 2, h // 2
    sheet = Image.new('RGB', (tw * 6, (th + 14) * 9), (20, 20, 20))
    d = ImageDraw.Draw(sheet)
    for i, p in enumerate(frames[:54]):
        im = Image.open(p).convert('RGB')
        x0, y0 = max(0, (im.width - w) // 2), max(0, (im.height - h) // 2)
        im = im.crop((x0, y0, x0 + w, y0 + h)).resize((tw, th), Image.NEAREST)
        k, m = i // 3, i % 3
        x, y = ((k % 2) * 3 + m) * tw, (k // 2) * (th + 14)
        sheet.paste(im, (x, y + 14))
        if m == 0:
            d.text((x + 3, y + 1), f'{101 + k} {SPELL_NAMES[k]} L{level}', fill=(240, 220, 150))
    p = out / 'spellsheet.png'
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
            w, h = (int(v) for v in crop.lower().split('x'))
            x0, y0 = max(0, (im.width - w) // 2), max(0, (im.height - h) // 2)
            im = im.crop((x0, y0, x0 + min(w, im.width), y0 + min(h, im.height)))
        if scale != 1.0:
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
    ap.add_argument('--level', type=int, default=0, help='0 Wald, 1 Sumpf, 2 Aschenfrost')
    ap.add_argument('--spell', default='LIGHTNING')
    ap.add_argument('--spell-level', type=int, default=9)
    ap.add_argument('--boss', default='storm_warden')
    ap.add_argument('--minute', type=int, default=10)
    ap.add_argument('--ability', type=int, default=-1, help='boss: force ability 1-9 (dragon: 1 beam, 2 arc, 3 stomp ...)')
    ap.add_argument('--orbit', type=int, default=300, help='boss: radius the scripted player circles at (140 provokes bite and tail sweep)')
    ap.add_argument('--boss-hp', type=float, default=1.0, help='boss: start HP fraction (phase 2 below .75, phase 3 below .5)')
    ap.add_argument('--element', type=int, default=-1, help='elemental weapon core of the class: 0 fire, 1 ice, 2 lightning (-1 plain weapon)')
    ap.add_argument('--element2', type=int, default=-1, help='element of the second large node (hits 4-6), as --element')
    ap.add_argument('--passives', type=int, default=0, help='level 1-9 of the passives Splitterschild, Hirschgeist and Lichtfee (0 = none)')
    ap.add_argument('--learn', default='', help='combat: an active ability the hero carries at --spell-level and casts on his own (reactions, 05.12.2026)')
    ap.add_argument('--hits', type=int, default=0, help='combat/walk: auto hits unlocked through the large talent nodes (3, 6 or 9; 0 = as in a new run)')
    for k in ('start', 'frames', 'every'):
        ap.add_argument('--' + k, type=int)
    ap.add_argument('--crop')
    ap.add_argument('--scale', type=float)
    ap.add_argument('--gif', action='store_true', help='also write a (large) GIF')
    a = ap.parse_args()
    cfg = dict(SCENES[a.scene])
    for k in ('start', 'frames', 'every', 'crop', 'scale'):
        if getattr(a, k) is not None:
            cfg[k] = getattr(a, k)
    cls = CLASSES.get(a.cls.lower(), a.cls)
    macros = {'SC_SCENE': f'"{a.scene}"', 'SC_CLASS': f'"{cls}"', 'SC_LEVEL_INDEX': a.level, 'SC_SPELL': spell_id(a.spell),
              'SC_SPELL_LEVEL': max(1, min(9, a.spell_level)), 'SC_BOSS': f'"{a.boss}"', 'SC_MINUTE': a.minute, 'SC_ABILITY': a.ability, 'SC_BOSS_HP': a.boss_hp, 'SC_ORBIT': a.orbit, 'SC_ELEMENT': a.element, 'SC_ELEMENT2': a.element2, 'SC_LEARN': spell_id(a.learn) if a.learn else 0, 'SC_PASSIVES': max(0, min(9, a.passives)), 'SC_HITS': a.hits,
              'SC_START': cfg['start'], 'SC_FRAMES': cfg['frames'], 'SC_EVERY': max(1, cfg['every'])}
    base = Path(os.environ['LOCALAPPDATA']) / 'FirstGame-Tests' / 'scene'
    base.mkdir(parents=True, exist_ok=True)
    harness = base / f'_harness_{a.scene}.gml'
    harness.write_text(''.join(f'#macro {k} {v}\n' for k, v in macros.items()) +
                       (ROOT / 'tests/scene_harness.gml').read_text(encoding='utf-8-sig'), encoding='utf-8')
    total = 21 + cfg['start'] + cfg['frames'] * max(1, cfg['every'])
    runner.SUITES['scene'] = (str(harness), 'sc', 'SCENE', 'FirstGameScene', cfg.get('timeout', 240 + total // 2))
    runner.EXTRA_REPLACEMENTS = [(r'\bdelta_time\b', '16667')]
    if a.scene == 'hd2d':  # the scene freezes the world for a pair: frame time and clock come from the harness
        runner.EXTRA_REPLACEMENTS = [(r'\bdelta_time\b', '(variable_global_exists("sc_dt") ? global.sc_dt : 16667)'),
                                     (r'\bcurrent_time\b', '(variable_global_exists("sc_now") ? global.sc_now : current_time)')]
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
    if a.scene == 'hd2d':
        metrics = result.get('metrics') or {}
        shots = metrics.get('shots', [])
        info = {'pictures': hd2d_sheet(work, shots) if work.is_dir() else {}, 'shots': shots}
        ok = bool(info['pictures'])
        info.update(scene=a.scene, boss=a.boss, seconds=round(time.time() - started), status='PASS' if ok else 'FAIL', exceptions=result.get('exceptions'), work=str(work))
        print(json.dumps(info, indent=2, ensure_ascii=False))
        if not ok:
            raise SystemExit(1)
        return
    frames = sorted(p for p in work.glob('[0-9][0-9][0-9][0-9].png')) if work.is_dir() else []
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
    if a.scene in ('dragonsheet', 'techplate', 'techbook', 'techboss', 'techfoe', 'techmini'):
        metrics = result.get('metrics') or {}
        info = dragon_sheet(frames, work, metrics.get('shots', []))
        info['fights'] = metrics.get('fights', [])
        for p in frames:
            p.unlink()
        info.update(scene=a.scene, seconds=round(time.time() - started), status='PASS', exceptions=result.get('exceptions'))
        print(json.dumps(info, indent=2, ensure_ascii=False))
        return
    info = assemble(frames, work, cfg['crop'], cfg['scale'], max(1, cfg['every']), a.gif)
    if a.scene == 'spellsheet':
        info['spellsheet'] = spell_grid(frames, work, cfg['crop'], max(1, min(9, a.spell_level)))
    for p in frames:
        p.unlink()
    info.update(scene=a.scene, macros=macros, seconds=round(time.time() - started), status='PASS', exceptions=result.get('exceptions'))
    print(json.dumps(info, indent=2))
    from clean_test_artifacts import clean
    clean(quiet=True)


if __name__ == '__main__':
    main()
