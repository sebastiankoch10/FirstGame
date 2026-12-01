"""Procedural cues of December 2026 (orders of 01.12.2026): deterministic 8-bit style synthesis (square, triangle and
held noise, coarse levels), no samples, no external service.

  python Audio/Sources/compose_cues_2026_12.py [--check]

Every cue is a function of time that returns a sample; the script writes Audio/<Category>/<cue>.wav, the GameMaker
sound sounds/sfx_fg_<cue>/ (an existing .yy keeps its folder, only its length changes) and an entry in
Audio/manifest.json, and registers new sounds in FirstGame.yyp. --check only renders the cues and prints length and
level. New cue names are loaded in fg_audio_bank (scripts/audio_manager, list "cues of 01.12.2026"); the others replace
sounds of the same name, so the code that plays them stays as it is.

Owned here since 01.12.2026 (the older composers skip them): every dragon cue, the class cues of the Arkanistin and the
Waldlaeufer (formerly compose_class_dragon.py, removed), sword_swing and sword_hit (compose.py) and the six pool spells
skill_101/103/104/113/114/118 (compose_spell_v2.py).

User order 01.12.2026: every attack of the dragon its own sound, "irgendein 8-Bit-Audio-Ding", in the mood of Ridley and
the Metroids of Super Metroid (a mood only: nothing is copied, every cue is synthesised here); all attacks of the player
reworked. First versions of the agent; Codex may replace single cues later, the names stay.
"""
from pathlib import Path
import hashlib, json, math, struct, sys, wave

sys.path.insert(0, str(Path.home() / 'AppData/Local/pipx/pipx/venvs/gms-mcp/Lib/site-packages'))
ROOT = Path(__file__).resolve().parents[2]
RATE = 32000
TAU = 2 * math.pi


# ------------------------------------------------------------------ building blocks
def sq(ph, duty=.5):
    return 1.0 if (ph / TAU) % 1.0 < duty else -1.0


def tri(ph):
    x = (ph / TAU) % 1.0
    return 4 * abs(x - .5) - 1


def sweep(t, f0, f1, d):
    """Phase of an exponential pitch slide from f0 to f1 over d seconds (constant after d)."""
    t = max(0.0, t)
    if f0 == f1 or d <= 0:
        return TAU * f0 * t
    k = math.log(f1 / f0) / d
    if t > d:
        return TAU * f0 * (math.exp(k * d) - 1) / k + TAU * f1 * (t - d)
    return TAU * f0 * (math.exp(k * t) - 1) / k


def hn(t, hz, seed):
    """Noise held for 1/hz seconds (8-bit noise channel)."""
    n = int(t * hz)
    v = (n * 1103515245 + seed * 2654435761 + 12345) & 0x7fffffff
    v ^= v >> 13
    v = (v * 1274126177) & 0x7fffffff
    return (v & 0xffff) / 32767.5 - 1.0


def hn_sweep(t, h0, h1, d, seed):
    n = int(sweep(t, h0, h1, d) / TAU)
    return hn(n, 1.0, seed)


def env(t, d, att=.005, k=1.5):
    a = min(1.0, t / att) if att > 0 else 1.0
    return a * max(0.0, 1 - t / d) ** k


def notes(t, freqs, step, duty=.25, wave_fn=None):
    i = min(len(freqs) - 1, int(t / step))
    local = t - i * step
    ph = TAU * freqs[i] * t
    v = wave_fn(ph) if wave_fn else sq(ph, duty)
    return v * (1 - .35 * local / step)


# ------------------------------------------------------------------ cues
def ui_place(t):
    """A soft knock: a low sine falling from 190 to 120 Hz and a breath of noise at the start, gone in 60 ms."""
    body = math.sin(TAU * (120 + 70 * math.exp(-t * 60.0)) * t + 0.6 * math.sin(TAU * 55 * t))
    return math.exp(-t * 70.0) * (0.8 * body + hn(t, 9000, 1) * math.exp(-t * 900.0) * 0.35)


def dragon_roar(t):
    """The dragon's screech at the start of every attack: two detuned pulse waves sliding down with a fast vibrato."""
    d = .8
    ph = sweep(t, 1150, 380, d) + .9 * math.sin(TAU * 18 * t)
    v = .55 * sq(ph, .25) + .35 * sq(ph * 1.013 + .7, .5) + .25 * hn(t, 5000, 2) * (1 - t / d)
    return v * env(t, d, .02, 1.1)


