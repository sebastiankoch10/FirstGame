"""Paints figures with FLUX.2 klein 4B in a running ComfyUI, with painted figures of the game as style references.

    python male.py AUFTRAG.json AUSGABEORDNER

AUFTRAG: {"refs": [png, ...], "jobs": [{"name": ..., "prompt": ..., "seed": ...}], "size": 1024, "height": 1024}
("height" only for pictures that are not square)
A job with "match": true changes one thing in its reference picture; its colours are pulled back to that picture.
A job with "start": png and "change": 0..1 paints on over that picture (a sketch); small numbers keep more of it.
Before every picture it lets the graphics card cool down, and only one picture is painted at a time on this PC (Turn).
Pictures that are already there are kept: after a stop the same command goes on; "--neu" paints them again.
"""
import ctypes
import json
import os
import shutil
import subprocess
import sys
import time
import urllib.request
from pathlib import Path

import numpy as np
from PIL import Image

HOST = "http://127.0.0.1:8188"
COOL, WARM = 62, 70                                 # degrees; the PC overheated on 23.12.2026
LOCK = Path(r"C:\BildKI\malen.lock")
COMFY = Path(r"C:\BildKI\ComfyUI_windows_portable\ComfyUI")


def call(path, data=None):
    req = urllib.request.Request(HOST + path, data=json.dumps(data).encode() if data else None,
                                 headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=60) as r:
        return json.load(r)


def degrees():
    try:
        now = subprocess.run(["nvidia-smi", "--query-gpu=temperature.gpu", "--format=csv,noheader"], capture_output=True, text=True)
        return int(now.stdout.split()[0])
    except (OSError, ValueError, IndexError):
        return 0                                    # no reading: go on


def cool_down():
    """Waits for COOL degrees; when another job keeps the card warm, below WARM as soon as it cools no further."""
    start, before = time.time(), degrees()
    while before > COOL and time.time() - start < 160:
        time.sleep(12)
        now = degrees()
        if now < WARM and now >= before:
            return
        before = now


def graph(prompt, seed, refs, size, prefix, start=None, change=1.0, height=None):
    height = height or size
    g = {
        "unet": {"class_type": "UNETLoader", "inputs": {"unet_name": "flux-2-klein-4b-fp8.safetensors", "weight_dtype": "default"}},
        "clip": {"class_type": "CLIPLoader", "inputs": {"clip_name": "qwen_3_4b_fp4_flux2.safetensors", "type": "flux2"}},
        "vae": {"class_type": "VAELoader", "inputs": {"vae_name": "flux2-vae.safetensors"}},
        "text": {"class_type": "CLIPTextEncode", "inputs": {"clip": ["clip", 0], "text": prompt}},
        "zero": {"class_type": "ConditioningZeroOut", "inputs": {"conditioning": ["text", 0]}},
    }
    pos, neg = ["text", 0], ["zero", 0]
    for i, name in enumerate(refs):
        g[f"load{i}"] = {"class_type": "LoadImage", "inputs": {"image": name}}
        g[f"enc{i}"] = {"class_type": "VAEEncode", "inputs": {"pixels": [f"load{i}", 0], "vae": ["vae", 0]}}
        g[f"pos{i}"] = {"class_type": "ReferenceLatent", "inputs": {"conditioning": pos, "latent": [f"enc{i}", 0]}}
        g[f"neg{i}"] = {"class_type": "ReferenceLatent", "inputs": {"conditioning": neg, "latent": [f"enc{i}", 0]}}
        pos, neg = [f"pos{i}", 0], [f"neg{i}", 0]
    g.update({
        "noise": {"class_type": "RandomNoise", "inputs": {"noise_seed": seed}},
        "guider": {"class_type": "CFGGuider", "inputs": {"model": ["unet", 0], "positive": pos, "negative": neg, "cfg": 1.0}},
        "sampler": {"class_type": "KSamplerSelect", "inputs": {"sampler_name": "euler"}},
        "sigmas": {"class_type": "Flux2Scheduler", "inputs": {"steps": 4, "width": size, "height": height}},
        "empty": {"class_type": "EmptyFlux2LatentImage", "inputs": {"width": size, "height": height, "batch_size": 1}},
        "run": {"class_type": "SamplerCustomAdvanced", "inputs": {"noise": ["noise", 0], "guider": ["guider", 0],
                "sampler": ["sampler", 0], "sigmas": ["sigmas", 0], "latent_image": ["empty", 0]}},
        "dec": {"class_type": "VAEDecode", "inputs": {"samples": ["run", 0], "vae": ["vae", 0]}},
        "save": {"class_type": "SaveImage", "inputs": {"images": ["dec", 0], "filename_prefix": prefix}},
    })
    if start:                                       # paint on over this picture instead of from noise
        g.update({"first": {"class_type": "LoadImage", "inputs": {"image": start}},
                  "firstenc": {"class_type": "VAEEncode", "inputs": {"pixels": ["first", 0], "vae": ["vae", 0]}},
                  "part": {"class_type": "SplitSigmasDenoise", "inputs": {"sigmas": ["sigmas", 0], "denoise": change}}})
        g["sigmas"]["inputs"]["steps"] = 10
        g["run"]["inputs"].update({"sigmas": ["part", 1], "latent_image": ["firstenc", 0]})
    return g


