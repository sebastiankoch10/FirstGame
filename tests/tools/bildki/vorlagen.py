"""Cuts standing frames of the painted skeletons out of the game's atlases and enlarges them as style references."""
import json
import sys
from pathlib import Path

from PIL import Image

ATLAS = Path(__file__).resolve().parents[3] / "godot" / "assets" / "figures"
out = Path(sys.argv[1])
out.mkdir(parents=True, exist_ok=True)
for name in ("skeleton_warrior", "skeleton_guard", "skeleton_scout"):
    d = json.loads((ATLAS / f"{name}.json").read_text())
    a = Image.open(ATLAS / f"{name}.png").convert("RGBA")
    i = d["anims"]["idle_down_left"][0]
    w, h = d["cell"]
    c = d.get("cols") or a.width // w
    f = a.crop(((i % c) * w, (i // c) * h, (i % c + 1) * w, (i // c + 1) * h))
    f = f.crop(f.getchannel("A").point(lambda v: 255 if v > 24 else 0).getbbox())
    k = 880 / f.height
    f = f.resize((round(f.width * k), 880), Image.LANCZOS)
    bg = Image.new("RGBA", (1024, 1024), (128, 130, 112, 255))
    bg.alpha_composite(f, ((1024 - f.width) // 2, 72))
    bg.convert("RGB").save(out / f"{name}.png")
    print(out / f"{name}.png")
