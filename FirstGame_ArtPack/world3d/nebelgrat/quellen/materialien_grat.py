"""Materials of the ridge of the castle (Claude, 25.12.2026, world rule WR5): the glass of the great rose window and the
coloured light it throws on the floor.

  "C:/Program Files/Python310/python.exe" FirstGame_ArtPack/world3d/nebelgrat/quellen/materialien_grat.py
"""
import importlib.util
import math
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('mat_wald', ROOT.parent / 'level1/quellen/materialien_wald_gemalt.py')
f = importlib.util.module_from_spec(spec)
spec.loader.exec_module(f)
mb = f.mb
S, XX, YY = f.S, mb.XX, mb.YY
fbm, smooth, mix = mb.fbm, mb.smooth, mb.mix
JEWEL = np.array([(38, 92, 190), (196, 48, 62), (240, 176, 58), (44, 150, 128), (124, 66, 176), (226, 110, 58)], np.float32)


def rose():
    """Colour and cover of the lead of a window of three rings of petals round a sun; the disc fills the picture."""
    x, y = (XX - S / 2) / (S / 2), (YY - S / 2) / (S / 2)
    r, a = np.hypot(x, y), np.arctan2(y, x)
    col, lead = np.zeros((S, S, 3), np.float32), np.zeros((S, S), np.float32)
    col[:] = JEWEL[2]
    for r0, r1, n, turn, pal in ((.20, .50, 8, 0, (0, 1)), (.50, .80, 16, .5, (3, 0, 4, 0)), (.80, .97, 32, 0, (2, 1, 5, 0))):
        u = (a / math.tau * n + turn) % n
        k = np.floor(u).astype(int)
        q = np.abs(u - k - .5) * 2                               # 0 in the middle of a petal, 1 at its side
        m = (r >= r0) & (r < r1)
        t = (r - r0) / (r1 - r0)
        arch = np.sqrt(np.clip(1 - (np.clip(t - .55, 0, 1) / .45) ** 2, 0, 1)) * .93       # a petal closes in a round arch
        inside = q < arch
        c = JEWEL[np.array(pal)[k % len(pal)]]
        gap = JEWEL[(k // 2 + 2) % 6] * .8
        col = np.where(m[..., None], np.where(inside[..., None], c, gap), col)
        edge = np.minimum(np.abs(q - arch) * r * math.pi / n, np.minimum(np.abs(r - r0), np.abs(r1 - r)))
        lead = np.where(m, np.maximum(lead, 1 - smooth(.004, .011, edge)), lead)
    lead = np.maximum(lead, 1 - smooth(.004, .012, np.abs(r - .20)))
    star = np.abs(((a / math.tau * 8) % 1) - .5) * 2
    col = np.where(((r < .20) & (r > .07 + .11 * star))[..., None], JEWEL[1], col)
    lead = np.maximum(lead, np.where(r < .2, 1 - smooth(.004, .011, np.abs(r - .07 - .11 * star)), 0))
    pane = fbm(26, 3, 611)                                       # every pane a little uneven, small cracks of lead
    col = mix(col, col.mean(-1, keepdims=True) * np.array([1.0, .96, .9], np.float32), .22)      # old glass, not candy
    col = col * (.60 + .5 * pane + .25 * fbm(5, 3, 612))[..., None]
    return np.clip(col, 0, 255), lead, r


def save(name, rgb, alpha=None):
    out = ROOT / 'materialien' / name
    out.mkdir(parents=True, exist_ok=True)
    a = np.clip(rgb, 0, 255).astype(np.uint8)
    if alpha is not None:
        a = np.dstack([a, np.clip(alpha * 255, 0, 255).astype(np.uint8)])
    Image.fromarray(a).save(out / f'{name}_farbe.png')


col, lead, r = rose()
glass = mix(col, (26, 28, 34), lead)
glass = mix(glass, (40, 42, 50), smooth(.955, .985, r))
save('buntglas', glass)
# the light on the floor: the same window, soft, without lead, stronger in the middle
soft = np.asarray(Image.fromarray(np.clip(col * (1 - .75 * lead)[..., None], 0, 255).astype(np.uint8)).resize((72, 72), Image.LANCZOS).resize((S, S), Image.BICUBIC), np.float32)
save('rosenschein', soft * 1.05, (1 - smooth(.80, .97, r)) * (.40 + .22 * fbm(4, 3, 613)) * (1 - .25 * lead))