def dragon_beam(t):
    """Fire beam: a gritty growl under a hiss that falls slowly; holds, then fades."""
    d = 1.6
    growl = sq(sweep(t, 120, 80, d), .125) * (.6 + .4 * sq(TAU * 28 * t, .5))
    hiss = hn_sweep(t, 6500, 1400, d, 3)
    e = min(1.0, t / .05) * (1.0 if t < d * .75 else max(0.0, 1 - (t - d * .75) / (d * .25)))
    return (.5 * growl + .5 * hiss) * e


def dragon_fire(t):
    """Fire fan and split breath: a whoosh of noise with a low pulse."""
    d = .9
    return (.6 * hn_sweep(t, 5200, 700, d, 4) + .4 * sq(sweep(t, 90, 55, d), .25)) * env(t, d, .03, 1.3)


def dragon_charge(t):
    """Charging: a pulse rising from 180 to 950 Hz, growing, then cut."""
    d = .8
    e = (t / d) ** 1.5 * (1.0 if t < d * .92 else max(0.0, (d - t) / (d * .08)))
    return (.7 * sq(sweep(t, 180, 950, d), .25) + .2 * hn(t, 3000, 5) * (t / d)) * e


def dragon_meteor(t):
    d = .6
    return (.55 * hn_sweep(t, 3200, 260, d, 6) + .6 * tri(sweep(t, 95, 38, d))) * env(t, d, .002, 2.0)


def dragon_magma(t):
    """Eruption: a boom, then bubbling (a low pulse jumping in pitch) over rumbling noise."""
    d = .95
    f = 70 * (1 + .35 * hn(t, 25, 7))
    boom = tri(sweep(t, 110, 40, .3)) * max(0.0, 1 - t / .3)
    return (.45 * sq(TAU * f * t, .5) + .4 * hn(t, 900, 8) + .6 * boom) * env(t, d, .003, 1.2)


def dragon_slam(t):
    d = .75
    return (.75 * tri(sweep(t, 75, 28, d)) + .45 * hn_sweep(t, 1400, 180, d, 9)) * env(t, d, .001, 2.4)


def dragon_wind(t):
    """Wing storm: wind of held noise whose grain swings, swelling and falling."""
    d = 1.0
    return hn(t, 2400 + 1100 * math.sin(TAU * 3 * t), 10) * math.sin(math.pi * min(1.0, t / d)) ** .8


def dragon_void(t):
    """A void orb: a chirp falling an octave with a fast vibrato (Metroid mood)."""
    d = .3
    ph = sweep(t, 1500, 650, d) + 1.2 * math.sin(TAU * 32 * t)
    return (.6 * sq(ph, .125) + .35 * sq(ph * 2, .25)) * env(t, d, .003, 1.4)


def dragon_volley(t):
    """Void salvo: three quick chirps."""
    v = 0.0
    for s in (0.0, .12, .24):
        tl = t - s
        if 0 <= tl < .11:
            v += sq(sweep(tl, 1000, 520, .11), .25) * env(tl, .11, .002, 1.2)
    return v


def dragon_vortex(t):
    """Fire vortex: a pulse whirling faster and faster around 300 Hz over hiss."""
    d = 1.3
    rate = 4 + 10 * t / d
    ph = TAU * 300 * t - 150 / rate * math.cos(TAU * rate * t)
    e = min(1.0, t / .1) * (1.0 if t < d - .2 else max(0.0, (d - t) / .2))
    return (.55 * sq(ph, .25) + .3 * hn(t, 2500, 11)) * e


def dragon_wall(t):
    """Labyrinth: walls of fire crackling up (gated noise over a deep pulse)."""
    d = .85
    gate = 1.0 if hn(t, 30, 12) > -.3 else .3
    return (.55 * hn(t, 2200, 13) * gate + .45 * sq(TAU * 55 * t, .5)) * env(t, d, .01, 1.1)


def sword_swing(t):
    d = .16
    return (.7 * hn_sweep(t, 7000, 1800, d, 14) + .25 * sq(sweep(t, 640, 300, d), .5)) * env(t, d, .004, 1.6)


def sword_hit(t):
    d = .12
    return (.6 * hn(t, 3200, 15) + .6 * tri(sweep(t, 220, 80, d))) * env(t, d, .001, 2.2)


def mage_bolt(t):
    d = .18
    return sq(sweep(t, 1100, 1900, d), .25) * env(t, d, .003, 1.3)


def mage_arc(t):
    d = .32
    return (.55 * sq(sweep(t, 950, 380, d), .25) + .4 * hn_sweep(t, 6000, 2000, d, 16)) * env(t, d, .004, 1.3)


def mage_circle(t):
    d = .45
    return (notes(t, [523, 659, 784, 1046], .09) + .15 * hn(t, 9000, 17)) * env(t, d, .003, 1.0)


