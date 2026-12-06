#!/usr/bin/env python3
"""Render the two circular mixes of the forest score from the pinned CC0 recordings."""

from __future__ import annotations

import argparse
import json
import re
import subprocess
from pathlib import Path
from tempfile import TemporaryDirectory

import numpy as np
import soundfile as sf
from scipy import fft, signal

RATE = 48_000
BPM = 75
BEAT = 60 / BPM
BAR = 3
HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
OUTPUT = ROOT / "Audio" / "Music" / "wald_2026-12"
PITCH_CLASS = dict(zip("C C# D D# E F F# G G# A A# B".split(), range(12)))
KEY = {0, 2, 4, 6, 7, 9, 11}

# Bowed bass, upper string voice, and notes for the harp patterns.
HARMONY = {
    "Em9": ("E2", "B2", ("E3", "B3", "F#4", "G4", "B4")),
    "Em7": ("E2", "G2", ("E3", "G3", "B3", "D4", "G4")),
    "Em/B": ("B2", "E3", ("B2", "E3", "B3", "G4", "E4")),
    "Am/E": ("E2", "A2", ("E3", "A3", "B3", "C4", "E4")),
    "Am9": ("A2", "E3", ("A2", "E3", "G3", "B3", "C4")),
    "Bm/E": ("E2", "B2", ("E3", "B3", "F#4", "D4", "A4")),
    "Bm7": ("B2", "F#3", ("B2", "F#3", "A3", "D4", "F#4")),
    "F#ø/E": ("E2", "C3", ("E3", "C4", "F#4", "A4", "E4")),
}

# Eight-bar phrases. Each entry is (start beat, pitch, duration in beats, expression).
CALL = (
    (3.40, "E4", 0.81, .78), (4.39, "F#4", .59, .66),
    (5.05, "G4", 1.77, .87), (7.31, "B4", .62, .68),
    (8.02, "A4", 1.36, .76), (10.02, "G4", 1.94, .72),
    (13.11, "F#4", 1.09, .66), (15.00, "E4", 2.19, .77),
    (18.40, "D4", .90, .64), (19.69, "E4", 2.00, .68),
)
ANSWER = (
    (.72, "B3", 1.16, .69), (2.12, "D4", .62, .64),
    (3.04, "E4", 1.86, .81), (5.51, "G4", .46, .71),
    (6.11, "A4", 1.55, .81), (9.13, "F#4", 1.08, .68),
    (10.44, "G4", .49, .63), (11.00, "E4", 2.62, .75),
    (15.03, "D4", .66, .64), (15.82, "B3", 1.47, .7),
    (18.41, "F#4", 1.28, .67), (20.09, "E4", 2.53, .78),
)
HOLLOW = (
    (1.01, "E4", 2.35, .58), (6.60, "B4", 1.48, .57),
    (9.23, "A4", 2.12, .65), (13.02, "G4", 2.75, .60),
    (17.40, "F#4", .99, .53), (20.00, "E4", 2.01, .59),
)
LATE_CALL = (
    (.80, "E4", .61, .67), (1.54, "F#4", .52, .64),
    (2.16, "G4", 1.46, .78), (5.57, "B4", .48, .66),
    (6.12, "A4", 1.87, .78), (8.60, "G4", .65, .71),
    (9.58, "F#4", 1.42, .69), (11.36, "E4", 2.19, .74),
    (15.27, "D4", 1.49, .68), (17.29, "B3", .87, .65),
    (19.00, "C4", 1.08, .67), (21.16, "E4", 1.82, .72),
)
DISTANT = (
    (2.10, "E5", 1.57, .60), (6.11, "G5", 1.31, .56),
    (10.08, "F#5", .83, .51), (11.01, "E5", 2.18, .58),
    (17.08, "D5", 1.09, .49), (19.23, "E5", 1.43, .52),
)
CELLO_REPLY = (
    (.28, "E3", 2.14, .73), (3.12, "F#3", .88, .61),
    (4.28, "G3", 2.38, .69), (7.36, "E3", 1.48, .64),
    (10.19, "D3", 1.81, .61), (13.36, "C3", 1.67, .6),
    (16.25, "B2", 1.62, .61), (19.11, "E3", 2.57, .67),
)

