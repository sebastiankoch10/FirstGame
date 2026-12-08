"""Sounds of the hydra (user order 07.12.2026: a boss "ohne Codex, mach alles selbst", Boss-Design E4, part 2): water,
heads and the three elements of its attacks. Deterministic synthesis with numpy/scipy (filtered noise, pitch-dropping
sines, short bubble blips, detuned voices), no samples, no external service. Helpers from compose_samurai_heavy.py.

  python Audio/Sources/compose_hydra.py [--check]

Cues (Audio/Bosses/<cue>.wav, GameMaker sound sounds/sfx_fg_<cue>/, entry in Audio/manifest.json; registered in
FirstGame.yyp and loaded by name in fg_audio_bank, list "hydra of 07.12.2026"):
  hydra_rise     a head lifts out of the water and locks on: water runs off, a low hum
  hydra_slam     a head strikes the floor: wet thud and splash
  hydra_ice      ice bursts from the ground: cracking crystal and a cold ring
  hydra_bolt     lightning strikes: a crack and a short buzz
  hydra_dark     darkness bursts: a deep whoosh that falls away
  hydra_dive     heads dive at the edge: big splash with bubbles
  hydra_swell    the water at the edge swells: a rising rumble (warning of the ring wave)
  hydra_wave     the ring wave rolls in and breaks
  hydra_bubble   water bubbles out of the floor (warning of geyser and checkerboard)
  hydra_geyser   the geyser erupts
  hydra_burst    the cells of the checkerboard burst together
  hydra_charge   two heads draw breath (warning of the cross breath)
  hydra_beam     the breath streams
  hydra_hiss     a head coils back for the heavy bite: hiss and growl
  hydra_bite     the jaws snap shut on the floor
  hydra_roar     the heads roar together
  hydra_mist     the dark head exhales its mist
  hydra_flood    the flood rises

Rule of the design (docs/Design/Fähigkeiten, VFX & Audio.md 5): the warning is a sound of its own that comes with its
picture, heavy hits sound deep and long; levels stay in the range of the other bosses. First versions of the agent;
the names stay if single cues are replaced. --check renders the cues and prints length, peak and RMS without writing.
"""
from pathlib import Path
import hashlib, json, math, sys, wave

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path.home() / 'AppData/Local/pipx/pipx/venvs/gms-mcp/Lib/site-packages'))
from compose_samurai_heavy import RATE, t_axis, noise, band, low, high, env_ad, drop_sine, metal, swept_band  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]


def blips(t, n, f0, f1, seed, t0=0.0, t1=None, dens=1.0, dur=.04):
    """Bubble pops: short sines whose pitch rises, at random times (denser towards the end when dens > 1)."""
    rng = np.random.default_rng(seed)
    out = np.zeros_like(t)
    t1 = t[-1] if t1 is None else t1
    for _ in range(n):
        at = t0 + (t1 - t0) * rng.random() ** (1 / dens)
        f = rng.uniform(f0, f1)
        tt = t - at
        m = (tt >= 0) & (tt < dur)
        ff = f * (1 + 1.4 * np.clip(tt[m] / dur, 0, 1))
        out[m] += np.sin(2 * np.pi * np.cumsum(ff) / RATE) * np.exp(-tt[m] / (dur * .35)) * rng.uniform(.4, 1)
    return out


def voice(t, f, vib, seed):
    """A rough voice: a sawtooth with vibrato and a little pitch wander."""
    rng = np.random.default_rng(seed)
    wander = np.cumsum(rng.standard_normal(len(t))) / RATE * 4
    ff = f * (1 + .02 * np.sin(2 * np.pi * vib * t) + .01 * wander)
    ph = np.cumsum(ff) / RATE
    return 2 * (ph - np.floor(ph + .5))


