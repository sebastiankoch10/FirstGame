"""Layered boss effects, authored on the game-pixel grid."""

from functools import lru_cache
from math import cos, pi, sin, tau
from pathlib import Path
from random import Random

import numpy as np
from PIL import Image

from raster import (
    art_crops, band, contour, ground_patch, loop, modulated, quantize,
    rotated, shell_fracture, stage_tone, translated,
)


ROOT = Path(__file__).parent
FULL = (0.20, .60, 1, .95, .75, .51, .29, .13)
RISE = (.15, .55, 1, 1)
FALL = (1, .73, .40, .15)


@lru_cache(maxsize=12)
def source_asset(name, columns):
    return art_crops(ROOT / name / "quelle_imagegen.png", columns, light_matte=name == "klinge")


def art_mass(im, name, columns, variant, width, height, phase, x=0, floor=0, lift_shadows=False):
    """Rework one designed silhouette on the pixel grid with a fixed base."""
    w, h = max(2, round(width)), max(2, round(height))
    src = source_asset(name, columns)[variant]
    pixels = np.array(src.resize((w, h), Image.Resampling.LANCZOS))
    pixels[pixels[..., 3] < 148] = 0
    pixels[pixels[..., 3] > 0, 3] = 240
    pixels = np.array(quantize(Image.fromarray(pixels)))
    if lift_shadows:
        tones = pixels[..., 0].copy()
        for before, after in ((24, 48), (48, 80), (80, 112), (112, 152)):
            pixels[tones == before, :3] = after
    shifted = np.zeros((h, w + 12, 4), dtype=np.uint8)
    for y in range(h):
        rise = (h - 1 - y) / max(1, h - 1)
        dx = round(6 + 4.5 * rise * modulated(phase, rise * .29))
        shifted[y, dx:dx + w] = pixels[y]
    im.paste("kern", Image.fromarray(shifted), x - (w + 12) / 2, floor - h + 1)


def flame_lip(im, layer, x, y, height, width, lean, tone, phase, dark):
    width *= 0.53
    change = modulated(phase) * height * .21
    outline = [(-width, 0), (-width * .84, -.32 * height), (-width + lean * .3, -.55 * height),
               (lean * .64 - width * .27, -.82 * height),
               (lean + change, -height), (lean - width * .11, -.75 * height),
               (lean * .24 + width * .43, -.60 * height), (width * .55, -.45 * height),
               (width * .86, -.24 * height), (width, 0), (width * .15, -height * .07)]
    im.poly(layer, translated(outline, x, y), dark)
    if height < 4:
        im.line(layer, [(x - width / 2, y), (x, y - height * .7)], tone)
        return
    fold = [(-width * .71, -.08 * height), (-width * .5, -.43 * height),
            (lean * .64 - width * .27, -.82 * height),
            (lean * .9 + change, -.94 * height), (lean * .23 + width * .1, -.58 * height),
            (-width * .31, -.34 * height), (width * .15, -.17 * height), (width * .71, -.07 * height)]
    im.poly(layer, translated(fold, x, y), tone)
    if height > 9:
        cut = [(-width * .5, -.1 * height), (-width * .34, -.36 * height),
               (lean * .48 + change * .5, -.63 * height), (-width * .07, -.46 * height),
               (width * .13, -.28 * height), (width * .5, -.15 * height)]
        im.poly(layer, translated(cut, x, y), 80)
        im.line(layer, translated([(-width * .65, -.1 * height),
                                   (-width * .37, -.42 * height),
                                   (lean * .49 + change * .64, -.71 * height)], x, y),
                min(tone, 188))


FIRE_VARIANTS = (
    ((-42, 4, 16, -2), (-32, -3, 25, -5), (-20, 7, 37, 4), (-11, -7, 21, 6),
     (0, 7, 26, -4), (13, -5, 43, 7), (22, 7, 30, 2), (36, 4, 35, -5), (42, -7, 17, -2)),
    ((-43, -4, 14, 4), (-35, 10, 34, -1), (-25, -8, 41, -7), (-16, 5, 31, 2),
     (-4, -4, 45, 8), (9, 8, 19, -2), (21, -6, 33, -5), (32, 6, 29, 4), (41, -3, 15, 2)),
    ((-43, 1, 23, 3), (-35, -5, 34, -1), (-25, 6, 43, 4), (-16, -7, 32, -5),
     (-5, 6, 18, -2), (8, -8, 36, 4), (20, 4, 29, 0), (32, 8, 41, -2), (41, -3, 23, 2)),
)