MAIN = (
    ("Em9", "Em9", "Em7", "Am/E", "Am/E", "Em9", "Bm/E", "Em9"),
    ("Em9", "Em/B", "Am/E", "Am9", "Em7", "Em9", "Bm7", "Em9"),
    ("Am/E", "Am9", "Em9", "Am/E", "Em/B", "Em7", "F#ø/E", "Em9"),
    ("Em9", "Bm/E", "Em7", "Am9", "Am/E", "Em/B", "Bm7", "Em9"),
    ("Em9", "Em7", "Em9", "Am/E", "Am/E", "F#ø/E", "Bm/E", "Em9"),
    ("Em9", "Em9", "Bm/E", "Am/E", "Am9", "Em7", "Em/B", "Em9"),
    ("Em9", "Em/B", "Em7", "Am/E", "Am/E", "F#ø/E", "Bm/E", "Em9"),
    ("Am/E", "Am9", "Em9", "Em7", "Bm/E", "Em9", "Em9", "Em9"),
)
LATE = (
    ("Em9", "Em9", "Em9", "Bm/E", "Am/E", "Em7", "F#ø/E", "Em9"),
    ("Em9", "Em7", "Em/B", "Am/E", "F#ø/E", "Bm/E", "Am/E", "Em9"),
    ("Am/E", "Am9", "Em9", "F#ø/E", "Bm/E", "Em7", "Bm7", "Em9"),
    ("Em9", "Am/E", "Em/B", "F#ø/E", "Bm/E", "Em9", "Em9", "Em9"),
)

HARPS = {
    "open": ((.16, 0, .52), (1.53, 1, .34), (2.70, 2, .28)),
    "theme": ((.04, 0, .60), (.78, 1, .42), (1.66, 3, .46), (2.39, 2, .38)),
    "answer": ((.13, 1, .49), (1.09, 2, .38), (1.74, 4, .45), (2.57, 3, .32)),
    "still": ((.52, 0, .37), (2.14, 2, .25)),
    "late": ((.06, 0, .52), (.88, 1, .39), (1.52, 2, .44), (2.20, 1, .37), (2.72, 3, .24)),
}
PAN = {"harp": -.27, "cello": -.07, "clarinet": .15, "flute": .35}


def midi(note):
    pitch, octave = note[:-1], int(note[-1])
    return 12 * (octave + 1) + PITCH_CLASS[pitch]


def hz(pitch):
    return 440 * 2 ** ((pitch - 69) / 12)


def tone_filter(samples, cutoff, kind, rate=RATE):
    sos = signal.butter(2, cutoff, kind, fs=rate, output="sos").astype(np.float32)
    return signal.sosfilt(sos, samples, axis=0)


