# Recorded sounds only the Godot version has (K83: the burning fuse of the Lunte; the end of the story, 23.12.2026: the
# knock at the door and the one great bell; the voices of the Chor, 24.12.2026; the breaking picture, the portals
# and the gates of the boss places, 26.12.2026). Same source and licence as
# build_recorded_sfx.py (Sonniss GDC bundles, see sonniss.py); writes godot/assets/sfx/<cue>_<n>.wav and slots.json.
#
#   py -3.10 Audio/Sources/build_godot_sfx.py [CUE ...]      all, or only cues whose name begins so
import json
import os
import sys
import wave

import numpy as np

import build_recorded_sfx as B
from recorded_picks import L_BIG, L_MID, L_SOFT

OUT = os.path.join(B.ROOT, "godot", "assets", "sfx")
# cue: seconds per take, level (dB RMS of the loudest 300 ms), sources as (library, file, start in seconds)
CUES = {
    # no recording of a burning fuse in the bundles: the flare and hiss of a match is the same chemistry
    "x_fuse": dict(len=1.2, lvl=L_SOFT, src=[("Meridian", "matches,wood,flint", 47.3), ("Meridian", "matches,wood,flint", 104.4)]),
}


def slower(y, k):
    """The recording k times slower, and so much deeper."""
    n = int(len(y) * k)
    return np.interp(np.arange(n) / k, np.arange(len(y)), y)


def knock():
    """Three calm knocks at a heavy door: strokes of a hasty take, set apart, a little deeper."""
    url, member, _ = B.resolve("Practical Doors", "Knocking On Heavy Door 1")
    m, _sr, _ch = B.load(url, member)
    y = np.zeros(int(3.4 * B.SR))
    for at, src, k in ((0.0, 0.575, 0.85), (0.62, 0.875, 0.9), (1.24, 1.175, 1.0)):       # its last three strokes
        a = int(src * B.SR)
        h = slower(m[a:a + int(0.24 * B.SR)], 1.25)
        h *= k / np.abs(h).max()
        h[-2000:] *= np.linspace(1, 0, 2000)
        i = int(at * B.SR)
        y[i:i + len(h)] += h
    return y + room(y, 1.1, 0.35), L_MID


def bell():
    """The great bell: a small hand bell over five times slower has the partials and the weight of a tower's bell, and
    once more at half of that speed, faint, it gives the hum tone below."""
    url, member, _ = B.resolve("Mechanical Wave", "Metallic Bell_ 22")
    m, _sr, _ch = B.load(url, member)
    a = int(0.293 * B.SR)                                # its last stroke, which rings out alone
    n = int(13.0 * B.SR)
    main = slower(m[a:], 5.4)[:n]
    hum = slower(m[a:], 10.8)[:n]
    y = np.zeros(n)
    y[:len(main)] += main
    y[:len(hum)] += 0.45 * hum
    y[:300] *= np.linspace(0, 1, 300)
    y *= 10 ** (np.minimum(np.arange(n) / B.SR, 6.0) * 1.8 / 20)      # so large a bell rings out longer
    f = int(5.0 * B.SR)
    y[-f:] *= np.cos(np.linspace(0, np.pi / 2, f)) ** 2
    return y + room(y, 2.6, 0.22), L_BIG


def room(y, seconds, share):
    """A plain hall: the sound against a decaying noise, the highs gone."""
    from scipy.signal import butter, fftconvolve, sosfilt
    r = np.random.default_rng(7).standard_normal(int(seconds * B.SR)) * np.exp(-np.arange(int(seconds * B.SR)) / (seconds * B.SR / 5))
    r = sosfilt(butter(2, 2600, fs=B.SR, output="sos"), r)
    w = fftconvolve(y, r)[:len(y)]
    return w * share * np.abs(y).max() / max(1e-9, np.abs(w).max())


# ---- the voices of the Chor: a church choir's chord in D minor and the screams of single men, each scream tuned to a
# note of that chord by its speed, so that the seven scream together
SCREAMS = [("344 Audio - Screaming", "Male Serial Killer Attacking 1"), ("344 Audio - Screaming", "Male in Shock 4"),
           ("Bottle Rocket", "Scream_Frightened_Male"), ("Medieval Battle", "Male Warrior 2 Scream"), ("SoundBits", "Male_Shout-of-Pain_132")]
