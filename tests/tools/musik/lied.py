"""Songs from the local music model (ACE-Step 1.5, MIT licence) in the ComfyUI of the image AI (C:\\BildKI).

  python tests/tools/musik/lied.py machen NAME --stil "..." [--text DATEI] [--sekunden 120] [--bpm 96]
        [--tonart "D minor"] [--takt 4] [--sprache en] [--seed 1] [--varianten 2] [--warten]
        [--grundlage NAME_SEED --neu 0.65 [--ohne-plan]]
  python tests/tools/musik/lied.py schneiden NAME_SEED NEU_SEED --teile "15.81-56.49,91.75-"   # a tighter arrangement
  python tests/tools/musik/lied.py einbauen NAME_SEED KEY   # a chosen song becomes godot/assets/music/KEY.ogg
  python tests/tools/musik/lied.py liste

machen writes NAME_<seed>.flac (the original), .mp3 (to listen) and .json (how it was made) to C:\\BildKI\\musik.
The model often ends a piece before the asked length: the .mp3 and the piece in the game are cut to the music
(silence at both ends off, the last two seconds faded out), because the game plays every piece in a loop.
--grundlage takes a piece of C:\\BildKI\\musik as the base of the new one: its course and chords stay, --stil says what
is played instead. --neu is the share that is made new (0.4 close to the base, 0.8 nearly free); the length is that
of the base. --ohne-plan leaves out the model's own plan of the song, so the base leads more strongly.
schneiden joins parts of a piece (seconds, an open end is the end of the piece) on short crossfades into a new one,
e.g. a shorter way in or without a long first part. The cuts belong on the beat; the tool does not look for it.
Without --text the piece is instrumental. The server must run (docs/Systeme/Bild-KI.md); while it paints, machen
refuses unless --warten is given, because both models do not fit into the graphics memory at once.
einbauen levels to -16 LUFS and writes Ogg like the other pieces (Audio/Sources/build_music.py); which piece a
world plays is the list WORLDS in godot/scripts/view/music.gd.
"""
import argparse
import json
import re
import shutil
import subprocess
import sys
import time
import urllib.parse
import urllib.request
from pathlib import Path

SERVER = "http://127.0.0.1:8188"
MODEL = "ace_step_1.5_turbo_aio.safetensors"
OUT = Path(r"C:\BildKI\musik")
INPUT = Path(r"C:\BildKI\ComfyUI_windows_portable\ComfyUI\input")   # where LoadAudio of ComfyUI reads the base from
SERVER_OUT = INPUT.parent / "output"   # where SaveAudio of ComfyUI leaves its own copy of every piece
ROOT = Path(__file__).resolve().parents[3]
GAME = ROOT / "godot" / "assets" / "music"
SOURCES = ROOT / "Audio" / "Music" / "ki"
LUFS = -16
KEYS = [n + " " + m for n in ("C", "C#", "Db", "D", "D#", "Eb", "E", "F", "F#", "Gb", "G", "G#", "Ab", "A", "A#", "Bb", "B")
        for m in ("major", "minor")]


def call(path, data=None, timeout=20):
    req = urllib.request.Request(SERVER + path, data=None if data is None else json.dumps(data).encode("utf-8"),
                                 headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return json.loads(r.read().decode("utf-8"))


def music_span(flac):
    """Where the music of a file begins and ends in seconds (silence of a second or more at both ends is not music)."""
    total = float(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(flac)],
                                 capture_output=True, text=True, check=True).stdout.strip())
    log = subprocess.run(["ffmpeg", "-hide_banner", "-nostats", "-i", str(flac), "-af", "silencedetect=noise=-50dB:d=1.0", "-f", "null", "-"],
                         capture_output=True, text=True).stderr
    marks = [(m.group(1), float(m.group(2))) for m in re.finditer(r"silence_(start|end): (-?[0-9.]+)", log)]
    start, end = 0.0, total
    if len(marks) >= 2 and marks[0][0] == "start" and marks[0][1] < 0.2 and marks[1][0] == "end":
        start = marks[1][1]
    if marks and marks[-1][0] == "start":
        end = marks[-1][1]
    elif len(marks) >= 2 and marks[-1][0] == "end" and marks[-1][1] > total - 0.2:
        end = marks[-2][1]
    if end - start < 10.0:
        start, end = 0.0, total
    return start, end, total