def sample_bank(folder):
    manifest = json.loads((HERE / "wald_samples.json").read_text(encoding="utf-8"))
    bank = {}
    for instrument, files in manifest["instrumente"].items():
        bank[instrument] = []
        for filename in files:
            path = folder / Path(filename).name
            samples, rate = sf.read(path, dtype="float32", always_2d=True)
            note = re.search(r"_([A-G]#?[0-9])_", path.name)[1]
            # The bowed and wind filenames use C3 for middle C. The harp uses C4.
            nominal_pitch = midi(note) + (0 if instrument == "harp" else 12)
            mid = samples.mean(axis=1)
            peak = np.max(np.abs(mid))
            onset = np.flatnonzero(np.abs(mid) > .035 * peak)[0]
            trim = max(0, onset - int(.014 * rate))
            reference = mid[onset + int(.16 * rate):onset + int(.69 * rate)]
            ac = signal.correlate(reference, reference, method="fft")[len(reference) - 1:]
            period = rate / hz(nominal_pitch)
            lo, hi = max(2, int(period * .955)), int(period * 1.045) + 1
            k = lo + int(np.argmax(ac[lo:hi]))
            left, center, right = ac[k - 1:k + 2]
            curvature = left - 2 * center + right
            correction = np.clip(.5 * (left - right) / curvature, -.5, .5) if curvature < 0 else 0
            measured_hz = rate / (k + correction)
            samples = tone_filter(samples[trim:], 38, "highpass", rate)
            cutoff = {"harp": 5700, "cello": 3800, "clarinet": 5100, "flute": 5800}[instrument]
            samples = tone_filter(samples, cutoff, "lowpass", rate)
            reference = samples[:int(rate * (.21 if instrument == "harp" else .85))]
            rms = np.sqrt(np.mean(reference ** 2))
            bank[instrument].append((nominal_pitch, measured_hz, rate, samples / max(rms, .001)))
    return bank


def put(track, start, sound):
    """Lay the release and the room tail across the loop boundary."""
    start %= len(track)
    count = min(len(sound), len(track) - start)
    track[start:start + count] += sound[:count]
    track[:len(sound) - count] += sound[count:]


