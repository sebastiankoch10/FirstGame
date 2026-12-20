"""K78 concept pictures "Feine Pixel statt Flaechen": how the pixels of an effect move by their element, and three
examples (Feuerstern, Gewitterwolke, Sonnenfeuer). A drawn simulation in game scale, not a capture of the game.

    python tests/tools/ui/k78_concepts/pixel_sheet.py

Writes <concept folder>/effekte_technik.webp (seven elements, loop of 2 s), effekte_beispiele.webp (three examples)
and a still of each (three moments). Colours: the ramps of scripts/style_colors (core, light, body, shadow).
"""
from __future__ import annotations

import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'assets'))
import art_paths as AP  # noqa: E402

OUT = AP.UI_CONCEPTS_K78
FPS, LOOP = 30, 2.0
GROUND = np.array([24, 30, 31], float)
RAMP = {  # core, light, body, shadow (style_base)
    'fire': [(255, 246, 216), (255, 211, 106), (255, 138, 42), (184, 52, 26)],
    'ice': [(244, 254, 255), (191, 243, 255), (95, 200, 240), (42, 111, 176)],
    'bolt': [(255, 255, 255), (216, 236, 255), (142, 195, 255), (62, 95, 216)],
    'dark': [(255, 240, 255), (231, 184, 255), (176, 112, 255), (90, 42, 168)],
    'earth': [(250, 232, 190), (213, 174, 101), (140, 104, 62), (80, 60, 40)],
    'wind': [(242, 255, 216), (184, 242, 122), (108, 203, 58), (46, 122, 42)],
    'light': [(255, 255, 240), (255, 240, 176), (255, 208, 112), (176, 122, 32)],
    'heal': [(236, 255, 232), (150, 240, 150), (91, 227, 122), (40, 140, 70)],
    'cloud': [(190, 200, 220), (132, 144, 176), (86, 96, 130), (52, 58, 86)],
}
SQ = .55  # the ground seen from above at an angle: circles lie as ellipses


def tone(name, f):
    """Colour of ramp `name` at life part f (0 new, 1 gone): core, light, body, shadow."""
    r = RAMP[name]
    x = min(2.999, max(0.0, f * 3))
    i = int(x)
    a, b = np.array(r[i], float), np.array(r[i + 1], float)
    return a + (b - a) * (x - i)