CHOIR = ("Certified Audio", "Church Choir_Dm")
D3, F3, A3, D4, F4 = 146.8, 174.6, 220.0, 293.7, 349.2
_voices = {}


def voice(src, start=0.0, end=None):
    if src not in _voices:
        url, member, _ = B.resolve(*src)
        _voices[src] = B.load(url, member)[0]
    m = _voices[src][int(start * B.SR):None if end is None else int(end * B.SR)].copy()
    return m / max(1e-9, np.abs(m).max())


def pitch(y):
    """The height of a sung or screamed tone (Hz): the strongest repetition in its loudest part."""
    n = int(0.12 * B.SR)
    power = np.convolve(y ** 2, np.ones(n), "valid")
    x = y[int(power.argmax()):][:n]
    x = x - x.mean()
    c = np.correlate(x, x, "full")[len(x) - 1:]
    lo, hi = int(B.SR / 650), int(B.SR / 90)
    peak = c[lo:hi].max()
    k = lo + next(i for i in range(1, hi - lo - 1) if c[lo + i] >= 0.86 * peak and c[lo + i] >= c[lo + i - 1] and c[lo + i] >= c[lo + i + 1])
    return B.SR / k


def tuned(y, note):
    """The scream at the height of a note, brought there by its speed (never faster than it was)."""
    k = pitch(y) / note
    while k < 0.98:
        k *= 2.0
    return slower(y, k)


def dry(y, attack=0.01, tail=0.12):
    a, b = int(attack * B.SR), min(len(y), int(tail * B.SR))
    y = y.copy()
    y[:a] *= np.linspace(0, 1, a)
    y[-b:] *= np.cos(np.linspace(0, np.pi / 2, b)) ** 2
    return y


def lay(parts, seconds):
    """Sounds over one another: (start in seconds, share, sound)."""
    y = np.zeros(int(seconds * B.SR))
    for at, share, x in parts:
        i = int(at * B.SR)
        x = x[:len(y) - i]
        y[i:i + len(x)] += share * x
    return dry(y, 0.004, 0.35)


def chord(k, attack=0.05):
    return dry(slower(voice(CHOIR), k), attack, 0.6)


def chor_scream():
    """One head alone: a man's scream, deeper, in the hall."""
    out = []
    for src, note in zip(SCREAMS, (A3, D4, D4, A3, F3)):
        y = dry(tuned(voice(src), note))
        y = lay([(0.0, 1.0, y)], len(y) / B.SR + 0.9)
        out.append(y + room(y, 1.3, 0.4))
    return out, L_MID


def chor_cry():
    """All of them at once, in D minor over the choir's chord: the entry and every call."""
    out = []
    for turn in range(3):
        notes = [D3, F3, A3, D4, F4]
        parts = [(0.0, 0.85, chord(1.5 + 0.12 * turn, 0.02))]
        for i, src in enumerate(SCREAMS):
            parts.append((0.03 + 0.055 * ((i * 2 + turn) % 5), 0.42, dry(tuned(voice(src), notes[(i + turn) % 5]))))
        y = lay(parts, 3.2)
        out.append(y + room(y, 1.9, 0.45))
    return out, L_BIG


def chor_drown():
    """The last attack: the six scream one after the other, then the seventh, whose mouth was sewn shut, over them all."""
    parts = [(0.0, 0.8, chord(2.2, 0.3)), (1.5, 0.9, chord(1.6, 0.05))]
    for i in range(6):
        parts.append((0.22 * i, 0.4, dry(tuned(voice(SCREAMS[i % 5]), (D3, F3, A3, D3, A3, D4)[i]))))
    last = tuned(voice(SCREAMS[3]), D4)
    parts += [(1.55, 0.95, dry(last)), (1.57, 0.6, dry(slower(last, 1.5)))]
    y = lay(parts, 5.0)
    return [y + room(y, 2.4, 0.5)], L_BIG