def envelope(value, count, fade_in, fade_out):
    fade_in = min(int(fade_in * RATE), count // 2)
    fade_out = min(int(fade_out * RATE), count - fade_in)
    if fade_in:
        value[:fade_in] *= np.sin(np.linspace(0, np.pi / 2, fade_in, dtype=np.float32)) ** 2
    if fade_out:
        value[-fade_out:] *= np.cos(np.linspace(0, np.pi / 2, fade_out, dtype=np.float32)) ** 2


def stereo(mono, pan):
    angle = (pan + 1) * np.pi / 4
    return mono[:, None] * np.array([np.cos(angle), np.sin(angle)], dtype=np.float32)


class Mix:
    def __init__(self, bank, bars, seed):
        self.bank = bank
        self.rng = np.random.default_rng(seed)
        self.bars = bars
        length = round(bars * BAR * BEAT * RATE)
        self.dry = np.zeros((length, 2), dtype=np.float32)
        self.send = np.zeros_like(self.dry)

    def play(self, instrument, beat, note, duration, expression, *, pan=None):
        pitch = midi(note)
        if pitch % 12 not in KEY:
            raise ValueError(f"{note} lies outside E natural minor")
        _, root, source_rate, sample = min(self.bank[instrument], key=lambda v: abs(v[0] - pitch))
        released = {"harp": 1.45, "cello": .28, "clarinet": .20, "flute": .28}[instrument]
        t = np.arange(round((duration * BEAT + released) * RATE), dtype=np.float64) / RATE
        cents = self.rng.uniform(-2.2, 2.2)
        offset = t * source_rate * hz(pitch + cents / 100) / root
        recorded = np.arange(len(sample))
        left = np.interp(offset, recorded, sample[:, 0], right=0).astype(np.float32)
        right = np.interp(offset, recorded, sample[:, 1], right=0).astype(np.float32)
        pan = PAN[instrument] if pan is None else pan
        body = stereo((left + right) * .5, pan)
        body += (left - right)[:, None] * np.array([.16, -.16], dtype=np.float32)
        attack = {"harp": .007, "cello": .17, "clarinet": .051, "flute": .08}[instrument]
        env = np.ones(len(body), dtype=np.float32)
        envelope(env, len(body), attack * self.rng.uniform(.85, 1.18), released)
        if instrument == "harp":
            damping = np.exp(-t * (1.1 + (1 - expression) * 1.20))
            env *= damping
        else:
            shape = np.interp(t, [0, .22, max(.23, duration * BEAT), t[-1]], [.61, 1, .80, .65])
            env *= shape
        level = {"harp": .072, "cello": .053, "clarinet": .10, "flute": .054}[instrument]
        body *= (env * expression * level * self.rng.uniform(.93, 1.07))[:, None]
        start = round((beat * BEAT + self.rng.uniform(-.019, .025)) * RATE)
        put(self.dry, start, body)
        put(self.send, start, body * {"harp": .43, "cello": .32, "clarinet": .44, "flute": .60}[instrument])

    def phrase(self, bar, instrument, notes, gain=1):
        for start, note, duration, expression in notes:
            self.play(instrument, bar * BAR + start, note, duration, expression * gain)

    def wood(self, beat, emphasis, pan):
        # A low knock with a short, band-limited impact, mixed well below the melody.
        t = np.arange(int(.48 * RATE), dtype=np.float32) / RATE
        noise = self.rng.standard_normal(len(t)).astype(np.float32)
        air = tone_filter(tone_filter(noise, 280, "highpass"), 1900, "lowpass")
        low = np.sin(2 * np.pi * 82.4 * t) * np.exp(-t * 10)
        rim = np.sin(2 * np.pi * 193 * t) * np.exp(-t * 24)
        tap = .78 * low + .22 * rim + .15 * air * np.exp(-t * 49)
        envelope(tap, len(t), .008, .07)
        body = stereo(tap, pan) * emphasis * .027
        start = round((beat * BEAT + self.rng.uniform(-.014, .014)) * RATE)
        put(self.dry, start, body)
        put(self.send, start, body * .8)

    def atmosphere(self, late):
        # A periodic low E/B resonance under the real recordings. Integer cycle counts
        # keep the sound and its modulation continuous at the joint.
        n = len(self.dry)
        t = np.arange(n, dtype=np.float32) / n
        swell = .69 + .18 * np.sin(2 * np.pi * (1.5 + 3 * t)) + .10 * np.cos(2 * np.pi * 7 * t)
        for pitch, level, pan in ((28, .010, -.02), (40, .012, .04), (47, .0036, -.32), (52, .0032, .32)):
            cycles = round(hz(pitch) * n / RATE)
            modulation = .28 * np.sin(2 * np.pi * 11 * t + pitch)
            wave = np.sin(2 * np.pi * np.remainder(cycles * t, 1) + modulation)
            self.dry += stereo(wave * swell * level * (1.25 if late else 1), pan)

    def finish(self):
        # Two diffuse room responses with early wall reflections and darker late reflections.
        length = len(self.dry)
        n = int(3.55 * RATE)
        t = np.arange(n, dtype=np.float32) / RATE
        wet = np.empty_like(self.dry)
        responses = []
        for side in range(2):
            noise = self.rng.standard_normal(n).astype(np.float32)
            reflections = tone_filter(tone_filter(noise, 185, "highpass"), 3300, "lowpass")
            reflections *= np.exp(-t * 2.32) * np.minimum(1, t / .089) ** 2
            reflections *= .79 / np.sqrt(np.sum(reflections ** 2))
            for delay, gain in ((.022, .14), (.039, -.075), (.059, .095), (.106, .07)):
                reflections[round((delay + side * .005) * RATE)] += gain
            responses.append(reflections)
        for side, reflections in enumerate(responses):
            source = .76 * self.send[:, side] + .24 * self.send[:, 1 - side]
            wet[:, side] = fft.irfft(fft.rfft(source) * fft.rfft(reflections, length), length)
        mix = self.dry + wet
        # Forward and reverse filtering limit infrasonic energy without shifting the joint.
        guard = RATE
        padded = np.concatenate((mix[-guard:], mix, mix[:guard]))
        padded = tone_filter(tone_filter(padded, 31, "highpass")[::-1], 31, "highpass")[::-1]
        return padded[guard:-guard].copy()


def accompaniment(mix, score, styles, late):
    previous = None
    for block, progression in enumerate(score):
        style = styles[block]
        for measure, chord in enumerate(progression):
            bar = block * 8 + measure
            start = bar * BAR
            bass, upper, harp = HARMONY[chord]
            is_entry = late and bar < 2
            repose = bar >= mix.bars - 2
            # Tie repeated bass notes so every bar does not announce itself.
            if bass != previous or bar % 2 == 0:
                tied = measure < 7 and HARMONY[progression[measure + 1]][0] == bass and bar % 2 == 0
                level = .66 if late else .60
                mix.play("cello", start - .04, bass, 5.86 if tied else 2.90, level * (.74 if is_entry else 1))
            previous = bass
            if (measure in (0, 2, 3, 5, 6) or late) and not is_entry and not repose:
                delay = .54 if measure % 2 == 0 else .97
                mix.play("cello", start + delay, upper, 2.19, .34 if late else .25, pan=-.29)
            if is_entry:
                pattern = ((1.85, 0, .26),) if bar == 1 else ()
            elif repose:
                pattern = HARPS["still"]
            else:
                pattern = HARPS[style if measure != 3 or style == "still" else "answer"]
            for offset, index, level in pattern:
                mix.play("harp", start + offset, harp[index], 1.53 - .11 * index, level)
            if late and 2 <= bar < mix.bars - 2:
                if measure % 2 == 0 or block >= 2:
                    mix.wood(start + .08, .8, -.19)
                if measure in (2, 3, 6):
                    mix.wood(start + 1.74, .53, .29)
                if block == 2 and measure % 2:
                    mix.wood(start + 2.55, .35, -.27)
            if not late and bar in (18, 22, 27, 35, 51, 56):
                mix.wood(start + 1.89, .45, .27)


def compose(bank, late):
    score = LATE if late else MAIN
    mix = Mix(bank, len(score) * 8, 20125 if late else 20101)
    mix.atmosphere(late)
    if late:
        accompaniment(mix, score, ("open", "late", "late", "answer"), True)
        mix.phrase(0, "cello", CELLO_REPLY[4:], .62)
        mix.phrase(8, "clarinet", LATE_CALL)
        mix.phrase(16, "cello", CELLO_REPLY, 1.07)
        mix.phrase(16, "flute", DISTANT, .83)
        mix.phrase(24, "clarinet", CALL[:8], .87)
        mix.phrase(24, "flute", DISTANT[:4], .67)
    else:
        accompaniment(mix, score, ("open", "theme", "answer", "theme", "still", "open", "theme", "answer"), False)
        mix.phrase(0, "clarinet", CALL)
        mix.phrase(8, "clarinet", ANSWER, .92)
        mix.phrase(8, "flute", DISTANT[2:], .69)
        mix.phrase(16, "clarinet", HOLLOW, .89)
        mix.phrase(16, "cello", CELLO_REPLY[2:6], .81)
        mix.phrase(24, "clarinet", CALL, 1.03)
        mix.phrase(24, "flute", DISTANT, .68)
        mix.phrase(32, "cello", CELLO_REPLY, .93)
        mix.phrase(32, "flute", DISTANT[2:], .67)
        mix.phrase(40, "clarinet", HOLLOW, .77)
        mix.phrase(48, "clarinet", LATE_CALL, .97)
        mix.phrase(48, "flute", DISTANT, .78)
        mix.phrase(56, "clarinet", ANSWER[:8], .78)
    return mix.finish()


def levels(audio):
    # ITU-R BS.1770, stereo at 48 kHz. True peak estimated with 4x oversampling.
    k_weight = [
        [1.53512485958697, -2.69169618940638, 1.19839281085285, 1, -1.69065929318241, .73248077421585],
        [1, -2, 1, 1, -1.99004745483398, .99007225036621],
    ]
    weighted = signal.sosfilt(k_weight, audio, axis=0)
    samples = RATE // 10
    weighted = weighted[:len(weighted) // samples * samples]
    steps = np.mean(weighted.reshape(-1, samples, 2) ** 2, axis=1).sum(axis=1)
    blocks = np.convolve(steps, np.full(4, .25), mode="valid")
    audible = blocks[blocks > 10 ** ((-70 + .691) / 10)]
    gated = audible[audible > .1 * audible.mean()]
    lufs = -.691 + 10 * np.log10(gated.mean())
    peak = max(np.abs(signal.resample_poly(ch, 4, 1)).max() for ch in audio.T)
    return lufs, 20 * np.log10(peak)


def render(exe, track, title, output, target):
    lufs, peak = levels(track)
    gain_db = min(target - lufs, -2 - peak)
    with TemporaryDirectory(prefix="wald_music_") as folder:
        raw = Path(folder) / "mix.wav"
        sf.write(raw, track * (10 ** (gain_db / 20)), RATE, subtype="PCM_24")
        result = subprocess.run([
            str(exe), "-hide_banner", "-loglevel", "error", "-nostdin", "-y", "-i", str(raw),
            "-c:a", "libvorbis", "-q:a", "6", "-metadata", f"title={title}",
            "-metadata", "artist=FirstGame", str(output),
        ], capture_output=True, text=True, encoding="utf-8", errors="replace")
        if result.returncode:
            raise SystemExit(result.stderr)


def verify(path, bars):
    audio, rate = sf.read(path, dtype="float32", always_2d=True)
    assert rate == RATE and audio.shape == (round(RATE * bars * BAR * BEAT), 2), path
    assert np.isfinite(audio).all(), path
    lufs, peak = levels(audio)
    assert -21 <= lufs <= -16 and peak <= -1.0, (path, lufs, peak)
    rms_by_window = np.sqrt(np.mean(audio.reshape(-1, RATE // 5, 2) ** 2, axis=(1, 2)))
    assert np.min(rms_by_window) > .003, path
    seam = float(np.max(np.abs(audio[0] - audio[-1])))
    assert seam < .025, (path, seam)
    print(f"PASS {path.name}: {len(audio)/rate:.1f} s, {lufs:.1f} LUFS, {peak:.1f} dBTP, Loop-Sprung {seam:.5f}")
    return audio


def verify_crossfade(main, late):
    n = round(2.5 * RATE)
    fade = np.linspace(0, 1, n, dtype=np.float32)[:, None]
    worst_peak = 0.0
    lowest_level = 1.0
    for i in range(0, len(main), RATE // 5):
        clip = main[(np.arange(n) + i) % len(main)] * (1 - fade) + late[:n] * fade
        worst_peak = max(worst_peak, float(np.max(np.abs(clip))))
        lowest_level = min(lowest_level, float(np.sqrt(np.mean(clip ** 2))))
    assert worst_peak < .90 and lowest_level > .008, (worst_peak, lowest_level)
    print(f"PASS 2,5 s Überblendung an {len(main)//(RATE//5)} Positionen: Peak {worst_peak:.3f}, niedrigster RMS {lowest_level:.3f}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ffmpeg", type=Path)
    parser.add_argument("--samples", type=Path, help="directory with the WAVs listed in wald_samples.json")
    parser.add_argument("--output", type=Path, default=OUTPUT)
    parser.add_argument("--check", action="store_true", help="verify the encoded files without re-rendering")
    args = parser.parse_args()
    tracks = (("mondpilzpfad.ogg", "Mondpilzpfad", 64, -19.0), ("das_tor_im_nebel.ogg", "Das Tor im Nebel", 32, -18.0))
    if not args.check:
        if args.samples is None or args.ffmpeg is None:
            parser.error("--samples and --ffmpeg are required when rendering")
        bank = sample_bank(args.samples)
        args.output.mkdir(parents=True, exist_ok=True)
        for index, (file, title, _, target) in enumerate(tracks):
            render(args.ffmpeg, compose(bank, index == 1), title, args.output / file, target)
    decoded = [verify(args.output / file, bars) for file, _, bars, _ in tracks]
    verify_crossfade(*decoded)


if __name__ == "__main__":
    main()
