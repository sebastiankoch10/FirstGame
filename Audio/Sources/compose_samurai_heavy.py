"""Sounds of the heavy hits (user order 07.12.2026, package B): the Samurai's sword in three layers and the heavy strike
of the enemies. Deterministic synthesis with numpy/scipy (filtered noise, inharmonic metal partials, pitch-dropping
sines), no samples, no external service.

  python Audio/Sources/compose_samurai_heavy.py [--check]

Cues (Audio/<Category>/<cue>.wav, GameMaker sound sounds/sfx_fg_<cue>/, entry in Audio/manifest.json; new sounds are
registered in FirstGame.yyp and loaded by name in fg_audio_bank, list "heavy hits of 07.12.2026"):
  heavy_swing    the swing of the blade: air torn open, low and long (heavier than sword_swing)
  heavy_hit      the bite: a hard click, a short metal ring and a deep thud; once per cut, not per enemy struck
  heavy_ring     the finisher (hits 3, 6, 9, the counter): a deep boom and a long ringing blade
  heavy_warn     an enemy readies its heavy strike: a blade drawn bright and rising, a low growl under it
  heavy_slam     the enemy's heavy strike lands on the ground: thud and gravel
  heavy_counter  a perfect dodge of a heavy strike: a clear double ping, the counter is ready

Rule of the design (docs/Design/Fähigkeiten, VFX & Audio.md 5): heavy attacks sound deep and long, the warning is a
tone of its own that comes with the picture of the warning. Unlike the 8-bit cues of compose_cues_2026_12.py these
are fuller (the music moved to believable instruments on 06.12.2026); levels stay in the range of the other weapons.
First versions of the agent (the user allowed own sounds for this order); Codex may replace single cues, the names
stay. --check renders the cues and prints length, peak and RMS without writing anything.
"""
from pathlib import Path
import hashlib, json, math, struct, sys, wave

import numpy as np
from scipy import signal

sys.path.insert(0, str(Path.home() / 'AppData/Local/pipx/pipx/venvs/gms-mcp/Lib/site-packages'))
ROOT = Path(__file__).resolve().parents[2]
RATE = 32000


def t_axis(d):
    return np.arange(int(round(d * RATE))) / RATE


def noise(n, seed):
    return np.random.default_rng(seed).standard_normal(n)


def band(x, lo, hi, order=2):
    sos = signal.butter(order, [lo, hi], btype='bandpass', fs=RATE, output='sos')
    return signal.sosfilt(sos, x)


def low(x, hz, order=2):
    return signal.sosfilt(signal.butter(order, hz, btype='lowpass', fs=RATE, output='sos'), x)


def high(x, hz, order=2):
    return signal.sosfilt(signal.butter(order, hz, btype='highpass', fs=RATE, output='sos'), x)


def env_ad(t, att, dec):
    """Linear attack, exponential decay (time constant dec)."""
    a = np.clip(t / max(att, 1e-4), 0, 1)
    return a * np.exp(-np.maximum(0, t - att) / dec)


def drop_sine(t, f0, f1, k):
    """Sine whose pitch falls from f0 towards f1 with rate k (1/s)."""
    f = f1 + (f0 - f1) * np.exp(-k * t)
    return np.sin(2 * np.pi * np.cumsum(f) / RATE)


def metal(t, f, partials, decays, amps, seed=0):
    """Inharmonic partials of a struck blade; slight detune per partial gives a slow beat."""
    rng = np.random.default_rng(seed)
    out = np.zeros_like(t)
    for p, d, a in zip(partials, decays, amps):
        det = 1 + rng.uniform(-.003, .003)
        out += a * np.sin(2 * np.pi * f * p * det * t + rng.uniform(0, 6.28)) * np.exp(-t / d)
    return out


def swept_band(x, centres, q=3.0, block=256):
    """Band-pass noise whose centre follows `centres` (one value per sample), block by block with continuous state."""
    out = np.zeros_like(x)
    zi = None
    for s in range(0, len(x), block):
        c = float(np.mean(centres[s:s + block]))
        bw = c / q
        sos = signal.butter(2, [max(40, c - bw / 2), min(RATE / 2 - 100, c + bw / 2)], btype='bandpass', fs=RATE, output='sos')
        if zi is None:
            zi = np.zeros((sos.shape[0], 2))
        out[s:s + block], zi = signal.sosfilt(sos, x[s:s + block], zi=zi)
    return out


# ------------------------------------------------------------------ cues
def heavy_swing():
    t = t_axis(.42)
    shape = np.interp(t, [0, .10, .19, .30, .42], [0, .35, 1, .3, 0]) ** 1.4  # rises with the blade, peaks at the cut
    centre = np.interp(t, [0, .19, .42], [380, 1250, 520])
    air = swept_band(noise(len(t), 11), centre, q=2.2) * shape
    body = drop_sine(t, 120, 62, 6) * np.interp(t, [0, .17, .24, .42], [0, .5, .25, 0]) * .35  # the weight behind it
    return air + body


def heavy_hit():
    t = t_axis(.48)
    click = high(noise(len(t), 21), 2500) * env_ad(t, .0005, .006) * .9
    bite = metal(t, 610, [1, 2.76, 5.40, 8.93], [.09, .06, .035, .02], [.6, .45, .3, .15], seed=3)
    thud = drop_sine(t, 118, 48, 14) * env_ad(t, .002, .11) * 1.1
    crunch = low(noise(len(t), 22), 900) * env_ad(t, .001, .035) * .8
    return click + bite * .7 + thud + crunch


