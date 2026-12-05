"""Weapon pieces, soul lights and individual particles, rendered offline."""

from functools import lru_cache
from math import atan2, degrees, pi, sin, tau

import numpy as np
from PIL import Image

from bosse import source_asset
from raster import band, contour, modulated, quantize, rotated, translated


@lru_cache(maxsize=24)
def source_form(name, cols, index, width, height=None):
    source = source_asset(name, cols)[index]
    h = height or max(2, round(source.height * width / source.width))
    a = np.array(source.resize((width, h), Image.Resampling.LANCZOS))
    a[a[..., 3] < 147] = 0
    a[a[..., 3] > 0, 3] = 255
    return quantize(Image.fromarray(a))


@lru_cache(maxsize=2)
def blade(row):
    size = (30, 42)[row]
    raw = source_asset("klinge", 4)[(0, 2)[row]]
    y, x = np.where(np.array(raw)[..., 3] > 0)
    _, basis = np.linalg.eigh(np.cov(np.stack((x, y))))
    dx, dy = basis[:, -1]
    if dx < 0:
        dx, dy = -dx, -dy
    straight = raw.rotate(degrees(atan2(dy, dx)), resample=Image.Resampling.NEAREST, expand=True)
    straight = straight.crop(straight.getbbox())
    height = min(round(size * .44), max(3, round(size * straight.height / straight.width)))
    pixels = np.array(straight.resize((size, height), Image.Resampling.LANCZOS))
    pixels[pixels[..., 3] < 148] = 0
    pixels[pixels[..., 3] > 0, 3] = 255
    return quantize(Image.fromarray(pixels))


def klinge(im, r, f, mode):
    size = (30, 42)[r]
    img = blade(r)
    phase = pi / 2 + tau * f / 8
    swing = img.rotate(-phase * 180 / pi, resample=Image.Resampling.NEAREST, expand=True)
    im.paste("kern", swing, -swing.width / 2, -swing.height / 2)
    path = [(size * t, -size * .14 - 5 * t * t) for t in (-.43, -.31, -.12, .09, .27, .39)]
    im.line("naehe", rotated(path, phase), 224, alpha=215)


def seele(im, r, f, mode):
    phase = f / 8
    size = (11, 12, 12, 13, 12, 12, 11, 10)[f]
    seed = source_form("seele", 4, 2 + (r and f in (2, 3, 4)), size, size - 1)
    y = round(modulated(phase) * 1.4)
    if r == 0:
        for i in range(3):
            wave = modulated(phase, i / 3)
            path = [(-30 + 3 * i, wave * (5 + i) - 2 * i), (-22, -wave * 2 - 3 * i),
                    (-13, wave * 2.5), (-6, -wave * .8), (-1, 0)]
            band(im, "ferne", translated(path, 0, y), 1.5 + .35 * i, (48, 80, 112)[i], alpha=208)
            band(im, "naehe", translated(path[2:], 1, y + 3), 1, 152 if i == 0 else 112, alpha=208)
    im.paste("kern", seed, -seed.width / 2, y - seed.height / 2)
    im.dot("naehe", 2 + (f % 3 == 0), y - 2, 224 if f in (2, 3, 4) else 188, 240)
    if r == 1 and f not in (0, 7):
        im.dot("naehe", 3, y - 5 - (f % 3), 112 if f > 4 else 152, 170)


def arrow(im, tip, angle, length, flex, tone=1, trail=True):
    def at(local):
        return translated(rotated(local, angle), *tip)

    shaft = [(-length + 1, 0), (-length * .7, flex), (-length * .32, flex * .2), (-4, 0)]
    im.line("kern", at(shaft), 48, width=3)
    im.line("kern", at(shaft), 152 if tone else 112)
    im.poly("kern", at([(0, 0), (-8, -3), (-6, 0), (-8, 3)]), 188)
    im.line("kern", at([(0, 0), (-7, -3), (-5, -1)]), 224)
    im.line("kern", at([(-7, 2), (-3, 1)]), 112)
    for sign in (-1, 1):
        tail = [(-length + 1, 0), (-length - 1, 4 * sign), (-length + 5, 3 * sign),
                (-length + 9, flex - sign)]
        im.poly("kern", at(tail), 80)
        im.line("kern", at(tail[1:-1]), 152)
    if trail:
        im.line("naehe", at([(-length + 3, -3), (-length - 4, -4), (-length - 10, -3)]),
                152, alpha=171)


def pfeil(im, r, f, mode):
    flex = .92 * sin(tau * f / 8)
    if r < 2:
        angle = pi / 3 if r else 0
        x, y = rotated([(17, 0)], angle)[0]
        arrow(im, (x, y), angle, 34, flex)
    else:
        angle = pi / 3 + (0, -.07, .16, -.09, .06, -.036, .015, 0)[f]
        lift = (13, 6, 0, 0, 0, 0, 0, 0)[f]
        arrow(im, (0, -lift), angle, 34, flex * (max(0, 7 - f) / 7), trail=f < 2)
        if 2 <= f <= 5:
            for i, (x, y) in enumerate(((0, 0), (3, 1), (-2, 2), (4, -2), (-4, -1))):
                offset = f - 2
                im.poly("boden", translated(contour(1.7, .8, i, 5), x + x * .26 * offset, y + y * .21 * offset),
                        (112, 80, 48, 24)[offset], alpha=(224, 184, 152, 129)[offset])


PIXEL_ART = (
    (".a...", "..ba.", "...db", "....a"),
    ("..a..", ".abd.", ".bbda", "abdea", ".baa.", "..a.."),
    (".aa...", "acbaa.", ".ccaba", "..aa.."),
    ("..a.", "abca", ".baa", "..a."),
    (".abba.", "bcddaa", "abccba", ".abb.."),
    ("..a..", "..da.", ".ade.", ".cee.", "adec.", "bcba.", ".aa.."),
    ("..a..", ".aba.", ".abcd", "abcda", ".abb."),
    ("....a..", "..abe..", ".abca..", "abdba..", ".ca...."),
    ("..aa..", ".abca.", "abedca", "abbcba", ".abaa."),
    ("..aa...", ".abbba.", "abcbbba", "abccbaa", ".aaaa.."),
    ("..a..", "..c..", "acgca", "..c..", "..a.."),
    ("...a...", ".a.c.a.", "..cdc..", "acgfgca", "..cdc..", ".a.c.a.", "...a..."),
)
PARTICLE_TONES = {"a": 48, "b": 80, "c": 112, "d": 152, "e": 188, "f": 224, "g": 255}


def teilchen(im, r, f, mode):
    original = PIXEL_ART[r]
    pixels = [(x - (len(original[0]) - 1) / 2, y - (len(original) - 1) / 2, char)
              for y, row in enumerate(original) for x, char in enumerate(row) if char != "."]
    if r in (0, 1, 2, 3, 4, 5, 7):
        coords = rotated([(x, y) for x, y, _ in pixels], (0, pi / 5, pi / 2, pi / 3)[f])
    else:
        coords = [(x, y) for x, y, _ in pixels]
    for (x, y), (_, _, char) in zip(coords, pixels):
        shade = PARTICLE_TONES[char]
        if r in (6, 8, 9, 10, 11) and f in (1, 2):
            shade = {48:80, 80:112, 112:152, 152:188, 188:224, 224:255, 255:255}[shade]
        if r in (3, 9, 10, 11) and f == 3 and abs(x) + abs(y) > 3:
            continue
        im.dot("kern", x, y, shade)