# ------------------------------------------------------------------ cues
def hydra_rise():
    t = t_axis(.85)
    run = band(noise(len(t), 101), 700, 3200) * np.interp(t, [0, .05, .45, .85], [0, .8, .35, 0])
    drops = blips(t, 14, 500, 1300, 102, 0, .8, dur=.03) * .5
    hum = np.sin(2 * np.pi * (62 + 14 * t) * t) * np.interp(t, [0, .3, .85], [0, .5, 0])
    return run * .7 + drops + hum


def hydra_slam():
    t = t_axis(.75)
    thud = drop_sine(t, 92, 34, 10) * env_ad(t, .003, .2) * 1.3
    splash = band(noise(len(t), 111), 400, 4200) * env_ad(t, .002, .16)
    crunch = low(noise(len(t), 112), 900) * env_ad(t, .001, .05) * .7
    return thud + splash * .8 + crunch


def hydra_ice():
    t = t_axis(.8)
    ring = metal(t, 1900, [1, 2.31, 3.72, 5.13], [.25, .16, .1, .06], [.5, .35, .25, .15], seed=121)
    cracks = np.zeros_like(t)
    rng = np.random.default_rng(122)
    for _ in range(9):
        at = rng.uniform(0, .16)
        cracks += high(noise(len(t), int(rng.integers(1000))), 2800) * env_ad(np.maximum(0, t - at), .0005, .008) * (t >= at)
    shimmer = band(noise(len(t), 123), 5000, 9000) * env_ad(t, .01, .25) * .25
    return ring * .7 + cracks * .7 + shimmer


def hydra_bolt():
    t = t_axis(.65)
    crack = high(noise(len(t), 131), 1500) * env_ad(t, .0004, .025) * 1.2
    ph = np.cumsum(108 + 30 * np.random.default_rng(132).standard_normal(len(t)).cumsum() / RATE) / RATE
    buzz = (2 * (ph - np.floor(ph + .5))) * env_ad(t, .002, .18) * .5
    boom = drop_sine(t, 70, 32, 6) * env_ad(t, .004, .25) * .9
    return crack + band(buzz, 80, 2500) + boom


def hydra_dark():
    t = t_axis(.95)
    centre = np.interp(t, [0, .25, .95], [220, 950, 140])
    whoosh = swept_band(noise(len(t), 141), centre, q=1.8) * np.interp(t, [0, .2, .3, .95], [0, .7, 1, 0])
    sub = drop_sine(t, 72, 28, 4) * env_ad(t, .02, .35) * 1.1
    return whoosh + sub


def hydra_dive():
    t = t_axis(.95)
    splash = band(noise(len(t), 151), 300, 5000) * env_ad(t, .004, .22) * 1.1
    tail = blips(t, 22, 280, 900, 152, .08, .9, dens=.6, dur=.05) * .45
    thump = drop_sine(t, 80, 38, 8) * env_ad(t, .003, .12)
    return splash + tail + thump


def hydra_swell():
    t = t_axis(1.3)
    rumble = low(noise(len(t), 161), 180, 4) * np.interp(t, [0, 1.1, 1.3], [0, 1, 0]) * 2.2
    centre = np.interp(t, [0, 1.3], [160, 650])
    rise = swept_band(noise(len(t), 162), centre, q=2.5) * np.interp(t, [0, 1.15, 1.3], [0, .8, 0])
    return rumble + rise * .8


def hydra_wave():
    t = t_axis(1.5)
    centre = np.interp(t, [0, .3, 1.5], [300, 1800, 500])
    roar = swept_band(noise(len(t), 171), centre, q=1.6) * np.interp(t, [0, .3, .5, 1.5], [0, 1, .7, 0])
    rumble = low(noise(len(t), 172), 160, 4) * np.interp(t, [0, .25, 1.5], [0, 1, 0]) * 1.8
    crash = band(noise(len(t), 173), 1500, 6000) * env_ad(np.maximum(0, t - .28), .01, .2) * (t >= .28) * .7
    return roar + rumble + crash