def chain(flac, start, end):
    """The filter of both outputs: cut to the music, a soft start and end for the loop, the level of the other pieces.
    The level is measured first and then set in one step: in a single pass a dense piece comes out 1.5 dB too loud."""
    n = end - start
    shape = (f"atrim=start={start:.3f}:end={end:.3f},asetpts=PTS-STARTPTS,afade=t=in:d=0.05,"
             f"afade=t=out:st={max(0.0, n - 2.0):.3f}:d=2.0")
    level = f"loudnorm=I={LUFS}:TP=-1.5:LRA=11"
    log = subprocess.run(["ffmpeg", "-hide_banner", "-nostats", "-i", str(flac), "-vn", "-af", shape + "," + level + ":print_format=json",
                          "-f", "null", "-"], capture_output=True, text=True).stderr
    m = json.loads(log[log.rindex("{"):log.rindex("}") + 1])
    return (shape + "," + level + f":measured_I={m['input_i']}:measured_TP={m['input_tp']}:measured_LRA={m['input_lra']}"
            f":measured_thresh={m['input_thresh']}:offset={m['target_offset']}:linear=true")


def listen(name):
    """NAME.mp3 beside NAME.flac, cut like the piece in the game; returns the seconds of music."""
    flac = OUT / (name + ".flac")
    start, end, _total = music_span(flac)
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(flac), "-vn", "-af", chain(flac, start, end),
                    "-ar", "44100", "-ac", "2", "-c:a", "libmp3lame", "-b:a", "192k", str(OUT / (name + ".mp3"))], check=True)
    return end - start


def graph(a, seed, prefix):
    """The workflow "ACE-Step 1.5 Music Generation AIO" of ComfyUI in the form of its interface."""
    g = {
        "1": {"class_type": "CheckpointLoaderSimple", "inputs": {"ckpt_name": MODEL}},
        "2": {"class_type": "ModelSamplingAuraFlow", "inputs": {"model": ["1", 0], "shift": 3.0}},
        "3": {"class_type": "TextEncodeAceStepAudio1.5", "inputs": {
            "clip": ["1", 1], "tags": a.stil, "lyrics": a.lyrics, "seed": seed, "bpm": a.bpm, "duration": float(a.sekunden),
            "timesignature": str(a.takt), "language": a.sprache, "keyscale": a.tonart, "generate_audio_codes": not a.ohne_plan,
            "cfg_scale": 2.0, "temperature": 0.85, "top_p": 0.9, "top_k": 0, "min_p": 0.0}},
        "4": {"class_type": "ConditioningZeroOut", "inputs": {"conditioning": ["3", 0]}},
        "5": {"class_type": "EmptyAceStep1.5LatentAudio", "inputs": {"seconds": float(a.sekunden), "batch_size": 1}},
        "6": {"class_type": "KSampler", "inputs": {
            "model": ["2", 0], "positive": ["3", 0], "negative": ["4", 0], "latent_image": ["5", 0], "seed": seed,
            "steps": 8, "cfg": 1.0, "sampler_name": "euler", "scheduler": "simple", "denoise": a.neu if a.quelle else 1.0}},
        "7": {"class_type": "VAEDecodeAudio", "inputs": {"samples": ["6", 0], "vae": ["1", 2]}},
        "8": {"class_type": "SaveAudio", "inputs": {"audio": ["7", 0], "filename_prefix": prefix}},
    }
    if a.quelle:   # the base instead of the empty start: only the share --neu of the way is made new
        g["9"] = {"class_type": "LoadAudio", "inputs": {"audio": a.quelle}}
        g["5"] = {"class_type": "VAEEncodeAudio", "inputs": {"audio": ["9", 0], "vae": ["1", 2]}}
    return g


def ready(wait):
    try:
        q = call("/queue", timeout=5)
    except Exception:
        sys.exit("FEHLER: Die Bild-KI laeuft nicht (Start: docs/Systeme/Bild-KI.md).")
    busy = len(q.get("queue_running", [])) + len(q.get("queue_pending", []))
    if busy and not wait:
        sys.exit(f"BELEGT: Die Bild-KI arbeitet gerade ({busy} Auftraege). Spaeter noch einmal oder mit --warten.")
    known = call("/object_info/CheckpointLoaderSimple")["CheckpointLoaderSimple"]["input"]["required"]["ckpt_name"][0]
    if MODEL not in known:
        sys.exit(f"FEHLER: Das Musikmodell fehlt (models/checkpoints/{MODEL}).")


