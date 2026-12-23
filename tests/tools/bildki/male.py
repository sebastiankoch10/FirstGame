"""Paints figures with FLUX.2 klein 4B in a running ComfyUI, with painted figures of the game as style references.

    python male.py AUFTRAG.json AUSGABEORDNER

AUFTRAG: {"refs": [png, ...], "jobs": [{"name": ..., "prompt": ..., "seed": ...}], "size": 1024}
A job with "match": true changes one thing in its reference picture; its colours are pulled back to that picture.
"""
import json
import shutil
import sys
import time
import urllib.request
from pathlib import Path

import numpy as np
from PIL import Image

HOST = "http://127.0.0.1:8188"
COMFY = Path(r"C:\BildKI\ComfyUI_windows_portable\ComfyUI")


def call(path, data=None):
    req = urllib.request.Request(HOST + path, data=json.dumps(data).encode() if data else None,
                                 headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=60) as r:
        return json.load(r)


def graph(prompt, seed, refs, size, prefix):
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
        "sigmas": {"class_type": "Flux2Scheduler", "inputs": {"steps": 4, "width": size, "height": size}},
        "empty": {"class_type": "EmptyFlux2LatentImage", "inputs": {"width": size, "height": size, "batch_size": 1}},
        "run": {"class_type": "SamplerCustomAdvanced", "inputs": {"noise": ["noise", 0], "guider": ["guider", 0],
                "sampler": ["sampler", 0], "sigmas": ["sigmas", 0], "latent_image": ["empty", 0]}},
        "dec": {"class_type": "VAEDecode", "inputs": {"samples": ["run", 0], "vae": ["vae", 0]}},
        "save": {"class_type": "SaveImage", "inputs": {"images": ["dec", 0], "filename_prefix": prefix}},
    })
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


def main():
    order = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
    out = Path(sys.argv[2])
    out.mkdir(parents=True, exist_ok=True)
    def load(paths):
        names = []
        for i, r in enumerate(paths):
            name = f"ref{i}_{Path(r).name}"
            shutil.copyfile(r, COMFY / "input" / name)
            names.append(name)
        return names
    for job in order["jobs"]:
        t = time.time()
        pid = call("/prompt", {"prompt": graph(job["prompt"], job["seed"], load(job.get("refs") or order["refs"]), order.get("size", 1024), job["name"])})["prompt_id"]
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
        print("OK", job["name"], "%.0f s" % (time.time() - t))


if __name__ == "__main__":
    main()