def hydra_bubble():
    t = t_axis(1.7)
    pops = blips(t, 46, 320, 950, 181, 0, 1.65, dens=1.8, dur=.045)
    bed = band(noise(len(t), 182), 200, 900) * np.interp(t, [0, 1.5, 1.7], [0, .35, 0])
    return pops * .7 + bed


def hydra_geyser():
    t = t_axis(1.45)
    roar = band(noise(len(t), 191), 200, 6000) * np.interp(t, [0, .02, .6, 1.45], [0, 1, .7, 0])
    boom = drop_sine(t, 84, 30, 5) * env_ad(t, .004, .3) * 1.4
    hiss = band(noise(len(t), 192), 4000, 9000) * np.interp(t, [0, .05, .9, 1.45], [0, .4, .25, 0])
    return roar + boom + hiss


def hydra_burst():
    t = t_axis(.95)
    out = drop_sine(t, 88, 36, 9) * env_ad(t, .003, .15) * 1.1
    rng = np.random.default_rng(201)
    for i in range(6):
        at = rng.uniform(0, .12)
        out += band(noise(len(t), 202 + i), 350, 4500) * env_ad(np.maximum(0, t - at), .003, .14) * (t >= at) * .55
    return out


def hydra_charge():
    t = t_axis(1.15)
    centre = np.interp(t, [0, 1.15], [500, 2400])
    inhale = swept_band(noise(len(t), 211), centre, q=2) * np.interp(t, [0, .9, 1.15], [0, .9, .2])
    f = np.interp(t, [0, 1.15], [180, 430])
    tone = np.sin(2 * np.pi * np.cumsum(f) / RATE) * (1 + .4 * np.sin(2 * np.pi * 9 * t)) * np.interp(t, [0, 1, 1.15], [0, .4, 0])
    return inhale + tone


def hydra_beam():
    t = t_axis(1.0)
    roar = band(noise(len(t), 221), 150, 2600) * (1 + .5 * np.sin(2 * np.pi * 18 * t)) * np.interp(t, [0, .03, .75, 1], [0, 1, .8, 0])
    drone = np.sin(2 * np.pi * 70 * t + 3 * np.sin(2 * np.pi * 5 * t)) * np.interp(t, [0, .05, .8, 1], [0, .6, .5, 0])
    crackle = high(noise(len(t), 222), 3000) * (np.random.default_rng(223).random(len(t)) > .985) * 1.5
    return roar + drone + crackle * np.interp(t, [0, .9, 1], [1, 1, 0])


def hydra_hiss():
    t = t_axis(1.3)
    hiss = band(noise(len(t), 231), 3200, 8500) * np.interp(t, [0, .5, 1.1, 1.3], [0, .7, 1, 0])
    growl = voice(t, 54, 7, 232) * np.interp(t, [0, .2, 1.1, 1.3], [0, .6, .8, 0])
    return hiss * .8 + low(growl, 600) * .9


def hydra_bite():
    t = t_axis(.65)
    click = high(noise(len(t), 241), 2600) * env_ad(t, .0005, .006)
    clack = (np.sin(2 * np.pi * 310 * t) + .6 * np.sin(2 * np.pi * 190 * t)) * env_ad(t, .001, .03)
    thud = drop_sine(t, 105, 40, 12) * env_ad(t, .002, .14) * 1.3
    gravel = low(noise(len(t), 242), 1300) * env_ad(t, .002, .08) * .8
    return click + clack * .8 + thud + gravel


def hydra_roar():
    t = t_axis(1.55)
    env = np.interp(t, [0, .2, 1.1, 1.55], [0, 1, .8, 0])
    v = voice(t, 96, 5.5, 251) + voice(t, 121, 6.3, 252) * .8 + voice(t, 151, 4.8, 253) * .6
    centre = np.interp(t, [0, .3, 1.55], [400, 1300, 600])
    body = swept_band(v, centre, q=1.4)
    breath = band(noise(len(t), 254), 600, 3000) * .35
    return (body * 1.2 + breath) * env