def make(a):
    if a.tonart not in KEYS:
        sys.exit("FEHLER: --tonart so wie \"D minor\" oder \"F# major\".")
    a.lyrics = Path(a.text).read_text(encoding="utf-8").strip() if a.text else "[instrumental]"
    a.quelle = ""
    if a.grundlage:
        base = OUT / (a.grundlage + ".flac")
        if not base.exists():
            sys.exit(f"FEHLER: {base} fehlt (liste zeigt, was es gibt).")
        if not 0.05 <= a.neu <= 1.0:
            sys.exit("FEHLER: --neu zwischen 0.05 und 1.0.")
        start, end, _total = music_span(base)
        a.sekunden = int(round(end - start))
        a.quelle = "musik_" + a.grundlage + ".flac"
        cut = INPUT / a.quelle
        if not cut.exists() or cut.stat().st_mtime < base.stat().st_mtime:   # not again while a job may be reading it
            subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(base), "-vn", "-af",
                            f"atrim=start={start:.3f}:end={end:.3f},asetpts=PTS-STARTPTS", str(cut)], check=True)
    ready(a.warten)
    OUT.mkdir(parents=True, exist_ok=True)
    made = []
    for i in range(a.varianten):
        seed = a.seed + i
        name = f"{a.name}_{seed}"
        t0 = time.time()
        pid = call("/prompt", {"prompt": graph(a, seed, "musik/" + name)})["prompt_id"]
        item = None
        while item is None:
            time.sleep(2.0)
            h = call("/history/" + pid).get(pid)
            if h and h.get("status", {}).get("completed"):
                item = h
            elif h and h.get("status", {}).get("status_str") == "error":
                sys.exit("FEHLER im Modell: " + json.dumps(h["status"].get("messages", [])[-1:], ensure_ascii=False)[:600])
            elif time.time() - t0 > a.frist:
                sys.exit(f"FEHLER: nach {a.frist} s kein Ergebnis.")
        files = [f for out in item["outputs"].values() for f in out.get("audio", [])]
        if not files:
            sys.exit("FEHLER: kein Ton im Ergebnis.")
        f = files[0]
        url = SERVER + "/view?" + urllib.parse.urlencode({"filename": f["filename"], "subfolder": f.get("subfolder", ""), "type": f.get("type", "output")})
        flac = OUT / (name + ".flac")
        with urllib.request.urlopen(url, timeout=120) as r:
            flac.write_bytes(r.read())
        if f.get("type", "output") == "output":   # one file is enough: the server's copy goes
            try:
                (SERVER_OUT / f.get("subfolder", "") / f["filename"]).unlink()
            except OSError:
                pass
        music = listen(name)
        note = {"name": name, "modell": MODEL, "lizenz": "MIT (ACE-Step 1.5)", "stil": a.stil, "text": a.lyrics, "sekunden": a.sekunden,
                "bpm": a.bpm, "tonart": a.tonart, "takt": a.takt, "sprache": a.sprache, "seed": seed, "schritte": 8}
        if a.grundlage:
            note.update({"grundlage": a.grundlage, "neu": a.neu, "plan": not a.ohne_plan})
        (OUT / (name + ".json")).write_text(json.dumps(note, ensure_ascii=False, indent=1), encoding="utf-8")
        made.append(name)
        print(f"FERTIG {name}: {music:.0f} s Musik (verlangt {a.sekunden} s) in {time.time() - t0:.0f} s -> {OUT / (name + '.mp3')}")
    return made