def flammenteppich(im, r, f, mode):
    phase = (0, .68, .84, 0)[f] if mode == "an" else (0, .15, .29, .41)[f] if mode == "aus" else loop(f)
    style = r if mode == "loop" else r + 1
    seed = 25 + style * 9
    height = .29 if r == 0 and mode == "loop" else 1
    if mode == "an":
        height = RISE[f]
    if mode == "aus":
        height = FALL[f]
    ground_patch(im, 0, 0, 96, 60, seed, .58 if style == 0 else .92)
    variant = (style - 1) % 3
    art_mass(im, "flammenteppich", 3, variant, 92, 40 * height, phase, floor=1)
    for i, (x, depth, h, lean) in enumerate(FIRE_VARIANTS[variant]):
        v = (phase + i * .203) % 1
        h = max(3, h * height * (.92 + .08 * modulated(v)))
        y = depth * .8
        w = (10 if i in (0, 8) else 15) * (.58 + height * .42)
        flame_lip(im, "ferne", x - 1.5, y - 6, h * .72, w * .95, lean * -.7, 80, v, 48)
        if i % 3 == style % 3:
            flame_lip(im, "kern", x, y, h, w * .72, lean, (112, 152, 188)[(i + style) % 3], v, 48)
        flame_lip(im, "naehe", x + 3, y + 3, h * .47, w * .63, lean * -.4,
                  stage_tone(v, i), v, 80)
        if height > .44 and (round(phase * 8) + i) % 4 < 2:
            im.dot("naehe", x + 4, y - h - 3, 188, 192)