def hydra_mist():
    t = t_axis(1.5)
    whisper = band(noise(len(t), 261), 900, 4200) * (.6 + .4 * np.sin(2 * np.pi * 2.3 * t) * np.sin(2 * np.pi * .7 * t)) * np.interp(t, [0, .35, 1.2, 1.5], [0, 1, .7, 0])
    drone = np.sin(2 * np.pi * 46 * t) * np.interp(t, [0, .5, 1.5], [0, .6, 0])
    return whisper + drone


def hydra_flood():
    t = t_axis(1.7)
    rumble = low(noise(len(t), 271), 200, 4) * np.interp(t, [0, 1.2, 1.7], [0, 1, 0]) * 2.0
    centre = np.interp(t, [0, 1.7], [110, 720])
    surge = swept_band(noise(len(t), 272), centre, q=1.8) * np.interp(t, [0, 1.3, 1.7], [0, 1, 0])
    return rumble + surge


CUES = {  # name: (function, peak)
    'hydra_rise': (hydra_rise, .42), 'hydra_slam': (hydra_slam, .58), 'hydra_ice': (hydra_ice, .48),
    'hydra_bolt': (hydra_bolt, .52), 'hydra_dark': (hydra_dark, .52), 'hydra_dive': (hydra_dive, .5),
    'hydra_swell': (hydra_swell, .5), 'hydra_wave': (hydra_wave, .58), 'hydra_bubble': (hydra_bubble, .42),
    'hydra_geyser': (hydra_geyser, .6), 'hydra_burst': (hydra_burst, .56), 'hydra_charge': (hydra_charge, .46),
    'hydra_beam': (hydra_beam, .52), 'hydra_hiss': (hydra_hiss, .5), 'hydra_bite': (hydra_bite, .6),
    'hydra_roar': (hydra_roar, .56), 'hydra_mist': (hydra_mist, .46), 'hydra_flood': (hydra_flood, .52),
}
CATEGORY = 'Bosses'


def render(name):
    fn, peak = CUES[name]
    v = np.asarray(fn(), dtype=np.float64)
    v = np.tanh(v * 1.2)  # a soft limit gives weight without clipping
    v /= max(1e-9, np.max(np.abs(v)))
    fade = min(len(v), 200)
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
    for name in CUES:
        samples = render(name)
        path = ROOT / f'Audio/{CATEGORY}/{name}.wav'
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
            d = SoundAsset().create_yy_data(res, f'folders/Audio/{CATEGORY}.yy', sample_rate=RATE, format=2)
            d.update(channelFormat=0, compression=0, preload=True)
        d['duration'] = len(samples) / RATE
        yy.write_text(dumps(d), encoding='utf-8')
        if not any(r['id']['name'] == res for r in project['resources']):
            project['resources'].append({'id': {'name': res, 'path': f'sounds/{res}/{res}.yy'}})
        s = samples.astype(np.float64) / 32768
        entry = dict(file=str(path.relative_to(ROOT)).replace('\\', '/'), category=CATEGORY, rate=RATE, channels=1, frames=len(samples),
                     seconds=len(samples) / RATE, peak=float(np.max(np.abs(s))), rms=float(math.sqrt(np.mean(s * s))),
                     sha256=hashlib.sha256(path.read_bytes()).hexdigest(), loop=False,
                     status='original procedural SFX (compose_hydra.py)', resource=res)
        manifest['files'] = [r for r in manifest['files'] if r['file'] != entry['file']] + [entry]
    project['resources'].sort(key=lambda r: r['id']['name'].lower())
    (ROOT / 'FirstGame.yyp').write_text(dumps(project), encoding='utf-8')
    (ROOT / 'Audio/manifest.json').write_text(json.dumps(manifest, indent=2) + '\n', encoding='utf-8')
    print('Generated', len(CUES), 'cues')


if __name__ == '__main__':
    main()
