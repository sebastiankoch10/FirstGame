"""Songs from the local music model (ACE-Step 1.5, MIT licence) in the ComfyUI of the image AI (C:\\BildKI).

  python tests/tools/musik/lied.py machen NAME --stil "..." [--text DATEI] [--sekunden 120] [--bpm 96]
        [--tonart "D minor"] [--takt 4] [--sprache en] [--seed 1] [--varianten 2] [--warten]
  python tests/tools/musik/lied.py einbauen NAME_SEED KEY   # a chosen song becomes godot/assets/music/KEY.ogg
  python tests/tools/musik/lied.py liste

machen writes NAME_<seed>.flac (the original), .mp3 (to listen) and .json (how it was made) to C:\\BildKI\\musik.
Without --text the piece is instrumental. The server must run (docs/Systeme/Bild-KI.md); while it paints, machen
refuses unless --warten is given, because both models do not fit into the graphics memory at once.
einbauen levels to -16 LUFS and writes Ogg like the other pieces (Audio/Sources/build_music.py); which piece a
world plays is the list WORLDS in godot/scripts/view/music.gd.
"""
import argparse
import json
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


def graph(a, seed, prefix):
    """The workflow "ACE-Step 1.5 Music Generation AIO" of ComfyUI in the form of its interface."""
    return {
        "1": {"class_type": "CheckpointLoaderSimple", "inputs": {"ckpt_name": MODEL}},
        "2": {"class_type": "ModelSamplingAuraFlow", "inputs": {"model": ["1", 0], "shift": 3.0}},
        "3": {"class_type": "TextEncodeAceStepAudio1.5", "inputs": {
            "clip": ["1", 1], "tags": a.stil, "lyrics": a.lyrics, "seed": seed, "bpm": a.bpm, "duration": float(a.sekunden),
            "timesignature": str(a.takt), "language": a.sprache, "keyscale": a.tonart, "generate_audio_codes": True,
            "cfg_scale": 2.0, "temperature": 0.85, "top_p": 0.9, "top_k": 0, "min_p": 0.0}},
        "4": {"class_type": "ConditioningZeroOut", "inputs": {"conditioning": ["3", 0]}},
        "5": {"class_type": "EmptyAceStep1.5LatentAudio", "inputs": {"seconds": float(a.sekunden), "batch_size": 1}},
        "6": {"class_type": "KSampler", "inputs": {
            "model": ["2", 0], "positive": ["3", 0], "negative": ["4", 0], "latent_image": ["5", 0], "seed": seed,
            "steps": 8, "cfg": 1.0, "sampler_name": "euler", "scheduler": "simple", "denoise": 1.0}},
        "7": {"class_type": "VAEDecodeAudio", "inputs": {"samples": ["6", 0], "vae": ["1", 2]}},
        "8": {"class_type": "SaveAudio", "inputs": {"audio": ["7", 0], "filename_prefix": prefix}},
    }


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
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(flac), "-vn", "-af", f"loudnorm=I={LUFS}:TP=-1.5:LRA=11",
                        "-ar", "44100", "-ac", "2", "-c:a", "libmp3lame", "-b:a", "192k", str(OUT / (name + ".mp3"))], check=True)
        note = {"name": name, "modell": MODEL, "lizenz": "MIT (ACE-Step 1.5)", "stil": a.stil, "text": a.lyrics, "sekunden": a.sekunden,
                "bpm": a.bpm, "tonart": a.tonart, "takt": a.takt, "sprache": a.sprache, "seed": seed, "schritte": 8}
        (OUT / (name + ".json")).write_text(json.dumps(note, ensure_ascii=False, indent=1), encoding="utf-8")
        made.append(name)
        print(f"FERTIG {name}: {a.sekunden} s Musik in {time.time() - t0:.0f} s -> {OUT / (name + '.mp3')}")
    return made


def install(a):
    flac = OUT / (a.lied + ".flac")
    if not flac.exists():
        sys.exit(f"FEHLER: {flac} fehlt (liste zeigt, was es gibt).")
    GAME.mkdir(parents=True, exist_ok=True)
    SOURCES.mkdir(parents=True, exist_ok=True)
    ogg = GAME / (a.key + ".ogg")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(flac), "-vn", "-af", f"loudnorm=I={LUFS}:TP=-1.5:LRA=11",
                    "-ar", "44100", "-ac", "2", "-c:a", "libvorbis", "-q:a", "4", str(ogg)], check=True)
    shutil.copyfile(OUT / (a.lied + ".json"), SOURCES / (a.key + ".json"))
    print(f"EINGEBAUT {a.lied} als {ogg.relative_to(ROOT)} ({ogg.stat().st_size // 1024} KB); Herkunft: {(SOURCES / (a.key + '.json')).relative_to(ROOT)}")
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
    e = sub.add_parser("einbauen")
    e.add_argument("lied")
    e.add_argument("key")
    sub.add_parser("liste")
    a = p.parse_args()
    if a.was == "machen":
        make(a)
    elif a.was == "einbauen":
        install(a)
    else:
        for f in sorted(OUT.glob("*.json")):
            d = json.loads(f.read_text(encoding="utf-8"))
            print(f"{d['name']}: {d['sekunden']} s, {d['bpm']} bpm, {d['tonart']} | {d['stil'][:90]}")


if __name__ == "__main__":
    main()
