# K63 (14.12.2026): builds the recorded sound effects of the game from the picks in recorded_picks.py.
#   python Audio/Sources/build_recorded_sfx.py analyze [cue ...]   where each source is and which takes it holds
#   python Audio/Sources/build_recorded_sfx.py build [cue ...]     cuts, levels and writes the sounds
#   python Audio/Sources/build_recorded_sfx.py check               every sound of slots.json has its file and its source
# Every source is one file of a Sonniss GDC bundle, loaded on its own (sonniss.fetch) and cached outside git.
# Output: godot/assets/sfx/<cue>_<n>.wav (mono, 44.1 kHz, 16 bit) with slots.json, which names the variants of every
# cue, and Audio/Recorded/sources.json: for every sound the bundle part, the file inside it, the take and the cut, so
# each sound can be traced to its recording and rebuilt. Sounds of the Godot version alone: build_godot_sfx.py.
import hashlib, io, json, os, re, sys
import numpy as np
import soundfile as sf
from scipy.signal import resample_poly, butter, sosfilt
from math import gcd

HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
sys.path.insert(0, HERE)
import sonniss
from recorded_picks import PICKS

SR = 44100; OUT = os.path.join(ROOT, "Audio", "Recorded"); SFX = os.path.join(ROOT, "godot", "assets", "sfx")
_rows = None


def rows():
    global _rows
    if _rows is None:
        _rows = []
        for url, name, size in sonniss.members():
            if name.lower().endswith(".wav"):
                p = name.split("/"); _rows.append((url, name, p[-2] if len(p) > 1 else "", p[-1]))
    return _rows


def resolve(lib, fname):
    """The one bundle file whose library folder holds lib and whose file name holds fname (case ignored)."""
    hits = [r for r in rows() if lib.lower() in r[2].lower() and fname.lower() in r[3].lower()]
    if not hits: raise SystemExit("no source for %r / %r" % (lib, fname))
    hits.sort(key=lambda r: (len(r[3]), r[1]))  # same file in two bundle folders: the shortest name, then the path
    return hits[0][0], hits[0][1], len(hits)