def heavy_ring():
    t = t_axis(1.25)
    boom = drop_sine(t, 92, 38, 4.5) * env_ad(t, .004, .34) * 1.2
    ring = metal(t, 830, [1, 2.0, 2.93, 4.18, 5.42], [.75, .5, .32, .2, .12], [.55, .3, .28, .16, .1], seed=7)
    hiss = band(noise(len(t), 31), 2500, 7000) * env_ad(t, .001, .05) * .35
    shimmer = metal(t, 1660, [1, 1.006], [.45, .45], [.12, .12], seed=8)  # the slow beat of a long blade
    return boom + ring * .75 + hiss + shimmer


def heavy_warn():
    t = t_axis(.62)
    f = np.interp(t, [0, .45, .62], [1500, 2450, 2500])
    draw = np.sin(2 * np.pi * np.cumsum(f) / RATE) * np.interp(t, [0, .05, .42, .62], [0, .55, .8, 0])
    scrape = band(noise(len(t), 41), 3000, 6500) * np.interp(t, [0, .05, .40, .55], [0, .5, .35, 0]) * .6
    growl = np.sin(2 * np.pi * 62 * t + 2.5 * np.sin(2 * np.pi * 7 * t)) * np.interp(t, [0, .1, .5, .62], [0, .6, .45, 0]) * .55
    return draw * .55 + scrape + growl


def heavy_slam():
    t = t_axis(.55)
    thud = drop_sine(t, 85, 34, 9) * env_ad(t, .003, .16) * 1.3
    gravel = low(noise(len(t), 51), 1400) * env_ad(t, .002, .09) * .9
    crack = high(noise(len(t), 52), 1800) * env_ad(t, .0008, .012) * .5
    return thud + gravel + crack


def heavy_counter():
    t = t_axis(.70)
    p1 = metal(t, 1320, [1, 2.76], [.28, .12], [.7, .2], seed=61)
    t2 = np.maximum(0, t - .085)
    p2 = metal(t2, 1980, [1, 2.76], [.32, .12], [.7, .2], seed=62) * (t >= .085)
    air = band(noise(len(t), 63), 900, 3200) * np.interp(t, [0, .03, .2, .4], [0, .3, .1, 0])
    return p1 + p2 + air


CUES = {  # name: (category, function, peak)
    'heavy_swing': ('Weapons', heavy_swing, .50),
    'heavy_hit': ('Weapons', heavy_hit, .62),
    'heavy_ring': ('Weapons', heavy_ring, .58),
    'heavy_warn': ('Enemies', heavy_warn, .52),
    'heavy_slam': ('Enemies', heavy_slam, .58),
    'heavy_counter': ('Weapons', heavy_counter, .50),
}


def render(name):
    _cat, fn, peak = CUES[name]
    v = np.asarray(fn(), dtype=np.float64)
    v = np.tanh(v * 1.2)  # a soft limit gives weight without clipping
    v /= max(1e-9, np.max(np.abs(v)))
    fade = min(len(v), 160)
    v[-fade:] *= np.linspace(1, 0, fade)  # no click at the end
    return np.round(np.clip(v, -1, 1) * peak * 32767).astype(np.int16)


def main():
    if '--check' in sys.argv:
        for name in CUES:
            s = render(name).astype(np.float64) / 32768
            print(f'{name}: {len(s) / RATE:.3f} s, peak {np.max(np.abs(s)):.2f}, rms {math.sqrt(np.mean(s * s)):.3f}')
        return
    from gms_helpers.gm_json import loads, dumps
    from gms_helpers.asset_types.media import SoundAsset
    project = loads((ROOT / 'FirstGame.yyp').read_text(encoding='utf-8'))
    manifest = json.loads((ROOT / 'Audio/manifest.json').read_text(encoding='utf-8'))
    for name, (category, _fn, _p) in CUES.items():
        samples = render(name)
        path = ROOT / f'Audio/{category}/{name}.wav'
        path.parent.mkdir(parents=True, exist_ok=True)
        with wave.open(str(path), 'wb') as f:
            f.setnchannels(1); f.setsampwidth(2); f.setframerate(RATE)
            f.writeframes(samples.tobytes())
        res = 'sfx_fg_' + name
        folder = ROOT / 'sounds' / res
        folder.mkdir(exist_ok=True)
        (folder / (res + '.wav')).write_bytes(path.read_bytes())
        yy = folder / (res + '.yy')
        if yy.exists():
            d = loads(yy.read_text(encoding='utf-8'))
        else:
            d = SoundAsset().create_yy_data(res, f'folders/Audio/{category}.yy', sample_rate=RATE, format=2)
            d.update(channelFormat=0, compression=0, preload=True)
        d['duration'] = len(samples) / RATE
        yy.write_text(dumps(d), encoding='utf-8')
        if not any(r['id']['name'] == res for r in project['resources']):
            project['resources'].append({'id': {'name': res, 'path': f'sounds/{res}/{res}.yy'}})
        s = samples.astype(np.float64) / 32768
        entry = dict(file=str(path.relative_to(ROOT)).replace('\\', '/'), category=category, rate=RATE, channels=1, frames=len(samples),
                     seconds=len(samples) / RATE, peak=float(np.max(np.abs(s))), rms=float(math.sqrt(np.mean(s * s))),
                     sha256=hashlib.sha256(path.read_bytes()).hexdigest(), loop=False,
                     status='original procedural SFX (compose_samurai_heavy.py)', resource=res)
        manifest['files'] = [r for r in manifest['files'] if r['file'] != entry['file']] + [entry]
    project['resources'].sort(key=lambda r: r['id']['name'].lower())
    (ROOT / 'FirstGame.yyp').write_text(dumps(project), encoding='utf-8')
    (ROOT / 'Audio/manifest.json').write_text(json.dumps(manifest, indent=2) + '\n', encoding='utf-8')
    print('Generated', len(CUES), 'cues')


if __name__ == '__main__':
    main()