def chor_sing():
    """Their song while they wait: slow chords of the choir, a man's depth, over the murmur of the monks."""
    out = []
    for turn, steps in enumerate([(0, -2, -5), (0, 3, -2), (-5, -2, 0)]):
        parts = [(0.0, 0.5, dry(voice(("STRANGE WORLDS PART 2", "monks on mars"), 20 + 31 * turn, 28.5 + 31 * turn), 1.2, 2.0))]
        for i, st in enumerate(steps):
            parts.append((0.25 + 2.1 * i, 0.7, chord(1.75 * 2 ** (-st / 12), 0.45)))
        y = lay(parts, 8.4)
        y = dry(y + room(y, 2.6, 0.5), 0.5, 1.6)
        out.append(y)
    return out, L_SOFT


def chor_groan():
    """A sleeping face wakes."""
    out = []
    for src, k in ((("Glitchedtones - Zombie", "Zombie Subject B Groan (8)"), 1.15), (("Human Vocalizations", "voice_male_b_death_low_09"), 1.2),
                   (("Glitchedtones - Zombie", "Zombie Groan Pitched Down (6)"), 1.0)):
        x = voice(src)[:int(2.0 * B.SR)]
        y = lay([(0.0, 1.0, dry(slower(x, k), 0.05, 0.4))], 3.0)
        out.append(y + room(y, 1.6, 0.4))
    return out, L_MID


def chor_whisper():
    """A head draws breath for its beam."""
    out = []
    for src, a, b in ((("Supernatural Ghosts", "Male Ghostly Voice, Hide"), 2.4, 4.6), (("Ghosts Return", "GHOST Male, Whisper"), 0.0, 1.9),
                      (("Airborne Sound", "Breaths,Male,Exhale,Ghost"), 0.2, 2.4)):
        x = dry(voice(src, a, b), 0.05, 0.3)
        y = lay([(0.0, 1.0, x)], len(x) / B.SR + 0.6)
        out.append(y + room(y, 1.4, 0.35))
    return out, L_MID


# ---- the way into the boss place and to the next stage (Course, user 26.12.2026): the picture breaks like glass, is
# drawn in and wound up; on the next stage the same backwards
def glass(at=0.0):
    """The blow that breaks the picture: three panes at once, a boom below; its hardest moment lies at `at`."""
    parts = [(0.0, 1.0, voice(("Glass Smash Full", "Glass_Break_Pane_702T_Fienup_005"))),
             (0.0, 0.8, voice(("Broken Glass", "glass_impact_break_falling_debris_004"))),
             (0.04, 0.7, voice(("Broken Glass", "glass_impact_break_002"))),
             (0.0, 0.7, slower(voice(("Elements Glass", "Plate Glass,Thick,Break"), 0.55), 1.7)),
             (0.0, 0.9, voice(("Conspiracy Theory", "Low Boom 3")))]
    return [(at + t, k, x) for t, k, x in parts]


def swell(y, power=1.6):
    """It grows to its end."""
    return y * np.linspace(0, 1, len(y)) ** power


def jump_break():
    """2.4 s: the blow, the splinters hang and tinkle, then everything is sucked away, highest at 2.0 s, and is gone."""
    ting = voice(("Double Trouble Audio - Shards", "24 - Trickle"), 6.6, 8.3)
    suck = voice(("Transitions 003", "Reverse Flutter Riser 01"), 4.35, 5.95)
    vortex = voice(("Essential Scifi", "DSGN VORTEX IN"), 0.0, 1.9)
    back = voice(("Glass Smash Full", "Glass_Break_Pane_702T_Fienup_005"))[::-1][-int(1.3 * B.SR):]
    y = lay(glass() + [(0.35, 0.4, dry(ting)), (0.55, 0.6, dry(swell(suck, 0.8), 0.2, 0.05)), (0.35, 0.75, dry(swell(vortex, 0.7), 0.3, 0.1)),
                       (0.75, 0.4, dry(swell(back), 0.2, 0.03))], 2.9)
    return y + room(y, 1.4, 0.25), L_BIG


def jump_mend():
    """1.9 s: the splinters fly back together; the last one sits at 0.8 s with a clear, short ring."""
    back = voice(("Glass Smash Full", "Glass_Break_Pane_702T_Fienup_005"))[::-1]
    deb = voice(("Broken Glass", "glass_impact_break_falling_debris_004"))[::-1]
    n = int(0.8 * B.SR)
    y = lay([(0.0, 0.9, dry(swell(back[-n:], 0.6), 0.02, 0.01)), (0.0, 0.7, dry(swell(deb[-n:], 0.6), 0.02, 0.01)),
             (0.79, 0.35, voice(("Broken Glass", "glass_impact_break_002"))[:int(0.25 * B.SR)]),
             (0.79, 0.7, voice(("Conspiracy Theory", "Low Boom 3")))], 2.0)
    return y + room(y, 1.2, 0.3), L_BIG


