"""Offline drawing primitives. Coordinates are art pixels relative to the anchor."""

from math import atan2, cos, hypot, pi, sin, tau
from pathlib import Path
from random import Random

import numpy as np
from PIL import Image, ImageDraw


RAMPE = (24, 48, 80, 112, 152, 188, 224, 255)
EBENEN = ("boden", "ferne", "kern", "naehe")
NEAREST = Image.Resampling.NEAREST


class Bild:
    def __init__(self, size, anchor, layers):
        self.size = size
        self.anchor = anchor
        self.layers = {name: Image.new("RGBA", (size, size)) for name in layers}
        self.draw = {name: ImageDraw.Draw(img) for name, img in self.layers.items()}

    def point(self, x, y):
        return round(self.anchor[0] + x), round(self.anchor[1] + y)

    def poly(self, layer, points, tone, alpha=255):
        points = [self.point(x, y) for x, y in points]
        self.draw[layer].polygon(points, (tone, tone, tone, alpha))

    def line(self, layer, points, tone, width=1, alpha=255):
        points = [self.point(x, y) for x, y in points]
        self.draw[layer].line(points, (tone, tone, tone, alpha), width)

    def dot(self, layer, x, y, tone, alpha=255):
        self.draw[layer].point(self.point(x, y), (tone, tone, tone, alpha))

    def paste(self, layer, img, x, y):
        self.layers[layer].alpha_composite(img, self.point(x, y))


def modulated(phase, bias=0):
    return sin(tau * (phase + bias))


def loop(frame):
    return frame / 8


def rotated(points, angle):
    c, s = cos(angle), sin(angle)
    return [(x * c - y * s, x * s + y * c) for x, y in points]


def translated(points, x, y):
    return [(x + dx, y + dy) for dx, dy in points]


def contour(radius_x, radius_y, seed, corners=11):
    rng = Random(seed)
    return [(cos(a) * radius_x * rng.uniform(.72, 1),
             sin(a) * radius_y * rng.uniform(.73, 1))
            for a in [tau * i / corners for i in range(corners)]]


def band(image, layer, path, thickness, tone, alpha=255, edge=None, broken=False):
    """Draw a tapered polygon with an optional broken highlight on one lip."""
    if len(path) < 2:
        return
    front, back = [], []
    for i, (x, y) in enumerate(path):
        left, right = path[max(0, i - 1)], path[min(len(path) - 1, i + 1)]
        dx, dy = right[0] - left[0], right[1] - left[1]
        length = max(1, hypot(dx, dy))
        t = i / (len(path) - 1)
        width = thickness * (.24 + .76 * sin(pi * t) ** .68)
        if broken:
            width *= (0.78, .95, 1.24, 1.12, .64, .84, 1.14)[i % 7]
        ux, uy = -dy / length * width, dx / length * width
        front.append((x + ux, y + uy))
        back.append((x - ux, y - uy))
    image.poly(layer, front + back[::-1], tone, alpha)
    if edge and broken and len(front) >= 5:
        image.line(layer, front[1:4], edge, alpha=alpha)
        if len(front) >= 10:
            image.line(layer, front[6:-2], edge, alpha=alpha)
    elif edge:
        stop = max(2, round(.7 * len(front)))
        image.line(layer, front[1:stop + 1], edge, alpha=alpha)


def ground_patch(img, x, y, width, depth, seed, strength, material="coal"):
    """Depth is expressed before projection. Irregular islands have no shared rim."""
    rng = Random(seed)
    y *= .8
    depth *= .8
    amount = max(1, round(strength * 4))
    for j in range(amount):
        dx = x + rng.uniform(-.29, .29) * width
        dy = y + rng.uniform(-.29, .29) * depth
        rx = width * rng.uniform(.11, .23)
        ry = depth * rng.uniform(.09, .22)
        profile = contour(rx, ry, seed + j, corners=9)
        img.poly("boden", translated(profile, dx, dy), 24, 160)
        img.poly("boden", translated([(a * .62, b * .7) for a, b in profile], dx, dy), 48, 198)
        for i in range(2 + round(strength * 3)):
            px = dx + rng.uniform(-.82, .7) * rx
            py = dy + rng.uniform(-.5, .61) * ry
            lx = rng.uniform(.12, .48) * rx
            path = [(px - lx, py + 1), (px, py), (px + lx * .55, py - 1.5),
                    (px + lx, py - 1)]
            tone = rng.choice((80, 112, 152)) if material == "coal" else rng.choice((48, 80, 112))
            img.line("boden", path, tone, alpha=rng.choice((148, 195, 234)))
            if lx >= 3:
                img.line("boden", [(px, py), (px + lx * .6, py + 3)], 80, alpha=167)


def shell_fracture(img, x, y, w, h, phase, seed):
    rng = Random(seed)
    for i in range(9):
        angle = rng.uniform(0, tau)
        reach = rng.uniform(.39, 1)
        u, v = cos(angle), sin(angle)
        px, py = x + u * w * .14, y + v * h * .11
        ax, ay = x + u * w * .37 * reach, y + v * h * .34 * reach
        bx, by = x + u * w * .49 * reach, y + v * h * .4 * reach
        ry = rng.uniform(.5, 2.8)
        tone = (48, 80, 112)[(i + phase) % 3]
        img.poly("boden", [(px, py), (ax, ay + ry), (bx, by), (ax + 2, ay - ry)], 48, 216)
        img.line("boden", [(px, py), (ax, ay), (bx, by)], tone, alpha=216)


def quantize(img):
    """Translucent source colors are never allowed outside the game ramp."""
    a = np.array(img.convert("RGBA"))
    opaque = a[..., 3] > 0
    rgb = a[opaque, :3].astype(np.int32)
    levels = np.asarray(RAMPE)
    light = (rgb @ np.array([3, 5, 2])) // 10
    a[opaque, :3] = levels[np.abs(light[:, None] - levels).argmin(axis=1), None]
    a[~opaque] = 0
    return Image.fromarray(a)


def art_crops(path, columns, light_matte=False):
    """Cut the transparent bands of a reference row. Return tightly bounded sprites."""
    src = Image.open(path).convert("RGBA")
    a = np.array(src)
    clear = a[..., 3] < 145
    if light_matte:
        # The blade reference has a near-white matte. Its steel stays below this range.
        clear |= np.min(a[..., :3], axis=2) > 227
    a[clear] = 0
    a[a[..., 3] > 0, 3] = 255
    occupied = np.count_nonzero(a[..., 3], axis=0)
    borders = [0]
    for i in range(1, columns):
        expected = src.width * i / columns
        radius = src.width / columns * .24
        search = np.arange(round(expected - radius), round(expected + radius))
        smooth = np.convolve(occupied, [1] * 11, mode="same")
        borders.append(int(search[np.argmin(smooth[search] + np.abs(search - expected) * .05)]))
    borders.append(src.width)
    crops = []
    for lo, hi in zip(borders, borders[1:]):
        item = Image.fromarray(a[:, lo:hi])
        bounds = item.getbbox()
        if not bounds:
            raise ValueError(f"{path}: empty source cell")
        crops.append(item.crop(bounds))
    return crops


def stage_tone(phase, index):
    return (152, 188, 224, 188)[round(4 * phase + index) % 4]


def frame_bounds(img):
    bbox = img.getbbox()
    if not bbox:
        return None
    ox, oy = img.width // 2, img.height // 2
    return [bbox[0] - ox, bbox[1] - oy, bbox[2] - ox, bbox[3] - oy]