class Canvas:
    def __init__(self, w, h):
        self.w, self.h = w, h
        self.px = np.tile(GROUND, (h, w, 1))

    def dot(self, x, y, col, a=1.0, size=1):
        x, y = int(round(x)), int(round(y))
        x1, y1 = x + size, y + size
        if x1 <= 0 or y1 <= 0 or x >= self.w or y >= self.h or a <= 0:
            return
        x, y = max(0, x), max(0, y)
        self.px[y:y1, x:x1] = self.px[y:y1, x:x1] * (1 - a) + np.asarray(col, float) * a

    def streak(self, x, y, dx, dy, n, col, a):
        for i in range(n):
            self.dot(x - dx * i, y - dy * i, col, a * (1 - i / n))

    def ring(self, cx, cy, r, col, a, step=3):
        n = int(2 * math.pi * r / step)
        for i in range(n):
            t = i / n * 2 * math.pi
            self.dot(cx + math.cos(t) * r, cy + math.sin(t) * r * SQ, col, a)

    def figure(self, x, y, h=30, col=(70, 76, 80)):
        """A plain standing figure, so one sees what the effect leaves visible."""
        for yy in range(h):
            f = yy / h
            w = 3 + (4 if f < .28 else (7 if f < .7 else 5))
            self.px[int(y - h + yy), int(x - w // 2):int(x - w // 2 + w)] = col
        self.px[int(y):int(y) + 2, int(x - 8):int(x + 8)] = self.px[int(y):int(y) + 2, int(x - 8):int(x + 8)] * .55

    def image(self, k):
        return Image.fromarray(np.clip(self.px, 0, 255).astype(np.uint8), 'RGB').resize((self.w * k, self.h * k), Image.NEAREST)


def burst(el, rng, n, cx, cy, R, t0):
    """Particles of one impact of element `el` at time t0: list of dicts with a birth and a life."""
    P = []
    for i in range(n):
        a, u = rng.uniform(0, 2 * math.pi), rng.uniform(0, 1)
        born = t0 + rng.uniform(0, .12)
        p = dict(a=a, u=u, born=born, s=rng.uniform(0, 1), big=rng.uniform(0, 1) < .12)
        if el == 'fire':
            p.update(x=cx + math.cos(a) * R * math.sqrt(u), y=cy + math.sin(a) * R * math.sqrt(u) * SQ, vx=rng.uniform(-8, 8), vy=-rng.uniform(35, 95), life=rng.uniform(.22, .42))
        elif el == 'ice':
            p.update(x=cx, y=cy, sp=rng.uniform(140, 260), life=rng.uniform(.3, .5))
        elif el == 'bolt':
            p.update(x=cx + math.cos(a) * R * u, y=cy + math.sin(a) * R * u * SQ, life=rng.uniform(.08, .2), born=t0 + rng.uniform(0, .2))
        elif el == 'wind':
            p.update(r=R * rng.uniform(.5, 1.05), w=rng.uniform(5, 9), life=rng.uniform(.28, .46))
        elif el == 'earth':
            p.update(x=cx + math.cos(a) * R * .7 * math.sqrt(u), y=cy + math.sin(a) * R * .7 * math.sqrt(u) * SQ, vx=rng.uniform(-45, 45), vy=-rng.uniform(70, 140), life=rng.uniform(.4, .6))
        elif el == 'light':
            p.update(sp=rng.uniform(170, 280), life=rng.uniform(.14, .26), mote=rng.uniform(0, 1) < .3)
        elif el == 'dark':
            p.update(r=R * rng.uniform(.9, 1.2), w=rng.uniform(5, 8), life=rng.uniform(.32, .5))
        P.append(p)
    return P


def draw_burst(c, el, P, cx, cy, R, t, a=1.0):
    for p in P:
        age = t - p['born']
        if age < 0 or age >= p['life']:
            continue
        f, size = age / p['life'], 2 if p['big'] else 1
        fade = a * min(1.0, (1 - f) * 2.5)
        if el == 'fire':  # sparks rise, flicker sideways and burn out
            x = p['x'] + p['vx'] * age + math.sin(age * 30 + p['s'] * 9) * 2.2
            c.dot(x, p['y'] + p['vy'] * age, tone('fire', f), fade, size)
        elif el == 'ice':  # splinters jump out, stand still, glitter, sink
            d = p['sp'] * (1 - math.exp(-9 * age)) / 9
            x, y = cx + math.cos(p['a']) * d, cy + math.sin(p['a']) * d * SQ + max(0, age - .18) ** 2 * 60 - d * .25 * (1 - f)
            blink = (int(age * 24 + p['s'] * 5) % 3) == 0
            c.dot(x, y, tone('ice', 0 if blink else .2 + f * .7), fade, size)
        elif el == 'bolt':  # pixels jump on the spot, forked lines flash for two frames
            k = int(t * FPS / 2) + int(p['s'] * 100)
            j = np.random.default_rng(k * 7919 + int(p['u'] * 1e6)).uniform(-3.5, 3.5, 2)
            c.dot(p['x'] + j[0], p['y'] + j[1], tone('bolt', f * .8), fade, size)
        elif el == 'wind':  # pixels stream around the centre and drift off with the wind
            ang = p['a'] + p['w'] * age
            r = p['r'] * (1 + .25 * f)
            x, y = cx + math.cos(ang) * r + 26 * age, cy + math.sin(ang) * r * SQ - 10 * age
            c.streak(x, y, -math.sin(ang) * 1.6, math.cos(ang) * 1.6 * SQ, 4, tone('wind', .25 + f * .6), fade)
        elif el == 'earth':  # lumps fly up in an arc and fall back heavily, dust stays low for a moment
            x, y = p['x'] + p['vx'] * age, p['y'] + p['vy'] * age + 430 * age * age * .5
            if y >= p['y'] and age > .1:
                c.dot(x, p['y'] - 1, tone('earth', .9), fade * .5, 2)
            else:
                c.dot(x, y, tone('earth', .35 + f * .5), fade, 2 if p['s'] < .45 else 1)
        elif el == 'light':  # rays shoot straight out, a few motes rise slowly
            if p['mote']:
                c.dot(cx + math.cos(p['a']) * R * .6 * p['u'], cy + math.sin(p['a']) * R * .6 * p['u'] * SQ - 26 * age * 1.6, tone('light', f * .5), fade, 1)
            else:
                d = p['sp'] * age
                c.streak(cx + math.cos(p['a']) * d, cy + math.sin(p['a']) * d * SQ, math.cos(p['a']) * 1.5, math.sin(p['a']) * 1.5 * SQ, 5, tone('light', f * .7), fade)
        elif el == 'dark':  # pixels are drawn inwards on a spiral and vanish in the centre
            r, ang = p['r'] * (1 - f) ** 1.4, p['a'] + p['w'] * age
            c.dot(cx + math.cos(ang) * r, cy + math.sin(ang) * r * SQ + 6 * f, tone('dark', .9 - f * .8), fade, size)


def forks(c, rng_seed, x0, y0, x1, y1, a, col='bolt'):
    """A jagged line of single pixels from x0/y0 to x1/y1."""
    r = np.random.default_rng(rng_seed)
    n = max(4, int(math.hypot(x1 - x0, y1 - y0) / 7))
    px, py = x0, y0
    for i in range(1, n + 1):
        f = i / n
        qx, qy = x0 + (x1 - x0) * f + (0 if i == n else r.uniform(-6, 6)), y0 + (y1 - y0) * f + (0 if i == n else r.uniform(-2, 2))
        m = int(max(abs(qx - px), abs(qy - py))) + 1
        for j in range(m):
            c.dot(px + (qx - px) * j / m, py + (qy - py) * j / m, tone(col, .1), a)
        px, py = qx, qy


ELEMENTS = [('fire', 'Feuer', 'Funken steigen, flackern, verglühen'), ('ice', 'Eis', 'Splitter springen weg, stehen, glitzern'),
            ('bolt', 'Blitz', 'Pixel zucken auf der Stelle, Linien blitzen auf'), ('wind', 'Wind', 'Pixel strömen im Kreis und ziehen davon'),
            ('earth', 'Erde', 'Brocken fliegen im Bogen und fallen schwer'), ('light', 'Licht', 'Strahlen schießen gerade nach außen'),
            ('dark', 'Dunkelheit', 'Pixel werden nach innen gesogen')]


def font(px, bold=False):
    return ImageFont.truetype(str(ROOT / 'datafiles' / 'fonts' / ('AlegreyaSans-Bold.ttf' if bold else 'AlegreyaSans-Medium.ttf')), px)


def technique_frame(t, P):
    TW, TH, K = 220, 150, 2
    sheet = Image.new('RGB', (4 * TW * K, 2 * TH * K), (10, 12, 13))
    d = ImageDraw.Draw(sheet)
    for i, (el, name, line) in enumerate(ELEMENTS):
        c = Canvas(TW, TH)
        cx, cy, R = TW // 2, 92, 46
        for fx, fy in ((cx - 34, cy + 4), (cx + 30, cy - 8), (cx + 6, cy + 22)):
            c.figure(fx, fy)
        hit = t - .2
        if 0 <= hit < .5:  # the reach as a fine edge, gone a quarter of a second after the impact
            c.ring(cx, cy, R, tone(el, .55), .7 * max(0, 1 - hit / .45))
        draw_burst(c, el, P[el], cx, cy, R, t)
        if el == 'bolt' and 0 <= hit < .14:
            for k in range(5):
                a = k * 1.257 + .4
                forks(c, int(hit * FPS / 2) * 31 + k, cx, cy, cx + math.cos(a) * R, cy + math.sin(a) * R * SQ, .95)
        ox, oy = (i % 4) * TW * K, (i // 4) * TH * K
        sheet.paste(c.image(K), (ox, oy))
        d.text((ox + 14, oy + 8), name, font=font(26, True), fill=tuple(RAMP[el][1]))
        d.text((ox + 14, oy + TH * K - 34), line, font=font(20), fill=(206, 198, 180))
    ox, oy = 3 * TW * K, TH * K  # the eighth tile: what holds for all
    d.rectangle((ox, oy, ox + TW * K, oy + TH * K), fill=(18, 16, 20))
    d.text((ox + 18, oy + 16), 'Für alle Elemente', font=font(26, True), fill=(246, 220, 154))
    for j, s in enumerate(['feine Pixel statt Flächen', 'Form der Fähigkeit: wo sie entstehen', 'Element: wie sie sich bewegen',
                           'feiner Rand zeigt die Reichweite', 'eine Viertelsekunde nach dem', 'Aufprall ist das Bild weg',
                           'Spielwerte bleiben, wie sie sind']):
        d.text((ox + 18, oy + 62 + j * 30), s, font=font(21), fill=(206, 198, 180))
    for x in range(1, 4):
        d.line((x * TW * K, 0, x * TW * K, 2 * TH * K), fill=(10, 12, 13), width=2)
    d.line((0, TH * K, 4 * TW * K, TH * K), fill=(10, 12, 13), width=2)
    return sheet


def examples_frame(t, rng_bits):
    TW, TH, K = 300, 210, 2
    sheet = Image.new('RGB', (3 * TW * K, TH * K), (10, 12, 13))
    d = ImageDraw.Draw(sheet)
    names = [('Feuerstern', 'der Stern fällt als Funkenschweif, der Einschlag verglüht', 'fire'),
             ('Gewitterwolke', 'hoch, durchscheinend, ohne Schatten; nur der Blitz ist hell', 'bolt'),
             ('Fusion Sonnenfeuer', 'Strahlen und Glut am Gegner, Heilfunken fliegen zu dir', 'light')]
    for i, (name, line, el) in enumerate(names):
        c = Canvas(TW, TH)
        hero = (70, 150)
        foes = [(196, 132), (226, 158), (168, 166), (244, 120)]
        c.figure(*hero, col=(120, 110, 96))
        for f in foes:
            c.figure(*f)
        if i == 0:  # Feuerstern: falls for .22 s, impact at .42 s
            cx, cy, R, t0 = 206, 148, 58, .42
            fall = (t - .2) / .22
            if 0 <= fall < 1:
                sx, sy = cx + 70 * (1 - fall), cy - 190 * (1 - fall)
                for k in range(26):
                    r = np.random.default_rng(int(t * FPS) * 53 + k)
                    back = r.uniform(0, 1)
                    c.dot(sx + 20 * back + r.uniform(-2, 2), sy - 54 * back + r.uniform(-2, 2), tone('fire', back), 1 - back * .6, 2 if back < .15 else 1)
            hit = t - t0
            if 0 <= hit < .5:
                c.ring(cx, cy, R, tone('fire', .55), .7 * max(0, 1 - hit / .4))
            draw_burst(c, 'fire', rng_bits['star'], cx, cy, R, t)
            if .25 <= hit < 1.3:  # burning ground: it still works, so it stays, but only faintly
                for k in range(16):
                    r = np.random.default_rng(k * 17 + int((t + k * .13) / .4))
                    ph = ((t + k * .13) % .4) / .4
                    a, u = r.uniform(0, 6.283), math.sqrt(r.uniform(0, 1))
                    c.dot(cx + math.cos(a) * R * u, cy + math.sin(a) * R * u * SQ - 14 * ph, tone('fire', .4 + ph * .6), .5 * (1 - ph) * min(1, (1.3 - hit) * 3))
        elif i == 1:  # Gewitterwolke: a loose cloud high above, a bolt every half second
            cx, cy = 150, 44
            for k in range(190):
                r = np.random.default_rng(k)
                a, u = r.uniform(0, 6.283), math.sqrt(r.uniform(0, 1))
                x = cx + math.cos(a) * 62 * u + math.sin(t * 3.14 + k) * 3
                y = cy + math.sin(a) * 15 * u + math.cos(t * 3.14 * 2 + k * .7) * 1.5
                c.dot(x, y, tone('cloud', r.uniform(.1, .95)), .42, 2 if k % 5 == 0 else 1)
            for n, tb in enumerate((.25, .8, 1.35)):
                hit, f = t - tb, foes[n % 4]
                if 0 <= hit < .1:
                    forks(c, n * 97 + int(hit * FPS / 2), cx - 20 + n * 22, cy + 12, f[0], f[1] - 12, 1.0)
                draw_burst(c, 'bolt', rng_bits['zap%d' % n], f[0], f[1] - 6, 16, t)
        else:  # Sonnenfeuer: rays and embers at the enemy, heal sparks fly to the hero
            cx, cy, R, t0 = 200, 146, 44, .25
            hit = t - t0
            if 0 <= hit < .45:
                c.ring(cx, cy, R, tone('light', .5), .65 * max(0, 1 - hit / .4))
            draw_burst(c, 'light', rng_bits['sunl'], cx, cy - 8, R, t)
            draw_burst(c, 'fire', rng_bits['sunf'], cx, cy, R * .6, t)
            for k in range(14):
                born = t0 + .12 + k * .05
                f = (t - born) / .45
                if 0 <= f < 1:
                    r = np.random.default_rng(k * 5 + 3)
                    x0, y0 = cx + r.uniform(-18, 18), cy - r.uniform(4, 22)
                    e = f * f * (3 - 2 * f)
                    hx, hy = x0 + (hero[0] - x0) * e, y0 + (hero[1] - 16 - y0) * e - math.sin(f * math.pi) * (18 + k % 4 * 5)
                    c.streak(hx, hy, -1.5, .5, 5, tone('heal', .5), 1)
                    c.dot(hx, hy, tone('heal', .1), 1, 2)
        ox = i * TW * K
        sheet.paste(c.image(K), (ox, 0))
        d.text((ox + 16, 10), name, font=font(28, True), fill=tuple(RAMP[el][1]))
        d.text((ox + 16, TH * K - 36), line, font=font(21), fill=(206, 198, 180))
        if i:
            d.line((ox, 0, ox, TH * K), fill=(10, 12, 13), width=2)
    return sheet


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    rng = np.random.default_rng(78)
    P = {el: burst(el, rng, 150, 110, 92, 46, .2) for el, _, _ in ELEMENTS}
    bits = {'star': burst('fire', rng, 170, 206, 148, 58, .42), 'sunl': burst('light', rng, 110, 200, 138, 44, .25), 'sunf': burst('fire', rng, 70, 200, 146, 26, .25)}
    for n, tb in enumerate((.25, .8, 1.35)):
        bits['zap%d' % n] = burst('bolt', rng, 26, 0, 0, 16, tb)
        for p in bits['zap%d' % n]:  # sparks sit around the struck enemy (draw_burst adds the centre for the bolt only via x, y)
            f = [(196, 132), (226, 158), (168, 166), (244, 120)][n % 4]
            p['x'] += f[0]
            p['y'] += f[1] - 6
    frames = int(FPS * LOOP)
    for name, fn, arg in (('effekte_technik', technique_frame, P), ('effekte_beispiele', examples_frame, bits)):
        seq = [fn(i / FPS, arg) for i in range(frames)]
        seq[0].save(OUT / (name + '.webp'), save_all=True, append_images=seq[1:], duration=int(1000 / FPS), loop=0, quality=88, method=4)
        stills = [seq[int(s * FPS)] for s in ((.27, .42, .62) if name == 'effekte_technik' else (.36, .5, .9))]
        w, h = stills[0].size
        sheet = Image.new('RGB', (w, h * 3 + 16), (10, 12, 13))
        for j, s in enumerate(stills):
            sheet.paste(s, (0, j * (h + 8)))
        sheet.save(OUT / (name + '_momente.png'), optimize=True)
        print(name, len(seq), 'frames', seq[0].size)


if __name__ == '__main__':
    main()