def portal_open():
    """It winds itself out of the ground: a wind that comes up, and the deep grinding of a door of stone."""
    wind = voice(("Magic and Spell Sounds", "dark_portal_wind_effect_04"), 0.2, 4.0)
    door = voice(("SoundMorph - Portals", "Door - Stone Long 02"), 0.3, 2.3)
    y = lay([(0.0, 1.0, dry(wind, 0.25, 1.6)), (0.0, 0.55, dry(slower(door, 1.25), 0.1, 0.8))], 3.6)
    return y + room(y, 1.6, 0.3), L_MID


def portal_take():
    """It takes her: the wind rushes in and is cut off."""
    wind = voice(("Magic and Spell Sounds", "dark_portal_wind_effect_04"), 1.6, 3.2)
    vortex = voice(("Essential Scifi", "DSGN VORTEX IN"), 0.2, 1.8)
    suck = voice(("Transitions 003", "Reverse Flutter Riser 01"), 4.35, 5.95)
    y = lay([(0.0, 0.8, dry(swell(wind, 0.7), 0.05, 0.06)), (0.0, 0.7, dry(vortex, 0.1, 0.06)), (0.0, 0.7, dry(swell(suck, 0.8), 0.1, 0.04))], 2.1)
    return y + room(y, 1.2, 0.25), L_BIG


def gate_slam():
    """The gate of the boss place falls: stone runs down, iron and stone strike the ground at 0.57 s."""
    run = voice(("SoundMorph - Portals", "Door - Stone Long 02"), 1.0, 1.6)
    iron = voice(("Metal Movements", "Big Metal Gate Open Close 03"), 6.3, 7.4)
    boom = voice(("Conspiracy Theory", "Low Boom 3"))
    y = lay([(0.0, 0.7, dry(swell(run, 0.5), 0.03, 0.04)), (0.57, 0.9, dry(iron, 0.002, 0.5)), (0.57, 1.0, boom)], 2.6)
    return y + room(y, 1.8, 0.35), L_BIG


MADE = {"st_knock": knock, "st_bell": bell, "chor_scream": chor_scream, "chor_cry": chor_cry, "chor_drown": chor_drown,
        "chor_sing": chor_sing, "chor_groan": chor_groan, "chor_whisper": chor_whisper,
        "jump_break": jump_break, "jump_mend": jump_mend, "portal_open": portal_open, "portal_take": portal_take, "gate_slam": gate_slam}


def write(name, y):
    with wave.open(os.path.join(OUT, name), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(B.SR)
        w.writeframes((np.clip(y, -1, 1) * 32767).astype("<i2").tobytes())


def main():
    only = tuple(sys.argv[1:])
    path = os.path.join(OUT, "slots.json")
    with open(path, encoding="utf-8") as f:
        table = json.load(f)
    for cue, c in CUES.items():
        if only and not cue.startswith(only):
            continue
        table[cue] = []
        for n, (lib, fname, start) in enumerate(c["src"], 1):
            url, member, _ = B.resolve(lib, fname)
            m, _sr, _ch = B.load(url, member)
            y, a, b = B.cut(m, dict(start=start, end=start + c["len"]), c["len"], window=True)
            name = f"{cue}_{n}.wav"
            write(name, B.level(y, c["lvl"]))
            table[cue].append(name)
            print(name, member.split("/")[-1][:60], f"{a:.2f}-{b:.2f} s")
    for cue, make in MADE.items():
        if only and not cue.startswith(only):
            continue
        takes, lvl = make()
        table[cue] = []
        for n, y in enumerate(takes if isinstance(takes, list) else [takes], 1):
            y = B.level(y, lvl)
            name = f"{cue}_{n}.wav"
            write(name, y)
            table[cue].append(name)
            print(name, f"{len(y) / B.SR:.2f} s, peak {np.abs(y).max():.2f}")
    with open(path, "w", encoding="utf-8") as f:
        f.write(json.dumps(table, indent=1))


if __name__ == "__main__":
    main()