def load(url, member):
    path = sonniss.fetch(url, member)
    try:
        x, sr = sf.read(path, always_2d=True, dtype="float64")
    except Exception:
        from scipy.io import wavfile
        sr, x = wavfile.read(path); x = np.asarray(x, dtype="float64")
        if x.ndim == 1: x = x[:, None]
        if np.issubdtype(np.asarray(x).dtype, np.integer) or np.abs(x).max() > 2: x = x / max(1.0, np.abs(x).max())
    m = x.mean(axis=1)
    if np.abs(m).max() < .25 * np.abs(x).max():  # channels cancel each other (M/S): take the first channel
        m = x[:, 0]
    if sr != SR: g = gcd(int(sr), SR); m = resample_poly(m, SR // g, int(sr) // g)
    m = sosfilt(butter(2, 30, "highpass", fs=SR, output="sos"), m)
    return m, sr, x.shape[1]


def env_db(m, win=.01):
    n = int(SR * win); k = len(m) // n
    if k == 0: return np.array([-120.0]), n
    e = np.sqrt((m[:k * n].reshape(k, n) ** 2).mean(axis=1) + 1e-12)
    return 20 * np.log10(e), n


def takes(m):
    """Single sounds in a recording: stretches above (peak - 30 dB), gaps under 150 ms joined; strongest first."""
    e, n = env_db(m); top = e.max(); on = e > top - 30; ev = []; i = 0
    while i < len(on):
        if on[i]:
            j = i
            while j < len(on) and (on[j] or (j + 15 < len(on) and on[j:j + 15].any())): j += 1
            if j - i >= 4: ev.append([i, j])
            i = j
        else: i += 1
    out = []
    for a, b in ev:
        pk = e[a:b].max(); t = b  # let the tail ring out to 45 dB under the take's own peak
        while t < len(e) and e[t] > pk - 45 and not any(a2 == t for a2, _ in ev): t += 1
        out.append(dict(start=a * n / SR, end=t * n / SR, peak=float(pk)))
    order = sorted(range(len(out)), key=lambda k: -out[k]["peak"])
    for rank, k in enumerate(order): out[k]["rank"] = rank
    return out


def cut(m, t, length, window=False):
    a = max(0, int((t["start"] - .004) * SR)); b = min(len(m), a + int(length * SR)) if window else min(len(m), int(t["end"] * SR), a + int(length * SR))
    y = m[a:b].copy(); fi = min(len(y), int(.003 * SR)); y[:fi] *= np.linspace(0, 1, fi)
    fo = min(len(y), max(int(.02 * SR), int(len(y) * .25))); y[len(y) - fo:] *= np.cos(np.linspace(0, np.pi / 2, fo)) ** 2
    return y, a / SR, b / SR


CEIL = 10 ** (-1 / 20)  # -1 dBFS
MAX_LIMIT = 6.0         # dB of peak limiting at most, so short hard hits reach about the level of the others


def limit(y, rel=.05):
    """Peak limiter to CEIL: 2 ms look-ahead, instant attack, 50 ms release (short transients lose their very tip only)."""
    from scipy.ndimage import minimum_filter1d, uniform_filter1d
    k = int(.002 * SR); need = np.minimum(1.0, CEIL / np.maximum(np.abs(y), 1e-9))
    g = uniform_filter1d(minimum_filter1d(need, size=4 * k + 1), size=2 * k + 1)
    out = np.empty_like(g); cur = 1.0; c = np.exp(-1 / (rel * SR))
    for i in range(len(g)):
        cur = g[i] if g[i] < cur else c * cur + (1 - c) * g[i]; out[i] = cur
    return np.clip(y * out, -CEIL, CEIL)


def level(y, lvl):
    """Loudest 300 ms to lvl dB RMS; peaks over -1 dBFS are limited, by MAX_LIMIT dB at most (then the sound stays quieter)."""
    w = int(.3 * SR); c2 = np.concatenate([[0.0], np.cumsum(y ** 2)])
    c = ((c2[w:] - c2[:-w]) / w).max() if len(y) > w else (y ** 2).mean()
    g = 10 ** ((lvl - 10 * np.log10(c + 1e-12)) / 20); pk = np.abs(y).max() * g
    if pk > CEIL * 10 ** (MAX_LIMIT / 20): g *= CEIL * 10 ** (MAX_LIMIT / 20) / pk
    return limit(y * g)


def plan(cue):
    """(url, member, take, mix) for every variant of a cue."""
    P = PICKS[cue]; out = []
    for lib, fname, tk in P["src"]:
        url, member, nhit = resolve(lib, fname); m, sr, ch = load(url, member); T = takes(m)
        if not T: raise SystemExit("%s: no take in %s" % (cue, member))
        idx = tk if isinstance(tk, list) else [k for k in sorted(range(len(T)), key=lambda k: T[k]["rank"])][:tk]
        for k in idx:
            if isinstance(k, float):  # a start in seconds inside one long take (field recordings): a window of len seconds
                T2 = T + [dict(start=k, end=k + P["len"], peak=0.0, rank=99)]; out.append((url, member, m, T2, len(T2) - 1))
            else: out.append((url, member, m, T, min(k, len(T) - 1)))
    return out[:P["n"]]


def analyze(cues):
    for cue in cues:
        print("##", cue)
        for lib, fname, tk in PICKS[cue]["src"]:
            url, member, nhit = resolve(lib, fname); m, sr, ch = load(url, member); T = takes(m)
            print("  %s | %s  (%d Hz, %d ch, %.1f s, %d takes%s)" % (member.split("/")[-2][:40], member.split("/")[-1][:70], sr, ch, len(m) / SR, len(T), ", %d same names" % nhit if nhit > 1 else ""))
            for k, t in sorted(enumerate(T), key=lambda kt: kt[1]["rank"])[:5]:
                print("     take %d: %.2f-%.2f s (%.2f s) peak %.0f dB" % (k, t["start"], t["end"], t["end"] - t["start"], t["peak"]))


def books():
    return (json.load(io.open(os.path.join(OUT, "sources.json"), encoding="utf-8")),
            json.load(io.open(os.path.join(SFX, "slots.json"), encoding="utf-8")))


def save(prov, slots):
    with io.open(os.path.join(OUT, "sources.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(dict(sorted(prov.items())), f, ensure_ascii=False, indent=1)
    with io.open(os.path.join(SFX, "slots.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump(slots, f, indent=1)


def build(cues):
    prov, slots = books()
    for cue in cues:
        P = PICKS[cue]; V = plan(cue); old = slots.get(cue, [])
        slots[cue] = ["%s_%d.wav" % (cue, i) for i in range(1, len(V) + 1)]
        for i, (url, member, m, T, k) in enumerate(V, 1):
            y, a, b = cut(m, T[k], P["len"], P.get("mix") == "window"); y = level(y, P["lvl"])
            pcm = (np.clip(y, -1, 1) * 32767).astype("<i2")
            sf.write(os.path.join(SFX, "%s_%d.wav" % (cue, i)), pcm, SR, subtype="PCM_16")
            prov["sfx_rec_%s_%d" % (cue, i)] = dict(cue=cue, part=url, file=member, take=k, cut=[round(a, 3), round(b, 3)],
                                                    seconds=round(len(y) / SR, 3), sha256=hashlib.sha256(pcm.tobytes()).hexdigest())
        for f in set(old) - set(slots[cue]):  # fewer variants than before: drop the rest
            prov.pop("sfx_rec_" + f[:-4], None)
            for path in (os.path.join(SFX, f), os.path.join(SFX, f + ".import")):
                if os.path.exists(path): os.remove(path)
        print("%-16s %d variants" % (cue, len(V)))
    save(prov, slots)


def check():
    """Every variant slots.json names has its file, and every cue the game takes from the recordings has its source."""
    prov, slots = books(); bad = []
    for cue, files in slots.items():
        bad += ["missing " + f for f in files if not os.path.exists(os.path.join(SFX, f))]
        if cue in PICKS:
            bad += ["no source: " + f for f in files if "sfx_rec_" + f[:-4] not in prov]
    print("\n".join(bad) or "check ok: %d cues, %d files" % (len(slots), sum(map(len, slots.values()))))
    return 1 if bad else 0


if __name__ == "__main__":
    mode = sys.argv[1] if len(sys.argv) > 1 else "check"; cues = sys.argv[2:]
    if mode == "analyze": analyze(cues or list(PICKS))
    elif mode == "build": build(cues or [c for c in books()[1] if c in PICKS])
    else: sys.exit(check())
