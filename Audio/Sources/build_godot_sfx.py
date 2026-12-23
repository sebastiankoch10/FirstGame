# Recorded sounds only the Godot version has (K83: the burning fuse of the Lunte). Same source and licence as
# build_recorded_sfx.py (Sonniss GDC bundles, see sonniss.py); writes godot/assets/sfx/<cue>_<n>.wav and slots.json.
#
#   py -3.10 Audio/Sources/build_godot_sfx.py
import json
import os
import wave

import numpy as np

import build_recorded_sfx as B
from recorded_picks import L_SOFT

OUT = os.path.join(B.ROOT, "godot", "assets", "sfx")
# cue: seconds per take, level (dB RMS of the loudest 300 ms), sources as (library, file, start in seconds)
CUES = {
    # no recording of a burning fuse in the bundles: the flare and hiss of a match is the same chemistry
    "x_fuse": dict(len=1.2, lvl=L_SOFT, src=[("Meridian", "matches,wood,flint", 47.3), ("Meridian", "matches,wood,flint", 104.4)]),
}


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
    with open(path, "w", encoding="utf-8") as f:
        f.write(json.dumps(table, indent=1))


if __name__ == "__main__":
    main()
