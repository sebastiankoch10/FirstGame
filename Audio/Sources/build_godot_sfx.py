# Recorded sounds only the Godot version has (K83: the burning fuse of the Lunte; the end of the story, 23.12.2026: the
# knock at the door and the one great bell). Same source and licence as
# build_recorded_sfx.py (Sonniss GDC bundles, see sonniss.py); writes godot/assets/sfx/<cue>_<n>.wav and slots.json.
#
#   py -3.10 Audio/Sources/build_godot_sfx.py
import json
import os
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


MADE = {"st_knock": knock, "st_bell": bell}


def main():
    path = os.path.join(OUT, "slots.json")
    with open(path, encoding="utf-8") as f:
        table = json.load(f)
    for cue, c in CUES.items():
        table[cue] = []
        for n, (lib, fname, start) in enumerate(c["src"], 1):
            url, member, _ = B.resolve(lib, fname)
            m, _sr, _ch = B.load(url, member)
            y, a, b = B.cut(m, dict(start=start, end=start + c["len"]), c["len"], window=True)
            y = B.level(y, c["lvl"])
            name = f"{cue}_{n}.wav"
            with wave.open(os.path.join(OUT, name), "wb") as w:
                w.setnchannels(1)
                w.setsampwidth(2)
                w.setframerate(B.SR)
                w.writeframes((np.clip(y, -1, 1) * 32767).astype("<i2").tobytes())
            table[cue].append(name)
            print(name, member.split("/")[-1][:60], f"{a:.2f}-{b:.2f} s")
    for cue, make in MADE.items():
        y, lvl = make()
        y = B.level(y, lvl)
        name = f"{cue}_1.wav"
        with wave.open(os.path.join(OUT, name), "wb") as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(B.SR)
            w.writeframes((np.clip(y, -1, 1) * 32767).astype("<i2").tobytes())
        table[cue] = [name]
        print(name, f"{len(y) / B.SR:.2f} s, peak {np.abs(y).max():.2f}")
    with open(path, "w", encoding="utf-8") as f:
        f.write(json.dumps(table, indent=1))


if __name__ == "__main__":
    main()
