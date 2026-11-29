#!/usr/bin/env python3
"""Level 1 music from the prototypes of Codex (art_paths.LEVEL1_MUSIC_2026_11, 29.11.2026) as GameMaker sounds.

  mus_fg_level1_main      main theme (180 s), plays in the forest until minute 25
  mus_fg_level1_phase25   variation of the same idea (90 s), plays from minute 25 on (the forest closes)

What the tool does with each 24 bit / 48 kHz render:
  - makes it loop without a jump: the last LOOP_XFADE seconds are cross-faded (equal power) into the first ones, so the
    wrap from the end to the start continues the same sound;
  - brings it to the loudness of the other music of the game (RMS target, peak limited);
  - writes Ogg Vorbis (ffmpeg of the GameMaker runtime) into sounds/<name>/ with its .yy and registers it.

The prototypes are not final (not arranged for a loop, not mastered, not approved by ear): this is a first integration.
The earlier track mus_fg_level stays in the project as a resource.

  python Audio/Sources/build_level1_music.py           build and register (GameMaker closed)
  python Audio/Sources/build_level1_music.py --check   only report sources, length and levels
"""
from __future__ import annotations

import argparse
import json
import subprocess
import sys
import tempfile
import wave
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tests" / "tools" / "assets"))
sys.path.insert(0, str(ROOT / "tests" / "tools" / "levels"))

LOOP_XFADE = 3.0          # seconds
RMS_TARGET = 0.16         # the game's other music sits at about 0.16-0.2 RMS
PEAK_LIMIT = 0.95
TRACKS = (("mus_fg_level1_main", "Level1_Overworld_Main_Prototype_PCM24.wav"),
          ("mus_fg_level1_phase25", "Level1_Overworld_Phase25_Variation_Prototype_PCM24.wav"))


def source_dir():
    import art_paths
    return art_paths.LEVEL1_MUSIC_2026_11 / "renders" / "GameMaker_Import_Review"


def ffmpeg():
    base = Path("C:/ProgramData/GameMakerStudio2/Cache/runtimes")
    hits = sorted(base.glob("runtime-*/bin/ffmpeg/windows/ffmpeg.exe"))
    if not hits: raise SystemExit("ffmpeg of the GameMaker runtime not found under " + str(base))
    return hits[-1]


def read_pcm24(path):
    with wave.open(str(path), "rb") as w:
        ch, width, rate, n = w.getnchannels(), w.getsampwidth(), w.getframerate(), w.getnframes()
        raw = np.frombuffer(w.readframes(n), dtype=np.uint8)
    if width != 3: raise SystemExit("%s: expected 24 bit PCM, got %d bytes per sample" % (path.name, width))
    b = raw.reshape(-1, 3).astype(np.int32)
    v = b[:, 0] | (b[:, 1] << 8) | (b[:, 2] << 16)
    v = np.where(v >= 1 << 23, v - (1 << 24), v)
    return (v.astype(np.float64) / float(1 << 23)).reshape(-1, ch), rate


def make_loop(x, rate):
    """Cross-fade the tail into the head (equal power); the result is LOOP_XFADE seconds shorter and wraps cleanly."""
    n = int(LOOP_XFADE * rate); total = len(x) - n
    t = np.linspace(0.0, 1.0, n)[:, None]
    out = x[:total].copy()
    out[:n] = x[total:] * np.cos(t * np.pi / 2) + x[:n] * np.sin(t * np.pi / 2)
    return out


def level(x):
    rms = float(np.sqrt(np.mean(x ** 2))); peak = float(np.abs(x).max())
    gain = min(RMS_TARGET / max(rms, 1e-9), PEAK_LIMIT / max(peak, 1e-9))
    return x * gain, rms, peak, gain


def write_wav16(path, x, rate):
    rng = np.random.default_rng(221129)
    d = (rng.random(x.shape) - rng.random(x.shape)) / 32768.0          # triangular dither
    v = np.clip(np.round((x + d) * 32767.0), -32768, 32767).astype("<i2")
    with wave.open(str(path), "wb") as w:
        w.setnchannels(x.shape[1]); w.setsampwidth(2); w.setframerate(rate); w.writeframes(v.tobytes())


def sound_yy(name, seconds, rate):
    # compression 3 = compressed, streamed (music); bitDepth 1 = 16 bit; channelFormat 1 = stereo
    return ('{\n  "$GMSound":"v2",\n  "%%Name":"%s",\n  "audioGroupId":{\n    "name":"audiogroup_default",\n    "path":"audiogroups/audiogroup_default",\n  },\n'
            '  "bitDepth":1,\n  "channelFormat":1,\n  "compression":3,\n  "compressionQuality":6,\n  "conversionMode":0,\n  "duration":%s,\n  "exportDir":"",\n'
            '  "name":"%s",\n  "parent":{\n    "name":"Music",\n    "path":"folders/Audio/Music.yy",\n  },\n  "preload":false,\n  "resourceType":"GMSound",\n'
            '  "resourceVersion":"2.0",\n  "sampleRate":%d,\n  "soundFile":"%s.ogg",\n  "volume":1.0,\n}' % (name, repr(round(seconds, 4)), name, rate, name))


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--check", action="store_true")
    args = ap.parse_args()
    src = source_dir(); built = []
    for name, file in TRACKS:
        p = src / file
        if not p.is_file(): raise SystemExit("missing source " + str(p))
        x, rate = read_pcm24(p)
        loop = make_loop(x, rate)
        out, rms, peak, gain = level(loop)
        seam = float(np.abs(out[0] - out[-1]).max())
        print("%-22s %.1f s -> loop %.1f s, rms %.3f peak %.3f, gain %.2f, step at the wrap %.4f" % (name, len(x) / rate, len(out) / rate, rms, peak, gain, seam))
        built.append((name, out, rate))
    if args.check: return 0
    exe = ffmpeg()
    import gm_project
    proj = gm_project.Project()
    for name, out, rate in built:
        folder = ROOT / "sounds" / name; folder.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory() as tmp:
            wav = Path(tmp) / (name + ".wav"); write_wav16(wav, out, rate)
            ogg = folder / (name + ".ogg")
            r = subprocess.run([str(exe), "-y", "-loglevel", "error", "-i", str(wav), "-c:a", "libvorbis", "-q:a", "6", str(ogg)], capture_output=True, text=True)
            if r.returncode != 0 or not ogg.is_file(): raise SystemExit("ffmpeg failed: " + r.stderr[-400:])
        (folder / (name + ".yy")).write_text(sound_yy(name, len(out) / rate, rate), encoding="utf-8", newline="\r\n")
        proj._register(name, "sounds/%s/%s.yy" % (name, name))
        print("%s: %d KB" % (ogg.name, ogg.stat().st_size // 1024))
    proj.save()
    print("registered: " + (", ".join(proj.added) or "nothing new"))
    return 0


if __name__ == "__main__":
    sys.exit(main())
