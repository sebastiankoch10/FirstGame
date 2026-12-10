"""Remove the slash smears painted into figure frames (user 03.12.2026: the Samurai showed her painted slash under
Codex's effect boards; "Der alte soll raus, man soll nur die neuen sehen"). The effect of a hit is drawn by its band
(scripts/hit_bands since 10.12.2026, before the boards of scripts/attack_fx); the figure frame keeps only the figure
and its blade.

How a smear differs from the blade in these sprites (both use the same two pale colours of the palette):
  - the smear is wide: it has pale pixels whose whole 3 x 3 neighbourhood is pale (the blade is about two pixels
    wide with an outline, a face or a hand is surrounded by the figure);
  - the smear has no dark outline, only a mid tone of the pale family at its edge;
  - the swooshes of the fan stand apart from the figure.
The filter takes the wide pale cores outside the figure (holes of the figure filled; a core with more than 35 % figure
around it stays, 60 % for big ones in front of the body), grows them by three pixels through pale and mid-tone pixels, removes what is left of them near the
figure in small pieces, and every detached piece that is mostly pale. Pure numpy; frames are small (160 x 160).
"""
from __future__ import annotations

import numpy as np

_N8 = [(dy, dx) for dy in (-1, 0, 1) for dx in (-1, 0, 1)]


def _dil(m):
    o = m.copy(); h, w = m.shape
    for dy, dx in _N8:
        sh = np.zeros_like(m)
        sh[max(0, dy):h + min(0, dy), max(0, dx):w + min(0, dx)] = m[max(0, -dy):h - max(0, dy), max(0, -dx):w - max(0, dx)]
        o |= sh
    return o


def _comps(m):
    """8-connected components of mask m as (ys, xs) lists."""
    h, w = m.shape; lab = np.zeros((h, w), bool); out = []
    for y, x in zip(*np.nonzero(m)):
        if lab[y, x]:
            continue
        st = [(y, x)]; lab[y, x] = True; ys, xs = [], []
        while st:
            cy, cx = st.pop(); ys.append(cy); xs.append(cx)
            for dy, dx in _N8:
                yy, xx = cy + dy, cx + dx
                if 0 <= yy < h and 0 <= xx < w and m[yy, xx] and not lab[yy, xx]:
                    lab[yy, xx] = True; st.append((yy, xx))
        out.append((ys, xs))
    return out


def _fill_holes(m):
    h, w = m.shape; out = np.zeros((h + 2, w + 2), bool); free = np.ones((h + 2, w + 2), bool); free[1:-1, 1:-1] = ~m
    st = [(0, 0)]; out[0, 0] = True
    while st:
        y, x = st.pop()
        for yy, xx in ((y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1)):
            if 0 <= yy < h + 2 and 0 <= xx < w + 2 and free[yy, xx] and not out[yy, xx]:
                out[yy, xx] = True; st.append((yy, xx))
    return ~out[1:-1, 1:-1]


def strip_smears(a: np.ndarray, minsize: int = 12, grow: int = 3) -> tuple[np.ndarray, int]:
    """Frame a (RGBA uint8, binary alpha) without its painted smears, and the number of removed pixels."""
    op = a[..., 3] > 0
    rgb = a[..., :3].astype(int); mx, mn = rgb.max(-1), rgb.min(-1); r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    pale = op & (mx > 150) & ((mx - mn) < 70)
    mid = op & ~pale & (r >= g) & (g >= b) & (r - b >= 25) & (r - b <= 50) & (mx >= 110) & (mx <= 150)
    pm = pale | mid; body = op & ~pm; inside = _fill_holes(body)
    core = pale & ~_dil(~pale) & ~inside
    kill = np.zeros_like(core)
    for ys, xs in _comps(core):
        if len(ys) < minsize:
            continue
        m = np.zeros_like(core); m[ys, xs] = True
        ring = _dil(_dil(_dil(m))) & ~_dil(m)
        if (ring & body).sum() > (.6 if len(ys) >= 40 else .35) * ring.sum():
            continue  # a face or a hand: the figure surrounds it (a big smear in front of the body: up to 60 %)
        kill |= m
    for _ in range(grow):
        kill |= _dil(kill) & pm & ~inside
    rest = op & ~kill
    for ys, xs in sorted(_comps(rest), key=lambda c: len(c[0]), reverse=True)[1:]:
        if pm[ys, xs].mean() >= .5:
            kill[ys, xs] = True  # detached swooshes (the fan)
    rest = op & ~kill; zone = _dil(_dil(kill))
    for ys, xs in _comps(rest):
        if not body[ys, xs].any() or (len(ys) < 60 and zone[ys, xs].any()):
            kill[ys, xs] = True  # outline left of a removed smear
    out = a.copy(); out[kill] = 0
    return out, int(kill.sum())