def match_colours(picture, reference):
    """Both show nearly the same thing: one straight line per channel, fitted on the pixels that agree."""
    a, b = (np.asarray(i.convert("RGB"), float) for i in (picture, reference))
    out = a.copy()
    for c in range(3):
        x, y, use = a[::4, ::4, c].ravel(), b[::4, ::4, c].ravel(), slice(None)
        for _ in range(4):
            gain, offset = np.polyfit(x[use], y[use], 1)
            use = np.abs(gain * x + offset - y) < 12
        out[..., c] = gain * a[..., c] + offset
    return Image.fromarray(out.round().clip(0, 255).astype(np.uint8))


def runs(pid):
    """Whether the process that wrote the lock is still there."""
    handle = ctypes.windll.kernel32.OpenProcess(0x1000, False, pid)
    if not handle:
        return False
    code = ctypes.c_ulong()
    ctypes.windll.kernel32.GetExitCodeProcess(handle, ctypes.byref(code))
    ctypes.windll.kernel32.CloseHandle(handle)
    return code.value == 259


class Turn:
    """One picture at a time, whoever paints: the next one waits until the card has cooled down after this one. Two
    sessions that only rested before their own pictures heated it to 87 degrees (23.12.2026). The lock names its
    process: a run that was stopped in the middle of a picture held everyone up for ten minutes (24.12.2026)."""

    def __enter__(self):
        while True:
            try:
                lock = os.open(LOCK, os.O_CREAT | os.O_EXCL | os.O_WRONLY)
                os.write(lock, str(os.getpid()).encode())
                os.close(lock)
                break
            except FileExistsError:
                try:
                    owner = LOCK.read_text().strip()
                    if owner.isdigit() and not runs(int(owner)) or time.time() - LOCK.stat().st_mtime > 600:
                        LOCK.unlink()                # left behind by a stopped run
                except OSError:
                    pass
                time.sleep(0.05)
            except PermissionError:                  # just being removed by the other one
                time.sleep(0.5)
        cool_down()

    def __exit__(self, *_):
        for _ in range(200):
            try:
                LOCK.unlink(missing_ok=True)
                break
            except PermissionError:                  # a waiting run is just reading who holds it
                time.sleep(0.05)
        time.sleep(1)                                # the other one comes first: they take turns


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    order = json.loads(Path(args[0]).read_text(encoding="utf-8"))
    out = Path(args[1])
    out.mkdir(parents=True, exist_ok=True)
    def load(paths):
        names = []
        for i, r in enumerate(paths):
            name = f"ref{i}_{Path(r).parent.parent.name}_{Path(r).name}"
            shutil.copyfile(r, COMFY / "input" / name)
            names.append(name)
        return names
    for job in order["jobs"]:
        if (out / (job["name"] + ".png")).exists() and "--neu" not in sys.argv:
            continue
        with Turn():
            t = time.time()
            pid = call("/prompt", {"prompt": graph(job["prompt"], job["seed"], load(job.get("refs") or order["refs"]), order.get("size", 1024), job["name"],
                                                     load([job["start"]])[0] if job.get("start") else None, job.get("change", 1.0), order.get("height"))})["prompt_id"]
            while True:
                h = call("/history/" + pid)
                if pid in h and (h[pid].get("status", {}).get("completed") or h[pid].get("status", {}).get("status_str") == "error"):
                    break
                time.sleep(2)
        if h[pid]["status"].get("status_str") == "error":
            print("FEHLER", job["name"], json.dumps(h[pid]["status"].get("messages"))[-1500:])
            sys.exit(1)
        img = h[pid]["outputs"]["save"]["images"][0]
        painted = COMFY / "output" / img.get("subfolder", "") / img["filename"]
        if job.get("match"):
            match_colours(Image.open(painted), Image.open(job["refs"][0])).save(out / (job["name"] + ".png"))
        else:
            shutil.copyfile(painted, out / (job["name"] + ".png"))
        print("OK", job["name"], "%.0f s, %d Grad" % (time.time() - t, degrees()), flush=True)


if __name__ == "__main__":
    main()