def ember_ring(im, w, seed, frame):
    rng = Random(seed)
    for i in range(13):
        cx = rng.uniform(-w * .49, w * .49)
        cy = rng.uniform(-10, 10)
        rad = rng.uniform(1, 4)
        im.poly("boden", translated(contour(rad * 2.4, rad * .8, seed + i), cx, cy), 48, 203)
        im.line("boden", [(cx - rad, cy + 1), (cx, cy), (cx + rad, cy - 1)],
                (80, 112, 152)[(i + frame // 2) % 3], alpha=206)


def flowing_column(im, r, f, mode, vortex):
    p = loop(f)
    base = (100, 190)[r] if vortex else (70, 130)[r]
    scale = FULL[f] if mode == "strike" else RISE[f] if mode == "an" else FALL[f] if mode == "aus" else 1
    sway = (4 + r * 2) * modulated(p, .16)
    height = base * scale
    if mode == "loop":
        height *= .965 + .028 * modulated(p, .11)
    shoulder = ((32, 53) if vortex else (23, 26))[r]
    if vortex:
        ground_patch(im, 1, 0, 42 + 7 * r, 30 + 6 * r, 446 + r, max(.4, scale))
        for i, trail in enumerate(((-16, 2), (12, -6), (-9, 7))):
            x, y = trail
            im.line("boden", [(x - 5, y + 2), (x, y), (x + 5, y + 1), (x + 9, y - 2)],
                    (80, 112, 152)[i], alpha=188)
    else:
        ember_ring(im, 58, 97 + r, f)
    core_width = (67, 115)[r] if vortex else (48, 55)[r]
    art_mass(im, "wirbel_gross" if vortex else "feuersaeule", 2, r, core_width * max(.53, scale),
             height * .98, p, lift_shadows=True)
    shifts = (-.36, .31) if vortex else (-.32,)
    for j, dz in enumerate(shifts):
        body = 8.5 + 2 * r if vortex else 10 + 3 * r
        flank = [((sway * t + dz * (body + 13)) + (2 + 2 * j) * sin(tau * (p + t + dz)), -height * t)
                 for t in (0, .14, .26, .41, .57, .70, .83, .95)]
        # Keep the spiral core intact. Deep wings augment it from the back pass.
        band(im, "ferne", flank, body * max(.43, scale) * .67, 48 + 32 * (j % 2), alpha=214, broken=True)
    count = ((6, 9) if vortex else (4, 5))[r]
    for j in range(count):
        t0 = j / count * .86 - .055
        phase = p * tau + j * 2.29
        points = []
        for i in range(23):
            m = i / 22
            t = t0 + m * (.21 if vortex else .28)
            if t < 0 or t > .99:
                continue
            angle = phase + m * tau * (.67 if vortex else .49)
            envelope = (.32 + .68 * t ** .9) if vortex else (.87 - .19 * t + .18 * sin(pi * t))
            frac = .66 + .34 * min(1, scale)
            spread = shoulder * envelope * frac
            shift = sway * t * t + (6 if vortex else 2) * sin(t * pi + j * .23)
            x = shift + spread * sin(angle)
            y = -height * t + cos(angle) * (4 + spread * .1)
            points.append((cos(angle) > 0, (x, y)))
        for front in (False, True):
            for path in consecutive(points, front):
                if len(path) < 3:
                    continue
                layer = "naehe" if front else "ferne"
                tone = ((112, 152, 152) if front else (48, 80, 112))[j % 3]
                thickness = (2.5 + .75 * (j % 3)) * (1 if base <= 130 else 1.2) * max(.42, scale)
                band(im, layer, path, thickness, tone, alpha=232,
                     edge=(188, 224, 152)[j % 3] if front else 112, broken=True)
                if front and len(path) >= 7:
                    x, y = path[len(path) // 2]
                    kink = (-1) ** (j % 2)
                    flame_lip(im, layer, x, y + 3, (11 + (j % 3) * 3) * max(.46, scale),
                              6, 6 * kink, 152, p + j * .21, 80)
    if not vortex:
        for idx, (x, y, ht) in enumerate(((-25, 1, .43), (16, 3, .50), (23, -3, .36))):
            flame_lip(im, "kern", x * max(.52, scale), y, height * ht, 10 + idx,
                      (-3 + idx * 4) + sway * .3, 112 + 40 * (idx % 2), p + idx * .27, 48)


def consecutive(points, direction):
    run = []
    for face, point in points:
        if face == direction:
            run.append(point)
        elif run:
            yield run
            run = []
    if run:
        yield run


def feuersaeule(im, r, f, mode):
    flowing_column(im, r, f, mode, vortex=False)


def wirbel_gross(im, r, f, mode):
    flowing_column(im, r, f, mode, vortex=True)


THORNS = (
    ((-3, 2, -13, -26, 4), (-6, -2, -19, -17, 3.2), (4, -3, 8, -31, 4),
     (8, 0, 17, -20, 3), (0, 5, 8, -16, 2.2)),
    ((-12, 0, -28, -45, 6), (-19, 3, -37, -31, 5), (4, -5, -2, -59, 7.7),
     (12, -1, 25, -52, 5), (20, 4, 37, -30, 4), (4, 8, 17, -33, 5),
     (-4, 6, -13, -25, 3), (16, 7, 28, -19, 2.5)),
)


def spear(im, layer, x, y, tx, ty, width, idx):
    d, h = tx - x, ty - y
    path = [(x, y), (x + d * .28 - 3, y + h * .32),
            (x + d * .76 + (-1) ** idx * 4, y + h * .69),
            (tx, ty - 1)]
    band(im, layer, path, width, 48, edge=112)
    band(im, layer, translated(path[1:], 1, 0), max(1, width * .42), 80, edge=152)
    for j in range(1, 3):
        bx, by = path[j]
        flip = (-1) ** (idx + j)
        length = max(3, min(10, abs(h) * .19))
        im.poly(layer, [(bx - 2, by + 3), (bx + flip * length, by - length),
                        (bx + flip * length * .67, by - length + 4), (bx + 2, by + 1)], 80)
        im.line(layer, [(bx + flip * length, by - length), (bx + 1, by + 1)], 152)


def dornen(im, r, f, mode):
    stage = FULL[f]
    w, h = ((40, 30), (80, 49), (44, 44))[r]
    shell_fracture(im, 0, 0, w, h * .8, f, 306 + r)
    core_height = (30, 60, 50)[r] * stage
    art_mass(im, "dornen", 3, r, (37, 75, 38)[r] * max(.55, stage), core_height,
             .11 + .16 * stage)
    if r < 2:
        for idx, (x, y, tx, ty, radius) in enumerate(THORNS[r]):
            layer = "ferne" if idx % 2 == 0 else "naehe"
            spear(im, layer, x, y, x + (tx - x) * (.45 + stage * .55),
                  y + (ty - y) * stage, radius * max(.55, stage), idx)
    else:
        for j in range(5):
            height = min(54, 4 + j * 11) * stage
            for front in (False, True):
                angle = pi * (1 - front) + .3 * j
                path = [(20 * cos(angle + pi * i / 13), -height + 5 * sin(angle + pi * i / 13) - i * .65)
                        for i in range(14)]
                layer = "naehe" if front else "ferne"
                band(im, layer, path, max(1.2, 2.6 - .3 * j), 112 if front else 48, edge=152 if front else 80)
                for dot in (3, 9):
                    x, y = path[dot]
                    im.poly(layer, [(x - 2, y + 2), (x + (-1) ** dot * 5, y - 7), (x + 2, y - 1)], 112)
        spear(im, "kern", -11, 3, -18, -23 * stage, 3.5, 1)


@lru_cache(maxsize=16)
def rock(row, frame):
    crops = source_asset("meteor", 4)
    src = crops[(frame // 2) % 4]
    extent = (32, 56)[row]
    scale = extent / max(src.size)
    art = src.resize(tuple(round(x * scale) for x in src.size), Image.Resampling.LANCZOS)
    a = np.array(art)
    a[a[..., 3] < 158] = 0
    a[a[..., 3] > 0, 3] = 255
    art = quantize(Image.fromarray(a))
    return art.rotate((-11, 6, 18, 30, 13, -8, -21, -18)[frame],
                      resample=Image.Resampling.NEAREST, expand=True)


def meteor(im, r, f, mode):
    mass = rock(r, f)
    im.paste("kern", mass, -mass.width / 2, -mass.height / 2)
    dx = (32, 56)[r] * .33
    for i in range(4 + r):
        x = -dx + i * (3 + r)
        y = -dx + (i % 3) * (2 + r)
        drift = modulated(f / 8, i / 5)
        band(im, "ferne", [(x - 9 - drift * 2, y - 7), (x - 5, y - 3), (x, y), (x + 5, y + 3)], 3, 48, alpha=168)
        band(im, "naehe", [(x - 4, y - 3), (x, y), (x + 2, y + 3)], 1 + .35 * r, 188,
             edge=224, alpha=221)
        im.dot("naehe", x - 8 - drift, y - 6, 152, 200)


GLYPHS = (
    (((-4, 3), (0, -4), (3, 2)), ((-3, 0), (2, 0))),
    (((-3, -4), (-3, 4), (3, 1), (-3, -1)), ((0, -4), (2, -3))),
    (((-4, -1), (0, -4), (4, 1), (0, 4), (-4, -1)), ((0, -2), (0, 2))),
    (((-3, -3), (2, -3), (-2, 2), (3, 2)), ((-3, 0), (3, 0))),
    (((0, -4), (0, 4)), ((-4, -2), (0, 1), (3, -2))),
    (((-4, 1), (0, -3), (4, 1)), ((0, -1), (0, 4)), ((-2, 4), (2, 4))),
    (((-3, 3), (-3, -3), (1, -3), (3, 0), (0, 3)), ((-1, 0), (2, 0))),
    (((-4, -3), (3, -3), (0, 0), (3, 3), (-4, 3)), ((-2, -2), (-2, 2))),
)


def runenmal(im, r, f, mode, large=False):
    rng = Random(727 if large else 83)
    radius = 110 if large else 60
    lead = 30 if large else 17
    places = []
    while len(places) < lead:
        x = rng.uniform(-radius, radius) * .94
        y = rng.uniform(-radius, radius) * .94
        if x * x + y * y > (radius - 6) ** 2:
            continue
        if min(((x - ox) ** 2 + (y - oy) ** 2 for ox, oy in places), default=200) < 119:
            continue
        places.append((x, y))
    budget = (lead // 3, 2 * lead // 3, lead, lead)[f] if mode == "an" else (
        lead, 3 * lead // 4, lead // 2, lead // 4)[f] if mode == "aus" else lead
    for j, (x, y) in enumerate(places[:budget]):
        p = (f / 8 + rng.random()) % 1
        angle = rng.uniform(-.35, .35)
        y *= .8
        # The glyph positions and orientation stay fixed when their light cycles.
        rank = (80, 112, 152, 188, 224, 188, 152, 112)[int(p * 8)]
        for stroke in GLYPHS[j % len(GLYPHS)]:
            path = [(x + u, y + v * .8) for u, v in rotated(stroke, angle)]
            im.line("boden", translated(path, 0, 1), 48, width=2, alpha=219)
            im.line("boden", path, rank, alpha=239)
        if (j + f) % 6 == 0 and rank >= 152:
            im.dot("naehe", x + 1, y - 4 - ((j + f) % 5), 188, 190)


def runenmal_gross(im, r, f, mode):
    runenmal(im, r, f, mode, large=True)