def mage_star(t):
    whistle = sq(sweep(t, 1600, 300, .5), .25) if t < .5 else 0.0
    boom = tri(sweep(t - .5, 90, 40, .15)) * max(0.0, 1 - (t - .5) / .15) if t >= .5 else 0.0
    return (.55 * whistle + .8 * boom) * min(1.0, t / .005)


def mage_implosion(t):
    d = .5
    return (.55 * hn_sweep(t, 300, 4200, d, 18) + .55 * tri(sweep(t, 60, 120, d))) * env(t, d, .01, 1.0)


def ranger_arrow(t):
    return .8 * hn(t, 8000, 19) * math.exp(-t * 40) + (.4 * sq(sweep(t, 1800, 900, .05), .5) if t < .05 else 0.0)


def ranger_volley(t):
    v = 0.0
    for s in (0.0, .07, .14):
        tl = t - s
        if tl >= 0:
            v += .7 * hn(tl, 8000, 20) * math.exp(-tl * 60)
    return v


def ranger_rain(t):
    v = 0.0
    for i in range(9):
        s = .06 * i + .02 * ((i * 7) % 3)
        tl = t - s
        if tl >= 0:
            v += .5 * hn(tl, 7000 - 300 * i, 21 + i) * math.exp(-tl * 50)
    return v


def skill_101(t):
    """Feuerball."""
    d = .5
    return (.6 * hn_sweep(t, 3200, 500, d, 30) + .45 * sq(sweep(t, 230, 100, d), .25)) * env(t, d, .02, 1.2)


def skill_103(t):
    """Kettenblitz: a buzzing zap jumping in pitch."""
    d = .45
    f = 1800 + 900 * hn(t, 60, 31)
    gate = 1.0 if hn(t, 140, 32) > -.5 else 0.0
    return (.55 * sq(TAU * f * t, .5) * gate + .45 * hn(t, 9000, 33)) * env(t, d, .002, 1.1)


def skill_104(t):
    """Frostnova: falling icy triangle steps over a hiss."""
    d = .6
    return (notes(t, [1568, 1318, 1046, 880], .15, wave_fn=tri) + .3 * hn(t, 10000, 34)) * env(t, d, .003, 1.0)


def skill_113(t):
    """Sternenfall: a falling sparkle of thin pulses."""
    d = .75
    return notes(t, [2093, 1568, 1318, 1046, 784, 523], .11, duty=.125) * env(t, d, .003, .9)


def skill_114(t):
    """Gravitationsbrunnen: a deep wobbling pulse and a rising rush."""
    d = 1.0
    return (.6 * sq(TAU * 58 * t + 2.5 * math.sin(TAU * 3 * t), .5) + .35 * hn_sweep(t, 200, 2600, d, 35)) * env(t, d, .1, .9)


def skill_118(t):
    """Sonnenurteil: a chord of pulses rising two octaves as the light gathers."""
    d = 1.1
    v = sq(sweep(t, 220, 880, d), .25) + .6 * sq(sweep(t, 277, 1108, d), .5) + .5 * sq(sweep(t, 330, 1320, d), .125)
    a = min(1.0, t / .4) * (1.0 if t < d - .15 else max(0.0, (d - t) / .15))
    return v / 2.1 * a


def life_lost(t):
    """A life is lost: five falling steps."""
    d = .85
    return notes(t, [660, 523, 392, 262, 196], .17, duty=.5) * env(t, d, .004, .6)


