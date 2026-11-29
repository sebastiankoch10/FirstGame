# -*- coding: utf-8 -*-
"""Green dragon (user decision 29.11.2026): the part-based dragon keeps its model and only takes the colours of the
green variant Codex delivered (FirstGame_ArtPack/bosses/directional_2026-11/drache/).

Rule: every coloured pixel with a hue between cyan and indigo (178-290 degrees: body, outline, wing membrane, glowing
veins) turns to green-teal, h' = 170 - (h - 180) / 2 (cyan 180 -> teal 170, indigo 250 -> green 135; the median of the
body lands at the median of Codex's green). Saturation and value stay, bone, claws, horns and the grey pixels
(saturation < 0.18) stay. The rule only reads hues outside its own result, so applying it twice changes nothing.

The sprites spr_drg_* are made by build_dragon_parts.py from the unchanged originals; that tool calls recolor_rgba
before writing, so a rebuild stays green. This tool recolours the project sprites in place (or checks them).

usage: python tests/tools/bosses/recolor_dragon.py [--check]
"""
import argparse, re, sys
from pathlib import Path
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
HUE_FROM, HUE_TO, MIN_SAT = 178.0, 290.0, 0.18


def _hsv(rgb):
    p = rgb.astype(np.float64) / 255.0
    mx, mn = p.max(-1), p.min(-1); d = mx - mn
    h = np.zeros_like(mx); nz = d > 1e-9
    r, g, b = p[..., 0], p[..., 1], p[..., 2]
    i = nz & (mx == r); h[i] = ((g[i] - b[i]) / d[i]) % 6
    i = nz & (mx == g) & (mx != r); h[i] = (b[i] - r[i]) / d[i] + 2
    i = nz & (mx == b) & (mx != r) & (mx != g); h[i] = (r[i] - g[i]) / d[i] + 4
    s = np.where(mx > 0, d / np.maximum(mx, 1e-9), 0)
    return h * 60.0, s, mx


def _rgb(h, s, v):
    h = (h % 360.0) / 60.0; i = np.floor(h).astype(int) % 6; f = h - np.floor(h)
    p, q, t = v * (1 - s), v * (1 - s * f), v * (1 - s * (1 - f))
    out = np.zeros(h.shape + (3,))
    for k, (a, b, c) in enumerate(((v, t, p), (q, v, p), (p, v, t), (p, q, v), (t, p, v), (v, p, q))):
        m = i == k; out[m, 0], out[m, 1], out[m, 2] = a[m], b[m], c[m]
    return np.clip(np.round(out * 255), 0, 255).astype(np.uint8)


def recolor_rgba(arr):
    """RGBA array (H, W, 4) -> recoloured copy."""
    a = np.array(arr, dtype=np.uint8, copy=True)
    h, s, v = _hsv(a[..., :3])
    m = (a[..., 3] > 0) & (s >= MIN_SAT) & (h >= HUE_FROM) & (h <= HUE_TO)
    if m.any():
        a[..., :3][m] = _rgb(170.0 - (h[m] - 180.0) / 2.0, s[m], v[m])
    return a


def blue_pixels(arr):
    h, s, _ = _hsv(arr[..., :3])
    return int(((arr[..., 3] > 0) & (s >= MIN_SAT) & (h >= HUE_FROM) & (h <= HUE_TO)).sum())


def project_frames(name):
    yy = (ROOT / "sprites" / name / (name + ".yy")).read_text(encoding="utf-8")
    return [ROOT / "sprites" / name / (i + ".png") for i in re.findall(r'\{"\$GMSpriteFrame":"v1","%Name":"([^"]+)"', yy)]


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--check", action="store_true")
    args = ap.parse_args()
    names = sorted(p.name for p in (ROOT / "sprites").iterdir() if p.name.startswith("spr_drg_"))
    left = changed = 0
    for name in names:
        for png in project_frames(name):
            arr = np.array(Image.open(png).convert("RGBA"))
            if args.check: left += blue_pixels(arr); continue
            new = recolor_rgba(arr)
            if not np.array_equal(new, arr):
                Image.fromarray(new).save(png, optimize=True); changed += 1
                layer = list((png.parent / "layers" / png.stem).glob("*.png"))
                for lp in layer: Image.fromarray(new).save(lp, optimize=True)
    if args.check:
        print("spr_drg_*: %d sprites, %d blue pixels left" % (len(names), left)); return 1 if left else 0
    print("spr_drg_*: %d sprites, %d frames recoloured" % (len(names), changed)); return 0


if __name__ == "__main__":
    sys.exit(main())