def cut(a):
    """A new piece from parts of one: the pieces of the model take long to get going and do not change much."""
    src = OUT / (a.lied + ".flac")
    if not src.exists():
        sys.exit(f"FEHLER: {src} fehlt (liste zeigt, was es gibt).")
    total = float(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(src)],
                                 capture_output=True, text=True, check=True).stdout.strip())
    parts = []
    for part in a.teile.split(","):
        left, _dash, right = part.strip().partition("-")
        start, end = float(left or 0), float(right) if right else total
        if not 0.0 <= start < end <= total + 0.01:
            sys.exit(f"FEHLER: Teil {part!r} liegt nicht im Stueck (0 bis {total:.2f} s).")
        parts.append((start, end))
    n = len(parts)
    f = f"[0:a]asplit={n}" + "".join(f"[a{i}]" for i in range(n)) + ";"
    f += "".join(f"[a{i}]atrim=start={s0:.3f}:end={e0:.3f},asetpts=PTS-STARTPTS[p{i}];" for i, (s0, e0) in enumerate(parts))
    last = "p0"
    for i in range(1, n):
        f += f"[{last}][p{i}]acrossfade=d=0.02:c1=qsin:c2=qsin[x{i}];"
        last = f"x{i}"
    f += f"[{last}]afade=t=in:d={a.einblenden:.2f}[out]"
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(src), "-filter_complex", f, "-map", "[out]", str(OUT / (a.name + ".flac"))], check=True)
    old = OUT / (a.lied + ".json")
    note = json.loads(old.read_text(encoding="utf-8")) if old.exists() else {}
    music = listen(a.name)
    note.update({"name": a.name, "quelle": a.lied, "teile": a.teile, "sekunden": int(round(music))})
    (OUT / (a.name + ".json")).write_text(json.dumps(note, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"GESCHNITTEN {a.name}: {music:.0f} s Musik aus {n} Teilen von {a.lied} -> {OUT / (a.name + '.mp3')}")


def install(a):
    flac = OUT / (a.lied + ".flac")
    if not flac.exists():
        sys.exit(f"FEHLER: {flac} fehlt (liste zeigt, was es gibt).")
    GAME.mkdir(parents=True, exist_ok=True)
    SOURCES.mkdir(parents=True, exist_ok=True)
    ogg = GAME / (a.key + ".ogg")
    start, end, _total = music_span(flac)
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(flac), "-vn", "-af", chain(flac, start, end),
                    "-ar", "44100", "-ac", "2", "-c:a", "libvorbis", "-q:a", "4", str(ogg)], check=True)
    shutil.copyfile(OUT / (a.lied + ".json"), SOURCES / (a.key + ".json"))
    print(f"EINGEBAUT {a.lied} als {ogg.relative_to(ROOT)} ({end - start:.0f} s, {ogg.stat().st_size // 1024} KB); Herkunft: {(SOURCES / (a.key + '.json')).relative_to(ROOT)}")
    print("Danach: python tests/tools/godot/run.py import; neue Welten in WORLDS von godot/scripts/view/music.gd eintragen.")


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = p.add_subparsers(dest="was", required=True)
    m = sub.add_parser("machen")
    m.add_argument("name")
    m.add_argument("--stil", required=True, help="description of the music in English: genre, instruments, mood")
    m.add_argument("--text", help="file with the lyrics ([Verse], [Chorus] ...); without it the piece is instrumental")
    m.add_argument("--sekunden", type=int, default=120)
    m.add_argument("--bpm", type=int, default=96)
    m.add_argument("--tonart", default="D minor")
    m.add_argument("--takt", type=int, default=4, choices=[2, 3, 4, 6])
    m.add_argument("--sprache", default="en")
    m.add_argument("--seed", type=int, default=1)
    m.add_argument("--varianten", type=int, default=1)
    m.add_argument("--warten", action="store_true", help="queue behind the jobs of the image AI instead of refusing")
    m.add_argument("--frist", type=int, default=1800)
    m.add_argument("--grundlage", help="a piece of C:\\BildKI\\musik (NAME_SEED) as the base: its course and chords stay")
    m.add_argument("--neu", type=float, default=0.65, help="with --grundlage: the share that is made new, 0.4 close, 0.8 nearly free")
    m.add_argument("--ohne-plan", action="store_true", help="without the model's own plan of the song (the base leads more)")
    e = sub.add_parser("einbauen")
    e.add_argument("lied")
    e.add_argument("key")
    c = sub.add_parser("schneiden")
    c.add_argument("lied")
    c.add_argument("name")
    c.add_argument("--teile", required=True, help='parts in seconds, e.g. "15.81-56.49,91.75-"')
    c.add_argument("--einblenden", type=float, default=0.3)
    sub.add_parser("liste")
    a = p.parse_args()
    if a.was == "machen":
        make(a)
    elif a.was == "einbauen":
        install(a)
    elif a.was == "schneiden":
        cut(a)
    else:
        for f in sorted(OUT.glob("*.json")):
            d = json.loads(f.read_text(encoding="utf-8"))
            made = ("aus " + d["quelle"] + " " + d["teile"]) if d.get("teile") else ("Grundlage " + d["grundlage"] if d.get("grundlage") else "")
            print(f"{d['name']}: {d.get('sekunden', '?')} s, {d.get('bpm', '?')} bpm, {d.get('tonart', '?')} | {made + ' | ' if made else ''}{d.get('stil', '')[:90]}")


if __name__ == "__main__":
    main()