# name: (category, duration in seconds, synthesis, peak level, low pass 0..1 (1 = none), coarse levels or 0)
CUES = {
    'ui_place': ('UI', 0.07, ui_place, 0.30, .35, 0),
    'life_lost': ('UI', 0.85, life_lost, 0.45, 1, 16),
    'dragon_roar': ('Bosses', 0.80, dragon_roar, 0.70, 1, 16),
    'dragon_beam': ('Bosses', 1.60, dragon_beam, 0.62, .8, 16),
    'dragon_fire': ('Bosses', 0.90, dragon_fire, 0.62, .8, 16),
    'dragon_charge': ('Bosses', 0.80, dragon_charge, 0.55, 1, 16),
    'dragon_meteor': ('Bosses', 0.60, dragon_meteor, 0.70, .8, 16),
    'dragon_magma': ('Bosses', 0.95, dragon_magma, 0.66, .8, 16),
    'dragon_slam': ('Bosses', 0.75, dragon_slam, 0.75, .8, 16),
    'dragon_wind': ('Bosses', 1.00, dragon_wind, 0.50, .5, 16),
    'dragon_void': ('Bosses', 0.30, dragon_void, 0.50, 1, 16),
    'dragon_volley': ('Bosses', 0.40, dragon_volley, 0.50, 1, 16),
    'dragon_vortex': ('Bosses', 1.30, dragon_vortex, 0.55, 1, 16),
    'dragon_wall': ('Bosses', 0.85, dragon_wall, 0.60, .8, 16),
    'sword_swing': ('Weapons', 0.16, sword_swing, 0.45, .8, 16),
    'sword_hit': ('Weapons', 0.12, sword_hit, 0.50, .8, 16),
    'mage_bolt': ('Weapons', 0.18, mage_bolt, 0.38, 1, 16),
    'mage_arc': ('Weapons', 0.32, mage_arc, 0.42, .9, 16),
    'mage_circle': ('Weapons', 0.45, mage_circle, 0.40, 1, 16),
    'mage_star': ('Weapons', 0.65, mage_star, 0.50, .9, 16),
    'mage_implosion': ('Weapons', 0.50, mage_implosion, 0.50, .9, 16),
    'ranger_arrow': ('Weapons', 0.12, ranger_arrow, 0.40, .9, 16),
    'ranger_volley': ('Weapons', 0.26, ranger_volley, 0.42, .9, 16),
    'ranger_rain': ('Weapons', 0.65, ranger_rain, 0.40, .9, 16),
    'skill_101': ('Spells', 0.50, skill_101, 0.50, .8, 16),
    'skill_103': ('Spells', 0.45, skill_103, 0.45, 1, 16),
    'skill_104': ('Spells', 0.60, skill_104, 0.45, 1, 16),
    'skill_113': ('Spells', 0.75, skill_113, 0.40, 1, 16),
    'skill_114': ('Spells', 1.00, skill_114, 0.50, .9, 16),
    'skill_118': ('Spells', 1.10, skill_118, 0.45, 1, 16),
}
NEW_IN_BANK = ['ui_place', 'life_lost', 'dragon_roar', 'dragon_beam', 'dragon_volley', 'dragon_wall']  # the others replace existing sounds


def render(name):
    category, duration, fn, peak, lowpass, levels = CUES[name]
    values, lp = [], 0.0
    for n in range(round(duration * RATE)):
        v = fn(n / RATE)
        lp += (v - lp) * lowpass
        values.append(lp)
    top = max(1e-9, max(abs(v) for v in values))
    values = [v / top for v in values]
    if levels:
        values = [round(v * levels) / levels for v in values]  # coarse levels of an old sound chip
    fade = min(len(values), 96)
    for i in range(fade):  # no click at the end
        values[-1 - i] *= i / fade
    return [round(max(-1.0, min(1.0, v)) * peak * 32767) for v in values]


def main():
    check = '--check' in sys.argv
    if check:
        for name in CUES:
            s = render(name)
            print(f'{name}: {len(s) / RATE:.3f} s, peak {max(abs(v) for v in s) / 32768:.2f}')
        return
    from gms_helpers.gm_json import loads, dumps
    from gms_helpers.asset_types.media import SoundAsset
    project = loads((ROOT / 'FirstGame.yyp').read_text(encoding='utf-8'))
    manifest = json.loads((ROOT / 'Audio/manifest.json').read_text(encoding='utf-8'))
    for name, (category, _d, _fn, _p, _lp, _lv) in CUES.items():
        samples = render(name)
        path = ROOT / f'Audio/{category}/{name}.wav'
        path.parent.mkdir(parents=True, exist_ok=True)
        with wave.open(str(path), 'wb') as f:
            f.setnchannels(1); f.setsampwidth(2); f.setframerate(RATE)
            f.writeframes(struct.pack('<' + 'h' * len(samples), *samples))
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
        entry = dict(file=str(path.relative_to(ROOT)).replace('\\', '/'), category=category, rate=RATE, channels=1, frames=len(samples),
                     seconds=len(samples) / RATE, peak=max(abs(v) for v in samples) / 32768,
                     rms=math.sqrt(sum((v / 32768) ** 2 for v in samples) / len(samples)), sha256=hashlib.sha256(path.read_bytes()).hexdigest(),
                     loop=False, status='original procedural 8-bit SFX (compose_cues_2026_12.py)', resource=res)
        manifest['files'] = [r for r in manifest['files'] if r['file'] != entry['file']] + [entry]
    project['resources'].sort(key=lambda r: r['id']['name'].lower())
    (ROOT / 'FirstGame.yyp').write_text(dumps(project), encoding='utf-8')
    (ROOT / 'Audio/manifest.json').write_text(json.dumps(manifest, indent=2) + '\n', encoding='utf-8')
    print('Generated', len(CUES), 'cues')


if __name__ == '__main__':
    main()
